# Módulo: regressão logística binária, pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a análise como o projeto vai rodar: monta o texto da chamada
# de prever_ocorrencia() com a mesma função do exportador
# (exportacao_logistica_clara_chamada()) e o avalia com a base da tela. A
# resposta tem duas categorias; a que vale 1, o evento, é escolhida na tela
# e vai escrita na chamada. A curva dá a probabilidade do evento em função
# do preditor, e os pontos da curva (L50, L95) saem com o intervalo.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e
# as frases.
logistica_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "regressao_logistica", parametros = parametros)
  clara_tela_rodar(exportacao_logistica_clara_chamada(item, "tela"), df, parametros)
}

# A figura principal: a mesma de grafico_probabilidade() do roteiro.
logistica_clara_figura <- function(r) {
  item <- list(tipo = "regressao_logistica", parametros = r$parametros)
  clara_tela_figura(exportacao_logistica_clara_figura(item, "tela"), r$resultado)
}

# Como o evento vai escrito na chamada: entre aspas (texto), como número ou
# como TRUE/FALSE, conforme a coluna da resposta.
logistica_tipo_evento <- function(x) {
  if (is.logical(x)) "logico" else if (is.numeric(x)) "numero" else "texto"
}

# As categorias da resposta, na ordem em que a tela as mostra.
logistica_categorias <- function(x) {
  x <- x[!is.na(x)]
  if (is.factor(x)) return(levels(droplevels(x)))
  as.character(sort(unique(x)))
}

# O que impede a regressão logística antes de chamar a ClaRa, numa frase;
# NULL se nada.
logistica_validar <- function(df, p) {
  colunas <- c(p$resposta, p$preditor)
  if (length(colunas) < 2L || any(!nzchar(colunas))) return("Escolha a resposta e o preditor.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (identical(p$resposta, p$preditor)) return("A resposta e o preditor precisam ser colunas diferentes.")
  if (!is.numeric(df[[p$preditor]])) return("O preditor precisa ser numérico: uma medida, como o comprimento.")
  categorias <- logistica_categorias(df[[p$resposta]])
  if (length(categorias) != 2L) return(paste0(
    "A resposta '", p$resposta, "' tem ", length(categorias), " categoria(s) (",
    paste(utils::head(categorias, 6), collapse = ", "), if (length(categorias) > 6) ", ..." else "",
    "); a regressão logística usa duas. Para deixar só duas, filtre as outras numa base ",
    "derivada (Preparar Dados > Preparar Bases Derivadas) e escolha-a acima."))
  if (!is.element(p$evento, categorias)) return("Escolha o evento: a categoria da resposta que vale 1.")
  if (!length(p$probabilidades)) return("Escolha pelo menos um ponto da curva (50%, por exemplo).")
  if (!nzchar(p$nome_pontos)) return("Dê uma letra aos pontos da curva, como L (L50) ou X (X50).")
  NULL
}

mod_logistica_ui <- function(id) {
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

      # Coluna 1: as variáveis, o evento, os pontos da curva e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Regressão Logística Binária"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_y"), "Resposta (duas categorias):", choices = NULL),
            selectInput(ns("evento"), "Evento (a categoria que vale 1):", choices = NULL),
            selectInput(ns("var_x"), "Preditor (numérico):", choices = NULL),
            helpText("A curva dá a probabilidade do evento em função do preditor."),
            checkboxGroupInput(ns("probabilidades"), "Pontos da curva:",
                               choices = c("25%" = "0.25", "50%" = "0.5", "75%" = "0.75",
                                           "90%" = "0.9", "95%" = "0.95"),
                               selected = "0.5", inline = TRUE),
            helpText("Quando a curva desce (como a fraude com o preço), o ponto de 25%",
                     "é o valor com 75% de chance de não haver o evento."),
            textInput(ns("nome_pontos"), "Letra dos pontos:", value = "X"),
            helpText('"L" dá L50 e L95, como na maturação; "X" dá X50.'),
            textInput(ns("rotulo_evento"), "Rótulo do evento (opcional):", placeholder = "ex.: estar madura"),
            textInput(ns("rotulo_x"), "Rótulo do preditor (opcional):", placeholder = "ex.: Comprimento total (cm)"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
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
        nav_panel(title = "Curva de Probabilidade", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "450px"))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"),
          card_body(
            plotOutput(ns("residuos"), height = "340px"),
            uiOutput(ns("calibracao_ui")))),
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
            tags$li("O teste da razão de verossimilhança diz se a probabilidade do evento muda com o preditor."),
            tags$li("A razão de chances diz quanto a chance do evento é multiplicada a cada unidade do preditor."),
            tags$li("Os pontos da curva (L50, L95) são os valores do preditor em que a probabilidade chega a 50% e 95%, com o intervalo de confiança."),
            tags$li("A AUC mede quanto a curva separa as observações com e sem o evento (0,5: nada; 1: tudo)."),
            tags$li("Confira os pressupostos: calibração (Hosmer-Lemeshow), logito em linha reta (Box-Tidwell) e eventos suficientes."))
        )
      )
    )
  )
}

