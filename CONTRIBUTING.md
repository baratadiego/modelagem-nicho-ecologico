# Contribuindo

Para cada etapa, abra uma issue e use uma branch específica. No pull request para `main`, cite a issue, liste as alterações e descreva decisões, testes e limitações. Mudanças científicas ou editoriais relevantes exigem aprovação do autor. A verificação automática compila e testa o HTML sem refazer modelagens.

Leia `AGENTS.md`, `STATUS.md` e `PROJETO-EDITORIAL.md` antes de propor alterações. Preserve decisões editoriais e capítulos aprovados. Abra uma contribuição pequena e identificável, com justificativa científica, fontes verificáveis e descrição dos testes feitos.

Para código e tutoriais, informe versões, origem e filtros dos dados, parâmetros, comandos de execução e produtos obtidos. Separe dados brutos dos processados. Não inclua resultados simulados como observados nem capturas que não venham da interface real.

Antes de concluir, execute os códigos alterados, compile o livro com Quarto, confira citações e navegação e atualize `CHANGELOG.md` e `STATUS.md`. Consulte o autor antes de definir autoria, licença, publicação de dados sensíveis ou conclusões científicas que dependam de avaliação especializada.

## Numeração atual e nomes históricos

O número de capítulo vem da ordem em `_quarto.yml`. A Parte VII ocupa os capítulos 35–40 em arquivos com prefixo `futuro-`. Os casos conservaram os slugs para preservar links existentes.

| Arquivo | Número histórico | Número atual |
|:--|--:|--:|
| `35-caso-ramphastos.qmd` | 35 | 41 |
| `36-caso-rupicola.qmd` | 36 | 42 |
| `37-caso-harpia.qmd` | 37 | 43 |
| `38-caso-hoazin.qmd` | 38 | 44 |
| `39-caso-tyrannus.qmd` | 39 | 45 |
| `40-sintese-casos.qmd` | 40 | 46 |

Em texto novo, use o número atual. Preserve números históricos em registros de revisão e acrescente uma nota de equivalência. Mantenha caminhos, âncoras e nomes dos produtos arquivados. A pasta de prática `materiais/capitulos-36-38/` corresponde hoje aos capítulos 42 e 44.

Exemplos R estáticos executados literalmente pelos testes recebem um marcador `<!-- exemplo-r: id -->` imediatamente antes da cerca R. Use um identificador único e descritivo no capítulo. Os testes rejeitam marcadores ausentes ou duplicados.

## Interfaces didáticas e nomes históricos

Os blocos dos leitores chamam as interfaces de `scripts/R/funcoes_didaticas.R`. Cada interface delega a uma implementação histórica preservada, e `tests/verificar_funcoes_didaticas.R` confere a equivalência com `identical()`. Não altere as implementações históricas: elas reproduzem os resultados arquivados.

| Interface | Implementação histórica | Capítulos |
|:--|:--|:--|
| `auc_pb`, `calcular_aicc`, `calcular_limiares`, `prever_adequabilidade` | `auc_v07`, `aicc_v07`, `limiares_v07`, `prever_v07` (`avaliacao_v07.R`) | 22, 25, 31 |
| `separar_regioes_simulacao` | `regioes_v07` (`avaliacao_v07.R`) | 25 |
| `harmonizar_precipitacao`, `calcular_bio12_bio15`, `ler_recorte_mensal`, `diagnosticar_novidade` | `delta_v08`, `bio_v08`, `exemplo_mensal_v08`, `novidade_v08` (`paleoclima_v08.R`) | 31 |
| `classificar_transicoes`, `resumir_areas_transicao` | `transicao_futura`, `areas_futuras` (`futuro_v010.R`) | 39 |

Os blocos abaixo ainda chamam nomes históricos. A padronização da interface não é integral.

| Capítulo (número atual) | Nome histórico | Motivo para manter |
|:--|:--|:--|
| 9, 12, 13, 14 | `entrada_v05`, `validas_v05`, `presencas_v05` | Percurso v0.5 que lê ou gera os insumos fictícios e CC0; o teste `verificar_v05.R` usa esses nomes. |
| 17, 18 | `insumos_v06`, `mascara_v06` | Preparação dos arquivos SWD e ASC do MaxEnt Java e do maxnet, conferida por `verificar_revisao_v06.R`. |
| 21, 24 | `cenario_v07`, `conferir_blocos_v07` | Simulação e auditoria das partições do ENMeval, conferidas por `verificar_revisao_v07.R`. |
| 26 | `limiares_v07`, `prever_v07` | Já existem `calcular_limiares` e `prever_adequabilidade`; a troca fica para a próxima revisão do capítulo. |
| 29 | `bio_v08`, `exemplo_mensal_v08` | O capítulo audita a fórmula de BIO15 com divisores alternativos; já existem `calcular_bio12_bio15` e `ler_recorte_mensal`. |
| 33 | `mudanca_v08` | Classes de estabilidade dos produtos paleoclimáticos arquivados. |
| 42, 44 | `comparar_v09` | Contrastes de fundo dos estudos de caso, com RDS locais e protocolo da v0.9. |

Ao revisar um desses capítulos, crie a interface em `funcoes_didaticas.R`, acrescente o teste de equivalência e remova a linha da tabela.
