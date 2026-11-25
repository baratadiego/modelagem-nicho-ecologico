# Insumos fictícios para testar regras e paginação sem consultar a rede.
source("scripts/R/consultar_cap06.R")
intervalo <- anos_cap06("2019", "2021")
stopifnot(identical(intervalo, "2019,2021"),
          inherits(try(anos_cap06("2021", "2019"), silent = TRUE), "try-error"),
          inherits(try(anos_cap06("20", "2021"), silent = TRUE), "try-error"))
deslocamentos <- integer()
pagina_ficticia <- function(start, year, limit, ...) {
  stopifnot(year == intervalo, limit == 30L)
  deslocamentos <<- c(deslocamentos, start)
  list(meta = list(endOfRecords = FALSE), data = data.frame(key = start + 1L))
}
stopifnot(consultar_cap06(intervalo, pagina_ficticia)$truncada,
          identical(deslocamentos, c(0L, 30L)),
          !consultar_cap06(intervalo, function(...) list(meta = list(endOfRecords = TRUE)))$truncada,
          !consultar_cap06(intervalo, function(start, ...) {
            list(meta = list(endOfRecords = start == 30L))
          })$truncada)

insumo <- data.frame(
  key = 101:107, scientificName = "Ramphastos tucanus",
  taxonKey = c(2478774, 2478774, 2478774, 2478774, 2478774, 123, 2478774),
  decimalLongitude = c(-47.8825, -47.8825, -63.15, 0, -60, -58, -20),
  decimalLatitude = c(-15.7942, -15.7942, -4.41, 0, -3.3, -9, -16),
  year = 2020, coordinateUncertaintyInMeters = c(NA, 15, NA, 40, 6000, 40, 100),
  datasetKey = "conjunto-ficticio", license = "CC0"
)
rscript <- file.path(R.home("bin"), "Rscript")
executar <- function(dados, sufixo) {
  arquivo <- tempfile("fixture-cap07-", fileext = ".rds")
  saveRDS(list(filtros = list(year = intervalo, taxonKey = 2478774L),
               paginas = list(list(data = dados))), arquivo)
  id <- paste0(basename(tools::file_path_sans_ext(arquivo)), "-", sufixo)
  hash <- tools::sha256sum(arquivo)
  log <- system2(rscript, c("scripts/R/limpar_cap07.R", shQuote(arquivo), id),
                 stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(log, "status"))) stop(paste(log, collapse = "\n"))
  stopifnot(identical(hash, tools::sha256sum(arquivo)))
  pasta <- file.path("dados/brutos", paste0("cap07-", id))
  list(auditoria = read.csv(file.path(pasta, "auditoria.csv")),
       retidos = read.csv(file.path(pasta, "retidos.csv")), log = log)
}
saida <- executar(insumo, "misturada")
a <- saida$auditoria
stopifnot(identical(saida$retidos$id, c(102L, 107L, 103L)),
          identical(saida$retidos$alerta_geo, c(TRUE, FALSE, FALSE)),
          is.na(saida$retidos$erro_m[saida$retidos$id == 103]),
          identical(a$f_duplicata[1:3], c(FALSE, TRUE, TRUE)),
          identical(a$f_coordenadas[4], FALSE), is.na(a$f_taxonomia[4]),
          identical(a$f_incerteza[5], FALSE), identical(a$f_taxonomia[6], FALSE),
          identical(a$datasetKey[2], "conjunto-ficticio"),
          any(grepl("fora deste painel", saida$log, fixed = TRUE)))
vazia <- executar(insumo[4, ], "sem-retidos")
stopifnot(nrow(vazia$retidos) == 0L,
          any(grepl("Nenhuma posição foi retida", vazia$log, fixed = TRUE)))
cat("Paginação fictícia e auditoria do Capítulo 7 verificadas.\n")
