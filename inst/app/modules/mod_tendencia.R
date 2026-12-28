# Módulo: a tendência no tempo de um acompanhamento, pela ClaRa.
# Um ou poucos pontos medidos em muitas ocasiões seguidas: descontada a época do ano,
# a resposta aumenta ou diminui, e quanto por ano? A tela roda modelar_tendencia().
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_tendencia_clara_chamada()). O que daria ignorar a autocorrelação fica
# na tela e no roteiro, nunca no Word. As decisões estão em docs/TENDENCIA_NO_TEMPO.md.
# escolha_coluna_atualizar() e escolha_card_projeto() vêm de escolhas_distancia.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

tendencia_clara_rodar <- function(df, parametros) {
  clara_tela_rodar(exportacao_tendencia_clara_chamada(list(tipo = "tendencia", parametros = parametros), "tela"),
                   df, parametros)
}

tendencia_clara_figura <- function(r) {
  clara_tela_figura(exportacao_tendencia_clara_figura(list(tipo = "tendencia", parametros = r$parametros), "tela"),
                    r$resultado)
}

# As colunas que podem ser a data e as que podem dizer o ponto: estas repetem valores e
# não são medidas (números com casas decimais).
tendencia_colunas <- function(df, papel = c("data", "pontos")) {
  papel <- match.arg(papel)
  serve <- vapply(df, function(x) {
    if (is.list(x)) return(FALSE)
    datas <- inherits(x, c("Date", "POSIXt")) && !all(is.na(x))
    if (papel == "data") return(datas)
    if (datas) return(FALSE)
    x <- x[!is.na(x)]
    distintos <- length(unique(x))
    distintos >= 2L && distintos <= 40L && distintos < length(x) && !(is.numeric(x) && any(x != round(x)))
  }, logical(1))
  names(df)[serve]
}

# A data com que a tela abre: a do plano, na planilha do Monitoramento; se não, a primeira.
tendencia_data_padrao <- function(colunas) {
  conhecidas <- intersect(c("data_prevista", "data", "data_coleta"), colunas)
  if (length(conhecidas)) conhecidas[1] else if (length(colunas)) colunas[1]
}

