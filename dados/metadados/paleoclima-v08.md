# Protocolo ODMAP da aplicação paleoclimática

## Objeto, dados e modelo

A [pergunta e o inventário](plano-paleoclima-v08.md) delimitam o contraste contemporâneo/paleo para *Ramphastos tucanus* sensu lato. A calibração permanece em M, no RDS maxnet L/RM 2 estimado com 283 presenças e 4.000 células de background da v0.7.1. O manifesto contemporâneo é conferido por tamanho e SHA-256. O RDS completo de origem fornece os intervalos e a envoltória do treino efetivo. A previsão foi reproduzida em 16.423 células com erro máximo zero.

Arquivos oficiais WorldClim 1.4 e 2.1 e quatro combinações CCSM4/MIROC-ESM com 6 ka e LGM (~21–22 ka), todos com 12 precipitações mensais em mm a 10′. O [inventário dos ZIP](../../resultados/paleoclima-v08/fontes.csv) registra URLs, tamanhos e SHA-256. Ausência de LIG, PaleoClim e CHELSA-TraCE21k nas projeções foi decisão de comparabilidade. A resolução, os algoritmos de redução de escala, as janelas temporais e as licenças devem ser conferidos por produto antes de combinar catálogos. As condições do artigo que descreve um produto não substituem a licença dos arquivos. [WorldClim](https://worldclim.org/about.html) · [PaleoClim](https://doi.org/10.1038/sdata.2018.254) · [CHELSA-TraCE21k](https://doi.org/10.16904/envidat.211)

## Harmonização e projeção

1. Projeção numa janela de 82° W a 43° W e 20° S a 12° N em WGS 84. Cropping na grade comum de 10′, sem interpolação. O código interrompe quando CRS, resolução, extensão ou origem do recorte não coincidem. A cartografia Natural Earth 1:50 milhões é atual e de domínio público. [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/)
2. Por mês, razão paleo/WC1.4 aplicada ao mês WC2.1. BIO12 soma os 12 meses. BIO15 usa o desvio padrão amostral dividido pela média mensal mais 1 mm, vezes 100, conforme a auditoria numérica da v2.1. Os produtos foram verificados quanto a faixa física, ordem mensal, NoData e identidade da grade. Meses com denominador nulo ou ausência de baseline ficam sem emenda. Nenhuma suposição de estabilidade da linha costeira.
3. A cobertura nativa de precipitação é uma máscara operacional por cenário. A presença de dados apenas no paleo, especialmente nas margens oceânicas no LGM, é compatível com área potencialmente emergida. Validação de paleolitoral exigiria paleotopografia independente. O inverso indica cobertura apenas atual e pode incluir lacunas do produto. O recorte comum exclui também células com dados em ambas as épocas mas sem baseline harmonizável. No LGM elas somam cerca de 453 mil km².
4. Clamping ligado e desligado, saída cloglog, P10 0,412061132050961 e mínimo 0,168386764359482, fixados no treino. Novidade estrita por mínimo/máximo do treino efetivo e nova combinação pela envoltória convexa bivariada. A envoltória não caracteriza a densidade interna dos dados. Mantêm-se escores em novidades, assinalados no mapa de diagnóstico. Comparações P10 usam áreas reais da grade com `terra::cellSize(unit = "km")`, sem aproximação por contagem.
5. Acordo entre os dois GCMs por época, escore contínuo e classes no P10, divergência de baseline usando os campos legados sem a ponte, recorte em M e diferença de projeção com e sem clamping. Retirar as 23 células de treino explicitamente rotuladas *cuvieri* usa a mesma configuração e o mesmo fundo em ajuste secundário. Compara cenários de etiquetas a P10 fixo de referência. Os registros de espécie agregada podem conter múltiplos conceitos, e o contraste não permite inferir adaptação ou nicho separado de *cuvieri*. A análise principal mantém a seleção de variáveis do RDS. Execução determinística, sem novos sorteios.

## Reprodução local

Na raiz, com o cache e o caso contemporâneo já disponíveis, execute:

```powershell
powershell -NoProfile -File scripts/automacao/obter_paleoclima_v08.ps1
Rscript scripts/R/paleoclima_v08.R
Rscript scripts/R/revisar_paleoclima_v08.R
Rscript tests/verificar_paleoclima_v08.R
Rscript scripts/R/figuras_paleoclima_v08.R
quarto render --to html
```

O script de obtenção limita seis URLs e usa cache. Para repetir o mesmo conjunto, confira os hashes arquivados antes de usar uma nova cópia. Os scripts usam `V08_CASO`, `V08_CACHE`, `V08_CLIMA`, `V08_LOCAL`, `V08_RESULTADOS` e `V08_FIGURAS` para redirecionar os caminhos. As versões executadas de R e pacotes estão em `resultados/paleoclima-v08/sessao-r.txt`. Os GeoTIFFs e o RDS de mapas ficam em `.trabalho-local/paleoclima-v08/`, com [manifesto dos produtos](../../resultados/paleoclima-v08/manifesto-produtos.csv). Só tabelas agregadas, figuras e scripts entram no Git. As figuras de página e as prévias reduzidas estão em `figuras/mapas/`.

## Revisão focal

Com os produtos e ZIP em cache, execute apenas `scripts/R/revisar_paleoclima_v08.R`, o teste focal e a rotina de figuras. A revisão confere os hashes dos mapas originais antes e depois. Ela diagnostica motivos de ausência na área com clima paleo nativo e BIO contemporâneos, audita razões mensais sem truncar os extremos originais e compara atenuação de razões com pseudocontagem de 5 mm. O WorldClim declara explicitamente a referência 1.4 para o produto paleo. A passagem para a referência 2.1 é uma hipótese adicional de transporte da razão mensal. [Dados WorldClim](https://worldclim.org/data/v1.4/paleo1.4.html) · [Redução de escala](https://worldclim.org/data/downscaling.html)

A análise espacial separa M e a janela completa. Para transições, restringir ao suporte conjunto exige presença no interior da envoltória para ambas as épocas; para desacordo, para ambos os GCMs na mesma época. Para estabilidade em três cortes, exige-se suporte em todos os cortes do cenário e, na interseção, nos dois GCMs. Os denominadores e as áreas retiradas estão nas tabelas `revisao-transicoes.csv`, `revisao-acordo.csv` e `revisao-estabilidade.csv`. O RDS local da revisão contém a contagem de cortes acima do P10 e a concordância dos GCMs. As previsões originais permanecem arquivadas, inclusive nas áreas de novidade.
