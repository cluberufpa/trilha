# Módulo: ANOVA de experimentos (fatorial, fatorial em blocos, DBC e DQL),
# com a ClaRa
# -----------------------------------------------------------------------------
# A tela mostra o resultado da mesma chamada da ClaRa que o Projeto R escreve,
# como a ANOVA de um fator:
#
#   escolhas da tela -> exportacao_fatorial_clara_chamada() (fatorial) ou
#     exportacao_experimento_clara_chamada() (DBC e DQL) -> texto da chamada
#     -> a tela avalia o texto com o pacote clara e mostra o resultado;
#     -> o exportador escreve o mesmo texto em R/analise.R e no relatório.
#
# O motor do pacote (R/anova_experimentos.R, trilha_anova_experimento()) fica
# para a Comunicação sem ClaRa e para o replay; aqui ele só valida as colunas
# e, no DBC e no DQL, desenha o perfil dos blocos e o croqui do quadrado, que
# a ClaRa não tem. Os testes conferem que as duas contas chegam aos mesmos
# números. Fluxo: Base Compartilhada ou Derivada -> Executar análise ->
# Adicionar ao Projeto R -> Comunicação.

library(shiny)
library(bslib)
library(ggplot2)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

if (file.exists(file.path("..", "..", "R", "anova_experimentos.R"))) {
  # Modo desenvolvimento: o motor depende dos utilitários de R/analises.R.
  if (!exists("trilha_completos", mode = "function")) {
    source(file.path("..", "..", "R", "analises.R"), encoding = "UTF-8")
  }
  source(file.path("..", "..", "R", "anova_experimentos.R"), encoding = "UTF-8")
} else {
  for (nome in c("trilha_anova_experimento", "trilha_anova_experimento_validar",
                 "trilha_anova_experimento_graficos")) {
    assign(nome, getExportedValue("trilha", nome))
  }
}

anova2_eh_fatorial <- function(delineamento) {
  grepl("^fatorial", as.character(delineamento %||% "fatorial"))
}

# ---- A análise pela ClaRa -----------------------------------------------------

# Roda a análise como o projeto vai rodar: monta o texto da chamada com a
# mesma função do exportador e o avalia num ambiente em que `base` é a base
# escolhida na tela. comparar_fatores() no fatorial e no fatorial em blocos;
# comparar_medias() com blocos, ou com linhas e colunas, no DBC e no DQL.
experimento_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "anova_dois_fatores", parametros = parametros)
  fatorial <- anova2_eh_fatorial(parametros$delineamento)
  chamada <- if (fatorial) exportacao_fatorial_clara_chamada(item, "tela") else
    exportacao_experimento_clara_chamada(item, "tela")
  resultado <- exportacao_clara_avaliar(chamada, list(base = df))
  list(
    parametros = parametros,
    delineamento = as.character(parametros$delineamento %||% "fatorial"),
    fatorial = fatorial,
    chamada = chamada,
    resultado = resultado,
    efeito = clara::medir_efeito(resultado),
    textos = clara::escrever_resultados(resultado, casas = 2),
    versao_clara = as.character(utils::packageVersion("clara"))
  )
}

# Uma tabela qualquer no tema cinza da ClaRa, pronta para a tela.
anova2_clara_tabela <- function(tabela) {
  flextable::htmltools_value(clara::exibir_tabela(tabela, tema = "cinza"))
}

# As comparações de Tukey com nomes em português e números com vírgula. O
# fatorial traz também o fator comparado e, no desdobramento, o nível do
# outro fator dentro do qual a comparação foi feita.
anova2_tabela_pares <- function(pares) {
  d <- as.data.frame(pares, stringsAsFactors = FALSE)
  if ("dentro_de" %in% names(d) && all(is.na(d$dentro_de))) d$dentro_de <- NULL
  for (coluna in names(d)) {
    x <- d[[coluna]]
    d[[coluna]] <- if (identical(coluna, "p_ajustado")) clara::formatar_p(x) else
      if (is.numeric(x)) clara::formatar_numero(x) else ifelse(is.na(x), "", as.character(x))
  }
  nomes <- c(fator = "Fator", dentro_de = "Dentro de", comparacao = "Comparação",
             diferenca = "Diferença", ic_inf = "IC inferior", ic_sup = "IC superior",
             p_ajustado = "p ajustado")
  names(d) <- ifelse(names(d) %in% names(nomes), nomes[names(d)], names(d))
  d
}

