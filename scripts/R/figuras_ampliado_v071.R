library(ggplot2)
library(patchwork)
library(sf)
library(maxnet)
source("scripts/R/avaliacao_v07.R")
local <- Sys.getenv("V071_AMPLIADO_LOCAL", ".trabalho-local/caso-ampliado-v071")
carto <- Sys.getenv("V071_ARQUIVO", ".trabalho-local/caso-v071")
dest <- Sys.getenv("V071_AMPLIADO_FIGURAS", "figuras/graficos")
o <- readRDS(file.path(local, "caso.rds"))
g <- o$g
paises <- st_read(file.path(carto, "ne_50m_admin_0_countries"), quiet = TRUE)
rios <- st_read(file.path(carto, "ne_50m_rivers_lake_centerlines"), quiet = TRUE)
paises <- paises[paises$CONTINENT == "South America" | paises$ADMIN == "France", ]
rios <- rios[grepl("Amazon|Madeira|Negro|Orinoco|Tapaj|Xingu|Solim|Ucayali|Mara", rios$name, ignore.case = TRUE), ]
xlim <- range(g$lon) + c(-1,1)
ylim <- range(g$lat) + c(-1,1)
tema <- theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 11),
        legend.position = "bottom", panel.grid.minor = element_blank(),
        panel.spacing.x = grid::unit(4, "mm"))
mapa <- function() ggplot() + geom_sf(data = paises, fill = "#efece4", color = NA)
base_geo <- function() list(
  geom_sf(data = paises, fill = NA, colour = "#58616b", linewidth = .24),
  geom_sf(data = rios, color = "#c4eaff", linewidth = .22),
  geom_sf(data = st_as_sf(o$M), fill = NA, colour = "#333333", linewidth = .29, linetype = 2),
  coord_sf(crs = st_crs(4326), default_crs = st_crs(4326), xlim = xlim, ylim = ylim, expand = FALSE),
  scale_x_continuous(breaks = seq(-80, -50, 10)),
  labs(x = NULL, y = NULL), tema, theme(panel.grid = element_blank()))
guardar <- function(x, i) {
  ggsave(file.path(dest, sprintf("caso-ampliado-v071-fig%d.png", i)),
         x + plot_annotation(tag_levels = "A"), width = 10, height = 7.6, dpi = 300, bg = "white")
}
agregar <- function(x, nome) {
  z <- aggregate(list(n = rep(1L, nrow(x))), list(lon = floor(x$lon/2)*2+1, lat = floor(x$lat/2)*2+1), sum)
  transform(z[z$n >= 3, ], amostra = nome)
}
ag <- rbind(agregar(o$antiga, sprintf("Regional (%d)", nrow(o$antiga))),
            agregar(o$p, sprintf("Ampliada (%d)", nrow(o$p))))
f1a <- mapa() + base_geo() +
  geom_point(data = ag, aes(lon, lat, size = n), color = "#005a8d", alpha = .75) +
  facet_wrap(~ amostra) + scale_size_area("Células por quadrícula de 2°", max_size = 5) +
  labs(title = "Cobertura geográfica no mesmo domínio")
dominio <- transform(g, grupo = ifelse(zona == "Treino", paste("Bloco", bloco), zona))
f1b <- mapa() +
  geom_tile(data = dominio, aes(lon, lat, fill = grupo), width = 1/6, height = 1/6) +
  base_geo() + scale_fill_manual(NULL, values = c("#0072B2","#E69F00","#009E73","#CC79A7","#b6b6b6","#943311"),
                                guide = guide_legend(nrow = 2)) +
  labs(title = "M, blocos internos e setor reservado")
clima <- rbind(transform(o$antiga_cl[o$pred], amostra = sprintf("Regional (%d)", nrow(o$antiga_cl))),
               transform(o$p[o$pred], amostra = sprintf("Ampliada (%d)", nrow(o$p))))
