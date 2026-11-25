# Execução exploratória do Capítulo 4

## Visão geral

Sessão local de 24/11/2026 para demonstrar modelagem climática de *Ramphastos tucanus*. O desenho segue os campos principais de ODMAP. R 4.5.3, Wallace 2.2.1, ENMeval 2.0.6, maxnet 0.1.4 e Playwright 1.65.1. A semente R usada ao iniciar o Shiny foi 20261124.

## Dados

A rotina `scripts/R/preparar_cap04.R` aplicou filtros explícitos à consulta GBIF. Dos 472 registros recuperados, 427 passaram pelos filtros, 348 tinham coordenadas distintas e 152 permaneceram após atribuir um ponto por célula climática. A distância de filtragem de 20 km reteve 119 localidades. Consulte `dados/metadados/cap04-amostra.md`, `cap04-amostra.csv` e `cap04-entradas.sha256` para proveniência, contagens e integridade das entradas.

O WorldClim 2.1 representa 1970–2000. Foram usadas quatro variáveis a 10 minutos de arco: BIO1, BIO4, BIO12 e BIO15. As observações são posteriores à climatologia e concentradas nos anos mais recentes, com cobertura geográfica desigual.

O Wallace construiu um polígono convexo mínimo com buffer de 1 grau e amostrou 10.000 de 21.875 células disponíveis. O recorte funciona como hipótese geométrica de área de calibração. A rotina exibiu um aviso de CRS porque o polígono gerado não declarou o sistema de coordenadas. O shapefile exportado não inclui `.prj`. As coordenadas vêm dos valores de longitude e latitude do CSV WGS 84. Verifique essa convenção antes de atribuir EPSG:4326 no QGIS. O GeoTIFF preserva o CRS da grade de preditores.

## Ajuste e avaliação

Usamos classes L e LQ, regularização 1 e 2, clamping ligado no ajuste e quatro blocos espaciais. O Wallace exportou 119 presenças, divididas em 30, 30, 30 e 29, e 10.000 pontos de background, divididos em 1.724, 5.000, 685 e 2.591. As tabelas publicáveis nesta pasta registram os resultados exatos, sem coordenadas individuais.

## Previsão

Foi mostrado o modelo linear de referência L com regularização 1, saída cloglog contínua e sem limiar. O GeoTIFF tem 21.875 células previstas, com valores entre 0,1114558 e 1. No Wallace 2.2.1, o módulo de visualização de `maxnet` calcula a previsão com clamping desligado mesmo quando o ajuste usa clamping. A diferença máxima observada em relação à previsão com clamping foi 0,01649637. O relatório R Markdown gerado pelo Wallace usa `clamp = TRUE` no trecho de previsão e precisa dessa correção para reproduzir o mapa da interface.

## Arquivos e repetição

`cap04-local/verificacao-final/` contém as exportações originais, incluindo os CSVs de ocorrências, background, partições, métricas e metadados, o polígono, os rasters recortados, o GeoTIFF de adequabilidade, o ZIP de curvas, duas sessões RDS e o R Markdown. Os arquivos locais carregam dados de origem e ficam fora do Git.

As execuções Shiny repetidas com a mesma semente, entradas e versões produziram partições, métricas por modelo, métricas por bloco e GeoTIFF idênticos byte a byte. A repetição independente por `scripts/R/verificar_cap04.R` confirmou as métricas e reproduziu a adequabilidade sem clamping com diferença máxima de aproximadamente 2,98 × 10⁻⁸ entre células. A demonstração não inclui avaliação externa ou análise de sensibilidade da área de calibração.

O Wallace reabriu o RDS do ajuste e exibiu os grupos espaciais. Ao recalcular o mapa após reabrir, o aplicativo falhou com `NULL value passed as symbol address`. Para reprodução fora da sessão, use os CSVs e GeoTIFFs exportados com o script de verificação. Conserve o RDS junto aos demais produtos.

O script `scripts/R/figuras_cap04.R` lê os CSVs de avaliação e o GeoTIFF já gerados. Ele confere a grade WGS 84 e as 21.875 células previstas antes de gerar o mapa científico. O contorno de referência do pacote `maps` é esquemático. A figura de desempenho compara AUC média, omissão P10, diferença para o menor AICc e AUC por bloco. Nenhuma dessas figuras depende de reajustar os modelos.
