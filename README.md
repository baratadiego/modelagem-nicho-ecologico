# Modelagem de Nicho Ecológico e Distribuição de Espécies

Livro científico-didático de acesso aberto vinculado ao LAMEN/UNIFAP. Subtítulo: *Fundamentos, métodos e aplicações práticas em R, MaxEnt e Wallace*. O texto está na versão 0.3 e em desenvolvimento. O Capítulo 4 documenta uma execução exploratória no Wallace.

## Comece aqui

Leia [AGENTS.md](AGENTS.md), [STATUS.md](STATUS.md) e [PROJETO-EDITORIAL.md](PROJETO-EDITORIAL.md). A estrutura de capítulos está em `_quarto.yml`; código, dados, figuras e capturas são organizados nas pastas correspondentes.

## Compilar o livro

Instale [Quarto](https://quarto.org/docs/get-started/) e execute na raiz do projeto:

```sh
quarto render --to html
```

Se o Windows impedir a remoção de `_book/` em uma recompilação, acrescente `--no-clean`.

O resultado fica em `_book/`. HTML e EPUB foram compilados localmente com Quarto 1.11.9 em 24/11/2026. Uma prévia PDF foi gerada com Typst e metadado temporário `author:Autoria em definição`. A exportação PDF padrão por LaTeX depende de TeX. O workflow em `.github/workflows/publish.yml` prepara a publicação HTML por GitHub Pages após a criação de um repositório e a ativação do Pages pelo autor.

```sh
quarto render --to epub --output-dir _book-epub --no-clean
quarto render --to typst --output-dir _book-pdf --no-clean -M 'author:Autoria em definição'
```

## Ambiente R

Use R 4.5.3 ou versão compatível e instale `renv` uma vez. Na raiz do projeto, restaure as dependências registradas em `renv.lock`:

```r
install.packages("renv")
renv::restore()
```

Wallace 2.2.1 usa `rJava`; no Windows, configure um JDK compatível em `JAVA_HOME` antes de iniciar o R. `scripts/Wallace/iniciar_wallace.R` iniciará a aplicação local após a restauração. Playwright é usado para verificar a interface real; as instruções de automação estão em `scripts/automacao/README.md`.

## Dados e autoria

Os resultados agregados e as instruções do Capítulo 4 estão em [resultados/README.md](resultados/README.md). Os dados brutos e as exportações com coordenadas ficam na área local. Autoria e licença final aguardam decisão do autor. O arquivo `CITATION.cff` é provisório.
