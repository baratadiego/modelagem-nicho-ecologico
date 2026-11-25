# Reutilize os RDS e os insumos arquivados, sem ajustar modelos.
executar <- function(arquivo, bloco, ambiente) {
  texto <- readLines(arquivo, encoding = "UTF-8")
  inicio <- which(texto == "```r")[bloco]
  fim <- which(seq_along(texto) > inicio & texto == "```")[1]
  eval(parse(text = texto[seq.int(inicio + 1L, fim - 1L)]), envir = ambiente)
}

invisible(loadNamespace("maxnet"))
source("scripts/R/modelagem_v06.R")
grade <- terra::rast(nrows = 1, ncols = 3, xmin = -60, xmax = -57, ymin = -5, ymax = -4,
                     crs = "EPSG:4326")
grade <- terra::setValues(rep(grade, 4), cbind(BIO1 = 1:3, BIO4 = c(1, NA, 3),
                                            BIO12 = 1:3, BIO15 = 1:3))
names(grade) <- c("BIO1", "BIO4", "BIO12", "BIO15")
d <- mascara_v06(grade, c("BIO1", "BIO15"))
stopifnot(identical(d$celulas, c(1L, 3L)), d$excluidas_pelas_demais == 1L,
          all(is.na(terra::values(d$grade)[2, ])))
asc <- terra::writeRaster(d$grade[[1]], tempfile(fileext = ".asc"), NAflag = -9999)
stopifnot(identical(which(is.finite(terra::values(asc))), d$celulas))
executar("capitulos/16-entendendo-maxent.qmd", 1, new.env())

for (caso in c("ficticio", "cc0")) {
  e <- new.env()
  e$ajuste_v06 <- readRDS(file.path("dados/processados", paste0("cap-v06-", caso), "maxnet-ajuste.rds"))
  e$modelo_v06 <- e$ajuste_v06$modelo
  pasta <- file.path("dados/processados", paste0("cap-v06-revisao35-", caso))
  Sys.setenv(V06_INSUMOS = e$ajuste_v06$origem, V06_SAIDA = pasta)
  executar("capitulos/17-maxent-java.qmd", 1, e)
  stopifnot(e$dominio_v06$excluidas_pelas_demais == 0L)
  executar("capitulos/20-predicoes.qmd", 1, e)
  com_delta <- caso == "cc0"
  dif <- terra::rast(file.path(pasta, "cap20-clamping-diferenca.tif"))
  csv <- file.path(pasta, "cap20-clamping-celulas-maximas.csv")
  stopifnot(identical(which(is.finite(terra::values(dif))), e$validas),
            isTRUE(all.equal(as.numeric(terra::values(dif))[e$validas], e$delta)),
            identical(file.exists(csv), com_delta))
  if (com_delta) {
    top <- read.csv(csv)
    stopifnot(all(abs(top$diferenca - e$delta_clamp_max) <= e$tolerancia),
              abs(e$delta_clamp_max - 0.00632819) < 1e-7)
  } else {
    stopifnot(all(e$delta == 0))
  }
}
