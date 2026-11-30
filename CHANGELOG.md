# Histórico

## v1.0-rc.4 em revisão

- Práticas sem internet nos caps. 7 (triagem de doze registros fictícios) e 8 (rarefação em três grades), com testes.
- Caps. 29–31 indicam a prática de transferência com clima fictício para quem não tem os arquivos locais.
- Glossário ampliado de 16 para 27 termos.
- Nova tarefa da verificação automática executa as práticas fictícias dos caps. 9–24 e os testes de equivalência das interfaces.
- `.gitattributes` fixa fim de linha LF; `_freeze/` ignorado.
- Autoria e afiliações: Francisco Diego Barros Barata e Eliane Furtado da Silva, Laboratório Multidisciplinar de Ensino (LAMEN), UNIFAP, com ORCID e Lattes no expediente, na apresentação, no `_quarto.yml` e no `CITATION.cff`.

## v1.0-rc.3 em revisão

- Fusão de seis pares de capítulos curtos: o livro passa de 46 para 40 capítulos, com redirecionamentos dos endereços antigos e remissões renumeradas.
- Expediente informa que a ilustração da capa foi gerada com inteligência artificial. Pacote de reprodução segue a rota em que o leitor baixa as climatologias do provedor.

## v1.0-rc.2 em revisão

- Quadros "E se fosse outra ave?" nos caps. 12, 13, 25 e 30; tabela geral × específico do tucano no cap. 46; nova abertura da Parte VIII.
- Seções sobre algoritmos e consensos (cap. 15) e espaços G e E (cap. 27), com exemplos fictícios testados. Novo Apêndice C com pacotes de R.
- Manifesto, documentação, script e teste do pacote de reprodução, sem montagem nem depósito. Plano de fusão de capítulos curtos, aguardando aprovação.

## v1.0-rc.1

- Interfaces didáticas de classificação por limiar e diagnóstico de novidade, com exemplos R identificados.
- Fundamentação pontual sobre transferência, extrapolação e sazonalidade térmica na Amazônia.
- Expediente, prova HTML privada e checklist de publicação. A capa definitiva, os créditos e as licenças aguardam decisão do autor.
- Fechamento do PR #94. Integrada a capa aprovada pelo autor (PNG original, 1055 × 1491 px, SHA-256 registrado), com texto alternativo e crédito de ilustração conceitual no expediente.
- Criadas aberturas para as oito partes, com fundo creme, título verde-floresta, filete dourado e curvas topográficas vetoriais próprias de baixo contraste. A numeração dos 46 capítulos foi preservada.
- Capítulos 25 e 31 passam a usar apenas interfaces didáticas (`separar_regioes_simulacao`, `calcular_bio12_bio15`, `ler_recorte_mensal`, `harmonizar_precipitacao`, `prever_adequabilidade`). Teste de equivalência com as implementações históricas e tabela de dependências remanescentes em `CONTRIBUTING.md`.
- Acrescentada a avaliação regional do IPCC AR6 sobre temperatura (alta confiança) e precipitação na região de monção sul-americana (baixa confiança). Denominação por extenso do LAMEN retirada até confirmação.
- Acrescentada a capa de impressão A4 a 300 ppp (2480 × 3505 px), ampliada por super-resolução a partir do original aprovado. O HTML continua usando o original.

## 0.10.1 em revisão

- Complementação do PR #89. Explicitados os limites térmicos e a seleção dos GCMs. Acrescentados protocolo exploratório, interfaces didáticas com testes por identificador e quadro de direitos.
- Preparada a prova privada integrada dos 46 capítulos e apêndices, com remissões atualizadas, guia de práticas, inventários e matriz de direitos.
- Ajustadas a continuidade entre paleoclima, clima futuro e o caso do tucano. Os resultados científicos foram preservados.

## 0.10 em revisão

- Revisão do PR #82. Aquisição convencional com manifesto congelado, auditoria espacial das máscaras, mudanças percentuais, painel de concordância 3 × 3 e atividade autocontida.
- Inseridos seis capítulos de clima futuro e renumerados os casos no sumário, com URLs preservadas.
- Reproduzida a previsão contemporânea e executadas 27 transferências CMIP6 do modelo fixo. Incluídos diagnósticos, áreas, figuras, inventários e práticas.

## 0.9.1 em revisão

