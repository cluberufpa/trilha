# Módulo: ANCOVA (análise de covariância), pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a análise como o projeto vai rodar: monta o texto da chamada
# de comparar_medias(..., covariavel = ) com a mesma função do exportador
# (exportacao_ancova_clara_chamada()) e o avalia com a base da tela. O
# modelo é uma reta por grupo, todas com a mesma inclinação; os grupos são
# comparados pelas médias ajustadas, na média geral da covariável.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e
# as frases.
ancova_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "ancova", parametros = parametros)
  chamada <- exportacao_ancova_clara_chamada(item, "tela")
  resultado <- exportacao_clara_avaliar(chamada, list(base = df))
  list(
    parametros = parametros,
    chamada = chamada,
    resultado = resultado,
    efeito = clara::medir_efeito(resultado),
    textos = clara::escrever_resultados(resultado),
    versao_clara = as.character(utils::packageVersion("clara"))
  )
}

# A figura principal: a mesma de grafico_retas_paralelas() do roteiro; com
# retas_livres, a reta de cada grupo com a sua própria inclinação.
ancova_clara_figura <- function(r, retas_livres = FALSE) {
  chamada <- c("resultado |>",
               sprintf("  grafico_retas_paralelas(mostrar_retas_livres = %s)",
                       if (isTRUE(retas_livres)) "TRUE" else "FALSE"))
  exportacao_clara_avaliar(chamada, list(resultado = r$resultado))
}

# O que impede a ANCOVA antes de chamar a ClaRa, numa frase; NULL se nada.
ancova_validar <- function(df, p) {
  colunas <- c(p$resposta, p$fator, p$covariavel)
  if (length(colunas) < 3L || any(!nzchar(colunas))) return("Escolha a resposta, os grupos e a covariável.")
  if (!all(colunas %in% names(df))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A resposta, os grupos e a covariável precisam ser três colunas diferentes.")
  if (!is.numeric(df[[p$resposta]])) return("A resposta precisa ser numérica.")
  if (!is.numeric(df[[p$covariavel]])) return("A covariável precisa ser numérica: uma medida, como o peso inicial.")
  completos <- stats::complete.cases(df[, colunas, drop = FALSE])
  if (length(unique(df[[p$fator]][completos])) < 2L) return("O fator precisa de pelo menos dois grupos com dados.")
  if (sum(completos) < length(unique(df[[p$fator]][completos])) + 3L)
    return("Poucas observações completas para a ANCOVA.")
  NULL
}

ancova_titulo_secao <- function(texto) {
  tags$h6(texto, style = "color: #0F3B5F; font-weight: 700; margin: 14px 0 8px;")
}

mod_ancova_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste(
        "grid-template-columns: 3fr 6fr 2.5fr !important;",
        "align-items:start !important;"
      ),

      # Coluna 1: as variáveis e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — ANCOVA"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_y"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("var_fator"), "Grupos (fator):", choices = NULL),
            selectInput(ns("var_cov"), "Covariável (numérica):", choices = NULL),
            helpText("A ANCOVA compara a resposta entre os grupos com a covariável no mesmo valor para todos."),
            textInput(ns("rotulo_y"), "Rótulo da resposta (opcional):", placeholder = "ex.: Peso final (g)"),
            textInput(ns("rotulo_grupos"), "Rótulo dos grupos (opcional):", placeholder = "ex.: Ração"),
            textInput(ns("rotulo_cov"), "Rótulo da covariável (opcional):", placeholder = "ex.: Peso inicial (g)"),
            execucao_explicita_controles_ui(ns)
          )
        ),
        card(
          fill = FALSE,
          card_header("Relatório e Projeto R"),
          card_body(
            style = "padding: 12px 15px;",
            div(
              class = "alert alert-light border small mb-0",
              icon("file-export"), " ",
              "Baixe o Projeto R em ",
              strong("Comunicação de Resultados"), ". Execute a análise, clique em ",
              strong("Adicionar ao Projeto R"), " e escolha lá os componentes do relatório. ",
              "No RStudio, abra o projeto e use Render para gerar o relatório em Word."
            )
          )
        )
      ),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"),
          card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Gráfico", icon = icon("chart-line"),
          card_body(
            checkboxInput(ns("retas_livres"),
                          "Mostrar a reta de cada grupo com a sua própria inclinação (paralelismo)",
                          value = FALSE),
            plotOutput(ns("grafico"), height = "450px"))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"),
          card_body(
            plotOutput(ns("residuos"), height = "320px"),
            plotOutput(ns("qq"), height = "320px"))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(
            tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;",
                     verbatimTextOutput(ns("script")))))
      )),

      # Coluna 3: ajuda.
      card(
        fill = FALSE,
        card_header("Como ler"),
        card_body(
          style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li("Confira o paralelismo das retas nos pressupostos e no gráfico: sem ele, a diferença entre os grupos muda com a covariável."),
            tags$li("A tabela da ANCOVA (Tipo II) testa os grupos descontada a covariável."),
            tags$li("As médias ajustadas são as dos grupos com a covariável no mesmo valor (a média geral)."),
            tags$li("As letras comparam as médias ajustadas (Tukey)."))
        )
      )
    )
  )
}

