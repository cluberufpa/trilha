# Módulo: análise de componentes principais (PCA), pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda a PCA como o projeto vai rodar: monta o texto da chamada de
# explorar_semelhancas() com a mesma função do exportador
# (exportacao_pca_clara_chamada()) e o avalia com a base da tela. No
# "Automático", a tela lê o número de componentes da análise paralela (no
# mínimo 1) e escreve esse número na chamada; a escolha fica em
# componentes_usadas. Um grupo só colore os pontos do mapa. As decisões estão
# em docs/PCA.md.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A PCA da ClaRa com a base da tela: a chamada, o resultado e as frases. No
# automático, uma primeira rodada diz quantas componentes a análise paralela
# mantém. Não há teste: o tamanho de efeito fica de fora.
pca_clara_rodar <- function(df, parametros) {
  rodar <- function(p) clara_tela_rodar(
    exportacao_pca_clara_chamada(list(tipo = "pca", parametros = p), "tela"), df, p, efeito = FALSE)
  if (!is.null(parametros$componentes_usadas)) return(rodar(parametros))
  if (!identical(parametros$retencao, "automatica")) {
    parametros$componentes_usadas <- as.integer(parametros$componentes)
    return(rodar(parametros))
  }
  parametros$componentes_usadas <- 1L
  r <- rodar(parametros)
  mantidas <- max(1L, as.integer(r$resultado$retencao$componentes[1]))
  if (mantidas == 1L) return(r)
  parametros$componentes_usadas <- mantidas
  rodar(parametros)
}

# As figuras: o mapa, que é a principal, e a variação explicada.
pca_clara_figura <- function(r) {
  clara_tela_figura(exportacao_pca_clara_figura(list(tipo = "pca", parametros = r$parametros), "tela"),
                    r$resultado)
}

# As colunas que a tela oferece: nas variáveis, as numéricas; no grupo, as de
# poucas categorias.
pca_colunas <- function(df, papel = c("variaveis", "grupo")) {
  papel <- match.arg(papel)
  serve <- vapply(df, function(x) {
    if (inherits(x, c("Date", "POSIXt")) || is.list(x)) return(FALSE)
    if (papel == "variaveis") return(is.numeric(x))
    distintos <- length(unique(x[!is.na(x)]))
    distintos >= 2L && distintos <= 12L
  }, logical(1))
  names(df)[serve]
}

# As que já vêm marcadas: todas as numéricas, menos as que parecem código,
# contagem de unidades ou data.
pca_colunas_padrao <- function(colunas) {
  codigos <- grepl("^(id|ano|mes|dia|data|n|indice|codigo)(_|$)", tolower(colunas))
  if (sum(!codigos) >= 3L) colunas[!codigos] else colunas
}

# Os nomes escritos na caixa, um por linha: "massa_g = Massa (g)".
pca_ler_rotulos <- function(texto) {
  linhas <- trimws(strsplit(texto %||% "", "\n", fixed = TRUE)[[1]])
  linhas <- linhas[grepl("=", linhas, fixed = TRUE)]
  nomes <- trimws(sub("=.*$", "", linhas))
  valores <- trimws(sub("^[^=]*=", "", linhas))
  as.list(stats::setNames(valores, nomes))[nzchar(nomes) & nzchar(valores)]
}

# O que impede a PCA antes de chamar a ClaRa, numa frase; NULL se nada. As
# outras conferências são da própria ClaRa, que explica cada uma.
pca_validar <- function(df, p) {
  if (length(p$variaveis) < 3L) return(paste(
    "Escolha três variáveis ou mais. Com duas, a correlação responde à mesma pergunta."))
  if (!all(is.element(c(p$variaveis, p$grupo[nzchar(p$grupo)]), names(df)))) return("Selecione variáveis da base.")
  estranhos <- setdiff(names(p$rotulos), names(df))
  if (length(estranhos)) return(paste0(
    "Nos nomes das variáveis, ", estranhos[1], " não é uma coluna da base. Escreva coluna = Nome, um por linha."))
  maximo <- length(p$variaveis)
  if (identical(p$retencao, "numero") &&
      (length(p$componentes) != 1L || is.na(p$componentes) || p$componentes < 1 || p$componentes > maximo)) return(
    sprintf("O número de componentes vai de 1 a %d, o de variáveis.", maximo))
  if (p$eixos[1] == p$eixos[2]) return("Escolha duas componentes diferentes para o mapa.")
  if (max(p$eixos) > maximo) return(sprintf("Com %d variáveis, o mapa vai até a CP%d.", maximo, maximo))
  NULL
}

