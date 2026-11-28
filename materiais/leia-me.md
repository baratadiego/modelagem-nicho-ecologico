# Materiais complementares da v0.9.1

## Comece sem dados privados

Instale o R 4.5.3. Abra o terminal na raiz desta pasta de materiais. Os dois roteiros novos usam exclusivamente funções incluídas na distribuição padrão do R. Execute com uma biblioteca vazia para confirmar que nenhum pacote adicional é necessário.

```sh
Rscript --vanilla capitulos-29-34/transferencia.R saida-transferencia
Rscript --vanilla capitulos-36-38/fundo.R saida-fundo
```

**Capítulos 29–34.** A primeira prática gera precipitação mensal fictícia em uma grade de 20 × 20 células. Aplica uma razão de mudança, deriva chuva anual e sazonalidade, projeta um GLM fixo, diagnostica novidade univariada e compara áreas com P10 comum. Abra `areas.csv`, `comparacao.csv` e `comparacao.png`. A parte da grade com reconstrução ausente fica em branco. Explique por que removê-la do denominador difere de classificá-la abaixo do limiar. A prática compara campos sintéticos e não tem reconstrução de circulação geral, novidade multivariada ou paleolitoral.

**Capítulos 36 e 38.** A segunda prática cruza dois domínios de disponibilidade com duas fórmulas logísticas. Abra `avaliacao.csv`. Compare primeiro fórmulas dentro do mesmo domínio e depois domínios dentro da mesma fórmula. Repare no teste comum e no P10 recalculado no treino. A resposta é simulada e não caracteriza preferência, causalidade, ocupação ou o desempenho dos ajustes maxnet reais.

## Usar os percursos originais

Nos dois exercícios independentes, o ajuste é um GLM binomial com dados simulados. No exercício de fundo, os zeros são rótulos simulados. O contraste usa um único sorteio pareado, então sua diferença de AUC não mede variação entre sementes. No temporal, BIO15 usa o desvio-padrão mensal amostral dividido pela média mensal acrescida de 1 mm, vezes 100. A comparação de áreas usa apenas células válidas nos três campos. A e B são campos sintéticos. O diagnóstico de novidade é univariado. Uma extensão possível seria comparar as combinações de BIO12 e BIO15 com a envoltória do treino.

O arquivo de materiais inclui o manifesto por capítulo. Para o percurso com pacotes externos, use uma cópia **autorizada** do repositório completo. Na raiz, execute `renv::restore()` e `renv::status()`. O `renv.lock` e o bootstrap constam no repositório. Para pacotes compilados, instale as ferramentas da plataforma e as bibliotecas GDAL, GEOS e PROJ quando solicitadas. O Capítulo 17 identifica a distribuição MaxEnt Java e o JDK usados. O Capítulo 4 identifica Wallace e descreve a obtenção autorizada. As consultas do GBIF são dinâmicas e uma nova consulta terá sua própria proveniência.

No ZIP complementar, a pasta `percurso-r/` também inclui o lockfile, o bootstrap do renv, os blocos dos capítulos 9–26 e os scripts dos percursos fictícios. A partir dessa pasta, use `Rscript -e "renv::restore(prompt = FALSE)"`. Depois rode os blocos em ordem, ou os testes `tests/verificar_v05.R`, `tests/verificar_v06.R` e `tests/verificar_v07.R`. Para encadear v0.5 e v0.6, defina `V05_SAIDA=dados/processados/cap-v05-v06-ficticio` antes do primeiro teste e use o mesmo diretório de trabalho. Não use uma pasta de saída já existente.

Os protocolos do projeto descrevem os insumos históricos e seus hashes. Os arquivos de ocorrência, os rasters ambientais originais, os RDS históricos e o JAR do MaxEnt não integram este pacote. As duas práticas acima geram seus dados localmente e não reproduzem os estudos de caso reais.

As práticas complementares de [precipitação e limiares](capitulos-10-25/atividade.md) incluem um gráfico reproduzível em R base e a alternativa estática do laboratório espacial.

Para clima futuro, use a [atividade de transferência e áreas dos capítulos 35–40](capitulos-35-40/atividade.md). Ela distingue obtenção autorizada e exercício fictício offline.
