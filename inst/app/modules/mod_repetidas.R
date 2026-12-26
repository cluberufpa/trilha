# Módulo: medidas repetidas e Friedman, pela ClaRa.
# O mesmo indivíduo (peixe, tanque, avaliador) medido em três ou mais condições
# ou ocasiões. A pergunta é uma só; o tipo diz como comparar: pelas médias (a
# ANOVA de medidas repetidas, comparar_medias()) ou pelos postos (o Friedman,
# comparar_medianas()), as duas com individuo =.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_repetidas_clara_chamada()). Os parâmetros guardam os nomes que o
# projeto com várias análises lê: sujeito e momento na ANOVA, bloco e condicao
# no Friedman.
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# A esfericidade que vai escrita no projeto. No automático, quem decide é o
# teste de Mauchly, como o Levene na ANOVA de um fator: sem evidência contra a
# esfericidade, os graus de liberdade ficam sem correção; com ela, ou sem como
# testar, entra a correção de Greenhouse-Geisser.
repetidas_escolher_esfericidade <- function(resultado, correcao, nivel_confianca) {
  switch(correcao,
    nunca = TRUE,
    sempre = FALSE,
    {
      p <- resultado$pressupostos$p[resultado$pressupostos$teste == "Mauchly"]
      !is.na(p) && p >= 1 - nivel_confianca
    })
}

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e as
# frases. Nas medidas repetidas, a escolha da correção fica guardada em
# esfericidade_usada.
repetidas_clara_rodar <- function(df, parametros, tipo = "anova_medidas_repetidas") {
  if (!identical(tipo, "friedman") && is.null(parametros$esfericidade_usada)) {
    corrigida <- clara_tela_avaliar(
      exportacao_repetidas_clara_chamada(list(tipo = tipo, parametros = parametros), "tela"),
      list(base = df))
    parametros$esfericidade_usada <- repetidas_escolher_esfericidade(
      corrigida, parametros$correcao %||% "auto", parametros$nivel_confianca %||% .95)
  }
  item <- list(tipo = tipo, parametros = parametros)
  clara_tela_rodar(exportacao_repetidas_clara_chamada(item, "tela"), df, parametros, tipo = tipo)
}

