# Módulo: Descobrindo o Modelo. Que curva descreve melhor a relação?
#
# A tela ajusta a reta e as curvas do menu aos mesmos dados, pela ClaRa, e as
# ordena pelo AICc, que desconta os parâmetros a mais. É exploração: a tela não
# vai para o Projeto R. Escolhida a curva, ela se ajusta na tela própria, e é
# essa análise que se registra.
#
# Por que não o R² de cada ajuste: a potência e a exponencial se ajustam no
# logaritmo da resposta, e o R² delas é o do logaritmo. Não se compara com o de
# uma reta em gramas ou centímetros. O AICc tem o mesmo problema, mas com
# conserto exato: a soma 2 * sum(log(y)) o leva de volta à unidade da resposta
# (é o Jacobiano da transformação). O R² e o erro típico da tabela também são
# calculados na unidade da resposta, para todas.

# As candidatas, na ordem do menu. `no_log` diz se o ajuste é no logaritmo da
# resposta. Curva nova na ClaRa = uma entrada aqui. A cúbica fica de fora: com
# duas voltas, ela se amolda a quase tudo e não ajuda a escolher.
descobrir_candidatas <- list(
  reta            = list(nome = "Reta", cor = "#6B7280"),
  potencia        = list(nome = "Potência", cor = "#0F3B5F", no_log = TRUE),
  von_bertalanffy = list(nome = "Von Bertalanffy", cor = "#3A8F5C"),
  logistica       = list(nome = "Logística", cor = "#8E5EA2"),
  exponencial     = list(nome = "Exponencial", cor = "#E76F51", no_log = TRUE),
  logaritmica     = list(nome = "Logarítmica", cor = "#62B6B7"),
  polinomial      = list(nome = "Polinomial (grau 2)", cor = "#E89B3C", grau = 2L)
)

# A chamada da ClaRa de cada candidata: a que a tela roda e a que ela mostra.
descobrir_chamada <- function(id, resposta, preditor) {
  y <- exportacao_nome_clara(resposta); x <- exportacao_nome_clara(preditor)
  if (identical(id, "reta")) return(sprintf("relacionar_variaveis(base, resposta = %s, preditor = %s)", y, x))
  grau <- descobrir_candidatas[[id]]$grau
  sprintf("modelar_curva(base, resposta = %s, preditor = %s, curva = \"%s\"%s)", y, x, id,
          if (is.null(grau)) "" else sprintf(", grau = %d", grau))
}

# As medidas da comparação, sempre na unidade da resposta. `no_log`: o modelo
# foi ajustado em log(y).
descobrir_medidas <- function(modelo, y, no_log = FALSE) {
  previsto <- as.numeric(stats::fitted(modelo))
  if (no_log) previsto <- exp(previsto)
  n <- length(y)
  k <- length(stats::coef(modelo)) + 1  # os parâmetros e o desvio padrão dos resíduos
  aic <- stats::AIC(modelo) + if (no_log) 2 * sum(log(y)) else 0
  data.frame(parametros = k - 1,
             aicc = if (n > k + 1) aic + 2 * k * (k + 1) / (n - k - 1) else NA_real_,
             r2 = 1 - sum((y - previsto)^2) / sum((y - mean(y))^2),
             erro = sqrt(mean((y - previsto)^2)))
}

# Ajusta as candidatas. Devolve a tabela, da melhor para a pior, os modelos e o
# motivo das que não se aplicam a estes dados.
descobrir_comparar <- function(df, resposta, preditor) {
  base <- as.data.frame(df)
  ajustes <- lapply(names(descobrir_candidatas), function(id) tryCatch(
    clara_tela_avaliar(descobrir_chamada(id, resposta, preditor), list(base = base)),
    error = function(e) conditionMessage(e)))
  names(ajustes) <- names(descobrir_candidatas)
  falhou <- vapply(ajustes, is.character, logical(1))
  completas <- stats::complete.cases(base[c(resposta, preditor)])
  y <- base[[resposta]][completas]
  linhas <- lapply(names(ajustes)[!falhou], function(id) {
    r <- ajustes[[id]]
    p <- r$coeficientes
    valores <- if (identical(id, "reta")) c(a = stats::coef(r$modelo)[[1]], b = stats::coef(r$modelo)[[2]]) else
      stats::setNames(p$estimativa, p$parametro)
    cbind(id = id, curva = descobrir_candidatas[[id]]$nome,
          equacao = paste(names(valores), "=", curva_numero(valores), collapse = "; "),
          descobrir_medidas(r$modelo, y, isTRUE(descobrir_candidatas[[id]]$no_log)))
  })
  tabela <- do.call(rbind, linhas)
  if (!is.null(tabela)) {
    tabela <- tabela[order(tabela$aicc), ]
    tabela$delta <- tabela$aicc - tabela$aicc[1]
    rownames(tabela) <- NULL
  }
  list(resposta = resposta, preditor = preditor, n = sum(completas), tabela = tabela,
       modelos = lapply(ajustes[!falhou], `[[`, "modelo"), fora = unlist(ajustes[falhou]),
       dados = data.frame(x = base[[preditor]][completas], y = y))
}

