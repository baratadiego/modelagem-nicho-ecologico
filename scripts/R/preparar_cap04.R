# Execute na raiz. Use --baixar para consultar o GBIF e obter o WorldClim.
args <- commandArgs(trailingOnly = TRUE)
brutos <- "dados/brutos"
dir.create(brutos, recursive = TRUE, showWarnings = FALSE)
anos <- c(2001L, 2007L, 2013L, 2019L, 2025L)
chave <- 2478774L
api <- "https://api.gbif.org/v1/occurrence/search"
query <- paste0(api, "?taxonKey=", chave, "&occurrenceStatus=PRESENT",
                "&hasCoordinate=true&hasGeospatialIssue=false",
                "&coordinateUncertaintyInMeters=1,5000&limit=300&year=")
arquivos <- file.path(brutos, paste0("cap04-gbif-", anos, ".json"))
zip <- file.path(brutos, "wc2.1_10m_bio.zip")
clima_url <- "https://geodata.ucdavis.edu/climate/worldclim/2_1/base/wc2.1_10m_bio.zip"

if ("--baixar" %in% args) {
  obter <- function(url, arquivo) {
    if (file.exists(arquivo)) return(invisible(NULL))
    temporario <- tempfile(tmpdir = brutos)
    on.exit(unlink(temporario))
    utils::download.file(url, temporario, mode = "wb", quiet = TRUE)
    if (!file.rename(temporario, arquivo)) stop("Falha ao gravar ", arquivo)
  }
  for (i in seq_along(anos)) obter(paste0(query, anos[i]), arquivos[i])
  obter(clima_url, zip)
}
if (!all(file.exists(c(arquivos, zip)))) stop("Execute novamente com --baixar.")

respostas <- lapply(arquivos, jsonlite::fromJSON, simplifyVector = FALSE)
registros <- do.call(c, lapply(respostas, `[[`, "results"))
campo <- function(nome, padrao) vapply(registros, function(x) {
  if (is.null(x[[nome]])) padrao else x[[nome]]
}, FUN.VALUE = padrao)
ocorrencias <- data.frame(
  scientific_name = "Ramphastos tucanus",
  longitude = campo("decimalLongitude", NA_real_),
  latitude = campo("decimalLatitude", NA_real_),
  gbif_key = campo("key", NA_real_),
  year = campo("year", NA_real_),
  taxon_key = campo("taxonKey", NA_real_),
  uncertainty_m = campo("coordinateUncertaintyInMeters", NA_real_),
  basis = campo("basisOfRecord", NA_character_),
  country = campo("countryCode", NA_character_),
  license = campo("license", NA_character_),
  dataset = campo("datasetKey", NA_character_)
)
flags_excluidas <- c("COUNTRY_MISMATCH", "COORDINATE_INVALID", "COORDINATE_OUT_OF_RANGE",
                     "ZERO_COORDINATE", "PRESUMED_SWAPPED_COORDINATE",
                     "PRESUMED_NEGATED_LATITUDE", "PRESUMED_NEGATED_LONGITUDE")
flags <- vapply(registros, function(x) any(x$issues %in% flags_excluidas), logical(1))
ok <- with(ocorrencias, !flags & taxon_key == chave & year %in% anos &
  uncertainty_m >= 1 & uncertainty_m <= 5000 &
  basis %in% c("HUMAN_OBSERVATION", "PRESERVED_SPECIMEN") &
  country %in% c("BO", "BR", "CO", "EC", "GF", "GY", "PE", "SR", "VE") &
  longitude >= -81 & longitude <= -42 & latitude >= -22 & latitude <= 13)
filtrados <- ocorrencias[which(ok), ]
filtrados <- filtrados[order(filtrados$uncertainty_m, filtrados$gbif_key), ]
unicos <- filtrados[!duplicated(filtrados[c("longitude", "latitude")]), ]
if (!nrow(unicos)) stop("A consulta não produziu registros após os filtros.")
utils::write.csv(unicos, file.path(brutos, "cap04-ocorrencias-wallace.csv"), row.names = FALSE)
utils::write.csv(data.frame(ano = anos,
  total_gbif = vapply(respostas, function(x) x$count, numeric(1)),
  recebidos = lengths(lapply(respostas, `[[`, "results")),
  apos_filtros = as.integer(table(factor(filtrados$year, levels = anos))),
  coordenadas_unicas = as.integer(table(factor(unicos$year, levels = anos)))),
  "dados/metadados/cap04-amostra.csv", row.names = FALSE)

tifs <- paste0("wc2.1_10m_bio_", c(1, 4, 12, 15), ".tif")
ausentes <- tifs[!file.exists(file.path(brutos, tifs))]
if (length(ausentes)) utils::unzip(zip, files = ausentes, exdir = brutos, overwrite = FALSE)
if (!all(file.exists(file.path(brutos, tifs)))) stop("Faltam camadas no ZIP do WorldClim.")
cat(nrow(ocorrencias), "recebidos,", nrow(filtrados), "após filtros,",
    nrow(unicos), "com coordenadas distintas\n")
print(table(unicos$country))
