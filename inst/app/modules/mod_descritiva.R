# Módulo: estatística descritiva e tabelas de frequência, pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a descrição como o projeto vai rodar: monta o texto da chamada
# de descrever_variaveis() com a mesma função do exportador
# (exportacao_descricao_clara_chamada()) e o avalia com a base da tela. A
# medida (média, mediana ou frequências) é do pesquisador; a ClaRa avisa
# quando a média não resume bem, mas não troca. "Conhecer as Variáveis" segue
# como a exploração livre; aqui sai a tabela do relatório.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A descrição da ClaRa com a base da tela: a chamada, o resultado e as frases.
# Não há teste: o tamanho de efeito fica de fora.
descricao_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "estatistica_descritiva", parametros = parametros)
  clara_tela_rodar(exportacao_descricao_clara_chamada(item, "tela"), df, parametros,
                   efeito = FALSE, casas = as.integer(parametros$casas %||% 2L))
}

# A figura principal: a mesma do roteiro, boxplot nas medidas e barras nas
# frequências.
descricao_clara_figura <- function(r) {
  item <- list(tipo = "estatistica_descritiva", parametros = r$parametros)
  clara_tela_figura(exportacao_descricao_clara_figura(item, "tela"), r$resultado)
}

# As colunas que a tela oferece: nas medidas, as numéricas; nas frequências,
# também as categorias. Uma coluna de texto com muitos valores (um código)
# não serve a uma tabela, e datas ficam para as telas de gráfico.
descricao_colunas <- function(df, papel = c("medidas", "frequencias", "grupos")) {
  papel <- match.arg(papel)
  serve <- vapply(df, function(x) {
    if (inherits(x, c("Date", "POSIXt")) || is.list(x)) return(FALSE)
    if (papel == "medidas") return(is.numeric(x))
    distintos <- length(unique(x[!is.na(x)]))
    if (is.numeric(x)) papel == "frequencias" || distintos <= 12L else distintos <= 50L
  }, logical(1))
  names(df)[serve]
}

# O que impede a descrição antes de chamar a ClaRa, numa frase; NULL se nada.
# As outras conferências são da própria ClaRa, que explica cada uma.
descricao_validar <- function(df, p) {
  colunas <- c(p$variaveis, p$grupos)
  if (!length(p$variaveis)) return("Escolha pelo menos uma variável para descrever.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  repetidas <- intersect(p$variaveis, p$grupos)
  if (length(repetidas)) return(paste0(
    "A coluna ", repetidas[1], " está nas variáveis e nos grupos. Deixe-a num lugar só."))
  if (!identical(p$medida, "frequencias")) return(NULL)
  amplitude <- p$amplitude_classe
  muitas <- p$variaveis[vapply(df[p$variaveis], function(x)
    is.numeric(x) && length(unique(x[!is.na(x)])) > 20L, logical(1))]
  if (length(p$variaveis) > 1L && (length(muitas) || !is.na(amplitude))) return(paste(
    "Uma medida numérica em classes é descrita sozinha: deixe só ela em Variáveis."))
  if (length(muitas) && is.na(amplitude)) return(paste0(
    muitas[1], " tem muitos valores diferentes. Escreva a amplitude das classes, como 5."))
  if (!is.na(amplitude) && !is.numeric(df[[p$variaveis]])) return(
    "A amplitude das classes serve a uma variável numérica. Apague-a para contar as categorias.")
  NULL
}

# O campo do rótulo de uma coluna. O nome da coluna vira números, para que
# acentos e espaços não quebrem o identificador; o rótulo fica com a coluna
# dele, mesmo que a escolha mude.
descricao_id_rotulo <- function(coluna) paste0("rotulo_", paste(utf8ToInt(enc2utf8(coluna)), collapse = "_"))

mod_descritiva_ui <- function(id) {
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

      # Coluna 1: o resumo, as variáveis, os grupos e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Descritiva e frequências"),
          card_body(
            style = "padding: 12px 15px;",
            radioButtons(ns("medida"), "Resumo:",
                         choices = c("Média e desvio padrão" = "media",
                                     "Mediana e quartis" = "mediana",
                                     "Tabela de frequências" = "frequencias"),
                         selected = "media"),
            helpText("Medidas assimétricas, como contagens de parasitos, pedem a mediana."),
            selectizeInput(ns("variaveis"), "Variáveis:", choices = NULL, multiple = TRUE,
                           options = list(plugins = list("remove_button"))),
            selectizeInput(ns("grupos"), "Grupos (opcional, até dois):", choices = NULL, multiple = TRUE,
                           options = list(maxItems = 2, plugins = list("remove_button"))),
            conditionalPanel(
              condition = "input.medida == 'frequencias'", ns = ns,
              numericInput(ns("amplitude"), "Amplitude das classes:", value = NA, min = 0),
              helpText("Só para uma medida numérica: 5 dá as classes 20 a 25, 25 a 30..."),
              conditionalPanel(
                condition = "!input.grupos || input.grupos.length == 0", ns = ns,
                checkboxInput(ns("acumulada"), "Frequência acumulada", value = FALSE))
            ),
            uiOutput(ns("rotulos_ui")),
            conditionalPanel(
              condition = "input.medida != 'frequencias'", ns = ns,
              selectInput(ns("casas"), "Casas decimais:", choices = 0:4, selected = 2)),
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
        nav_panel(title = "Gráfico", icon = icon("chart-simple"),
          card_body(plotOutput(ns("grafico"), height = "auto"))),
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
            tags$li("Comece pelo n: um resumo tirado de poucas observações oscila muito."),
            tags$li("O desvio padrão diz quanto os valores se espalham em torno da média; o CV o compara com o tamanho dela."),
            tags$li("Metade dos valores fica entre Q1 e Q3. Se a média se afasta da mediana, a medida é assimétrica."),
            tags$li("Nas frequências por grupo, as porcentagens somam 100% dentro de cada grupo."),
            tags$li("A descritiva não testa nada. Para comparar os grupos, use as telas de comparação de médias, medianas ou proporções."))
        )
      )
    )
  )
}

