# Do planejamento à análise: que tela da Trilha vem depois de cada delineamento.
# ---------------------------------------------------------------------------
# É a única lista com essa ligação. O guia de escolha, os delineamentos
# experimentais e os observacionais leem daqui; o teste test_planejamento_analises.R
# confere cada nome contra o menu do app.R. Tela que mudar de nome no menu muda
# aqui, num lugar só.

# Cada item: quando usar e o título da tela, como está no menu. `telas` vazio
# quer dizer que a Trilha não faz essa análise; `quando` diz o que fazer.
planejamento_analise <- function(quando, telas = character(), nota = NULL) list(quando = quando, telas = telas, nota = nota)

planejamento_analises <- function(plano, variante = NULL) {
  a <- planejamento_analise
  dois_fatores <- "ANOVA fatorial, DBC e DQL"
  contagem <- a("A resposta é contagem", "Poisson e Binomial Negativa")
  curva <- a("A resposta faz curva", "Descobrindo o Modelo")
  sub <- a("Várias medidas dentro de cada unidade", "ANOVA com subamostras")
  um_fator <- list(
    a("Dois grupos", "Teste t de Student"), a("Três ou mais grupos", "ANOVA de um fator"),
    a("Medida muito assimétrica ou em notas", c("Mann-Whitney (2 grupos)", "Kruskal-Wallis (k grupos)")),
    a("A resposta é uma categoria", "Qui-quadrado de independência"), sub)
  dois_cruzados <- list(a("Dois fatores e a interação", dois_fatores),
    a("Um fator e uma medida que acompanha a resposta, como o comprimento", "ANCOVA (Análise de Covariância)"))
  switch(plano,
    dic = list(a("Três ou mais tratamentos", "ANOVA de um fator"), a("Dois tratamentos", "Teste t de Student"),
      a("Os níveis são doses (números)", "Doses (polinômios ortogonais)"), sub, contagem),
    dbc = list(a("Comparar os tratamentos", dois_fatores, "Escolha “Blocos casualizados (DBC)” na tela."),
      a("Os níveis são doses (números)", "Doses (polinômios ortogonais)", "A tela aceita os blocos.")),
    dql = list(a("Comparar os tratamentos", dois_fatores, "Escolha “Quadrado latino (DQL)” na tela.")),
    fatorial = list(a("Dois fatores e a interação", dois_fatores),
      a("Os dois fatores são números, com três ou mais níveis cada", "Superfície de Resposta")),
    superficie = list(a("A combinação de melhor resposta", "Superfície de Resposta",
        "Na tela, marque “As combinações repetidas são unidades separadas (testar a falta de ajuste)”: aqui, cada repetição é outra unidade."),
      a("Vários indivíduos medidos em cada unidade", "Superfície de Resposta",
        "Antes, calcule a média de cada unidade: uma linha por unidade. Os indivíduos da mesma unidade não são repetições.")),
    fatorial_dbc = list(a("Dois fatores, a interação e os blocos", dois_fatores, "Informe a coluna dos blocos.")),
    split_plot = list(a("Fator da parcela, fator da subparcela e interação", "Parcelas subdivididas")),
    transversal = switch(variante %||% "um_fator",
      dois_fatores = dois_cruzados,
      sitios_categorias = list(a("Comparar as categorias, com o sítio como unidade", "ANOVA com subamostras"),
        a("Várias espécies ou várias medidas ao mesmo tempo", "PERMANOVA (várias respostas)", "Informe o sítio como unidade.")),
      tempo_fator = c(list(a("Só as ocasiões, sempre com unidades novas", "ANOVA de um fator")), dois_cruzados),
      c(um_fator, list(a("Várias espécies ou várias medidas ao mesmo tempo", "PERMANOVA (várias respostas)")))),
    longitudinal = list(
      a("Um grupo só, em três ou mais momentos", c("ANOVA de medidas repetidas", "Friedman (k grupos pareados)")),
      a("Um grupo só, em dois momentos", c("Teste t de Student", "Wilcoxon (pareado)"), "No teste t, escolha a forma pareada."),
      a("Comparar os grupos num valor por unidade, como o ganho de massa ou a taxa de crescimento",
        c("Teste t de Student", "ANOVA de um fator"),
        "Calcule esse valor antes. Se os grupos ocupam poucos sítios, use a ANOVA com subamostras, com o sítio como unidade."),
      a("Grupo × tempo num só modelo", character(), "A Trilha ainda não faz essa análise. Ela pede um modelo misto, ajustado no R.")),
    gradiente = switch(variante %||% "continuo",
      categoria = list(a("Comparar as retas dos grupos", "Linear Simples", "Marque “Ajustar uma reta por grupo”."),
        a("As retas são paralelas e interessa a diferença entre os grupos", "ANCOVA (Análise de Covariância)")),
      dois_eixos = list(a("O efeito de um gradiente muda com o outro, ou há curva", "Superfície de Resposta"),
        a("Os dois gradientes somam os seus efeitos", "Linear Múltipla")),
      list(a("A relação é uma reta", "Linear Simples"), curva, contagem)),
    monitoramento = c(
      list(a("Ver a série inteira, antes de qualquer conta", "Linhas para eixo ordenado", "Ponha a data no eixo horizontal.")),
      switch(variante %||% "unica",
        paralelas = list(a("Comparar dois ou mais grupos de pontos, com um valor por ponto, como a média do período", c("Teste t de Student", "ANOVA de um fator"),
          "Calcule esse valor antes: cada ponto conta uma vez, e cada grupo precisa de pelo menos dois pontos.")),
        covariavel = list(a("Ver a resposta e a covariável juntas", "Dispersão e tendência", "É só para olhar."),
          a("Testar se a resposta acompanha a covariável", character(), "A Trilha ainda não faz essa análise para séries. A correlação e a reta comuns tratam cada data como independente e enganam quando as duas têm o mesmo ciclo do ano."))),
      list(a("Saber se a resposta aumenta ou diminui ao longo do tempo", "Tendência no tempo", paste0(
        "A planilha preenchida entra direto: na tela, a data é data_prevista",
        if (identical(variante, "paralelas")) " e os pontos são a coluna local. O resultado é a tendência da média dos pontos, com a de cada um ao lado",
        ". São precisos pelo menos três anos. Não use a Linear Simples no lugar: ela não desconta a época do ano e trata cada data como independente.")))),
    impacto = switch(variante %||% "baci",
      ba = list(a("Um valor antes e um depois em cada unidade", c("Teste t de Student", "Wilcoxon (pareado)"), "No teste t, escolha a forma pareada.")),
      ci = list(a("Uma resposta por área", "Teste t de Student"),
        a("Vários sítios em cada área, com a área como unidade", "ANOVA com subamostras"),
        a("Uma só área impactada", character(), "Não há repetição do impacto: descreva a diferença, sem generalizar.")),
      baci = list(a("Comparar a mudança (depois menos antes) entre áreas impactadas e de referência", "Teste t de Student",
          "Calcule antes a mudança de cada área. São precisas pelo menos duas áreas em cada condição."),
        a("Várias campanhas em cada período num só modelo", character(), "A Trilha ainda não faz essa análise.")),
      baci_assimetrico = list(a("Uma só área impactada e várias referências", character(),
        "A Trilha não faz essa análise. Descreva a mudança da área impactada ao lado da mudança de cada referência."),
        a("Duas ou mais áreas impactadas", "Teste t de Student", "Compare a mudança (depois menos antes) de cada área."))),
    list())
}

