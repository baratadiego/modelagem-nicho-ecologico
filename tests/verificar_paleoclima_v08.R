source("scripts/R/revisar_paleoclima_v08.R")

# Dados artificiais pequenos, exclusivos para verificar regras matemáticas.
p <- matrix(rep(c(100,200), each = 12), ncol = 12, byrow = TRUE)
stopifnot(identical(bio_v08(p, 11, 1)$bio12, c(1200,2400)),
          all(bio_v08(p,11,1)$bio15 == 0),
          isTRUE(all.equal(delta_v08(p*.8,p,p*1.1), p*.88)))
p[1,3] <- 0
stopifnot(all(is.na(delta_v08(p,p,p)[1,])), all(!is.na(delta_v08(p,p,p)[2,])))
stopifnot(identical(is.na(ponte_amortecida_v08(p,p,p)),is.na(delta_v08(p,p,p))),
          identical(estabilidade_v08(c(.8,NA,.2),c(.7,.8,.1),c(.6,.6,0),.5),c(3L,NA_integer_,0L)))
env <- data.frame(bio12 = c(1,3,1), bio15 = c(1,1,3))
novos <- data.frame(bio12 = c(2,3,4), bio15 = c(2,3,2))
stopifnot(identical(novidade_v08(env, novos)$novidade, c(0L,1L,2L)),
          identical(mudanca_v08(c(0,.6,.7,0,NA),c(0,.7,0,.6,.9),.5), c(0L,1L,2L,3L,NA_integer_)))

saida <- Sys.getenv("V08_RESULTADOS", "resultados/paleoclima-v08")
local <- Sys.getenv("V08_LOCAL", ".trabalho-local/paleoclima-v08")
ler <- function(nome) read.csv(file.path(saida,paste0(nome,".csv")))
r <- ler("reproducao")
a <- ler("areas")
d <- ler("diagnosticos")
acordo <- ler("acordo")
f <- ler("formulas-bio15")
stopifnot(r$celulas == 16423L, r$erro_maximo <= 1e-10,
          identical(f$divisor[f$selecionado], 11L), identical(f$acrescimo[f$selecionado], 1L),
          all(a$km2 >= 0), length(unique(a$valor[a$limiar == "P10"])) == 1L,
          all(d$km2_clamping <= d$km2_novidade_estrita),
          all(acordo$km2_discordam <= acordo$km2_comuns),
          nrow(ler("fontes")) == 6L, all(ler("sensibilidade-rotulo")$treino_excluido == 23L))
for (id in d$cenario) for (lim in unique(a$limiar)) {
  stopifnot(abs(sum(a$km2[a$cenario == id & a$limiar == lim]) - d$km2_comuns[d$cenario == id]) < 1e-4)
}
causas <- ler("revisao-causas-harmonizacao")
trans <- ler("revisao-transicoes")
est <- ler("revisao-estabilidade")
rgcm <- ler("revisao-acordo")
stopifnot(setequal(causas$cenario,d$cenario),
          all(abs(rowSums(causas[2:7])-d$km2_comuns_sem_harmonizar[match(causas$cenario,d$cenario)]) < 1e-5),
          all(abs(rowSums(trans[c("baixa","estavel","ganho","perda")])-trans$km2_comuns) < 1e-5),
          all(abs(est$estaveis+est$nao_estaveis-est$km2_comuns) < 1e-5),
          all(abs(rgcm$ambos_acima+rgcm$discordam+rgcm$ambos_abaixo-rgcm$km2_comuns) < 1e-5),
          all(ler("revisao-amortecimento")$km2_sem_comparar == 0),
          all(subset(est,filtro=="Suporte conjunto")$km2_excluidos > 0))
manifesto <- ler("manifesto-produtos")
files <- file.path(local,manifesto$arquivo)
stopifnot(identical(hash_v08(files), manifesto$sha256))
atual <- rast(file.path(local,"presente.tif"))
km <- values(cellSize(atual, unit="km",rcx=max(nrow(atual),ncol(atual))))[,1]
stopifnot(max(km)-min(km) > 5)
for (id in d$cenario) {
  p <- rast(file.path(local,paste0(id,"-score.tif")))
  c <- rast(file.path(local,paste0(id,"-cobertura-paleo.tif")))
  n <- rast(file.path(local,paste0(id,"-novidade.tif")))
  dif <- rast(file.path(local,paste0(id,"-delta.tif")))
  sem <- rast(file.path(local,paste0(id,"-sem_clamp.tif")))
  stopifnot(compareGeom(atual,p,c,n,dif,sem))
  pred <- values(p)[,1]; original <- values(c)[,1]; nov <- values(n)[,1]
  comp <- !is.na(pred) & !is.na(values(atual)[,1])
  stopifnot(all(is.na(pred) | (pred >= 0 & pred <= 1 & original == 1)),
            all(is.na(pred) == is.na(nov)), abs(sum(km[comp])-d$km2_comuns[d$cenario == id]) < 1e-4,
            max(abs(abs(pred-values(sem)[,1])-values(dif)[,1]),na.rm=TRUE) <= 2e-7)
}
for (cap in list.files("capitulos", "^3[0-4]-.*qmd$|^29-.*qmd$", full.names = TRUE)) {
  linhas <- readLines(cap,warn=FALSE,encoding="UTF-8")
  inicios <- which(linhas == "```r")
  for (i in inicios) {
    fim <- which(seq_along(linhas) > i & linhas == "```")[1]
    eval(parse(text=linhas[(i+1):(fim-1)]), envir=new.env())
  }
}
cat("Paleoclima: controles matemáticos, camadas e blocos R verificados.\n")
