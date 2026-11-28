# Protocolo ODMAP — transferência futura

**Overview.** Onde mudam a adequabilidade associada à chuva e sua sazonalidade e as classes do P10 do complexo *Ramphastos tucanus* sensu lato, mantendo fixa a função contemporânea? A comparação é condicional a cada campo climático. Nenhuma hipótese exige uma direção de mudança.

**Data.** Usar precipitação mensal WorldClim 2.1 CMIP6 a 10′, SSP1-2.6, SSP2-4.5 e SSP5-8.5, em 2041–2060, 2061–2080 e 2081–2100. Escolher MIROC6 e MRI-ESM2-0 pela avaliação histórica na Amazônia brasileira (Monteverde et al. 2022) e IPSL-CM6A-LR como contraste de outra família e de sensibilidade climática global, sem pressupor uma direção regional da chuva. Os três têm combinações mensais anunciadas no catálogo. Esta seleção de conveniência científica não delimita o universo dos GCMs. Registrar URL, tamanho, data e SHA-256 antes de usar cada arquivo. Manter rasters privados, sujeitos aos termos WorldClim e à confirmação de redistribuição.

**Model.** Usar maxnet L RM2 ajustado a 283 presenças e 4.000 células de fundo; BIO12 em mm/ano, BIO15 como 100 × DP amostral / (média mensal + 1 mm). Conservar coeficientes, entropia, saída cloglog, P10 e mínimo de treino. Nenhum reajuste. Verificar manifesto contemporâneo e paridade com a previsão aprovada.

**Assessment.** Conferir as 12 bandas, não negatividade, CRS, resolução e alinhamento. WorldClim 2.1 já é a referência dos produtos futuros. Não aplicar a ponte entre versões usada no paleoclima. Medir novidade marginal e fora da envoltória no espaço dos dois preditores, usando o domínio ambiental do ajuste. Confrontar projeções com e sem clamping.

**Prediction.** Usar a janela histórica de transferência de 82° O a 43° O e 20° S a 12° N e relatar M separadamente. Comparar apenas células com previsão nos dois períodos e distinguir área excluída. Calcular ganhos, perdas, estabilidade e mudança líquida em km² por área de célula, além de concordância entre GCMs de cada SSP/horizonte na cobertura em comum. A amplitude entre modelos é descritiva. Centroides podem sintetizar deslocamento geométrico, mas não trajetórias, e são dispensáveis se a classificação ou cobertura for instável.

Catálogo: https://worldclim.org/data/cmip6/cmip6_clim10m.html

## Inventário de fontes e disponibilização

- **WorldClim 2.1 mensal CMIP6.** O catálogo de 10′ informa o total mensal em mm e a documentação geral informa correção contra WorldClim 2.1. O [manifesto](../../resultados/futuro-v010/fontes.csv) registra as 27 URLs, timestamps, tamanhos e hashes. Uso acadêmico pelo [WorldClim](https://worldclim.org/about.html), com redistribuição e uso comercial sujeitos a permissão e aos [termos CMIP6](https://pcmdi.llnl.gov/CMIP6/TermsOfUse/TermsOfUse6-1.html). Nenhum GeoTIFF de entrada ou de previsão é incluído na entrega pública.
- **Modelo e máscaras contemporâneos.** Produtos congelados da v0.7.1 e climatologia WorldClim 2.1 1970–2000. O protocolo contemporâneo rege os objetos e as ocorrências. Redistribuição dos objetos e dos insumos depende de autorização.
- **Figuras e tabelas agregadas.** Produtos da prova acadêmica privada, gerados com R, terra e mapas de limites do pacote maps. As permissões da edição pública precisam ser confirmadas por produto.
- **Literatura do desenho.** ScenarioMIP (O’Neill et al. 2016), IPCC AR6 WGI, avaliação de precipitação amazônica (Monteverde et al. 2022) e observação de mudanças de distribuição altitudinal de aves neotropicais (Forero-Medina et al. 2011). A avaliação histórica de GCMs não valida a projeção futura da chuva.
- **Limites da análise.** A escolha não pesa GCMs por independência, nem amostra a variabilidade interna de cada modelo. O P10 e o mínimo vêm da referência. Sem centroides, pois o sinal depende de GCM e limiar e não há hipótese de deslocamento independente. No mapa comparativo, cada cenário usa a cobertura em comum com o presente, com a unanimidade calculada apenas onde os três GCMs têm previsão.

A execução usou R 4.5.3, terra 1.9.50 e maxnet 0.1.4. Arquivos mensais verificados pelo catálogo, campos do manifesto e leitura raster. A paridade conferiu o RDS original e o pacote derivado por SHA-256, preservando coeficientes e entropia. O comportamento do valor sem precipitação segue a função BIO15 já empregada no paleoclima: meses completos com média zero são excluídos do preditor sazonal.

As 27 grades de transição foram conferidas diretamente contra os rasters contínuos e as áreas em km². Os nomes internos das bandas podem carregar o prefixo 2.5m do produto de referência. O procedimento confere a resolução efetiva de 10′ pela geometria e identifica os doze meses pelo sufixo, sem inferir resolução a partir do rótulo.
