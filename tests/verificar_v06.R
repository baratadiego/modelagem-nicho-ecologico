# Rode com insumos já produzidos pelo Capítulo 14; nenhum download ocorre aqui.
capitulos <- list.files("capitulos", "^(1[5-9]|20)-.*[.]qmd$", full.names = TRUE)
stopifnot(length(capitulos) == 5L)  # o antigo cap. 18 foi fundido ao 17
if (!nzchar(Sys.getenv("V06_SAIDA"))) Sys.setenv(V06_SAIDA = tempfile("modelagem-v06-"))
sessao <- new.env(parent = globalenv())
for (arquivo in capitulos) {
  linhas <- readLines(arquivo, encoding = "UTF-8", warn = FALSE)
  inicios <- which(linhas == "```r")
  stopifnot(length(inicios) >= 1L)
  for (inicio in inicios) {
    fim <- which(seq_along(linhas) > inicio & linhas == "```")[1L]
    stopifnot(!is.na(fim))
    cat("\n", arquivo, " (linha ", inicio, ")\n", sep = "")
    eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), envir = sessao)
  }
}
with(sessao, {
  receptor <- terra::rast(file.path(saida_v06, "cap20-adequabilidade.tif"))
  stopifnot(terra::compareGeom(receptor, mapa_v06),
            isTRUE(all.equal(terra::values(receptor), terra::values(mapa_v06))),
            all(is.finite(condicional)), all(is.finite(marginal)),
            identical(novos$detecao_prevista > .5, c(FALSE, TRUE)))
  restaurado <- readRDS(file.path(saida_v06, "maxnet-ajuste.rds"))
  stopifnot(isTRUE(all.equal(prever(restaurado$modelo, tabula, TRUE), v_tab)))
  repeticao <- insumos_v06(pasta_v06, entrada_v06$desenho, entrada_v06$semente)
  stopifnot(identical(entrada_v06$b$celula, repeticao$b$celula),
            all(entrada_v06$b$semente == entrada_v06$semente))
  bloqueado <- tryCatch(insumos_v06(pasta_v06, semente = -1), error = conditionMessage)
  stopifnot(is.character(bloqueado), grepl("único sorteio", bloqueado, fixed = TRUE))

  # Cópia descartável para testar insuficiência e associação errada de célula.
  fixture <- tempfile("v06-insumos-")
  dir.create(fixture)
  nomes <- c("execucao.rds", "cap14-presencas.csv", "cap14-background.csv", "cap14-grade-calibracao.tif")
  stopifnot(all(file.copy(file.path(pasta_v06, nomes), fixture)))
  tabela <- entrada_v06$p[1:3, ]
  write.csv(tabela, file.path(fixture, "cap14-presencas.csv"), row.names = FALSE)
  stopifnot(grepl("oito presenças", tryCatch(insumos_v06(fixture), error = conditionMessage)))
  tabela <- entrada_v06$p
  tabela$celula[1] <- tabela$celula[1] + 1
  write.csv(tabela, file.path(fixture, "cap14-presencas.csv"), row.names = FALSE)
  stopifnot(inherits(try(insumos_v06(fixture), silent = TRUE), "try-error"))
  print(paste("Produtos em", saida_v06))
})
cat("Blocos R e verificações da versão 0.6 executados.\n")
