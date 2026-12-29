# Laboratório de conceitos — Um modelo, vários testes
# ----------------------------------------------------
# O teste t e a ANOVA de um fator são o mesmo lm() que a regressão: muda só o
# tipo de x. Duas abas nesta versão:
#   - Dois grupos: x vale 0 (controle) ou 1 (ração nova); a reta passa pelas duas
#     médias, o intercepto é a média do controle e a inclinação é a diferença
#     entre as médias. O t da inclinação é o t de Student.
#   - Vários grupos: cada coeficiente do lm() é o "salto" da média de um grupo em
#     relação ao grupo de referência. Trocar a referência muda os saltos, mas não
#     as médias nem o F.
# Os dados são artificiais (peso final de tilápias por ração) e usam o sorteio
# dos simuladores (lab_simular_cenario, em mod_laboratorio.R). Não usa a base
# importada e nunca entra na Comunicação de resultados.

lab_ml_cores <- c("#0F3B5F", "#2E7D8F", "#E89B3C", "#62B6B7")
lab_ml_racoes <- c("Ração A", "Ração B", "Ração C", "Ração D")

# Amostra artificial: média exata de cada grupo, salvo com a variação de amostragem.
lab_ml_dados <- function(rotulos, medias, desvio, n, fiel, rodada, semente) {
  lab_simular_cenario(list(rotulos = rotulos, medias = medias, desvios = rep(desvio, length(rotulos)),
    n = n, forma = "normal", fiel = fiel, rodada = rodada), semente)
}

# Um número com sinal, para escrever o salto ("+30,0" ou "−12,5").
lab_ml_sinal <- function(x, casas = 1) {
  x <- round(x, casas)
  paste0(if (x > 0) "+" else if (x < 0) "−" else "", lab_num(abs(x), casas))
}

# ---- Cálculos ------------------------------------------------------------------

# Dois grupos: o lm(valor ~ x), com x = 0/1, e o t de Student lado a lado.
lab_ml_dois <- function(dados) {
  dados$x <- as.integer(dados$grupo) - 1L
  modelo <- stats::lm(valor ~ x, data = dados)
  coefs <- summary(modelo)$coefficients
  student <- stats::t.test(valor ~ grupo, data = dados, var.equal = TRUE)
  medias <- tapply(dados$valor, dados$grupo, mean)
  list(dados = dados, medias = medias, b0 = unname(coefs[1, 1]), b1 = unname(coefs[2, 1]),
    t_lm = unname(coefs[2, 3]), p_lm = unname(coefs[2, 4]),
    t_student = unname(student$statistic), p_student = student$p.value)
}

# Vários grupos: os coeficientes do lm(valor ~ grupo) com a referência escolhida.
lab_ml_saltos <- function(dados, referencia) {
  grupos <- levels(dados$grupo)
  if (is.null(referencia) || !referencia %in% grupos) referencia <- grupos[1]
  dados$grupo <- stats::relevel(dados$grupo, ref = referencia)
  modelo <- stats::lm(valor ~ grupo, data = dados)
  coefs <- stats::coef(modelo)
  medias <- vapply(split(dados$valor, dados$grupo), mean, numeric(1))[grupos]
  saltos <- stats::setNames(rep(0, length(grupos)), grupos)
  saltos[sub("^grupo", "", names(coefs)[-1])] <- coefs[-1]
  tabela_anova <- stats::anova(modelo)
  # Codificação 0/1 que o R monta: uma coluna por grupo que não é a referência.
  outros <- setdiff(grupos, referencia)
  matriz <- data.frame(grupo = grupos, intercepto = 1L,
    vapply(outros, function(g) as.integer(grupos == g), integer(length(grupos))), check.names = FALSE)
  names(matriz)[-(1:2)] <- outros
  list(referencia = referencia, intercepto = unname(coefs[1]), medias = medias, saltos = saltos,
    F = tabela_anova[["F value"]][1], p = tabela_anova[["Pr(>F)"]][1], gl = tabela_anova$Df, matriz = matriz)
}

# ---- Gráficos -------------------------------------------------------------------

