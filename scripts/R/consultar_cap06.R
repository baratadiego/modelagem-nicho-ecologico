# Execute na raiz. Use um identificador novo para preservar cada consulta.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !grepl("^[a-zA-Z0-9_-]+$", args[1])) {
  stop("Uso: Rscript scripts/R/consultar_cap06.R IDENTIFICADOR")
}
pasta <- file.path("dados/brutos", paste0("cap06-", args[1]))
if (dir.exists(pasta)) stop("Identificador em uso. Escolha outro.")

nome <- "Ramphastos tucanus"
taxon <- rgbif::name_backbone(name = nome, rank = "species", kingdom = "Animalia")
stopifnot(identical(taxon$canonicalName, nome), taxon$rank == "SPECIES",
          taxon$status == "ACCEPTED", !is.na(taxon$usageKey))
# A busca padrão devolve taxonKey no Backbone legado; a resolução do
# nome acima pode usar a lista atual, com outro espaço de identificadores.
filtros <- list(taxonKey = 2478774L, country = "BR", year = "2001,2025",
                occurrenceStatus = "PRESENT", hasCoordinate = TRUE,
                license = "CC0_1_0", limit = 30L)
inicio <- format(Sys.time(), tz = "UTC", usetz = TRUE)
primeira <- do.call(rgbif::occ_search, c(filtros, list(start = 0L)))
paginas <- list(primeira)
if (!isTRUE(primeira$meta$endOfRecords)) {
  paginas[[2L]] <- do.call(rgbif::occ_search, c(filtros, list(start = filtros$limit)))
}
registros <- dplyr::bind_rows(lapply(paginas, "[[", "data"))
if (!nrow(registros)) stop("Consulta vazia. Confira os critérios no GBIF.")
dir.create(pasta, recursive = TRUE)
saveRDS(list(taxon = taxon, filtros = filtros, paginas = paginas),
        file.path(pasta, "respostas.rds"))
versionar <- c("rgbif", "dplyr")
metadados <- data.frame(inicio_utc = inicio, total_primeira_pagina = primeira$meta$count,
                        paginas = length(paginas), linhas = nrow(registros),
                        chaves_distintas = length(unique(registros$key)),
                        versoes = paste(versionar, vapply(versionar, function(p) {
                          as.character(packageVersion(p))
                        }, character(1)), collapse = "; "))
utils::write.csv(metadados, file.path(pasta, "resumo.csv"), row.names = FALSE)
print(metadados)
