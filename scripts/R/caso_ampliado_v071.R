library(terra)
library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")

entrada <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
clima_dir <- Sys.getenv("V071_CLIMA", "dados/brutos")
local <- Sys.getenv("V071_AMPLIADO_LOCAL", ".trabalho-local/caso-ampliado-v071")
saida <- Sys.getenv("V071_AMPLIADO_RESULTADOS", "resultados/caso-ampliado-v071")
dir.create(local, recursive = TRUE, showWarnings = FALSE)
dir.create(saida, recursive = TRUE, showWarnings = FALSE)
exportar <- function(z, nome) write.csv(z, file.path(saida, paste0(nome, ".csv")), row.names = FALSE,
                                       fileEncoding = "UTF-8")
validar <- function(caminhos, hashes) {
  stopifnot(all(file.exists(caminhos)),
            all(vapply(caminhos, digest::digest, "", file = TRUE, algo = "sha256") == hashes))
}
info <- read.csv("resultados/caso-v071/gbif-paginas.csv")
paginas <- file.path(entrada, "gbif", info$arquivo)
validar(paginas, info$sha256)
manifesto <- read.table("dados/metadados/caso-v071-entradas.sha256", stringsAsFactors = FALSE)
validar(file.path(clima_dir, manifesto$V2), manifesto$V1)
carto <- read.table("dados/metadados/caso-v071-cartografia.sha256", stringsAsFactors = FALSE)
validar(file.path(entrada, carto$V2), carto$V1)
resp <- lapply(paginas, jsonlite::fromJSON, simplifyVector = FALSE)
reg <- do.call(c, lapply(resp, `[[`, "results"))
extrair <- function(campo, padrao = "") vapply(reg, function(x) {
  if (is.null(x[[campo]])) padrao else x[[campo]]
}, FUN.VALUE = padrao)
oc <- data.frame(id = extrair("key", NA_real_), taxon = extrair("taxonKey", NA_real_),
                 especie = extrair("speciesKey", NA_real_), nome = extrair("scientificName"),
                 aceito = extrair("acceptedScientificName"), original = extrair("verbatimScientificName"),
                 provedor = extrair("datasetKey"), licenca = extrair("license"), pais = extrair("countryCode"),
                 tipo = extrair("basisOfRecord"), lon = extrair("decimalLongitude", NA_real_),
                 lat = extrair("decimalLatitude", NA_real_), erro = extrair("coordinateUncertaintyInMeters", NA_real_),
                 ano = extrair("year", NA_real_), ocorrencia = extrair("occurrenceID"),
                 evento = extrair("eventID"), data = extrair("eventDate"))
stopifnot(nrow(oc) == 5244L, !anyDuplicated(oc$id))
texto <- tolower(paste(extrair("occurrenceRemarks"), extrair("establishmentMeans"),
                       extrair("degreeOfEstablishment"), extrair("locality")))
alertas <- c("ZERO_COORDINATE", "COORDINATE_INVALID", "COORDINATE_OUT_OF_RANGE",
             "COUNTRY_COORDINATE_MISMATCH", "PRESUMED_SWAPPED_COORDINATE", "PRESUMED_NEGATED_LATITUDE",
             "PRESUMED_NEGATED_LONGITUDE")
oc$alerta <- vapply(reg, function(x) any(unlist(x$issues) %in% alertas), logical(1))
oc$atipico_texto <- grepl("\\b(captive|cativeiro|captivity|aviary|domesticated|cautiverio|introduced|vagrant)\\b", texto)
compativel <- grepl("^Ramphastos tucanus( (cuvieri|tucanus|inca))? [A-Z]", oc$aceito)
exclusoes <- data.frame(taxonomia = is.na(oc$especie) | oc$especie != 2478774 | !compativel,
                        tipo = !oc$tipo %in% c("HUMAN_OBSERVATION", "PRESERVED_SPECIMEN"),
                        estabelecimento = oc$atipico_texto,
                        coordenada = oc$alerta | !is.finite(oc$lon) | !is.finite(oc$lat) |
                           !is.finite(oc$erro) | oc$erro < 1 | oc$erro > 5000,
                        ano = !oc$ano %in% 2001:2025)
