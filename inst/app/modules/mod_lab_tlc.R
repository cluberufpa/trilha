# Laboratório de conceitos — Teorema do limite central
# -----------------------------------------------------
# Este visualizador é autocontido: ele simula populações simples e mostra como
# a distribuição das médias amostrais muda quando aumentamos o tamanho da amostra.

mod_lab_tlc_ui <- function(id) {
  ns <- shiny::NS(id)

  bslib::layout_columns(
    col_widths = bslib::breakpoints(sm = 12, lg = c(4, 8)),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("sliders"), " Experimente")),
      bslib::card_body(
        shiny::selectInput(
          ns("populacao"),
          "População de origem:",
          choices = c(
            "Uniforme: valores espalhados de modo regular" = "uniforme",
            "Exponencial: muitos valores pequenos e cauda longa" = "exponencial",
            "Binomial: contagens com chance fixa de sucesso" = "binomial"
          ),
          selected = "exponencial"
        ),
        shiny::sliderInput(ns("n"), "Observações em cada amostra (n):", min = 1, max = 100, value = 5, step = 1),
        shiny::sliderInput(ns("repeticoes"), "Número de amostras simuladas:", min = 100, max = 2000, value = 800, step = 100, sep = ""),
        lab_barra_ui(ns),
        shiny::actionButton(ns("nova_simulacao"), "Nova simulação", icon = shiny::icon("rotate"), class = "btn-primary"),
        shiny::tags$hr(),
        shiny::p(class = "small text-muted mb-0", "A população não muda. O que muda é quantas observações entram em cada média.")
      )
    ),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("bell"), " Médias amostrais")),
      bslib::card_body(
        shiny::plotOutput(ns("grafico"), height = "390px"),
        shiny::uiOutput(ns("leitura"))
      )
    )
  )
}

# As barras do histograma. A média de contagens só assume alguns valores (0, 1/n,
# 2/n...): a largura é um múltiplo de 1/n, ou sobram barras vazias no meio.
lab_tlc_quebras <- function(valores, n, contagem) {
  faixa <- range(valores)
  if (diff(faixa) == 0) return(faixa[1] + c(-0.5, 0.5) / n)
  if (!contagem) return(seq(faixa[1], faixa[2], length.out = 29))
  largura <- max(1, ceiling(diff(faixa) * n / 28)) / n
  seq(faixa[1] - 0.5 / n, faixa[2] + largura, by = largura)
}

