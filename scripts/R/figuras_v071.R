library(ggplot2)
library(patchwork)
library(maxnet)
source("scripts/R/avaliacao_v07.R")
caso <- readRDS(".trabalho-local/caso-v071/caso.rds")
g <- caso$g
p <- caso$p
b <- caso$b
tema <- theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 11),
        legend.key.height = grid::unit(.4, "cm"),
        panel.spacing.x = grid::unit(12, "mm"),
        panel.grid.minor = element_blank())
mapa <- function() {
  list(coord_quickmap(expand = FALSE), labs(x = "Longitude (°)", y = "Latitude (°)"),
       tema, theme(panel.grid = element_blank()))
}
salvar <- function(figura, indice) {
  arquivo <- sprintf("figuras/graficos/caso-v071-fig%d.png", indice)
  ggsave(arquivo, figura + plot_annotation(tag_levels = "A"),
         width = 10, height = 7, units = "in", dpi = 300, bg = "white")
}

# Localidades agregadas a 2° para comunicação e proteção dos registros de origem.
agregado <- aggregate(list(n = rep(1, nrow(p))),
                       list(x = floor(p$x / 2) * 2 + 1, y = floor(p$y / 2) * 2 + 1), sum)
agregado <- agregado[agregado$n >= 3L, ]
cols <- c("#0072B2", "#E69F00", "#009E73", "#CC79A7")
fig1a <- ggplot(g, aes(x, y)) +
  geom_raster(aes(fill = factor(bloco))) +
  geom_point(data = agregado, aes(size = n), shape = 21, fill = "white", color = "black") +
  scale_fill_manual("Bloco", values = cols) +
  scale_size_area("Presenças por 2°", max_size = 6) +
  mapa() + labs(title = "Domínio principal e blocos de avaliação")
cont <- read.csv("resultados/caso-v071/contagens.csv")
fluxo <- data.frame(etapa = factor(c("Coordenadas distintas", "Clima completo", "Uma por célula"),
                                   levels = rev(c("Coordenadas distintas", "Clima completo", "Uma por célula"))),
                    n = cont$n)
fig1b <- ggplot(fluxo, aes(n, etapa)) +
  geom_col(fill = "#0072B2", width = .6) +
  geom_text(aes(label = n), hjust = -.2) +
  scale_x_continuous(expand = expansion(mult = c(0, .15))) + tema +
  labs(x = "Registros ou células", y = NULL, title = "Tratamento na resolução climática")
salvar(fig1a / fig1b + plot_layout(heights = c(2, 1)), 1)

fig2a <- ggplot(g, aes(x, y, fill = adequabilidade)) + geom_raster() +
  scale_fill_viridis_c("cloglog", limits = c(0, 1)) +
  mapa() + labs(title = "Adequabilidade no domínio principal")
curvas <- do.call(rbind, lapply(caso$pred, function(v) {
  perfil <- as.data.frame(lapply(b[caso$pred], function(z) rep(median(z), 101)))
  limites <- quantile(rbind(p[caso$pred], b[caso$pred])[[v]], c(.05, .95))
  perfil[[v]] <- seq(limites[1], limites[2], length.out = 101)
  data.frame(variavel = if (v == "bio12") "Precipitação anual (mm)" else "Sazonalidade da chuva (CV, %)",
             valor = perfil[[v]], resposta = prever_v07(caso$modelo, perfil))
}))
fig2b <- ggplot(curvas, aes(valor, resposta)) + geom_line(color = "#0072B2", linewidth = .9) +
  facet_wrap(~variavel, scales = "free_x") + coord_cartesian(ylim = c(0, 1)) + tema +
  labs(x = NULL, y = "cloglog", title = "Respostas condicionais à mediana da outra variável")
ambiental <- rbind(transform(p, grupo = "Presenças"), transform(b, grupo = "Background"))
ambiental <- do.call(rbind, lapply(c("bio12", "bio15"), function(v) {
  w <- if (v == "bio12") 250 else 10
  tab <- as.data.frame(table(grupo = ambiental$grupo, faixa = floor(ambiental[[v]] / w)))
  tab$valor <- (as.numeric(as.character(tab$faixa)) + .5) * w
  tab$proporcao <- tab$Freq / ave(tab$Freq, tab$grupo, FUN = sum)
  tab$variavel <- if (v == "bio12") "Precipitação anual (mm)" else "Sazonalidade da chuva (CV, %)"
  tab
}))
fig2c <- ggplot(ambiental, aes(valor, proporcao, color = grupo, linetype = grupo)) +
  geom_line(linewidth = .7) + facet_wrap(~variavel, scales = "free_x") +
  scale_color_manual(values = c("#555555", "#0072B2")) +
  scale_y_continuous(labels = scales::label_percent()) + tema +
  labs(x = NULL, y = "Frequência relativa", color = NULL, linetype = NULL, title = "Ambiente amostrado e disponível")
salvar(fig2a / fig2b / fig2c + plot_layout(heights = c(1.4, 1, 1)), 2)

selecao <- caso$met$tune.args[caso$met$selecionado]
met <- caso$blocos[caso$blocos$tune.args == selecao, ]
metricas <- rbind(data.frame(bloco = met$fold, metrica = "AUC", valor = met$auc.val),
                  data.frame(bloco = met$fold, metrica = "Omissão P10", valor = met$or.10p))
fig3a <- ggplot(metricas, aes(factor(bloco), valor, shape = metrica, color = metrica)) +
  geom_point(size = 3) + scale_color_manual(values = c("#0072B2", "#B94700")) +
  coord_cartesian(ylim = c(0, 1)) + tema +
  labs(x = "Bloco retido", y = "Métrica", color = NULL, shape = NULL, title = "Avaliação espacial interna")
fig3b <- ggplot(g, aes(x, y, fill = diferenca)) + geom_raster() +
  scale_fill_viridis_c("|Δ cloglog|", option = "C", limits = c(0, max(g$diferenca))) +
  mapa() + labs(title = "Sensibilidade contínua à ampliação de M")
fig3c <- ggplot(g, aes(x, y, fill = ifelse(discorda, "Sim", "Não"))) + geom_raster() +
  scale_fill_manual("Discordância", values = c("Não" = "#dddddd", "Sim" = "#762A83")) +
  mapa() + labs(title = "Discordância entre os limiares P10")
salvar(fig3a / (fig3b | fig3c), 3)
writeLines(trimws(capture.output(sessionInfo()), which = "right"), "resultados/caso-v071/sessao-figuras.txt")
