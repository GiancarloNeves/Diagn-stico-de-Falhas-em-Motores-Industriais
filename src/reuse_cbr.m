function temperatura = reuse_cbr(net, novoCaso)
% Aplica a rede de regressão a uma medição.
entradas = [novoCaso.vibration; novoCaso.rotation_speed; novoCaso.voltage];
temperatura = net(entradas);
end
