function executar_projeto(modo)
% Entrada para o diagnóstico por casos e os experimentos com redes.
arguments
    modo (1,1) string {mustBeMember(modo,["todos","cbr","redes","reuse"])} = "todos"
end

raiz = fileparts(mfilename('fullpath'));
caminhoAnterior = path;
restaurarCaminho = onCleanup(@() path(caminhoAnterior));
addpath(fullfile(raiz, 'src'));

if modo ~= "cbr" && (isempty(which('feedforwardnet')) || ~license('test', 'Neural_Network_Toolbox'))
    error('Este modo requer Deep Learning Toolbox. O modo "cbr" usa MATLAB base.');
end

base = importar_dados(fullfile(raiz, 'dados', 'motores_referencia.csv'));
teste = importar_dados(fullfile(raiz, 'dados', 'motores_teste.csv'));
destino = fullfile(raiz, 'resultados');
if ~isfolder(destino)
    mkdir(destino);
end

estado = rng;
restaurarEstado = onCleanup(@() rng(estado));
rng(42, 'twister');

switch modo
    case "cbr"
        avaliar_cbr(base, teste, destino);
    case "redes"
        executar_experiencias_rn(base, teste, destino);
    case "reuse"
        demonstrar_adaptacao(base, teste, destino);
    case "todos"
        avaliar_cbr(base, teste, destino);
        executar_experiencias_rn(base, teste, destino);
end
end
