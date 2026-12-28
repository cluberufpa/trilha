# Módulo de Regressão Linear Simples da Trilha: uma reta só ou uma reta por
# grupo. As curvas (potência, Von Bertalanffy e outras) ficam no menu
# Regressão Não Linear.
#
# A tela roda a análise como o projeto vai rodar: monta o texto da chamada de
# relacionar_variaveis() com a mesma função do exportador
# (exportacao_regressao_clara_chamada()) e o avalia com a base da tela. Com
# "Ajustar uma reta por grupo", a chamada ganha grupos =, e o resultado diz se
# as retas diferem. Sem a caixa, o grupo só colore os pontos.

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e as
# frases.
regressao_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "regressao_linear", parametros = parametros)
  clara_tela_rodar(exportacao_regressao_clara_chamada(item, "tela"), df, parametros)
}

# A figura principal da tela: a mesma chamada de grafico_reta() que o
# roteiro escreve, avaliada sobre o resultado da tela.
regressao_clara_figura <- function(r) {
  item <- list(tipo = "regressao_linear", parametros = r$parametros)
  clara_tela_figura(exportacao_regressao_clara_figura(item, "tela"), r$resultado)
}

# As colunas que podem separar grupos: as de categorias e as numéricas com
# poucos valores distintos (um código, uma dose).
regressao_colunas_grupo <- function(df) {
  names(df)[vapply(df, function(x) !is.numeric(x) || length(unique(x)) <= 12L, logical(1))]
}

# O que impede a regressão antes de chamar a ClaRa, numa frase; NULL se nada.
regressao_validar <- function(df, p) {
  colunas <- c(p$resposta, p$preditor)
  if (length(colunas) < 2L || !all(is.element(colunas, names(df))))
    return("Selecione a resposta e o preditor na base.")
  if (!is.numeric(df[[p$resposta]])) return("A variável dependente (Y) deve ser numérica.")
  if (!is.numeric(df[[p$preditor]])) return("A variável independente (X) deve ser numérica.")
  if (identical(p$resposta, p$preditor)) return("Escolha variáveis diferentes para X e Y.")
  completos <- stats::na.omit(df[colunas])
  if (nrow(completos) < 3L) return("A regressão precisa de pelo menos três pares completos.")
  if (!all(vapply(completos, function(x) all(is.finite(x)), logical(1))))
    return("Há valores infinitos. Confira os cálculos no preparo.")
  if (any(vapply(completos, function(x) length(unique(x)) < 2L, logical(1))))
    return("Resposta e preditor precisam variar; confira as colunas constantes.")
  if (exportacao_regressao_clara_parametros(list(parametros = p))$por_grupo) {
    if (!is.element(p$grupo, names(df))) return("Selecione a variável dos grupos na base.")
    quantos <- length(unique(stats::na.omit(df[[p$grupo]])))
    if (quantos > 12L) return(sprintf(
      "A coluna '%s' tem %d categorias, e uma reta para cada uma não se lê. Escolha uma coluna com menos grupos ou filtre a base.",
      p$grupo, quantos))
  }
  NULL
}

