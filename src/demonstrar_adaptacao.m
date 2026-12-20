function demonstrar_adaptacao(base, teste, destino)
% Mostra a recuperação de um caso e a revisão humana da temperatura estimada.
baseComTemperatura = ~isnan(base.temperature);
primeiroCaso = find(~isnan(teste.temperature), 1);
if isempty(primeiroCaso)
    error('A demonstração requer pelo menos uma temperatura de teste observada.');
end

[base, teste] = preprocessar_dados(base, teste);
caso = teste(primeiroCaso, :);
recuperado = retrieve_cbr(base, caso, [2 2 ones(1,12)], 0.02, 1);
if ~isempty(recuperado.idx)
    fprintf('Caso mais semelhante: linha %d, classe %s, similaridade %.4f.\n', ...
        recuperado.idx(1), string(recuperado.classes(1)), recuperado.sim_global(1));
end

net = treinar_rn_reuse(base(baseComTemperatura, :));
temperatura = reuse_cbr(net, caso);
fprintf('Temperatura observada: %.4f. Estimativa da rede: %.4f.\n', ...
    caso.temperature, temperatura);

diferenca = abs(temperatura - caso.temperature);
resposta = input('Aceitar a estimativa para este exemplo? (s/n) ', 's');
if strcmpi(strtrim(resposta), 's') && diferenca > 1
    guardar = input('Guardar o caso revisto para inspeção? (s/n) ', 's');
    if strcmpi(strtrim(guardar), 's')
        caso.temperature = temperatura;
        ficheiro = fullfile(destino, 'casos_revistos.csv');
        if isfile(ficheiro)
            writetable(caso, ficheiro, 'WriteMode', 'append');
        else
            writetable(caso, ficheiro);
        end
        fprintf('Caso registado em %s.\n', ficheiro);
    end
end
end
