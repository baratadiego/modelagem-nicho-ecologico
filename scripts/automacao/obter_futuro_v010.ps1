param(
  [string]$Pasta = '.trabalho-local/futuro-v010/insumos',
  [switch]$SomenteCache
)
$ErrorActionPreference = 'Stop'
$manifesto = Join-Path $PSScriptRoot '../../resultados/futuro-v010/fontes.csv'
$referencia = @(Import-Csv -LiteralPath $manifesto)
if ($referencia.Count -ne 27) { throw 'O manifesto deve conter 27 combinações.' }
$plano = foreach ($gcm in 'MIROC6','MRI-ESM2-0','IPSL-CM6A-LR') {
  foreach ($ssp in 'ssp126','ssp245','ssp585') {
    foreach ($periodo in '2041-2060','2061-2080','2081-2100') {
      $nome = "wc2.1_10m_prec_${gcm}_${ssp}_${periodo}.tif"
      $url = "https://geodata.ucdavis.edu/cmip6/10m/$gcm/$ssp/$nome"
      $linha = @($referencia | Where-Object {
        $_.gcm -ceq $gcm -and $_.ssp -ceq $ssp -and $_.periodo -ceq $periodo
      })
      if ($linha.Count -ne 1 -or $linha[0].arquivo -cne $nome -or $linha[0].url -cne $url -or
          $linha[0].sha256 -cnotmatch '^[0-9a-f]{64}$' -or [long]$linha[0].bytes -le 0) {
        throw "Combinação ausente, repetida ou inválida: $gcm / $ssp / $periodo"
      }
      $linha[0]
    }
  }
}
function Testar-Arquivo($Caminho, $Registro) {
  if ((Get-Item -LiteralPath $Caminho).Length -ne [long]$Registro.bytes -or
      (Get-FileHash -LiteralPath $Caminho -Algorithm SHA256).Hash.ToLowerInvariant() -cne $Registro.sha256) {
    throw "Arquivo divergente do manifesto congelado: $Caminho"
  }
}
if (!$SomenteCache) { New-Item -ItemType Directory -Path $Pasta -Force | Out-Null }
$auditoria = foreach ($registro in $plano) {
  $arq = Join-Path $Pasta $registro.arquivo
  $download = ''
  if (!(Test-Path -LiteralPath $arq -PathType Leaf)) {
    if ($SomenteCache) { throw "Arquivo ausente no cache: $arq" }
    Invoke-WebRequest -Uri $registro.url -OutFile "$arq.part" -UseBasicParsing -TimeoutSec 180
    Testar-Arquivo "$arq.part" $registro
    Move-Item -LiteralPath "$arq.part" -Destination $arq
    $download = [DateTime]::UtcNow.ToString('o')
  }
  Testar-Arquivo $arq $registro
  [pscustomobject]@{arquivo=$registro.arquivo; verificado_utc=[DateTime]::UtcNow.ToString('o');
    download_utc=$download; mtime_utc=(Get-Item -LiteralPath $arq).LastWriteTimeUtc.ToString('o')}
}
$auditoria | Export-Csv (Join-Path $Pasta 'verificacao-cache.csv') -NoTypeInformation -Encoding utf8
Write-Output '27 combinações verificadas contra o manifesto congelado.'
