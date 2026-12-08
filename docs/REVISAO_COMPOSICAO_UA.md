# Subamostras e pool físico no planejamento

Atualização: 24/10/2026. Escopo principal: as quatro variantes do Transversal comparativo; correção do registro no Gradiente e esclarecimento da terminologia do Longitudinal.

## Significados

- **UA:** unidade da comparação; sua independência depende do desenho.
- **Subamostras:** itens medidos separadamente dentro da UA. Preservar os valores individuais e definir o resumo conforme cada resposta. Calcular uma média não é formar um pool.
- **Pool físico:** mistura de materiais antes da medição. Os itens misturados não geram medidas individuais fictícias.
- **Repetições analíticas:** leituras de bancada, distintas das unidades de campo.

## Transversal

O identificador legado `amostras_compostas` foi preservado, com o rótulo “Há vários itens ou indivíduos dentro de cada UA”. O seletor `composicao_ua` distingue `subamostras` de `pool`; desmarcado, vale medição direta. Na ausência do novo seletor, os valores legados continuam interpretados como pool.

Os IDs das quantidades por grupo/combinacão foram preservados. `itens_por_grupo()` guarda as quantidades internas; `pools_por_grupo()` devolve apenas a quantidade efetivamente misturada (1 quando não há mistura). `subamostras_transversal()` devolve somente as contagens medidas separadamente.

A tabela `coleta` mantém uma linha por UA e respostas vazias. No modo subamostras, acrescenta `subamostras_previstas` e `n_medidas` (efetivo, a preencher). A tabela `subamostras` guarda uma linha por medida individual, ligada à UA por `subamostra_id`, sem calcular resultados. O Excel inclui essa tabela apenas quando pertinente. Dicionário, orientações, metodologia, resumo, ficha e Word distinguem os modos.

O desenho SVG de Um fator usa pontilhados para subamostras planejadas e pontos preenchidos para itens de pool; não inventa três subamostras opcionais no plano. O gráfico ggplot usado nas demais variantes e no Word também distingue as medições separadas.

A ficha registra os modos e os vetores na hierarquia, em `composicao_ua`, preservando os campos antigos e a ausência de indicação automática de análise. A coluna de subamostra na tabela bruta não é imposta à ficha da base resumida por UA.

## Demais fluxos observacionais

No Gradiente, selecionar medidas separadas impede que uma antiga quantidade de pool seja gravada como mistura física. Coleta, dicionário e Excel registram as contagens internas e preservam uma tabela de medidas individuais. O cabeçalho temporal usa “Itens no pool” somente quando há mistura. Os campos exclusivos de pool ficam ocultos no modo de medidas separadas. A interpretação legada de pool permanece quando o novo modo não foi informado.

O Longitudinal já separa medições internas e análises de bancada. Seu texto e o tipo “Conjunto de indivíduos medidos separadamente” deixam explícito que o resumo não é pool. Impacto já registra observações de campo e réplicas analíticas separadas; Monitoramento não interpretava suas observações como pool. Não se migram esses contratos para o formato transversal.

## Verificação

- `inst/app/tests/test_composicao_ua.R`: 12 mesas, 72 medidas, troca de modos, quatro variantes, Excel e Word reais.
- `inst/app/tests/test_composicao_gradiente.R`: quantidades 2/3/5 medidas separadamente com antigo pool 7; pool permanece 1, e a troca explícita para mistura recupera 7.
- Regressões de hierarquias e legado do Gradiente, subamostras longitudinais e SVG.
- Interface do Transversal em 75% e 100%, alternância dos modos, paginação de dez medidas e Excel baixado pelo aplicativo.
- Planilha baixada com 12 UAs e 72 subamostras; resultados e contagens efetivas vazios. Inspeção do texto do Word confirma que média por UA não é descrita como mistura física.

- Interface do Gradiente: campos de pool ocultos para medidas separadas e quantidade preservada ao selecionar mistura física.
