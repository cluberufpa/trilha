# Módulo: superfície de resposta, pela ClaRa.
# Que combinação de dois preditores numéricos acompanha a maior, ou a menor,
# resposta? A tela roda modelar_superficie(), da ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_superficie_clara_chamada()). A tela não decide se as repetições
# são de verdade: ela conta as linhas repetidas e pergunta. As decisões estão em
# docs/SUPERFICIE_DE_RESPOSTA.md.
# pca_colunas(), pca_colunas_padrao() e pca_ler_rotulos() vêm de mod_pca.R;
# escolha_coluna_atualizar() e escolha_card_projeto(), de escolhas_distancia.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

superficie_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "superficie", parametros = parametros)
  clara_tela_rodar(exportacao_superficie_clara_chamada(item, "tela"), df, parametros)
}

superficie_clara_figura <- function(r) {
  item <- list(tipo = "superficie", parametros = r$parametros)
  clara_tela_figura(exportacao_superficie_clara_figura(item, "tela"), r$resultado)
}

superficie_clara_figura_3d <- function(r, angulo) {
  item <- list(tipo = "superficie", parametros = c(r$parametros, angulo))
  clara_tela_figura(exportacao_superficie_clara_figura_3d(item, "tela"), r$resultado)
}

# O ângulo digitado, dentro do que grafico_superficie() aceita; vazio, o padrão.
superficie_angulo <- function(giro, altura) {
  ler <- function(x, padrao, menor, maior) {
    x <- suppressWarnings(as.numeric(x %||% NA))
    if (length(x) != 1L || is.na(x)) padrao else min(max(x, menor), maior)
  }
  list(giro = ler(giro, -40, -180, 180), altura = ler(altura, 20, 0, 90))
}

