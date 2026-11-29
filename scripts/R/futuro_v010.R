# Pares de previsão na mesma grade: NA representa ausência de previsão comparável.
transicao_futura <- function(atual, futuro, corte) {
  stopifnot(length(atual) == length(futuro), length(corte) == 1L, is.finite(corte))
  a <- atual >= corte
  f <- futuro >= corte
  ifelse(is.finite(atual) & is.finite(futuro), as.integer(a) * 2L + as.integer(f), NA_integer_)
}

areas_futuras <- function(atual, futuro, corte, km2, dominio = rep(TRUE, length(km2))) {
  stopifnot(length(km2) == length(atual), length(dominio) == length(km2),
            !anyNA(dominio), all(is.finite(km2) & km2 > 0))
  tr <- transicao_futura(atual, futuro, corte)
  validas <- dominio & !is.na(tr)
  areas <- vapply(0:3, function(i) sum(km2[validas & tr == i]), numeric(1))
  data.frame(comum = sum(km2[validas]), excluida = sum(km2[dominio & !validas]),
             estavel_abaixo = areas[1], ganho = areas[2], perda = areas[3],
             estavel_acima = areas[4], liquida = areas[2] - areas[3])
}

validar_matriz_futura <- function(fontes) {
  esperado <- expand.grid(gcm = c("MIROC6", "MRI-ESM2-0", "IPSL-CM6A-LR"),
    ssp = c("ssp126", "ssp245", "ssp585"),
    periodo = c("2041-2060", "2061-2080", "2081-2100"))
  chave <- function(x) with(x, paste(gcm, ssp, periodo, sep = "/"))
  stopifnot(nrow(fontes) == nrow(esperado), !anyDuplicated(chave(fontes)),
            setequal(chave(fontes), chave(esperado)))
  invisible(fontes)
}
executar_futuro <- function(cache = ".trabalho-local/futuro-v010/insumos",
                            caso = ".trabalho-local/caso-ampliado-v071",
                            saida = ".trabalho-local/futuro-v010/produtos",
                            clima = "dados/brutos") {
  source("scripts/R/paleoclima_v08.R", local = TRUE)
  dir.create(saida, recursive = TRUE, showWarnings = FALSE)
  guardar <- function(x, nome) write.csv(x, file.path(saida, paste0(nome, ".csv")), row.names = FALSE)
  pacote <- file.path(caso, "contemporaneo")
  ref <- read.csv("resultados/caso-ampliado-v071/manifesto-contemporaneo.csv")
  arqs <- file.path(pacote, ref$arquivo)
  stopifnot(identical(hash_v08(arqs), ref$sha256), all(file.info(arqs)$size == ref$bytes))
  meta <- read.csv(file.path(pacote, "parametros-contemporaneos.csv"))
  ped <- c("bio12", "bio15")
  ajuste <- file.path(caso, "caso.rds")
  stopifnot(identical(hash_v08(ajuste), meta$modelo_origem_sha256))
  o <- readRDS(ajuste)
  modelo <- readRDS(file.path(pacote, "modelo-treino-283.rds"))
  stopifnot(identical(modelo, o$modelo), identical(o$pred, ped), nrow(o$treino) == 283,
            nrow(o$b) == 4000, meta$fc == "L", meta$rm == 2, meta$saida == "cloglog", meta$clamping)

  mascaram <- rast(file.path(pacote, "mascara-M.tif"))
  cm <- rast(file.path(pacote, "clima-em-M.tif"))[[ped]]
  refmapa <- rast(file.path(pacote, "adequabilidade-contemporanea.tif"))
  stopifnot(compareGeom(cm, refmapa, mascaram))
  dados <- as.data.frame(values(cm))
  ok <- complete.cases(dados)
  estimado <- prever_v07(modelo, dados[ok, ])
  stopifnot(sum(ok) == 16423, identical(ok, !is.na(values(mascaram)[, 1])),
            identical(ok, is.finite(values(refmapa)[, 1])))
  erro <- max(abs(estimado - values(refmapa)[ok, 1]))
  stopifnot(erro < 1e-10)
  guardar(data.frame(celulas = sum(ok), erro_maximo = erro, p10 = meta$p10,
                     entropia = modelo$entropy, sha256 = ref$sha256[ref$arquivo == "modelo-treino-283.rds"]),
          "reproducao")

  bandas <- sprintf("wc2.1_10m_bio_%d.tif", c(12, 15))
  checksum <- read.table("dados/metadados/caso-v071-entradas.sha256")
  stopifnot(identical(hash_v08(file.path(clima, bandas)), checksum$V1[match(bandas, checksum$V2)]))
  x <- crop(rast(file.path(clima, bandas)), ext(-82, -43, -20, 12), snap = "near")
  names(x) <- ped
  alvo <- x[[1]]
  m <- !is.na(values(crop(extend(mascaram, alvo), alvo))[, 1])
  stopifnot(sum(m) == sum(ok))
  km2 <- values(cellSize(alvo, unit = "km", mask = FALSE, rcx = max(nrow(alvo), ncol(alvo))))[, 1]
  atual <- rep(NA_real_, ncell(alvo))
  v <- as.data.frame(values(x))
  terra_atual <- complete.cases(v)
  atual[terra_atual] <- prever_v07(modelo, v[terra_atual, ])
  stopifnot(all(abs(atual[m] - estimado) < 1e-10), is.finite(meta$p10))
  suporte <- rbind(o$treino[ped], o$b[ped])

  fontes <- read.csv("resultados/futuro-v010/fontes.csv")
  validar_matriz_futura(fontes)
  stopifnot(nrow(fontes) > 0, !anyDuplicated(fontes[c("gcm", "ssp", "periodo")]),
            identical(hash_v08(file.path(cache, fontes$arquivo)), fontes$sha256),
            all(file.info(file.path(cache, fontes$arquivo))$size == fontes$bytes))
  scores <- matrix(NA_real_, nrow = ncell(alvo), ncol = nrow(fontes))
  avisos <- compartimentos <- list()
  for (i in seq_len(nrow(fontes))) {
    r <- rast(file.path(cache, fontes$arquivo[i]))
    meses <- as.integer(sub("^.*_", "", names(r)))
    stopifnot(nlyr(r) == 12L, identical(meses, 1:12), same.crs(r, alvo),
              max(abs(res(r) - res(alvo))) < 1e-8, max(abs(origin(r) - origin(alvo))) < 1e-8)
    r <- crop(r, ext(alvo), snap = "near")
    stopifnot(compareGeom(r, alvo))
    mensal <- values(r)
    stopifnot(all(is.na(mensal) | (is.finite(mensal) & mensal >= 0 & mensal < 3000)))
    bio <- bio_v08(mensal, divisor = 11, acrescimo = 1)
    valido <- terra_atual & complete.cases(bio)
    stopifnot(any(valido))
    f <- sem <- nov <- rep(NA_real_, ncell(alvo))
    f[valido] <- predict(modelo, bio[valido, ], clamp = TRUE, type = "cloglog")
    sem[valido] <- predict(modelo, bio[valido, ], clamp = FALSE, type = "cloglog")
    nov[valido] <- novidade_v08(suporte, bio[valido, ])$novidade
    stopifnot(all(is.finite(f[valido]) & f[valido] >= 0 & f[valido] <= 1),
              all(is.finite(sem[valido]) & sem[valido] >= 0 & sem[valido] <= 1))
    scores[, i] <- f
    writeRaster(setValues(alvo, f), file.path(saida, paste0("score-", i, ".tif")), overwrite = TRUE)
    writeRaster(setValues(alvo, nov), file.path(saida, paste0("novidade-", i, ".tif")), overwrite = TRUE)
    writeRaster(setValues(alvo, transicao_futura(atual, f, meta$p10)), file.path(saida, paste0("transicao-", i, ".tif")), overwrite = TRUE)

    for (nome in c("M", "janela")) {
      dominio <- if (nome == "M") m else terra_atual
      comum <- dominio & valido
      avisos[[length(avisos) + 1L]] <- data.frame(i, dominio = nome, validas = sum(comum),
        bio12_min = min(bio$bio12[comum]), bio12_max = max(bio$bio12[comum]),
        bio15_min = min(bio$bio15[comum]), bio15_max = max(bio$bio15[comum]),
        novidade_marginal = sum(km2[comum & nov == 2]), novidade_conjunta = sum(km2[comum & nov == 1]),
        delta_clamp_max = max(abs(f[comum] - sem[comum])))
      for (regra in c("P10", "minimo")) {
        corte <- if (regra == "P10") meta$p10 else meta$minimo
        for (modo in c("clamp", "sem_clamp", "so_suporte")) {
          p <- switch(modo, clamp = f, sem_clamp = sem, so_suporte = ifelse(nov == 0, f, NA_real_))
          t <- areas_futuras(atual, p, corte, km2, dominio)
          stopifnot(abs(t$comum - sum(t[3:6])) < 1e-6)
          compartimentos[[length(compartimentos) + 1L]] <- cbind(i, dominio = nome, regra, modo, t)
        }
      }
    }
  }
  acordo <- list()
  grupos <- split(seq_len(nrow(fontes)), interaction(fontes$ssp, fontes$periodo))
  for (ids in grupos) {
    if (length(ids) < 2L) next
    dados <- scores[, ids, drop = FALSE]
    freq <- rowSums(dados >= meta$p10)
    n <- length(ids)
    chave <- paste(fontes$ssp[ids[1]], fontes$periodo[ids[1]], sep = "-")
    writeRaster(setValues(alvo, freq), file.path(saida, paste0("acordo-", chave, ".tif")), overwrite = TRUE)
    for (nome in c("M", "janela")) {
      dominio <- if (nome == "M") m else terra_atual
      acordo[[length(acordo) + 1L]] <- data.frame(chave, dominio = nome, gcm = n, votos = 0:n,
        km2 = vapply(0:n, function(k) sum(km2[dominio & !is.na(freq) & freq == k]), numeric(1)),
        excluida = sum(km2[dominio & is.na(freq)]))
    }
  }
  juntar <- function(t) merge(cbind(i = seq_len(nrow(fontes)), fontes[c("gcm", "ssp", "periodo")]),
                              do.call(rbind, t), by = "i", sort = FALSE)
  guardar(juntar(compartimentos), "areas")
  guardar(juntar(avisos), "diagnosticos")
  if (length(acordo)) guardar(do.call(rbind, acordo), "acordo")
  guardar(fontes, "fontes")
  writeRaster(setValues(alvo, atual), file.path(saida, "presente.tif"), overwrite = TRUE)
}
