source("scripts/R/revisao_v09.R")

cartografia_v09 <- function() {
  arquivo <- ".trabalho-local/caso-v071/ne_50m_admin_0_countries.zip"
  ref <- read.table("dados/metadados/caso-v071-cartografia.sha256",stringsAsFactors=FALSE)
  verificar_sha_v09(arquivo,ref$V1[match(basename(arquivo),ref$V2)])
  shp <- grep("[.]shp$",unzip(arquivo,list=TRUE)$Name,value=TRUE)
  st_read(paste0("/vsizip/",normalizePath(arquivo,winslash="/"),"/",shp),quiet=TRUE)
}

fechar_v09 <- function() {
  local <- ".trabalho-local/casos-v09-revisao"
  verificar_insumos_v09(local)
  o <- readRDS(file.path(local,"hoazin.declarada.rds"))
  pais <- cartografia_v09()
  crs <- "+proj=laea +lat_0=-2 +lon_0=-76 +datum=WGS84 +units=m"
  ec <- st_make_valid(st_transform(pais[pais$ADM0_A3=="ECU",],crs))
  stopifnot(nrow(ec)==1L)
  grade <- o$grade
  # Use o suporte da célula, inclusive na fronteira. Coordenadas consultadas
  # dentro do país podem ocupar uma célula cujo centro esteja no país vizinho.
  h <- 1/12
  quadrados <- Map(function(x,y) st_polygon(list(cbind(
    x+c(-h,h,h,-h,-h),y+c(-h,-h,h,h,-h)))), grade$x,grade$y)
  celulas <- st_transform(st_sfc(quadrados,crs=4326),crs)
  grade$base <- grade$base & lengths(st_intersects(celulas,ec))>0L
  stopifnot(all(o$p$cell %in% grade$cell[grade$base]))
  vars <- list(Clima=c("bio12","bio15"),Fluvial=c("bio12","bio15","rio"))
  sementes <- sort(unique(o$analise$metricas$semente))
  faixa <- data.frame(bloco=1:4,presencas=tabulate(o$p$bloco,4),
    celulas_regional=tabulate(grade$bloco[o$grade$base],4),
    celulas_equador=tabulate(grade$bloco[grade$base],4))
  # Use até o tamanho histórico de cinco células por conjunto e faixa.
  faixa$fundo_por_conjunto <- pmin(5L,(faixa$celulas_equador-faixa$presencas) %/% 2L)
  r <- comparar_v09(o$p,grade,vars,sementes,"variaveis",guardar_particoes=TRUE,
                    n_por_faixa=faixa$fundo_por_conjunto)
  controle <- comparar_v09(o$p,o$grade,vars,sementes,"variaveis",guardar_particoes=TRUE,
                           n_por_faixa=faixa$fundo_por_conjunto)
  write.csv(faixa,"resultados/revisao-v09/hoazin-equador-faixas.csv",row.names=FALSE)
  write.csv(r$metricas,"resultados/revisao-v09/hoazin-equador-avaliacao.csv",row.names=FALSE)
  write.csv(controle$metricas,"resultados/revisao-v09/hoazin-regional-pareado-avaliacao.csv",row.names=FALSE)
  saveRDS(list(grade=grade,p=o$p,m=o$m,analise=r,controle=controle),
          file.path(local,"hoazin.equador.rds"))
}

if (sys.nframe()==0L) fechar_v09()
