# Módulo: duas proporções e McNemar, pela ClaRa.
# As duas telas comparam a proporção de um evento em duas situações:
#   "duas"     dois grupos independentes (fêmeas e machos);
#   "mcnemar"  duas medidas do mesmo indivíduo (antes e depois, ou dois exames
#              no mesmo peixe).
# Seguem o contrato das telas que vão para o Projeto R: Base Compartilhada ou
# Derivada -> Executar -> Registrar -> Comunicação. A tela monta a chamada de
# comparar_proporcoes() com a função do exportador
# (exportacao_duas_clara_chamada()) e a avalia. Os dados vêm de três fontes,
# como no qui-quadrado: uma linha por observação (ou por par), contagens numa
# coluna ou a tabela 2 x 2 digitada, que no projeto vira a planilha.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

duas_tipo_execucao <- function(tipo) c(duas = "proporcao_duas", mcnemar = "mcnemar")[[tipo]]

# As duas colunas da tabela 2 x 2: linhas (grupos ou antes) e colunas
# (resposta ou depois).
duas_colunas <- function(p, tipo) {
  if (identical(tipo, "mcnemar")) c(p$antes, p$depois) else c(p$grupos, p$resposta)
}

# A tabela das escolhas da tela, sem a ClaRa: serve para conferir a base e para
# escolher o teste. No McNemar, linhas e colunas têm as mesmas categorias.
duas_tabela <- function(df, p, tipo) {
  valores <- lapply(duas_colunas(p, tipo), function(coluna) as.factor(df[[coluna]]))
  pesos <- if (nzchar(p$frequencia)) as.numeric(df[[p$frequencia]]) else rep(1, nrow(df))
  usar <- !is.na(valores[[1]]) & !is.na(valores[[2]]) & !is.na(pesos) & pesos > 0
  niveis <- lapply(valores, function(x) levels(droplevels(x[usar])))
  if (identical(tipo, "mcnemar")) {
    ordem <- union(levels(valores[[1]]), levels(valores[[2]]))
    niveis <- rep(list(ordem[is.element(ordem, unlist(niveis))]), 2)
  }
  tabela <- tapply(pesos[usar], list(factor(valores[[1]][usar], niveis[[1]]),
                                     factor(valores[[2]][usar], niveis[[2]])), sum)
  tabela[is.na(tabela)] <- 0
  tabela
}

