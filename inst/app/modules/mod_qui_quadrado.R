# Módulo: qui-quadrado de independência, pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a análise como o projeto vai rodar: monta o texto da chamada
# de comparar_proporcoes() com a mesma função do exportador
# (exportacao_proporcoes_clara_chamada()) e o avalia com a base da tela. Os
# dados vêm de três fontes: uma linha por observação, uma tabela já contada
# (com a coluna das contagens) ou uma tabela digitada na própria tela, que no
# projeto vira a planilha.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A tabela de contingência das escolhas da tela, sem a ClaRa: serve para
# conferir a tabela e para a regra de Cochran, antes da chamada.
qui_tabela <- function(df, p) {
  grupos <- droplevels(as.factor(df[[p$grupos]]))
  resposta <- droplevels(as.factor(df[[p$resposta]]))
  pesos <- if (nzchar(p$frequencia)) as.numeric(df[[p$frequencia]]) else rep(1, nrow(df))
  usar <- !is.na(grupos) & !is.na(resposta) & !is.na(pesos)
  tabela <- tapply(pesos[usar], list(droplevels(grupos[usar]), droplevels(resposta[usar])), sum)
  tabela[is.na(tabela)] <- 0
  tabela
}

# O teste que a tela escreve na chamada. A ClaRa nunca escolhe: no
# automático, quem escolhe é a tela, pela regra de Cochran, como faz com o
# Levene na ANOVA. Esperadas suficientes: qui-quadrado. Se não: o exato de
# Fisher; numa tabela maior que 2 x 2 com mais de 200 observações, em que o
# exato demora ou não termina, o p por Monte Carlo.
qui_escolher_teste <- function(tabela, teste) {
  if (!identical(teste, "auto")) return(teste)
  esperadas <- outer(rowSums(tabela), colSums(tabela)) / sum(tabela)
  if (min(esperadas) >= 1 && mean(esperadas < 5) <= 0.2) return("qui_quadrado")
  if (all(dim(tabela) == 2L) || sum(tabela) <= 200) "exato" else "monte_carlo"
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
qui_validar <- function(df, p) {
  colunas <- c(p$resposta, p$grupos, if (nzchar(p$frequencia)) p$frequencia)
  if (!all(nzchar(c(p$resposta, p$grupos)))) return("Escolha a resposta e os grupos.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A resposta, os grupos e a contagem precisam ser colunas diferentes.")
  if (nzchar(p$frequencia)) {
    contagens <- df[[p$frequencia]]
    if (!is.numeric(contagens) || any(contagens < 0, na.rm = TRUE) ||
        any(contagens != round(contagens), na.rm = TRUE))
      return(paste0("A coluna '", p$frequencia, "' deve trazer contagens: números inteiros, de zero para cima."))
  }
  tabela <- qui_tabela(df, p)
  if (sum(tabela) == 0) return("A tabela está vazia: não há contagens para comparar.")
  if (nrow(tabela) < 2L || ncol(tabela) < 2L)
    return("A tabela precisa de pelo menos dois grupos e duas categorias da resposta.")
  if (nrow(tabela) > 30L || ncol(tabela) > 30L)
    return("Há categorias demais para uma tabela de contingência (mais de 30). Escolha variáveis com poucas categorias.")
  vazios <- c(rownames(tabela)[rowSums(tabela) == 0], colnames(tabela)[colSums(tabela) == 0])
  if (length(vazios)) return(paste0(
    "Sem nenhuma observação em: ", paste(vazios, collapse = ", "),
    ". Retire esse grupo ou categoria da tabela."))
  if (nzchar(p$evento) && !is.element(p$evento, colnames(tabela)))
    return("Escolha a categoria em destaque de novo: ela não está na resposta.")
  NULL
}

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e
# as frases. O teste usado fica nos parâmetros, e é ele que o projeto escreve.
proporcoes_clara_rodar <- function(df, parametros) {
  rodar <- function(teste) {
    parametros$teste_usado <- teste
    item <- list(tipo = "qui_quadrado", parametros = parametros)
    clara_tela_rodar(exportacao_proporcoes_clara_chamada(item, "tela"), df, parametros)
  }
  teste <- parametros$teste_usado %||% qui_escolher_teste(qui_tabela(df, parametros), parametros$teste)
  tryCatch(rodar(teste), error = function(e) {
    # O R não termina o exato em tabelas grandes ("LDSTP", "LDKEY",
    # "workspace"): no automático, o p passa a vir do sorteio.
    grande <- identical(teste, "exato") && grepl("LDSTP|LDKEY|FEXACT|workspace", conditionMessage(e))
    if (!grande) stop(e)
    if (identical(parametros$teste, "auto")) return(rodar("monte_carlo"))
    stop("A tabela é grande demais para o teste exato. Escolha o p por Monte Carlo.", call. = FALSE)
  })
}

# A figura principal: a mesma de grafico_proporcoes() do roteiro.
proporcoes_clara_figura <- function(r) {
  item <- list(tipo = "qui_quadrado", parametros = r$parametros)
  clara_tela_figura(exportacao_proporcoes_clara_figura(item, "tela"), r$resultado)
}

# A tabela digitada como base: uma linha por combinação de grupo e
# categoria, com os nomes das colunas sem espaços nem acentos (os nomes
# escritos na tela ficam como rótulos).
qui_tabela_digitada <- function(contagens, nome_grupos, nome_resposta) {
  coluna <- function(x, padrao) exportacao_nome_seguro(x, padrao)
  nomes <- make.unique(c(coluna(nome_grupos, "grupo"), coluna(nome_resposta, "categoria"),
                         "contagem"), sep = "_")
  base <- data.frame(
    grupo = factor(rep(rownames(contagens), each = ncol(contagens)), levels = rownames(contagens)),
    categoria = factor(rep(colnames(contagens), times = nrow(contagens)), levels = colnames(contagens)),
    contagem = as.vector(t(contagens)))
  names(base) <- nomes
  base
}

mod_qui_quadrado_ui <- function(id) {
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

      # Coluna 1: a fonte dos dados, as variáveis, o teste e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Qui-quadrado de independência"),
          card_body(
            style = "padding: 12px 15px;",
            radioButtons(ns("fonte"), "Como estão os dados?",
                         choices = c("Uma linha por observação" = "vars",
                                     "Tabela já contada" = "tidy",
                                     "Digitar a tabela" = "manual"),
                         selected = "vars"),
            conditionalPanel(
              condition = sprintf("input['%s'] != 'manual'", ns("fonte")),
              selectInput(ns("resposta"), "Resposta (as categorias):", choices = NULL),
              selectInput(ns("grupos"), "Grupos a comparar:", choices = NULL)
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'tidy'", ns("fonte")),
              selectInput(ns("frequencia"), "Coluna das contagens:", choices = NULL),
              helpText("Cada linha da base é uma combinação de grupo e categoria, com a sua contagem.")
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'manual'", ns("fonte")),
              textInput(ns("man_grupos"), "Nome dos grupos (linhas):", placeholder = "ex.: Local de venda"),
              textInput(ns("man_resposta"), "Nome da resposta (colunas):", placeholder = "ex.: Situação"),
              fluidRow(
                column(6, numericInput(ns("man_nrow"), "Grupos:", value = 2, min = 2, max = 10, step = 1)),
                column(6, numericInput(ns("man_ncol"), "Categorias:", value = 2, min = 2, max = 10, step = 1))
              ),
              helpText("Digite as contagens de cada célula, sem os totais."),
              uiOutput(ns("grade"))
            ),
            selectInput(ns("evento"), "Categoria em destaque:",
                        choices = c("Nenhuma: mostrar todas" = ""), selectize = FALSE),
            helpText("Com uma categoria em destaque (fraude, infectado), o texto e a figura",
                     "falam da proporção dela em cada grupo. O teste é o mesmo."),
            selectInput(ns("teste"), "Teste:",
                        choices = c("Automático, pela regra de Cochran" = "auto",
                                    "Qui-quadrado de Pearson" = "qui_quadrado",
                                    "Exato de Fisher" = "exato",
                                    "p por Monte Carlo" = "monte_carlo"),
                        selected = "auto"),
            textInput(ns("rotulo_resposta"), "Rótulo da resposta (opcional):", placeholder = "ex.: Situação da amostra"),
            textInput(ns("rotulo_grupos"), "Rótulo dos grupos (opcional):", placeholder = "ex.: Local de venda"),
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
        nav_panel(title = "Proporções", icon = icon("chart-bar"),
          card_body(plotOutput(ns("grafico"), height = "450px"))),
        nav_panel(title = "Células", icon = icon("table-cells"),
          card_body(uiOutput(ns("celulas_ui")))),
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
            tags$li("O teste diz se a proporção das categorias muda de um grupo para outro."),
            tags$li("A regra de Cochran confere as frequências esperadas: no máximo 20% abaixo de 5 e nenhuma abaixo de 1. Se falhar, o p do qui-quadrado não é confiável, e o automático usa o teste exato."),
            tags$li("O intervalo de cada proporção mostra o quanto ela ainda pode variar. Grupos pequenos têm intervalos largos."),
            tags$li("O V de Cramér mede a força da associação, de 0 (nenhuma) a 1."),
            tags$li("Em Células, o resíduo ajustado aponta onde a associação está."),
            tags$li("Cada observação entra uma vez só. Para pares (antes e depois), use o McNemar."))
        )
      )
    )
  )
}

