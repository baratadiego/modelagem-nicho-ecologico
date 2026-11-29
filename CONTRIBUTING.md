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
