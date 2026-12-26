# Módulo: variâncias, pela ClaRa.
# A pergunta é a própria variação: o desvio padrão difere de um valor de
# referência (tipo "uma", qui-quadrado) ou difere entre dois grupos (tipo
# "duas", teste F)? As duas telas rodam comparar_variancias(), que mostra sempre
# os dois caminhos: o que supõe distribuição normal e o que não a supõe (Levene
# centrado na mediana e Bonett).
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_variancias_clara_chamada()). Os parâmetros guardam os nomes que o
# projeto com várias análises lê: variavel e desvio_hipotetico numa, resposta e
# grupo na outra.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

variancias_tipo_execucao <- function(tipo) {
  if (identical(tipo, "uma")) "qui_quadrado_variancia" else "teste_f_variancias"
}

# O caminho que vai escrito no projeto. No automático, quem decide é o
# Shapiro-Wilk, como o Levene na ANOVA de um fator: com a normalidade rejeitada
# (em qualquer dos grupos), ou sem como testá-la, conclui o caminho que não a
# supõe.
variancias_escolher_normalidade <- function(resultado, normalidade, nivel_confianca) {
  switch(normalidade,
    sim = TRUE,
    nao = FALSE,
    {
      p <- resultado$pressupostos$p
      !anyNA(p) && all(p >= 1 - nivel_confianca)
    })
}

# A análise da ClaRa com a base da tela. A escolha do caminho fica guardada em
# normalidade_usada.
variancias_clara_rodar <- function(df, parametros, tipo = "duas") {
  item <- function(p) list(tipo = variancias_tipo_execucao(tipo), parametros = p)
  if (is.null(parametros$normalidade_usada)) {
    primeira <- clara_tela_avaliar(exportacao_variancias_clara_chamada(item(parametros), "tela"),
                                   list(base = df))
    parametros$normalidade_usada <- variancias_escolher_normalidade(
      primeira, parametros$normalidade %||% "auto", parametros$nivel_confianca %||% .95)
  }
  chamada <- exportacao_variancias_clara_chamada(item(parametros), "tela")
  resultado <- clara_tela_avaliar(chamada, list(base = df))
  parametros$casas <- variancias_casas(resultado$resumo$dp)
  clara_tela_rodar(chamada, df, parametros, tipo = tipo, casas = parametros$casas)
}

# As casas decimais do desvio padrão, pelo tamanho do menor deles: três
# algarismos, até duas casas (269; 14,6; 1,46; 0,36) e mais nos muito pequenos.
variancias_casas <- function(dp) {
  casas <- 2 - floor(log10(min(dp)))
  as.integer(max(0, if (min(dp) >= 0.1) min(casas, 2) else min(casas, 6)))
}

