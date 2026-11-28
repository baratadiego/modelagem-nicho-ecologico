# Relatório de revisão editorial da v0.9.1

## Capítulos-piloto para aprovação do autor

| Decisão editorial | Capítulo 22 · métricas | Capítulo 30 · transferência |
|:--|:--|:--|
| Problema de partida | Uma busca de campo exige ordenar localidades, estimar probabilidades ou selecionar áreas. Cada decisão tem uma métrica e um denominador. | A distribuição da chuva pode mudar mesmo com a função fixa. A pergunta biogeográfica motiva separar adequabilidade, acesso e ocupação. |
| Sequência | Pares e ROC à mão, limiar e erros de classificação, probabilidades e Brier, seleção por AICc, aplicação em R e interpretação do tucano. | Hipótese ecológica, seleção contemporânea, equação e exemplo mental, harmonização e suporte, leitura de produtos arquivados e exercício. |
| Figuras | ROC autoral reproduz os escores e o empate do exemplo. Os eixos rotulam presença e fundo. | Diagrama de transferência preservado. Barras autorais comparam a discordância no P10 em domínio comum, com denominador declarado. |
| Teste leve | O bloco publicado calcula AUC, omissão, TSS, Brier e AICc. O teste reconstrói a ROC a partir dos escores e confere a paridade da área. | O bloco publicado aplica cloglog a valores fictícios, usa o P10 arquivado e calcula a discordância com os CSVs já aprovados. |
| Passagens mantidas | AUC não mede calibração probabilística. Comparações com fundo e ausências têm interpretações diferentes. O teste espacial continua necessário. | Mantidos a configuração, o limiar, a janela e os resultados aprovados. Proveniência e trilha de custódia remetidas ao protocolo. A prática GLM continua explicitamente simulada. |

