# Cadeias de entrada e execução

| Capítulos | Sequência e dependências transitivas | Verificação nesta revisão |
|:--|:--|:--|
| 4 | `preparar_cap04.R` → respostas GBIF, ZIP WorldClim 2.1 10′ → CSV e quatro GeoTIFFs → Wallace 2.2.1. O ambiente de interface e os resultados arquivados têm protocolos próprios. | Roteiro condicionado à rede e às licenças. A prova lê os produtos versionados. |
| 6–8 | `consultar_cap06.R` → GBIF/rgbif e `respostas.rds` → `limpar_cap07.R`/CoordinateCleaner → `retidos.csv` → `praticar_cap08.R`. O raster BIO1 é opcional no diagnóstico. | Consulta nova autorizada em outro ambiente. |
| 9–16 | `ambiente_v05.R`, terra e sf → dados de exemplo fictício ou CSV autorizado e rasters WorldClim → `execucao.rds` e grade. | 9–14 executados em cópia sem dados privados na primeira rodada. |
| 17–20 | `modelagem_v06.R` → `execucao.rds`, grade e tabelas da etapa anterior → maxnet, ou JAR/JDK para a interface Java. | R executado na primeira rodada em cópia sem dados privados. |
| 21–26 | `avaliacao_v07.R` → terra, ENMeval 2.0.6 e maxnet → simulação, ajuste e reserva. | Executado na primeira rodada em cópia sem dados privados. |
| 31, triângulo fictício | `percurso-r/capitulos/31-novidade-paleoclimatica.qmd` → `paleoclima_v08.R`, `funcoes_didaticas.R`, terra, sf e maxnet. Execute o bloco do triângulo a partir de `percurso-r/`. | Retorna as classes 0, 1 e 2. Os dados estão no próprio bloco. |
| 29–34 | `paleoclima_v08.R` → `avaliacao_v07.R`, terra e digest → ZIPs mensais, manifestos, máscara, `caso.rds`, `modelo-treino-283.rds` e rasters previstos. Consulte o protocolo v0.8 para versões e recortes. | Alternativa independente em R padrão. Fluxo histórico condicionado aos insumos originais. |
| 35–40 | Exercício com cinco células em R padrão. A reprodução científica lê também o pacote contemporâneo, 27 campos WorldClim CMIP6 e o manifesto congelado. | Exercício autocontido. A transferência real depende de insumos autorizados. |
| 41, 43, 45 e apêndices | Tabelas de resultados versionadas para as leituras. Repetir os ajustes históricos tem outras dependências, descritas nos protocolos. | Leitura executada na primeira rodada sem RDS privado. |
| 42, 44 | `fechamento_v09.R` → `revisao_v09.R` → `avaliacao_v07.R`, sf, terra, maxnet, jsonlite e digest → JSON GBIF, manifestos, camadas WorldClim, RESOLVE, HydroRIVERS e Natural Earth. O fechamento parte de `hoazin.declarada.rds`. As práticas históricas leem `rupicola.ampliada.rds` ou `hoazin.equador.rds`. | Alternativa independente em R padrão. Dados históricos sujeitos a acesso e licença. |

Os nomes completos dos insumos históricos e a atribuição por provedor constam dos protocolos do livro. Compare os hashes após a obtenção quando a versão original estiver disponível. Uma paginação nova do GBIF pode exigir ajuste dos predicados e tem manifesto próprio.