# A leitura do delta, pelas faixas de Burnham e Anderson.
descobrir_leitura <- function(delta) {
  ifelse(is.na(delta), "Poucos dados para comparar",
         ifelse(delta == 0, "A melhor destas", ifelse(delta < 2, "Tão boa quanto a melhor",
                                                      ifelse(delta <= 10, "Menos apoio nos dados", "Quase sem apoio"))))
}

# O nome de uma candidata no meio de uma frase.
descobrir_nome <- function(id) c(
  reta = "a reta", potencia = "a potência", von_bertalanffy = "a de Von Bertalanffy", logistica = "a logística",
  exponencial = "a exponencial", logaritmica = "a logarítmica", polinomial = "a polinomial de grau 2")[id]

# A conclusão em frases.
descobrir_frases <- function(comparacao) {
  tabela <- comparacao$tabela
  empate <- tabela[which(tabela$delta < 2), ]
  if (!nrow(empate)) return("Há observações de menos para comparar curvas pelo AICc.")
  nomes <- unname(descobrir_nome(empate$id))
  if (nrow(empate) == 1L) {
    frase <- sprintf("Em %d observações, a melhor destas curvas foi %s.", comparacao$n, nomes)
    if (nrow(tabela) > 1L && is.finite(tabela$delta[2])) frase <- paste(frase, sprintf(
      "A segunda, %s, ficou %s pontos atrás.", descobrir_nome(tabela$id[2]), clara::formatar_numero(tabela$delta[2], 1)))
  } else {
    frase <- sprintf(paste("Em %d observações, %d curvas descrevem os dados igualmente bem, com menos de 2 pontos",
                           "de diferença: %s e %s. Fique com a que tem sentido para o seu fenômeno%s."),
                     comparacao$n, nrow(empate), paste(utils::head(nomes, -1L), collapse = ", "), utils::tail(nomes, 1L),
                     if (length(unique(empate$parametros)) > 1L)
                       sprintf("; se nenhuma tiver, com a mais simples, %s", nomes[which.min(empate$parametros)]) else "")
  }
  # O AICc julga a curva e também o modo como os pontos variam em torno dela. Se
  # a curva que passa mais perto dos pontos é outra, de outro tipo, isso é dito.
  no_log <- function(id) isTRUE(descobrir_candidatas[[id]]$no_log)
  perto <- tabela[which.min(tabela$erro), ]
  if (!is.element(perto$id, empate$id) && no_log(perto$id) != no_log(tabela$id[1]) &&
      perto$erro < 0.99 * tabela$erro[1]) frase <- paste(frase, sprintf(
    paste("A que passa mais perto dos pontos, porém, é %s (R² = %s, contra %s). A vantagem da primeira vem do modo",
          "como os pontos variam: nela, a variação %s. Se a outra tem mais sentido para o seu fenômeno, prefira-a."),
    descobrir_nome(perto$id), clara::formatar_numero(perto$r2, 3), clara::formatar_numero(tabela$r2[1], 3),
    if (no_log(tabela$id[1])) "aumenta junto com a resposta" else "é a mesma do começo ao fim"))
  frase
}

# Os pontos e as curvas escolhidas, só dentro da faixa medida.
descobrir_figura <- function(comparacao, quais) {
  quais <- intersect(comparacao$tabela$id, quais)
  faixa <- range(comparacao$dados$x)
  grade <- data.frame(seq(faixa[1], faixa[2], length.out = 300))
  names(grade) <- comparacao$preditor
  curvas <- do.call(rbind, lapply(quais, function(id) {
    y <- as.numeric(stats::predict(comparacao$modelos[[id]], newdata = grade))
    if (isTRUE(descobrir_candidatas[[id]]$no_log)) y <- exp(y)
    data.frame(x = grade[[1]], y = y, curva = descobrir_candidatas[[id]]$nome)
  }))
  virgula <- function(v) format(v, decimal.mark = ",", trim = TRUE, scientific = FALSE)
  figura <- ggplot2::ggplot(comparacao$dados, ggplot2::aes(x, y)) +
    ggplot2::scale_x_continuous(labels = virgula) + ggplot2::scale_y_continuous(labels = virgula) +
    ggplot2::geom_point(color = "#495057", alpha = 0.45, size = 2) +
    ggplot2::labs(x = comparacao$preditor, y = comparacao$resposta) +
    ggplot2::theme_minimal(base_size = 14) +
    ggplot2::theme(legend.position = "bottom")
  if (is.null(curvas)) return(figura)
  nomes <- vapply(descobrir_candidatas[quais], `[[`, character(1), "nome")
  curvas$curva <- factor(curvas$curva, levels = nomes)
  figura +
    ggplot2::geom_line(data = curvas, ggplot2::aes(color = curva), linewidth = 1.1) +
    ggplot2::scale_color_manual(name = NULL, values = stats::setNames(
      vapply(descobrir_candidatas[quais], `[[`, character(1), "cor"), nomes))
}

