# Módulo: parcelas subdivididas, pela ClaRa.
# Um fator foi aplicado à parcela inteira (o tanque), e o outro, às partes dela
# (as gaiolas). comparar_fatores(parcela = ) testa cada um com o seu erro,
# confere com o modelo misto e mostra o engano do fatorial comum, com um erro só.
# O módulo segue o contrato das telas que vão para o Projeto R:
# Base Compartilhada/Base Derivada -> Executar -> Registrar -> Comunicação.
#
# A chamada que a tela roda é a que o projeto escreve
# (exportacao_parcelas_clara_chamada()).
library(shiny)
library(bslib)

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

# A análise da ClaRa com a base da tela: a chamada, o resultado, o efeito e as
# frases.
parcelas_clara_rodar <- function(df, parametros) {
  item <- list(tipo = "parcelas_subdivididas", parametros = parametros)
  clara_tela_rodar(exportacao_parcelas_clara_chamada(item, "tela"), df, parametros)
}

parcelas_clara_figura <- function(r) {
  item <- list(tipo = "parcelas_subdivididas", parametros = r$parametros)
  clara_tela_figura(exportacao_parcelas_clara_figura(item, "tela"), r$resultado)
}

# O que impede a análise antes de chamar a ClaRa, numa frase; NULL se nada.
parcelas_validar <- function(df, q) {
  colunas <- c(q$resposta, q$fator_a, q$fator_b, q$parcela, q$bloco)
  if (length(colunas) < 4L || any(!nzchar(colunas)))
    return("Escolha a resposta, os dois fatores e a parcela.")
  if (!all(is.element(colunas, names(df)))) return("Selecione variáveis da base.")
  if (anyDuplicated(colunas))
    return("A resposta, os dois fatores, a parcela e o bloco são colunas diferentes.")
  if (!is.numeric(df[[q$resposta]])) return("A resposta precisa ser numérica. Confira o tipo da coluna no preparo.")
  NULL
}

# A escolha inicial das colunas, quando o planejamento não as disse. A parcela
# é um código que se repete nas linhas; o fator A não muda dentro dela, e o B
# aparece uma vez em cada parcela.
parcelas_sugerir <- function(df) {
  distintos <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
  nomes_codigo <- "^id_|_id$|^id$|parcela|unidade|tanque|viveiro|gaiola|praia|recife$|local"
  repetidos <- names(df)[distintos >= 4L & distintos <= nrow(df) / 2]
  codigos <- grep(nomes_codigo, repetidos, value = TRUE, ignore.case = TRUE)
  poucos <- names(df)[distintos >= 2L & distintos <= 10L]
  texto <- function(colunas) c(colunas[!vapply(df[colunas], is.numeric, logical(1))],
                               colunas[vapply(df[colunas], is.numeric, logical(1))])
  parcela <- fator_a <- fator_b <- NA_character_
  for (candidata in unique(c(codigos, repetidos))) {
    pares <- function(coluna) nrow(unique(df[!is.na(df[[coluna]]), c(coluna, candidata)]))
    outros <- setdiff(poucos, candidata)
    constantes <- outros[vapply(outros, function(x) distintos[[x]] < distintos[[candidata]] &&
                                  pares(x) <= distintos[[candidata]], logical(1))]
    uma_vez <- setdiff(outros, constantes)
    uma_vez <- uma_vez[vapply(uma_vez, function(x)
      !anyDuplicated(df[!is.na(df[[x]]) & !is.na(df[[candidata]]), c(candidata, x)]), logical(1))]
    if (length(constantes) && length(uma_vez)) {
      parcela <- candidata; fator_a <- texto(constantes)[1]; fator_b <- texto(uma_vez)[1]
      break
    }
  }
  numericas <- names(df)[vapply(df, is.numeric, logical(1))]
  livres <- setdiff(numericas, c(parcela, fator_a, fator_b,
                                 grep(nomes_codigo, names(df), value = TRUE, ignore.case = TRUE)))
  list(parcela = parcela, fator_a = fator_a, fator_b = fator_b,
       resposta = c(livres[distintos[livres] > 10L], livres, numericas)[1])
}

