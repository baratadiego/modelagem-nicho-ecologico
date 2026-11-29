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
