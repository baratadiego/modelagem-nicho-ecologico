# Validação focal com execução arquivada. Nenhum modelo é ajustado.
e <- new.env()
arquivo <- Sys.getenv("V07_ARQUIVO", "dados/processados/cap-v07-entrega")
Sys.setenv(V07_SAIDA = tempfile("revisao-v07-"))
bloco <- function(arq, n) {
  texto <- readLines(file.path("capitulos", arq), encoding = "UTF-8", warn = FALSE)
  a <- which(texto == "```r")[n]
  b <- which(seq_along(texto) > a & texto == "```")[1]
  eval(parse(text = texto[seq.int(a + 1L, b - 1L)]), e)
}
bloco("21-avaliacao.qmd", 1)
e$met <- read.csv(file.path(arquivo, "cap24-configuracoes.csv"))
e$por_bloco <- read.csv(file.path(arquivo, "cap24-blocos.csv"))
e$grupos <- list(occs.grp = e$treino_p$bloco, bg.grp = e$treino_b$bloco)
id <- read.csv(file.path(arquivo, "cap24-selecao.csv"))$tune.args
invisible(loadNamespace("maxnet"))
e$modelos <- setNames(list(readRDS(file.path(arquivo, "cap24-modelo.rds"))), id)
e$colunas <- names(e$sim$grade)
bloco("24-enmeval.qmd", 2)
stopifnot(all(e$auditoria$apta), as.character(e$escolha$tune.args) == id)
alvo <- which(e$por_bloco$tune.args == id)[1L]
apto <- function(x) subset(conferir_blocos_v07(e$met, x, e$grupos), tune.args == id)$apta
ausente <- e$por_bloco[-alvo, ]
com_na <- e$por_bloco
com_na$or.10p[alvo] <- NA
errado <- e$por_bloco
errado$fold[alvo] <- 9L
stopifnot(!apto(ausente), !apto(com_na), !apto(errado),
          !apto(rbind(e$por_bloco, e$por_bloco[alvo, ])))
errado$tune.args[alvo] <- "desconhecido"
stopifnot(inherits(try(apto(errado), silent = TRUE), "try-error"))

bloco("25-limiares.qmd", 1)
e$resumo <- terra::rast(file.path(arquivo, "cap26-sensibilidade.tif"))
bloco("26-incerteza.qmd", 2)
with(e, {
  stopifnot(terra::compareGeom(resumo, previsao),
            abs(auc_v07(p_reservado, b_reservado) - .3741667) < 1e-7,
            all(subset(resultado, regiao == "Reservado")$omissao == 0),
            all(is.na(subset(resultado, regiao != "Reservado")$omissao)),
            isTRUE(all.equal(resultado$area_km2[1:2],
                             resultado$area_km2[3:4] + resultado$area_km2[5:6])),
            isTRUE(all.equal(por_regiao$area_projetada_km2[1],
                             sum(por_regiao$area_projetada_km2[-1]))))
})
produto <- Sys.getenv("V07_FIGURAS")
if (nzchar(produto)) {
  dir.create(produto, recursive = TRUE, showWarnings = FALSE)
  figuras <- c("cap25-limiares.png", "cap26-incerteza.png")
  stopifnot(all(file.copy(file.path(e$saida, figuras), produto, overwrite = TRUE)))
}
cat("Revisão v0.7 verificada sem novo ajuste.\n")
