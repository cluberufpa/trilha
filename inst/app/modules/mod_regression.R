# Módulo de Regressão Linear Simples e Não-Linear da Trilha

# ---- Regressão linear simples pela ClaRa ------------------------------------
# Com "Linear (reta)" e uma reta só (sem retas separadas por grupo), a tela
# roda a análise como o projeto vai rodar: monta o texto da chamada de
# relacionar_variaveis() com a mesma função do exportador e o avalia num
# ambiente em que `base` é a base da tela. Devolve a chamada, o resultado, o
# efeito e as frases. Potência, Von Bertalanffy e retas por grupo seguem sem
# a ClaRa.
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

# Motor de ajuste não-linear (potência, Von Bertalanffy, logístico).
# Fonte canônica: EAPADados; fallback local para execução offline.
if (requireNamespace("EAPADados", quietly = TRUE)) {
  library(EAPADados)
} else if (!exists("ajustar_curva")) {
  .fc_path <- file.path("templates", "funcoes_crescimento.R")
  if (file.exists(.fc_path)) source(.fc_path, encoding = "UTF-8")
}

mod_regression_ui <- function(id) {
  ns <- NS(id)
  aba_ajuste <- "Reta Ajustada"
  aba_residuos <- "Resíduos vs Ajustados"
  aba_diagnostico <- "Normalidade (Q-Q Plot)"
  # Uma reta só (linear, sem retas por grupo): a tela usa a ClaRa, com o tema
  # Ocean e os rótulos da análise; os controles de aparência antigos somem.
  usa_clara_js <- sprintf(
    "input['%s'] == 'linear' && (input['%s'] == 'none' || !input['%s'])",
    ns("model_type"), ns("var_group"), ns("grp_reg"))
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      style = "grid-template-columns: 2.5fr 7fr 2.5fr !important;",

      # COLUNA 1: CONFIGURAÇÃO DO MODELO E RELATÓRIOS
      div(
        card(
          card_header("Configuração do Modelo"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("var_y"), "Variável Dependente (Y):", choices = NULL),
            div(style = "margin-top: -8px;", selectInput(ns("var_x"), "Variável Independente (X):", choices = NULL)),
            div(style = "margin-top: -8px;", selectInput(ns("model_type"), "Tipo de Modelo:",
              choices = c(
                "Linear (reta)"          = "linear",
                "Potência (W = a·L^b)"   = "potencia",
                "Von Bertalanffy"        = "von_bertalanffy"
              ), selected = "linear")),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'linear'", ns("model_type")),
              checkboxInput(ns("avaliar_autocorrelacao"),
                "Testar autocorrelação (linhas na ordem de coleta)", value = FALSE),
              helpText("Ative somente com ordem real de tempo ou posição. A independência também depende do delineamento.")
            ),
            execucao_explicita_controles_ui(ns)
          )
        ),
        card(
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
            ),
            div(style = "margin-top: 8px;"),
            actionButton(ns("export_code"), "Ver Código R", icon = icon("code"),
                         class = "btn-info w-100")
          )
        )
      ),

      # COLUNA 2: ABAS DE RESULTADOS (PRINCIPAL)
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        id = ns("active_tab"),
        nav_panel(
          title = "Tabela de Resultados",
          icon = icon("table"),
          card_body(uiOutput(ns("tabela_resultados_ui")))
        ),
        nav_panel(
          title = aba_ajuste,
          icon = icon("chart-line"),
          card_body(
            plotOutput(ns("fit_plot"), height = "450px")
          )
        ),
        nav_panel(
          title = aba_residuos,
          icon = icon("chart-bar"),
          card_body(
            plotOutput(ns("resid_fit_plot"), height = "450px")
          )
        ),
        nav_panel(
          title = aba_diagnostico,
          icon = icon("chart-area"),
          card_body(
            plotOutput(ns("qq_plot"), height = "450px")
          )
        )
      )),

      # COLUNA 3: PERSONALIZAÇÃO DA ABA ATIVA
      card(
        card_header("Configurações de Exibição"),
        card_body(
          # Controles mostrados apenas quando abas de gráfico estão selecionadas
          conditionalPanel(
            condition = sprintf("input['%s'] != 'Tabela de Resultados'", ns("active_tab")),
            # Cada gráfico conserva os próprios rótulos ao navegar pelas abas.
            conditionalPanel(
              condition = sprintf("input['%s'] == '%s'", ns("active_tab"), aba_ajuste),
              textInput(ns("custom_title"), "Título do Gráfico:", value = ""),
              textInput(ns("custom_label_x"), "Rótulo Eixo X:", value = ""),
              textInput(ns("custom_label_y"), "Rótulo Eixo Y:", value = "")
            ),
            # Na ClaRa, os gráficos de diagnóstico têm títulos e eixos próprios,
            # que explicam o que procurar.
            conditionalPanel(
              condition = sprintf("input['%s'] == '%s' && !(%s)", ns("active_tab"), aba_residuos, usa_clara_js),
              textInput(ns("resid_title"), "Título do Gráfico:", value = ""),
              textInput(ns("resid_label_x"), "Rótulo Eixo X:", value = ""),
              textInput(ns("resid_label_y"), "Rótulo Eixo Y:", value = "")
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == '%s' && !(%s)", ns("active_tab"), aba_diagnostico, usa_clara_js),
              textInput(ns("qq_title"), "Título do Gráfico:", value = ""),
              textInput(ns("qq_label_x"), "Rótulo Eixo X:", value = ""),
              textInput(ns("qq_label_y"), "Rótulo Eixo Y:", value = "")
            ),
            tagList(
              selectInput(ns("var_group"), "Variável de Agrupamento (Cor):", choices = c("Nenhuma" = "none")),
              conditionalPanel(
                condition = sprintf("input['%s'] != 'none'", ns("var_group")),
                div(style = "display: flex; flex-direction: column; gap: 2px; margin-top: -5px; margin-bottom: 10px;",
                  checkboxInput(ns("grp_reg"), "Ajustar reta por grupo (Retas independentes)", value = TRUE),
                  conditionalPanel(
                    condition = sprintf("input['%s']", ns("grp_reg")),
                    div(style = "display: flex; gap: 15px;",
                      checkboxInput(ns("grp_color"), "Mapear Cor", value = TRUE),
                      checkboxInput(ns("grp_fill"), "Mapear Preenchimento", value = TRUE)
                    )
                  ),
                  conditionalPanel(
                    condition = sprintf("!input['%s']", ns("grp_reg")),
                    helpText("Uma reta só, a de todos os pontos; o grupo colore os pontos.")
                  )
                )
              )
            ),
            sliderInput(ns("conf_level"), "Nível de confiança (%):",
                        min = 80, max = 99, value = 95, step = 1),
            conditionalPanel(
              condition = sprintf("!(%s)", usa_clara_js),
              selectInput(ns("graph_theme"), "Tema do Gráfico:",
                          choices = c("Mínimo" = "minimal",
                                      "Clássico" = "classic",
                                      "Preto e Branco" = "bw",
                                      "Cinza" = "gray",
                                      "Light" = "light"),
                          selected = "minimal")
            ),
            # Mostrar a equação somente na aba principal do ajuste.
            conditionalPanel(
              condition = sprintf("input['%s'] == '%s'", ns("active_tab"), aba_ajuste),
              checkboxInput(
                ns("show_eq"),
                "Exibir Equação da Reta",
                value = TRUE
              )
            )
          ),

          # Mensagem informativa para a Tabela de Resultados
          conditionalPanel(
            condition = sprintf("input['%s'] == 'Tabela de Resultados'", ns("active_tab")),
            helpText(HTML(
                "<h5>Resultados Estatísticos</h5>
                <p>Esta aba exibe a fórmula matemática ajustada, a tabela científica de coeficientes (estimativas, erros padrão, estatísticas t e p-valores) e as métricas globais de ajuste:</p>
                <ul>
                  <li><b>R²:</b> Percentual de variância de Y explicada por X.</li>
                  <li><b>RSE:</b> Medida do desvio padrão dos resíduos.</li>
                  <li><b>Estatística F:</b> Teste global de significância do modelo.</li>
                </ul>"
            ))
          )
        )
      )
    )
  )
}

