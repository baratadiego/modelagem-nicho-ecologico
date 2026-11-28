# Perfis fictícios de chuva em dois ambientes de uma ave neotropical.
# BIO15 segue a convenção do caso do livro: DP amostral / (média + 1 mm).
regular <- rep(100, 12)
sazonal <- rep(c(50, 150), each = 6)
bio15 <- function(mm) 100 * sd(mm) / (mean(mm) + 1)
stopifnot(sum(regular) == 1200, sum(sazonal) == 1200,
          bio15(regular) == 0, round(bio15(sazonal), 2) == 51.71)
print(data.frame(regime = c("regular", "sazonal"),
                 BIO12 = c(sum(regular), sum(sazonal)),
                 BIO15 = c(bio15(regular), bio15(sazonal))))

args <- commandArgs(trailingOnly = TRUE)
destino <- if (length(args)) args[1] else "perfis-precipitacao.svg"
svg(destino, width = 7, height = 3.3, bg = "white", family = "sans")
par(mar = c(4.1, 4.2, .5, .6))
plot(1:12, regular, type = "o", pch = 16, lwd = 2, col = "#22577a",
     xlab = "M\u00eas", ylab = "Precipita\u00e7\u00e3o (mm/m\u00eas)", ylim = c(0, 180),
     xaxt = "n", las = 1)
axis(1, at = 1:12)
lines(1:12, sazonal, type = "o", pch = 15, lty = 2, lwd = 2, col = "#a54b00")
legend("bottomright", c("Regular", "Sazonal"), col = c("#22577a", "#a54b00"),
       lty = c(1, 2), pch = c(16, 15), bty = "n")
invisible(dev.off())
