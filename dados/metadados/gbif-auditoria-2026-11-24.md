# Auditoria exploratória de *Ramphastos tucanus* — 24/11/2026

## Proveniência

- Fonte: [API de busca de ocorrências do GBIF](https://api.gbif.org/v1/occurrence/search?scientificName=Ramphastos%20tucanus&limit=1000), consultada em 24/11/2026.
- O parâmetro solicitado foi `limit=1000`, mas a resposta da API continha 300 registros. O total informado pela API nessa consulta foi 92.161. O Wallace, consultado separadamente na mesma data, informou 92.157 registros disponíveis e retornou 1.000. Os conjuntos e momentos de consulta não são idênticos.
- Resposta JSON original preservada localmente em `dados/brutos/gbif-ramphastos-tucanus-amostra-2026-11-24.json`, fora do Git. O comando de obtenção foi `curl -L --fail --output dados/brutos/gbif-ramphastos-tucanus-amostra-2026-11-24.json 'https://api.gbif.org/v1/occurrence/search?scientificName=Ramphastos%20tucanus&limit=1000'`.
- Indicadores calculados por `Rscript scripts/R/auditar_gbif.R <entrada.json> <saida.csv>` e registrados em `gbif-auditoria-2026-11-24.csv`.

## Leitura dos indicadores

Os 300 registros tinham coordenadas, mas 102 repetiam exatamente o par longitude–latitude de outro registro na resposta. Havia 44 sem incerteza informada, 115 com incerteza superior a 1 km e 11 superior a 10 km. Quatro tinham epíteto infraespecífico; a amostra incluía *R. t. cuvieri* e *R. t. tucanus*. Dos 300, 214 eram observações humanas e 86 observações por máquina.

Esses números são diagnósticos da amostra devolvida pela API, não estimativas de qualidade de todos os registros disponíveis. Coordenadas repetidas podem ser observações legítimas do mesmo local; o efeito depende da resolução ambiental e do desenho analítico. Os campos de `issues` do GBIF exigem inspeção caso a caso. Não foi obtido DOI de download para essa consulta exploratória. É preciso definir taxonomia, filtros de qualidade, janela temporal e desenho espacial antes de usar os registros em um modelo.
