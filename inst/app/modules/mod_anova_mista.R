# Módulo: ANOVA com subamostras, pela ClaRa.
# Em cada unidade independente (tanque, rio, praia) mediram-se vários peixes ou
# amostras, uma por linha. A réplica é a unidade: comparar_medias(unidade = )
# faz a ANOVA das médias por unidade, confere com o modelo misto e mostra o
# erro de contar cada subamostra como réplica.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_subamostras_clara_chamada()). O tipo (anova_mista_subamostras) e
# os parâmetros resposta, fator e unidade guardam os nomes dos registros
# antigos, que o projeto com várias análises lê.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e as
# frases.
subamostras_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "anova_mista_subamostras", parametros = parametros)
  clara_tela_rodar(exportacao_subamostras_clara_chamada(item, "tela"), df, parametros)
}

subamostras_clara_figura <- function(r) {
  item <- list(tipo = "anova_mista_subamostras", parametros = r$parametros)
  clara_tela_figura(exportacao_subamostras_clara_figura(item, "tela"), r$resultado)
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
subamostras_validar <- function(df, q) {
  colunas <- c(q$resposta, q$grupo, q$unidade)
  if (any(!nzchar(colunas))) return("Escolha a resposta, o fator e a unidade.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A resposta, o fator e a unidade são três colunas diferentes.")
  if (!is.numeric(df[[q$resposta]])) return("A resposta precisa ser numérica. Confira o tipo da coluna no preparo.")
  NULL
}

# A escolha inicial das três colunas, quando o planejamento não as disse. A
# unidade é um código que se repete nas linhas; o fator, uma coluna de poucos
# níveis que não muda dentro da unidade.
subamostras_sugerir <- function(df) {
  distintos <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
  codigos <- grep("^id_|_id$|^id$|unidade|tanque|viveiro|gaiola|praia|rio$|sitio|local", names(df),
                  value = TRUE, ignore.case = TRUE)
  repetidos <- names(df)[distintos >= 4L & distintos <= nrow(df) / 2]
  unidade <- c(intersect(codigos, repetidos), repetidos)[1]
  fatores <- names(df)[distintos >= 2L & distintos <= 30L]
  if (!is.na(unidade)) {
    constante <- vapply(fatores, function(coluna) distintos[[coluna]] < distintos[[unidade]] &&
      nrow(unique(df[!is.na(df[[coluna]]), c(coluna, unidade)])) <= distintos[[unidade]], logical(1))
    candidatos <- fatores[constante]
    fatores <- c(candidatos[!vapply(df[candidatos], is.numeric, logical(1))], candidatos, fatores)
  }
  numericas <- names(df)[vapply(df, is.numeric, logical(1))]
  resposta <- numericas[distintos[numericas] > 12L & !is.element(numericas, c(codigos, unidade, fatores[1]))]
  list(unidade = unidade, fator = fatores[1],
       resposta = c(resposta, setdiff(numericas, c(unidade, fatores[1])))[1])
}

mod_anova_mista_ui <- function(id) {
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

      # Coluna 1: as variáveis e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Subamostras"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("fator"), "Fator ou condição:", choices = NULL),
            selectInput(ns("unidade"), "Unidade independente:", choices = NULL),
            helpText("A unidade é quem recebeu o tratamento ou foi sorteada: o tanque, o rio, a praia.",
                     "Cada linha é uma subamostra dela: um peixe, um arrasto.",
                     "O código da unidade não se repete de um grupo para outro."),
            uiOutput(ns("ficha_ui")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da resposta (opcional):", placeholder = "ex.: Peso (g)"),
            textInput(ns("rotulo_grupos"), "Rótulo do fator (opcional):", placeholder = "ex.: Ração"),
            textInput(ns("rotulo_unidade"), "Rótulo da unidade (opcional):", placeholder = "ex.: Tanque"),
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
        nav_panel(title = "Quem é a réplica?", icon = icon("scale-balanced"),
          card_body(uiOutput(ns("caminhos_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-column"),
          card_body(
            plotOutput(ns("grafico"), height = "450px"),
            clara_tela_titulo("As unidades, uma a uma"),
            plotOutput(ns("caixas"), height = "360px"))),
        nav_panel(title = "Pares", icon = icon("arrows-left-right"),
          card_body(uiOutput(ns("pares_ui")))),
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
            tags$li("A réplica é a unidade. Medir mais peixes no mesmo tanque melhora a média daquele tanque, mas não cria outro tanque."),
            tags$li("O teste é a ANOVA com uma média por unidade, e os pares vêm do Tukey sobre essas médias. O modelo misto, com todas as subamostras, confere a conclusão."),
            tags$li("Se os dois não concordarem, o resultado está no limite: relate os dois, sem escolher o de menor p."),
            tags$li("Contar cada subamostra como réplica é a pseudorreplicação. A aba \"Quem é a réplica?\" mostra o tamanho desse erro."),
            tags$li("Uma ocasião por vez: se as mesmas unidades foram medidas em várias datas, filtre uma delas numa base derivada."),
            tags$li("Não é o DBC nem são medidas repetidas. Lá, o bloco ou o indivíduo passa por todos os tratamentos; aqui, cada unidade está num tratamento só."))
        )
      )
    )
  )
}

