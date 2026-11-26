library(ggplot2)
library(patchwork)
library(maxnet)
library(sf)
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
local <- ".trabalho-local/caso-v071"
paises <- st_read(file.path(local, "ne_50m_admin_0_countries"), quiet = TRUE)
paises <- paises[paises$CONTINENT == "South America" | paises$ADMIN == "France", ]
rios <- st_read(file.path(local, "ne_50m_rivers_lake_centerlines"), quiet = TRUE)
rio_nomes <- "Amazon|Madeira|Negro|Orinoco|Tapaj|Xingu|Solim|Ucayali|Mara"
rios <- rios[grepl(rio_nomes, rios$name, ignore.case = TRUE), ]
stopifnot(nrow(paises) > 10L, nrow(rios) > 3L)
xlim <- range(g$x) + c(-2, 2)
ylim <- range(g$y) + c(-1, 1)
mapa <- function() {
  list(geom_sf(data = paises, inherit.aes = FALSE, fill = NA, colour = "#53565A", linewidth = .24),
       geom_sf(data = rios, inherit.aes = FALSE, color = "#c7ebff", linewidth = .22),
       geom_sf(data = st_as_sf(caso$dominio), inherit.aes = FALSE, fill = NA,
               color = "#313131", linewidth = .28, linetype = 2),
       coord_sf(crs = st_crs(4326), default_crs = st_crs(4326), xlim = xlim, ylim = ylim, expand = FALSE),
       labs(x = NULL, y = NULL), tema, theme(panel.grid = element_blank()))
}
mapa_base <- function() {
  ggplot() + geom_sf(data = paises, fill = "#ede9df", color = NA)
}
localizador <- ggplot() +
  geom_sf(data = paises, fill = "#ede9df", color = "#666666", linewidth = .19) +
  annotate("rect", xmin = xlim[1], xmax = xlim[2], ymin = ylim[1], ymax = ylim[2],
           fill = NA, color = "#9f390f", linewidth = .65) +
  coord_sf(xlim = c(-84, -32), ylim = c(-57, 14), expand = FALSE) +
  theme_void(base_size = 11) + labs(title = "América do Sul") +
  theme(plot.title = element_text(size = 10, hjust = .5))
salvar <- function(figura, indice) {
  arquivo <- sprintf("figuras/graficos/caso-v071-fig%d.png", indice)
  ggsave(arquivo, figura + plot_annotation(tag_levels = "A"),
         width = 10, height = 7, units = "in", dpi = 300, bg = "white")
}

# Localidades agregadas a 2° para comunicação e proteção dos registros de origem.
agregado <- aggregate(list(n = rep(1, nrow(p))),
                       list(x = floor(p$x / 2) * 2 + 1, y = floor(p$y / 2) * 2 + 1), sum)
suprimidas <- agregado[agregado$n < 3L, ]
write.csv(data.frame(quadrículas = nrow(suprimidas), presenças = sum(suprimidas$n)),
          "resultados/caso-v071/supressao-figura.csv", row.names = FALSE, fileEncoding = "UTF-8")
agregado <- agregado[agregado$n >= 3L, ]
cols <- c("#0072B2", "#E69F00", "#009E73", "#CC79A7")
fig1a <- mapa_base() +
  geom_raster(data = g, aes(x, y, fill = factor(bloco))) +
  mapa() +
  geom_point(data = agregado, aes(x, y, size = n), shape = 21, fill = "white", color = "black") +
  scale_fill_manual("Bloco", values = cols, guide = guide_legend(nrow = 1)) +
  scale_size_area("Presenças por 2°", max_size = 5, breaks = c(3, 9, 15), guide = guide_legend(nrow = 1)) +
  labs(title = "Registros agregados e blocos espaciais") + theme(legend.position = "bottom")
cont <- read.csv("dados/metadados/cap04-revisao-contagens.csv", fileEncoding = "UTF-8")
etapas <- c("Registros brutos", "Chave exata", "Após filtros", "Coordenadas distintas", "Células climáticas")
fluxo <- data.frame(etapa = factor(etapas, levels = rev(etapas)),
                    n = c(cont$antes[1], cont$depois[c(1, 5, 8, 10)]))
