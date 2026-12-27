# Módulo: PERMANOVA, pela ClaRa.
# Os grupos diferem quando se olham todas as variáveis juntas? É a ANOVA de um
# fator com muitas respostas, feita sobre as distâncias, com o p por
# permutações. O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela monta a chamada de comparar_medias(variaveis = ) com a mesma função do
# exportador (exportacao_permanova_clara_chamada()) e a avalia com a base da
# tela. Ela pergunta quem é independente: com subamostras, a unidade entra pela
# média; se uma coluna parece ser a unidade e não foi escolhida, a tela avisa.
# Um fator só; blocos, medidas repetidas e interação pedem outro sorteio. As
# decisões estão em docs/PERMANOVA.md.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

permanova_clara_rodar <- function(df, parametros) clara_tela_rodar(
  exportacao_permanova_clara_chamada(list(tipo = "permanova", parametros = parametros), "tela"), df, parametros)

permanova_clara_figura <- function(r) clara_tela_figura(
  exportacao_permanova_clara_figura(list(tipo = "permanova", parametros = r$parametros), "tela"), r$resultado)

# Nomes de coluna que costumam ser de réplicas, e não de grupos nem de medidas.
permanova_codigo <- "^id_|_id$|^id$|unidade|tanque|aquario|viveiro|gaiola|praia|rio$|sitio|local|individuo|animal"

# As colunas que podem ser a unidade: códigos ou categorias que se repetem. Uma
# família de colunas numéricas de mesmo começo (as espécies) fica fora.
permanova_colunas_unidade <- function(df, variaveis = character()) {
  numericas <- names(df)[vapply(df, is.numeric, logical(1))]
  for (prefixo in names(escolha_prefixos(numericas)))
    variaveis <- c(variaveis, numericas[startsWith(numericas, prefixo)])
  serve <- vapply(df, function(x) {
    if (is.list(x) || (is.numeric(x) && any(x != round(x), na.rm = TRUE))) return(FALSE)
    distintos <- length(unique(x[!is.na(x)]))
    distintos >= 4L && distintos < sum(!is.na(x))
  }, logical(1))
  setdiff(names(df)[serve], variaveis)
}

# Uma coluna que parece ser a unidade: repete-se nas linhas, é mais fina que o
# grupo e nunca muda de grupo. Os locais de um rio, os tanques de uma dieta.
permanova_unidade_provavel <- function(df, grupo, variaveis) {
  for (coluna in permanova_colunas_unidade(df, c(variaveis, grupo))) {
    x <- df[[coluna]]
    if (is.numeric(x) && !grepl(permanova_codigo, coluna, ignore.case = TRUE)) next
    pares <- unique(stats::na.omit(df[c(coluna, grupo)]))
    if (!anyDuplicated(pares[[coluna]]) && nrow(pares) > length(unique(pares[[grupo]]))) return(coluna)
  }
  ""
}