mod_regression_ui <- function(id) {
  ns <- NS(id)
  por_grupo_js <- sprintf("input['%s'] && input['%s'] != 'none' && input['%s']",
                          ns("var_group"), ns("var_group"), ns("grp_reg"))
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste("grid-template-columns: minmax(0,3fr) minmax(0,6.5fr) minmax(0,2.5fr) !important;",
                    "align-items: start !important;"),

      # Coluna 1: as variáveis, os grupos e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração do Modelo"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_y"), "Variável Dependente (Y):", choices = NULL),
            selectInput(ns("var_x"), "Variável Independente (X):", choices = NULL),
            uiOutput(ns("aviso_tempo")),
            helpText("Se os pontos fazem uma curva, use o menu Regressão Não Linear: potência",
                     "(peso e comprimento), Von Bertalanffy (crescimento) e outras."),
            selectInput(ns("var_group"), "Grupos (opcional):", choices = c("Nenhum" = "none")),
            conditionalPanel(
              condition = sprintf("input['%s'] && input['%s'] != 'none'", ns("var_group"), ns("var_group")),
              checkboxInput(ns("grp_reg"), "Ajustar uma reta por grupo", value = TRUE),
              conditionalPanel(
                condition = sprintf("input['%s']", ns("grp_reg")),
                helpText("A Trilha ajusta a reta de cada grupo e testa se elas diferem.")
              ),
              conditionalPanel(
                condition = sprintf("!input['%s']", ns("grp_reg")),
                helpText("Uma reta só, a de todos os pontos; o grupo colore os pontos.")
              )
            ),
            checkboxInput(ns("avaliar_autocorrelacao"),
              "Testar autocorrelação (linhas na ordem de coleta)", value = FALSE),
            helpText("Ative somente com ordem real de tempo ou posição. A independência também depende do delineamento."),
            sliderInput(ns("conf_level"), "Nível de confiança (%):",
                        min = 80, max = 99, value = 95, step = 1),
            textInput(ns("custom_label_y"), "Rótulo de Y (opcional):", placeholder = "ex.: Peso (g)"),
            textInput(ns("custom_label_x"), "Rótulo de X (opcional):", placeholder = "ex.: Comprimento (cm)"),
            conditionalPanel(
              condition = sprintf("input['%s'] && input['%s'] != 'none'", ns("var_group"), ns("var_group")),
              textInput(ns("rotulo_grupo"), "Rótulo dos grupos (opcional):", placeholder = "ex.: Espécie")
            ),
            textInput(ns("custom_title"), "Título do gráfico (opcional):", value = ""),
            checkboxInput(ns("show_eq"), "Mostrar a equação no gráfico", value = TRUE),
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
        id = ns("active_tab"),
        nav_panel(title = "Tabela de Resultados", icon = icon("table"),
          card_body(uiOutput(ns("tabela_resultados_ui")))),
        nav_panel(title = "Reta Ajustada", icon = icon("chart-line"),
          card_body(plotOutput(ns("fit_plot"), height = "480px"))),
        nav_panel(title = "Resíduos vs Ajustados", icon = icon("chart-bar"),
          card_body(plotOutput(ns("resid_fit_plot"), height = "450px"))),
        nav_panel(title = "Normalidade (Q-Q Plot)", icon = icon("chart-area"),
          card_body(plotOutput(ns("qq_plot"), height = "450px"))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(
            tags$pre(style = "overflow-x:auto; font-size:0.82rem;",
                     verbatimTextOutput(ns("script")))))
      )),

      # Coluna 3: ajuda, conforme a análise.
      card(
        fill = FALSE,
        card_header("Como ler"),
        card_body(
          style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          conditionalPanel(
            condition = sprintf("!(%s)", por_grupo_js),
            tags$ol(style = "padding-left:16px; margin:0;",
              tags$li("A inclinação diz quanto Y muda, em média, a cada unidade de X; se o intervalo passa pelo zero, os dados não mostram relação."),
              tags$li("O R² diz quanto da variação de Y a reta explica."),
              tags$li("Nos resíduos, procure curva (a reta não serve) e funil (a variância muda)."),
              tags$li("A reta vale na faixa medida; prolongá-la é extrapolar."))
          ),
          conditionalPanel(
            condition = por_grupo_js,
            tags$ol(style = "padding-left:16px; margin:0;",
              tags$li(strong("As inclinações diferem?"), " Se sim, a relação muda de um grupo para outro, e a distância entre as retas depende de X."),
              tags$li(strong("Se não, as alturas diferem?"), " Se sim, as retas são paralelas, uma acima da outra; se não, uma reta só basta."),
              tags$li("Um p alto não prova que as inclinações são iguais: olhe o intervalo da diferença entre elas."),
              tags$li("A ANCOVA faz outra pergunta: supõe as retas paralelas e compara as médias dos grupos com X no mesmo valor. Use-a depois, se as retas forem paralelas."),
              tags$li("Compare as retas só onde os grupos têm valores de X em comum."))
          )
        )
      )
    )
  )
}