# O delineamento experimental, pelo nome que o módulo usa por dentro.
planejamento_id_experimental <- function(design_type) if (identical(design_type, "DIC")) "dic" else
  if (identical(design_type, "DBC")) "dbc" else if (identical(design_type, "DQL")) "dql" else design_type %||% ""

# Em que menu está cada tela.
planejamento_menus <- function() c(
  "ANOVA de um fator" = "Testes Paramétricos", "Teste t de Student" = "Testes Paramétricos",
  "Doses (polinômios ortogonais)" = "Testes Paramétricos", "ANOVA com subamostras" = "Testes Paramétricos",
  "ANOVA de medidas repetidas" = "Testes Paramétricos", "ANOVA fatorial, DBC e DQL" = "Testes Paramétricos",
  "Parcelas subdivididas" = "Testes Paramétricos", "ANCOVA (Análise de Covariância)" = "Testes Paramétricos",
  "Mann-Whitney (2 grupos)" = "Testes Não Paramétricos", "Wilcoxon (pareado)" = "Testes Não Paramétricos",
  "Kruskal-Wallis (k grupos)" = "Testes Não Paramétricos", "Friedman (k grupos pareados)" = "Testes Não Paramétricos",
  "Qui-quadrado de independência" = "Frequências e Proporções",
  "Linhas para eixo ordenado" = "Explorar e Visualizar", "Dispersão e tendência" = "Explorar e Visualizar",
  "Linear Simples" = "Regressões Lineares e MLG", "Linear Múltipla" = "Regressões Lineares e MLG",
  "Superfície de Resposta" = "Regressões Lineares e MLG", "Tendência no tempo" = "Regressões Lineares e MLG",
  "Poisson e Binomial Negativa" = "Regressões Lineares e MLG",
  "Descobrindo o Modelo" = "Regressão Não Linear", "PERMANOVA (várias respostas)" = "Estatística Multivariada")

# O quadro "Depois da coleta": as mesmas linhas em todas as telas.
planejamento_analises_ui <- function(plano, variante = NULL) {
  itens <- planejamento_analises(plano, variante)
  if (!length(itens)) return(NULL)
  menus <- planejamento_menus()
  shiny::div(class = "plano-analises",
    style = "border:1px solid #b9d7d8;border-left:4px solid #2E7D8F;border-radius:8px;background:#f1f8f8;padding:9px 12px;margin:0 0 12px;font-size:13px;line-height:1.4;",
    shiny::strong(class = "plano-analises-titulo", style = "color:#0F3B5F;", shiny::icon("calculator"), " Depois da coleta, na Trilha"),
    shiny::tags$ul(style = "margin:4px 0 0;padding-left:18px;", lapply(itens, function(item) shiny::tags$li(
      paste0(item$quando, ": "),
      if (length(item$telas)) shiny::tagList(lapply(seq_along(item$telas), function(i) shiny::tagList(
        if (i > 1L) " ou ", shiny::tags$b(.noWS = "after", title = paste0("Menu ", menus[[item$telas[[i]]]]), item$telas[[i]]))), ". "),
      item$nota))))
}
