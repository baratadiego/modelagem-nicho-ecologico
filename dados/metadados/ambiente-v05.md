# Insumos e evidências da prática ambiental

Os blocos dos capítulos 9 a 14 foram executados em R 4.5.3 com terra 1.9-50, sf 1.1-3 e maps 3.4.4, no ambiente `renv`. O cenário fictício é inteiramente gerado pelo código. A execução real reutiliza as 31 posições retidas na consulta CC0 de *Ramphastos tucanus* (24/11/2026) e quatro bandas do WorldClim 2.1, 1970–2000, 10 minutos de arco. A origem e as licenças da consulta constam em [cap06-consulta.md](cap06-consulta.md). Os GeoTIFFs preservam os termos do [WorldClim](https://worldclim.org/about.html).

| Insumo local | SHA-256 |
|:--|:--|
| `cap07-cc0-pr19/retidos.csv` | `259fa2ae07a3adf814746ec5ca327863adb2dd46e050eaccbe913a83884974fd` |
| `wc2.1_10m_bio_1.tif` | `f61633ffac9d44ed220442b3f7171a06f931726668bfbe9d07d53700b257d8cf` |
| `wc2.1_10m_bio_4.tif` | `a1bacac2f3d645284ee506fdde14226d7c2cafd5997a2af2f802f45e3550ae19` |
| `wc2.1_10m_bio_12.tif` | `1e823e951ace0186c6eadd7368b4d0385c8f51cc952282c0f2d640bf7790fea5` |
| `wc2.1_10m_bio_15.tif` | `6e16bf2e37752932cdeb2b209d1e06ba1a154ac012c372e56bc98e774cdfa6c6` |

Execute `Rscript tests/verificar_v05.R` na raiz para validar os blocos com o cenário fictício. Para repetir com dados reais, configure `V05_RETIDOS` e `V05_CLIMA` conforme o Capítulo 9. `V05_SAIDA` indica uma pasta local nova. Os caminhos que começam com `dados/processados/cap-v05-` são ignorados pelo Git. O percurso não baixa arquivos. Uma nova consulta CC0 pode produzir outros resultados.

Os produtos versionados são duas figuras de mapas e duas de diagnóstico. Os dados por ocorrência e a grade climática e o CSV de background gerados localmente não são distribuídos pelo repositório. Os recortes de 25 km e 100 km são hipóteses exploratórias, e os pesos de background 4:1 são fictícios. A v0.5 usa os pontos CC0, distintos da amostra histórica do ajuste do Capítulo 4. As modelagens anteriores permanecem preservadas.