# Os pontos com que a tela abre: a coluna com nome de lugar ou de embarcação que tem
# dois valores ou mais; sem ela, a série é uma só.
tendencia_pontos_padrao <- function(colunas) {
  conhecidas <- colunas[grepl("^(local|ponto|porto|estacao|sitio|praia|embarcacao)(_|$)", tolower(colunas))]
  # O nome vem antes do código: na planilha do Monitoramento, local, e não ponto_id.
  conhecidas <- conhecidas[order(grepl("(_id|^id)$", tolower(conhecidas)))]
  if (length(conhecidas)) conhecidas[1] else ""
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada. As
# outras conferências são da própria ClaRa, que explica cada uma.
tendencia_validar <- function(df, p) {
  if (!length(tendencia_colunas(df, "data"))) return(paste(
    "A base não tem nenhuma coluna de data. Se a data está guardada como texto, mude o tipo dela em Preparar Dados.",
    "Se o ano e o mês estão em colunas separadas, monte no Excel uma coluna com o primeiro dia de cada mês e importe de novo."))
  if (!nzchar(p$resposta) || !nzchar(p$data)) return("Escolha a resposta e a data.")
  escolhidas <- c(p$resposta, p$data, p$pontos)
  escolhidas <- escolhidas[nzchar(escolhidas)]
  if (!all(is.element(escolhidas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(escolhidas)) return("A resposta, a data e os pontos precisam ser colunas diferentes.")
  NULL
}

# O aviso da regressão linear: com uma data (ou o ano) no eixo X, a pergunta é a
# tendência, e os meses vizinhos se parecem.
tendencia_aviso_ui <- function(x, coluna) {
  de_tempo <- inherits(x, c("Date", "POSIXt")) || grepl("^(ano|data|mes|mes_ano|ano_mes)$", tolower(coluna))
  if (!de_tempo) return(NULL)
  div(class = "alert alert-info py-2 small mb-2", icon("clock"), " ",
      sprintf("%s é tempo. Se a base é um acompanhamento, com medidas mês a mês, use ", coluna),
      strong("Regressões Lineares e MLG, Tendência no tempo", .noWS = "after"),
      ": ela desconta a época do ano e sabe que meses vizinhos se parecem.")
}

mod_tendencia_ui <- function(id) {
  ns <- NS(id)
  tagList(
    # Três colunas; em janela estreita, uma embaixo da outra, sem rolar para o lado.
    tags$style(HTML(paste(
      ".tendencia-colunas { grid-template-columns: minmax(0,3fr) minmax(0,6fr) minmax(0,2.5fr) !important; align-items: start !important; }",
      "@media (max-width: 1000px) { .tendencia-colunas { grid-template-columns: minmax(0,1fr) !important; } }"))),
    layout_columns(
      col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE, class = "tendencia-colunas",

      # Coluna 1: a resposta, a data, os pontos e a unidade da mudança.
      div(
        card(fill = FALSE, card_header("Configuração — Tendência"),
          card_body(style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("data"), "Data:", choices = NULL),
            selectInput(ns("pontos"), "Pontos acompanhados:", choices = c("Um ponto só" = "")),
            uiOutput(ns("tamanho_ui")),
            helpText("Porto, estação ou embarcação. Com mais de um, a pergunta é sobre a média deles."),
            hr(),
            radioButtons(ns("mudanca"), "Contar a mudança por ano:",
                         choices = c("Na unidade da resposta" = "unidade", "Em porcentagem" = "porcentagem")),
            helpText("Porcentagem costuma servir melhor a capturas, CPUE e abundâncias, que variam mais quando são ",
                     "maiores. Ela não aceita zeros."),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            hr(),
            textInput(ns("rotulo_resposta"), "Nome da resposta (opcional):", placeholder = "ex.: Captura (kg)"),
            textInput(ns("rotulo_pontos"), "Nome dos pontos (opcional):", placeholder = "ex.: Porto"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "460px"),
                    div(class = "small text-muted",
                        "Linha clara, o valor de cada mês, interrompida onde falta mês; pontos, o mesmo valor, descontado ",
                        "o mês do ano; linha escura, a tendência. Procure degraus e viradas antes de concluir."))),
        nav_panel(title = "Com e sem autocorrelação", icon = icon("scale-balanced"), card_body(uiOutput(ns("caminhos_ui")))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"), card_body(uiOutput(ns("diagnosticos_ui")))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      # Coluna 3: ajuda.
      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li(strong("A pergunta "), "é uma só: descontada a época do ano, a resposta aumenta ou diminui, e quanto por ano?"),
            tags$li(strong("A conta é por mês. "), "Várias medidas do mesmo mês viram uma média. Se interessa o total do mês, some antes."),
            tags$li(strong("Meses vizinhos se parecem. "), "Eles repetem parte da informação, e a análise desconta isso: a autocorrelação."),
            tags$li(strong("Mês sem dado "), "fica sem dado. Nada é preenchido."),
            tags$li(strong("Mais meses não são mais locais. "), "A conclusão vale para os pontos acompanhados."),
            tags$li(strong("A reta resume. "), "Um degrau num ano só também aparece como tendência: olhe a figura.")),
          hr(),
          strong("Quanto tempo é preciso?"),
          p(class = "mb-2", "Pelo menos dois anos. Com menos de cinco, a análise roda e avisa que a conclusão é provisória."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Muitos animais ou tanques medidos em poucas ocasiões: ANOVA de medidas repetidas."),
            tags$li("Crescimento com a idade: Regressão Não Linear."),
            tags$li("Uma medida por ano: a tela não atende, porque não há época do ano a descontar."),
            tags$li("Prever os próximos meses: esta análise não faz previsão."),
            tags$li("Testar se uma covariável, como a chuva, explica a série: a Trilha ainda não faz."))))
    )
  )
}

mod_tendencia_server <- function(id, data_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      datas <- tendencia_colunas(df, "data")
      escolha_coluna_atualizar(session, input, "data", datas, padrao = tendencia_data_padrao(datas))
      pontos <- tendencia_colunas(df, "pontos")
      escolha_coluna_atualizar(session, input, "pontos", pontos, c("Um ponto só" = ""),
                               padrao = tendencia_pontos_padrao(pontos))
      numericas <- pca_colunas(df, "variaveis")
      # Ano, mês e códigos são números, mas não são respostas.
      candidatas <- setdiff(pca_colunas_padrao(numericas), c("ano", "mes", "dia", "observacao_id"))
      escolha_coluna_atualizar(session, input, "resposta", numericas,
                               padrao = if (length(candidatas)) candidatas[1])
    })

    # O período e os meses com dado, antes de rodar.
    output$tamanho_ui <- renderUI({
      df <- data_rv(); p <- parametros()
      req(is.null(tendencia_validar(df, p)), is.numeric(df[[p$resposta]]))
      datas <- as.Date(df[[p$data]])[!is.na(df[[p$resposta]])]
      datas <- datas[!is.na(datas)]
      req(length(datas) > 0)
      meses <- 12 * as.integer(format(datas, "%Y")) + as.integer(format(datas, "%m"))
      div(class = "small text-muted mb-2",
          sprintf("De %s a %s: %d meses com dado, em %d de calendário%s.", format(min(datas), "%m/%Y"),
                  format(max(datas), "%m/%Y"), length(unique(meses)), diff(range(meses)) + 1L,
                  if (nzchar(p$pontos)) sprintf("; %d pontos", length(unique(stats::na.omit(df[[p$pontos]])))) else ""))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    texto <- function(x) trimws(as.character(x %||% ""))
    parametros <- reactive(list(
      resposta = texto(input$resposta), data = texto(input$data), pontos = texto(input$pontos),
      mudanca = as.character(input$mudanca %||% "unidade"),
      nivel_confianca = as.numeric(input$confianca %||% "0.95"),
      rotulo_resposta = texto(input$rotulo_resposta), rotulo_pontos = texto(input$rotulo_pontos),
      titulo_grafico = texto(input$titulo_grafico)))
    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- tendencia_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(tendencia_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A tendência no tempo", gatilho_rv = gatilho_execucao)

    numero <- clara::formatar_numero
    # A mudança: em %, uma casa; na unidade, dois algarismos da maior.
    mudanca <- function(x, r) {
      casas <- if (identical(r$parametros$mudanca, "porcentagem")) 1 else {
        maior <- max(abs(x), na.rm = TRUE)
        if (!is.finite(maior) || maior >= 100) 0 else min(max(2, 1 - floor(log10(max(maior, 1e-8)))), 8)
      }
      ifelse(is.na(x), "–", numero(x, casas))
    }
    unidade <- function(r) if (identical(r$parametros$mudanca, "porcentagem")) "Mudança por ano (%)" else "Mudança por ano"
    # A tabela das contas: a mesma na comparação e nos pontos.
    contas <- function(primeira, nome, tabela, r) {
      escritos <- mudanca(c(tabela$mudanca, tabela$ic_inf, tabela$ic_sup), r)
      n <- nrow(tabela)
      clara_tela_tabela(stats::setNames(data.frame(
        primeira, escritos[seq_len(n)],
        ifelse(is.na(tabela$mudanca), "–", paste(escritos[n + seq_len(n)], "a", escritos[2 * n + seq_len(n)])),
        ifelse(is.na(tabela$mudanca), "–", numero(tabela$gl, 1)),
        ifelse(is.na(tabela$mudanca), "–", clara::formatar_p(tabela$p))),
        c(nome, unidade(r), "IC", "GL", "p")))
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      efeito <- r$efeito
      amostra <- r$resultado$amostra
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: modelar_tendencia(), com a mudança %s.", r$versao_clara,
                    if (identical(r$parametros$mudanca, "porcentagem")) "em porcentagem" else "na unidade da resposta")),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (amostra$excluidas > 0 || amostra$faltando > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(unlist(textos[intersect(c("teste", "periodo", "mes", "autocorrelacao"), names(textos))], use.names = FALSE))),
        div(class = "alert alert-light border py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("A tendência, com a época do ano descontada"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_teste(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        if (!is.null(r$resultado$por_ponto)) tagList(
          clara_tela_titulo("Cada ponto sozinho"),
          contas(as.character(r$resultado$por_ponto$ponto), r$resultado$nomes$rotulo_pontos, r$resultado$por_ponto, r),
          div(class = "small mt-1 mb-2", clara_frases_html(textos$pontos))),
        clara_tela_titulo("Os meses do ano"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza", nota = textos$nota_resumo))),
        clara_tela_titulo("Tamanho da mudança"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida, Valor = numero(efeito$valor, 2),
          IC = paste(numero(efeito$ic_inf, 2), "a", numero(efeito$ic_sup, 2)),
          Leitura = efeito$leitura, check.names = FALSE)),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites)))
    })

    output$grafico <- renderPlot({ r <- resultado_rv(); req(r); tendencia_clara_figura(r) })

    # O que daria ignorar a autocorrelação: só na tela e no roteiro, nunca no Word.
    output$caminhos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      caminhos <- r$resultado$caminhos
      muda <- (caminhos$p[1] < 1 - r$parametros$nivel_confianca) != (caminhos$p[2] < 1 - r$parametros$nivel_confianca)
      tagList(
        clara_tela_titulo("E se cada mês contasse como uma informação nova?"),
        contas(c("Com a autocorrelação (relate esta)", "Ignorando a autocorrelação"), "Conta", caminhos, r),
        div(class = paste("alert py-2 small mt-2", if (muda) "alert-warning" else "alert-light border"),
            clara_frases_html(textos$caminhos)),
        div(class = "small", clara_frases_html(textos$autocorrelacao)),
        div(class = "small text-muted mt-2",
            "A segunda linha é a regressão comum, com a tendência e o mês. Ela está aqui para comparar: vai para o ",
            "roteiro do Projeto R, mas não para o Word."))
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      tagList(
        clara_tela_titulo("Pressupostos"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto, Teste = pressupostos$teste,
          Estatística = numero(pressupostos$estatistica, 3), p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura, check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(unclass(r$textos)$pressupostos)),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "360px"))
    })
    output$residuos <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_residuos(r$resultado) })
    output$qq <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_qq(r$resultado) })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "tendencia", parametros = r$parametros)
      paste(c(
        "# A tendência no tempo em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_tendencia_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", "  medir_efeito()", "",
        "resultado |>", exportacao_tendencia_clara_figura(item, "script"), "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de modelar_tendencia() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      tendencia <- r$resultado$tendencia
      list(
        analise_id = "tendencia",
        tipo = "tendencia",
        titulo = sprintf("Tendência no tempo: %s", r$parametros$resposta),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(tendencia$t), p_valor = as.numeric(tendencia$p),
          mudanca_por_ano = as.numeric(tendencia$mudanca), n = as.integer(r$resultado$amostra$meses)),
        codigo_r = codigo())
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
