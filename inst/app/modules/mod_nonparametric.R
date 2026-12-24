# Módulo de testes não paramétricos: Mann-Whitney, Wilcoxon pareado e
# Kruskal-Wallis, os três pela ClaRa. O qui-quadrado de independência tem
# módulo próprio, mod_qui_quadrado.R.

# Coalescência de nulos (uso interno)
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# ---- Medianas pela ClaRa: Mann-Whitney, Wilcoxon pareado e Kruskal-Wallis ----
# As telas das medianas rodam a análise como o projeto vai rodar: montam o
# texto da chamada de comparar_medianas() com a mesma função do exportador e
# o avaliam com a base da tela. Devolvem a chamada, o resultado, o efeito e
# as frases.

# O tipo de execução de cada tela das medianas (o que o exportador lê).
np_tipos_clara <- c(mannwhitney = "mann_whitney", wilcoxon = "wilcoxon_pareado",
                    kruskal = "kruskal_wallis")

# A chamada e a figura de cada tela: o Wilcoxon pareado tem as suas (antes e
# depois); o Mann-Whitney e o Kruskal-Wallis, as das medianas de grupos.
np_clara_chamada <- function(item, forma) {
  if (identical(item$tipo, "wilcoxon_pareado")) exportacao_wilcoxon_clara_chamada(item, forma)
  else exportacao_medianas_clara_chamada(item, forma)
}
np_clara_figura <- function(item, forma) {
  if (identical(item$tipo, "wilcoxon_pareado")) exportacao_wilcoxon_clara_figura(item, forma)
  else exportacao_medianas_clara_figura(item, forma)
}

medianas_clara_rodar <- function(df, parametros, tipo = "mann_whitney") {
  item <- list(tipo = tipo, parametros = parametros)
  clara_tela_rodar(np_clara_chamada(item, "tela"), df, parametros, tipo = tipo)
}

# A figura principal da tela: a mesma chamada de grafico_medianas() que o
# roteiro escreve, avaliada sobre o resultado da tela.
medianas_clara_figura <- function(r) {
  item <- list(tipo = r$tipo, parametros = r$parametros)
  clara_tela_figura(np_clara_figura(item, "tela"), r$resultado)
}

# Título curto do teste (para o cabeçalho do card)
np_titulo <- function(fixed_test) {
  switch(fixed_test,
         mannwhitney = "Mann-Whitney",
         wilcoxon    = "Wilcoxon (pareado)",
         kruskal     = "Kruskal-Wallis",
         "Teste não paramétrico")
}

# Corpo de configuração conforme o teste fixado pelo item de menu
np_config_ui <- function(ns, fixed_test) {
  if (fixed_test == "mannwhitney") {
    tagList(
      selectInput(ns("mw_y"), "Variável Numérica (resposta):", choices = NULL),
      selectInput(ns("mw_x"), "Variável de Agrupamento (2 níveis):", choices = NULL),
      selectInput(ns("mw_alt"), "Hipótese Alternativa (H1):",
                  choices = c("Bilateral (≠)" = "two.sided", "Maior (>)" = "greater", "Menor (<)" = "less"))
    )
  } else if (fixed_test == "wilcoxon") {
    tagList(
      selectInput(ns("wil_1"), "Variável 1 (Antes):", choices = NULL),
      selectInput(ns("wil_2"), "Variável 2 (Depois):", choices = NULL),
      selectInput(ns("wil_alt"), "Hipótese Alternativa (H1):",
                  choices = c("Bilateral (≠)" = "two.sided", "Maior (>)" = "greater", "Menor (<)" = "less")),
      helpText("A diferença de cada par é Depois menos Antes; \"Maior\" quer dizer que os valores em Depois tendem a ser maiores.")
    )
  } else {
    tagList(
      selectInput(ns("kw_y"), "Variável Numérica (resposta):", choices = NULL),
      selectInput(ns("kw_x"), "Variável de Agrupamento (3 ou mais níveis):", choices = NULL),
      # O Dunn e as letras sempre saem; aqui se escolhe só o ajuste do p.
      selectInput(ns("kw_padjust"), "Ajuste do p nas comparações de Dunn:",
                  choices = c("Holm" = "holm", "Bonferroni" = "bonferroni",
                              "Benjamini-Hochberg (BH)" = "bh"),
                  selected = "holm"),
      helpText("Holm controla o erro como Bonferroni, com mais poder; BH controla a proporção de falsas descobertas.")
    )
  }
}

