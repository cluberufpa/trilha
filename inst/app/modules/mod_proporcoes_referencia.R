# Módulo: uma proporção e aderência, pela ClaRa.
# As duas telas comparam proporções com um valor esperado, sem grupos:
#   "uma"        a proporção de uma categoria contra uma referência (binomial
#                exato);
#   "aderencia"  todas as categorias contra a razão esperada (razão sexual
#                1:1, segregação 9:3:3:1).
# Seguem o contrato das telas que vão para o Projeto R: Base Compartilhada ou
# Derivada -> Executar -> Registrar -> Comunicação. A tela monta a chamada de
# comparar_proporcoes(referencia = ) com a função do exportador
# (exportacao_referencia_clara_chamada()) e a avalia. Os dados vêm de três
# fontes, como no qui-quadrado: uma linha por observação, contagens numa
# coluna ou contagens digitadas, que no projeto viram a planilha.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

referencia_tipo_execucao <- function(tipo) {
  c(uma = "proporcao_uma", aderencia = "qui_quadrado_aderencia")[[tipo]]
}

# As contagens de cada categoria, sem a ClaRa: servem para conferir a base e
# para a regra de Cochran, antes da chamada.
referencia_contagens <- function(df, p) {
  categorias <- as.factor(df[[p$resposta]])
  pesos <- if (nzchar(p$frequencia)) as.numeric(df[[p$frequencia]]) else rep(1, nrow(df))
  usar <- !is.na(categorias) & !is.na(pesos)
  contagens <- tapply(pesos[usar], droplevels(categorias[usar]), sum)
  stats::setNames(as.numeric(contagens), names(contagens))
}

