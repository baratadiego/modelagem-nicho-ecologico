# Prova candidata da primeira edição

A candidata parte da v0.10.1 consolidada em 9bae853896f28caf2c23a077ae2dadb7b892d0ac. A apresentação, o expediente e os materiais integram a prova privada. A estrutura científica mantém 46 capítulos, dois apêndices e quatro laboratórios.

## Acabamento para revisão

| Tema | Evidência |
|:--|:--|
| Interfaces | Capítulo 25 usa uma interface para classificar valores no corte ou acima, preservando NoData. Capítulo 31 usa a envoltória histórica por uma interface que fixa a ordem dos preditores. Os marcadores distinguem os exemplos autocontidos e os blocos dependentes do contexto original. |
| Bibliografia | [Inventário da candidata](dados/metadados/bibliografia-rc1.csv). Wenger e Olden fundamentam a distinção entre validação local e transferência. Elith, Kearney e Phillips descrevem o MESS e seus limites. Ritchie e colaboradores documentam mudanças observadas na sazonalidade térmica regional. A afirmação sobre aquecimento futuro se apoia na ficha regional do IPCC AR6 WGI. |
| Identidade visual | Capa aprovada pelo autor integrada sem alteração. As oito partes têm páginas de abertura com fundo creme, título verde-floresta, filete dourado e curvas topográficas próprias, decorativas e fora da área de leitura. Detalhes na seção de fechamento do PR #94. |
| Expediente | A folha de rosto e o expediente identificam o projeto e a etapa editorial. A apresentação orienta a leitura. Referências, glossário e materiais complementares mantêm sua função de consulta. |

## Checklist de publicação

