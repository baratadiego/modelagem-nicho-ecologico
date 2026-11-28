# Guia de identidade gráfica científica

Use cada figura para responder a uma pergunta explícita. A sequência do caso integrado vai do desenho amostral à associação ambiental e, depois, à avaliação e sensibilidade. Thuiller (2024) é uma referência para aproximar conceitos e evidências em uma mesma composição. As geometrias, os dados e a sequência de painéis do livro são autorais. [Ecological niche modelling](https://doi.org/10.1016/j.cub.2024.02.018)

## Composição e leitura

- Identifique painéis com letras maiúsculas em ordem de leitura. Cada título informa o conteúdo do painel. A legenda geral define o dado, a escala, a transformação e a distinção entre observação e predição.
- Use fontes sem serifa. Para os originais com 10 polegadas de largura, comece com corpo 11 pt; mantenha pelo menos 8 pt no tamanho final de publicação. Confira títulos e legendas quando exibidos na largura da página e em tela estreita.
- Use cor sequencial com luminosidade monotônica para magnitudes contínuas, como viridis. Fixe os limites ao comparar a mesma variável entre painéis. Use paleta divergente centrada em zero para diferenças com sinal. Use cor, forma ou estilo de linha combinados para grupos quando possível. Confira contraste, escala de cinza e identificação sem cor.
- Use eixos com nome e unidade, inclusive para transformação cloglog e para frações. Apresente os mesmos limites para comparações pertinentes. Explique a definição do erro ou da dispersão junto ao gráfico. A legenda explicita se incerteza significa sensibilidade ao cenário, variação de reamostragem ou um intervalo estimado.

## Cartografia

- Informe CRS, resolução, domínio e tratamento de células sem dados. Coordenadas geográficas WGS 84 são adequadas para localizar a amostra em um mapa regional. Distância e área exigem projeção apropriada ou cálculo geodésico. No caso atual, os buffers usam projeção azimutal equidistante e as figuras usam coordenadas em graus com proporção local aproximada, sem escala métrica única.
- Mantenha as mesmas extensões nos mapas comparados. Inclua escala gráfica quando o mapa for usado para medir distância e defina o norte quando o enquadramento não for evidente. Separe ausência, indisponibilidade e valor baixo. Generalize dados de origem quando houver restrições e descreva a agregação.

## Arquivos e controle de qualidade

Nos mapas do caso integrado, a linha tracejada indica o domínio de calibração,
os limites nacionais têm traço cinza e os rios principais foram generalizados
pela Natural Earth. Mantenha legenda comum de contexto na sequência de figuras.
Use um localizador continental quando o domínio regional não for imediatamente
reconhecível. O gráfico de métricas também é fornecido em SVG.

Gere as figuras com código versionado. Use ggplot2 e patchwork para layouts, terra e sf para máscaras e geometria. Os três protótipos usam PNG a 300 dpi, 3.000 × 2.100 px, com fundo branco. Para impressão, preserve fonte vetorial quando a geometria comportar e rasterize camadas densas na resolução especificada pela editora. Guarde o script e as tabelas ou objetos necessários à reconstrução.

Confira visualmente os painéis no tamanho final: ordem, legibilidade, ausência de recorte, associação de legendas, eixos, contraste, unidades e correspondência com os resultados. No Quarto, acrescente texto alternativo e faça referência aos painéis na explicação científica.

## Figuras e laboratórios conceituais

Classifique cada figura por função principal como diagrama conceitual, esquema metodológico, figura didática ou figura de resultado científico. Registre separadamente a natureza do material, como simulação, captura autêntica ou resultado de dados reais. Use o [inventário prioritário](INVENTARIO-PRIORITARIO-v091.md) para conferir o que já existe e identificar lacunas. Antecipe no texto a pergunta que a figura ajuda a responder e oriente sua leitura depois.

Prefira SVG para esquemas autorais e scripts R para figuras quantitativas quando pertinentes. Verifique fundo, contraste, unidades, denominadores e NoData no tamanho final. Se houver interação, mantenha o HTML funcional offline, com rótulos de campos, operação por teclado e atualização textual. Preserve a conta resolvida ou figura estática no corpo do capítulo para leitura sem JavaScript e para PDF e EPUB.
