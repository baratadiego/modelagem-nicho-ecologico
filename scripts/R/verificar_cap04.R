# Repete o ajuste com os dados, blocos e rasters exportados pelo Wallace.
args <- commandArgs(trailingOnly = TRUE)
saida <- if (length(args)) args[1] else "resultados/cap04-local"
arquivo <- function(nome) file.path(saida, nome)
particoes <- utils::read.csv(arquivo("particoes.csv"))
observado <- utils::read.csv(arquivo("avaliacao.csv"))
presenca <- particoes$scientific_name != "background"
occs <- particoes[presenca, c("longitude", "latitude")]
bg <- particoes[!presenca, c("longitude", "latitude")]
blocos <- list(occs.grp = particoes$group[presenca], bg.grp = particoes$group[!presenca])
stopifnot(nrow(occs) == 119L, nrow(bg) == 10000L,
          length(unique(blocos$occs.grp)) == 4L, nrow(observado) == 4L)

temporario <- tempfile("cap04-")
dir.create(temporario)
tryCatch({
  rasters <- utils::unzip(arquivo("clima-recortado.zip"), exdir = temporario)
  clima <- terra::rast(rasters[grepl("\\.tif$", rasters)])
  terra::compareGeom(clima, terra::rast(arquivo("adequabilidade.tif")), stopOnError = TRUE)
  ajuste <- ENMeval::ENMevaluate(
    occs = occs, bg = bg, envs = clima, partitions = "user", user.grp = blocos,
    tune.args = list(fc = c("L", "LQ"), rm = c(1, 2)),
    algorithm = "maxnet", doClamp = TRUE, parallel = FALSE
  )
  obtido <- ajuste@results
  campos <- c("fc", "rm", "auc.val.avg", "or.10p.avg", "AICc")
  stopifnot(all(campos %in% names(observado)), all(campos %in% names(obtido)))
  observado <- observado[order(observado$fc, observado$rm), campos]
  obtido <- obtido[order(obtido$fc, obtido$rm), campos]
  comparacao <- all.equal(observado, obtido, tolerance = 1e-5, check.attributes = FALSE)
  if (!isTRUE(comparacao)) stop(paste(comparacao, collapse = "\n"))

  pred <- terra::rast(arquivo("adequabilidade.tif"))
  mapa <- terra::values(pred, mat = FALSE)
  modelo <- ajuste@models[["fc.L_rm.1"]]
  # O módulo Map Prediction 2.2.1 chama maxnet com clamp = FALSE.
  valores <- as.data.frame(terra::values(clima))
  completas <- stats::complete.cases(valores)
  previsto <- rep(NA_real_, nrow(valores))
  previsto[completas] <- stats::predict(modelo, valores[completas, ],
                                       type = "cloglog", clamp = FALSE)
  stopifnot(any(is.finite(mapa)), all(is.na(mapa) | mapa >= 0 & mapa <= 1),
            identical(is.na(mapa), is.na(previsto)))
  diferenca <- max(abs(mapa - previsto), na.rm = TRUE)
  if (diferenca > 1e-5) stop("Diferença excessiva entre os rasters: ", diferenca)
  cat("Presenças por bloco:", paste(table(blocos$occs.grp), collapse = ", "), "\n")
  cat("Background por bloco:", paste(table(blocos$bg.grp), collapse = ", "), "\n")
  print(obtido, row.names = FALSE)
  cat("Células de previsão:", sum(is.finite(mapa)), "\n")
  cat("Intervalo de adequabilidade:", paste(range(mapa, na.rm = TRUE), collapse = " a "), "\n")
  cat("Diferença absoluta máxima de adequabilidade:", diferenca, "\n")
  raster_avaliacao <- terra::values(ajuste@predictions[["fc.L_rm.1"]], mat = FALSE)
  cat("Diferença máxima entre o mapa e a previsão com clamping do ajuste:",
      max(abs(mapa - raster_avaliacao), na.rm = TRUE), "\n")
}, finally = unlink(temporario, recursive = TRUE))