mod_nonparametric_ui <- function(id, fixed_test = "mannwhitney") {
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

      # COLUNA 1: CONFIGURAÇÃO DO TESTE
      div(
        card(
          fill = FALSE,
          card_header(paste0("Configuração — ", np_titulo(fixed_test))),
          card_body(
            style = "padding: 12px 15px;",
            np_config_ui(ns, fixed_test),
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

      # COLUNA 2: RESULTADOS
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        id = ns("active_tab"),
        nav_panel(
          title = "Resultado do Teste",
          icon = icon("table"),
          card_body(
            uiOutput(ns("clara_ui"))
          )
        ),
        nav_panel(
          title = "Gráfico",
          icon = icon("chart-bar"),
          card_body(
            plotOutput(ns("test_plot"), height = "450px")
          )
        )
      )),

      # COLUNA 3: AJUDA
      card(
        fill = FALSE,
        card_header("Como interpretar"),
        card_body(
          helpText(HTML(
            "<p style='font-size:0.9rem;'>Os testes não paramétricos não exigem normalidade — comparam <b>postos</b> (ordens).</p>
             <ul style='font-size:0.88rem; padding-left:16px;'>
               <li><b>p &lt; 0,05:</b> rejeita-se H0 (há diferença).</li>
               <li><b>p &ge; 0,05:</b> não se rejeita H0.</li>
             </ul>"
          ))
        )
      )
    )
  )
}

