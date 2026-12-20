function [nAcertos, taxaAcerto, detalhes] = testar_retrieve_cbr(base, teste, pesos, limiar)
% Avalia o vizinho mais semelhante nos casos com diagnóstico conhecido.
linhas = find(~isundefined(teste.class_cat));
teste = teste(linhas, :);
n = height(teste);
if n == 0
    error('O conjunto de avaliação precisa de exemplos com classe conhecida.');
end

classePrevista = categorical(strings(n,1), categories(teste.class_cat));
similaridade = NaN(n, 1);
for linha = 1:n
    recuperado = retrieve_cbr(base, teste(linha, :), pesos, limiar, 1);
    if ~isempty(recuperado.idx)
        classePrevista(linha) = recuperado.classes(1);
        similaridade(linha) = recuperado.sim_global(1);
    end
end

acertou = classePrevista == teste.class_cat;
nAcertos = sum(acertou);
taxaAcerto = mean(acertou);
detalhes = table(linhas, teste.class_cat, classePrevista, similaridade, acertou, ...
    'VariableNames', {'linha_teste','classe_real','classe_prevista','similaridade_max','acertou'});
end
