# Relatório de revisão editorial da v0.9.1


**Nota de numeração.** Nesta revisão histórica, os estudos de caso são citados como capítulos 35–40. Após a inserção da Parte VII na v0.10, correspondem aos capítulos 41–46, na mesma ordem e com os caminhos preservados. A correspondência está em CONTRIBUTING.md.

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

## Aplicação do padrão aprovado às sete partes

O autor aprovou a expansão após a quinta revisão. A rodada preserva os cálculos e os desenhos aprovados. A matriz registra a intervenção narrativa por capítulo.

| Parte | Capítulo | Questão ou transição trabalhada | Decisão editorial |
|:--|:--|:--|:--|
| I | [01](capitulos/01-introducao.qmd) | Antes de olhar a cor mais intensa de um mapa de adequabilidade, volte à pergunta inicial. Se os vazios nos registros coincidirem com áreas pouco visitadas, a próxima coleta pode ser mais informativa que um ajuste mais complexo. O capítulo seguinte introduz o nicho para separar essa falta de informação das condições em que uma população poderia persistir. | Abertura e procedimentos preservados. |
| I | [02](capitulos/02-nicho.qmd) | No diagrama BAM, cada conjunto responde a uma pergunta diferente sobre um lugar. A precipitação pode ser favorável, mas os recursos de nidificação podem faltar ou uma barreira pode impedir o acesso. Ao passar para o planejamento, explicite qual desses componentes os seus dados descrevem e qual ficará como hipótese. | Abertura e procedimentos preservados. |
| I | [03](capitulos/03-planejamento.qmd) | Compare as fichas da atividade procurando uma decisão que possa ser registrada antes de abrir o Wallace. Por exemplo, se a pergunta é transferir para outra margem, indique quais localidades ficarão reservadas e por quê. O exercício seguinte oferece um primeiro percurso completo para testar se esse plano é operacional. | Abertura e procedimentos preservados. |
| I | [04](capitulos/04-primeiro-modelo.qmd) | Na sessão do Wallace, observe a ordem das decisões. Preparar as ocorrências define a evidência que entra no ajuste. A extensão do estudo define o conjunto de ambientes disponíveis. A partição determina a pergunta de avaliação. Compare essa sequência com o [desenho espacial em R](23-validacao-espacial.qmd) quando chegar à etapa de avaliação. | Abertura e procedimentos preservados. |
| II | [05](capitulos/05-bases-biodiversidade.qmd) | Na atividade, compare o que uma pele de museu e uma lista completa podem documentar sobre o tucano. O exemplar pode sustentar uma identificação antiga. A lista registra o protocolo da visita. Essa diferença orienta a consulta a seguir e ajuda a decidir quais campos preservar. | Exercício regional deslocado para depois da explicação. |
| II | [06](capitulos/06-obtencao-registros.qmd) | Ao conferir a consulta, verifique se o nome informado, a chave taxonômica e o critério de licença correspondem à pergunta. Registre a data antes de classificar uma diferença de contagem como erro. O portal lista os dados indexados naquele momento. O próximo capítulo acompanha o que acontece com os registros depois da obtenção. | Exercício regional deslocado para depois da explicação. |
| II | [07](capitulos/07-limpeza-registros.qmd) | A cada exclusão, guarde o identificador e o motivo. Uma ocorrência pode passar pela conferência taxonômica e mesmo assim ter coordenada incompatível com o desenho. Compare o denominador de cada etapa antes de interpretar a perda, pois o capítulo seguinte tratará da concentração que permanece depois dos filtros. | Exercício regional deslocado para depois da explicação. |
| II | [08](capitulos/08-vies-amostral.qmd) | Se uma presença por célula diminuir a concentração de registros em estradas, examine onde ainda faltam visitas. A filtragem pode reduzir a repetição, mas o fundo precisa representar a referência relevante para a pergunta. Para investigar essa referência, primeiro precisamos saber o que cada camada ambiental representa. | Exercício regional deslocado para depois da explicação. |
| III | [09](capitulos/09-bases-ambientais.qmd) | Ao escolher uma camada para o tucano, escreva a pergunta em termos da escala do processo. A chuva regional pode ser pertinente para um contraste entre regiões. A cobertura perto de uma observação responde a outra pergunta. Use essa diferença para justificar a resolução e o período antes de comparar fontes. | Exercício regional deslocado para depois da explicação. |
| III | [10](capitulos/10-variaveis-bioclimaticas.qmd) | Na atividade, compare duas localidades com o mesmo total anual e distribuições mensais distintas. BIO12 não vai separá-las pelo volume anual. BIO15 pode distingui-las pela sazonalidade. Antes de levar essa interpretação ao ajuste, verifique se os valores das duas bandas vêm de células alinhadas. | Exercício regional deslocado para depois da explicação. |
| III | [11](capitulos/11-processamento-rasters.qmd) | Um recorte pode preservar a resolução original e ainda incluir células sem todos os preditores. Ao comparar o mapa antes e depois da máscara, identifique quais células foram retiradas e qual denominador permanece. Conte apenas essas células quando comparar domínios no próximo capítulo. | Exercício regional deslocado para depois da explicação. |
| III | [12](capitulos/12-area-acessivel.qmd) | Use o mapa dos dois recortes para identificar onde muda a disponibilidade de ambientes, além de onde muda a área. Se o recorte maior incluir uma faixa climática ausente no menor, a referência do ajuste mudou. O capítulo seguinte verifica como esse recorte afeta também as relações entre preditores. | Exercício regional deslocado para depois da explicação. |
| III | [13](capitulos/13-selecao-variaveis.qmd) | Antes de retirar uma variável correlacionada, descreva o que ela representa na hipótese e confira se a correlação se mantém no domínio alternativo. Uma associação que muda com o recorte não autoriza uma regra universal de exclusão. A amostragem de fundo pode mudar novamente a frequência desses ambientes. | Exercício regional deslocado para depois da explicação. |
| III | [14](capitulos/14-background-pseudoausencias.qmd) | Veja se o sorteio ponderado alterou a distribuição das variáveis em relação ao uniforme. Os registros de presença permanecem iguais. O contraste disponível muda. Leve essa observação aos próximos capítulos, nos quais a mesma resposta será usada para comparar formas de ajuste. | Exercício regional deslocado para depois da explicação. |
| IV | [15](capitulos/15-algoritmos.qmd) | Compare a unidade da resposta antes de comparar algoritmos. Uma visita com busca comparável oferece um tipo de medição. Uma presença acompanhada de células de fundo oferece outro. No MaxEnt, a interpretação depende dessa segunda referência e da região que ela representa. | Exercício regional deslocado para depois da explicação. |
| IV | [16](capitulos/16-entendendo-maxent.qmd) | No contraste numérico, igualar a proporção de ambientes quentes entre presença e fundo elimina o sinal daquele preditor. Essa conta dá um ponto de referência para a leitura de coeficientes. Ao passar à interface Java, confira se a tabela de fundo representa o domínio escolhido. | Exercício regional deslocado para depois da explicação. |
| IV | [17](capitulos/17-maxent-java.qmd) | A entrada em tabela permite conferir que Java e R leem as mesmas presenças e a mesma disponibilidade. Guarde junto aos insumos os nomes de bandas e as configurações escolhidas. O próximo capítulo usa essa correspondência para interpretar diferenças entre as implementações. | Exercício regional deslocado para depois da explicação. |
| IV | [18](capitulos/18-maxnet-r.qmd) | No resultado, procure o sinal dos termos ativos e compare seus efeitos na escala de saída. Com duas bandas e uma amostra pequena, esta prática é útil para entender a mecânica do ajuste. A avaliação da complexidade exige examinar como uma configuração se sai em dados retidos. | Exercício regional deslocado para depois da explicação. |
| IV | [19](capitulos/19-complexidade.qmd) | Uma classe de funções determina quais formas podem entrar no modelo. Os termos efetivamente ativos dependem da amostra e da penalização. Compare a curva que aparece com as condições que sustentam suas extremidades e veja, no capítulo seguinte, como essa relação aparece na grade. | Exercício regional deslocado para depois da explicação. |
| IV | [20](capitulos/20-predicoes.qmd) | Ao ler a curva, observe quais variáveis foram fixadas e em que valores. A faixa de resposta pode mostrar pouca variação onde as condições do treino acabam ou onde o clamping atua. O mapa e a curva descrevem o ajuste. O desempenho em outro local será examinado com uma amostra reservada. | Exercício regional deslocado para depois da explicação. |
| V | [21](capitulos/21-avaliacao.qmd) | Na passagem do Wallace para o desenho em R, relacione a partição da interface ao papel das observações retidas. Um bloco interno pode orientar a seleção. Depois de aberta a reserva, use suas métricas para descrever o desempenho da configuração já escolhida. | Exercício regional deslocado para depois da explicação. |
| V | [22](capitulos/22-metricas.qmd) | Na comparação do tucano, mantenha os dois denominadores explícitos: células do domínio de calibração e células do setor reservado. A diferença de cobertura no mesmo P10 ajuda a entender por que discriminação e omissão não descrevem a mesma coisa. | Denominadores do P10 explicitados no parágrafo do teste reservado. |
| V | [23](capitulos/23-validacao-espacial.qmd) | Antes de escolher faixas, descreva para onde o modelo será transferido. Uma divisão por margem pode favorecer uma pergunta biogeográfica. Um teste com localidades próximas favorece uma pergunta de interpolação. A geometria das partições orienta a interpretação das métricas usadas na calibração. | Exercício regional deslocado para depois da explicação. |
| V | [24](capitulos/24-enmeval.qmd) | Compare a regra de escolha do exercício com o critério do tucano. A métrica do pior bloco pode mudar a decisão mesmo quando as médias são próximas. Ao congelar a configuração, registre o critério e deixe o setor reservado para o teste que se segue. | Exercício regional deslocado para depois da explicação. |
| V | [25](capitulos/25-limiares.qmd) | Ao ler o mapa binário, localize a classe abaixo do corte e as células sem previsão. Só a primeira recebeu um escore que ficou abaixo do limiar. Essa distinção será indispensável ao comparar mapas de sensibilidade com coberturas diferentes. | Exercício regional deslocado para depois da explicação. |
| V | [26](capitulos/26-incerteza.qmd) | Se a mesma célula muda de classe entre ajustes, compare também os escores contínuos. Um limiar atravessado por pouca diferença pode gerar discordância binária mesmo quando os mapas contínuos se parecem. Na transferência paleoclimática, a comparação acrescentará uma fonte de variação: os campos climáticos. | Exercício regional deslocado para depois da explicação. |
| VI | [27](capitulos/27-fundamentos-paleoclimaticos.qmd) | Para avaliar uma hipótese de conectividade entre margens, a compatibilidade com a chuva é uma primeira linha de evidência. Paleocanais, vegetação e história das linhagens oferecem testes distintos. A próxima etapa é identificar quais épocas e reconstruções podem ser comparadas com o ajuste disponível. | Abertura e procedimentos preservados. |
| VI | [28](capitulos/28-bases-paleoclimaticas.qmd) | Antes de escolher um produto, confronte o que a camada mede com os preditores do ajuste. Uma grade aparentemente compatível pode ocultar diferenças de referência, definição ou cobertura. A harmonização seguinte trata dessas diferenças sem assumir que toda fonte possa ser usada. | Abertura e procedimentos preservados. |
| VI | [29](capitulos/29-harmonizacao-paleoclimatica.qmd) | No exemplo de 80, 100 e 110 mm, compare a razão com a diferença aditiva mantendo o mesmo mês. Se o denominador for muito pequeno, uma mudança absoluta modesta pode produzir uma razão grande. Confira o efeito no preditor derivado antes de aplicar a função. | Abertura e procedimentos preservados. |
| VI | [30](capitulos/30-transferencia-temporal.qmd) | Na leitura da equação, separe a parte substituída pelas camadas ambientais das quantidades que vieram do ajuste. Manter a entropia e os coeficientes fixos permite atribuir a diferença numérica à mudança dos preditores sob o mesmo modelo. O suporte desse contraste é examinado a seguir. | Abertura e procedimentos preservados. |
| VI | [31](capitulos/31-novidade-paleoclimatica.qmd) | Localize uma célula climática nova nos mapas e compare as duas classificações. Uma combinação pode cair dentro das faixas de chuva e sazonalidade quando examinadas separadamente e fora da envoltória quando reunidas. A comparação de adequabilidade precisa manter essa informação ao lado do escore. | Abertura e procedimentos preservados. |
| VI | [32](capitulos/32-adequabilidade-no-passado.qmd) | Ao comparar Holoceno Médio e LGM, comece pelo domínio comum e só depois examine as diferenças de adequabilidade. Se uma célula costeira estiver vazia, investigue a máscara antes de interpretá-la como perda. Essa regra também governa o mapa de estabilidade. | Abertura e procedimentos preservados. |
| VI | [33](capitulos/33-estabilidade-e-refugios.qmd) | Observe que uma célula acima do mesmo corte em três épocas é estável segundo a classificação desses mapas. Confirmar persistência populacional exige outras evidências. Para saber quão sensível é essa classificação, o próximo capítulo confronta os campos climáticos de cada época. | Abertura e procedimentos preservados. |
| VI | [34](capitulos/34-incerteza-paleoclimatica.qmd) | Se os dois GCMs concordarem sobre uma classe, verifique a diferença contínua e a área disponível nos dois mapas. A concordância pode coexistir com escores distintos. O estudo integrado a seguir usa esses diagnósticos para formular inferências limitadas sobre o tucano. | Abertura e procedimentos preservados. |
| VII | [35](capitulos/35-caso-ramphastos.qmd) | Compare o setor contemporâneo retido com o cenário paleoclimático. No primeiro, há observações para avaliar a ordenação. No segundo, confrontamos previsões condicionadas às reconstruções. Essa diferença permite escolher evidências adequadas para cada hipótese. | Abertura e procedimentos preservados. |
| VII | [36](capitulos/36-caso-rupicola.qmd) | Ao comparar recortes para o galo-da-serra, separe casos baseados em precisão declarada de análises com mais células. Uma diferença entre as duas amostras pode refletir composição e completude, além da hipótese de M. Para relacionar o resultado a arenas, procure dados independentes sobre locais usados para exibição. | Abertura e procedimentos preservados. |
| VII | [37](capitulos/37-caso-harpia.qmd) | Na proposta da harpia, escolha primeiro a resposta. Uma ocorrência pode sustentar uma pergunta sobre uso da paisagem. Uma pergunta sobre reprodução requer evidências e autorizações próprias. Essa distinção determina a janela de cobertura da floresta e o nível seguro de divulgação. | Abertura e procedimentos preservados. |
| VII | [38](capitulos/38-caso-hoazin.qmd) | Ao interpretar a distância à rede no caso do cigano, considere o rio como ambiente e como via de observação. O recorte comum permite estudar sensibilidade ao fundo. Um desenho com listas e protocolos comparáveis seria necessário para separar melhor as explicações. | Abertura e procedimentos preservados. |
| VII | [39](capitulos/39-caso-tyrannus.qmd) | Compare os meses do calendário da tesourinha com a frequência de visitas, se essa informação estiver disponível. Uma concentração sazonal de registros sugere uma pergunta para outro desenho. Trajetórias exigem dados que vinculem um indivíduo ou uma coorte ao movimento. | Abertura e procedimentos preservados. |
| VII | [40](capitulos/40-sintese-casos.qmd) | Ao sintetizar os estudos, compare primeiro as decisões que foram efetivamente testadas. Uma extensão de domínio, uma mudança de época e uma mudança de esforço alteram contrastes diferentes. Use a atividade para ligar cada comparação a uma evidência que possa refutá-la. | Abertura e procedimentos preservados. |
| VII | [Apêndice A](capitulos/caso-ampliado-ramphastos.qmd) | Fonte das proporções no P10 e da seleção contemporânea referida nos pilotos. | Preservado como documentação do desenho e dos valores arquivados. |
| VII | [Apêndice B](capitulos/caso-ramphastos.qmd) | Contraste regional de 152 células, com ligação aos exercícios. | Preservado como estudo exploratório distinto do caso ampliado. |

