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

# Preditor linear mais a entropia, na escala usada para projeção.
# Retorna o escore na escala cloglog, preservando posições e nomes.
transformar_cloglog <- function(eta_com_entropia) -expm1(-exp(eta_com_entropia))

source("scripts/R/futuro_v010.R", local = TRUE)
# Vetores alinhados de escores e corte comum. Classes: 0 abaixo, 1 ganho,
# 2 perda, 3 acima em ambos; NA indica ausência de comparação.
classificar_transicoes <- function(presente, futuro, limiar) {
  transicao_futura(presente, futuro, limiar)
}
# km2 contém a área de cada célula. dominio é um vetor lógico opcional.
# Retorna uma linha em km² com cobertura, classes e saldo.
resumir_areas_transicao <- function(presente, futuro, limiar, km2,
                                   dominio = rep(TRUE, length(km2))) {
  areas_futuras(presente, futuro, limiar, km2, dominio)
}

# Escores e corte na mesma escala. Classes: 0 abaixo, 1 no corte ou acima, NA sem escore.
classificar_adequabilidade <- function(escores, limiar) {
  stopifnot(is.numeric(escores), is.numeric(limiar),
            length(limiar) == 1L, is.finite(limiar))
  ifelse(escores >= limiar, 1L, 0L)
}

# Tabelas finitas com bio12 e bio15. O treino deve definir uma envoltória
# com área positiva. Requer paleoclima_v08.R. Retorna indicadores e classe por linha.
diagnosticar_novidade <- function(treino, alvo) {
  preditores <- c("bio12", "bio15")
  novidade_v08(treino[preditores], alvo[preditores])
}

# Grade da simulação do capítulo 20 e índices das células com todos os preditores.
# Retorna uma lista com Total, Interno (até 54° O) e Reservado (a partir de 53° O).
# Os limites são os do desenho pré-fixado; a faixa intermediária fica fora das regiões.
separar_regioes_simulacao <- function(grade, validas) regioes_v07(grade, validas)

# Matriz de chuva mensal em mm, com 12 colunas na ordem dos meses.
# Retorna bio12 (soma anual) e bio15 (coeficiente de variação em %).
# divisor = 11 usa o desvio padrão amostral; acrescimo = 1 soma 1 mm à média
# mensal no denominador, convenção auditada no capítulo de harmonização.
calcular_bio12_bio15 <- function(mensal, divisor = 11, acrescimo = 1) {
  bio_v08(mensal, divisor, acrescimo)
}

# Recorte de demonstração com campos mensais locais. Requer paleoclima_v08.R e
# os produtos indicados por V08_LOCAL e V08_CACHE. Retorna grade, paleo,
# legado e moderno, com células e meses na mesma ordem.
ler_recorte_mensal <- function(cenario = "cc-lgm", limites = terra::ext(-62, -60, -4, -2)) {
  exemplo_mensal_v08(cenario, limites)
}
