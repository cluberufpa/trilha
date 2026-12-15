# Módulo: ANOVA de experimentos (fatorial, fatorial em blocos, DBC e DQL).
# O módulo segue o mesmo contrato da ANOVA de um fator:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
# O cálculo mora no pacote (R/anova_experimentos.R), o mesmo que o Projeto R
# usa no replay: a tela não tem cópia própria das contas.

library(shiny)
library(bslib)
library(ggplot2)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

if (file.exists(file.path("..", "..", "R", "anova_experimentos.R"))) {
  # Modo desenvolvimento: o motor depende dos utilitários de R/analises.R.
  if (!exists("trilha_completos", mode = "function")) {
    source(file.path("..", "..", "R", "analises.R"), encoding = "UTF-8")
  }
  source(file.path("..", "..", "R", "anova_experimentos.R"), encoding = "UTF-8")
} else {
  for (nome in c("trilha_anova_experimento", "trilha_anova_experimento_validar",
                 "trilha_anova_experimento_graficos")) {
    assign(nome, getExportedValue("trilha", nome))
  }
}

# A chamada da ClaRa que o Projeto R escreve, rodada sobre a base da tela:
# comparar_fatores() no fatorial e no fatorial em blocos
# (exportacao_fatorial_clara_chamada()); comparar_medias() com blocos, ou
# com linhas e colunas, no DBC e no DQL (exportacao_experimento_clara_chamada()).
# Os testes conferem que ela chega aos números do motor da tela,
# trilha_anova_experimento().
experimento_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "anova_dois_fatores", parametros = parametros)
  fatorial <- grepl("^fatorial", as.character(parametros$delineamento %||% "fatorial"))
  chamada <- if (fatorial) exportacao_fatorial_clara_chamada(item, "tela") else
    exportacao_experimento_clara_chamada(item, "tela")
  list(chamada = chamada,
       resultado = exportacao_clara_avaliar(chamada, list(base = df)))
}

anova2_titulo_secao <- function(texto) {
  h6(texto, style = "font-family: 'Outfit'; font-weight: 700; color: #0F3B5F; margin-top: 6px;")
}

# Delineamento da ficha de planejamento -> valor do seletor desta tela.
anova2_delineamento_da_ficha <- function(ficha) {
  tipo <- as.character(ficha$tipo %||% "")
  switch(tipo, DBC = "dbc", DQL = "dql", fatorial = "fatorial",
         fatorial_dbc = "fatorial_dbc", NULL)
}

# Colunas que a ficha conhece para cada papel (só as que existem na base).
anova2_colunas_da_ficha <- function(ficha, colunas_base) {
  existe <- function(x) {
    x <- as.character(x %||% "")
    if (length(x) && nzchar(x[[1]]) && x[[1]] %in% colunas_base) x[[1]] else NULL
  }
  ids <- as.character(ficha$hierarquia$colunas_id %||% character())
  delineamento <- anova2_delineamento_da_ficha(ficha)
  fatorial <- isTRUE(delineamento %in% c("fatorial", "fatorial_dbc"))
  list(
    var_y = existe(ficha$resposta_coluna),
    var_a = if (fatorial) existe(ficha$eixos$fator_a$coluna) else existe(ficha$eixos$grupos$coluna),
    var_b = if (fatorial) existe(ficha$eixos$fator_b$coluna) else NULL,
    var_bloco = existe(intersect("Bloco", ids)),
    var_linha = existe(intersect("Linha", ids)),
    var_coluna = existe(intersect("Coluna", ids))
  )
}

# Sugestão inicial pelo nome da coluna (bloco, linha, coluna, tratamento).
anova2_coluna_por_nome <- function(cols, padrao) {
  achou <- cols[grepl(padrao, cols, ignore.case = TRUE)]
  if (length(achou)) achou[[1]] else NULL
}

