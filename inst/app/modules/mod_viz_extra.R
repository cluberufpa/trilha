# Linhas para eixo ordenado: um valor por data, ano ou posição, com uma linha por
# série. A figura vai ao Projeto R em R comum (exportacao_r_comum.R).

.ocean_pal <- c("#0F3B5F", "#2E7D8F", "#62B6B7", "#E89B3C", "#E76F51",
                "#8FBF9F", "#B5651D", "#9D8DF1", "#C44536", "#3D5A80")

viz_theme <- function(nome, legend_pos = "right") {
  base <- switch(nome,
                 "minimal" = theme_minimal(base_size = 14),
                 "classic" = theme_classic(base_size = 14),
                 "bw"      = theme_bw(base_size = 14),
                 "gray"    = theme_gray(base_size = 14),
                 "light"   = theme_light(base_size = 14),
                 theme_minimal(base_size = 14))
  base + theme(
    plot.title    = element_text(face = "bold", size = 16, color = "#0F3B5F"),
    plot.subtitle = element_text(size = 12, color = "#495057"),
    axis.title    = element_text(color = "#212529"),
    legend.position = legend_pos,
    legend.title  = element_text(face = "bold")
  )
}

viz_theme_select <- function(ns) {
  selectInput(ns("graph_theme"), "Tema do gráfico:",
              choices = c("Mínimo" = "minimal", "Clássico" = "classic",
                          "Preto e Branco" = "bw", "Cinza" = "gray", "Claro" = "light"),
              selected = "minimal")
}

viz_legend_select <- function(ns) {
  selectInput(ns("legend_pos"), "Posição da legenda:",
              choices = c("Direita" = "right", "Abaixo" = "bottom",
                          "Esquerda" = "left", "Acima" = "top", "Ocultar" = "none"),
              selected = "right")
}

mod_lines_ui <- function(id) {
  ns <- NS(id)
  tagList(
    colunas_analise(
      div(
        card(
          card_header("Configuração — Linhas"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_x"), "Eixo horizontal (data ou número em ordem):", choices = NULL),
            selectInput(ns("var_y"), "Eixo vertical (numérica):", choices = NULL),
            selectInput(ns("var_group"), "Uma linha por grupo (opcional):", choices = c("Nenhuma" = "none")),
            checkboxInput(ns("show_points"), "Marcar os pontos", value = TRUE),
            execucao_explicita_controles_ui(ns)
          )
        ),
        escolha_card_projeto()
      ),
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        id = ns("active_tab"),
        title = "Gráfico de Linhas:",
        nav_panel(
          title = "Visualização", icon = icon("chart-line"),
          card_body(
            style = "padding: 15px;",
            plotOutput(ns("plot"), height = "450px"),
            uiOutput(ns("observacoes_plotadas"))
          )
        )
      )),
      card(
        card_header("Rótulos e aparência"),
        card_body(
          style = "padding: 12px 15px;",
          textInput(ns("custom_title"), "Título do gráfico (opcional):", value = ""),
          textInput(ns("custom_label_x"), "Rótulo do eixo horizontal (opcional):", value = ""),
          textInput(ns("custom_label_y"), "Rótulo do eixo vertical (opcional):", value = ""),
          sliderInput(ns("line_w"), "Espessura da linha:", min = 0.4, max = 3, value = 1, step = 0.2),
          viz_theme_select(ns),
          viz_legend_select(ns)
        )
      )
    )
  )
}