exportar(data.frame(motivo = names(exclusoes), n = colSums(exclusoes)), "alertas-sobrepostos")
oc$motivo <- apply(exclusoes, 1, function(z) {
  ativos <- names(z)[z]
  if (length(ativos)) ativos[1] else "elegivel"
})
oc <- oc[order(oc$erro, oc$id), ]
deduplicar <- function(z) {
  evento <- ifelse(nzchar(z$evento), paste(z$provedor, z$evento, z$lon, z$lat), "")
  motivos <- rep("retido", nrow(z))
  repetido <- nzchar(z$ocorrencia) & duplicated(z$ocorrencia)
  motivos[repetido] <- "occurrenceID"
  ativos <- which(motivos == "retido")
  repetido <- nzchar(evento[ativos]) & duplicated(evento[ativos])
  motivos[ativos[repetido]] <- "mesmo_evento_posicao"
  ativos <- which(motivos == "retido")
  motivos[ativos[duplicated(z[ativos, c("lon", "lat")])]] <- "posicao"
  motivos
}
ativos <- which(oc$motivo == "elegivel")
oc$motivo[ativos] <- deduplicar(oc[ativos, ])
z <- oc[oc$motivo == "retido", ]

# Classes geográficas definidas independentemente das ocorrências.
crs_m <- "+proj=laea +lon_0=-63 +lat_0=-6 +datum=WGS84 +units=m"
eco <- st_make_valid(st_transform(st_read(file.path(entrada, "ecorregioes.geojson"), quiet = TRUE), crs_m))
nomes <- read.csv("resultados/caso-v071/dominio-ecorregioes.csv", fileEncoding = "UTF-8")$ecorregiao
escolher_eco <- c(nomes, "Llanos", "Eastern Cordillera Real montane forests")
stopifnot(all(escolher_eco %in% eco$ECO_NAME))
m_plano <- st_union(eco[eco$ECO_NAME %in% escolher_eco, ])
m <- st_transform(m_plano, 4326)
m_alt <- st_transform(st_buffer(m_plano, 100000), 4326)
em <- function(x, geom) {
  pts <- st_as_sf(x, coords = c("lon", "lat"), crs = 4326)
  lengths(st_intersects(st_transform(pts, st_crs(geom)), geom)) > 0L
}
pts <- st_as_sf(z, coords = c("lon", "lat"), crs = 4326)
z$ecorregiao <- vapply(st_intersects(st_transform(pts, crs_m), eco), function(i) {
  if (length(i) == 1L) eco$ECO_NAME[i] else if (length(i)) "Ambigua" else "Sem intersecao"
}, "")
clima <- rast(file.path(clima_dir, sprintf("wc2.1_10m_bio_%d.tif", c(1,4,12,15))))
names(clima) <- c("bio1","bio4","bio12","bio15")
pred <- c("bio12","bio15")
regiao <- crop(clima, vect(m_alt))
grade <- as.data.frame(regiao, xy = TRUE, cells = TRUE, na.rm = TRUE)
names(grade)[match(c("cell", "x", "y"), names(grade))] <- c("celula", "lon", "lat")
grade <- grade[em(grade, st_transform(m_alt, crs_m)), ]
grade$principal <- em(grade, m_plano)
zona <- function(x) ifelse(x$lon >= -55.5 & x$lat >= 0, "Reservado",
                       ifelse(x$lon >= -56.5 & x$lat >= -1, "Guarda", "Treino"))
grade$zona <- zona(grade)

