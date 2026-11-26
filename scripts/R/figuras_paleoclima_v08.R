library(ggplot2)
library(patchwork)
library(sf)
library(terra)
local <- Sys.getenv("V08_LOCAL", ".trabalho-local/paleoclima-v08")
carto <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
saida <- Sys.getenv("V08_FIGURAS", "figuras/mapas")
dir.create(saida, recursive = TRUE, showWarnings = FALSE)
o <- readRDS(file.path(local,"mapas.rds"))
revisao <- readRDS(file.path(local,"revisao-mapas.rds"))
caso <- Sys.getenv("V08_CASO", ".trabalho-local/caso-ampliado-v071")
xy <- setNames(as.data.frame(o$xy),c("lon","lat"))
paises <- st_read(file.path(carto,"ne_50m_admin_0_countries"),quiet=TRUE)
paises <- paises[paises$CONTINENT == "South America" | paises$ADMIN == "France",]
rios <- st_read(file.path(carto,"ne_50m_rivers_lake_centerlines"),quiet=TRUE)
rios <- rios[grepl("Amazon|Madeira|Negro|Orinoco|Tapaj|Xingu|Solim|Ucayali|Mara", rios$name,ignore.case=TRUE),]
cenarios <- c("cc-mid","mr-mid","cc-lgm","mr-lgm")
rotulos <- c("6 ka · CCSM4","6 ka · MIROC-ESM","LGM · CCSM4","LGM · MIROC-ESM")
tema <- theme_minimal(base_size=11) +
  theme(plot.title=element_text(face="bold",size=11),panel.grid=element_blank(),
        panel.spacing=grid::unit(5,"mm"),legend.position="bottom",
        legend.title=element_text(size=10),legend.text=element_text(size=9),
        strip.text=element_text(face="bold"),axis.text=element_text(size=8),
        panel.background=element_rect(fill="#f5f1e8",color=NA))
linhas <- function(x) {
  geo <- st_geometry(x)
  if (all(st_geometry_type(geo) %in% c("MULTIPOLYGON","POLYGON"))) geo <- st_boundary(geo)
  xy <- as.data.frame(st_coordinates(st_cast(geo,"MULTILINESTRING")))
  transform(xy,grupo=interaction(L1,L2,drop=TRUE))
}
fronteiras <- linhas(paises)
hidrografia <- linhas(rios)
limite_M <- linhas(st_as_sf(as.polygons(rast(file.path(caso, "contemporaneo/mascara-M.tif")))))
mapa <- function(d, m = NULL, destaque = NULL) {
  ggplot() + geom_raster(data=d,aes(lon,lat,fill=valor),na.rm=TRUE) +
    (if (!is.null(destaque)) geom_raster(data=destaque,aes(lon,lat),fill="#d39e58")) +
    geom_path(data=fronteiras,aes(X,Y,group=grupo),color="#55585c",linewidth=.22) +
    geom_path(data=hidrografia,aes(X,Y,group=grupo),color="#8ac3d9",linewidth=.19) +
    (if (!is.null(m)) geom_path(data=m,aes(X,Y,group=grupo),color="#24252a",
                               linewidth=.23,linetype="22",alpha=.66)) +
    coord_quickmap(xlim=o$limites[1:2],ylim=o$limites[3:4],expand=FALSE) +
    scale_x_continuous(breaks=seq(-80,-50,10),labels=function(x) paste0(abs(x),"°W")) +
    scale_y_continuous(breaks=seq(-20,10,10),labels=function(x) ifelse(x==0,"0°",paste0(abs(x),"°",ifelse(x<0,"S","N")))) +
    labs(x=NULL,y=NULL) + tema
}
pan <- function(valores,nomes) do.call(rbind,Map(function(v,n) {
  transform(xy,valor=v,painel=factor(n,levels=nomes))
},valores,nomes))
guardar <- function(p,i,altura=8.6) {
  for (previa in c(FALSE,TRUE)) {
    n <- sprintf("paleoclima-v08-fig%d%s.png",i,if (previa) "-previa" else "")
    ggsave(file.path(saida,n),p,width=10,height=altura,dpi=if (previa) 72 else 300,bg="white")
  }
}
titulo <- function(x) labs(title=x)
escala <- function() scale_fill_viridis_c("Adequabilidade cloglog",limits=c(0,1),breaks=c(0,.25,.5,.75,1),na.value=NA)
nomes_f1 <- c("A · Presente (1970–2000)", "B · M de calibração", paste(LETTERS[3:6],rotulos))
vals_f1 <- c(list(o$atual$score, rep(NA_real_, nrow(xy))), lapply(o$dados[cenarios], `[[`, "score"))
loc_M <- transform(limite_M,painel=factor(nomes_f1[2],levels=nomes_f1))
area_M <- transform(xy[revisao$em_M,],painel=factor(nomes_f1[2],levels=nomes_f1))
guardar(mapa(pan(vals_f1,nomes_f1),loc_M,area_M) + facet_wrap(~painel,ncol=2) + escala(),1)

