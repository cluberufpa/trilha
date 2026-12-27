# As escolhas comuns às telas que partem de uma distância
# -----------------------------------------------------------------------------
# PCoA e NMDS (mod_escalonamentos.R), PERMANOVA (mod_permanova.R) e os
# agrupamentos (mod_agrupamentos.R; o k-means, só na lista das variáveis).
#
# Duas peças:
#  - a lista das variáveis, com um jeito de marcar de uma vez dezenas de colunas
#    com o mesmo começo de nome (n_baetis, n_leuctra: uma coluna por espécie);
#  - a distância e, conforme ela, a padronização (medidas) ou a transformação
#    (abundâncias).
# pca_colunas(), pca_colunas_padrao() e pca_ler_rotulos() vêm de mod_pca.R.

# As distâncias, com o nome que o aluno lê.
distancia_opcoes <- c("Euclidiana (medidas)" = "euclidiana", "Manhattan (medidas)" = "manhattan",
                      "Bray-Curtis (abundância de espécies)" = "bray_curtis",
                      "Jaccard (só presença e ausência)" = "jaccard")

distancia_de_especies <- function(distancia) is.element(distancia %||% "", c("bray_curtis", "jaccard"))

# Os começos de nome que se repetem em cinco colunas numéricas ou mais, com o
# número de colunas de cada um.
escolha_prefixos <- function(colunas) {
  comecos <- sub("_.*$", "_", colunas[grepl("^[^_]+_.", colunas)])
  contagem <- table(comecos)
  sort(contagem[contagem >= 5L], decreasing = TRUE)
}

# Se as variáveis marcadas são exatamente todas as colunas com um mesmo começo
# de nome, a chamada fica curta: starts_with("n_"). "" quando não são.
escolha_prefixo <- function(variaveis, colunas) {
  if (length(variaveis) < 8L) return("")
  comum <- variaveis[1]
  while (nzchar(comum) && !all(startsWith(variaveis, comum))) comum <- substr(comum, 1L, nchar(comum) - 1L)
  ate_o_traco <- sub("[^_]*$", "", comum)
  for (prefixo in unique(c(ate_o_traco, comum)))
    if (nzchar(prefixo) && setequal(colunas[startsWith(tolower(colunas), tolower(prefixo))], variaveis)) return(prefixo)
  ""
}

# A primeira sugestão da tela: uma base com muitas colunas de mesmo começo e
# muitos zeros parece de abundâncias, e pede a Bray-Curtis; as outras, medidas.
escolha_sugerir <- function(df, especies = TRUE) {
  colunas <- pca_colunas(df, "variaveis")
  if (!especies) return(list(variaveis = pca_colunas_padrao(colunas), distancia = "euclidiana"))
  prefixos <- escolha_prefixos(colunas)
  variaveis <- if (length(prefixos) && prefixos[[1]] >= 8L)
    colunas[startsWith(colunas, names(prefixos)[1])] else pca_colunas_padrao(colunas)
  x <- as.matrix(df[variaveis])
  abundancias <- length(variaveis) >= 8L && !any(x < 0, na.rm = TRUE) && mean(x == 0, na.rm = TRUE) > .2
  list(variaveis = variaveis, distancia = if (abundancias) "bray_curtis" else "euclidiana")
}

escolha_variaveis_ui <- function(ns) tagList(
  div(style = "max-height: 240px; overflow-y: auto;",
      checkboxGroupInput(ns("variaveis"), "Variáveis (duas ou mais):", choices = NULL)),
  div(class = "small text-muted mb-1", textOutput(ns("quantas_marcadas"))),
  div(class = "d-flex gap-2 mb-2",
      actionButton(ns("marcar_todas"), "Marcar todas", class = "btn-outline-secondary btn-sm"),
      actionButton(ns("desmarcar"), "Desmarcar", class = "btn-outline-secondary btn-sm")),
  selectInput(ns("prefixo"), "Marcar só as que começam com:", choices = c("(escolha)" = "")))