# O teste que a tela escreve na chamada. No automático: nas duas proporções, a
# regra de Cochran, como no qui-quadrado; no McNemar, o qui-quadrado com pelo
# menos 25 pares discordantes e o exato com menos.
duas_escolher_teste <- function(tabela, teste, tipo) {
  if (!identical(teste, "auto")) return(teste)
  if (!identical(tipo, "mcnemar")) return(qui_escolher_teste(tabela, teste))
  if (sum(tabela) - sum(diag(tabela)) >= 25) "qui_quadrado" else "exato"
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
duas_validar <- function(df, p, tipo) {
  pares <- identical(tipo, "mcnemar")
  colunas <- duas_colunas(p, tipo)
  if (!all(nzchar(colunas))) return(if (pares) "Escolha as duas medidas." else "Escolha a resposta e os grupos.")
  colunas <- c(colunas, if (nzchar(p$frequencia)) p$frequencia)
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("Escolha colunas diferentes.")
  if (nzchar(p$frequencia)) {
    contagens <- df[[p$frequencia]]
    if (!is.numeric(contagens) || any(contagens < 0, na.rm = TRUE) ||
        any(contagens != round(contagens), na.rm = TRUE))
      return(paste0("A coluna '", p$frequencia, "' deve trazer contagens: números inteiros, de zero para cima."))
  }
  tabela <- duas_tabela(df, p, tipo)
  if (!length(tabela)) return("A tabela está vazia: não há contagens para comparar.")
  lista <- function(x) paste0(paste(utils::head(x, 6L), collapse = ", "), if (length(x) > 6L) "...")
  filtrar <- "Em Preparar Bases Derivadas, filtre só as duas que interessam."
  if (pares) {
    if (nrow(tabela) != 2L) return(sprintf(
      "As duas medidas precisam das mesmas duas categorias; aqui há %d (%s). %s",
      nrow(tabela), lista(rownames(tabela)), if (nrow(tabela) > 2L) filtrar else ""))
    if (sum(tabela) == sum(diag(tabela)))
      return("Nenhum par mudou de uma medida para a outra: não há o que testar.")
  } else {
    if (nrow(tabela) != 2L) return(sprintf(
      "São precisos dois grupos; '%s' tem %d (%s). %s", p$grupos, nrow(tabela), lista(rownames(tabela)),
      if (nrow(tabela) > 2L) paste(filtrar, "Para comparar todos os grupos, use o Qui-quadrado de independência.") else ""))
    if (ncol(tabela) != 2L) return(sprintf(
      "A resposta precisa de duas categorias; '%s' tem %d (%s). %s", p$resposta, ncol(tabela),
      lista(colnames(tabela)), if (ncol(tabela) > 2L) filtrar else ""))
  }
  if (!is.element(p$evento, colnames(tabela))) return("Escolha a categoria cuja proporção interessa.")
  NULL
}

# Os parâmetros com o que depende dos dados: o teste escolhido e os nomes das
# linhas da tabela (os grupos, ou as categorias do McNemar).
duas_completar <- function(df, p, tipo) {
  tabela <- duas_tabela(df, p, tipo)
  p$teste_usado <- duas_escolher_teste(tabela, p$teste, tipo)
  p$niveis <- rownames(tabela)
  p
}

# A análise da ClaRa com a base da tela. O teste usado fica nos parâmetros, e
# é ele que o projeto escreve.
duas_clara_rodar <- function(df, parametros) {
  tipo <- if (is.null(parametros$antes)) "duas" else "mcnemar"
  parametros <- duas_completar(df, parametros, tipo)
  item <- list(tipo = duas_tipo_execucao(tipo), parametros = parametros)
  clara_tela_rodar(exportacao_duas_clara_chamada(item, "tela"), df, parametros)
}

# As duas variáveis que a tela sugere ao abrir a base: as de duas categorias,
# com as de texto antes dos números; no McNemar, um par com as mesmas
# categorias.
duas_sugerir <- function(df, candidatas, tipo) {
  valores <- lapply(stats::setNames(candidatas, candidatas), function(v) unique(as.character(stats::na.omit(df[[v]]))))
  binarias <- candidatas[lengths(valores) == 2L]
  texto <- vapply(binarias, function(v) !is.numeric(df[[v]]), logical(1))
  binarias <- c(binarias[texto], binarias[!texto])
  if (identical(tipo, "mcnemar")) {
    for (v in binarias) {
      par <- setdiff(Filter(function(o) setequal(valores[[o]], valores[[v]]), binarias), v)
      if (length(par)) return(c(v, par[1]))
    }
  }
  unique(c(binarias, candidatas))[1:2]
}

mod_proporcoes_ui <- function(id, tipo) {
  ns <- NS(id)
  pares <- identical(tipo, "mcnemar")
  celula <- function(conteudo) div(style = "flex:1; min-width:0;", conteudo)
  linha <- function(...) div(style = "display:flex; gap:6px; align-items:flex-end;", ...)
  # A tabela 2 x 2 para digitar. No McNemar, as categorias são as mesmas nas
  # duas medidas, e basta escrevê-las uma vez.
  grade <- if (pares) tagList(
    textInput(ns("man_linhas"), "Nome da primeira medida:", placeholder = "ex.: Histologia"),
    textInput(ns("man_colunas"), "Nome da segunda medida:", placeholder = "ex.: PCR"),
    linha(celula(textInput(ns("col_1"), "Categoria 1:", placeholder = "ex.: negativo", width = "100%")),
          celula(textInput(ns("col_2"), "Categoria 2:", placeholder = "ex.: positivo", width = "100%"))),
    helpText("Quantos indivíduos deram cada combinação:"),
    uiOutput(ns("grade_pares"))
  ) else tagList(
    textInput(ns("man_linhas"), "Nome dos grupos (linhas):", placeholder = "ex.: Sexo"),
    textInput(ns("man_colunas"), "Nome da resposta (colunas):", placeholder = "ex.: Condição"),
    linha(celula(div(class = "small fw-bold pb-3", "Grupo \\ Categoria")),
          celula(textInput(ns("col_1"), NULL, placeholder = "Categoria 1", width = "100%")),
          celula(textInput(ns("col_2"), NULL, placeholder = "Categoria 2", width = "100%"))),
    lapply(1:2, function(i) linha(
      celula(textInput(ns(paste0("lin_", i)), NULL, placeholder = paste("Grupo", i), width = "100%")),
      celula(numericInput(ns(paste0("cel_", i, "_1")), NULL, value = 0, min = 0, step = 1, width = "100%")),
      celula(numericInput(ns(paste0("cel_", i, "_2")), NULL, value = 0, min = 0, step = 1, width = "100%")))),
    helpText("Digite as contagens de cada célula, sem os totais.")
  )
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = "grid-template-columns: 3fr 6fr 2.5fr !important; align-items:start !important;",

      # Coluna 1: a fonte dos dados, o evento, o teste e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header(if (pares) "Configuração — McNemar" else "Configuração — Duas proporções"),
          card_body(
            style = "padding: 12px 15px;",
            radioButtons(ns("fonte"), "Como estão os dados?",
                         choices = stats::setNames(c("vars", "tidy", "manual"),
                           c(if (pares) "Uma linha por indivíduo" else "Uma linha por observação",
                             "Tabela já contada", "Digitar a tabela")),
                         selected = "vars"),
            conditionalPanel(
              condition = sprintf("input['%s'] != 'manual'", ns("fonte")),
              if (pares) tagList(
                selectInput(ns("var_1"), "Primeira medida (antes):", choices = NULL),
                selectInput(ns("var_2"), "Segunda medida (depois):", choices = NULL)
              ) else tagList(
                selectInput(ns("var_2"), "Resposta (duas categorias):", choices = NULL),
                selectInput(ns("var_1"), "Grupos (dois):", choices = NULL)
              )
            ),
            conditionalPanel(
              condition = sprintf("input['%s'] == 'tidy'", ns("fonte")),
              selectInput(ns("frequencia"), "Coluna das contagens:", choices = NULL)
            ),
            conditionalPanel(condition = sprintf("input['%s'] == 'manual'", ns("fonte")), grade),
            selectInput(ns("evento"), "Proporção de qual categoria?", choices = NULL, selectize = FALSE),
            textInput(ns("rotulo_evento"), "Como chamá-la no texto (opcional):",
                      placeholder = "ex.: peixes infectados"),
            selectInput(ns("hipotese"), "Hipótese: a proporção…",
                        choices = c("difere (bilateral)" = "bilateral"), selectize = FALSE),
            helpText("A unilateral se decide no planejamento, antes de ver os dados."),
            selectInput(ns("teste"), "Teste:",
                        choices = if (pares) c("Automático, pelos pares discordantes" = "auto",
                                               "Qui-quadrado de McNemar" = "qui_quadrado",
                                               "Exato de McNemar" = "exato") else
                                             c("Automático, pela regra de Cochran" = "auto",
                                               "Qui-quadrado (duas proporções)" = "qui_quadrado",
                                               "Exato de Fisher" = "exato")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"), selected = "0.95"),
            if (pares) tagList(
              textInput(ns("rotulo_1"), "Rótulo da primeira medida (opcional):", placeholder = "ex.: Histologia"),
              textInput(ns("rotulo_2"), "Rótulo da segunda medida (opcional):", placeholder = "ex.: PCR")
            ) else tagList(
              textInput(ns("rotulo_2"), "Rótulo da resposta (opcional):", placeholder = "ex.: Infecção"),
              textInput(ns("rotulo_1"), "Rótulo dos grupos (opcional):", placeholder = "ex.: Sexo")
            ),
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
          card_body(plotOutput(ns("grafico"), height = "320px"))),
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
            if (pares) tagList(
              tags$li("O teste diz se a proporção muda entre duas medidas do mesmo indivíduo: antes e depois, ou dois exames."),
              tags$li("Só os pares discordantes, os que mudaram, informam o teste. Com menos de 25, o automático usa o exato."),
              tags$li("A diferença é a segunda medida menos a primeira, em pontos percentuais, com o intervalo de confiança."),
              tags$li("O g de Cohen mede o quanto os discordantes se afastam de uma divisão meio a meio."),
              tags$li("No antes e depois, sem um grupo controle, o tempo também pode explicar a mudança."),
              tags$li("Cada indivíduo entra uma vez só. Para grupos diferentes de indivíduos, use Duas proporções.")
            ) else tagList(
              tags$li("O teste diz se a proporção da categoria escolhida difere entre dois grupos independentes."),
              tags$li("A diferença é o primeiro grupo menos o segundo, em pontos percentuais. O intervalo mostra o quanto ela ainda pode variar."),
              tags$li("Se as frequências esperadas forem pequenas (regra de Cochran), o automático usa o exato de Fisher."),
              tags$li("O V de Cramér mede a força da associação, de 0 (nenhuma) a 1."),
              tags$li("Com muitas observações, uma diferença pequena também dá p baixo: leia o tamanho dela."),
              tags$li("Cada observação entra uma vez só. Para duas medidas do mesmo indivíduo, use o McNemar.")
            ))
        )
      )
    )
  )
}

