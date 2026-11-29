# Estudos de caso v0.9

O [plano registrado antes da consulta](plano-casos-v09.md) define perguntas e condições para o ajuste. Consulte os capítulos 41 a 46 da edição atual para a interpretação dos resultados. As decisões abaixo seguem os componentes de visão geral, dados, modelo, avaliação e previsão do ODMAP.

## Ocorrências e condições de uso

A API do GBIF foi consultada em 27/11/2026. Os scripts registram as chaves aceitas, URLs com parâmetros e respostas. A busca usou coordenadas disponíveis, status de presença, ausência de alerta geoespacial no índice e anos 2000 a 2025. Uma consulta paralela exigiu incerteza declarada entre 1 e 5.000 m. Essa restrição é uma triagem conservadora e dependente da documentação do provedor. A contagem de ocorrências não mede esforço nem independência amostral. A chave taxonômica indica correspondência com o índice. Os arquivos locais e seus hashes constam no [manifesto GBIF](../../resultados/casos-v09/manifesto-gbif.csv). A consulta é dinâmica e a versão salva não tem DOI de download.

Somente para *Rupicola rupicola* foram obtidos registros individuais, em duas páginas. Deduplicamos posição depois de checar evento, data, status, chave, restrições textuais de cativeiro, precisão e coordenadas. Os [publicadores e licenças das células retidas](../../resultados/casos-v09/rupicola-fontes.csv) incluem CC0, CC BY e CC BY-NC. O repositório oferece tabelas agregadas, figuras e instruções. Os registros individuais ficam no arquivo local. Para o uso das ocorrências originais, consulte a licença de cada conjunto e atribua seus publicadores. Para *Harpia harpyja*, a saída pública contém totais e a consulta nunca extrai linhas individuais. Nos outros casos, as facetas são agregadas por país ou mês.

## Modelo, avaliação e previsão

- **Tucano.** A síntese reúne produtos aprovados. O [ODMAP contemporâneo](caso-ampliado-v071.md) descreve o treino com 283 presenças e 4.000 células de fundo. O [ODMAP paleoclimático](paleoclima-v08.md) descreve a harmonização, limiares do presente, recorte, novidade e concordância. Modelagem preservada.
- **Galo-da-serra.** As ecorregiões RESOLVE 2017 dão duas hipóteses sobre M. A cartografia Natural Earth contextualiza a comparação. Usamos BIO12 e BIO15 do WorldClim 2.1 a 10′, WGS84, entre 74° O e 49° O, 7° S e 11° N. As normais são de 1970–2000, anteriores à maior parte dos registros. O contraste descreve macroclima de referência. Relevo, sítios de reprodução e disponibilidade atual de habitat requerem outros preditores. Os hashes climáticos e cartográficos existentes são verificados na execução. Natural Earth é de domínio público. Verifique as condições do [WorldClim](https://worldclim.org/about.html) e das [ecorregiões](https://developers.google.com/earth-engine/datasets/catalog/RESOLVE_ECOREGIONS_2017) antes de redistribuir os insumos.
- **Contraste de M.** Com semente 90591, as 18 presenças são fixas. Quatro faixas longitudinais são avaliadas por retenção de uma faixa de cada vez. O fundo de avaliação em M1 é o mesmo para ambos os modelos e fica fora dos fundos de treino. Cada faixa fornece 139 células para cada fundo, e três faixas fornecem 417 células por ajuste. A classe linear, RM 2, a escala de saída e o procedimento de limiar P10 são mantidos. A comparação de escore e classes na interseção M1 usa ajustes exploratórios com as 18 células. AUC, omissão, mediana da diferença absoluta e discordância binária descrevem a sensibilidade ao desenho. As quatro faixas têm só quatro ou cinco células de presença cada. Os resultados sustentam um diagnóstico, com inferência espacial limitada.
- **Harpia.** O contraste clima versus clima e floresta requer coorte autorizada, janela com cobertura anual compatível e blocos geográficos. A auditoria de disponibilidade agregada não estabelece representatividade para reprodução. Nenhum ajuste.
- **Cigano.** As facetas sustentam um diagnóstico de concentração por país. O contraste requer informação de esforço georreferenciada, regiões definidas por sub-bacias conectadas e camada de inundação auditada. Nenhum ajuste.
- **Tesourinha.** As proporções mensais usam os registros com mês conhecido em cada país. A triagem identifica sazonalidade do índice. Uma investigação das populações exige identificadores ou coortes validadas, esforço documentado e teste entre anos ou regiões. Nenhum ajuste.

## Reprodução

Os scripts abaixo são executados a partir da raiz. Recomenda-se preservar o instantâneo local antes de fazer uma consulta nova. As respostas paginadas podem mudar; compare os hashes para saber se a mesma entrada foi usada. Os scripts R utilizam o ambiente do projeto. As versões constam em [sessao-r.txt](../../resultados/casos-v09/sessao-r.txt).

```powershell
.\scripts\automacao\viabilidade_v09.ps1
.\scripts\automacao\obter_rupicola_v09.ps1
Rscript scripts/R/casos_v09.R
Rscript scripts/R/figuras_casos_v09.R
Rscript tests/verificar_casos_v09.R
quarto render --to html
```
