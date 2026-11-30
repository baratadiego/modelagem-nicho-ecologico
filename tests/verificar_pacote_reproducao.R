# Confere as regras de seleção do pacote com arquivos fictícios.
source("scripts/automacao/montar_pacote_reproducao.R")
m <- read.csv("dados/metadados/pacote-reproducao.csv", colClasses = "character")
stopifnot(nrow(m) >= 8, !anyDuplicated(m$arquivo), all(m$autorizado %in% c("sim", "nao")))
capitulos <- unlist(strsplit(gsub(" ", "", m$capitulos), ","))
stopifnot(all(as.integer(capitulos) %in% 1:40))

base <- tempfile("pacote-")
origem <- file.path(base, "origem")
for (a in m$arquivo) {
  dir.create(dirname(file.path(origem, a)), recursive = TRUE, showWarnings = FALSE)
  writeLines(paste("conteúdo fictício de", a), file.path(origem, a))
}

# Sem autorização: entra apenas o material autoral.
r <- montar_pacote(origem, file.path(base, "sem-autorizacao"), compactar = FALSE)
stopifnot(identical(sort(r$incluidos), sort(m$arquivo[m$condicao == "autoral"])),
          !any(grepl("\\.zip$", r$incluidos)))
soma <- readLines(file.path(base, "sem-autorizacao", "SHA256SUMS"))
stopifnot(length(soma) == length(r$incluidos),
          identical(sub("^[0-9a-f]{64}  ", "", soma), r$incluidos))

# Autorizar tudo nunca inclui as fontes externas.
m2 <- m; m2$autorizado <- "sim"
arq <- file.path(base, "manifesto-autorizado.csv")
write.csv(m2, arq, row.names = FALSE)
r2 <- montar_pacote(origem, file.path(base, "autorizado"), manifesto = arq)
stopifnot(identical(sort(r2$incluidos), sort(m$arquivo[m$condicao != "fonte_externa"])),
          file.exists(r2$zip), all(m$arquivo[m$condicao == "fonte_externa"] %in% r2$excluidos))

# Arquivo ausente e destino ocupado interrompem a montagem.
invisible(file.remove(file.path(origem, m2$arquivo[m2$condicao == "autoral"][1])))
stopifnot(inherits(try(montar_pacote(origem, file.path(base, "falta"), manifesto = arq),
                       silent = TRUE), "try-error"),
          inherits(try(montar_pacote(origem, file.path(base, "autorizado"), manifesto = arq),
                       silent = TRUE), "try-error"))
cat("Regras do pacote de reprodução conferidas.\n")
