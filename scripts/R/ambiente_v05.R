# As opções reais devem ser aplicadas em conjunto. Sem opções, o exercício
# usa clima e localidades fictícios, gerados em memória, sem acessar a rede.
entrada_v05 <- function(retidos = Sys.getenv("V05_RETIDOS"), pasta = Sys.getenv("V05_CLIMA")) {
  nomes <- c("BIO1", "BIO4", "BIO12", "BIO15")
  if (!nzchar(retidos) && !nzchar(pasta)) {
    base <- terra::rast(xmin = -75, xmax = -45, ymin = -20, ymax = 10,
                         resolution = 1 / 6, crs = "EPSG:4326")
    xy <- terra::xyFromCell(base, seq_len(terra::ncell(base)))
    x <- xy[, 1] + 60
    y <- xy[, 2] + 5
    valores <- cbind(26 + 0.13 * y - 0.04 * x,
                     85 + 0.21 * y^2 + 2 * sin(x / 2),
                     2100 + 35 * y - 12 * x + 100 * cos(x / 3),
                     52 - 1.1 * y + 3 * sin(x / 4))
    valores[xy[, 1] < -73 & xy[, 2] > 2, ] <- NA
    clima <- terra::setValues(rep(base, 4), valores)
    pontos <- data.frame(lon = c(-69, -65, -61, -57, -54, -65, -60, -56),
                         lat = c(-4, -8, -2, -7, -3, 0, -10, -1))
    caso <- "Fictício, sem espécie real"
    insumos <- data.frame(arquivo = "Gerado por scripts/R/ambiente_v05.R", sha256 = NA_character_)
  } else {
    if (!nzchar(retidos) || !nzchar(pasta)) stop("Informe V05_RETIDOS e V05_CLIMA em conjunto.")
    arquivos <- file.path(pasta, paste0("wc2.1_10m_bio_", c(1, 4, 12, 15), ".tif"))
    if (!all(file.exists(c(retidos, arquivos)))) stop("Confira o CSV retidos.csv e os quatro GeoTIFFs locais.")
    clima <- terra::rast(arquivos)
    pontos <- read.csv(retidos)
    caso <- "WorldClim 2.1 e GBIF"
    caminhos <- c(retidos, arquivos)
    insumos <- data.frame(arquivo = caminhos, sha256 = unname(tools::sha256sum(caminhos)))
  }
  names(clima) <- nomes
  stopifnot(nrow(pontos) >= 3L, all(c("lon", "lat") %in% names(pontos)),
            all(is.finite(pontos$lon)), all(is.finite(pontos$lat)),
            all(abs(pontos$lon) <= 180), all(abs(pontos$lat) <= 90),
            terra::same.crs(clima, "EPSG:4326"),
            isTRUE(all.equal(terra::res(clima), rep(1 / 6, 2))))
  list(clima = clima, pontos = pontos, caso = caso, insumos = insumos)
}

validas_v05 <- function(raster) {
  tabela <- terra::values(raster)
  which(rowSums(is.finite(tabela)) == ncol(tabela))
}

presencas_v05 <- function(m, auditoria, area) {
  xy <- as.matrix(auditoria[c("lon", "lat")])
  auditoria$celula <- terra::cellFromXY(m, xy)
  dominio <- terra::rasterize(terra::vect(area), m[[1]], field = 1, touches = FALSE)
  dentro <- !is.na(terra::values(dominio)[auditoria$celula])
  valida <- auditoria$celula %in% validas_v05(m)
  auditoria[names(m)] <- terra::extract(m, xy)
  auditoria$decisao <- ifelse(!dentro, "fora_da_mascara",
                             ifelse(valida, "elegivel", "preditor_ausente"))
  elegiveis <- which(auditoria$decisao == "elegivel")
  # A entrada do Capítulo 7 já prioriza menor incerteza informada.
  duplicadas <- elegiveis[duplicated(auditoria$celula[elegiveis])]
  auditoria$decisao[duplicadas] <- "duplicata_na_celula"
  auditoria
}
