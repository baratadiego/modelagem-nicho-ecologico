# ODMAP e reprodução do caso ampliado

O [plano de análise](plano-caso-ampliado-v071.md) fixa a pergunta, o conceito taxonômico e as decisões anteriores ao ajuste. A execução usou o instantâneo da busca GBIF sem DOI. O [roteiro DWCA](gbif-v071-download.md) e o predicado estão prontos para solicitação autenticada pelo autor.

## Entradas, licenças e versões

- As páginas JSON são verificadas contra `resultados/caso-v071/gbif-paginas.csv`. O arquivo bruto e a fila individual permanecem locais. Atribuições por conjunto em `resultados/caso-v071/gbif-atribuicoes.csv`; os arquivos agregados do estudo não contêm IDs nem coordenadas de ocorrência.
- Clima WorldClim 2.1, 1970–2000, 10 minutos. Leia as condições para redistribuição, uso acadêmico e figuras. Cartografia Natural Earth 1:50 milhões em domínio público. Ecorregiões RESOLVE 2017 com generalização de 0,02° no serviço utilizado; mantenha os insumos vetoriais locais e confira os manifestos nos metadados. [WorldClim](https://www.worldclim.org/about.html) · [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) · [RESOLVE](https://doi.org/10.1093/biosci/bix014)
- R 4.5.3, ENMeval 2.0.6, maxnet 0.1.4, terra e sf com versões completas em `resultados/caso-ampliado-v071/sessao-r.txt`. MaxEnt 3.4.4 e JDK 17.0.21.1+2. O JAR oficial usado no estudo regional é o mesmo do estudo ampliado.
- Sementes 75201 (fundos de treino), 75202 (fundo reservado) e 75211–75215 (réplicas de fundo). Os limiares foram calculados no treino; no maxnet P10 é o quantil tipo 7. Java e maxnet tiveram limiares próprios. As posições na projeção SWD foram conferidas por coordenada; as saídas SWD nunca entram no Git.

## Comandos

Na raiz do projeto, com R e as dependências do repositório, execute:

```powershell
Rscript scripts/R/caso_ampliado_v071.R
powershell -NoProfile -File scripts/MaxEnt/caso-ampliado-v071.ps1 -Java java
Rscript scripts/R/conferir_ampliado_v071.R
Rscript scripts/R/figuras_ampliado_v071.R
```

Defina `V071_ARQUIVO`, `V071_CLIMA`, `V071_AMPLIADO_LOCAL`, `V071_AMPLIADO_RESULTADOS` e `V071_AMPLIADO_FIGURAS` conforme as pastas locais. No Java, os parâmetros `-Dados`, `-Resultados` e `-Jar` permitem indicar os mesmos caminhos. Os padrões gravam em diretórios próprios e preservam o exercício regional. A projeção sobre M usa o modelo de treino escolhido, inclusive no setor reservado, com clamping habilitado. A climatologia e a identidade das células elegíveis são comuns na comparação entre mapas.

O arquivo `auditoria-local.csv` registra motivos de exclusão e a tabela `fila-verificacao-local.csv` auxilia a revisão de registros atípicos. Essa fila agrupa sinais de divergência; verificações de campo, espécimes, listas e fotografias podem demandar contato com publicadores. Em oito células retidas, a distância da coordenada ao país declarado excedeu a incerteza reportada, com distância máxima aproximada de 6,8 km na cartografia generalizada. Conserve essas células como provisórias até conferir a evidência e use limites mais detalhados antes de atribuir erro de localização. Ocorrências fora de M continuam no inventário. O relatório público suprime células isoladas dos mapas de ocorrências por agregação e mostra apenas quadrículas com pelo menos três células retidas.

A comparação do setor reservado é uma avaliação no mesmo instantâneo. Um inventário de esforço de observadores, estabilidade taxonômica, validação externa e compatibilidade com climatologias paleoclimáticas ainda requerem exame. A base constitui uma referência contemporânea preliminar para planejar essas análises.
