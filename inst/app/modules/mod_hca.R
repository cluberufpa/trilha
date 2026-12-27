# Módulo: agrupamento hierárquico, pela ClaRa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A tela roda o agrupamento como o projeto vai rodar: monta o texto da chamada
# de explorar_semelhancas(metodo = "hierarquico") com a mesma função do
# exportador (exportacao_hca_clara_chamada()) e o avalia com a base da tela.
# No "Automático", a tela lê o número de grupos que a silhueta sugere, em
# $sugestao, e o escreve na chamada; 1 quer dizer não cortar a árvore. A
# escolha fica em numero_grupos_usado. O grupo conhecido, como a espécie, só é
# comparado com os grupos formados. As decisões estão em docs/AGRUPAMENTOS.md.
#
# pca_colunas(), pca_colunas_padrao() e pca_ler_rotulos() vêm de mod_pca.R,
# que o app.R carrega antes: as duas telas oferecem as mesmas colunas.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# O agrupamento da ClaRa com a base da tela: a chamada, o resultado e as
# frases. No automático, a primeira rodada, sem corte, diz quantos grupos a
# silhueta sugere. Não há teste: o tamanho de efeito fica de fora.
hca_clara_rodar <- function(df, parametros) {
  rodar <- function(p) clara_tela_rodar(
    exportacao_hca_clara_chamada(list(tipo = "hca", parametros = p), "tela"), df, p, efeito = FALSE)
  if (!is.null(parametros$numero_grupos_usado)) return(rodar(parametros))
  if (!identical(parametros$corte, "automatico")) {
    parametros$numero_grupos_usado <- as.integer(parametros$numero_grupos)
    return(rodar(parametros))
  }
  parametros$numero_grupos_usado <- 1L
  r <- rodar(parametros)
  sugerido <- as.integer(r$resultado$sugestao$numero_grupos)
  if (sugerido == 1L) return(r)
  parametros$numero_grupos_usado <- sugerido
  rodar(parametros)
}

# A figura principal: o dendrograma.
hca_clara_figura <- function(r) {
  clara_tela_figura(exportacao_hca_clara_figura(list(tipo = "hca", parametros = r$parametros), "tela"),
                    r$resultado)
}

# As colunas que servem para dar nome às pontas: texto ou categoria, e as
# numéricas sem repetição, como o número do tanque.
hca_colunas_nome <- function(df) {
  serve <- vapply(df, function(x) {
    if (is.list(x)) return(FALSE)
    is.character(x) || is.factor(x) || (is.numeric(x) && !anyNA(x) && !anyDuplicated(x) && all(x == round(x)))
  }, logical(1))
  names(df)[serve]
}

# O que impede o agrupamento antes de chamar a ClaRa, numa frase; NULL se
# nada. As outras conferências são da própria ClaRa, que explica cada uma.
hca_validar <- function(df, p) {
  if (length(p$variaveis) < 2L) return("Escolha duas variáveis ou mais.")
  papeis <- c(p$grupo, p$nomes)
  if (!all(is.element(c(p$variaveis, papeis[nzchar(papeis)]), names(df)))) return("Selecione variáveis da base.")
  if (is.element(p$grupo, p$variaveis)) return(paste0(
    "O grupo conhecido, ", p$grupo, ", não pode estar entre as variáveis: ele serve de comparação, fora da conta."))
  if (identical(p$ligacao, "ward") && !identical(p$distancia, "euclidiana")) return(
    "A ligação de Ward só vale com a distância euclidiana. Com a de Manhattan, use a média ou a completa.")
  estranhos <- setdiff(names(p$rotulos), names(df))
  if (length(estranhos)) return(paste0(
    "Nos nomes das variáveis, ", estranhos[1], " não é uma coluna da base. Escreva coluna = Nome, um por linha."))
  if (identical(p$corte, "numero") &&
      (length(p$numero_grupos) != 1L || is.na(p$numero_grupos) || p$numero_grupos < 1 || p$numero_grupos > 12)) return(
    "O número de grupos vai de 1 (a árvore sem corte) a 12.")
  completas <- which(stats::complete.cases(df[p$variaveis]))
  if (nzchar(p$nomes) && length(completas) > 80L) return(sprintf(
    "Os nomes cabem em até 80 observações, e esta base tem %d completas. Tire a coluna de nomes, ou resuma a base antes (por exemplo, uma linha por espécie) numa base derivada.",
    length(completas)))
  NULL
}