lab_ml_tema <- function() {
  ggplot2::theme_minimal(base_size = 13) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 13), plot.title.position = "plot",
      plot.subtitle = ggplot2::element_text(colour = "#495057", size = 10.5),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank())
}

# Espalhamento lateral fixo (sem sorteio), como nos simuladores.
lab_ml_espalhar <- function(grupo, largura = 0.2) {
  ordem <- stats::ave(seq_along(grupo), grupo, FUN = seq_along)
  ((ordem %% 7) / 6 - 0.5) * largura
}

# Dois grupos em x = 0 e x = 1. Com `reta`, a linha passa pelas duas médias e a
# seta mostra que a inclinação é a diferença entre elas.
lab_ml_grafico_dois <- function(r, rotulos, reta = TRUE) {
  d <- r$dados
  d$xp <- d$x + lab_ml_espalhar(d$grupo, 0.16)
  b0 <- r$b0; b1 <- r$b1
  rotulos_x <- paste0(rotulos, "\n(x = ", 0:1, ")")
  # A reta tracejada passa dos dois grupos: a escala a inclui, ou ela some.
  faixa_y <- range(c(d$valor, b0, b0 + b1, if (reta) c(b0 - 0.35 * b1, b0 + 1.35 * b1)))
  folga <- diff(faixa_y) * 0.08
  g <- ggplot2::ggplot() +
    ggplot2::geom_point(data = d, ggplot2::aes(x = xp, y = valor, colour = grupo), alpha = 0.55, size = 2, show.legend = FALSE) +
    ggplot2::geom_segment(data = data.frame(x = 0:1, m = c(b0, b0 + b1)),
      ggplot2::aes(x = x - 0.16, xend = x + 0.16, y = m, yend = m), colour = "#0F3B5F", linewidth = 1.3)
  if (reta) {
    g <- g +
      # A reta estendida (tracejada) lembra que é uma reta de verdade: o lm() não sabe que x só vale 0 ou 1.
      ggplot2::annotate("segment", x = -0.35, xend = 1.35, y = b0 - 0.35 * b1, yend = b0 + 1.35 * b1,
        colour = "#E76F51", linewidth = 0.6, linetype = "dashed") +
      ggplot2::annotate("segment", x = 0, xend = 1, y = b0, yend = b0 + b1, colour = "#E76F51", linewidth = 1.2) +
      ggplot2::annotate("segment", x = 0, xend = 1.22, y = b0, yend = b0, colour = "#2E7D8F", linewidth = 0.6, linetype = "dotted") +
      ggplot2::annotate("segment", x = 1.22, xend = 1.22, y = b0, yend = b0 + b1, colour = "#E76F51", linewidth = 0.9,
        arrow = grid::arrow(length = grid::unit(0.22, "cm"), type = "closed")) +
      ggplot2::annotate("label", x = 1.25, y = b0 + b1 / 2, hjust = 0, size = 3.5, linewidth = 0, fill = "#FFFFFFDD",
        colour = "#E76F51", fontface = "bold", label = paste0("b1 = ", lab_ml_sinal(b1), "\n(inclinação =\ndiferença)")) +
      ggplot2::annotate("point", x = 0, y = b0, shape = 21, size = 3.6, fill = "#2E7D8F", colour = "black") +
      ggplot2::annotate("label", x = -0.05, y = b0, hjust = 1, size = 3.5, linewidth = 0, fill = "#FFFFFFDD",
        colour = "#2E7D8F", fontface = "bold", label = paste0("b0 = ", lab_num(b0, 1), "\n(intercepto)"))
  }
  g + ggplot2::scale_colour_manual(values = lab_ml_cores[c(1, 3)]) +
    ggplot2::scale_x_continuous(breaks = 0:1, labels = rotulos_x, limits = c(-0.75, 1.85)) +
    ggplot2::scale_y_continuous(limits = c(faixa_y[1] - folga, faixa_y[2] + folga)) +
    ggplot2::labs(title = if (reta) "A diferença entre as médias é a inclinação da reta" else "Dois grupos e suas médias",
      subtitle = if (reta) "Traço azul: média do grupo.\nLinha coral: a reta do lm(), que passa pelas duas médias."
        else "Traço azul: média do grupo. Ligue \"Mostrar como reta\" para ver o lm().",
      x = NULL, y = "Peso final (g)") +
    lab_ml_tema()
}

