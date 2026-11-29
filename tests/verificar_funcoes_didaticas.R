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
