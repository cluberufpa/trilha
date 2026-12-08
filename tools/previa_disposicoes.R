# Usa UTF-8 também nas instalações Windows sem locale herdado.
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
# Prévia isolada do Prompt 1: não altera os cinco módulos da aplicação.
# Execute na raiz: Rscript --vanilla tools/previa_disposicoes.R
library(shiny)
library(bslib)
source("inst/app/modules/mod_disposicao_unidades.R", encoding = "UTF-8")
source("inst/app/templates/funcoes_experimental_design.R", encoding = "UTF-8")
addResourcePath("disposicoes-assets", normalizePath("inst/app/www"))
ui <- page_fluid(theme = bs_theme(version = 5, bootswatch = "cerulean"),
  tags$head(tags$link(rel = "stylesheet", href = "disposicoes-assets/disposicao-unidades.css"), tags$style("body{background:#f3f7fb;padding:20px}.card{padding:16px}h3{color:#0f3b5f}")),
  h3("Disposição espacial · prévia da base compartilhada"),
  p("O sorteio DBC é feito uma vez ao abrir a prévia. As seis disposições recebem as mesmas unidades."),
  navset_card_tab(
    nav_panel("Configurações e croqui", div(class = "disp-previa-grade", card(
      selectInput("cenario", "Contrato de entrada", c("DBC · 4 blocos × 3 UEs" = "dbc", "Sem grupos · 11 UEs" = "sem", "Limite · 10 grupos × 8 UEs" = "limite", "Parcelas · 4 blocos × 6 subparcelas" = "parcelas")),
      checkboxInput("demonstrar_estados", "Demonstrar estados de alerta e bloqueio", FALSE),
      p(class = "small", "A demonstração de estados usa mensagens genéricas; as regras específicas serão fornecidas no segundo prompt."),
      mod_disposicao_unidades_ui("espacial")), card(mod_disposicao_unidades_croqui_ui("espacial")))),
    nav_panel("Ficha de campo", mod_disposicao_unidades_ficha_ui("espacial"))))
# Substitui apenas o caminho do CSS da prévia para o recurso local registrado.
ui <- htmltools::tagQuery(ui)$find("link")$each(function(tag, index) {
  if (identical(tag$attribs$href, "disposicao-unidades.css?v=1")) tag$attribs$href <- "disposicoes-assets/disposicao-unidades.css?v=1"
  tag
})$allTags()
server <- function(input, output, session) {
  # Faz o sorteio real uma única vez; os controles espaciais nunca o chamam.
  dbc <- gerar_delineamento_dbc("Tratamento", c("A", "B", "C"), 4, 4, 3, 42)
  # Guarda a tabela mínima com o mesmo vínculo grupo/tratamento.
  base <- data.frame(grupo = dbc$df$Bloco, ordem_no_grupo = rep(1:3, 4), tratamento = dbc$df$Tratamento, cor = dbc$df$Tratamento)
  # Oferece contratos de teste explícitos, sem inferir regras de delineamento.
  unidades <- reactive(switch(input$cenario,
    sem = data.frame(ordem_no_grupo = 1:11, tratamento = rep(c("A", "B", "C"), length.out = 11), cor = rep(c("A", "B", "C"), length.out = 11)),
    limite = data.frame(grupo = rep(1:10, each = 8), ordem_no_grupo = rep(1:8, 10), tratamento = rep(c("A1b2", "A2b1"), 40), cor = rep(c("A", "B"), 40)),
    parcelas = data.frame(grupo = rep(1:4, each = 6), ordem_no_grupo = rep(1:6, 4), tratamento = rep(c("A1b1", "A1b2", "A1b3", "A2b1", "A2b2", "A2b3"), 4), cor = rep(c("A", "B", "C"), 8), parcela = rep(paste0("B", rep(1:4, each = 2), "P", rep(1:2, 4)), each = 3)), base))
  # Fornece os metadados do contrato em leitura independente da seleção espacial.
  meta <- reactive(list(nome = switch(input$cenario, sem = "DIC (tabela de demonstração)", limite = "Teste de densidade", parcelas = "Parcelas (tabela de demonstração)", "DBC"), tem_grupos = input$cenario != "sem", rotulo_grupo = "Bloco", texto = if (input$cenario == "dbc") "Os tratamentos foram sorteados dentro de cada bloco, com semente 42." else "Tabela de demonstração do contrato da camada física.", cores = dbc$level_colors, semente = 42,
    estados = if (isTRUE(input$demonstrar_estados)) list(linear = list(estado = "alerta", mensagem = "Alerta de demonstração fornecido pelo contrato."), radial = list(estado = "indisponivel", mensagem = "Disposição bloqueada no contrato de demonstração.")) else list()))
  # Usa o mesmo resultado reativo no croqui e na ficha.
  mod_disposicao_unidades_server("espacial", unidades, meta, respostas = reactive(c("Peso", "Comprimento")), parametros_iniciais = list(linhas = 4, colunas = 3))
}
shiny::runApp(list(ui = ui, server = server), host = "127.0.0.1", port = if (length(commandArgs(TRUE))) as.integer(commandArgs(TRUE)[1]) else 4683L, launch.browser = FALSE)
