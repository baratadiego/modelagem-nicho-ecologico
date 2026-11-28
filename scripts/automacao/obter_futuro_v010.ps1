param([string]$Pasta = '.trabalho-local/futuro-v010/insumos')
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $Pasta -Force | Out-Null
$linhas = foreach ($gcm in 'MIROC6','MRI-ESM2-0','IPSL-CM6A-LR') {
  foreach ($ssp in 'ssp126','ssp245','ssp585') {
    foreach ($periodo in '2041-2060','2061-2080','2081-2100') {
      $nome = "wc2.1_10m_prec_${gcm}_${ssp}_${periodo}.tif"
      $url = "https://geodata.ucdavis.edu/cmip6/10m/$gcm/$ssp/$nome"
      $arq = Join-Path $Pasta $nome
      if (!(Test-Path -LiteralPath $arq)) {
        rtk proxy curl.exe --fail --silent --show-error --retry 2 --max-time 180 -o "$arq.part" $url
        if ($LASTEXITCODE) { Write-Warning "Insumo indisponível: $url"; continue }
        Move-Item -LiteralPath "$arq.part" -Destination $arq
      }
      [pscustomobject]@{gcm=$gcm; ssp=$ssp; periodo=$periodo; arquivo=$nome; url=$url;
        obtido_utc=(Get-Item -LiteralPath $arq).LastWriteTimeUtc.ToString('o');
        bytes=(Get-Item -LiteralPath $arq).Length;
        sha256=(Get-FileHash -LiteralPath $arq -Algorithm SHA256).Hash.ToLowerInvariant()}
    }
  }
}
$linhas | Export-Csv (Join-Path $Pasta 'fontes.csv') -NoTypeInformation -Encoding utf8
