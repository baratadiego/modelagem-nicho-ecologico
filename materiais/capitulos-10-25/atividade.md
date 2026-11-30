# Precipitação e limiares

Os dois exercícios usam valores fictícios de ambientes de uma ave neotropical.

## Dois regimes com o mesmo total anual

Com R instalado, execute a partir da pasta do ZIP extraído:

```sh
Rscript --vanilla capitulos-10-25/precipitacao.R perfis-precipitacao.svg
```

O script imprime BIO12 igual a 1.200 mm nos dois regimes e BIO15 igual a 0% e 51,70623%, respectivamente. Usa o desvio padrão amostral e o denominador média mensal + 1 mm, conforme a convenção do livro. Altere a ordem dos meses mantendo os valores e explique por que BIO15 permanece igual. Para exportação SVG, a instalação do R precisa oferecer suporte a Cairo.

## Uma superfície, dois cortes

| Linha | Coluna 1 | Coluna 2 | Coluna 3 |
|:--|--:|--:|--:|
| Norte | 0,20 | 0,50 | 0,75 |
| Sul | NoData | 0,40 | 0,90 |

Marque as células no corte ou acima para 0,50 e 0,75. Em seguida calcule a fração sobre as cinco células com previsão. As respostas são 3/5 e 2/5. A célula NoData fica fora das duas classificações e dos denominadores. A prova HTML tem a versão interativa no capítulo 23.