mod_pca_ui <- function(id) {
  ns <- NS(id)
  componentes <- stats::setNames(1:6, paste0("CP", 1:6))
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste(
        "grid-template-columns: 3fr 6fr 2.5fr !important;",
        "align-items:start !important;"
      ),

      # Coluna 1: as variáveis, as duas escolhas e o mapa.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — PCA"),
          card_body(
            style = "padding: 12px 15px;",
            div(style = "max-height: 260px; overflow-y: auto;",
                checkboxGroupInput(ns("variaveis"), "Variáveis (três ou mais):", choices = NULL)),
            div(class = "d-flex gap-2 mb-2",
                actionButton(ns("marcar_todas"), "Marcar todas", class = "btn-outline-secondary btn-sm"),
                actionButton(ns("desmarcar"), "Desmarcar", class = "btn-outline-secondary btn-sm")),
            radioButtons(ns("padronizar"), "Peso das variáveis:",
                         choices = c("O mesmo para todas (padronizar)" = "sim",
                                     "Mais para a que varia mais" = "nao")),
            helpText("Com unidades diferentes, padronize."),
            radioButtons(ns("retencao"), "Componentes a ler:",
                         choices = c("Automático, pela análise paralela" = "automatica",
                                     "Eu escolho" = "numero")),
            conditionalPanel(
              condition = "input.retencao == 'numero'", ns = ns,
              numericInput(ns("componentes"), "Quantas:", value = 2, min = 1, step = 1)),
            hr(),
            selectInput(ns("grupo"), "Colorir os pontos por (opcional):", choices = c("(nenhum)" = "")),
            helpText("O grupo não entra na conta: só dá cor aos pontos."),
            layout_columns(
              col_widths = c(6, 6), style = "gap: 10px;",
              selectInput(ns("eixo_x"), "Eixo horizontal:", choices = componentes, selected = 1),
              selectInput(ns("eixo_y"), "Eixo vertical:", choices = componentes, selected = 2)),
            numericInput(ns("setas"), "Setas no mapa (variáveis):", value = 10, min = 0, step = 1),
            textAreaInput(ns("rotulos"), "Nomes das variáveis (opcional, um por linha):", rows = 3,
                          placeholder = "comprimento_mm = Comprimento"),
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
        nav_panel(title = "Mapa", icon = icon("diagram-project"),
          card_body(plotOutput(ns("mapa"), height = "560px"))),
        nav_panel(title = "Variação explicada", icon = icon("chart-column"),
          card_body(plotOutput(ns("variancia"), height = "430px"), uiOutput(ns("variancia_ui")))),
        nav_panel(title = "O que conferir", icon = icon("list-check"),
          card_body(uiOutput(ns("conferir_ui")))),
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
            tags$li("No mapa, pontos próximos são observações com valores parecidos."),
            tags$li("A seta aponta para onde a variável cresce. Setas próximas andam juntas; opostas, uma sobe quando a outra desce."),
            tags$li("A seta curta é de uma variável mal representada naquele plano. Veja a Representação, na tabela."),
            tags$li("Se todas as medidas crescem com a CP1, ela é o tamanho. A forma está nas seguintes, mesmo pequenas."),
            tags$li("Grupos separados no mapa são uma pista, e não um teste.")),
          hr(),
          strong("Quando a PCA não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Saber se os grupos diferem: use a comparação de médias ou medianas."),
            tags$li("Prever uma resposta: use a regressão."),
            tags$li("Só duas variáveis: a correlação basta."),
            tags$li("Contagens de muitas espécies, com muitos zeros: a PCA lê o zero duplo como semelhança. Use a PCoA ou o NMDS, com a distância de Bray-Curtis."),
            tags$li("Variáveis sem correlação entre si: não há o que resumir."))
        )
      )
    )
  )
}

