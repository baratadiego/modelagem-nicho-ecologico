# Execute na raiz. Sem argumento, use as respostas arquivadas do capítulo 4.
# Com um argumento, use o RDS do capítulo 6 e mantenha os produtos em dados/brutos.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) <= 1L)
historico <- length(args) == 0L
anos <- if (historico) c(2001, 2007, 2013, 2019, 2025) else 2001:2025
arquivos <- file.path("dados/brutos", paste0("cap04-gbif-", anos, ".json"))
if (historico) {
  if (!all(file.exists(arquivos))) stop("Use o RDS do Capítulo 6 ou obtenha acesso aos insumos arquivados.")
  entradas <- lapply(arquivos, jsonlite::fromJSON, simplifyVector = FALSE)
  linhas <- do.call(c, lapply(entradas, "[[", "results"))
  chave <- 2478774L
  mapa <- "figuras/mapas/cap07-limpeza.png"
  resumo <- "dados/metadados/cap07-contagens.csv"
} else {
  resposta <- readRDS(args[1])
  tabela <- dplyr::bind_rows(lapply(resposta$paginas, "[[", "data"))
  linhas <- lapply(seq_len(nrow(tabela)), function(i) as.list(tabela[i, ]))
  chave <- 2478774L
  mapa <- file.path(dirname(args[1]), "limpeza.png")
  resumo <- file.path(dirname(args[1]), "limpeza.csv")
}
campo <- function(nome, padrao) vapply(linhas, function(linha) {
  valor <- linha[[nome]]
  if (is.null(valor)) return(padrao)
  if (is.numeric(padrao)) as.numeric(valor) else as.character(valor)
}, padrao)
d <- data.frame(id = campo("key", NA_real_), nome = campo("scientificName", NA_character_),
                chave = campo("taxonKey", NA_real_), lon = campo("decimalLongitude", NA_real_),
                lat = campo("decimalLatitude", NA_real_), ano = campo("year", NA_real_),
                erro_m = campo("coordinateUncertaintyInMeters", NA_real_),
                estabelecimento = campo("establishmentMeans", NA_character_))
contagens <- data.frame(etapa = "Resposta arquivada", antes = nrow(d), depois = nrow(d))
filtrar <- function(x, regra, etapa) {
  y <- x[which(regra), ]
  contagens <<- rbind(contagens, data.frame(etapa, antes = nrow(x), depois = nrow(y)))
  y
}
coordenadas <- with(d, is.finite(lon) & is.finite(lat) &
                    abs(lon) <= 180 & abs(lat) <= 90 & !(lon == 0 & lat == 0))
antes <- filtrar(d, coordenadas, "Coordenadas numéricas válidas e par diferente de 0,0")
m <- filtrar(antes, antes$chave == chave, "Chave interpretada no nível da espécie")
m <- filtrar(m, m$ano %in% anos, "Anos da consulta")
m <- filtrar(m, is.na(m$erro_m) | (is.finite(m$erro_m) & m$erro_m >= 1 & m$erro_m <= 5000),
             "Incerteza ausente ou entre 1 e 5.000 m")
m <- m[order(m$erro_m, m$id), ]
m <- filtrar(m, !duplicated(m[c("lon", "lat")]), "Coordenadas repetidas")
if (nrow(m)) {
  pontos <- sf::st_as_sf(m, coords = c("lon", "lat"), crs = 4326)
  stopifnot(nrow(pontos) == nrow(m), sf::st_is_longlat(pontos))
  alertas <- CoordinateCleaner::clean_coordinates(
    m, lon = "lon", lat = "lat", species = "nome",
    tests = c("capitals", "centroids", "institutions"), value = "spatialvalid", verbose = FALSE
  )
  if (!historico) utils::write.csv(alertas, file.path(dirname(args[1]), "alertas.csv"), row.names = FALSE)
  cat("Alertas para inspeção:", sum(!alertas$.summary), "\n")
}
cat("Incerteza ausente entre posições retidas:", sum(is.na(m$erro_m)), "\n")
print(table(m$estabelecimento, useNA = "always"))

grade <- terra::rast(xmin = -82, xmax = -40, ymin = -24, ymax = 14,
                     resolution = 2, crs = "EPSG:4326")
agregar <- function(x) {
  celula <- terra::cellFromXY(grade, as.matrix(x[c("lon", "lat")]))
  if (anyNA(celula)) message("Pontos fora do painel: ", sum(is.na(celula)))
  terra::setValues(grade, tabulate(celula, nbins = terra::ncell(grade)))
}
paineis <- list(agregar(antes), agregar(m))
limite <- max(vapply(paineis, function(x) max(terra::values(x)), numeric(1)))
png(mapa, width = 1500, height = 770, res = 155)
par(mfrow = c(1, 2))
for (i in seq_along(paineis)) {
  valores <- terra::values(paineis[[i]])
  valores[valores == 0] <- NA
  terra::values(paineis[[i]]) <- valores
  terra::plot(paineis[[i]], range = c(0, limite), col = hcl.colors(30, "Viridis"),
              main = c("Antes da revisão taxonômica", "Após os filtros da atividade")[i],
              axes = TRUE)
  maps::map("world", add = TRUE, col = "gray40")
}
invisible(dev.off())
contagens$removidos <- contagens$antes - contagens$depois
utils::write.csv(contagens, resumo, row.names = FALSE)
print(sapply(c("CoordinateCleaner", "sf", "terra", "maps"), function(p) {
  as.character(packageVersion(p))
}))
print(contagens, row.names = FALSE)
