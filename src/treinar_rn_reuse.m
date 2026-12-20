function net = treinar_rn_reuse(dados)
% Estima temperatura com vibração, rotação e tensão.
entradas = [dados.vibration dados.rotation_speed dados.voltage]';
alvo = dados.temperature';
net = fitnet(10);
net.divideParam.trainRatio = 0.70;
net.divideParam.valRatio = 0.15;
net.divideParam.testRatio = 0.15;
net.trainParam.showWindow = false;
net = train(net, entradas, alvo);
end
