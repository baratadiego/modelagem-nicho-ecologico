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
conferir_blocos_v07 <- function(met, por_bloco, grupos) {
  esperados <- sort(unique(grupos$occs.grp))
  stopifnot(identical(esperados, 1:4), setequal(esperados, grupos$bg.grp),
            !anyNA(met$tune.args), !anyDuplicated(met$tune.args))
  ids <- as.character(met$tune.args)
  inesperados <- !por_bloco$tune.args %in% ids
  if (any(inesperados)) {
    print(por_bloco[inesperados, c("tune.args", "fold")])
    stop("Tabela por bloco contém configuração não reconhecida.")
  }
  relatorio <- lapply(ids, function(id) {
    x <- por_bloco[which(por_bloco$tune.args == id), ]
    linhas_validas <- is.finite(x$auc.val) & x$auc.val >= 0 & x$auc.val <= 1 &
      is.finite(x$or.10p) & x$or.10p >= 0 & x$or.10p <= 1
    faltam <- setdiff(esperados, x$fold)
    extras <- unique(x$fold[!x$fold %in% esperados])
    duplicados <- unique(x$fold[duplicated(x$fold)])
    invalidos <- unique(x$fold[!linhas_validas])
    confere <- nrow(x) == length(esperados) && !length(faltam) && !length(extras) &&
      !length(duplicados) && !length(invalidos)
    i <- match(id, ids)
    medias_ok <- confere && isTRUE(all.equal(mean(x$auc.val), met$auc.val.avg[i])) &&
      isTRUE(all.equal(mean(x$or.10p), met$or.10p.avg[i]))
    data.frame(tune.args = id, blocos_presentes = nrow(x),
               faltantes = paste(faltam, collapse = ","),
               inesperados = paste(extras, collapse = ","),
               duplicados = paste(duplicados, collapse = ","),
               metricas_invalidas = paste(invalidos, collapse = ","),
               medias_conferem = medias_ok, apta = medias_ok & is.finite(met$ncoef[i]))
  })
  do.call(rbind, relatorio)
}

regioes_v07 <- function(grade, validas) {
  # Os limites correspondem ao desenho pré-fixado da simulação do Capítulo 21.
  lon <- terra::xyFromCell(grade, validas)[, 1]
  stopifnot(all(lon <= -54 | lon >= -53))
  list(Total = validas, Interno = validas[lon <= -54], Reservado = validas[lon >= -53])
}
