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

A partir da raiz, rode o teste comentado:

```sh
Rscript --vanilla tests/verificar_futuro_v010.R
```

As primeiras contas classificam cinco células fictícias e usam áreas desiguais. Altere o limiar e examine quais células mudam de classe. Compare ganho bruto, saldo e área excluída. Essa prática demonstra o cálculo, sem simular respostas do tucano a um cenário climático.
