# Modelagem de Nicho Ecológico e Distribuição de Espécies

Livro científico-didático de acesso aberto de Francisco Diego Barros Barata e Eliane Furtado da Silva, do Laboratório Multidisciplinar de Ensino (LAMEN) da Universidade Federal do Amapá (UNIFAP). Subtítulo: *Fundamentos, métodos e aplicações práticas em R, MaxEnt e Wallace*. São 40 capítulos em oito partes, da pergunta ecológica à transferência para climas do passado e do futuro, com três apêndices.

As projeções futuras com CMIP6 ocupam os capítulos 32 a 35, e os estudos de caso, os capítulos 36 a 40. Os nomes de arquivo antigos foram preservados; a correspondência com a numeração atual está em `CONTRIBUTING.md`.

## Comece aqui

Leia [AGENTS.md](AGENTS.md), [STATUS.md](STATUS.md) e [PROJETO-EDITORIAL.md](PROJETO-EDITORIAL.md). A estrutura de capítulos está em `_quarto.yml`; código, dados, figuras e capturas são organizados nas pastas correspondentes.

## Compilar o livro

Instale [Quarto](https://quarto.org/docs/get-started/) e execute na raiz do projeto:

```sh
quarto render --to html
```

Se o Windows impedir a remoção de `_book/` em uma recompilação, acrescente `--no-clean`.

O resultado fica em `_book/`. A compilação rotineira e os PRs usam HTML. No GitHub Actions, use **Exportar PDF e EPUB** apenas na revisão editorial final, na publicação 1.0 ou a pedido explícito do autor. Cada merge na `main` publica o HTML no GitHub Pages: <https://lamen-unifap.github.io/modelagem-nicho-ecologico/>.

## Ambiente R

Use R 4.5.3 ou versão compatível e instale `renv` uma vez. Na raiz do projeto, restaure as dependências registradas em `renv.lock`:

```r
install.packages("renv")
renv::restore()
```

Wallace 2.2.1 usa `rJava`; no Windows, configure um JDK compatível em `JAVA_HOME` antes de iniciar o R. `scripts/Wallace/iniciar_wallace.R` iniciará a aplicação local após a restauração. Playwright é usado para verificar a interface real; as instruções de automação estão em `scripts/automacao/README.md`.

## Dados e autoria

Os resultados agregados e as instruções do Capítulo 4 estão em [resultados/README.md](resultados/README.md). Os dados brutos e as exportações com coordenadas ficam na área local. Autoria e licença final aguardam decisão do autor. O arquivo `CITATION.cff` é provisório.