# Só desenhe densidade agregada, sem exibir assinaturas climáticas individuais.
f1c <- ggplot(clima, aes(bio12, bio15, color = amostra, linetype = amostra)) +
  geom_density_2d(bins = 4, linewidth = .6) +
  scale_color_manual(NULL, values = c("#0072B2","#973D00")) +
  labs(x = "Chuva anual (mm)", y = "Sazonalidade (CV, %)", linetype = NULL,
       title = "Densidade de kernel no espaço climático") + tema
guardar(f1a / (f1b | f1c), 1)

continuo <- function(var, titulo, legenda) {
  adequabilidade <- var == "cloglog"
  mapa() + geom_tile(data = g, aes(lon, lat, fill = .data[[var]]), width = 1/6, height = 1/6) +
    base_geo() + scale_fill_viridis_c(legenda,
      limits = if (adequabilidade) c(0, 1) else c(0, max(g[[var]])),
      breaks = if (adequabilidade) c(0, .5, 1) else c(0, .05),
      labels = scales::label_number(accuracy = if (adequabilidade) .1 else .01),
      guide = guide_colorbar(barwidth = grid::unit(40, "mm"))) + labs(title = titulo)
}
f2a <- continuo("cloglog", "Adequabilidade climática", "cloglog")
curvas <- do.call(rbind, lapply(o$pred, function(v) {
  med <- vapply(o$b[o$pred], median, numeric(1))
  a <- as.data.frame(as.list(med))[rep(1, 100), ]
  q <- quantile(rbind(o$b[o$pred], o$treino[o$pred])[[v]], c(.05,.95))
  a[[v]] <- seq(q[1],q[2],length.out=100)
  data.frame(variavel = if (v == "bio12") "Chuva anual (mm)" else "Sazonalidade (CV, %)",
             x = a[[v]], y = prever_v07(o$modelo,a))
}))
f2b <- ggplot(curvas,aes(x,y)) + geom_line(color = "#0072B2", linewidth = .9) +
  facet_wrap(~variavel, scales = "free_x") + coord_cartesian(ylim = c(0,1)) +
  labs(x = NULL, y = "cloglog", title = "Respostas entre P5 e P95") + tema
binario <- function(var,titulo) mapa() +
  geom_tile(data = g, aes(lon, lat, fill = .data[[var]]), width = 1/6, height = 1/6) +
  base_geo() + scale_fill_manual(NULL, values = c(`FALSE` = "#d5d9de", `TRUE` = "#784080"),
                                labels = c("Não", "Sim")) + labs(title = titulo)
fig2 <- (f2a | f2b) / (binario("minimo", "Acima do mínimo de treino") |
                       binario("p10", "Acima do P10 de treino"))
guardar(fig2, 2)
ggsave(file.path(dest, "caso-ampliado-v071-fig2-previa.png"),
       fig2 + plot_annotation(tag_levels = "A"), width = 10, height = 7.6, dpi = 68, bg = "white")

m <- o$blocos[o$blocos$tune.args == o$param$tune.args, ]
d <- rbind(data.frame(bloco = m$fold, medida = "AUC", escore = m$auc.val),
           data.frame(bloco = m$fold, medida = "Omissão P10", escore = m$or.10p))
f3a <- ggplot(d,aes(factor(bloco), escore, shape = medida, color = medida)) +
  geom_hline(yintercept = .5, color = "#0072B2", linetype = 2) +
  geom_hline(yintercept = .10, color = "#973D00", linetype = 3) +
  geom_point(size = 3) + coord_cartesian(ylim = c(0,1)) +
  scale_color_manual(NULL, values = c("#0072B2","#973D00")) +
  labs(x = "Bloco retido", y = NULL, shape = NULL, title = "Avaliação espacial interna") +
  scale_x_discrete(labels = paste0(1:4,"\n(n = ",tabulate(o$treino$bloco,4),")")) + tema
guardar((f3a | continuo("amplitude", "Variação em cinco fundos", "Amplitude cloglog")) /
          (binario("discorda", "Classe P10 muda com M + 100 km") |
             binario("novidade", "Fora do suporte climático conjunto")), 3)
