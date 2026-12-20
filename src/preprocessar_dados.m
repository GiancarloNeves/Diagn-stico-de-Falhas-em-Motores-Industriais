function [base, avaliacao, baseNorm, avaliacaoNorm, tratamento] = preprocessar_dados(base, avaliacao)
% Ajusta a imputação e a escala na base de referência ou partição de treino.
for coluna = 1:14
    valores = base{:, coluna};
    if all(isnan(valores))
        error('A coluna %s está vazia na base de referência.', base.Properties.VariableNames{coluna});
    end
    if coluna <= 10
        preenchimento = median(valores, 'omitnan');
    else
        preenchimento = mode(valores(~isnan(valores)));
    end
    tratamento.preenchimento(coluna) = preenchimento;
    base{isnan(valores), coluna} = preenchimento;
    avaliacao{isnan(avaliacao{:, coluna}), coluna} = preenchimento;
end

rotulados = ~isundefined(base.class_cat);
casosRotulados = base(rotulados, :);
if isempty(casosRotulados)
    error('A base de referência precisa de exemplos com classe conhecida.');
end
for linha = find(~rotulados)'
    vizinho = retrieve_cbr(casosRotulados, base(linha, :), [2 2 ones(1,12)], 0, 1);
    base.class_cat(linha) = vizinho.classes(1);
end

tratamento.minimos = min(base{:, 1:10}, [], 1);
tratamento.maximos = max(base{:, 1:10}, [], 1);
baseNorm = normalizar(base, tratamento.minimos, tratamento.maximos);
avaliacaoNorm = normalizar(avaliacao, tratamento.minimos, tratamento.maximos);
end

function dados = normalizar(dados, minimos, maximos)
amplitudes = maximos - minimos;
variaveis = amplitudes > 0;
valores = zeros(height(dados), 10);
valores(:, variaveis) = (dados{:, find(variaveis)} - minimos(variaveis)) ./ amplitudes(variaveis);
dados{:, 1:10} = valores;
end