mod_anova_dois_fatores_ui <- function(id) {
  ns <- NS(id)
  quando <- function(valores) {
    sprintf("[%s].indexOf(input['%s']) > -1",
            paste0("'", valores, "'", collapse = ","), ns("delineamento"))
  }
  tagList(
    layout_columns(
      col_widths = c(3, 7, 2),
      card(
        card_header("Configuração do modelo"),
        card_body(
          uiOutput(ns("aviso_ficha")),
          radioButtons(
            ns("delineamento"), "Delineamento:",
            choices = c("Fatorial A × B (DIC, com repetições)" = "fatorial",
                        "Fatorial A × B em blocos (DBC)" = "fatorial_dbc",
                        "Blocos casualizados — DBC" = "dbc",
                        "Quadrado latino — DQL" = "dql"),
            selected = "fatorial"
          ),
          conditionalPanel(
            condition = quando("dbc"),
            helpText("Cada tratamento aparece uma vez em cada bloco. Modelo: resposta ~ bloco + tratamento, sem interação.",
                     style = "font-size: 0.8rem;")
          ),
          conditionalPanel(
            condition = quando("dql"),
            helpText("Cada tratamento aparece uma vez em cada linha e em cada coluna. Modelo: resposta ~ linha + coluna + tratamento.",
                     style = "font-size: 0.8rem;")
          ),
          conditionalPanel(
            condition = quando("fatorial_dbc"),
            helpText("Cada combinação A × B aparece uma vez em cada bloco. Modelo: resposta ~ bloco + A × B.",
                     style = "font-size: 0.8rem;")
          ),
          selectInput(ns("var_y"), "Variável resposta (Y — numérica):", choices = NULL),
          selectInput(ns("var_a"), "Fator A:", choices = NULL),
          conditionalPanel(
            condition = quando(c("fatorial", "fatorial_dbc")),
            selectInput(ns("var_b"), "Fator B:", choices = NULL)
          ),
          conditionalPanel(
            condition = quando(c("dbc", "fatorial_dbc")),
            selectInput(ns("var_bloco"), "Bloco:", choices = NULL)
          ),
          conditionalPanel(
            condition = quando("dql"),
            selectInput(ns("var_linha"), "Linha:", choices = NULL),
            selectInput(ns("var_coluna"), "Coluna:", choices = NULL)
          ),
          sliderInput(ns("conf_level"), "Nível de confiança (%):", min = 80, max = 99,
                      value = 95, step = 1),
          execucao_explicita_controles_ui(ns)
        )
      ),
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        id = ns("active_tab"),
        nav_panel(
          title = "Resultado principal", icon = icon("square-poll-vertical"),
          card_body(uiOutput(ns("principal_ui")))
        ),
        nav_panel(
          title = "Tabela e comparações", icon = icon("table"),
          card_body(uiOutput(ns("tabela_ui")))
        ),
        nav_panel(
          title = "Pressupostos", icon = icon("circle-check"),
          card_body(uiOutput(ns("pressupostos_ui")))
        ),
        nav_panel(
          title = "Console R", icon = icon("terminal"),
          card_body(verbatimTextOutput(ns("console_bruto")))
        )
      )),
      card(
        card_header("Exibição"),
        card_body(
          textInput(ns("custom_title"), "Título do gráfico:", value = ""),
          textInput(ns("custom_label_x"), "Rótulo do eixo X:", value = ""),
          textInput(ns("custom_label_y"), "Rótulo do eixo Y:", value = ""),
          selectInput(ns("graph_theme"), "Tema:",
                      choices = c("Mínimo" = "minimal", "Clássico" = "classic",
                                  "Preto e Branco" = "bw", "Cinza" = "gray",
                                  "Light" = "light"), selected = "minimal"),
          conditionalPanel(
            condition = quando(c("fatorial", "fatorial_dbc")),
            helpText("A interação é lida pelo cruzamento das linhas: linhas não paralelas sugerem que o efeito de um fator depende do outro.",
                     style = "font-size: 0.8rem;")
          ),
          conditionalPanel(
            condition = quando("dbc"),
            helpText("No perfil dos blocos, linhas mais ou menos paralelas indicam aditividade: o efeito do tratamento é o mesmo em todos os blocos.",
                     style = "font-size: 0.8rem;")
          ),
          conditionalPanel(
            condition = quando("dql"),
            helpText("O croqui mostra a resposta em cada parcela do quadrado; faixas de cor numa linha ou coluna são a variação que o DQL desconta.",
                     style = "font-size: 0.8rem;")
          )
        )
      )
    )
  )
}

