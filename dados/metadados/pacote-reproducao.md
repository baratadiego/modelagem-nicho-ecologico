# Pacote de reprodução

Os capítulos 29 a 31, 37 e 39 leem produtos que hoje existem apenas na pasta local `.trabalho-local/`. Este documento descreve como reuni-los num pacote com DOI, para que esses capítulos rodem fora do computador do autor. Nenhum arquivo foi publicado: a montagem e o depósito dependem das decisões listadas abaixo.

## Decisão do autor (29/11/2026)

O foco do livro é o aprendizado, não a reprodução exata. O pacote completo saiu do caminho da versão 1.0: os capítulos que dependem de arquivos locais podem ser lidos pelas tabelas publicadas, e a prática usa exemplos fictícios ou consultas novas do próprio leitor. Permanece para o fechamento da 1.0 apenas a **atribuição dos registros GBIF**, por meio de um *derived dataset*, porque as consultas feitas pelo Wallace e pelos scripts usam a API e não geram DOI.

O pacote não redistribuirá produtos derivados do WorldClim. O leitor baixa as climatologias diretamente do provedor, confere os hashes e regenera os produtos com os scripts do repositório. O pacote conterá os arquivos autorais e, depois do registro de um *derived dataset* no GBIF, a tabela de registros usada em cada estudo, que pode ser redistribuída com a atribuição de cada conjunto de origem. Falta adaptar os scripts de aquisição para lerem essa tabela publicada em vez das respostas paginadas locais.

## O que o pacote contém

O [manifesto](pacote-reproducao.csv) lista cada arquivo lido pelos capítulos, a variável de ambiente que aponta para ele, o conteúdo, as fontes e uma de três condições:

| Condição | Significado | Entra no pacote? |
|:--|:--|:--|
| `autoral` | Produzido pelo projeto, sem dados de terceiros. | Sim, após a decisão de licença do texto e do código. |
| `derivado_worldclim` | Contém valores ou previsões derivados do WorldClim, e às vezes de registros GBIF, RESOLVE ou HydroRIVERS. | Só com `autorizado = "sim"`, depois de registrar a permissão de redistribuição. |
| `fonte_externa` | Arquivo original de um provedor. | Nunca. O leitor baixa pela URL oficial e confere o SHA-256. |

Hoje, sem autorizações, o pacote teria apenas os dois arquivos autorais. Os oito derivados dependem principalmente da permissão do WorldClim, cujas condições estão resumidas na [matriz de direitos](direitos-v0101.md).

## Como montar

Na raiz do repositório, com o `renv` restaurado:

```r
source("scripts/automacao/montar_pacote_reproducao.R")
montar_pacote(origem = ".trabalho-local", destino = "pacote-reproducao")
```

A função copia apenas os arquivos permitidos pelo manifesto, interrompe a montagem se algum estiver ausente, grava `SHA256SUMS`, uma cópia do manifesto e um `LEIAME.md` com a rota de obtenção de cada arquivo que ficou de fora, e compacta o resultado. O teste `tests/verificar_pacote_reproducao.R` confere essas regras com arquivos fictícios.

## Passos para obter o DOI

1. **Licenças do projeto.** Decidir as licenças do texto, do código e dos produtos autorais. Sem isso, nem os arquivos `autoral` podem ser depositados.
2. **WorldClim.** Pedir autorização para redistribuir os derivados listados, conforme a matriz de direitos, e registrar a resposta. Com a autorização, marcar `autorizado = "sim"` nas linhas correspondentes.
3. **Registros GBIF.** Os estudos usaram buscas paginadas pela API, que não geram DOI. O GBIF recomenda, nesse caso, registrar um *derived dataset*, que recebe DOI próprio e lista os conjuntos de origem com o número de registros de cada um. Para isso, conte os registros retidos por `datasetKey` nas respostas JSON locais. A função `derived_dataset()` do `rgbif` faz o registro.
4. **HydroRIVERS.** Incluir o aviso de atribuição HydroSHEDS no `LEIAME.md` antes de depositar o arquivo do cigano.
5. **Depósito.** Montar o pacote, conferir `SHA256SUMS`, depositar no Zenodo com a mesma autoria do livro e citar o DOI do pacote e o do *derived dataset* GBIF na página de reprodutibilidade e nos capítulos afetados.

Até lá, a alternativa reproduzível é a receita: os scripts indicados na coluna `como_obter` regeneram cada produto a partir das fontes públicas. A diferença é que a busca paginada do GBIF não devolve hoje exatamente os mesmos registros, e por isso os números podem variar.
