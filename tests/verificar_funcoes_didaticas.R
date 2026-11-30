source("tests/ler_exemplo_r.R")
e <- new.env()
eval(ler_exemplo_r("capitulos/22-metricas.qmd", "metricas-roc"), e)
stopifnot(e$auc == .625, e$omissao == .5, is.na(e$criterios[["indefinido"]]))
stopifnot(identical(e$auc, e$auc_v07(e$escores_p, e$escores_b)),
          identical(e$calcular_limiares(c(.4,.7,.8,.9)), e$limiares_v07(c(.4,.7,.8,.9))),
          !exists("auc_pb", envir = globalenv(), inherits = FALSE),
          e$tss == 0, isTRUE(all.equal(e$brier, .185)),
          isTRUE(all.equal(e$criterios[["AICc"]], 28 + 12 / 7)))

# Reconstrua a ROC com todos os escores distintos, agrupando empates.
limiares <- c(Inf, sort(unique(c(e$escores_p, e$escores_b)), decreasing = TRUE))
tp <- vapply(limiares, function(t) mean(e$escores_p >= t), numeric(1))
fp <- vapply(limiares, function(t) mean(e$escores_b >= t), numeric(1))
stopifnot(identical(tp, c(0,.5,1,1)), identical(fp, c(0,.5,.5,1)),
          sum(diff(fp) * (head(tp, -1) + tail(tp, -1)) / 2) == e$auc)

paleo <- new.env()
eval(ler_exemplo_r("capitulos/30-transferencia-temporal.qmd", "transferencia-cloglog"), paleo)
stopifnot(identical(unname(paleo$escore >= paleo$p10), c(FALSE, TRUE)),
          identical(round(paleo$janela$discordancia_pct, 1), c(10.7, 22.9)))

# Execute o exemplo publicado de MaxEnt, incluindo a normalização do peso.
maxent <- new.env()
eval(ler_exemplo_r("capitulos/16-entendendo-maxent.qmd", "maxent-normalizacao"), maxent)
stopifnot(isTRUE(all.equal(unname(maxent$beta_calor), log(6))),
          isTRUE(all.equal(sum(maxent$pesos), 2)),
          isTRUE(all.equal(unname(maxent$massa / maxent$referencia), c(.5, 3))))

# O identificador, e não a ordem, seleciona o bloco.
temporario <- tempfile(fileext = ".qmd")
writeLines(c("```r", "stop('bloco errado')", "```", "<!-- exemplo-r: unico -->",
             "```r", "1 + 2", "```"), temporario)
stopifnot(eval(ler_exemplo_r(temporario, "unico")) == 3,
          inherits(try(ler_exemplo_r(temporario, "ausente"), silent = TRUE), "try-error"))
cat("<!-- exemplo-r: unico -->\n", file = temporario, append = TRUE)
stopifnot(inherits(try(ler_exemplo_r(temporario, "unico"), silent = TRUE), "try-error"))
unlink(temporario)

# A interface mantém a transformação publicada e a ordem das células.
eta <- c(baixo = -10, medio = 0, alto = 2)
stopifnot(identical(paleo$transformar_cloglog(eta), -expm1(-exp(eta))))

grade <- new.env()
eval(ler_exemplo_r("capitulos/25-limiares.qmd", "limiares-grade"), grade)
for (corte in c(.50, .75)) {
  stopifnot(identical(grade$classificar_adequabilidade(grade$escores, corte),
                      ifelse(grade$escores >= corte, 1L, 0L)))
}
stopifnot(mean(grade$classe_050, na.rm = TRUE) == 3/5,
          mean(grade$classe_075, na.rm = TRUE) == 2/5)

invisible(ler_exemplo_r("capitulos/25-limiares.qmd", "limiares-projecao"))
invisible(ler_exemplo_r("capitulos/31-novidade-paleoclimatica.qmd", "novidade-recorte"))
triangulo <- ler_exemplo_r("capitulos/31-novidade-paleoclimatica.qmd", "novidade-triangulo")
if (all(vapply(c("terra", "sf", "maxnet"), requireNamespace, logical(1), quietly = TRUE))) {
  raster <- terra::setValues(terra::rast(nrows = 2, ncols = 3), grade$escores)
  for (corte in c(.50, .75)) {
    anterior <- terra::ifel(raster >= corte, 1, 0)
    atual <- terra::setValues(raster, grade$classificar_adequabilidade(grade$escores, corte))
    stopifnot(terra::compareGeom(anterior, atual),
              isTRUE(all.equal(terra::values(anterior), terra::values(atual))))
  }
  novidade <- new.env()
  eval(triangulo, novidade)
  stopifnot(identical(novidade$diagnostico$novidade, 0:2),
            identical(novidade$diagnostico, novidade$novidade_v08(novidade$treino, novidade$alvo)),
            identical(novidade$diagnostico,
                      novidade$diagnosticar_novidade(novidade$treino[2:1], novidade$alvo[2:1])))
} else {
  message("Exemplo do triângulo requer terra, sf e maxnet.")
}