## Sexta rodada do PR #74

| Capítulo | Desenvolvimento conceitual | Base e verificação |
|:--|:--|:--|
| 15 | Distingue a resposta observada da saída preditiva e interpreta o logito sobre uma cobertura conhecida. | Exemplo fictício e ligação à interface do Wallace. |
| 16 | Deriva o coeficiente de calor pela razão ajustada em relação à disponível. Separa massa, razão e transformação de saída. | Phillips et al. (2006, 2017) e Elith et al. (2011). O primeiro bloco publicado foi executado e conferido. |
| 19 | Confronta a flexibilidade com perdas de treino e de avaliação espacial em três configurações fictícias. | Roberts et al. (2017). Gráfico com valores explícitos e distinção por símbolos e traços. |
| 24 | Ilustra como média e pior bloco sustentam escolhas diferentes e protege a avaliação reservada. | Kass et al. (2021). Contraste com configurações observadas na sessão histórica do Wallace. |
| 26 | Separa dispersão entre decisões, mudança de classe perto do limiar e incerteza inferencial. | Zurell et al. (2020). Exemplo numérico de cruzamento de limiar. |
| 28 | Distingue simulação global, redução de escala, tamanho de célula, climatologia e suporte observacional. | Fick e Hijmans (2017), Brown et al. (2018) e Karger et al. (2023). |
| 29 | Compara fatores multiplicativos, anomalias aditivas, denominadores pequenos e cálculo de BIO15 após harmonizar meses. | Exercício de dois meses. Os produtos históricos preservam o método e os valores já aprovados. |
| 34 | Explica por que diferenças contínuas e discordância binária respondem a perguntas distintas. Distingue incertezas climática, ecológica, observacional e metodológica. | Karger et al. (2023) e Owens et al. (2013). Mantém o contraste paleoclimático arquivado. |
| 40 | Integra pergunta, resposta observada, disponibilidade, avaliação e transferência nos cinco casos. | Retoma os desenhos aprovados e propõe planejamento e critérios de revisão em ODMAP. |