classificar <- function(x) {
  x$celula <- cellFromXY(regiao, as.matrix(x[c("lon", "lat")]))
  x$linha_grade <- match(x$celula, grade$celula)
  x$clima_completo <- complete.cases(extract(clima, as.matrix(x[c("lon","lat")])))
  x$em_M <- !is.na(x$linha_grade) & grade$principal[x$linha_grade]
  x$zona <- grade$zona[x$linha_grade]
  x
}
z <- classificar(z)
z$motivo <- ifelse(!z$clima_completo, "sem_clima_completo", ifelse(!z$em_M, "fora_de_M", "retido"))
ativos <- which(z$motivo == "retido")
z$motivo[ativos[duplicated(z$celula[ativos])]] <- "mesma_celula"
oc$motivo[match(z$id, oc$id)] <- z$motivo
oc$ecorregiao <- z$ecorregiao[match(oc$id, z$id)]
oc$zona <- z$zona[match(oc$id, z$id)]
write.csv(oc, file.path(local, "auditoria-local.csv"), row.names = FALSE, fileEncoding = "UTF-8")
exportar(as.data.frame(table(oc$motivo, dnn = "motivo"), responseName = "n"), "auditoria-fluxo")
tab <- function(x, campos) {
  y <- as.data.frame(table(x[campos], useNA = "ifany"), responseName = "n")
  y[y$n > 0, , drop = FALSE]
}
exportar(tab(oc, c("taxon", "nome", "aceito", "motivo")), "auditoria-taxonomia")
exportar(tab(z, c("ecorregiao", "motivo")), "auditoria-ecorregioes")
exportar(tab(z[z$motivo == "retido", ], c("pais", "ano", "zona")), "cobertura")
exportar(tab(oc[oc$motivo == "retido", ], c("provedor", "licenca")), "fontes-retidas")
selecionadas <- z[z$motivo == "retido", ]
p <- grade[selecionadas$linha_grade, ]
stopifnot(!anyDuplicated(p$celula), all(p$principal))
antiga <- read.csv(file.path(clima_dir, "cap04-ocorrencias-wallace.csv"))
antiga <- transform(antiga, lon = longitude, lat = latitude)
antiga <- classificar(antiga)
antiga_cl <- extract(clima, as.matrix(antiga[c("lon","lat")]))
antiga_cl <- antiga_cl[!duplicated(cellFromXY(clima, as.matrix(antiga[c("lon","lat")]))), ]
antiga_p <- unique(antiga$celula[which(antiga$em_M)])
exportar(data.frame(amostra = c("historica", "ampliada"),
                    linhas_origem = c(nrow(antiga), nrow(oc)),
                    celulas_M = c(length(antiga_p), nrow(p)),
                    intersecao_M = length(intersect(antiga_p, p$celula))), "comparacao")

treino <- p[p$zona == "Treino", ]
teste <- p[p$zona == "Reservado", ]
grades_treino <- grade[grade$zona == "Treino", ]
grupos <- function(x, cortes) findInterval(x, cortes) + 1L
cortes <- quantile(treino$lon, c(.25,.5,.75))
treino$bloco <- grupos(treino$lon, cortes)
grades_treino$bloco <- grupos(grades_treino$lon, cortes)
stopifnot(all(tabulate(treino$bloco, 4) > 0), nrow(teste) > 0)
celulas_conhecidas <- unique(z$celula[z$clima_completo & !is.na(z$linha_grade)])
amostrar <- function(x, semente, estrato = FALSE) {
  x <- x[!x$celula %in% celulas_conhecidas, ]
  set.seed(semente)
  do.call(rbind, lapply(split(x, x$bloco), function(z) {
    quad <- paste(floor(z$lon / 2), floor(z$lat / 2))
    pesos <- if (estrato) 1 / as.numeric(table(quad)[quad]) else NULL
    z[sample.int(nrow(z), min(1000L, nrow(z)), prob = pesos), ]
  }))
}
principal <- grades_treino[grades_treino$principal, ]
b <- amostrar(principal, 75201L)
b_amplo <- amostrar(grades_treino, 75201L)
b_estrato <- amostrar(principal, 75201L, estrato = TRUE)
b_teste <- amostrar(transform(grade[grade$principal & grade$zona == "Reservado", ], bloco = 1), 75202L)
stopifnot(all(tabulate(b$bloco, 4) == 1000),
          all(tabulate(b_amplo$bloco, 4) == 1000),
          all(tabulate(b_estrato$bloco, 4) == 1000))
