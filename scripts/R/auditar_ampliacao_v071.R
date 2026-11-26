# Inventário exploratório de uma busca paginada. Não modifica o caso regional.
library(terra)
library(sf)
library(jsonlite)
pasta <- ".trabalho-local/caso-v071"
saida <- "resultados/caso-v071"
arquivos <- list.files(file.path(pasta, "gbif"), "^pagina-[0-9]+[.]json$", full.names = TRUE)
offset <- as.integer(sub(".*pagina-([0-9]+)[.]json$", "\\1", arquivos))
arquivos <- arquivos[order(offset)]
respostas <- lapply(arquivos, fromJSON, simplifyVector = FALSE)
stopifnot(length(respostas) > 0, identical(sort(offset), seq(0L, by = 300L, length.out = length(offset))),
          isTRUE(tail(respostas, 1)[[1]]$endOfRecords))
registros <- do.call(c, lapply(respostas, `[[`, "results"))
contagens <- vapply(respostas, function(x) as.numeric(x$count), numeric(1))
stopifnot(length(unique(contagens)) == 1L, length(registros) == contagens[1])
campo <- function(nome, tipo) vapply(registros, function(x) {
  if (is.null(x[[nome]])) tipo else x[[nome]]
}, FUN.VALUE = tipo)
d <- data.frame(chave = campo("key", NA_real_), taxon = campo("taxonKey", NA_real_),
                especie = campo("speciesKey", NA_real_), nome = campo("scientificName", NA_character_),
                aceito = campo("acceptedScientificName", NA_character_),
                categoria = campo("taxonRank", NA_character_), pais = campo("countryCode", NA_character_),
                ano = campo("year", NA_real_), fonte = campo("datasetKey", NA_character_),
                licenca = campo("license", NA_character_), base = campo("basisOfRecord", NA_character_),
                incerteza = campo("coordinateUncertaintyInMeters", NA_real_),
                x = campo("decimalLongitude", NA_real_), y = campo("decimalLatitude", NA_real_))
d$data <- campo("eventDate", NA_character_)
d$evento <- campo("eventID", NA_character_)
d$grau_estabelecimento <- campo("degreeOfEstablishment", NA_character_)
d$ocorrencia <- campo("occurrenceID", NA_character_)
stopifnot(!anyNA(d$chave), !anyDuplicated(d$chave), all(d$ano %in% 2001:2025),
          all(d$incerteza >= 1 & d$incerteza <= 5000))
