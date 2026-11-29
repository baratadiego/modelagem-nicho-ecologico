# Projeto editorial

Escopo: fundamentos multitaxonômicos, exemplos exclusivamente de aves; passado, presente e futuro na primeira edição; sem Moodle. A obra deverá ter rigor científico e qualidade visual de uma referência acadêmica para graduação, pós-graduação e pesquisadores. Usar português brasileiro e nomes científicos em itálico. Explicar conceitos, parâmetros, resultados e interpretações de forma progressiva. Identificar exemplos fictícios, registrar versões e licenças e proteger coordenadas sensíveis.

## Níveis de conteúdo

A obra é um livro-texto acadêmico para graduação, pós-graduação, docência e pesquisa. Quando pertinente, a investigação sobre *Ramphastos tucanus* liga pergunta, registros, disponibilidade ambiental, calibração, avaliação e transferência. Os outros casos mostram como o desenho muda com a pergunta.

A leitura articula três níveis: percurso conceitual, aplicação metodológica e computacional e aprofundamento científico e matemático. A abertura deve criar uma necessidade para o conceito. Figuras e exemplos ajudam a formular e interpretar uma decisão. Código entra depois da explicação do que será calculado e de como julgar a saída. As atividades devem pedir justificativas e a conclusão deve preparar a próxima decisão, com ritmo e estrutura adaptados a cada capítulo.

Verifique correção, profundidade, fluidez, ritmo, carga cognitiva, fontes, integração entre texto e figuras, continuidade, qualidade das atividades e reprodutibilidade. Registre intervenções concretas por capítulo. Versões, PRs, hashes e caminhos privados pertencem à documentação de proveniência. A compilação executa somente verificações leves. Preserve implementações e resultados históricos.

