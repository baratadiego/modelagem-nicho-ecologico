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

source("tests/ler_exemplo_r.R")
exemplo <- new.env()
eval(ler_exemplo_r("capitulos/futuro-insumos.qmd", "futuro-bioclim"), exemplo)
eval(ler_exemplo_r("capitulos/futuro-mudancas.qmd", "futuro-transicoes"), exemplo)
stopifnot(identical(exemplo$classificar_transicoes(atual, futuro, .5),
                    transicao_futura(atual, futuro, .5)),
          identical(exemplo$a, areas_futuras(atual, futuro, .5, c(120, 140, 100, 80, 50))),
          identical(exemplo$resumir_areas_transicao(atual, futuro, .5, rep(1,5),
                     c(TRUE, FALSE, TRUE, TRUE, FALSE)), d))

# O roteiro de obtenção autorizada é conferido sem disparar a projeção real.
guia <- ler_exemplo_r("capitulos/futuro-transferencia.qmd", "futuro-execucao")
stopifnot(identical(guia[[1]], quote(source("scripts/R/futuro_v010.R"))),
          identical(guia[[2]], quote(executar_futuro())), length(guia) == 2L)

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

validar_matriz_futura(f)
invalido <- f
invalido$gcm[invalido$gcm == "MIROC6"] <- "outro"
stopifnot(inherits(try(validar_matriz_futura(invalido), silent = TRUE), "try-error"))
cob <- ler("auditoria-cobertura")
pct <- ler("mudanca-percentual")
m <- subset(cob, dominio == "M")
j <- subset(cob, dominio == "janela_geometrica")
stopifnot(nrow(cob) == 54, nrow(pct) == 54, all(m$celulas == 16401),
          all(m$mes_ausente_n == 22), all(m$todos_meses_ausentes_n == 22),
          all(j$sem_presente_n == 11004), all(j$celulas == 33152),
          all(j$mes_ausente_n == 771), all(j$chuva_anual_zero_n == 1),
          all(abs(pct$presente_p10_km2 - pct$perda - pct$estavel_acima) < 1e-6),
          all(abs(pct$liquida_pct - 100 * pct$liquida / pct$presente_p10_km2) < 1e-10))
ult <- subset(pct, dominio == "M" & periodo == "2081-2100")
ord <- expand.grid(gcm = c("MIROC6", "MRI-ESM2-0", "IPSL-CM6A-LR"), ssp = c("ssp126","ssp245","ssp585"))
k <- match(paste(ord$gcm, ord$ssp), paste(ult$gcm, ult$ssp))
stopifnot(identical(round(ult$liquida_pct[k], 2),
                    c(-3.39, .60, -2.76, -5.57, 2.16, -9.46, -11.73, -3.66, -16.00)))
