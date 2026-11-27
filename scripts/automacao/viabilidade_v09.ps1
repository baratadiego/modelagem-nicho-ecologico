$ErrorActionPreference = "Stop"
$cache = ".trabalho-local/casos-v09"
New-Item -ItemType Directory -Force $cache | Out-Null
$api = "https://api.gbif.org/v1"
foreach ($nome in @("Rupicola rupicola","Harpia harpyja","Opisthocomus hoazin","Tyrannus savana")) {
    $slug = $nome.Split(" ")[0].ToLowerInvariant()
    $url = "$api/species/match?name=$([uri]::EscapeDataString($nome))"
    $tax = Invoke-RestMethod $url
    if ($tax.matchType -ne "EXACT" -or !$tax.usageKey) { throw "Taxonomia: $nome" }
    $tax | ConvertTo-Json -Depth 5 | Set-Content "$cache/$slug-taxon.json" -Encoding utf8
    $q = "$api/occurrence/search?taxonKey=$($tax.usageKey)&hasCoordinate=true&hasGeospatialIssue=false&occurrenceStatus=PRESENT&year=2000,2025&limit=0"
    curl.exe -fsSL "$q&facet=country&facet=license&facet=month&facetLimit=100" -o "$cache/$slug-todos.json"
    if ($LASTEXITCODE -ne 0) { throw $nome }
    curl.exe -fsSL "$q&coordinateUncertaintyInMeters=1,5000&facet=country&facet=month&facetLimit=100" -o "$cache/$slug-precisao.json"
    if ($LASTEXITCODE -ne 0) { throw $nome }
    if ($slug -eq "tyrannus") {
        foreach ($pais in @("BR","AR")) {
            curl.exe -fsSL "$q&country=$pais&facet=month&facetLimit=12" -o "$cache/$slug-$pais.json"
            if ($LASTEXITCODE -ne 0) { throw $pais }
        }
    }
}
