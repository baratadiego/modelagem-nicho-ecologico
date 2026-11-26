# ODMAP e reprodução do caso ampliado

O [plano de análise](plano-caso-ampliado-v071.md) fixa a pergunta, o conceito taxonômico e as decisões anteriores ao ajuste. A execução usou o instantâneo da busca GBIF sem DOI. O [roteiro DWCA](gbif-v071-download.md) e o predicado estão prontos para solicitação autenticada pelo autor.

## Entradas, licenças e versões

- As páginas JSON são verificadas contra `resultados/caso-v071/gbif-paginas.csv`. O arquivo bruto e a fila individual permanecem locais. Atribuições por conjunto em `resultados/caso-v071/gbif-atribuicoes.csv`; os arquivos agregados do estudo não contêm IDs nem coordenadas de ocorrência.
- Clima WorldClim 2.1, 1970–2000, 10 minutos. Leia as condições para redistribuição, uso acadêmico e figuras. Cartografia Natural Earth 1:50 milhões em domínio público. Ecorregiões RESOLVE 2017 com generalização de 0,02° no serviço utilizado; mantenha os insumos vetoriais locais e confira os manifestos nos metadados. [WorldClim](https://www.worldclim.org/about.html) · [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) · [RESOLVE](https://doi.org/10.1093/biosci/bix014)
- R 4.5.3, ENMeval 2.0.6, maxnet 0.1.4, terra e sf com versões completas em `resultados/caso-ampliado-v071/sessao-r.txt`. MaxEnt 3.4.4 e JDK 17.0.21.1+2. O JAR oficial usado no estudo regional é o mesmo do estudo ampliado.
- Sementes 75201 (fundos de treino), 75202 (fundo reservado) e 75211–75215 (réplicas de fundo). Os limiares foram calculados no treino; no maxnet P10 é o quantil tipo 7. Java e maxnet tiveram limiares próprios. As posições na projeção SWD foram conferidas por coordenada; as saídas SWD nunca entram no Git.

## Comandos

Na raiz do projeto, com R e as dependências do repositório, execute:

```powershell
Rscript scripts/R/caso_ampliado_v071.R
powershell -NoProfile -File scripts/MaxEnt/caso-ampliado-v071.ps1 -Java java
Rscript scripts/R/conferir_ampliado_v071.R
Rscript scripts/R/figuras_ampliado_v071.R
```

Defina `V071_ARQUIVO`, `V071_CLIMA`, `V071_AMPLIADO_LOCAL`, `V071_AMPLIADO_RESULTADOS` e `V071_AMPLIADO_FIGURAS` conforme as pastas locais. No Java, os parâmetros `-Dados`, `-Resultados` e `-Jar` permitem indicar os mesmos caminhos. Os padrões gravam em diretórios próprios e preservam o exercício regional. A projeção sobre M usa o modelo de treino escolhido, inclusive no setor reservado, com clamping habilitado. A climatologia e a identidade das células elegíveis são comuns na comparação entre mapas.

O arquivo `auditoria-local.csv` registra motivos de exclusão e a tabela `fila-verificacao-local.csv` auxilia a revisão de registros atípicos. Essa fila agrupa sinais de divergência; verificações de campo, espécimes, listas e fotografias podem demandar contato com publicadores. Em oito células retidas, a distância da coordenada ao país declarado excedeu a incerteza reportada, com distância máxima aproximada de 6,8 km na cartografia generalizada. Conserve essas células como provisórias até conferir a evidência e use limites mais detalhados antes de atribuir erro de localização. Ocorrências fora de M continuam no inventário. O relatório público suprime células isoladas dos mapas de ocorrências por agregação e mostra apenas quadrículas com pelo menos três células retidas.

A comparação do setor reservado é uma avaliação no mesmo instantâneo. Um inventário de esforço de observadores, estabilidade taxonômica, validação externa e compatibilidade com climatologias paleoclimáticas ainda requerem exame. A base constitui uma referência contemporânea preliminar para planejar essas análises.

## Encerramento técnico e entrega privada

Execute `Rscript scripts/R/encerrar_ampliado_v071.R` após a execução de R e Java.
O script verifica os hashes das quatro bandas originais, das páginas GBIF e do
JAR MaxEnt 3.4.4 (`4c856e55412f70c5597b03cf9aaaf27e0782e0921f937262273b68bdcb8fee5e`).
Confere o arquivo de clamping produzido pelo Java e compara a saída do maxnet
com clamping ligado e desligado no mesmo SWD. Nas 865 linhas, nenhuma
implementação alterou o escore por clamping. Isso confirma a comparação neste
recorte. A equivalência dos mecanismos sob extrapolação permanece por testar.

A sensibilidade fixa a configuração, o fundo e todas as ocorrências do teste,
inclusive as sinalizadas. Os cenários são fronteira (distância maior que a
incerteza declarada), transições (Llanos, Cordilheira Real oriental e casos
ambíguos/sem interseção), e toda a fila original. Os grupos se sobrepõem. A
exclusão é um contraste metodológico; somente o ajuste original de treino é
entregue. O inventário completo da revisão anterior informou a formulação de M
e a escolha do setor. O ajuste exclui a reserva, mas a avaliação não é prospectiva.

Os produtos ficam em `.trabalho-local/caso-ampliado-v071/contemporaneo/`, ou
em `V071_CONTEMPORANEO` quando indicado. Conserve-os juntos e confira
`manifesto-contemporaneo.csv` antes do reaproveitamento.

| Produto | Conteúdo |
|:--|:--|
| `modelo-treino-283.rds` | Objeto maxnet L/RM 2 ajustado apenas às 283 presenças de treino e 4.000 células de fundo. |
| `adequabilidade-contemporanea.tif` | Projeção cloglog com clamping em 16.423 células de M. Fora de M, NoData. |
| `clima-em-M.tif` | BIO1, BIO4, BIO12 e BIO15 do WorldClim 2.1, 1970–2000. BIO12 e BIO15 entram no ajuste. |
| `mascara-M.tif` | 1 dentro da máscara comum de quatro bandas; NoData fora. |
| `mascara-zonas.tif` | 1 para treino, 2 para guarda e 3 para reserva; NoData fora. |
| `mascara-treino.tif` | 1 nas 15.112 células ambientais de treino; NoData nas demais. |
| `parametros-contemporaneos.csv` | Identidade do ajuste, CRS EPSG:4326, grade de 10 minutos, versões, limiares e hash do RDS de origem. |

O teste reabriu o modelo e as grades, verificou geometria, cobertura e códigos de
máscara e repetiu a previsão em todas as 16.423 células. A diferença máxima foi
zero. Nenhum ajuste integral foi feito. Os GeoTIFFs climáticos e o RDS permanecem
locais. Apenas os manifestos e diagnósticos agregados entram no repositório.
Para a próxima fase, comece pela harmonização climática, pelo diagnóstico de
novidade e pela sensibilidade ao conceito taxonômico. Esses produtos não
representam mapas de distribuição histórica.
