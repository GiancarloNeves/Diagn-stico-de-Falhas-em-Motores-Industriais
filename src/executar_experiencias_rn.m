function executar_experiencias_rn(base, teste, destino)
% Compara redes na validação interna e avalia as selecionadas no CSV externo.
destino = fullfile(destino, 'redes');
if ~isfolder(destino)
    mkdir(destino);
end

ids = ["base";"duas_camadas";"redes_maiores";"gradiente";"bayesiana"; ...
    "purelin";"tansig";"logsig";"divisao_60_20_20";"divisao_80_10_10"];
camadas = {10; [20 10]; [50 25]; 10; 10; 10; 10; 10; 10; 10};
treinos = ["trainscg";"trainscg";"trainscg";"traingd";"trainbr"; ...
    "trainscg";"trainscg";"trainscg";"trainscg";"trainscg"];
saidas = ["softmax";"softmax";"softmax";"softmax";"softmax"; ...
    "purelin";"tansig";"logsig";"softmax";"softmax"];
divisoes = [repmat([.70 .15 .15], 8, 1); .60 .20 .20; .80 .10 .10];
[proporcoes, ~, grupos] = unique(divisoes, 'rows');
n = numel(ids);
repeticoes = 10;
validacao = zeros(n, repeticoes);
testeInterno = zeros(n, repeticoes);
teste = teste(~isundefined(teste.class_cat), :);

for r = 1:repeticoes
    ordem = randperm(height(base));
    for grupo = 1:size(proporcoes,1)
        proporcao = proporcoes(grupo,:);
        fimTreino = floor(proporcao(1) * numel(ordem));
        fimValidacao = floor(sum(proporcao(1:2)) * numel(ordem));
        treino = base(ordem(1:fimTreino), :);
        valid = base(ordem(fimTreino+1:fimValidacao), :);
        testeRep = base(ordem(fimValidacao+1:end), :);
        valid = valid(~isundefined(valid.class_cat), :);
        testeRep = testeRep(~isundefined(testeRep.class_cat), :);
        [~, ~, treinoNorm, avaliacaoNorm] = preprocessar_dados(treino, [valid; testeRep]);
        [X, T] = preparar_dados([treinoNorm; avaliacaoNorm]);
        indicesValidacao = height(treinoNorm) + (1:height(valid));
        indicesTeste = (height(treinoNorm) + height(valid) + 1):size(X,2);
        indicesAjuste = 1:indicesValidacao(end);

        for i = find(grupos == grupo)'
            net = treinar_classificador(camadas{i}, treinos(i), saidas(i), ...
                X(:,indicesAjuste), T(:,indicesAjuste), 1:height(treinoNorm), indicesValidacao);
            [~, estimadas] = max(net(X), [], 1);
            [~, reais] = max(T, [], 1);
            validacao(i,r) = mean(estimadas(indicesValidacao) == reais(indicesValidacao));
            testeInterno(i,r) = mean(estimadas(indicesTeste) == reais(indicesTeste));
        end
    end
    fprintf('Repetição %d de %d concluída.\n', r, repeticoes);
end

configuracoes = table(ids, string(cellfun(@mat2str, camadas, 'UniformOutput', false)), ...
    treinos, saidas, divisoes(:,1), divisoes(:,2), divisoes(:,3), ...
    mean(validacao, 2), mean(testeInterno, 2), ...
    'VariableNames', {'configuracao','camadas','treino','saida','fracao_treino', ...
    'fracao_validacao','fracao_teste','media_validacao','media_teste_interno'});
[~, ranking] = sort(configuracoes.media_validacao, 'descend');
writetable(configuracoes(ranking,:), fullfile(destino, 'comparacao_configuracoes.csv'));
selecionadas = [ranking(1:3); ranking(end-2:end)];

[base, teste, baseNorm, testeNorm, tratamento] = preprocessar_dados(base, teste);
[Xorig, Torig] = preparar_dados(base);
[Xnorm, Tnorm] = preparar_dados(baseNorm);
[XtesteOrig, Tteste] = preparar_dados(teste);
[XtesteNorm, ~] = preparar_dados(testeNorm);
classes = ["Normal","ElectricalFailure","MechanicalFailure"];

acertoOriginal = zeros(size(selecionadas));
acertoNormalizado = zeros(size(selecionadas));
for posicao = 1:numel(selecionadas)
    i = selecionadas(posicao);
    inicializacao = rng;
    netOriginal = treinar_classificador(camadas{i}, treinos(i), saidas(i), Xorig, Torig, 1:size(Xorig,2), []);
    rng(inicializacao);
    net = treinar_classificador(camadas{i}, treinos(i), saidas(i), Xnorm, Tnorm, 1:size(Xnorm,2), []);

    acertoOriginal(posicao) = avaliar_classificador(netOriginal, XtesteOrig, Tteste, ...
        ids(i) + "_original", destino, classes);
    acertoNormalizado(posicao) = avaliar_classificador(net, XtesteNorm, Tteste, ...
        ids(i) + "_normalizado", destino, classes);
    if posicao <= 3
        save(fullfile(destino, "rede_" + ids(i) + ".mat"), 'net', 'tratamento', 'classes');
    end
end
resultados = table(ids(selecionadas), acertoOriginal, acertoNormalizado, ...
    'VariableNames', {'configuracao','taxa_original','taxa_normalizada'});
writetable(resultados, fullfile(destino, 'avaliacao_externa.csv'));
disp(resultados);
end

function net = treinar_classificador(camadas, treino, saida, X, T, indicesTreino, indicesValidacao)
net = feedforwardnet(camadas, char(treino));
net.layers{end}.transferFcn = char(saida);
net.inputs{1}.processFcns = {};
net.outputs{net.numLayers}.processFcns = {};
net.performFcn = 'mse';
net.divideFcn = 'divideind';
net.divideParam.trainInd = indicesTreino;
net.divideParam.valInd = indicesValidacao;
net.divideParam.testInd = [];
net.trainParam.showWindow = false;
net.trainParam.showCommandLine = false;
net = configure(net, X(:, indicesTreino), T(:, indicesTreino));
net = train(net, X, T);
end

function taxa = avaliar_classificador(net, X, T, nome, destino, classes)
[~, estimadas] = max(net(X), [], 1);
[~, reais] = max(T, [], 1);
taxa = mean(reais == estimadas);
matriz = accumarray([reais' estimadas'], 1, [numel(classes) numel(classes)]);
rotulos = cellstr(classes);
writetable(array2table(matriz, 'VariableNames', rotulos, 'RowNames', rotulos), ...
    fullfile(destino, "confusao_" + nome + ".csv"), 'WriteRowNames', true);
suporte = sum(matriz, 2);
porClasse = table(classes', suporte, diag(matriz), diag(matriz) ./ suporte, ...
    'VariableNames', {'classe','total','acertos','taxa_acerto'});
writetable(porClasse, fullfile(destino, "classes_" + nome + ".csv"));

figura = figure('Visible', 'off', 'Color', 'white');
fechar = onCleanup(@() close(figura));
grafico = confusionchart(figura, matriz, {'Normal', 'Falha elétrica', 'Falha mecânica'});
grafico.Title = strrep(nome, '_', ' ') + " | avaliação externa";
grafico.XLabel = 'Classe prevista';
grafico.YLabel = 'Classe real';
exportgraphics(figura, fullfile(destino, "confusao_" + nome + ".png"), 'Resolution', 150);
end
