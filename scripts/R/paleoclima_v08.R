library(terra)
library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")

hash_v08 <- function(arq) vapply(arq, digest::digest, "", file = TRUE, algo = "sha256", USE.NAMES = FALSE)
bio_v08 <- function(p, divisor = 11, acrescimo = 0) {
  stopifnot(ncol(p) == 12)
  media <- rowMeans(p)
  desvio <- sqrt(rowSums((p - media)^2) / divisor)
  data.frame(bio12 = 12 * media, bio15 = ifelse(media > 0, 100 * desvio / (media + acrescimo), NA_real_))
}
novidade_v08 <- function(treino, novo) {
  a <- as.matrix(treino)
  b <- as.matrix(novo)
  lo <- apply(a, 2, min); hi <- apply(a, 2, max)
  fora <- b < rep(lo, each = nrow(b)) | b > rep(hi, each = nrow(b))
  ids <- chull(a)
  hull <- st_sfc(st_polygon(list(a[c(ids, ids[1]), , drop = FALSE])))
  conjunto <- lengths(st_intersects(st_as_sf(novo, coords = names(novo)), hull)) == 0L
  data.frame(fora_bio12 = fora[,1], fora_bio15 = fora[,2],
             novidade = ifelse(rowSums(fora) > 0, 2L, ifelse(conjunto, 1L, 0L)))
}
mudanca_v08 <- function(atual, passado, limiar) {
  # 0 não adequado em ambos, 1 estável, 2 ganho rumo ao presente, 3 perda rumo ao presente.
  a <- atual >= limiar
  p <- passado >= limiar
  ifelse(a & p, 1L, ifelse(a, 2L, ifelse(p, 3L, 0L)))
}
delta_v08 <- function(passado, legado, moderno) {
  stopifnot(identical(dim(passado), dim(legado)), identical(dim(legado), dim(moderno)))
  ok <- complete.cases(passado, legado, moderno) & apply(legado, 1, min) > 0
  x <- passado * NA_real_
  x[ok, ] <- moderno[ok, ] * passado[ok, ] / legado[ok, ]
  x
}

ler_meses_v08 <- function(nome, cache, alvo, extrair = FALSE) {
  caixa <- file.path(cache, nome)
  if (extrair) unzip(file.path(cache, paste0(nome, ".zip")), exdir = caixa, overwrite = TRUE)
  arq <- list.files(caixa, "\\.(tif|bil)$", full.names = TRUE, recursive = TRUE, ignore.case = TRUE)
  mes <- as.integer(sub(".*?([0-9]{1,2})\\.[^.]+$", "\\1", basename(arq), perl = TRUE))
  stopifnot(length(arq) == 12, setequal(mes, 1:12))
  r <- rast(arq[order(mes)])
  stopifnot(same.crs(r, alvo), max(abs(res(r)-res(alvo))) < 1e-6)
  r <- crop(r, ext(alvo), snap = "near")
  stopifnot(compareGeom(r, alvo, stopOnError = FALSE))
  m <- values(r)
  stopifnot(all(is.na(m) | (is.finite(m) & m >= 0 & m < 3000)))
  m
}

exemplo_mensal_v08 <- function(cenario = "cc-lgm", limites = ext(-62,-60,-4,-2)) {
  local <- Sys.getenv("V08_LOCAL", ".trabalho-local/paleoclima-v08")
  cache <- Sys.getenv("V08_CACHE", file.path(local,"insumos"))
  grade <- crop(rast(file.path(local,"presente.tif")),limites,snap="near")
  list(grade=grade,paleo=ler_meses_v08(cenario,cache,grade),
       legado=ler_meses_v08("presente14",cache,grade),
       moderno=ler_meses_v08("presente21",cache,grade))
}

