# Módulo: a resposta às doses, por polinômios ortogonais, pela ClaRa.
# Um fator com níveis numéricos (doses, densidades, temperaturas): que forma tem
# a resposta? A tela roda modelar_doses(), da ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_doses_clara_chamada()). A ClaRa nunca escolhe o grau sozinha: no
# automático, quem escolhe é a tela, pela regra de resultado$sugestao, e a escolha
# vai escrita na chamada (grau_usado). As decisões estão em
# docs/POLINOMIOS_ORTOGONAIS.md.
# escolha_coluna_atualizar() e escolha_card_projeto() vêm de escolhas_distancia.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

doses_formas <- c("0" = "sem curva, só a média geral", "1" = "reta", "2" = "parábola", "3" = "cúbica")

# Roda a análise. No automático, uma primeira passada lê a sugestão dos testes, que
# não depende do grau pedido, e a segunda roda a chamada com ela escrita.
doses_clara_rodar <- function(df, parametros) {
  rodar <- function(grau) {
    p <- utils::modifyList(parametros, list(grau_usado = as.integer(grau)))
    clara_tela_rodar(exportacao_doses_clara_chamada(list(tipo = "doses", parametros = p), "tela"), df, p)
  }
  if (!identical(as.character(parametros$grau), "auto")) return(rodar(parametros$grau))
  p <- utils::modifyList(parametros, list(grau_usado = 0L))
  primeira <- clara_tela_avaliar(
    exportacao_doses_clara_chamada(list(tipo = "doses", parametros = p), "tela"), list(base = df))
  rodar(primeira$sugestao)
}

doses_clara_figura <- function(r) {
  clara_tela_figura(exportacao_doses_clara_figura(list(tipo = "doses", parametros = r$parametros), "tela"), r$resultado)
}

# As colunas que podem ser doses: numéricas, com 3 a 12 valores diferentes, como
# na ClaRa. As de blocos e de unidades: as que repetem algum valor.
doses_colunas <- function(df, papel = c("doses", "blocos", "unidade")) {
  papel <- match.arg(papel)
  serve <- vapply(df, function(x) {
    if (inherits(x, c("Date", "POSIXt")) || is.list(x)) return(FALSE)
    x <- x[!is.na(x)]
    distintos <- length(unique(x))
    switch(papel,
      doses = is.numeric(x) && distintos >= 3L && distintos <= 12L,
      blocos = distintos >= 2L && distintos <= 30L && distintos < length(x),
      unidade = distintos >= 4L && distintos < length(x))
  }, logical(1))
  names(df)[serve]
}