A pertinência foi conferida para a [formulação original de MaxEnt](https://www.schapire.net/papers/ecolmod.pdf), a [interpretação estatística](https://doi.org/10.1111/j.1472-4642.2010.00725.x), a [seleção e avaliação no ENMeval](https://doi.org/10.1111/2041-210X.13628) e a [reconstrução CHELSA-TraCE21k](https://cp.copernicus.org/articles/19/439/2023/).

### Lista final de verificação

- **Científica e didática.** Conferir com o autor se a profundidade dos nove capítulos atende ao padrão dos pilotos. Interpretar os casos históricos dentro dos desenhos e domínios já documentados.
- **Computacional.** Os dois exemplos simulados em GLM do ZIP extraído produziram as tabelas e o gráfico previstos. Os trechos literais dos capítulos 16, 22 e 30 passaram no teste focal. Os percursos condicionados dependem dos insumos listados no guia de reprodutibilidade.
- **Gráfica e editorial.** A prova HTML privada reúne texto, figuras e numeração. Conferir a capa e a leitura das capturas legadas na revisão de publicação.
- **Decisões do autor.** Validar ordem e grafia da autoria, afiliações, créditos, capa e licença editorial. Registrar o encaminhamento de ficha catalográfica, ISBN e DOI.
- **Bloqueios de publicação.** Concluir a autorização por produto para redistribuir dados e derivados e confirmar o mecanismo de acesso. A avaliação atual é realizada por prova privada.

O Playwright conferiu a navegação, as âncoras e a ausência de rolagem horizontal indevida a 390 px. Foram capturadas individualmente 60 ocorrências de figuras na largura de leitura de 678 px em desktop. A triagem visual usou cinco pranchas e a inspeção ampliada priorizou as duas figuras novas. Rótulos pequenos nas capturas históricas do Wallace e do MaxEnt Java e legendas de alguns painéis cartográficos continuam a exigir ampliação em telas estreitas. Os originais e resultados foram preservados.

Em Windows com R 4.5.3, a biblioteca nova do ZIP extraído recebeu 218 pacotes do lockfile. O bootstrap usou o CRAN e a restauração reutilizou o cache disponível. O aviso de sincronização no recorte é esperado para dependências registradas e instaladas que o recorte não usa. Os testes dos percursos fictícios v0.5, v0.6 e v0.7 passaram a partir da pasta extraída. O ensaio valida a biblioteca nova nesse ambiente com cache. Instalação sem cache e em outros sistemas continua pendente. Fora do pacote, os trechos literais dos capítulos 29 e 34 passaram com os rasters locais. O recorte do capítulo 29 produziu BIO12 de aproximadamente 2.283 a 2.771 mm e BIO15 de 24,18 a 37,09%. A fração de discordância no capítulo 34 foi 0,2832104 dentro de M no LGM.

## Comunicação visual e laboratórios conceituais

O [inventário prioritário](figuras/INVENTARIO-PRIORITARIO-v091.md) registra cobertura, lacunas e decisões sobre os recursos sugeridos. O inventário por figura diferencia sua categoria didática da natureza dos dados. A primeira incorporação preserva os diagramas e resultados aprovados, acrescenta um esquema de redução de escala no capítulo 28 e três interações documentadas nos capítulos 16, 22 e 29. As contas estáticas permanecem no manuscrito para todos os formatos.

O Playwright verificou as 46 páginas da prova HTML, incluindo os laboratórios com requisições HTTP bloqueadas, rótulos associados aos campos, respostas a entradas válidas e inválidas, denominador zero e leitura com JavaScript desativado. O modo de impressão do navegador preservou as contas do texto. As capturas dos controles e do novo SVG foram revisadas a 390 e 1.280 px. As exportações finais em PDF e EPUB dependem da rodada editorial autorizada.

## Sétima rodada e fechamento focal

| Capítulo | Produto | Evidência |
|:--|:--|:--|
| 10 | Perfis mensais fictícios com totais iguais. | O script em R base verifica BIO12 de 1.200 mm e BIO15 de 0 e 51,71%, conforme a convenção declarada. |
| 11 | Esquema de recorte, máscara e incerteza posicional. | A célula mantém sua dimensão. O mapa existente permanece como exemplo da mudança de resolução. |
| 16 | Barras dinâmicas da disponibilidade e da massa. | O exemplo estático permanece no capítulo. |
| 19 | Legenda identifica as perdas como valores construídos. | Nenhum ajuste originou o gráfico de perdas. |
| 25 | Grade contínua, classificação estática e laboratório espacial. | A classificação usa ≥, preserva NoData e conta somente células com previsão. |
| 28 | Grades grosseira, fina de referência e fina resultante em extensão comum. | A razão 0,8 conserva o exemplo de 100/150 para 80/120 mm. |
| 31 | Envoltória conceitual com três diagnósticos. | Os mapas históricos continuam a mostrar onde cada diagnóstico ocorre. |
| 40 | Atividades integradas depois da síntese. | O capítulo termina com um plano de investigação avaliável. |

### Consolidação interna

- Conferir a prova HTML e o pacote de atividades, incluindo exemplos estáticos e integração dos novos esquemas na narrativa.
- Registrar o aceite editorial do autor no PR #74 antes de qualquer integração.

### Publicação e exportações

- **Autoria:** aprovar nomes, ordem, afiliações, créditos, capa e ficha catalográfica.
- **Direitos de publicação:** confirmar permissão de redistribuição dos dados originais, dados derivados, imagens e materiais de terceiros por produto.
- **Licenciamento:** estabelecer licenças do texto e do código e documentar condições específicas dos dados e figuras.
- **Exportação e distribuição:** obter autorização para provas PDF e EPUB, revisar paginação e acessibilidade, e decidir ISBN, DOI e canal de publicação.

A prova de 46 páginas passou na validação local. A grade espacial foi testada com rede bloqueada, teclado, empate no corte, extremos 0 e 1, preservação do mapa contínuo e permanência de NoData fora da contagem. Os controles e as figuras focais foram inspecionados em 390 e 1.280 px. O exercício de chuva foi executado também a partir do ZIP extraído.
