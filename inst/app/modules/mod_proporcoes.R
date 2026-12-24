# Duas proporções independentes: a mesma receita calcula na tela e no Projeto R.
# Uma proporção e aderência têm tela própria, mod_proporcoes_referencia.R.
if (file.exists(file.path("..", "..", "R", "analises.R"))) {
  source(file.path("..", "..", "R", "analises.R"), encoding = "UTF-8", local = TRUE)
}

proporcoes_categoricas <- function(dados) {
  nomes <- names(dados)[vapply(dados, function(x) {
    is.factor(x) || is.character(x) || is.logical(x)
  }, logical(1))]
  nomes
}

proporcoes_codigo <- function(p) {
  texto <- function(x) encodeString(as.character(x), quote = '"')
  c(
    "# Dois grupos de unidades independentes; pares e blocos exigem outro procedimento.",
    sprintf("dados_validos <- dados[complete.cases(dados[c(%s, %s)]), c(%s, %s)]",
      texto(p$resposta), texto(p$grupo), texto(p$resposta), texto(p$grupo)),
    sprintf("tab <- table(dados_validos[[%s]], dados_validos[[%s]])", texto(p$resposta), texto(p$grupo)),
    sprintf("sucessos <- tab[%s, ]", texto(p$sucesso)),
    "totais <- colSums(tab)",
    sprintf("teste <- prop.test(sucessos, totais, correct = %s, conf.level = %s)",
      if (isTRUE(p$correcao)) "TRUE" else "FALSE", format(p$confianca, scientific = FALSE)),
    "fisher.test(tab)",
    "teste"
  )
}

mod_proporcoes_ui <- function(id) {
  ns <- shiny::NS(id)
  ajuda_desenho <- "Use somente quando cada linha representa uma unidade independente. Pares, medidas repetidas, blocos, estratos ou agrupamentos exigem outro procedimento."
  controles <- tagList(
    selectInput(ns("resposta"), "Resposta binária:", choices = NULL),
    selectInput(ns("grupo"), "Grupos a comparar:", choices = NULL),
    selectInput(ns("sucesso"), "Categoria considerada sucesso:", choices = NULL),
    numericInput(ns("confianca"), "Nível de confiança:", value = .95, min = .5, max = .999, step = .01),
    checkboxInput(ns("correcao"), "Usar correção de continuidade", value = FALSE)
  )
  tagList(
    mod_seletor_base_analise_ui(ns("base")),
    bslib::layout_sidebar(
      fill = FALSE, fillable = FALSE,
      sidebar = bslib::sidebar(
        width = 315,
        controles,
        radioButtons(ns("desenho"), "Delineamento:",
          c("Unidades independentes" = "independente", "Há pares, blocos, estratos ou agrupamentos" = "nao_atendido")),
        helpText(ajuda_desenho),
        actionButton(ns("executar"), "Executar análise", icon = icon("play"), class = "btn-primary")
      ),
      uiOutput(ns("status")),
      conditionalPanel(sprintf("output['%s'] === true", ns("pronto")),
        uiOutput(ns("narrativa")),
        plotOutput(ns("grafico"), height = "400px"),
        DT::DTOutput(ns("tabela")),
        tags$details(tags$summary("Ver verificações, código R e saída do console"),
          DT::DTOutput(ns("diagnosticos")),
          verbatimTextOutput(ns("codigo")),
          verbatimTextOutput(ns("console"))
        )
      ),
      bslib::card(
        bslib::card_header(icon("bookmark"), " Adicionar ao Projeto R"),
        bslib::card_body(mod_registrar_execucao_ui(ns("registrar")))
      )
    )
  )
}