mod_lab_tlc_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    parametros_populacao <- shiny::reactive({
      switch(
        input$populacao,
        uniforme = list(gerar = function(n) stats::runif(n), media = 0.5, desvio = sqrt(1 / 12), rotulo = "uniforme"),
        exponencial = list(gerar = function(n) stats::rexp(n, rate = 1), media = 1, desvio = 1, rotulo = "exponencial"),
        binomial = list(gerar = function(n) stats::rbinom(n, size = 10, prob = 0.2), media = 2, desvio = sqrt(10 * 0.2 * 0.8), rotulo = "binomial")
      )
    })

    medias_amostrais <- shiny::reactive({
      input$nova_simulacao
      p <- parametros_populacao()
      n <- input$n
      repeticoes <- input$repeticoes

      # A semente deixa cada configuração estável até o botão pedir outra rodada.
      set.seed(20260922L + input$nova_simulacao)
      medias <- vapply(seq_len(repeticoes), function(i) mean(p$gerar(n)), numeric(1))

      list(
        valores = medias,
        media_teorica = p$media,
        erro_padrao_teorico = p$desvio / sqrt(n),
        desvio_populacao = p$desvio,
        populacao = p$rotulo,
        contagem = identical(input$populacao, "binomial"),
        n = n,
        repeticoes = repeticoes
      )
    })

    output$explica_barra <- shiny::renderUI(lab_barra_explicacao(input$barra, medias = TRUE))

    output$grafico <- shiny::renderPlot({
      sim <- medias_amostrais()
      dados <- data.frame(media_amostral = sim$valores)
      # Barra preta sobre o histograma, centrada na média das médias.
      barra <- if (is.null(input$barra)) "ep" else input$barra
      centro <- mean(sim$valores)
      meia <- switch(barra, ep = sim$erro_padrao_teorico, dp = sim$desvio_populacao, ic = 1.96 * sim$erro_padrao_teorico)
      nome_barra <- switch(barra, ep = "± 1 erro-padrão (σ/√n)", dp = "± 1 desvio-padrão da população (σ)", ic = "faixa de 95% das médias (± 1,96 EP)")
      quebras <- lab_tlc_quebras(sim$valores, sim$n, sim$contagem)
      altura_max <- max(graphics::hist(sim$valores, breaks = quebras, plot = FALSE)$density, 1 / (sim$erro_padrao_teorico * sqrt(2 * pi)))
      altura_barra <- altura_max * 0.5
      limite_inferior <- min(dados$media_amostral, sim$media_teorica - 4 * sim$erro_padrao_teorico, centro - meia)
      limite_superior <- max(dados$media_amostral, sim$media_teorica + 4 * sim$erro_padrao_teorico, centro + meia)
      margem <- max((limite_superior - limite_inferior) * 0.08, 0.05)

      ggplot2::ggplot(dados, ggplot2::aes(x = media_amostral)) +
        ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)), breaks = quebras, fill = "#62B6B7", color = "white", linewidth = 0.25) +
        ggplot2::stat_function(fun = stats::dnorm, args = list(mean = sim$media_teorica, sd = sim$erro_padrao_teorico), color = "#E76F51", linewidth = 1.1) +
        ggplot2::geom_vline(xintercept = sim$media_teorica, color = "#0F3B5F", linetype = "dashed", linewidth = 0.8) +
        ggplot2::annotate("label", x = sim$media_teorica, y = Inf, label = "média verdadeira", vjust = 1.5, size = 3.2, fill = "white", color = "#0F3B5F") +
        ggplot2::annotate("errorbar", xmin = centro - meia, xmax = centro + meia, y = altura_barra,
          width = altura_max * 0.08, linewidth = 0.9, colour = "black", orientation = "y") +
        ggplot2::annotate("point", x = centro, y = altura_barra, shape = 23, size = 3.6, fill = "#E76F51", colour = "black", stroke = 0.6) +
        ggplot2::scale_x_continuous(labels = lab_eixo) +
        ggplot2::scale_y_continuous(labels = lab_eixo) +
        ggplot2::coord_cartesian(xlim = c(limite_inferior - margem, limite_superior + margem)) +
        ggplot2::labs(
          title = "Como se distribuem as médias das amostras?",
          subtitle = sprintf("%d amostras de tamanho n = %d, vindas de uma população %s", sim$repeticoes, sim$n, sim$populacao),
          x = "Média amostral",
          y = "Densidade",
          caption = paste0("Histograma: médias observadas. Linha coral: normal prevista pelo Teorema do limite central.\nBarra preta: ", nome_barra, ".")
        ) +
        ggplot2::theme_minimal(base_size = 13) +
        ggplot2::theme(
          plot.title = ggplot2::element_text(face = "bold", color = "#0F3B5F"),
          plot.subtitle = ggplot2::element_text(color = "#495057"),
          plot.caption = ggplot2::element_text(color = "#6C757D", hjust = 0),
          panel.grid.minor = ggplot2::element_blank()
        )
    })

    output$leitura <- shiny::renderUI({
      sim <- medias_amostrais()
      media_observada <- mean(sim$valores)
      desvio_observado <- stats::sd(sim$valores)
      perto_da_normal <- if (sim$n < 5) {
        "Com amostras tão pequenas, a forma ainda pode lembrar bastante a população de origem."
      } else if (sim$n < 30) {
        "A distribuição das médias já começa a se concentrar e a ganhar a forma de sino."
      } else {
        "As médias ficam mais concentradas e a aproximação normal tende a ficar bem visível."
      }

      shiny::tags$div(
        class = "alert alert-light border mt-2 mb-0",
        shiny::tags$p(style = "margin-bottom: 6px;", shiny::tags$b("O que observar: "), perto_da_normal),
        shiny::tags$p(
          style = "margin-bottom: 0; font-size: 0.9rem;",
          paste0(
            "A média das médias foi ", lab_num(media_observada, 3), "; a média verdadeira da população é ", lab_num(sim$media_teorica, 3),
            ". O desvio das médias simuladas foi ", lab_num(desvio_observado, 3), ", próximo do erro-padrão teórico de ", lab_num(sim$erro_padrao_teorico, 3), "."
          )
        )
      )
    })
  })
}
