# Execute na raiz. A função de busca também aceita respostas fictícias em testes.
anos_cap06 <- function(inicio, fim) {
  valores <- c(inicio, fim)
  if (length(valores) != 2L || anyNA(valores) ||
      !all(grepl("^[0-9]{4}$", valores)) || as.integer(inicio) > as.integer(fim)) {
    stop("Informe dois anos de quatro dígitos, em ordem crescente.")
  }
  paste(valores, collapse = ",")
}

consultar_cap06 <- function(anos, buscar = rgbif::occ_search) {
  filtros <- list(taxonKey = 2478774L, country = "BR", year = anos,
                  occurrenceStatus = "PRESENT", hasCoordinate = TRUE,
                  license = "CC0_1_0", limit = 30L)
  primeira <- do.call(buscar, c(filtros, list(start = 0L)))
  paginas <- list(primeira)
  if (!isTRUE(primeira$meta$endOfRecords)) {
    paginas[[2L]] <- do.call(buscar, c(filtros, list(start = filtros$limit)))
  }
  list(filtros = filtros, paginas = paginas,
       truncada = !isTRUE(tail(paginas, 1L)[[1L]]$meta$endOfRecords))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (!length(args) %in% c(1L, 3L) || !grepl("^[a-zA-Z0-9_-]+$", args[1])) {
    stop("Uso: Rscript scripts/R/consultar_cap06.R IDENTIFICADOR [ANO_INICIAL ANO_FINAL]")
  }
  anos <- if (length(args) == 3L) anos_cap06(args[2], args[3]) else "2001,2025"
  pasta <- file.path("dados/brutos", paste0("cap06-", args[1]))
  if (file.exists(pasta)) stop("Identificador em uso. Escolha outro.")
  nome <- "Ramphastos tucanus"
  taxon <- rgbif::name_backbone(name = nome, rank = "species", kingdom = "Animalia")
  stopifnot(identical(taxon$canonicalName, nome), taxon$rank == "SPECIES",
            taxon$status == "ACCEPTED", !is.na(taxon$usageKey))
  inicio <- format(Sys.time(), tz = "UTC", usetz = TRUE)
  resposta <- consultar_cap06(anos)
  resposta$taxon <- taxon
  registros <- dplyr::bind_rows(lapply(resposta$paginas, "[[", "data"))
  stopifnot(dir.create(pasta, recursive = TRUE))
  saveRDS(resposta, file.path(pasta, "respostas.rds"))
  versionar <- c("rgbif", "dplyr")
  metadados <- data.frame(inicio_utc = inicio, anos = anos,
                          total_primeira_pagina = resposta$paginas[[1]]$meta$count,
                          paginas = length(resposta$paginas), truncada = resposta$truncada,
                          linhas = nrow(registros), chaves_distintas = length(unique(registros$key)),
                          versoes = paste(versionar, vapply(versionar, function(p) {
                            as.character(packageVersion(p))
                          }, character(1)), collapse = "; "))
  utils::write.csv(metadados, file.path(pasta, "resumo.csv"), row.names = FALSE)
  print(metadados)
  if (resposta$truncada) message("Consulta truncada após duas páginas. Para recuperar o conjunto, solicite um download.")
  if (!nrow(registros)) message("Consulta vazia. Confira os critérios antes de iniciar a limpeza.")
}
