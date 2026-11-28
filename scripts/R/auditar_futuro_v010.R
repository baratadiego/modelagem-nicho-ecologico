# Auditoria posterior. Lê previsões existentes e confere a versão sem clamping em memória.
auditar_futuro <- function(local = ".trabalho-local/futuro-v010",
                           caso = ".trabalho-local/caso-ampliado-v071",
                           saida = "resultados/futuro-v010") {
  source("scripts/R/futuro_v010.R", local = TRUE)
  f <- read.csv(file.path(saida, "fontes.csv"))
  validar_matriz_futura(f)
  cache <- file.path(local, "insumos", f$arquivo)
  sha <- function(x) vapply(x, digest::digest, "", file = TRUE, algo = "sha256", USE.NAMES = FALSE)
  stopifnot(identical(sha(cache), f$sha256))
  produto <- function(n) terra::rast(file.path(local, "produtos", paste0(n, ".tif")))
  val <- function(x) terra::values(x)[, 1]
  grade <- produto("presente")
  atual <- val(grade)
  valido_atual <- is.finite(atual)
  pacote <- file.path(caso, "contemporaneo")
  ref <- read.csv("resultados/caso-ampliado-v071/manifesto-contemporaneo.csv")
  stopifnot(identical(sha(file.path(pacote, ref$arquivo)), ref$sha256))
  modelo <- readRDS(file.path(pacote, "modelo-treino-283.rds"))
  p10 <- read.csv(file.path(pacote, "parametros-contemporaneos.csv"))$p10
  loadNamespace("maxnet")
  m <- terra::rast(file.path(pacote, "mascara-M.tif"))
  m <- !is.na(val(terra::crop(terra::extend(m, grade), grade)))
  km2 <- val(terra::cellSize(grade, unit = "km", mask = FALSE,
                           rcx = max(nrow(grade), ncol(grade))))
  presente <- terra::rast(file.path("dados/brutos", sprintf("wc2.1_10m_bio_%d.tif", c(12, 15))))
  presente <- terra::values(terra::crop(presente, grade, snap = "near"))
  linha <- list()
  mascara <- is.finite(val(produto("score-1")))
  for (i in seq_len(nrow(f))) {
    score <- produto(paste0("score-", i))
    valores <- val(score)
    stopifnot(terra::compareGeom(grade, score), identical(!is.na(valores), mascara),
              all(is.finite(valores[mascara]) & valores[mascara] >= 0 & valores[mascara] <= 1))
    r <- terra::crop(terra::rast(cache[i]), grade, snap = "near")
    stopifnot(terra::compareGeom(grade, r), identical(as.integer(sub("^.*_", "", names(r))), 1:12))
    pr <- terra::values(r)
    faltantes <- rowSums(!is.finite(pr))
    completo <- faltantes == 0
    anual <- rowSums(pr)
    causa <- ifelse(!valido_atual, "sem_presente", ifelse(!completo, "mes_ausente",
                     ifelse(anual == 0, "chuva_anual_zero", "comparavel")))
    stopifnot(identical(causa == "comparavel", mascara))
    q <- pr[mascara, , drop = FALSE]
    mu <- rowMeans(q)
    novo <- data.frame(bio12 = anual[mascara],
                      bio15 = 100 * sqrt(rowSums((q - mu)^2) / 11) / (mu + 1))
    sem <- predict(modelo, novo, clamp = FALSE, type = "cloglog")
    delta <- novo - presente[mascara, , drop = FALSE]
    stopifnot(all(is.finite(sem) & sem >= 0 & sem <= 1))
    for (dom in c("M", "janela_geometrica")) {
      d <- if (dom == "M") m else rep(TRUE, length(m))
      com <- d & mascara
      pareado <- d[mascara]
      area <- function(x) sum(km2[d & x])
      linha[[length(linha) + 1L]] <- cbind(f[i, c("gcm","ssp","periodo")], dominio = dom,
        celulas = sum(com), comum_km2 = area(mascara), presente_p10_km2 = area(mascara & atual >= p10),
        sem_presente_n = sum(d & causa == "sem_presente"),
        sem_presente_km2 = area(causa == "sem_presente"),
        mes_ausente_n = sum(d & causa == "mes_ausente"),
        mes_ausente_km2 = area(causa == "mes_ausente"),
        todos_meses_ausentes_n = sum(d & causa == "mes_ausente" & faltantes == 12),
        chuva_anual_zero_n = sum(d & causa == "chuva_anual_zero"),
        chuva_anual_zero_km2 = area(causa == "chuva_anual_zero"),
        delta_bio12 = weighted.mean(delta$bio12[pareado], km2[com]),
        delta_bio15 = weighted.mean(delta$bio15[pareado], km2[com]))
    }
  }
  x <- do.call(rbind, linha)
  stopifnot(all(vapply(split(x$presente_p10_km2, x$dominio), function(z) length(unique(z)) == 1L, logical(1))))
  write.csv(x, file.path(saida, "auditoria-cobertura.csv"), row.names = FALSE)

  a <- read.csv(file.path(saida, "areas.csv"))
  a <- subset(a, regra == "P10" & modo == "clamp")
  a$presente_p10_km2 <- a$perda + a$estavel_acima
  a$liquida_pct <- 100 * a$liquida / a$presente_p10_km2
  ordenar <- match(paste(a$gcm, a$ssp, a$periodo, a$dominio),
                   with(x, paste(gcm, ssp, periodo, sub("_geometrica", "", dominio))))
  stopifnot(all(abs(x$presente_p10_km2[ordenar] - a$presente_p10_km2) < 1e-6))
  write.csv(a, file.path(saida, "mudanca-percentual.csv"), row.names = FALSE)
}