mod_nonparametric_server <- function(id, data_rv, import_info, fixed_test = "mannwhitney") {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As escolhas das telas das medianas numa lista só: é ela que vai para o
    # registro da execução e para a chamada da ClaRa.
    parametros_clara <- reactive({
      if (identical(fixed_test, "wilcoxon")) {
        list(variavel_1 = input$wil_1, variavel_2 = input$wil_2,
             alternativa = input$wil_alt %||% "two.sided", nivel_confianca = 0.95)
      } else if (identical(fixed_test, "kruskal")) {
        list(resposta = input$kw_y, grupo = input$kw_x,
             ajuste_p = input$kw_padjust %||% "holm", nivel_confianca = 0.95)
      } else {
        list(resposta = input$mw_y, grupo = input$mw_x,
             alternativa = input$mw_alt %||% "two.sided", nivel_confianca = 0.95)
      }
    })
    # Quantos grupos o teste exige: dois no Mann-Whitney, três ou mais no
    # Kruskal-Wallis. A tela confere antes de chamar a ClaRa.
    conferir_grupos_clara <- function(df, parametros) {
      if (identical(fixed_test, "wilcoxon")) {
        validate(need(!identical(parametros$variavel_1, parametros$variavel_2),
          "Escolha duas variáveis diferentes: as duas medidas de cada indivíduo."))
        validate(need(is.numeric(df[[parametros$variavel_1]]) && is.numeric(df[[parametros$variavel_2]]),
          "As duas medidas precisam ser numéricas."))
        return(invisible())
      }
      completos <- !is.na(df[[parametros$resposta]]) & !is.na(df[[parametros$grupo]])
      quantos <- length(unique(df[[parametros$grupo]][completos]))
      if (identical(fixed_test, "kruskal")) {
        validate(need(quantos >= 3L,
          "O Kruskal-Wallis compara três ou mais grupos com dados. Com dois, use o Mann-Whitney."))
      } else {
        validate(need(quantos == 2L,
          "A variável de agrupamento precisa ter exatamente 2 grupos com dados. Para três ou mais, use o Kruskal-Wallis."))
      }
    }

    # Atualiza os seletores de variáveis
    observe({
      df <- data_rv()
      req(df)
      num_cols <- names(df)[sapply(df, is.numeric)]
      cat_cols <- names(df)[sapply(df, function(x) is.factor(x) || is.character(x) || is.logical(x) || length(unique(x)) < 15)]
      if (length(cat_cols) == 0) cat_cols <- names(df)
      if (length(num_cols) == 0) num_cols <- names(df)

      manter <- function(atual, escolhas, padrao = NULL) {
        if (!is.null(atual) && atual %in% escolhas) atual else padrao
      }
      updateSelectInput(session, "mw_y", choices = num_cols,
                        selected = manter(isolate(input$mw_y), num_cols, num_cols[1]))
      updateSelectInput(session, "mw_x", choices = cat_cols,
                        selected = manter(isolate(input$mw_x), cat_cols, cat_cols[1]))
      updateSelectInput(session, "wil_1", choices = num_cols,
                        selected = manter(isolate(input$wil_1), num_cols, num_cols[1]))
      updateSelectInput(session, "wil_2", choices = num_cols,
                        selected = manter(isolate(input$wil_2), num_cols,
                                          if (length(num_cols) > 1) num_cols[2] else num_cols[1]))
      updateSelectInput(session, "kw_y", choices = num_cols,
                        selected = manter(isolate(input$kw_y), num_cols, num_cols[1]))
      updateSelectInput(session, "kw_x", choices = cat_cols,
                        selected = manter(isolate(input$kw_x), cat_cols, cat_cols[1]))
    })

    assinatura_execucao <- reactive({
      p <- parametros_clara()
      if (identical(fixed_test, "wilcoxon")) req(p$variavel_1, p$variavel_2) else req(p$resposta, p$grupo)
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    # Resultado do teste selecionado
    calcular_resultado <- function() {
      # A ClaRa, com a chamada do projeto.
      df <- data_rv(); p <- parametros_clara(); req(df)
      if (identical(fixed_test, "wilcoxon")) req(p$variavel_1, p$variavel_2) else req(p$resposta, p$grupo)
      conferir_grupos_clara(df, p)
      r <- tryCatch(medianas_clara_rodar(df, p, np_tipos_clara[[fixed_test]]), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      list(type = fixed_test, clara = r)
    }

    test_results <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, test_results,
      nome_analise = switch(fixed_test, mannwhitney = "O Mann-Whitney",
                            wilcoxon = "O Wilcoxon pareado", "O Kruskal-Wallis"),
      gatilho_rv = gatilho_execucao
    )

    # O painel das medianas (Mann-Whitney, Wilcoxon pareado e Kruskal-Wallis):
    # a narrativa, as tabelas, o efeito e o pressuposto da ClaRa, no tema
    # cinza; no Kruskal-Wallis, também as comparações de Dunn.
    tabela_clara <- function(tabela) {
      flextable::htmltools_value(clara::exibir_tabela(tabela, tema = "cinza"))
    }
    titulo_secao <- function(texto) {
      tags$h6(texto, style = "color: #0F3B5F; font-weight: 700; margin: 14px 0 8px;")
    }
    output$clara_ui <- renderUI({
      res <- test_results()
      req(res)
      r <- res$clara
      resultado <- r$resultado
      kruskal <- identical(res$type, "kruskal")
      pareado <- identical(res$type, "wilcoxon")
      item <- list(tipo = r$tipo, parametros = r$parametros)
      q <- if (pareado) exportacao_wilcoxon_clara_parametros(item) else
        exportacao_medianas_clara_parametros(item)
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "efeito", if (kruskal) "comparacoes")],
                       use.names = FALSE)
      efeito <- r$efeito
      pressupostos <- resultado$pressupostos
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s%s (comparar_medianas()).", r$versao_clara,
                    q$nome_teste, if (kruskal) paste0(", com Dunn ajustado por ", q$nome_ajuste) else "")),
        titulo_secao("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (resultado$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          if (pareado) sprintf(" %d linha(s) foram excluídas por falta de '%s' ou '%s'. Restaram %d pares.",
                               resultado$amostra$excluidas, resultado$nomes$antes, resultado$nomes$depois,
                               resultado$amostra$usadas)
          else sprintf(" %d linha(s) foram excluídas por dados faltantes em '%s' ou '%s'. Restaram %d observações.",
                       resultado$amostra$excluidas, resultado$nomes$resposta, resultado$nomes$grupos,
                       resultado$amostra$usadas)),
        div(class = "alert alert-light border py-2 small", textos$alerta),
        hr(),
        titulo_secao(if (pareado) "Resumo das medidas e da diferença" else "Resumo por grupo"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza",
                                                        nota = textos$nota_tabela)),
        titulo_secao(if (kruskal) "Teste de Kruskal-Wallis" else if (pareado) "Teste de Wilcoxon pareado" else "Teste de Mann-Whitney"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza")),
        if (kruskal) tagList(
          titulo_secao(paste0("Comparações de Dunn (p ajustado por ", q$nome_ajuste, ")")),
          tabela_clara(data.frame(
            Par = resultado$pares$comparacao,
            `Diferença dos postos médios` = clara::formatar_numero(resultado$pares$diferenca_postos),
            z = clara::formatar_numero(resultado$pares$z),
            `p ajustado` = clara::formatar_p(resultado$pares$p_ajustado),
            check.names = FALSE))
        ),
        titulo_secao("Tamanho de efeito"),
        tabela_clara(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        titulo_secao("Pressuposto"),
        # No Wilcoxon pareado, a simetria das diferenças não tem teste comum:
        # vai o coeficiente de assimetria, sem p.
        tabela_clara(if (pareado) data.frame(
          Pressuposto = pressupostos$pressuposto,
          Medida = pressupostos$medida,
          Valor = clara::formatar_numero(pressupostos$valor, 3),
          Leitura = pressupostos$leitura,
          check.names = FALSE) else data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos))
      )
    })

    # Gráfico do teste
    output$test_plot <- renderPlot({
      res <- test_results()
      req(res)
      # A figura principal da ClaRa, a mesma do roteiro.
      medianas_clara_figura(res$clara)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de comparar_medianas().
    r_code_np <- reactive({
      res <- test_results()
      req(res$clara)
      item <- list(tipo = res$clara$tipo, parametros = res$clara$parametros)
      paste(c(
        paste0("# O ", np_titulo(fixed_test), " em ClaRa: as mesmas chamadas do R/analise.R do Projeto R."),
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        np_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        np_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de comparar_medianas() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(res$clara$chamada, data_rv())
      ), collapse = "\n")
    })

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      res <- test_results()
      req(res)
      # As escolhas vão com os nomes que o exportador da ClaRa lê (resposta,
      # grupo, alternativa ou ajuste_p, nivel_confianca; no Wilcoxon pareado,
      # variavel_1 e variavel_2).
      p <- res$clara$parametros
      resultado <- res$clara$resultado
      teste <- resultado$teste
      kruskal <- identical(fixed_test, "kruskal")
      pareado <- identical(fixed_test, "wilcoxon")
      list(
        analise_id = paste0("np_", res$clara$tipo),
        tipo = res$clara$tipo,
        titulo = if (pareado) paste("Wilcoxon pareado:", p$variavel_1, "e", p$variavel_2) else
          paste0(np_titulo(fixed_test), ": ", p$resposta, " por ", p$grupo),
        parametros = c(p, list(fonte = "base")),
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = c(
          list(estatistica = unname(if (kruskal) teste$h else if (pareado) teste$v else teste$w),
               p_valor = unname(teste$p),
               n = as.integer(resultado$amostra$usadas)),
          if (!pareado) list(grupos = nrow(resultado$resumo)),
          if (kruskal) list(graus_liberdade = unname(teste$gl)) else
            list(deslocamento = unname(teste$deslocamento))
        ),
        codigo_r = r_code_np()
      )
    })

    invisible(list(
      resultado = test_results,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