- Finalizados os esquemas de precipitação, rasters e novidade, aprimorada a redução de escala e acrescentados um laboratório espacial de limiares e barras dinâmicas no MaxEnt. Acabamento focal dos capítulos 19 e 40.

- Incorporada a diretriz de comunicação visual com inventário classificado, diagrama de redução de escala e três laboratórios offline com contas estáticas nos capítulos.

- Aprofundados os nove capítulos prioritários na sexta rodada do PR #74, com derivação de MaxEnt, diagnóstico de complexidade, seleção de modelos, fundamentos da harmonização paleoclimática e síntese dos estudos de caso. Acrescentadas duas figuras conceituais e ampliado o teste de código literal.

- Aplicado o padrão aprovado às sete partes, com transições e orientações de interpretação registradas por capítulo. Atualizados os denominadores de cobertura no P10 e a definição da entropia na transferência. Os ajustes e resultados históricos foram preservados.

- Reestruturados os capítulos-piloto 22 e 30 com exemplos manuais, figuras autorais, blocos R testados e exercícios de interpretação. Preservados os produtos dos estudos aprovados.

- Incorporada a diretriz de livro-texto. Os capítulos prioritários passaram a explicitar o problema, as escolhas do desenho e a interpretação das figuras. O exemplo de métricas usa interfaces didáticas em R e é executado tal como publicado.
- Ajustadas a leitura móvel do capítulo 12 e a apresentação do escopo prático em Wallace, MaxEnt e R.

- Acrescentadas práticas independentes para a transferência paleoclimática e para o contraste entre fundos e preditores, testadas em R com bibliotecas novas. Registradas as dependências transitivas dos fluxos históricos.
- Corrigida a descrição em km² do efeito da harmonização, ampliado o teste de âncoras HTML e atualizadas as informações editoriais sobre a versão aprovada. Preparada prova privada para leitura local.

- Corrigida a versão na capa e na apresentação. Acrescentados guia de atividades, glossário, matriz editorial de 40 capítulos e dois apêndices e inventários de figuras e blocos.
- Esclarecidos o papel da reserva de avaliação e o diagnóstico de suporte na transferência por meio de um diagrama autoral. Mantidos os resultados históricos e adicionados diagnósticos de insumo nas atividades condicionadas.
- Acrescentado retorno explícito no fluxograma inicial e orientação à atividade sobre M. Corrigida a rolagem lateral em HTML móvel, com teste de regressão a 390 px.

## 0.9

- Fechamento do PR #66. Sensibilidade ao recorte equatoriano, controle regional pareado, verificação de hashes, testes de separação das partições, cartografia e distinção de NoData. Esclarecidos os dois ensaios do galo-da-serra e o baixo desempenho na faixa oriental.

- Revisão do PR #66. Auditoria da precisão e de registros omitidos por ausência de incerteza. Novas análises pareadas do galo-da-serra e do cigano, figuras integradas, código de ajuste comentado e denominadores corrigidos. Os capítulos e resultados aprovados do tucano foram preservados.

- Incluídos os capítulos 35 a 40, com investigação integrada do tucano, contraste exploratório de área acessível do galo-da-serra e avaliação de viabilidade de harpia, cigano e tesourinha.
- Registrados o plano anterior à consulta, a triagem do GBIF com hashes, a atribuição dos dados e o protocolo ODMAP. Quatro composições autorais e respectivas prévias foram geradas de resultados rastreáveis.
- Preservados os capítulos 1 a 34 e as modelagens do caso ampliado e paleoclimático. Testados os novos scripts e os exemplos em R. Compilação HTML, verificação de navegação e inspeção das figuras concluídas.

## 0.8

- Revisão do PR #58: causas de ausência de harmonização e sensibilidade a razões mensais, contrastes de área dentro e fora de M, exclusão de novidade e estabilidade nos três cortes. Figura 1 reorganizada, novidade e clamping separados, nova figura de estabilidade e atividades executáveis nos capítulos 29 a 34.

- Capítulos 27 a 34 integram fundamentos, fontes, harmonização, transferência temporal, extrapolação, transições e incerteza.
- Reproduzidas as 16.423 previsões contemporâneas de referência. Transferido o ajuste de 283 presenças a quatro cenários paleoclimáticos com limiares contemporâneos, máscaras por fonte e áreas em km².
- Adicionados protocolo ODMAP, hashes, diagnósticos, testes focais e quatro figuras comparativas com prévias reduzidas. As análises da v0.7.1 permanecem preservadas nos apêndices.

