function resultados = retrieve_cbr(baseCasos, novoCaso, pesos, limiar, limite)
% Recupera casos pela distância euclidiana ponderada dos 14 atributos.
arguments
    baseCasos table
    novoCaso table
    pesos (1,14) double {mustBeNonnegative,mustBeFinite}
    limiar (1,1) double {mustBeInRange(limiar,0,1)}
    limite (1,1) double {mustBePositive,mustBeIntegerOrInf} = Inf
end

diferencas = baseCasos{:, 1:14} - novoCaso{1, 1:14};
distancias = sqrt(sum(pesos .* diferencas.^2, 2));
similaridades = 1 ./ (1 + distancias);

indices = find(similaridades >= limiar);
if limite == 1 && ~isempty(indices)
    [~, melhor] = max(similaridades(indices));
    indices = indices(melhor);
else
    [~, ordem] = sort(similaridades(indices), 'descend');
    indices = indices(ordem(1:min(limite, numel(ordem))));
end

resultados.idx = indices;
resultados.dist_local = abs(diferencas(indices, :));
resultados.dist_global = distancias(indices);
resultados.sim_global = similaridades(indices);
resultados.classes = baseCasos.class_cat(indices);
resultados.casos = baseCasos(indices, :);
end

function mustBeIntegerOrInf(n)
if isfinite(n)
    mustBeInteger(n);
end
end