# O teste da aderência que a tela escreve na chamada. No automático, a regra
# de Cochran: esperadas suficientes, qui-quadrado; se não, o exato com duas
# categorias e o p por Monte Carlo com mais.
referencia_escolher_teste <- function(contagens, razao, teste) {
  if (!identical(teste, "auto")) return(teste)
  esperadas <- sum(contagens) * razao / sum(razao)
  if (min(esperadas) >= 1 && mean(esperadas < 5) <= 0.2) return("qui_quadrado")
  if (length(razao) == 2L) "exato" else "monte_carlo"
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
referencia_validar <- function(df, p, tipo) {
  if (!nzchar(p$resposta) || !is.element(p$resposta, names(df))) return("Escolha a variável da base.")
  if (nzchar(p$frequencia)) {
    if (!is.element(p$frequencia, names(df)) || identical(p$frequencia, p$resposta))
      return("Escolha a coluna das contagens, diferente da variável.")
    contagens <- df[[p$frequencia]]
    if (!is.numeric(contagens) || any(contagens < 0, na.rm = TRUE) ||
        any(contagens != round(contagens), na.rm = TRUE))
      return(paste0("A coluna '", p$frequencia, "' deve trazer contagens: números inteiros, de zero para cima."))
  }
  contagens <- referencia_contagens(df, p)
  if (sum(contagens) < 2) return("A análise precisa de pelo menos duas observações.")
  if (length(contagens) > 30L)
    return("Há categorias demais (mais de 30). Escolha uma variável com poucas categorias.")
  if (identical(tipo, "uma")) {
    if (!is.element(p$evento, names(contagens))) return("Escolha a categoria cuja proporção interessa.")
    if (!is.finite(p$referencia) || p$referencia <= 0 || p$referencia >= 1)
      return("A proporção de referência deve ficar entre 0% e 100%, sem os extremos.")
  } else {
    if (length(contagens) < 2L) return("A aderência precisa de pelo menos duas categorias.")
    if (any(!is.finite(p$razao)) || any(p$razao <= 0))
      return("Dê a cada categoria uma parte esperada maior que zero.")
    if (!setequal(names(p$razao), names(contagens)))
      return("As categorias mudaram. Confira as partes esperadas e execute de novo.")
    if (identical(p$teste, "exato") && length(p$razao) > 2L)
      return("O teste exato vale para duas categorias. Com mais, use o automático ou o p por Monte Carlo.")
  }
  NULL
}

# A análise da ClaRa com a base da tela. O teste usado fica nos parâmetros, e
# é ele que o projeto escreve.
referencia_clara_rodar <- function(df, parametros) {
  tipo <- if (is.null(parametros$razao)) "uma" else "aderencia"
  if (identical(tipo, "aderencia")) parametros$teste_usado <- parametros$teste_usado %||%
    referencia_escolher_teste(referencia_contagens(df, parametros), parametros$razao, parametros$teste)
  item <- list(tipo = referencia_tipo_execucao(tipo), parametros = parametros)
  clara_tela_rodar(exportacao_referencia_clara_chamada(item, "tela"), df, parametros)
}

# As contagens digitadas como base: uma linha por categoria, com os nomes das
# colunas sem espaços nem acentos (o nome escrito fica como rótulo).
referencia_tabela_digitada <- function(contagens, nome) {
  base <- data.frame(categoria = factor(names(contagens), levels = names(contagens)),
                     contagem = as.numeric(contagens))
  names(base) <- make.unique(c(exportacao_nome_seguro(nome, "categoria"), "contagem"), sep = "_")
  base
}

mod_referencia_ui <- function(id, tipo) {
  ns <- NS(id)
  uma <- identical(tipo, "uma")
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = "grid-template-columns: 3fr 6fr 2.5fr !important; align-items:start !important;",

      # Coluna 1: a fonte dos dados, a referência, o teste e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header(if (uma) "Configuração — Uma proporção" else "Configuração — Aderência"),
          card_body(
            style = "padding: 12px 15px;",
            radioButtons(ns("fonte"), "Como estão os dados?",
                         choices = c("Uma linha por observação" = "vars",
                                     "Contagens numa coluna" = "tidy",
                                     "Digitar as contagens" = "manual"),
                         selected = "vars"),
            conditionalPanel(
              condition = sprintf("input['%s'] != 'manual'", ns("fonte")),
              selectInput(ns("resposta"), "Variável (as categorias):", choices = NULL)
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'tidy'", ns("fonte")),
              selectInput(ns("frequencia"), "Coluna das contagens:", choices = NULL)
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'manual'", ns("fonte")),
              textInput(ns("man_resposta"), "Nome da variável:", placeholder = "ex.: Sexo"),
              numericInput(ns("man_n"), "Número de categorias:", value = 2, min = 2, max = 10, step = 1),
              uiOutput(ns("grade"))
            ),
            if (uma) tagList(
              selectInput(ns("evento"), "Proporção de qual categoria?", choices = NULL, selectize = FALSE),
              numericInput(ns("referencia"), "Proporção de referência (%):", value = 50,
                           min = 0, max = 100, step = 1),
              selectInput(ns("hipotese"), "Hipótese: a proporção…",
                          choices = c("difere da referência (bilateral)" = "bilateral",
                                      "é maior que a referência" = "maior",
                                      "é menor que a referência" = "menor"))
            ) else tagList(
              tags$label("Partes esperadas de cada categoria:"),
              uiOutput(ns("esperadas_ui")),
              helpText("Partes iguais dão 1:1. Valem razões (9, 3, 3 e 1), proporções ou porcentagens."),
              selectInput(ns("teste"), "Teste:",
                          choices = c("Automático, pela regra de Cochran" = "auto",
                                      "Qui-quadrado de aderência" = "qui_quadrado",
                                      "Exato (duas categorias)" = "exato",
                                      "p por Monte Carlo" = "monte_carlo"))
            ),
            helpText("A referência vem de uma hipótese ou da literatura, nunca dos próprios dados."),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da variável (opcional):", placeholder = "ex.: Sexo"),
            textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
            execucao_explicita_controles_ui(ns)
          )
        )
      ),

      # Coluna 2: os resultados.
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        nav_panel(title = "Resultado", icon = icon("table"),
          card_body(uiOutput(ns("clara_ui")))),
        nav_panel(title = "Proporções", icon = icon("chart-bar"),
          card_body(plotOutput(ns("grafico"), height = if (uma) "260px" else "420px"))),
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
            if (uma) tagList(
              tags$li("O teste diz se a proporção de uma categoria difere do valor de referência."),
              tags$li("O binomial exato vale em qualquer tamanho de amostra, até com nenhuma ocorrência."),
              tags$li("O h de Cohen mede a distância até a referência; o sinal diz para que lado."),
              tags$li("Para comparar todas as categorias com uma razão esperada, use a Aderência.")
            ) else tagList(
              tags$li("O teste diz se as categorias seguem as partes esperadas, como a razão sexual 1:1."),
              tags$li("A regra de Cochran confere as esperadas: no máximo 20% abaixo de 5 e nenhuma abaixo de 1. Se falhar, o automático usa o teste exato (duas categorias) ou o Monte Carlo."),
              tags$li("O w de Cohen mede o afastamento, de 0 (aderência perfeita) para cima."),
              tags$li("O resíduo acima de 1,96, sem o sinal, aponta a categoria que se afastou.")
            ),
            tags$li("O intervalo mostra o quanto cada proporção ainda pode variar."),
            tags$li("Cada observação entra uma vez só. Pares e medidas repetidas pedem outro teste."))
        )
      )
    )
  )
}