# As colunas que a ficha das parcelas subdivididas nomeia.
parcelas_da_ficha <- function(ficha) {
  if (!identical(as.character(ficha$tipo %||% ""), "split_plot")) return(list())
  list(resposta = ficha$resposta_coluna, fator_a = ficha$eixos$fator_a$coluna,
       fator_b = ficha$eixos$fator_b$coluna, parcela = "Parcela", bloco = "Bloco")
}

mod_parcelas_ui <- function(id) {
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

      # Coluna 1: as variáveis e os rótulos.
      div(
        card(
          fill = FALSE,
          card_header("Configuração — Parcelas subdivididas"),
          card_body(
            style = "padding: 12px 15px;",
            selectInput(ns("resposta"), "Resposta (numérica):", choices = NULL),
            selectInput(ns("fator_a"), "Fator da parcela (inteira):", choices = NULL),
            selectInput(ns("fator_b"), "Fator da subparcela:", choices = NULL),
            selectInput(ns("parcela"), "Coluna que identifica a parcela:", choices = NULL),
            helpText("A parcela é quem recebeu o primeiro fator: o tanque, o viveiro, o recife.",
                     "Cada linha é uma subparcela dela, com um nível do segundo fator.",
                     "O código da parcela não se repete de um tratamento para outro."),
            selectInput(ns("bloco"), "Blocos (opcional):", choices = c("Sem blocos" = "")),
            selectInput(ns("confianca"), "Nível de confiança:",
                        choices = c("90%" = "0.9", "95%" = "0.95", "99%" = "0.99"),
                        selected = "0.95"),
            textInput(ns("rotulo_resposta"), "Rótulo da resposta (opcional):", placeholder = "ex.: Peso (g)"),
            textInput(ns("rotulo_fator_a"), "Rótulo do fator da parcela (opcional):", placeholder = "ex.: Temperatura"),
            textInput(ns("rotulo_fator_b"), "Rótulo do fator da subparcela (opcional):", placeholder = "ex.: Ração"),
            textInput(ns("rotulo_parcela"), "Rótulo da parcela (opcional):", placeholder = "ex.: Tanque"),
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
        nav_panel(title = "Qual é o erro?", icon = icon("scale-balanced"),
          card_body(uiOutput(ns("erros_ui")))),
        nav_panel(title = "Figura", icon = icon("chart-line"),
          card_body(plotOutput(ns("grafico"), height = "480px"))),
        nav_panel(title = "Pares", icon = icon("arrows-left-right"),
          card_body(uiOutput(ns("pares_ui")))),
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
            tags$li("São dois tamanhos de unidade, e por isso dois erros. O fator da parcela se testa com o erro entre parcelas; o da subparcela e a interação, com o erro entre subparcelas."),
            tags$li("Olhe primeiro a interação. Com ela, cada fator é comparado dentro de cada nível do outro (desdobramento); sem ela, pela média sobre o outro."),
            tags$li("O fatorial comum tem um erro só e contaria cada subparcela como réplica do fator da parcela. A aba \"Qual é o erro?\" mostra quanto isso muda."),
            tags$li("A parcela sem alguma das subparcelas sai inteira. O modelo misto a aproveita e confere a conclusão. Se os dois não concordarem, relate os dois."),
            tags$li("Se as subparcelas não foram sorteadas (períodos, profundidades, zonas), confira a esfericidade nos Diagnósticos."),
            tags$li("Não é o fatorial em blocos: lá, todas as combinações são sorteadas dentro do bloco. Nem são subamostras: lá, nada muda dentro da unidade. Medidas repetidas sem um fator entre os indivíduos têm tela própria."))
        )
      )
    )
  )
}

