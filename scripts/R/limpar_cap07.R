# Execute na raiz, com um RDS do capítulo 6 ou HISTORICO e um identificador novo.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L || !grepl("^[a-zA-Z0-9_-]+$", args[2])) {
  stop("Uso: Rscript scripts/R/limpar_cap07.R RDS_ou_HISTORICO IDENTIFICADOR")
}
pasta <- file.path("dados/brutos", paste0("cap07-", args[2]))
if (file.exists(pasta)) stop("Já existe uma saída com esse identificador. Escolha outro.")
historico <- args[1] == "HISTORICO"
if (historico) {
  anos <- c(2001, 2007, 2013, 2019, 2025)
  arquivos <- file.path("dados/brutos", paste0("cap04-gbif-", anos, ".json"))
  if (!all(file.exists(arquivos))) stop("Use o RDS do Capítulo 6 ou obtenha acesso aos insumos arquivados.")
  entradas <- lapply(arquivos, jsonlite::fromJSON, simplifyVector = FALSE)
  linhas <- do.call(c, lapply(entradas, "[[", "results"))
  chave <- 2478774L
} else {
  resposta <- readRDS(args[1])
  intervalo <- as.integer(strsplit(resposta$filtros$year, ",", fixed = TRUE)[[1]])
  stopifnot(length(intervalo) == 2L, !anyNA(intervalo), intervalo[1] <= intervalo[2])
  anos <- seq.int(intervalo[1], intervalo[2])
  arquivos <- args[1]
  tabela <- dplyr::bind_rows(lapply(resposta$paginas, "[[", "data"))
  linhas <- lapply(seq_len(nrow(tabela)), function(i) as.list(tabela[i, ]))
  chave <- resposta$filtros$taxonKey
  stopifnot(length(chave) == 1L, !is.na(chave))
}
campo <- function(nome, padrao) vapply(linhas, function(linha) {
  valor <- linha[[nome]]
  if (is.null(valor)) return(padrao)
  if (is.numeric(padrao)) as.numeric(valor) else as.character(valor)
}, padrao)
d <- data.frame(linha = seq_along(linhas), id = campo("key", NA_character_),
                occurrenceID = campo("occurrenceID", NA_character_),
                nome_original = campo("verbatimScientificName", NA_character_),
                nome = campo("scientificName", NA_character_),
                nome_aceito = campo("acceptedScientificName", NA_character_),
                datasetKey = campo("datasetKey", NA_character_), licenca = campo("license", NA_character_),
                chave = campo("taxonKey", NA_real_), lon = campo("decimalLongitude", NA_real_),
                lat = campo("decimalLatitude", NA_real_), ano = campo("year", NA_real_),
                eventDate = campo("eventDate", NA_character_),
                basisOfRecord = campo("basisOfRecord", NA_character_),
                pais = campo("countryCode", NA_character_),
                localidade = campo("verbatimLocality", NA_character_),
                erro_m = campo("coordinateUncertaintyInMeters", NA_real_),
                estabelecimento = campo("establishmentMeans", NA_character_))
auditoria <- d
auditoria$motivo <- rep("retido", nrow(d))
contagens <- data.frame(etapa = "Resposta arquivada", antes = nrow(d), depois = nrow(d))
filtrar <- function(x, regra, etapa, coluna) {
  passou <- which(regra)
  y <- x[passou, ]
  auditoria[[coluna]][x$linha] <<- seq_len(nrow(x)) %in% passou
  auditoria$motivo[setdiff(x$linha, y$linha)] <<- etapa
  contagens <<- rbind(contagens, data.frame(etapa, antes = nrow(x), depois = nrow(y)))
  y
}
coordenadas <- with(d, is.finite(lon) & is.finite(lat) &
                    abs(lon) <= 180 & abs(lat) <= 90 & !(lon == 0 & lat == 0))