# Capítulos 25 e 31: os blocos publicados usam apenas as interfaces didáticas.
chamadas_historicas <- function(expr) {
  nomes <- unique(unlist(lapply(expr, all.names)))
  grep("_v0[0-9]+$", nomes, value = TRUE)
}
stopifnot(!length(chamadas_historicas(ler_exemplo_r("capitulos/25-limiares.qmd", "limiares-projecao"))),
          !length(chamadas_historicas(ler_exemplo_r("capitulos/31-novidade-paleoclimatica.qmd", "novidade-recorte"))),
          !length(chamadas_historicas(triangulo)))

# Equivalência das novas interfaces com as implementações históricas preservadas.
if (all(vapply(c("terra", "sf", "maxnet"), requireNamespace, logical(1), quietly = TRUE))) {
  eq <- new.env()
  sys.source("scripts/R/paleoclima_v08.R", envir = eq)
  sys.source("scripts/R/funcoes_didaticas.R", envir = eq)

  # Regiões da simulação: grade que cruza o setor interno, a faixa excluída e o reservado.
  g <- terra::rast(nrows = 2, ncols = 6, xmin = -57, xmax = -51, ymin = -2, ymax = 0)
  validas <- setdiff(seq_len(terra::ncell(g)), terra::cellFromXY(g, cbind(-53.5, c(-.5, -1.5))))
  stopifnot(identical(eq$separar_regioes_simulacao(g, validas), eq$regioes_v07(g, validas)),
            length(eq$separar_regioes_simulacao(g, validas)$Reservado) == 4L)

  # BIO12/BIO15 e harmonização com chuva mensal fictícia, incluindo NA e referência nula.
  set.seed(31)
  m <- function() matrix(round(runif(48, 10, 400)), 4, 12)
  passado <- m(); legado <- m(); moderno <- m()
  legado[2, 5] <- 0; passado[3, 1] <- NA
  stopifnot(identical(eq$harmonizar_precipitacao(passado, legado, moderno),
                      eq$delta_v08(passado, legado, moderno)),
            identical(eq$calcular_bio12_bio15(moderno), eq$bio_v08(moderno, 11, 1)),
            identical(eq$calcular_bio12_bio15(moderno, 12, 0), eq$bio_v08(moderno, 12, 0)))

  # Previsão cloglog com clamping, na ordem das linhas.
  dados <- data.frame(bio12 = c(runif(30, 1500, 3000), runif(60, 800, 3500)),
                      bio15 = c(runif(30, 20, 50), runif(60, 10, 90)))
  ajuste <- maxnet::maxnet(rep(1:0, c(30, 60)), dados, maxnet::maxnet.formula(rep(1:0, c(30, 60)), dados, classes = "l"))
  alvo_prev <- data.frame(bio12 = c(500, 2000, 4000), bio15 = c(5, 40, 95))
  stopifnot(identical(eq$prever_adequabilidade(ajuste, alvo_prev), eq$prever_v07(ajuste, alvo_prev)))

  # O recorte mensal depende de insumos locais: confira o repasse dos argumentos.
  eq$exemplo_mensal_v08 <- function(cenario, limites) list(cenario = cenario, limites = limites)
  repasse <- eq$ler_recorte_mensal("mr-lgm")
  stopifnot(identical(repasse$cenario, "mr-lgm"),
            identical(as.vector(repasse$limites), as.vector(terra::ext(-62, -60, -4, -2))))
  cat("Interfaces dos capítulos 25 e 31 equivalentes às implementações históricas.\n")
} else {
  message("Equivalência das interfaces requer terra, sf e maxnet.")
}

# Exemplos novos dos capítulos 15 e 27.
cons <- new.env()
eval(ler_exemplo_r("capitulos/15-algoritmos.qmd", "consenso-divergencia"), cons)
stopifnot(isTRUE(all.equal(unname(round(cons$consenso, 2)), c(.80, .55, .47, .60))),
          which.max(cons$amplitude) == 3L, isTRUE(all.equal(cons$amplitude[[3]], .55)))
ge <- new.env()
eval(ler_exemplo_r("capitulos/27-fundamentos-paleoclimaticos.qmd", "espacos-g-e"), ge)
stopifnot(identical(ge$celulas$interpolada, c(TRUE, TRUE, FALSE, FALSE, FALSE)),
          all(ge$celulas$bio12_lgm[3:5] < min(ge$celulas$bio12_hoje)),
          identical(which(ge$celulas$bio15_lgm > max(ge$celulas$bio15_hoje)), 4L))
cat("Exemplos de consenso e de espaços G e E conferidos.\n")

# Práticas sem internet dos capítulos 7 e 8.
tri <- new.env()
eval(ler_exemplo_r("capitulos/07-limpeza-registros.qmd", "triagem-ficticia"), tri)
stopifnot(identical(tri$retidos$id, c(1L, 4L, 8L, 9L, 11L, 12L)),
          identical(tri$reg$motivo[c(2, 3, 5, 6, 7, 10)],
                    c("duplicata", "par_zero", "ano", "na_regiao", "incerteza", "centroide")))
rar <- new.env()
eval(ler_exemplo_r("capitulos/08-vies-amostral.qmd", "rarefacao-ficticia"), rar)
stopifnot(identical(unname(rar$retidas), c(8L, 6L, 3L)))
cat("Práticas sem internet dos capítulos 7 e 8 conferidas.\n")
