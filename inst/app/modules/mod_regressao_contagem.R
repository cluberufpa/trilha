# Módulo: contagens, pela ClaRa.
# A contagem (parasitos num peixe, larvas num arrasto) muda com o preditor? Uma
# tela só, que roda relacionar_variaveis(familia = ), da ClaRa, e mostra sempre
# as duas famílias: a regressão de Poisson e a binomial negativa.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_contagem_clara_chamada()). O tipo registrado é o da família que
# concluiu: regressao_poisson ou regressao_binomial_negativa.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

contagem_tipo_execucao <- function(familia) {
  if (identical(familia, "binomial_negativa")) "regressao_binomial_negativa" else "regressao_poisson"
}

# A família que vai escrita no projeto. No automático, quem decide é o teste da
# razão de verossimilhança entre as duas, como o Levene na ANOVA de um fator:
# com superdispersão, a binomial negativa; sem evidência dela, o Poisson.
contagem_escolher_familia <- function(resultado, familia, nivel_confianca) {
  if (!identical(familia, "auto")) return(familia)
  p <- resultado$familias$p
  if (length(p) == 1L && is.finite(p) && p < 1 - nivel_confianca) "binomial_negativa" else "poisson"
}

# A análise da ClaRa com a base da tela. A escolha da família fica guardada em
# familia_usada.
contagem_clara_rodar <- function(df, parametros) {
  item <- function(p) list(tipo = contagem_tipo_execucao(p$familia_usada), parametros = p)
  if (is.null(parametros$familia_usada)) {
    familia <- parametros$familia %||% "auto"
    if (identical(familia, "auto")) {
      primeira <- clara_tela_avaliar(
        exportacao_contagem_clara_chamada(item(c(parametros, familia_usada = "poisson")), "tela"),
        list(base = df))
      familia <- contagem_escolher_familia(primeira, familia, parametros$nivel_confianca %||% .95)
    }
    parametros$familia_usada <- familia
  }
  parametros$preditor_numerico <- is.numeric(df[[parametros$preditor]])
  clara_tela_rodar(exportacao_contagem_clara_chamada(item(parametros), "tela"), df, parametros,
                   tipo = contagem_tipo_execucao(parametros$familia_usada))
}

contagem_clara_figura <- function(r) {
  clara_tela_figura(exportacao_contagem_clara_figura(list(tipo = r$tipo, parametros = r$parametros), "tela"),
                    r$resultado)
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
contagem_validar <- function(df, p) {
  colunas <- c(p$resposta, p$preditor, p$esforco, p$ajuste)
  colunas <- colunas[nzchar(colunas)]
  if (!nzchar(p$resposta) || !nzchar(p$preditor)) return("Escolha a contagem e o preditor.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A contagem, o preditor, o esforço e o ajuste são colunas diferentes.")
  NULL
}

mod_regressao_contagem_ui <- function(id) {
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

      # Coluna 1: as variáveis, a família e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Contagens"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Contagem (número inteiro):", choices = NULL),
            selectInput(ns("preditor"), "Preditor (categorias ou número):", choices = NULL),
            uiOutput(ns("preditor_ui")),
            selectInput(ns("esforco"), "Esforço, área ou volume (opcional):", choices = c("Nenhum" = "")),
            conditionalPanel(
              sprintf("input['%s'] !== ''", ns("esforco")),
              helpText("Use o valor medido (horas, m², litros), e não o logaritmo: a ClaRa o calcula."),
              textInput(ns("rotulo_esforco"), "Nome de uma unidade do esforço:", placeholder = "ex.: hora")
            ),
            selectInput(ns("ajuste"), "Descontar o efeito de (opcional):", choices = c("Nenhum" = "")),
            radioButtons(ns("familia"), "Família da contagem:",
                         choices = c("Automática, pelo teste entre as duas" = "auto",
                                     "Poisson" = "poisson",
                                     "Binomial negativa" = "binomial_negativa")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da contagem (opcional):", placeholder = "ex.: Parasitos por peixe"),
            textInput(ns("rotulo_preditor"), "Rótulo do preditor (opcional):", placeholder = "ex.: Espécie"),
            conditionalPanel(
              sprintf("input['%s'] !== ''", ns("ajuste")),
              textInput(ns("rotulo_ajuste"), "Rótulo da variável descontada (opcional):", placeholder = "ex.: Local")
            ),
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
        nav_panel(title = "As duas famílias", icon = icon("code-branch"),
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
            tags$li(strong("É mesmo uma contagem? "), "Ela é um número inteiro, como 0, 3 ou 12. A CPUE e a densidade não são: use a contagem bruta e ponha as horas ou a área no esforço. Peso e comprimento vão para o teste t, a ANOVA ou a regressão linear."),
            tags$li(strong("Há um total conhecido? "), "Ovos eclodidos entre os incubados e peixes doentes entre os examinados são uma proporção. Calcule-a em cada unidade e compare-a, ou confira se as duas análises concordam."),
            tags$li("A razão de taxas (RT) diz quantas vezes a contagem média muda: 2 é o dobro; 0,5, a metade; 1, nenhuma mudança."),
            tags$li("O Poisson supõe que as contagens variam tanto quanto a média. Quase sempre elas variam mais, e o p dele sai pequeno demais. A binomial negativa estima essa variação."),
            tags$li("Muitos zeros não são excesso de zeros. Compare os observados com os que o modelo espera."),
            tags$li("Nenhuma das duas famílias corrige a falta de independência: vários peixes do mesmo tanque, ou visitas repetidas ao mesmo local."))
        )
      )
    )
  )
}

