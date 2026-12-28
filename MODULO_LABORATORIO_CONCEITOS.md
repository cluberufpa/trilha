# Laboratório de Conceitos — visualizadores pedagógicos (apoio ao professor)

**Verificado em:** Trilha 0.3.54, 28/12/2026. A revisão está em `docs/PLANEJAR_E_LABORATORIO.md`.

> Repurpose do menu **"Calculando Probabilidades" → "Laboratório de Conceitos"**
> (decidido jul/2026). Um QUARTO pilar pedagógico do ecossistema: **visualizar**
> os fundamentos da estatística, não só calcular. Apoio direto ao professor em aula.

## O que funciona

| No menu | Módulo | O que mostra |
|---|---|---|
| Teorema do Limite Central, aba Média | `mod_lab_tlc.R` | as médias das amostras ganham forma de sino quando n cresce |
| Simulador de testes, teste t | `mod_lab_teste_t.R` | dois grupos: como a diferença, a variação e n mudam o t e o p |
| Simulador de testes, ANOVA | `mod_lab_anova.R` | vários grupos: como mudam o F e o p |
| Um modelo, vários testes, abas Dois grupos e Vários grupos | `mod_lab_modelo_linear.R` | o teste t e a ANOVA como um `lm()` |

As peças comuns (sorteio, escolha do teste, figuras, textos) e a lista do menu ficam em `mod_laboratorio.R`. Os
simuladores não dependem da base importada nem vão ao relatório ou ao Projeto R. `test_lab_contas.R` confere as contas
contra o R comum.

Os demais itens estão fora do menu até a 1.1 (decisão do professor, 28/12/2026). As ideias continuam no código, em
`laboratorio_catalogo(todos = TRUE)`; ao ficar pronto, o item volta ao trocar o `lab_placeholder()` pela tela e o
status por "Disponível".

## Objetivo
Menu-laboratório com visualizadores INTERATIVOS (sliders + gráfico reativo) de
conceitos fundamentais, para o professor mostrar/ensinar ideias com o momento "aha".

## Conteúdo (decidido)
**Migram para cá (já existem):** explorar **Distribuição Normal** e **Binomial**
(os calculadores atuais viram a parte "explorar distribuições").

**Novos visualizadores:**
- **Simulador da ANOVA** — [IMPLEMENTADO] grupos artificiais; distância entre
  médias e variação dentro dos grupos mostram como muda F e o p-valor.
- **Simulador do teste t** — [IMPLEMENTADO] dois grupos artificiais; tamanho
  amostral, diferença entre médias e variação mostram como mudam *t* e o p-valor.
- **TLC (Teorema do Limite Central)** — [PILOTO] médias de qualquer distribuição
  (uniforme/exponencial/binomial/assimétrica) viram um sino conforme *n* cresce;
  sliders de *n* e nº de amostras; sobrepõe a normal teórica.
- **Lei dos Grandes Números** — a média amostral correndo para μ conforme *n* aumenta.
- **Cobertura do Intervalo de Confiança** — 100 amostras → 100 ICs; ~95% "pegam" μ;
  sliders de confiança e *n*. Casa com a análise de IC da v1.
- **Distribuição sob H0 / p-valor** — distribuição nula, estatística observada e a
  área do p-valor / região crítica; sliders de estatística, gl e cauda.
- **Curvas de distribuição** — **z** (normal padrão), **t**, **F**, **qui-quadrado**:
  forma × graus de liberdade, áreas/quantis. Explorar visualmente cada família.

## Padrão de módulo
Cada visualizador = `mod_lab_<conceito>.R`: UI com sliders/controles + `renderPlot`
reativo (ggplot no tema Ocean) + texto explicativo curto. **Autocontido**
(`rnorm`/`sample`/`replicate`…), NÃO depende de dados importados. Todos vivem no
menu **Laboratório de Conceitos**.

Nomes atuais/reservados para a família: `mod_lab_tlc.R`, `mod_lab_anova.R`,
`mod_lab_teste_t.R`, `mod_lab_lgn.R`,
`mod_lab_cobertura_ic.R`, `mod_lab_h0_pvalor.R`, `mod_lab_curvas.R`,
`mod_lab_normal.R` e `mod_lab_binomial.R`.

## Próxima implementação planejada

Com o TLC como piloto, o próximo visualizador deve ser escolhido pelo ponto do
percurso em que ele fará mais diferença. H0/p-valor e as curvas de distribuição
conversam diretamente com os testes; LGN e Cobertura do IC aprofundam a ponte
entre exploração e inferência. Os visualizadores entram um a um.
