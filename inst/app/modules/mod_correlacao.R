# Módulo: correlação de Pearson e de Spearman, pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a análise como o projeto vai rodar: monta o texto da chamada
# de relacionar_variaveis() com a mesma função do exportador
# (exportacao_correlacao_clara_chamada()) e o avalia com a base da tela. As
# duas variáveis têm o mesmo papel: não há resposta nem preditor. O método é
# do pesquisador; a tela mostra os dois coeficientes lado a lado e avisa
# quando eles se afastam, mas não troca um pelo outro.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e
# as frases.
correlacao_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "correlacao", parametros = parametros)
  clara_tela_rodar(exportacao_correlacao_clara_chamada(item, "tela"), df, parametros)
}

# A figura principal: a mesma de grafico_dispersao() do roteiro.
correlacao_clara_figura <- function(r) {
  item <- list(tipo = "correlacao", parametros = r$parametros)
  clara_tela_figura(exportacao_correlacao_clara_figura(item, "tela"), r$resultado)
}

# O que impede a correlação antes de chamar a ClaRa, numa frase; NULL se nada.
correlacao_validar <- function(df, p) {
  colunas <- c(p$variavel_1, p$variavel_2)
  if (length(colunas) < 2L || any(!nzchar(colunas)))
    return("Escolha duas variáveis numéricas da base.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (identical(colunas[1], colunas[2])) return("Escolha duas variáveis diferentes.")
  if (!all(vapply(df[colunas], is.numeric, logical(1))))
    return("A correlação usa duas variáveis numéricas. Confira o tipo das colunas no preparo.")
  NULL
}

mod_correlacao_ui <- function(id) {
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

      # Coluna 1: as variáveis, o método, a hipótese e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Correlação"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_x"), "Variável X (eixo horizontal):", choices = NULL),
            selectInput(ns("var_y"), "Variável Y (eixo vertical):", choices = NULL),
            helpText("As duas têm o mesmo papel: trocá-las de lugar não muda o coeficiente."),
            radioButtons(ns("metodo"), "Método:",
                         choices = c("Pearson (relação em linha reta)" = "pearson",
                                     "Spearman (postos: só sobe ou só desce)" = "spearman"),
                         selected = "pearson"),
            helpText("Olhe a dispersão antes de escolher. Medidas assimétricas, com valores",
                     "extremos ou em relação curva pedem Spearman."),
            selectInput(ns("hipotese"), "Hipótese alternativa:",
                        choices = c("há correlação (bilateral)" = "bilateral",
                                    "a correlação é positiva" = "maior",
                                    "a correlação é negativa" = "menor")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_x"), "Rótulo de X (opcional):", placeholder = "ex.: Profundidade (m)"),
            textInput(ns("rotulo_y"), "Rótulo de Y (opcional):", placeholder = "ex.: Temperatura (°C)"),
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
        nav_panel(title = "Dispersão", icon = icon("braille"),
          card_body(plotOutput(ns("grafico"), height = "450px"))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"),
          card_body(uiOutput(ns("diagnosticos_ui")))),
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
            tags$li("O coeficiente vai de -1 a 1: o sinal diz o sentido, e o tamanho, a força da relação."),
            tags$li("O intervalo de confiança diz quanto o coeficiente ainda é incerto; se passa pelo zero, os dados não mostram correlação."),
            tags$li("Compare o r e o ρ. Quando se afastam, a relação é curva ou há pontos extremos."),
            tags$li("Uma relação em U pode dar um coeficiente perto de zero: olhe a dispersão."),
            tags$li("Correlação não demonstra causa. Para prever uma variável pela outra, use a regressão linear."))
        )
      )
    )
  )
}