variancias_clara_figura <- function(r) {
  item <- list(tipo = variancias_tipo_execucao(r$tipo), parametros = r$parametros)
  clara_tela_figura(exportacao_variancias_clara_figura(item, "tela"), r$resultado)
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
variancias_validar <- function(df, q) {
  colunas <- c(q$resposta, q$grupo)
  if (any(!nzchar(colunas))) return("Escolha a resposta e o grupo.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A resposta e o grupo são colunas diferentes.")
  if (!is.numeric(df[[q$resposta]])) return("A resposta precisa ser numérica. Confira o tipo da coluna no preparo.")
  if (q$uma && !(is.finite(q$referencia) && q$referencia > 0))
    return("Escreva o desvio padrão de referência: um número maior que zero, na unidade da medida.")
  NULL
}

mod_variancias_ui <- function(id, tipo) {
  ns <- NS(id)
  uma <- identical(tipo, "uma")
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste(
        "grid-template-columns: 3fr 6fr 2.5fr !important;",
        "align-items:start !important;"
      ),

      # Coluna 1: as variáveis, o caminho e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header(if (uma) "Configuração — Uma variância" else "Configuração — Duas variâncias"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            if (uma) tagList(
              numericInput(ns("dp_referencia"), "Desvio padrão de referência:", value = NA, min = 0),
              helpText("Na unidade da medida. Ele vem de uma norma, da literatura ou da meta do processo,",
                       "e é escolhido antes de olhar os dados. Se a sua referência for uma variância, use a",
                       "raiz quadrada dela.")
            ) else selectInput(ns("grupo"), "Grupo (dois níveis):", choices = NULL),
            radioButtons(ns("normalidade"), "Supor distribuição normal?",
                         choices = stats::setNames(c("auto", "sim", "nao"), c(
                           "Automático, pelo Shapiro-Wilk",
                           if (uma) "Sim: qui-quadrado" else "Sim: teste F",
                           if (uma) "Não: método de Bonett" else "Não: Levene e Bonett"))),
            radioButtons(ns("alternativa"), "Hipótese alternativa:",
                         choices = stats::setNames(c("two.sided", "greater", "less"),
                           if (uma) c("O DP difere da referência", "O DP é maior", "O DP é menor") else
                             c("As variâncias diferem", "A do primeiro grupo é maior", "A do primeiro grupo é menor"))),
            uiOutput(ns("ordem_ui")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da resposta (opcional):", placeholder = "ex.: Peso (g)"),
            if (!uma) textInput(ns("rotulo_grupos"), "Rótulo do grupo (opcional):", placeholder = "ex.: Origem"),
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
        nav_panel(title = "Os dois caminhos", icon = icon("code-branch"),
          card_body(uiOutput(ns("caminhos_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "480px"))),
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
          tags$ol(style = "padding-left:16px; margin:0;",
            tags$li(strong("Quer comparar médias? "), "Então não comece por aqui: a variância é um pressuposto, e o teste t e a ANOVA já a conferem com o Levene. Esta tela serve quando a pergunta é a própria variação: a uniformidade de um lote, a regularidade das capturas, a precisão de um instrumento."),
            tags$li(if (uma) "O qui-quadrado depende muito da distribuição normal, mesmo com muitos dados. Sem ela, vale o método de Bonett." else
              "O teste F depende muito da distribuição normal, mesmo com muitos dados. Sem ela, vale o Levene centrado na mediana, com o intervalo de Bonett."),
            tags$li("O teste se faz com a variância, mas leia o desvio padrão (DP): ele está na unidade da medida."),
            if (!uma) tags$li("Médias muito diferentes? O DP costuma crescer com a média. O coeficiente de variação (CV) compara a variação relativa; só vale em medidas que começam do zero, como peso e comprimento. Para testá-la, crie o logaritmo da resposta em Preparar Dados e compare a variância dele."),
            tags$li("Não achar evidência não prova que a variação é igual. O intervalo mostra que diferenças ainda são compatíveis com os dados."),
            tags$li("Um valor extremo sozinho aumenta o DP. Confira os pontos na figura."))
        )
      )
    )
  )
}

mod_variancias_server <- function(id, dados_rv, tipo) {
  uma <- identical(tipo, "uma")
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(dados_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas de cada papel. A troca de base mantém a escolha, se a coluna
    # ainda existe; sem ela, medidas antes de códigos e de anos.
    observe({
      df <- dados_rv(); req(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      niveis <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      codigos <- grep("^id_|_id$|^id$|^ano$|^mes$|^dia$|^amostra$|^numero$|^ordem$|^repeticao$", numericas, value = TRUE, ignore.case = TRUE)
      medidas <- setdiff(numericas[niveis[numericas] > 10L], codigos)
      escolher <- function(campo, opcoes, padrao) {
        validas <- intersect(c(isolate(input[[campo]]), padrao, opcoes), opcoes)
        updateSelectInput(session, campo, choices = opcoes, selected = if (length(validas)) validas[1] else character())
      }
      escolher("resposta", numericas, medidas)
      if (!uma) escolher("grupo", names(df)[niveis == 2L], character())
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("resposta", "rotulo_resposta")
    if (!uma) limpar_na_troca("grupo", "rotulo_grupos")

    # Qual é o primeiro grupo: a razão e a hipótese unilateral dependem disso.
    output$ordem_ui <- renderUI({
      req(!uma)
      df <- dados_rv(); grupo <- input$grupo %||% ""
      if (!is.element(grupo, names(df))) return(
        helpText("Esta base não tem uma coluna com exatamente dois grupos. Filtre dois deles numa base derivada."))
      niveis <- levels(droplevels(as.factor(df[[grupo]])))
      helpText(sprintf("O primeiro grupo é %s; o segundo, %s.", niveis[1], niveis[2]))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      rotulo <- function(campo) trimws(input[[campo]] %||% "")
      c(if (uma) list(variavel = input$resposta %||% "",
                      desvio_hipotetico = as.numeric(input$dp_referencia %||% NA_real_)) else
          list(resposta = input$resposta %||% "", grupo = input$grupo %||% ""),
        list(normalidade = input$normalidade %||% "auto",
             alternativa = input$alternativa %||% "two.sided",
             rotulo_resposta = rotulo("rotulo_resposta")),
        if (!uma) list(rotulo_grupos = rotulo("rotulo_grupos")),
        list(titulo_grafico = rotulo("titulo_grafico"),
             nivel_confianca = as.numeric(input$confianca %||% "0.95")))
    })
    item_de <- function(p) list(tipo = variancias_tipo_execucao(tipo), parametros = p)

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(if (uma) p$variavel else p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- dados_rv(); p <- parametros(); req(df)
      problema <- variancias_validar(df, exportacao_variancias_clara_parametros(item_de(p)))
      validate(need(is.null(problema), problema))
      r <- tryCatch(variancias_clara_rodar(df, p, tipo), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = if (uma) "O teste de uma variância" else "A comparação de duas variâncias",
      gatilho_rv = gatilho_execucao
    )

    # Os dois caminhos levam à mesma conclusão?
    concordam <- function(r) {
      length(unique(r$resultado$caminhos$p < 1 - r$resultado$nomes$confianca)) == 1L
    }
    # Que caminho concluiu e quem o escolheu, em uma linha.
    texto_caminho <- function(r) {
      normal <- isTRUE(r$parametros$normalidade_usada)
      menor <- min(r$resultado$pressupostos$p)
      motivo <- if (!identical(r$parametros$normalidade, "auto")) "escolha sua" else
        if (is.na(menor)) "o Shapiro-Wilk não se aplica a esta amostra" else
          sprintf("Shapiro-Wilk%s: %s", if (uma) "" else ", o menor p dos dois grupos",
                  clara::formatar_p(menor, no_texto = TRUE))
      sprintf("%s (%s).", if (normal) "Caminho que supõe distribuição normal" else
        "Caminho que não supõe distribuição normal", motivo)
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      efeito <- r$efeito
      numero <- clara::formatar_numero
      frases <- unlist(textos[c("teste", "efeito", "precisao")], use.names = FALSE)
      rejeitada <- any(resultado$pressupostos$p < 1 - resultado$nomes$confianca, na.rm = TRUE)
      # Vermelho quando o caminho escolhido depende do pressuposto rejeitado.
      grave <- rejeitada && isTRUE(resultado$nomes$normalidade)
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s (comparar_variancias()).", r$versao_clara,
                    exportacao_variancias_clara_parametros(item_de(r$parametros))$nome_teste)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (nzchar(textos$cv %||% "")) div(class = "alert alert-info py-2 small",
            icon("scale-unbalanced"), " ", clara_frases_html(textos$cv)),
        div(class = paste("alert py-2 small", if (grave) "alert-danger" else "alert-warning"),
            clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("O teste"),
        flextable::htmltools_value(clara::exibir_teste(resultado, casas = r$parametros$casas, tema = "cinza", nota = textos$nota_teste)),
        div(class = "small text-muted mb-2", texto_caminho(r)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = numero(efeito$valor, 2),
          IC = ifelse(is.na(efeito$ic_inf), "", paste(numero(efeito$ic_inf, 2), "a", numero(efeito$ic_sup, 2))),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo(if (uma) "Resumo da amostra" else "Resumo de cada grupo"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, casas = r$parametros$casas, tema = "cinza", nota = textos$nota_tabela))
      )
    })

    # Os dois caminhos, lado a lado.
    output$caminhos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      caminhos <- r$resultado$caminhos
      numero <- clara::formatar_numero
      # A razão das variâncias vira a dos desvios padrão, a que se lê.
      raiz <- if (uma) identity else sqrt
      tagList(
        clara_tela_titulo("Com e sem supor distribuição normal"),
        clara_tela_tabela(data.frame(
          Teste = caminhos$teste,
          `Supõe normalidade` = ifelse(caminhos$supoe_normal, "sim", "não"),
          Papel = caminhos$papel,
          Estatística = if (uma) paste(ifelse(caminhos$supoe_normal, "χ² =", "z ="), numero(caminhos$estatistica, 2)) else
            paste("F =", numero(caminhos$f, 2)),
          GL = if (uma) ifelse(is.na(caminhos$gl), "", caminhos$gl) else paste(caminhos$gl1, caminhos$gl2, sep = "; "),
          p = clara::formatar_p(caminhos$p),
          IC = paste(numero(raiz(caminhos$ic_inf), if (uma) r$parametros$casas else 2), "a",
                     numero(raiz(caminhos$ic_sup), if (uma) r$parametros$casas else 2)),
          check.names = FALSE)),
        div(class = "small text-muted mt-1",
            if (uma) "O IC é o do desvio padrão." else
              "O IC é o da razão dos desvios padrão: o do teste F e, ao lado do Levene, o de Bonett."),
        div(class = paste("alert py-2 small mt-2", if (concordam(r)) "alert-secondary" else "alert-danger"),
            clara_frases_html(unclass(r$textos)$conferencia)),
        div(class = "small", texto_caminho(r),
            " Escolha o caminho pelos dados e pela figura, e não pelo menor p.")
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      variancias_clara_figura(r)
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      tagList(
        clara_tela_titulo("Pressuposto do caminho com distribuição normal"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = clara::formatar_numero(pressupostos$estatistica, 3),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2",
            "Com poucos dados, o Shapiro-Wilk quase não detecta desvios; com muitos, detecta até os pequenos. ",
            "Olhe também o gráfico Q-Q. A independência das observações não se testa: ela vem do delineamento."),
        plotOutput(session$ns("qq"), height = "360px"),
        if (!uma) plotOutput(session$ns("residuos"), height = "340px")
      )
    })
    output$qq <- renderPlot({
      r <- resultado_rv(); req(r)
      clara::grafico_qq(r$resultado)
    })
    output$residuos <- renderPlot({
      r <- resultado_rv(); req(r, !uma)
      clara::grafico_residuos(r$resultado)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- item_de(r$parametros)
      paste(c(
        "# Variâncias em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_variancias_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado$caminhos",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_variancias_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        sprintf("  escrever_resultados(casas = %d)", r$parametros$casas),
        "",
        "# ---- O R comum por trás de comparar_variancias() ----",
        "# (o mesmo que a chamada imprime com mostrar_codigo = TRUE)",
        clara_tela_codigo(r$chamada, dados_rv())
      ), collapse = "\n")
    })
    output$script <- renderText(codigo())

    # A execução que vai para o Projeto R.
    estado_execucao <- reactive({
      req(exec_ctrl$atualizada())
      r <- resultado_rv(); req(r)
      p <- r$parametros
      teste <- r$resultado$teste
      list(
        analise_id = variancias_tipo_execucao(tipo),
        tipo = variancias_tipo_execucao(tipo),
        titulo = if (uma) sprintf("Variância de %s contra um DP de %s", p$variavel,
                                  format(p$desvio_hipotetico, decimal.mark = ",")) else
          sprintf("Variâncias de %s por %s", p$resposta, p$grupo),
        parametros = p,
        saidas_disponiveis = c("narrativa", "descritivos", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(if (uma) teste$estatistica else teste$f),
          p_valor = as.numeric(teste$p),
          n = as.integer(r$resultado$amostra$usadas)
        ),
        codigo_r = codigo()
      )
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