mod_referencia_server <- function(id, tipo, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    uma <- identical(tipo, "uma")
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    fonte <- reactive(input$fonte %||% "vars")

    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      categoricas <- names(df)[vapply(df, function(x)
        !is.numeric(x) || length(unique(x[!is.na(x)])) < 15L, logical(1))]
      if (!length(categoricas)) categoricas <- names(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      manter <- function(atual, escolhas, padrao) if (!is.null(atual) && is.element(atual, escolhas)) atual else padrao
      # A primeira variável com poucas categorias, em vez de um código; as de
      # texto antes das numéricas e das datas.
      poucas <- Filter(function(v) is.element(length(unique(stats::na.omit(df[[v]]))), 2:10), categoricas)
      texto <- vapply(poucas, function(v) is.character(df[[v]]) || is.factor(df[[v]]), logical(1))
      poucas <- c(poucas[texto], poucas[!texto])
      contagens <- c(intersect(c("n", "contagem", "frequencia", "Freq"), numericas), numericas)
      updateSelectInput(session, "resposta", choices = categoricas,
                        selected = manter(isolate(input$resposta), categoricas, c(poucas, categoricas)[1]))
      updateSelectInput(session, "frequencia", choices = numericas,
                        selected = manter(isolate(input$frequencia), numericas, contagens[1]))
    })

    # As contagens digitadas: uma linha por categoria. Mudar o número de
    # linhas guarda o que já foi escrito.
    n_linhas <- reactive({
      x <- input$man_n
      max(2L, min(10L, as.integer(if (is.null(x) || is.na(x)) 2 else x)))
    })
    output$grade <- renderUI({
      valor <- function(id, padrao) isolate(input[[id]]) %||% padrao
      tagList(lapply(seq_len(n_linhas()), function(i) fluidRow(
        column(7, textInput(ns(paste0("man_nome_", i)), if (i == 1L) "Categoria", width = "100%",
                            value = valor(paste0("man_nome_", i), ""), placeholder = paste("Categoria", i))),
        column(5, numericInput(ns(paste0("man_cont_", i)), if (i == 1L) "Contagem", width = "100%",
                               value = valor(paste0("man_cont_", i), 0), min = 0, step = 1)))))
    })
    digitada <- reactive({
      nomes <- vapply(seq_len(n_linhas()), function(i) {
        x <- trimws(input[[paste0("man_nome_", i)]] %||% "")
        if (nzchar(x)) x else paste("Categoria", i)
      }, character(1))
      validate(need(!anyDuplicated(nomes), "Duas categorias têm o mesmo nome. Dê um nome a cada uma."))
      contagens <- vapply(seq_along(nomes), function(i) {
        x <- input[[paste0("man_cont_", i)]]
        if (is.null(x) || is.na(x)) 0 else as.numeric(x)
      }, numeric(1))
      referencia_tabela_digitada(stats::setNames(contagens, nomes), input$man_resposta %||% "")
    })
    base_analise <- reactive({
      if (identical(fonte(), "manual")) digitada() else { req(data_rv()); data_rv() }
    })

    categorias <- reactive({
      df <- base_analise()
      coluna <- if (identical(fonte(), "manual")) names(df)[1] else input$resposta
      req(coluna, is.element(coluna, names(df)))
      niveis <- levels(droplevels(as.factor(df[[coluna]])))
      if (length(niveis) > 30L) character() else niveis
    })
    if (uma) observeEvent(categorias(), {
      opcoes <- categorias()
      atual <- isolate(input$evento)
      updateSelectInput(session, "evento", choices = opcoes,
                        selected = if (!is.null(atual) && is.element(atual, opcoes)) atual else opcoes[1])
    })
    # Uma parte esperada por categoria, todas iguais no começo. A parte já
    # escrita para uma categoria volta quando a lista é refeita.
    partes <- reactiveVal(numeric())
    if (!uma) {
      output$esperadas_ui <- renderUI({
        nomes <- categorias()
        if (!length(nomes)) return(helpText("Escolha uma variável com poucas categorias."))
        anteriores <- isolate(partes())
        tagList(lapply(seq_along(nomes), function(i) {
          valor <- if (is.element(nomes[i], names(anteriores))) anteriores[[nomes[i]]] else 1
          fluidRow(column(7, div(style = "padding-top:6px; overflow-wrap:anywhere;", nomes[i])),
                   column(5, numericInput(ns(paste0("esperada_", i)), NULL, value = valor,
                                          min = 0, step = 1, width = "100%")))
        }))
      })
    }
    razao <- reactive({
      nomes <- categorias()
      stats::setNames(vapply(seq_along(nomes), function(i) {
        x <- input[[paste0("esperada_", i)]]
        if (is.null(x)) 1 else as.numeric(x)
      }, numeric(1)), nomes)
    })
    if (!uma) observeEvent(input$executar_analise, {
      atuais <- tryCatch(razao(), error = function(e) numeric())
      partes(c(atuais, partes()[setdiff(names(partes()), names(atuais))]))
    }, priority = 10)

    # As escolhas da tela numa lista só: vão para o registro da execução e
    # para a chamada da ClaRa. variavel, sucesso, alternativa, esperadas,
    # contagens e desenho servem ao projeto com várias análises, que ainda
    # usa trilha_proporcao_uma() e trilha_aderencia().
    parametros <- reactive({
      manual <- identical(fonte(), "manual")
      base <- if (manual) digitada()
      resposta <- if (manual) names(base)[1] else input$resposta %||% ""
      rotulo <- trimws(input$rotulo_resposta %||% "")
      if (!nzchar(rotulo) && manual) rotulo <- trimws(input$man_resposta %||% "")
      confianca <- as.numeric(input$confianca %||% "0.95")
      hipotese <- input$hipotese %||% "bilateral"
      c(list(resposta = resposta, variavel = resposta,
             frequencia = if (manual) names(base)[2] else
               if (identical(fonte(), "tidy")) input$frequencia %||% "" else "",
             rotulo_resposta = rotulo, titulo_grafico = trimws(input$titulo_grafico %||% ""),
             nivel_confianca = confianca, confianca = confianca, fonte = fonte(),
             desenho = "independente"),
        if (uma) list(evento = input$evento %||% "", sucesso = input$evento %||% "",
                      referencia = as.numeric(input$referencia %||% NA) / 100, hipotese = hipotese,
                      alternativa = c(bilateral = "two.sided", maior = "greater", menor = "less")[[hipotese]])
        else list(razao = razao(), esperadas = razao() / sum(razao()), teste = input$teste %||% "auto"),
        if (manual) list(tabela_digitada = base,
                         contagens = stats::setNames(base[[2]], as.character(base[[1]]))))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = if (identical(p$fonte, "manual")) 0L else as.integer(revisao_execucao()),
           parametros = p)
    })

    calcular_resultado <- function() {
      df <- base_analise(); p <- parametros(); req(df)
      problema <- referencia_validar(df, p, tipo)
      validate(need(is.null(problema), problema))
      r <- tryCatch(referencia_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r$base <- df
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = if (uma) "A análise de uma proporção" else "A aderência",
      gatilho_rv = gatilho_execucao
    )
    item_do <- function(r) list(tipo = referencia_tipo_execucao(tipo), parametros = r$parametros)

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "proporcoes", "efeito", "residuos")], use.names = FALSE)
      efeito <- r$efeito
      casas <- if (uma) 2 else 3
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (comparar_proporcoes()).",
                    r$versao_clara, resultado$teste$teste)),
        if (identical(r$parametros$teste, "auto")) div(
          class = "alert alert-info py-2 small", icon("circle-info"),
          switch(r$parametros$teste_usado,
            qui_quadrado = " Pela regra de Cochran, as frequências esperadas bastam: a tela usou o qui-quadrado de aderência.",
            exato = " Pela regra de Cochran, as frequências esperadas são pequenas: a tela usou o teste exato.",
            monte_carlo = " Pela regra de Cochran, as frequências esperadas são pequenas: o p veio de um sorteio (Monte Carlo).")),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Teste"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_teste)),
        clara_tela_titulo(if (uma) "Proporção de cada categoria" else "Observadas e esperadas"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_tabela)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, casas),
          IC = paste(clara::formatar_numero(efeito$ic_inf, casas), "a", clara::formatar_numero(efeito$ic_sup, casas)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        clara_tela_titulo("Pressupostos"),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      clara_tela_figura(exportacao_referencia_clara_figura(item_do(r), "tela"), r$resultado)
    })

    # As mesmas chamadas do Projeto R, seguidas do R comum que roda por trás.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- item_do(r)
      paste(c(
        paste0("# ", if (uma) "Uma proporção" else "A aderência",
               " em ClaRa: as mesmas chamadas do R/analise.R do Projeto R."),
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_referencia_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_referencia_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de comparar_proporcoes() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, r$base)
      ), collapse = "\n")
    })
    output$script <- renderText(codigo())

    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      p <- r$parametros
      teste <- r$resultado$teste
      rotulo <- r$resultado$nomes$rotulo_resposta
      list(
        analise_id = referencia_tipo_execucao(tipo),
        tipo = referencia_tipo_execucao(tipo),
        titulo = if (uma) paste0("Uma proporção: ", p$evento, " em ", rotulo) else paste("Aderência:", rotulo),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          estatistica = as.numeric(if (uma) teste$proporcao else teste$estatistica),
          p_valor = as.numeric(teste$p),
          n = as.integer(r$resultado$amostra$n)
        ),
        codigo_r = codigo(),
        base_contexto_override = if (identical(p$fonte, "manual")) list(
          base_id = "entrada_manual", base_objeto = "tabela_digitada",
          nome_amigavel = "Contagens digitadas", base_tipo = "entrada_manual", derivada = FALSE)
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
