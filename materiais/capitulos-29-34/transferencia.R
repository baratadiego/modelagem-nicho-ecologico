# Simulação didática. Não contém clima reconstruído, localidades ou modelos reais.
args <- commandArgs(TRUE)
saida <- if (length(args)) args[1] else "saida-transferencia"
dir.create(saida, recursive=TRUE, showWarnings=FALSE)
set.seed(29134L)

# Grade em graus. A área da célula varia com a latitude.
g <- expand.grid(lon=seq(-70,-51,1), lat=seq(-14,5,1))
n <- nrow(g)
mes <- 1:12
referencia <- outer(55 + (g$lon+70)*2, 10*cos(2*pi*mes/12), "+")
atual <- referencia * outer(1 + (g$lat+14)/24, 1 + .12*sin(2*pi*mes/12))
paleo_a <- referencia * outer(.76 + (g$lat+14)/65, 1 + .04*sin(2*pi*mes/12))
paleo_b <- referencia * outer(.90 + (g$lat+14)/95, 1 - .02*sin(2*pi*mes/12))

armonizar <- function(passado, ref, presente) {
  stopifnot(identical(dim(passado),dim(ref)), identical(dim(ref),dim(presente)))
  ref[!is.finite(ref) | ref<=1] <- NA_real_
  presente * (passado/ref)
}
bio <- function(x) data.frame(
  bio12=rowSums(x), bio15=100*apply(x,1,sd)/(rowMeans(x)+1)
)
d <- bio(atual)
m <- g$lon<=-55 & g$lat<=2
treino <- which(m)
# O mecanismo gerador serve apenas para criar um exemplo com sinal conhecido.
y <- rbinom(length(treino),1,plogis((d$bio12[treino]-1200)/180))
fit <- glm(y~bio12+bio15,data=d[treino,],family=binomial())
escore <- function(x) predict(fit,x,type="response")
p10 <- unname(quantile(escore(d[treino,])[y==1],.1))
classes <- function(x) {
  valido <- complete.cases(x)
  novidade <- rep(NA,n)
  novidade[valido] <- FALSE
  for (v in names(d)) {
    lim <- range(d[treino,v])
    novidade[valido] <- novidade[valido] | x[valido,v]<lim[1] | x[valido,v]>lim[2]
  }
  data.frame(escore=escore(x),novidade=novidade,classe=escore(x)>=p10)
}

# Lacuna planejada para mostrar que NoData deve permanecer ausente.
paleo_b[g$lon>=-54,] <- NA_real_
p <- list(presente=classes(d), A=classes(bio(armonizar(paleo_a,referencia,atual))),
          B=classes(bio(armonizar(paleo_b,referencia,atual))))
rad <- pi/180
km2 <- 6371.0088^2*rad*(sin((g$lat+.5)*rad)-sin((g$lat-.5)*rad))
comum <- complete.cases(p$presente$classe,p$A$classe,p$B$classe)
stopifnot(any(comum),any(!comum),all(is.na(p$B$classe[!comum])),
          isTRUE(all.equal(armonizar(referencia,referencia,atual),atual)))
resumo <- do.call(rbind,lapply(names(p),function(k) {
  z <- p[[k]]
  data.frame(cenario=k,p10=p10,area_comum_km2=sum(km2[comum]),
             classe_km2=sum(km2[comum & z$classe]),
             novidade_km2=sum(km2[comum & z$novidade]))
}))
discorda <- ifelse(comum,p$A$classe!=p$B$classe,NA)
estavel <- ifelse(comum,p$presente$classe & p$A$classe & p$B$classe,NA)
write.csv(resumo,file.path(saida,"areas.csv"),row.names=FALSE)
write.csv(cbind(g,comum,discorda,estavel),file.path(saida,"comparacao.csv"),row.names=FALSE)
png(file.path(saida,"comparacao.png"),width=960,height=500,res=110)
par(mfrow=c(1,2))
mapa <- function(z,titulo) {
  paleta <- c("#e7dfc3","#176b78","#b5b5b5")
  valores <- ifelse(is.na(z),2L,as.integer(z))
  image(unique(g$lon),unique(g$lat),matrix(valores,20,20),col=paleta,
        breaks=c(-.5,.5,1.5,2.5),asp=1,xlab="Longitude",ylab="Latitude",main=titulo)
  legend("bottomleft",legend=c("Não","Sim","Sem dados"),fill=paleta,bg="white",cex=.7)
}
mapa(discorda,"Discordância entre A e B")
mapa(estavel,"Acima do P10 nos três cortes")
dev.off()
print(resumo)
