# Prática fictícia de avaliação na v0.7

R 4.5.3, ENMeval 2.0.6, maxnet 0.1.4, terra 1.9-50 e sf 1.1-3. A versão de ENMeval já constava no lockfile e a API foi conferida na [documentação oficial](https://jamiemkass.github.io/ENMeval/reference/ENMevaluate.html).

- Insumos gerados em memória em WGS 84, grade de 0,25°, com calor e umidade simulados. Semente 3607. O sorteio de fundo exclui as células de presença por desenho. A comparação aleatória usa semente 3707.
- Quatro blocos internos, cada um com 20 presenças e 60 células de background. Setor leste reservado, com 20 presenças e 60 células de background, excluído da grade de calibração.
- ENMeval com maxnet, L/LQ, regularização 1/2, clamping ligado e AUC avaliada contra o background de cada bloco. Nenhuma presença foi adicionada ao background. Foram exportadas quatro linhas de configuração e 16 de partição.
- Menor omissão interna P10: 0,125. A regra pré-fixada escolheu L com regularização 1, com AUC interna média 0,725. AUC no setor reservado: 0,374. Os dois cortes de treino omitiram 0 de 20 presenças reservadas. As áreas classificadas acima ou no corte foram aproximadamente 2.528.191 e 1.851.187 km² no cenário fictício.
- A comparação de sensibilidade usa os ajustes da mesma análise, sem reexecutá-los. A concordância local não demonstra validade ecológica nem representa intervalo de confiança.

Execute `Rscript tests/verificar_v07.R` na raiz. Defina `V07_SAIDA` para guardar produtos em uma pasta nova sob `dados/processados/cap-v07-*`. O fluxo exporta tabelas CSV, o modelo maxnet escolhido, grade de previsão, mapas binários e camadas de sensibilidade em GeoTIFF, e a configuração em RDS. Não exige RDS anterior, dados reais ou rede. As 16 presenças CC0 e as 119 localidades históricas do Wallace não entraram na análise.
Na revisão do PR #43, a seleção foi conferida usando `cap24-configuracoes.csv`, `cap24-blocos.csv` e `cap24-modelo.rds` arquivados. `tests/verificar_revisao_v07.R` lê os produtos já salvos e usa `V07_ARQUIVO` para localizar o diretório. A sensibilidade foi resumida por região a partir do GeoTIFF existente. O teste focal não recalibra modelos. Os blocos atualizados exportam a auditoria de grupos e distinguem as áreas projetadas e classificadas por setor.
