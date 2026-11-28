linhas <- readLines("capitulos/22-metricas.qmd", encoding = "UTF-8")
inicio <- match("```r", linhas)
fim <- which(linhas == "```" & seq_along(linhas) > inicio)[1]
stopifnot(!anyNA(c(inicio, fim)))
e <- new.env()
eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), e)
stopifnot(e$auc == .625, e$omissao == .5, is.na(e$criterios[["indefinido"]]))
stopifnot(identical(e$auc, auc_v07(e$escores_p, e$escores_b)),
          identical(calcular_limiares(c(.4,.7,.8,.9)), limiares_v07(c(.4,.7,.8,.9))))
