# Ave florestal fictícia. Nenhum registro real entra neste exercício.
cenario_v07 <- function(semente = 3607L) {
  grade <- terra::rast(xmin = -70, xmax = -50, ymin = -12, ymax = 0,
                       resolution = 0.25, crs = "EPSG:4326")
  celula <- seq_len(terra::ncell(grade))
  xy <- terra::xyFromCell(grade, celula)
  x <- xy[, 1]
  y <- xy[, 2]
  calor <- 25 + .18 * (x + 60) + sin(1.2 * y)
  umidade <- 55 + 12 * cos(.7 * x) + 2 * (y + 6)
  bloco <- 1L + (x > -62) + 2L * (y > -6)
  bloco[x >= -53] <- 5L
  valido <- !(x > -54 & x < -53) & !(x < -68 & y > -2)
  a <- data.frame(celula, lon = x, lat = y, bloco, calor, umidade)
  valores <- as.matrix(a[c("calor", "umidade")])
  valores[!valido, ] <- NA
  grade <- terra::setValues(rep(grade, 2), valores)
  names(grade) <- c("calor", "umidade")
  set.seed(semente)
  presenca <- unlist(lapply(1:5, function(g) {
    i <- which(valido & bloco == g)
    peso <- exp(-.6 * (calor[i] - 25.8)^2 + .025 * (umidade[i] - 55))
    sample(i, 20L, prob = peso)
  }))
  fundo <- unlist(lapply(1:5, function(g) {
    sample(setdiff(which(valido & bloco == g), presenca), 60L)
  }))
  list(grade = grade, p = a[presenca, ], b = a[fundo, ], semente = semente)
}

auc_v07 <- function(p, b) {
  if (!length(p) || !length(b) || any(!is.finite(c(p, b)))) return(NA_real_)
  d <- outer(p, b, "-")
  mean((d > 0) + .5 * (d == 0))
}

aicc_v07 <- function(logver, n, k) {
  if (n <= k + 1L || !is.finite(logver)) return(NA_real_)
  -2 * logver + 2 * k + 2 * k * (k + 1) / (n - k - 1)
}

limiares_v07 <- function(treino) {
  stopifnot(length(treino) > 0L, all(is.finite(treino)))
  c(Minimo = min(treino), P10 = unname(quantile(treino, .1, type = 7)))
}

prever_v07 <- function(modelo, dados) {
  as.numeric(predict(modelo, dados, type = "cloglog", clamp = TRUE))
}