filtros <- c("f_coordenadas", "f_taxonomia", "f_ano", "f_incerteza", "f_duplicata")
for (coluna in filtros) auditoria[[coluna]] <- rep(NA, nrow(d))
antes <- filtrar(d, coordenadas, "Coordenadas numéricas válidas e par diferente de 0,0", "f_coordenadas")
m <- filtrar(antes, antes$chave == chave, "Chave interpretada no nível da espécie", "f_taxonomia")
m <- filtrar(m, m$ano %in% anos, "Anos da consulta", "f_ano")
m <- filtrar(m, is.na(m$erro_m) | (is.finite(m$erro_m) & m$erro_m >= 1 & m$erro_m <= 5000),
             "Incerteza ausente ou entre 1 e 5.000 m", "f_incerteza")
m <- m[order(m$erro_m, as.numeric(m$id), m$linha), ]
m <- filtrar(m, !duplicated(m[c("lon", "lat")]), "Coordenadas repetidas", "f_duplicata")
auditoria$alerta_geo <- rep(NA, nrow(d))
if (nrow(m)) {
  pontos <- sf::st_as_sf(m, coords = c("lon", "lat"), crs = 4326)
  stopifnot(nrow(pontos) == nrow(m), sf::st_is_longlat(pontos))
  alertas <- CoordinateCleaner::clean_coordinates(
    m, lon = "lon", lat = "lat", species = "nome",
    tests = c("capitals", "centroids", "institutions"), value = "spatialvalid", verbose = FALSE
  )
  stopifnot(identical(alertas$linha, m$linha), identical(alertas$id, m$id))
  auditoria$alerta_geo[alertas$linha] <- !alertas$.summary
  for (coluna in setdiff(names(alertas), c(names(m), ".summary"))) {
    auditoria[[paste0("cc_", sub("^\\.", "", coluna))]] <- rep(NA, nrow(d))
    auditoria[[paste0("cc_", sub("^\\.", "", coluna))]][alertas$linha] <- !alertas[[coluna]]
  }
  cat("Alertas para inspeção:", sum(!alertas$.summary), "\n")
} else {
  message("Nenhuma posição foi retida. Consulte auditoria.csv antes de seguir ao Capítulo 8.")
}
cat("Incerteza ausente entre posições retidas:", sum(is.na(m$erro_m)), "\n")
print(table(m$estabelecimento, useNA = "always"))

grade <- terra::rast(xmin = -82, xmax = -40, ymin = -24, ymax = 14,
                     resolution = 2, crs = "EPSG:4326")
agregar <- function(x) {
  celula <- terra::cellFromXY(grade, as.matrix(x[c("lon", "lat")]))
  if (anyNA(celula)) message(sum(is.na(celula)), " ponto(s) fora deste painel, mantidos nas tabelas.")
  terra::setValues(grade, tabulate(celula, nbins = terra::ncell(grade)))
}
paineis <- list(agregar(antes), agregar(m))
limite <- max(1, vapply(paineis, function(x) max(terra::values(x)), numeric(1)))
stopifnot(dir.create(pasta, recursive = TRUE))
png(file.path(pasta, "limpeza.png"), width = 1500, height = 770, res = 155)
par(mfrow = c(1, 2))
for (i in seq_along(paineis)) {
  valores <- terra::values(paineis[[i]])
  valores[valores == 0] <- NA
  terra::values(paineis[[i]]) <- valores
  terra::plot(paineis[[i]], type = "continuous", range = c(0, limite), col = hcl.colors(30, "Viridis"),
              main = c("Antes da revisão taxonômica", "Após os filtros da atividade")[i],
              axes = TRUE)
  maps::map("world", add = TRUE, col = "gray40")
  if (all(is.na(valores))) text(-61, -5, "Sem posições neste painel")
}
invisible(dev.off())
contagens$removidos <- contagens$antes - contagens$depois
utils::write.csv(contagens, file.path(pasta, "limpeza.csv"), row.names = FALSE)
utils::write.csv(auditoria, file.path(pasta, "auditoria.csv"), row.names = FALSE)
utils::write.csv(auditoria[m$linha, ], file.path(pasta, "retidos.csv"), row.names = FALSE)
hashes <- tools::sha256sum(arquivos)
writeLines(paste(names(hashes), hashes), file.path(pasta, "insumos-sha256.txt"))
print(sapply(c("CoordinateCleaner", "sf", "terra", "maps"), function(p) {
  as.character(packageVersion(p))
}))
print(contagens, row.names = FALSE)