# O tamanho de efeito; no fatorial, uma linha por fator e pela interação.
anova2_tabela_efeito <- function(efeito) {
  d <- data.frame(
    Medida = efeito$medida,
    Valor = clara::formatar_numero(efeito$valor, 3),
    `IC inferior` = clara::formatar_numero(efeito$ic_inf, 3),
    `IC superior` = clara::formatar_numero(efeito$ic_sup, 3),
    Leitura = efeito$leitura,
    check.names = FALSE, stringsAsFactors = FALSE)
  if ("efeito" %in% names(efeito)) d <- cbind(Efeito = efeito[["efeito"]], d)
  d
}

# Sem interação, as médias de cada fator (sobre os níveis do outro) com letras.
anova2_tabela_principais <- function(principais) {
  d <- as.data.frame(principais, stringsAsFactors = FALSE)
  data.frame(
    Fator = d$fator, Nível = d$nivel,
    Média = clara::formatar_numero(d$media),
    `IC inferior` = clara::formatar_numero(d$ic_inf),
    `IC superior` = clara::formatar_numero(d$ic_sup),
    Letra = d$letra,
    check.names = FALSE, stringsAsFactors = FALSE)
}

# A linha da tabela da ANOVA de um termo (NULL se ele não estiver no modelo).
anova2_linha <- function(anova, fonte) {
  if (is.null(fonte)) return(NULL)
  i <- which(anova$fonte == fonte)
  if (length(i)) anova[i[1], , drop = FALSE] else NULL
}

# O resumo que fica registrado com a execução, com os mesmos nomes que o
# motor usava: no fatorial, A, B e a interação; no DBC, o tratamento e os
# blocos; no DQL, só o tratamento.
anova2_clara_resumo <- function(r) {
  res <- r$resultado
  p <- r$parametros
  del <- r$delineamento
  termo_b <- if (r$fatorial) p$fator_b else if (identical(del, "dbc")) p$bloco else NULL
  termo_ab <- if (r$fatorial) paste(p$fator_a, p$fator_b, sep = ":") else NULL
  valor <- function(fonte, coluna) {
    linha <- anova2_linha(res$anova, fonte)
    if (is.null(linha)) NA_real_ else unname(linha[[coluna]][1])
  }
  list(
    n = as.integer(res$amostra$usadas), excluidos = as.integer(res$amostra$excluidas),
    cv = unname(res$cv),
    gl_a = as.integer(valor(p$fator_a, "gl")), gl_b = as.integer(valor(termo_b, "gl")),
    gl_interacao = as.integer(valor(termo_ab, "gl")),
    p_a = valor(p$fator_a, "p"), p_b = valor(termo_b, "p"),
    p_interacao = valor(termo_ab, "p")
  )
}

# Equilíbrio do fatorial: todas as combinações com o mesmo número de parcelas.
anova2_fatorial_equilibrado <- function(res) {
  length(unique(res$resumo$n)) <= 1L
}

anova2_titulo_secao <- function(texto) {
  h6(texto, style = "font-family: 'Outfit'; font-weight: 700; color: #0F3B5F; margin-top: 6px;")
}

# Delineamento da ficha de planejamento -> valor do seletor desta tela.
anova2_delineamento_da_ficha <- function(ficha) {
  tipo <- as.character(ficha$tipo %||% "")
  switch(tipo, DBC = "dbc", DQL = "dql", fatorial = "fatorial",
         fatorial_dbc = "fatorial_dbc", NULL)
}

# Colunas que a ficha conhece para cada papel (só as que existem na base).
anova2_colunas_da_ficha <- function(ficha, colunas_base) {
  existe <- function(x) {
    x <- as.character(x %||% "")
    if (length(x) && nzchar(x[[1]]) && x[[1]] %in% colunas_base) x[[1]] else NULL
  }
  ids <- as.character(ficha$hierarquia$colunas_id %||% character())
  delineamento <- anova2_delineamento_da_ficha(ficha)
  fatorial <- isTRUE(delineamento %in% c("fatorial", "fatorial_dbc"))
  list(
    var_y = existe(ficha$resposta_coluna),
    var_a = if (fatorial) existe(ficha$eixos$fator_a$coluna) else existe(ficha$eixos$grupos$coluna),
    var_b = if (fatorial) existe(ficha$eixos$fator_b$coluna) else NULL,
    var_bloco = existe(intersect("Bloco", ids)),
    var_linha = existe(intersect("Linha", ids)),
    var_coluna = existe(intersect("Coluna", ids))
  )
}

