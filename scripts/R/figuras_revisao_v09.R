library(ggplot2)
library(patchwork)
library(sf)
source("scripts/R/fechamento_v09.R")
local <- ".trabalho-local/casos-v09-revisao"
saida <- "figuras/graficos"
base <- theme_minimal(base_size=13) + theme(panel.grid.minor=element_blank(),
  legend.position="bottom", plot.title=element_text(face="bold",size=12))
para <- c("#00689D","#A7450B")
paises <- cartografia_v09()
salvar <- function(p,n,h=7) {
  ggsave(file.path(saida,paste0("revisao-v09-",n,".png")),p,width=11,height=h,dpi=300,bg="white")
  ggsave(file.path(saida,paste0("revisao-v09-",n,"-previa.png")),p,width=11,height=h,dpi=75,bg="white")
}
for (caso in c("rupicola","hoazin")) {
  nome <- if (caso=="rupicola") "ampliada" else "equador"
  arquivo <- file.path(local,paste(caso,nome,"rds",sep="."))
  if (!file.exists(arquivo)) next
  o <- readRDS(arquivo)
  g <- subset(o$grade,base)
  a <- o$analise$metricas
  esc <- o$analise$escores
  z <- aggregate(acima ~ cell + ajuste,esc,mean)
  alvo <- names(table(z$ajuste))[2]
  z <- merge(z[z$ajuste==alvo,c("cell","acima")],z[z$ajuste!=alvo,c("cell","acima")],by="cell")
  g <- merge(g,z,by="cell")
  g$delta <- g$acima.x-g$acima.y
  g$faixa <- factor(g$bloco)
  faixas <- sprintf("%d (n=%d)",1:4,tabulate(o$p$bloco,4))
  # Exibimos centros das células da grade regional, sem pontos originais.
  dominios <- if(caso=="rupicola") {
    ant <- readRDS(".trabalho-local/casos-v09/rupicola-modelos.rds")
    st_sf(geometry=ant$m2)
  } else st_sf(geometry=st_transform(o$m,4326))
  contorno <- geom_sf(data=paises,inherit.aes=FALSE,fill=NA,color="#6a6a6a",linewidth=.22)
  pontos_pais <- if(caso=="hoazin") {
    data.frame(x=c(-78.2,-75.35),y=c(-1.8,-2.65),nome=c("Equador","Peru"))
  } else {
    data.frame(x=c(-64.7,-59.6,-55.8),y=c(7.9,7.5,6.2),nome=c("Venezuela","Guiana","Suriname"))
  }
  limites <- list(xlim=range(g$x)+c(-.3,.3),ylim=range(g$y)+c(-.3,.3),expand=FALSE)
  mapa <- ggplot(g,aes(x,y)) +
    geom_sf(data=dominios,inherit.aes=FALSE,fill="#e7e1cd",color="#5b5a51",linewidth=.2) +
    geom_tile(aes(fill=faixa),width=1/6,height=1/6) +
    contorno + geom_text(data=pontos_pais,aes(label=nome),size=2.6,color="#383838") +
    geom_point(data=o$p,shape=21,size=1.1,fill="white",stroke=.25) +
    do.call(coord_sf,limites) +
    scale_fill_manual(values=c("#eee1c5","#c1d6d2","#e0b78b","#91bbc6"),labels=faixas) +
    labs(x=NULL,y=NULL,fill="Faixa",title=if(caso=="rupicola")
      "Células ocupadas e faixas em M1" else "Células e faixas") + base
  difer <- ggplot(g,aes(x,y,fill=100*delta)) +
    geom_sf(data=dominios,inherit.aes=FALSE,fill="#d4d4d4",color=NA) +
    geom_tile(width=1/6,height=1/6) + contorno +
    do.call(coord_sf,limites) + scale_fill_gradient2(low=para[1],mid="#fff9df",high=para[2],limits=c(-100,100)) +
    labs(x=NULL,y=NULL,fill="Diferença (p.p.)",title=if(caso=="rupicola")
      "Acima de P10: M2 − M1" else "Acima de P10: fluvial − clima",
      subtitle="Cinza: sem previsão") + base
  med <- rbind(transform(a,metrica="AUC",valor=auc),transform(a,metrica="Omissão P10",valor=omissao))
  comp <- ggplot(med,aes(factor(bloco),valor,color=ajuste,shape=ajuste)) +
    geom_point(alpha=.48,position=position_jitterdodge(jitter.width=.16,seed=91)) +
    facet_wrap(~metrica,nrow=1) + scale_y_continuous(limits=c(0,1)) +
    scale_x_discrete(labels=faixas) +
    scale_color_manual(values=para) +
    labs(title=if(caso=="hoazin") "Fundo equatoriano: dez sorteios pareados" else "Dez sorteios pareados no fundo",
         x="Faixa retida (células de presença)",y=NULL,color=NULL,shape=NULL) + base
  if (caso=="hoazin") {
    # A variável fluvial é mostrada na mesma grade de avaliação.
    rede <- ggplot(g,aes(x,y,fill=expm1(rio))) + geom_tile(width=1/6,height=1/6) + contorno +
      do.call(coord_sf,limites) + scale_fill_viridis_c(option="cividis",breaks=c(5,10),
                                                     guide=guide_colorbar(barwidth=4)) +
      labs(x=NULL,y=NULL,fill="km",title="Distância à rede") + base
    rotulos <- scale_x_continuous(breaks=c(-78,-76,-74))
    salvar(((mapa+rotulos) | (rede+rotulos) | (difer+rotulos)) / comp +
             plot_annotation(tag_levels="A") + plot_layout(heights=c(1.55,1)),caso,10)
  } else salvar((mapa | difer) / comp + plot_annotation(tag_levels="A"),caso,8)
}

inv <- read.csv("resultados/casos-v09/viabilidade.csv")
inv$grupo <- ifelse(inv$id=="harpia","Harpia",ifelse(inv$id=="rupicola","Galo-da-serra",
               ifelse(inv$id=="tyrannus","Tesourinha","Cigano")))
salvar(ggplot(inv,aes(percentual,reorder(grupo,percentual))) +
  geom_col(fill="#236674",width=.56) +
  geom_text(aes(label=sprintf("%s de %s",precisao,indexadas)),hjust=-.06,size=3.6) +
  scale_x_continuous(expand=expansion(mult=c(0,.40))) +
  labs(x="Registros com incerteza declarada de 1 a 5.000 m (%)",y=NULL,
       title="Documentação da precisão no GBIF, 2000–2025") + base,"harpia",3.4)

t <- read.csv("resultados/casos-v09/tyrannus-meses.csv")
t$pais <- ifelse(t$pais=="BR","Brasil (61.938)","Argentina (66.567)")
salvar(ggplot(t,aes(mes,100*fracao,color=pais,shape=pais,linetype=pais)) + geom_line() +
  geom_point(size=2) + scale_color_manual(values=para) +
  scale_x_continuous(breaks=1:12,labels=c("Jan","Fev","Mar","Abr","Mai","Jun","Jul","Ago","Set","Out","Nov","Dez")) +
  labs(x=NULL,y="Registros datados do país (%)",color=NULL,shape=NULL,linetype=NULL,
       title="Calendário da tesourinha no GBIF, 2000–2025") + base,"tyrannus",4.5)
