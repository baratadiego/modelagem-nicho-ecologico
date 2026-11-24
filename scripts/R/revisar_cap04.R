# Audita as entradas arquivadas e coteja a saída preservada do Wallace.
source("scripts/R/dados_cap04.R")

d <- ler_gbif_cap04()
pasta <- "dados/metadados"
chave <- 2478774L
flags_geo <- c("COUNTRY_MISMATCH", "COORDINATE_INVALID", "COORDINATE_OUT_OF_RANGE",
               "ZERO_COORDINATE", "PRESUMED_SWAPPED_COORDINATE",
               "PRESUMED_NEGATED_LATITUDE", "PRESUMED_NEGATED_LONGITUDE")
filtros <- list(
  "Chave do táxon igual a 2478774" = d$taxon == chave,
  "Anos consultados" = d$ano %in% c(2001, 2007, 2013, 2019, 2025),
  "Incerteza informada de 1 a 5.000 m" = d$incerteza_m >= 1 & d$incerteza_m <= 5000,
  "Observação humana ou espécime preservado" = d$tipo %in% c("HUMAN_OBSERVATION", "PRESERVED_SPECIMEN"),
  "Sem alertas geográficos selecionados" = !vapply(d$alertas, function(x) any(x %in% flags_geo), logical(1)),
  "País ou território no recorte" = d$pais %in% c("BO", "BR", "CO", "EC", "GF", "GY", "PE", "SR", "VE"),
  "Coordenadas na janela didática" = with(d, lon >= -81 & lon <= -42 & lat >= -22 & lat <= 13)
)
manter <- rep(TRUE, nrow(d))
contagens <- do.call(rbind, lapply(names(filtros), function(etapa) {
  antes <- sum(manter)
  manter <<- manter & filtros[[etapa]] %in% TRUE
  data.frame(etapa, antes, depois = sum(manter))
}))

candidatos <- d[manter, ]
candidatos <- candidatos[order(candidatos$incerteza_m, candidatos$chave), ]
unicos <- candidatos[!duplicated(candidatos[c("lon", "lat")]), ]
csv <- utils::read.csv("dados/brutos/cap04-ocorrencias-wallace.csv")
stopifnot(identical(unicos$chave, csv$gbif_key * 1),
          all(unicos$nome_aceito == "Ramphastos tucanus Linnaeus, 1758"),
          all(unicos$taxon_aceito == chave), all(unicos$especie == chave))

clima <- raster::stack(file.path("dados/brutos", paste0("wc2.1_10m_bio_", c(1, 4, 12, 15), ".tif")))
xy <- as.matrix(unicos[c("lon", "lat")])
valores <- raster::extract(clima, xy, cellnumbers = TRUE)
celulas <- valores[, 1]
com_clima <- stats::complete.cases(valores)
final <- ler_presencas_wallace()
retidos <- unicos[final$occID, ]
mensagens <- readLines("resultados/cap04-local/verificacao-final/wallace-log.txt", warn = FALSE,
                      encoding = "UTF-8")
linha_celula <- grep("shared the same grid cell", mensagens, value = TRUE)
stopifnot(length(linha_celula) == 1L)
excluidos <- as.integer(strsplit(sub("\\.$", "", sub(".*occIDs: ", "", linha_celula)), ", ")[[1]])
com_celula <- !seq_len(nrow(unicos)) %in% excluidos
stopifnot(!anyNA(excluidos), all(com_clima), !anyDuplicated(excluidos),
          !anyDuplicated(final$occID), all(com_celula[final$occID]),
          all(abs(retidos$lon - final$longitude) <= 0.00000501),
          all(abs(retidos$lat - final$latitude) <= 0.00000501))
contagens <- rbind(contagens, data.frame(
  etapa = c("Remoção de coordenadas idênticas", "Valores disponíveis nos quatro rasters",
            "Uma localidade por célula WorldClim", "Filtragem espacial Wallace de 20 km"),
  antes = c(nrow(candidatos), nrow(unicos), sum(com_clima), sum(com_celula)),
  depois = c(nrow(unicos), sum(com_clima), sum(com_celula), nrow(final))
))
contagens$removidos <- contagens$antes - contagens$depois
stopifnot(nrow(d) == 472L, nrow(candidatos) == 427L, nrow(unicos) == 348L,
          sum(com_celula) == 152L, nrow(final) == 119L)

taxonomia <- stats::aggregate(chave ~ nome + nome_aceito + taxon + taxon_aceito + status_taxon,
                             d, length)
names(taxonomia)[ncol(taxonomia)] <- "registros"
fontes <- stats::aggregate(chave ~ conjunto + licenca, d, length)
names(fontes)[ncol(fontes)] <- "registros"
for (nome in c("contagens", "taxonomia", "fontes")) {
  utils::write.csv(get(nome), file.path(pasta, paste0("cap04-revisao-", nome, ".csv")),
                   row.names = FALSE, fileEncoding = "UTF-8")
}
print(contagens, row.names = FALSE)
print(taxonomia, row.names = FALSE)
print(table(d$licenca))
cat("Registros retidos de 2019 ou 2025:", sum(unicos$ano %in% c(2019, 2025)), "\n")
cat("Pontos da modelagem de 2019 ou 2025:", sum(retidos$ano %in% c(2019, 2025)), "\n")
