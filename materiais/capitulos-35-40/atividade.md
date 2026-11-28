# Transferência futura com os arquivos do leitor

A atividade científica parte da raiz do repositório com R e renv restaurado. É necessário ter acesso autorizado ao pacote contemporâneo congelado, ao RDS que lhe deu origem e às bandas contemporâneas BIO12 e BIO15. O protocolo lista condições e fontes. Preserve esses insumos em pasta local. O procedimento não recalibra o modelo.

Em PowerShell, obtenha as 27 climatologias mensais oficiais na pasta privada:

```powershell
./scripts/automacao/obter_futuro_v010.ps1
```

Em R:

```r
source("scripts/R/futuro_v010.R")
executar_futuro()
```

O script confere os hashes e escreve rasters e tabelas na pasta privada. Os argumentos de executar_futuro permitem informar caminhos alternativos de cache, caso, saída e clima. O manifesto registra fonte, tamanho, data e SHA-256. Em outro sistema, use os links de precipitação mensal do catálogo 10′ e mantenha os mesmos nomes e campos do manifesto. Os GeoTIFFs futuros e o pacote de calibração não fazem parte desta distribuição.

## Atividade fictícia sem pacotes adicionais

Em um terminal com R padrão, rode o script independente:

```sh
Rscript --vanilla capitulos-35-40/transicoes.R transicoes-ficticias.png
```

A partir da raiz do repositório, anteponha `materiais/` ao caminho do script. A tabela imprime a classe de cada célula e a área por classe. No exemplo inicial, há 140 km² de ganho, 120 km² de perda e 100 km² estáveis acima. A mudança líquida de +20 km² corresponde a +9,09% dos 220 km² contemporâneos acima do corte na área comum. Os 50 km² sem previsão ficam fora da conta, mas aparecem no gráfico. Altere o corte e explique quais classes mudam. Em seguida, introduza outra ausência de previsão e compare o novo denominador com o anterior.

### Outros sistemas e verificação do cache

O script de aquisição usa PowerShell 7 e `Invoke-WebRequest`, disponíveis também em Linux e macOS. Use `-SomenteCache` para auditar arquivos existentes. Em um sistema sem PowerShell, descarregue cada URL do manifesto com o cliente HTTP local, mantendo o nome exato. Compare tamanho e SHA-256 com o congelado usando `sha256sum` (Linux) ou `shasum -a 256` (macOS). A rotina R repete a validação dos arquivos antes de calcular. Os 27 insumos são necessários para a reprodução integral.