mod_correlacao_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As duas variáveis: as colunas numéricas. A troca de base mantém a
    # escolha, se a coluna ainda existe.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      num <- names(df)[vapply(df, is.numeric, logical(1))]
      manter <- function(atual, padrao) if (!is.null(atual) && is.element(atual, num)) atual else padrao
      x <- manter(isolate(input$var_x), num[1])
      y <- manter(isolate(input$var_y), setdiff(num, x)[1])
      if (identical(x, y)) y <- setdiff(num, x)[1]
      escolhido <- function(v) if (length(v) && !is.na(v)) v else character()
      updateSelectInput(session, "var_x", choices = num, selected = escolhido(x))
      updateSelectInput(session, "var_y", choices = num, selected = escolhido(y))
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("var_x", "rotulo_x")
    limpar_na_troca("var_y", "rotulo_y")

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      list(variavel_1 = input$var_x %||% "", variavel_2 = input$var_y %||% "",
           metodo = input$metodo %||% "pearson",
           hipotese = input$hipotese %||% "bilateral",
           rotulo_1 = trimws(input$rotulo_x %||% ""),
           rotulo_2 = trimws(input$rotulo_y %||% ""),
           titulo_grafico = trimws(input$titulo_grafico %||% ""),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$variavel_1), nzchar(p$variavel_2))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- correlacao_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(correlacao_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A correlação", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "efeito")], use.names = FALSE)
      avisos <- unlist(textos[c("alerta", "poder")], use.names = FALSE)
      avisos <- avisos[nzchar(avisos)]
      efeito <- r$efeito
      intervalo <- function(tabela) paste(clara::formatar_numero(tabela$ic_inf, 2), "a",
                                          clara::formatar_numero(tabela$ic_sup, 2))
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: correlação de %s (relacionar_variaveis()).",
                    r$versao_clara, if (identical(r$parametros$metodo, "spearman")) "Spearman" else "Pearson")),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (resultado$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por falta de uma das medidas. Restaram %d observações.",
                  resultado$amostra$excluidas, resultado$amostra$usadas)),
        lapply(avisos, function(a) div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo("Teste da correlação"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza",
                                                       nota = textos$nota_tabela)),
        clara_tela_titulo("Os dois coeficientes, para comparar"),
        clara_tela_tabela(data.frame(
          Coeficiente = resultado$coeficientes$medida,
          Valor = clara::formatar_numero(resultado$coeficientes$valor, 2),
          Mede = c("a relação em linha reta", "a tendência de só subir ou só descer"),
          check.names = FALSE)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 2),
          IC = intervalo(efeito),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo("Cada variável"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza"))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      correlacao_clara_figura(r)
    })

    # Pearson: a normalidade de cada variável, no teste e no Q-Q. Spearman: a
    # conta dos empates.
    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      pearson <- !identical(r$parametros$metodo, "spearman")
      tagList(
        clara_tela_titulo("Pressupostos"),
        clara_tela_tabela(if (pearson) data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE) else data.frame(
          Verificação = pressupostos$pressuposto,
          Valores = pressupostos$valores,
          Distintos = pressupostos$distintos,
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2",
            clara_frases_html(unclass(r$textos)$pressupostos)),
        if (pearson) plotOutput(session$ns("qq"), height = "340px")
      )
    })
    output$qq <- renderPlot({
      r <- resultado_rv(); req(r, !identical(r$parametros$metodo, "spearman"))
      clara::grafico_qq(r$resultado)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de relacionar_variaveis().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "correlacao", parametros = r$parametros)
      paste(c(
        "# A correlação em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_correlacao_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_correlacao_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de relacionar_variaveis() ----",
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
      p <- r$parametros
      teste <- r$resultado$teste
      list(
        analise_id = "correlacao",
        tipo = "correlacao",
        titulo = sprintf("Correlação de %s: %s e %s",
                         if (identical(p$metodo, "spearman")) "Spearman" else "Pearson",
                         p$variavel_1, p$variavel_2),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "console"),
        resultado_resumo = list(
          estatistica = teste$coeficiente,
          p_valor = teste$p,
          n = as.integer(r$resultado$amostra$usadas),
          ic_inf = teste$ic_inf,
          ic_sup = teste$ic_sup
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