mod_regression_server <- function(id, data_rv, import_info,
                                  base_contexto_externo = NULL) {
  moduleServer(id, function(input, output, session) {
    aba_ajuste <- "Reta Ajustada"
    aba_residuos <- "Resíduos vs Ajustados"
    aba_diagnostico <- "Normalidade (Q-Q Plot)"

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

    # O roteiro exportado recebe o nível escolhido aqui; o mesmo valor alimenta a
    # tabela de coeficientes, os intervalos do gráfico e as frases do relatório.
    nivel_confianca <- reactive({
      valor <- suppressWarnings(as.numeric(input$conf_level))
      if (!length(valor) || is.na(valor)) valor <- 95
      valor / 100
    })

    assinatura_execucao <- reactive({
      req(input$var_x, input$var_y, input$model_type)
      execucao_assinatura(
        input,
        c("var_y", "var_x", "model_type", "var_group",
          "grp_reg", "avaliar_autocorrelacao", "conf_level", "graph_theme",
          "custom_title", "custom_label_x", "custom_label_y"),
        revisao_execucao()
      )
    })

    # Atualiza as escolhas de variáveis com base nos dados importados
    observe({
      df <- dados_modulo()
      req(df)

      # Para Y e X, permitimos todas as colunas (sem supressão de tipo)
      all_cols <- names(df)

      # Manter as seleções atuais se elas continuarem válidas no novo dataset
      curr_y <- input$var_y
      curr_x <- input$var_x
      curr_grp <- input$var_group

      selected_y <- if (!is.null(curr_y) && curr_y %in% all_cols) curr_y else (if (length(all_cols) > 0) all_cols[1] else NULL)
      selected_x <- if (!is.null(curr_x) && curr_x %in% all_cols) curr_x else (if (length(all_cols) > 1 && all_cols[1] == selected_y) all_cols[2] else if (length(all_cols) > 0) all_cols[1] else NULL)
      selected_grp <- if (!is.null(curr_grp) && curr_grp %in% c("none", all_cols)) curr_grp else "none"

      updateSelectInput(session, "var_y", choices = all_cols, selected = selected_y)
      updateSelectInput(session, "var_x", choices = all_cols, selected = selected_x)

      # Atualiza a variável de agrupamento
      updateSelectInput(session, "var_group", choices = c("Nenhuma" = "none", all_cols), selected = selected_grp)
    })

    # Os textos vazios usam os padrões definidos em cada gráfico. Navegar não
    # escreve nos inputs nem altera a assinatura da execução ou seus rótulos.

    # O modelo só é ajustado após o clique explícito.
    model_fit <- eventReactive(gatilho_execucao(), {
      df <- dados_modulo()
      req(df, input$var_x, input$var_y)
      req(input$var_x %in% names(df), input$var_y %in% names(df))

      mt <- input$model_type
      if (is.null(mt) || !nzchar(mt)) mt <- "linear"

      # X e Y devem ser numéricos (linear, potência, Von Bertalanffy)
      validate(
        need(is.numeric(df[[input$var_y]]), "A variável dependente (Y) deve ser numérica para este tipo de modelo."),
        need(is.numeric(df[[input$var_x]]), "A variável independente (X) deve ser numérica para este tipo de modelo.")
      )

      # Remover valores ausentes antes de ajustar o modelo
      clean_df <- df[, c(input$var_x, input$var_y), drop = FALSE]
      clean_df <- na.omit(clean_df)

      if (mt == "linear") {
        validate(
          need(input$var_x != input$var_y, "Escolha variáveis diferentes para X e Y."),
          need(nrow(clean_df) >= 3, "A regressão precisa de pelo menos três pares completos."),
          need(all(vapply(clean_df, function(x) all(is.finite(x)), logical(1))),
            "Há valores infinitos. Confira os cálculos no preparo."),
          need(all(vapply(clean_df, function(x) length(unique(x)) > 1, logical(1))),
            "Resposta e preditor precisam variar; confira as colunas constantes.")
        )
        formula_obj <- as.formula(paste(backtick(input$var_y), "~", backtick(input$var_x)))
        lm(formula_obj, data = clean_df)
      } else {
        # Ajuste não-linear (potência / Von Bertalanffy)
        validate(need(exists("ajustar_curva"), "Motor de ajuste não-linear indisponível."))
        tryCatch(
          ajustar_curva(clean_df, var_y = input$var_y, var_x = input$var_x, tipo = mt),
          error = function(e) validate(need(FALSE, paste("Falha no ajuste:", conditionMessage(e))))
        )
      }
    }, ignoreInit = FALSE)

    # Auxiliar para colocar crase em nomes de variáveis com espaços
    backtick <- function(s) {
      paste0("`", s, "`")
    }

    # Detecta se o ajuste é uma curva não-linear (lista de ajustar_curva) vs lm
    is_curve <- function(fit) is.list(fit) && !is.null(fit$tipo) && !inherits(fit, "lm")

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa, para a tela e o projeto falarem o
    # mesmo.
    parametros_tela <- function() {
      list(
        resposta = input$var_y,
        preditor = input$var_x,
        grupo = input$var_group %||% "none",
        tipo_modelo = input$model_type %||% "linear",
        regressao_por_grupo = isTRUE(input$grp_reg),
        nivel_confianca = nivel_confianca(),
        avaliar_autocorrelacao = isTRUE(input$avaliar_autocorrelacao),
        mostrar_equacao = isTRUE(input$show_eq),
        tema = input$graph_theme %||% "minimal",
        titulo_personalizado = input$custom_title %||% "",
        rotulo_preditor = input$custom_label_x %||% "",
        rotulo_resposta = input$custom_label_y %||% ""
      )
    }

    # Com uma reta só, a análise é a da ClaRa: a mesma chamada que o Projeto R
    # escreve. NULL nos outros modelos e nas retas por grupo.
    clara_rv <- eventReactive(gatilho_execucao(), {
      parametros <- parametros_tela()
      if (!exportacao_regressao_clara_simples(list(tipo = "regressao_linear", parametros = parametros)))
        return(NULL)
      req(model_fit())
      tryCatch(regressao_clara_rodar(dados_modulo(), parametros),
        error = function(e) validate(need(FALSE, paste("A ClaRa não conseguiu ajustar a reta:", conditionMessage(e)))))
    }, ignoreInit = FALSE)

    # Uma tabela qualquer no tema cinza da ClaRa, pronta para a tela.
    tabela_clara <- function(tabela) {
      flextable::htmltools_value(clara::exibir_tabela(tabela, tema = "cinza"))
    }
    titulo_secao <- function(texto) {
      tags$h6(texto, style = "color: #0F3B5F; font-weight: 700; margin: 14px 0 8px;")
    }

    # O painel da tabela: a ClaRa com uma reta só; o caminho antigo nos demais.
    output$tabela_resultados_ui <- renderUI({
      r <- clara_rv()
      if (is.null(r)) {
        return(tagList(
          verbatimTextOutput(session$ns("formula_text")),
          div(style = "margin-bottom: -20px;", DTOutput(session$ns("coef_table"), height = "auto")),
          hr(style = "margin: 10px 0; border-color: #dee2e6;"),
          uiOutput(session$ns("metrics_summary")),
          if (identical(input$model_type, "linear")) tagList(
            hr(), tags$h5("Pressupostos da reta global"),
            DTOutput(session$ns("pressupostos_table")),
            helpText("Leia os testes junto aos gráficos de resíduos e Q-Q. Retas por grupo exigem diagnóstico de cada grupo.")
          )
        ))
      }
      res <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "equacao", "efeito")], use.names = FALSE)
      avisos <- unlist(textos[c("alerta", "poder")], use.names = FALSE)
      avisos <- avisos[nzchar(avisos)]
      efeito <- r$efeito
      pressupostos <- res$pressupostos
      influencia <- res$influencia
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: regressão linear simples (relacionar_variaveis()).",
                    r$versao_clara)),
        titulo_secao("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (res$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por dados faltantes em '%s' ou '%s'. Restaram %d observações.",
                  res$amostra$excluidas, res$nomes$resposta, res$nomes$preditor, res$amostra$usadas)),
        lapply(avisos, function(a) div(class = "alert alert-light border py-2 small", clara_frases_html(a))),
        hr(),
        titulo_secao("Coeficientes"),
        flextable::htmltools_value(clara::exibir_teste(res, tema = "cinza", nota = textos$nota_tabela)),
        titulo_secao("Ajuste do modelo"),
        flextable::htmltools_value(clara::exibir_resumo(res, tema = "cinza")),
        titulo_secao("Tamanho de efeito"),
        tabela_clara(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        titulo_secao("Pressupostos dos resíduos"),
        tabela_clara(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        titulo_secao("Observações para conferir"),
        div(class = "small mb-2", textos$influencia),
        if (nrow(influencia)) tabela_clara(data.frame(
          Linha = influencia$linha_da_base,
          `Resíduo padronizado` = clara::formatar_numero(influencia$residuo_padronizado),
          Alavancagem = clara::formatar_numero(influencia$alavancagem, 3),
          Cook = clara::formatar_numero(influencia$cook, 3),
          check.names = FALSE))
      )
    })

    # Texto da fórmula ajustada
    output$formula_text <- renderPrint({
      fit <- model_fit()
      req(fit)
      if (is_curve(fit)) {
        cat("Modelo:", tipo_curva_label(fit$tipo), "\n")
        cat("Equação ajustada:\n  ", equacao_curva(fit), "\n")
      } else {
        cat("Fórmula do Modelo:\n")
        print(fit$call)
      }
    })

    # Tabela de coeficientes científica
    output$coef_table <- renderDT({
      fit <- model_fit()
      req(fit)

      if (inherits(fit, "lm")) {
        nivel <- nivel_confianca()
        ic_rotulo <- paste0("IC ", formatC(100 * nivel, digits = 0, format = "f"), "%")
        coefs <- broom::tidy(fit, conf.int = TRUE, conf.level = nivel)
        numero <- function(x) formatC(x, digits = 2, format = "f", decimal.mark = ",")
        tabela <- data.frame(
          Parâmetro = c("Intercepto", input$var_x),
          `β estimado` = numero(coefs$estimate), EP = numero(coefs$std.error),
          `IC` = paste0("[", numero(coefs$conf.low), "; ", numero(coefs$conf.high), "]"),
          t = numero(coefs$statistic),
          `p-valor` = ifelse(coefs$p.value < .001, "< 0,001",
            formatC(coefs$p.value, digits = 3, format = "f", decimal.mark = ",")),
          check.names = FALSE)
        names(tabela)[4] <- ic_rotulo
        return(datatable(tabela, options = list(dom = "t", ordering = FALSE),
          rownames = FALSE, selection = "none"))
      }

      coef_matrix <- if (is_curve(fit)) fit$coefs else summary(fit)$coefficients

      # Converte para data frame legível
      df_coef <- as.data.frame(coef_matrix)

      stat_col <- "Valor t"
      names(df_coef) <- c("Estimativa", "Erro Padrão", stat_col, "p-valor")
      df_coef <- cbind(Termo = rownames(df_coef), df_coef)

      # Formatação científica da tabela
      datatable(
        df_coef,
        options = list(dom = 't', ordering = FALSE),
        rownames = FALSE,
        selection = 'none'
      ) %>%
        formatRound(columns = c("Estimativa", "Erro Padrão", stat_col), digits = 4) %>%
        formatSignif(columns = "p-valor", digits = 4)
    })

    # O mesmo ajuste alimenta os testes, sem tratar p > alfa como confirmação.
    pressupostos_reta <- eventReactive(gatilho_execucao(), {
      fit <- model_fit()
      req(inherits(fit, "lm"))
      residuos <- residuals(fit)
      sh <- if (length(residuos) >= 3 && length(residuos) <= 5000 && sd(residuos) > 0)
        shapiro.test(residuos)$p.value else NA_real_
      bp <- tryCatch(as.numeric(performance::check_heteroscedasticity(fit)),
        error = function(e) NA_real_)
      dw <- NA_real_
      if (isTRUE(input$avaliar_autocorrelacao)) {
        set.seed(2026)
        dw <- tryCatch(as.numeric(performance::check_autocorrelation(fit)),
          error = function(e) NA_real_)
      }
      valores <- c(sh, bp, dw)
      leitura <- ifelse(is.na(valores), "Não calculado",
        ifelse(valores < .05, "Evidência de violação", "Sem evidência de violação; não comprova o pressuposto"))
      if (!isTRUE(input$avaliar_autocorrelacao)) leitura[3] <- "Avalie a independência pelo delineamento"
      data.frame(Teste = c("Shapiro-Wilk", "Breusch-Pagan", "Durbin-Watson"),
        `p-valor` = ifelse(is.na(valores), "—", ifelse(valores < .001, "< 0,001",
          formatC(valores, digits = 3, format = "f", decimal.mark = ","))),
        Leitura = leitura, check.names = FALSE)
    }, ignoreInit = FALSE)
    output$pressupostos_table <- renderDT({
      datatable(pressupostos_reta(), options = list(dom = "t", ordering = FALSE),
        rownames = FALSE, selection = "none")
    })

    # Sumário de métricas de ajuste do modelo
    output$metrics_summary <- renderUI({
      fit <- model_fit()
      req(fit)

      # Ajuste não-linear: pseudo-R², RSE, AIC e equação
      if (is_curve(fit)) {
        return(HTML(paste0(
          "<div style='line-height: 1.3;'>",
          "<p style='margin-bottom: 5px;'><b>Pseudo-R²:</b> ", round(fit$pseudo_r2, 4), " (", round(fit$pseudo_r2 * 100, 2), "%)</p>",
          "<p style='margin-bottom: 5px;'><b>Erro Padrão Residual (RSE):</b> ", round(fit$rse, 4), "</p>",
          "<p style='margin-bottom: 5px;'><b>AIC:</b> ", if (is.na(fit$aic)) "-" else round(fit$aic, 2), "</p>",
          "<p style='margin-bottom: 5px;'><b>N (observações):</b> ", fit$n, "</p>",
          "<p style='margin-bottom: 0;'><b>Equação ajustada:</b> ", equacao_curva(fit), "</p>",
          "</div>"
        )))
      }

      sum_fit <- summary(fit)
      r2 <- sum_fit$r.squared
      adj_r2 <- sum_fit$adj.r.squared
      rse <- sum_fit$sigma
      df_residual <- sum_fit$df[2]
      f_stat <- sum_fit$fstatistic

      # Formata p-valor da estatística F
      f_p_val <- if (!is.null(f_stat)) {
        pf(f_stat[1], f_stat[2], f_stat[3], lower.tail = FALSE)
      } else {
        NULL
      }

      f_stat_text <- if (!is.null(f_stat)) {
        sprintf("%.4f (GL: %d; %d, p-valor: %s)",
                f_stat[1], as.integer(f_stat[2]), as.integer(f_stat[3]),
                format.pval(f_p_val, digits = 4))
      } else {
        "N/A"
      }

      HTML(paste0(
        "<div style='line-height: 1.3;'>",
        "<p style='margin-bottom: 5px;'><b>Coeficiente de Determinação do modelo global (R²):</b> ", round(r2, 4), " (", round(r2 * 100, 2), "%)</p>",
        "<p style='margin-bottom: 5px;'><b>R² Ajustado:</b> ", round(adj_r2, 4), "</p>",
        "<p style='margin-bottom: 5px;'><b>Erro Padrão Residual (RSE):</b> ", round(rse, 4), " em ", df_residual, " graus de liberdade</p>",
        "<p style='margin-bottom: 5px;'><b>Estatística F:</b> ", f_stat_text, "</p>",
        "<p style='margin-bottom: 0;'><b>N:</b> ", nobs(fit), " · <b>AIC:</b> ", round(AIC(fit), 2), "</p>",
        "</div>"
      ))
    })

    # Gráfico 1: Reta / Curva Ajustada
    output$fit_plot <- renderPlot({
      # Uma reta só: a figura principal da ClaRa, a mesma do roteiro. A
      # equação segue a caixa da tela, mesmo depois da execução.
      r <- clara_rv()
      if (!is.null(r)) {
        r$parametros$mostrar_equacao <- isTRUE(input$show_eq)
        return(regressao_clara_figura(r))
      }
      df <- dados_modulo()
      req(df, input$var_x, input$var_y)
      fit <- model_fit()
      req(fit)

      # --- Ajuste NÃO-LINEAR: sobrepõe a curva ajustada (potência / VB / logístico) ---
      if (is_curve(fit)) {
        g_theme_nl <- switch(input$graph_theme,
                             "minimal" = theme_minimal(base_size = 14),
                             "classic" = theme_classic(base_size = 14),
                             "bw"      = theme_bw(base_size = 14),
                             "gray"    = theme_gray(base_size = 14),
                             "light"   = theme_light(base_size = 14),
                             theme_minimal(base_size = 14))
        title_nl <- if (nzchar(input$custom_title)) input$custom_title else paste(tipo_curva_label(fit$tipo), "—", input$var_y, "vs", input$var_x)
        x_label_nl <- if (nzchar(input$custom_label_x)) input$custom_label_x else input$var_x
        y_label_nl <- if (nzchar(input$custom_label_y)) input$custom_label_y else input$var_y
        subtitle_nl <- if (input$show_eq) equacao_curva(fit) else NULL
        grid <- curva_predita(fit)
        return(
          ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]])) +
            geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
            geom_line(data = grid, aes(x = .data[[input$var_x]], y = .data[[input$var_y]]),
                      color = "#0d6efd", linewidth = 1.2) +
            g_theme_nl +
            labs(title = title_nl, subtitle = subtitle_nl, x = x_label_nl, y = y_label_nl) +
            theme(
              plot.title = element_text(face = "bold", size = 16, color = "#212529"),
              plot.subtitle = element_text(color = "#0d6efd", face = "italic", size = 13)
            )
        )
      }

      # Determina títulos, rótulos e legenda da equação
      if (input$show_eq) {
        if (input$var_group == "none" || !input$grp_reg) {
          coefs <- coef(fit)
          eq_text <- sprintf("Y = %.4f + (%.4f) * X; R² = %.4f", coefs[1], coefs[2], summary(fit)$r.squared)
        } else {
          df_clean <- df[, c(input$var_x, input$var_y, input$var_group)]
          df_clean <- na.omit(df_clean)
          groups <- unique(df_clean[[input$var_group]])
          eq_text_list <- sapply(groups, function(g) {
            df_sub <- df_clean[df_clean[[input$var_group]] == g, ]
            if (nrow(df_sub) > 2 && length(unique(df_sub[[input$var_x]])) > 1) {
              fit_sub <- lm(as.formula(paste(backtick(input$var_y), "~", backtick(input$var_x))), data = df_sub)
              coefs_sub <- coef(fit_sub)
              sprintf("%s: Y = %.4f + (%.4f) * X; R² = %.4f",
                g, coefs_sub[1], coefs_sub[2], summary(fit_sub)$r.squared)
            } else {
              sprintf("%s: ajuste não estimável (n < 3 ou X constante)", g)
            }
          })
          eq_text <- paste(eq_text_list, collapse = "\n")
        }
        subtitle_val <- eq_text
      } else {
        subtitle_val <- NULL
      }

      title_val <- if (nzchar(input$custom_title)) input$custom_title else paste("Ajuste Linear:", input$var_y, "vs", input$var_x)
      x_label <- if (nzchar(input$custom_label_x)) input$custom_label_x else input$var_x
      y_label <- if (nzchar(input$custom_label_y)) input$custom_label_y else input$var_y

      # Seleciona o tema do ggplot2
      g_theme <- switch(input$graph_theme,
                        "minimal" = theme_minimal(base_size = 14),
                        "classic" = theme_classic(base_size = 14),
                        "bw"      = theme_bw(base_size = 14),
                        "gray"    = theme_gray(base_size = 14),
                        "light"   = theme_light(base_size = 14),
                        theme_minimal(base_size = 14))

      # Condicional de agrupamento
      if (input$var_group != "none") {
        df[[input$var_group]] <- as.factor(df[[input$var_group]])

        if (input$grp_reg) {
          # Mapeamento estrito para RETAS INDEPENDENTES
          if (input$grp_color && input$grp_fill) {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]], group = .data[[input$var_group]], color = .data[[input$var_group]], fill = .data[[input$var_group]])) +
              geom_point(alpha = 0.8, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), linewidth = 1.2)
          } else if (input$grp_color) {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]], group = .data[[input$var_group]], color = .data[[input$var_group]])) +
              geom_point(alpha = 0.8, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), fill = "#cfe2ff", linewidth = 1.2)
          } else if (input$grp_fill) {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]], group = .data[[input$var_group]], fill = .data[[input$var_group]])) +
              geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), color = "#0d6efd", linewidth = 1.2)
          } else {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]], group = .data[[input$var_group]])) +
              geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), color = "#0d6efd", fill = "#cfe2ff", linewidth = 1.2)
          }
        } else {
          # Ajustar RETA GLOBAL ÚNICA (mesmo que haja agrupamento visual)
          if (input$grp_color) {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]])) +
              geom_point(aes(color = .data[[input$var_group]]), alpha = 0.8, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), color = "#0d6efd", fill = "#cfe2ff", linewidth = 1.2)
          } else {
            p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]])) +
              geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
              geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), color = "#0d6efd", fill = "#cfe2ff", linewidth = 1.2)
          }
        }
      } else {
        p <- ggplot(df, aes(x = .data[[input$var_x]], y = .data[[input$var_y]])) +
          geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
          geom_smooth(method = "lm", formula = y ~ x, level = nivel_confianca(), color = "#0d6efd", fill = "#cfe2ff", linewidth = 1.2)
      }

      p + g_theme +
        labs(
          title = title_val,
          subtitle = subtitle_val,
          x = x_label,
          y = y_label
        ) +
        theme(
          plot.title = element_text(face = "bold", size = 16, color = "#212529"),
          plot.subtitle = element_text(color = "#0d6efd", face = "italic", size = 13)
        )
    })

    # Gráfico 2: Resíduos vs Ajustados
    output$resid_fit_plot <- renderPlot({
      r <- clara_rv()
      if (!is.null(r)) return(clara::grafico_residuos(r$resultado))
      fit <- model_fit()
      req(fit)
      mdl <- if (is_curve(fit)) fit$modelo else fit

      diag_data <- data.frame(
        Ajustados = fitted(mdl),
        Residuos = residuals(mdl)
      )

      # Títulos e rótulos customizados
      title_val <- if (nzchar(input$resid_title %||% "")) input$resid_title else "Resíduos vs Valores Ajustados"
      x_label <- if (nzchar(input$resid_label_x %||% "")) input$resid_label_x else "Valores Ajustados (Fitted)"
      y_label <- if (nzchar(input$resid_label_y %||% "")) input$resid_label_y else "Resíduos (Residuals)"

      g_theme <- switch(input$graph_theme,
                        "minimal" = theme_minimal(base_size = 14),
                        "classic" = theme_classic(base_size = 14),
                        "bw"      = theme_bw(base_size = 14),
                        "gray"    = theme_gray(base_size = 14),
                        "light"   = theme_light(base_size = 14),
                        theme_minimal(base_size = 14))

      ggplot(diag_data, aes(x = Ajustados, y = Residuos)) +
        geom_point(color = "#495057", alpha = 0.7, size = 2.5) +
        geom_hline(yintercept = 0, linetype = "dashed", color = "#dc3545", linewidth = 1) +
        geom_smooth(method = "loess", formula = y ~ x, color = "#198754", fill = "#d1e7dd", se = FALSE, linewidth = 1) +
        g_theme +
        labs(
          title = title_val,
          x = x_label,
          y = y_label
        ) +
        theme(
          plot.title = element_text(face = "bold", size = 16, color = "#212529")
        )
    })

    # Gráfico 3: Normal Q-Q dos resíduos.
    output$qq_plot <- renderPlot({
      r <- clara_rv()
      if (!is.null(r)) return(clara::grafico_qq(r$resultado))
      fit <- model_fit()
      req(fit)

      # Resíduos padronizados (rstandard não existe para nls: usa z-score dos resíduos)
      std_resid <- if (is_curve(fit)) {
        as.numeric(scale(residuals(fit$modelo)))
      } else {
        tryCatch(rstandard(fit), error = function(e) residuals(fit, type = "pearson"))
      }
      diag_data <- data.frame(ResiduosStd = std_resid)

      # Títulos e rótulos customizados
      title_val <- if (nzchar(input$qq_title %||% "")) input$qq_title else "Normal Q-Q Plot"
      x_label <- if (nzchar(input$qq_label_x %||% "")) input$qq_label_x else "Quantis Teóricos"
      y_label <- if (nzchar(input$qq_label_y %||% "")) input$qq_label_y else "Resíduos Padronizados"

      g_theme <- switch(input$graph_theme,
                        "minimal" = theme_minimal(base_size = 14),
                        "classic" = theme_classic(base_size = 14),
                        "bw"      = theme_bw(base_size = 14),
                        "gray"    = theme_gray(base_size = 14),
                        "light"   = theme_light(base_size = 14),
                        theme_minimal(base_size = 14))

      ggplot(diag_data, aes(sample = ResiduosStd)) +
        stat_qq(color = "#495057", alpha = 0.7, size = 2.5) +
        stat_qq_line(color = "#0d6efd", linewidth = 1) +
        g_theme +
        labs(
          title = title_val,
          x = x_label,
          y = y_label
        ) +
        theme(
          plot.title = element_text(face = "bold", size = 16, color = "#212529")
        )
    })

    # --- EXPORTAR CÓDIGO R ---

    # Gera o código R de reprodutibilidade reativamente
    r_code_text <- reactive({
      req(input$var_x, input$var_y, import_info())
      info <- import_info()
      base_execucao <- base_contexto()

      # Uma reta só: o código é o da ClaRa, as mesmas chamadas do Projeto R,
      # seguidas do R comum que roda por trás de relacionar_variaveis().
      r <- tryCatch(clara_rv(), error = function(e) NULL)
      if (!is.null(r)) {
        item <- list(tipo = "regressao_linear", parametros = r$parametros)
        return(paste(c(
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
        ), collapse = "\n"))
      }

      # 1. Carregamento de Pacotes
      code <- c(
        "# --- Código de Reprodutibilidade da Trilha ---",
        "library(ggplot2)",
        "library(readxl)",
        ""
      )

      # 2. Carregamento de Dados
      if (info$source == "package") {
        code <- c(code,
          if (pacote_origem_clara(info)) "# Carregar o conjunto. Se a clara faltar, instale uma vez:" else
            "# Carregar pacote e dataset. Se o EAPADados faltar, instale uma vez:",
          if (pacote_origem_clara(info)) "# remotes::install_github('cluberufpa/ClaRa')" else
            "# remotes::install_github('astuciasnor/EAPADados')",
          pacote_leitura_linhas(info, "dados", "lazy"),
          ""
        )
      } else {
        # Local
        ext <- tolower(tools::file_ext(info$file_name))
        if (ext %in% c("xlsx", "xls")) {
          code <- c(code,
            "# Carregar dados do Excel",
            sprintf("caminho_arquivo <- 'dados/%s'", info$file_name),
            "if (!file.exists(caminho_arquivo)) {",
            sprintf("  caminho_arquivo <- '%s'", info$file_name),
            "}",
            sprintf("dados <- as.data.frame(read_excel(caminho_arquivo, sheet = '%s'))", info$excel_sheet),
            ""
          )
        } else {
          # CSV
          code <- c(code,
            "# Carregar dados do CSV",
            sprintf("caminho_arquivo <- 'dados/%s'", info$file_name),
            "if (!file.exists(caminho_arquivo)) {",
            sprintf("  caminho_arquivo <- '%s'", info$file_name),
            "}",
            sprintf("dados <- read.csv(caminho_arquivo, header = %s, sep = '%s', dec = '%s')",
                    as.character(info$csv_header), info$csv_sep, info$csv_dec),
            ""
          )
        }
      }

      if (isTRUE(base_execucao$derivada)) {
        base_registro <- bases_obter(registros_bases(), base_execucao$base_id)
        receita <- strsplit(bases_codigo(base_registro), "\n", fixed = TRUE)[[1]]
        receita <- receita[!grepl("^print\\(", receita)]
        code <- c(
          code,
          "# Base derivada escolhida na Trilha",
          "# O Projeto R integrado incluirá antes os tratamentos da Base Compartilhada.",
          "dados_analise <- dados",
          receita,
          sprintf("dados <- %s", base_execucao$base_objeto),
          ""
        )
      } else {
        code <- c(code, "# Base utilizada na análise: dados_analise", "")
      }

      # 3. Ajuste do Modelo
      mt <- input$model_type
      if (is.null(mt) || !nzchar(mt)) mt <- "linear"

      if (mt == "linear") {
        code <- c(code,
          "# Ajustar modelo de Regressão Linear Simples",
          sprintf("modelo <- lm(`%s` ~ `%s`, data = dados)", input$var_y, input$var_x),
          "print(summary(modelo))",
          "# Coeficientes com IC e métricas globais, ainda sem arredondamento.",
          "tabela_coeficientes <- broom::tidy(modelo, conf.int = TRUE, conf.level = ",
          format(nivel_confianca(), digits = 15, decimal.mark = "."), ")",
          "metricas_modelo <- broom::glance(modelo)",
          "print(tabela_coeficientes)",
          "print(metricas_modelo)",
          "# Examine os resíduos, não a normalidade de X ou Y isoladamente.",
          "dados_diagnostico <- broom::augment(modelo)",
          "residuos <- dados_diagnostico$.resid",
          "if (length(residuos) >= 3 && length(residuos) <= 5000 && sd(residuos) > 0) {",
          "  print(shapiro.test(residuos))",
          "}",
          "print(performance::check_heteroscedasticity(modelo))",
          if (isTRUE(input$avaliar_autocorrelacao)) c(
            "# A ordem das linhas foi confirmada como ordem real de coleta.",
            "set.seed(2026)",
            "print(performance::check_autocorrelation(modelo))"
          ) else "# Independência: confira o delineamento; autocorrelação não foi testada.",
          "# p acima de 0,05 não comprova pressupostos. Complete com os gráficos.",
          ""
        )
      } else {
        code <- c(code,
          "# Ajustar modelo não-linear usando EAPADados",
          sprintf("modelo <- ajustar_curva(dados, var_y = '%s', var_x = '%s', tipo = '%s')", input$var_y, input$var_x, mt),
          "print(modelo$coefs)",
          ""
        )
      }

      if (mt == "linear" && input$var_group != "none" && isTRUE(input$grp_reg)) {
        code <- c(code,
          "# Ajustes separados: cada equação e R² usa apenas sua categoria.",
          sprintf("grupos_regressao <- split(dados, dados[[%s]], drop = TRUE)", encodeString(input$var_group, quote = '"')),
          "texto_grupos <- vapply(names(grupos_regressao), function(g) {",
          "  sub <- model.frame(formula(modelo), data = grupos_regressao[[g]], na.action = na.omit)",
          "  if (nrow(sub) < 3 || length(unique(sub[[2]])) < 2) return(paste(g, ': ajuste não estimável'))",
          "  ajuste <- lm(formula(modelo), data = sub)",
          "  sprintf('%s: Y = %.4f + (%.4f) * X; R² = %.4f', g, coef(ajuste)[1], coef(ajuste)[2], summary(ajuste)$r.squared)",
          "}, character(1))", "")
      }
      # 4. Gráfico ggplot2 com condicional de agrupamento
      theme_code <- switch(input$graph_theme,
                           "minimal" = "theme_minimal(base_size = 14)",
                           "classic" = "theme_classic(base_size = 14)",
                           "bw"      = "theme_bw(base_size = 14)",
                           "gray"    = "theme_gray(base_size = 14)",
                           "light"   = "theme_light(base_size = 14)",
                           "theme_minimal(base_size = 14)")

      # Os rótulos da reta são preservados, qualquer que seja a aba em exibição.
      title_val <- if (nzchar(input$custom_title)) input$custom_title else {
        if (mt == "linear") paste("Ajuste Linear:", input$var_y, "vs", input$var_x)
        else paste("Modelo Ajustado:", input$var_y, "vs", input$var_x)
      }
      x_label <- if (nzchar(input$custom_label_x)) input$custom_label_x else input$var_x
      y_label <- if (nzchar(input$custom_label_y)) input$custom_label_y else input$var_y

      if (input$var_group != "none") {
        plot_lines <- c(
          "# Converter variável de agrupamento para fator",
          sprintf("dados$`%s` <- as.factor(dados$`%s`)", input$var_group, input$var_group),
          "",
          "# Gerar gráfico da reta ajustada com ggplot2 (com agrupamento)",
          sprintf("ggplot(dados, aes(x = `%s`, y = `%s`, color = `%s`, fill = `%s`)) +", input$var_x, input$var_y, input$var_group, input$var_group),
          "  geom_point(alpha = 0.8, size = 2.5) +",
          if (isTRUE(input$grp_reg)) sprintf("  geom_smooth(method = 'lm', formula = y ~ x, level = %s, linewidth = 1.2) +", format(nivel_confianca(), decimal.mark = ".")) else
            sprintf("  geom_smooth(aes(group = 1), method = 'lm', formula = y ~ x, level = %s, linewidth = 1.2) +", format(nivel_confianca(), decimal.mark = ".")),
          sprintf("  %s +", theme_code),
          "  labs("
        )
      } else {
        plot_lines <- c(
          "# Gerar gráfico da reta ajustada com ggplot2",
          sprintf("ggplot(dados, aes(x = `%s`, y = `%s`)) +", input$var_x, input$var_y),
          "  geom_point(color = '#495057', alpha = 0.7, size = 2.5) +",
          sprintf("  geom_smooth(method = 'lm', formula = y ~ x, level = %s, color = '#0d6efd', fill = '#cfe2ff', linewidth = 1.2) +", format(nivel_confianca(), decimal.mark = ".")),
          sprintf("  %s +", theme_code),
          "  labs("
        )
      }

      plot_lines <- c(plot_lines, sprintf("    title = '%s',", title_val))

      if (input$show_eq) {
        fit <- tryCatch(model_fit(), error = function(e) NULL)
        if (!is.null(fit)) {
          coefs <- coef(fit)
          if (mt == "linear") {
            plot_lines <- c(plot_lines,
              if (input$var_group != "none" && isTRUE(input$grp_reg))
                "    subtitle = paste(texto_grupos, collapse = '\n')," else
                "    subtitle = sprintf('Y = %.4f + (%.4f) * X; R² = %.4f', coef(modelo)[1], coef(modelo)[2], summary(modelo)$r.squared),")
          } else {
            plot_lines <- c(plot_lines, sprintf("    subtitle = 'Y = %.4f + (%.4f) * X',", coefs[1], coefs[2]))
          }
        } else {
          plot_lines <- c(plot_lines, "    subtitle = 'Equação ajustada',")
        }
      }

      plot_lines <- c(plot_lines,
        sprintf("    x = '%s',", x_label),
        sprintf("    y = '%s'", y_label),
        "  ) +",
        "  theme(",
        "    plot.title = element_text(face = 'bold', size = 16, color = '#212529'),",
        "    plot.subtitle = element_text(color = '#0d6efd', face = 'italic', size = 13)",
        "  )"
      )

      code <- c(code, plot_lines)

      paste(code, collapse = "\n")
    })

    # Exibe modal com o código R gerado
    observeEvent(input$export_code, {
      showModal(modalDialog(
        title = "Código R de Reprodutibilidade",
        size = "l",
        easyClose = TRUE,
        fade = TRUE,
        footer = tagList(
          downloadButton(session$ns("download_code"), "Baixar Script (.R)", class = "btn-success"),
          modalButton("Fechar")
        ),
        tagList(
          p("Copie o código R abaixo ou clique no botão de download para salvar o script que reproduz esta análise estatística e gráfico:"),
          verbatimTextOutput(session$ns("r_code_preview"))
        )
      ))
    })

    # Exibe a prévia do código no modal
    output$r_code_preview <- renderPrint({
      cat(r_code_text())
    })

    # Download do script .R
    output$download_code <- downloadHandler(
      filename = function() {
        paste0("analise_regressao_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".R")
      },
      content = function(file) {
        writeLines(r_code_text(), file)
      }
    )

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      fit <- model_fit()
      req(fit, input$var_x, input$var_y)
      tipo <- if (is_curve(fit)) paste0("regressao_", fit$tipo) else "regressao_linear"
      analise_id <- "regression"
      titulo <- paste("Regressão linear:", input$var_y, "por", input$var_x)
      resumo <- if (is_curve(fit)) {
        list(n = fit$n, pseudo_r2 = fit$pseudo_r2, aic = fit$aic)
      } else {
        sm <- summary(fit)
        list(n = stats::nobs(fit), r2 = sm$r.squared,
             r2_ajustado = sm$adj.r.squared, aic = stats::AIC(fit))
      }
      list(
        analise_id = analise_id,
        tipo = tipo,
        titulo = titulo,
        parametros = parametros_tela(),
        saidas_disponiveis = c(
          "narrativa", "tabela", "grafico", "pressupostos", "diagnosticos", "console"
        ),
        resultado_resumo = resumo,
        codigo_r = paste(r_code_text(), collapse = "\n")
      )
    })

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, model_fit,
      nome_analise = "A regressão",
      gatilho_rv = gatilho_execucao
    )

    invisible(list(
      modelo = model_fit,
      base_contexto = base_contexto,
      dados = dados_modulo,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