# Vários grupos: a linha tracejada é a média da referência (o intercepto) e cada
# seta é o salto de um grupo, o coeficiente que o lm() mostra para ele.
lab_ml_grafico_saltos <- function(dados, r) {
  grupos <- levels(dados$grupo)
  k <- length(grupos)
  d <- dados
  d$xp <- as.integer(d$grupo) + lab_ml_espalhar(d$grupo)
  resumo <- data.frame(grupo = factor(grupos, levels = grupos), x = seq_len(k),
    media = as.vector(r$medias), salto = as.vector(r$saltos), ref = grupos == r$referencia)
  setas <- resumo[!resumo$ref & abs(resumo$salto) > 1e-8, ]
  rotulos_x <- ifelse(resumo$ref, paste0(grupos, "\n(referência)"), grupos)
  faixa_y <- range(c(d$valor, resumo$media))
  folga <- diff(faixa_y) * 0.06
  ggplot2::ggplot() +
    ggplot2::annotate("segment", x = 0.55, xend = k + 0.45, y = r$intercepto, yend = r$intercepto,
      colour = "#2E7D8F", linewidth = 0.7, linetype = "dashed") +
    ggplot2::geom_point(data = d, ggplot2::aes(x = xp, y = valor, colour = grupo), alpha = 0.5, size = 2, show.legend = FALSE) +
    ggplot2::geom_segment(data = resumo, ggplot2::aes(x = x - 0.22, xend = x + 0.22, y = media, yend = media),
      colour = "#0F3B5F", linewidth = 1.3) +
    ggplot2::geom_segment(data = setas, ggplot2::aes(x = x + 0.28, xend = x + 0.28, y = r$intercepto, yend = media),
      colour = "#E76F51", linewidth = 0.9, arrow = grid::arrow(length = grid::unit(0.2, "cm"), type = "closed")) +
    ggplot2::geom_label(data = setas, ggplot2::aes(x = x + 0.32, y = (r$intercepto + media) / 2,
      label = vapply(salto, lab_ml_sinal, character(1))), hjust = 0, size = 3.6, linewidth = 0,
      fill = "#FFFFFFDD", colour = "#E76F51", fontface = "bold") +
    ggplot2::annotate("label", x = which(resumo$ref) - 0.28, y = r$intercepto, hjust = 1, vjust = -0.25, size = 3.4,
      linewidth = 0, fill = "#FFFFFFDD", colour = "#2E7D8F", fontface = "bold",
      label = paste0("Intercepto = ", lab_num(r$intercepto, 1))) +
    ggplot2::scale_colour_manual(values = rep(lab_ml_cores, length.out = k)) +
    ggplot2::scale_x_continuous(breaks = seq_len(k), labels = rotulos_x, limits = c(-0.25, k + 0.75)) +
    ggplot2::scale_y_continuous(limits = c(faixa_y[1] - folga, faixa_y[2] + folga)) +
    ggplot2::labs(title = "Cada coeficiente é um salto a partir da referência",
      subtitle = "Tracejado: média da referência (intercepto).\nSetas: o salto de cada ração até a sua média.",
      x = NULL, y = "Peso final (g)") +
    lab_ml_tema()
}

# ---- Peças da tela --------------------------------------------------------------

lab_ml_tabela <- function(cabecalho, linhas, destaque = integer(0)) {
  shiny::tags$table(class = "table table-sm lab-testes mb-2",
    shiny::tags$thead(shiny::tags$tr(lapply(cabecalho, shiny::tags$th))),
    shiny::tags$tbody(lapply(seq_along(linhas), function(i) shiny::tags$tr(
      class = if (i %in% destaque) "lab-teste-indicado" else NULL, lapply(linhas[[i]], shiny::tags$td)))))
}

lab_ml_codigo <- function(...) shiny::tags$pre(class = "lab-ml-codigo", paste(c(...), collapse = "\n"))