# A coluna com que a tela abre: a de nome de dose; se nenhuma, a primeira que não
# parece código nem data.
doses_coluna_padrao <- function(colunas) {
  conhecidas <- grepl("dose|nivel|densidade|temperatura|salinidade|proteina|concentracao|inclusao|teor", tolower(colunas))
  if (any(conhecidas)) return(colunas[conhecidas][1])
  codigos <- grepl("^(id|ano|mes|dia|data|n|indice|codigo|bloco|tanque|repeticao)(_|$)", tolower(colunas))
  if (any(!codigos)) colunas[!codigos][1] else colunas[1]
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada. As
# outras conferências são da própria ClaRa, que explica cada uma.
doses_validar <- function(df, p) {
  if (!nzchar(p$resposta) || !nzchar(p$doses)) return(paste(
    "Escolha a resposta e as doses. A coluna das doses precisa ser numérica, com 3 a 12 valores diferentes.",
    "Se ela tem números guardados como texto, mude o tipo em Preparar Dados."))
  escolhidas <- c(p$resposta, p$doses, p$blocos, p$unidade)
  escolhidas <- escolhidas[nzchar(escolhidas)]
  if (!all(is.element(escolhidas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(escolhidas)) return("A resposta, as doses, os blocos e a unidade precisam ser colunas diferentes.")
  NULL
}

# O aviso das telas da ANOVA: com três doses ou mais, a pergunta costuma ser a
# forma da resposta. Vale também para quantidades guardadas como texto ou fator.
doses_aviso_ui <- function(x, coluna) {
  if (inherits(x, c("Date", "POSIXt")) || is.logical(x)) return(NULL)
  valores <- unique(as.character(x[!is.na(x)]))
  if (length(valores) < 3L || length(valores) > 12L ||
      anyNA(suppressWarnings(as.numeric(sub(",", ".", valores, fixed = TRUE))))) return(NULL)
  div(class = "alert alert-info py-2 small mb-2", icon("arrow-trend-up"), " ",
      sprintf("%s tem números. Se são quantidades (doses, densidades, temperaturas), o Tukey não diz a forma da resposta: use ", coluna),
      strong("Testes Paramétricos, Doses (polinômios ortogonais)"),
      ". Se são só códigos, siga aqui.")
}

mod_doses_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE,
      style = paste("grid-template-columns: 3fr 6fr 2.5fr !important;", "align-items:start !important;"),

      # Coluna 1: a resposta, as doses, o delineamento e o grau.
      div(
        card(fill = FALSE, card_header("Configuração — Doses"),
          card_body(style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("doses"), "Doses (fator numérico):", choices = NULL),
            uiOutput(ns("tamanho_ui")),
            selectInput(ns("blocos"), "Blocos (só no DBC):", choices = c("Sem blocos (DIC)" = "")),
            selectInput(ns("unidade"), "Unidade que recebeu a dose:", choices = c("Cada linha é uma unidade" = "")),
            helpText("Se a dose foi dada ao tanque e cada linha é um peixe, escolha a coluna do tanque: ",
                     "entra na conta a média de cada tanque."),
            hr(),
            selectInput(ns("grau"), "Forma da resposta (grau):",
                        choices = c("Automático, pelos testes" = "auto", "0: sem curva" = "0", "1: reta" = "1",
                                    "2: parábola" = "2", "3: cúbica" = "3"), selected = "auto"),
            helpText("Automático: há efeito se o F das doses ou o termo linear é significativo; então, vale o maior ",
                     "termo significativo, até o cúbico. Se o grau foi previsto no planejamento, escolha-o."),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            hr(),
            textInput(ns("rotulo_resposta"), "Nome da resposta (opcional):", placeholder = "ex.: Peso final (g)"),
            textInput(ns("rotulo_doses"), "Nome das doses (opcional):", placeholder = "ex.: Proteína na ração (%)"),
            textInput(ns("rotulo_unidade"), "Nome da unidade (opcional):", placeholder = "ex.: tanque"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "460px"),
                    div(class = "small text-muted",
                        "Pontos claros, as observações; pontos escuros, a média de cada dose; a linha é a curva do grau ",
                        "escolhido. O losango só aparece quando há uma dose de máxima ou de mínima a relatar."))),
        nav_panel(title = "Dose ótima", icon = icon("bullseye"), card_body(uiOutput(ns("ponto_ui")))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"), card_body(uiOutput(ns("diagnosticos_ui")))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      # Coluna 3: ajuda.
      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li(strong("A pergunta "), "é a forma da resposta: sobe, desce, vira? O Tukey pergunta quais médias diferem, como se as doses fossem nomes, e não responde a isso."),
            tags$li(strong("O efeito das doses é dividido "), "em linear, quadrático e cúbico: os polinômios ortogonais. Todos são testados com o erro das repetições."),
            tags$li(strong("Linear não significativo "), "não quer dizer sem efeito: uma resposta que sobe e desce por igual não tem reta."),
            tags$li(strong("A falta de ajuste "), "diz o que a curva deixou de fora. Se for significativa, falta um grau."),
            tags$li(strong("Com três doses, "), "a parábola passa sempre pelas três médias: o R² de 1 não é mérito dela.")),
          hr(),
          strong("Doses com espaços diferentes?"),
          p(class = "mb-2", "Servem: 0, 10 e 50, por exemplo. Os coeficientes são calculados para as suas doses, e não tirados de uma tabela."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Tratamentos sem quantidade, como tipos de ração: ANOVA de um fator, com o Tukey."),
            tags$li("Os mesmos animais medidos em vários dias: o dia não é uma dose. ANOVA de medidas repetidas."),
            tags$li("Duas medidas de campo, sem doses sorteadas: Linear Simples ou Regressão Não Linear, Polinomial."),
            tags$li("Dois fatores numéricos: Superfície de Resposta."),
            tags$li("Doses cruzadas com outro fator: ANOVA fatorial."))))
    )
  )
}

