# Módulo: regressão linear múltipla, pela ClaRa.
# O que acompanha a resposta, quando se olham vários preditores juntos? A tela
# roda modelar_resposta(), da ClaRa, com preditores numéricos e de categorias.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_multipla_clara_chamada()). Nenhum preditor é escolhido nem
# retirado pela tela: a comparação dos modelos só se mostra. A categoria de
# referência vai sempre escrita. As decisões estão em docs/REGRESSAO_MULTIPLA.md.
# pca_colunas(), pca_colunas_padrao() e pca_ler_rotulos() vêm de mod_pca.R;
# escolha_coluna_atualizar() e escolha_card_projeto(), de escolhas_distancia.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

multipla_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "regressao_multipla", parametros = parametros)
  clara_tela_rodar(exportacao_multipla_clara_chamada(item, "tela"), df, parametros)
}

multipla_clara_figura <- function(r) {
  item <- list(tipo = "regressao_multipla", parametros = r$parametros)
  clara_tela_figura(exportacao_multipla_clara_figura(item, "tela"), r$resultado)
}

# As colunas que podem ser preditoras: as numéricas e as de 2 a 12 categorias.
multipla_colunas <- function(df, resposta = "") {
  setdiff(names(df)[is.element(names(df), c(pca_colunas(df, "variaveis"), pca_colunas(df, "grupo")))], resposta)
}

multipla_categorias <- function(df, colunas) colunas[!vapply(df[colunas], is.numeric, logical(1))]
multipla_niveis <- function(x) levels(droplevels(as.factor(x)))

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada. As
# outras conferências são da própria ClaRa, que explica cada uma.
multipla_validar <- function(df, p) {
  if (!nzchar(p$resposta)) return("Escolha a resposta.")
  if (length(p$preditores) < 2L) return(
    "Marque dois preditores ou mais. Com um só, a análise é a Linear Simples.")
  if (!all(is.element(c(p$resposta, p$preditores, p$cor[nzchar(p$cor)]), names(df)))) return("Selecione variáveis da base.")
  estranhos <- setdiff(names(p$rotulos), names(df))
  if (length(estranhos)) return(paste0(
    "Nos nomes das colunas, ", estranhos[1], " não é uma coluna da base. Escreva coluna = Nome, um por linha."))
  NULL
}

