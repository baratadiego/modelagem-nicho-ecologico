source("scripts/R/avaliacao_v07.R")
saida <- "resultados/caso-v071"
ler <- function(nome) read.csv(file.path(saida, nome), check.names = FALSE)
met <- ler("calibracao.csv")
blocos <- ler("avaliacao-por-bloco.csv")
desenho <- ler("desenho.csv")
sen <- ler("sensibilidade.csv")
java <- ler("maxent-java.csv")
cont <- ler("contagens.csv")
verificacao <- conferir_blocos_v07(met, blocos, list(occs.grp = 1:4, bg.grp = 1:4))
stopifnot(all(verificacao$apta), sum(met$selecionado) == 1L,
          met$tune.args[met$selecionado] ==
            with(met, tune.args[order(omissao_max, or.10p.avg, ncoef, -rm, tune.args)[1]]),
          identical(cont$n, c(348L, 348L, 152L)),
          sum(desenho$presencas) == 152L, sum(desenho$fundo_principal) == 4000L,
          java[["#Training samples"]] == 152, java[["#Background points"]] == 4000,
          sen$p10 > sen$minimo, sen$fracao_p10 < sen$fracao_minimo,
          sen$discordancia > 0, sen$discordancia < 1)
local <- ".trabalho-local/caso-v071/caso.rds"
if (file.exists(local)) {
  caso <- readRDS(local)
  stopifnot(!anyDuplicated(caso$p$celula), !anyDuplicated(caso$b$celula),
            !any(caso$p$celula %in% caso$b$celula),
            all(caso$p$principal), all(caso$b$principal),
            all(caso$g$principal), all(is.finite(caso$g$adequabilidade)),
            isTRUE(all.equal(mean(caso$g$discorda), sen$discordancia)))
}
print(blocos[blocos$tune.args == met$tune.args[met$selecionado],
             c("fold", "auc.val", "or.10p")])
paginas <- ler("gbif-paginas.csv")
comparacao <- ler("gbif-comparacao.csv")
alternativo <- ler("dominio-alternativo.csv")
ecorregioes <- ler("gbif-ecorregioes.csv")
refit <- ler("auditoria-refit.csv")
config <- ler("auditoria-configuracoes.csv")
distancias <- ler("diagnostico-espacial.csv")
controle <- ler("sensibilidade-fundo-controlado.csv")
atribuicoes <- ler("gbif-atribuicoes.csv")
fontes <- ler("gbif-fontes.csv")
mascara_unificada <- ler("calibracao-mascara-unificada.csv")
stopifnot(identical(paginas$offset, seq(0L, 5100L, 300L)), sum(paginas$recebidos) == 5244L,
          setequal(atribuicoes$datasetKey, fontes$fonte), !anyDuplicated(atribuicoes$datasetKey),
          identical(met$tune.args[met$selecionado], mascara_unificada$tune.args[mascara_unificada$selecionado]),
          all(grepl("^[a-f0-9]{64}$", paginas$sha256)), !anyDuplicated(paginas$sha256),
          identical(comparacao$celulas, c(152L, 446L)),
          sum(ecorregioes$n) == sum(comparacao$celulas),
          all(alternativo$ambos <= pmin(alternativo$floresta, alternativo$buffer)),
          all(config$apta), refit$equiv_1e_6, refit$celulas_comuns == 23943L,
          all(distancias$menor_km <= distancias$mediana_km),
          all(distancias$mediana_km <= distancias$maior_km),
          controle$fundo == 4000L, controle$discordancia > 0, controle$discordancia < 1)
for (i in 1:3) {
  arquivo <- sprintf("figuras/graficos/caso-v071-fig%d.png", i)
  stopifnot(identical(dim(png::readPNG(arquivo))[1:2], c(2100L, 3000L)))
}
cat("Caso v0.7.1: contagens, partições, regra de seleção, sensibilidade e figuras verificadas.\n")
