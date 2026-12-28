# Identidade e referências próprias dos cinco planejamentos experimentais.
experimental_tipo_info <- function(tipo) {
  switch(tipo,
    DIC = list(sigla = "DIC", titulo = "Delineamento inteiramente casualizado (DIC)",
      contexto = "É indicado quando as unidades experimentais e as condições do ambiente são relativamente homogêneas. Os tratamentos são atribuídos por sorteio às unidades experimentais, sem formar blocos. Cada unidade recebe um tratamento; as repetições permitem estimar a variação entre unidades que recebem o mesmo tratamento.",
      fonte = "https://www.itl.nist.gov/div898/handbook/ppc/section2/ppc231.htm"),
    DBC = list(sigla = "DBC", titulo = "Delineamento em blocos casualizados (DBC)",
      contexto = "É indicado quando uma fonte conhecida de variação pode ser organizada em blocos de unidades semelhantes. Cada bloco contém todos os tratamentos, sorteados entre suas unidades. A comparação considera as diferenças entre blocos.",
      fonte = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri332.htm"),
    DQL = list(sigla = "DQL", titulo = "Delineamento em quadrado latino (DQL)",
      contexto = "Controla duas fontes de variação, representadas por linhas e colunas. Com k tratamentos, o plano tem k linhas e k colunas; cada tratamento aparece uma vez em cada linha e coluna. O modelo usual é aditivo, sem interações com essas fontes de controle.",
      fonte = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri3321.htm"),
    fatorial = list(sigla = "Fatorial", titulo = "Arranjo fatorial em delineamento inteiramente casualizado",
      contexto = "Combina todos os níveis de dois fatores para estudar seus efeitos e a interação entre eles. Nesta tela, as combinações são atribuídas inteiramente ao acaso às unidades experimentais, com repetições por combinação.",
      fonte = "https://online.stat.psu.edu/stat503/Lesson05"),
    superficie = list(sigla = "Fatorial 3 × 3", titulo = "Fatorial 3 × 3 para superfície de resposta",
      contexto = "Procura a melhor combinação de dois fatores numéricos, como temperatura e proteína na ração. Cada fator entra com três valores, e as nove combinações, repetidas em unidades diferentes, são sorteadas inteiramente ao acaso.",
      fonte = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri339.htm"),
    fatorial_dbc = list(sigla = "Fatorial em DBC", titulo = "Delineamento fatorial em blocos casualizados",
      contexto = "É indicado quando se quer estudar dois fatores ao mesmo tempo e existe uma fonte conhecida de variação que permite organizar as unidades em blocos. Cada bloco contém todas as combinações de níveis, sorteadas entre suas unidades. A análise separa o efeito de cada fator, a interação entre eles e as diferenças entre blocos.",
      fonte = "https://online.stat.psu.edu/stat503/Lesson05"),
    split_plot = list(sigla = "Parcelas subdivididas", titulo = "Delineamento em parcelas subdivididas",
      contexto = "O fator principal é sorteado entre parcelas dentro de cada bloco; o segundo fator é sorteado entre subparcelas de cada parcela. A análise distingue a variação entre parcelas da variação entre subparcelas, respeitando os dois níveis de casualização.",
      fonte = "https://online.stat.psu.edu/stat502/Lesson08"),
    stop("Tipo experimental desconhecido: ", tipo))
}

experimental_modelo_referencia <- function(plano) {
  tipo <- plano$design_type
  n <- nrow(plano$df)
  t <- length(plano$levels_vec)
  b <- plano$blocks
  base <- list(titulo = "Modelo de referência", hipotese = "Comparar os efeitos de tratamento respeitando as fontes de variação do planejamento.",
    pressupostos = "Avaliar os resíduos quanto à normalidade e homogeneidade. A independência deve ser examinada conforme as unidades de casualização e a condução do experimento.")
  especifico <- switch(tipo,
    DBC = list(equacao = "Yᵢⱼ = μ + τᵢ + βⱼ + εᵢⱼ",
      termos = "τᵢ: efeito do tratamento i; βⱼ: efeito do bloco j; μ: média geral; εᵢⱼ: erro residual.",
      estrutura = sprintf("%d tratamentos · %d blocos · %d UEs · %d graus de liberdade residuais.", t, b, n, (t - 1) * (b - 1)),
      estimavel = t > 1 && b > 1,
      analise = "prevê-se um modelo aditivo com tratamento e bloco, comparando os tratamentos após o ajuste por blocos.",
      hipotese = "Hipótese global: igualdade das médias dos tratamentos ajustadas por blocos. Com uma observação por tratamento em cada bloco, a interação tratamento × bloco não é estimada separadamente."),
    DQL = list(equacao = "Yᵢⱼₖ = μ + Lᵢ + Cⱼ + τₖ + εᵢⱼₖ",
      termos = "Lᵢ e Cⱼ: efeitos de linha e coluna; τₖ: efeito do tratamento; μ: média geral; εᵢⱼₖ: erro residual.",
      estrutura = sprintf("%d × %d posições · %d UEs · %d graus de liberdade residuais.", t, t, n, (t - 1) * (t - 2)),
      estimavel = t > 2,
      analise = "prevê-se um modelo aditivo com tratamento, linha e coluna. Linhas e colunas representam fontes de controle, não dois fatores de tratamento.",
      hipotese = "Comparar as médias dos tratamentos ajustadas por linhas e colunas. O modelo pressupõe ausência de interações entre essas fontes e os tratamentos."),
    fatorial = list(equacao = "Yᵢⱼₖ = μ + Aᵢ + Bⱼ + (AB)ᵢⱼ + εᵢⱼₖ",
      termos = "Aᵢ e Bⱼ: efeitos dos fatores; (AB)ᵢⱼ: interação; k: repetição; μ: média geral; εᵢⱼₖ: erro residual.",
      estrutura = sprintf("%d × %d combinações · %d repetições · %d UEs · %d graus de liberdade residuais.", length(plano$fator_a_levels), length(plano$fator_b_levels), plano$reps, n, n - length(plano$fator_a_levels) * length(plano$fator_b_levels)),
      estimavel = plano$reps > 1,
      analise = sprintf("prevê-se um modelo com %s, %s e sua interação. Interpretar a interação antes de resumir os efeitos principais.", plano$fator_a_name, plano$fator_b_name),
      hipotese = "Avaliar a interação A × B e os efeitos dos fatores. Se a resposta a um fator depender do outro, planejar comparações de efeitos simples."),
    superficie = list(equacao = "y = β₀ + β₁x₁ + β₂x₂ + β₁₁x₁² + β₂₂x₂² + β₁₂x₁x₂ + ε",
      termos = "x₁ e x₂: os dois fatores numéricos; β₁₁ e β₂₂: termos quadráticos; β₁₂: interação; ε: erro residual.",
      estrutura = sprintf("3 × 3 combinações · %d repetições · %d UEs · %d graus de liberdade residuais, 3 deles de falta de ajuste.", plano$reps, n, n - 6L),
      estimavel = plano$reps > 1,
      analise = sprintf("prevê-se uma superfície de resposta de segunda ordem em %s e %s, com teste da falta de ajuste.", plano$fator_a_name, plano$fator_b_name),
      hipotese = "Avaliar em conjunto os termos quadráticos e a interação. Sem evidência deles, não se fala em ponto ótimo."),
    fatorial_dbc = list(equacao = "Yᵢⱼₖ = μ + Bₖ + Aᵢ + Cⱼ + (AC)ᵢⱼ + εᵢⱼₖ",
      termos = "Bₖ: bloco; Aᵢ e Cⱼ: efeitos dos dois fatores; (AC)ᵢⱼ: interação; εᵢⱼₖ: erro residual.",
      estrutura = sprintf("%d × %d combinações · %d blocos · %d UEs · %d graus de liberdade residuais.", length(plano$fator_a_levels), length(plano$fator_b_levels), b, n, (b - 1) * (length(plano$fator_a_levels) * length(plano$fator_b_levels) - 1)),
      estimavel = b > 1,
      analise = sprintf("prevê-se um modelo com bloco, %s, %s e a interação entre os dois fatores, comparando os fatores após o ajuste pelos blocos.", plano$fator_a_name, plano$fator_b_name),
      hipotese = "Avaliar a interação entre os fatores antes dos efeitos principais. Os blocos controlam a fonte conhecida de variação; não representam outro fator de tratamento."),
    split_plot = list(equacao = "Yᵢⱼₖ = μ + Bᵢ + Aⱼ + uᵢⱼ + Cₖ + (AC)ⱼₖ + εᵢⱼₖ",
      termos = "Bᵢ: bloco; Aⱼ: fator da parcela; uᵢⱼ: erro da parcela; Cₖ: fator da subparcela; (AC)ⱼₖ: interação; εᵢⱼₖ: erro da subparcela.",
      estrutura = sprintf("%d blocos · %d parcelas · %d subparcelas. Dois estratos de erro.", b, b * length(plano$fator_main_levels), n),
      estimavel = b > 1,
      analise = "prevê-se um modelo com bloco, fator da parcela, fator da subparcela e interação, respeitando o agrupamento das subparcelas na parcela.",
      hipotese = "O efeito do fator principal usa o erro entre parcelas. O fator da subparcela e a interação usam o erro entre subparcelas; uma ANOVA fatorial com um único erro não representa esse sorteio.",
      pressupostos = "Avaliar a variação e os resíduos em cada estrato. Subparcelas da mesma parcela compartilham o erro da parcela e não são independentes para comparar o fator principal."),
    stop("Referência específica não disponível: ", tipo))
  # No reversível, as linhas são unidades repetidas e as colunas são períodos.
  if (identical(tipo, "DQL") && identical(plano$aplicacao, "reversivel")) especifico <- utils::modifyList(especifico, list(
    equacao = "Yᵢⱼ = μ + Uᵢ + Pⱼ + τₜ₍ᵢⱼ₎ + εᵢⱼ",
    termos = "Uᵢ: unidade acompanhada; Pⱼ: período; τₜ₍ᵢⱼ₎: tratamento recebido pela unidade no período; εᵢⱼ: erro residual.",
    estrutura = sprintf("%d unidades · %d períodos · %d registros de unidade × período.", t, t, n),
    analise = "prevê-se um modelo com tratamento, período e unidade acompanhada, respeitando a dependência das medições da mesma unidade.",
    hipotese = "Comparar tratamentos após o ajuste por unidade e período. Cada unidade recebe todos os tratamentos; períodos não são novas unidades independentes.",
    pressupostos = "Definir a estrutura de dependência entre períodos e avaliar resíduos e possível efeito residual do tratamento anterior. A duração da adaptação deve ser justificada pelo protocolo."))
  # Completa apenas os campos específicos do delineamento atual.
  modifyList(base, especifico)
}
