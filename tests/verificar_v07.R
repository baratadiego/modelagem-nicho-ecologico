# Execute somente os blocos novos. V07_SAIDA pode apontar para pasta nova.
if (!nzchar(Sys.getenv("V07_SAIDA"))) Sys.setenv(V07_SAIDA = tempfile("avaliacao-v07-"))
capitulos <- list.files("capitulos", "^2[1-6]-.*[.]qmd$", full.names = TRUE)
stopifnot(length(capitulos) == 5L)  # o antigo cap. 23 foi fundido ao 21
e <- new.env()
for (arq in capitulos) {
  texto <- readLines(arq, encoding = "UTF-8", warn = FALSE)
  blocos <- which(texto == "```r")
  stopifnot(length(blocos) > 0L)
  cat("\n", arq, "\n", sep = "")
  for (i in blocos) {
    fim <- which(seq_along(texto) > i & texto == "```")[1]
    eval(parse(text = texto[seq.int(i + 1, fim - 1)]), e)
  }
}
with(e, {
  stopifnot(auc_v07(c(1, 1), 1) == .5, auc_v07(1, 0) == 1, is.na(auc_v07(numeric(), 1)),
            is.na(aicc_v07(-10, 4, 3)), mean(c(.5, .6) < .5) == 0,
            inherits(try(diagnosticar(rep(1L, nrow(treino_p)), treino_b$bloco), silent = TRUE), "try-error"),
            identical(cenario_v07(sim$semente)$p$celula, sim$p$celula),
            nrow(met) == 4, nrow(por_bloco) == 16,
            inherits(readRDS(file.path(saida, "cap24-modelo.rds")), "maxnet"),
            terra::compareGeom(terra::rast(file.path(saida, "cap25-previsao.tif")), previsao),
            all(!is.finite(terra::values(grade_interna)[teste_p$celula, ])),
            all(!is.finite(terra::values(grade_interna)[teste_b$celula, ])),
            all(resultado$area_km2 >= 0), resultado$area_km2[1] >= resultado$area_km2[2],
            resultado$area_km2[2] == sum(area[which(terra::values(binarios[[2]]) == 1)]),
            identical(limiares, limiares_v07(prever_v07(escolhido, treino_p[colunas]))),
            all(vapply(binarios, function(x) {
              identical(which(is.finite(terra::values(x))), validas)
            }, logical(1))),
            all(terra::values(resumo[["discordancia"]])[validas] %in% c(0, .75, 1)),
            terra::compareGeom(resumo, previsao))
})
cat("Capítulos 21 a 26 verificados.\n")
