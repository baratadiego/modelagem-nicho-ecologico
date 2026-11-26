# Base ampliada de Ramphastos tucanus

## Solicitação com DOI pelo autor

1. Entre na sua conta em [GBIF Download](https://www.gbif.org/occurrence/download/request). Use *Ramphastos tucanus* Linnaeus, 1758, confira a chave da taxonomia Backbone 2478774, inclua descendentes e faça a busca sem restrição política inicial. Confira qual taxonomia a interface aplica. As chaves do Catalogue of Life diferem das chaves Backbone.
2. Aplique presença, coordenadas disponíveis, sem sinalização geoespacial geral, 2001–2025 inclusive. Confira a prévia por país, ano, fonte, licença e táxon. Preserve nessa solicitação registros sem incerteza para medir o efeito da ausência desse metadado. Para reproduzir a triagem da paginação, filtre localmente incerteza de 1–5.000 m. Separe registros sem incerteza e intervalos mais permissivos para sensibilidade. Abra uma segunda consulta, com os mesmos critérios, para avaliar 1970–2000 separadamente.
3. Escolha **Darwin Core Archive (DWCA)**. Guarde a chave do download, DOI, data, filtros, taxonomia, arquivo de citações por conjunto, dados interpretados e verbatim. Registre SHA-256 do ZIP e mantenha-o em armazenamento restrito. Compare o novo instantâneo com a busca paginada antes de adotar a base.
4. Pela API, o [molde JSON](gbif-v071-download.json) equivale aos predicados de aquisição principal. Copie-o para uma pasta privada, inclua `creator` com seu usuário e `notificationAddresses` apenas se necessário, e envie por conexão HTTPS autenticada. No Windows, execute o comando abaixo. O curl pede a senha interativamente quando se fornece apenas o usuário. A requisição autenticada ainda depende da ação do autor. [Documentação oficial](https://techdocs.gbif.org/en/data-use/api-downloads)

```powershell
curl.exe --fail-with-body --user SEU_USUARIO_GBIF -H "Content-Type: application/json" --data-binary "@.trabalho-local/gbif-download-privado.json" https://api.gbif.org/v1/occurrence/download/request
```

## Auditoria e decisões de inclusão

- A paginação pública delimitada por incerteza declarada de 1–5 km retornou 5.244 linhas distintas por chave GBIF, com offsets de 0 a 5.100, última página com 144 linhas, sem DOI. Os JSON e as chaves ficam locais. As tabelas agregadas de `resultados/caso-v071` registram hashes, taxonomia, país, ano, conjunto, tipo e licença. Uma consulta mutável pode produzir uma lista diferente mesmo com a mesma contagem.
- O conceito amplo de *R. tucanus* inclui populações tratadas como *cuvieri* e *inca* em listas que as classificam como subespécies. A BirdLife trata *R. cuvieri* como espécie separada. Preserve o nome original, o nome aceito, as chaves taxonômicas e os metadados do publicador. Para a base definitiva, revise casos infraespecíficos e sinônimos registro a registro, construa coortes sob os dois conceitos e avalie discordâncias geográficas. A triagem conservadora do capítulo usa a chave exata e não resolve a identidade desses registros. [Checklist H&M4](https://www.aviansystematics.org/checklist?viewfamilies=94) · [BirdLife DataZone](https://datazone.birdlife.org/species/factsheet/red-billed-toucan-ramphastos-tucanus)
- Diferencie duplicatas exatas por GBIF ID de replicação espacial. Compare `occurrenceID`, `eventID`, `catalogNumber`, data, conjunto, instituição e coordenadas para reconhecer o mesmo evento republicado. Audite cativeiro, localidade versus coordenadas, mar, sinais e inversões, sedes administrativas, latitude/longitude arredondadas, incerteza em relação à resolução e datas imprecisas. Registros atípicos permanecem pendentes de inspeção da evidência primária. Uma redução a uma ocorrência por célula opera na escala climática e pode ocultar duplicação de listas ou viés de acesso.
- Use os relatórios por país/ano/ecorregião e no espaço climático para decidir onde faltam dados. Conte células retidas e distribua as perdas por setor e fonte. Frequência de observações depende de esforço, detecção e abundância. Para um fundo de grupo-alvo, escolha aves registradas pelos mesmos protocolos, fontes e recortes temporais. Para estimar esforço, solicite eBird EBD e dados de amostragem e use listas completas, deduplicadas contra o GBIF, estratificando duração, distância, número de observadores e horário. A auditoria atual diagnostica concentração, sem estimativa de esforço.

## Atribuição por conjunto e publicação

`gbif-atribuicoes.csv` reúne os 37 conjuntos da consulta, com título, link do
publicador, DOI de conjunto e citação declarada quando disponíveis no índice.
O DOI de um conjunto é distinto do DOI do futuro download.

O inventário identificou observações registradas no mesmo evento em 228 linhas
além da primeira ocorrência daquele evento no mesmo conjunto. Essa contagem
sinaliza grupos para inspeção, pois um evento pode conter registros legítimos
distintos. Em 36 linhas a data não começa com ano, mês e dia. A janela de
auditoria contém todos os pontos paginados. Esses critérios gerais deixam
pendente a verificação de localidades e identificações na fonte. Consulte
`gbif-indicadores.csv` e `gbif-taxonomia.csv`.

Use `gbif-fontes.csv` para listar chaves dos conjuntos por licença e tipo, consulte cada página de conjunto no GBIF e use a citação dos publicadores fornecida pelo DWCA. Cite o DOI do download e identifique sua data de acesso. Trate CC BY-NC conforme restrições de uso comercial e atribuição, CC BY conforme atribuição e CC0 com indicação de fonte para rastreabilidade. Coordenadas, identificadores de ocorrência e cópias do DWCA permanecem locais nesta etapa. A aprovação para publicar figuras agregadas ou disponibilizar dados em repositório aberto depende das permissões aplicáveis aos produtos específicos. [Guia de citações GBIF](https://www.gbif.org/citation-guidelines)

O WorldClim permite uso acadêmico e mapas para artigos acadêmicos, e exige autorização prévia para redistribuição de dados ou uso comercial. Cite a versão e a fonte. O contexto da Natural Earth é de domínio público. [WorldClim](https://worldclim.org/about.html) · [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/)
