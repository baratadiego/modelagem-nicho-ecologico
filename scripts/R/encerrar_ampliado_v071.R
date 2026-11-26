library(terra)
library(maxnet)
source("scripts/R/avaliacao_v07.R")

local <- Sys.getenv("V071_AMPLIADO_LOCAL", ".trabalho-local/caso-ampliado-v071")
arquivo <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
saida <- Sys.getenv("V071_AMPLIADO_RESULTADOS", "resultados/caso-ampliado-v071")
produtos <- Sys.getenv("V071_CONTEMPORANEO", file.path(local, "contemporaneo"))
insumos <- Sys.getenv("V071_CLIMA", "dados/brutos")
jar <- Sys.getenv("V071_MAXENT_JAR", ".tools/maxent-amnh-3.4.4/maxent.jar")
dir.create(produtos, recursive = TRUE, showWarnings = FALSE)
hash <- function(p) vapply(p, digest::digest, "", file = TRUE, algo = "sha256", USE.NAMES = FALSE)
exportar <- function(z, nome, pasta = saida) {
  write.csv(z, file.path(pasta, paste0(nome, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
}
ler <- function(nome) read.csv(file.path(saida, paste0(nome, ".csv")), check.names = FALSE)
origem <- file.path(local, "caso.rds")
origem_sha <- hash(origem)
o <- readRDS(origem)
stopifnot(nrow(o$treino) == 283L, all(o$treino$zona == "Treino"),
          nrow(o$teste) == 98L, nrow(o$b) == 4000L)
g <- o$g
pred <- o$pred

# Use a identidade da célula original, sem aproximar coordenadas por texto.
manifesto_clima <- read.table("dados/metadados/caso-v071-entradas.sha256")
manifesto_clima <- manifesto_clima[grepl("[.]tif$", manifesto_clima$V2), ]
rasters <- file.path(insumos, manifesto_clima$V2)
stopifnot(identical(hash(rasters), manifesto_clima$V1))
clima <- rast(file.path(insumos, sprintf("wc2.1_10m_bio_%d.tif", c(1,4,12,15))))
names(clima) <- c("bio1", "bio4", "bio12", "bio15")
cel <- function(z) cellFromXY(clima, as.matrix(z[c("lon", "lat")]))
fila <- read.csv(file.path(local, "fila-verificacao-local.csv"), fileEncoding = "UTF-8")
fila <- fila[fila$motivo == "retido", ]
fila$celula_global <- cel(fila)
stopifnot(!anyDuplicated(fila$celula_global), all(fila$celula_global %in% cel(o$p)))
fronteira <- fila$fora_pais_alem_incerteza
transicao <- !is.na(fila$ecorregiao) & fila$ecorregiao %in%
  c("Llanos", "Eastern Cordillera Real montane forests", "Ambigua", "Sem intersecao")
# A fila histórica não enumerava toda a Cordilheira Oriental; acrescente esse estrato.
retidas <- read.csv(file.path(local, "auditoria-local.csv"), fileEncoding = "UTF-8")
retidas <- retidas[retidas$motivo == "retido", ]
oriental <- retidas[which(retidas$ecorregiao == "Eastern Cordillera Real montane forests"), ]
grupos <- list(fronteira = fila$celula_global[fronteira],
               transicoes = union(fila$celula_global[transicao], cel(oriental)),
               fila_completa = fila$celula_global)

proj <- read.csv(file.path(local, "projecao.csv"))
n_teste <- nrow(o$teste)
i_teste <- seq_len(n_teste)
treino_cel <- cel(o$treino)
teste_cel <- cel(o$teste)
avaliar <- function(modelo, treino, nome, removidas) {
  s <- prever_v07(modelo, proj[pred])
  mapa <- prever_v07(modelo, g[pred])
  p10 <- limiares_v07(prever_v07(modelo, treino[pred]))[["P10"]]
  data.frame(cenario = nome, sinalizadas_retidas = length(removidas),
             removidas_treino = sum(treino_cel %in% removidas),
             sinalizadas_teste_mantidas = sum(teste_cel %in% removidas),
             n_treino = nrow(treino), auc_reservada = auc_v07(s[i_teste], s[-i_teste]),
             omissao_reservada = mean(s[i_teste] < p10), p10 = p10,
             fracao_m_acima = mean(mapa >= p10),
             fracao_reservado_acima = mean(mapa[g$zona == "Reservado"] >= p10),
             mediana_delta_abs = median(abs(mapa - g$cloglog)),
             mudanca_classe_p10 = mean(xor(g$p10, mapa >= p10)))
}
variantes <- lapply(names(grupos), function(nome) {
  removidas <- grupos[[nome]]
  treino <- o$treino[!treino_cel %in% removidas, ]
  x <- rbind(treino[pred], o$b[pred])
  y <- rep(c(1L,0L), c(nrow(treino),nrow(o$b)))
  modelo <- maxnet(y, x, maxnet.formula(y, x, classes = tolower(o$param$fc)),
                   regmult = o$param$rm, addsamplestobackground = FALSE)
  avaliar(modelo, treino, nome, removidas)
})
relatorio <- do.call(rbind, c(list(avaliar(o$modelo, o$treino, "principal", integer())), variantes))
stopifnot(relatorio$mudanca_classe_p10[1] == 0, all(relatorio$n_treino < 390))
exportar(relatorio, "sensibilidade-atipicos")

# Metadados de estabelecimento arquivados: a ausência do termo não confirma vida livre.
info <- read.csv("resultados/caso-v071/gbif-paginas.csv")
paginas <- file.path(arquivo, "gbif", info$arquivo)
stopifnot(identical(hash(paginas), info$sha256))
bruto <- do.call(c, lapply(paginas, function(p) jsonlite::fromJSON(p, simplifyVector = FALSE)$results))
estab <- do.call(rbind, lapply(c("establishmentMeans", "degreeOfEstablishment"), function(campo) {
  valor <- vapply(bruto, function(z) if (is.null(z[[campo]]) || !nzchar(z[[campo]])) "(ausente)" else z[[campo]], "")
  as.data.frame(table(valor, dnn = "valor"), responseName = "n") |>
    transform(campo = campo)
}))
exportar(estab, "flags-estabelecimento")

# Clamping observado no mesmo SWD que fundamentou a comparação Java/maxnet.
clamp_java <- read.csv(file.path(local, "java", "tucanus_projecao_clamping.csv"))
stopifnot(identical(clamp_java$longitude, proj$longitude), identical(clamp_java$latitude, proj$latitude))
clamp_r <- abs(prever_v07(o$modelo, proj[pred]) -
                 predict(o$modelo, proj[pred], type = "cloglog", clamp = FALSE))
jar_sha <- "4c856e55412f70c5597b03cf9aaaf27e0782e0921f937262273b68bdcb8fee5e"
stopifnot(identical(hash(jar), jar_sha))
exportar(data.frame(versao_java_maxent = "3.4.4", sha256_jar = jar_sha,
                    n_swd = nrow(proj), java_celulas_afetadas = sum(abs(clamp_java$Clamping) > 1e-12),
                    maxnet_celulas_afetadas = sum(clamp_r > 1e-12),
                    java_delta_max = max(abs(clamp_java$Clamping)),
                    maxnet_delta_max = max(clamp_r)), "checagem-clamping")

# Exportar apenas o ajuste de treino e grades privadas alinhadas ao WorldClim.
meia <- res(clima) / 2
recorte <- ext(min(g$lon) - meia[1], max(g$lon) + meia[1],
               min(g$lat) - meia[2], max(g$lat) + meia[2])
base <- crop(clima, recorte, snap = "near")
ids <- cellFromXY(base, as.matrix(g[c("lon", "lat")]))
stopifnot(!anyNA(ids), !anyDuplicated(ids))
raster_de <- function(v, nome) {
  r <- setValues(base[[1]], NA_real_)
  r[ids] <- v
  names(r) <- nome
  r
}
amb <- mask(base, raster_de(rep(1, nrow(g)), "M"))
zonas <- match(g$zona, c("Treino","Guarda","Reservado"))
arquivos <- c("modelo-treino-283.rds", "adequabilidade-contemporanea.tif", "clima-em-M.tif",
              "mascara-M.tif", "mascara-zonas.tif", "mascara-treino.tif", "parametros-contemporaneos.csv")
saveRDS(o$modelo, file.path(produtos, arquivos[1]))
gravar <- function(r, i, tipo) writeRaster(r, file.path(produtos, arquivos[i]), overwrite = TRUE,
                                            datatype = tipo, gdal = "COMPRESS=DEFLATE")
gravar(raster_de(g$cloglog, "cloglog"), 2, "FLT8S")
gravar(amb, 3, "FLT8S")
gravar(raster_de(rep(1, nrow(g)), "M"), 4, "INT1U")
gravar(raster_de(zonas, "zona"), 5, "INT1U")
gravar(raster_de(ifelse(zonas == 1L, 1, NA), "treino"), 6, "INT1U")
exportar(data.frame(versao = "0.7.1", ajuste = "somente_treino", fc = o$param$fc, rm = o$param$rm,
                    presencas = nrow(o$treino), background = nrow(o$b), clim_periodo = "1970-2000",
                    clima = "WorldClim 2.1", resolucao_arco_min = 10, epsg = 4326,
                    R = as.character(getRversion()), maxnet = as.character(packageVersion("maxnet")),
                    ENMeval = as.character(packageVersion("ENMeval")), terra = as.character(packageVersion("terra")),
                    preditores = paste(pred, collapse = "+"), saida = "cloglog", clamping = TRUE,
                    p10 = o$lim[["P10"]], minimo = o$lim[["Minimo"]],
                    codigo_zonas = "1=treino;2=guarda;3=reservado", modelo_origem_sha256 = origem_sha),
         "parametros-contemporaneos", produtos)

r <- lapply(file.path(produtos, arquivos[2:6]), rast)
stopifnot(all(vapply(r[-1], function(x) compareGeom(r[[1]], x, stopOnError = FALSE), logical(1))),
          identical(which(!is.na(values(r[[1]])[,1])), sort(as.integer(ids))),
          identical(complete.cases(values(r[[2]])), !is.na(values(r[[3]])[,1])),
          identical(as.integer(values(r[[4]])[ids,1]), zonas),
          identical(which(!is.na(values(r[[5]])[,1])), sort(as.integer(ids[zonas == 1L]))))
recuperado <- readRDS(file.path(produtos, arquivos[1]))
prev <- prever_v07(recuperado, as.data.frame(values(r[[2]])[ids, pred, drop = FALSE]))
erro <- max(abs(prev - values(r[[1]])[ids, 1]))
stopifnot(erro <= 1e-10, identical(hash(origem), origem_sha))
selo <- data.frame(arquivo = arquivos, bytes = file.info(file.path(produtos, arquivos))$size,
                   sha256 = hash(file.path(produtos, arquivos)))
exportar(selo, "manifesto-contemporaneo", produtos)
exportar(selo, "manifesto-contemporaneo")
exportar(data.frame(celulas = length(ids), treino_celulas_mascara = sum(zonas == 1L),
                    max_abs_rds_geotiff = erro, sha256_caso_origem = origem_sha), "teste-contemporaneo")
cat("Sensibilidade focal, clamping e leitura dos produtos contemporaneos conferidos.\n")