mod_regression_server <- function(id, data_rv, import_info,
                                  base_contexto_externo = NULL) {
  moduleServer(id, function(input, output, session) {
    # Tempo no eixo X: a pergunta costuma ser a tendência de um acompanhamento.
    output$aviso_tempo <- renderUI({
      df <- data_rv(); req(df, input$var_x, is.element(input$var_x, names(df)))
      tendencia_aviso_ui(df[[input$var_x]], input$var_x)
    })
    # A base vem do seletor da tela (base compartilhada ou derivada); sem
    # ele, a base compartilhada.
    base_contexto <- reactive({
      raiz <- data_rv()
      req(raiz)
      if (is.function(base_contexto_externo)) return(base_contexto_externo())
      list(df = as.data.frame(raiz), base_id = "dados_analise",
           base_objeto = "dados_analise", nome_amigavel = "Base compartilhada",
           derivada = FALSE)
    })

    dados_modulo <- reactive({ base_contexto()$df })
    revisao_execucao <- execucao_revisao_dados(dados_modulo)
    gatilho_execucao <- reactiveVal(0L)

    # O nível escolhido alimenta as tabelas, as faixas do gráfico e as frases.
    nivel_confianca <- reactive({
      valor <- suppressWarnings(as.numeric(input$conf_level))
      if (!length(valor) || is.na(valor)) valor <- 95
      valor / 100
    })

    assinatura_execucao <- reactive({
      req(input$var_x, input$var_y)
      execucao_assinatura(
        input,
        c("var_y", "var_x", "var_group", "grp_reg", "avaliar_autocorrelacao",
          "conf_level", "custom_title", "custom_label_x", "custom_label_y",
          "rotulo_grupo"),
        revisao_execucao()
      )
    })

    # A troca de base mantém as escolhas cujas colunas ainda existem.
    observe({
      df <- dados_modulo()
      req(df)
      colunas <- names(df)
      manter <- function(atual, validas, padrao) {
        if (!is.null(atual) && is.element(atual, validas)) atual else padrao
      }
      y <- manter(isolate(input$var_y), colunas, colunas[1])
      x <- manter(isolate(input$var_x), colunas, c(setdiff(colunas, y), y)[1])
      grupos <- regressao_colunas_grupo(df)
      updateSelectInput(session, "var_y", choices = colunas, selected = y)
      updateSelectInput(session, "var_x", choices = colunas, selected = x)
      updateSelectInput(session, "var_group", choices = c("Nenhum" = "none", grupos),
                        selected = manter(isolate(input$var_group), grupos, "none"))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa, para a tela e o projeto falarem o
    # mesmo.
    parametros_tela <- function() {
      list(
        resposta = input$var_y,
        preditor = input$var_x,
        grupo = input$var_group %||% "none",
        tipo_modelo = "linear",
        regressao_por_grupo = isTRUE(input$grp_reg),
        nivel_confianca = nivel_confianca(),
        avaliar_autocorrelacao = isTRUE(input$avaliar_autocorrelacao),
        mostrar_equacao = isTRUE(input$show_eq),
        titulo_personalizado = input$custom_title %||% "",
        rotulo_preditor = input$custom_label_x %||% "",
        rotulo_resposta = input$custom_label_y %||% "",
        rotulo_grupo = input$rotulo_grupo %||% ""
      )
    }

    # A análise só roda depois do clique: a mesma chamada que o Projeto R
    # escreve.
    clara_rv <- eventReactive(gatilho_execucao(), {
      df <- dados_modulo()
      req(df, input$var_x, input$var_y)
      parametros <- parametros_tela()
      problema <- regressao_validar(df, parametros)
      validate(need(is.null(problema), problema))
      tryCatch(regressao_clara_rodar(df, parametros),
        error = function(e) validate(need(FALSE, conditionMessage(e))))
    }, ignoreInit = FALSE)

    # As tabelas próprias de cada forma da análise.
    tabelas_reta <- function(res, textos) tagList(
      clara_tela_titulo("Coeficientes"),
      flextable::htmltools_value(clara::exibir_teste(res, tema = "cinza", nota = textos$nota_tabela)),
      clara_tela_titulo("Ajuste do modelo"),
      flextable::htmltools_value(clara::exibir_resumo(res, tema = "cinza"))
    )
    tabelas_retas <- function(res, textos) {
      # Uma inclinação pequena ganha casas, como nas tabelas da ClaRa.
      maior <- max(abs(res$retas$inclinacao))
      casas <- if (maior > 0) max(2, 1 - floor(log10(maior))) else 2
      pares <- res$pares
      tagList(
        clara_tela_titulo("As retas são iguais?"),
        flextable::htmltools_value(clara::exibir_teste(res, tema = "cinza", nota = textos$nota_teste)),
        clara_tela_titulo("A reta de cada grupo"),
        flextable::htmltools_value(clara::exibir_resumo(res, tema = "cinza", nota = textos$nota_tabela)),
        clara_tela_titulo("Comparações das inclinações (Tukey)"),
        clara_tela_tabela(data.frame(
          Comparação = pares$comparacao,
          Diferença = clara::formatar_numero(pares$diferenca, casas),
          IC = paste(clara::formatar_numero(pares$ic_inf, casas), "a",
                     clara::formatar_numero(pares$ic_sup, casas)),
          p = clara::formatar_p(pares$p_ajustado),
          check.names = FALSE))
      )
    }

    output$tabela_resultados_ui <- renderUI({
      r <- clara_rv()
      res <- r$resultado
      por_grupo <- inherits(res, "clara_retas")
      textos <- unclass(r$textos)
      # As equações das retas por grupo ficam na tabela e na legenda da figura.
      frases <- unlist(textos[c("amostra", "teste", if (por_grupo) "comparacoes" else "equacao",
                                "efeito")], use.names = FALSE)
      avisos <- unlist(textos[c("alerta", "poder")], use.names = FALSE)
      avisos <- avisos[nzchar(avisos)]
      efeito <- r$efeito
      pressupostos <- res$pressupostos
      influencia <- res$influencia
      # Com centenas de linhas, a lista completa fica no projeto.
      mostradas <- utils::head(influencia[order(-influencia$cook), , drop = FALSE], 15L)
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (relacionar_variaveis()).", r$versao_clara,
                    if (por_grupo) "regressão com uma reta por grupo" else "regressão linear simples")),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (por_grupo) div(class = "alert alert-info py-2 small", icon("arrow-right"), " ",
                           strong("Próximo passo. "), clara_frases_html(textos$proximo_passo)),
        if (res$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por dados faltantes em %s. Restaram %d observações.",
                  res$amostra$excluidas,
                  paste0("'", c(res$nomes$resposta, res$nomes$preditor, if (por_grupo) res$nomes$grupos),
                         "'", collapse = " ou "),
                  res$amostra$usadas)),
        lapply(avisos, function(a) div(class = "alert alert-light border py-2 small", clara_frases_html(a))),
        hr(),
        if (por_grupo) tabelas_retas(res, textos) else tabelas_reta(res, textos),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        clara_tela_titulo("Pressupostos dos resíduos"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        clara_tela_titulo("Observações para conferir"),
        div(class = "small mb-2", textos$influencia,
            if (nrow(influencia) > nrow(mostradas)) sprintf(
              " Abaixo, as %d de maior distância de Cook; no Projeto R, resultado$influencia traz todas.",
              nrow(mostradas))),
        if (nrow(mostradas)) clara_tela_tabela(data.frame(
          Linha = mostradas$linha_da_base,
          `Resíduo padronizado` = clara::formatar_numero(mostradas$residuo_padronizado),
          Alavancagem = clara::formatar_numero(mostradas$alavancagem, 3),
          Cook = clara::formatar_numero(mostradas$cook, 3),
          check.names = FALSE))
      )
    })

    # A figura principal da ClaRa, a mesma do roteiro. A equação segue a
    # caixa da tela, mesmo depois da execução.
    output$fit_plot <- renderPlot({
      r <- clara_rv()
      r$parametros$mostrar_equacao <- isTRUE(input$show_eq)
      regressao_clara_figura(r)
    })
    output$resid_fit_plot <- renderPlot(clara::grafico_residuos(clara_rv()$resultado))
    output$qq_plot <- renderPlot(clara::grafico_qq(clara_rv()$resultado))

    # O código: as chamadas do Projeto R, seguidas do R comum que roda por
    # trás de relacionar_variaveis().
    r_code_text <- reactive({
      r <- clara_rv()
      item <- list(tipo = "regressao_linear", parametros = r$parametros)
      paste(c(
        "# A regressão em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_regressao_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_regressao_clara_figura(item, "script"),
        "",
        "resultado |>",
        "  grafico_residuos()",
        "resultado |>",
        "  grafico_qq()",
        "",
        "textos <- resultado |>",
        "  escrever_resultados(casas = 2)",
        "",
        "# ---- O R comum por trás de relacionar_variaveis() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, dados_modulo())
      ), collapse = "\n")
    })
    output$script <- renderText(r_code_text())

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- clara_rv()
      res <- r$resultado
      por_grupo <- inherits(res, "clara_retas")
      list(
        analise_id = "regression",
        tipo = "regressao_linear",
        titulo = paste0("Regressão linear: ", input$var_y, " por ", input$var_x,
                        if (por_grupo) paste0(", uma reta por ", input$var_group)),
        parametros = parametros_tela(),
        saidas_disponiveis = c(
          "narrativa", "tabela", "grafico", "pressupostos", "diagnosticos", "console"
        ),
        resultado_resumo = c(
          list(n = res$amostra$usadas, r2 = res$ajuste$r2,
               r2_ajustado = res$ajuste$r2_ajustado, aic = stats::AIC(res$modelo)),
          if (por_grupo) list(p_inclinacoes = res$teste$p[1], conclusao = res$conclusao)),
        codigo_r = r_code_text()
      )
    })

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, clara_rv,
      nome_analise = "A regressão",
      gatilho_rv = gatilho_execucao
    )

    invisible(list(
      resultado = clara_rv,
      base_contexto = base_contexto,
      dados = dados_modulo,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
