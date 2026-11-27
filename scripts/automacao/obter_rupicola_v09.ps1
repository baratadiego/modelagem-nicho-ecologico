$ErrorActionPreference = "Stop"
$cache = ".trabalho-local/casos-v09"
$tax = Get-Content "$cache/rupicola-taxon.json" -Raw | ConvertFrom-Json
$auditoria = Get-Content "$cache/rupicola-precisao.json" -Raw | ConvertFrom-Json
$q = "https://api.gbif.org/v1/occurrence/search?taxonKey=$($tax.usageKey)&hasCoordinate=true&hasGeospatialIssue=false&occurrenceStatus=PRESENT&year=2000,2025&coordinateUncertaintyInMeters=1,5000&limit=300"
for ($offset = 0; $offset -lt $auditoria.count; $offset += 300) {
    $dest = "$cache/rupicola-pagina-$offset.json"
    if (!(Test-Path -LiteralPath $dest)) {
        curl.exe -fsSL "$q&offset=$offset" -o "$dest.part"
        if ($LASTEXITCODE -ne 0) { throw "Pagina $offset" }
        Move-Item -LiteralPath "$dest.part" -Destination $dest
    }
}