- [x] Autor aprova a capa definitiva (integrada no PR #94).
- [x] Arquivo de impressão A4 a 300 ppp aprovado pelo autor (`figuras/capa-impressao-a4-300ppp.png`).
- [ ] Autor confirma autoria e créditos da ilustração da capa.
- [ ] Integrar a capa de impressão à prova PDF quando ela for autorizada.
- [ ] Autor aprova a ordem e a grafia da autoria, as afiliações, os créditos, os agradecimentos e a inclusão do prefácio.
- [ ] Autor confirma editora ou responsabilidade editorial, ano, citação recomendada, ficha catalográfica, ISBN e DOI, quando atribuídos.
- [ ] Autor escolhe CC BY 4.0 ou CC BY-NC 4.0 para conteúdo integralmente autoral e decide sobre MIT para código próprio. Confirmar atribuições e exceções por produto na [matriz de direitos](dados/metadados/direitos-v0101.md).
- [ ] Conferir autorização de redistribuição para produtos derivados e manter em acesso controlado dados privados e localizações protegidas.
- [ ] Com autorização expressa, executar o workflow manual de exportação, verificar referências, sumário, figuras, paginação e os equivalentes estáticos dos laboratórios no PDF e no EPUB.
- [ ] Aprovar a prova e autorizar separadamente a publicação e eventual depósito.

O protocolo [de fechamento anterior](REVISAO-v0.10.1.md) registra os limites do ambiente R independente e as práticas que dependem de insumos autorizados. A extrapolação continua condicionada ao domínio ambiental de treino. As projeções futuras representam o contraste de precipitação nas combinações climáticas estudadas.

## Fechamento do PR #94

Responde à [revisão independente](https://github.com/baratadiego/modelagem-nicho-ecologico/pull/94#issuecomment-7261316294). Os 46 capítulos, os dois apêndices, os quatro laboratórios e todos os resultados científicos foram preservados. Nenhuma modelagem nova foi executada.

### Capa

| Item | Verificação |
|:--|:--|
| Arquivo | `figuras/capa.png`, cópia byte a byte do original fornecido pelo autor. SHA-256 `706244536a1387c75c9937bbbfbf4a368fd162eacabab236184ce4694c59336b`, 2.925.967 bytes. |
| Dimensões | 1055 × 1491 px, RGB, sem metadado de DPI. Proporção 1:1,413, compatível com A4 (1:1,414). |
| Resolução | O original serve para tela. Para impressão foi aprovada a versão `figuras/capa-impressao-a4-300ppp.png`: 2480 × 3505 px, 300 ppp, 9.535.726 bytes, SHA-256 `20792b919fd8c7dbf19f14e2973b9ec7429400080b44a28fa38a18864ce427da`. É uma ampliação 4× por super-resolução (Real-ESRGAN x4plus, pesos com SHA-256 `4fa0d389…`), reduzida para A4 com Lanczos. A composição não muda; a textura de papel fica mais lisa. Não substitui um original de maior resolução. |
| Quarto | `cover-image` e `cover-image-alt` atualizados. A capa provisória (`capa-revisao.svg`) saiu da configuração e permanece no histórico. Exibição conferida a 1280 e 390 px, sem rolagem lateral. |
| Créditos | O expediente identifica a cartografia como ilustração conceitual, sem dados, limites oficiais, projeção ou resultados do livro. Autoria da ilustração pendente. |

### Aberturas das partes

Cada parte tem um arquivo `capitulos/parte-NN-*.qmd` com título e um parágrafo de apresentação. O teste Playwright confirmou a numeração dos 46 capítulos, as âncoras e os links internos. Contrastes sobre o fundo creme (#F2EEDD): texto 12,6:1, título 10,5:1 e rótulo de capítulos 7,4:1. As curvas (`figuras/identidade/curvas-abertura.svg`) são um vetor próprio, decorativo e sem texto; não derivam da capa e saem na impressão.

### Correções residuais

- Capítulo 25: `regioes_v07` substituída por `separar_regioes_simulacao`.
- Capítulo 31: `exemplo_mensal_v08`, `bio_v08`, `delta_v08` e `prever_v07` substituídas por `ler_recorte_mensal`, `calcular_bio12_bio15`, `harmonizar_precipitacao` e `prever_adequabilidade`.
- `tests/verificar_funcoes_didaticas.R` confirma que os blocos dos capítulos 25 e 31 não chamam nomes históricos e que cada interface reproduz a implementação histórica com `identical()`, incluindo NA, referência nula e clamping.
- A padronização não é integral. `CONTRIBUTING.md` lista os 18 usos históricos remanescentes em 13 capítulos e o motivo de cada um.
- IPCC AR6 WGI, ficha regional da América Central e do Sul: temperaturas médias continuarão a subir em todas as sub-regiões, acima da média global (alta confiança); baixa confiança nas mudanças projetadas da precipitação na região de monção sul-americana. Inserido nos capítulos 35 e 39.
- Inventário bibliográfico: `bibliografia-rc1.csv` tem 63 registros (o arquivo tem mais linhas físicas porque alguns títulos contêm quebras de linha), iguais às 63 entradas de `referencias.bib`.

### Perguntas ao autor para o expediente

1. Autoria: nomes completos, ordem e forma de citação de cada autor.
2. Afiliações: instituição, unidade, programa e ORCID de cada autor.
3. Laboratório: qual é a denominação oficial por extenso do LAMEN? A versão anterior usava "Laboratório de Modelagem de Nicho Ecológico", sem registro de aprovação.
4. Capa: quem é o autor da ilustração e como deve ser creditado? Há arquivo em maior resolução?
5. Créditos de produção: revisão científica, revisão textual, diagramação e uso de ferramentas de IA, se houver, e como declará-los.
6. Agradecimentos e prefácio: incluir? Quem assina o prefácio?
7. Informações editoriais: editora ou responsável, local, ano, ficha catalográfica, ISBN e DOI.
8. Licenças: CC BY 4.0 ou CC BY-NC 4.0 para o texto; MIT ou outra para o código.

### Validação

- `tests/verificar_funcoes_didaticas.R`, `tests/verificar_casos_v09.R` e `tests/verificar_futuro_v010.R` passaram com R 4.3.3, terra 1.7.65, sf 1.0.15 e maxnet 0.1.4. O CI usa R 4.5.3.
- `quarto render --to html` (Quarto 1.11.9) sem avisos de citação ou referência. `npm run verificar:livro` passou nas páginas do livro, incluindo as oito aberturas e o expediente.
- Capa, aberturas e expediente inspecionados a 1280 e 390 px.
- Não foram gerados PDF ou EPUB. Sem merge e sem publicação.
