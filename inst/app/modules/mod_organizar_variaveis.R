# Criar e Editar Variáveis e Níveis — seleção, nomes, tipos e categorias
# ---------------------------------------------------------------------------
# Centraliza o polimento de colunas que antes aparecia repetido nos módulos de
# importação, Empilhar e Separar. A entrada é a base resolvida atual; o usuário
# prepara uma prévia e decide explicitamente quando promovê-la à Base
# Compartilhada.

library(shiny)
library(bslib)
library(DT)

# De "Peso total (g)" a peso_total_g: sem espaço, acento nem sinal, o nome entra
# nas fórmulas e no código sem crases.
organizar_nomes_simples <- function(nomes) {
  simples <- vapply(gsub("[ºª°]", "", nomes), bases_slug, character(1), USE.NAMES = FALSE)
  simples[!nzchar(simples)] <- "coluna"
  simples <- ifelse(grepl("^[0-9]", simples), paste0("x", simples), simples)
  make.unique(simples, sep = "_")
}

organizar_variaveis_codigo <- function(renomear = character(0),
                                       tipos = list(),
                                       recodes = list(),
                                       selecionar = NULL,
                                       ordens = list(),
                                       recodes_fator = character()) {
  esc <- function(s) encodeString(as.character(s), quote = '"')
  linhas <- c(
    "# Organização de variáveis — gerada pela Trilha",
    "# A entrada desta etapa é a Base Compartilhada ativa.",
    "dados_organizados <- dados"
  )

  if (length(renomear)) {
    pares <- vapply(seq_along(renomear), function(i) {
      sprintf(
        "%s = %s",
        arrumar_bt(unname(renomear[[i]])),
        arrumar_bt(names(renomear)[[i]])
      )
    }, character(1))
    linhas <- c(
      linhas, "",
      "# Renomear variáveis",
      "dados_organizados <- dados_organizados |>",
      paste0("  dplyr::rename(", paste(pares, collapse = ", "), ")")
    )
  }

  if (length(recodes)) {
    linhas <- c(
      linhas, "",
      "# Recodificar categorias",
      "dados_organizados <- dados_organizados |>",
      "  dplyr::mutate("
    )
    # Numa coluna que já é fator (recodes_fator), sem as.character(): a ordem fica.
    colunas <- names(recodes)
    for (ci in seq_along(colunas)) {
      coluna <- colunas[[ci]]
      mapa <- recodes[[coluna]]
      pares <- vapply(seq_along(mapa), function(i) {
        sprintf(
          '      %s = %s',
          esc(names(mapa)[[i]]),
          esc(unname(mapa[[i]]))
        )
      }, character(1))
      linhas <- c(
        linhas,
        sprintf(if (is.element(coluna, recodes_fator)) "    %s = dplyr::recode(%s," else
          "    %s = dplyr::recode(as.character(%s),", arrumar_bt(coluna), arrumar_bt(coluna)),
        paste(pares, collapse = ",\n"),
        sprintf("    )%s", if (ci < length(colunas)) "," else "")
      )
    }
    linhas <- c(linhas, "  )")
  }

  if (length(tipos)) {
    if ("data" %in% unlist(tipos)) linhas <- c(linhas, "", preparo_codigo_data())
    colunas <- names(tipos)
    pares <- vapply(seq_along(colunas), function(i) {
      coluna <- colunas[[i]]
      sprintf(
        "    %s = %s%s",
        arrumar_bt(coluna), arrumar_tipo_expressao(arrumar_bt(coluna), tipos[[coluna]]),
        if (i < length(colunas)) "," else ""
      )
    }, character(1))
    linhas <- c(
      linhas, "",
      "# Definir tipos das variáveis",
      "dados_organizados <- dados_organizados |>",
      "  dplyr::mutate(",
      pares,
      "  )"
    )
  }

  if (length(ordens)) {
    colunas <- names(ordens)
    pares <- vapply(seq_along(colunas), function(i) sprintf(
      "    %s = factor(%s, levels = c(%s))%s", arrumar_bt(colunas[[i]]), arrumar_bt(colunas[[i]]),
      paste(esc(ordens[[i]]), collapse = ", "), if (i < length(colunas)) "," else ""), character(1))
    linhas <- c(
      linhas, "",
      "# Ordenar categorias",
      "dados_organizados <- dados_organizados |>",
      "  dplyr::mutate(",
      pares,
      "  )"
    )
  }

  if (!is.null(selecionar) && length(selecionar)) {
    linhas <- c(
      linhas, "",
      "# Selecionar as variáveis que permanecerão na base",
      "dados_organizados <- dados_organizados |>",
      paste0(
        "  dplyr::select(",
        paste(arrumar_bt(selecionar), collapse = ", "),
        ")"
      )
    )
  }

  paste(c(linhas, "", "print(dados_organizados)"), collapse = "\n")
}

