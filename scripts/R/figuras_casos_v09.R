library(ggplot2)
library(patchwork)
library(sf)
local <- Sys.getenv("V09_LOCAL",".trabalho-local/casos-v09")
tab <- Sys.getenv("V09_RESULTADOS","resultados/casos-v09")
carto <- Sys.getenv("V071_ARQUIVO",".trabalho-local/caso-v071")
dest <- Sys.getenv("V09_FIGURAS","figuras/graficos")
ler <- function(f) read.csv(file.path(tab,paste0(f,".csv")),fileEncoding="UTF-8")
tema <- theme_minimal(base_size=12)+theme(plot.title=element_text(face="bold",size=12),
  legend.position="bottom",panel.grid.minor=element_blank())
gravar <- function(p,n,alt=6) {
  for (previa in c(FALSE,TRUE)) ggsave(file.path(dest,paste0("casos-v09-",n,
    if(previa) "-previa" else "",".png")),p,width=10,height=alt,dpi=if(previa) 72 else 300,bg="white")
}
o <- readRDS(file.path(local,"rupicola-modelos.rds"))
paises <- st_read(file.path(carto,"ne_50m_admin_0_countries"),quiet=TRUE)
paises <- paises[paises$CONTINENT=="South America" | paises$ADMIN=="France",]
rios <- st_read(file.path(carto,"ne_50m_rivers_lake_centerlines"),quiet=TRUE)
rios <- rios[grepl("Amazon|Negro|Orinoco|Solim",rios$name,ignore.case=TRUE),]
m <- rbind(st_sf(regiao="M2",geometry=o$m2),st_sf(regiao="M1",geometry=o$m1))
coord <- coord_sf(xlim=c(-73,-49),ylim=c(-6,10),expand=FALSE)
cob <- ggplot() + geom_sf(data=paises,fill="#f1eee6",color="#6a6a6b",linewidth=.25) +
  geom_sf(data=m,aes(fill=regiao),color="#35373c",linewidth=.25) +
  geom_sf(data=rios,color="#86c0db",linewidth=.35) + coord +
  scale_fill_manual("Domínio",values=c(M1="#9bbdb6",M2="#e5bd86")) +
  tema + labs(x=NULL,y=NULL,title="Hipóteses de área acessível")
met <- o$met
met$bloco <- factor(met$bloco,labels=paste0(1:4," (n=",met$n_teste[1:4],")"))
av <- rbind(data.frame(met[c("M","bloco")],metrica="AUC",valor=met$auc),
            data.frame(met[c("M","bloco")],metrica="Omissão P10",valor=met$omissao))
desem <- ggplot(av,aes(bloco,valor,color=M,shape=M)) +
  geom_point(position=position_dodge(width=.45),size=3) + facet_wrap(~metrica) +
  scale_color_manual(values=c(M1="#0072B2",M2="#A94410")) +
  coord_cartesian(ylim=c(0,1)) + tema + labs(x="Faixa retida (células)",y=NULL,title="Mesmo conjunto espacial de teste")
fluxo <- ler("rupicola-filtros")
z <- fluxo[c(1,4,6,7),]
z$etapa <- factor(z$etapa,levels=rev(z$etapa),labels=rev(c("Consulta","Posições únicas","Dentro de M1","Células de treino/teste")))
alcance <- ggplot(z,aes(n,etapa)) + geom_col(fill="#0072B2",width=.55) +
  geom_text(aes(label=n),hjust=-.15) + scale_x_continuous(expand=expansion(mult=c(0,.22))) +
  tema + labs(x="Contagem",y=NULL,title="Da consulta à grade de 10′")
gravar((cob | alcance) / desem + plot_annotation(tag_levels="A"),"rupicola",6.2)

x <- subset(ler("viabilidade"),id=="harpia")
harpia <- data.frame(filtro=c("Consulta georreferenciada","Com incerteza de 1–5 km"),valor=c(x$indexadas,x$precisao))
gravar(ggplot(harpia,aes(valor,reorder(filtro,valor)))+geom_col(fill="#276773",width=.55)+
         geom_text(aes(label=valor),hjust=-.15)+scale_x_continuous(expand=expansion(mult=c(0,.14)))+
         labs(x="Registros indexados",y=NULL,title="Informação de precisão em registros de harpia")+tema,"harpia",3.5)

h <- subset(ler("hoazin-paises"),pais %in% c("EC","PE","CO","BR","BO","VE"))
h$filtro <- factor(h$filtro,levels=c("todos","precisao"),labels=c("Consulta georreferenciada","Incerteza de 1–5 km"))
gravar(ggplot(h,aes(pais,n,fill=filtro))+geom_col(width=.6)+facet_wrap(~filtro,scales="free_y")+
         scale_fill_manual(values=c("#0072B2","#AF5313"),guide="none")+
         labs(x="País",y="Registros indexados",title="Cobertura do cigano e informação de precisão")+tema,"hoazin",4.5)

t <- ler("tyrannus-meses")
gravar(ggplot(t,aes(mes,fracao,color=pais,shape=pais,linetype=pais))+geom_line(linewidth=.8)+geom_point(size=2.4)+
         scale_x_continuous(breaks=1:12,labels=c("Jan","Fev","Mar","Abr","Mai","Jun","Jul","Ago","Set","Out","Nov","Dez"))+
         scale_y_continuous(labels=scales::label_percent())+
         scale_color_manual(values=c(BR="#0072B2",AR="#AC491B"))+
         labs(x=NULL,y="Parcela dos registros do país",color="País",shape="País",linetype="País",
              title="Calendário de registros da tesourinha no GBIF")+tema,"tyrannus",4.5)
