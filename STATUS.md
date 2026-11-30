# Estado do projeto

Atualizado em 29 de novembro de 2026. Este arquivo distingue trabalho executado de trabalho planejado.

## Situação verificada

- **v0.9.1 consolidada.** A revisão editorial do PR #74 foi aprovada e integrada. Os pilotos 22 e 30 foram adotados como referência.
- **v0.10 consolidada.** Os 46 capítulos e dois apêndices foram aprovados. O PR #82 foi integrado em 7e2c6e16c262c3c20879075f9dcb244be0898ca5.
- **v0.10.1 consolidada.** O PR #89 foi integrado em 9bae853896f28caf2c23a077ae2dadb7b892d0ac.
- **v1.0-rc.1 em revisão.** A prova privada mantém os 46 capítulos, dois apêndices e quatro laboratórios. Consulte o [checklist da candidata](REVISAO-v1.0-rc.1.md).
- **Fechamento do PR #94.** Capa aprovada integrada, oito aberturas de parte com a identidade da capa, interfaces dos capítulos 25 e 31 com teste de equivalência, fundamentação regional do IPCC e perguntas do expediente ao autor. Testes R e Playwright aprovados; somente HTML compilado.
- **v1.0-rc.2 em revisão.** Blocos didáticos A e B, Apêndice C e preparação do pacote de reprodução. Consulte [REVISAO-v1.0-rc.2.md](REVISAO-v1.0-rc.2.md).
- **v1.0-rc.3 em revisão.** Fusão de capítulos (46 → 40) e decisões do autor sobre capa e pacote. O pacote completo de reprodução saiu do caminho da 1.0; resta registrar a atribuição dos dados GBIF por *derived dataset*. Consulte [REVISAO-v1.0-rc.3.md](REVISAO-v1.0-rc.3.md).
- **v1.0-rc.4 em revisão.** Práticas sem internet nos caps. 7 e 8, indicações de prática nos caps. 29–31, glossário com 27 termos, verificação automática das práticas dos caps. 9–24 e autoria no expediente, na apresentação e no `CITATION.cff`.
- **Publicação 1.0 pendente.** A versão segue condicionada ao aceite editorial e às decisões de publicação abaixo.

## Orientação editorial e próximos marcos

O autor aprovou três níveis para uma referência acadêmica voltada à graduação, à pós-graduação e a pesquisadores: fundamentação conceitual com diagramas, exemplos matemáticos e simulações controladas; aplicações práticas com preferência por dados reais de aves; aplicações científicas com perguntas ecológicas relevantes, dados reais auditados, metodologia fundamentada e figuras com qualidade de publicação. A simulação da v0.7 permanece como atividade controlada. As 16 presenças CC0 permanecem exploratórias.

- **v0.7.1.** Consulta pública por contagens, reutilização auditada da amostra do GBIF, aplicação integrada, protocolo ODMAP e três figuras autorais. Issues #44–46.
- **v0.8.** Modelagem paleoclimática.
- **v0.9.** Estudos de caso completos.
- **v0.9.1.** Revisão científica e gráfica integral. Issue #47.
- **v1.0.** Publicação após aprovação.

O [projeto editorial](PROJETO-EDITORIAL.md) registra o escopo. Thuiller (2024) orienta a comunicação visual das figuras autorais.

## Limitações científicas

- Para a aplicação paleo, validar paleolitorais com reconstrução independente e avaliar a compatibilidade do Último Interglacial. A cobertura exclusiva de uma fonte climática não resolve a condição terrestre ou a ocupação histórica.

- Para ampliar a inferência do caso integrado, obter instantâneo com DOI e revisão taxonômica individual, confirmar licenças e atribuições antes da publicação, definir um domínio biogeográfico independente das ocorrências de teste, incorporar esforço de amostragem e obter validação externa. A disponibilidade do EBD depende de solicitação.

- Revisar independentemente identificações, localidades e a abrangência taxonômica de *Ramphastos tucanus*. O caso ampliado adota o conceito sensu lato, inclui etiquetas compatíveis no nível de espécie e subespécie e conserva a fila dos registros sinalizados.
- Avaliar sensibilidade à janela temporal, à delimitação de M, às variáveis climáticas e ao esforço de observação. A climatologia 1970–2000 antecede as ocorrências amostradas. Usar validação externa antes de extrair conclusões ecológicas.
- Conferir a interpretação das fontes e a política institucional de citação na avaliação independente. Os metadados das 22 referências foram revistos na v0.3.1.

## Pendências computacionais