mod_anova_mista_server <- function(id, dados_rv, ficha_rv = NULL) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(dados_rv)
    gatilho_execucao <- reactiveVal(0L)
    ficha <- function() if (is.function(ficha_rv)) ficha_rv() else NULL

    # As colunas de cada papel. A troca de base mantém a escolha, se a coluna
    # ainda existe; sem escolha, vale a ficha do planejamento e, sem ela, a
    # sugestão pela forma dos dados.
    observe({
      df <- dados_rv(); req(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      niveis <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      planejado <- ficha()
      sugestao <- subamostras_sugerir(df)
      escolher <- function(campo, opcoes, da_ficha, sugerida) {
        validas <- intersect(c(isolate(input[[campo]]), da_ficha, sugerida), opcoes)
        updateSelectInput(session, campo, choices = opcoes,
                          selected = if (length(validas)) validas[1] else character())
      }
      escolher("resposta", numericas, as.character(planejado$resposta_coluna %||% ""), sugestao$resposta)
      escolher("fator", names(df)[niveis >= 2L & niveis <= 30L], ficha_fator_coluna(planejado), sugestao$fator)
      escolher("unidade", names(df), as.character(planejado$unidade_coluna %||% ""), sugestao$unidade)
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("resposta", "rotulo_resposta")
    limpar_na_troca("fator", "rotulo_grupos")
    limpar_na_troca("unidade", "rotulo_unidade")

    output$ficha_ui <- renderUI({
      planejado <- ficha()
      req(planejado$analise_sugerida)
      ficha_aviso_analise_ui(planejado, "anova_mista_subamostras")
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      rotulo <- function(campo) trimws(input[[campo]] %||% "")
      list(resposta = input$resposta %||% "", fator = input$fator %||% "",
           unidade = input$unidade %||% "",
           rotulo_resposta = rotulo("rotulo_resposta"), rotulo_grupos = rotulo("rotulo_grupos"),
           rotulo_unidade = rotulo("rotulo_unidade"), titulo_grafico = rotulo("titulo_grafico"),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })
    escolhas <- function(p) exportacao_subamostras_clara_parametros(list(parametros = p))

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$fator), nzchar(p$unidade))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- dados_rv(); p <- parametros(); req(df)
      problema <- subamostras_validar(df, escolhas(p))
      validate(need(is.null(problema), problema))
      r <- tryCatch(subamostras_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A ANOVA com subamostras", gatilho_rv = gatilho_execucao
    )

    # O modelo misto levou à mesma conclusão que as médias por unidade?
    concordam <- function(r) {
      p <- r$resultado$caminhos$p
      alfa <- 1 - r$resultado$nomes$confianca
      (p[1] < alfa) == (p[2] < alfa)
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("teste", "misto", "efeito", "comparacoes")], use.names = FALSE)
      efeito <- r$efeito
      intervalo <- paste(clara::formatar_numero(efeito$ic_inf, 2), "a", clara::formatar_numero(efeito$ic_sup, 2))
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: ANOVA das médias por unidade (comparar_medias()).",
                    r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        div(class = paste("alert py-2 small", if (concordam(r)) "alert-warning" else "alert-danger"),
            clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("ANOVA das médias por unidade"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_anova)),
        clara_tela_titulo("Tamanho de efeito e correlação intraclasse"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 2),
          IC = intervalo,
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo("Resumo de cada grupo"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_tabela))
      )
    })

    # Os três caminhos lado a lado, e onde está a variação.
    output$caminhos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      caminhos <- r$resultado$caminhos
      variancias <- r$resultado$variancias
      unidades <- r$resultado$unidades
      numero <- clara::formatar_numero
      tagList(
        clara_tela_titulo("Três contas para a mesma pergunta"),
        clara_tela_tabela(data.frame(
          Conta = caminhos$caminho,
          `Réplicas` = caminhos$replicas,
          GL = paste(caminhos$gl, caminhos$gl_residuos, sep = "; "),
          F = numero(caminhos$f, 2),
          p = clara::formatar_p(caminhos$p),
          `Para que serve` = caminhos$uso,
          check.names = FALSE)),
        div(class = paste("alert py-2 small mt-2", if (concordam(r)) "alert-secondary" else "alert-danger"),
            clara_frases_html(textos$misto)),
        div(class = "alert alert-warning py-2 small", icon("triangle-exclamation"), " ",
            clara_frases_html(textos$pseudorreplicacao)),
        clara_tela_titulo("Onde está a variação, dentro dos grupos"),
        clara_tela_tabela(data.frame(
          Origem = variancias$origem,
          `Variância` = numero(variancias$variancia, 3),
          Parte = paste0(numero(100 * variancias$parte, 0), "%"),
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$correlacao)),
        clara_tela_titulo("A média de cada unidade"),
        clara_tela_tabela(stats::setNames(
          data.frame(unidades[[1]], unidades[[2]], unidades$subamostras,
                     numero(unidades[[r$resultado$nomes$resposta]], 2)),
          c(r$resultado$nomes$rotulo_grupos, r$resultado$nomes$rotulo_unidade, "Subamostras", "Média")))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      subamostras_clara_figura(r)
    })
    output$caixas <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_boxplot(r$resultado)
    })

    output$pares_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pares <- r$resultado$pares
      numero <- clara::formatar_numero
      tagList(
        clara_tela_titulo("Comparações entre pares"),
        clara_tela_tabela(data.frame(
          Par = pares$comparacao,
          Diferença = numero(pares$diferenca, 2),
          IC = paste(numero(pares$ic_inf, 2), "a", numero(pares$ic_sup, 2)),
          `p ajustado` = clara::formatar_p(pares$p_ajustado),
          check.names = FALSE)),
        div(class = "small text-muted mt-1",
            "Teste de Tukey sobre as médias por unidade. Em B-A, a diferença é B menos A."),
        plotOutput(session$ns("figura_pares"), height = "340px")
      )
    })
    output$figura_pares <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_pares(r$resultado)
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      tagList(
        clara_tela_titulo("Pressupostos, nas médias por unidade"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = ifelse(is.na(pressupostos$estatistica), "",
                               clara::formatar_numero(pressupostos$estatistica, 3)),
          p = ifelse(is.na(pressupostos$p), "", clara::formatar_p(pressupostos$p)),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2",
            clara_frases_html(unclass(r$textos)$pressupostos),
            " A independência entre as unidades não se testa: ela vem do delineamento."),
        plotOutput(session$ns("residuos"), height = "320px"),
        plotOutput(session$ns("qq"), height = "320px")
      )
    })
    output$residuos <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_residuos(r$resultado)
    })
    output$qq <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_qq(r$resultado)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "anova_mista_subamostras", parametros = r$parametros)
      paste(c(
        "# A ANOVA com subamostras em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_subamostras_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado$caminhos",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_subamostras_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de comparar_medias() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, dados_rv())
      ), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      p <- r$parametros
      resultado <- r$resultado
      list(
        analise_id = "anova_mista",
        tipo = "anova_mista_subamostras",
        titulo = sprintf("ANOVA com subamostras: %s por %s, com %s como unidade",
                         p$resposta, p$fator, p$unidade),
        parametros = p,
        saidas_disponiveis = c("narrativa", "descritivos", "tabela", "grafico",
                               "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = resultado$anova$f[1],
          p_valor = resultado$anova$p[1],
          n = as.integer(resultado$amostra$usadas),
          n_unidades = as.integer(resultado$amostra$unidades),
          grupos = nrow(resultado$resumo),
          cci = resultado$cci$valor
        ),
        codigo_r = codigo()
      )
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
