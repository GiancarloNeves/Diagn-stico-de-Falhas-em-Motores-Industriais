function avaliar_cbr(base, teste, destino)
% Compara cinco perfis de pesos nas escalas original e normalizada.
[base, teste, baseNorm, testeNorm] = preprocessar_dados(base, teste);

destino = fullfile(destino, 'cbr');
if ~isfolder(destino)
    mkdir(destino);
end

perfis = ["uniforme";"temperatura_vibracao_2";"temperatura_vibracao_3";"primeiros_quatro";"misto"];
pesos = [
    ones(1,14)
    2 2 ones(1,12)
    3 3 ones(1,12)
    2 2 2 2 ones(1,10)
    1 2 1 2 1 1 1 1 1 1 2 2 1 1
];
limiar = 0.02;
n = numel(perfis);
resumo = table(perfis, zeros(n,1), zeros(n,1), zeros(n,1), zeros(n,1), ...
    'VariableNames', {'perfil','acertos_originais','taxa_original','acertos_normalizados','taxa_normalizada'});

for i = 1:n
    [resumo.acertos_originais(i), resumo.taxa_original(i), original] = ...
        testar_retrieve_cbr(base, teste, pesos(i,:), limiar);
    [resumo.acertos_normalizados(i), resumo.taxa_normalizada(i), normalizado] = ...
        testar_retrieve_cbr(baseNorm, testeNorm, pesos(i,:), limiar);
    writetable(original, fullfile(destino, perfis(i) + "_original.csv"));
    writetable(normalizado, fullfile(destino, perfis(i) + "_normalizado.csv"));
end

disp(resumo);
writetable(resumo, fullfile(destino, 'comparacao_escalas.csv'));
end