exportar <- function(x, nome) {
  write.csv(x, file.path(saida, paste0(nome, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
}
exportar(data.frame(arquivo = basename(arquivos), offset = sort(offset), total_indice = contagens,
                    recebidos = lengths(lapply(respostas, `[[`, "results")),
                    sha256 = vapply(arquivos, digest::digest, "", algo = "sha256", file = TRUE)),
         "gbif-paginas")
tab <- function(x, nomes) {
  z <- as.data.frame(table(x[nomes], useNA = "ifany"), responseName = "n")
  z[z$n > 0, , drop = FALSE]
}
exportar(tab(d, c("fonte", "licenca", "base")), "gbif-fontes")
exportar(tab(d, c("taxon", "especie", "nome", "aceito", "categoria")), "gbif-taxonomia")
exportar(tab(d, c("ano", "pais")), "gbif-pais-ano")
exportar(tab(d, c("base", "licenca")), "gbif-licencas")
duplicadas <- function(x) {
  x <- x[!is.na(x) & nzchar(x)]
  sum(duplicated(x))
}
exportar(data.frame(
  indicador = c("data_ausente", "datas_sem_prefixo_ano_mes_dia", "ocorrencia_id_repetido",
                "evento_repetido_no_conjunto", "fora_da_janela_de_auditoria",
                "metadado_estabelecimento_presente"),
  n = c(sum(is.na(d$data)), sum(!is.na(d$data) & !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}", d$data)),
        duplicadas(d$ocorrencia), duplicadas(ifelse(is.na(d$evento) | !nzchar(d$evento), NA,
                                                  paste(d$fonte, d$evento))),
        sum(d$x < -83 | d$x > -40 | d$y < -25 | d$y > 15),
        sum(!is.na(d$grau_estabelecimento)))), "gbif-indicadores")
write.csv(d, file.path(pasta, "gbif-inventario-local.csv"), row.names = FALSE)

# A triagem conservadora permite comparar a coleta ampla com a regra histórica.
# Descendentes e sinônimos continuam no inventário para revisão sob o conceito escolhido.
clima <- rast(sprintf("dados/brutos/wc2.1_10m_bio_%d.tif", c(1, 4, 12, 15)))
names(clima) <- c("bio1", "bio4", "bio12", "bio15")
regional <- readRDS(file.path(pasta, "caso.rds"))
auditar <- function(x, nome) {
  xy <- as.matrix(x[c("x", "y")])
  clim <- extract(clima, xy)
  dentro <- complete.cases(clim)
  cel <- cellFromXY(clima, xy)
  elegiveis <- which(dentro)
  unicas <- elegiveis[!duplicated(cel[elegiveis])]
  dados <- cbind(x[unicas, ], clim[unicas, ])
  list(dados = dados, resumo = data.frame(amostra = nome, registros = nrow(x),
       coordenadas = nrow(unique(xy)), clima_completo = sum(dentro), celulas = length(unicas)))
}
antigo <- read.csv("dados/brutos/cap04-ocorrencias-wallace.csv")
names(antigo)[match(c("longitude", "latitude", "country", "year"), names(antigo))] <- c("x", "y", "pais", "ano")
novo <- d[which(d$taxon == 2478774 & d$base %in% c("HUMAN_OBSERVATION", "PRESERVED_SPECIMEN")), ]
novo <- novo[order(novo$incerteza, novo$chave), ]
a <- auditar(antigo, "regional")
b <- auditar(novo, "busca-ampliada")
exportar(rbind(a$resumo, b$resumo), "gbif-comparacao")
ac <- transform(a$dados[c("pais", "ano")], amostra = "regional")
bc <- transform(b$dados[c("pais", "ano")], amostra = "busca-ampliada")
exportar(tab(rbind(ac, bc), c("amostra", "pais", "ano")), "gbif-celulas-pais-ano")

# Compara uma hipótese florestal independente das coordenadas com o buffer original.
crs_eco <- "+proj=laea +lon_0=-63 +lat_0=-6 +datum=WGS84 +units=m"
eco <- st_make_valid(st_transform(st_read(file.path(pasta, "ecorregioes.geojson"), quiet = TRUE), crs_eco))
classificar <- function(z) {
  pontos <- st_as_sf(z, coords = c("x", "y"), crs = 4326)
  membros <- st_intersects(st_transform(pontos, crs_eco), eco)
  vapply(membros, function(i) {
    if (length(i) == 1L) eco$ECO_NAME[i] else if (!length(i)) "Sem interseção" else "Ambígua na escala"
  }, "")
}
exportar(tab(rbind(data.frame(amostra = "regional", ecorregiao = classificar(a$dados)),
                  data.frame(amostra = "busca-ampliada", ecorregiao = classificar(b$dados))),
            c("amostra", "ecorregiao")), "gbif-ecorregioes")
hipotese <- eco[
  eco$BIOME_NAME == "Tropical & Subtropical Moist Broadleaf Forests" &
    grepl("Amazon|Guianan lowland|Negro|Napo|Caqueta|Juruá|Purus|Madeira|Tapajós|Xingu|Ucayali|Iquitos|Uatumã|Tocantins|Marajó",
          eco$ECO_NAME) & !grepl("campinarana", eco$ECO_NAME), ]
stopifnot(nrow(hipotese) > 10L)
cobertura <- function(z, nome) {
  xy <- st_as_sf(z, coords = c("x", "y"), crs = 4326)
  floresta <- lengths(st_intersects(st_transform(xy, crs_eco), hipotese)) > 0L
  buffer <- lengths(st_intersects(xy, regional$dominio)) > 0L
  data.frame(amostra = nome, n = nrow(z), floresta = sum(floresta), buffer = sum(buffer),
             ambos = sum(floresta & buffer))
}
exportar(rbind(cobertura(a$dados, "regional"), cobertura(b$dados, "busca-ampliada"),
               cobertura(regional$g, "grade-do-buffer")), "dominio-alternativo")
exportar(data.frame(ecorregiao = sort(unique(hipotese$ECO_NAME))), "dominio-ecorregioes")

# Cobertura conjunta no plano climático, limitada ao par de preditores do caso.
envoltoria <- function(x) {
  xy <- as.matrix(x[c("bio12", "bio15")])
  i <- chull(xy)
  xy[c(i, i[1]), , drop = FALSE]
}
fora <- function(referencia, alvo) {
  # CRS indefinido de propósito: eixos são unidades de clima, não coordenadas.
  pol <- st_sfc(st_polygon(list(envoltoria(referencia))))
  pts <- st_as_sf(alvo, coords = c("bio12", "bio15"))
  mean(lengths(st_intersects(pts, pol)) == 0L)
}
exportar(data.frame(amostra = "busca-ampliada", fora_envoltoria_bio12_bio15_historica =
                      fora(a$dados, b$dados)), "gbif-clima-conjunto")
write.csv(b$dados, file.path(pasta, "gbif-triagem-celulas-local.csv"), row.names = FALSE)

# Distância geodésica mínima por presença retida e novidade bivariada em relação ao treino.
p <- regional$p
fundo <- regional$b
distancias <- lapply(1:4, function(i) {
  teste <- p[p$bloco == i, ]; treino <- p[p$bloco != i, ]
  pontos <- function(z) st_as_sf(z, coords = c("x", "y"), crs = 4326)
  km <- apply(st_distance(pontos(teste), pontos(treino)), 1, min) / 1000
  env_treino <- rbind(treino, fundo[fundo$bloco != i, ])
  data.frame(bloco = i, n = nrow(teste), menor_km = min(km), mediana_km = median(km),
             maior_km = max(km), presencas_fora_envoltoria = fora(env_treino, teste),
             celulas_fora_envoltoria = fora(env_treino, regional$g[regional$g$bloco == i, ]))
})
exportar(do.call(rbind, distancias), "diagnostico-espacial")

# Controle da quantidade: mesmo n em cada bloco, uma célula elegível uma vez.
# A ampliação muda apenas o conjunto elegível e, por consequência, o ambiente disponível.
grade <- regional$grade
elegiveis <- grade[!grade$celula %in% p$celula, ]
set.seed(71126L)
fundo_amplo <- do.call(rbind, lapply(split(elegiveis, elegiveis$bloco), function(z) {
  z[sample.int(nrow(z), 1000L), ]
}))
stopifnot(identical(tabulate(fundo_amplo$bloco, 4), tabulate(fundo$bloco, 4)))
source("scripts/R/avaliacao_v07.R")
pred <- regional$pred
param <- regional$met[regional$met$selecionado, ]
y <- rep(c(1L, 0L), c(nrow(p), nrow(fundo_amplo)))
z <- rbind(p[pred], fundo_amplo[pred])
ajuste <- maxnet::maxnet(y, z, maxnet::maxnet.formula(y, z, classes = tolower(param$fc)),
                         regmult = param$rm, addsamplestobackground = FALSE)
mapa <- prever_v07(ajuste, regional$g[pred])
limiar <- limiares_v07(prever_v07(ajuste, p[pred]))[["P10"]]
exportar(data.frame(semente = 71126L, fundo = nrow(fundo_amplo), limiar = limiar,
                    diferenca_mediana = median(abs(mapa - regional$g$adequabilidade)),
                    discordancia = mean(xor(mapa >= limiar,
                                            regional$g$adequabilidade >= regional$lim[["P10"]]))),
         "sensibilidade-fundo-controlado")
