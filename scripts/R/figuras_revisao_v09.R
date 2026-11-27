library(ggplot2)
library(patchwork)
library(sf)
local <- ".trabalho-local/casos-v09-revisao"
saida <- "figuras/graficos"
base <- theme_minimal(base_size=13) + theme(panel.grid.minor=element_blank(),
  legend.position="bottom", plot.title=element_text(face="bold",size=12))
para <- c("#00689D","#A7450B")
salvar <- function(p,n,h=7) {
  ggsave(file.path(saida,paste0("revisao-v09-",n,".png")),p,width=11,height=h,dpi=300,bg="white")
  ggsave(file.path(saida,paste0("revisao-v09-",n,"-previa.png")),p,width=11,height=h,dpi=75,bg="white")
}
for (caso in c("rupicola","hoazin")) {
  nome <- if (caso=="rupicola") "ampliada" else "declarada"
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
  # Exibimos centros das células da grade regional, sem pontos originais.
  dominios <- if(caso=="rupicola") {
    ant <- readRDS(".trabalho-local/casos-v09/rupicola-modelos.rds")
    st_sf(geometry=ant$m2)
  } else st_sf(geometry=st_transform(o$m,4326))
  limites <- list(xlim=range(g$x)+c(-.3,.3),ylim=range(g$y)+c(-.3,.3),expand=FALSE)
  mapa <- ggplot(g,aes(x,y)) +
    geom_sf(data=dominios,inherit.aes=FALSE,fill="#e7e1cd",color="#5b5a51",linewidth=.2) +
    geom_tile(aes(fill=faixa),width=1/6,height=1/6) +
    geom_point(data=o$p,shape=21,size=1.1,fill="white",stroke=.25) +
    do.call(coord_sf,limites) +
    scale_fill_manual(values=c("#eee1c5","#c1d6d2","#e0b78b","#91bbc6")) +
    labs(x=NULL,y=NULL,fill="Faixa",title=if(caso=="rupicola")
      "Células ocupadas e faixas em M1" else "Células e faixas") + base
  difer <- ggplot(g,aes(x,y,fill=delta)) + geom_tile(width=1/6,height=1/6) +
    do.call(coord_sf,limites) + scale_fill_gradient2(low=para[1],mid="#f6f6ee",high=para[2],limits=c(-1,1)) +
    labs(x=NULL,y=NULL,fill="Diferença",title=if(caso=="rupicola")
      "Frequência acima de P10: M2 − M1" else "Mudança acima de P10") + base
  med <- rbind(transform(a,metrica="AUC",valor=auc),transform(a,metrica="Omissão P10",valor=omissao))
  comp <- ggplot(med,aes(factor(bloco),valor,color=ajuste,shape=ajuste)) +
    geom_point(alpha=.48,position=position_jitterdodge(jitter.width=.16,seed=91)) +
    facet_wrap(~metrica,nrow=1) + scale_y_continuous(limits=c(0,1)) +
    scale_color_manual(values=para) +
    labs(title="Dez sorteios pareados no fundo",x="Faixa retida",y=NULL,color=NULL,shape=NULL) + base
  if (caso=="hoazin") {
    # A variável fluvial é mostrada na mesma grade de avaliação.
    rede <- ggplot(g,aes(x,y,fill=expm1(rio))) + geom_tile(width=1/6,height=1/6) +
      do.call(coord_sf,limites) + scale_fill_viridis_c(option="cividis",guide=guide_colorbar(barwidth=3)) +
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