# O roteiro da comparação: as mesmas chamadas da ClaRa e a mesma conta.
descobrir_codigo <- function(comparacao) {
  ids <- names(descobrir_candidatas)[is.element(names(descobrir_candidatas), names(comparacao$modelos))]
  no_log <- ids[vapply(ids, function(id) isTRUE(descobrir_candidatas[[id]]$no_log), logical(1))]
  c("# Que curva descreve melhor a relação? As curvas, ajustadas pela ClaRa.",
    "# `base` é a base que a tela usou.",
    "library(clara)",
    "",
    sprintf("%-15s <- %s", ids, vapply(ids, descobrir_chamada, character(1),
                                       comparacao$resposta, comparacao$preditor)),
    "",
    "# O AICc: quanto menor, melhor. Ele premia o ajuste e desconta cada parâmetro",
    "# a mais. A potência e a exponencial se ajustam em log(y); a soma",
    "# 2 * sum(log(y)) leva o AICc delas para a unidade da resposta. Sem isso, a",
    "# comparação com as outras não vale.",
    sprintf("y <- na.omit(base[c(%s, %s)])[[1]]", encodeString(comparacao$resposta, quote = '"'),
            encodeString(comparacao$preditor, quote = '"')),
    "aicc <- function(resultado, no_log = FALSE) {",
    "  modelo <- resultado$modelo",
    "  k <- length(coef(modelo)) + 1  # os parâmetros e o desvio padrão dos resíduos",
    "  AIC(modelo) + 2 * k * (k + 1) / (length(y) - k - 1) + if (no_log) 2 * sum(log(y)) else 0",
    "}",
    "",
    "comparacao <- c(",
    paste0(sprintf("  %-15s = aicc(%s%s)", ids, ids, ifelse(is.element(ids, no_log), ", no_log = TRUE", "")),
           c(rep(",", length(ids) - 1L), "")),
    ")",
    "",
    "# A diferença para a melhor. Menos de 2 pontos: as curvas se equivalem.",
    "sort(comparacao - min(comparacao))")
}