# As colunas que podem ser preditoras: numéricas, com três valores ou mais.
superficie_colunas <- function(df) {
  numericas <- pca_colunas(df, "variaveis")
  numericas[vapply(df[numericas], function(x) length(unique(x[!is.na(x)])) >= 3L, logical(1))]
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada. As
# outras conferências são da própria ClaRa, que explica cada uma.
superficie_validar <- function(df, p) {
  escolhidas <- c(p$resposta, p$preditores)
  if (!all(nzchar(escolhidas))) return(
    "Escolha a resposta e os dois preditores: numéricos, com três valores diferentes ou mais.")
  if (!all(is.element(escolhidas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(escolhidas)) return("A resposta e os dois preditores precisam ser três colunas diferentes.")
  estranhos <- setdiff(names(p$rotulos), names(df))
  if (length(estranhos)) return(paste0(
    "Nos nomes das colunas, ", estranhos[1], " não é uma coluna da base. Escreva coluna = Nome, um por linha."))
  NULL
}

mod_superficie_ui <- function(id) {
  ns <- NS(id)
  tagList(
    colunas_analise(

      # Coluna 1: a resposta, os dois preditores e as repetições.
      div(
        card(fill = FALSE, card_header("Configuração — Superfície de resposta"),
          card_body(style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("preditor_1"), "Primeiro preditor (eixo horizontal):", choices = NULL),
            selectInput(ns("preditor_2"), "Segundo preditor (eixo vertical):", choices = NULL),
            uiOutput(ns("tamanho_ui")),
            checkboxInput(ns("falta_de_ajuste"),
                          "As combinações repetidas são unidades separadas (testar a falta de ajuste)", FALSE),
            helpText("Marque só se cada linha repetida é outro tanque, lote ou frasco. Duas medidas do mesmo tanque, ",
                     "ou dois arrastos quase iguais, não são."),
            hr(),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            checkboxInput(ns("autocorrelacao"), "As linhas estão na ordem da coleta (testar a dependência no tempo)", FALSE),
            textAreaInput(ns("rotulos"), "Nomes das colunas (opcional, um por linha):", rows = 3,
                          placeholder = "temperatura_c = Temperatura (°C)\nsalinidade = Salinidade"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Figura", icon = icon("map"),
          card_body(plotOutput(ns("grafico"), height = "480px"),
                    div(class = "small text-muted",
                        "A superfície vista de cima, como um mapa de relevo. Os pontos são as combinações medidas; ",
                        "em branco, onde não há dados. O losango só aparece quando há um máximo ou um mínimo a relatar."),
                    hr(),
                    clara_tela_titulo("A mesma superfície em 3D"),
                    div(class = "d-flex gap-3 flex-wrap",
                        numericInput(ns("giro"), "Giro (-180 a 180):", value = -40, min = -180, max = 180, step = 10, width = "150px"),
                        numericInput(ns("altura"), "Altura do olhar (0 a 90):", value = 20, min = 0, max = 90, step = 5, width = "180px")),
                    plotOutput(ns("grafico_3d"), height = "560px"),
                    div(class = "small text-muted",
                        "Mude os números para olhar de outro lado: a figura muda na hora, sem executar de novo, e o ângulo vai para o ",
                        "roteiro do Projeto R. Para ler valores, e no Word, use a figura de cima."))),
        nav_panel(title = "Ponto ótimo", icon = icon("bullseye"), card_body(uiOutput(ns("ponto_ui")))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"), card_body(uiOutput(ns("diagnosticos_ui")))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      # Coluna 3: ajuda.
      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li(strong("A curva é necessária? "), "O teste da segunda ordem compara a superfície com um plano. Sem evidência de curva, não há ponto ótimo para procurar."),
            tags$li(strong("A interação "), "diz se o melhor valor de um preditor muda com o valor do outro."),
            tags$li(strong("O ponto estacionário "), "sai sempre, mesmo sem ótimo. Pode ser um máximo, um mínimo ou uma sela, que sobe numa direção e desce na outra."),
            tags$li(strong("Só se relata o ponto "), "que cai onde há dados, com a região de confiança dele também."),
            tags$li(strong("Os coeficientes "), "não se leem um a um: o efeito de cada preditor está em três termos.")),
          hr(),
          strong("Experimento ou campo?"),
          p(class = "mb-2", "Com os valores sorteados, a superfície ajuda a escolher uma combinação, que ainda se confirma com um novo ensaio. Com dados de campo, ela descreve onde a resposta foi maior, e não o que aconteceria se alguém mudasse os preditores."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Um preditor só: Regressão não linear, Polinomial."),
            tags$li("Mais de dois preditores, ou preditores de categorias: Linear múltipla."),
            tags$li("Dois tratamentos com só dois níveis, ou de categorias: ANOVA fatorial."),
            tags$li("Vários peixes do mesmo tanque: as linhas não são independentes, e o p sai pequeno demais. Use a média de cada tanque."))))
    )
  )
}

mod_superficie_server <- function(id, data_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem. Os preditores não vêm
    # marcados: escolhê-los faz parte da pergunta.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      numericas <- pca_colunas(df, "variaveis")
      escolha_coluna_atualizar(session, input, "resposta", numericas, padrao = pca_colunas_padrao(numericas)[1])
      # Um nome escrito para uma coluna que saiu travaria a análise.
      if (length(setdiff(names(pca_ler_rotulos(isolate(input$rotulos))), names(df))))
        updateTextAreaInput(session, "rotulos", value = "")
    })
    observe({
      df <- data_rv(); req(df)
      colunas <- setdiff(superficie_colunas(df), input$resposta %||% "")
      for (campo in c("preditor_1", "preditor_2"))
        escolha_coluna_atualizar(session, input, campo, colunas, c("Escolha..." = ""))
    })

    # Quantas combinações há, e quantas linhas as repetem, antes de rodar.
    output$tamanho_ui <- renderUI({
      df <- data_rv(); p <- parametros()
      req(is.null(superficie_validar(df, p)))
      usadas <- df[stats::complete.cases(df[c(p$resposta, p$preditores)]), p$preditores]
      combinacoes <- nrow(unique(usadas))
      repetidas <- nrow(usadas) - combinacoes
      valores <- vapply(usadas, function(x) length(unique(x)), integer(1))
      div(class = "small text-muted mb-2",
          sprintf("%d linhas completas de %d, em %d combinações (%d valores de %s e %d de %s). %s",
                  nrow(usadas), nrow(df), combinacoes, valores[1], p$preditores[1], valores[2], p$preditores[2],
                  if (repetidas == 0) "Nenhuma combinação se repete." else
                    if (repetidas == 1) "Uma linha repete uma combinação." else
                      sprintf("%d linhas repetem uma combinação.", repetidas)))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive(list(
      resposta = as.character(input$resposta %||% ""),
      preditores = c(as.character(input$preditor_1 %||% ""), as.character(input$preditor_2 %||% "")),
      rotulos = pca_ler_rotulos(input$rotulos),
      titulo_grafico = trimws(input$titulo_grafico %||% ""),
      falta_de_ajuste = isTRUE(input$falta_de_ajuste),
      autocorrelacao = isTRUE(input$autocorrelacao),
      nivel_confianca = as.numeric(input$confianca %||% "0.95")))
    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- superficie_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(superficie_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A superfície de resposta", gatilho_rv = gatilho_execucao)

    numero <- clara::formatar_numero
    # O valor de um preditor, com quatro algarismos, como nas frases da ClaRa.
    quatro <- function(x) ifelse(is.na(x), "–", vapply(signif(x, 4), format, "", decimal.mark = ",", scientific = FALSE))

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      efeito <- r$efeito
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: modelar_superficie().", r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (r$resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(unlist(textos[c("teste", "curva", "interacao", "ponto", "extremos")], use.names = FALSE))),
        div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Os testes, na ordem em que se leem"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_teste(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        div(class = "small mt-2", clara_frases_html(textos$falta_de_ajuste)),
        clara_tela_titulo("Os coeficientes, nas duas escalas"),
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

    output$grafico <- renderPlot({ r <- resultado_rv(); req(r); superficie_clara_figura(r) })

    # O ângulo não faz parte da análise: mudá-lo não pede nova execução. A espera
    # evita um desenho a cada tecla.
    angulo <- debounce(reactive(superficie_angulo(input$giro, input$altura)), 400)
    output$grafico_3d <- renderPlot({ r <- resultado_rv(); req(r); superficie_clara_figura_3d(r, angulo()) }, res = 96)

    # O ponto estacionário: as quatro perguntas, em ordem, e a conclusão.
    output$ponto_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      resultado <- r$resultado
      ponto <- resultado$ponto
      nomes <- unname(resultado$nomes$rotulos)
      relata <- is.element(resultado$conclusao, c("maximo", "minimo"))
      ha_curva <- !identical(resultado$conclusao, "sem_curva")
      sim <- function(x) if (isTRUE(x)) "sim" else "não"
      caminhos <- resultado$caminhos
      preditores <- resultado$nomes$explicadoras
      tagList(
        clara_tela_titulo("Há um ponto ótimo a relatar?"),
        clara_tela_tabela(data.frame(
          Pergunta = c("Há evidência de curva?", "É um máximo ou um mínimo?", "Cai onde há dados?",
                       "A região de confiança também?"),
          Resposta = c(sim(ha_curva), if (ponto$tipo == "sela") "não, é uma sela" else paste("sim, um", ponto$tipo),
                       sim(ponto$dentro), sim(ponto$precisa)), check.names = FALSE)),
        div(class = paste("alert py-2 small mt-2", if (relata) "alert-success" else "alert-warning"),
            clara_frases_html(textos$ponto)),
        clara_tela_titulo("O ponto calculado"),
        clara_tela_tabela(data.frame(
          Preditor = nomes, Valor = quatro(unlist(ponto[preditores], use.names = FALSE)),
          IC = if (ponto$precisa) paste(quatro(c(ponto$inf_1, ponto$inf_2)), "a", quatro(c(ponto$sup_1, ponto$sup_2))) else "–",
          `Faixa medida` = paste(quatro(resultado$escala$minimo), "a", quatro(resultado$escala$maximo)), check.names = FALSE)),
        clara_tela_titulo("A menor e a maior resposta estimadas onde há dados"),
        clara_tela_tabela(stats::setNames(data.frame(
          c("Menor", "Maior"), numero(resultado$extremos$resposta, 2), quatro(resultado$extremos[[preditores[1]]]),
          quatro(resultado$extremos[[preditores[2]]])), c("Extremo", resultado$nomes$rotulo_resposta, nomes))),
        clara_tela_titulo("As mesmas respostas por outros caminhos"),
        div(style = "overflow-x: auto;", clara_tela_tabela(stats::setNames(data.frame(
          caminhos$caminho, clara::formatar_p(caminhos$p_segunda_ordem), clara::formatar_p(caminhos$p_interacao),
          ifelse(is.na(caminhos$tipo), "–", caminhos$tipo), quatro(caminhos[[preditores[1]]]), quatro(caminhos[[preditores[2]]])),
          c("Caminho", "p da curva", "p da interação", "Ponto", nomes)))),
        div(class = "alert alert-secondary py-2 small mt-2", clara_frases_html(textos$caminhos)))
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      textos <- unclass(r$textos)
      tagList(
        clara_tela_titulo("A forma da superfície e os resíduos"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto, Teste = pressupostos$teste,
          Estatística = numero(pressupostos$estatistica, 3), p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura, check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        if (nzchar(textos$influencia)) div(class = "small mb-2", clara_frases_html(textos$influencia)),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "360px"))
    })
    output$residuos <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_residuos(r$resultado) })
    output$qq <- renderPlot({ r <- resultado_rv(); req(r); clara::grafico_qq(r$resultado) })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "superficie", parametros = c(r$parametros, angulo()))
      paste(c(
        "# A superfície de resposta em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_superficie_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", "  medir_efeito()", "",
        "resultado |>", exportacao_superficie_clara_figura(item, "script"), "",
        "resultado |>", exportacao_superficie_clara_figura_3d(item, "script"), "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de modelar_superficie() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      testes <- r$resultado$testes
      list(
        analise_id = "superficie",
        tipo = "superficie",
        titulo = sprintf("Superfície de resposta: %s por %s", exportacao_clara_rotulo_de(r$parametros, r$parametros$resposta),
                         paste(exportacao_clara_rotulo_de(r$parametros, r$parametros$preditores), collapse = " e ")),
        parametros = c(r$parametros, angulo()),
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(testes$f[2]), p_valor = as.numeric(testes$p[2]),
          r2 = as.numeric(r$resultado$ajuste$r2), conclusao = r$resultado$conclusao,
          n = as.integer(r$resultado$amostra$usadas)),
        codigo_r = codigo())
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