# O que a lista das variáveis faz sozinha: enche-se com a base, mantém as
# escolhas que ainda servem e marca de uma vez.
escolha_variaveis_server <- function(input, output, session, data_rv, especies = TRUE) {
  observeEvent(data_rv(), {
    df <- data_rv(); req(df)
    colunas <- pca_colunas(df, "variaveis")
    atuais <- intersect(isolate(input$variaveis), colunas)
    sugestao <- escolha_sugerir(df, especies)
    if (length(atuais) < 2L) {
      atuais <- sugestao$variaveis
      updateSelectInput(session, "distancia", selected = sugestao$distancia)
    }
    updateCheckboxGroupInput(session, "variaveis", choices = colunas, selected = atuais)
    prefixos <- escolha_prefixos(colunas)
    updateSelectInput(session, "prefixo", choices = c("(escolha)" = "",
      if (length(prefixos)) stats::setNames(names(prefixos), sprintf("%s (%d colunas)", names(prefixos), prefixos))))
    # Um nome escrito para uma coluna que saiu travaria a análise.
    if (length(setdiff(names(pca_ler_rotulos(isolate(input$rotulos))), names(df))))
      updateTextAreaInput(session, "rotulos", value = "")
  })
  observeEvent(input$marcar_todas, {
    req(data_rv())
    updateCheckboxGroupInput(session, "variaveis", selected = pca_colunas(data_rv(), "variaveis"))
  })
  observeEvent(input$desmarcar, updateCheckboxGroupInput(session, "variaveis", selected = character()))
  observeEvent(input$prefixo, {
    req(data_rv(), nzchar(input$prefixo))
    colunas <- pca_colunas(data_rv(), "variaveis")
    updateCheckboxGroupInput(session, "variaveis", selected = colunas[startsWith(colunas, input$prefixo)])
  }, ignoreInit = TRUE)
  output$quantas_marcadas <- renderText({
    n <- length(input$variaveis)
    if (n == 1L) "1 variável marcada" else paste(n, "variáveis marcadas")
  })
}

# Enche um seletor de coluna, mantendo a escolha que ainda serve.
escolha_coluna_atualizar <- function(session, input, campo, colunas, vazio = NULL, padrao = NULL) {
  atual <- isolate(input[[campo]]) %||% ""
  opcoes <- c(vazio, stats::setNames(colunas, colunas))
  updateSelectInput(session, campo, choices = opcoes, selected = if (is.element(atual, colunas)) atual else
    padrao %||% unname(opcoes)[1])
}

# A distância, com o que ela pede.
escolha_distancia_ui <- function(ns) tagList(
  selectInput(ns("distancia"), "Distância entre observações:", choices = distancia_opcoes),
  conditionalPanel("input.distancia == 'euclidiana' || input.distancia == 'manhattan'", ns = ns,
    radioButtons(ns("padronizar"), "Peso das variáveis:",
                 choices = c("O mesmo para todas (padronizar)" = "sim", "Mais para a que varia mais" = "nao")),
    helpText("Com unidades diferentes, padronize.")),
  conditionalPanel("input.distancia == 'bray_curtis'", ns = ns,
    radioButtons(ns("transformar"), "Valores muito altos:",
                 choices = c("Pesam menos (raiz quadrada)" = "raiz", "Pesam como estão" = "nenhuma"))))

# As escolhas de distância numa lista: só a que a distância usa.
escolha_distancia_ler <- function(input) {
  distancia <- input$distancia %||% "euclidiana"
  c(list(distancia = distancia),
    if (!distancia_de_especies(distancia)) list(padronizar = !identical(input$padronizar, "nao")),
    if (identical(distancia, "bray_curtis")) list(transformar = input$transformar %||% "raiz"))
}

escolha_setas_ler <- function(valor, padrao) {
  setas <- suppressWarnings(as.integer(valor %||% padrao))
  if (is.na(setas)) as.integer(padrao) else max(0L, min(setas, 20L))
}

# O que impede a conta antes de chamar a ClaRa, comum às duas telas.
escolha_validar <- function(df, p, papeis = character()) {
  if (length(p$variaveis) < 2L) return("Escolha duas variáveis ou mais.")
  papeis <- papeis[nzchar(papeis)]
  if (!all(is.element(c(p$variaveis, papeis), names(df)))) return("Selecione variáveis da base.")
  repetida <- intersect(papeis, p$variaveis)
  if (length(repetida)) return(paste0("A coluna ", repetida[1], " não pode estar entre as variáveis: ela tem outro papel."))
  estranhos <- setdiff(names(p$rotulos), names(df))
  if (length(estranhos)) return(paste0(
    "Nos nomes das colunas, ", estranhos[1], " não é uma coluna da base. Escreva coluna = Nome, um por linha."))
  NULL
}

# A tabela das conferências: a mesma nas duas telas.
escolha_conferencias_ui <- function(v) {
  inteiro <- !is.na(v$valor) & v$valor == round(v$valor)
  clara_tela_tabela(data.frame(`Verificação` = v$verificacao,
    Valor = ifelse(is.na(v$valor), "–", ifelse(inteiro, clara::formatar_numero(v$valor, 0),
                                               clara::formatar_numero(v$valor, 3))),
    Leitura = v$leitura, check.names = FALSE))
}

escolha_card_projeto <- function() card(
  fill = FALSE,
  card_header("Relatório e Projeto R"),
  card_body(style = "padding: 12px 15px;",
    div(class = "alert alert-light border small mb-0", icon("file-export"), " ",
        "Baixe o Projeto R em ", strong("Comunicação de Resultados"), ". Execute a análise, clique em ",
        strong("Adicionar ao Projeto R"), " e escolha lá os componentes do relatório. ",
        "No RStudio, abra o projeto e use Render para gerar o relatório em Word.")))
