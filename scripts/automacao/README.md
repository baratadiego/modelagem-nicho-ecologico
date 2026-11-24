# Verificação da interface Wallace

Instale as dependências JavaScript na raiz com `npm ci`. Inicie o Wallace em outro terminal com `Rscript scripts/Wallace/iniciar_wallace.R` após restaurar o ambiente `renv` e configurar `JAVA_HOME`. Execute `npm run verificar:wallace` para abrir a aplicação local no Chrome via Playwright, conferir o título e guardar uma captura original. A rotina verifica somente a interface inicial; não representa uma modelagem concluída.

As capturas de análises devem ser obtidas durante sessões reais, com resolução e parâmetros registrados, e mantidas em `screenshots/originais/`. Anotações devem ir para `screenshots/anotadas/`.

## Executar o Capítulo 4

Após `renv::restore()`, execute `Rscript scripts/R/preparar_cap04.R --baixar`. Guarde as respostas do GBIF para repetir a mesma amostra. Inicie uma nova sessão do Wallace com `WALLACE_SEED=20261124` no ambiente do processo R. Configure também `RSTUDIO_PANDOC` para o diretório do executável Pandoc se o exportador R Markdown não o localizar.

Em outro terminal, execute `npm run executar:cap04`. Use `WALLACE_URL` para indicar o endereço local se mudar a porta. `CAP04_OUTPUT` e `CAP04_SCREENSHOTS` mudam os diretórios de exportação e captura. Execute `Rscript scripts/R/verificar_cap04.R` para repetir o ajuste com os arquivos exportados e comparar a previsão.

Para verificar a abertura de uma sessão salva, configure `CAP04_SESSION` com o caminho do RDS após o ajuste e execute o mesmo comando em uma sessão nova do Wallace. A automação verifica as partições restauradas. O recálculo do mapa após recarga falhou no Wallace 2.2.1. Use as partições e os rasters exportados para refazer o ajuste e a previsão em R. Os resultados e as limitações estão em `resultados/README.md`.