exportar(data.frame(bloco = 1:4, treino_presenca = tabulate(treino$bloco, 4),
                    treino_fundo = tabulate(b$bloco, 4)), "particoes")
exportar(data.frame(zona = c("Treino","Guarda","Reservado"), presencas = as.integer(
  table(factor(p$zona, levels = c("Treino","Guarda","Reservado"))))), "zonas")
exportar(data.frame(spearman = cor(b$bio12, b$bio15, method = "spearman")), "colinearidade")

amb <- regiao[[pred]]
mat <- values(amb)
mat[-principal$celula, ] <- NA_real_
values(amb) <- mat
stopifnot(identical(which(complete.cases(values(amb))), sort(as.integer(principal$celula))))
ajuste <- ENMeval::ENMevaluate(
  occs = treino[c("lon","lat")], bg = b[c("lon","lat")], envs = amb,
  algorithm = "maxnet", partitions = "user", user.grp = list(occs.grp = treino$bloco, bg.grp = b$bloco),
  tune.args = list(fc = c("L","LQ"), rm = c(1,2)), doClamp = TRUE, quiet = TRUE,
  other.settings = list(validation.bg = "partition", addsamplestobackground = FALSE, pred.type = "cloglog")
)
met <- ENMeval::eval.results(ajuste)
blocos <- ENMeval::eval.results.partitions(ajuste)
auditoria <- conferir_blocos_v07(met, blocos, list(occs.grp = treino$bloco, bg.grp = b$bloco))
stopifnot(all(auditoria$apta))
met$pior_omissao <- unname(tapply(blocos$or.10p, blocos$tune.args, max)[met$tune.args])
ordem <- with(met, order(pior_omissao, or.10p.avg, ncoef, -rm, tune.args))
param <- met[ordem[1], ]
met$selecionado <- met$tune.args == param$tune.args
exportar(met, "calibracao")
exportar(blocos, "metricas-blocos")
exportar(auditoria, "integridade-blocos")

ajustar <- function(a, fundo) {
  x <- rbind(a[pred], fundo[pred])
  y <- rep(c(1L,0L), c(nrow(a), nrow(fundo)))
  maxnet::maxnet(y, x, maxnet::maxnet.formula(y, x, classes = tolower(param$fc)),
                 regmult = param$rm, addsamplestobackground = FALSE)
}
avaliar <- function(modelo, a, t, fundo) {
  escores <- prever_v07(modelo, t[pred])
  l <- limiares_v07(prever_v07(modelo, a[pred]))
  data.frame(n = nrow(t), n_fundo = nrow(fundo), auc = auc_v07(escores, prever_v07(modelo, fundo[pred])),
             omissao_p10 = mean(escores < l[["P10"]]), p10 = l[["P10"]])
}
modelo <- ENMeval::eval.models(ajuste)[[as.character(param$tune.args)]]
refit <- ajustar(treino, b)
g <- grade[grade$principal, ]
g$cloglog <- prever_v07(modelo, g[pred])
g$bloco <- ifelse(g$zona == "Treino", grupos(g$lon, cortes), NA_integer_)
lim <- limiares_v07(prever_v07(modelo, treino[pred]))
g$p10 <- g$cloglog >= lim[["P10"]]
g$minimo <- g$cloglog >= lim[["Minimo"]]
exportar(data.frame(max_dif_refit = max(abs(prever_v07(refit, g[pred]) - g$cloglog)),
                    celulas_treino = nrow(principal), celulas_mapa = nrow(g)), "mascara-refit")
exportar(data.frame(cenario = "setor_reservado", avaliar(modelo, treino, teste, b_teste)),
         "reservado")
exportar(data.frame(limiar = names(lim), valor = unname(lim),
                    fracao_celulas = c(mean(g$minimo), mean(g$p10))), "limiares")

