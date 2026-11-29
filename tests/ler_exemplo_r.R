# Marcadores ficam imediatamente antes das cercas R estáticas no manuscrito.
ler_exemplo_r <- function(arquivo, id) {
  linhas <- readLines(arquivo, encoding = "UTF-8", warn = FALSE)
  marcador <- paste0("<!-- exemplo-r: ", id, " -->")
  pos <- which(trimws(linhas, whitespace = "[ \t\r\n]") == marcador)
  if (length(pos) != 1L) {
    stop("Esperava um marcador único para ", id, " em ", arquivo,
         ". Correspondências: ", length(pos), call. = FALSE)
  }
  inicio <- pos + 1L
  if (inicio > length(linhas) || linhas[inicio] != "```r") {
    stop("O marcador ", id, " deve preceder uma cerca R.", call. = FALSE)
  }
  fim <- which(seq_along(linhas) > inicio & linhas == "```")
  if (!length(fim) || fim[1] == inicio + 1L) {
    stop("O bloco R ", id, " está vazio ou sem fechamento.", call. = FALSE)
  }
  parse(text = linhas[seq.int(inicio + 1L, fim[1] - 1L)], encoding = "UTF-8")
}