mod_permanova_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE,
      style = "grid-template-columns: 3fr 6fr 2.5fr !important; align-items:start !important;",
      div(
        card(fill = FALSE, card_header("Configuração — PERMANOVA"),
          card_body(style = "padding: 12px 15px;",
            selectInput(ns("grupo"), "Grupos a comparar:", choices = NULL),
            selectInput(ns("unidade"), "Quem é independente (a réplica)?", choices = c("(cada linha é uma unidade)" = "")),
            helpText("Se várias linhas vêm do mesmo local, tanque ou indivíduo, escolha a coluna dele: cada um entra com a sua média."),
            hr(),
            escolha_variaveis_ui(ns),
            escolha_distancia_ui(ns),
            hr(),
            radioButtons(ns("permutacoes"), "Permutações:", inline = TRUE,
                         choices = c("999" = "999", "9999 (demora mais)" = "9999")),
            numericInput(ns("semente"), "Semente do sorteio:", value = 1, min = 1, max = 99999, step = 1),
            selectInput(ns("ajuste_p"), "Correção do p nos pares:",
                        choices = c("Holm" = "holm", "Bonferroni" = "bonferroni", "Benjamini-Hochberg" = "bh")),
            numericInput(ns("setas"), "Setas de variáveis no mapa (0 = nenhuma):", value = 8, min = 0, max = 20, step = 1),
            textAreaInput(ns("rotulos"), "Nomes das colunas (opcional, um por linha):", rows = 3,
                          placeholder = "condicao = Condição\nlocal_id = Local"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Mapa", icon = icon("diagram-project"),
          card_body(plotOutput(ns("mapa"), height = "560px"),
                    div(class = "small text-muted",
                        "O mapa das distâncias (PCoA). O contorno é a volta dos pontos de cada grupo, e não um ",
                        "intervalo de confiança. O teste usou todas as distâncias; o mapa mostra só dois eixos."))),
        nav_panel(title = "Espalhamento", icon = icon("up-right-and-down-left-from-center"),
          card_body(uiOutput(ns("espalhamento_ui")), plotOutput(ns("espalhamento"), height = "420px"))),
        nav_panel(title = "Pares", icon = icon("arrows-left-right"), card_body(uiOutput(ns("pares_ui")))),
        nav_panel(title = "O que conferir", icon = icon("list-check"), card_body(uiOutput(ns("conferir_ui")))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li("É a ANOVA de um fator com muitas respostas: pergunta se as observações do mesmo grupo estão mais perto umas das outras do que o acaso daria."),
            tags$li("O p vem de sortear os grupos de novo, muitas vezes. A semente repete o mesmo sorteio."),
            tags$li("O R² é a parte da variação das distâncias que está entre os grupos."),
            tags$li("O teste reage à posição e também ao espalhamento dos grupos. Por isso os dois saem juntos: veja a aba Espalhamento."),
            tags$li("Ele não diz qual variável muda. A lista das que mais acompanham os grupos é uma pista, sem teste.")),
          hr(),
          strong("Só se sorteia o que é independente"),
          p(class = "mb-2", "Dez peixes do mesmo tanque não são dez réplicas: quem recebeu o tratamento foi o tanque. ",
            "Contar cada peixe faz o p diminuir sem motivo."),
          strong("Poucas réplicas"),
          p(class = "mb-2", "Com 3 contra 3, há só 10 divisões possíveis, e o p de um par não desce de 0,1. O teste geral pode valer; os pares, não."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Uma variável só: use a ANOVA ou o Kruskal-Wallis."),
            tags$li("Os mesmos indivíduos ou locais em todos os grupos (medidas repetidas, blocos): o sorteio teria de ser outro, e esta tela não o faz."),
            tags$li("Dois fatores e a interação: ainda não. Junte-os numa coluna, em Calcular Variável, para comparar as combinações."),
            tags$li("Grupos que o agrupamento formou com as mesmas variáveis: eles foram feitos para diferir."))))
    )
  )
}

