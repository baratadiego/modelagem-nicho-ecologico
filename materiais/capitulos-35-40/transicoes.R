# Atividade autocontida. Cinco células fictícias de uma ave neotropical.
# Edite o limiar ou os escores. As áreas representam células desiguais.
celulas <- data.frame(
  id = LETTERS[1:5], presente = c(.60, .20, .70, .40, .70),
  futuro = c(.20, .90, .70, .40, NA), km2 = c(120, 140, 100, 80, 50)
)
corte <- .50
comparavel <- with(celulas, is.finite(presente) & is.finite(futuro))
classificar <- function(p, f) {
  ifelse(p & f, "Est\u00e1vel acima", ifelse(p, "Perda", ifelse(f, "Ganho", "Est\u00e1vel abaixo")))
}
celulas$classe <- "NoData"
celulas$classe[comparavel] <- with(celulas[comparavel, ],
  classificar(presente >= corte, futuro >= corte))
classes <- c("Est\u00e1vel abaixo", "Ganho", "Perda", "Est\u00e1vel acima", "NoData")
area <- vapply(classes, function(cl) sum(celulas$km2[celulas$classe == cl]), numeric(1))
liquida <- unname(area["Ganho"] - area["Perda"])
base <- unname(area["Perda"] + area["Est\u00e1vel acima"])
percentual <- if (base > 0) 100 * liquida / base else NA_real_
print(celulas)
print(area)
print(c(liquida_km2 = liquida, base_presente_km2 = base, liquida_pct = percentual))

args <- commandArgs(trailingOnly = TRUE)
png(if (length(args)) args[1] else "transicoes-ficticias.png", width = 960, height = 560, res = 110)
barplot(area, col = c("#ecebe6", "#247c92", "#ac5800", "#24604d", "#ffffff"),
        ylab = "\u00c1rea (km\u00b2)", main = "Transi\u00e7\u00f5es em cinco c\u00e9lulas fict\u00edcias",
        sub = "NoData fica fora da compara\u00e7\u00e3o", cex.names = .78)
invisible(dev.off())
