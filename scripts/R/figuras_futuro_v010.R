figuras_futuras <- function(privado = ".trabalho-local/futuro-v010/produtos",
                            publico = "resultados/futuro-v010",
                            figuras = "figuras") {
  dir.create(publico, recursive = TRUE, showWarnings = FALSE)
  for (nome in c("fontes", "areas", "diagnosticos", "acordo", "reproducao")) {
    stopifnot(file.copy(file.path(privado, paste0(nome, ".csv")), publico, overwrite = TRUE))
  }
  a <- read.csv(file.path(publico, "areas.csv"))
  f <- read.csv(file.path(publico, "fontes.csv"))
  i <- which(f$gcm == "MIROC6" & f$ssp == "ssp245" & f$periodo == "2081-2100")
  stopifnot(length(i) == 1)
  arquivos <- c("presente", paste0(c("score-", "transicao-", "novidade-"), i),
                "acordo-ssp245-2081-2100")
  r <- lapply(arquivos, function(nome) terra::rast(file.path(privado, paste0(nome, ".tif"))))
  paises <- maps::map("world", plot = FALSE, fill = FALSE)
  contorno <- function() {
    graphics::lines(paises$x, paises$y, col = "#555b60", lwd = .5)

  }
  png(file.path(figuras, "mapas/futuro-tucano.png"), width = 2700, height = 2100,
      res = 300, type = "cairo", bg = "white")
  par(mfrow = c(3, 2), mar = c(2.5, 2.5, 2.2, 2.0), oma = c(0, 0, 0, 0))
  z <- hcl.colors(40, "viridis")
  for (j in 1:2) {
    terra::plot(r[[j]], col = z, range = c(0, 1), axes = TRUE,
                main = c("A   Presente", "B   MIROC6 · 2081–2100")[j])
    contorno()
  }
  trans <- c("#e9e0c9", "#247c92", "#ac5800", "#24604d")
  nov <- c("#d9e8de", "#326b9c", "#b45813")
  votos <- c("#dedede", "#bbc9e0", "#6c8dab", "#233f63")
  categ <- function(r, col, titulo) {
    terra::plot(r, col = col, breaks = seq(-.5, length(col) - .5), legend = FALSE,
                axes = TRUE, main = titulo)
    contorno()
  }
  categ(r[[3]], trans, "C   Transição pelo P10")
  categ(r[[4]], nov, "D   Novidade ambiental")
  categ(r[[5]], votos, "E   Concordância no SSP2-4.5")
  plot.new()
  text(.02, .97, "Cloglog · 10′ · WGS 84", adj = 0, cex = .88)
  text(.02, .88, "B–E: SSP2-4.5 · 2081–2100", adj = 0, cex = .88)
  legend(.02, .81, c("Estável abaixo", "Ganho", "Perda", "Estável acima"), fill = trans,
         title = "C  Transição", xjust = 0, cex = .86, bty = "n")
  legend(.49, .81, c("Dentro da envoltória", "Combinação nova", "Fora da faixa"), fill = nov,
         title = "D  Novidade", xjust = 0, cex = .86, bty = "n")
  legend(.02, .32, paste(0:3), fill = votos, horiz = TRUE,
         title = "E  GCMs no P10 ou acima", xjust = 0, cex = .86, bty = "n")
  text(.02, .05, "Branco: sem previsão", adj = 0, cex = .88)
  invisible(dev.off())

  t <- subset(a, dominio == "M" & regra == "P10" & modo == "clamp")
  periodos <- sort(unique(t$periodo))
  gcms <- sort(unique(t$gcm))
  cores <- c("#235f88", "#a45011", "#21684e")
  png(file.path(figuras, "graficos/futuro-areas.png"), width = 2550, height = 1140,
      res = 300, type = "cairo", bg = "white")
  par(mfrow = c(1, 3), mar = c(4, 3.0, 2.0, .4), oma = c(0, 2.4, .5, 0))
  for (ssp in sort(unique(t$ssp))) {
    plot(NA, xlim = c(.88, 3.12), ylim = range(c(0, t$liquida / 1000)), xaxt = "n",
         xlab = "", ylab = "", main = setNames(c("SSP1-2.6", "SSP2-4.5", "SSP5-8.5"), c("ssp126", "ssp245", "ssp585"))[[ssp]])
    axis(1, at = seq_along(periodos), labels = gsub("-", "–", periodos), cex.axis = .69)
    abline(h = 0, col = "#888888", lty = 3)
    for (j in seq_along(gcms)) {
      z <- t[t$ssp == ssp & t$gcm == gcms[j], ]
      lines(match(z$periodo, periodos), z$liquida / 1000, col = cores[j],
            type = "o", pch = c(15, 16, 17)[j], lty = j, lwd = 1.7)
    }
    if (ssp == "ssp126") legend("topright", gcms, col = cores, lty = 1:3, pch = 15:17,
                                cex = .58, bty = "n")
  }
  mtext("Mudança líquida em M (mil km²)", side = 2, outer = TRUE, line = .8)
  invisible(dev.off())
}