mod_ancova_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    is_num <- function(df) names(df)[vapply(df, is.numeric, logical(1))]
    is_cat <- function(df) names(df)[vapply(df, function(x)
      is.character(x) || is.factor(x) || is.logical(x) ||
        (is.numeric(x) && length(unique(x[!is.na(x)])) <= 10), logical(1))]

    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      num <- is_num(df); cat <- is_cat(df)
      if (!length(cat)) cat <- names(df)
      manter <- function(atual, escolhas, padrao) if (!is.null(atual) && atual %in% escolhas) atual else padrao
      updateSelectInput(session, "var_y", choices = num,
                        selected = manter(isolate(input$var_y), num, num[1]))
      updateSelectInput(session, "var_cov", choices = num,
                        selected = manter(isolate(input$var_cov), num,
                                          if (length(num) > 1) num[2] else num[1]))
      updateSelectInput(session, "var_fator", choices = cat,
                        selected = manter(isolate(input$var_fator), cat, cat[1]))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      list(resposta = input$var_y %||% "", fator = input$var_fator %||% "",
           covariavel = input$var_cov %||% "",
           rotulo_resposta = trimws(input$rotulo_y %||% ""),
           rotulo_grupos = trimws(input$rotulo_grupos %||% ""),
           rotulo_covariavel = trimws(input$rotulo_cov %||% ""),
           nivel_confianca = 0.95)
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$fator), nzchar(p$covariavel))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- ancova_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(ancova_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A ANCOVA", gatilho_rv = gatilho_execucao
    )

    tabela_clara <- function(tabela) {
      flextable::htmltools_value(clara::exibir_tabela(tabela, tema = "cinza"))
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "efeito", "comparacoes")], use.names = FALSE)
      efeito <- r$efeito
      pressupostos <- resultado$pressupostos
      paralelo <- pressupostos$p[pressupostos$pressuposto == "Paralelismo das retas"] >= 0.05
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: ANCOVA, comparar_medias() com covariavel.",
                    r$versao_clara)),
        ancova_titulo_secao("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            paste(frases[nzchar(frases)], collapse = " ")),
        if (resultado$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por dados faltantes na resposta, nos grupos ou na covariável. Restaram %d observações.",
                  resultado$amostra$excluidas, resultado$amostra$usadas)),
        div(class = paste("alert py-2 small", if (isTRUE(paralelo)) "alert-light border" else "alert-warning"),
            textos$alerta),
        hr(),
        ancova_titulo_secao("Tabela da ANCOVA (soma de quadrados Tipo II)"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza",
                                                       nota = textos$nota_anova)),
        ancova_titulo_secao("Médias observadas e ajustadas"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza",
                                                        nota = textos$nota_tabela)),
        ancova_titulo_secao("Comparações de Tukey (médias ajustadas)"),
        tabela_clara(data.frame(
          Par = resultado$pares$comparacao,
          Diferença = clara::formatar_numero(resultado$pares$diferenca),
          IC = paste(clara::formatar_numero(resultado$pares$ic_inf), "a",
                     clara::formatar_numero(resultado$pares$ic_sup)),
          `p ajustado` = clara::formatar_p(resultado$pares$p_ajustado),
          check.names = FALSE)),
        ancova_titulo_secao("Tamanho de efeito dos grupos"),
        tabela_clara(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        ancova_titulo_secao("Pressupostos"),
        tabela_clara(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", textos$pressupostos)
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      ancova_clara_figura(r, retas_livres = isTRUE(input$retas_livres))
    })
    output$residuos <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_residuos(r$resultado)
    })
    output$qq <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_qq(r$resultado)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de comparar_medias().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "ancova", parametros = r$parametros)
      paste(c(
        "# A ANCOVA em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_ancova_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        "  grafico_retas_paralelas()",
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de comparar_medias() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        exportacao_clara_codigo(r$chamada, data_rv())
      ), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R, com as escolhas pelos nomes que o
    # exportador da ClaRa lê.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      p <- r$parametros
      linha <- resultado$anova[resultado$anova$fonte == p$fator, ]
      gl_residuos <- resultado$anova$gl[resultado$anova$fonte == "Resíduos"]
      list(
        analise_id = "ancova",
        tipo = "ancova",
        titulo = paste("ANCOVA:", p$resposta, "por", p$fator, "com", p$covariavel),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          estatistica = unname(linha$f),
          graus_liberdade = c(unname(linha$gl), unname(gl_residuos)),
          p_valor = unname(linha$p),
          n = as.integer(resultado$amostra$usadas),
          grupos = nrow(resultado$resumo),
          p_paralelismo = unname(resultado$pressupostos$p[3])
        ),
        codigo_r = codigo()
      )
    })

    invisible(list(
      resultado = resultado_rv,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
