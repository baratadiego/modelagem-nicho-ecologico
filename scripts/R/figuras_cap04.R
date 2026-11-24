# Execute na raiz com o ambiente renv restaurado.
dir.create("figuras/graficos", recursive = TRUE, showWarnings = FALSE)
dir.create("figuras/mapas", recursive = TRUE, showWarnings = FALSE)
modelos <- read.csv("resultados/cap04-avaliacao.csv")
blocos <- read.csv("resultados/cap04-avaliacao-por-bloco.csv")
stopifnot(nrow(modelos) == 4L, nrow(blocos) == 16L)
rotulos <- paste(modelos$fc, modelos$rm, sep = " / ")
paleta <- c("#153D32", "#527966", "#765127", "#9C4F44")

png("figuras/graficos/cap04-modelos.png", width = 1500, height = 1060, res = 155)
par(mfrow = c(2, 2), mar = c(4, 4.5, 2.3, 1), las = 1)
painel <- function(y, limites, unidade, titulo) {
  plot(1:4, y, ylim = limites, xaxt = "n", pch = 19, col = paleta,
       xlab = "Classe / regularização", ylab = unidade, main = titulo)
  axis(1, at = 1:4, labels = rotulos)
}
painel(modelos$auc.val.avg, c(0.5, 0.8), "AUC média", "Discriminação em validação")
painel(modelos$or.10p.avg * 100, c(0, 20), "Omissão média (%)", "Omissão no limiar P10")
painel(modelos$delta.AICc, c(0, 20), "Diferença para o menor AICc", "Comparação por AICc")
plot(1:4, rep(NA_real_, 4), ylim = c(0.4, 0.95), xlab = "Bloco", ylab = "AUC",
     xaxt = "n", main = "Variação entre blocos")
axis(1, at = 1:4)
for (i in seq_len(nrow(modelos))) {
  b <- blocos[blocos$tune.args == modelos$tune.args[i], ]
  lines(b$fold, b$auc.val, type = "b", pch = 14 + i, col = paleta[i])
}
legend("bottomright", rotulos, col = paleta, pch = 15:18, cex = .72, bty = "n")
invisible(dev.off())

arquivo <- "resultados/cap04-local/verificacao-final/adequabilidade.tif"
mapa <- terra::rast(arquivo)
valores <- terra::values(mapa)
stopifnot(terra::same.crs(mapa, "EPSG:4326"), terra::is.lonlat(mapa),
          sum(is.finite(valores)) == 21875L,
          all(valores[is.finite(valores)] >= 0 & valores[is.finite(valores)] <= 1))
png("figuras/mapas/cap04-adequabilidade.png", width = 1510, height = 1120, res = 155)
par(mar = c(4.5, 4.9, 2.8, 5.4), las = 1)
terra::plot(mapa, col = hcl.colors(100, "Viridis"), range = c(0, 1),
            xlab = "Longitude (graus)", ylab = "Latitude (graus)",
            main = "Adequabilidade climática exploratória")
maps::map("world", add = TRUE, col = "#574E42", lwd = .75)
box()
invisible(dev.off())
cat("Mapa em WGS 84, células válidas:", sum(is.finite(valores)), "\n")
