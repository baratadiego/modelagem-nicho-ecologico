library(terra)
library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")

local <- Sys.getenv("V09_LOCAL", ".trabalho-local/casos-v09")
saida <- Sys.getenv("V09_RESULTADOS", "resultados/casos-v09")
carto <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
clima <- Sys.getenv("V08_CLIMA", "dados/brutos")
dir.create(saida,recursive=TRUE,showWarnings=FALSE)
exportar <- function(d,n) write.csv(d,file.path(saida,paste0(n,".csv")),row.names=FALSE,fileEncoding="UTF-8")
ler <- function(n) {
  linhas <- readLines(file.path(local,paste0(n,".json")),warn=FALSE,encoding="UTF-8")
  linhas[1] <- sub("^\ufeff","",linhas[1])
  jsonlite::fromJSON(paste(linhas,collapse="\n"),simplifyVector=FALSE)
}
hash <- function(x) vapply(x,digest::digest,"",file=TRUE,algo="sha256",USE.NAMES=FALSE)
nomes <- c(rupicola="Rupicola rupicola",harpia="Harpia harpyja",
           opisthocomus="Opisthocomus hoazin",tyrannus="Tyrannus savana")
faceta <- function(x,campo) {
  registro <- Filter(function(z) z$field==campo,x$facets)
  if (!length(registro)) stop("Faceta ausente: ",campo)
  do.call(rbind,lapply(registro[[1]]$counts,as.data.frame))
}
dispon <- lapply(names(nomes),function(id) {
  t <- ler(paste0(id,"-taxon"))
  a <- ler(paste0(id,"-todos")); b <- ler(paste0(id,"-precisao"))
  stopifnot(t$matchType=="EXACT", t$status=="ACCEPTED", length(a$results)==0L, length(b$results)==0L)
  data.frame(id,especie=unname(nomes[id]),chave=t$usageKey,indexadas=a$count,precisao=b$count,
             percentual=100*b$count/a$count)
})
exportar(do.call(rbind,dispon),"viabilidade")
meses <- do.call(rbind,lapply(c("BR","AR"),function(p) {
  f <- ler(paste0("tyrannus-",p))
  d <- faceta(f,"MONTH")
  # Normalize só entre registros com mês disponível e declaro perdas separadamente.
  data.frame(pais=p,mes=as.integer(d$name),n=d$count,sem_mes=f$count-sum(d$count),
             fracao=d$count/sum(d$count))
}))
exportar(meses,"tyrannus-meses")
rios_escopo <- do.call(rbind,lapply(c("todos","precisao"),function(i) {
  z <- faceta(ler(paste0("opisthocomus-",i)),"COUNTRY")
  data.frame(filtro=i,pais=z$name,n=z$count)
}))
exportar(rios_escopo,"hoazin-paises")
fontes <- list.files(local,"^(rupicola|harpia|opisthocomus|tyrannus)-.*[.]json$",full.names=TRUE)
exportar(data.frame(arquivo=basename(fontes),bytes=file.info(fontes)$size,sha256=hash(fontes)),"manifesto-gbif")

# Caso Rupicola. Os JSON e qualquer coordenada permanecem locais.
tax <- ler("rupicola-taxon")$usageKey
nomes_pag <- list.files(local,"^rupicola-pagina-[0-9]+[.]json$")
pag <- lapply(sub("[.]json$","",nomes_pag),ler)
stopifnot(length(pag)>0L,isTRUE(tail(pag,1)[[1]]$endOfRecords))
raw <- do.call(c,lapply(pag,`[[`,"results"))
campo <- function(n,v) vapply(raw,function(x) if(is.null(x[[n]])) v else x[[n]],FUN.VALUE=v)
d <- data.frame(id=campo("key",NA_real_),taxon=campo("taxonKey",NA_real_),tipo=campo("basisOfRecord",""),
                lon=campo("decimalLongitude",NA_real_),lat=campo("decimalLatitude",NA_real_),
                erro=campo("coordinateUncertaintyInMeters",NA_real_),ano=campo("year",NA_real_),
                pais=campo("countryCode",""),fonte=campo("datasetKey",""),licenca=campo("license",""),
                evento=campo("eventID",""),ocorrencia=campo("occurrenceID",""))