stopifnot(tail(fluxo$n, 1) == nrow(p))
fig1b <- ggplot(fluxo, aes(n, etapa)) +
  geom_col(fill = "#0072B2", width = .6) +
  geom_text(aes(label = n), hjust = -.2) +
  scale_x_continuous(expand = expansion(mult = c(0, .15))) + tema +
  labs(x = "Registros, coordenadas únicas ou células", y = NULL, title = "Da consulta às células climáticas")
salvar(wrap_plots(fig1a, localizador, widths = c(3, 1)) / fig1b +
         plot_layout(heights = c(2.1, 1)), 1)

fig2a <- mapa_base() + geom_raster(data = g, aes(x, y, fill = adequabilidade)) +
  scale_fill_viridis_c("cloglog", limits = c(0, 1)) +
  mapa() + labs(title = "Adequabilidade no domínio principal") + theme(legend.position = "bottom")
curvas <- do.call(rbind, lapply(caso$pred, function(v) {
  perfil <- as.data.frame(lapply(b[caso$pred], function(z) rep(median(z), 101)))
  limites <- quantile(rbind(p[caso$pred], b[caso$pred])[[v]], c(.05, .95))
  perfil[[v]] <- seq(limites[1], limites[2], length.out = 101)
  data.frame(variavel = if (v == "bio12") "Precipitação anual (mm)" else "Sazonalidade da chuva (CV, %)",
             valor = perfil[[v]], resposta = prever_v07(caso$modelo, perfil))
}))
fig2b <- ggplot(curvas, aes(valor, resposta)) + geom_line(color = "#0072B2", linewidth = .9) +
  geom_rug(data = curvas[!duplicated(curvas$variavel) | !duplicated(curvas$variavel, fromLast = TRUE), ],
           sides = "b", length = grid::unit(5, "pt"), color = "#0072B2") +
  facet_wrap(~variavel, scales = "free_x") + coord_cartesian(ylim = c(0, 1)) + tema +
  labs(x = NULL, y = "cloglog", title = "Respostas condicionais entre P5 e P95")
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
salvar((fig2a | (fig2b / fig2c)) + plot_layout(widths = c(1, 1.15)), 2)

selecao <- caso$met$tune.args[caso$met$selecionado]
met <- caso$blocos[caso$blocos$tune.args == selecao, ]
metricas <- rbind(data.frame(bloco = met$fold, metrica = "AUC", valor = met$auc.val),
                  data.frame(bloco = met$fold, metrica = "Omissão P10", valor = met$or.10p))
fig3a <- ggplot(metricas, aes(factor(bloco), valor, shape = metrica, color = metrica)) +
  geom_hline(yintercept = .5, color = "#0072B2", linetype = "dashed", linewidth = .32) +
  geom_hline(yintercept = .10, color = "#B94700", linetype = "dotted", linewidth = .43) +
  geom_point(size = 3) + scale_color_manual(values = c("#0072B2", "#B94700")) +
  coord_cartesian(ylim = c(0, 1)) + tema +
  scale_x_discrete(labels = paste0(1:4, "\n(n = ", tabulate(p$bloco, 4), ")")) +
  labs(x = "Bloco retido", y = "Métrica", color = NULL, shape = NULL,
       title = "Avaliação espacial interna", subtitle = "Referências: AUC 0,50 (tracejada) · omissão 0,10 (pontilhada)")
fig3b <- mapa_base() + geom_raster(data = g, aes(x, y, fill = diferenca)) +
  scale_fill_viridis_c("|Δ cloglog|", option = "C", limits = c(0, max(g$diferenca))) +
  mapa() + labs(title = "Diferença contínua") + theme(legend.position = "bottom")
fig3c <- mapa_base() + geom_raster(data = g, aes(x, y, fill = ifelse(discorda, "Sim", "Não"))) +
  scale_fill_manual("Discordância", values = c("Não" = "#dddddd", "Sim" = "#762A83")) +
  mapa() + labs(title = "Discordância de classificação P10") + theme(legend.position = "bottom")
salvar(fig3a / (fig3b | fig3c), 3)
ggsave("figuras/graficos/caso-v071-metricas.svg", fig3a, width = 8, height = 3,
       units = "in", bg = "white", device = grDevices::svg)
writeLines(trimws(capture.output(sessionInfo()), which = "right"), "resultados/caso-v071/sessao-figuras.txt")
