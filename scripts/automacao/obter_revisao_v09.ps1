$ErrorActionPreference = "Stop"
$cache = ".trabalho-local/casos-v09-revisao"
New-Item -ItemType Directory -Force $cache | Out-Null
$api = "https://api.gbif.org/v1"
$filtro = "hasCoordinate=true&hasGeospatialIssue=false&occurrenceStatus=PRESENT"
# Galo-da-serra: busca ampla; cigano: Equador, janela comum com JRC 1984–2021.
$consultas = @{
  rupicola = "taxonKey=5230373&year=2000,2025"
  hoazin = "taxonKey=2496202&year=2000,2021&country=EC"
}
function Salvar($url, $arquivo) {
  if (!(Test-Path -LiteralPath $arquivo)) {
    curl.exe -fsSL --retry 2 --max-time 90 $url -o "$arquivo.part"
    if ($LASTEXITCODE -ne 0) { throw "Falha na consulta de $arquivo" }
    Move-Item -LiteralPath "$arquivo.part" -Destination $arquivo
  }
}
foreach ($caso in $consultas.Keys) {
  $url = "$api/occurrence/search?$($consultas[$caso])&$filtro"
  Salvar "$url&limit=0" "$cache/$caso-total.json"
  $n = (Get-Content "$cache/$caso-total.json" -Raw | ConvertFrom-Json).count
  if ($n -lt 1 -or $n -gt 10000) { throw "Recorte exige ajuste ou download DOI: $caso ($n)" }
  for ($i = 0; $i -lt $n; $i += 300) {
    Salvar "$url&limit=300&offset=$i" "$cache/$caso-pag-$i.json"
  }
}
