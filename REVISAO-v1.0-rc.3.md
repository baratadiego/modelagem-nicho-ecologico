# Revisão da edição candidata v1.0-rc.3

Parte da `main` em `68c084d` (rc.2). Aplica o plano de fusão aprovado pelo autor em 29/11/2026 e registra duas decisões dele. Nenhuma modelagem nova foi executada, e nenhum resultado mudou.

## Fusão de capítulos

O livro passa de 46 para 40 capítulos. Cada arquivo absorvido virou uma seção `##` do capítulo anterior do par, com âncora própria. Os endereços antigos redirecionam para o capítulo fundido por meio de `aliases`.

| Capítulo novo | Arquivo | Absorveu | Âncora da seção |
|--:|:--|:--|:--|
| 17 | `17-maxent-java.qmd` — MaxEnt em Java e em R | `18-maxnet-r.qmd` | `#sec-maxnet-r` |
| 20 | `21-avaliacao.qmd` — Avaliação e validação espacial de modelos | `23-validacao-espacial.qmd` | `#sec-validacao-espacial` |
| 29 | `31-novidade-paleoclimatica.qmd` — Novidade ambiental e adequabilidade no passado | `32-adequabilidade-no-passado.qmd` | `#sec-adequabilidade-passado` |
| 33 | `futuro-cmip6.qmd` — Cenários CMIP6 e preparação dos insumos futuros | `futuro-insumos.qmd` | `#sec-insumos-futuros` |
| 35 | `futuro-mudancas.qmd` — Mudanças projetadas e implicações para a conservação | `futuro-conservacao.qmd` | `#sec-conservacao-futura` |
| 38 | `37-caso-harpia.qmd` — Diagnósticos de viabilidade: harpia e tesourinha | `39-caso-tyrannus.qmd` | `#sec-caso-tyrannus` |

Partes: I 1–4, II 5–8, III 9–14, IV 15–19, V 20–24, VI 25–31, VII 32–35, VIII 36–40.

### O que foi ajustado

- Links para os arquivos absorvidos apontam para a nova âncora (caps. 4, 12 e 22).
- Remissões numéricas no texto do leitor foram renumeradas: aberturas das partes, guia de reprodução, glossário e caps. 17, 19, 21 e 30. Registros históricos (`REVISAO-v0.*`, `CHANGELOG.md` anterior) mantêm os números antigos.
- Frases de transição que diziam "próximo capítulo" dentro do mesmo capítulo fundido foram corrigidas. O cap. 38 ganhou um parágrafo de abertura que apresenta os dois diagnósticos.
- `CONTRIBUTING.md` traz a tabela arquivo → número atual e a lista de arquivos absorvidos. As tabelas de interfaces didáticas, o manifesto do pacote de reprodução e os inventários atuais (`atividades-v0101.csv`, `figuras-v0101.csv`) usam os novos números e caminhos.
- Os testes usam a nova lista de 40 capítulos e o novo caminho do exemplo `futuro-bioclim`.

### Limitação

Os redirecionamentos levam ao topo do capítulo fundido, e não diretamente à seção absorvida: o mecanismo de `aliases` do Quarto não aponta para âncoras.

## Decisões do autor registradas

- **Capa:** a ilustração foi gerada com ferramenta de inteligência artificial. O expediente passou a dizer isso.
- **Pacote de reprodução:** o foco do livro é o aprendizado, não a reprodução exata. O pacote completo saiu do caminho da 1.0, e não haverá pedido de permissão ao WorldClim. Fica para o fechamento apenas a atribuição dos registros GBIF por *derived dataset*. Veja `dados/metadados/pacote-reproducao.md`.
- **Cap. 4:** o texto agora avisa que os números do leitor vão diferir dos do livro e que o objetivo é comparar decisões, não valores.
- **Autoria:** ainda não informada.
- **PDF e EPUB:** não gerar por enquanto.

## Validação

- Testes R aprovados: funções didáticas, casos v0.9, futuro v0.10 e pacote de reprodução.
- `quarto render --to html` sem avisos. `npm run verificar:livro` aprovado, com a numeração 1–40, links internos, referências cruzadas e redirecionamentos.
- Não foram gerados PDF ou EPUB.
