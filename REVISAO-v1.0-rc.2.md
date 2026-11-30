# Revisão da edição candidata v1.0-rc.2

Parte da `main` em `723dd00`, depois da integração dos PRs #94 e #95. Responde à análise comparativa com outros livros e materiais da área. Nenhuma modelagem nova foi executada, e os resultados científicos foram preservados.

## A. Fio condutor do tucano

| Item | Onde | O que mudou |
|:--|:--|:--|
| Quadros "E se fosse outra ave?" | Caps. 12, 13, 25 e 30 | Mostram como M, preditores, limiar e transferência mudariam para uma ave restrita, de montanha, migratória ou rara. |
| Geral × específico | Cap. 46 | Tabela que separa o raciocínio geral das escolhas do estudo do tucano, etapa por etapa. |
| Abertura da Parte VIII | `parte-08-estudos-caso.qmd` | Diz que o tucano é um exemplo, não o modelo para todas as aves, e o que cada caso contrasta. |
| BIO12 e BIO15 | Cap. 13 e Apêndice B | Apresentados como decisão do caso, com remissão ao quadro do cap. 13. |

## B. Lacunas em relação a outros livros

| Item | Onde | O que mudou |
|:--|:--|:--|
| Algoritmos e consensos | Cap. 15, nova seção | Resume Elith et al. (2006), Valavi et al. (2022), Araújo & New (2007) e Hao et al. (2019); explica por que o livro usa um algoritmo; exemplo fictício `consenso-divergencia`. |
| Espaços G e E | Cap. 27, nova seção | Define os dois espaços, interpolação e extrapolação; exemplo fictício `espacos-g-e`. |
| Pacotes de R | Novo Apêndice C | Dez pacotes, com finalidade, versão no CRAN em 29/11/2026 e versão no `renv.lock`. |
| Fusão de capítulos curtos | Abaixo | Apenas plano. Nada foi fundido. |

### Plano de fusão (aguarda aprovação)

Os capítulos têm em média cerca de 1.000 palavras. Os pares abaixo tratam de etapas contíguas e somam menos de 1.600 palavras cada. A fusão reduziria o livro de 46 para 40 capítulos e mudaria a numeração a partir do cap. 18.

| Fusão proposta | Palavras hoje | Título sugerido |
|:--|:--|:--|
| 17 MaxEnt Java + 18 maxnet em R | 945 + 548 | MaxEnt em Java e em R |
| 21 Avaliação + 23 Validação espacial | 584 + 619 | Avaliação e validação espacial (a seção de métricas continua no cap. 22) |
| 31 Novidade + 32 Adequabilidade no passado | 648 + 468 | Novidade e adequabilidade no passado |
| 36 CMIP6 + 37 Insumos futuros | 552 + 343 | Cenários CMIP6 e preparação dos insumos |
| 39 Mudanças + 40 Conservação | 1.074 + 488 | Mudanças projetadas e implicações para a conservação |
| 43 Harpia + 45 Tesourinha | 501 + 393 | Diagnósticos de viabilidade: harpia e tesourinha |

Antes de fundir, é preciso decidir como preservar os endereços antigos (por exemplo, com `aliases` nas páginas fundidas, a confirmar no Quarto 1.11), atualizar as remissões internas, o teste de numeração do Playwright e os inventários de figuras e atividades.

## C. Pacote de reprodução

| Item | Onde |
|:--|:--|
| Manifesto dos 12 arquivos lidos pelos caps. 31–34, 42 e 44, com condição de redistribuição | `dados/metadados/pacote-reproducao.csv` |
| Documentação, condições e passos para o DOI | `dados/metadados/pacote-reproducao.md` |
| Script de montagem com SHA-256 | `scripts/automacao/montar_pacote_reproducao.R` |
| Teste das regras de seleção | `tests/verificar_pacote_reproducao.R` (também na CI) |

O pacote **não foi montado nem publicado**. Sem autorizações, ele conteria apenas os dois arquivos autorais. Os oito derivados dependem da permissão do WorldClim, e os registros GBIF precisam de um DOI de *derived dataset*.

## Validação

- Testes R aprovados: funções didáticas (incluindo os dois exemplos novos), casos v0.9, futuro v0.10 e pacote de reprodução.
- `quarto render --to html` sem avisos. `npm run verificar:livro` aprovado, incluindo o Apêndice C.
- Quadros, tabela de síntese e apêndice inspecionados a 1280 px.
- Seis referências novas, conferidas no Crossref: `nakazawa2004`, `elith2006`, `araujo2007ensemble`, `hao2019ensembles`, `valavi2022` e `kass2025software`.
- Não foram gerados PDF ou EPUB.

## Decisões pendentes do autor

1. Aprovar os textos novos dos blocos A e B.
2. Aprovar ou recusar o plano de fusão.
3. Para o pacote: licenças do projeto, permissão do WorldClim e registro do *derived dataset* GBIF.
