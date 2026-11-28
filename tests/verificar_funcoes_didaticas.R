linhas <- readLines("capitulos/22-metricas.qmd", encoding = "UTF-8")
inicio <- match("```r", linhas)
fim <- which(linhas == "```" & seq_along(linhas) > inicio)[1]
stopifnot(!anyNA(c(inicio, fim)))
e <- new.env()
eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), e)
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

linhas <- readLines("capitulos/30-transferencia-temporal.qmd", encoding = "UTF-8")
inicio <- match("```r", linhas)
fim <- which(linhas == "```" & seq_along(linhas) > inicio)[1]
stopifnot(!anyNA(c(inicio, fim)))
paleo <- new.env()
eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), paleo)
stopifnot(identical(unname(paleo$escore >= paleo$p10), c(FALSE, TRUE)),
          identical(round(paleo$janela$discordancia_pct, 1), c(10.7, 22.9)))

# Execute o exemplo publicado de MaxEnt, incluindo a normalização do peso.
linhas <- readLines("capitulos/16-entendendo-maxent.qmd", encoding = "UTF-8")
inicio <- match("```r", linhas)
fim <- which(linhas == "```" & seq_along(linhas) > inicio)[1]
stopifnot(!anyNA(c(inicio, fim)))
maxent <- new.env()
eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), maxent)
stopifnot(isTRUE(all.equal(unname(maxent$beta_calor), log(6))),
          isTRUE(all.equal(sum(maxent$pesos), 2)),
          isTRUE(all.equal(unname(maxent$massa / maxent$referencia), c(.5, 3))))
