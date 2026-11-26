library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")
arquivo <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
local <- Sys.getenv("V071_AMPLIADO_LOCAL", ".trabalho-local/caso-ampliado-v071")
saida <- Sys.getenv("V071_AMPLIADO_RESULTADOS", "resultados/caso-ampliado-v071")
ler <- function(nome) read.csv(file.path(saida, paste0(nome, ".csv")), check.names = FALSE)
exportar <- function(z, nome) write.csv(z, file.path(saida, paste0(nome,".csv")),
                                       row.names = FALSE, fileEncoding = "UTF-8")
o <- readRDS(file.path(local, "caso.rds"))
orientacao <- read.csv(file.path(local, "projecao.csv"))
java <- read.csv(file.path(local, "java", "tucanus_projecao.csv"), check.names = FALSE)
pos <- function(x) paste(sprintf("%.9f", x$longitude), sprintf("%.9f", x$latitude))
stopifnot(!anyDuplicated(pos(java)), setequal(pos(java), pos(orientacao)))
j <- java[[3]][match(pos(orientacao), pos(java))]
r <- prever_v07(o$modelo, orientacao[o$pred])
n <- nrow(o$teste)
lim <- ler("maxent-java")[["10 percentile training presence Cloglog threshold"]]
exportar(data.frame(n = n, fundo = length(j)-n, auc_java = auc_v07(j[1:n], j[-(1:n)]),
                    omissao_java = mean(j[1:n] < lim), auc_maxnet = auc_v07(r[1:n],r[-(1:n)]),
                    omissao_maxnet = mean(r[1:n] < o$lim[["P10"]]),
                    mediana_abs = median(abs(j-r)), max_abs = max(abs(j-r))),
         "comparacao-reservada-java")

# Triagem cartográfica dos registros atípicos, preservando a incerteza declarada.
a <- read.csv(file.path(local, "auditoria-local.csv"), fileEncoding = "UTF-8")
crs <- "+proj=laea +lon_0=-63 +lat_0=-6 +datum=WGS84 +units=m"
paises <- st_read(file.path(arquivo,"ne_50m_admin_0_countries"), quiet = TRUE)
paises <- st_make_valid(st_transform(paises[paises$CONTINENT == "South America" |
                                             paises$ADMIN == "France",], crs))
pts <- st_transform(st_as_sf(a, coords = c("lon","lat"), crs = 4326), crs)
dist <- rep(NA_real_, nrow(a))
for (codigo in unique(a$pais)) {
  linhas <- which(a$pais == codigo)
  alvo <- if (codigo == "GF") paises$ADMIN == "France" else paises$ISO_A2 == codigo | paises$WB_A2 == codigo
  if (any(alvo, na.rm = TRUE)) dist[linhas] <- as.numeric(st_distance(pts[linhas, ], st_union(paises[which(alvo), ])))
}
a$dist_pais_m <- dist
a$fora_pais_alem_incerteza <- !is.na(dist) & dist > a$erro
a$prioridade <- a$fora_pais_alem_incerteza | a$motivo == "fora_de_M" |
  (!is.na(a$ecorregiao) & a$ecorregiao %in% c("Llanos","Ambigua","Sem intersecao")) |
  a$taxon != 2478774 | a$atipico_texto | a$alerta
write.csv(a[a$prioridade, ], file.path(local, "fila-verificacao-local.csv"), row.names = FALSE,
          fileEncoding = "UTF-8")
exportar(data.frame(indicador = c("fora_pais_alem_incerteza", "sem_poligono_pais", "fora_M",
                                  "Llanos_posicoes_distintas", "Llanos_celulas_retidas",
                                  "outras_chaves", "fila_individual"),
                    n = c(sum(a$fora_pais_alem_incerteza), sum(is.na(dist)), sum(a$motivo == "fora_de_M"),
                          sum(a$ecorregiao == "Llanos", na.rm = TRUE),
                          sum(a$ecorregiao == "Llanos" & a$motivo == "retido", na.rm = TRUE),
                          sum(a$taxon != 2478774), sum(a$prioridade))), "checagem-atipicos")

met <- ler("calibracao")
res <- ler("reservado")
stopifnot(sum(ler("auditoria-fluxo")$n) == 5244, !anyDuplicated(o$p$celula),
          sum(ler("zonas")$presencas) == nrow(o$p), sum(met$selecionado) == 1,
          met$tune.args[met$selecionado] ==
            with(met, tune.args[order(pior_omissao, or.10p.avg, ncoef, -rm, tune.args)[1]]),
          setequal(o$treino$zona, "Treino"), setequal(o$teste$zona, "Reservado"),
          !any(o$treino$celula %in% o$teste$celula),
          !any(o$p$celula %in% o$b$celula), all(o$b$zona == "Treino"),
          !any(o$b_amplo$celula %in% o$celulas_conhecidas),
          all(ler("integridade-blocos")$apta), ler("mascara-refit")$max_dif_refit < 1e-8,
          isTRUE(all.equal(auc_v07(r[1:n],r[-(1:n)]), res$auc)),
          all(is.finite(j)), all(o$g$amplitude >= 0))
cat("Caso ampliado: auditoria, partições, máscara, seleção e projeção Java conferidas.\n")