mod_regressao_multipla_ui <- function(id) {
  ns <- NS(id)
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE,
      style = paste("grid-template-columns: 3fr 6fr 2.5fr !important;", "align-items:start !important;"),

      # Coluna 1: a resposta, os preditores, as referências e os rótulos.
      div(
        card(fill = FALSE, card_header("Configuração — Regressão múltipla"),
          card_body(style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            div(style = "max-height: 260px; overflow-y: auto;",
                checkboxGroupInput(ns("preditores"), "Preditores (dois ou mais):", choices = NULL)),
            helpText("Marque os que a sua pergunta pede, antes de olhar os resultados. A Trilha não escolhe por você."),
            uiOutput(ns("tamanho_ui")),
            uiOutput(ns("referencias_ui")),
            hr(),
            selectInput(ns("cor"), "Colorir os pontos por (opcional):", choices = c("Uma cor só" = "")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            checkboxInput(ns("autocorrelacao"), "As linhas estão na ordem da coleta (testar a dependência no tempo)", FALSE),
            textAreaInput(ns("rotulos"), "Nomes das colunas (opcional, um por linha):", rows = 3,
                          placeholder = "massa_g = Massa (g)\nespecie = Espécie"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns))),
        escolha_card_projeto()),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"), card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(uiOutput(ns("figura_ui")),
                    div(class = "small text-muted",
                        "Um painel por preditor numérico. Cada ponto é a observação sem o efeito dos outros preditores; ",
                        "a linha é o efeito daquele preditor, com os outros na média. As categorias estão na tabela."))),
        nav_panel(title = "Preditores juntos", icon = icon("object-group"), card_body(uiOutput(ns("juntos_ui")))),
        nav_panel(title = "Diagnósticos", icon = icon("stethoscope"), card_body(uiOutput(ns("diagnosticos_ui")))),
        nav_panel(title = "Script", icon = icon("code"),
          card_body(tags$pre(style = "white-space:pre-wrap; font-size:0.82rem;", verbatimTextOutput(ns("script"))))))),

      # Coluna 3: ajuda.
      card(fill = FALSE, card_header("Como ler"),
        card_body(style = "padding:12px 15px; font-size:0.82rem; line-height:1.5;",
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li(strong("O coeficiente (B) "), "é a mudança média da resposta a cada unidade do preditor, entre observações com os mesmos valores dos outros. Por isso ele muda quando os outros mudam."),
            tags$li(strong("A categoria "), "é comparada com a de referência, também com os outros no mesmo valor."),
            tags$li(strong("O R² parcial "), "diz quanto cada preditor acrescenta ao que os outros já explicam. Compara preditores de unidades diferentes; o tamanho de B, não."),
            tags$li(strong("O VIF "), "mostra os preditores que repetem a mesma informação. A partir de 10, não leia os coeficientes deles um a um."),
            tags$li(strong("Um p alto "), "não manda tirar o preditor. Escolher pelo p, nos mesmos dados, deixa os outros p pequenos demais.")),
          hr(),
          strong("Associação ou causa?"),
          p(class = "mb-2", "Sem sorteio num experimento, o modelo descreve o que anda junto. Uma variável que não foi medida pode estar por trás."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Comparar tratamentos, descontando uma medida inicial: ANCOVA."),
            tags$li("Saber se a inclinação muda entre os grupos: Linear Simples, com uma reta por grupo."),
            tags$li("Achar a melhor combinação de dois preditores numéricos, ou uma resposta que sobe e depois desce: Superfície de Resposta."),
            tags$li("Resposta sim ou não: Logística. Contagem: Poisson e Binomial Negativa."),
            tags$li("Relação curva, como peso e comprimento: use os logaritmos, criados em Calcular Variável, ou a curva de potência."),
            tags$li("Vários peixes do mesmo tanque, ou estações vizinhas: as linhas não são independentes, e o p sai pequeno demais."))))
    )
  )
}