# ---- A lista em que se põem as categorias em ordem -----------------------------
# Cada linha tem três botões: para o começo, subir e descer. Os botões funcionam
# no navegador (www/ordem-categorias.js), que manda a coluna e a ordem de uma vez.
ordem_categorias_ui <- function(entrada, coluna, niveis) {
  botao <- function(mover, icone, rotulo) tags$button(type = "button", class = "btn btn-sm btn-outline-primary",
    `data-mover` = mover, `aria-label` = rotulo, title = rotulo, icon(icone))
  tagList(
    tags$ol(class = "ordem-categorias", `data-entrada` = entrada, `data-coluna` = coluna,
      `aria-label` = paste("Ordem das categorias de", coluna),
      lapply(niveis, function(nivel) tags$li(`data-nivel` = nivel,
        div(class = "ordem-linha",
          span(class = "ordem-nome", nivel),
          span(class = "ordem-botoes",
            botao("comeco", "angles-up", paste("Pôr", nivel, "no começo")),
            botao("subir", "arrow-up", paste("Subir", nivel)),
            botao("descer", "arrow-down", paste("Descer", nivel)))))))
  )
}

# A ordem que o navegador mandou, se ela é desta coluna e destas categorias; se
# não (nada foi mudado ainda, ou a coluna é outra), a ordem que a lista mostrou.
ordem_categorias_ler <- function(valor, coluna, niveis) {
  ordem <- as.character(unlist(valor$niveis))
  if (identical(valor$coluna, coluna) && length(ordem) == length(niveis) && setequal(ordem, niveis)) ordem else niveis
}

ordem_categorias_nota <- paste("A primeira categoria aparece primeiro nas tabelas, nas figuras e nas legendas.",
  "Nas comparações de dois grupos, a diferença é a primeira menos a segunda.")

# Os botões de ajuste. A prévia e o código ficam nas abas da tela de preparo.
mod_organizar_variaveis_ui <- function(id) {
  ns <- NS(id)

  tagList(
    p(class = "small text-muted", "Organize as variáveis e confira a prévia antes de adicionar a etapa."),
    div(class = "d-grid gap-2",
      actionButton(ns("abrir_renomear"), "Renomear variáveis", icon = icon("i-cursor"), class = "btn-outline-primary"),
      actionButton(ns("abrir_tipar"), "Definir tipos", icon = icon("sliders"), class = "btn-outline-primary"),
      actionButton(ns("abrir_recodificar"), "Recodificar categorias", icon = icon("tags"), class = "btn-outline-primary"),
      actionButton(ns("abrir_ordenar"), "Ordenar categorias", icon = icon("arrow-down-1-9"), class = "btn-outline-primary"),
      actionButton(ns("abrir_selecionar"), "Escolher colunas", icon = icon("list-check"), class = "btn-outline-primary")
    ),
    helpText("Cada ajuste confirmado aparece na prévia; adicione a etapa quando terminar."),
    uiOutput(ns("resumo_acoes")),
    div(class = "d-grid gap-2 mt-3",
      actionButton(ns("usar_base"), "Adicionar etapa do preparo", icon = icon("plus"), class = "btn-primary preparo-adicionar", disabled = "disabled"),
      actionButton(ns("limpar"), "Descartar ajustes pendentes", icon = icon("rotate-left"), class = "btn-outline-secondary")
    )
  )
}