- A consulta do Capítulo 6 passou pela API do GBIF. A interface web devolveu HTTP 403 na tentativa automatizada, por isso a conferência visual do roteiro web e a captura ficam para a revisão manual.

- Wallace 2.2.1 restaurou os grupos no RDS e falhou ao recalcular o mapa a partir do RDS reaberto. A repetição via CSV, rasters e scripts passou. A exportação vetorial do polígono exige conferência do CRS.
- Definir autoria e conferir a diagramação de publicação; o PDF de revisão foi gerado por Typst com metadado provisório. Verificar QGIS e a execução pelo botão Run do MaxEnt. A janela gráfica e as opções visíveis foram conferidas com os insumos fictícios. O ajuste Java em lote e o relatório estão validados.
- O repositório é público. A validação HTML é executada para Pull Requests em `.github/workflows/validar.yml`. Cada merge na `main` publica o HTML no GitHub Pages (`.github/workflows/publish.yml`): https://lamen-unifap.github.io/modelagem-nicho-ecologico/
- Completar `CITATION.cff` quando autoria for aprovada; o arquivo atual é provisório e não contém autor.

## Histórico de modelagens executadas

- Fechamento do PR #66. Sensibilidade do cigano ao fundo equatoriano com 30 presenças, mesmas partições e sementes e controle regional com tamanhos pareados. AUC média de 0,482 e 0,465 para clima e clima mais rio no Equador, ante 0,634 e 0,623 no controle regional. O desenho informa sensibilidade ao domínio e não controla esforço.

- Revisão do PR #66. Galo-da-serra com 84 células na coorte ampliada e contraste entre duas hipóteses de M em dez sorteios. Cigano com 30 células no contraste pareado de clima e distância à rede HydroRIVERS. Harpia e tesourinha permanecem como planejamento e diagnóstico, com proteção da harpia e sem inferência de trajetórias.

- v0.9. Contraste exploratório de dois fundos para *Rupicola rupicola* com 18 células idênticas de presença e teste espacial compartilhado. Os casos de harpia, cigano e tesourinha ficaram na avaliação de viabilidade. O caso de tucano integra as saídas aprovadas.

- v0.8: reprodução de 16.423 previsões contemporâneas com diferença máxima zero. Transferência de BIO12/BIO15 para 6 ka e LGM com CCSM4 e MIROC-ESM, preservando RDS e limiares. A comparação usa áreas reais, analisa novidade, clamping, cobertura costeira, dois GCMs e sensibilidade à remoção de etiquetas *cuvieri*.

- v0.7.1: caso ampliado com 389 células em M, das quais 283 de treino, 8 de guarda e 98 de reserva. Modelo de referência L com regularização 2, 4.000 células de fundo e comparação reservada Java/maxnet. O exercício regional anterior com 152 células e LQ/RM 2 permanece separado.

Quatro modelos exploratórios maxnet para *Ramphastos tucanus* com 119 localidades, 10.000 pontos de background e quatro blocos espaciais. O mapa de demonstração usa classe L, regularização 1 e saída cloglog. Detalhes, métricas e limites em `resultados/README.md`.

- v0.6: ajuste linear simples com oito presenças fictícias e, separadamente, com 16 células de presença CC0. Três configurações de complexidade testadas em simulação. MaxEnt Java 3.4.4 executado em lote no cenário fictício. Nenhuma reexecução das 119 localidades históricas.

- v0.7: quatro configurações maxnet no cenário fictício, com ENMeval 2.0.6 e setor leste reservado. Escolha exploratória L com regularização 1. As amostras CC0 e histórica ficaram fora do ajuste.

## Histórico de testes realizados

- Consolidação do livro-texto no PR #74. O teste executou literalmente o bloco de métricas do capítulo 22, com AUC 0,625 e omissão 0,5. A interface de harmonização reproduziu 88 mm no exemplo de razão mensal. A revisão dos capítulos prioritários está registrada na matriz. A revisão integral continua aberta.

- Segunda rodada da v0.9.1. Práticas complementares dos capítulos 29–34, 36 e 38 executadas com R 4.5.3 e bibliotecas de usuário e de site vazias. Prova privada em HTML compilada e testada após extração do ZIP, incluindo âncoras locais. A restauração integral do lockfile em uma biblioteca nova segue pendente.

- v0.9.1. Prova HTML com 46 entradas em cópia sem insumos privados. Testes R dos percursos fictícios v0.5–v0.7 e das atividades autocontidas da v0.9. Inspeção gráfica por folhas de contato e teste responsivo a 390 px. Instalação de pacotes de uma biblioteca vazia e práticas condicionadas permanecem por verificar.