mod_anova_dois_fatores_server <- function(id, data_rv, import_info, ficha_rv = NULL) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    ficha_aplicada <- reactiveVal(NULL)

    delineamento <- reactive(input$delineamento %||% "fatorial")
    eh_fatorial <- reactive(delineamento() %in% c("fatorial", "fatorial_dbc"))

    ficha_atual <- reactive({
      ficha <- if (is.function(ficha_rv)) ficha_rv() else NULL
      if (is.null(anova2_delineamento_da_ficha(ficha))) NULL else ficha
    })

    output$aviso_ficha <- renderUI({
      ficha <- ficha_atual()
      if (is.null(ficha)) return(NULL)
      div(class = "alert alert-success py-2 small",
          icon("link"), " ", tags$b("Do planejamento: "),
          sprintf("%s. O delineamento e as colunas previstas foram pré-selecionados; confira se ainda correspondem à planilha.",
                  ficha_nome_delineamento(ficha$tipo)))
    })

    observeEvent(input$delineamento, {
      updateSelectInput(session, "var_a",
                        label = if (eh_fatorial()) "Fator A:" else "Tratamento:")
    })

    observe({
      df <- data_rv()
      req(df)
      cols <- names(df)
      num_cols <- cols[vapply(df, is.numeric, logical(1))]
      cat_cols <- cols[
        !vapply(df, is.numeric, logical(1)) |
          vapply(df, function(x) length(unique(x[!is.na(x)])) < 15L, logical(1))
      ]
      if (!length(num_cols)) num_cols <- cols
      if (length(cat_cols) < 2L) cat_cols <- cols

      ficha <- ficha_atual()
      chave_ficha <- if (is.null(ficha)) NULL else paste(ficha$tipo, ficha$resposta_coluna)
      da_ficha <- if (!is.null(ficha) && !identical(isolate(ficha_aplicada()), chave_ficha))
        anova2_colunas_da_ficha(ficha, cols) else list()

      atual <- function(id, opcoes, proibidas = character(), sugestao = NULL) {
        valor <- da_ficha[[id]] %||% isolate(input[[id]])
        if (is.null(valor) || !valor %in% opcoes || valor %in% proibidas) {
          valor <- if (!is.null(sugestao) && !sugestao %in% proibidas) sugestao else NULL
        }
        valor %||% setdiff(opcoes, proibidas)[1] %||% opcoes[1]
      }
      y <- atual("var_y", num_cols)
      bloco <- atual("var_bloco", cat_cols, y, anova2_coluna_por_nome(cat_cols, "bloco|block"))
      linha <- atual("var_linha", cat_cols, y, anova2_coluna_por_nome(cat_cols, "^linha|^row"))
      coluna <- atual("var_coluna", cat_cols, c(y, linha), anova2_coluna_por_nome(cat_cols, "^coluna|^col"))
      a <- atual("var_a", cat_cols, c(y, bloco, linha, coluna),
                 anova2_coluna_por_nome(cat_cols, "^trat"))
      b <- atual("var_b", cat_cols, c(y, a, bloco))

      updateSelectInput(session, "var_y", choices = num_cols, selected = y)
      updateSelectInput(session, "var_a", choices = cat_cols, selected = a)
      updateSelectInput(session, "var_b", choices = cat_cols, selected = b)
      updateSelectInput(session, "var_bloco", choices = cat_cols, selected = bloco)
      updateSelectInput(session, "var_linha", choices = cat_cols, selected = linha)
      updateSelectInput(session, "var_coluna", choices = cat_cols, selected = coluna)
      # O delineamento e as colunas da ficha entram uma vez por ficha; depois
      # a escolha é do usuário.
      if (length(da_ficha)) {
        updateRadioButtons(session, "delineamento",
                           selected = anova2_delineamento_da_ficha(ficha))
        ficha_aplicada(chave_ficha)
      }
    })

    nivel_confianca <- reactive({
      valor <- suppressWarnings(as.numeric(input$conf_level))
      if (!length(valor) || is.na(valor)) valor <- 95
      valor / 100
    })

    # Parâmetros do motor: só os papéis que o delineamento usa.
    parametros <- reactive({
      del <- delineamento()
      p <- list(delineamento = del, resposta = input$var_y, fator_a = input$var_a)
      if (del %in% c("fatorial", "fatorial_dbc")) p$fator_b <- input$var_b
      if (del %in% c("dbc", "fatorial_dbc")) p$bloco <- input$var_bloco
      if (identical(del, "dql")) {
        p$linha <- input$var_linha
        p$coluna <- input$var_coluna
      }
      p$nivel_confianca <- nivel_confianca()
      p
    })

    assinatura_execucao <- reactive({
      req(input$var_y, input$var_a)
      execucao_assinatura(
        input,
        c("delineamento", "var_y", "var_a", "var_b", "var_bloco", "var_linha",
          "var_coluna", "conf_level", "graph_theme", "custom_title",
          "custom_label_x", "custom_label_y"),
        revisao_execucao()
      )
    })

    result_rv <- eventReactive(gatilho_execucao(), {
      df <- data_rv()
      req(df, input$var_y, input$var_a)
      p <- parametros()
      mensagem <- trilha_anova_experimento_validar(df, p)
      if (!is.null(mensagem)) stop(mensagem, call. = FALSE)
      trilha_anova_experimento(df, p)
    }, ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, result_rv,
      nome_analise = "A ANOVA",
      gatilho_rv = gatilho_execucao
    )

    # Títulos vazios ficam com o nome da coluna: quem decide é o motor.
    graficos <- reactive({
      r <- result_rv(); req(r)
      trilha_anova_experimento_graficos(
        r, titulo = input$custom_title, rotulo_x = input$custom_label_x,
        rotulo_y = input$custom_label_y, tema = input$graph_theme %||% "minimal"
      )
    })

    aviso_equilibrio <- function(r) {
      if (isTRUE(r$delineamento_balanceado)) return(NULL)
      texto <- switch(r$delineamento,
        fatorial = "Delineamento desequilibrado: as células têm números diferentes de repetições. A tabela usa somas de quadrados do Tipo II; registre essa limitação no relatório.",
        dql = if (isTRUE(r$dql_por_celula > 1)) sprintf(paste(
          "Há até %d observações em cada célula do quadrado (linha × coluna), e o DQL usa uma parcela por célula.",
          "Se elas são subamostras da mesma parcela (os peixes de um tanque, as medidas de um animal), os p-valores ficam pequenos demais.",
          "Resuma cada célula pela média em Preparar Dados > Preparar Bases Derivadas > Agrupar e sumarizar (agrupe por linha, coluna e tratamento)",
          "e escolha essa base em \"Base utilizada\"."), r$dql_por_celula) else
          "O quadrado não está completo (algum tratamento falta ou se repete numa linha ou coluna). O modelo roda com médias ajustadas, mas registre essa limitação.",
        "Os blocos não estão completos (há combinação sem parcela ou com mais de uma). O modelo roda com médias ajustadas, mas registre essa limitação."
      )
      div(class = "alert alert-warning py-2 small", texto)
    }

    output$principal_ui <- renderUI({
      r <- result_rv(); req(r)
      fatorial <- r$delineamento %in% c("fatorial", "fatorial_dbc")
      titulo_medias <- if (!fatorial) sprintf("Médias de %s com letras (Tukey)", r$fator_a) else
        if (isTRUE(r$interacao_significativa)) sprintf("Desdobramento da interação %s × %s (Tukey)", r$fator_a, r$fator_b) else
          "Médias de cada fator com letras (Tukey)"
      tagList(
        anova2_titulo_secao("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            r$narrativa),
        aviso_equilibrio(r),
        if (r$excluidos > 0) div(
          class = "alert alert-warning py-2 small",
          sprintf("%d linha(s) foram excluídas por dados faltantes. Restaram %d parcelas.",
                  r$excluidos, r$n)
        ),
        hr(),
        anova2_titulo_secao(titulo_medias),
        if (fatorial && isTRUE(r$interacao_significativa)) helpText(
          sprintf("Minúsculas comparam os níveis de %s na mesma coluna; maiúsculas comparam os níveis de %s na mesma linha. Letras iguais = sem diferença.",
                  r$fator_a, r$fator_b), style = "font-size: 0.82rem;"),
        tableOutput(ns("medias_table")),
        hr(),
        layout_columns(
          col_widths = c(6, 6),
          plotOutput(ns("interacao_plot"), height = "400px"),
          plotOutput(ns("combinacoes_plot"), height = "400px")
        )
      )
    })

    output$medias_table <- renderTable({
      r <- result_rv(); req(r)
      if (r$delineamento %in% c("fatorial", "fatorial_dbc")) r$medias else r$celulas
    }, striped = TRUE, hover = TRUE, bordered = TRUE)

    output$interacao_plot <- renderPlot({ graficos()$grafico })
    output$combinacoes_plot <- renderPlot({ graficos()$grafico_combinacoes })

    output$tabela_ui <- renderUI({
      r <- result_rv(); req(r)
      fatorial <- r$delineamento %in% c("fatorial", "fatorial_dbc")
      titulo_comp <- if (!fatorial) {
        sprintf("Comparações entre os tratamentos de %s (Tukey, %s)", r$fator_a,
                if (identical(r$delineamento, "dql")) "descontadas linhas e colunas" else "descontados os blocos")
      } else if (isTRUE(r$interacao_significativa)) {
        "Comparações do desdobramento (Tukey)"
      } else {
        "Comparações entre os níveis de cada fator (Tukey)"
      }
      tagList(
        anova2_titulo_secao("Tabela da ANOVA"),
        tableOutput(ns("anova_table")),
        helpText(sprintf("Somas de quadrados do Tipo II. Coeficiente de variação (CV) = %s%%.",
                         formatC(r$cv, format = "f", digits = 2, decimal.mark = ",")),
                 style = "font-size: 0.82rem;"),
        if (fatorial) tagList(
          anova2_titulo_secao("Médias por célula"),
          tableOutput(ns("celulas_table"))
        ),
        anova2_titulo_secao("Tamanhos de efeito"),
        tableOutput(ns("efeito_table")),
        anova2_titulo_secao(titulo_comp),
        tableOutput(ns("comparacoes_table"))
      )
    })
    output$anova_table <- renderTable({ r <- result_rv(); req(r); r$tabela },
                                      striped = TRUE, hover = TRUE, bordered = TRUE, na = "",
                                      digits = 4)
    output$celulas_table <- renderTable({ r <- result_rv(); req(r); r$celulas },
                                        striped = TRUE, hover = TRUE, bordered = TRUE)
    output$efeito_table <- renderTable({ r <- result_rv(); req(r); r$efeito },
                                       striped = TRUE, hover = TRUE, bordered = TRUE)
    output$comparacoes_table <- renderTable({ r <- result_rv(); req(r); r$comparacoes },
                                            striped = TRUE, hover = TRUE, bordered = TRUE,
                                            digits = 4)

    output$pressupostos_ui <- renderUI({
      r <- result_rv(); req(r)
      tagList(
        anova2_titulo_secao("Testes de pressupostos"),
        tableOutput(ns("pressupostos_table")),
        helpText("Leia os testes junto com os gráficos de resíduos; p-valor alto não prova que o pressuposto é verdadeiro.",
                 style = "font-size: 0.82rem;"),
        hr(),
        layout_columns(
          plotOutput(ns("resid_plot"), height = "360px"),
          plotOutput(ns("qq_plot"), height = "360px")
        )
      )
    })
    output$pressupostos_table <- renderTable({ r <- result_rv(); req(r); r$pressupostos },
                                             striped = TRUE, hover = TRUE, bordered = TRUE, digits = 4)
    output$resid_plot <- renderPlot({ r <- result_rv(); req(r); r$grafico_residuos })
    output$qq_plot <- renderPlot({ r <- result_rv(); req(r); r$grafico_qq })
    output$console_bruto <- renderText({
      r <- result_rv(); req(r)
      paste(r$console, collapse = "\n")
    })

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- result_rv(); req(r)
      fatorial <- r$delineamento %in% c("fatorial", "fatorial_dbc")
      titulo_padrao <- switch(r$delineamento,
        fatorial = sprintf("ANOVA de dois fatores: %s por %s e %s", r$resposta, r$fator_a, r$fator_b),
        fatorial_dbc = sprintf("ANOVA fatorial em DBC: %s por %s e %s (blocos: %s)",
                               r$resposta, r$fator_a, r$fator_b, r$bloco),
        dbc = sprintf("ANOVA em DBC: %s por %s (blocos: %s)", r$resposta, r$fator_a, r$bloco),
        dql = sprintf("ANOVA em quadrado latino: %s por %s", r$resposta, r$fator_a)
      )
      p <- parametros()
      list(
        analise_id = "anova_dois_fatores",
        tipo = "anova_dois_fatores",
        titulo = if (nzchar(input$custom_title %||% "")) input$custom_title else titulo_padrao,
        parametros = c(p[setdiff(names(p), "nivel_confianca")], list(
          nivel_confianca = r$nivel_confianca,
          tema = input$graph_theme %||% "minimal",
          titulo_grafico = input$custom_title %||% "",
          rotulo_x = input$custom_label_x %||% "",
          rotulo_y = input$custom_label_y %||% ""
        )),
        saidas_disponiveis = c("narrativa", "tabela", if (fatorial) "medias", "celulas",
                               "efeito", "comparacoes", "grafico", "grafico_combinacoes",
                               "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          n = as.integer(r$n), excluidos = as.integer(r$excluidos),
          cv = unname(r$cv),
          gl_a = as.integer(r$df_a), gl_b = as.integer(r$df_b),
          gl_interacao = as.integer(r$df_interacao),
          p_a = unname(r$p_a), p_b = unname(r$p_b),
          p_interacao = unname(r$p_interacao)
        )
      )
    })

    invisible(list(
      resultado = result_rv,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