mod_proporcoes_server <- function(id, tipo, data_rv, import_info) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns
    pares <- identical(tipo, "mcnemar")
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)
    fonte <- reactive(input$fonte %||% "vars")

    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      candidatas <- names(df)[vapply(df, function(x)
        is.element(length(unique(x[!is.na(x)])), 2:30), logical(1))]
      if (length(candidatas) < 2L) candidatas <- names(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      manter <- function(atual, escolhas, padrao) if (!is.null(atual) && is.element(atual, escolhas)) atual else padrao
      sugeridas <- duas_sugerir(df, candidatas, tipo)
      if (!pares) sugeridas <- rev(sugeridas)
      contagens <- c(intersect(c("n", "contagem", "frequencia", "Freq"), numericas), numericas)
      updateSelectInput(session, "var_1", choices = candidatas,
                        selected = manter(isolate(input$var_1), candidatas, sugeridas[1]))
      updateSelectInput(session, "var_2", choices = candidatas,
                        selected = manter(isolate(input$var_2), candidatas, sugeridas[2]))
      updateSelectInput(session, "frequencia", choices = numericas,
                        selected = manter(isolate(input$frequencia), numericas, contagens[1]))
    })

    # A tabela digitada: os nomes que faltam ganham um padrão.
    escrito <- function(id, padrao) {
      x <- trimws(input[[id]] %||% "")
      if (nzchar(x)) x else padrao
    }
    nomes_categorias <- reactive(c(escrito("col_1", "Categoria 1"), escrito("col_2", "Categoria 2")))
    if (pares) output$grade_pares <- renderUI({
      # As células guardam o que foi escrito quando um nome muda.
      categorias <- nomes_categorias()
      medidas <- c(escrito("man_linhas", "Primeira medida"), escrito("man_colunas", "Segunda medida"))
      tagList(lapply(1:2, function(i) lapply(1:2, function(j) {
        id <- paste0("cel_", i, "_", j)
        numericInput(ns(id), sprintf("%s: %s; %s: %s", medidas[1], categorias[i], medidas[2], categorias[j]),
                     value = isolate(input[[id]]) %||% 0, min = 0, step = 1, width = "100%")
      })))
    })
    digitada <- reactive({
      colunas <- nomes_categorias()
      linhas <- if (pares) colunas else c(escrito("lin_1", "Grupo 1"), escrito("lin_2", "Grupo 2"))
      validate(need(!anyDuplicated(linhas) && !anyDuplicated(colunas),
                    "Dois grupos ou duas categorias têm o mesmo nome. Dê um nome a cada um."))
      m <- matrix(0, 2, 2, dimnames = list(linhas, colunas))
      for (i in 1:2) for (j in 1:2) {
        x <- input[[paste0("cel_", i, "_", j)]]
        m[i, j] <- if (is.null(x) || is.na(x)) 0 else as.numeric(x)
      }
      qui_tabela_digitada(m, escrito("man_linhas", if (pares) "antes" else "grupo"),
                          escrito("man_colunas", if (pares) "depois" else "categoria"))
    })
    base_analise <- reactive({
      if (identical(fonte(), "manual")) digitada() else { req(data_rv()); data_rv() }
    })
    # As colunas da análise: linhas da tabela, colunas da tabela e contagens.
    colunas <- reactive({
      if (identical(fonte(), "manual")) return(names(digitada()))
      c(input$var_1 %||% "", input$var_2 %||% "",
        if (identical(fonte(), "tidy")) input$frequencia %||% "" else "")
    })

    # As categorias da resposta (no McNemar, as das duas medidas). Com duas, a
    # tela sugere a segunda, à vista, para o pesquisador conferir.
    niveis_de <- function(quais) {
      df <- base_analise()
      req(all(is.element(quais, names(df))))
      niveis <- unique(unlist(lapply(quais, function(v) levels(droplevels(as.factor(df[[v]]))))))
      if (length(niveis) > 30L) character() else niveis
    }
    categorias <- reactive(niveis_de(if (pares) colunas()[1:2] else colunas()[2]))
    observeEvent(categorias(), {
      opcoes <- categorias()
      atual <- isolate(input$evento)
      updateSelectInput(session, "evento", choices = opcoes,
                        selected = if (!is.null(atual) && is.element(atual, opcoes)) atual else
                          opcoes[min(2L, length(opcoes))])
    })
    # Um rótulo escrito vale para a categoria ou a variável que estava
    # escolhida: na troca, ele é limpo, para o relatório não chamar machos de
    # fêmeas.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("evento", "rotulo_evento")
    limpar_na_troca("var_1", "rotulo_1")
    limpar_na_troca("var_2", "rotulo_2")

    # A hipótese unilateral diz o lado pelo nome do grupo ou da medida.
    lado <- reactive({
      if (!pares) return(niveis_de(colunas()[1])[1])
      if (identical(fonte(), "manual")) return(escrito("rotulo_2", escrito("man_colunas", "depois")))
      escrito("rotulo_2", colunas()[2])
    })
    observeEvent(lado(), {
      onde <- lado(); req(length(onde) == 1L, !is.na(onde), nzchar(onde))
      updateSelectInput(session, "hipotese", selected = isolate(input$hipotese) %||% "bilateral",
        choices = stats::setNames(c("bilateral", "maior", "menor"),
          c(if (pares) "muda entre as medidas (bilateral)" else "difere entre os grupos (bilateral)",
            paste("é maior em", onde), paste("é menor em", onde))))
    })

    # As escolhas da tela numa lista só: vão para o registro da execução e
    # para a chamada da ClaRa. grupo, sucesso, desenho, variavel_1 e
    # variavel_2 servem ao projeto com várias análises, que ainda usa
    # trilha_proporcao_duas() e trilha_mcnemar().
    parametros <- reactive({
      manual <- identical(fonte(), "manual")
      quais <- colunas()
      rotulo <- function(id, digitado) {
        x <- trimws(input[[id]] %||% "")
        if (nzchar(x) || !manual) x else trimws(input[[digitado]] %||% "")
      }
      confianca <- as.numeric(input$confianca %||% "0.95")
      c(if (pares) list(antes = quais[1], depois = quais[2],
                        rotulo_antes = rotulo("rotulo_1", "man_linhas"),
                        rotulo_depois = rotulo("rotulo_2", "man_colunas"),
                        variavel_1 = quais[1], variavel_2 = quais[2])
        else list(resposta = quais[2], grupos = quais[1],
                  rotulo_resposta = rotulo("rotulo_2", "man_colunas"),
                  rotulo_grupos = rotulo("rotulo_1", "man_linhas"),
                  grupo = quais[1], sucesso = input$evento %||% "", desenho = "independente"),
        list(frequencia = quais[3], evento = input$evento %||% "",
             rotulo_evento = trimws(input$rotulo_evento %||% ""),
             teste = input$teste %||% "auto", hipotese = input$hipotese %||% "bilateral",
             titulo_grafico = trimws(input$titulo_grafico %||% ""),
             nivel_confianca = confianca, confianca = confianca, correcao = FALSE, fonte = fonte()),
        if (manual) list(tabela_digitada = digitada()))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(all(nzchar(duas_colunas(p, tipo))))
      list(revisao_dados = if (identical(p$fonte, "manual")) 0L else as.integer(revisao_execucao()),
           parametros = p)
    })

    calcular_resultado <- function() {
      df <- base_analise(); p <- parametros(); req(df)
      problema <- duas_validar(df, p, tipo)
      validate(need(is.null(problema), problema))
      r <- tryCatch(duas_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r$base <- df
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = if (pares) "O McNemar" else "A análise de duas proporções",
      gatilho_rv = gatilho_execucao
    )
    item_do <- function(r) list(tipo = duas_tipo_execucao(tipo), parametros = r$parametros)

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("amostra", "teste", "proporcoes", "pares", "efeito")], use.names = FALSE)
      efeito <- r$efeito
      casas <- if (pares) 2 else 3
      escolha <- if (pares) c(
        qui_quadrado = " Há pelo menos 25 pares discordantes: a tela usou o qui-quadrado de McNemar.",
        exato = " Há menos de 25 pares discordantes: a tela usou o teste exato de McNemar.") else c(
        qui_quadrado = " Pela regra de Cochran, as frequências esperadas bastam: a tela usou o qui-quadrado.",
        exato = " Pela regra de Cochran, as frequências esperadas são pequenas: a tela usou o teste exato de Fisher.")
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (comparar_proporcoes()).",
                    r$versao_clara, resultado$teste$teste)),
        if (identical(r$parametros$teste, "auto")) div(
          class = "alert alert-info py-2 small", icon("circle-info"), escolha[[r$parametros$teste_usado]]),
        clara_tela_titulo("Narrativa automática"),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Teste"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_teste)),
        clara_tela_titulo(if (pares) "Tabela dos pares" else "Tabela de contingência"),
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
      clara_tela_figura(exportacao_duas_clara_figura(item_do(r), "tela"), r$resultado)
    })

    # As mesmas chamadas do Projeto R, seguidas do R comum que roda por trás.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- item_do(r)
      paste(c(
        paste0("# ", if (pares) "O McNemar" else "Duas proporções",
               " em ClaRa: as mesmas chamadas do R/analise.R do Projeto R."),
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_duas_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_duas_clara_figura(item, "script"),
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
      nomes <- r$resultado$nomes
      list(
        analise_id = duas_tipo_execucao(tipo),
        tipo = duas_tipo_execucao(tipo),
        titulo = if (pares) paste0("McNemar: ", nomes$rotulo_evento, ", ", nomes$rotulo_antes, " e ", nomes$rotulo_depois)
          else paste("Duas proporções:", nomes$rotulo_evento, "por", nomes$rotulo_grupos),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "diagnosticos", "console"),
        resultado_resumo = list(
          estatistica = as.numeric(r$resultado$teste$estatistica),
          p_valor = as.numeric(r$resultado$teste$p),
          diferenca = as.numeric(r$resultado$diferenca$diferenca),
          n = as.integer(r$resultado$amostra$n)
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