mod_parcelas_server <- function(id, dados_rv, ficha_rv = NULL) {
  moduleServer(id, function(input, output, session) {
    revisao_execucao <- execucao_revisao_dados(dados_rv)
    gatilho_execucao <- reactiveVal(0L)

    # As colunas de cada papel. A troca de base mantém a escolha, se a coluna
    # ainda existe; sem escolha, vale a ficha do planejamento e, sem ela, a
    # sugestão pela forma dos dados.
    observe({
      df <- dados_rv(); req(df)
      numericas <- names(df)[vapply(df, is.numeric, logical(1))]
      niveis <- vapply(df, function(x) length(unique(x[!is.na(x)])), integer(1))
      fatores <- names(df)[niveis >= 2L & niveis <= 30L]
      planejado <- parcelas_da_ficha(if (is.function(ficha_rv)) ficha_rv() else NULL)
      sugestao <- parcelas_sugerir(df)
      escolher <- function(campo, opcoes, vazio = NULL) {
        validas <- intersect(c(isolate(input[[campo]]), planejado[[campo]], sugestao[[campo]]), opcoes)
        updateSelectInput(session, campo, choices = c(vazio, opcoes),
                          selected = if (length(validas)) validas[1] else if (length(vazio)) vazio[[1]] else character())
      }
      escolher("resposta", numericas)
      escolher("fator_a", fatores)
      escolher("fator_b", fatores)
      escolher("parcela", names(df))
      escolher("bloco", fatores, vazio = c("Sem blocos" = ""))
    })

    # Um rótulo escrito vale para a variável que estava escolhida: na troca,
    # ele é limpo, para o relatório não chamar uma medida pelo nome da outra.
    lapply(c("resposta", "fator_a", "fator_b", "parcela"), function(escolha) {
      rotulo <- paste0("rotulo_", escolha)
      observeEvent(input[[escolha]], {
        if (nzchar(isolate(input[[rotulo]]) %||% "")) updateTextInput(session, rotulo, value = "")
      }, ignoreInit = TRUE)
    })

    # As escolhas da tela numa lista só: é ela que vai para o registro da
    # execução e para a chamada da ClaRa.
    parametros <- reactive({
      coluna <- function(campo) input[[campo]] %||% ""
      rotulo <- function(campo) trimws(input[[campo]] %||% "")
      list(resposta = coluna("resposta"), fator_a = coluna("fator_a"), fator_b = coluna("fator_b"),
           parcela = coluna("parcela"), bloco = coluna("bloco"),
           rotulo_resposta = rotulo("rotulo_resposta"), rotulo_fator_a = rotulo("rotulo_fator_a"),
           rotulo_fator_b = rotulo("rotulo_fator_b"), rotulo_parcela = rotulo("rotulo_parcela"),
           titulo_grafico = rotulo("titulo_grafico"),
           nivel_confianca = as.numeric(input$confianca %||% "0.95"))
    })
    escolhas <- function(p) exportacao_parcelas_clara_parametros(list(parametros = p))

    assinatura_execucao <- reactive({
      p <- parametros()
      req(nzchar(p$resposta), nzchar(p$fator_a), nzchar(p$fator_b), nzchar(p$parcela))
      list(revisao_dados = as.integer(revisao_execucao()), parametros = p)
    })

    calcular_resultado <- function() {
      df <- dados_rv(); p <- parametros(); req(df)
      problema <- parcelas_validar(df, escolhas(p))
      validate(need(is.null(problema), problema))
      r <- tryCatch(parcelas_clara_rodar(df, p), error = function(e) e)
      validate(need(!inherits(r, "error"), if (inherits(r, "error")) conditionMessage(r) else ""))
      r
    }
    resultado_rv <- eventReactive(gatilho_execucao(), calcular_resultado(), ignoreInit = FALSE)

    exec_ctrl <- execucao_explicita_server(
      input, output, session, assinatura_execucao, resultado_rv,
      nome_analise = "A análise em parcelas subdivididas", gatilho_rv = gatilho_execucao
    )

    # O modelo misto levou às mesmas conclusões que a ANOVA com dois erros?
    concordam <- function(r) {
      p <- r$resultado$caminhos$p < 1 - r$resultado$nomes$confianca
      identical(p[1:3], p[4:6])
    }
    # Os nomes dos três testes, com os rótulos: A, B e a interação.
    nomes_testes <- function(resultado) {
      n <- resultado$nomes
      c(n$rotulo_fator_a, n$rotulo_fator_b, paste(n$rotulo_fator_a, "×", n$rotulo_fator_b))
    }

    output$clara_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      frases <- unlist(textos[c("teste", "misto", "efeito", "comparacoes")], use.names = FALSE)
      efeito <- r$efeito
      numero <- clara::formatar_numero
      tagList(
        div(class = "small text-muted mb-2",
            sprintf("Análise feita pela ClaRa %s: ANOVA com dois erros (comparar_fatores(), com parcela).",
                    r$versao_clara)),
        clara_tela_titulo("Narrativa automática"),
        div(class = if (resultado$amostra$excluidas > 0) "alert alert-warning py-2 small" else "small mb-2",
            clara_frases_html(textos$amostra)),
        div(class = "alert alert-secondary", style = "font-size: 0.9rem; line-height: 1.45;",
            clara_frases_html(frases)),
        div(class = paste("alert py-2 small", if (concordam(r)) "alert-warning" else "alert-danger"),
            clara_frases_html(textos$alerta)),
        hr(),
        clara_tela_titulo("ANOVA com dois erros"),
        flextable::htmltools_value(clara::exibir_teste(resultado, tema = "cinza", nota = textos$nota_anova)),
        clara_tela_titulo("Tamanho de efeito"),
        clara_tela_tabela(data.frame(
          Efeito = efeito$efeito,
          Medida = efeito$medida,
          Valor = numero(efeito$valor, 2),
          IC = paste(numero(efeito$ic_inf, 2), "a", numero(efeito$ic_sup, 2)),
          Leitura = efeito$leitura,
          check.names = FALSE)),
        div(class = "small text-muted mt-1",
            "O η² parcial mede cada efeito sobre o seu próprio erro. Para comparar os efeitos entre si, use o generalizado."),
        clara_tela_titulo(if (resultado$interacao_significativa) "Médias de cada combinação" else "Médias de cada fator"),
        flextable::htmltools_value(clara::exibir_resumo(resultado, tema = "cinza", nota = textos$nota_tabela))
      )
    })

    # Os dois erros, os três caminhos e as parcelas que ficaram de fora.
    output$erros_ui <- renderUI({
      r <- resultado_rv(); req(r)
      resultado <- r$resultado
      textos <- unclass(r$textos)
      caminhos <- resultado$caminhos
      erros <- resultado$erros
      nomes <- nomes_testes(resultado)
      numero <- clara::formatar_numero
      serve <- c(nomes[1], paste(nomes[2], "e a interação"), paste(nomes[1], "dentro de cada nível de", nomes[2]))
      tagList(
        clara_tela_titulo("Os dois erros, e o que cada um testa"),
        clara_tela_tabela(data.frame(
          Erro = erros$erro,
          GL = ifelse(erros$gl == round(erros$gl), as.character(round(erros$gl)), numero(erros$gl, 1)),
          `Quadrado médio` = numero(erros$qm, 2),
          `CV (%)` = ifelse(is.na(erros$cv), "", numero(erros$cv, 1)),
          `Serve para` = serve,
          check.names = FALSE)),
        div(class = "small text-muted mt-1",
            "O erro combinado junta os dois: ele compara parcelas diferentes no mesmo nível do fator da subparcela."),
        clara_tela_titulo("Três contas para a mesma pergunta"),
        clara_tela_tabela(data.frame(
          Conta = caminhos$caminho,
          Teste = rep(nomes, 3),
          GL = paste(caminhos$gl, caminhos$gl_erro, sep = "; "),
          F = numero(caminhos$f, 2),
          p = clara::formatar_p(caminhos$p),
          `Para que serve` = caminhos$uso,
          check.names = FALSE)),
        div(class = paste("alert py-2 small mt-2", if (concordam(r)) "alert-secondary" else "alert-danger"),
            clara_frases_html(textos$misto)),
        div(class = "alert alert-warning py-2 small", icon("triangle-exclamation"), " ",
            clara_frases_html(textos$erro_unico)),
        if (nrow(resultado$incompletas) > 0) tagList(
          clara_tela_titulo("As parcelas incompletas, que ficaram de fora"),
          clara_tela_tabela(stats::setNames(
            data.frame(as.character(resultado$incompletas[[1]]), resultado$incompletas$medidas),
            c(resultado$nomes$rotulo_parcela, "Subparcelas medidas"))))
      )
    })

    output$grafico <- renderPlot({
      r <- resultado_rv(); req(r)
      parcelas_clara_figura(r)
    })

    output$pares_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pares <- r$resultado$pares
      numero <- clara::formatar_numero
      rotulo_de <- stats::setNames(nomes_testes(r$resultado)[1:2],
                                   unlist(r$resultado$nomes[c("fator_a", "fator_b")]))
      tagList(
        clara_tela_titulo("Comparações entre pares"),
        clara_tela_tabela(data.frame(
          Fator = unname(rotulo_de[pares$fator]),
          `Dentro de` = ifelse(is.na(pares$dentro_de), "média sobre o outro fator", pares$dentro_de),
          Par = pares$comparacao,
          Diferença = numero(pares$diferenca, 2),
          IC = paste(numero(pares$ic_inf, 2), "a", numero(pares$ic_sup, 2)),
          `p ajustado` = clara::formatar_p(pares$p_ajustado),
          check.names = FALSE)),
        div(class = "small text-muted mt-1",
            "Teste de Tukey, cada comparação com o erro que lhe cabe. Em A - B, a diferença é A menos B.")
      )
    })

    output$diagnosticos_ui <- renderUI({
      r <- resultado_rv(); req(r)
      pressupostos <- r$resultado$pressupostos
      esfericidade <- r$resultado$esfericidade
      numero <- clara::formatar_numero
      tagList(
        clara_tela_titulo("Pressupostos dos dois erros"),
        clara_tela_tabela(data.frame(
          Pressuposto = pressupostos$pressuposto,
          Teste = pressupostos$teste,
          Estatística = ifelse(is.na(pressupostos$estatistica), "", numero(pressupostos$estatistica, 3)),
          p = ifelse(is.na(pressupostos$p), "", clara::formatar_p(pressupostos$p)),
          Leitura = pressupostos$leitura,
          check.names = FALSE)),
        div(class = "alert alert-light border py-2 small mt-2",
            clara_frases_html(unclass(r$textos)$pressupostos),
            " A independência entre as parcelas não se testa: ela vem do delineamento."),
        if (nlevels(r$resultado$resumo[[2]]) > 2) tagList(
          clara_tela_titulo("Com a correção de Greenhouse-Geisser"),
          clara_tela_tabela(data.frame(
            Teste = nomes_testes(r$resultado)[2:3],
            F = numero(esfericidade$f, 2),
            `ε` = numero(esfericidade$epsilon, 2),
            p = clara::formatar_p(esfericidade$p),
            `p corrigido` = clara::formatar_p(esfericidade$p_corrigido),
            check.names = FALSE))),
        plotOutput(session$ns("residuos"), height = "340px"),
        plotOutput(session$ns("qq"), height = "340px")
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
      item <- list(tipo = "parcelas_subdivididas", parametros = r$parametros)
      paste(c(
        "# Parcelas subdivididas em ClaRa: as mesmas chamadas do R/analise.R do Projeto R.",
        "# `base` é a base que a tela usou (no projeto, ela nasce da planilha).",
        "library(clara)",
        "",
        exportacao_parcelas_clara_chamada(item, "script"),
        "",
        "resultado",
        "resultado$caminhos",
        "resultado |>",
        "  medir_efeito()",
        "",
        "resultado |>",
        exportacao_parcelas_clara_figura(item, "script"),
        "",
        "textos <- resultado |>",
        "  escrever_resultados()",
        "",
        "# ---- O R comum por trás de comparar_fatores() ----",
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
      resultado <- r$resultado
      list(
        analise_id = "parcelas_subdivididas",
        tipo = "parcelas_subdivididas",
        titulo = sprintf("Parcelas subdivididas: %s por %s (parcela) e %s (subparcela)",
                         p$resposta, p$fator_a, p$fator_b),
        parametros = p,
        saidas_disponiveis = c("narrativa", "descritivos", "tabela", "comparacoes", "grafico",
                               "pressupostos", "diagnosticos"),
        resultado_resumo = list(
          estatistica = resultado$caminhos$f[3],
          p_valor = resultado$caminhos$p[3],
          interacao_significativa = isTRUE(resultado$interacao_significativa),
          n = as.integer(resultado$amostra$usadas),
          n_parcelas = as.integer(resultado$amostra$parcelas)
        ),
        codigo_r = codigo()
      )
    })

    invisible(list(estado_execucao = estado_execucao, resultado = resultado_rv, exec_ctrl = exec_ctrl))
  })
}