mod_logistica_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A resposta: colunas com até 10 valores distintos (as de duas categorias
    # primeiro). O preditor: as numéricas.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      distintos <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      binarias <- names(df)[distintos == 2L]
      poucas <- setdiff(names(df)[distintos > 2L & distintos <= 10L &
                                    !vapply(df, is.double, logical(1))], binarias)
      respostas <- c(binarias, poucas)
      if (!length(respostas)) respostas <- names(df)
      num <- names(df)[vapply(df, is.numeric, logical(1))]
      manter <- function(atual, escolhas, padrao) if (!is.null(atual) && is.element(atual, escolhas)) atual else padrao
      resposta <- manter(isolate(input$var_y), respostas, respostas[1])
      updateSelectInput(session, "var_y", choices = respostas, selected = resposta)
      preditores <- setdiff(num, resposta)
      updateSelectInput(session, "var_x", choices = preditores,
                        selected = manter(isolate(input$var_x), preditores, preditores[1]))
    })

    # O evento: uma das categorias da resposta. A tela sugere a segunda (o
    # TRUE, o 1, "maduro" depois de "imaturo"), à vista, para o pesquisador
    # conferir.
    observeEvent(list(data_rv(), input$var_y), {
      df <- data_rv(); req(df, input$var_y, is.element(input$var_y, names(df)))
      categorias <- logistica_categorias(df[[input$var_y]])
      atual <- isolate(input$evento)
      escolhido <- if (!is.null(atual) && is.element(atual, categorias)) atual else
        categorias[min(2L, length(categorias))]
      updateSelectInput(session, "evento", choices = categorias, selected = escolhido)
    })

    # Um rótulo escrito vale para a categoria ou a variável que estava
    # escolhida: na troca, ele é limpo, para o relatório não chamar imaturas
    # de maduras.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("evento", "rotulo_evento")
    # Outra resposta pode ter uma categoria com o mesmo nome (sim, 1).
    limpar_na_troca("var_y", "rotulo_evento")
    limpar_na_troca("var_x", "rotulo_x")

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa. grupo = "none" mantém o replay
    # antigo da Comunicação (trilha_regressao()) com uma curva só.
    parametros <- reactive({
      df <- data_rv()
      resposta <- input$var_y %||% ""
      tipo <- if (!is.null(df) && is.element(resposta, names(df)))
        logistica_tipo_evento(df[[resposta]]) else "texto"
      list(resposta = resposta, preditor = input$var_x %||% "",
           evento = input$evento %||% "", evento_tipo = tipo,
           rotulo_evento = trimws(input$rotulo_evento %||% ""),
           rotulo_preditor = trimws(input$rotulo_x %||% ""),
           probabilidades = sort(as.numeric(input$probabilidades %||% character())),
           nome_pontos = trimws(input$nome_pontos %||% ""),
           titulo_grafico = trimws(input$titulo_grafico %||% ""),
           grupo = "none", tipo_modelo = "logistico",
           nivel_confianca = 0.95)
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$preditor), nzchar(p$evento))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- logistica_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(logistica_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A regressão logística", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "chances", "efeito", "pontos")], use.names = FALSE)
      avisos <- unlist(textos[c("alerta", "poder")], use.names = FALSE)
      avisos <- avisos[nzchar(avisos)]
      efeito <- r$efeito
      pressupostos <- resultado$pressupostos
      influencia <- resultado$influencia
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: regressão logística binária (prever_ocorrencia()).",
                    r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (resultado$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por dados faltantes na resposta ou no preditor. Restaram %d observações.",
                  resultado$amostra$excluidas, resultado$amostra$usadas)),
        lapply(avisos, function(a) div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo("Coeficientes e razão de chances"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza",
                                                       nota = textos$nota_tabela)),
        clara_tela_titulo("Pontos da curva"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza",
                                                        nota = textos$nota_pontos)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo("Ajuste do modelo"),
        clara_tela_tabela(data.frame(
          n = resultado$ajuste$n,
          Eventos = resultado$ajuste$eventos,
          `Qui-quadrado (RV)` = clara::formatar_numero(resultado$ajuste$qui2),
          GL = resultado$ajuste$gl,
          p = clara::formatar_p(resultado$ajuste$p),
          `R² McFadden` = clara::formatar_numero(resultado$ajuste$r2_mcfadden, 3),
          `R² Nagelkerke` = clara::formatar_numero(resultado$ajuste$r2_nagelkerke, 3),
          AUC = clara::formatar_numero(resultado$ajuste$auc, 3),
          check.names = FALSE)),
        hr(),
        clara_tela_titulo("Pressupostos"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        clara_tela_titulo("Observações para conferir"),
        div(class = "small mb-2", clara_frases_html(textos$influencia)),
        # Com muitas, a tela mostra as dez de maior distância de Cook; a lista
        # inteira fica em resultado$influencia, no roteiro.
        if (nrow(influencia)) {
          mostrar <- utils::head(influencia[order(-influencia$cook), , drop = FALSE], 10L)
          clara_tela_tabela(data.frame(
            Linha = mostrar$linha_da_base,
            `Prob. prevista` = clara::formatar_numero(mostrar$prevista, 3),
            `Resíduo padronizado` = clara::formatar_numero(mostrar$residuo_padronizado),
            Alavancagem = clara::formatar_numero(mostrar$alavancagem, 3),
            Cook = clara::formatar_numero(mostrar$cook, 3),
            check.names = FALSE))
        }
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      logistica_clara_figura(r)
    })
    output$residuos <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_residuos(r$resultado)
    })
    # O Hosmer-Lemeshow classe a classe: eventos observados e esperados.
    output$calibracao_ui <- renderUI({
      r <- resultado_rv(); req(r)
      calibracao <- r$resultado$calibracao
      tagList(
        clara_tela_titulo("Calibração: eventos observados e esperados por classe (Hosmer-Lemeshow)"),
        clara_tela_tabela(data.frame(
          Classe = calibracao$classe,
          n = calibracao$n,
          Observados = calibracao$observados,
          Esperados = clara::formatar_numero(calibracao$esperados),
          check.names = FALSE))
      )
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de prever_ocorrencia().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "regressao_logistica", parametros = r$parametros)
      paste(c(
        "# A regressão logística em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_logistica_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        "  grafico_probabilidade()",
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de prever_ocorrencia() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())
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
      list(
        analise_id = "logistic_regression",
        tipo = "regressao_logistica",
        titulo = paste0("Regressão logística: ", p$resposta, " = ", p$evento, " por ", p$preditor),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos", "console"),
        resultado_resumo = list(
          estatistica = unname(resultado$ajuste$qui2),
          graus_liberdade = unname(resultado$ajuste$gl),
          p_valor = unname(resultado$ajuste$p),
          n = as.integer(resultado$amostra$usadas),
          eventos = unname(resultado$amostra$eventos),
          aic = unname(resultado$ajuste$aic),
          auc = unname(resultado$ajuste$auc),
          pontos = stats::setNames(resultado$pontos$valor, resultado$pontos$nome)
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