## 0.7.1 em revisão — 25/11/2026

- Encerramento técnico do PR #48: sensibilidade aos registros sinalizados, conferência de clamping, produtos contemporâneos privados com manifesto SHA-256 e ajustes finais nas figuras, incluindo prévia da Figura 2.

- Segunda revisão do PR #48: consolidado o caso principal com 389 células em M, reserva geográfica de 98 células, calibração ENMeval/maxnet, ajuste e avaliação comparável no MaxEnt Java e três novas figuras. A aplicação anterior permanece como exercício regional.

- Revisão do PR #48: busca ampliada do GBIF auditada em separado, roteiro autenticado com DOI, comparação com domínio florestal, diagnósticos de distância e novidade e teste de background com tamanho fixo.
- As três figuras receberam contexto cartográfico da Natural Earth. O caso regional e seus resultados foram preservados.

- Auditadas a disponibilidade, a precisão e a cobertura temporal de registros de *Ramphastos tucanus* no GBIF. A investigação usa a amostra arquivada, com restrições de licença documentadas.
- Integrado aos capítulos 5 a 26 um caso regional com 152 células de presença, validação espacial, ENMeval, comparação entre maxnet e MaxEnt Java e mapas de sensibilidade.
- Publicados para revisão o guia gráfico, três figuras científicas autorais e os resultados agregados acompanhados de scripts e protocolo ODMAP.
- Adicionadas verificações de partições, seleção, sensibilidade e figuras. Os insumos de ocorrência e produtos que contêm coordenadas permanecem locais.

## 0.7 em revisão — 25/11/2026

- Revisão do PR #43: seleção condicionada a quatro blocos válidos, tabelas e mapas com domínio total, área interna e setor reservado, e diagnóstico de novidade ambiental.
- Formalizados os três níveis de conteúdo e o roadmap v0.7.1–v1.0. A implementação da v0.7.1 permanece pendente.

- Capítulos 21 a 26 com avaliação, métricas, partições espaciais, seleção com ENMeval 2.0.6, limiares e sensibilidade.
- Simulação offline com 80 presenças internas e 20 reservadas; comparação L/LQ e regularização 1/2, sem ajustar a amostra CC0 ou reexecutar o Wallace.
- Blocos R testados, mapas e produtos locais documentados. Compilação e testes de publicação exclusivamente em HTML.

## 0.6 em revisão — 25/11/2026

- Revisão do PR #35: comando de lote no livro, conferência e captura da janela gráfica antes do ajuste, máscara de quatro bandas compartilhada entre ASC e predição e interpretação visual do exemplo LQ.
- Acrescentados o diagnóstico espacial de clamping, a localização das maiores diferenças, a explicação de KL e a descrição das escalas das saídas.

- Capítulos 15 a 20: fundamentos de algoritmos e máxima entropia, MaxEnt Java, maxnet em R, classes de funções, regularização, mapas e curvas de resposta.
- Execução real em lote do MaxEnt Java 3.4.4 com insumos fictícios e capturas de seu relatório, além de ajustes maxnet separados nos cenários fictício e CC0.
- Reutilizados os produtos do Capítulo 14, com verificação de células e preditores, testes dos blocos publicados e validação exclusivamente HTML.

## 0.5 em revisão — 25/11/2026

- Revisão do PR #27: máscara visual com quatro bandas válidas, área geodésica das células, auditoria por ocorrência, presenças e background em arquivos separados, diagnóstico espacial agregado e manifesto da execução.
- Acrescentadas instruções de reexecução, interpretação do VIF e testes de casos com valores ausentes, pontos fora da máscara e exclusão de células de presença.

- Capítulos 9 a 14 com fontes ambientais, BIO1–BIO19, processamento de rasters, área acessível, seleção de variáveis e background/pseudoausências.
- Prática em R sem rede com cenário fictício ou reaproveitamento de `retidos.csv` CC0 e quatro GeoTIFFs locais. Figuras, diagnósticos e checagens de geometria produzidos sem ajustar modelos.
- Teste dos blocos publicados em R nas duas entradas e validação HTML dos 14 capítulos. PDF e EPUB continuam sob demanda.

## 0.4 em revisão — 24/11/2026

- Revisão do PR #19: intervalo configurável e indicação de truncamento na consulta; auditoria local por linha, alertas e CSV de posições retidas; tabela e mapa CC0 no texto.
- Capítulo 8 ganhou prática em R com grades de 1° e 2°, gráfico agregado, extração opcional de BIO1 e diagnóstico de autocorrelação em uma variável fictícia.

