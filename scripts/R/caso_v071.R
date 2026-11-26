# Caso real. Executar da raiz conforme o protocolo em dados/metadados/caso-v071.md.
library(terra)
library(sf)
source("scripts/R/avaliacao_v07.R")

base <- Sys.getenv("V071_INSUMOS", "dados/brutos")
saida <- Sys.getenv("V071_RESULTADOS", "resultados/caso-v071")
dir.create(saida, recursive = TRUE, showWarnings = FALSE)
local <- Sys.getenv("V071_LOCAL", ".trabalho-local/caso-v071")
dir.create(local, recursive = TRUE, showWarnings = FALSE)
exportar <- function(x, nome) write.csv(x, file.path(saida, nome), row.names = FALSE)

# A auditoria anterior explicita as exclusões e resolve duplicatas por coordenada.
manifesto <- read.table("dados/metadados/caso-v071-entradas.sha256", col.names = c("sha256", "nome"))
hash <- vapply(file.path(base, manifesto$nome), digest::digest, "", algo = "sha256", file = TRUE)
stopifnot(all(hash == manifesto$sha256))
entrada <- file.path(base, "cap04-ocorrencias-wallace.csv")
oc <- read.csv(entrada)
stopifnot(nrow(oc) == 348L, all(oc$taxon_key == 2478774),
          all(oc$uncertainty_m > 0 & oc$uncertainty_m <= 5000))
oc <- oc[order(oc$uncertainty_m, oc$gbif_key), ]
exportar(as.data.frame(table(ano = oc$year, pais = oc$country)), "cobertura.csv")
exportar(as.data.frame(table(licenca = oc$license)), "licencas.csv")
variaveis <- c(1, 4, 12, 15)
clima <- rast(file.path(base, sprintf("wc2.1_10m_bio_%d.tif", variaveis)))
names(clima) <- paste0("bio", variaveis)
xy <- as.matrix(oc[c("longitude", "latitude")])
cel <- cellFromXY(clima, xy)
valores <- extract(clima, xy)
validas <- which(complete.cases(valores))
# O CSV segue a ordenação da auditoria. A ordenação explícita usa incerteza quando disponível.
validas <- validas[!duplicated(cel[validas])]
xy <- xyFromCell(clima, cel[validas])

# M operacional em projeção equidistante, com buffers de sensibilidade em metros.
# A envoltória representa localidades amostradas; autonomia de dispersão é desconhecida.
crs_regional <- "+proj=aeqd +lon_0=-63 +lat_0=-6 +datum=WGS84 +units=m"
pontos <- st_as_sf(as.data.frame(xy), coords = 1:2, crs = 4326)
nucleo <- st_convex_hull(st_union(st_transform(pontos, crs_regional)))
dominio <- function(km) st_transform(st_buffer(nucleo, km * 1000), 4326)
amplo <- dominio(400)
regiao <- mask(crop(clima, vect(amplo)), vect(amplo), touches = FALSE)
grade <- as.data.frame(regiao, xy = TRUE, na.rm = TRUE)
grade$principal <- lengths(st_intersects(st_as_sf(grade, coords = c("x", "y"), crs = 4326),
                                          dominio(200))) > 0
chave <- function(x) cellFromXY(regiao, as.matrix(x[, 1:2]))
grade$celula <- chave(grade)
p <- grade[match(chave(as.data.frame(xy)), grade$celula), ]
stopifnot(all(p$principal), !anyNA(p$celula))

# Quatro faixas contíguas. Células na mesma longitude recebem o mesmo bloco.
cortes <- quantile(p$x, c(.25, .50, .75))
grade$bloco <- findInterval(grade$x, cortes) + 1L
p$bloco <- findInterval(p$x, cortes) + 1L
set.seed(71044L)
disponiveis <- grade[!grade$celula %in% p$celula, ]
amostrar <- function(x) x[sample.int(nrow(x), min(1000L, nrow(x))), ]
b <- do.call(rbind, lapply(split(disponiveis[disponiveis$principal, ], disponiveis$bloco[disponiveis$principal]), amostrar))
b_extra <- do.call(rbind, lapply(split(disponiveis[!disponiveis$principal, ], disponiveis$bloco[!disponiveis$principal]), amostrar))
exportar(as.data.frame(table(bloco = p$bloco)), "presencas-por-bloco.csv")
exportar(data.frame(etapa = c("coordenadas_distintas", "clima_completo", "uma_por_celula"),
                    n = c(nrow(oc), sum(complete.cases(valores)), nrow(p))), "contagens.csv")
exportar(data.frame(bloco = 1:4, presencas = tabulate(p$bloco, 4),
                    fundo_principal = tabulate(b$bloco, 4),
                    fundo_adicional = tabulate(b_extra$bloco, 4)), "desenho.csv")
exportar(data.frame(variavel = names(clima), cor(b[names(clima)], method = "spearman")),
         "correlacoes.csv")

