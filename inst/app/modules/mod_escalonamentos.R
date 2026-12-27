# Módulo: PCoA e NMDS, os escalonamentos, pela ClaRa.
# Uma tela só, porque a pergunta é a mesma (que observações se parecem, pela
# distância escolhida?) e a comparação dos dois mapas faz parte da resposta.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a conta como o projeto vai rodar: monta o texto da chamada de
# explorar_semelhancas() com a mesma função do exportador
# (exportacao_escalonamento_clara_chamada()) e o avalia com a base da tela.
# Um grupo só colore os pontos. As decisões estão em docs/ESCALONAMENTOS.md.
# A lista das variáveis e a distância vêm de escolhas_distancia.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

escalonamento_clara_rodar <- function(df, parametros) clara_tela_rodar(
  exportacao_escalonamento_clara_chamada(list(tipo = "escalonamento", parametros = parametros), "tela"),
  df, parametros, efeito = FALSE)

escalonamento_clara_figura <- function(r) clara_tela_figura(
  exportacao_escalonamento_clara_figura(list(tipo = "escalonamento", parametros = r$parametros), "tela"), r$resultado)

mod_escalonamentos_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE,
      style = "grid-template-columns: 3fr 6fr 2.5fr !important; align-items:start !important;",
      div(
        card(fill = FALSE, card_header("Configuração — PCoA e NMDS"),
          card_body(style = "padding: 12px 15px;",
            escolha_variaveis_ui(ns),
            escolha_distancia_ui(ns),
            radioButtons(ns("metodo"), "Método:",
              choices = c("PCoA (métrico): mantém as distâncias" = "pcoa",
                          "NMDS (não métrico): mantém a ordem delas" = "nmds")),
            helpText("Na dúvida, comece pela PCoA. A aba O que conferir compara os dois."),
            radioButtons(ns("dimensoes"), "Dimensões:", choices = c("2" = "2", "3" = "3"), inline = TRUE),
            conditionalPanel("input.dimensoes == '3'", ns = ns,
              selectInput(ns("eixos"), "Eixos no mapa:", choices = c("1 e 2" = "1,2", "1 e 3" = "1,3", "2 e 3" = "2,3"))),
            hr(),
            selectInput(ns("grupo"), "Cores dos pontos (opcional):", choices = c("(nenhuma)" = "")),
            helpText("A espécie, o local ou a época. Não entra na conta."),
            checkboxInput(ns("contorno"), "Contornar os pontos de cada grupo", value = TRUE),
            numericInput(ns("setas"), "Setas de variáveis no mapa (0 = nenhuma):", value = 8, min = 0, max = 20, step = 1),
            textAreaInput(ns("rotulos"), "Nomes das colunas (opcional, um por linha):", rows = 3,
                          placeholder = "n_baetis = Baetis\ncondicao = Condição"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Mapa", icon = icon("diagram-project"),
          card_body(plotOutput(ns("mapa"), height = "560px"),
                    div(class = "small text-muted",
                        "Pontos próximos são observações parecidas. O sentido dos eixos é arbitrário: um mapa ",
                        "espelhado diz o mesmo."))),
        nav_panel(title = "O que conferir", icon = icon("list-check"),
          card_body(uiOutput(ns("conferir_ui")),
                    clara_tela_titulo("O mapa contra as distâncias"),
                    plotOutput(ns("ajuste"), height = "380px"),
                    div(class = "small text-muted",
                        "Um ponto por par de observações. Quanto mais perto da linha, melhor o mapa conta as distâncias."))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li("A conta parte da distância entre cada par de observações e as põe num mapa em que as parecidas ficam perto."),
            tags$li("Na PCoA, cada eixo diz quanto da variação mostra. Se os dois mostram pouco, o mapa conta só parte da história."),
            tags$li("No NMDS, os eixos não têm porcentagem. O stress diz quanto a ordem das distâncias se perdeu: até 0,1, bom; até 0,2, serve para a visão geral; acima, o mapa engana."),
            tags$li("Stress perto de zero não é elogio: costuma ser falta de dados, ou uma observação muito diferente que junta as outras."),
            tags$li("As setas apontam para onde cada variável cresce. Em amostras de espécies, é onde ela é mais abundante.")),
          hr(),
          strong("Que distância?"),
          p(class = "mb-2", "Medidas do corpo ou da água: euclidiana. Contagens de muitas espécies, com muitos zeros: Bray-Curtis, ",
            "que não lê a ausência nas duas amostras como semelhança. Só a lista de quem está presente: Jaccard."),
          strong("PCoA, NMDS ou PCA?"),
          p(class = "mb-2", "Com a distância euclidiana, a PCoA é a PCA: use a PCA, que dá também as cargas. Com as outras, ",
            "comece pela PCoA; o NMDS ajuda quando os primeiros eixos dela mostram pouco."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Quer testar se os grupos diferem: a análise é a PERMANOVA, com as mesmas distâncias."),
            tags$li("Quer formar grupos: use o agrupamento hierárquico, que aceita as mesmas distâncias."),
            tags$li("Várias linhas do mesmo local e época: resuma-as antes, numa base derivada, para um ponto por amostra."))))
    )
  )
}