mod_pca_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      variaveis <- pca_colunas(df, "variaveis")
      grupos <- pca_colunas(df, "grupo")
      atuais <- intersect(isolate(input$variaveis), variaveis)
      if (length(atuais) < 3L) atuais <- pca_colunas_padrao(variaveis)
      updateCheckboxGroupInput(session, "variaveis", choices = variaveis, selected = atuais)
      grupo <- isolate(input$grupo) %||% ""
      updateSelectInput(session, "grupo", choices = c("(nenhum)" = "", stats::setNames(grupos, grupos)),
                        selected = if (is.element(grupo, grupos)) grupo else "")
      # Um nome escrito para uma coluna que saiu travaria a análise.
      escritos <- pca_ler_rotulos(isolate(input$rotulos))
      if (length(setdiff(names(escritos), names(df)))) updateTextAreaInput(session, "rotulos", value = "")
    })
    observeEvent(input$marcar_todas, {
      req(data_rv())
      updateCheckboxGroupInput(session, "variaveis", selected = pca_colunas(data_rv(), "variaveis"))
    })
    observeEvent(input$desmarcar, updateCheckboxGroupInput(session, "variaveis", selected = character()))

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      retencao <- input$retencao %||% "automatica"
      list(variaveis = as.character(input$variaveis %||% character()),
           padronizar = !identical(input$padronizar, "nao"),
           retencao = retencao,
           componentes = if (identical(retencao, "numero")) suppressWarnings(as.integer(input$componentes %||% NA)),
           grupo = as.character(input$grupo %||% ""),
           eixos = as.integer(c(input$eixo_x %||% 1L, input$eixo_y %||% 2L)),
           setas = max(0L, suppressWarnings(as.integer(input$setas %||% 10L)), na.rm = TRUE),
           rotulos = pca_ler_rotulos(input$rotulos),
           titulo_grafico = trimws(input$titulo_grafico %||% ""))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(length(p$variaveis) > 0L)
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- pca_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(pca_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      # Com poucas linhas há menos componentes que variáveis.
      ultima <- nrow(r$resultado$variancia)
      validate(need(max(p$eixos) <= ultima, sprintf("Esta base tem %d componentes: o mapa vai até a CP%d.",
                                                    ultima, ultima)))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A PCA", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      alerta <- textos$alerta[nzchar(textos$alerta)]
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: explorar_semelhancas().", r$versao_clara)),
        if (identical(r$parametros$retencao, "automatica"))
          div(class = "alert alert-info py-2 small",
              sprintf("Automático: a análise paralela manteve %d %s. No resultado: %s. O número vai escrito no projeto.",
                      as.integer(r$resultado$retencao$componentes[1]), if (r$resultado$retencao$componentes[1] == 1L) "componente" else "componentes",
                      if (r$parametros$componentes_usadas == 1L) "a CP1" else
                        paste0("CP1 a CP", r$parametros$componentes_usadas))),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(c(textos$amostra, textos$variancia, textos$cargas))),
        lapply(alerta, function(a) div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo("Cargas: a correlação de cada variável com as componentes"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza",
                                                            nota = textos$nota_tabela))),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites))
      )
    })

    output$mapa <- renderPlot({
      r <- resultado_rv(); req(r)
      pca_clara_figura(r)
    })

    output$variancia <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_proporcoes(r$resultado)
    })
    output$variancia_ui <- renderUI({
      r <- resultado_rv(); req(r)
      div(class = "alert alert-secondary small", clara_frases_html(unclass(r$textos)$retencao))
    })

    # As conferências da ClaRa e a PCA com e sem padronizar, lado a lado.
    output$conferir_ui <- renderUI({
      r <- resultado_rv(); req(r)
      v <- r$resultado$verificacoes
      variaveis <- r$resultado$variaveis
      faltam <- variaveis[variaveis$faltantes > 0, ]
      numero <- function(x, casas) ifelse(is.na(x), "–", clara::formatar_numero(x, casas))
      tagList(
        clara_tela_titulo("Antes de ler o mapa"),
        clara_tela_tabela(data.frame(
          `Verificação` = v$verificacao,
          Valor = ifelse(!is.na(v$valor) & v$valor == round(v$valor), numero(v$valor, 0), numero(v$valor, 2)),
          Leitura = v$leitura, check.names = FALSE)),
        if (nrow(faltam)) tagList(
          clara_tela_titulo("Valores que faltam"),
          div(class = "small mb-2", "A linha sem uma das variáveis sai da PCA. Nada é estimado no lugar do que falta: ",
              "se uma coluna tira muitas linhas, avalie deixá-la de fora."),
          clara_tela_tabela(data.frame(`Variável` = unname(r$resultado$nomes$rotulos[as.character(faltam$variavel)]),
                                       Faltantes = as.integer(faltam$faltantes), check.names = FALSE))),
        clara_tela_titulo("Com e sem padronizar"),
        div(class = "alert alert-secondary small", clara_frases_html(unclass(r$textos)$caminhos))
      )
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de explorar_semelhancas().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "pca", parametros = r$parametros)
      paste(c(
        "# A PCA em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_pca_clara_chamada(item, "script"),
        "",
        "resultado",
        "",
        "resultado |>",
        exportacao_pca_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de explorar_semelhancas() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, data_rv())
      ), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R, com o número de componentes que a
    # tela leu em componentes_usadas.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      variancia <- 100 * r$resultado$variancia$proporcao
      list(
        analise_id = "pca",
        tipo = "pca",
        titulo = sprintf("PCA de %d variáveis", length(r$parametros$variaveis)),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          n = as.integer(r$resultado$amostra$usadas),
          n_excluidos = as.integer(r$resultado$amostra$excluidas),
          componentes = r$parametros$componentes_usadas,
          variancia_pc1 = variancia[1],
          variancia_pc2 = variancia[2]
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
