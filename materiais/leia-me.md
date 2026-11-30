# Materiais complementares da v0.10.1

## Práticas autocontidas

Use R 4.5.3 ou versão compatível. Abra o terminal na raiz do ZIP extraído. No repositório completo, entre em `materiais/` para executar os mesmos comandos. Escolha pastas novas de saída.

```sh
Rscript --vanilla capitulos-10-25/precipitacao.R perfis.svg
Rscript --vanilla capitulos-29-34/transferencia.R saida-transferencia
Rscript --vanilla capitulos-35-40/transicoes.R transicoes.png
Rscript --vanilla capitulos-36-38/fundo.R saida-fundo
```

- **Capítulos 10 e 23.** Chuva fictícia e efeitos do limiar. O script verifica os totais e gera `perfis.svg`. Requer suporte a Cairo para SVG. [Roteiro](capitulos-10-25/atividade.md).
- **Capítulos 27–31.** Clima fictício e transferência de um GLM. A prática gera `areas.csv`, `comparacao.csv` e `comparacao.png`. Células ausentes ficam fora das comparações.
- **Capítulos 32–35.** Transições de cinco células fictícias e área comum. A prática imprime as classes, ganhos, perdas e saldo e gera `transicoes.png`. [Roteiro](capitulos-35-40/atividade.md).
- **Capítulos 37 e 39.** Contraste fictício de fundo e preditor com teste comum. Abra `avaliacao.csv`. A pasta `capitulos-36-38/` preserva o endereço do roteiro anterior à inserção da Parte VII. A numeração editorial vigente é 37 e 39.

Os exercícios são independentes e geram dados didáticos. O GLM simulado dos roteiros de fundo e transferência permite isolar decisões metodológicas. As investigações reais têm protocolos próprios.

## Percursos com pacotes externos

No ZIP, entre em `percurso-r/`. Essa pasta contém o lockfile, o bootstrap do renv e os blocos dos capítulos 9–24. Execute `Rscript -e "renv::restore(prompt = FALSE)"`. O repositório completo usa a mesma instrução na raiz. Bibliotecas de sistema e ferramentas de compilação variam por plataforma.

Para executar os testes das sequências fictícias, use `Rscript tests/verificar_v05.R`, depois `Rscript tests/verificar_v06.R` e `Rscript tests/verificar_v07.R`. Para encadear v0.5 e v0.6, defina `V05_SAIDA=dados/processados/cap-v05-v06-ficticio` antes da primeira execução. Use pasta de saída nova. Wallace e MaxEnt Java têm requisitos próprios nos capítulos 4 e 17.

## Reprodução das investigações científicas

Use uma cópia autorizada do repositório completo e siga os protocolos e manifestos. A obtenção de novas ocorrências produz uma amostra com proveniência própria. Os objetos congelados, rasters ambientais, RDS históricos, coordenadas restritas e JAR do MaxEnt são insumos externos ao ZIP. Consulte as cadeias transitivas em [DEPENDENCIAS.md](DEPENDENCIAS.md).