trans <- lapply(o$dados[cenarios],function(d) {
  a <- d$trans$P10
  a[is.na(a) & d$paleo_ok & !o$atual_ok] <- 4
  a[is.na(a) & o$atual_ok & !d$paleo_ok] <- 5
  a[is.na(a) & o$atual_ok & d$paleo_ok] <- 6
  factor(a,levels=0:6)
})
guardar(mapa(pan(trans,paste(LETTERS[1:4],rotulos)),limite_M) + facet_wrap(~painel) +
          scale_fill_manual("Classes no P10 fixo",values=c("#dadce0","#147d78","#1769a8","#b54414",
            "#9b64a0","#b79a51","#595b62"),drop=FALSE,na.value=NA,na.translate=FALSE,
            labels=c("Baixa em ambos","Estável adequada","Ganho ao presente","Perda ao presente",
                     "Clima apenas paleo","Clima apenas atual","Sem baseline comum"),
            guide=guide_legend(nrow=2)),2)

nov <- lapply(o$dados[cenarios],function(d) factor(d$novidade,levels=0:2))
f3a <- mapa(pan(nov, paste(LETTERS[1:4],rotulos))) + facet_wrap(~painel,ncol=2) +
  scale_fill_manual("Suporte do treino",values=c("#dde1e5","#e59f00","#972b64"),drop=FALSE,na.value=NA,na.translate=FALSE,
                    labels=c("Dentro da envoltória","Nova combinação","Fora de faixa")) +
  titulo("Novidade ambiental com BIO12 e BIO15")
f3b <- mapa(pan(lapply(o$dados[cenarios], `[[`,"delta"),paste(LETTERS[1:4],rotulos))) +
  facet_wrap(~painel,ncol=2) + scale_fill_viridis_c("|Δ cloglog|",limits=c(0,.08),na.value=NA,breaks=c(0,.04,.08)) +
  titulo("Diferença entre projeções com e sem clamping")
guardar(f3a,3)
guardar(f3b,5)

nomes <- c("Holoceno Médio","Último Máximo Glacial")
f4a <- mapa(pan(lapply(o$acordo,function(a) factor(a$votos,levels=0:2)),paste(LETTERS[1:2],nomes)),limite_M) +
  facet_wrap(~painel) + scale_fill_manual("Acordo P10",values=c("#d8d9dc","#ae4c19","#116872"),
    labels=c("Ambos abaixo","Discordam","Ambos acima"),na.value=NA,na.translate=FALSE,drop=FALSE)
f4b <- mapa(pan(lapply(o$acordo,`[[`,"amplitude"),paste(LETTERS[3:4],nomes)),limite_M) +
  facet_wrap(~painel) + scale_fill_viridis_c("|Δ cloglog| entre GCMs",na.value=NA)
guardar(f4a / f4b,4)

f6a <- mapa(pan(lapply(revisao$cortes,factor,levels=0:3),c("A · CCSM4","B · MIROC-ESM")),limite_M) +
  facet_wrap(~painel) + scale_fill_manual("Cortes acima do P10",values=c("#d8d9dc","#b8793e","#73a4bd","#126866"),
                 na.value=NA,na.translate=FALSE,drop=FALSE)
f6b <- mapa(transform(xy,valor=factor(revisao$votos,levels=0:2),
                       painel="C · Estável nos três cortes"),limite_M) +
  facet_wrap(~painel) +
  scale_fill_manual("GCMs",values=c("#d8d9dc","#b75020","#126866"),
                    labels=c("0","1","2"),na.value=NA,na.translate=FALSE)
guardar((f6a | f6b) + plot_layout(widths=c(2,1)),6,altura=4.6)
