function [entradas, alvos] = preparar_dados(dados)
% Organiza uma amostra por coluna e fixa a ordem das classes da rede.
classes = ["Normal","ElectricalFailure","MechanicalFailure"];
if any(isundefined(dados.class_cat))
    error('A preparação da rede requer amostras rotuladas.');
end

entradas = dados{:, 1:14}';
alvos = double(classes' == string(dados.class_cat)');
end
