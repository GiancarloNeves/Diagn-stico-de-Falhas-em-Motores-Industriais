function dados = importar_dados(ficheiro)
% Lê as medições e aplica a mesma codificação a todos os conjuntos.
nomes = {'temperature','vibration','rotation_speed','voltage','current', ...
    'pressure','noise_level','efficiency','load_val','torque', ...
    'maintenance_level','operating_mode','cooling_type','sensor_status','class_cat'};

opcoes = detectImportOptions(ficheiro);
opcoes = setvartype(opcoes, nomes(1:10), 'double');
opcoes = setvartype(opcoes, nomes(11:15), 'string');
dados = readtable(ficheiro, opcoes);
dados = dados(:, nomes);

dados.maintenance_level = codificar(dados.maintenance_level, ["Low","Medium","High"], [1 2 3]);
dados.operating_mode = codificar(dados.operating_mode, ["Idle","Normal","Overload"], [1 2 3]);
dados.cooling_type = codificar(dados.cooling_type, ["Air","Oil"], [0 1]);
dados.sensor_status = codificar(dados.sensor_status, ["Warning","OK"], [0 1]);

rotulos = strtrim(dados.class_cat);
classes = ["Normal","ElectricalFailure","MechanicalFailure"];
presente = ~em_falta(rotulos);
if any(~ismember(rotulos(presente), classes))
    error('Foi encontrada uma classe de diagnóstico desconhecida em %s.', ficheiro);
end
rotulos(~presente) = missing;
dados.class_cat = categorical(rotulos, classes);
end

function codigos = codificar(valores, categorias, numeros)
valores = strtrim(valores);
[reconhecido, posicao] = ismember(valores, categorias);
if any(~reconhecido & ~em_falta(valores))
    error('Foi encontrado um valor categórico desconhecido no CSV.');
end
codigos = NaN(size(valores));
codigos(reconhecido) = numeros(posicao(reconhecido));
end

function falta = em_falta(valores)
falta = ismissing(valores) | ismember(lower(valores), ["","nan","<undefined>"]);
end