# Sugestão inicial pelo nome da coluna (bloco, linha, coluna, tratamento).
anova2_coluna_por_nome <- function(cols, padrao) {
  achou <- cols[grepl(padrao, cols, ignore.case = TRUE)]
  if (length(achou)) achou[[1]] else NULL
}

mod_anova_dois_fatores_ui <- function(id) {
  ns <- NS(id)
  quando <- function(valores) {
    sprintf("[%s].indexOf(input['%s']) > -1",
            paste0("'", valores, "'", collapse = ","), ns("delineamento"))
  }
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      style = "grid-template-columns: 2.5fr 7fr 2.5fr !important;",

      # COLUNA 1: CONFIGURAÇÃO DO MODELO
      div(
        card(
          card_header("Configuração do modelo"),
          card_body(
            style = "padding: 12px 15px;",
            uiOutput(ns("aviso_ficha")),
            radioButtons(
              ns("delineamento"), "Delineamento:",
              choices = c("Fatorial A × B (DIC, com repetições)" = "fatorial",
                          "Fatorial A × B em blocos (DBC)" = "fatorial_dbc",
                          "Blocos casualizados — DBC" = "dbc",
                          "Quadrado latino — DQL" = "dql"),
              selected = "fatorial"
            ),
            conditionalPanel(
              condition = quando("dbc"),
              helpText("Cada tratamento aparece uma vez em cada bloco. Modelo: resposta ~ bloco + tratamento, sem interação.",
                       style = "font-size: 0.8rem;")
            ),
            conditionalPanel(
              condition = quando("dql"),
              helpText("Cada tratamento aparece uma vez em cada linha e em cada coluna. Modelo: resposta ~ linha + coluna + tratamento.",
                       style = "font-size: 0.8rem;")
            ),
            conditionalPanel(
              condition = quando("fatorial_dbc"),
              helpText("Cada combinação A × B aparece uma vez em cada bloco. Modelo: resposta ~ bloco + A × B.",
                       style = "font-size: 0.8rem;")
            ),
            selectInput(ns("var_y"), "Variável resposta (Y — numérica):", choices = NULL),
            selectInput(ns("var_a"), "Fator A:", choices = NULL),
            conditionalPanel(
              condition = quando(c("fatorial", "fatorial_dbc")),
              selectInput(ns("var_b"), "Fator B:", choices = NULL)
            ),
            conditionalPanel(
              condition = quando(c("dbc", "fatorial_dbc")),
              selectInput(ns("var_bloco"), "Bloco:", choices = NULL)
            ),
            conditionalPanel(
              condition = quando("dql"),
              selectInput(ns("var_linha"), "Linha:", choices = NULL),
              selectInput(ns("var_coluna"), "Coluna:", choices = NULL)
            ),
            sliderInput(ns("conf_level"), "Nível de confiança (%):", min = 80, max = 99,
                        value = 95, step = 1),
            execucao_explicita_controles_ui(ns)
          )
        ),
        card(
          card_header("Relatório e Projeto R"),
          card_body(
            style = "padding: 12px 15px;",
            div(
              class = "alert alert-light border small mb-0",
              icon("file-export"), " ",
              "Baixe o Projeto R em ",
              strong("Comunicação de Resultados"), ". Execute a análise, clique em ",
              strong("Adicionar ao Projeto R"), " e escolha lá os componentes do relatório. ",
              "No RStudio, abra o projeto e use Render para gerar o Word."
            )
          )
        )
      ),

      # COLUNA 2: RESULTADOS
      execucao_explicita_resultados_ui(ns, navset_card_tab(
        id = ns("active_tab"),
        nav_panel(
          title = "Resultado principal", icon = icon("square-poll-vertical"),
          card_body(uiOutput(ns("principal_ui")))
        ),
        nav_panel(
          title = "Comparações", icon = icon("arrow-right-arrow-left"),
          card_body(uiOutput(ns("comparacoes_ui")))
        ),
        nav_panel(
          title = "Pressupostos e diagnósticos", icon = icon("circle-check"),
          card_body(uiOutput(ns("pressupostos_ui")))
        ),
        nav_panel(
          title = "Código e console", icon = icon("terminal"),
          card_body(uiOutput(ns("codigo_ui")))
        )
      )),

      # COLUNA 3: CONFIGURAÇÕES DE EXIBIÇÃO
      card(
        card_header("Configurações de exibição"),
        card_body(
          style = "padding: 10px 12px;",
          textInput(ns("custom_title"), "Título do gráfico:", value = ""),
          textInput(ns("custom_label_y"), "Nome da resposta (eixo Y):", value = ""),
          textInput(ns("custom_label_x"), "Nome do fator A (eixo X):", value = ""),
          conditionalPanel(
            condition = quando(c("fatorial", "fatorial_dbc")),
            textInput(ns("custom_label_b"), "Nome do fator B (legenda):", value = "")
          ),
          helpText(
            "Os nomes entram nas figuras, nas tabelas e nas frases, e vão escritos",
            "na chamada da ClaRa do Projeto R. Mudar um campo deixa a execução",
            "pendente: o relatório precisa refletir exatamente o que você viu.",
            style = "font-size: 0.78rem;"
          ),
          conditionalPanel(
            condition = quando(c("fatorial", "fatorial_dbc")),
            helpText("A interação é lida pelo cruzamento das linhas: linhas não paralelas sugerem que o efeito de um fator depende do outro.",
                     style = "font-size: 0.78rem;")
          ),
          conditionalPanel(
            condition = quando("dbc"),
            helpText("No perfil dos blocos (aba Pressupostos), linhas mais ou menos paralelas indicam aditividade: o efeito do tratamento é o mesmo em todos os blocos.",
                     style = "font-size: 0.78rem;")
          ),
          conditionalPanel(
            condition = quando("dql"),
            helpText("O croqui (aba Pressupostos) mostra a resposta em cada parcela do quadrado; faixas de cor numa linha ou coluna são a variação que o DQL desconta.",
                     style = "font-size: 0.78rem;")
          )
        )
      )
    )
  )
}