O encadeamento entre desenho, avaliação e transferência tem como referência [Habitat Suitability and Distribution Models](https://doi.org/10.1017/9781139028271). A ligação entre processos ecológicos e distribuição orienta a leitura de [Ecological Niches and Geographic Distributions](https://press.princeton.edu/books/paperback/9780691136882/ecological-niches-and-geographic-distributions) e [Ecology: From Individuals to Ecosystems](https://www.wiley.com/en-us/shop/general-introductory-life-sciences/ecology-from-individuals-to-ecosystems-5th-edition-p-9781119279310). Instruções computacionais devem situar entradas, saídas e procedimentos no projeto, conforme [R for Data Science](https://r4ds.hadley.nz/). Figuras autorais devem comunicar uma pergunta e orientar a leitura da evidência, conforme a referência editorial de [Thuiller](https://doi.org/10.1016/j.cub.2024.02.018).

1. **Fundamentação conceitual.** Definições, pressupostos, diagramas autorais, exemplos matemáticos e simulações controladas com finalidade didática explícita. A simulação da v0.7 permanece como laboratório para demonstrar seleção, transferência e comportamento de métricas.
2. **Aplicações práticas.** Procedimentos reprodutíveis com dados reais de aves sempre que adequados. Oferecer código modificável, entradas rastreáveis, verificação das saídas e exercícios de interpretação. Identificar exemplos fictícios quando necessários para isolar um mecanismo ou permitir execução offline.
3. **Aplicações científicas.** Perguntas ecológicas relevantes, dados reais auditados, justificativas de escala e desenho, distinção entre seleção interna e avaliação independente, limitações verificáveis e figuras com qualidade de publicação. Manter exemplos históricos identificados e respeitar os termos de acesso e redistribuição.

## Comunicação visual

O primer *Ecological niche modelling*, de Wilfried Thuiller (2024), é uma referência de comunicação científica para a relação entre pressupostos ecológicos, etapas analíticas e interpretação. As figuras do livro serão autorais, com dados, conteúdo e composição próprios. [Thuiller, Current Biology](https://doi.org/10.1016/j.cub.2024.02.018)

A v0.7.1 aplica os três níveis com o estudo regional e o caso ampliado de *Ramphastos tucanus*. Os capítulos 5 a 26 incluem percursos temáticos para o mesmo estudo, com interpretação e atividades. O caso regional adota avaliação interna e o ampliado acrescenta um setor reservado. A v0.8 reutiliza o ajuste contemporâneo na transferência temporal. A composição, a cartografia, a acessibilidade e a revisão visual seguem o [guia gráfico científico](figuras/GUIA-GRAFICO.md).

O guia adotado desde a v0.7.1 especifica painéis identificados por A/B/C, tipografia consistente, paletas acessíveis e escalas comparáveis, com explicação para diferenças necessárias. Mapas devem trazer CRS, unidades, escala quando pertinente, área de referência e contexto ecológico. Cada figura deve informar a pergunta, a origem dos dados, unidades, o que a cor representa e como ler incerteza, máscara e ausência de previsão. Incluir legendas e texto alternativo. Usar vetores para diagramas e gráficos quando apropriado e raster de alta resolução para superfícies ou outras imagens que o exijam. Gerar figuras de resultados por scripts versionados. Capturas autênticas orientam o uso de software. Figuras científicas apresentam a evidência e sua interpretação.

## Roadmap aprovado

| Versão | Entrega |
|:--|:--|
| v0.7.1 | Consolidar e auditar bases reais e um caso integrado pelos capítulos 5 a 26 antes da paleomodelagem. Priorizar *Ramphastos tucanus* se a taxonomia, a cobertura e o desenho o permitirem. Avaliar alternativas, esforço, incerteza, licenças e rastreabilidade. Considerar GBIF com DOI e eBird conforme seus termos. Documentar M, climatologia, variáveis, partições, seleção, limiares e sensibilidade. Formalizar o guia e prototipar figuras de ocorrências/partições, adequabilidade/curvas e sensibilidade. Issues #44–46. |
| v0.8 | Modelagem paleoclimática, após o caso real auditado, com compatibilidade de preditores, novidade ambiental e incerteza de transferência. |
| v0.9 | Estudos de caso com perguntas, desenho e resultados rastreáveis. Cada caso ensina um problema distinto. A triagem anterior ao ajuste estabelece se a amostra, a resolução dos preditores e o esforço permitem responder à pergunta. Quando o desenho for inviável, apresentar evidência da triagem e condições para retomada, com proteção das localidades sensíveis. |
| v0.9.1 | Revisão científica e gráfica integral com o guia v0.7.1. Conferir referências, limitações, licenças, autoria, acessibilidade e HTML, PDF e EPUB na revisão final autorizada. Preparar a lista de publicação. Issue #47. |
| v0.10 | Transferência para climas futuros com CMIP6, avaliação de suporte, transições espaciais e interpretação para conservação. Seis capítulos novos antes dos estudos de caso. Issues #75–81. |
| v0.10.1 | Fechamento dos 46 capítulos e apêndices, prova privada, materiais, créditos, revisão e checklist de publicação. Issues #83–88. |
| v1.0 | Publicação após aprovação científica, gráfica e editorial do autor. |

O [relatório editorial da v0.9.1](REVISAO-v0.9.1.md) concentra a matriz dos capítulos, a situação da reprodutibilidade e os bloqueios de publicação. A preparação editorial usa o HTML como prova inicial. A geração de provas em PDF e EPUB depende de autorização explícita.

As 16 presenças CC0 permanecem um exemplo exploratório. A base principal deverá ser adequada à pergunta e à cobertura necessária, sem meta arbitrária de tamanho ou ampliação artificial dessa amostra. Receitas de obtenção devem registrar versões, hashes e limites de consultas dinâmicas. A formalização do roadmap encerra a revisão da v0.7. A implementação dos marcos seguintes aguarda aprovação.

## Roteiro proposto (em revisão)

1. Primeiros passos: introdução; nicho e BAM; planejamento; primeira atividade exploratória em Wallace.
2. Dados: taxonomia, GBIF/eBird, limpeza, viés, área M, preditores, background.
3. Modelagem: Wallace, MaxEnt, R/maxnet, ENMeval, validação espacial, métricas e seleção.
4. Passado e presente: climatologias compatíveis, transferência temporal, LGM, Holoceno Médio, Último Interglacial quando disponível, extrapolação e incertezas.
5. Resultados: mapas, limiares, áreas, estabilidade, refúgios hipotéticos e interpretação.
6. Aplicações em aves: florestais, endêmicas, ameaçadas, migratórias e especialistas.
7. Comunicação: ODMAP, dados e código, relatório, glossário.

Espécie candidata principal: Ramphastos tucanus, sujeita à auditoria de dados. Não usar exemplos reais sem rastreabilidade. Os tutoriais deverão indicar versões e ser executados antes de serem considerados completos. PDF, EPUB e Zenodo em etapas posteriores.

## Modelo de capítulo
Problema inicial; objetivos; conceito; procedimento; resultado esperado; interpretação; cuidados; atividade; aprofundamento e referências, conforme necessário.

## Política de citações
Usar autor-data via Pandoc/Quarto e BibTeX. Citar definições, recomendações, pressupostos, fatos ecológicos e limitações junto ao trecho pertinente; priorizar literatura original e revisões especializadas. Não exigir citações para instruções simples ou exemplos explicitamente fictícios. Verificar DOI e pertinência; completar metadados antes da edição definitiva.

## Revisão da versão 0.3.1

A base técnica v0.3 segue para avaliação independente no GitHub privado. A etapa seguinte consolida os capítulos 1 a 4, incluindo revisão científica, recursos didáticos, metadados bibliográficos e diagramação. O desenvolvimento dos capítulos 5 a 8 fica para depois dessa consolidação. Registre as decisões em issues e pull requests vinculados.

A proposta editorial 0.3.1 usa citações APA 7, tema claro, capa provisória e diagramas com texto alternativo. Os títulos das caixas indicam o objetivo didático. A composição HTML aceita Source Sans 3, Source Serif 4 e JetBrains Mono quando instaladas e declara famílias alternativas para navegação offline. As versões impressa e digital preservam título, figuras, legendas e bibliografia. A autoria e a licença serão decididas pelo autor.

## Compilação econômica

A prévia de desenvolvimento e a validação normal de pull requests usam HTML. PDF e EPUB ficam para revisão editorial final, publicação 1.0 ou solicitação explícita do autor, via workflow manual de exportação. Roteiros e resultados previamente validados são reaproveitados.

## Diretriz de comunicação visual da v0.9.1

A revisão gráfica parte do [inventário prioritário](figuras/INVENTARIO-PRIORITARIO-v091.md). Figuras existentes, tabelas e exercícios sustentam a decisão de preservar, complementar ou criar uma representação. Laboratórios conceituais curtos podem complementar o HTML quando variar os parâmetros ajuda a interpretar o método. As contas resolvidas ficam no corpo do capítulo para leitura offline, sem JavaScript e nas edições de fluxo estático.

A prova v0.10.1 mantém a capa e a folha de rosto como propostas. O [relatório de fechamento](REVISAO-v0.10.1.md) separa aceite editorial, decisões autorais, direitos e a exportação final. A versão de publicação será definida somente após a aprovação da obra e das permissões por produto.
