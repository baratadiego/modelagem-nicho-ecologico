# Estado do projeto

Atualizado em 24 de novembro de 2026. Este arquivo distingue trabalho executado de trabalho planejado.

## Versão atual

0.3, conforme `index.qmd` e `CHANGELOG.md`. Livro em desenvolvimento.

## Capítulos concluídos

Os capítulos permanecem em revisão editorial. O fluxo didático do Capítulo 4 foi executado e seu ajuste foi reproduzido com os arquivos exportados.

## Capítulos aprovados pelo autor

Nenhuma aprovação individual foi documentada. Preservar os textos existentes até orientação explícita do autor.

## Capítulos em desenvolvimento

- Capítulos 1 a 3: rascunhos conceituais com referências, aguardando revisão científica e editorial formal.
- Capítulo 4: consulta, preparação dos dados, quatro modelos e previsão contínua executados no Wallace 2.2.1. Capturas originais e parâmetros documentados para revisão do autor.

## Pendências científicas

- Revisar independentemente identificações, localidades e a abrangência taxonômica de *Ramphastos tucanus*. O exercício usa a chave da espécie no GBIF e exclui táxons descendentes.
- Avaliar sensibilidade à janela temporal, à delimitação de M, às variáveis climáticas e ao esforço de observação. A climatologia 1970–2000 antecede as ocorrências amostradas. Usar validação externa antes de extrair conclusões ecológicas.
- Completar autores, volumes e páginas de entradas bibliográficas abreviadas. Título e DOI das 15 referências iniciais e do artigo WorldClim foram verificados.

## Pendências computacionais

- Wallace 2.2.1 restaurou os grupos no RDS e falhou ao recalcular o mapa a partir do RDS reaberto. A repetição via CSV, rasters e scripts passou. A exportação vetorial do polígono exige conferência do CRS.
- Definir autoria e testar PDF final; uma prévia foi gerada por Typst com metadado temporário. Verificar QGIS e a implementação Java de MaxEnt quando usados.
- Enviar a base v0.3 ao repositório privado após autorização de criação e acesso de escrita. A validação HTML está preparada em `.github/workflows/validar.yml` e será conferida após o primeiro envio. GitHub Pages tem acionamento manual e exige configuração separada.
- Completar `CITATION.cff` quando autoria for aprovada; o arquivo atual é provisório e não contém autor.

## Modelagens executadas

Quatro modelos exploratórios maxnet para *Ramphastos tucanus* com 119 localidades, 10.000 pontos de background e quatro blocos espaciais. O mapa de demonstração usa classe L, regularização 1 e saída cloglog. Detalhes, métricas e limites em `resultados/README.md`.

## Testes realizados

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

## Próximas tarefas

1. Disponibilizar a v0.3 no GitHub privado para avaliação independente.
2. Criar `revisao/v0.3.1` a partir da base enviada e registrar em issue o roteiro de revisão dos capítulos 1 a 4. A revisão editorial aguarda a disponibilização da base.
3. Definir autoria, licença e os termos de disponibilização dos dados e do livro.
