# Simulação didática. As classes binárias são rótulos simulados, não ocorrências.
args <- commandArgs(TRUE)
saida <- if(length(args)) args[1] else "saida-fundo"
dir.create(saida,recursive=TRUE,showWarnings=FALSE)
set.seed(36038L)
g <- expand.grid(x=1:40,y=1:24)
g$celula <- seq_len(nrow(g))
g$faixa <- ifelse(g$x<=20,"oeste","leste")
g$restrito <- g$y<=17
g$clima <- scale(g$y+.4*g$x+rnorm(nrow(g),0,5))[,1]
g$rio <- log1p(abs(g$y-12))
eleg <- which(g$restrito)
pres <- sample(eleg,100,prob=exp(.55*g$clima[eleg]-.40*g$rio[eleg]))
g$classe <- as.integer(g$celula %in% pres)
teste <- g[g$faixa=="leste" & g$restrito,]
retidos <- g[g$faixa=="oeste" & g$classe==1,]
pool <- which(g$faixa=="oeste" & g$classe==0)
ordem <- sample(pool)

# Pareia o teste e o tamanho do fundo. Dentro de M, os dois preditores
# são comparados nos mesmos dados. A faixa de teste jamais entra no treino.
auc <- function(p,n) mean(outer(p,n,">")+.5*outer(p,n,"=="))
avaliar <- function(m,ids,f) {
  treino <- rbind(retidos,g[ids,])
  stopifnot(!anyDuplicated(treino$celula),!any(treino$celula %in% teste$celula))
  ajuste <- glm(f,data=treino,family=binomial())
  treino_p <- predict(ajuste,retidos,type="response")
  q <- unname(quantile(treino_p,.1))
  s <- predict(ajuste,teste,type="response")
  p <- s[teste$classe==1]
  data.frame(fundo=m,modelo=deparse(f),n_fundo=length(ids),n_pres_teste=length(p),
             p10=q,auc=auc(p,s[teste$classe==0]),omissao=mean(p<q))
}
res <- do.call(rbind,lapply(c("restrito","amplo"),function(m) {
  ids <- head(if(m=="restrito") ordem[g$restrito[ordem]] else ordem,90)
  rbind(avaliar(m,ids,classe~clima),avaliar(m,ids,classe~clima+rio))
}))
stopifnot(all(res$n_fundo==90),length(unique(res$n_pres_teste))==1,
          all(res$auc>=0 & res$auc<=1))
write.csv(res,file.path(saida,"avaliacao.csv"),row.names=FALSE)
print(res,row.names=FALSE)