mod_doses_server <- function(id, data_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      doses <- doses_colunas(df, "doses")
      dose <- if (length(doses)) doses_coluna_padrao(doses)
      escolha_coluna_atualizar(session, input, "doses", doses, padrao = dose)
      numericas <- setdiff(pca_colunas(df, "variaveis"), dose)
      candidatas <- setdiff(pca_colunas_padrao(numericas), doses)
      escolha_coluna_atualizar(session, input, "resposta", c(numericas, dose),
                               padrao = if (length(candidatas)) candidatas[1])
      escolha_coluna_atualizar(session, input, "blocos", doses_colunas(df, "blocos"), c("Sem blocos (DIC)" = ""))
      escolha_coluna_atualizar(session, input, "unidade", doses_colunas(df, "unidade"), c("Cada linha é uma unidade" = ""))
    })

    # Quantas doses há, e quantas linhas em cada uma, antes de rodar.
    output$tamanho_ui <- renderUI({
      df <- data_rv(); p <- parametros()
      req(is.null(doses_validar(df, p)), is.numeric(df[[p$doses]]))
      contagem <- table(df[[p$doses]][stats::complete.cases(df[c(p$resposta, p$doses)])])
      req(length(contagem) > 0, length(contagem) <= 12)
      div(class = "small text-muted mb-2",
          sprintf("%d doses: %s.", length(contagem),
                  paste0(sub(".", ",", names(contagem), fixed = TRUE), " (n = ", contagem, ")", collapse = "; ")))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    texto <- function(x) trimws(as.character(x %||% ""))
    parametros <- reactive(list(
      resposta = texto(input$resposta), doses = texto(input$doses),
      blocos = texto(input$blocos), unidade = texto(input$unidade),
      grau = as.character(input$grau %||% "auto"),
      nivel_confianca = as.numeric(input$confianca %||% "0.95"),
      rotulo_resposta = texto(input$rotulo_resposta), rotulo_doses = texto(input$rotulo_doses),
      rotulo_unidade = texto(input$rotulo_unidade), titulo_grafico = texto(input$titulo_grafico)))
    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- doses_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(doses_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A análise das doses", gatilho_rv = gatilho_execucao)

    numero <- clara::formatar_numero
    # Uma dose, com quatro algarismos, como nas frases da ClaRa.
    quatro <- function(x) ifelse(is.na(x), "–", vapply(signif(x, 4), format, "", decimal.mark = ",", scientific = FALSE))

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      efeito <- r$efeito
      grau <- r$parametros$grau_usado
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: modelar_doses(), com grau = %d (%s)%s.", r$versao_clara, grau,
                    doses_formas[[as.character(grau)]],
                    if (identical(r$parametros$grau, "auto")) ", escolhido pelos testes" else ", escolhido por você")),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (r$resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(unlist(textos[c("teste", "termos", "grau", "falta_de_ajuste", "ponto")], use.names = FALSE))),
        div(class = "alert alert-light border py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("A ANOVA, com o efeito das doses dividido"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_teste(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        clara_tela_titulo("As médias por dose"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza", nota = textos$nota_resumo))),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida, Valor = numero(efeito$valor, 3),
          IC = paste(numero(efeito$ic_inf, 3), "a", numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura, check.names = FALSE)),
        div(class = "small mt-2", clara_frases_html(textos$equacao)),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites)))
    })

    output$grafico <- renderPlot({ r <- resultado_rv(); req(r); doses_clara_figura(r) })

    # A dose de máxima ou de mínima: as perguntas, em ordem, e a conclusão. Fora
    # do grau 2, a curva não tem um ponto só, e a aba diz por quê.
    output$ponto_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      resultado <- r$resultado
      ponto <- resultado$ponto
      coluna <- resultado$nomes$preditor
      faixa <- range(resultado$resumo[[coluna]])
      relata <- is.element(resultado$conclusao, c("maximo", "minimo"))
      sim <- function(x) if (isTRUE(x)) "sim" else "não"
      tagList(
        clara_tela_titulo("Há uma dose de máxima ou de mínima a relatar?"),
        if (!is.null(ponto)) clara_tela_tabela(data.frame(
          Pergunta = c("Há evidência de curva (termo quadrático)?", "A dose calculada cai na faixa testada?",
                       "O intervalo dela também?"),
          Resposta = c(sim(!identical(resultado$conclusao, "sem_curva")), sim(ponto$na_faixa), sim(ponto$preciso)),
          check.names = FALSE)),
        div(class = paste("alert py-2 small mt-2", if (relata) "alert-success" else "alert-warning"),
            clara_frases_html(textos$ponto)),
        if (!is.null(ponto)) tagList(
          clara_tela_titulo("O ponto calculado"),
          clara_tela_tabela(stats::setNames(data.frame(
            ponto$tipo, quatro(ponto[[coluna]]),
            if (is.na(ponto$ic_inf)) "–" else paste(quatro(ponto$ic_inf), "a", quatro(ponto$ic_sup)),
            paste(quatro(faixa[1]), "a", quatro(faixa[2])), numero(ponto$resposta, 2)),
            c("Tipo", resultado$nomes$rotulo_preditor, "IC da dose", "Faixa testada", "Resposta estimada")))),
        if (r$parametros$grau_usado > 0) tagList(
          clara_tela_titulo("A menor e a maior resposta da curva na faixa testada"),
          clara_tela_tabela(stats::setNames(data.frame(
            c("Menor", "Maior"), numero(resultado$extremos$estimada, 2), quatro(resultado$extremos[[coluna]])),
            c("Extremo", resultado$nomes$rotulo_resposta, resultado$nomes$rotulo_preditor)))))
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      textos <- unclass(r$textos)
      contrastes <- r$resultado$contrastes
      nomes <- c(linear = "Linear", quadratico = "Quadrático", cubico = "Cúbico")
      names(contrastes) <- ifelse(is.element(names(contrastes), names(nomes)), nomes[names(contrastes)],
                                  r$resultado$nomes$rotulo_preditor)
      contrastes[] <- lapply(contrastes, quatro)
      tagList(
        clara_tela_titulo("Pressupostos, nos resíduos da ANOVA"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto, Teste = pressupostos$teste,
          Estatística = numero(pressupostos$estatistica, 3), p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura, check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "360px"),
        clara_tela_titulo("Os coeficientes ortogonais destas doses"),
        clara_tela_tabela(contrastes),
        div(class = "small text-muted", "Com espaços iguais entre as doses, são os mesmos das tabelas dos livros."))
    })
    output$residuos <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_residuos(r$resultado) })
    output$qq <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_qq(r$resultado) })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "doses", parametros = r$parametros)
      paste(c(
        "# A resposta às doses em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_doses_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", "  medir_efeito()", "",
        "resultado |>", exportacao_doses_clara_figura(item, "script"), "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de modelar_doses() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      anova <- r$resultado$anova
      das_doses <- anova[anova$fonte == r$parametros$doses, ]
      list(
        analise_id = "doses",
        tipo = "doses",
        titulo = sprintf("Resposta às doses: %s por %s", r$parametros$resposta, r$parametros$doses),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(das_doses$f), p_valor = as.numeric(das_doses$p),
          grau = as.integer(r$parametros$grau_usado), conclusao = r$resultado$conclusao,
          n = as.integer(r$resultado$amostra$unidades)),
        codigo_r = codigo())
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
