# Executa os blocos publicados, sem rede e sem reexecutar modelagens.
# Defina V05_RETIDOS e V05_CLIMA para repetir com insumos reais já disponíveis.
capitulos <- list.files("capitulos", "^(09|1[0-4])-.*[.]qmd$", full.names = TRUE)
stopifnot(length(capitulos) == 6L)
if (!nzchar(Sys.getenv("V05_SAIDA"))) Sys.setenv(V05_SAIDA = tempfile("ambiente-v05-"))
sessao <- new.env(parent = globalenv())
for (arquivo in capitulos) {
  linhas <- readLines(arquivo, encoding = "UTF-8", warn = FALSE)
  inicios <- which(linhas == "```r")
  stopifnot(length(inicios) >= 1L)
  for (inicio in inicios) {
    fim <- which(seq_along(linhas) > inicio & linhas == "```")[1]
    stopifnot(!is.na(fim))
    cat("\n", arquivo, " (linha ", inicio, ")\n", sep = "")
    eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), envir = sessao)
  }
}
with(sessao, {
  stopifnot(all(names(clima) == c("BIO1", "BIO4", "BIO12", "BIO15")),
            nrow(por_local) == nrow(pontos), terra::compareGeom(original, alinhado),
            all(diff(cobertura$area_geometrica_km2) > 0), all(diff(cobertura$celulas) > 0),
            all(diff(cobertura$area_valida_km2) > 0),
            all(diag(pearson[[1]]) == 1), all(diag(spearman[[1]]) == 1),
            nrow(background) == 4 * n, all(background$celula %in% universo),
            terra::compareGeom(m, terra::rast(file.path(saida, "cap14-grade-calibracao.tif"))),
            all(file.exists(file.path(saida, c("cap11-grade.png", "cap12-m.png",
                                             "cap13-correlacao.png", "cap14-background.png")))))
  primeiro <- subset(background, desenho == "Uniforme" & semente == 531)
  stopifnot(identical(primeiro$celula, sortear("Uniforme", 531)$celula))
  print(paste("Produtos em", saida))
  stopifnot(!anyDuplicated(presencas$celula), all(presencas$celula %in% validas_v05(m)),
            identical(readRDS(file.path(saida, "execucao.rds"))$sementes, sementes))

  # Reexecute apenas a amostragem com exclusão sobre a máscara do exercício.
  universo_original <- universo
  universo <- setdiff(universo, presencas$celula)
  centros <- terra::xyFromCell(m, universo)
  oeste <- centros[, 1] < median(centros[, 1])
  preditores <- terra::values(m)[universo, , drop = FALSE]
  stopifnot(!any(sortear("Exclusão", 531)$celula %in% presencas$celula))
  universo <- universo_original
})

# Grade fictícia mínima com NA em apenas uma banda e ponto fora da extensão.
base <- terra::rast(xmin = -60, xmax = -58, ymin = -5, ymax = -3,
                    resolution = 1, crs = "EPSG:4326")
camadas <- terra::setValues(rep(base, 4), cbind(1:4, 1:4, c(1, NA, 3, 4), 1:4))
names(camadas) <- c("BIO1", "BIO4", "BIO12", "BIO15")
area <- sf::st_as_sf(terra::as.polygons(terra::ext(base), crs = terra::crs(base)))
xy_teste <- rbind(terra::xyFromCell(base, c(1, 1, 2)), c(-57, -4))
teste <- presencas_v05(camadas, data.frame(id = letters[1:4], lon = xy_teste[, 1], lat = xy_teste[, 2]), area)
stopifnot(identical(teste$decisao, c("elegivel", "duplicata_na_celula",
                                   "preditor_ausente", "fora_da_mascara")),
          identical(validas_v05(camadas), c(1L, 3L, 4L)))
cat("Blocos R dos capítulos 9 a 14 verificados.\n")
