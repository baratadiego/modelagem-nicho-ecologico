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
    trecho <- linhas[seq.int(i + 1L, fim - 1L)]
    codigo <- parse(text = trecho)
    # Em CI, os insumos locais de ajuste não são baixados.
    local_rds <- grepl("readRDS", trecho, fixed = TRUE)
    if (any(local_rds) && !dir.exists(".trabalho-local/casos-v09-revisao")) next
    eval(codigo, new.env())
  }
}
for (caso in c("rupicola-ampliada", "rupicola-declarada", "hoazin-declarada")) {
  prefixo <- file.path("resultados/revisao-v09", caso)
  m <- read.csv(paste0(prefixo,"-avaliacao.csv"))
  b <- read.csv(paste0(prefixo,"-blocos.csv"))
  stopifnot(nrow(m)==80L, length(unique(m$semente))==10L,
            all(m$n_teste==b$celulas[match(m$bloco,b$bloco)]),
            all(m$auc>=0 & m$auc<=1), all(m$omissao>=0 & m$omissao<=1),
            all(m$p10>=0 & m$p10<=1), all(m$amplitude>=0),
            all(m$amplitude[m$ativos==0]<1e-12))
}
cat("Testes v0.9 OK\n")