- Política permanente de compilação HTML no desenvolvimento e nos PRs, com exportações PDF e EPUB em workflow manual.
- Capítulos 5 a 8 sobre fontes de biodiversidade, obtenção de ocorrências, revisão de qualidade e tratamento do viés amostral.
- Consulta CC0 ao GBIF documentada com 57 registros, duas páginas, proveniência e versões. Limpeza em R validada com a consulta nova e com a amostra do Capítulo 4, com contagens e mapas agregados.
- Validação HTML ampliada para os novos capítulos. Revisão independente e exportações finais pendentes.

## 0.3.1 em revisão — 24/11/2026

- Resposta à revisão do PR #12: instruções de preparação em R e RStudio, distinção entre nova consulta e reprodução exata, estudos de aves detalhados, diagramas de nicho e espaços, protocolo de sensibilidade ao background e escala geodésica no mapa existente.
- Verificação das exportações e disponibilização de PDF e EPUB nos artefatos privados do GitHub Actions.

- Capítulos 1–3 ampliados com exemplos ornitológicos, exercícios de interpretação, diagramas e ficha reutilizável ODMAP.
- Capítulo 4 revisado com rastreabilidade da amostra do GBIF, contagens por filtro, diagnóstico taxonômico e temporal e explicações sobre clamping, reprodutibilidade, desempenho e validade ecológica.
- Dez capturas reais anotadas em arquivos separados; gráfico de avaliação e mapa gerados dos resultados preservados da sessão Wallace.
- Bibliografia com 22 referências verificadas e CSL APA 7; tema claro, capa e refinamentos de legibilidade.
- Renderização nativa de HTML, PDF via Typst e EPUB; navegação, figuras e contraste do HTML testados com Playwright.
- Alterações encaminhadas à revisão independente pelas issues #1–11. A publicação e o merge dependem da aprovação do autor.


## 0.2
- Reforço de citações nos capítulos 1–3; 11 novas referências.
- Política editorial de citações e esclarecimentos conceituais.
- Prévia HTML independente; compilação Quarto ainda não testada.

## 0.3
- Capítulo 4: roteiro exploratório no Wallace 2.x, fundamentado na documentação oficial.
- Tema claro explícito; atividade sem resultados inventados. Execução do Wallace ainda pendente.

## Em desenvolvimento — 24/11/2026
- Criados `AGENTS.md`, `STATUS.md`, `CONTRIBUTING.md`, `CITATION.cff` provisório e a estrutura solicitada de scripts, dados, figuras, capturas, exercícios, testes, resultados e anexos, preservando os capítulos existentes.
- Inicializado repositório Git local; configurados `renv.lock` e ativação do `renv`. Registrados Playwright e seu lockfile npm.
- Compilado o HTML com Quarto 1.11.9; Wallace 2.2.1 executado localmente com R 4.5.3 e JDK 17. Interface verificada em Chrome/Playwright, com capturas originais.
- Consulta GBIF real no Wallace: 1.000 registros recebidos, 411 duplicatas removidas, 589 restantes em 24/11/2026. Auditoria exploratória separada de 300 registros da API GBIF documentada em `dados/metadados/`.
- Capítulo 4 atualizado com controles da interface e capturas reais. Documentados os filtros e a proveniência da amostra de trabalho usada no Wallace.
- Executados quatro modelos maxnet, avaliação em quatro blocos e previsão contínua para `fc.L_rm.1`. Exportados dados locais, tabelas, GeoTIFF, curvas, sessões RDS, metadados e código. Verificada a repetição com Playwright e com R.
- Documentadas as limitações de CRS na exportação vetorial, da reabertura do RDS para recalcular o mapa e do clamping no módulo de previsão.
- HTML recompilado após as alterações; verificação automatizada de páginas, links, referências e contraste passou. Auditoria bibliográfica preliminar documentada em `dados/metadados/`.
- HTML final com 16 referências e 10 capturas, EPUB com as mesmas 10 imagens e prévia PDF de 29 páginas via Typst com metadado temporário de autoria. O PDF editorial final depende da definição de autoria.
- Preparados o fluxo privado de colaboração, o modelo de pull request e a validação do HTML em GitHub Actions. O deploy por Pages passou a exigir acionamento manual e autorização de publicação.