repetidas_clara_figura <- function(r) {
  item <- list(tipo = r$tipo, parametros = r$parametros)
  clara_tela_figura(exportacao_repetidas_clara_figura(item, "tela"), r$resultado)
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
repetidas_validar <- function(df, q) {
  colunas <- c(q$resposta, q$grupo, q$individuo)
  if (any(!nzchar(colunas))) return("Escolha a resposta, a condição e o indivíduo.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas)) return("A resposta, a condição e o indivíduo são três colunas diferentes.")
  if (!is.numeric(df[[q$resposta]])) return("A resposta precisa ser numérica. Confira o tipo da coluna no preparo.")
  NULL
}

mod_repetidas_ui <- function(id, tipo) {
  ns <- NS(id)
  friedman <- identical(tipo, "friedman")
  tagList(
    layout_columns(
      col_widths = c(1, 1, 1),
      fill = FALSE,
      fillable = FALSE,
      style = paste(
        "grid-template-columns: 3fr 6fr 2.5fr !important;",
        "align-items:start !important;"
      ),

      # Coluna 1: as variáveis, a escolha do método e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header(if (friedman) "Configuração — Friedman" else "Configuração — Medidas repetidas"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("grupo"), "Condição ou ocasião (3 ou mais):", choices = NULL),
            selectInput(ns("individuo"), if (friedman) "Indivíduo (ou bloco):" else "Indivíduo:", choices = NULL),
            helpText("Uma linha por medida, com o código do indivíduo repetido em cada condição.",
                     "Se cada condição está numa coluna, empilhe antes, em Preparar Dados > Empilhar colunas."),
            if (friedman) selectInput(ns("ajuste_p"), "Ajuste do p nos pares:",
                                      choices = c("Holm" = "holm", "Bonferroni" = "bonferroni",
                                                  "Benjamini-Hochberg" = "bh")) else
              radioButtons(ns("correcao"), "Correção de Greenhouse-Geisser:",
                           choices = c("Automática, pelo teste de Mauchly" = "auto",
                                       "Sempre corrigir" = "sempre",
                                       "Não corrigir (supor esfericidade)" = "nunca")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da resposta (opcional):", placeholder = "ex.: Peso (g)"),
            textInput(ns("rotulo_grupos"), "Rótulo da condição (opcional):", placeholder = "ex.: Dia de cultivo"),
            if (!friedman) textInput(ns("titulo_grafico"), "Título do gráfico (opcional):", placeholder = ""),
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
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "450px"))),
        nav_panel(title = "Pares", icon = icon("arrows-left-right"),
          card_body(uiOutput(ns("pares_ui")))),
        nav_panel(title = if (friedman) "O que conferir" else "Diagnósticos", icon = icon("stethoscope"),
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
            tags$li("Cada indivíduo é comparado com ele mesmo. Quem não tem todas as medidas sai da análise, e a tela diz quem saiu."),
            if (friedman) tagList(
              tags$li("O teste ordena as condições dentro de cada indivíduo e compara os postos médios. Não supõe distribuição normal."),
              tags$li("A letra vai no posto médio: duas medianas podem ser iguais e as condições, ainda assim, diferirem."),
              tags$li("O W de Kendall, de 0 a 1, diz o quanto os indivíduos concordam na ordem das condições."),
              tags$li("Serve também a blocos: é a versão por postos do DBC.")
            ) else tagList(
              tags$li("Esfericidade: as diferenças entre duas condições variam o mesmo tanto, seja qual for o par. Quando ela falha, a correção de Greenhouse-Geisser reduz os graus de liberdade; o F não muda."),
              tags$li("Os pares vêm do teste t pareado com ajuste de Bonferroni: cada par usa as suas próprias diferenças."),
              tags$li("Não é o DBC. A conta do F é a mesma, mas no bloco as parcelas são unidades diferentes, e um sorteio diz qual recebe cada tratamento. Se é o seu caso, use ANOVA fatorial, DBC e DQL.")
            ),
            tags$li("Se todos passaram pelas condições na mesma ordem, o efeito da condição se confunde com o do tempo."))
        )
      )
    )
  )
}

