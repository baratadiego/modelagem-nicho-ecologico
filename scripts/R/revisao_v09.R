library(terra)
library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")

comparar_v09 <- function(p, grade, vars, sementes, mode, nmax = 100L, guardar_particoes = FALSE,
                        n_por_faixa = NULL) {
  out <- list()
  scores <- list()
  particoes <- list()
  for (s in sementes) {
    set.seed(s)
    eleg <- grade[!grade$cell %in% p$cell, ]
    pools <- split(eleg[eleg$base, ], eleg$bloco[eleg$base])
    capacidade <- vapply(pools,nrow,0L) %/% 2L
    n <- if (is.null(n_por_faixa)) rep(min(nmax,capacidade),4L) else n_por_faixa
    stopifnot(length(n)==4L, all(n>0L & n<=capacidade), length(unique(p$bloco)) == 4L)
    sorteio <- function(x) do.call(rbind, lapply(split(x, x$bloco), function(z) {
      z[order(z$u)[seq_len(n[z$bloco[1]])], ]
    }))
    eleg$u <- runif(nrow(eleg))
    teste <- sorteio(eleg[eleg$base, ])
    disp <- eleg[!eleg$cell %in% teste$cell, ]
    # As duas estratégias usam a mesma ordenação aleatória nas células compartilhadas.
    for (nome in names(vars)) {
      b <- sorteio(disp[if (mode == "M" && nome == "M2") disp$ampla else disp$base, ])
      v <- vars[[nome]]
      for (k in sort(unique(p$bloco))) {
        tr <- p[p$bloco != k, ]
        ts <- p[p$bloco == k, ]
        bg <- b[b$bloco != k, ]
        bt <- teste[teste$bloco == k, ]
        stopifnot(!any(bg$cell %in% c(ts$cell, bt$cell)), nrow(bt) == n[k])
        treino <- rbind(tr[v], bg[v])
        y <- rep(c(1L, 0L), c(nrow(tr), nrow(bg)))
        fit <- maxnet(y, treino, maxnet.formula(y, treino, classes = "l"),
                      regmult = 2, addsamplestobackground = FALSE)
        pred <- function(d) prever_v07(fit, d[v])
        limite <- limiares_v07(pred(tr))[["P10"]]
        prova <- pred(ts)
        campo <- grade[grade$base & grade$bloco == k, ]
        previsao <- pred(campo)
        chave <- paste(s, nome, k)
        out[[chave]] <- data.frame(semente=s, ajuste=nome, bloco=k, n_teste=nrow(ts),
          fundo_teste=nrow(bt), ativos=sum(abs(fit$betas) > 1e-10),
          p10=limite, amplitude=diff(range(previsao)), auc=auc_v07(prova,pred(bt)),
          omissao=mean(prova < limite))
        if (guardar_particoes) particoes[[chave]] <- list(
          treino=tr$cell, teste=ts$cell, fundo_treino=bg$cell, fundo_teste=bt$cell)
        scores[[chave]] <- data.frame(cell=campo$cell, semente=s, ajuste=nome,
          bloco=k, escore=previsao, acima=previsao >= limite)
      }
    }
  }
  list(metricas=do.call(rbind,out), escores=do.call(rbind,scores), particoes=particoes)
}

verificar_sha_v09 <- function(arquivo, esperado) {
  stopifnot(file.exists(arquivo), length(esperado)==1L,
            identical(digest::digest(arquivo,file=TRUE,algo="sha256"), esperado))
}

verificar_insumos_v09 <- function(local=".trabalho-local/casos-v09-revisao") {
  manifesto <- read.csv("resultados/revisao-v09/manifesto.csv")
  stopifnot(!anyDuplicated(manifesto$arquivo),
            setequal(manifesto$arquivo,list.files(local,"[.]json$")))
  for (i in seq_len(nrow(manifesto))) {
    verificar_sha_v09(file.path(local,manifesto$arquivo[i]),manifesto$sha256[i])
  }
  verificar_sha_v09(file.path(local,"HydroRIVERS_v10_sa_shp.zip"),
                    readLines("resultados/revisao-v09/sha256-hydrorivers.txt"))
}