stopifnot(nrow(d)==ler("rupicola-precisao")$count,!anyDuplicated(d$id))
texto <- tolower(paste(campo("occurrenceRemarks",""),campo("establishmentMeans",""),
                       campo("degreeOfEstablishment",""),campo("locality","")))
compativel <- d$taxon==tax & d$tipo %in% c("HUMAN_OBSERVATION","PRESERVED_SPECIMEN") &
  d$ano %in% 2000:2025 & is.finite(d$lon) & is.finite(d$lat) & d$erro>=1 & d$erro<=5000 &
  !grepl("\\b(captive|cativeiro|cautiverio|aviary|introduced|domesticated)\\b",texto)
eleg <- d[which(compativel),]
eleg <- eleg[order(eleg$erro,eleg$id),]
grupo_evento <- paste(eleg$fonte,eleg$evento,eleg$lon,eleg$lat)
dup <- (nzchar(eleg$ocorrencia)&duplicated(eleg$ocorrencia)) |
  (nzchar(eleg$evento)&duplicated(grupo_evento))
unicos <- eleg[!dup,]
pos <- unicos[!duplicated(unicos[c("lon","lat")]),]
par <- c("bio12","bio15")
clim <- file.path(clima,sprintf("wc2.1_10m_bio_%d.tif",c(12,15)))
ref <- read.table("dados/metadados/caso-v071-entradas.sha256",stringsAsFactors=FALSE)
stopifnot(identical(hash(clim),ref$V1[match(basename(clim),ref$V2)]))
mapa <- crop(rast(clim),ext(-74,-49,-7,11))
names(mapa) <- par
ids <- cellFromXY(mapa,as.matrix(pos[c("lon","lat")]))

# Hipóteses de disponibilidade, desenhadas por conjuntos de ecorregiões.
projecao <- "+proj=laea +lon_0=-62 +lat_0=2 +datum=WGS84 +units=m"
ecoreg <- file.path(carto,"ecorregioes.geojson")
meta_carto <- read.table("dados/metadados/caso-v071-cartografia.sha256",stringsAsFactors=FALSE)
stopifnot(identical(hash(ecoreg),meta_carto$V1[match(basename(ecoreg),meta_carto$V2)]))
eco <- st_make_valid(st_transform(st_read(ecoreg,quiet=TRUE),projecao))
escudo <- c("Guianan lowland moist forests","Guianan piedmont moist forests",
            "Guianan Highlands moist forests","Pantepui forests & shrublands")
vizinho <- c("Uatumã-Trombetas moist forests","Negro-Branco moist forests",
             "Caqueta moist forests","Japurá-Solimões-Negro moist forests")
stopifnot(all(c(escudo,vizinho)%in%eco$ECO_NAME))
m1 <- st_union(eco[eco$ECO_NAME%in%escudo,])
m2 <- st_union(eco[eco$ECO_NAME%in%c(escudo,vizinho),])
g <- as.data.frame(mapa,xy=TRUE,cells=TRUE,na.rm=TRUE)
centros <- st_transform(st_as_sf(g,coords=c("x","y"),crs=4326),projecao)
g$M1 <- lengths(st_intersects(centros,m1))>0
g$M2 <- lengths(st_intersects(centros,m2))>0
clim_ok <- !is.na(match(ids,g$cell))
info <- g[match(ids,g$cell),]
em_m1 <- which(clim_ok & info$M1)
rep_cel <- em_m1[!duplicated(ids[em_m1])]
p <- info[rep_cel,]
exportar(data.frame(etapa=c("retornados","elegiveis","sem_repeticao_de_evento","posicoes_distintas",
                            "clima_completo","posicoes_em_M1","celulas_em_M1"),
                    n=c(nrow(d),nrow(eleg),nrow(unicos),nrow(pos),sum(clim_ok),length(em_m1),nrow(p))),
         "rupicola-filtros")