mod_proporcoes_server <- function(id, dados_rv, registro_bases_rv,
                                  cache_bases_rv, revisao_origem_rv,
                                  registro_execucoes_rv, contador_execucoes_rv) {
  moduleServer(id, function(input, output, session) {
    seletor <- mod_seletor_base_analise_server(
      "base", dados_rv, registro_bases_rv, cache_bases_rv, revisao_origem_rv,
      finalidade_preferida = "geral", nome_analise = "Duas proporções"
    )
    resultado_rv <- reactiveVal(NULL)
    estado_rv <- reactiveVal(NULL)
    rodada_rv <- reactiveVal(0L)
    contexto_anterior <- reactiveVal(NULL)
    contexto <- reactive({
      ctx <- seletor$contexto()
      list(base_id = ctx$base_id, versao = ctx$versao_receita,
           revisao = revisao_origem_rv(), dados = seletor$dados())
    })
    observeEvent(contexto(), {
      if (identical(contexto(), contexto_anterior())) return()
      contexto_anterior(contexto())
      resultado_rv(NULL); estado_rv(NULL); rodada_rv(rodada_rv() + 1L)
    }, priority = 100)

    observe({
      dados <- seletor$dados(); req(is.data.frame(dados))
      categoricas <- proporcoes_categoricas(dados)
      atualizar <- function(campo, escolhas, padrao = 1L) {
        atual <- isolate(input[[campo]])
        if (is.null(atual) || !atual %in% escolhas) atual <- if (length(escolhas)) escolhas[min(padrao, length(escolhas))] else ""
        updateSelectInput(session, campo, choices = escolhas, selected = atual)
      }
      atualizar("resposta", categoricas)
      atualizar("grupo", setdiff(categoricas, input$resposta))
    })
    resposta_atual <- reactive({
      dados <- seletor$dados(); req(is.data.frame(dados))
      coluna <- input$resposta
      req(!is.null(coluna), nzchar(coluna), coluna %in% names(dados))
      unique(as.character(dados[[coluna]][!is.na(dados[[coluna]])]))
    })
    observe({
      niveis <- resposta_atual()
      atual <- isolate(input$sucesso)
      updateSelectInput(session, "sucesso", choices = niveis,
                        selected = if (length(atual) && atual %in% niveis) atual else niveis[1])
    })
    parametros <- reactive(list(
      resposta = input$resposta, grupo = input$grupo, sucesso = input$sucesso,
      confianca = input$confianca, correcao = isTRUE(input$correcao), desenho = input$desenho
    ))
    observeEvent(input$executar, {
      p <- tryCatch(parametros(), error = identity)
      if (inherits(p, "error")) {
        showNotification(conditionMessage(p), type = "warning", duration = 8); return()
      }
      resposta <- tryCatch(trilha_proporcao_duas(seletor$dados(), p), error = identity)
      if (inherits(resposta, "error")) {
        resultado_rv(NULL); estado_rv(NULL)
        showNotification(conditionMessage(resposta), type = "warning", duration = 9); return()
      }
      resultado_rv(resposta)
      estado_rv(list(
        analise_id = "proporcao_duas",
        tipo = "proporcao_duas",
        titulo = paste("Duas proporções:", p$sucesso, "por", p$grupo), parametros = p,
        saidas_disponiveis = intersect(names(resposta), c("narrativa", "tabela", "grafico", "diagnosticos", "console")),
        codigo_r = paste(proporcoes_codigo(p), collapse = "\n")
      ))
      rodada_rv(rodada_rv() + 1L)
      showNotification("Resultado disponível para adicionar ao Projeto R.", type = "message", duration = 4)
    })
    pronto <- reactive({
      contexto()
      !is.null(resultado_rv()) && !is.null(estado_rv())
    })
    output$pronto <- reactive(pronto())
    outputOptions(output, "pronto", suspendWhenHidden = FALSE)
    output$status <- renderUI({
      if (pronto()) return(NULL)
      div(class = "alert alert-light border", icon("circle-info"), " Escolha as variáveis, confirme o delineamento e execute a análise.")
    })
    output$narrativa <- renderUI({ req(pronto()); p(resultado_rv()$narrativa) })
    tabela_dt <- function(valor) {
      DT::datatable(valor, rownames = FALSE, options = list(pageLength = 15, scrollX = TRUE,
        language = list(search = "Buscar:", zeroRecords = "Nenhum resultado encontrado")))
    }
    output$tabela <- DT::renderDT({ req(pronto()); tabela_dt(resultado_rv()$tabela) })
    output$diagnosticos <- DT::renderDT({ req(pronto()); tabela_dt(resultado_rv()$diagnosticos) })
    output$grafico <- renderPlot({ req(pronto(), resultado_rv()$grafico); print(resultado_rv()$grafico) })
    output$codigo <- renderText({ req(pronto()); paste(proporcoes_codigo(estado_rv()$parametros), collapse = "\n") })
    output$console <- renderText({ req(pronto()); paste(resultado_rv()$console, collapse = "\n") })
    registro <- mod_registrar_execucao_server(
      "registrar", reactive(estado_rv()), seletor$contexto, registro_execucoes_rv,
      contador_execucoes_rv, revisao_origem_rv, registro_bases_rv, cache_bases_rv,
      "frequencias_duas", "Duas proporções", nova_configuracao_rv = rodada_rv
    )
    invisible(list(estado_execucao = estado_rv, resultado = resultado_rv, registro = registro, seletor = seletor))
  })
}