- Fechamento do PR #66. Testes focais conferiram SHA-256 do HydroRIVERS, dos JSON arquivados e da fronteira Natural Earth. Verificaram também igualdade dos fundos dentro de cada par, separação de treino e teste, tamanhos por faixa e execução dos exemplos R.

- Revisão do PR #66. Testes R focais executados sobre as partições e as 80 avaliações de cada contraste e sobre os exemplos dos capítulos. As quatro prévias revisadas foram inspecionadas.

- v0.9. Testes R focais executados sobre a sequência de filtros, a separação do fundo, os denominadores, os hashes locais e os blocos dos cinco capítulos práticos. Compilação HTML concluída com 44 entradas. Playwright verificou navegação, contraste, referências e carregamento de figuras. As quatro prévias e as cinco figuras dos estudos foram inspecionadas na largura de leitura.

- Revisão do PR #58: causas de ausência da ponte mensal, chuva harmonizada, amortecimento de razões e áreas por domínio com ou sem novidade. Os hashes dos rasters e do RDS originais permaneceram idênticos.

- v0.8: verificados os insumos por SHA-256, a reprodução contemporânea, a fórmula de BIO15, a grade real, as máscaras, a soma das classes em km², os limiares, a novidade e o clamping. As quatro figuras foram inspecionadas na prévia reduzida.

- Terceira revisão do PR #48: sensibilidade com exclusões restritas ao treino, inspeção dos flags de estabelecimento, clamping conferido em 865 células SWD e leitura de RDS/GeoTIFF com diferença máxima zero nas 16.423 células. Produtos privados, com manifesto SHA-256 e separação entre treino, guarda e reserva.

- Segunda revisão do PR #48: conferidas 18 páginas do instantâneo e hashes, integridade dos blocos, seleção, equivalência ENMeval/refit e comparação de projeções Java/maxnet. Resultados e três figuras do caso ampliado em diretórios próprios.

- Revisão do PR #48: paginação completa da consulta delimitada (5.244 registros), auditoria de cobertura, conferência da máscara e equivalência do refit com ENMeval, comparação com fundo de mesmo tamanho e inspeção visual das três figuras contextualizadas.

- v0.7.1: executados ENMeval/maxnet, ajuste Java por SWD e atividade de interpretação. O teste em R conferiu contagens, quatro partições por candidato, ausência de sobreposição de células, regra de seleção, concordância entre objetos e tabelas e resolução das figuras. As três figuras foram inspecionadas visualmente após ajuste do espaçamento. Quarto e Playwright validaram 29 páginas HTML, navegação, figuras e contraste.

- Revisão do PR #43: conferência das métricas e grupos por configuração, casos de bloco ausente, inválido e duplicado, checagem da aditividade das áreas projetadas e preservação da AUC e da omissão arquivadas, com o modelo e a grade de sensibilidade já salvos. Compilação somente em HTML.

- v0.7: execução dos blocos publicados sem rede, com casos-limite de métricas, integridade de grupos, ausência de sobreposição de células, exclusão do setor reservado da calibração, reprodução da semente, cortes só de treino, máscara, área e produtos locais. Renderização somente HTML.

- Revisão do PR #35: teste focal da máscara comum, incluindo NA em banda descartada, e diagnóstico do clamping com os RDS existentes nos cenários fictício e CC0. As duas entradas arquivadas tiveram máscaras coincidentes. Nenhum ajuste Java ou maxnet foi repetido.

- v0.6: blocos publicados em R, verificação de faltas de insumo, um sorteio, células, saída tabular/raster, leitura do modelo e GeoTIFF. Compilação e verificação HTML; abertura e configuração visível do MaxEnt conferidas sem novo ajuste.

- Revisão do PR #27: executados em R os blocos afetados com cenário fictício e insumos CC0/WorldClim locais. Foram verificadas a elegibilidade das quatro bandas, a inclusão entre máscaras, a rastreabilidade por linha, a seleção de uma presença por célula, a ausência de um preditor, pontos fora da máscara e a exclusão opcional de células de presença do background. A validação HTML é independente dos testes locais em R.

- v0.5: blocos R dos seis capítulos executados com cenário fictício e com 31 posições CC0 e quatro GeoTIFFs WorldClim locais. Checagens de projeção, máscara, cobertura, sorteio reproduzível e produtos. Quarto e Playwright validaram o HTML. As modelagens antigas foram preservadas.

