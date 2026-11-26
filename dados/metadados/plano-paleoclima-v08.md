# Plano de análise paleoclimática da v0.8

## Pergunta e limites

Em que partes do norte da América do Sul a adequabilidade climática projetada para o complexo *Ramphastos tucanus* varia entre o presente, o Holoceno Médio e o Último Máximo Glacial, e quanto dessa variação depende da reconstrução e da novidade ambiental? O ajuste de referência é maxnet L/RM 2 da v0.7.1, com 283 células de presença e 4.000 de background. Os limiares mínimo e P10 são os de treino contemporâneo. A área de projeção é uma janela fixa de 82° W a 43° W e 20° S a 12° N, distinta de M. Limites de países e rios mostram a geografia atual para orientação.

## Seleção antes de baixar

| Fonte | Período e modelo | Resolução, baseline e uso |
|:--|:--|:--|
| WorldClim 2.1 | 1970–2000 | 10 minutos de arco. Bio12 e BIO15 locais para o presente e validação. Baixar apenas as 12 precipitações mensais, em mm, para a harmonização. |
| WorldClim 1.4 | 1960–1990 | 10 minutos de arco. Baixar precipitação mensal de referência do produto legado. |
| WorldClim paleoclima 1.4 | 6 ka e LGM (~21–22 ka), CCSM4 e MIROC-ESM | Quatro ZIP de precipitação mensal a 10 minutos. O portal disponibiliza campos já reduzidos de escala e indica MIROC-ESM para uso não comercial. Tratar as duas simulações por época como cenários, sem independência probabilística. |
| WorldClim Último Interglacial | ~120–140 ka, simulação de Otto-Bliesner e colaboradores | 30 segundos. Fica fora do conjunto mínimo porque resolução, método e comparabilidade de baseline costeiro requerem auditoria própria. |
| PaleoClim | HadCM3 e produtos de outros intervalos no portal | 2,5 minutos, redução de escala com climatologia atual CHELSA na publicação original, que disponibiliza seus dados sob CC BY. Conferir cada versão e janela antes de reutilizar; sem mistura no contraste CCSM4/MIROC. |
| CHELSA-TraCE21k | Série centenária desde 21 ka, CCSM3 | 30 segundos, orografia e litorais variáveis, redução de escala CHELSA V1.2. O artigo declara CC BY 2.0 para o depósito EnviDat 211; confirmar a licença da edição se usar um produto bioclimático derivado. |

Fontes oficiais e licenças: [WorldClim 2.1](https://www.worldclim.org/data/worldclim21.html) · [WorldClim 1.4](https://worldclim.org/data/v1.4/worldclim14.html) · [Paleoclima 1.4](https://worldclim.org/data/v1.4/paleo1.4.html) · [Condições WorldClim](https://worldclim.org/about.html) · [PaleoClim](https://www.paleoclim.org/) · [CHELSA-TraCE21k](https://doi.org/10.5194/CP-19-439-2023). Arquivos privados, sem redistribuição de rasters WorldClim.

## Compatibilidade e análise

Testar a reconstrução de BIO12 (soma anual, mm) e BIO15 (CV mensal em %) sobre o WorldClim 2.1 local, explicitando o algoritmo e as diferenças numéricas. Em células com baseline, transportar a razão mensal passado/presente 1.4 para a chuva 2.1; usar somente meses com denominador positivo e validar unidades e faixa física. Preservar as células com clima paleo fora da cobertura do presente como categoria separada. Evitar atribuir a diferença de duas máscaras exclusivamente a linha de costa quando não houver evidência independente. Testar campos antigos sem ajuste como cenário de sensibilidade de baseline. Manter as predições com e sem clamping, extremos por variável e envoltória bivariada do treino. Comparar limiares fixos em células comuns e contabilizar áreas reais em km². Para taxonomia, as formas nomeadas no arquivo não resolvem a identificação dos registros de chave exata. Reportar a limitação antes de inferir diferenças entre espécies ou ajustar alternativamente.