novo_clima <- function(a, t) {
  xy <- as.matrix(a[pred])
  ids <- chull(xy)
  pol <- st_sfc(st_polygon(list(xy[c(ids, ids[1]), , drop = FALSE])))
  pts <- st_as_sf(t[pred], coords = pred)
  lengths(st_intersects(pts, pol)) == 0L
}
g$novidade <- novo_clima(rbind(treino, b), g)
exportar(data.frame(reservado_presencas_fora = mean(novo_clima(rbind(treino,b), teste)),
                    reservado_celulas_fora = mean(g$novidade[g$zona == "Reservado"]),
                    ampliada_fora_do_clima_regional = mean(novo_clima(antiga_cl, p))), "novidade")

ajustes_alt <- list(M_100km = ajustar(treino, b_amplo), Fundo_2graus = ajustar(treino, b_estrato))
relatorio <- lapply(names(ajustes_alt), function(cen) {
  m_alt <- ajustes_alt[[cen]]
  alt <- prever_v07(m_alt, g[pred])
  l <- limiares_v07(prever_v07(m_alt, treino[pred]))[["P10"]]
  data.frame(cenario = cen, mediana_abs = median(abs(alt - g$cloglog)),
             discordancia = mean(xor(g$p10, alt >= l)))
})
exportar(do.call(rbind, relatorio), "sensibilidade")
alt <- prever_v07(ajustes_alt$M_100km, g[pred])
l_alt <- limiares_v07(prever_v07(ajustes_alt$M_100km, treino[pred]))
g$discorda <- xor(g$p10, alt >= l_alt[["P10"]])
replicas <- sapply(75211:75215, function(semente) prever_v07(
  ajustar(treino, amostrar(principal, semente)), g[pred]))
g$amplitude <- apply(replicas, 1, function(x) diff(range(x)))
exportar(data.frame(sementes = "75211-75215", mediana = median(g$amplitude),
                    p90 = unname(quantile(g$amplitude,.9))), "variacao-fundo")

lat_cortes <- quantile(treino$lat, c(.25,.5,.75))
a_lat <- transform(treino, bloco = grupos(lat, lat_cortes))
b_lat <- amostrar(transform(principal, bloco = grupos(lat, lat_cortes)), 75201L)
lat_cv <- lapply(1:4, function(i) {
  a <- a_lat[a_lat$bloco != i, ]; fundo <- b_lat[b_lat$bloco != i, ]
  data.frame(bloco = i, avaliar(ajustar(a, fundo), a, a_lat[a_lat$bloco == i, ], b_lat[b_lat$bloco == i, ]))
})
exportar(do.call(rbind, lat_cv), "sensibilidade-blocos-latitude")

swd <- function(x, rotulo) data.frame(species = rotulo, longitude = x$lon, latitude = x$lat, x[pred])
write.csv(swd(treino, "tucanus"), file.path(local, "presencas.csv"), row.names = FALSE)
write.csv(swd(b, "background"), file.path(local, "fundo.csv"), row.names = FALSE)
write.csv(swd(rbind(teste[c("lon","lat",pred)], b_teste[c("lon","lat",pred)]), "reservado"),
          file.path(local, "projecao.csv"), row.names = FALSE)
exportar(data.frame(fc = param$fc, rm = param$rm, n_treino = nrow(treino), n_fundo = nrow(b)), "parametros")
antiga_pontos <- grade[match(antiga_p, grade$celula), ]
saveRDS(list(g = g, p = p, b = b, b_amplo = b_amplo, celulas_conhecidas = celulas_conhecidas,
             treino = treino, teste = teste, antiga = antiga_pontos,
             antiga_cl = antiga_cl, met = met, blocos = blocos, modelo = modelo, M = m,
             pred = pred, param = param, lim = lim), file.path(local, "caso.rds"))
writeLines(trimws(capture.output(sessionInfo()), which = "right"), file.path(saida, "sessao-r.txt"))
