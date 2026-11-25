# Executa os blocos publicados, sem rede e sem reexecutar modelagens.
# Defina V05_RETIDOS e V05_CLIMA para repetir com insumos reais já disponíveis.
capitulos <- list.files("capitulos", "^(09|1[0-4])-.*[.]qmd$", full.names = TRUE)
stopifnot(length(capitulos) == 6L)
if (!nzchar(Sys.getenv("V05_SAIDA"))) Sys.setenv(V05_SAIDA = tempfile("ambiente-v05-"))
sessao <- new.env(parent = globalenv())
for (arquivo in capitulos) {
  linhas <- readLines(arquivo, encoding = "UTF-8", warn = FALSE)
  inicios <- which(linhas == "```r")
  stopifnot(length(inicios) >= 1L)
  for (inicio in inicios) {
    fim <- which(seq_along(linhas) > inicio & linhas == "```")[1]
    stopifnot(!is.na(fim))
    cat("\n", arquivo, " (linha ", inicio, ")\n", sep = "")
    eval(parse(text = linhas[seq.int(inicio + 1L, fim - 1L)]), envir = sessao)
  }
}
with(sessao, {
  stopifnot(all(names(clima) == c("BIO1", "BIO4", "BIO12", "BIO15")),
            nrow(por_local) == nrow(pontos), terra::compareGeom(original, alinhado),
            all(diff(cobertura$area_km2) > 0), all(diff(cobertura$celulas) > 0),
            all(diag(pearson[[1]]) == 1), all(diag(spearman[[1]]) == 1),
            nrow(background) == 4 * n, all(background$celula %in% universo),
            terra::compareGeom(m, terra::rast(file.path(saida, "cap14-grade-calibracao.tif"))),
            all(file.exists(file.path(saida, c("cap11-grade.png", "cap12-m.png",
                                             "cap13-correlacao.png", "cap14-background.png")))))
  primeiro <- subset(background, desenho == "Uniforme" & semente == 531)
  stopifnot(identical(primeiro$celula, sortear("Uniforme", 531)$celula))
  print(paste("Produtos em", saida))
})
cat("Blocos R dos capítulos 9 a 14 verificados.\n")