mod_qui_quadrado_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    fonte <- reactive(input$fonte %||% "vars")

    # As variáveis da base. Uma contingência feita em Preparar Bases
    # Derivadas traz os nomes das colunas consigo e já entra como contada.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      categoricas <- names(df)[vapply(df, function(x)
        !is.numeric(x) || length(unique(x[!is.na(x)])) < 15L, logical(1))]
      if (length(categoricas) < 2L) categoricas <- names(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      meta <- attr(df, "trilha_contingencia", exact = TRUE)
      manter <- function(atual, escolhas, padrao) if (!is.null(atual) && is.element(atual, escolhas)) atual else padrao
      resposta <- meta$var_col %||% manter(isolate(input$resposta), categoricas, categoricas[1])
      outras <- setdiff(categoricas, resposta)
      grupos <- meta$var_row %||% manter(isolate(input$grupos), outras, outras[1])
      contagens <- c(intersect(c("n", "contagem", "frequencia", "Freq"), numericas), numericas)
      updateSelectInput(session, "resposta", choices = categoricas, selected = resposta)
      updateSelectInput(session, "grupos", choices = categoricas, selected = grupos)
      updateSelectInput(session, "frequencia", choices = numericas,
                        selected = meta$freq %||% manter(isolate(input$frequencia), numericas, contagens[1]))
      if (!is.null(meta)) updateRadioButtons(session, "fonte", selected = "tidy")
    })

    # A grade da tabela digitada. Mudar o número de linhas ou de colunas
    # guarda o que já foi escrito.
    dimensao <- function(x) max(2L, min(10L, as.integer(if (is.null(x) || is.na(x)) 2 else x)))
    output$grade <- renderUI({
      nr <- dimensao(input$man_nrow); nc <- dimensao(input$man_ncol)
      valor <- function(id, padrao) isolate(input[[id]]) %||% padrao
      celula <- function(conteudo, largura) div(
        style = sprintf("display:inline-block; width:%dpx; margin:2px; vertical-align:top;", largura), conteudo)
      div(style = "overflow-x:auto; white-space:nowrap;",
        div(celula(div(style = "font-weight:600; font-size:0.8rem;", "Grupo \\ Categoria"), 110),
            lapply(seq_len(nc), function(j) celula(
              textInput(ns(paste0("collab_", j)), NULL, value = valor(paste0("collab_", j), ""),
                        placeholder = paste("Categoria", j)), 84))),
        lapply(seq_len(nr), function(i) div(
          celula(textInput(ns(paste0("rowlab_", i)), NULL, value = valor(paste0("rowlab_", i), ""),
                           placeholder = paste("Grupo", i)), 110),
          lapply(seq_len(nc), function(j) {
            id <- paste0("cell_", i, "_", j)
            celula(numericInput(ns(id), NULL, value = valor(id, 0), min = 0, step = 1), 84)
          }))))
    })
    digitada <- reactive({
      nr <- dimensao(input$man_nrow); nc <- dimensao(input$man_ncol)
      nomes <- function(prefixo, n, padrao) vapply(seq_len(n), function(i) {
        x <- trimws(input[[paste0(prefixo, i)]] %||% "")
        if (nzchar(x)) x else paste(padrao, i)
      }, character(1))
      linhas <- nomes("rowlab_", nr, "Grupo"); colunas <- nomes("collab_", nc, "Categoria")
      validate(need(!anyDuplicated(linhas) && !anyDuplicated(colunas),
                    "Dois grupos ou duas categorias têm o mesmo nome. Dê um nome a cada um."))
      m <- matrix(0, nr, nc, dimnames = list(linhas, colunas))
      for (i in seq_len(nr)) for (j in seq_len(nc)) {
        x <- input[[paste0("cell_", i, "_", j)]]
        m[i, j] <- if (is.null(x) || is.na(x)) 0 else as.numeric(x)
      }
      qui_tabela_digitada(m, input$man_grupos %||% "", input$man_resposta %||% "")
    })

    # A base da análise: a da tela ou a tabela digitada.
    base_analise <- reactive({
      if (identical(fonte(), "manual")) digitada() else { req(data_rv()); data_rv() }
    })

    # A categoria em destaque: uma das categorias da resposta. Com duas, a
    # tela sugere a segunda, à vista, para o pesquisador conferir.
    categorias <- reactive({
      df <- base_analise()
      coluna <- if (identical(fonte(), "manual")) names(df)[2] else input$resposta
      req(coluna, is.element(coluna, names(df)))
      levels(droplevels(as.factor(df[[coluna]])))
    })
    observeEvent(categorias(), {
      opcoes <- categorias()
      if (length(opcoes) > 30L) opcoes <- character()
      atual <- isolate(input$evento)
      escolhida <- if (!is.null(atual) && is.element(atual, opcoes)) atual else
        if (length(opcoes) == 2L) opcoes[2] else ""
      updateSelectInput(session, "evento", choices = c("Nenhuma: mostrar todas" = "", opcoes),
                        selected = escolhida)
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      manual <- identical(fonte(), "manual")
      if (manual) {
        base <- digitada()
        colunas <- names(base)
      } else {
        colunas <- c(input$grupos %||% "", input$resposta %||% "",
                     if (identical(fonte(), "tidy")) input$frequencia %||% "" else "")
      }
      rotulo <- function(escrito, digitado) {
        x <- trimws(escrito %||% "")
        if (nzchar(x) || !manual) x else trimws(digitado %||% "")
      }
      c(list(resposta = colunas[2], grupos = colunas[1], frequencia = colunas[3],
             evento = input$evento %||% "", teste = input$teste %||% "auto",
             rotulo_resposta = rotulo(input$rotulo_resposta, input$man_resposta),
             rotulo_grupos = rotulo(input$rotulo_grupos, input$man_grupos),
             titulo_grafico = trimws(input$titulo_grafico %||% ""),
             nivel_confianca = 0.95, fonte = fonte()),
        if (manual) list(tabela_digitada = base))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$grupos))
      list(revisao_dados = if (identical(p$fonte, "manual")) 0L else as.integer(revisao_execucao()),
           parametros = p)
    })

    calcular_resultado <- function() {
      df <- base_analise(); p <- parametros(); req(df)
      problema <- qui_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(proporcoes_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r$base <- df
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "O qui-quadrado", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "proporcoes", "efeito", "residuos")], use.names = FALSE)
      efeito <- r$efeito
      cochran <- resultado$pressupostos
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (comparar_proporcoes()).",
                    r$versao_clara, resultado$teste$teste)),
        if (identical(r$parametros$teste, "auto")) div(
          class = "alert alert-info py-2 small", icon("circle-info"),
          switch(r$parametros$teste_usado,
            qui_quadrado = " Pela regra de Cochran, as frequências esperadas bastam: a tela usou o qui-quadrado de Pearson.",
            exato = " Pela regra de Cochran, as frequências esperadas são pequenas: a tela usou o teste exato de Fisher.",
            monte_carlo = " Pela regra de Cochran, as frequências esperadas são pequenas, e a tabela é grande para o teste exato: o p veio de um sorteio (Monte Carlo).")),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (nzchar(textos$alerta)) div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Teste"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_teste)),
        clara_tela_titulo("Tabela de contingência"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_tabela)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 3),
          IC = paste(clara::formatar_numero(efeito$ic_inf, 3), "a", clara::formatar_numero(efeito$ic_sup, 3)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        hr(),
        clara_tela_titulo("Pressupostos"),
        clara_tela_tabela(data.frame(
          Verificação = cochran$teste,
          `Menor esperada` = clara::formatar_numero(cochran$estatistica),
          `Células abaixo de 5` = paste0(clara::formatar_numero(100 * cochran$abaixo_de_5, 0), "%"),
          Leitura = cochran$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      proporcoes_clara_figura(r)
    })

    output$celulas_ui <- renderUI({
      r <- resultado_rv(); req(r)
      nomes <- r$resultado$nomes
      celulas <- r$resultado$celulas
      tabela <- data.frame(
        as.character(celulas[[nomes$grupos]]), as.character(celulas[[nomes$resposta]]),
        as.character(celulas$observadas), clara::formatar_numero(celulas$esperadas),
        clara::formatar_numero(celulas$residuo_ajustado), celulas$leitura)
      names(tabela) <- c(nomes$rotulo_grupos, nomes$rotulo_resposta, "Observada", "Esperada",
                         "Resíduo ajustado", "Leitura")
      tagList(
        clara_tela_titulo("Observadas, esperadas e resíduos de cada célula"),
        clara_tela_tabela(tabela),
        div(class = "small text-muted mt-2",
            "A esperada é a contagem que a célula teria se a resposta não dependesse dos grupos.",
            "Resíduo acima de 1,96, sem o sinal: a célula se afasta do esperado."))
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de comparar_proporcoes().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "qui_quadrado", parametros = r$parametros)
      paste(c(
        "# O qui-quadrado em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_proporcoes_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_proporcoes_clara_figura(item, "script"),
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

    # A execução que vai para o Projeto R. var_row, var_col, tabela e yates
    # servem ao projeto com várias análises, que ainda usa
    # trilha_qui_quadrado().
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      p <- r$parametros
      resultado <- r$resultado
      nomes <- resultado$nomes
      tabela <- resultado$tabela
      tabela <- matrix(as.numeric(tabela), nrow(tabela), ncol(tabela),
                       dimnames = unname(dimnames(tabela)))
      list(
        analise_id = "np_qui_quadrado",
        tipo = "qui_quadrado",
        titulo = paste("Qui-quadrado:", nomes$rotulo_resposta, "por", nomes$rotulo_grupos),
        parametros = c(p, list(var_row = nomes$grupos, var_col = nomes$resposta,
                               tabela = tabela, yates = FALSE)),
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          estatistica = unname(resultado$teste$estatistica),
          graus_liberdade = unname(as.numeric(resultado$teste$gl)),
          p_valor = unname(resultado$teste$p),
          n = as.integer(resultado$amostra$n),
          dimensoes_tabela = dim(tabela)
        ),
        codigo_r = codigo(),
        base_contexto_override = if (identical(p$fonte, "manual")) list(
          base_id = "entrada_manual", base_objeto = "tabela_digitada",
          nome_amigavel = "Tabela digitada", base_tipo = "entrada_manual", derivada = FALSE)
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
