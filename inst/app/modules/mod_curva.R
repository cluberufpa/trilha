# Módulo: curvas com nome (potência, Von Bertalanffy, logística, exponencial,
# logarítmica e polinomial), pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# Cada curva tem o seu painel no menu Regressão Não Linear, e a tela monta o
# texto da chamada de modelar_curva() com a mesma função do exportador
# (exportacao_curva_clara_chamada()). Curva nova = uma entrada em
# curva_telas, outra em exportacao_curva_clara_tipos e o painel no app.R.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# O que muda de uma curva para outra na tela: os rótulos dos campos, os
# exemplos, os nomes de coluna procurados primeiro e a ajuda.
curva_telas <- list(
  potencia = list(
    titulo = "Curva de potência",
    analise = "A curva de potência",
    campo_x = "Comprimento ou outra medida (eixo horizontal):",
    campo_y = "Peso ou outra medida (eixo vertical):",
    exemplo_x = "ex.: Comprimento total (mm)",
    exemplo_y = "ex.: Peso (g)",
    procurar_x = c("comprimento", "compr", "length", "tamanho", "^ct", "^lt?$"),
    procurar_y = c("peso", "weight", "massa", "biomassa", "^wt?$", "^pt$"),
    ajuda = "y = a × x^b. O uso mais comum é peso por comprimento, mas serve a outros pares de medidas numéricas, sempre maiores que zero.",
    ler = c(
      "O b diz como a forma muda com o tamanho. Com peso e comprimento, perto de 3 o crescimento é isométrico; acima, o peixe fica mais robusto; abaixo, mais esguio.",
      "O p compara o b com o valor de referência, e não com zero. Leia o intervalo: ele diz quanto o b ainda é incerto.",
      "A curva é ajustada nos logaritmos, porque os peixes grandes variam mais no peso. O R² é o dessa reta.",
      "A curva estima a mediana do peso. Para a média, multiplique pelo fator de correção.",
      "Um b diferente de 3 pode vir da faixa de tamanhos ou da mistura de sexos e estações: compare numa base derivada.")
  ),
  von_bertalanffy = list(
    titulo = "Curva de Von Bertalanffy",
    analise = "A curva de Von Bertalanffy",
    campo_x = "Idade (eixo horizontal):",
    campo_y = "Comprimento (eixo vertical):",
    exemplo_x = "ex.: Idade (anos)",
    exemplo_y = "ex.: Comprimento total (mm)",
    procurar_x = c("idade", "\\bage\\b", "tempo", "\\btime\\b", "^t$", "^dias?", "semanas?", "^mes(es)?$"),
    procurar_y = c("comprimento", "compr", "length", "tamanho", "altura", "^ct", "^lt?$"),
    ajuda = "L = Linf × (1 - exp(-k × (t - t0))). Cada linha da base é um peixe, com a sua idade e o seu comprimento.",
    ler = c(
      "Linf é o comprimento médio numa idade muito avançada. Peixes maiores que ele podem aparecer na amostra.",
      "k é a rapidez com que os peixes se aproximam de Linf, por ano se a idade está em anos.",
      "t0 é a idade em que a curva cruza o zero: um ajuste, e não uma idade de verdade. Sem peixes jovens, ele fica muito incerto.",
      "Linf e k são estimados juntos: quando um sobe, o outro desce. Compare-os em par com os de outras populações.",
      "O pseudo-R² pode ser baixo com parâmetros bem estimados, quando quase todos os peixes já estão perto de Linf.")
  ),
  logistica = list(
    titulo = "Curva logística",
    analise = "A curva logística",
    campo_x = "Idade ou tempo (eixo horizontal):",
    campo_y = "Comprimento, peso ou contagem (eixo vertical):",
    exemplo_x = "ex.: Idade (dias)",
    exemplo_y = "ex.: Comprimento padrão (cm)",
    procurar_x = c("idade", "\\bage\\b", "tempo", "\\btime\\b", "^t$", "^dias?", "semanas?", "^mes(es)?$"),
    procurar_y = c("comprimento", "compr", "length", "tamanho", "altura", "peso", "massa", "densidade", "biomassa"),
    ajuda = paste("y = Assíntota / (1 + exp(-r × (x - ponto médio))). Crescimento em S: lento no começo, rápido no meio",
                  "e lento perto do limite. Não é a regressão logística, que prevê sim ou não."),
    ler = c(
      "A assíntota é o valor de que a curva se aproxima no fim. Sem medidas perto dele, ela fica incerta.",
      "O ponto médio é o tempo em que a curva chega à metade da assíntota: é aí que o crescimento é mais rápido.",
      "O r é a rapidez do crescimento, por unidade do eixo horizontal. Quanto maior, mais curto é o S.",
      "Cada linha deve ser um indivíduo. Se os mesmos animais foram medidos várias vezes, os pontos não são independentes: os parâmetros descrevem a média, mas os intervalos saem estreitos demais.",
      "Com medidas repetidas, você pode ajustar a curva de um animal só, numa base derivada.")
  ),
  exponencial = list(
    titulo = "Curva exponencial",
    analise = "A curva exponencial",
    campo_x = "Tempo ou preditor (eixo horizontal):",
    campo_y = "Resposta (eixo vertical):",
    exemplo_x = "ex.: Tempo (min)",
    exemplo_y = "ex.: Energia (MJ)",
    procurar_x = c("tempo", "\\btime\\b", "^t$", "^dias?", "idade", "semanas?", "temperatura", "profundidade"),
    procurar_y = c("energia", "contagem", "numero", "densidade", "concentracao", "peso", "massa"),
    ajuda = "y = a × exp(b × x). A resposta muda sempre na mesma porcentagem, para cima ou para baixo, e é sempre maior que zero.",
    ler = c(
      "O a é o valor da curva quando o preditor é zero.",
      "O b diz quanto a resposta muda a cada unidade do preditor. As frases o traduzem em porcentagem e no tempo de dobrar ou de cair à metade.",
      "A curva é ajustada no logaritmo da resposta, porque valores grandes variam mais. O R² é o dessa reta.",
      "A curva estima a mediana da resposta. Para a média, multiplique pelo fator de correção.",
      "Olhe os resíduos: se fazem um arco, a porcentagem não é constante, e outra curva pode servir melhor.")
  ),
  logaritmica = list(
    titulo = "Curva logarítmica",
    analise = "A curva logarítmica",
    campo_x = "Preditor, maior que zero (eixo horizontal):",
    campo_y = "Resposta (eixo vertical):",
    exemplo_x = "ex.: Idade (anos)",
    exemplo_y = "ex.: Comprimento (cm)",
    procurar_x = c("idade.*decimal", "idade", "tempo", "\\btime\\b", "area", "esforco", "^dias?"),
    procurar_y = c("comprimento", "compr", "length", "riqueza", "especies", "peso", "massa"),
    ajuda = "y = a + b × ln(x). A resposta muda depressa no começo e cada vez menos depois, sem chegar a um limite.",
    ler = c(
      "Cada vez que o preditor dobra, a resposta muda sempre a mesma quantidade: b × 0,693. As frases trazem esse valor.",
      "O a é o valor da curva quando o preditor vale 1.",
      "O preditor precisa ser maior que zero. A resposta pode ser qualquer número.",
      "A curva nunca para de subir. Para um comprimento máximo, use Von Bertalanffy.")
  ),
  polinomial = list(
    titulo = "Curva polinomial",
    analise = "A curva polinomial",
    campo_x = "Preditor (eixo horizontal):",
    campo_y = "Resposta (eixo vertical):",
    exemplo_x = "ex.: Proteína na ração (%)",
    exemplo_y = "ex.: Ganho de peso (g)",
    procurar_x = c("dose", "nivel", "proteina", "temperatura", "comprimento", "tempo", "idade"),
    procurar_y = c("ganho", "peso.*medio", "peso", "massa", "crescimento", "energia"),
    ajuda = "Grau 2: y = a + b × x + c × x². Uma curva flexível, útil para achar a dose ou a temperatura com a melhor resposta.",
    ler = c(
      "O p testa se o termo de maior grau melhora a curva. Se não melhora, fique com o grau abaixo: a reta ou a parábola.",
      "No grau 2, a curva tem um ponto de máximo ou de mínimo. Ele só aparece nas frases quando o seu intervalo cabe na faixa medida.",
      "Os coeficientes não têm um sentido biológico próprio, como o Linf ou o b da potência. Leia a forma da curva.",
      "Fora da faixa medida, a curva sobe ou desce sem parar: não a prolongue.",
      "Experimento com repetições em cada dose: Testes Paramétricos, Doses (polinômios ortogonais). O erro vem das repetições, e por isso se sabe se a curva basta.",
      "Dois preditores numéricos ao mesmo tempo, como temperatura e salinidade: Regressões Lineares e MLG, Superfície de Resposta.")
  )
)