mod_lines_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    observe({
      df <- data_rv(); req(df)
      num_cols <- names(df)[sapply(df, is.numeric)]
      all_cols <- names(df)
      cat_cols <- names(df)[sapply(df, function(c) is.factor(c) || is.character(c) || is.logical(c) || length(unique(c)) < 15)]
      if (length(num_cols) == 0) num_cols <- all_cols
      x_atual <- isolate(input$var_x)
      y_atual <- isolate(input$var_y)
      grupo_atual <- isolate(input$var_group %||% "none")
      if (is.null(x_atual) || !x_atual %in% all_cols) x_atual <- all_cols[1]
      if (is.null(y_atual) || !y_atual %in% num_cols) y_atual <- num_cols[1]
      if (!grupo_atual %in% c("none", cat_cols)) grupo_atual <- "none"
      updateSelectInput(session, "var_x", choices = all_cols, selected = x_atual)
      updateSelectInput(session, "var_y", choices = num_cols, selected = y_atual)
      updateSelectInput(session, "var_group", choices = c("Nenhuma" = "none", cat_cols), selected = grupo_atual)
    })

    assinatura_execucao <- reactive({
      req(input$var_x, input$var_y)
      execucao_assinatura(
        input,
        c("var_x", "var_y", "var_group", "show_points", "line_w",
          "graph_theme", "legend_pos", "custom_title", "custom_label_x",
          "custom_label_y"),
        revisao_execucao()
      )
    })

    observeEvent(list(input$var_x, input$var_y), {
      req(input$var_x, input$var_y)
      updateTextInput(session, "custom_title", value = paste(input$var_y, "ao longo de", input$var_x))
      updateTextInput(session, "custom_label_x", value = input$var_x)
      updateTextInput(session, "custom_label_y", value = input$var_y)
    })

    # Contagem honesta das observações do gráfico: o ggplot2 descartaria as
    # linhas incompletas com um aviso discreto. A ANOVA já informa exclusões;
    # o gráfico de linhas passa a fazer o mesmo.
    observacoes_grafico <- reactiveVal(NULL)

    make_plot <- eventReactive(gatilho_execucao(), {
      df <- data_rv(); req(df, input$var_x, input$var_y)
      req(input$var_x %in% names(df), input$var_y %in% names(df))
      grp <- input$var_group
      has_grp <- !is.null(grp) && grp != "none" && grp %in% names(df)

      colunas <- c(input$var_x, input$var_y, if (has_grp) grp)
      completos <- stats::complete.cases(df[unique(colunas)])
      observacoes_grafico(list(n = sum(completos), descartadas = sum(!completos)))
      if (!sum(completos))
        stop("Nenhuma observação tem os dois eixos preenchidos. Trate os dados faltantes antes de montar o gráfico.",
             call. = FALSE)
      df <- df[completos, , drop = FALSE]
      if (has_grp) df[[grp]] <- as.factor(df[[grp]])

      title_val <- if (nzchar(input$custom_title)) input$custom_title else paste(input$var_y, "x", input$var_x)
      xlab <- if (nzchar(input$custom_label_x)) input$custom_label_x else input$var_x
      ylab <- if (nzchar(input$custom_label_y)) input$custom_label_y else input$var_y

      if (has_grp) {
        p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]],
                            color = .data[[grp]], group = .data[[grp]])) +
          geom_line(linewidth = input$line_w)
        if (isTRUE(input$show_points)) p <- p + geom_point(size = 2.4)
        p <- p + scale_color_manual(values = .ocean_pal)
      } else {
        p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]], group = 1)) +
          geom_line(linewidth = input$line_w, color = "#0F3B5F")
        if (isTRUE(input$show_points)) p <- p + geom_point(size = 2.4, color = "#2E7D8F")
      }
      p + viz_theme(input$graph_theme, input$legend_pos) +
        labs(title = title_val, x = xlab, y = ylab, color = if (has_grp) grp else NULL)
    }, ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, make_plot,
      nome_analise = "O gráfico de linhas",
      gatilho_rv = gatilho_execucao
    )

    output$plot <- renderPlot({ make_plot() })

    output$observacoes_plotadas <- renderUI({
      make_plot()
      info <- observacoes_grafico()
      if (is.null(info)) return(NULL)
      classe <- if (info$descartadas > 0) "alert-warning" else "alert-light border"
      div(
        class = paste("alert py-2 small mt-2 mb-0", classe),
        icon(if (info$descartadas > 0) "filter" else "circle-check"),
        sprintf(
          " %d observação(ões) plotada(s); %d descartada(s) por dados faltantes em %s ou %s.",
          info$n, info$descartadas, input$var_x %||% "X", input$var_y %||% "Y"
        )
      )
    })

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      grafico <- make_plot()
      req(grafico, input$var_x, input$var_y)
      grupo <- input$var_group %||% "none"
      titulo <- if (nzchar(input$custom_title %||% "")) input$custom_title else
        paste(input$var_y, "ao longo de", input$var_x)
      list(
        analise_id = "lines",
        tipo = "grafico_linhas",
        titulo = titulo,
        parametros = list(
          x = input$var_x,
          y = input$var_y,
          grupo = grupo,
          mostrar_pontos = isTRUE(input$show_points),
          espessura_linha = input$line_w,
          tema = input$graph_theme,
          posicao_legenda = input$legend_pos,
          titulo_grafico = titulo,
          rotulo_x = input$custom_label_x,
          rotulo_y = input$custom_label_y
        ),
        saidas_disponiveis = c("grafico"),
        resultado_resumo = list(
          x = input$var_x, y = input$var_y, grupo = grupo,
          n = as.integer((observacoes_grafico()$n) %||% NA_integer_),
          descartadas = as.integer((observacoes_grafico()$descartadas) %||% NA_integer_)
        )
      )
    })

    invisible(list(
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
