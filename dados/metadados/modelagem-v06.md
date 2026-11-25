# Execuções exploratórias da versão 0.6

As práticas usaram R 4.5.3, maxnet 0.1.4 e terra 1.9-50. Os ajustes R usaram termos lineares, multiplicador de regularização 1, formato cloglog, clamping ligado e sem inclusão automática de presenças no background. As duas bandas foram BIO1 e BIO15. O sorteio uniforme de 150 células com semente 531 foi recuperado sem alterações do Capítulo 14.

| Cenário | Entrada do Capítulo 14 | Evidência |
|:--|:--|:--|
| Fictício | `dados/processados/cap-v05-v06-ficticio`, gerado uma vez pelos blocos do Capítulo 14, sem rede | Oito presenças. Ajuste maxnet constante (cloglog ≈ 0,6321). |
| CC0 | `dados/processados/cap-v05-revisao27-final`, já validado, ver [proveniência](ambiente-v05.md) | 16 presenças por célula. BIO1 ativo. Clamping ligado: 0,32473–0,81476; diferença máxima com clamping desligado: 0,00633. |
| Histórico | 119 localidades do caso Wallace do Capítulo 4 | Resultados existentes, fora dos ajustes da v0.6. |

Os três ajustes de complexidade usam outra simulação, explicitamente fictícia, sobre a mesma grade e background. Sorteiam vinte presenças próximas à mediana de BIO1 (semente 670). LQ com multiplicador 1 reteve dois termos. As duas outras configurações ficaram constantes.

## MaxEnt Java 3.4.4

O ZIP indicado pelo AMNH retornou HTTP 403 neste ambiente. O JAR foi obtido do [arquivo oficial da tag v3.4.4](https://github.com/mrmaxent/Maxent/tree/v3.4.4/ArchivedReleases/3.4.4), sob licença MIT, e executado com Temurin 17.0.21.1. SHA-256 do JAR: `4c856e55412f70c5597b03cf9aaaf27e0782e0921f937262273b68bdcb8fee5e`. O binário permanece em pasta local ignorada.

Reprodução em PowerShell, após gerar `amostras.csv` e os ASCII Grids do Capítulo 17. Ajuste o caminho do JAR e use uma pasta nova:

```powershell
$entrada = "dados/processados/cap-v06-ficticio-final/java"
$destino = "$entrada/nova-execucao"
New-Item -ItemType Directory $destino
java -jar .tools/maxent-amnh-3.4.4/maxent.jar autorun=true visible=false "samplesfile=$entrada/amostras.csv" "environmentallayers=$entrada/grades" "outputdirectory=$destino" linear=true quadratic=false product=false hinge=false threshold=false autofeature=false betamultiplier=1 outputformat=cloglog outputfiletype=asc randomtestpoints=0 replicates=1 maximumbackground=150 addsamplestobackground=false randomseed=false responsecurves=false
```

O log, `maxentResults.csv` e a grade ASC ficaram locais. Foram usadas oito presenças fictícias e 150 células selecionadas pelo Java. Convergência em 20 iterações, ganho regularizado 0, AUC de treino 0,5. A versão executada foi em lote. As capturas do relatório autêntico renderizado foram guardadas em `screenshots/originais/cap17/`. As versões com identificação editorial estão em `screenshots/anotadas/cap17/`. Na revisão do PR #35 foi conferido e capturado o carregamento dos insumos e das opções visíveis na janela gráfica. O botão Run não foi acionado. A captura nativa original e a versão anotada foram guardadas separadamente.

## Verificar a prática

`Rscript tests/verificar_v06.R` executa os blocos publicados. Para CC0, configure `V06_INSUMOS` como descrito no Capítulo 17. O teste verifica sorteio, células, falha com insumo insuficiente, coerência por célula, reinício do modelo gravado e geometria e valores do GeoTIFF. O HTML é validado separadamente. Os produtos locais contêm preditores e coordenadas e ficam em caminho protegido pelo `.gitignore`.