# A análise da ClaRa com a base da tela: a chamada, o resultado e as frases.
# Uma curva não tem tamanho de efeito: ele fica de fora.
curva_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "curva", parametros = parametros)
  clara_tela_rodar(exportacao_curva_clara_chamada(item, "tela"), df, parametros, efeito = FALSE)
}

# A figura principal: a mesma de grafico_dispersao() do roteiro.
curva_clara_figura <- function(r) {
  item <- list(tipo = "curva", parametros = r$parametros)
  clara_tela_figura(exportacao_curva_clara_figura(item, "tela"), r$resultado)
}

# As colunas com que a tela abre: as de nome conhecido (idade, comprimento,
# peso) e, sem elas, as primeiras numéricas.
curva_colunas_padrao <- function(numericas, curva) {
  tela <- curva_telas[[curva]]
  achar <- function(padroes, fora = character()) {
    livres <- setdiff(numericas, fora)
    achadas <- unlist(lapply(padroes, grep, x = livres, ignore.case = TRUE, value = TRUE))
    c(achadas, livres, NA_character_)[1]
  }
  y <- achar(tela$procurar_y)
  x <- achar(tela$procurar_x, y)
  list(x = x, y = y)
}

# O que impede o ajuste antes de chamar a ClaRa, numa frase; NULL se nada. O
# que depende dos números (zeros, poucos pontos, ajuste que não sai) quem
# explica é a ClaRa.
curva_validar <- function(df, p) {
  colunas <- c(p$resposta, p$preditor)
  if (length(colunas) < 2L || any(!nzchar(colunas))) return("Escolha duas variáveis numéricas da base.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (identical(colunas[1], colunas[2])) return("Escolha duas variáveis diferentes.")
  if (!all(vapply(df[colunas], is.numeric, logical(1))))
    return("A curva usa duas variáveis numéricas. Confira o tipo das colunas no preparo.")
  NULL
}

# Os parâmetros na tela: quatro algarismos significativos, porque o a da
# potência costuma ser minúsculo e o Linf, grande.
curva_numero <- function(x) {
  trimws(vapply(x, function(v) if (is.finite(v)) formatC(v, digits = 4, format = "fg", flag = "#",
                                                         decimal.mark = ",") else "-", character(1)))
}

mod_curva_ui <- function(id, curva = names(curva_telas)) {
  curva <- match.arg(curva)
  ns <- NS(id)
  tela <- curva_telas[[curva]]
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste(
        "grid-template-columns: 3fr 6fr 2.5fr !important;",
        "align-items:start !important;"
      ),

      # Coluna 1: as medidas, a referência e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header(paste("Configuração —", tela$titulo)),
          card_body(
            style = "padding: 12px 15px;",
            helpText(tela$ajuda),
            selectInput(ns("var_y"), tela$campo_y, choices = NULL),
            selectInput(ns("var_x"), tela$campo_x, choices = NULL),
            if (curva == "potencia") tagList(
              numericInput(ns("referencia"), "Comparar o b com:", value = 3, step = 0.1),
              helpText("3 é o crescimento isométrico, com peso e comprimento. Com dois comprimentos, é 1. Vazio: só estima o b.")
            ),
            if (curva == "polinomial") radioButtons(
              ns("grau"), "Grau da curva:",
              choices = c("2: parábola, uma volta" = "2", "3: cúbica, até duas voltas" = "3"),
              selected = "2"),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_y"), "Rótulo do eixo vertical (opcional):", placeholder = tela$exemplo_y),
            textInput(ns("rotulo_x"), "Rótulo do eixo horizontal (opcional):", placeholder = tela$exemplo_x),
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
        nav_panel(title = "Curva ajustada", icon = icon("chart-line"),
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
          tags$ol(style = "padding-left:16px; margin:0;", lapply(tela$ler, tags$li))
        )
      )
    )
  )
}

