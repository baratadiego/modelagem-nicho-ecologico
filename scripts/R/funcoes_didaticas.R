# Interfaces de leitura para os exemplos. Execute a partir da raiz do projeto.
source("scripts/R/avaliacao_v07.R", local = TRUE)

# Escores finitos de presença e fundo na mesma escala. Retorna um número em
# [0,1], com meio ponto por empate, ou NA quando não há contraste calculável.
auc_pb <- function(presencas, fundo) auc_v07(presencas, fundo)
# logver é a log-verossimilhança, n o tamanho amostral e k a complexidade.
# Retorna NA quando n <= k + 1.
calcular_aicc <- function(logver, n, k) aicc_v07(logver, n, k)
# Vetor finito de presenças de treino. Retorna Minimo e P10 na escala de entrada.
calcular_limiares <- function(treino) limiares_v07(treino)
# Modelo maxnet já ajustado e tabela compatível com os preditores do treino.
# Retorna escores cloglog com clamping na ordem das linhas.
prever_adequabilidade <- function(modelo, dados) prever_v07(modelo, dados)

# Usada no percurso temporal após carregar scripts/R/paleoclima_v08.R.
# Matrizes de chuva mensal em mm com células e meses na mesma ordem.
# Retorna matriz harmonizada, com NA nas linhas sem referência válida.
harmonizar_precipitacao <- function(passado, referencia, atual) {
  delta_v08(passado, referencia, atual)
}

# Escores de presença no teste e limiar escalar do treino na mesma escala.
# Retorna a proporção estritamente abaixo do limiar.
calcular_omissao <- function(presencas, limiar) {
  stopifnot(length(presencas) > 0L, all(is.finite(presencas)),
            length(limiar) == 1L, is.finite(limiar))
  mean(presencas < limiar)
}