As novas entradas bibliográficas apoiam as definições de TSS e do escore probabilístico. As fontes sobre AUC, MaxEnt, limiares e novidade sustentam as restrições dos exemplos. [Allouche et al.](https://doi.org/10.1111/j.1365-2664.2006.01214.x) · [Brier](https://journals.ametsoc.org/view/journals/mwre/78/1/1520-0493_1950_078_0001_vofeit_2_0_co_2.xml) · [Warren e Seifert](https://doi.org/10.1890/10-1171.1) · [Owens et al.](https://doi.org/10.1016/j.ecolmodel.2013.04.011)

Os capítulos 22 e 30 são propostas de padrão editorial. A expansão às demais unidades depende do aceite do autor.

## Consolidação do livro-texto

Na quarta rodada, o capítulo 10 passou a explicar a hipótese temporal implícita na extração de normais. O capítulo 22 liga cálculo, denominador e leitura das métricas, com teste que executa seu bloco literal. O capítulo 30 explicita o alcance do modelo de chuva e a seleção anterior à transferência. O capítulo 40 compara os fundos do cigano com os valores dos dois domínios. A apresentação agora descreve o escopo prático entregue em Wallace, MaxEnt e R. Os resultados arquivados e as implementações históricas foram preservados.

O log remoto da revisão anterior identificou 4 px de rolagem lateral no capítulo 12 a 390 px. A correção limita a largura de figuras, seções e blocos de código em telas estreitas, mantendo o teste existente.

No capítulo 18, o contraste com o clima disponível passa a motivar o fundo. O capítulo 26 usa um exemplo numérico para distinguir média, variação e classe. Os capítulos 28 e 29 encadeiam a escolha dos campos e a harmonização com uma interface estável. Nos capítulos 32 e 34, a orientação começa no painel de localização de M e separa novidade, lacuna de previsão, diferença contínua e discordância de classe. A revisão de ritmo, fontes e integração visual de todas as unidades continua aberta.

Base aprovada: `060b4c5`. A matriz identifica a passagem a conferir, o tratamento editorial e o limite científico que a edição deve manter. A revisão não recalibrou os modelos históricos. Os inventários registram blocos, figuras e metadados separados.

## Matriz por capítulo

| Unidade | Evidência temática | Correção ou limite a conferir em revisão independente |
|:--|:--|:--|
| 01 | Fluxograma e distinção entre adequabilidade e ocupação | Manter a decisão de retorno ao desenho diante de avaliação fraca. Conferir escala do fluxograma na prova. |
| 02 | Nicho fundamental e realizado, espaços e BAM | Manter a interseção como esquema geográfico de condições e acessibilidade. Elipses e círculos são esquemáticos. |
| 03 | Ficha de planejamento e ODMAP | Garantir que o período, a unidade amostral e os critérios de exclusão sejam declarados antes da calibração. |
| 04 | Roteiro Wallace e caso histórico | Conferir versão 2.2.1, clamping e restauração parcial descrita. Reprodução exata depende do arquivo histórico. |
| 05 | Plataformas e evidência de ocorrência | Não combinar licença de dado, mídia e condições de acesso. Conferir documentação antes de reutilização. |
| 06 | Consulta e download autenticado | Distinguir resultado dinâmico do instantâneo com DOI. O roteiro pela interface depende de checagem manual. |
| 07 | Triagem taxonômica e duplicação | Coordenadas e nomes aceitos são verificações diferentes. Conservar a trilha de exclusões e avisos. |
| 08 | Agregação e viés de observação | Filtragem espacial pode mudar a amostra. Não a equiparar à correção do esforço. |
| 09 | Duas entradas no percurso ambiental | Roteiro limpo prioriza a prática fictícia e pasta nova. Insumos reais autorizados são opcionais. |
| 10 | BIOs e extração | Verificar unidade, escala do produto e ordem dos preditores. |
| 11 | Alinhamento, recorte e máscara | Verificar método de reamostragem, origem e área válida. Máscara vazia é condição de erro. |
| 12 | Duas hipóteses de M | O ganho de área em um recorte é geométrico, não evidência de dispersão. |
| 13 | Correlação e VIF | Diagnóstico condicionado ao domínio e ao fundo de cálculo. Sem limiar universal. |
| 14 | Fundo uniforme e ponderado | Fundo referencia disponibilidade. Ponderação por proxy tem pressupostos distintos de probabilidade de detecção. |
| 15 | Contrastes entre algoritmos | Preservar cenário fictício e separação entre ajuste, teste e interpretação. |
| 16 | Contraste numérico do MaxEnt | Escalas de saída e background afetam a interpretação. O exercício não estima ocupação. |
| 17 | MaxEnt Java, SWD e capturas | Priorizar versão arquivada e insumos simulados. Teste da interface de execução direta permanece específico. |
| 18 | Ajuste com maxnet | Arquivo RDS depende do ambiente. Conferir preditores e regularização antes de comparar com Java. |
| 19 | Classes de funções e regularização | Preservar o desenho comparável. Complexidade nominal difere de coeficientes ativos. |
| 20 | Projeções e curvas condicionais | Manter a diferença entre curvas condicionais e efeitos causais. |
| 21 | Partições internas e reserva | Acrescentado o efeito de reutilizar a reserva para seleção. |
| 22 | AUC, omissão e outras métricas | AUC depende da referência. Comparações entre desenhos diferentes precisam declarar os denominadores. |
| 23 | Validação espacial | Uma faixa retida testa transferência naquele recorte. Distância espacial não garante independência de fonte. |
| 24 | ENMeval e escolha | Conservar critério de seleção definido e reserva sem ajuste. |
| 25 | P10 e mapa binário | Estimar limiar em treino. Informar sua dependência da amostra e sua finalidade. |
| 26 | Incerteza e novidade | Distinguir variação entre configurações da imprecisão observacional e do suporte ambiental. |
| 27 | Pressupostos da transferência temporal | Clima, dispersão e interações mudam. Mapas passados não documentam ocupação histórica. |
| 28 | Bases, modelos e períodos | Preservar a limitação do Último Interglacial. Comparar versões e composição das variáveis antes de transferir. |
| 29 | Harmonização de BIO12/BIO15 | Manter ponte mensal e critérios de denominador e plausibilidade. |
| 30 | Função fixa e previsão em outro clima | Inserido diagrama autoral com diagnóstico de suporte e vínculo para o capítulo 31. |
| 31 | Novidade e clamping | A comparação com e sem clamping não elimina extrapolação por combinações ambientais novas. |
| 32 | Adequabilidade e extensão | Áreas reais em km² e domínios comparáveis. Manter costa não resolvida como limitação. |
| 33 | Estabilidade e refúgios | Diferenciar concordância entre cortes de persistência demográfica. |
| 34 | Incerteza entre reconstruções | Concordância entre os dois modelos climáticos não esgota a incerteza. |
| 35 | Integração de produtos do tucano | Conservar resultados, limiares e distinção entre reserva contemporânea e transferência temporal. |
| 36 | Galo-da-serra, 18 e 84 células | Preservar os dois desenhos e a baixa discriminação oriental. Prática de ajuste usa RDS local. |
| 37 | Harpia, diagnóstico agregado | Planejamento. Não divulgar coordenadas. Não estender a inferência para reprodução. |
| 38 | Cigano, fundos regional e equatoriano | Sensibilidade ao domínio de observação. Distância fluvial não identifica mecanismo causal nem esforço. |
| 39 | Tesourinha, calendário de registros | Planejamento. As frações descrevem datas do índice, sem inferência de trajetórias. |
| 40 | Síntese dos desenhos | Preservar contraste metodológico em lugar de ranking entre espécies pela AUC. |
| A | Tucano ampliado, treino de 283 células | Manter conceito amplo, 4.000 células de fundo e limites de validação externa. |
| B | Estudo regional do tucano | Distinguir 152 células e subconjunto de localidades do Wallace. Preservar resultado histórico. |

## Pendências de liberação para o autor

- Decidir autoria, afiliação formal, créditos, agradecimentos e licença da obra, do código e das figuras. Completar `CITATION.cff` somente com autoria aprovada. A capa atual permanece em prova e depende de aceite do autor.
- Confirmar autorização para os derivados e atribuição dos dados por conjunto. Solicitar um download autenticado do GBIF se a edição incluir novo conjunto de ocorrências. Guardar credenciais fora do Git e usar o DOI novo apenas para aquela consulta.
- Validar os insumos permitidos para as atividades condicionadas. Disponibilizar rotas públicas de execução para as práticas consideradas centrais pelo autor. O pacote histórico não deve ser descrito como integralmente reproduzível se faltar acesso ao instantâneo.
- Aprovar eventual prova em PDF e EPUB. Na revisão por formato, conferir paginação, tabelas, escalas, fontes, equações, acessibilidade, navegação, metadados e funcionamento offline.
- Antes da publicação, definir política de catalogação, ISBN e DOI. Planejar implantação manual de GitHub Pages a partir de versão autorizada e, separadamente, depósito em Zenodo dos arquivos autorizados com metadados aprovados. A v0.9.1 é uma candidata editorial interna.

## Licenciamento e atribuição

| Insumo | Condição de uso e liberação |
|:--|:--|
| Ocorrências GBIF | Aplicar CC0, CC BY ou CC BY-NC por conjunto, com atribuição e proteção de localidades sensíveis. Usar DOI somente do download correspondente. Conferir atribuições nos protocolos. [GBIF](https://www.gbif.org/terms) |
| WorldClim atual e legado | A licença geral prevê uso acadêmico e não comercial e exige permissão para redistribuir dados. Ela permite mapas em artigos acadêmicos. Para esta edição, conferir o regime do produto e da versão e a extensão da autorização ao formato de livro e a eventuais GeoTIFFs. [WorldClim](https://www.worldclim.org/about.html) |
| Campos paleoclimáticos e GCMs | Conferir separadamente WorldClim legado, PaleoClim, CHELSA e condições dos GCMs e versões realmente usados. A atribuição está no protocolo v0.8. Os arquivos climáticos brutos ficam fora da distribuição. |
| HydroRIVERS | Conferir termos HydroSHEDS de atribuição e redistribuição antes da publicação de mapas derivados. O ZIP regional fica local, com hash no protocolo da v0.9. [HydroRIVERS](https://www.hydrosheds.org/products/hydrorivers) |
| Natural Earth | Cartografia de domínio público. Manter identificação de fonte, versão e escala. [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) |
| RESOLVE Ecoregions 2017 | Registrar provedores, versão e CC BY 4.0. Conferir atributos e condições do arquivo efetivamente empregado. [Catálogo](https://developers.google.com/earth-engine/datasets/catalog/RESOLVE_ECOREGIONS_2017) |
| Capturas, diagramas, texto e código | A versão editorial inclui capturas de execuções reais e composições autorais. Confirmar direitos de interface, dados visíveis e termos de redistribuição para cada produto. |

## Bibliografia e inventários

A [auditoria de metadados](dados/metadados/auditoria-bibliografica-v091.csv) registra o retorno do Crossref para 49 entradas e a conferência em catálogo ou periódico para Elton e Thuiller. O resultado automatizado confirma o registro associado ao DOI. A verificação editorial corrige a notação isotópica do título de Lisiecki e Raymo e acrescenta o DOI da digitalização de Elton, identificado pelo catálogo BHL. A leitura de pertinência científica foi focal nas passagens da matriz; a auditoria não substitui a releitura integral das fontes primárias.

O [inventário de atividades](dados/metadados/atividades-v091.csv) e o [inventário gráfico](dados/metadados/figuras-v091.csv) registram 47 blocos e 56 aparições de figuras nos capítulos e apêndices. A inspeção visual em prova é uma etapa distinta da conferência automática de caminhos, legendas e texto alternativo.

## Validação da prova

- Uma cópia de trabalho foi montada com os arquivos versionados e as alterações da revisão, sem pastas de dados privados. O R 4.5.3 usou os pacotes da biblioteca renv já existente. Isso testa a independência dos dados locais, mas a instalação a partir de uma biblioteca vazia segue pendente.
- Em R, passaram os roteiros fictícios dos capítulos 9–14, os blocos R da v0.6 e a avaliação fictícia dos capítulos 21–26, inclusive ENMeval 2.0.6. Também passaram os testes sobre os agregados e exemplos autocontidos dos estudos de caso. As práticas que requerem rasters históricos, serviços externos ou Shiny não foram repetidas nessa cópia.
- O Quarto produziu 46 entradas HTML. O teste Playwright verifica navegação, figuras, textos alternativos e contraste. A verificação a 390 px identificou estouro lateral em nove páginas, corrigido com quebra de URLs e palavras longas, preservação da rolagem do código e ajuste de tabelas em telas estreitas.
- Todas as 56 aparições foram capturadas na largura de leitura. A inspeção visual foi feita por folhas de contato para o conjunto legado e leitura ampliada para as composições ajustadas. Capturas de interfaces e painéis antigos com letras pequenas precisam de uma conferência ampliada na prova final. O roteiro versionado `scripts/automacao/conferir_figuras_v091.js` reproduz as prévias locais.

## Evidências da revisão do PR #74

| Parte e passagem | Evidência e decisão | Situação |
|:--|:--|:--|
| Primeiros passos, capítulos 1–4 | O fluxograma explicita o retorno da avaliação à pergunta. O roteiro Wallace usa `scripts/R/preparar_cap04.R`, que faltava nos recursos HTML. Incluído o script. Os produtos originais continuam sujeitos à proveniência documentada no Capítulo 4. | Corrigido. Validação da interface histórica fora desta prova. |
| Dados, capítulos 5–8 | O exemplo L01 do capítulo 5 registra visita, pessoa, protocolo e lista completa antes de discutir não detecção. Mantida a distinção. O manifesto liga o RDS da consulta à triagem e ao CSV usado no diagnóstico. | Encadeamento documentado. Consultas externas não repetidas. |
| Ambiente, capítulos 9–14 | O Capítulo 13 contrasta correlação em dois recortes e pede nova semente. O 14 altera os pesos mantendo o recorte. Mantidos porque separam dependência ambiental de sensibilidade amostral. | Percurso fictício executado na primeira rodada. |
| Modelagem, capítulos 15–20 | O Capítulo 17 exige saída `execucao.rds` da etapa anterior. Seu caminho padrão difere da saída temporária criada quando o teste v0.5 é chamado sem `V05_SAIDA`. A instrução de preparação permanece explícita e foi acrescentada ao mapa de dependências. O JAR e o JDK seguem externos. | Dependência transitiva documentada. |
| Avaliação, capítulos 21–26 | No Capítulo 22, o exemplo de AUC dá dois pares favoráveis e um empate em quatro, coerente com 0,625. A discussão sobre extensão e falta de calibração absoluta está alinhada ao artigo original de Lobo et al. O Capítulo 25 mostra AUC 0,374 e omissão zero no mesmo setor, combinação possível quando quase todos os escores superam um corte pouco exigente. Mantidos exemplo e interpretação. [Lobo et al.](https://doi.org/10.1111/j.1466-8238.2007.00358.x) | Conferência focal. |
| Paleoclima, capítulos 27–34 | O capítulo 29 dizia que o amortecimento mudou o P10 em km². O limiar é adimensional. A quantidade alterada foi área acima do P10. Corrigida a unidade da interpretação, sem tocar nas tabelas. Acrescentado um percurso fictício de harmonização, limiar fixo, novidade e área por célula. | Corrigido e exercício novo executado sem dependências externas. |
| Estudos de caso, capítulos 35–40 e apêndices | Nos capítulos 36 e 38, os dados históricos mantêm protocolos próprios. A prática nova permite separar efeito do fundo e efeito do preditor, com teste espacial fixo. Nenhum dado real integra a simulação. | Percurso novo executado. Auditoria das análises reais permanece restrita às evidências arquivadas. |

A defesa de avaliação estruturada no capítulo 21 é compatível com o artigo original de Roberts et al. A separação em blocos deve acompanhar a pergunta de generalização. Ela não garante independência de protocolo. O acesso às páginas editoriais de Barve et al. e Owens et al. retornou HTTP 403 nesta rodada. Seus metadados anteriores permanecem disponíveis, mas a conferência de texto integral dessas e das demais fontes segue pendente. [Roberts et al.](https://doi.org/10.1111/ecog.02881)

### Produtos e direitos

| Produto da prova | Condição antes da liberação pública |
|:--|:--|
| HTML e capa | Uso interno para avaliação. O autor aprova a capa, autoria, afiliação, créditos e licença editorial. |
| CFF | A versão atual é provisória. A ausência de autores impede a liberação como metadado validado. O arquivo não integra a prova nem o pacote de práticas. |
| Mapas climáticos e derivados HydroRIVERS | Conferir termos da versão usada, atribuição na figura e distinção entre imagem para leitura e dados redistribuíveis. |
| Capturas Wallace e MaxEnt | Verificar atribuição de interface e basemap, termos de exibição e dados individualizados visíveis. Revisar controles e anotações em zoom de leitura. |
| Scripts e dados simulados dos materiais | Os dados são gerados no computador do leitor. O autor ainda deve aprovar a licença final de distribuição dos scripts. |

Os dois scripts novos passaram com R 4.5.3, `--vanilla` e bibliotecas de usuário e de site vazias. A sessão manteve apenas a biblioteca padrão do R além dos dois diretórios vazios. A restauração de todos os pacotes do livro, a conferência científica e textual integral de cada unidade e a inspeção individual de todos os painéis históricos ainda não estão certificadas.

Na prova, o rodapé da capa passava sobre a última linha de contorno. A posição foi ajustada para separar identificação e ornamento. O título do diagnóstico no diagrama de transferência foi encurtado para preservar margem interna no tamanho de leitura.

### Terceira rodada

| Passagem | Evidência e intervenção |
|:--|:--|
| Capítulo 20, parágrafo de clamping | A ordem era ambígua. O preditor é limitado antes da transformação. Os valores das funções são limitados depois. Essa distinção orienta a leitura do mapa sem confundir o diagnóstico com suporte ambiental. [Implementação de previsão do maxnet](https://github.com/mrmaxent/maxnet/blob/master/R/predict.maxnet.R#L39-L49) |
| Capítulo 31, figura de novidade | O texto alternativo identificava apenas a região e a quantidade de mapas. Agora resume onde se concentram os sinais de novidade. A máscara, as classes e os mapas originais permanecem. |
| Capítulo 23, encerramento da validação espacial | O Playwright encontrou a âncora de novidade apontando para a própria página. Agora o vínculo abre a seção correta do Capítulo 26. Mantida a distinção entre distância geográfica e novidade ambiental. |
| Atividades dos capítulos 29–34 e 36–38 | Documentados o GLM binomial, a fórmula de BIO15, a máscara comum, os zeros simulados e a limitação de um único sorteio pareado. A legenda do mapa fictício separa as duas classes de NoData. |

O pacote ZIP foi extraído em pasta nova. Os dois exercícios em R padrão produziram `areas.csv`, `comparacao.csv`, `comparacao.png` e `avaliacao.csv`. Em `percurso-r/`, o ensaio offline de `Rscript -e 'renv::restore(prompt=FALSE)'` com biblioteca vazia parou no bootstrap de renv 1.3.1 porque não havia pacote em cache acessível nem repositório offline. A tentativa não testa disponibilidade no CRAN. A instalação completa segue por validar em ambiente com repositório autorizado.

As pendências científicas sobre Último Interglacial, paleolitoral e esforço amostral delimitam a interpretação e não exigem refazer os casos para a prova privada. Licenças dos produtos, autoria, afiliação, créditos, ficha catalográfica, ISBN e DOI da obra são decisões separadas de liberação pública. A conferência integral por capítulo, a pertinência bibliográfica fora das passagens verificadas e a inspeção individual das figuras históricas ainda estão em aberto.

| Figura revista individualmente na largura do texto | Decisão |
|:--|:--|
| `cap02-nichos.svg` | Eixos e elipses legíveis. Mantida a indicação de cenário esquemático. |
| `cap02-espacos.svg` | Letras A, B e C permitem comparar painéis sem depender da cor. Mantido. |
| `cap02-bam.svg` | A interseção central é legível. Os rótulos A e B cruzam contornos laterais. Reposicionamento pendente na revisão gráfica. |
| `wallace-01.png` | O limite de registros destacado pela seta é legível. Os textos secundários do painel exigem ampliação. Preservada a captura autêntica. |
| `cap17/03-interface.png` | Configuração linear e seleção cloglog distinguíveis. Caminhos truncados pela própria interface. Use o roteiro textual para reproduzir os caminhos. |
| `paleoclima-v08-fig3.png` | Títulos dos quatro cenários e classes de novidade distinguíveis. Atualizado o texto alternativo após conferir a localização dos sinais. |