lab_ml_layout <- function(ns, controles, titulo_grafico, titulo_lado) {
  shiny::tagList(bslib::layout_columns(
    col_widths = bslib::breakpoints(sm = 12, lg = c(5, 7, 12), xxl = c(3, 5, 4)), fill = FALSE, class = "lab-simulador lab-modelo",
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("sliders"), " Experimente")),
      bslib::card_body(controles)),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("chart-column"), " ", titulo_grafico)),
      bslib::card_body(
        shiny::plotOutput(ns("grafico"), height = "340px", fill = FALSE),
        shiny::uiOutput(ns("leitura")))),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("code"), " ", titulo_lado)),
      bslib::card_body(shiny::uiOutput(ns("modelo"))))),
    shiny::tags$style(shiny::HTML("
      .lab-modelo .card-body { padding: 10px 14px; gap: 6px !important; }
      .lab-modelo .form-group { margin-bottom: 4px; }
      .lab-modelo .irs--shiny .irs-grid { display:none; }
      .lab-modelo .lab-grupo-linha { display:grid; grid-template-columns: 70px 1fr; gap: 0 10px; align-items:center; }
      .lab-modelo .lab-grupo-linha .form-group { margin-bottom: 0 !important; }
      .lab-modelo .lab-grupo-nome { font-weight: 700; color:#0F3B5F; font-size: 0.85rem; }
      .lab-modelo .lab-nota { font-size: 0.78rem; color:#6c757d; margin: 0 0 6px; line-height: 1.25; }
      .lab-modelo .lab-ml-titulo { font-weight: 700; color:#0F3B5F; font-size: 0.9rem; margin: 2px 0; }
      .lab-modelo .lab-testes { font-size: 0.85rem; }
      .lab-modelo .lab-testes td, .lab-modelo .lab-testes th { padding: 3px 4px; }
      .lab-modelo .lab-teste-indicado td { background:#E7F3F3; font-weight: 700; }
      .lab-modelo .lab-ml-codigo { font-size: 0.76rem; background:#F1F3F5; border-radius: 4px; padding: 6px 8px; margin: 0 0 6px; white-space: pre-wrap; }
      .lab-modelo .lab-ml-rodape { display:flex; flex-wrap: wrap; align-items:center; justify-content:space-between; gap:4px 8px; }
      .lab-modelo .lab-ml-rodape .form-group, .lab-modelo .lab-ml-rodape .checkbox { margin: 0; }")))
}

# Rodapé comum: variação de amostragem e nova simulação.
lab_ml_rodape <- function(ns) {
  shiny::div(class = "lab-ml-rodape",
    shiny::checkboxInput(ns("sorteio"), "Variação de amostragem", FALSE),
    shiny::actionButton(ns("nova_simulacao"), "Nova simulação", icon = shiny::icon("rotate"), class = "btn-primary btn-sm"))
}

# ---- Aba "Dois grupos" ----------------------------------------------------------

mod_lab_ml_dois_ui <- function(id) {
  ns <- shiny::NS(id)
  lab_ml_layout(ns, titulo_grafico = "Dois grupos, uma reta", titulo_lado = "O que o lm() diz",
    controles = shiny::tagList(
      shiny::p(class = "lab-nota", "Peso final de tilápias em tanques com a ração de sempre (controle) e com uma ração nova. Codifique o grupo como x = 0 ou 1 e o teste t vira uma regressão."),
      shiny::sliderInput(ns("media_1"), "Média do controle (g):", min = 200, max = 400, value = 300, step = 5, width = "100%"),
      shiny::sliderInput(ns("media_2"), "Média da ração nova (g):", min = 200, max = 400, value = 330, step = 5, width = "100%"),
      shiny::sliderInput(ns("desvio"), "Desvio-padrão dentro dos grupos (g):", min = 5, max = 80, value = 25, step = 1, width = "100%"),
      shiny::sliderInput(ns("n_por_grupo"), "Tanques em cada grupo:", min = 3, max = 30, value = 10, step = 1, width = "100%"),
      shiny::checkboxInput(ns("reta"), "Mostrar como reta (x = 0 e x = 1)", TRUE),
      lab_ml_rodape(ns)))
}

mod_lab_ml_dois_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    rotulos <- c("Controle", "Ração nova")
    resultado <- shiny::reactive({
      dados <- lab_ml_dados(rotulos, c(lab_valor(input, "media_1", 300), lab_valor(input, "media_2", 330)),
        lab_valor(input, "desvio", 25), lab_valor(input, "n_por_grupo", 10),
        fiel = !isTRUE(input$sorteio), rodada = lab_valor(input, "nova_simulacao", 0), semente = 20261212L)
      lab_ml_dois(dados)
    })
    output$grafico <- shiny::renderPlot(lab_ml_grafico_dois(resultado(), rotulos, reta = !isFALSE(input$reta)))
    output$leitura <- shiny::renderUI({
      r <- resultado()
      shiny::div(class = "alert alert-light border mt-2 mb-0", style = "font-size: 0.9rem;",
        shiny::tags$b("Leitura: "), paste0("o intercepto (b0 = ", lab_num(r$b0, 1), " g) é a média do controle, onde x = 0. ",
        "A inclinação (b1 = ", lab_ml_sinal(r$b1), " g) é quanto o peso muda quando x passa de 0 para 1: ",
        "a diferença entre as médias. Testar se a inclinação é zero é testar se as médias são iguais."))
    })
    output$modelo <- shiny::renderUI({
      r <- resultado()
      shiny::tagList(
        shiny::div(class = "lab-ml-titulo", "As médias"),
        lab_ml_tabela(c("Grupo", "Média (g)"), list(
          list(rotulos[1], lab_num(r$medias[1], 1)), list(rotulos[2], lab_num(r$medias[2], 1)),
          list("Diferença", lab_ml_sinal(r$medias[2] - r$medias[1]))), destaque = 3),
        shiny::div(class = "lab-ml-titulo", "Os coeficientes da reta"),
        lab_ml_tabela(c("Termo", "Valor", "t", "p"), list(
          list("Intercepto (b0)", lab_num(r$b0, 1), "", ""),
          list("x (b1)", lab_ml_sinal(r$b1), lab_num(r$t_lm), sub("^p ", "", lab_p(r$p_lm)))), destaque = 2),
        shiny::div(class = "lab-ml-titulo", "O teste t de Student"),
        shiny::p(class = "small mb-1", paste0("t = ", lab_num(r$t_student), "; ", lab_p(r$p_student), ".")),
        shiny::p(class = "lab-nota", "O mesmo t e o mesmo p da inclinação. O sinal sai trocado porque o t.test() faz controle − ração nova."),
        lab_ml_codigo(
          "# x: 0 = controle, 1 = ração nova",
          "modelo <- lm(peso ~ x, data = base)",
          "summary(modelo)",
          "t.test(peso ~ grupo, data = base,",
          "       var.equal = TRUE)"))
    })
    resultado
  })
}

# ---- Aba "Vários grupos" --------------------------------------------------------

mod_lab_ml_saltos_ui <- function(id) {
  ns <- shiny::NS(id)
  lab_ml_layout(ns, titulo_grafico = "As médias como saltos", titulo_lado = "O que o lm() diz",
    controles = shiny::tagList(
      shiny::p(class = "lab-nota", "Peso final de tilápias com rações diferentes. A ANOVA de um fator é um lm() com o grupo no lugar de x."),
      shiny::radioButtons(ns("grupos"), "Rações:", choices = c("3" = 3, "4" = 4), selected = 4, inline = TRUE),
      shiny::uiOutput(ns("medias_ui")),
      shiny::sliderInput(ns("desvio"), "Desvio-padrão dentro dos grupos (g):", min = 5, max = 80, value = 25, step = 1, width = "100%"),
      shiny::sliderInput(ns("n_por_grupo"), "Tanques em cada grupo:", min = 3, max = 30, value = 8, step = 1, width = "100%"),
      shiny::uiOutput(ns("referencia_ui")),
      shiny::checkboxInput(ns("matriz"), "Mostrar a codificação 0/1", FALSE),
      lab_ml_rodape(ns)))
}

mod_lab_ml_saltos_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    medias_padrao <- c(300, 330, 315, 285)
    rotulos <- shiny::reactive(lab_ml_racoes[seq_len(as.integer(lab_valor(input, "grupos", 4)))])
    output$medias_ui <- shiny::renderUI(shiny::tagList(
      shiny::div(class = "control-label", style = "font-weight:700; font-size:0.9rem;", "Média de cada ração (g):"),
      lapply(seq_along(rotulos()), function(i) shiny::div(class = "lab-grupo-linha",
        shiny::span(class = "lab-grupo-nome", rotulos()[i]),
        lab_slider(session, input, paste0("media_", i), medias_padrao[i], 200, 400, 5)))))
    output$referencia_ui <- shiny::renderUI({
      atual <- shiny::isolate(input$referencia)
      if (is.null(atual) || !atual %in% rotulos()) atual <- rotulos()[1]
      shiny::selectInput(session$ns("referencia"), "Grupo de referência (intercepto):", choices = rotulos(),
        selected = atual, selectize = FALSE, width = "100%")
    })
    dados <- shiny::reactive({
      k <- length(rotulos())
      medias <- vapply(seq_len(k), function(i) lab_valor(input, paste0("media_", i), medias_padrao[i]), numeric(1))
      lab_ml_dados(rotulos(), medias, lab_valor(input, "desvio", 25), lab_valor(input, "n_por_grupo", 8),
        fiel = !isTRUE(input$sorteio), rodada = lab_valor(input, "nova_simulacao", 0), semente = 20261213L)
    })
    resultado <- shiny::reactive(lab_ml_saltos(dados(), input$referencia))
    output$grafico <- shiny::renderPlot(lab_ml_grafico_saltos(dados(), resultado()))
    output$leitura <- shiny::renderUI({
      r <- resultado()
      outros <- setdiff(names(r$saltos), r$referencia)
      shiny::div(class = "alert alert-light border mt-2 mb-0", style = "font-size: 0.9rem;",
        shiny::tags$b("Leitura: "), paste0("o intercepto é a média da ", r$referencia, " (", lab_num(r$intercepto, 1), " g). ",
        "Cada outro coeficiente é o salto até a média de um grupo: ",
        paste0(outros, " ", vapply(r$saltos[outros], lab_ml_sinal, character(1)), collapse = "; "), ". ",
        "Troque a referência: os saltos mudam, mas as médias e o F continuam os mesmos."))
    })
    output$modelo <- shiny::renderUI({
      r <- resultado()
      grupos <- names(r$medias)
      linhas <- lapply(grupos, function(g) list(g, lab_num(r$medias[[g]], 1),
        if (g == r$referencia) paste0("Intercepto = ", lab_num(r$intercepto, 1)) else lab_ml_sinal(r$saltos[[g]])))
      matriz <- if (isTRUE(input$matriz)) {
        m <- r$matriz
        shiny::tagList(
          shiny::div(class = "lab-ml-titulo", "A codificação 0/1"),
          lab_ml_tabela(c("Grupo", "Intercepto", sub("^Ração ", "", names(m)[-(1:2)])),
            lapply(seq_len(nrow(m)), function(i) as.list(as.character(unlist(m[i, ])))), destaque = match(r$referencia, m$grupo)),
          shiny::p(class = "lab-nota", "A coluna B vale 1 nos tanques da Ração B e liga o salto dela; o mesmo para as outras. A referência não tem coluna: nela, só o intercepto vale."))
      }
      shiny::tagList(
        shiny::div(class = "lab-ml-titulo", "Médias e coeficientes"),
        lab_ml_tabela(c("Grupo", "Média (g)", "Coeficiente"), linhas, destaque = match(r$referencia, grupos)),
        matriz,
        shiny::div(class = "lab-ml-titulo", "A ANOVA do mesmo modelo"),
        shiny::p(class = "small mb-1", paste0("F(", r$gl[1], "; ", r$gl[2], ") = ", lab_num(r$F), "; ", lab_p(r$p), ".")),
        shiny::p(class = "lab-nota", "O F pergunta se todos os saltos podem ser zero ao mesmo tempo. Ele não depende da referência."),
        lab_ml_codigo(
          paste0("base$racao <- relevel(base$racao,"),
          paste0("  ref = \"", r$referencia, "\")"),
          "modelo <- lm(peso ~ racao, data = base)",
          "coef(modelo)   # intercepto e saltos",
          "anova(modelo)  # o F da ANOVA"))
    })
    resultado
  })
}