executar_revisao_v09 <- function() {
  local <- ".trabalho-local/casos-v09-revisao"
  antigo <- ".trabalho-local/casos-v09"
  saida <- "resultados/revisao-v09"
  dir.create(saida, showWarnings=FALSE)
  gravar <- function(x,n) write.csv(x,file.path(saida,paste0(n,".csv")),row.names=FALSE)
  hash <- function(x) vapply(x,digest::digest,"",file=TRUE,algo="sha256",USE.NAMES=FALSE)
  fixo <- read.csv("resultados/casos-v09/manifesto-gbif.csv")
  stopifnot(identical(hash(file.path(antigo,fixo$arquivo)),fixo$sha256))
  arquivos <- list.files(local,"[.]json$",full.names=TRUE)
  manifesto <- data.frame(arquivo=basename(arquivos), sha256=hash(arquivos))
  destino <- file.path(saida,"manifesto.csv")
  if (file.exists(destino)) stopifnot(identical(read.csv(destino),manifesto))
  else gravar(manifesto,"manifesto")
  ler <- function(n) jsonlite::fromJSON(n,simplifyVector=FALSE)
  par <- c("bio12","bio15")
  clima <- file.path("dados/brutos",sprintf("wc2.1_10m_bio_%d.tif",c(12,15)))
  ref <- read.table("dados/metadados/caso-v071-entradas.sha256",stringsAsFactors=FALSE)
  stopifnot(identical(hash(clima),ref$V1[match(basename(clima),ref$V2)]))
  anterior <- readRDS(file.path(antigo,"rupicola-modelos.rds"))
  camada <- ".trabalho-local/caso-v071/ecorregioes.geojson"
  ref_eco <- read.table("dados/metadados/caso-v071-cartografia.sha256",stringsAsFactors=FALSE)
  stopifnot(identical(hash(camada),ref_eco$V1[match(basename(camada),ref_eco$V2)]))
  eco <- st_read(camada,quiet=TRUE)
  for (caso in c("rupicola","hoazin")) {
    rup <- caso=="rupicola"
    total <- ler(file.path(local,paste0(caso,"-total.json")))$count
    pag <- file.path(local,sprintf("%s-pag-%d.json",caso,seq(0,total-1,300)))
    x <- do.call(c,lapply(lapply(pag,ler), `[[`, "results"))
    campo <- function(k,v) vapply(x,function(r) if(is.null(r[[k]])) v else r[[k]],v)
    flag <- vapply(x,function(r) any(unlist(r$issues) %in%
      c("ZERO_COORDINATE","COUNTRY_COORDINATE_MISMATCH","COORDINATE_INVALID",
        "COORDINATE_OUT_OF_RANGE","PRESUMED_NEGATED_LATITUDE",
        "PRESUMED_NEGATED_LONGITUDE","PRESUMED_SWAPPED_COORDINATE")),TRUE)
    src <- campo("datasetKey","")
    d <- data.frame(id=campo("key",0),lon=campo("decimalLongitude",NA_real_),
      lat=campo("decimalLatitude",NA_real_),erro=campo("coordinateUncertaintyInMeters",NA_real_),
      fonte=src,licenca=campo("license",""),evento=campo("eventID",""),
      occ=campo("occurrenceID",""))
    stopifnot(nrow(d)==total,!anyDuplicated(d$id))
    d$classe <- ifelse(is.na(d$erro),"Ausente",ifelse(d$erro<=0,"Zero ou inválido",
      ifelse(d$erro<1,"Maior que zero, menor que 1 m",ifelse(d$erro<=5000,"1 a 5.000 m","Acima de 5.000 m"))))
    texto <- tolower(paste(campo("occurrenceRemarks",""),campo("establishmentMeans",""),
                           campo("degreeOfEstablishment",""),campo("locality","")))
    ok <- campo("speciesKey",0)==if (rup) 5230373 else 2496202
    status <- campo("occurrenceStatus","")
    gravar(as.data.frame(table(status),stringsAsFactors=FALSE),paste0(caso,"-status"))
    ok <- ok & status %in% c("PRESENT","DETECTED") & !flag &
      campo("year",0) %in% 2000:(if (rup) 2025 else 2021) &
      campo("basisOfRecord","") %in% c("HUMAN_OBSERVATION","PRESERVED_SPECIMEN") &
      is.finite(d$lon) & is.finite(d$lat) & abs(d$lon)<=180 & abs(d$lat)<=90 &
      !grepl("captive|cativeiro|cautiverio|aviary|introduced|domesticated",texto)
    aud <- d[ok,]
    # Prefixe identificadores locais com a chave do conjunto.
    aud <- aud[order(is.na(aud$erro),aud$erro,aud$id),]
    ev <- paste(aud$fonte,aud$evento,aud$lon,aud$lat)
    oc <- paste(aud$fonte,aud$occ)
    un <- aud[!(nzchar(aud$evento)&duplicated(ev) | nzchar(aud$occ)&duplicated(oc)),]
    r <- crop(rast(clima),if(rup) ext(-74,-49,-7,11) else ext(-79,-74,-6,2))
    names(r) <- par
    g <- as.data.frame(r,xy=TRUE,cells=TRUE,na.rm=TRUE)
    centro <- st_as_sf(g,coords=c("x","y"),crs=4326)
    crs_m <- "+proj=laea +lat_0=0 +lon_0=-65 +datum=WGS84 +units=m"
    m <- if (rup) anterior$m1 else st_union(st_make_valid(st_transform(eco[
      eco$ECO_NAME %in% c("Napo moist forests","Southwest Amazon moist forests",
                         "Solimões-Japurá moist forests"),],crs_m)))
    centros_m <- st_transform(centro,crs_m)
    dentro <- function(pol) lengths(st_intersects(centros_m,st_make_valid(st_transform(pol,crs_m))))>0
    g$base <- dentro(m)
    g$ampla <- if(rup) dentro(anterior$m2) else g$base
    stopifnot(any(g$base))
    un$cell <- cellFromXY(r,as.matrix(un[c("lon","lat")]))
    un <- un[un$cell %in% g$cell[g$base],]
    # Ausência de precisão: sensibilidade explícita na grade macroclimática.
    eleg <- un[un$classe %in% c("Ausente","1 a 5.000 m","Maior que zero, menor que 1 m"),]
    estrita <- un[un$classe=="1 a 5.000 m",]
    classes <- sort(unique(d$classe))
    contar <- function(z, unico=FALSE) vapply(classes,function(cl) {
      a <- z[z$classe==cl,]
      if(unico) length(unique(a$cell)) else nrow(a)
    },0L)
    gravar(data.frame(classe=classes,consulta=contar(d),validados=contar(aud),
       eventos_em_M=contar(un),celulas_em_M=contar(un,TRUE)),paste0(caso,"-precisao"))
    fontes <- as.data.frame(table(eleg$fonte,eleg$licenca), stringsAsFactors=FALSE)
    gravar(subset(fontes,Freq>0),paste0(caso,"-fontes"))
    if (rup) {
      # Mantém as faixas do contraste anterior para tornar a comparação interpretável.
      lim <- quantile(anterior$p$x,c(.25,.5,.75))
      vars <- list(M1=par,M2=par)
    } else {
      zip <- file.path(local,"HydroRIVERS_v10_sa_shp.zip")
      verificar_sha_v09(zip,readLines(file.path(saida,"sha256-hydrorivers.txt")))
      shp <- unzip(zip,list=TRUE)$Name
      shp <- grep("[.]shp$",shp,value=TRUE)
      rios <- st_read(paste0("/vsizip/",normalizePath(zip,winslash="/"),"/",shp),
                      wkt_filter=st_as_text(st_as_sfc(st_bbox(c(xmin=-80,ymin=-7,xmax=-73,ymax=3),
                                                             crs=st_crs(4326))))[[1]],quiet=TRUE)
      # Rede definida pela vazão média estimada, sem inferência de perenidade.
      rios <- rios[!is.na(rios$DIS_AV_CMS) & rios$DIS_AV_CMS>=10,]
      crs <- "+proj=laea +lat_0=-2 +lon_0=-76 +datum=WGS84 +units=m"
      xy <- st_transform(centro,crs)
      rios <- st_transform(rios,crs)
      perto <- st_nearest_feature(xy,rios)
      g$rio <- log1p(as.numeric(st_distance(xy,rios[perto,],by_element=TRUE))/1000)
      lim <- quantile(g$y[match(unique(estrita$cell),g$cell)],c(.25,.5,.75))
      vars <- list(Clima=par,Fluvial=c(par,"rio"))
    }
    g$bloco <- findInterval(if(rup) g$x else g$y,lim)+1L
    res <- list()
    for (nome in c("declarada","ampliada")) {
      ids <- unique(if(nome=="declarada") estrita$cell else eleg$cell)
      p <- g[match(ids,g$cell),]
      # O contraste fluvial fica restrito à coorte com precisão quantificada.
      if (!rup && nome=="ampliada") next
      gravar(data.frame(bloco=1:4,celulas=tabulate(p$bloco,4)),paste(caso,nome,"blocos",sep="-"))
      if (!all(tabulate(p$bloco,4)>=4)) next
      res[[nome]] <- comparar_v09(p,g,vars,91501:91510,if(rup) "M" else "variaveis")
      gravar(res[[nome]]$metricas,paste(caso,nome,"avaliacao",sep="-"))
      saveRDS(list(grade=g,p=p,analise=res[[nome]],m=m),
              file.path(local,paste(caso,nome,"rds",sep=".")))
    }
  }
  writeLines(trimws(capture.output(sessionInfo()),which="right"),file.path(saida,"sessao-r.txt"))
}

if (sys.nframe()==0L) executar_revisao_v09()
