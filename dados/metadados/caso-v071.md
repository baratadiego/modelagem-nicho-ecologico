# Protocolo ODMAP do caso regional de Ramphastos tucanus

## Objetivo e domínio de inferência

Avaliar se o contraste climático entre ocorrências e ambiente disponível se sustenta ao reter faixas geográficas e quantificar a dependência do mapa em relação aos limites de calibração. Estudo exploratório, com avaliação espacial interna e domínio condicionado à amostra. As curvas são associações com climatologia, sem estimativa de ocupação, abundância ou causalidade.

## Dados e proveniência

Em 25/11/2026, [a busca de ocorrências do GBIF](https://api.gbif.org/v1/occurrence/search?taxonKey=2478774&limit=0&hasCoordinate=true&hasGeospatialIssue=false&occurrenceStatus=PRESENT) devolveu as contagens abaixo. `limit=0` solicita somente as contagens. A consulta interpreta `taxonKey` conforme a hierarquia do índice corrente. O filtro local é mais restritivo, com igualdade exata da chave do táxon interpretado.

| Predicados adicionais aos da URL | Registros |
|---|---:|
| Nenhum | 91.167 |
| `year=1970,2000` | 3.157 |
| `year=1970,2000&coordinateUncertaintyInMeters=1,5000` | 22 |
| `year=2001,2025&coordinateUncertaintyInMeters=1,5000` | 5.244 |
| Predicados da linha anterior e `license=CC0_1_0` | 49 |

A calibração usa o instantâneo de 24/11/2026, obtido pela API de busca, sem DOI. Os [metadados da amostra arquivada](cap04-amostra.md), os manifestos SHA-256 e as tabelas de fontes, táxons e filtros acompanham o Capítulo 4. O CSV local contém chaves persistentes e proveniência por conjunto. O download autenticado com DOI requer conta GBIF e ficou pendente. O [protocolo de download do GBIF](https://techdocs.gbif.org/en/data-use/api-downloads) explica como preservar a consulta para repetição. Nas próximas coletas, priorize Darwin Core Archive, citações dos publicadores e revisão individual de registros incomuns.

A amostra arquivada subiu de 3 coordenadas em 2007 para 228 em 2025. O Suriname concentrou 111 das 348 coordenadas e o Brasil teve 43. Dos 348 registros, 306 são CC BY-NC 4.0, 38 são CC BY 4.0 e quatro são CC0. Mantenha JSON, CSV, RDS, SWD e relatórios Java com coordenadas fora do Git. A tabela de origem `cap04-revisao-fontes.csv` identifica os conjuntos de onde derivam os produtos agregados. Antes de publicação aberta ou uso comercial, valide atribuições, condições dos publicadores e eventual generalização. A figura oculta quadrículas agregadas com menos de três presenças. Os mapas de predição exibem valores de um modelo calibrado, sem localização de observações.

Com os mesmos filtros, a consulta de *Ramphastos vitellinus* (chave aceita 2478782) retornou 3.386 registros em 2001–2025, dos quais 30 CC0, e sete em 1970–2000. O GBIF limitou as requisições durante a consulta de *Pteroglossus aracari*. As contagens de *R. vitellinus* são uma triagem de disponibilidade, sem auditoria de cobertura ou identificação. Mantivemos *R. tucanus* por permitir a pergunta regional com quatro blocos e ter um instantâneo já auditado. Para uma pergunta continental ou temporal, a escolha requer uma nova amostra com cobertura adequada.

O [eBird Basic Dataset](https://science.ebird.org/en/atlasmddc/use-ebird-data/download-ebird-data-products) exige conta e solicitação de acesso para uso sob seus termos. O eBird Observational Dataset do GBIF tem ocorrência e data, mas não contém as variáveis de esforço do EBD. Cruzar EBD e GBIF exigiria conciliar taxonomias e deduplicar listas e observações. Nenhum EBD foi incorporado.

## Modelagem, avaliação e projeção

- Entrada ambiental local WorldClim 2.1, 1970–2000, 10 minutos de arco, BIO1, BIO4, BIO12 e BIO15. O [manifesto SHA-256](caso-v071-entradas.sha256) identifica o CSV e os GeoTIFF usados efetivamente. Para calibração foram usados BIO12 (mm) e BIO15 (CV, %). As correlações de Spearman nos 4.000 pontos de background são exportadas.
- Envoltória convexa sobre centros das células de presença em projeção azimutal equidistante, centrada em 63° W e 6° S. Margens de 200 km e 400 km. Interseção com a máscara de clima completo. Os quantis longitudinais 25%, 50% e 75% das 152 presenças definem os cortes. Como M e os cortes são derivados do conjunto completo, a transferência é interna à região conhecida.
- Fundo sem reposição, excluídas células com ocorrência, semente 71044. Amostragem uniforme **dentro** de cada bloco com até 1.000 células. Na margem adicional, o segundo bloco contém somente 505 células elegíveis. A sensibilidade combina ampliação geográfica e alteração da composição/ponderação do fundo. O desenho não estima esforço ou autocorrelação residual.
- Calibração ENMeval 2.0.6, maxnet 0.1.4, L/LQ e regularizações 1/2. Avaliação com o fundo da partição retida e clamping habilitado. Critérios ordenados antes da leitura de AUC: omissão P10 máxima, omissão P10 média, número de coeficientes, regularização decrescente e identificador. A validação e a escolha compartilham os blocos. O diagnóstico de novidade é univariado e usa presenças e fundo dos três blocos de treino.
- O mesmo estimador maxnet refaz o ajuste final com ambos os fundos para a análise de sensibilidade. Comparação por célula no domínio principal, diferença absoluta da adequabilidade e discordância binária. P10 é o quantil amostral tipo 7 nas presenças de treino; cada ajuste tem seu próprio limiar. As frações do mapa são contagens de células, sem ponderação de área.
- MaxEnt Java 3.4.4, JDK 17.0.21.1+2, JAR SHA-256 `4c856e55412f70c5597b03cf9aaaf27e0782e0921f937262273b68bdcb8fee5e`. Entrada SWD com as mesmas células do ajuste final do maxnet. A execução usa ajuste integral e produz métricas de treino, não uma estimativa de transferência.

## Reprodução local

Na revisão do PR #48, a coleta ampliada foi auditada separadamente com
`scripts/automacao/gbif_v071.js` e `scripts/R/auditar_ampliacao_v071.R`.
O [protocolo com DOI](gbif-v071-download.md) descreve a coleta autenticada pendente.
Para reproduzir a cartografia, execute `scripts/automacao/cartografia_v071.ps1` e
compare as entradas com `caso-v071-cartografia.sha256`. A Natural Earth 1:50 milhões
fornece países e rios em domínio público. A camada RESOLVE 2017, obtida pelo
serviço ArcGIS, foi simplificada em 0,02° para a auditoria de ecorregiões e não é
distribuída aqui. Áreas sobrepostas ou sem interseção são classificadas como
ambíguas ou sem cobertura. Use a geometria original para decisões de fronteira.
[Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) · [RESOLVE 2017](https://developers.google.com/earth-engine/datasets/catalog/RESOLVE_ECOREGIONS_2017)

Para conferir o ajuste sem sobrescrever produtos, defina `V071_RESULTADOS`
e `V071_LOCAL` para uma pasta de trabalho separada. Se as entradas estiverem em
outro diretório, aponte `V071_INSUMOS` para ele. O script valida SHA-256 antes do ajuste.
A auditoria confirmou as mesmas 23.943 células completas na grade de previsão
e na máscara do ENMeval. A equivalência máxima das previsões do refit maxnet e do
modelo ENMeval foi zero nesse conjunto de células, na execução conferida.
Na execução com máscara unificada, o candidato escolhido permaneceu LQ/RM 2 e a
omissão de cada bloco foi preservada. A AUC média passou de 0,6430 a 0,6438 e a
AUC no bloco 3, de 0,5410 a 0,5432. O AICc também sofreu pequenas alterações.
As tabelas originais continuam no livro e as tabelas `calibracao-mascara-unificada.csv`
e `avaliacao-mascara-unificada.csv` permitem comparar a conferência.
O script Java é uma receita congelada para LQ/RM 2 e 152/4.000, com caminhos locais
configuráveis por `-Local` e `-Tabela`.

Com os insumos arquivados em `dados/brutos` e os pacotes definidos em `renv.lock`, execute na raiz:

```sh
Rscript scripts/R/caso_v071.R
Rscript scripts/R/figuras_v071.R
Rscript tests/verificar_caso_v071.R
```

A etapa Java usa `scripts/MaxEnt/caso-v071.ps1`, com parâmetros para o executável e o JAR oficial. As tabelas agregadas em `resultados/caso-v071/` e as figuras compõem a versão para revisão. `sessao-r.txt` registra versões de R, terra, sf, ENMeval, maxnet e demais bibliotecas da calibração. Os dados exatos só estão acessíveis com o instantâneo local; nova consulta ao índice não garante repetição do mesmo conjunto.
