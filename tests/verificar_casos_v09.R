# Validação das saídas e dos exemplos dos capítulos 35 a 39.
ler <- function(n) read.csv(file.path("resultados/casos-v09", paste0(n, ".csv")))
f <- ler("rupicola-filtros")
stopifnot(identical(f$n, c(483L, 483L, 483L, 361L, 361L, 261L, 18L)),
          all(diff(f$n) <= 0), sum(ler("rupicola-fontes")$n) == 18L)
a <- ler("rupicola-avaliacao")
stopifnot(nrow(a) == 8L, all(a$n_treino + a$n_teste == 18L),
          all(a$n_fundo_treino == 417L), all(a$n_fundo_teste == 139L),
          all(a$auc >= 0 & a$auc <= 1), all(a$omissao >= 0 & a$omissao <= 1))
d <- ler("rupicola-sensibilidade")
stopifnot(d$n_celulas_M2 > d$n_celulas_M1, d$discordancia >= 0, d$discordancia <= 1)

t <- ler("tyrannus-meses")
stopifnot(all(table(t$pais) == 12L), all(abs(tapply(t$fracao, t$pais, sum) - 1) < 1e-12),
          sum(t$n[t$pais == "BR"]) == 61938L, sum(t$n[t$pais == "AR"]) == 66567L)
v <- ler("viabilidade")
stopifnot(nrow(v) == 4L, all(v$precisao <= v$indexadas))

# Com o instantâneo disponível, também confira a cadeia de custódia.
local <- Sys.getenv("V09_LOCAL", ".trabalho-local/casos-v09")
if (dir.exists(local)) {
  m <- ler("manifesto-gbif")
  p <- file.path(local, m$arquivo)
  stopifnot(all(file.exists(p)))
  sha <- vapply(p, digest::digest, "", file = TRUE, algo = "sha256", USE.NAMES = FALSE)
  stopifnot(all(m$bytes == file.info(p)$size), identical(sha, m$sha256))
  for (file in p[grepl("-(todos|precisao|AR|BR)\\.json$", p)]) {
    raw <- paste(readLines(file, encoding = "UTF-8", warn = FALSE), collapse = "\n")
    ficha <- jsonlite::fromJSON(sub("^\ufeff", "", raw), simplifyVector = FALSE)
    stopifnot(length(ficha$results) == 0L)
  }
  diag <- readRDS(file.path(local, "rupicola-modelos.rds"))
  for (fundo in diag$fundos) {
    stopifnot(!any(fundo$cell %in% diag$teste_bg$cell),
              length(unique(fundo$cell)) == nrow(fundo))
  }
}

for (file in list.files("capitulos", "^3[5-9]-caso-.*\\.qmd$", full.names = TRUE)) {
  linhas <- readLines(file, encoding = "UTF-8", warn = FALSE)
  ini <- which(linhas == "```r")
  stopifnot(length(ini) > 0L)
  for (i in ini) {
    fim <- min(which(seq_along(linhas) > i & linhas == "```"))
    eval(parse(text = linhas[seq.int(i + 1L, fim - 1L)]), new.env())
  }
}
cat("Testes v0.9 OK\n")