# Hipótese climática simples. BIO12 é o total anual e BIO15 a sazonalidade da chuva.
# O fundo mais distante integra a sensibilidade ao domínio, não é medida de esforço.
pred <- c("bio12", "bio15")
regiao_principal <- regiao[[pred]]
v <- values(regiao_principal)
v[-grade$celula[grade$principal], ] <- NA_real_
values(regiao_principal) <- v
stopifnot(identical(which(complete.cases(values(regiao_principal))), sort(as.integer(grade$celula[grade$principal]))))
ajustes <- function(fundo) {
  ENMeval::ENMevaluate(
    occs = p[c("x", "y")], bg = fundo[c("x", "y")], envs = regiao_principal,
    algorithm = "maxnet", partitions = "user",
    user.grp = list(occs.grp = p$bloco, bg.grp = fundo$bloco),
    tune.args = list(fc = c("L", "LQ"), rm = c(1, 2)),
    other.settings = list(validation.bg = "partition", addsamplestobackground = FALSE,
                          pred.type = "cloglog"),
    doClamp = TRUE, parallel = FALSE, quiet = TRUE
  )
}
ajuste <- ajustes(b)
met <- ENMeval::eval.results(ajuste)
blocos <- ENMeval::eval.results.partitions(ajuste)
auditoria <- conferir_blocos_v07(met, blocos, list(occs.grp = p$bloco, bg.grp = b$bloco))
exportar(auditoria, "auditoria-configuracoes.csv")
aptos <- which(auditoria$apta[match(met$tune.args, auditoria$tune.args)])
stopifnot(length(aptos) > 0L)
omissao_max <- tapply(blocos$or.10p, blocos$tune.args, max)
met$omissao_max <- unname(omissao_max[met$tune.args])
# Priorize omissão no bloco mais difícil; em empate, favoreça parcimônia.
criterios <- with(met[aptos, ], order(omissao_max, or.10p.avg, ncoef, -rm, tune.args))
escolhido <- aptos[criterios[1]]
met$selecionado <- seq_len(nrow(met)) == escolhido
exportar(met, "calibracao.csv")
exportar(blocos, "avaliacao-por-bloco.csv")

# Compare o mesmo candidato nos dois domínios e sobre as mesmas células.
param <- met[escolhido, ]
ajustar <- function(fundo) {
  z <- rbind(p[pred], fundo[pred])
  y <- rep(c(1L, 0L), c(nrow(p), nrow(fundo)))
  maxnet::maxnet(y, z, maxnet::maxnet.formula(y, z, classes = tolower(param$fc)),
                 regmult = param$rm, addsamplestobackground = FALSE)
}
modelo <- ajustar(b)
modelo_amplo <- ajustar(rbind(b, b_extra))
modelo_enmeval <- ENMeval::eval.models(ajuste)[[as.character(param$tune.args)]]
comuns <- grade[grade$principal, pred]
dif <- abs(prever_v07(modelo, comuns) - prever_v07(modelo_enmeval, comuns))
exportar(data.frame(celulas_comuns = nrow(comuns), mediana_abs = median(dif),
                    max_abs = max(dif), equiv_1e_6 = all(dif <= 1e-6)), "auditoria-refit.csv")
grade$adequabilidade <- prever_v07(modelo, grade[pred])
grade$ampliado <- prever_v07(modelo_amplo, grade[pred])
lim <- limiares_v07(prever_v07(modelo, p[pred]))
lim_amplo <- limiares_v07(prever_v07(modelo_amplo, p[pred]))
g <- grade[grade$principal, ]
g$diferenca <- abs(g$adequabilidade - g$ampliado)
g$discorda <- xor(g$adequabilidade >= lim["P10"], g$ampliado >= lim_amplo["P10"])
exportar(data.frame(configuracao = param$tune.args, minimo = lim[["Minimo"]],
                    p10 = lim[["P10"]], p10_ampliado = lim_amplo[["P10"]],
                    fracao_minimo = mean(g$adequabilidade >= lim["Minimo"]),
                    fracao_p10 = mean(g$adequabilidade >= lim["P10"]),
                    diferenca_mediana = median(g$diferenca),
                    diferenca_p90 = unname(quantile(g$diferenca, .9)),
                    discordancia = mean(g$discorda)), "sensibilidade.csv")
novidade <- function(grupo) {
  treino <- rbind(p[p$bloco != grupo, pred], b[b$bloco != grupo, pred])
  novo <- function(x) {
    fora <- lapply(pred, function(v) x[[v]] < min(treino[[v]]) | x[[v]] > max(treino[[v]]))
    mean(Reduce(`|`, fora))
  }
  data.frame(bloco = grupo, presencas_fora = novo(p[p$bloco == grupo, ]),
             celulas_fora = novo(g[g$bloco == grupo, ]))
}
exportar(do.call(rbind, lapply(1:4, novidade)), "novidade.csv")
saveRDS(list(g = g, grade = grade, p = p, b = b, met = met, blocos = blocos,
             modelo = modelo, modelo_amplo = modelo_amplo, pred = pred,
             lim = lim, xy = xy, dominio = dominio(200)), file.path(local, "caso.rds"))
writeLines(trimws(capture.output(sessionInfo()), which = "right"), file.path(saida, "sessao-r.txt"))

# SWD fornece ao MaxEnt Java os mesmos valores e o mesmo fundo do ajuste final.
# Entradas com coordenadas e saídas brutas ficam na pasta local ignorada.
swd <- function(z, rotulo) data.frame(species = rotulo, longitude = z$x,
                                    latitude = z$y, z[pred])
write.csv(swd(p, "Ramphastos_tucanus"), file.path(local, "presencas.csv"), row.names = FALSE)
write.csv(swd(b, "background"), file.path(local, "fundo.csv"), row.names = FALSE)
