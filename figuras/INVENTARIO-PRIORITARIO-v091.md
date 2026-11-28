# Cobertura visual prioritária da v0.9.1

O [inventário por figura](../dados/metadados/figuras-v091.csv) registra categoria, natureza, legenda e texto alternativo por ocorrência no manuscrito. A avaliação abaixo distingue cobertura gráfica de cobertura por texto, tabela ou exercício.

| Tema | O que já pode ser lido visualmente | Lacunas e decisão editorial |
|:--|:--|:--|
| Fundamentos | Os capítulos 1 e 2 ligam o fluxo, as elipses de nicho, as mesmas localidades nos dois espaços e a interseção BAM. | As elipses se referem ao nicho. A cobertura efetiva dos ambientes pela amostra fica para leitura junto ao Apêndice A, que contrapõe ambientes e proveniência da amostra. |
| Ocorrências | O capítulo 4 mostra filtros e contagens. Os capítulos 7 e 8 mostram mudanças no mapa e na ocupação da grade. | A grade explica agregação, enquanto a filtragem por distância e as coordenadas repetidas aparecem no fluxo e na prática. Anatomia Darwin Core, viés de acesso e incerteza posicional carecem de esquemas próprios. A figura do capítulo 37 mostra frequência de campos de precisão preenchidos, uma pergunta diferente de cartografar a incerteza de cada registro. |
| Ambiente | Os capítulos 11 a 14 comparam grades, dois buffers de M, correlações e distribuições de background. | A figura da grade ilustra agregação e realinhamento. O esquema do capítulo 11 distingue recorte e máscara, e o procedimento explica reamostragem. Correlação bivariada é um primeiro diagnóstico de multicolinearidade. O capítulo 10 compara perfis mensais com totais iguais. |
| MaxEnt | As barras do capítulo 16 distinguem disponibilidade de massa ajustada. O capítulo 19 representa quatro classes e mostra perda dentro e fora da amostra. O capítulo 20 mostra curvas e efeito do clamping na aplicação CC0. | Restrições, normalização e ln(6) são legíveis pela conta e pelo laboratório. Raw, logistic e cloglog permanecem no quadro comparativo. O produto é discutido como função de dois preditores, sem painel dedicado. |
| Avaliação | Os capítulos 21 a 23 mostram reserva, ROC e blocos. Os capítulos 25 e 26 mostram cortes, dispersão e discordância. O capítulo 25 também compara uma superfície fixa com classificações variáveis. | O capítulo 24 apresenta as configurações candidatas e os resultados por bloco em tabelas. Calibração, cobertura e omissão permanecem no texto e nas contas do capítulo 22. A AUC e o efeito do corte podem ser explorados no mesmo laboratório, com denominadores distintos para presença e fundo. |
| Paleoclima | Os capítulos 28 e 30 mostram de onde vem o detalhe na grade fina e o que fica fixo na transferência. Os capítulos 31 a 34 mostram novidade, previsões, classes e discordância entre reconstruções. O capítulo 31 também explica os limites univariados e a envoltória em um esquema. | A conta 80/100 × 110 = 88 tem versão estática e interativa. Cloglog e P10 aparecem na álgebra e nos exemplos do capítulo 30. As áreas estáveis entre cortes e entre reconstruções são visíveis no capítulo 33. Fontes ecológicas, climáticas, observacionais e metodológicas permanecem separadas no texto do capítulo 34. |
| Síntese | O fluxo do capítulo 1 e os painéis dos capítulos 35, 36 e 38 já mostram as etapas e os contrastes científicos. O capítulo 40 recupera as decisões de desenho numa tabela comparativa. | A síntese encaminha o leitor aos painéis que sustentam cada interpretação. Uma figura que repetisse o fluxo ou os mapas teria pouco ganho nesta rodada. |

## Laboratórios avaliados

| Tema | Decisão |
|:--|:--|
| MaxEnt e disponibilidade | Implementado. A proporção quente na referência e nas presenças altera o peso relativo, o coeficiente e a normalização. |
| Logistic e cloglog | Mantidos na tabela e nas fórmulas. Um controle extra exigiria explicitar em que escala se fixa o preditor linear e como entra a constante do ajuste. |
| Complexidade e regularização | Preservados os três contrastes gráficos e a prática em R. A curva esquemática de perdas não deve sugerir uma resposta universal à penalização. |
| AUC e limiares | Implementados juntos. É possível alterar a ordenação ou apenas o corte e observar quais resultados mudam. |
| Harmonização | Implementada para um mês. O denominador zero produz saída indisponível. |
| Transferência temporal | Mantidos o diagrama, a equação, o exemplo executável e os mapas. A variação climática sobre uma função fixa já pode ser examinada no caso documentado. |
| Estabilidade climática | Mantidos os mapas por GCM, as máscaras e o exercício. Um controle genérico esconderia o efeito da cobertura comum sobre a área. |

Os laboratórios HTML funcionam com arquivos locais e recebem parâmetros explicitamente didáticos. As hipóteses, contas e resultados de referência são parte do texto Quarto em todos os formatos.

## Acabamento da sétima rodada

Os capítulos 10, 11, 25, 28 e 31 agora têm representações complementares às aplicações arquivadas. Os perfis mensais do capítulo 10 são explicitamente fictícios e foram calculados em R. O capítulo 11 mantém o mapa de resolução existente ao lado do novo esquema de recorte e máscara. O capítulo 25 separa a superfície contínua, o limiar e NoData. O capítulo 28 substitui o fluxograma por grades de extensão igual. O capítulo 31 distingue novidade de combinação e novidade estrita. O inventário por figura passou a 64 ocorrências.

O capítulo 25 passou a ter laboratório espacial com grade estática equivalente. O laboratório do capítulo 16 inclui as duas barras dinâmicas e conserva a figura original para leitura estática.
