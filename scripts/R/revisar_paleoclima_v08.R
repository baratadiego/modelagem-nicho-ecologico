source("scripts/R/paleoclima_v08.R")

somar_v08 <- function(area, condicao) sum(area[which(condicao)])
estabilidade_v08 <- function(presente, mid, lgm, limiar) {
  # A soma conserva NA quando falta qualquer um dos três cortes.
  (presente >= limiar) + (mid >= limiar) + (lgm >= limiar)
}
ponte_amortecida_v08 <- function(paleo, antigo, moderno, k = 5) {
  # Pseudocontagem em mm: razão mais próxima de 1 onde o total de ambos é pequeno.
  # Mantém a elegibilidade do cenário original.
  validos <- complete.cases(delta_v08(paleo, antigo, moderno))
  y <- paleo * NA_real_
  y[validos, ] <- moderno[validos, ] * (paleo[validos, ] + k) / (antigo[validos, ] + k)
  y
}
revisar_v08 <- function() {
  local <- Sys.getenv("V08_LOCAL", ".trabalho-local/paleoclima-v08")
  caso <- Sys.getenv("V08_CASO", ".trabalho-local/caso-ampliado-v071")
  cache <- Sys.getenv("V08_CACHE", file.path(local, "insumos"))
  saida <- Sys.getenv("V08_RESULTADOS", "resultados/paleoclima-v08")
  exportar <- function(x, nome) write.csv(x, file.path(saida, paste0(nome,".csv")),
                                        row.names=FALSE,fileEncoding="UTF-8")
  ref <- read.csv(file.path(saida, "manifesto-produtos.csv"))
  originais <- file.path(local,ref$arquivo)
  stopifnot(identical(hash_v08(originais),ref$sha256))
  fontes <- read.csv(file.path(saida, "fontes.csv"))
  stopifnot(identical(hash_v08(file.path(cache,fontes$arquivo)),fontes$sha256))
  o <- readRDS(file.path(local,"mapas.rds"))
  atual <- rast(file.path(local,"presente.tif"))
  area <- values(cellSize(atual,unit="km",rcx=max(ncol(atual),nrow(atual))))[,1]
  km <- function(mask) somar_v08(area,mask)
  m <- rast(file.path(caso,"contemporaneo/mascara-M.tif"))
  em_M <- !is.na(values(extend(m,atual))[,1])
  stopifnot(sum(em_M)==16423L)
  dominios <- list(Janela=rep(TRUE,length(area)), M=em_M)
  o$modelo <- readRDS(file.path(caso,"contemporaneo/modelo-treino-283.rds"))
  antiga <- ler_meses_v08("presente14",cache,atual,extrair=TRUE)
  nova <- ler_meses_v08("presente21",cache,atual,extrair=TRUE)
  cobertura_antiga <- complete.cases(antiga)
  cobertura_nova <- complete.cases(nova)
  zero <- rowSums(antiga == 0,na.rm=TRUE) > 0
  q <- function(x,p) unname(quantile(x,p,na.rm=TRUE))
  rel <- lapply(names(o$dados),function(id) {
    d <- o$dados[[id]]
    paleo <- ler_meses_v08(id,cache,atual,extrair=TRUE)
    y <- delta_v08(paleo,antiga,nova)
    comum_nativo <- complete.cases(paleo) & o$atual_ok
    falta_antiga <- comum_nativo & !cobertura_antiga & cobertura_nova
    falta_nova <- comum_nativo & cobertura_antiga & !cobertura_nova
    faltam_ambas <- comum_nativo & !cobertura_antiga & !cobertura_nova
    zeros <- comum_nativo & cobertura_antiga & cobertura_nova & zero
    media_zero <- comum_nativo & complete.cases(y) & rowMeans(y)==0
    outro <- comum_nativo & is.na(d$score) & !(falta_antiga|falta_nova|faltam_ambas|zeros|media_zero)
    diag <- data.frame(cenario=id,ausente_meses_legado=km(falta_antiga),
                       ausente_meses_moderno=km(falta_nova),ausente_meses_ambos=km(faltam_ambas),
                       denominador_zero=km(zeros),media_harmonizada_zero=km(media_zero),outra_causa=km(outro),
                       paleo_anual_zero=km(complete.cases(paleo) & rowMeans(paleo)==0),
                       paleo_sem_bio_atual=km(complete.cases(paleo) & !o$atual_ok),
                       bio_sem_wc21_mensal=km(o$atual_ok & !cobertura_nova),
                       wc21_mensal_sem_bio=km(cobertura_nova & !o$atual_ok))
    stopifnot(abs(sum(diag[2:7])-km(comum_nativo & is.na(d$score))) < 1e-6)
    validos <- complete.cases(y)
    rr <- paleo[validos, ]/antiga[validos, ]
    pp <- y[validos, ]
    stopifnot(all(is.finite(rr)),all(is.finite(pp)),all(pp>=0))
    # Sinais de auditoria para examinar o efeito dos extremos, sem truncar o original.
    numeros <- data.frame(cenario=id,meses=length(rr),denom_ate_5_mm=sum(antiga[validos,] <= 5),
                          razao_p01=q(rr,.01),razao_p99=q(rr,.99),razao_min=min(rr),razao_max=max(rr),
                          pct_razao_extrema=100*mean(rr<.25 | rr>4),
                          chuva_mensal_p99_mm=q(pp,.99),chuva_mensal_max_mm=max(pp),
                          maior_total_anual_mm=max(rowSums(pp)),meses_acima_3000_mm=sum(pp>3000))
    yy <- bio_v08(ponte_amortecida_v08(paleo,antiga,nova),11,1)
    comp <- !is.na(d$score) & complete.cases(yy)
    alt <- prever_v07(o$modelo,yy[comp,])
    alt_rel <- data.frame(cenario=id,amortecimento_mm=5,km2_comparados=km(comp),
                          km2_sem_comparar=km(!is.na(d$score) & !comp),
                          mediana_delta=median(abs(alt-d$score[comp])),
                          km2_mudanca_P10=sum(area[comp][xor(alt>=o$lims[["P10"]],
                                                           d$score[comp]>=o$lims[["P10"]])]))
    list(diag=diag,numeros=numeros,alt=alt_rel)
  })
  exportar(do.call(rbind,lapply(rel,`[[`,"diag")),"revisao-causas-harmonizacao")
  exportar(do.call(rbind,lapply(rel,`[[`,"numeros")),"revisao-razoes")
  exportar(do.call(rbind,lapply(rel,`[[`,"alt")),"revisao-amortecimento")

  p <- o$atual
  p10 <- o$lims[["P10"]]
  estratos <- function(comum,suporte,calcular) {
    do.call(rbind,lapply(names(dominios), function(z) {
      todos <- comum & dominios[[z]]
      do.call(rbind,lapply(c("Todos","Suporte conjunto"),function(s) {
        ok <- todos & if(s=="Todos") TRUE else suporte
        data.frame(dominio=z, filtro=s, km2_comuns=km(ok), km2_excluidos=km(todos & !ok),
                   calcular(ok))
      }))
    }))
  }
  trans <- do.call(rbind,lapply(names(o$dados),function(id) {
    d <- o$dados[[id]]
    estratos(complete.cases(p$score,d$score),p$novidade==0 & d$novidade==0,function(ok) {
      do.call(rbind,lapply(names(o$lims),function(l) {
        c <- d$trans[[l]]
        data.frame(cenario=id,limiar=l,baixa=km(ok & c==0),estavel=km(ok & c==1),
                   ganho=km(ok & c==2),perda=km(ok & c==3))
      }))
    })
  }))
  stopifnot(all(abs(rowSums(trans[c("baixa","estavel","ganho","perda")])-trans$km2_comuns)<1e-5))
  exportar(trans,"revisao-transicoes")
  acordo <- lapply(c("mid","lgm"),function(epoca) {
    a <- o$dados[[paste0("cc-",epoca)]]
    b <- o$dados[[paste0("mr-",epoca)]]
    votos <- (a$score>=p10)+(b$score>=p10)
    estratos(!is.na(votos),a$novidade==0 & b$novidade==0,function(ok)
      data.frame(epoca=epoca,ambos_acima=km(ok & votos==2),discordam=km(ok & votos==1),
                 ambos_abaixo=km(ok & votos==0),amplitude_mediana=median(abs(a$score-b$score)[which(ok)])))
  })
  exportar(do.call(rbind,acordo),"revisao-acordo")
  cortes <- lapply(c("cc","mr"),function(gcm) {
    a <- o$dados[[paste0(gcm,"-mid")]]
    b <- o$dados[[paste0(gcm,"-lgm")]]
    list(v=estabilidade_v08(p$score,a$score,b$score,p10), suporte=p$novidade==0 & a$novidade==0 & b$novidade==0)
  })
  names(cortes) <- c("CCSM4","MIROC-ESM")
  votos <- (cortes[[1]]$v==3)+(cortes[[2]]$v==3)
  est <- lapply(names(cortes),function(id) {
    z <- cortes[[id]]
    estratos(!is.na(z$v),z$suporte,function(ok) data.frame(gcm=id,estaveis=km(ok & z$v==3),
                                                        nao_estaveis=km(ok & z$v!=3)))
  })
  est[[3]] <- estratos(!is.na(votos),cortes[[1]]$suporte & cortes[[2]]$suporte,function(ok)
    data.frame(gcm="Ambos",estaveis=km(ok & votos==2),nao_estaveis=km(ok & votos!=2)))
  exportar(do.call(rbind,est),"revisao-estabilidade")
  saveRDS(list(cortes=lapply(cortes,`[[`,"v"),votos=votos,em_M=em_M),file.path(local,"revisao-mapas.rds"))
  stopifnot(identical(hash_v08(originais),ref$sha256))
  message("Revisão concluída com os produtos originais preservados")
}
if(sys.nframe()==0L) revisar_v08()
