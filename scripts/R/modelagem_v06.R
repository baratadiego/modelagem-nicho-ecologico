# Leitura dos quatro produtos do Capítulo 14 sem depender de downloads.
insumos_v06 <- function(pasta, desenho = "Uniforme", semente = 531,
                        bandas = c("BIO1", "BIO15")) {
  arquivo <- function(nome) file.path(pasta, nome)
  manifesto <- readRDS(arquivo("execucao.rds"))
  if (!manifesto$caso %in% c("Fictício, sem espécie real", "WorldClim 2.1 e GBIF")) {
    stop("Use uma execução fictícia ou CC0 do Capítulo 14, separada do caso histórico.")
  }
  grade <- terra::rast(arquivo("cap14-grade-calibracao.tif"))
  p <- read.csv(arquivo("cap14-presencas.csv"))
  b <- read.csv(arquivo("cap14-background.csv"), encoding = "UTF-8")
  b <- b[which(b$desenho == desenho & b$semente == semente), ]
  if (nrow(p) < 8L || nrow(b) < 20L) {
    stop("A prática exige ao menos oito presenças e vinte linhas de um único sorteio.")
  }
  stopifnot(identical(names(grade), manifesto$bandas),
            terra::same.crs(grade, manifesto$crs), terra::same.crs(grade, "EPSG:4326"),
            isTRUE(all.equal(as.vector(terra::ext(grade)), manifesto$extensao)),
            isTRUE(all.equal(terra::res(grade), manifesto$resolucao)),
            length(bandas) > 0L, !anyDuplicated(bandas), all(bandas %in% names(grade)),
            semente %in% manifesto$sementes, nrow(b) == manifesto$n_background)
  for (tabela in list(p, b)) {
    xy <- as.matrix(tabela[c("lon", "lat")])
    valores <- terra::extract(grade, xy)
    stopifnot(!anyNA(tabela$celula), !anyDuplicated(tabela$celula),
              all(tabela$celula == terra::cellFromXY(grade, xy)),
              all(is.finite(as.matrix(valores))),
              isTRUE(all.equal(as.matrix(valores), as.matrix(tabela[names(grade)]),
                               tolerance = 1e-7, check.attributes = FALSE)))
  }
  if (isTRUE(manifesto$excluir_presencas)) stopifnot(!any(b$celula %in% p$celula))
  dados <- rbind(p[bandas], b[bandas])
  if (any(vapply(dados, function(x) length(unique(x)) < 2L, logical(1)))) {
    stop("Há preditor constante na amostra de ajuste.")
  }
  list(grade = grade, p = p, b = b, dados = dados, manifesto = manifesto,
       bandas = bandas, desenho = desenho, semente = semente)
}
mascara_v06 <- function(grade, bandas) {
  valores <- terra::values(grade)
  elegiveis <- rowSums(is.finite(valores)) == ncol(valores)
  selecionadas <- rowSums(is.finite(valores[, bandas, drop = FALSE])) == length(bandas)
  mascara <- terra::setValues(grade[[1]], ifelse(elegiveis, 1, NA_real_))
  list(grade = terra::mask(grade[[bandas]], mascara), celulas = which(elegiveis),
       excluidas_pelas_demais = sum(selecionadas & !elegiveis))
}
