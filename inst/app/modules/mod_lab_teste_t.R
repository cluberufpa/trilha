# Laboratório de Conceitos — Simulador do teste t
# --------------------------------------------------
# Dois grupos artificiais para ver a diferença de médias competir com a variação
# dentro dos grupos. Mesmos controles da ANOVA (médias, desvios-padrão iguais ou
# diferentes, forma da população); o núcleo comum está em mod_laboratorio.R.
# Não usa a base importada nem gera resultados.

mod_lab_teste_t_ui <- function(id) {
  ns <- shiny::NS(id)
  lab_simulador_layout(ns, lab_cenario_ui(ns, n_padrao = 15))
}

mod_lab_teste_t_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    rotulos <- shiny::reactive(c("Grupo A", "Grupo B"))
    cenario <- lab_cenario_server(input, output, session, rotulos,
      medias_padrao = c(10, 13), desvios_padrao = c(1, 4))
    simulacao <- lab_simulador_saidas(input, output, cenario, semente = 20260923L,
      cores = c("#0F3B5F", "#E89B3C"), titulo = "Teste t")
  })
}