mod_escalonamentos_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    escolha_variaveis_server(input, output, session, data_rv)
    observeEvent(data_rv(), {
      req(data_rv())
      escolha_coluna_atualizar(session, input, "grupo", pca_colunas(data_rv(), "grupo"), c("(nenhuma)" = ""))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      variaveis <- as.character(input$variaveis %||% character())
      dimensoes <- as.integer(input$dimensoes %||% 2L)
      c(list(variaveis = variaveis,
             prefixo = escolha_prefixo(variaveis, names(data_rv())),
             metodo = input$metodo %||% "pcoa"),
        escolha_distancia_ler(input),
        list(dimensoes = dimensoes,
             eixos = if (dimensoes == 2L) c(1L, 2L) else as.integer(strsplit(input$eixos %||% "1,2", ",")[[1]]),
             grupo = as.character(input$grupo %||% ""),
             contorno = isTRUE(input$contorno),
             setas = escolha_setas_ler(input$setas, 8L),
             rotulos = pca_ler_rotulos(input$rotulos),
             titulo_grafico = trimws(input$titulo_grafico %||% "")))
    })
    assinatura_execucao <- reactive({
      p <- parametros()
      req(length(p$variaveis) > 0L)
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- escolha_validar(df, p, p$grupo)
      validate(need(is.null(problema), problema))
      r <- tryCatch(escalonamento_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "O mapa das distâncias", gatilho_rv = gatilho_execucao)

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: explorar_semelhancas().", r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(c(textos$amostra, textos$ajuste, textos$cargas))),
        lapply(textos$alerta[nzchar(textos$alerta)], function(a)
          div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo("As variáveis e os eixos do mapa"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites)))
    })
    output$mapa <- renderPlot({ r <- resultado_rv(); req(r); escalonamento_clara_figura(r) })
    output$ajuste <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_residuos(r$resultado) })

    output$conferir_ui <- renderUI({
      r <- resultado_rv(); req(r)
      caminhos <- r$resultado$caminhos
      casas <- function(x, n) ifelse(is.na(x), "–", clara::formatar_numero(x, n))
      variaveis <- r$resultado$variaveis
      faltam <- variaveis[variaveis$faltantes > 0, ]
      tagList(
        clara_tela_titulo("Antes de ler o mapa"),
        escolha_conferencias_ui(r$resultado$verificacoes),
        clara_tela_titulo("O outro método e outras dimensões"),
        clara_tela_tabela(data.frame(
          `Método` = c(pcoa = "PCoA", nmds = "NMDS")[caminhos$metodo], `Dimensões` = as.integer(caminhos$dimensoes),
          Stress = casas(caminhos$stress, 3), `Correlação com as distâncias` = casas(caminhos$pearson, 2),
          `Correlação das ordens` = casas(caminhos$spearman, 2), `Concordância` = casas(caminhos$concordancia, 2),
          check.names = FALSE)),
        div(class = "small text-muted mb-2",
            "Concordância com o mapa desta análise: perto de 1, os dois contam a mesma história."),
        if (nzchar(unclass(r$textos)$caminhos))
          div(class = "alert alert-secondary small", clara_frases_html(unclass(r$textos)$caminhos)),
        if (nrow(faltam)) tagList(
          clara_tela_titulo("Valores que faltam"),
          div(class = "small mb-2", "A linha sem uma das variáveis sai da conta. Nada é estimado no lugar do que falta."),
          clara_tela_tabela(data.frame(`Variável` = as.character(faltam$variavel),
                                       Faltantes = as.integer(faltam$faltantes), check.names = FALSE))))
    })

    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "escalonamento", parametros = r$parametros)
      paste(c(
        "# O mapa das distâncias em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_escalonamento_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", exportacao_escalonamento_clara_figura(item, "script"), "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de explorar_semelhancas() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      nmds <- identical(r$parametros$metodo, "nmds")
      list(
        analise_id = "escalonamento",
        tipo = "escalonamento",
        titulo = sprintf("%s com %d variáveis", if (nmds) "NMDS" else "PCoA", length(r$parametros$variaveis)),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          n = as.integer(r$resultado$amostra$usadas),
          n_excluidos = as.integer(r$resultado$amostra$excluidas),
          stress = if (nmds) r$resultado$verificacoes$valor[1] else NA_real_,
          variacao = if (nmds) NA_real_ else sum(r$resultado$variancia$proporcao[seq_len(r$parametros$dimensoes)])),
        codigo_r = codigo())
    })
    invisible(list(resultado = resultado_rv, estado_execucao = estado_execucao,
                   estado_execucao_ui = exec_ctrl$estado, execucao_atualizada = exec_ctrl$atualizada))
  })
}