mod_permanova_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    escolha_variaveis_server(input, output, session, data_rv)
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      grupos <- pca_colunas(df, "grupo")
      # De começo, uma coluna de categorias que não pareça réplica nem número.
      categorias <- grupos[!vapply(df[grupos], function(x) is.numeric(x) || is.logical(x), logical(1))]
      provaveis <- categorias[!grepl(permanova_codigo, categorias, ignore.case = TRUE)]
      escolha_coluna_atualizar(session, input, "grupo", grupos, padrao = c(provaveis, categorias, grupos)[1])
      escolha_coluna_atualizar(session, input, "unidade", permanova_colunas_unidade(df),
                               c("(cada linha é uma unidade)" = ""))
    })

    parametros <- reactive({
      variaveis <- as.character(input$variaveis %||% character())
      c(list(variaveis = variaveis,
             prefixo = escolha_prefixo(variaveis, names(data_rv())),
             grupo = as.character(input$grupo %||% ""),
             unidade = as.character(input$unidade %||% "")),
        escolha_distancia_ler(input),
        list(permutacoes = as.integer(input$permutacoes %||% 999L),
             semente = suppressWarnings(as.integer(input$semente %||% 1L)),
             ajuste_p = input$ajuste_p %||% "holm",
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
      problema <- if (!nzchar(p$grupo)) "Escolha a coluna dos grupos." else
        if (identical(p$grupo, p$unidade)) "O grupo e a unidade são duas colunas diferentes: a unidade é a réplica dentro do grupo." else
        if (is.na(p$semente)) "Escreva a semente: um número inteiro, como 1." else
        escolha_validar(df, p, c(p$grupo, p$unidade))
      validate(need(is.null(problema), problema))
      r <- tryCatch(permanova_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r$unidade_provavel <- if (nzchar(p$unidade)) "" else permanova_unidade_provavel(df, p$grupo, p$variaveis)
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A PERMANOVA", gatilho_rv = gatilho_execucao)

    aviso <- function(...) div(class = "alert alert-warning py-2 small", ...)
    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: comparar_medias(variaveis = ).", r$versao_clara)),
        if (nzchar(r$unidade_provavel)) aviso(
          strong("Cada linha é mesmo independente? "),
          sprintf(paste("A coluna %s se repete nas linhas e fica sempre no mesmo grupo: parece ser a réplica.",
                        "Se for, escolha-a em Quem é independente e execute de novo."), r$unidade_provavel)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(c(textos$amostra, textos$teste, textos$efeito, textos$dispersao, textos$conclusao))),
        lapply(textos$alerta[nzchar(textos$alerta)], function(a) aviso(clara_frases_html(a))),
        hr(),
        clara_tela_titulo("Os dois testes: a posição e o espalhamento"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_teste(r$resultado, tema = "cinza", nota = textos$nota_teste))),
        clara_tela_titulo("Os grupos"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        clara_tela_titulo("O tamanho do efeito"),
        clara_tela_tabela(data.frame(Medida = r$efeito$medida, Valor = clara::formatar_numero(r$efeito$valor, 2),
                                     Leitura = r$efeito$leitura, check.names = FALSE)),
        div(class = "small mt-2", clara_frases_html(textos$variaveis)),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites)))
    })
    output$mapa <- renderPlot({ r <- resultado_rv(); req(r); permanova_clara_figura(r) })
    output$espalhamento <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_boxplot(r$resultado) })
    output$espalhamento_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      tagList(clara_tela_titulo("Os grupos se espalham de modo parecido?"),
              div(class = "alert alert-secondary small", clara_frases_html(c(textos$dispersao, textos$conclusao))))
    })
    output$pares_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pares <- r$resultado$pares
      if (nrow(pares) < 2L) return(div(class = "small", "Com dois grupos, o teste geral já é a comparação do par."))
      p <- function(x) ifelse(x < .001, "< 0,001", clara::formatar_numero(x, 3))
      tagList(
        clara_tela_titulo("Uma PERMANOVA para cada par"),
        clara_tela_tabela(data.frame(Par = pares$comparacao, F = clara::formatar_numero(pares$f, 2),
          `R²` = clara::formatar_numero(pares$r2, 2), p = p(pares$p), `p corrigido` = p(pares$p_ajustado),
          `Menor p corrigido possível` = p(pares$p_minimo), check.names = FALSE)),
        div(class = "small text-muted mb-2",
            "Com poucas réplicas há poucos sorteios diferentes, e o p não desce de certo valor. Se o menor possível ",
            "passa de 0,05, não achar diferença naquele par não quer dizer nada."),
        div(class = "alert alert-secondary small", clara_frases_html(unclass(r$textos)$comparacoes)))
    })
    output$conferir_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      caminhos <- r$resultado$caminhos
      p <- function(x) ifelse(x < .001, "< 0,001", clara::formatar_numero(x, 3))
      tagList(
        clara_tela_titulo("Antes de concluir"),
        escolha_conferencias_ui(r$resultado$verificacoes),
        clara_tela_titulo("A conclusão mudaria com outra escolha?"),
        clara_tela_tabela(data.frame(Caminho = caminhos$caminho, n = as.integer(caminhos$n),
          F = clara::formatar_numero(caminhos$f, 2), `R²` = clara::formatar_numero(caminhos$r2, 2),
          p = p(caminhos$p), `p da dispersão` = p(caminhos$p_dispersao), check.names = FALSE)),
        if (nzchar(textos$caminhos)) div(class = "alert alert-secondary small", clara_frases_html(textos$caminhos)),
        if (nzchar(textos$pseudorreplicacao)) aviso(clara_frases_html(textos$pseudorreplicacao)))
    })

    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "permanova", parametros = r$parametros)
      paste(c(
        "# A PERMANOVA em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_permanova_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", exportacao_permanova_clara_figura(item, "script"), "",
        "resultado |>", "  grafico_boxplot()  # o espalhamento de cada grupo", "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de comparar_medias() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      list(
        analise_id = "permanova",
        tipo = "permanova",
        titulo = sprintf("PERMANOVA: %d variáveis por %s", length(r$parametros$variaveis), r$parametros$grupo),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          n = sum(r$resultado$resumo$n),
          n_excluidos = as.integer(r$resultado$amostra$excluidas),
          f = r$resultado$permanova$f[1], r2 = r$resultado$permanova$r2[1], p = r$resultado$permanova$p[1],
          p_dispersao = r$resultado$dispersao$p[1], conclusao = r$resultado$conclusao),
        codigo_r = codigo())
    })
    invisible(list(resultado = resultado_rv, estado_execucao = estado_execucao,
                   estado_execucao_ui = exec_ctrl$estado, execucao_atualizada = exec_ctrl$atualizada))
  })
}
