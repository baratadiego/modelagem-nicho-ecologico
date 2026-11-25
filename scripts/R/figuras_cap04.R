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
par(mar = c(6.4, 4.9, 3.6, 5.4), las = 1)
plot.new()
plot.window(xlim = c(terra::xmin(mapa), terra::xmax(mapa)),
            ylim = c(terra::ymin(mapa), terra::ymax(mapa)), asp = 1)
area <- par("usr")
rect(area[1], area[3], area[2], area[4], col = "#e4e4e4", border = NA)
terra::plot(mapa, col = hcl.colors(100, "Viridis"), range = c(0, 1),
            add = TRUE)
maps::map("world", add = TRUE, col = "#574E42", lwd = .75)
axis(1)
axis(2)
box()
title(main = expression(paste("Adequabilidade climática de ", italic("Ramphastos tucanus"))),
      xlab = "Longitude (graus, WGS 84)", ylab = "Latitude (graus, WGS 84)")
x0 <- terra::xmin(mapa) + 1
y0 <- terra::ymin(mapa) + 1
distancia <- function(x) terra::distance(matrix(c(x0, y0), ncol = 2),
                                         matrix(c(x, y0), ncol = 2), lonlat = TRUE)
x1 <- uniroot(function(x) distancia(x) - 500000, c(x0, x0 + 10))$root
segments(x0, y0, x1, y0, lwd = 3)
segments(c(x0, x1), y0 - .2, c(x0, x1), y0 + .2, lwd = 2)
text(mean(c(x0, x1)), y0 + .45, "500 km", cex = .85)
mtext("Cloglog (0–1) · Cinza: sem previsão · Escala geodésica na latitude da barra",
      side = 1, line = 4.1, cex = .77)
mtext("Fonte: Wallace 2.2.1 / maxnet · WorldClim 2.1 (1970–2000), 10 minutos de arco",
      side = 1, line = 5.25, cex = .77)
invisible(dev.off())
cat("Mapa em WGS 84, células válidas:", sum(is.finite(valores)), "\n")