- Revisão do PR #19: paginação, truncamento e validação de anos testados com respostas fictícias; auditoria testada com duplicatas, incerteza ausente, rejeições, alerta ligado à chave, posição fora do mapa e saída vazia. As consultas arquivadas renderam as mesmas contagens anteriores (31 posições CC0; 353 históricas). A prática do Capítulo 8 foi executada com e sem BIO1. Apenas o HTML foi recompilado.

- v0.4: consulta rgbif (57 chaves em duas páginas) e limpeza com CoordinateCleaner, sf e terra executadas sobre a consulta CC0 e a amostra histórica. O renv confirmou sincronização. Quarto e Playwright validaram o HTML da versão. As exportações finais estão reservadas ao workflow manual.

- Na resposta à revisão do PR #12, o mapa foi redesenhado a partir das 21.875 células do GeoTIFF original. O workflow da v0.3.1 gerava PDF e EPUB para revisão privada. A reprodução exata por leitores depende de autorização e acesso aos insumos congelados.

- v0.3.1: scripts de auditoria e figuras executados com os insumos locais preservados. Quarto 1.11.9 gerou HTML, PDF A4 via Typst e EPUB. Playwright verificou as seis páginas do HTML, com contraste de texto de 13,09:1. As 22 referências usam APA 7. O Capítulo 3 inclui a ficha ODMAP nas três exportações.

Resultados históricos da v0.3:

- Quarto nativo 1.11.9: HTML dos seis arquivos recompilou após a atualização do capítulo 4, usando `--no-clean` porque a remoção de `_book/` falhou no Windows com acesso negado.
- R 4.5.3, Wallace 2.2.1, maxnet 0.1.4 e rJava 1.0.18 carregaram com JDK 17 local; Wallace iniciou em `127.0.0.1:3838`. Interface e fluxo ainda em validação.
- Git 2.54.0, Node.js 24.18.1 e npm 12.0.2 detectados. A pasta inicial não continha `.git`.
- Playwright 1.65.1 e Chrome local: interface inicial e módulos examinados; `npm run verificar:wallace` passou.
- `renv::restore()` terminou e `renv::status()` confirmou a sincronização com o lockfile na biblioteca isolada.
- Consulta no Wallace: 1.000 recebidos, 411 duplicatas removidas, 589 restantes. Auditoria independente da API GBIF: 300 registros; métricas e limites em `dados/metadados/gbif-auditoria-2026-11-24.md`.
- Nova amostra GBIF com filtros documentados: 472 registros recebidos, 427 aprovados pelos filtros, 348 coordenadas distintas, 152 células climáticas ocupadas e 119 localidades após filtragem de 20 km.
- Duas execuções Shiny produziram partições, avaliações e GeoTIFF idênticos. O ajuste em R repetiu as métricas e reproduziu o mapa exportado com diferença máxima de 2,98 × 10⁻⁸.
- `npm run verificar:livro` passou no HTML final. Foram conferidos seis páginas, navegação interna, 16 referências renderizadas e 10 figuras carregadas com texto alternativo. O texto principal tem contraste de 14,42:1.
- O EPUB final incluiu seis arquivos de conteúdo e 10 imagens. A prévia PDF por Typst com `-M 'author:Autoria em definição'` tem 29 páginas A4. A compilação via LaTeX depende de TeX. As compilações no Windows geraram avisos ao limpar arquivos temporários, com os produtos gerados.
- A execução final da automação exportou a previsão GeoTIFF, as curvas ZIP, duas sessões RDS, o código R Markdown, as tabelas e os metadados para `resultados/cap04-local/verificacao-final/`. As saídas de partição, avaliação e previsão coincidiram com as da execução anterior.

## Decisões metodológicas

- *Ramphastos tucanus* é a espécie da execução exploratória. O polígono convexo com buffer de 1 grau é hipótese didática de calibração.
- A avaliação utilizou clamping, mas o módulo Map Prediction aplica `clamp = FALSE` ao gerar o mapa maxnet. O script de verificação e o relatório registram a diferença.
- Preservar dados originais e capturas originais; não publicar rasters grandes no GitHub.

## Decisões do autor e publicação

1. Capa definitiva aprovada pelo autor e integrada no PR #94 (`figuras/capa.png`, arquivo original sem alteração). Versão de impressão A4 a 300 ppp aprovada (`figuras/capa-impressao-a4-300ppp.png`, ampliação por super-resolução). Falta confirmar a autoria e os créditos da ilustração.
2. Autoria e afiliações confirmadas em 29/11/2026: Francisco Diego Barros Barata e Eliane Furtado da Silva, Laboratório Multidisciplinar de Ensino (LAMEN), UNIFAP. Faltam créditos de produção, agradecimentos e citação da edição. Decidir licenças do texto, código e materiais. Registrar direitos de publicação e redistribuição por produto.
3. Autorizar separadamente as provas PDF e EPUB e a publicação. Definir ficha catalográfica, ISBN, DOI e canal de distribuição.