mod_hca_ui <- function(id) {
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

      # Coluna 1: as variáveis, as escolhas do método, o corte e a figura.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Agrupamento hierárquico"),
          card_body(
            style = "padding: 12px 15px;",
            div(style = "max-height: 260px; overflow-y: auto;",
                checkboxGroupInput(ns("variaveis"), "Variáveis (duas ou mais):", choices = NULL)),
            div(class = "d-flex gap-2 mb-2",
                actionButton(ns("marcar_todas"), "Marcar todas", class = "btn-outline-secondary btn-sm"),
                actionButton(ns("desmarcar"), "Desmarcar", class = "btn-outline-secondary btn-sm")),
            radioButtons(ns("padronizar"), "Peso das variáveis:",
                         choices = c("O mesmo para todas (padronizar)" = "sim",
                                     "Mais para a que varia mais" = "nao")),
            helpText("Com unidades diferentes, padronize."),
            selectInput(ns("distancia"), "Distância entre observações:",
                        choices = c("Euclidiana (em linha reta)" = "euclidiana",
                                    "Manhattan (soma das diferenças)" = "manhattan")),
            selectInput(ns("ligacao"), "Ligação entre grupos:",
                        choices = c("Ward: grupos compactos" = "ward",
                                    "Média das distâncias" = "media",
                                    "Completa: o par mais distante" = "completa")),
            radioButtons(ns("corte"), "Número de grupos:",
                         choices = c("Automático, pela silhueta" = "automatico",
                                     "Eu escolho" = "numero")),
            conditionalPanel(
              condition = "input.corte == 'numero'", ns = ns,
              numericInput(ns("numero_grupos"), "Quantos (1 = sem corte):", value = 3, min = 1, max = 12, step = 1)),
            hr(),
            selectInput(ns("grupo"), "Comparar com um grupo conhecido (opcional):", choices = c("(nenhum)" = "")),
            helpText("A espécie, a estação ou o tratamento. Não entra na conta."),
            selectInput(ns("nomes"), "Nomes nas pontas (opcional):", choices = c("(nenhum)" = "")),
            helpText("Até 80 observações."),
            textAreaInput(ns("rotulos"), "Nomes das colunas (opcional, um por linha):", rows = 3,
                          placeholder = "comprimento_mm = Comprimento\nespecie = a espécie"),
            helpText("O do grupo conhecido entra nas frases: escreva com o artigo, como a espécie."),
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
        nav_panel(title = "Dendrograma", icon = icon("sitemap"),
          card_body(plotOutput(ns("dendrograma"), height = "560px"))),
        nav_panel(title = "Mapa", icon = icon("diagram-project"),
          card_body(plotOutput(ns("mapa"), height = "560px"),
                    div(class = "small text-muted",
                        "O mapa da PCA das mesmas variáveis, com as cores dos grupos formados. ",
                        "Para ler as componentes, use a tela da PCA."))),
        nav_panel(title = "Quantos grupos", icon = icon("scissors"),
          card_body(uiOutput(ns("quantos_ui")))),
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
            tags$li("Cada ponta da árvore é uma observação. Quanto mais baixa a união, mais parecidas são as duas partes que ela junta."),
            tags$li("O que importa é a altura da união. Estar lado a lado no desenho não quer dizer nada: os ramos giram."),
            tags$li("O método sempre forma grupos, mesmo quando não há nenhum. Por isso o automático compara os seus dados com uma nuvem sem grupos, e pode dizer que não vale cortar."),
            tags$li("A silhueta vai de -1 a 1: perto de 1, cada observação está bem dentro do seu grupo; perto de 0, na fronteira."),
            tags$li("Se todas as medidas crescem juntas, os grupos podem ser só o tamanho: pequenos, médios e grandes.")),
          hr(),
          strong("Não compare os grupos por ANOVA"),
          p(class = "mb-2", "Eles foram feitos para diferir nessas variáveis: o p sairia baixo mesmo sem grupo nenhum. ",
            "Um teste pede uma variável que não entrou na conta."),
          strong("Quando não é o caso"),
          tags$ul(style = "padding-left:16px; margin:4px 0 0 0;",
            tags$li("Os grupos já existem, e a pergunta é se diferem: use a comparação de médias ou medianas."),
            tags$li("Quer ver que variáveis separam as observações: comece pela PCA."),
            tags$li("Contagens de muitas espécies, com muitos zeros: estas distâncias leem a ausência nas duas como semelhança."))
        )
      )
    )
  )
}