mod_regressao_multipla_server <- function(id, data_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem. Os preditores não vêm
    # marcados: escolhê-los faz parte da pergunta.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      numericas <- pca_colunas(df, "variaveis")
      escolha_coluna_atualizar(session, input, "resposta", numericas, padrao = pca_colunas_padrao(numericas)[1])
      escolha_coluna_atualizar(session, input, "cor", pca_colunas(df, "grupo"), c("Uma cor só" = ""))
      # Um nome escrito para uma coluna que saiu travaria a análise.
      if (length(setdiff(names(pca_ler_rotulos(isolate(input$rotulos))), names(df))))
        updateTextAreaInput(session, "rotulos", value = "")
    })
    observe({
      df <- data_rv(); req(df)
      colunas <- multipla_colunas(df, input$resposta %||% "")
      nomes <- ifelse(is.element(colunas, multipla_categorias(df, colunas)), paste(colunas, "(categorias)"), colunas)
      updateCheckboxGroupInput(session, "preditores", choices = stats::setNames(colunas, nomes),
                               selected = intersect(isolate(input$preditores), colunas))
    })

    # Os marcados que valem para esta base e esta resposta.
    preditores <- reactive({
      df <- data_rv(); req(df)
      intersect(as.character(input$preditores), multipla_colunas(df, input$resposta %||% ""))
    })
    categorias <- reactive(multipla_categorias(data_rv(), preditores()))
    # Uma caixa de referência por preditor de categorias; antes de a caixa
    # aparecer, vale a primeira categoria, a que ela mostra.
    campo_referencia <- function(coluna) paste0("ref_", match(coluna, names(data_rv())))
    referencia <- function(coluna) {
      niveis <- multipla_niveis(data_rv()[[coluna]])
      escolhida <- input[[campo_referencia(coluna)]] %||% ""
      if (is.element(escolhida, niveis)) escolhida else niveis[1]
    }
    output$referencias_ui <- renderUI({
      colunas <- categorias()
      if (!length(colunas)) return(NULL)
      tagList(
        lapply(colunas, function(coluna) selectInput(
          session$ns(campo_referencia(coluna)), sprintf("Referência de %s:", coluna),
          choices = multipla_niveis(data_rv()[[coluna]]), selected = isolate(referencia(coluna)))),
        helpText("As outras categorias são comparadas com ela: escolha o controle ou a mais comum."))
    })
    # Quantas linhas há para cada coeficiente, antes de rodar.
    output$tamanho_ui <- renderUI({
      df <- data_rv(); marcados <- preditores()
      req(length(marcados) >= 2L, is.element(input$resposta %||% "", names(df)))
      linhas <- sum(stats::complete.cases(df[c(input$resposta, marcados)]))
      coeficientes <- 1L + length(marcados) - length(categorias()) +
        sum(vapply(df[categorias()], function(x) length(multipla_niveis(x)) - 1L, integer(1)))
      poucas <- linhas < 10L * coeficientes
      div(class = if (poucas) "alert alert-warning py-1 px-2 small" else "small text-muted mb-2",
          sprintf("%d linhas completas de %d, para %d coeficientes.%s", linhas, nrow(df), coeficientes,
                  if (poucas) " É pouco: o usual são 10 linhas ou mais por coeficiente." else ""))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      colunas <- categorias()
      list(resposta = as.character(input$resposta %||% ""),
           preditores = preditores(),
           referencia = stats::setNames(lapply(colunas, referencia), colunas),
           cor = as.character(input$cor %||% ""),
           rotulos = pca_ler_rotulos(input$rotulos),
           titulo_grafico = trimws(input$titulo_grafico %||% ""),
           autocorrelacao = isTRUE(input$autocorrelacao),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })
    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- multipla_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(multipla_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)
    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A regressão múltipla", gatilho_rv = gatilho_execucao)

    numero <- clara::formatar_numero
    # Coeficientes de tamanhos muito diferentes: três algarismos que contam.
    valor <- function(x) vapply(x, function(v) if (is.na(v)) "–" else
      numero(v, if (v == 0) 2 else max(2, min(6, 2 - floor(log10(abs(v)))))), character(1))
    # "Espécie: Gentoo", com os nomes escritos na tela.
    termos <- function(r, tabela) {
      rotulos <- unname(r$resultado$nomes$rotulos[tabela$preditor])
      ifelse(nzchar(tabela$categoria), paste0(rotulos, ": ", tabela$categoria), rotulos)
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      efeito <- r$efeito
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: modelar_resposta().", r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (r$resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(unlist(textos[c("teste", "coeficientes", "sem_evidencia", "efeito")], use.names = FALSE))),
        div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Os coeficientes, com os outros preditores no mesmo valor"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_teste(r$resultado, tema = "cinza", nota = textos$nota_tabela))),
        clara_tela_titulo("O que cada preditor acrescenta aos outros"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza", nota = textos$nota_resumo))),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida, Valor = numero(efeito$valor, 3),
          IC = ifelse(is.na(efeito$ic_inf), "", paste(numero(efeito$ic_inf, 3), "a", numero(efeito$ic_sup, 3))),
          Leitura = efeito$leitura, check.names = FALSE)),
        div(class = "small mt-2", clara_frases_html(textos$equacao)),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites)))
    })

    output$figura_ui <- renderUI({
      r <- resultado_rv(); req(r)
      linhas <- exportacao_multipla_paineis(length(r$resultado$nomes$numericos))$linhas
      plotOutput(session$ns("grafico"), height = sprintf("%dpx", if (linhas == 1L) 440L else 330L * linhas))
    })
    output$grafico <- renderPlot({ r <- resultado_rv(); req(r); multipla_clara_figura(r) })

    # O que muda porque os preditores estão juntos.
    output$juntos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      resultado <- r$resultado
      caminhos <- resultado$caminhos
      pares <- utils::head(resultado$correlacoes, 8L)
      alta <- any(resultado$preditores$vif >= 10)
      tagList(
        clara_tela_titulo("Os preditores repetem a mesma informação?"),
        if (NROW(pares)) clara_tela_tabela(data.frame(
          Par = paste(resultado$nomes$rotulos[pares$preditor], "e", resultado$nomes$rotulos[pares$com]),
          r = numero(pares$r, 2), check.names = FALSE)),
        div(class = paste("alert py-2 small mt-2", if (alta) "alert-warning" else "alert-secondary"),
            clara_frases_html(textos$colinearidade)),
        clara_tela_titulo("O mesmo coeficiente em outros modelos"),
        div(style = "overflow-x: auto;", clara_tela_tabela(data.frame(
          Termo = termos(r, caminhos),
          `Com os outros` = valor(caminhos$com_os_outros), p = clara::formatar_p(caminhos$p),
          Sozinho = valor(caminhos$sozinho), `p sozinho` = clara::formatar_p(caminhos$p_sozinho),
          `p robusto` = clara::formatar_p(caminhos$p_robusto),
          `Sem uma linha` = valor(caminhos$sem_a_linha), `p sem ela` = clara::formatar_p(caminhos$p_sem_a_linha),
          check.names = FALSE))),
        div(class = "small text-muted mt-1", paste0(
          "O p robusto (HC3) não supõe que os resíduos tenham a mesma variação. A linha tirada é a de maior distância ",
          "de Cook", if (isTRUE(resultado$influencia$cook_alto[1])) sprintf(" (a %d da base)", resultado$influencia$linha_da_base[1]),
          ". Nada disso troca o resultado: mostra se a conclusão depende da escolha.")),
        if (nzchar(textos$caminhos)) div(class = "alert alert-secondary py-2 small mt-2", clara_frases_html(textos$caminhos)),
        clara_tela_titulo("E se faltasse um preditor?"),
        clara_tela_tabela(data.frame(
          Modelo = c("todos os preditores", paste("sem", resultado$nomes$rotulos[resultado$nomes$explicadoras])), `R² ajustado` = numero(resultado$comparacao$r2_ajustado, 3),
          AIC = numero(resultado$comparacao$aic, 1), Diferença = numero(resultado$comparacao$diferenca, 1),
          check.names = FALSE)),
        div(class = "alert alert-secondary py-2 small mt-2", clara_frases_html(textos$selecao)))
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      textos <- unclass(r$textos)
      tagList(
        clara_tela_titulo("A linha reta e os resíduos"),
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
      item <- list(tipo = "regressao_multipla", parametros = r$parametros)
      paste(c(
        "# A regressão múltipla em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)", "",
        exportacao_multipla_clara_chamada(item, "script"), "",
        "resultado", "",
        "resultado |>", "  medir_efeito()", "",
        "resultado |>", exportacao_multipla_clara_figura(item, "script"), "",
        "textos <- resultado |>", "  escrever_resultados()", "",
        "# ---- O R comum por trás de modelar_resposta() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      list(
        analise_id = "regressao_multipla",
        tipo = "regressao_multipla",
        titulo = sprintf("Regressão múltipla: %s por %d preditores", r$parametros$resposta,
                         length(r$parametros$preditores)),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(r$resultado$ajuste$f), p_valor = as.numeric(r$resultado$ajuste$p),
          r2 = as.numeric(r$resultado$ajuste$r2), n = as.integer(r$resultado$amostra$usadas)),
        codigo_r = codigo())
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