A execução de uma análise térmica exploratória é separada da edição. O protocolo aguarda avaliação e não condiciona o fechamento editorial.

## Política de compilação vigente

O PR de desenvolvimento compila apenas HTML. PDF e EPUB e seus testes permanecem disponíveis via workflow manual para revisão final, publicação 1.0 ou solicitação do autor.

## Fechamento focal da revisão editorial da v0.9.1

A sexta rodada concentrou a revisão nos capítulos 15, 16, 19, 24, 26, 28, 29, 34 e 40. O relatório editorial registra o aprofundamento por capítulo e as decisões pendentes. O exemplo literal de normalização do MaxEnt passou junto dos testes dos pilotos. As duas práticas em GLM do ZIP extraído em diretório novo produziram as saídas esperadas. Os resultados científicos arquivados foram preservados.

O renv restaurou 218 pacotes em biblioteca nova no Windows, com acesso ao CRAN e reaproveitamento de cache. Os testes do percurso extraído passaram. A instalação em outros sistemas ou sem cache permanece por verificar. Os exemplos paleoclimáticos de harmonização e discordância também foram executados com os rasters arquivados.

A diretriz de comunicação visual foi incorporada à v0.9.1. A cobertura dos temas e os recursos interativos selecionados constam do [inventário prioritário](figuras/INVENTARIO-PRIORITARIO-v091.md). A aprovação desta prova e as exportações editoriais finais seguem pendentes.

A sétima rodada acrescentou os esquemas prioritários, o laboratório espacial de limiares e as barras do MaxEnt. As pendências de consolidação interna e de publicação estão separadas no relatório editorial.

## Aplicação v0.10

Foram processados 27 campos climáticos mensais WorldClim 2.1 CMIP6 e reproduzidas 16.423 células contemporâneas com diferença máxima zero. Os 46 capítulos mantêm os caminhos históricos dos casos, agora numerados de 41 a 46. Os rasters e objetos de calibração permanecem locais. A aplicação é condicional ao modelo de precipitação, com três GCMs e sem estimativa de ocupação, risco ou dispersão. A [metodologia e proveniência](dados/metadados/futuro-v010.md) documentam as decisões. A publicação e as licenças finais seguem pendentes.

A prova HTML de 52 páginas passou nos testes locais de navegação e legibilidade. As três novas figuras foram conferidas em desktop e tela estreita. As transições pelo P10 foram verificadas diretamente nos 27 rasters privados. O PR #82 reúne as evidências e aguarda revisão independente.

## Primeira revisão do PR #82

Confirmadas as 27 combinações e os hashes congelados. As máscaras foram comparadas célula a célula e as 22 lacunas em M correspondem à ausência dos doze meses futuros. Acrescentados percentuais sobre a área contemporânea no P10 ou acima, contrastes de BIO12 e BIO15, painel de concordância e atividade em R padrão. O modelo e as previsões arquivadas foram preservados.

## Fechamento editorial v0.10.1

O desenvolvimento científico dos 46 capítulos e apêndices está encerrado. A prova privada reorganiza a orientação ao leitor e os materiais, corrige as remissões afetadas pela Parte VII e mantém os resultados. Consulte o [relatório final](REVISAO-v0.10.1.md) e a [matriz de direitos](dados/metadados/direitos-v0101.md) para as decisões de liberação. A publicação e as exportações ainda dependem de autorização.

A prova HTML local e os quatro roteiros do ZIP extraído passaram. A restauração do renv sem cache permanece pendente por falha de download no bootstrap. A verificação opcional do instantâneo v0.9 encontrou uma pasta histórica incompleta. Os testes das tabelas agregadas passaram sem essa pasta, e a edição não alterou os resultados.

### Complementação do PR #89

Os capítulos 38 e 39 explicitam que BIO12 e BIO15 descrevem adequabilidade associada à precipitação e que temperatura ficou fora do ajuste. A cobertura dos extremos do CMIP6 por três GCMs não foi demonstrada. O protocolo térmico propõe teste separado, autorizado e com P10 próprio. Os exemplos didáticos foram executados por marcadores únicos, inclusive testes por ausência e duplicação. A restauração sem cache e a auditoria opcional do instantâneo histórico v0.9 mantêm os bloqueios documentados.
