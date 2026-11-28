# Interfaces de leitura para os exemplos. Execute a partir da raiz do projeto.
source("scripts/R/avaliacao_v07.R", local = TRUE)

auc_pb <- function(presencas, fundo) auc_v07(presencas, fundo)
calcular_aicc <- function(logver, n, k) aicc_v07(logver, n, k)
calcular_limiares <- function(treino) limiares_v07(treino)
prever_adequabilidade <- function(modelo, dados) prever_v07(modelo, dados)

calcular_omissao <- function(presencas, limiar) {
  stopifnot(length(presencas) > 0L, all(is.finite(presencas)),
            length(limiar) == 1L, is.finite(limiar))
  mean(presencas < limiar)
}
