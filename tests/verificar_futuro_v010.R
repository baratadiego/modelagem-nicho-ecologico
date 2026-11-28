# Checagens focais, sem rede e sem reajuste.
source("scripts/R/futuro_v010.R")
atual <- c(.6, .2, .7, .4, .7)
futuro <- c(.2, .9, .7, .4, NA)
stopifnot(identical(transicao_futura(atual, futuro, .5), c(2L, 1L, 3L, 0L, NA_integer_)),
          transicao_futura(.5, .5, .5) == 3L,
          is.na(transicao_futura(NA, .5, .5)))
a <- areas_futuras(atual, futuro, .5, c(120, 140, 100, 80, 50))
stopifnot(a$liquida == 20, a$comum == 440, a$excluida == 50)
d <- areas_futuras(atual, futuro, .5, rep(1, 5), c(TRUE, FALSE, TRUE, TRUE, FALSE))
stopifnot(d$comum == 3, d$ganho == 0, d$perda == 1)

for (nome in c("insumos", "mudancas")) {
  arq <- paste0("capitulos/futuro-", nome, ".qmd")
  linhas <- readLines(arq, encoding = "UTF-8")
  inicio <- which(linhas == "```r")[1]
  fim <- which(linhas == "```" & seq_along(linhas) > inicio)[1]
  stopifnot(!anyNA(c(inicio, fim)))
  eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]))
}

raiz <- "resultados/futuro-v010"
ler <- function(n) read.csv(file.path(raiz, paste0(n, ".csv")))
f <- ler("fontes")
a <- ler("areas")
d <- ler("diagnosticos")
g <- ler("acordo")
r <- ler("reproducao")
stopifnot(nrow(f) == 27, all(table(f$gcm, f$ssp, f$periodo) == 1),
          all(grepl("^[a-f0-9]{64}$", f$sha256)), all(f$bytes > 0),
          r$celulas == 16423, r$erro_maximo < 1e-10, abs(r$p10 - .412061132050961) < 1e-12,
          nrow(a) == 324, nrow(d) == 54, nrow(g) == 72, all(g$gcm == 3),
          all(abs(a$comum - rowSums(a[c("estavel_abaixo", "ganho", "perda", "estavel_acima")])) < 1e-6),
          all(abs(a$liquida - a$ganho + a$perda) < 1e-6),
          all(d$novidade_marginal >= 0 & d$novidade_conjunta >= 0),
          all(d$delta_clamp_max >= 0 & d$delta_clamp_max <= 1))
referencia <- subset(a, regra == "P10" & modo == "clamp")
for (chave in unique(g$chave)) {
  for (dominio in c("M", "janela")) {
    gt <- g[g$chave == chave & g$dominio == dominio, ]
    ids <- paste(referencia$ssp, referencia$periodo, sep = "-") == chave & referencia$dominio == dominio
    stopifnot(sum(ids) == 3L, setequal(gt$votos, 0:3),
              sum(gt$km2) <= min(referencia$comum[ids]) + 1e-6,
              all(abs(sum(gt$km2) + gt$excluida - (referencia$comum[ids] + referencia$excluida[ids])) < 1e-6))
  }
}
cat("Contas, manifesto, paridade arquivada, áreas e concordância conferidos.\n")