mod_hca_server <- function(id, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # A troca de base mantém as escolhas que ainda servem.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      variaveis <- pca_colunas(df, "variaveis")
      atuais <- intersect(isolate(input$variaveis), variaveis)
      if (length(atuais) < 2L) atuais <- pca_colunas_padrao(variaveis)
      updateCheckboxGroupInput(session, "variaveis", choices = variaveis, selected = atuais)
      trocar <- function(campo, colunas) {
        atual <- isolate(input[[campo]]) %||% ""
        updateSelectInput(session, campo, choices = c("(nenhum)" = "", stats::setNames(colunas, colunas)),
                          selected = if (is.element(atual, colunas)) atual else "")
      }
      trocar("grupo", pca_colunas(df, "grupo"))
      trocar("nomes", hca_colunas_nome(df))
      # Um nome escrito para uma coluna que saiu travaria a análise.
      escritos <- pca_ler_rotulos(isolate(input$rotulos))
      if (length(setdiff(names(escritos), names(df)))) updateTextAreaInput(session, "rotulos", value = "")
    })
    observeEvent(input$marcar_todas, {
      req(data_rv())
      updateCheckboxGroupInput(session, "variaveis", selected = pca_colunas(data_rv(), "variaveis"))
    })
    observeEvent(input$desmarcar, updateCheckboxGroupInput(session, "variaveis", selected = character()))
    # A ligação de Ward só existe com a distância euclidiana: com a de
    # Manhattan, ela sai da lista.
    observeEvent(input$distancia, {
      ligacoes <- c("Ward: grupos compactos" = "ward", "Média das distâncias" = "media",
                    "Completa: o par mais distante" = "completa")
      if (identical(input$distancia, "manhattan")) ligacoes <- ligacoes[-1]
      atual <- isolate(input$ligacao)
      updateSelectInput(session, "ligacao", choices = ligacoes,
                        selected = if (is.element(atual, ligacoes)) atual else ligacoes[[1]])
    }, ignoreInit = TRUE)

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      corte <- input$corte %||% "automatico"
      list(variaveis = as.character(input$variaveis %||% character()),
           padronizar = !identical(input$padronizar, "nao"),
           distancia = input$distancia %||% "euclidiana",
           ligacao = input$ligacao %||% "ward",
           corte = corte,
           numero_grupos = if (identical(corte, "numero")) suppressWarnings(as.integer(input$numero_grupos %||% NA)),
           grupo = as.character(input$grupo %||% ""),
           nomes = as.character(input$nomes %||% ""),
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
      problema <- hca_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(hca_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A análise de agrupamento", gatilho_rv = gatilho_execucao
    )

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      textos <- unclass(r$textos)
      alerta <- textos$alerta[nzchar(textos$alerta)]
      k <- r$parametros$numero_grupos_usado
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: explorar_semelhancas().", r$versao_clara)),
        if (identical(r$parametros$corte, "automatico"))
          div(class = "alert alert-info py-2 small",
              if (k == 1L) paste(
                "Automático: a silhueta não mostrou grupos claros, e a árvore ficou sem corte.",
                "Para cortar mesmo assim, escolha o número de grupos e diga por quê.") else sprintf(
                "Automático: a silhueta sugeriu %d grupos. O número vai escrito no projeto.", k)),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(c(textos$amostra, textos$quantos, textos$grupos, textos$perfil))),
        lapply(alerta, function(a) div(class = "alert alert-warning py-2 small", clara_frases_html(a))),
        hr(),
        clara_tela_titulo(if (k == 1L) "As variáveis" else "O perfil dos grupos"),
        div(style = "overflow-x: auto;",
            flextable::htmltools_value(clara::exibir_resumo(r$resultado, tema = "cinza",
                                                            nota = textos$nota_tabela))),
        if (k > 1L && nzchar(r$parametros$grupo)) hca_conhecido_ui(r),
        div(class = "small text-muted mt-2", clara_frases_html(textos$limites))
      )
    })

    output$dendrograma <- renderPlot({
      r <- resultado_rv(); req(r)
      hca_clara_figura(r)
    })
    output$mapa <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_dispersao(r$resultado)
    })

    output$quantos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      a <- r$resultado$avaliacao
      textos <- unclass(r$textos)
      limite <- r$resultado$sugestao$limite_acaso
      tagList(
        clara_tela_titulo("A silhueta de cada corte"),
        clara_tela_tabela(data.frame(
          Grupos = as.integer(a$numero_grupos), Silhueta = clara::formatar_numero(a$silhueta, 2),
          `Menor grupo (n)` = as.integer(a$menor_grupo),
          Corte = ifelse(a$escolhido, "este", ""), check.names = FALSE)),
        div(class = "small text-muted mb-2", sprintf(paste(
          "Uma nuvem só, com as mesmas correlações e sem grupo nenhum, chegaria a %s.",
          "O automático só corta se a maior silhueta passar desse valor e de 0,25."),
          clara::formatar_numero(limite, 2))),
        div(class = "alert alert-secondary small", clara_frases_html(textos$quantos)),
        if (nzchar(textos$caminhos)) tagList(
          clara_tela_titulo("Com outra ligação ou outra escala"),
          div(class = "alert alert-secondary small", clara_frases_html(textos$caminhos)))
      )
    })

    output$conferir_ui <- renderUI({
      r <- resultado_rv(); req(r)
      v <- r$resultado$verificacoes
      variaveis <- r$resultado$variaveis
      faltam <- variaveis[variaveis$faltantes > 0, ]
      numero <- function(x, casas) ifelse(is.na(x), "–", clara::formatar_numero(x, casas))
      tagList(
        clara_tela_titulo("Antes de confiar nos grupos"),
        clara_tela_tabela(data.frame(
          `Verificação` = v$verificacao,
          Valor = ifelse(!is.na(v$valor) & v$valor == round(v$valor), numero(v$valor, 0), numero(v$valor, 2)),
          Leitura = v$leitura, check.names = FALSE)),
        div(class = "small text-muted mb-2", clara_frases_html(unclass(r$textos)$arvore)),
        if (nrow(faltam)) tagList(
          clara_tela_titulo("Valores que faltam"),
          div(class = "small mb-2", "A linha sem uma das variáveis sai do agrupamento. Nada é estimado no lugar do que falta: ",
              "se uma coluna tira muitas linhas, avalie deixá-la de fora."),
          clara_tela_tabela(data.frame(`Variável` = unname(r$resultado$nomes$rotulos[as.character(faltam$variavel)]),
                                       Faltantes = as.integer(faltam$faltantes), check.names = FALSE)))
      )
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás de explorar_semelhancas().
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = "hca", parametros = r$parametros)
      paste(c(
        "# O agrupamento em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_hca_clara_chamada(item, "script"),
        "",
        "resultado",
        "",
        "resultado |>",
        exportacao_hca_clara_figura(item, "script"),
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

    # A execução que vai para o Projeto R, com o número de grupos que a tela
    # usou em numero_grupos_usado.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      k <- r$parametros$numero_grupos_usado
      list(
        analise_id = "hca",
        tipo = "hca",
        titulo = sprintf("Agrupamento hierárquico por %d variáveis", length(r$parametros$variaveis)),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          n = as.integer(r$resultado$amostra$usadas),
          n_excluidos = as.integer(r$resultado$amostra$excluidas),
          numero_grupos = k,
          silhueta = if (k > 1L) r$resultado$verificacoes$valor[1] else NA_real_,
          concordancia = r$resultado$concordancia %||% NA_real_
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

# Os grupos formados contra o grupo conhecido: a tabela dos dois e a frase com
# o índice de Rand ajustado.
hca_conhecido_ui <- function(r) {
  contagem <- r$resultado$conhecido
  tabela <- as.data.frame(stats::xtabs(n ~ conhecido + grupo, contagem), stringsAsFactors = FALSE)
  larga <- stats::reshape(tabela, idvar = "conhecido", timevar = "grupo", direction = "wide")
  names(larga) <- c(r$parametros$grupo, sub("^Freq[.]", "Grupo ", names(larga)[-1]))
  tagList(
    clara_tela_titulo("Os grupos formados e o grupo conhecido"),
    clara_tela_tabela(larga),
    div(class = "small mt-1", clara_frases_html(unclass(r$textos)$conhecido)))
}
