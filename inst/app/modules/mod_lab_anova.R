# Laboratório de Conceitos — Simulador da ANOVA
# ------------------------------------------------
# Dados artificiais para enxergar a ideia da ANOVA: diferenças entre as médias
# dos grupos competem com a variação dentro de cada grupo. O aluno escolhe 3 ou 4
# grupos, as médias, desvios-padrão iguais ou diferentes (homocedasticidade) e a
# forma da população (normal ou não), e vê os pressupostos e os três testes lado
# a lado. O núcleo comum ao teste t está em mod_laboratorio.R (lab_cenario_*).
# Não usa nem altera a base importada e nunca entra na Comunicação de Resultados.

mod_lab_anova_ui <- function(id) {
  ns <- shiny::NS(id)
  lab_simulador_layout(ns, lab_cenario_ui(ns,
    topo = shiny::radioButtons(ns("grupos"), "Grupos:", choices = c("3" = 3, "4" = 4), selected = 3, inline = TRUE)))
}

mod_lab_anova_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    rotulos <- shiny::reactive({
      k <- if (is.null(input$grupos)) 3L else as.integer(input$grupos)
      paste("Grupo", seq_len(k))
    })
    cenario <- lab_cenario_server(input, output, session, rotulos,
      medias_padrao = c(8, 10, 12, 14), desvios_padrao = c(1, 2, 3, 4))
    simulacao <- lab_simulador_saidas(input, output, cenario, semente = 20260922L,
      cores = c("#0F3B5F", "#2E7D8F", "#E89B3C", "#E76F51"), titulo = "ANOVA")
  })
}