mod_curva_server <- function(id, data_rv, import_info, curva = names(curva_telas)) {
  curva <- match.arg(curva)
  tela <- curva_telas[[curva]]
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas numéricas. A troca de base mantém a escolha, se a coluna
    # ainda existe.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      num <- names(df)[vapply(df, is.numeric, logical(1))]
      padrao <- curva_colunas_padrao(num, curva)
      manter <- function(atual, padrao) if (!is.null(atual) && is.element(atual, num)) atual else padrao
      y <- manter(isolate(input$var_y), padrao$y)
      x <- manter(isolate(input$var_x), padrao$x)
      if (identical(x, y)) x <- setdiff(num, y)[1]
      escolhido <- function(v) if (length(v) && !is.na(v)) v else character()
      updateSelectInput(session, "var_y", choices = num, selected = escolhido(y))
      updateSelectInput(session, "var_x", choices = num, selected = escolhido(x))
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
      list(resposta = input$var_y %||% "", preditor = input$var_x %||% "",
           curva = curva,
           grau = if (curva == "polinomial") as.integer(input$grau %||% "2") else NA_integer_,
           referencia = if (curva == "potencia") as.numeric(input$referencia %||% NA_real_) else NA_real_,
           rotulo_resposta = trimws(input$rotulo_y %||% ""),
           rotulo_preditor = trimws(input$rotulo_x %||% ""),
           titulo_grafico = trimws(input$titulo_grafico %||% ""),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$preditor))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    # Se a curva não se ajusta, a mensagem da ClaRa diz o que falta nos dados.
    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- curva_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(curva_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = tela$analise, gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "equacao", "ajuste")], use.names = FALSE)
      alerta <- textos$alerta
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (modelar_curva()).",
                    r$versao_clara, exportacao_curva_clara_parametros(list(parametros = r$parametros))$nome)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (resultado$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por falta de uma das medidas. Restaram %d observações.",
                  resultado$amostra$excluidas, resultado$amostra$usadas)),
        if (length(alerta) && nzchar(alerta))
          div(class = "alert alert-warning py-2 small", clara_frases_html(alerta)),
        hr(),
        clara_tela_titulo("Parâmetros da curva"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza",
                                                       nota = textos$nota_tabela)),
        clara_tela_titulo("Ajuste"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza"))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      curva_clara_figura(r)
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      extremos <- r$resultado$extremos
      textos <- unclass(r$textos)
      tagList(
        clara_tela_titulo("Pressupostos dos resíduos"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "340px"),
        clara_tela_titulo("Observações para conferir"),
        div(class = "small mb-2", clara_frases_html(textos$extremos)),
        if (nrow(extremos)) clara_tela_tabela(stats::setNames(
          data.frame(extremos$linha_da_base,
                     curva_numero(extremos[[r$parametros$preditor]]),
                     curva_numero(extremos[[r$parametros$resposta]]),
                     clara::formatar_numero(extremos$residuo_padronizado)),
          c("Linha", r$resultado$nomes$rotulo_preditor, r$resultado$nomes$rotulo_resposta,
            "Resíduo padronizado")))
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
    # comum que roda por trás de modelar_curva().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "curva", parametros = r$parametros)
      paste(c(
        "# A curva em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_curva_clara_chamada(item, "script"),
        "",
        "resultado",
        "",
        "resultado |>",
        exportacao_curva_clara_figura(item, "script"),
        "",
        "resultado |>",
        "  grafico_residuos()",
        "resultado |>",
        "  grafico_qq()",
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de modelar_curva() ----",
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
      coeficientes <- r$resultado$coeficientes
      list(
        analise_id = paste0("curva_", curva),
        tipo = "curva",
        titulo = sprintf("%s: %s por %s", tela$titulo, p$resposta, p$preditor),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos", "console"),
        resultado_resumo = c(
          stats::setNames(as.list(coeficientes$estimativa), coeficientes$parametro),
          list(n = as.integer(r$resultado$amostra$usadas), r2 = r$resultado$ajuste$r2),
          if (!is.null(r$resultado$teste)) list(p_valor = r$resultado$teste$p)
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

# ---- O menu e o servidor de cada curva -------------------------------------
# As seis curvas têm o mesmo painel: o seletor da base, a tela e o botão de
# registrar. `id` é o do painel; o app.R dá o título e o ícone.
curva_painel <- function(id, curva, title, icon) {
  painel_sob_demanda(id, title = title, icon = icon, conteudo = function() mod_analise_registravel_ui(
    paste0("fluxo_", id),
    tagList(mod_seletor_base_analise_ui(paste0("base_", id)), mod_curva_ui(id, curva)),
    mod_registrar_execucao_ui(paste0("registrar_", id))
  ))
}

curva_painel_server <- function(id, curva, dados_analise, import_info, registro_bases_rv, cache_bases_rv,
                                revisao_dados_analise_rv, registro_execucoes_rv, contador_execucoes_rv) {
  nome <- curva_telas[[curva]]$analise
  seletor <- mod_seletor_base_analise_server(
    paste0("base_", id), dados_analise, registro_bases_rv, cache_bases_rv,
    revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = nome
  )
  tela <- mod_curva_server(id, seletor$dados, import_info, curva)
  mod_registrar_execucao_server(
    paste0("registrar_", id), tela$estado_execucao, seletor$contexto,
    registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
    registro_bases_rv, cache_bases_rv, paste0("curva_", curva), nome
  )
}
