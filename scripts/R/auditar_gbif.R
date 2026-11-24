args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Uso: Rscript scripts/R/auditar_gbif.R entrada.json saida.csv")
if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Pacote jsonlite indisponível; execute renv::restore().")

obj <- jsonlite::fromJSON(args[1], simplifyVector = FALSE)
records <- obj$results
value <- function(record, key) {
  x <- record[[key]]
  if (is.null(x) || length(x) == 0L) NA_character_ else as.character(x[[1]])
}
fields <- c("key", "scientificName", "species", "taxonRank", "infraspecificEpithet", "decimalLatitude", "decimalLongitude", "coordinateUncertaintyInMeters", "year", "basisOfRecord", "country", "issues")
rows <- as.data.frame(do.call(rbind, lapply(records, function(x) vapply(fields, function(f) value(x, f), character(1)))), stringsAsFactors = FALSE)
names(rows) <- fields
num <- function(x) suppressWarnings(as.numeric(x))
coords <- !is.na(num(rows$decimalLatitude)) & !is.na(num(rows$decimalLongitude))
uncertainty <- num(rows$coordinateUncertaintyInMeters)
coord_pair <- paste(rows$decimalLatitude, rows$decimalLongitude)
metrics <- data.frame(
  indicador = c("total_informado_pela_api", "registros_na_resposta", "com_coordenadas", "pares_de_coordenadas_repetidos", "com_incerteza_informada", "incerteza_maior_que_1000_m", "incerteza_maior_que_10000_m", "com_nome_infraespecifico", "com_ano_informado", "com_issues"),
  valor = c(obj$count, nrow(rows), sum(coords), sum(duplicated(coord_pair[coords])), sum(!is.na(uncertainty)), sum(uncertainty > 1000, na.rm = TRUE), sum(uncertainty > 10000, na.rm = TRUE), sum(!is.na(rows$infraspecificEpithet)), sum(!is.na(rows$year)), sum(!is.na(rows$issues) & rows$issues != ""))
)
dir.create(dirname(args[2]), recursive = TRUE, showWarnings = FALSE)
utils::write.csv(metrics, args[2], row.names = FALSE, fileEncoding = "UTF-8")
print(metrics, row.names = FALSE)
cat("Nomes científicos mais frequentes:\n")
print(sort(table(rows$scientificName), decreasing = TRUE)[1:min(10, length(unique(rows$scientificName)))])
cat("Bases de registro:\n")
print(sort(table(rows$basisOfRecord), decreasing = TRUE))