mod_descritiva_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas oferecidas mudam com a base e com o resumo. A troca mantém
    # as escolhas que ainda servem.
    observeEvent(list(data_rv(), input$medida), {
      df <- data_rv(); req(df)
      frequencias <- identical(input$medida, "frequencias")
      variaveis <- descricao_colunas(df, if (frequencias) "frequencias" else "medidas")
      grupos <- descricao_colunas(df, "grupos")
      atuais <- intersect(isolate(input$variaveis), variaveis)
      categorias <- variaveis[!vapply(df[variaveis], is.numeric, logical(1))]
      if (!length(atuais)) atuais <- c(if (frequencias) categorias, variaveis)[1]
      updateSelectizeInput(session, "variaveis", choices = variaveis,
                           selected = atuais[!is.na(atuais)])
      updateSelectizeInput(session, "grupos", choices = grupos,
                           selected = setdiff(intersect(isolate(input$grupos), grupos), atuais))
    })

    # Um campo de rótulo por coluna escolhida.
    output$rotulos_ui <- renderUI({
      colunas <- unique(c(input$variaveis, input$grupos))
      req(length(colunas))
      tagList(lapply(colunas, function(coluna) {
        campo <- descricao_id_rotulo(coluna)
        textInput(session$ns(campo), sprintf("Rótulo de %s (opcional):", coluna),
                  value = isolate(input[[campo]]) %||% "", placeholder = "ex.: Massa (g)")
      }))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      variaveis <- as.character(input$variaveis %||% character())
      grupos <- as.character(input$grupos %||% character())
      medida <- input$medida %||% "media"
      frequencias <- identical(medida, "frequencias")
      colunas <- unique(c(variaveis, grupos))
      rotulos <- lapply(colunas, function(coluna) trimws(input[[descricao_id_rotulo(coluna)]] %||% ""))
      amplitude <- suppressWarnings(as.numeric(input$amplitude %||% NA))
      list(variaveis = variaveis, grupos = grupos, medida = medida,
           amplitude_classe = if (frequencias) amplitude else NA_real_,
           acumulada = frequencias && !length(grupos) && isTRUE(input$acumulada),
           rotulos = stats::setNames(rotulos, colunas),
           casas = as.integer(input$casas %||% 2L),
           titulo_grafico = trimws(input$titulo_grafico %||% ""))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(length(p$variaveis) > 0L)
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- descricao_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(descricao_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A descrição", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      alerta <- textos$alerta[nzchar(textos$alerta)]
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: descrever_variaveis().", r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(c(textos$amostra, textos$descricao))),
        lapply(alerta, function(a) div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo(if (identical(r$parametros$medida, "frequencias")) "Tabela de frequências" else
          "Resumo das variáveis"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, casas = r$parametros$casas,
                                                            tema = "cinza", nota = textos$nota_tabela)))
      )
    })

    # Com muitas categorias ou vários painéis, a figura cresce.
    altura <- function() {
      r <- tryCatch(resultado_rv(), error = function(e) NULL)
      if (is.null(r)) return(450)
      nomes <- r$resultado$nomes
      paineis <- length(nomes$variaveis)
      if (!identical(nomes$medida, "frequencias")) return(if (paineis > 3L) 260 * ceiling(paineis / 2) else 450)
      if (!is.null(nomes$amplitude_classe)) return(450)
      f <- r$resultado$frequencias
      linhas <- nrow(unique(f[c("variavel", "categoria")]))
      if (length(nomes$colunas_de_grupo) == 2L) linhas <- linhas * length(unique(f[[nomes$colunas_de_grupo[1]]]))
      min(max(450, 26 * linhas + 120), 1600)
    }
    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      descricao_clara_figura(r)
    }, height = altura)

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de descrever_variaveis().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "estatistica_descritiva", parametros = r$parametros)
      paste(c(
        "# A descrição em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_descricao_clara_chamada(item, "script"),
        "",
        "resultado",
        "",
        "resultado |>",
        exportacao_descricao_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        sprintf("  escrever_resultados(casas = %d)", r$parametros$casas),
        "",
        "# ---- O R comum por trás de descrever_variaveis() ----",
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
      list(
        analise_id = "estatistica_descritiva",
        tipo = "estatistica_descritiva",
        titulo = paste0(if (identical(p$medida, "frequencias")) "Frequências de " else "Descrição de ",
                        exportacao_clara_lista(p$variaveis),
                        if (length(p$grupos)) paste(" por", exportacao_clara_lista(p$grupos))),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "console"),
        resultado_resumo = list(
          n = as.integer(r$resultado$amostra$usadas),
          excluidas = as.integer(r$resultado$amostra$excluidas),
          variaveis = length(p$variaveis)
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
