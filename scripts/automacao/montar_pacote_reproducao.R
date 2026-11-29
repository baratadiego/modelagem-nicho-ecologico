# Monta o pacote de reprodução dos capítulos que dependem de produtos locais.
# Inclui apenas arquivos com condicao "autoral", ou com autorizado = "sim" no
# manifesto. Arquivos "fonte_externa" nunca entram: o leitor os obtém na fonte.
# Uso: Rscript scripts/automacao/montar_pacote_reproducao.R [origem] [destino]
montar_pacote <- function(origem = ".trabalho-local",
                          destino = file.path(tempdir(), "pacote-reproducao"),
                          manifesto = "dados/metadados/pacote-reproducao.csv",
                          compactar = TRUE) {
  m <- read.csv(manifesto, colClasses = "character", encoding = "UTF-8")
  stopifnot(all(c("arquivo", "condicao", "autorizado") %in% names(m)),
            all(m$condicao %in% c("autoral", "derivado_worldclim", "fonte_externa")),
            all(m$autorizado %in% c("sim", "nao")), !anyDuplicated(m$arquivo))
  m$incluir <- m$condicao != "fonte_externa" &
    (m$condicao == "autoral" | m$autorizado == "sim")
  sel <- m[m$incluir, , drop = FALSE]
  falta <- sel$arquivo[!file.exists(file.path(origem, sel$arquivo))]
  if (length(falta)) stop("Arquivos ausentes em ", origem, ": ",
                          paste(falta, collapse = ", "), call. = FALSE)
  if (dir.exists(destino) && length(list.files(destino, recursive = TRUE))) {
    stop("O destino já contém arquivos: ", destino, call. = FALSE)
  }
  dir.create(destino, recursive = TRUE, showWarnings = FALSE)
  for (a in sel$arquivo) {
    dir.create(dirname(file.path(destino, a)), recursive = TRUE, showWarnings = FALSE)
    stopifnot(file.copy(file.path(origem, a), file.path(destino, a), copy.date = TRUE))
  }
  sha <- vapply(file.path(destino, sel$arquivo), digest::digest, character(1),
                algo = "sha256", file = TRUE)
  writeLines(paste0(sha, "  ", sel$arquivo), file.path(destino, "SHA256SUMS"))
  ausentes <- m[!m$incluir, c("arquivo", "condicao", "como_obter")]
  write.csv(m[, setdiff(names(m), "incluir")], file.path(destino, "manifesto.csv"),
            row.names = FALSE, fileEncoding = "UTF-8")
  writeLines(c(
    "# Pacote de reprodução: Modelagem de Nicho Ecológico e Distribuição de Espécies",
    "",
    "Extraia este pacote e defina V08_CASO, V08_LOCAL, V08_CACHE e V09_REVISAO_LOCAL",
    "apontando para as subpastas correspondentes, ou copie-as para .trabalho-local/.",
    "Confira os arquivos com SHA256SUMS. A lista completa e a condição de cada",
    "arquivo estão em manifesto.csv.",
    "",
    "## Arquivos que não acompanham o pacote",
    "",
    paste0("- `", ausentes$arquivo, "` (", ausentes$condicao, "): ", ausentes$como_obter)
  ), file.path(destino, "LEIAME.md"), useBytes = TRUE)
  zip <- NA_character_
  if (compactar && length(sel$arquivo)) {
    zip <- paste0(normalizePath(destino), ".zip")
    zip::zip(zip, files = list.files(destino, recursive = TRUE), root = destino)
  }
  invisible(list(incluidos = sel$arquivo, excluidos = ausentes$arquivo,
                 sha256 = unname(sha), zip = zip))
}

if (sys.nframe() == 0L) {
  a <- commandArgs(trailingOnly = TRUE)
  r <- do.call(montar_pacote, as.list(c(origem = a[1], destino = a[2])[!is.na(a[1:2])]))
  cat("Incluídos:", length(r$incluidos), "| Fora do pacote:", length(r$excluidos), "\n")
  if (!is.na(r$zip)) cat("Pacote:", r$zip, "\n")
}