exportar(as.data.frame(table(pais=pos$pais[rep_cel],ano=pos$ano[rep_cel]),responseName="n"),
         "rupicola-cobertura")
attr <- as.data.frame(table(dataset=pos$fonte[rep_cel],licenca=pos$licenca[rep_cel]),responseName="n")
attr <- attr[attr$n>0,]
attr$gbif <- paste0("https://www.gbif.org/dataset/",attr$dataset)
exportar(attr,"rupicola-fontes")
write.csv(cbind(pos,celula=ids,clima=clim_ok,em_M1=info$M1),file.path(local,"rupicola-auditoria-local.csv"),row.names=FALSE)

# Mesmo teste para os dois fundos. As faixas não representam populações.
lim <- quantile(p$x,c(.25,.5,.75))
p$bloco <- findInterval(p$x,lim)+1L
g$bloco <- findInterval(g$x,lim)+1L
stopifnot(length(unique(lim))==3L,all(tabulate(p$bloco,4)>1L))
elegivel <- g$M2 & !g$cell %in% ids
disponivel <- tabulate(g$bloco[elegivel & g$M1],4)
n <- min(500L,disponivel %/% 2L)
stopifnot(n>0L)
sortear <- function(x) do.call(rbind,lapply(split(x,x$bloco),function(z) z[sample.int(nrow(z),n),]))
set.seed(90591L)
teste_bg <- sortear(g[elegivel & g$M1,])
fundo1 <- sortear(g[elegivel & g$M1 & !g$cell%in%teste_bg$cell,])
fundo2 <- sortear(g[elegivel & !g$cell%in%teste_bg$cell,])
stopifnot(!any(teste_bg$cell %in% c(fundo1$cell,fundo2$cell)), all(g$M2[g$M1]))
ajustar <- function(p,b) {
  xa <- rbind(p[par],b[par])
  y <- rep(c(1L,0L),c(nrow(p),nrow(b)))
  maxnet(y,xa,maxnet.formula(y,xa,classes="l"),regmult=2,addsamplestobackground=FALSE)
}
fundos <- list(M1=fundo1,M2=fundo2)
met <- do.call(rbind,lapply(names(fundos),function(m) do.call(rbind,lapply(1:4,function(k) {
  a <- p[p$bloco!=k,]; t <- p[p$bloco==k,]; b <- fundos[[m]][fundos[[m]]$bloco!=k,]
  bt <- teste_bg[teste_bg$bloco==k,]
  fit <- ajustar(a,b)
  q <- limiares_v07(prever_v07(fit,a[par]))[["P10"]]
  s <- prever_v07(fit,t[par])
  data.frame(M=m,bloco=k,n_treino=nrow(a),n_teste=nrow(t),n_fundo_treino=nrow(b),n_fundo_teste=nrow(bt),
             auc=auc_v07(s,prever_v07(fit,bt[par])),omissao=mean(s<q))
}))))
exportar(met,"rupicola-avaliacao")
recorte <- g[g$M1,]
aplic <- lapply(fundos,function(b) {
  fit <- ajustar(p,b)
  list(score=prever_v07(fit,recorte[par]),p10=limiares_v07(prever_v07(fit,p[par]))[["P10"]])
})
recorte$M1_score <- aplic$M1$score
recorte$M2_score <- aplic$M2$score
recorte$delta <- abs(recorte$M1_score-recorte$M2_score)
exportar(data.frame(semente=90591L,n_presencas=nrow(p),n_bg_por_faixa=n,n_celulas_M1=nrow(recorte),
                    n_celulas_M2=sum(g$M2),mediana_delta=median(recorte$delta),
                    discordancia=mean(xor(recorte$M1_score>=aplic$M1$p10,recorte$M2_score>=aplic$M2$p10))),
         "rupicola-sensibilidade")
saveRDS(list(m1=st_transform(m1,4326),m2=st_transform(m2,4326),p=p,met=met,mapa=recorte,
             fundos=fundos,teste_bg=teste_bg),file.path(local,"rupicola-modelos.rds"))
writeLines(trimws(capture.output(sessionInfo()),which="right"),file.path(saida,"sessao-r.txt"))
