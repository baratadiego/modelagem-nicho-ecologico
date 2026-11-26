param([string]$Cache = ".trabalho-local/paleoclima-v08/insumos")
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $Cache | Out-Null
$base = "https://geodata.ucdavis.edu"
$fontes = [ordered]@{
    "presente21" = "$base/climate/worldclim/2_1/base/wc2.1_10m_prec.zip"
    "presente14" = "$base/climate/worldclim/1_4/grid/cur/prec_10m_bil.zip"
    "cc-mid" = "$base/climate/cmip5/mid/ccmidpr_10m.zip"
    "mr-mid" = "$base/climate/cmip5/mid/mrmidpr_10m.zip"
    "cc-lgm" = "$base/climate/cmip5/lgm/cclgmpr_10m.zip"
    "mr-lgm" = "$base/climate/cmip5/lgm/mrlgmpr_10m.zip"
}
foreach ($nome in $fontes.Keys) {
    $dest = "$Cache/$nome.zip"
    if (!(Test-Path -LiteralPath $dest)) {
        curl.exe -fsSL --max-time 120 --max-filesize 60000000 $fontes[$nome] -o "$dest.part"
        if ($LASTEXITCODE -ne 0) { Write-Warning "Sem arquivo para $nome"; continue }
        Move-Item -LiteralPath "$dest.part" -Destination $dest
    }
    Expand-Archive -LiteralPath $dest -DestinationPath "$Cache/$nome" -Force
}
$fontes.GetEnumerator() | ForEach-Object {
    [pscustomobject]@{ cenario = $_.Key; url = $_.Value; arquivo = "$($_.Key).zip" }
} | Export-Csv "$Cache/fontes.csv" -NoTypeInformation
