# Execute na raiz. A figura de saída contém apenas contagens agregadas.
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% 1:2) stop("Uso: Rscript scripts/R/praticar_cap08.R RETIDOS.csv [BIO1.tif]")
entrada <- args[1]
produtos <- file.path(dirname(entrada), "cap08")
if (file.exists(produtos)) stop("Já existe uma prática do Capítulo 8 para esta entrada.")
pontos <- read.csv(entrada, colClasses = c(id = "character"))
if (!nrow(pontos)) stop("Não há posições retidas. Revise o diagnóstico do Capítulo 7.")
stopifnot(all(c("lon", "lat") %in% names(pontos)), all(is.finite(pontos$lon)),
          all(is.finite(pontos$lat)))
xy <- as.matrix(pontos[c("lon", "lat")])
grade <- function(tamanho) {
  terra::rast(xmin = -180, xmax = 180, ymin = -90, ymax = 90,
              resolution = tamanho, crs = "EPSG:4326")
}
resolucoes <- c(1, 2)
referencia <- terra::cellFromXY(grade(1), xy)
series <- c(list(seq_len(nrow(pontos))), lapply(resolucoes, function(tamanho) {
  celulas <- terra::cellFromXY(grade(tamanho), xy)
  which(!duplicated(celulas))
}))
tabela <- data.frame(regra = c("Entrada", "Uma por célula de 1°", "Uma por célula de 2°"),
                     posicoes = lengths(series),
                     celulas_1_grau = vapply(series, function(i) length(unique(referencia[i])), integer(1)))
if (length(args) == 2L) {
  clima <- terra::rast(args[2])
  stopifnot(terra::nlyr(clima) == 1L, terra::same.crs(clima, "EPSG:4326"))
  bio1 <- terra::extract(clima, xy)[[1]]
  tabela$posicoes_com_BIO1 <- vapply(series, function(i) sum(is.finite(bio1[i])), integer(1))
  tabela$amplitude_BIO1 <- vapply(series, function(i) {
    valores <- bio1[i][is.finite(bio1[i])]
    if (length(valores)) diff(range(valores)) else NA_real_
  }, numeric(1))
} else {
  message("Sem BIO1: somente a cobertura espacial foi calculada.")
}

# Exemplo fictício: índice ambiental de uma ave florestal em grade 3 × 3.
# A vizinhança usa apenas os lados em comum; pesos binários e simétricos.
grade_ficticia <- expand.grid(x = 1:3, y = 1:3)
indice <- c(1, 2, 3)[grade_ficticia$x]
pesos <- 1L * (as.matrix(dist(grade_ficticia, method = "manhattan")) == 1)
z <- indice - mean(indice)
moran <- (length(z) / sum(pesos)) * sum(pesos * outer(z, z)) / sum(z^2)
stopifnot(isTRUE(all.equal(moran, 0.5)))

stopifnot(dir.create(produtos))
write.csv(tabela, file.path(produtos, "comparacao.csv"), row.names = FALSE)
png(file.path(produtos, "comparacao.png"), width = 1240, height = 590, res = 145)
par(mfrow = c(1, 2), mar = c(4, 4, 2.5, 1))
rotulos <- c("Entrada", "Grade 1°", "Grade 2°")
for (coluna in c("posicoes", "celulas_1_grau")) {
  valores <- tabela[[coluna]]
  barras <- barplot(valores, names.arg = rotulos, ylim = c(0, max(valores) * 1.2),
                   col = c("#315a50", "#438071", "#6a7b48"),
                   main = if (coluna == "posicoes") "Posições retidas" else "Cobertura na grade de 1°",
                   ylab = if (coluna == "posicoes") "Posições" else "Células ocupadas")
  text(barras, valores, labels = valores, pos = 3)
}
invisible(dev.off())
print(tabela, row.names = FALSE)
cat("I de Moran (índice fictício, vizinhança por lados):", moran, "\n")
