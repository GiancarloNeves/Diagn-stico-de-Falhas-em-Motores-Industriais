# Diagnóstico de Falhas em Motores Industriais

Experiência em MATLAB para classificar medições de motores em três estados: funcionamento normal, falha elétrica e falha mecânica. O projeto compara o raciocínio baseado em casos (CBR) com redes neuronais feedforward e inclui uma demonstração de estimativa da temperatura.

## Executar

Abre a pasta do projeto no MATLAB. O CBR funciona com MATLAB base. O treino, a avaliação das redes e a estimativa da temperatura requerem Deep Learning Toolbox com a API de redes feedforward clássica.

```matlab
executar_projeto("cbr")    % Comparar pesos e escalas no CBR
executar_projeto("redes")  % Treinar e avaliar os classificadores
executar_projeto("reuse")  % Rever uma estimativa de temperatura
executar_projeto           % Executar CBR e redes sem interação
```

Os resultados são gerados localmente em `resultados/`. As experiências CBR escrevem a comparação de escalas e as previsões por caso. As experiências com redes exportam a tabela de configurações, taxas de acerto globais e por classe, matrizes de confusão em CSV e PNG e os três modelos selecionados na escala normalizada.

## Dados

Os CSV contêm 5.000 registos de referência e 30 de avaliação (13 normais, 10 com falha elétrica e 7 com falha mecânica).

| Grupo | Atributos |
| --- | --- |
| Medições de operação | `temperature`, `vibration`, `rotation_speed`, `voltage`, `current`, `pressure`, `noise_level`, `efficiency`, `load_val`, `torque` |
| Variáveis categóricas | `maintenance_level`, `operating_mode`, `cooling_type`, `sensor_status` |
| Diagnóstico (`class_cat`) | `Normal`, `ElectricalFailure`, `MechanicalFailure` |

O pré-processamento usa a mediana nas medições numéricas e a moda nas categorias em falta. Os diagnósticos em falta na base de treino recebem a classe do caso rotulado mais próximo. As métricas usam casos com diagnóstico disponível no CSV de entrada. A normalização min–max aplica aos dados de avaliação os limites calculados na base de referência ou na partição de treino.

## Métodos e resultados

**Raciocínio baseado em casos.** Para cada medição, o CBR procura os registos mais semelhantes pela distância euclidiana ponderada. A similaridade é calculada por `1 / (1 + distância)`. A classe do caso mais semelhante é a previsão quando a similaridade atinge o limiar de 0,02.

A comparação abaixo foi reproduzida num cálculo independente com os CSV do projeto.

| Pesos | Escala original | Escala normalizada |
| --- | ---: | ---: |
| Uniformes | 29/30 | 30/30 |
| Temperatura e vibração ×2 | 28/30 | 30/30 |
| Temperatura e vibração ×3 | 27/30 | 30/30 |
| Primeiros quatro atributos ×2 | 28/30 | 29/30 |
| Perfil misto | 28/30 | 30/30 |

**Redes neuronais.** O código compara dez configurações únicas, com dez repetições por configuração, variando o número de camadas e neurónios, o algoritmo de treino, a ativação de saída e a proporção de treino, validação e teste. O treino usa o erro quadrático médio como função de perda comum. A média de acerto em validação determina as três primeiras e as três últimas configurações. Estas são retreinadas nas duas escalas e avaliadas nos 30 registos do CSV de teste.

**Estimativa da temperatura.** Uma rede de regressão estima a temperatura a partir da vibração, da velocidade de rotação e da tensão. O modo interativo mostra o valor observado e a estimativa. Uma revisão aceite, com diferença superior a uma unidade, pode ser registada em `resultados/casos_revistos.csv`.

A comparação dos pesos do CBR é exploratória, pois todos os perfis foram avaliados na mesma amostra de 30 casos. As contagens descrevem esta amostra. Uma avaliação para utilização industrial exigiria medições independentes de outros motores e condições de operação.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| [executar_projeto.m](executar_projeto.m) | Entrada para os modos do projeto |
| [dados/motores_referencia.csv](dados/motores_referencia.csv) | Medições de referência |
| [dados/motores_teste.csv](dados/motores_teste.csv) | Medições para avaliação |
| [src/](src/) | Importação, pré-processamento, recuperação de casos, treino e avaliação |
| `resultados/` | Ficheiros gerados durante a execução |

## Créditos

Giancarlo Peixoto e Renato Tavares.
