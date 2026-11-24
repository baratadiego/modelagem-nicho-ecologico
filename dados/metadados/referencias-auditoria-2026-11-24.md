# Verificação bibliográfica preliminar — 24/11/2026

As 15 chaves citadas nos capítulos foram encontradas em `referencias.bib` e as 15 entradas aparecem na página de referências do HTML compilado. Dez DOIs tiveram metadados de título e ano conferidos diretamente na API da Crossref: `kass2023`, `soberon2005`, `barve2011`, `hutchinson1957`, `soberon2007`, `elith2009`, `phillips2009`, `nogues2009`, `wisz2008` e `johnston2021`. As outras cinco consultas receberam HTTP 429 (limite de requisições), sem indicar DOI inválido.

As páginas dos editores confirmaram título e DOI de `sillero2021` na [Elsevier](https://www.sciencedirect.com/science/article/abs/pii/S0304380021002301), `elith2011` na [Wiley](https://onlinelibrary.wiley.com/doi/10.1111/j.1472-4642.2010.00725.x/full), `roberts2017` na [Ecography/Wiley](https://nsojournals.onlinelibrary.wiley.com/doi/full/10.1111/ecog.02881) e `zurell2020` na [Ecography/Wiley](https://nsojournals.onlinelibrary.wiley.com/doi/full/10.1111%2Fecog.04960). Para `clark2009`, o [PDF do artigo na Science](https://stuff.mit.edu/~heimbach/papers_paleo/science_clark_etal_2009_lgm.pdf) mostra título, ano e DOI.

O artigo de [Fick e Hijmans sobre WorldClim 2](https://rmets.onlinelibrary.wiley.com/doi/10.1002/joc.5086) foi acrescentado após verificação de autores, ano, título, volume, páginas e DOI na página da editora.

As verificações confirmam a correspondência básica das referências. Várias entradas BibTeX conservam `and others` ou omitem volume e páginas. A edição final requer completar esses campos com os metadados das fontes primárias. O arquivo `CITATION.cff` aguarda a definição de autoria.