mod_anova_dois_fatores_server <- function(id, data_rv, import_info, ficha_rv = NULL) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    ficha_aplicada <- reactiveVal(NULL)

    delineamento <- reactive(input$delineamento %||% "fatorial")
    eh_fatorial <- reactive(delineamento() %in% c("fatorial", "fatorial_dbc"))

    ficha_atual <- reactive({
      ficha <- if (is.function(ficha_rv)) ficha_rv() else NULL
      if (is.null(anova2_delineamento_da_ficha(ficha))) NULL else ficha
    })

    output$aviso_ficha <- renderUI({
      ficha <- ficha_atual()
      if (is.null(ficha)) return(NULL)
      div(class = "alert alert-success py-2 small",
          icon("link"), " ", tags$b("Do planejamento: "),
          sprintf("%s. O delineamento e as colunas previstas foram pré-selecionados; confira se ainda correspondem à planilha.",
                  ficha_nome_delineamento(ficha$tipo)))
    })

    observeEvent(input$delineamento, {
      updateSelectInput(session, "var_a",
                        label = if (eh_fatorial()) "Fator A:" else "Tratamento:")
      updateTextInput(session, "custom_label_x",
                      label = if (eh_fatorial()) "Nome do fator A (eixo X):" else
                        "Nome dos tratamentos (eixo X):")
    })

    observe({
      df <- data_rv()
      req(df)
      cols <- names(df)
      num_cols <- cols[vapply(df, is.numeric, logical(1))]
      cat_cols <- cols[
        !vapply(df, is.numeric, logical(1)) |
          vapply(df, function(x) length(unique(x[!is.na(x)])) < 15L, logical(1))
      ]
      if (!length(num_cols)) num_cols <- cols
      if (length(cat_cols) < 2L) cat_cols <- cols

      ficha <- ficha_atual()
      chave_ficha <- if (is.null(ficha)) NULL else paste(ficha$tipo, ficha$resposta_coluna)
      da_ficha <- if (!is.null(ficha) && !identical(isolate(ficha_aplicada()), chave_ficha))
        anova2_colunas_da_ficha(ficha, cols) else list()

      atual <- function(id, opcoes, proibidas = character(), sugestao = NULL) {
        valor <- da_ficha[[id]] %||% isolate(input[[id]])
        if (is.null(valor) || !valor %in% opcoes || valor %in% proibidas) {
          valor <- if (!is.null(sugestao) && !sugestao %in% proibidas) sugestao else NULL
        }
        valor %||% setdiff(opcoes, proibidas)[1] %||% opcoes[1]
      }
      y <- atual("var_y", num_cols)
      bloco <- atual("var_bloco", cat_cols, y, anova2_coluna_por_nome(cat_cols, "bloco|block"))
      linha <- atual("var_linha", cat_cols, y, anova2_coluna_por_nome(cat_cols, "^linha|^row"))
      coluna <- atual("var_coluna", cat_cols, c(y, linha), anova2_coluna_por_nome(cat_cols, "^coluna|^col"))
      a <- atual("var_a", cat_cols, c(y, bloco, linha, coluna),
                 anova2_coluna_por_nome(cat_cols, "^trat"))
      b <- atual("var_b", cat_cols, c(y, a, bloco))

      updateSelectInput(session, "var_y", choices = num_cols, selected = y)
      updateSelectInput(session, "var_a", choices = cat_cols, selected = a)
      updateSelectInput(session, "var_b", choices = cat_cols, selected = b)
      updateSelectInput(session, "var_bloco", choices = cat_cols, selected = bloco)
      updateSelectInput(session, "var_linha", choices = cat_cols, selected = linha)
      updateSelectInput(session, "var_coluna", choices = cat_cols, selected = coluna)
      # O delineamento e as colunas da ficha entram uma vez por ficha; depois
      # a escolha é do usuário.
      if (length(da_ficha)) {
        updateRadioButtons(session, "delineamento",
                           selected = anova2_delineamento_da_ficha(ficha))
        ficha_aplicada(chave_ficha)
      }
    })

    nivel_confianca <- reactive({
      valor <- suppressWarnings(as.numeric(input$conf_level))
      if (!length(valor) || is.na(valor)) valor <- 95
      valor / 100
    })

    # Parâmetros da análise: só os papéis que o delineamento usa, e os nomes
    # da exibição, que vão escritos na chamada da ClaRa.
    parametros <- reactive({
      del <- delineamento()
      p <- list(delineamento = del, resposta = input$var_y, fator_a = input$var_a)
      if (del %in% c("fatorial", "fatorial_dbc")) p$fator_b <- input$var_b
      if (del %in% c("dbc", "fatorial_dbc")) p$bloco <- input$var_bloco
      if (identical(del, "dql")) {
        p$linha <- input$var_linha
        p$coluna <- input$var_coluna
      }
      p$nivel_confianca <- nivel_confianca()
      p$titulo_grafico <- input$custom_title %||% ""
      p$rotulo_x <- input$custom_label_x %||% ""
      p$rotulo_y <- input$custom_label_y %||% ""
      if (del %in% c("fatorial", "fatorial_dbc")) p$rotulo_b <- input$custom_label_b %||% ""
      p
    })

    assinatura_execucao <- reactive({
      req(input$var_y, input$var_a)
      execucao_assinatura(
        input,
        c("delineamento", "var_y", "var_a", "var_b", "var_bloco", "var_linha",
          "var_coluna", "conf_level", "custom_title", "custom_label_x",
          "custom_label_y", "custom_label_b"),
        revisao_execucao()
      )
    })

    # A validação do motor vem antes e devolve mensagem com ação corretiva;
    # as recusas da própria ClaRa chegam com a mensagem dela. No DBC e no
    # DQL, o motor desenha também o perfil dos blocos ou o croqui e diz se o
    # delineamento está completo (e se há subamostras no quadrado).
    result_rv <- eventReactive(gatilho_execucao(), {
      df <- data_rv()
      req(df, input$var_y, input$var_a)
      p <- parametros()
      mensagem <- trilha_anova_experimento_validar(df, p)
      if (!is.null(mensagem)) stop(mensagem, call. = FALSE)
      r <- experimento_clara_rodar(df, p)
      if (!r$fatorial) {
        r$motor <- tryCatch(
          suppressMessages(trilha_anova_experimento(df, c(p, list(tema = "minimal")))),
          error = function(e) NULL)
      }
      r
    }, ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, result_rv,
      nome_analise = "A ANOVA",
      gatilho_rv = gatilho_execucao
    )

    aviso_equilibrio <- function(r) {
      if (r$fatorial) {
        if (anova2_fatorial_equilibrado(r$resultado)) return(NULL)
        return(div(class = "alert alert-warning py-2 small",
          "Delineamento desequilibrado: as combinações têm números diferentes de repetições. A tabela usa somas de quadrados do Tipo II; registre essa limitação no relatório."))
      }
      m <- r$motor
      if (is.null(m) || isTRUE(m$delineamento_balanceado)) return(NULL)
      texto <- if (identical(r$delineamento, "dql")) {
        if (isTRUE(m$dql_por_celula > 1)) sprintf(paste(
          "Há até %d observações em cada célula do quadrado (linha × coluna), e o DQL usa uma parcela por célula.",
          "Se elas são subamostras da mesma parcela (os peixes de um tanque, as medidas de um animal), os p-valores ficam pequenos demais.",
          "Resuma cada célula pela média em Preparar Dados > Preparar Bases Derivadas > Agrupar e sumarizar (agrupe por linha, coluna e tratamento)",
          "e escolha essa base em \"Base utilizada\"."), m$dql_por_celula) else
          "O quadrado não está completo (algum tratamento falta ou se repete numa linha ou coluna). O modelo roda com médias ajustadas, mas registre essa limitação."
      } else {
        "Os blocos não estão completos (há combinação sem parcela ou com mais de uma). O modelo roda com médias ajustadas, mas registre essa limitação."
      }
      div(class = "alert alert-warning py-2 small", texto)
    }

    # ---- 1. Resultado principal ----------------------------------------------
    output$principal_ui <- renderUI({
      r <- result_rv(); req(r)
      res <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "efeito", "comparacoes", "destaque")],
                       use.names = FALSE)
      avisos <- unlist(textos[c("alerta", "poder")], use.names = FALSE)
      avisos <- avisos[nzchar(avisos)]
      analise_texto <- switch(r$delineamento,
        fatorial = "ANOVA fatorial A × B (somas de quadrados do Tipo II), com Tukey",
        fatorial_dbc = "ANOVA fatorial A × B em blocos (somas de quadrados do Tipo II), com Tukey",
        dbc = "ANOVA em blocos casualizados (DBC), com Tukey",
        dql = "ANOVA em quadrado latino (DQL), com Tukey")
      titulo_medias <- if (!r$fatorial) "Médias dos tratamentos" else
        if (isTRUE(res$interacao_significativa)) "Médias das combinações (desdobramento da interação)" else
          "Médias de cada fator (efeitos principais)"
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita: %s. ClaRa %s.", analise_texto, r$versao_clara)),
        anova2_titulo_secao("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        aviso_equilibrio(r),
        if (res$amostra$excluidas > 0) div(
          class = "alert alert-warning py-2 small", icon("filter"),
          sprintf(" %d linha(s) foram excluídas por dados faltantes. Restaram %d parcelas.",
                  res$amostra$excluidas, res$amostra$usadas)
        ),
        lapply(avisos, function(a) div(class = "alert alert-light border py-2 small", clara_frases_html(a))),
        hr(),
        anova2_titulo_secao("Tabela da ANOVA"),
        flextable::htmltools_value(clara::exibir_teste(res, nota = textos$nota_anova, tema = "cinza")),
        anova2_titulo_secao(titulo_medias),
        flextable::htmltools_value(clara::exibir_resumo(res, casas = 2, nota = textos$nota_tabela,
                                                        tema = "cinza")),
        anova2_titulo_secao("Tamanho de efeito"),
        anova2_clara_tabela(anova2_tabela_efeito(r$efeito)),
        helpText(
          "A coluna Leitura usa as convenções de Cohen. É referência estatística, não",
          "interpretação biológica: um efeito pequeno pode importar no manejo, e um",
          "grande pode ser irrelevante na prática.",
          style = "font-size: 0.82rem;"
        ),
        hr(),
        anova2_titulo_secao("Gráfico principal"),
        plotOutput(ns("principal_plot"), height = "460px"),
        if (!r$fatorial) tagList(
          anova2_titulo_secao("Boxplot exploratório"),
          plotOutput(ns("box_plot"), height = "380px")
        )
      )
    })

    # A figura principal com as mesmas escolhas da seção 6 do roteiro.
    grafico_principal <- reactive({
      r <- result_rv(); req(r)
      titulo <- trimws(r$parametros$titulo_grafico %||% "")
      titulo <- if (nzchar(titulo)) titulo else NULL
      if (r$fatorial) {
        clara::grafico_interacao(r$resultado,
                                 titulo         = titulo,
                                 explicacao     = TRUE,
                                 haste          = "ic",
                                 mostrar_pontos = TRUE,
                                 mostrar_letras = TRUE,
                                 cores          = "ocean",
                                 tamanho_texto  = 12,
                                 fonte          = "sans")
      } else {
        clara::grafico_medias(r$resultado,
                              titulo           = titulo,
                              explicacao       = TRUE,
                              haste            = "ic",
                              mostrar_barras   = TRUE,
                              largura_barras   = 0.3,
                              mostrar_pontos   = TRUE,
                              mostrar_media_dp = TRUE,
                              casas            = 1,
                              angulo_rotulo    = -90,
                              mostrar_letras   = TRUE,
                              cores            = "ocean",
                              tamanho_texto    = 12,
                              fonte            = "sans")
      }
    })

    output$principal_plot <- renderPlot({ grafico_principal() })
    output$box_plot <- renderPlot({
      r <- result_rv(); req(r, !r$fatorial)
      clara::grafico_boxplot(r$resultado)
    })

    # ---- 2. Comparações -------------------------------------------------------
    output$comparacoes_ui <- renderUI({
      r <- result_rv(); req(r)
      res <- r$resultado
      ic <- clara::formatar_numero(100 * res$nomes$confianca, 0)
      titulo <- if (!r$fatorial) sprintf("Comparações de Tukey entre os tratamentos (IC %s%%)", ic) else
        if (isTRUE(res$interacao_significativa))
          sprintf("Comparações de Tukey do desdobramento: cada fator dentro de cada nível do outro (IC %s%%)", ic) else
          sprintf("Comparações de Tukey de cada fator, sobre os níveis do outro (IC %s%%)", ic)
      tagList(
        if (!r$fatorial) plotOutput(ns("pares_plot"), height = "380px"),
        anova2_titulo_secao(titulo),
        anova2_clara_tabela(anova2_tabela_pares(res$pares)),
        if (r$fatorial && !isTRUE(res$interacao_significativa) && !is.null(res$principais)) tagList(
          anova2_titulo_secao("Médias de cada fator, com as letras"),
          anova2_clara_tabela(anova2_tabela_principais(res$principais))
        ),
        helpText(
          if (r$fatorial) paste(
            "Com interação significativa, comparar as médias de um fator pela média sobre o",
            "outro esconderia o que acontece em cada nível: por isso o desdobramento. Sem",
            "interação, cada fator é comparado pela média sobre os níveis do outro.") else paste(
            "As comparações já descontam a variação entre",
            if (identical(r$delineamento, "dql")) "as linhas e as colunas." else "os blocos."),
          "A interpretação principal decorre da ANOVA e do plano analítico definido antes",
          "da coleta, não de uma varredura de pares.",
          style = "font-size: 0.85rem;"
        )
      )
    })

    output$pares_plot <- renderPlot({
      r <- result_rv(); req(r, !r$fatorial)
      clara::grafico_pares(r$resultado)
    })

    # ---- 3. Pressupostos e diagnósticos --------------------------------------
    output$pressupostos_ui <- renderUI({
      r <- result_rv(); req(r)
      res <- r$resultado
      tagList(
        anova2_titulo_secao("Testes de pressupostos"),
        anova2_clara_tabela(data.frame(
          Pressuposto = res$pressupostos$pressuposto,
          Teste = res$pressupostos$teste,
          Estatística = clara::formatar_numero(res$pressupostos$estatistica, 3),
          p = clara::formatar_p(res$pressupostos$p),
          Leitura = res$pressupostos$leitura)),
        div(class = "alert alert-light border py-2 small", clara_frases_html(unclass(r$textos)$pressupostos)),
        helpText(
          "Um p-valor alto não comprova o pressuposto: apenas indica que estes dados",
          "não revelaram afastamento detectável. Olhe também os gráficos abaixo.",
          style = "font-size: 0.85rem;"
        ),
        hr(),
        anova2_titulo_secao("Inspeção gráfica dos resíduos"),
        layout_columns(
          plotOutput(ns("resid_plot"), height = "380px"),
          plotOutput(ns("qq_plot"), height = "380px")
        ),
        if (!r$fatorial && !is.null(r$motor)) tagList(
          hr(),
          anova2_titulo_secao(if (identical(r$delineamento, "dql"))
            "O quadrado como foi montado" else "Perfil dos blocos (aditividade)"),
          plotOutput(ns("delineamento_plot"), height = "380px")
        )
      )
    })
    output$resid_plot <- renderPlot({ r <- result_rv(); req(r); clara::grafico_residuos(r$resultado) })
    output$qq_plot <- renderPlot({ r <- result_rv(); req(r); clara::grafico_qq(r$resultado) })
    output$delineamento_plot <- renderPlot({
      r <- result_rv(); req(r, r$motor)
      r$motor$grafico_combinacoes
    })

    # ---- 4. Código e console --------------------------------------------------
    # A chamada é a que vai escrita no Projeto R; abaixo dela, o que a ClaRa
    # imprime no console e o R comum que rodou por baixo.
    output$codigo_ui <- renderUI({
      r <- result_rv(); req(r)
      tagList(
        anova2_titulo_secao("A chamada da ClaRa"),
        helpText(
          "Este é o código que rodou e que vai escrito em R/analise.R e no relatório",
          "do Projeto R. A base preparada se chama base.",
          style = "font-size: 0.85rem;"
        ),
        tags$pre(paste(r$chamada, collapse = "\n")),
        anova2_titulo_secao("O que a ClaRa mostra no console"),
        tags$pre(paste(utils::capture.output(print(r$resultado)), collapse = "\n")),
        anova2_titulo_secao("O R comum por trás da chamada"),
        helpText(
          "Com mostrar_codigo = TRUE, a ClaRa imprime o código R que rodou. Ele roda",
          "sozinho, sem a ClaRa: vale conhecê-lo para não se perder fora do ecossistema.",
          style = "font-size: 0.85rem;"
        ),
        tags$pre(paste(exportacao_clara_codigo(r$chamada, data_rv()), collapse = "\n"))
      )
    })

    # ---- Estado canônico registrado ------------------------------------------
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- result_rv(); req(r)
      p <- r$parametros
      fatorial <- r$fatorial
      titulo_padrao <- switch(r$delineamento,
        fatorial = sprintf("ANOVA de dois fatores: %s por %s e %s", p$resposta, p$fator_a, p$fator_b),
        fatorial_dbc = sprintf("ANOVA fatorial em DBC: %s por %s e %s (blocos: %s)",
                               p$resposta, p$fator_a, p$fator_b, p$bloco),
        dbc = sprintf("ANOVA em DBC: %s por %s (blocos: %s)", p$resposta, p$fator_a, p$bloco),
        dql = sprintf("ANOVA em quadrado latino: %s por %s", p$resposta, p$fator_a)
      )
      papeis <- p[intersect(c("delineamento", "resposta", "fator_a", "fator_b", "bloco",
                              "linha", "coluna"), names(p))]
      list(
        analise_id = "anova_dois_fatores",
        tipo = "anova_dois_fatores",
        titulo = if (nzchar(p$titulo_grafico %||% "")) p$titulo_grafico else titulo_padrao,
        parametros = c(papeis, list(
          nivel_confianca = p$nivel_confianca,
          # A figura é a da ClaRa; o tema fica registrado para o molde antigo.
          tema = "minimal",
          titulo_grafico = p$titulo_grafico %||% "",
          rotulo_x = p$rotulo_x %||% "",
          rotulo_y = p$rotulo_y %||% ""
        ), if (fatorial) list(rotulo_b = p$rotulo_b %||% "")),
        saidas_disponiveis = c("narrativa", "tabela", if (fatorial) "medias", "celulas",
                               "efeito", "comparacoes", "grafico", "grafico_combinacoes",
                               "pressupostos", "diagnosticos"),
        resultado_resumo = anova2_clara_resumo(r)
      )
    })

    invisible(list(
      resultado = result_rv,
      grafico = grafico_principal,
      estado_execucao = estado_execucao,
      estado_execucao_ui = exec_ctrl$estado,
      execucao_atualizada = exec_ctrl$atualizada
    ))
  })
}
