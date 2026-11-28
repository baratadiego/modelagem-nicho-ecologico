# Instruções permanentes do projeto

Consulte este arquivo, `STATUS.md` e `PROJETO-EDITORIAL.md` antes de iniciar qualquer tarefa. Siga também as instruções de ambiente em `C:\Users\barat\.codex\RTK.md` quando estiverem disponíveis. As instruções do autor para a tarefa atual prevalecem.

## Identidade e escopo

- Livro científico-didático de acesso aberto do LAMEN/UNIFAP: **Modelagem de Nicho Ecológico e Distribuição de Espécies**; subtítulo: *Fundamentos, métodos e aplicações práticas em R, MaxEnt e Wallace*.
- Fundamentos aplicáveis a diferentes grupos taxonômicos; exemplos, exercícios e estudos de caso exclusivamente com aves, com ênfase amazônica e neotropical.
- Primeira edição: modelagem do passado, do presente e do futuro. Público: graduação e pós-graduação. Não integrar ao Moodle nesta etapa.
- Preserve decisões de `PROJETO-EDITORIAL.md` e capítulos aprovados pelo autor. Não presuma aprovação quando ela não estiver documentada.

## Ciência e pedagogia

- Explique conceitos antes de usá-los; apresente decisões, parâmetros, resultados, interpretação e limitações em sequência didática. Ensine o leitor a avaliar os resultados e justificar escolhas.
- Use linguagem científica acessível em português brasileiro e nomes científicos em itálico.
- Fundamente conceitos, fatos ecológicos e recomendações em fontes verificáveis, priorizando artigos revisados por pares e documentação oficial. Use citações autor-data e confira DOI, metadados e pertinência antes da edição definitiva.
- Use ODMAP como referência de relato metodológico. Diferencie registros, adequabilidade modelada e distribuição observada; documente amostragem, viés, área acessível, preditores, avaliação e incerteza.
- Nunca invente dados, resultados, referências, capturas de tela ou saídas. Identifique exemplos fictícios. Não divulgue dados sensíveis de espécies ameaçadas sem avaliação.

## Computação, publicação e arquivos

- Use Quarto Book, tema claro e identidade acadêmica existente. Preserve a compatibilidade com HTML, PDF e EPUB. Compile e examine o livro após alterações relevantes.
- Use R, Wallace 2.x, MaxEnt e QGIS quando cabíveis. Execute e valide todo código antes de inseri-lo no livro. Documente versões de softwares, pacotes e bases.
- Gerencie dependências R com `renv` e mantenha `renv.lock` coerente com procedimentos efetivamente executados.
- Organize scripts, dados, mapas e resultados de modo reproduzível. Mantenha dados brutos separados dos processados e registre origem, data, licença e filtros. Não versione rasters ambientais grandes; forneça scripts de obtenção e processamento.
- Use Git/GitHub para versionamento e prepare a publicação por GitHub Pages. Publicação efetiva e autoria/licença finais dependem de decisões do autor registradas em `STATUS.md`.
- Use somente capturas reais de software. Guarde originais em `screenshots/originais/` e anotações em `screenshots/anotadas/`, com legendas, numeração e legibilidade consistentes.

## Fluxo de trabalho

1. Leia `AGENTS.md`, `STATUS.md` e `PROJETO-EDITORIAL.md`; examine os arquivos relacionados à tarefa.
2. Avance incrementalmente, sem reescrever capítulos aprovados sem justificativa. Evite alterações fora do escopo.
3. Execute o procedimento real; registre parâmetros, fontes, saídas e limitações. Não declare etapa concluída sem validação.
4. Teste códigos e renderização, confira navegação, referências e apresentação; revise limitações científicas.
5. Atualize `CHANGELOG.md` e `STATUS.md` ao concluir cada etapa relevante; separe fatos verificados, pendências e decisões do autor.

## Estrutura

Capítulos em `capitulos/`; scripts em `scripts/R/`, `scripts/Wallace/`, `scripts/MaxEnt/` e `scripts/automacao/`; dados em `dados/brutos/`, `dados/processados/`, `dados/exemplos/` e `dados/metadados/`; figuras em `figuras/diagramas/`, `figuras/mapas/` e `figuras/graficos/`; capturas em `screenshots/originais/` e `screenshots/anotadas/`; demais materiais em `exercicios/`, `tests/`, `resultados/` e `anexos/`.

## Colaboração no GitHub

O GitHub é a fonte central do histórico e da revisão. Trabalhe em uma branch por etapa, registre a tarefa em uma issue e vincule o pull request correspondente. Use `main` para versões consolidadas. Aguarde a aprovação do autor antes de integrar mudanças científicas ou editoriais relevantes. Registre arquivos afetados, decisões, testes e limitações no PR e mantenha atualizados os documentos de acompanhamento.

## Compilação econômica

Durante o desenvolvimento e nos PRs, execute apenas `quarto render --to html` e os testes pertinentes. Preserve a configuração de PDF e EPUB e seus testes. Use o workflow manual de exportação apenas na revisão editorial final, na publicação 1.0 ou a pedido explícito do autor. Reuse análises validadas e mantenha modelagens pesadas fora da rotina.