mod_model_discovery_ui <- function(id) {
  ns <- NS(id)
  layout_columns(
    col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE,
    style = "grid-template-columns: 3fr 6fr 2.5fr !important; align-items:start !important;",
    card(
      fill = FALSE,
      card_header("Configuração — Descobrindo o Modelo"),
      card_body(
        style = "padding: 12px 15px;",
        helpText("Ajusta a reta e as curvas do menu aos mesmos dados e as compara."),
        selectInput(ns("var_y"), "Resposta (eixo vertical):", choices = NULL),
        selectInput(ns("var_x"), "Preditor (eixo horizontal):", choices = NULL),
        execucao_explicita_controles_ui(ns)
      )
    ),
    execucao_explicita_resultados_ui(ns, navset_card_tab(
      nav_panel(title = "Comparação", icon = icon("ranking-star"),
        card_body(
          uiOutput(ns("conclusao")),
          checkboxGroupInput(ns("curvas"), "Curvas na figura:", choices = character(), inline = TRUE),
          plotOutput(ns("figura"), height = "400px"),
          uiOutput(ns("tabela")))),
      nav_panel(title = "Script", icon = icon("code"),
        card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script")))))
    )),
    card(
      fill = FALSE,
      card_header("Como ler"),
      card_body(
        style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
        tags$ol(style = "padding-left:16px; margin:0;", lapply(c(
          "As curvas estão ordenadas pelo AICc, que mede o ajuste e desconta cada parâmetro a mais. A diferença é contada a partir da melhor.",
          "Menos de 2 pontos de diferença: as curvas se equivalem. Mais de 10: a de baixo quase não tem apoio nos dados.",
          "O R² e o erro típico estão na unidade da resposta, para todas. O R² sozinho não serve para escolher: ele quase sempre sobe com mais parâmetros.",
          "O AICc também julga como os pontos variam: na potência e na exponencial, os valores grandes variam mais. Por isso uma curva com R² um pouco menor pode vencer.",
          "A melhor da lista pode ser ruim. Olhe a figura e, na tela da curva, os resíduos.",
          "O sentido biológico decide junto: potência para peso e comprimento, Von Bertalanffy ou logística para crescimento.",
          "Cada linha deve ser um indivíduo. Com os mesmos animais medidos várias vezes, as diferenças de AICc saem exageradas."),
          tags$li)),
        div(class = "alert alert-light border small mt-3 mb-0", icon("file-export"),
            " Esta tela é para explorar. Escolhida a curva, abra-a no menu, execute e clique em ",
            strong("Adicionar ao Projeto R", .noWS = "after"), ".")
      )
    )
  )
}

mod_model_discovery_server <- function(id, data_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas com que a tela abre: comprimento ou peso por idade ou tempo e,
    # sem esses nomes, as primeiras numéricas.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      num <- names(df)[vapply(df, is.numeric, logical(1))]
      padrao <- curva_colunas_padrao(num, "von_bertalanffy")
      manter <- function(atual, padrao) if (!is.null(atual) && is.element(atual, num)) atual else padrao
      y <- manter(isolate(input$var_y), padrao$y)
      x <- manter(isolate(input$var_x), padrao$x)
      if (identical(x, y)) x <- setdiff(num, y)[1]
      escolhido <- function(v) if (length(v) && !is.na(v)) v else character()
      updateSelectInput(session, "var_y", choices = num, selected = escolhido(y))
      updateSelectInput(session, "var_x", choices = num, selected = escolhido(x))
    })

    parametros <- reactive(list(resposta = input$var_y %||% "", preditor = input$var_x %||% ""))
    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$preditor))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    comparacao_rv <- eventReactive(gatilho_execucao(), {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- curva_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- descobrir_comparar(df, p$resposta, p$preditor)
      validate(need(!is.null(r$tabela), paste("Nenhuma curva se ajustou a estes dados.", r$fora[[1]] %||% "")))
      r
    }, ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, comparacao_rv,
      nome_analise = "A comparação das curvas", gatilho_rv = gatilho_execucao, registravel = FALSE
    )

    # A figura abre com as três melhores; o pesquisador escolhe outras.
    observeEvent(comparacao_rv(), {
      tabela <- comparacao_rv()$tabela
      updateCheckboxGroupInput(session, "curvas", inline = TRUE,
                               choices = stats::setNames(tabela$id, tabela$curva),
                               selected = utils::head(tabela$id, 3L))
    })

    output$conclusao <- renderUI({
      r <- comparacao_rv(); req(r)
      div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;", descobrir_frases(r))
    })
    output$figura <- renderPlot({
      r <- comparacao_rv(); req(r)
      descobrir_figura(r, input$curvas)
    })
    output$tabela <- renderUI({
      r <- comparacao_rv(); req(r)
      tabela <- r$tabela
      tagList(
        clara_tela_titulo("Da melhor para a pior"),
        clara_tela_tabela(data.frame(
          Curva = tabela$curva,
          `Diferença no AICc` = clara::formatar_numero(tabela$delta, 1),
          `R²` = clara::formatar_numero(tabela$r2, 3),
          `Erro típico` = curva_numero(tabela$erro),
          Leitura = descobrir_leitura(tabela$delta),
          check.names = FALSE)),
        div(class = "small text-muted mb-2",
            sprintf("R² e erro típico (a raiz da média dos resíduos ao quadrado) na unidade de %s.", r$resposta)),
        clara_tela_titulo("Parâmetros"),
        clara_tela_tabela(data.frame(Curva = tabela$curva, Parâmetros = tabela$equacao, check.names = FALSE)),
        if (length(r$fora)) tagList(
          clara_tela_titulo("Não se aplicam a estes dados"),
          tags$ul(class = "small", lapply(names(r$fora), function(id)
            tags$li(strong(descobrir_candidatas[[id]]$nome), ": ", sub("(?<=[.]) .*$", "", r$fora[[id]], perl = TRUE)))))
      )
    })
    output$script <- renderText(paste(descobrir_codigo(comparacao_rv()), collapse = "\n"))

    invisible(list(comparacao = comparacao_rv, estado_execucao_ui = exec_ctrl$estado,
                   execucao_atualizada = exec_ctrl$atualizada))
  })
}