executar_v08 <- function() {
  caso <- Sys.getenv("V08_CASO", ".trabalho-local/caso-ampliado-v071")
  cache <- Sys.getenv("V08_CACHE", ".trabalho-local/paleoclima-v08/insumos")
  trabalho <- Sys.getenv("V08_LOCAL", ".trabalho-local/paleoclima-v08")
  clima <- Sys.getenv("V08_CLIMA", "dados/brutos")
  saida <- Sys.getenv("V08_RESULTADOS", "resultados/paleoclima-v08")
  dir.create(saida, recursive = TRUE, showWarnings = FALSE)
  dir.create(trabalho, recursive = TRUE, showWarnings = FALSE)
  gravar <- function(x, nome) write.csv(x, file.path(saida, paste0(nome, ".csv")),
                                        row.names = FALSE, fileEncoding = "UTF-8")
  pacote <- file.path(caso, "contemporaneo")
  ref <- read.csv("resultados/caso-ampliado-v071/manifesto-contemporaneo.csv")
  caminhos <- file.path(pacote, ref$arquivo)
  stopifnot(identical(hash_v08(caminhos), ref$sha256), all(file.info(caminhos)$size == ref$bytes))
  meta <- read.csv(file.path(pacote, "parametros-contemporaneos.csv"))
  stopifnot(meta$presencas == 283, meta$background == 4000, meta$fc == "L", meta$rm == 2,
            meta$clamping, meta$saida == "cloglog", meta$ajuste == "somente_treino")
  ped <- strsplit(meta$preditores, "+", fixed = TRUE)[[1]]
  modelo <- readRDS(file.path(pacote, "modelo-treino-283.rds"))
  o <- readRDS(file.path(caso, "caso.rds"))
  stopifnot(identical(hash_v08(file.path(caso, "caso.rds")), meta$modelo_origem_sha256),
            identical(modelo, o$modelo), identical(o$pred, ped),
            nrow(o$treino) == 283L, nrow(o$b) == 4000L)
  ref_clima <- rast(file.path(pacote, "clima-em-M.tif"))[[ped]]
  ref_mapa <- rast(file.path(pacote, "adequabilidade-contemporanea.tif"))
  ref_mask <- rast(file.path(pacote, "mascara-M.tif"))
  stopifnot(compareGeom(ref_clima, ref_mapa), compareGeom(ref_mask,ref_mapa))
  v <- as.data.frame(values(ref_clima))
  validas <- complete.cases(v)
  stopifnot(sum(validas) == 16423L, identical(validas, !is.na(values(ref_mask)[,1])))
  erro <- max(abs(prever_v07(modelo, v[validas, ]) - values(ref_mapa)[validas,1]))
  stopifnot(erro <= 1e-10)
  gravar(data.frame(celulas = sum(validas), erro_maximo = erro, presencas = 283, fundo = 4000), "reproducao")
  message("Referencia contemporanea reproduzida")

  fontes <- read.csv(file.path(cache, "fontes.csv"))
  zips <- file.path(cache, fontes$arquivo)
  stopifnot(all(file.exists(zips)))
  fontes$bytes <- file.info(zips)$size
  fontes$sha256 <- hash_v08(zips)
  manifesto_paleo <- read.table("dados/metadados/paleoclima-v08-insumos.sha256", stringsAsFactors = FALSE)
  stopifnot(setequal(fontes$arquivo, manifesto_paleo$V2),
            identical(fontes$sha256, manifesto_paleo$V1[match(fontes$arquivo, manifesto_paleo$V2)]))
  gravar(fontes, "fontes")
  clima_ref <- read.table("dados/metadados/caso-v071-entradas.sha256", stringsAsFactors = FALSE)
  bandas <- sprintf("wc2.1_10m_bio_%d.tif", c(12,15))
  stopifnot(identical(hash_v08(file.path(clima, bandas)), clima_ref$V1[match(bandas, clima_ref$V2)]))
  atual <- crop(rast(file.path(clima, bandas)), ext(-82,-43,-20,12), snap = "near")
  names(atual) <- ped
  alvo <- atual[[1]]
  x <- as.data.frame(values(atual))
  xy <- xyFromCell(alvo, seq_len(ncell(alvo)))
  areas <- values(cellSize(alvo, unit = "km", mask = FALSE, rcx = max(nrow(alvo),ncol(alvo))))[,1]
  stopifnot(all(is.finite(areas)), all(areas > 0), all(res(alvo) > 0))
  ler_meses <- function(nome) ler_meses_v08(nome, cache, alvo, extrair = TRUE)
  moderno <- ler_meses("presente21")
  legado <- ler_meses("presente14")
  atual_ok <- complete.cases(x)
  candidatos <- expand.grid(divisor = c(11,12), acrescimo = c(0,1))
  candidatos$erro_mediano <- vapply(seq_len(nrow(candidatos)), function(i) {
    y <- bio_v08(moderno, candidatos$divisor[i], candidatos$acrescimo[i])
    median(abs(y$bio15 - x$bio15), na.rm = TRUE)
  }, numeric(1))
  i <- which.min(candidatos$erro_mediano)
  candidatos$selecionado <- seq_len(nrow(candidatos)) == i
  calcular <- function(m) bio_v08(m, candidatos$divisor[i], candidatos$acrescimo[i])
  v <- calcular(moderno)
  gravar(candidatos, "formulas-bio15")
  erro_bio12 <- abs(v$bio12 - x$bio12)
  erro_bio15 <- abs(v$bio15 - x$bio15)
  gravar(data.frame(variavel = ped, mediana_erro_abs = c(median(erro_bio12,na.rm=TRUE),median(erro_bio15,na.rm=TRUE)),
                   p95_erro_abs = c(quantile(erro_bio12,.95,na.rm=TRUE),quantile(erro_bio15,.95,na.rm=TRUE))),
         "auditoria-bioclim")
  stopifnot(median(erro_bio12, na.rm=TRUE) <= 6, median(erro_bio15, na.rm=TRUE) <= 2)

  suporte <- rbind(o$treino[ped], o$b[ped])
  # Sensibilidade a etiquetas publicadas, sem inferir espécie das chaves do GBIF.
  tab_tax <- read.csv(file.path(caso, "auditoria-local.csv"), fileEncoding = "UTF-8")
  nomeados <- tab_tax[which(tab_tax$motivo == "retido" & grepl("\\bcuvieri\\b", tab_tax$nome)), ]
  cel_global <- function(z) cellFromXY(rast(file.path(clima, bandas[1])), as.matrix(z[c("lon","lat")]))
  tirar <- cel_global(o$treino) %in% cel_global(nomeados)
  stopifnot(sum(tirar) > 0L, sum(!tirar) > 0L)
  t_alt <- rbind(o$treino[!tirar,ped], o$b[ped])
  y_alt <- rep(c(1L,0L),c(sum(!tirar),nrow(o$b)))
  m_tax <- maxnet(y_alt,t_alt,maxnet.formula(y_alt,t_alt,classes="l"),regmult=2,
                  addsamplestobackground=FALSE)
  prever <- function(d) {
    ok <- complete.cases(d)
    p <- sem <- rep(NA_real_, nrow(d))
    p[ok] <- prever_v07(modelo, d[ok, ])
    sem[ok] <- predict(modelo, d[ok, ], type="cloglog", clamp=FALSE)
    stopifnot(all(p[ok] >= 0 & p[ok] <= 1), all(is.finite(sem[ok])))
    nov <- novidade_v08(suporte, d[ok, ])
    n <- n12 <- n15 <- rep(NA_integer_, nrow(d))
    n[ok] <- nov$novidade; n12[ok] <- nov$fora_bio12; n15[ok] <- nov$fora_bio15
    data.frame(score = p, sem_clamp = sem, novidade = n, fora_bio12 = n12, fora_bio15 = n15)
  }
  p0 <- prever(x)
  m_geo <- !is.na(values(extend(ref_mask, alvo))[,1])
  stopifnot(length(m_geo) == nrow(x), sum(m_geo) == 16423L)
  lims <- c(P10 = meta$p10, Minimo = meta$minimo)
  cenarios <- setdiff(fontes$cenario, c("presente21","presente14"))
  stopifnot(setequal(cenarios, c("cc-mid","mr-mid","cc-lgm","mr-lgm")))
  dados <- lapply(cenarios, function(nome) {
    original <- ler_meses(nome)
    paleo_ok <- complete.cases(original)
    y <- calcular(delta_v08(original, legado, moderno))
    p <- prever(y)
    bruto <- prever(calcular(original))
    comum <- !is.na(p$score) & atual_ok
    delta <- abs(p$score - p$sem_clamp)
    trans <- lapply(lims, function(l) mudanca_v08(p0$score, p$score, l))
    areas_t <- do.call(rbind, lapply(names(lims), function(l) {
      cod <- trans[[l]]
      data.frame(cenario = nome, limiar = l, valor = lims[[l]], classe = 0:3,
                 km2 = vapply(0:3, function(j) sum(areas[which(cod == j)]), numeric(1)))
    }))
    stopifnot(all(abs(tapply(areas_t$km2, areas_t$limiar, sum) - sum(areas[comum])) < 1e-5))
    tax <- prever_v07(m_tax,y[comum,])
    tax_rel <- data.frame(cenario = nome, treino_excluido = sum(tirar), treino_restante = sum(!tirar),
                          mediana_delta_cloglog = median(abs(tax-p$score[comum])),
                          km2_muda_P10_referencia = sum(areas[comum][xor(tax >= lims[["P10"]],
                                                                      p$score[comum] >= lims[["P10"]])]))
    rel <- data.frame(cenario = nome, km2_comuns = sum(areas[comum]),
                      km2_clima_apenas_paleo = sum(areas[paleo_ok & !atual_ok]),
                      km2_clima_apenas_presente = sum(areas[!paleo_ok & atual_ok]),
                      km2_comuns_sem_harmonizar = sum(areas[paleo_ok & atual_ok & !comum]),
                      km2_novidade_estrita = sum(areas[which(p$novidade == 2)]),
                      km2_nova_combinacao = sum(areas[which(p$novidade == 1)]),
                      km2_fora_bio12 = sum(areas[which(p$fora_bio12 == 1)]),
                      km2_fora_bio15 = sum(areas[which(p$fora_bio15 == 1)]),
                      km2_clamping = sum(areas[which(delta > 1e-8)]),
                      max_clamping = max(delta, na.rm = TRUE),
                      delta_mediana_baseline = median(abs(p$score - bruto$score), na.rm = TRUE),
                      km2_M_comuns = sum(areas[comum & m_geo]),
                      km2_M_estavel = sum(areas[which(m_geo & trans$P10 == 1L)]))
    list(score = p$score, sem_clamp = p$sem_clamp, novidade = p$novidade, delta = delta, tax = tax_rel,
         univar = p[c("fora_bio12","fora_bio15")], trans = trans, paleo_ok = paleo_ok, rel = rel, areas = areas_t)
  })
  names(dados) <- cenarios
  gravar(do.call(rbind, lapply(dados, `[[`, "rel")), "diagnosticos")
  gravar(do.call(rbind, lapply(dados, `[[`, "areas")), "areas")
  gravar(do.call(rbind, lapply(dados, `[[`, "tax")), "sensibilidade-rotulo")
  acordo <- lapply(c("mid","lgm"), function(epoca) {
    a <- dados[[paste0("cc-",epoca)]]$score
    b <- dados[[paste0("mr-",epoca)]]$score
    votos <- (a >= lims[["P10"]]) + (b >= lims[["P10"]])
    amp <- abs(a-b)
    list(votos = votos, amplitude = amp,
         resumo = data.frame(epoca, km2_comuns = sum(areas[!is.na(votos)]),
                             km2_discordam = sum(areas[which(votos == 1)]),
                             km2_ambos_adequados = sum(areas[which(votos == 2)]),
                             mediana_amplitude = median(amp,na.rm=TRUE)))
  })
  names(acordo) <- c("mid","lgm")
  gravar(do.call(rbind,lapply(acordo,`[[`,"resumo")), "acordo")
  tifs <- function(v, nome) {
    writeRaster(setValues(alvo, v), file.path(trabalho, paste0(nome,".tif")), overwrite = TRUE, gdal = "COMPRESS=DEFLATE")
  }
  tifs(p0$score,"presente")
  for (nome in cenarios) {
    d <- dados[[nome]]
    for (campo in c("score","sem_clamp","novidade","delta")) tifs(d[[campo]], paste(nome,campo,sep="-"))
    tifs(d$trans$P10, paste0(nome,"-transicao-P10"))
    tifs(d$paleo_ok, paste0(nome,"-cobertura-paleo"))
  }
  saveRDS(list(xy = xy, atual = p0, dados = dados, acordo = acordo, atual_ok = atual_ok,
               limites = as.vector(ext(alvo)), lims = lims), file.path(trabalho,"mapas.rds"))
  produtos <- c("presente.tif", "mapas.rds", unlist(lapply(cenarios, function(nome)
    paste0(nome, "-", c("score","sem_clamp","novidade","delta","transicao-P10","cobertura-paleo"), ".tif"))))
  caminhos_produtos <- file.path(trabalho, produtos)
  gravar(data.frame(arquivo = produtos, bytes = file.info(caminhos_produtos)$size,
                    sha256 = hash_v08(caminhos_produtos)), "manifesto-produtos")
  writeLines(trimws(capture.output(sessionInfo()), which="right"), file.path(saida,"sessao-r.txt"))
}

if (sys.nframe() == 0L) executar_v08()