mod_regressao_contagem_server <- function(id, dados_rv) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(dados_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas de cada papel. A troca de base mantém a escolha, se a coluna
    # ainda existe. A primeira sugestão é uma contagem de verdade: inteira, sem
    # negativos e com mais de dois valores.
    observe({
      df <- dados_rv(); req(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      niveis <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      codigos <- grep("^id_|_id$|^id$|^ano$|^mes$|^dia$|^amostra$|^numero$|^ordem$|^repeticao$|^sitio$", names(df), value = TRUE, ignore.case = TRUE)
      contagem <- function(x) { x <- x[!is.na(x)]; length(x) > 0L && all(x >= 0 & x == round(x)) }
      contagens <- numericas[vapply(df[numericas], contagem, logical(1)) & niveis[numericas] > 2L]
      # Peso em g e comprimento em mm também podem vir inteiros: não são contagem.
      medidas <- grep("_(mm|cm|m|km|g|kg|mg|c|pct)$|^(peso|comprimento|largura|altura|temperatura|profundidade)", names(df), value = TRUE)
      contagens <- setdiff(contagens, c(codigos, medidas))
      # As contagens têm quase sempre um nome que diz isso.
      pelo_nome <- grep("contagem|numero|total|parasito|larva|riqueza|eclod|captura", contagens, value = TRUE, ignore.case = TRUE)
      escolher <- function(campo, opcoes, padrao, vazio = FALSE) {
        atual <- isolate(input[[campo]])
        validas <- intersect(c(atual, padrao, opcoes), opcoes)
        escolhida <- if (vazio && !is.element(atual %||% "", opcoes)) "" else if (length(validas)) validas[1] else character()
        updateSelectInput(session, campo, choices = if (vazio) c("Nenhum" = "", opcoes) else opcoes, selected = escolhida)
      }
      categorias <- names(df)[!is.element(names(df), numericas) & niveis >= 2L & niveis <= 12L]
      escolher("resposta", if (length(contagens)) c(contagens, setdiff(numericas, contagens)) else numericas,
               c(pelo_nome, contagens))
      escolher("preditor", names(df)[niveis >= 2L], setdiff(categorias, codigos))
      escolher("esforco", numericas, character(), vazio = TRUE)
      escolher("ajuste", names(df)[niveis >= 2L], character(), vazio = TRUE)
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("resposta", "rotulo_resposta")
    limpar_na_troca("preditor", "rotulo_preditor")
    limpar_na_troca("esforco", "rotulo_esforco")
    limpar_na_troca("ajuste", "rotulo_ajuste")

    # Categorias ou número: o modelo e a figura mudam com isso.
    output$preditor_ui <- renderUI({
      df <- dados_rv(); preditor <- input$preditor %||% ""
      req(is.element(preditor, names(df)))
      x <- df[[preditor]]
      if (is.numeric(x)) return(helpText(
        "Preditor numérico: a razão de taxas é a mudança a cada unidade dele. Se os números forem",
        "códigos de grupos, mude o tipo da coluna em Preparar Dados."))
      niveis <- levels(droplevels(as.factor(x)))
      helpText(sprintf("%d categorias. A de referência é %s.", length(niveis), niveis[1]))
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      texto <- function(campo) trimws(input[[campo]] %||% "")
      list(resposta = texto("resposta"), preditor = texto("preditor"),
           esforco = texto("esforco"), ajuste = texto("ajuste"),
           familia = input$familia %||% "auto",
           rotulo_resposta = texto("rotulo_resposta"), rotulo_preditor = texto("rotulo_preditor"),
           rotulo_esforco = if (nzchar(texto("esforco"))) texto("rotulo_esforco") else "",
           rotulo_ajuste = if (nzchar(texto("ajuste"))) texto("rotulo_ajuste") else "",
           titulo_grafico = texto("titulo_grafico"),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- dados_rv(); p <- parametros(); req(df)
      problema <- contagem_validar(df, p)
      validate(need(is.null(problema), problema))
      r <- tryCatch(contagem_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A regressão de contagem",
      gatilho_rv = gatilho_execucao
    )

    nome_familia <- function(familia) if (identical(familia, "poisson")) "Regressão de Poisson" else "Regressão binomial negativa"
    # Que família concluiu e quem a escolheu, em uma linha.
    texto_familia <- function(r) {
      familias <- r$resultado$familias
      motivo <- if (!identical(r$parametros$familia, "auto")) "escolha sua" else
        if (!is.finite(familias$p)) "as contagens não variam mais do que o Poisson espera" else
          sprintf("teste entre as duas famílias: %s", clara::formatar_p(familias$p, no_texto = TRUE))
      sprintf("%s (%s).", nome_familia(r$parametros$familia_usada), motivo)
    }
    casas_razao <- function(r) if (r$resultado$nomes$numerico) 3 else 2

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      efeito <- r$efeito
      numero <- clara::formatar_numero
      frases <- unlist(textos[c("teste", "razao", "familia", "efeito")], use.names = FALSE)
      # Vermelho quando a família escolhida não dá conta da variação.
      grave <- identical(r$parametros$familia_usada, "poisson") &&
        isTRUE(resultado$familias$p < 1 - resultado$nomes$confianca)
      casas <- casas_razao(r)
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: relacionar_variaveis(familia = \"%s\").", r$versao_clara,
                    r$parametros$familia_usada)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        if (nzchar(textos$esforco %||% "")) div(class = "alert alert-info py-2 small",
            icon("clock"), " ", clara_frases_html(textos$esforco)),
        div(class = paste("alert py-2 small", if (grave) "alert-danger" else "alert-warning"),
            clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("Os coeficientes e a razão de taxas"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_tabela)),
        div(class = "small text-muted mb-2", texto_familia(r)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = numero(efeito$valor, casas),
          IC = ifelse(is.na(efeito$ic_inf), "", paste(numero(efeito$ic_inf, casas), "a", numero(efeito$ic_sup, casas))),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo(if (resultado$nomes$numerico) "O que o modelo estima ao longo do preditor" else
          "O que o modelo estima em cada categoria"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_resumo)),
        if (NROW(resultado$pares) > 1L) tagList(
          clara_tela_titulo("Comparações entre as categorias (Tukey)"),
          clara_tela_tabela(data.frame(
            Comparação = paste(resultado$pares$categoria, "/", resultado$pares$contra),
            RT = numero(resultado$pares$razao_taxas, 2),
            IC = paste(numero(resultado$pares$ic_inf, 2), "a", numero(resultado$pares$ic_sup, 2)),
            p = clara::formatar_p(resultado$pares$p_ajustado),
            check.names = FALSE)))
      )
    })

    # As duas famílias, lado a lado.
    output$caminhos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      caminhos <- r$resultado$caminhos
      familias <- r$resultado$familias
      numero <- clara::formatar_numero
      concordam <- length(unique(caminhos$p < 1 - r$resultado$nomes$confianca)) == 1L
      tem_razao <- !all(is.na(caminhos$razao_taxas))
      casas <- casas_razao(r)
      tabela <- data.frame(
        Família = ifelse(caminhos$familia == "poisson", "Poisson", "Binomial negativa"),
        Papel = ifelse(caminhos$familia == r$parametros$familia_usada, "conclusão", "conferência"),
        Dispersão = numero(caminhos$dispersao, 2),
        AIC = numero(caminhos$aic, 1),
        `χ²` = numero(caminhos$qui2, 2),
        GL = sprintf("%d", as.integer(caminhos$gl)),
        p = clara::formatar_p(caminhos$p),
        check.names = FALSE)
      if (tem_razao) tabela$`RT (IC)` <- sprintf("%s (%s a %s)", numero(caminhos$razao_taxas, casas),
                                                 numero(caminhos$ic_inf, casas), numero(caminhos$ic_sup, casas))
      tagList(
        clara_tela_titulo("O mesmo teste nas duas famílias"),
        clara_tela_tabela(tabela),
        div(class = "small text-muted mt-1",
            "A dispersão perto de 1 diz que a família dá conta da variação. O menor AIC descreve melhor as contagens."),
        div(class = paste("alert py-2 small mt-2", if (concordam) "alert-secondary" else "alert-danger"),
            clara_frases_html(unclass(r$textos)$caminhos)),
        div(class = "small", texto_familia(r),
            if (is.finite(familias$theta)) sprintf(" O θ da binomial negativa foi %s: quanto menor, maior a variação além da média.",
                                                   numero(familias$theta, 2)),
            " Escolha a família pela dispersão e pelos resíduos, e não pelo menor p.")
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      contagem_clara_figura(r)
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      zeros <- r$resultado$zeros
      textos <- unclass(r$textos)
      tagList(
        clara_tela_titulo("A variação, os zeros e a família"),
        clara_tela_tabela(data.frame(
          Conferência = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          # Os zeros são uma contagem, sem casas decimais.
          Estatística = ifelse(grepl("zeros", pressupostos$pressuposto),
                               clara::formatar_numero(pressupostos$estatistica, 0),
                               clara::formatar_numero(pressupostos$estatistica, 2)),
          p = clara::formatar_p(pressupostos$p),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "small text-muted mt-1", sprintf("Zeros observados: %d. Zeros que o modelo espera: %s.",
            zeros$observados, clara::formatar_numero(zeros$esperados, 1))),
        div(class = "alert alert-light border py-2 small mt-2", clara_frases_html(textos$pressupostos)),
        if (nzchar(textos$influencia %||% ""))
          div(class = "small mb-2", clara_frases_html(textos$influencia)),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "360px")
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
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = r$tipo, parametros = r$parametros)
      paste(c(
        "# Contagens em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_contagem_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado$caminhos",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_contagem_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de relacionar_variaveis() ----",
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
      teste <- utils::tail(r$resultado$teste, 1)
      list(
        analise_id = "regressao_contagem",
        tipo = r$tipo,
        titulo = sprintf("Contagem de %s por %s", p$resposta, p$preditor),
        parametros = p,
        saidas_disponiveis = c("narrativa", "tabela", "grafico", "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = as.numeric(teste$qui2),
          p_valor = as.numeric(teste$p),
          n = as.integer(r$resultado$amostra$usadas)
        ),
        codigo_r = codigo()
      )
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