mod_organizar_variaveis_server <- function(id, data_rv, on_usar = NULL, on_etapa = NULL) {
  moduleServer(id, function(input, output, session) {
    base_data <- reactive({
      req(data_rv())
      as.data.frame(data_rv())
    })

    renomear_rv <- reactiveVal(character(0))
    tipos_rv <- reactiveVal(list())
    recodes_rv <- reactiveVal(list())
    selecionar_rv <- reactiveVal(NULL)
    ordens_rv <- reactiveVal(list())
    colunas_renomear_rv <- reactiveVal(character(0))
    colunas_tipar_rv <- reactiveVal(character(0))
    niveis_recode_rv <- reactiveVal(character(0))

    limpar_estado <- function() {
      renomear_rv(character(0))
      tipos_rv(list())
      recodes_rv(list())
      selecionar_rv(NULL)
      ordens_rv(list())
    }
    # Quem muda as categorias de uma coluna desfaz a ordem pendente dela.
    esquecer_ordem <- function(colunas) {
      perdidas <- intersect(colunas, names(ordens_rv()))
      if (!length(perdidas)) return(invisible())
      ordens_rv(ordens_rv()[setdiff(names(ordens_rv()), perdidas)])
      showNotification(sprintf("As categorias de %s mudaram. Ordene-as de novo.", paste(perdidas, collapse = ", ")),
        type = "warning", duration = 8)
    }

    observeEvent(base_data(), {
      limpar_estado()
    }, ignoreInit = TRUE)

    nomes_renomeados <- reactive({
      nomes <- names(base_data())
      mapa <- renomear_rv()
      if (length(mapa)) {
        for (original in names(mapa)) {
          nomes[nomes == original] <- unname(mapa[[original]])
        }
      }
      nomes
    })

    res_renomeado <- reactive({
      dados <- base_data()
      mapa <- renomear_rv()
      if (length(mapa)) {
        nomes <- names(dados)
        for (original in names(mapa)) {
          nomes[nomes == original] <- unname(mapa[[original]])
        }
        names(dados) <- nomes
      }
      dados
    })

    res_recodificado <- reactive({
      dados <- res_renomeado()
      recodes <- recodes_rv()
      for (coluna in names(recodes)) {
        if (!coluna %in% names(dados)) next
        mapa <- recodes[[coluna]]
        # Como o dplyr::recode() do código: num fator, trocam-se os nomes dos
        # níveis, e a ordem fica.
        eh_fator <- is.factor(dados[[coluna]])
        originais <- if (eh_fator) levels(dados[[coluna]]) else as.character(dados[[coluna]])
        valores <- originais
        for (original in names(mapa)) {
          valores[!is.na(originais) & originais == original] <- unname(mapa[[original]])
        }
        if (eh_fator) levels(dados[[coluna]]) <- valores else dados[[coluna]] <- valores
      }
      dados
    })

    res_tipado <- reactive({
      dados <- res_recodificado()
      tipos <- tipos_rv()
      for (coluna in names(tipos)) {
        if (coluna %in% names(dados)) {
          dados[[coluna]] <- arrumar_converter_tipo(dados[[coluna]], tipos[[coluna]])
        }
      }
      dados
    })

    recodes_fator <- reactive({
      dados <- res_renomeado()
      Filter(function(coluna) is.factor(dados[[coluna]]), names(recodes_rv()))
    })

    res_ordenado <- reactive({
      dados <- res_tipado()
      ordens <- ordens_rv()
      for (coluna in intersect(names(ordens), names(dados)))
        dados[[coluna]] <- factor(dados[[coluna]], levels = ordens[[coluna]])
      dados
    })

    resultado_final <- reactive({
      dados <- res_ordenado()
      selecao <- selecionar_rv()
      if (!is.null(selecao)) {
        manter <- intersect(selecao, names(dados))
        if (length(manter)) dados <- dados[, manter, drop = FALSE]
      }
      dados
    })

    tem_alteracoes <- reactive({
      length(renomear_rv()) > 0 ||
        length(tipos_rv()) > 0 ||
        length(recodes_rv()) > 0 ||
        length(ordens_rv()) > 0 ||
        !is.null(selecionar_rv())
    })

    codigo_rv <- reactive({
      organizar_variaveis_codigo(
        renomear = renomear_rv(),
        tipos = tipos_rv(),
        recodes = recodes_rv(),
        selecionar = selecionar_rv(),
        ordens = ordens_rv(),
        recodes_fator = recodes_fator()
      )
    })

    observeEvent(input$abrir_selecionar, {
      nomes <- nomes_renomeados()
      atual <- selecionar_rv()
      if (is.null(atual)) atual <- nomes
      showModal(modalDialog(
        title = "Escolher colunas",
        size = "l",
        easyClose = TRUE,
        helpText(
          "Ficam na base só as colunas marcadas. A planilha original não muda."
        ),
        checkboxGroupInput(
          session$ns("selecionar_check"), NULL,
          choices = nomes, selected = atual
        ),
        footer = tagList(
          actionButton(
            session$ns("selecionar_todas"), "Marcar todas",
            class = "btn btn-sm btn-outline-secondary"
          ),
          modalButton("Cancelar"),
          actionButton(
            session$ns("confirmar_selecionar"), "Aplicar",
            class = "btn-primary"
          )
        )
      ))
    })

    observeEvent(input$selecionar_todas, {
      updateCheckboxGroupInput(
        session, "selecionar_check",
        selected = nomes_renomeados()
      )
    })

    observeEvent(input$confirmar_selecionar, {
      selecao <- input$selecionar_check
      if (is.null(selecao) || !length(selecao)) {
        showNotification("Marque ao menos uma coluna.", type = "error")
        return()
      }
      nomes <- nomes_renomeados()
      selecao <- nomes[nomes %in% selecao]
      selecionar_rv(if (setequal(selecao, nomes)) NULL else selecao)
      removeModal()
      showNotification("Colunas escolhidas. Clique em Adicionar etapa do preparo para salvar.", type = "message")
    })

    observeEvent(input$abrir_renomear, {
      colunas <- names(base_data())
      colunas_renomear_rv(colunas)
      atuais <- colunas
      mapa <- renomear_rv()
      if (length(mapa)) {
        for (original in names(mapa)) {
          atuais[colunas == original] <- unname(mapa[[original]])
        }
      }
      showModal(modalDialog(
        title = "Renomear variáveis",
        size = "l",
        easyClose = TRUE,
        helpText(
          "Use nomes curtos e informativos. O nome amigável pode ter espaços; o nome no código R fica mais simples com letras, números e underscore."
        ),
        div(
          style = "max-height:430px; overflow-y:auto; padding-right:6px;",
          lapply(seq_along(colunas), function(i) {
            div(
              style = "display:flex; gap:10px; align-items:center; margin-bottom:6px;",
              div(
                style = "flex:1; font-size:0.82rem; color:#666; word-break:break-word;",
                colunas[[i]]
              ),
              div(style = "flex:0 0 20px; text-align:center; color:#aaa;", "→"),
              div(
                style = "flex:1;",
                textInput(
                  session$ns(paste0("renomear_", i)), NULL,
                  value = atuais[[i]], width = "100%"
                )
              )
            )
          })
        ),
        footer = tagList(
          actionButton(session$ns("nomes_simples"), "Sugerir nomes simples", icon = icon("wand-magic-sparkles"),
            class = "btn-light border me-auto"),
          modalButton("Cancelar"),
          actionButton(
            session$ns("confirmar_renomear"), "Aplicar",
            class = "btn-primary"
          )
        )
      ))
    })

    # Só preenche os campos; quem decide é o Aplicar.
    observeEvent(input$nomes_simples, {
      colunas <- colunas_renomear_rv(); req(length(colunas))
      simples <- organizar_nomes_simples(colunas)
      for (i in seq_along(colunas)) updateTextInput(session, paste0("renomear_", i), value = simples[[i]])
    })

    observeEvent(input$confirmar_renomear, {
      colunas <- colunas_renomear_rv()
      req(length(colunas))
      novos <- vapply(seq_along(colunas), function(i) {
        valor <- input[[paste0("renomear_", i)]]
        if (is.null(valor)) colunas[[i]] else trimws(valor)
      }, character(1))
      if (any(!nzchar(novos))) {
        showNotification("Os nomes não podem ficar vazios.", type = "error")
        return()
      }
      if (anyDuplicated(novos)) {
        showNotification(sprintf("Duas colunas ficariam com o mesmo nome: %s. Mude um deles.", paste(unique(novos[duplicated(novos)]), collapse = ", ")), type = "error")
        return()
      }
      mudou <- novos != colunas
      renomear_rv(stats::setNames(novos[mudou], colunas[mudou]))
      tipos_rv(list())
      recodes_rv(list())
      selecionar_rv(NULL)
      esquecer_ordem(names(ordens_rv()))
      removeModal()
      showNotification(
        if (any(mudou)) sprintf("%d nome(s) ajustado(s) na prévia. Clique em Adicionar etapa do preparo para salvar a mudança.", sum(mudou))
        else "Nenhum nome foi alterado.",
        type = "message"
      )
    })

    observeEvent(input$abrir_tipar, {
      dados <- res_recodificado()
      colunas <- names(dados)
      colunas_tipar_rv(colunas)
      atuais <- tipos_rv()
      showModal(modalDialog(
        title = "Definir tipos",
        size = "l",
        easyClose = TRUE,
        helpText(
          "O tipo atual já vem selecionado. Altere somente o que for necessário para a análise."
        ),
        tags$details(class = "small mb-3",
          tags$summary("Como escrever as datas?"),
          p("Use dia-mês-ano ou ano-mês-dia: 12/09/2026, 12-09-2026, 2026/09/12 ou 2026-09-12. Também são aceitos pontos (12.09.2026) e dia/mês sem zero à esquerda (1/9/2026). Prefira ano com quatro dígitos. O R exibe ano-mês-dia. A ordem mês-dia-ano não é utilizada."),
          p("Datas formatadas como Data no Excel também são aceitas. Deixe em branco as datas não informadas. Se houver uma data inválida, corrija a planilha e importe novamente; isso reinicia o preparo."),
          p("No R, a função é ", tags$code("trilha::converter_datas()"),
            ". Consulte exemplos com ", tags$code("?trilha::converter_datas"), ".")),
        div(
          style = "max-height:430px; overflow-y:auto; padding-right:6px;",
          lapply(seq_along(colunas), function(i) {
            tipo <- atuais[[colunas[[i]]]]
            if (is.null(tipo)) tipo <- arrumar_detectar_tipo(dados[[colunas[[i]]]])
            div(
              style = "display:flex; gap:10px; align-items:center; margin-bottom:6px;",
              div(
                style = "flex:1; font-size:0.82rem; color:#666; word-break:break-word;",
                colunas[[i]]
              ),
              div(style = "flex:0 0 20px; text-align:center; color:#aaa;", "→"),
              div(
                style = "flex:1;",
                selectizeInput(
                  session$ns(paste0("tipo_", i)), NULL,
                  choices = arrumar_tipo_choices,
                  selected = tipo, width = "100%",
                  options = list(dropdownParent = "body", openOnFocus = TRUE,
                    onDropdownOpen = I("function($dropdown) { $dropdown.addClass('tipos-lista-completa'); }"))
                )
              )
            )
          })
        ),
        footer = tagList(
          modalButton("Cancelar"),
          actionButton(
            session$ns("confirmar_tipar"), "Aplicar",
            class = "btn-primary"
          )
        )
      ))
    })

    observeEvent(input$confirmar_tipar, {
      colunas <- colunas_tipar_rv()
      dados <- res_recodificado()
      req(length(colunas))
      novos <- list()
      for (i in seq_along(colunas)) {
        escolhido <- input[[paste0("tipo_", i)]]
        if (is.null(escolhido)) next
        natural <- arrumar_detectar_tipo(dados[[colunas[[i]]]])
        if (identical(escolhido, natural)) next
        erro <- arrumar_impede_tipo(dados[[colunas[[i]]]], escolhido, colunas[[i]])
        if (!is.null(erro)) {
          showNotification(erro, id = session$ns("erro_tipo"), type = "error", duration = NULL)
          return()
        }
        novos[[colunas[[i]]]] <- escolhido
      }
      removeNotification(session$ns("erro_tipo"))
      esquecer_ordem(union(names(novos), names(tipos_rv())))
      tipos_rv(novos)
      removeModal()
      showNotification(
        if (length(novos)) sprintf("%d tipo(s) alterado(s).", length(novos))
        else "Nenhum tipo foi alterado.",
        type = "message"
      )
    })

    observeEvent(input$abrir_recodificar, {
      dados <- res_renomeado()
      candidatas <- names(dados)[vapply(
        dados,
        function(x) is.character(x) || is.factor(x),
        logical(1)
      )]
      if (!length(candidatas)) {
        showNotification(
          "Nenhuma variável de texto ou fator está disponível para recodificar.",
          type = "warning"
        )
        return()
      }
      showModal(modalDialog(
        title = "Recodificar categorias",
        size = "l",
        easyClose = TRUE,
        helpText(
          "Escolha uma variável e ajuste categorias equivalentes. Detectar sugere diferenças de caixa, acentos, pontuação e espaços."
        ),
        selectInput(
          session$ns("recode_coluna"), "Variável:",
          choices = candidatas
        ),
        actionButton(
          session$ns("recode_detectar"), "Detectar variações",
          icon = icon("wand-magic-sparkles"),
          class = "btn-outline-primary btn-sm mb-2"
        ),
        uiOutput(session$ns("recode_niveis")),
        footer = tagList(
          modalButton("Cancelar"),
          actionButton(
            session$ns("confirmar_recodificar"), "Aplicar",
            class = "btn-primary"
          )
        )
      ))
    })

    output$recode_niveis <- renderUI({
      req(input$recode_coluna)
      dados <- res_renomeado()
      req(input$recode_coluna %in% names(dados))
      niveis <- trat_niveis(dados[[input$recode_coluna]])
      niveis <- niveis[nzchar(niveis)]
      niveis_recode_rv(niveis)
      mapa <- recodes_rv()[[input$recode_coluna]]
      div(
        style = "max-height:340px; overflow-y:auto; padding-right:6px;",
        lapply(seq_along(niveis), function(i) {
          valor <- niveis[[i]]
          if (!is.null(mapa) && niveis[[i]] %in% names(mapa)) {
            valor <- unname(mapa[[niveis[[i]]]])
          }
          div(
            style = "display:flex; gap:10px; align-items:center; margin-bottom:6px;",
            div(
              style = "flex:1; font-size:0.82rem; color:#666; word-break:break-word;",
              niveis[[i]]
            ),
            div(style = "flex:0 0 20px; text-align:center; color:#aaa;", "→"),
            div(
              style = "flex:1;",
              textInput(
                session$ns(paste0("recode_", i)), NULL,
                value = valor, width = "100%"
              )
            )
          )
        })
      )
    })

    observeEvent(input$recode_detectar, {
      req(input$recode_coluna)
      dados <- res_renomeado()
      sugestoes <- arrumar_sugerir_recode(dados[[input$recode_coluna]])
      if (!length(sugestoes)) {
        showNotification(
          "Nenhuma variação óbvia foi encontrada.",
          type = "message"
        )
        return()
      }
      niveis <- niveis_recode_rv()
      for (i in seq_along(niveis)) {
        if (niveis[[i]] %in% names(sugestoes)) {
          updateTextInput(
            session, paste0("recode_", i),
            value = unname(sugestoes[[niveis[[i]]]])
          )
        }
      }
      showNotification(
        sprintf("%d sugestão(ões) aplicada(s) ao formulário.", length(sugestoes)),
        type = "message"
      )
    })

    observeEvent(input$confirmar_recodificar, {
      coluna <- input$recode_coluna
      niveis <- niveis_recode_rv()
      req(coluna, length(niveis))
      novos <- vapply(seq_along(niveis), function(i) {
        valor <- input[[paste0("recode_", i)]]
        if (is.null(valor)) niveis[[i]] else trimws(valor)
      }, character(1))
      mapa <- stats::setNames(novos, niveis)
      mapa <- mapa[nzchar(mapa) & unname(mapa) != names(mapa)]
      recodes <- recodes_rv()
      if (length(mapa)) recodes[[coluna]] <- mapa else recodes[[coluna]] <- NULL
      if (!identical(recodes, recodes_rv())) esquecer_ordem(coluna)
      recodes_rv(recodes)
      removeModal()
      showNotification(
        if (length(mapa)) sprintf("%d categoria(s) recodificada(s).", length(mapa))
        else "Nenhuma categoria foi alterada.",
        type = "message"
      )
    })

    observeEvent(input$abrir_ordenar, {
      candidatas <- trat_cols_ordenaveis(res_tipado())
      if (!length(candidatas)) {
        showNotification("Nenhuma coluna tem categorias para ordenar. Números e datas já têm a sua ordem.",
          type = "warning", duration = 8)
        return()
      }
      atual <- isolate(input$ordem_coluna)
      showModal(modalDialog(
        title = "Ordenar categorias",
        size = "l",
        easyClose = TRUE,
        helpText(ordem_categorias_nota),
        selectInput(session$ns("ordem_coluna"), "Variável:", choices = candidatas,
          selected = if (length(atual) && atual %in% candidatas) atual else candidatas[[1]]),
        uiOutput(session$ns("ordem_lista")),
        footer = tagList(
          modalButton("Cancelar"),
          actionButton(session$ns("confirmar_ordenar"), "Aplicar", class = "btn-primary")
        )
      ))
    })

    output$ordem_lista <- renderUI({
      req(input$ordem_coluna)
      dados <- res_ordenado()
      req(input$ordem_coluna %in% names(dados))
      ordem_categorias_ui(session$ns("ordem_niveis"), input$ordem_coluna, trat_niveis(dados[[input$ordem_coluna]]))
    })

    observeEvent(input$confirmar_ordenar, {
      coluna <- input$ordem_coluna
      req(coluna %in% names(res_ordenado()))
      ordem <- ordem_categorias_ler(input$ordem_niveis, coluna, trat_niveis(res_ordenado()[[coluna]]))
      ordens <- ordens_rv()
      # A ordem que a coluna já tinha não é um ajuste.
      ordens[[coluna]] <- if (identical(ordem, trat_niveis(res_tipado()[[coluna]]))) NULL else ordem
      ordens_rv(ordens)
      removeModal()
      showNotification(
        if (is.null(ordens[[coluna]])) "A ordem é a mesma de antes: nada mudou."
        else sprintf("Ordem de %s: %s. Clique em Adicionar etapa do preparo para salvar.", coluna, paste(ordem, collapse = ", ")),
        type = "message", duration = 6)
    })

    observeEvent(input$limpar, {
      limpar_estado()
      showNotification("As organizações locais foram desfeitas.", type = "message")
    })

    output$preview_antes <- renderDT({
      datatable(
        head(base_data(), 200),
        rownames = FALSE,
        options = list(scrollX = TRUE, pageLength = 12)
      )
    })

    output$preview_depois <- renderDT({
      datatable(
        head(resultado_final(), 200),
        rownames = FALSE,
        options = list(scrollX = TRUE, pageLength = 12)
      )
    })

    output$preview_final <- renderDT({
      datatable(
        resultado_final(),
        class = "stripe hover compact preparo-tabela-compacta",
        width = "auto",
        rownames = FALSE,
        filter = "top",
        options = list(
          scrollX = TRUE,
          autoWidth = TRUE,
          pageLength = 10,
          lengthMenu = list(c(5, 10, 25, 50, 100), c("5", "10", "25", "50", "100"))
        )
      )
    }, server = TRUE)

    output$script_preview <- renderText(codigo_rv())

    output$status <- renderUI({
      dados <- resultado_final()
      if (!tem_alteracoes()) {
        div(
          style = "font-size:0.84rem; color:#666;",
          icon("circle-info"),
          sprintf(" Nenhuma organização aplicada — %d linhas × %d colunas.",
                  nrow(dados), ncol(dados))
        )
      } else {
        div(
          class = "alert alert-success",
          style = "font-size:0.82rem; padding:8px 10px;",
          icon("check"),
          sprintf(" Prévia organizada: %d linhas × %d colunas.",
                  nrow(dados), ncol(dados))
        )
      }
    })

    output$status_final <- renderUI({
      dados <- resultado_final()
      if (!tem_alteracoes()) {
        div(
          style = "font-size:0.78rem; color:#666;",
          sprintf("Base atual: %d linhas × %d colunas.", nrow(dados), ncol(dados))
        )
      } else {
        div(
          class = "alert alert-success",
          style = "font-size:0.78rem; padding:7px 9px; margin-bottom:6px;",
          sprintf("Prévia final: %d linhas × %d colunas.", nrow(dados), ncol(dados))
        )
      }
    })

    output$resumo_acoes <- renderUI({
      itens <- c(
        if (length(renomear_rv())) sprintf("%d nome(s)", length(renomear_rv())),
        if (length(recodes_rv())) sprintf("%d variável(is) recodificada(s)", length(recodes_rv())),
        if (length(tipos_rv())) sprintf("%d tipo(s)", length(tipos_rv())),
        vapply(names(ordens_rv()), function(coluna)
          sprintf("ordem de %s: %s", coluna, paste(ordens_rv()[[coluna]], collapse = ", ")), character(1)),
        if (!is.null(selecionar_rv())) sprintf("%d coluna(s) escolhida(s)", length(selecionar_rv()))
      )
      estado <- tags$script(HTML(sprintf(
        "(function(){function aplicar(){var el=document.getElementById('%s');if(el){el.disabled=%s;el.setAttribute('aria-disabled','%s');}}aplicar();window.setTimeout(aplicar,0);})();",
        session$ns("usar_base"), if (length(itens)) "false" else "true",
        if (length(itens)) "false" else "true")))
      if (!length(itens)) return(tagList(estado,
        p(class = "small text-muted mb-2", role = "status", "Nenhum ajuste pendente.")))
      tagList(estado, div(class = "alert alert-info mt-2 mb-2", role = "status",
        strong("Mudança pendente"),
        tags$ul(style = "font-size:0.88rem; padding-left:18px; margin:8px 0;", lapply(itens, tags$li)),
        "Adicione a etapa para incorporar estes ajustes à base em preparo."))
    })

    output$resumo_acoes_final <- renderUI({
      itens <- c(
        if (length(renomear_rv())) sprintf("%d nome(s)", length(renomear_rv())),
        if (length(recodes_rv())) sprintf("%d recodificação(ões)", length(recodes_rv())),
        if (length(tipos_rv())) sprintf("%d tipo(s)", length(tipos_rv())),
        if (length(ordens_rv())) sprintf("%d variável(is) ordenada(s)", length(ordens_rv())),
        if (!is.null(selecionar_rv())) sprintf("%d coluna(s) escolhida(s)", length(selecionar_rv()))
      )
      if (!length(itens)) return(NULL)
      tags$ul(
        style = "font-size:0.75rem; padding-left:16px; margin:6px 0;",
        lapply(itens, tags$li)
      )
    })

    output$baixar_script <- downloadHandler(
      filename = function() paste0("organizar_variaveis_", Sys.Date(), ".R"),
      content = function(file) writeLines(codigo_rv(), file, useBytes = TRUE)
    )

    output$baixar_dados <- downloadHandler(
      filename = function() paste0("dados_organizados_", Sys.Date(), ".xlsx"),
      content = function(file) writexl::write_xlsx(resultado_final(), file)
    )

    output$baixar_dados_final <- downloadHandler(
      filename = function() paste0("base_compartilhada_final_", Sys.Date(), ".xlsx"),
      content = function(file) writexl::write_xlsx(resultado_final(), file)
    )

    adicionar_trilha <- function() {
      if (!tem_alteracoes()) {
        showNotification(
          "Faça ao menos uma organização antes de adicionar a mudança à trilha.",
          type = "warning"
        )
        return(invisible(FALSE))
      }
      if (is.function(on_etapa)) {
        aceito <- on_etapa(list(tipo = "organizar", ativa = TRUE, params = list(
          renomear = renomear_rv(), tipos = tipos_rv(), recodes = recodes_rv(),
          selecionar = selecionar_rv(), ordens = ordens_rv(), recodes_fator = recodes_fator()
        )))
        if (identical(aceito, FALSE)) return(invisible(FALSE))
        limpar_estado()
        return(invisible(TRUE))
      }
      if (is.function(on_usar)) {
        on_usar(
          resultado_final(),
          "Criar e Editar Variáveis e Níveis",
          codigo_rv()
        )
      }
      invisible(TRUE)
    }

    observeEvent(input$usar_base, {
      adicionar_trilha()
    })

    observeEvent(input$usar_base_final, {
      adicionar_trilha()
    })

    list(resultado = resultado_final, alterada = tem_alteracoes,
         previa = resultado_final, pendente = tem_alteracoes, codigo = codigo_rv)
  })
}
