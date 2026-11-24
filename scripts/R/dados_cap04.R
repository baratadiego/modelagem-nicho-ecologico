ler_gbif_cap04 <- function(pasta = "dados/brutos") {
  anos <- c(2001L, 2007L, 2013L, 2019L, 2025L)
  arquivos <- file.path(pasta, paste0("cap04-gbif-", anos, ".json"))
  if (!all(file.exists(arquivos))) stop("Faltam os JSON originais da consulta do Capítulo 4.")
  respostas <- lapply(arquivos, jsonlite::fromJSON, simplifyVector = FALSE)
  registros <- do.call(c, lapply(respostas, `[[`, "results"))
  campo <- function(nome, tipo) vapply(registros, function(x) {
    if (is.null(x[[nome]])) tipo else x[[nome]]
  }, FUN.VALUE = tipo)
  dados <- data.frame(
    chave = campo("key", NA_real_), nome = campo("scientificName", NA_character_),
    nome_aceito = campo("acceptedScientificName", NA_character_),
    taxon = campo("taxonKey", NA_real_), taxon_aceito = campo("acceptedTaxonKey", NA_real_),
    especie = campo("speciesKey", NA_real_), categoria = campo("taxonRank", NA_character_),
    status_taxon = campo("taxonomicStatus", NA_character_),
    lon = campo("decimalLongitude", NA_real_), lat = campo("decimalLatitude", NA_real_),
    ano = campo("year", NA_real_), incerteza_m = campo("coordinateUncertaintyInMeters", NA_real_),
    tipo = campo("basisOfRecord", NA_character_), pais = campo("countryCode", NA_character_),
    conjunto = campo("datasetKey", NA_character_), licenca = campo("license", NA_character_),
    estabelecimento = campo("establishmentMeans", NA_character_),
    grau_estabelecimento = campo("degreeOfEstablishment", NA_character_),
    evento = campo("eventID", NA_character_)
  )
  dados$alertas <- lapply(registros, function(x) as.character(x$issues))
  dados
}

ler_presencas_wallace <- function() {
  utils::read.csv("resultados/cap04-local/verificacao-final/ocorrencias-filtradas.csv")
}