mod_repetidas_server <- function(id, data_rv, import_info, tipo) {
  friedman <- identical(tipo, "friedman")
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(data_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas de cada papel. A troca de base mantém a escolha, se a coluna
    # ainda existe; sem escolha, o indivíduo é a coluna com nome de código.
    observeEvent(data_rv(), {
      df <- data_rv(); req(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      niveis <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      condicoes <- names(df)[niveis >= 3L & niveis <= 30L]
      codigos <- grep("^id_|_id$|^id$|individuo|sujeito|avaliador|bloco", names(df),
                      value = TRUE, ignore.case = TRUE)
      categoricas <- condicoes[!vapply(df[condicoes], is.numeric, logical(1))]
      escolher <- function(campo, opcoes, padrao) {
        atual <- isolate(input[[campo]])
        padrao <- padrao[!is.na(padrao)]
        updateSelectInput(session, campo, choices = opcoes, selected =
          if (!is.null(atual) && is.element(atual, opcoes)) atual else if (length(padrao)) padrao[1] else character())
      }
      individuo <- c(codigos, names(df))[1]
      grupo <- setdiff(c(setdiff(categoricas, codigos), condicoes), individuo)
      escolher("individuo", names(df), individuo)
      escolher("grupo", condicoes, grupo)
      escolher("resposta", numericas, setdiff(numericas, c(individuo, grupo[1])))
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    limpar_na_troca <- function(escolha, rotulo) {
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    }
    limpar_na_troca("resposta", "rotulo_resposta")
    limpar_na_troca("grupo", "rotulo_grupos")

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      grupo <- input$grupo %||% ""; individuo <- input$individuo %||% ""
      c(list(resposta = input$resposta %||% ""),
        if (friedman) list(condicao = grupo, bloco = individuo, ajuste_p = input$ajuste_p %||% "holm") else
          list(momento = grupo, sujeito = individuo, correcao = input$correcao %||% "auto",
               titulo_grafico = trimws(input$titulo_grafico %||% "")),
        list(rotulo_resposta = trimws(input$rotulo_resposta %||% ""),
             rotulo_grupos = trimws(input$rotulo_grupos %||% ""),
             nivel_confianca = as.numeric(input$confianca %||% "0.95")))
    })
    escolhas <- function(p) exportacao_repetidas_clara_parametros(list(tipo = tipo, parametros = p))

    assinatura_execucao <- reactive({
      p <- parametros(); q <- escolhas(p)
      req(nzchar(q$resposta), nzchar(q$grupo), nzchar(q$individuo))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- data_rv(); p <- parametros(); req(df)
      problema <- repetidas_validar(df, escolhas(p))
      validate(need(is.null(problema), problema))
      r <- tryCatch(repetidas_clara_rodar(df, p, tipo), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = if (friedman) "O teste de Friedman" else "A ANOVA de medidas repetidas",
      gatilho_rv = gatilho_execucao
    )

    # O que a escolha da correção fez, em uma linha.
    texto_correcao <- function(r) {
      epsilon <- clara::formatar_numero(r$resultado$teste$epsilon, 3)
      corrigiu <- !isTRUE(r$parametros$esfericidade_usada)
      p_mauchly <- r$resultado$pressupostos$p[2]
      motivo <- switch(r$parametros$correcao %||% "auto",
        sempre = "escolha sua",
        nunca = "escolha sua",
        if (is.na(p_mauchly)) "há menos indivíduos que condições, e o teste de Mauchly não se aplica" else
          sprintf("teste de Mauchly: %s", clara::formatar_p(p_mauchly, no_texto = TRUE)))
      sprintf("%s (%s). Épsilon de Greenhouse-Geisser: %s; vai de %s a 1, e 1 é a esfericidade perfeita.",
              if (corrigiu) "Com a correção dos graus de liberdade" else "Sem correção dos graus de liberdade",
              motivo, epsilon, clara::formatar_numero(1 / (nrow(r$resultado$resumo) - 1), 2))
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("teste", "efeito", "comparacoes")], use.names = FALSE)
      efeito <- r$efeito
      intervalo <- paste(clara::formatar_numero(efeito$ic_inf, 2), "a", clara::formatar_numero(efeito$ic_sup, 2))
      fora <- resultado$amostra$individuos_excluidos
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: %s.", r$versao_clara,
                    if (friedman) "teste de Friedman (comparar_medianas())" else
                      "ANOVA de medidas repetidas (comparar_medias())")),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (fora > 0) "alert alert-warning py-2 small" else "small mb-2",
            if (fora > 0) icon("filter"), clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        div(class = "alert alert-warning py-2 small", clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo(if (friedman) "Teste de Friedman" else "ANOVA de medidas repetidas"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_anova)),
        if (!friedman) div(class = "small text-muted mb-2", texto_correcao(r)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Medida = efeito$medida,
          Valor = clara::formatar_numero(efeito$valor, 2),
          IC = intervalo,
          Leitura = efeito$leitura,
          check.names = FALSE)),
        clara_tela_titulo("Resumo de cada condição"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_tabela))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      repetidas_clara_figura(r)
    })

    # Os pares: a tabela e, nas médias, a figura das diferenças.
    output$pares_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pares <- r$resultado$pares
      numero <- clara::formatar_numero
      tagList(
        clara_tela_titulo("Comparações entre pares"),
        clara_tela_tabela(if (friedman) data.frame(
          Par = pares$comparacao,
          `Diferença dos postos médios` = numero(pares$diferenca_postos, 2),
          z = numero(pares$z, 2),
          `p ajustado` = clara::formatar_p(pares$p_ajustado),
          check.names = FALSE) else data.frame(
          Par = pares$comparacao,
          Diferença = numero(pares$diferenca, 2),
          IC = paste(numero(pares$ic_inf, 2), "a", numero(pares$ic_sup, 2)),
          t = numero(pares$t, 2),
          `p ajustado` = clara::formatar_p(pares$p_ajustado),
          check.names = FALSE)),
        div(class = "small text-muted mt-1", if (friedman)
          "Teste de Dunn para medidas repetidas, sobre os mesmos postos do Friedman. Em B-A, a diferença é B menos A." else
          "Teste t pareado, com o p e o intervalo ajustados por Bonferroni. Em B-A, a diferença é B menos A."),
        if (!friedman) plotOutput(session$ns("figura_pares"), height = "340px")
      )
    })
    output$figura_pares <- renderPlot({
      r <- resultado_rv(); req(r, !friedman)
      clara::grafico_pares(r$resultado)
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      tagList(
        clara_tela_titulo(if (friedman) "O que conferir" else "Pressupostos"),
        clara_tela_tabela(if (friedman) data.frame(
          Verificação = pressupostos$pressuposto,
          Medida = pressupostos$medida,
          Valor = clara::formatar_numero(pressupostos$valor, 0),
          Leitura = pressupostos$leitura,
          check.names = FALSE) else data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = ifelse(is.na(pressupostos$estatistica), "",
                               clara::formatar_numero(pressupostos$estatistica, 3)),
          p = ifelse(is.na(pressupostos$p), "", clara::formatar_p(pressupostos$p)),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2",
            clara_frases_html(unclass(r$textos)$pressupostos)),
        if (nrow(r$resultado$incompletos)) tagList(
          clara_tela_titulo("Quem saiu por não ter todas as medidas"),
          clara_tela_tabela(stats::setNames(as.data.frame(r$resultado$incompletos),
                                            c("Indivíduo", "Medidas que tinha")))),
        if (!friedman) plotOutput(session$ns("residuos"), height = "320px"),
        if (!friedman) plotOutput(session$ns("qq"), height = "320px")
      )
    })
    output$residuos <- renderPlot({
      r <- resultado_rv(); req(r, !friedman)
      clara::grafico_residuos(r$resultado)
    })
    output$qq <- renderPlot({
      r <- resultado_rv(); req(r, !friedman)
      clara::grafico_qq(r$resultado)
    })

    # O código é o da ClaRa, as mesmas chamadas do Projeto R, seguidas do R
    # comum que roda por trás delas.
    codigo <- reactive({
      r <- resultado_rv(); req(r)
      item <- list(tipo = tipo, parametros = r$parametros)
      funcao <- if (friedman) "comparar_medianas()" else "comparar_medias()"
      paste(c(
        sprintf("# %s em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
                if (friedman) "O Friedman" else "As medidas repetidas"),
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_repetidas_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_repetidas_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        sprintf("# ---- O R comum por trás de %s ----", funcao),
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
      q <- escolhas(r$parametros)
      teste <- r$resultado$teste
      list(
        analise_id = tipo,
        tipo = tipo,
        titulo = sprintf("%s: %s por %s", if (friedman) "Friedman" else "Medidas repetidas",
                         q$resposta, q$grupo),
        parametros = r$parametros,
        saidas_disponiveis = c("narrativa", "tabela", if (friedman) "comparacoes", "grafico",
                               "pressupostos", "console"),
        resultado_resumo = list(
          estatistica = unname(if (friedman) teste$x2 else teste$f),
          p_valor = teste$p,
          n = as.integer(r$resultado$amostra$individuos),
          grupos = nrow(r$resultado$resumo)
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
