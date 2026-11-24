if (!requireNamespace("wallace", quietly = TRUE)) {
  stop("Wallace não está disponível. Execute renv::restore() e configure JAVA_HOME.")
}
porta <- as.integer(Sys.getenv("WALLACE_PORT", "3838"))
if (is.na(porta) || porta < 1024L || porta > 65535L) stop("WALLACE_PORT inválida.")
options(shiny.host = "127.0.0.1")
semente <- Sys.getenv("WALLACE_SEED")
if (nzchar(semente)) set.seed(as.integer(semente))
cat("Wallace ", as.character(utils::packageVersion("wallace")), "\n", sep = "")
wallace::run_wallace(launch.browser = FALSE, port = porta)
