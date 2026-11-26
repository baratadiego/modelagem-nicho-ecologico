$ErrorActionPreference = "Stop"
$local = ".trabalho-local/caso-v071"
New-Item -ItemType Directory -Force $local | Out-Null
$camadas = @{
    "ne_50m_admin_0_countries" = "cultural"
    "ne_50m_rivers_lake_centerlines" = "physical"
}
foreach ($nome in $camadas.Keys) {
    $tipo = $camadas[$nome]
    curl.exe -fsSL "https://naturalearth.s3.amazonaws.com/50m_$tipo/$nome.zip" -o "$local/$nome.zip"
    if ($LASTEXITCODE -ne 0) { throw "Falha no download de $nome" }
    Expand-Archive -LiteralPath "$local/$nome.zip" -DestinationPath "$local/$nome" -Force
}
curl.exe -fsSG 'https://services.arcgis.com/P3ePLMYs2RVChkJx/arcgis/rest/services/Resolve_Ecoregions/FeatureServer/0/query' `
    --data-urlencode 'f=geojson' --data-urlencode 'where=1=1' --data-urlencode 'geometry=-83,-25,-40,15' `
    --data-urlencode 'geometryType=esriGeometryEnvelope' --data-urlencode 'inSR=4326' --data-urlencode 'outSR=4326' `
    --data-urlencode 'outFields=ECO_NAME,BIOME_NAME' --data-urlencode 'maxAllowableOffset=0.02' `
    -o "$local/ecorregioes.geojson"
if ($LASTEXITCODE -ne 0) { throw "Falha na obtenção das ecorregiões" }
