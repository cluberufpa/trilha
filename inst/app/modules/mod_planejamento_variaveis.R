source(if (file.exists("modules/planejamento_analises.R")) "modules/planejamento_analises.R" else "inst/app/modules/planejamento_analises.R", encoding = "UTF-8", local = TRUE)
source(if (file.exists("modules/observacoes_experimentais.R")) "modules/observacoes_experimentais.R" else "inst/app/modules/observacoes_experimentais.R", encoding = "UTF-8", local = TRUE)
# Planejamento de variáveis: ponte entre a coleta, a planilha tidy e a análise.
library(shiny)
library(bslib)
library(DT)
source(if (file.exists(file.path("modules", "metodologia_dic.R"))) file.path("modules", "metodologia_dic.R") else file.path("inst", "app", "modules", "metodologia_dic.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "planejamento_experimental.R"))) file.path("modules", "planejamento_experimental.R") else file.path("inst", "app", "modules", "planejamento_experimental.R"), encoding = "UTF-8", local = TRUE)

# Converte um rótulo livre em um nome seguro para uma coluna no R e no Excel.
gerar_nome_reduzido <- function(nome_extenso) {
  # Padroniza letras maiúsculas e minúsculas.
  x <- tolower(nome_extenso)
  # Troca caracteres acentuados por letras simples.
  x <- iconv(x, to = "ASCII//TRANSLIT")
  # Mantém letras e números, separando as demais sequências por underscore.
  x <- gsub("[^a-z0-9]+", "_", x)
  # Retira separadores que tenham ficado nas pontas.
  x <- gsub("^_+|_+$", "", x)
  # Evita um cabeçalho vazio quando o nome ainda não foi informado.
  if (!nzchar(x)) x <- "variavel"
  x
}

# Uma única lista de respostas, mesmo com espaços, vírgulas extras ou repetições.
planejamento_nomes_respostas <- function(texto) {
  if (is.null(texto)) return(NULL)
  nomes <- trimws(unlist(strsplit(as.character(texto), ",", fixed = TRUE), use.names = FALSE))
  nomes <- nomes[!is.na(nomes) & nzchar(nomes)]
  nomes <- nomes[!duplicated(tolower(nomes))]
  if (length(nomes)) nomes else "Resposta"
}

variaveis_dic_cadastro_vazio <- function() {
  data.frame(chave = character(), nome_planejado = character(), nome_extenso = character(),
    nome_reduzido = character(), tipo = character(), unidade = character(),
    faixa_ou_niveis = character(), descricao = character(), reduzido_manual = logical(), artigo = character(), artigo_manual = logical(),
    stringsAsFactors = FALSE)
}

# O nome planejado identifica a resposta; detalhes continuam associados a ela ao reordenar.
variaveis_dic_conciliar <- function(nomes, cadastro = variaveis_dic_cadastro_vazio()) {
  chaves <- paste0("resposta:", tolower(nomes))
  for (i in seq_along(nomes)) {
    pos <- match(chaves[[i]], cadastro$chave)
    if (is.na(pos)) {
      seguro <- tail(make.unique(c(cadastro$nome_reduzido, gerar_nome_reduzido(nomes[[i]])), sep = "_"), 1)
      cadastro <- rbind(cadastro, data.frame(chave = chaves[[i]], nome_planejado = nomes[[i]],
        nome_extenso = nomes[[i]], nome_reduzido = seguro, tipo = "Quantitativa contínua",
        unidade = "", faixa_ou_niveis = "", descricao = "", reduzido_manual = FALSE, artigo = metodo_artigo(nomes[[i]]), artigo_manual = FALSE,
        stringsAsFactors = FALSE))
    } else {
      if (identical(cadastro$nome_extenso[[pos]], cadastro$nome_planejado[[pos]])) cadastro$nome_extenso[[pos]] <- nomes[[i]]
      cadastro$nome_planejado[[pos]] <- nomes[[i]]
    }
  }
  list(cadastro = cadastro, ordem = chaves)
}

# Relaciona cada tipo de dado ao próximo menu que costuma ajudar na análise.
guia_analise_variavel <- function(tipo) {
  dplyr::case_when(
    tipo == "Quantitativa contínua" ~ "Testes Paramétricos; Regressões Lineares e MLG",
    tipo == "Quantitativa discreta, de contagem" ~ "Poisson e Binomial Negativa",
    tipo == "Qualitativa nominal" ~ "Frequências e Proporções",
    tipo == "Binária, de dois níveis" ~ "Frequências e Proporções; Logística Binária",
    tipo == "Qualitativa ordinal" ~ "Testes Não Paramétricos",
    tipo == "Data ou tempo" ~ "Serve para calcular dias ou idade; não é analisada diretamente",
    TRUE ~ "Identificador: rótulo da unidade, não entra na análise"
  )
}

# Combina a família de análise sugerida com a estrutura de erro do delineamento.
guia_analise_planejada <- function(tipo, delineamento_rv = NULL) {
  guia_base <- guia_analise_variavel(tipo)
  if (is.null(delineamento_rv)) return(guia_base)
  res <- tryCatch(delineamento_rv(), error = function(e) NULL)
  tipo_delineamento <- res$design_type %||% ""
  estrutura <- dplyr::case_when(
    tipo_delineamento == "DBC" ~ "respeitando os blocos",
    tipo_delineamento == "split_plot" ~ "com a estrutura de erro de parcelas subdivididas",
    tipo_delineamento == "DQL" ~ "respeitando linhas e colunas",
    tipo_delineamento == "fatorial_dbc" ~ "com os blocos, os efeitos principais e a interação",
    tipo_delineamento == "superficie" ~ "com a falta de ajuste marcada",
    tipo_delineamento == "fatorial" ~ "com efeitos principais e interação entre os fatores",
    TRUE ~ "respeitando o delineamento declarado"
  )
  telas <- planejamento_analises(planejamento_id_experimental(tipo_delineamento))
  tela <- if (length(telas)) telas[[1]]$telas[[1]] else "Testes Paramétricos"
  dplyr::case_when(
    tipo == "Quantitativa contínua" ~ paste0(tela, ", ", estrutura),
    tipo == "Quantitativa discreta, de contagem" ~ paste0("Poisson e Binomial Negativa, ", estrutura),
    TRUE ~ guia_base
  )
}

# modo: "experimental" (croqui), "observacional" (delineamentos observacionais)
# ou "sorteio" (passo curto depois de Como sortear a amostra, sem os controles de unidade).
mod_planejamento_variaveis_ui <- function(id, experimental = FALSE,
                                          modo = if (experimental) "experimental" else "observacional",
                                          em_colunas = FALSE, incluir_downloads = TRUE) {
  ns <- NS(id)
  raiz <- paste0("#", ns("raiz"))
  controle_planejamento <- if (identical(modo, "experimental")) {
    tagList(
      radioButtons(ns("relacao_ue"), "A linha da planilha representa:",
        choices = c("A própria unidade experimental" = "ue", "Uma subunidade dentro da UE" = "subunidade"),
        selected = "ue", inline = TRUE),
      conditionalPanel(
        condition = sprintf("input['%s'] === 'subunidade'", ns("relacao_ue")),
        radioButtons(ns("caminho_subunidade"), "Como registrar a subunidade?",
          choices = c("Registrar só a média de cada UE (mais simples)" = "agregar",
                      "Registrar cada subunidade, com o código da UE e o dela" = "hierarquico"),
          selected = "agregar"),
        conditionalPanel(
          condition = sprintf("input['%s'] === 'hierarquico'", ns("caminho_subunidade")),
          numericInput(ns("n_subunidades"), "Subunidades registradas por UE:", value = 1, min = 1, max = 1000)
        )
      )
    )
  } else {
    # Nos delineamentos observacionais, as linhas vêm do mesmo sorteio da tela Como sortear a amostra.
    helpText("As linhas desta ficha vêm do último sorteio feito em Como amostrar, com as colunas do marco amostral.")
  }
  # Cartão da unidade amostral: no modo sorteio, a unidade já é a linha do marco.
  cartao_unidade <- card(
    card_header("Unidade amostral"),
    card_body(
      if (identical(modo, "experimental")) tagList(div(style = "display:none", checkboxInput(ns("observacoes_croqui"), NULL, FALSE)), uiOutput(ns("resumo_medicoes_croqui"))),
      radioButtons(ns("unidade"), if (em_colunas) "Unidade experimental:" else "Cada linha representa:",
        choices = c("Tanque" = "tanque", "Peixe" = "peixe", "Indivíduo" = "individuo",
                    "Local de coleta" = "local", "Baia" = "baia", "Animal" = "animal",
                    "Grupo de n animais" = "grupo", "Outro" = "outro"), inline = TRUE),
      conditionalPanel(sprintf("input['%s'] == 'outro'", ns("unidade")),
        textInput(ns("unidade_livre"), "Escreva a unidade:")),
      conditionalPanel(sprintf("!input['%s']", ns("observacoes_croqui")), controle_planejamento),
      if (em_colunas) tagList(uiOutput(ns("fatores_quantitativos")), uiOutput(ns("aviso_fatores_quantitativos")))
    )
  )
  cartao_coerencia <- card(
    card_header(if (identical(modo, "sorteio")) "Unidades sorteadas" else "Coerência da ficha"),
    card_body(
      uiOutput(ns("resumo_planejamento")),
      uiOutput(ns("alerta_pseudorreplicacao")),
      if (!em_colunas) actionButton(
        ns("enviar_ficha_analises"), "Usar esta ficha nas análises",
        icon = icon("arrow-right"), class = "btn-outline-primary w-100"
      )
    )
  )
  cartao_medicoes <- if (!identical(modo, "sorteio")) card(
    card_header("Medições repetidas"),
    card_body(
      conditionalPanel(sprintf("!input['%s']", ns("observacoes_croqui")), radioButtons(ns("medidas_repetidas"), "Haverá medições repetidas na mesma unidade ao longo do tempo?",
        choices = c("Não, uma observação por unidade" = "nao", "Sim, em várias ocasiões" = "sim"),
        selected = "nao", inline = TRUE),
      conditionalPanel(sprintf("input['%s'] === 'sim'", ns("medidas_repetidas")),
        textInput(ns("ocasioes"), "Ocasiões ou datas previstas, separadas por vírgula:", placeholder = "Ex.: 0, 15, 30 dias"),
        div(class = "alert alert-info mb-0", "A ficha ficará no formato longo: cada unidade aparecerá uma vez por ocasião. As medidas da mesma unidade são ligadas entre si: não as conte como repetições.")))
    )
  )
  if (identical(modo, "experimental")) cartao_medicoes <- conditionalPanel(sprintf("!input['%s']", ns("observacoes_croqui")), cartao_medicoes)
  cartao_variaveis <- card(
    card_header(
      div(class = "d-flex justify-content-between align-items-center flex-wrap gap-2",
        span(if (em_colunas) "Variáveis de resposta" else if (identical(modo, "sorteio")) "O que será medido em cada unidade" else "Declarar variáveis"),
        div(class = "planejamento-variaveis-quantidade d-flex align-items-center flex-wrap gap-3",
          checkboxInput(ns("mostrar_detalhes"), "Faixa e descrição", FALSE),
          tags$label(`for` = ns("n_variaveis"), "Número de variáveis:", class = "mb-0 text-nowrap"),
          numericInput(ns("n_variaveis"), NULL, value = 2, min = 1, max = 20, width = "90px")
        )
      )
    ),
    card_body(style = "padding: 10px; overflow-x: auto;", uiOutput(ns("form_variaveis")))
  )
  previa_ui <- navset_card_tab(
    nav_panel("Planilha de coleta", icon = icon("table"), card_body(DTOutput(ns("planilha")))),
    nav_panel("Dicionário e guia de análise", icon = icon("book-open"), card_body(DTOutput(ns("dicionario"))))
  )
  tagList(
    tags$style(HTML(paste0(
      raiz, " { min-width: 0; }\n",
      raiz, " .planejamento-variaveis-tabela { display: table !important; table-layout: fixed; width: 100% !important; }\n",
      raiz, " .planejamento-variaveis-tabela > thead { display: table-header-group !important; }\n",
      raiz, " .planejamento-variaveis-tabela > tbody { display: table-row-group !important; }\n",
      raiz, " .planejamento-variaveis-tabela > thead > tr, ", raiz, " .planejamento-variaveis-tabela > tbody > tr { display: table-row !important; }\n",
      raiz, " .planejamento-variaveis-tabela th, ", raiz, " .planejamento-variaveis-tabela td { display: table-cell !important; vertical-align: middle; }\n",
      raiz, " .planejamento-variaveis-tabela thead th { background-color: #0F3B5F !important; color: #FFFFFF !important; padding: 10px 12px !important; }\n",
      raiz, " .planejamento-variaveis-tabela tbody td { padding: 7px 12px !important; }\n",
      raiz, " .planejamento-variaveis-tabela .shiny-input-container { margin-bottom: 0; }\n",
      raiz, " .planejamento-variaveis-quantidade .shiny-input-container { margin: 0 !important; }\n",
      # Listas abertas no body: todas as opções visíveis, acima dos cartões.
      ".planejamento-lista-completa { z-index: 2000 !important; }\n",
      ".planejamento-lista-completa .selectize-dropdown-content { max-height: none !important; }\n",
      ".planejamento-lista-completa .option { white-space: normal; padding: 8px 12px; }"
    ))),
    tags$div(id = ns("raiz"),
    if (em_colunas) div(class = "exp-dic-variaveis-grade",
      div(class = "exp-dic-variaveis-contexto", cartao_unidade, cartao_medicoes, cartao_coerencia),
      div(class = "exp-dic-variaveis-respostas", cartao_variaveis)
    ) else tagList(
    if (identical(modo, "sorteio")) {
      cartao_coerencia
    } else {
      layout_columns(col_widths = c(6, 6), cartao_unidade, cartao_coerencia)
    },
    cartao_medicoes, cartao_variaveis, previa_ui
    ),
    if (incluir_downloads) mod_planejamento_variaveis_downloads_ui(id, modo)
    )
  )
}

# As fichas experimentais mostram a própria planilha que alimenta os downloads.
mod_planejamento_variaveis_ficha_ui <- function(id) {
  ns <- NS(id)
  div(class = "exp-dic-ficha", `data-planejamento-layout` = "amplo",
    uiOutput(ns("seletor_avaliacao")), DTOutput(ns("planilha"))
  )
}

# A metodologia lê os mesmos dados do dicionário, com apresentação própria.
mod_planejamento_variaveis_metodologia_ui <- function(id) {
  ns <- NS(id)
  div(class = "met-estudio exp-dic-metodologia-variaveis", `data-planejamento-layout` = "amplo",
    tags$head(tags$link(rel = "stylesheet", href = "metodologia-experimental.css?v=3-fontes-20")),
    navset_tab(id = ns("metodologia_abas"),
      nav_panel("Texto do método", value = "relato",
        div(class = "met-texto-painel", uiOutput(ns("metodo_resumo")),
          uiOutput(ns("metodologia_relato")),
          p(class = "met-rodape", "Os trechos destacados vêm da configuração. Revise o texto para que corresponda ao protocolo realmente executado."))),
      nav_panel("Modelo e hipóteses", value = "modelo", uiOutput(ns("metodologia_variaveis")))))
}

# Os próprios IDs de download podem ficar na ficha, mantendo o servidor de variáveis.
mod_planejamento_variaveis_downloads_ui <- function(id, modo = "experimental") {
  ns <- NS(id)
  div(class = "planejamento-variaveis-downloads",
    layout_columns(
      col_widths = c(3, 3, 3, 3),
      downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)", class = "btn-primary w-100", title = "Inclui a metodologia do planejamento."),
      downloadButton(ns("baixar_planilha"), "Planilha de coleta (.xlsx)", class = "btn-success w-100"),
      downloadButton(ns("baixar_projeto"), "Projeto R (.zip)", class = "btn-success w-100"),
      downloadButton(ns("baixar_dicionario"), "Dicionário (.csv)", class = "btn-outline-primary w-100")
    ),
    helpText(if (identical(modo, "sorteio")) {
      "A planilha de coleta tem duas famílias de coluna: as do marco, já preenchidas pelo sorteio, e as de resposta, em branco para o campo. O dicionário vai numa segunda aba e o projeto R inclui o código que refaz o sorteio."
    } else if (identical(modo, "experimental")) {
      "O projeto reúne a planilha de coleta, o dicionário de dados e um roteiro de análise. Tratamento, bloco e repetição entram depois que o croqui é gerado."
    } else {
      "O projeto reúne a planilha de coleta, o dicionário de dados e a ficha de planejamento em dados/. Eixos e hierarquia entram quando a ficha do delineamento foi enviada; n e sorteio, quando foram calculados e feitos."
    }, style = "font-size: .84rem;")
  )
}

# estrutura_rv: reativo com o sorteio de Como sortear a amostra (lista com
# sorteados e registro). Quando existe, as linhas da ficha são as unidades sorteadas.
mod_planejamento_variaveis_server <- function(id, delineamento_rv = NULL,
                                               estrutura_rv = NULL,
                                               ficha_destino_rv = NULL,
                                               modo = if (is.null(delineamento_rv)) "observacional" else "experimental",
                                               em_colunas = FALSE, respostas_rv = NULL) {
  # Cada chamada no laço de delineamentos guarda seu próprio sorteio e layout.
  force(delineamento_rv)
  force(em_colunas)
  force(respostas_rv)
  moduleServer(id, function(input, output, session) {
    tipos <- c("Qualitativa nominal", "Qualitativa ordinal", "Quantitativa discreta, de contagem",
      "Quantitativa contínua", "Binária, de dois níveis", "Data ou tempo", "Identificador")

    cadastro_dic <- reactiveVal(variaveis_dic_cadastro_vazio())
    ordem_dic <- reactiveVal(NULL)
    revisao_dic <- reactiveVal(0L)
    nomes_dic <- character()
    observadores_dic <- list()
    campos_dic <- c(nome_ = "nome_extenso", reduzido_ = "nome_reduzido", tipo_ = "tipo",
      unidade_ = "unidade", faixa_ = "faixa_ou_niveis", descricao_ = "descricao", artigo_ = "artigo")
    ativas_dic <- reactive({
      ordem <- ordem_dic()
      if (is.null(ordem)) return(NULL)
      cadastro <- cadastro_dic()
      cadastro[match(ordem, cadastro$chave), , drop = FALSE]
    })

    if (em_colunas) {
      respostas_dic <- reactive({
        if (is.function(respostas_rv)) return(planejamento_nomes_respostas(respostas_rv()))
        res <- if (is.function(delineamento_rv)) delineamento_rv() else NULL
        planejamento_nomes_respostas(res$response_var)
      })
      observeEvent(respostas_dic(), {
        nomes <- respostas_dic()
        if (identical(nomes, nomes_dic)) return()
        novo <- variaveis_dic_conciliar(nomes, isolate(cadastro_dic()))
        nomes_dic <<- nomes
        cadastro_dic(novo$cadastro)
        ordem_dic(novo$ordem)
        revisao_dic(isolate(revisao_dic()) + 1L)
        # Sem esperar a confirmação do navegador: quando o número já era esse
        # (ao renomear uma resposta), ele não responde, e a espera travava o campo.
        updateNumericInput(session, "n_variaveis", value = length(nomes), min = length(nomes), max = max(20L, length(nomes)))
      }, priority = 100)

      # A quantidade pode incluir respostas adicionais, mas nunca omitir as do planejamento.
      observeEvent(input$n_variaveis, {
        ordem <- isolate(ordem_dic())
        if (is.null(ordem)) return()
        n <- as.integer(input$n_variaveis)
        if (is.na(n) || n < 1L) return()
        minimo <- length(nomes_dic)
        if (n < minimo) {
          updateNumericInput(session, "n_variaveis", value = minimo)
          return()
        }
        if (n == length(ordem)) return()
        cadastro <- isolate(cadastro_dic())
        base <- paste0("resposta:", tolower(nomes_dic))
        extras <- if (n > minimo) paste0("manual:", seq_len(n - minimo)) else character()
        for (chave in setdiff(extras, cadastro$chave)) {
          seguro <- tail(make.unique(c(cadastro$nome_reduzido, "variavel"), sep = "_"), 1)
          cadastro <- rbind(cadastro, data.frame(chave = chave, nome_planejado = "", nome_extenso = "",
            nome_reduzido = seguro, tipo = "Quantitativa contínua", unidade = "", faixa_ou_niveis = "",
            descricao = "", reduzido_manual = FALSE, artigo = "o", artigo_manual = FALSE, stringsAsFactors = FALSE))
        }
        cadastro_dic(cadastro)
        ordem_dic(c(base, extras))
        revisao_dic(isolate(revisao_dic()) + 1L)
      })

      # Os campos escrevem no cadastro por resposta, sem reconstruir a tabela a cada tecla.
      observe({
        ordem <- ordem_dic()
        revisao_dic()
        lapply(observadores_dic, function(x) x$destroy())
        observadores_dic <<- list()
        for (i in seq_along(ordem)) for (prefixo in names(campos_dic)) local({
          chave <- ordem[[i]]; indice <- i; prefixo_campo <- prefixo
          campo <- unname(campos_dic[[prefixo]])
          controle <- paste0(prefixo, i)
          obs <- observeEvent(input[[controle]], {
            valor <- as.character(input[[controle]])
            if (length(valor) != 1L) return()
            cadastro <- isolate(cadastro_dic())
            pos <- match(chave, cadastro$chave)
            if (is.na(pos) || identical(cadastro[[campo]][[pos]], valor)) return()
            if (campo == "tipo" && !valor %in% tipos) return()
            if (campo == "artigo" && !is.element(valor, c("a", "o"))) return()
            cadastro[[campo]][[pos]] <- valor
            if (campo == "artigo") cadastro$artigo_manual[[pos]] <- valor != metodo_artigo(cadastro$nome_extenso[[pos]])
            if (campo == "nome_extenso" && !cadastro$artigo_manual[[pos]]) {
              cadastro$artigo[[pos]] <- metodo_artigo(valor)
              updateSelectInput(session, paste0("artigo_", indice), selected = cadastro$artigo[[pos]])
            }
            if (campo == "nome_reduzido") cadastro$reduzido_manual[[pos]] <- nzchar(valor)
            if (campo == "nome_extenso" && !cadastro$reduzido_manual[[pos]]) {
              seguro <- tail(make.unique(c(cadastro$nome_reduzido[-pos], gerar_nome_reduzido(valor)), sep = "_"), 1)
              cadastro$nome_reduzido[[pos]] <- seguro
              updateTextInput(session, paste0("reduzido_", indice), value = seguro)
            }
            cadastro_dic(cadastro)
          }, ignoreInit = TRUE)
          observadores_dic[[length(observadores_dic) + 1L]] <<- obs
        })
      }, priority = 50)
    }

    # O formulário DIC relê o cadastro somente quando sua estrutura muda.
    valor_atual <- function(campo, padrao = "") {
      if (em_colunas) {
        dados <- isolate(ativas_dic())
        indice <- as.integer(sub("^.*_", "", campo))
        coluna <- campos_dic[[sub("[0-9]+$", "", campo)]]
        if (!is.null(dados) && indice <= nrow(dados) && !is.null(coluna)) return(dados[[coluna]][[indice]])
      }
      isolate(input[[campo]]) %||% padrao
    }

    # No DIC, campos por variável cabem na coluna direita; os demais usam a tabela.
    output$form_variaveis <- renderUI({
      n <- if (em_colunas) {
        revisao_dic()
        length(ordem_dic())
      } else input$n_variaveis
      req(n)
      # Faixa de validação e descrição são opcionais e ficam escondidas por padrão.
      detalhes <- isTRUE(input$mostrar_detalhes)
      # No modo sorteio, todas as variáveis declaradas são respostas; a primeira costuma ser contínua.
      tipo_padrao <- function(i) if (em_colunas || i == 1 || identical(modo, "sorteio")) "Quantitativa contínua" else "Qualitativa nominal"
      if (em_colunas) {
        rotulo <- function(texto, i) tags$span(class = "visually-hidden", paste(texto, "— variável", i))
        return(tags$table(class = "exp-dic-variaveis-tabela",
          tags$colgroup(lapply(c("4%", "26%", "22%", "33%", "15%"), function(largura) tags$col(style = paste0("width:", largura)))),
          tags$thead(tags$tr(lapply(c("Nº", "Artigo / nome por extenso", "Nome reduzido", "Tipo de dado", "Unidade"),
            function(texto) tags$th(scope = "col", texto)))),
          tags$tbody(lapply(seq_len(n), function(i) tagList(
            tags$tr(class = "exp-dic-variavel",
              tags$th(scope = "row", i),
              tags$td(div(class = "met-variavel-nome", selectInput(session$ns(paste0("artigo_", i)), rotulo("Artigo", i), choices = c("a", "o"), selected = valor_atual(paste0("artigo_", i), "o"), selectize = FALSE), textInput(session$ns(paste0("nome_", i)), rotulo("Nome por extenso", i), value = valor_atual(paste0("nome_", i)), width = "100%"))),
              tags$td(textInput(session$ns(paste0("reduzido_", i)), rotulo("Nome reduzido", i), value = valor_atual(paste0("reduzido_", i)), width = "100%")),
              tags$td(selectizeInput(session$ns(paste0("tipo_", i)), rotulo("Tipo de dado", i), choices = tipos,
                selected = valor_atual(paste0("tipo_", i), tipo_padrao(i)), width = "100%",
                options = list(dropdownParent = "body", dropdownClass = "selectize-dropdown planejamento-lista-completa"))),
              tags$td(textInput(session$ns(paste0("unidade_", i)), rotulo("Unidade", i), value = valor_atual(paste0("unidade_", i)), placeholder = "cm, g, mg/L", width = "100%"))
            ),
            if (detalhes) tags$tr(class = "exp-dic-variavel-complemento", tags$td(colspan = 5,
              div(class = "exp-dic-variavel-detalhes",
                textInput(session$ns(paste0("faixa_", i)), "Faixa ou níveis", value = valor_atual(paste0("faixa_", i)), placeholder = "0 a 50", width = "100%"),
                textInput(session$ns(paste0("descricao_", i)), "Descrição", value = valor_atual(paste0("descricao_", i)), width = "100%")
              )
            ))
          )))
        ))
      }
      tags$table(class = "table table-hover align-middle mb-0 planejamento-variaveis-tabela",
        style = if (detalhes) "min-width: 1250px;" else "min-width: 950px;",
        tags$thead(style = "background: #0F3B5F; color: white;",
          tags$tr(tags$th("Variável", style = "width: 7%;"), tags$th("Nome por extenso", style = "width: 26%;"),
            tags$th("Nome reduzido", style = "width: 20%;"), tags$th("Tipo de dado", style = "width: 27%;"),
            tags$th("Unidade", style = "width: 12%;"),
            if (detalhes) tags$th("Faixa ou níveis", style = "width: 14%;"),
            if (detalhes) tags$th("Descrição", style = "width: 22%;"))),
        tags$tbody(lapply(seq_len(n), function(i) tags$tr(
          tags$td(strong(i)),
          tags$td(textInput(session$ns(paste0("nome_", i)), NULL, value = valor_atual(paste0("nome_", i)), width = "100%")),
          tags$td(textInput(session$ns(paste0("reduzido_", i)), NULL, value = valor_atual(paste0("reduzido_", i)), width = "100%")),
          # A lista abre fora da tabela (que tem rolagem lateral) e mostra os sete tipos de uma vez.
          tags$td(selectizeInput(session$ns(paste0("tipo_", i)), NULL, choices = tipos,
            selected = valor_atual(paste0("tipo_", i), tipo_padrao(i)), width = "100%",
            options = list(dropdownParent = "body", dropdownClass = "selectize-dropdown planejamento-lista-completa"))),
          tags$td(textInput(session$ns(paste0("unidade_", i)), NULL, value = valor_atual(paste0("unidade_", i)),
            placeholder = "cm, g, mg/L", width = "100%")),
          if (detalhes) tags$td(textInput(session$ns(paste0("faixa_", i)), NULL, value = valor_atual(paste0("faixa_", i)),
            placeholder = "0 a 50", width = "100%")),
          if (detalhes) tags$td(textInput(session$ns(paste0("descricao_", i)), NULL, value = valor_atual(paste0("descricao_", i)), width = "100%"))
        )))
      )
    })

    # Sugere o nome seguro assim que o pesquisador informa o nome por extenso.
    if (!em_colunas) observe({
      n <- input$n_variaveis
      req(n)
      lapply(seq_len(n), function(i) observeEvent(input[[paste0("nome_", i)]], {
        nome <- input[[paste0("nome_", i)]]
        if (nzchar(nome %||% "")) updateTextInput(session, paste0("reduzido_", i), value = gerar_nome_reduzido(nome))
      }, ignoreInit = TRUE))
    })

    especificacao <- reactive({
      if (em_colunas) {
        dados <- ativas_dic()
        req(dados, nrow(dados) > 0L)
        nomes <- dados$nome_reduzido
        vazios <- !nzchar(nomes)
        nomes[vazios] <- vapply(dados$nome_extenso[vazios], gerar_nome_reduzido, character(1))
        dados$nome_reduzido <- make.unique(vapply(nomes, gerar_nome_reduzido, character(1)), sep = "_")
        dados$papel <- "Resposta"
        return(dados[, c("nome_extenso", "nome_reduzido", "tipo", "papel", "unidade", "faixa_ou_niveis", "descricao", "artigo"), drop = FALSE])
      }
      n <- input$n_variaveis
      req(n)
      nomes <- vapply(seq_len(n), function(i) input[[paste0("reduzido_", i)]] %||% "", character(1))
      nomes[nomes == ""] <- vapply(seq_len(n)[nomes == ""], function(i) gerar_nome_reduzido(input[[paste0("nome_", i)]] %||% ""), character(1))
      nomes <- make.unique(vapply(nomes, gerar_nome_reduzido, character(1)), sep = "_")
      # Lê um campo de texto de cada linha do formulário.
      campo <- function(prefixo) vapply(seq_len(n), function(i) input[[paste0(prefixo, i)]] %||% "", character(1))
      data.frame(
        nome_extenso = campo("nome_"),
        nome_reduzido = nomes,
        tipo = vapply(seq_len(n), function(i) input[[paste0("tipo_", i)]] %||% tipos[1], character(1)),
        # Depois de um sorteio, o que se declara aqui é o que será medido: tudo é resposta.
        papel = if (identical(modo, "sorteio")) rep("Resposta", n) else ifelse(seq_len(n) == 1, "Resposta", "Fator"),
        unidade = campo("unidade_"),
        faixa_ou_niveis = campo("faixa_"),
        descricao = campo("descricao_"),
        stringsAsFactors = FALSE
      )
    })

    # As opções do croqui prevalecem sobre os controles antigos quando estão ativas.
    observacoes_croqui <- reactive({
      if (is.null(delineamento_rv)) return(NULL)
      delineamento_rv()$observacoes
    })
    observe({ updateCheckboxInput(session, "observacoes_croqui", value = isTRUE(observacoes_croqui()$ativa)) })
    output$resumo_medicoes_croqui <- renderUI({
      req(isTRUE(observacoes_croqui()$ativa))
      tagList(p(experimental_resumo_observacoes(delineamento_rv())), p("Cada registro identifica UE × avaliação × observação. Ajuste essas quantidades na aba do croqui; as observações não acrescentam repetições."))
    })
    # Usa a estrutura do croqui como ponto de partida, quando este módulo está no ramo experimental.
    contexto_experimental <- reactive({
      if (is.null(delineamento_rv)) return(NULL)
      res <- delineamento_rv()
      if (is.null(res) || isTRUE(res$error)) return(NULL)
      # A coleta espacial já está na ordem física; o sorteio original permanece em res$df.
      if (!is.null(res$coleta_planejada)) return(res$coleta_planejada)
      if (!is.null(res$coleta_espacial)) return(res$coleta_espacial)
      manter <- intersect(c("UE", "Tratamento", "Bloco", "Fator_A", "Fator_B", "Parcela", "Subparcela", "Fator_Main", "Fator_Sub", "Repeticao", "Linha", "Coluna"), names(res$df))
      res$df[, manter, drop = FALSE]
    })

    # O sorteio de Como sortear a amostra, quando já foi feito.
    sorteio_atual <- reactive({
      if (is.null(estrutura_rv)) return(NULL)
      tryCatch(estrutura_rv(), error = function(e) NULL)
    })

    # As unidades sorteadas entram com todas as colunas do marco (identificador, estrato, ordem...).
    contexto_observacional <- reactive({
      s <- sorteio_atual()
      if (is.null(s) || is.null(s$sorteados)) return(NULL)
      s$sorteados
    })

    # A estrutura vem sempre do planejamento escolhido, nunca de um novo tamanho digitado aqui.
    contexto_planejamento <- reactive({
      experimental <- contexto_experimental()
      if (!is.null(experimental)) return(experimental)
      contexto_observacional()
    })

    output$resumo_planejamento <- renderUI({
      base <- contexto_planejamento()
      if (is.null(base)) {
        return(div(class = "alert alert-warning mb-0", "Primeiro gere o croqui ou execute o sorteio. A quantidade de linhas da ficha virá automaticamente desse planejamento."))
      }
      if (!is.null(contexto_experimental())) {
        res <- delineamento_rv()
        # Uma avaliação temporal não cria uma nova unidade no quadrado reversível.
        if (identical(res$design_type, "DQL") && identical(res$aplicacao, "reversivel")) return(div(class = "alert alert-success mb-0", strong("DQL reversível"), ": ", length(res$levels_vec), " unidades acompanhadas em ", length(res$levels_vec), " períodos; ", nrow(base), " registros de unidade × período."))
        if (isTRUE(res$observacoes$ativa)) return(div(class = "alert alert-success mb-0", strong(length(unique(base$UE))), " UEs e ", strong(nrow(base)), " registros de coleta. ", if (identical(res$design_type, "split_plot")) paste(length(unique(base$Parcela)), "parcelas; o fator principal é comparado entre parcelas.")))
        if (identical(res$design_type, "split_plot")) return(div(class = "alert alert-success mb-0",
          strong("Parcelas subdivididas"), ": ", length(unique(base$Parcela)), " parcelas e ", nrow(base),
          " subparcelas. O fator principal é comparado entre parcelas; cada linha da ficha identifica uma subparcela."))
        return(div(class = "alert alert-success mb-0",
          strong("Delineamento experimental"), ": a ficha terá ", strong(nrow(base)), " unidade(s) definida(s) pelo planejamento."))
      }
      r <- sorteio_atual()$registro
      div(class = "alert alert-success mb-0",
        strong(sprintf("%s, semente %d.", nome_metodo_sorteio(r$metodo), r$semente)),
        sprintf(" A ficha terá %d unidade(s). Colunas herdadas do marco: %s.", nrow(base), paste(names(base), collapse = ", ")),
        if (isTRUE(r$aninhado)) tags$div(class = "mt-1", icon("sitemap"),
          sprintf(" Unidades aninhadas em %s: a ficha registra %s como efeito aleatório para o modelo misto.", r$conglomerado, r$conglomerado)))
    })

    output$alerta_pseudorreplicacao <- renderUI({
      if (isTRUE(observacoes_croqui()$ativa) || is.null(delineamento_rv) || !identical(input$relacao_ue, "subunidade")) return(NULL)
      if (!identical(delineamento_rv()$design_type, "DIC")) return(div(class = "alert alert-info mt-3 mb-0",
        "Medições dentro da mesma unidade não acrescentam repetições independentes. Preserve os identificadores e escolha a agregação ou um modelo que respeite os blocos, os fatores e os níveis de casualização deste planejamento."))
      if (identical(input$caminho_subunidade, "agregar")) {
        div(class = "alert alert-warning mt-3 mb-0", strong("Atenção: pseudorreplicação. "),
          "Vários indivíduos no mesmo tanque não são réplicas independentes do tratamento. Registre a média por tanque, com uma linha por UE; ou registre cada subunidade com o código do tanque e use a ANOVA com subamostras.")
      } else {
        div(class = "alert alert-info mt-3 mb-0", strong("Estrutura hierárquica reconhecida. "),
          "A ficha manterá a identificação da UE e da subunidade. Para um fator e um nível de agrupamento, use ANOVA com subamostras; a ficha pode preencher essas colunas na análise.")
      }
    })

    planilha <- reactive({
      base <- contexto_planejamento()
      if (is.null(base)) {
        # Sem planejamento, a ficha começa vazia, só com a coluna da unidade escolhida.
        unidade <- if (identical(input$unidade, "outro")) input$unidade_livre else input$unidade
        id <- paste0("id_", gerar_nome_reduzido(unidade %||% "unidade"))
        base <- data.frame(setNames(list(character(0)), id), check.names = FALSE)
      }
      if (!isTRUE(observacoes_croqui()$ativa) && !is.null(delineamento_rv) && identical(input$relacao_ue, "subunidade") && identical(input$caminho_subunidade, "hierarquico")) {
        n_sub <- input$n_subunidades %||% 1
        base <- base[rep(seq_len(nrow(base)), each = n_sub), , drop = FALSE]
        base$id_subunidade <- rep(sprintf("sub_%02d", seq_len(n_sub)), times = nrow(base) / n_sub)
      }
      if (!isTRUE(observacoes_croqui()$ativa) && identical(input$medidas_repetidas, "sim")) {
        ocasioes <- trimws(strsplit(input$ocasioes %||% "", ",")[[1]])
        ocasioes <- ocasioes[nzchar(ocasioes)]
        if (!length(ocasioes)) ocasioes <- "ocasião_1"
        base <- base[rep(seq_len(nrow(base)), each = length(ocasioes)), , drop = FALSE]
        base$ocasiao <- rep(ocasioes, times = nrow(base) / length(ocasioes))
      }
      for (nm in especificacao()$nome_reduzido) if (!nm %in% names(base)) base[[nm]] <- rep(NA_character_, nrow(base))
      base
    })

    ficha_analise <- reactive({
      base <- planilha()
      hierarquica <- !is.null(delineamento_rv) &&
        identical(input$relacao_ue, "subunidade") &&
        identical(input$caminho_subunidade, "hierarquico")
      sorteio <- if (is.null(contexto_experimental())) sorteio_atual() else NULL
      # Sorteio por conglomerados com mais de uma unidade por grupo: unidade aninhada no conglomerado.
      aninhado_sorteio <- !is.null(sorteio) && isTRUE(sorteio$registro$aninhado)
      if (aninhado_sorteio) hierarquica <- TRUE
      unidade_coluna <- if ("UE" %in% names(base)) "UE" else if (aninhado_sorteio) {
        # O conglomerado é a unidade independente; o identificador é a subamostra dentro dele.
        sorteio$registro$conglomerado
      } else if (!is.null(sorteio)) {
        sorteio$registro$id
      } else if ("id_unidade" %in% names(base)) {
        "id_unidade"
      } else if (length(names(base))) names(base)[1] else "id_unidade"
      especificado <- especificacao()
      experimental <- contexto_experimental()
      subamostra <- if (aninhado_sorteio) sorteio$registro$id else if (hierarquica) "id_subunidade" else ""
      tipo_exp <- if (!is.null(experimental)) delineamento_rv()$design_type else NULL
      # Parte da ficha de planejamento (contrato 1) que esta tela conhece. Origem,
      # tipo e eixos só são declarados aqui no ramo experimental; no observacional
      # eles vêm da aba do delineamento e não podem ser apagados.
      parte <- list(
        resposta_coluna = especificado$nome_reduzido[especificado$papel == "Resposta"][1],
        unidade_coluna = unidade_coluna,
        hierarquia = list(
          colunas_id = c(unidade_coluna, if (nzchar(subamostra)) subamostra,
                         intersect(c("Bloco", "Linha", "Coluna", "Repeticao", "Parcela", "Subparcela", "Fator_A", "Fator_B", "Fator_Main", "Fator_Sub"), names(base))),
          subamostra_coluna = subamostra,
          # Aninhamento declarado pela amostragem: o menu de análise sugere o modelo misto.
          efeito_aleatorio = if (aninhado_sorteio) sorteio$registro$conglomerado else NULL,
          momentos = if (identical(input$medidas_repetidas, "sim")) unique(base$ocasiao) else NULL
        ),
        # Como as unidades foram escolhidas, quando houve sorteio.
        sorteio = ficha_parte_sorteio(sorteio)$sorteio,
        analise_sugerida = if (hierarquica) "anova_mista_subamostras" else "anova_um_fator"
      )
      if (!is.null(experimental)) {
        parte$origem <- "Planejamento de variáveis do experimento"
        parte$tipo <- tipo_exp
        # Conserva os identificadores nomeados dos fatores e a ordem física da coleta.
        parte$hierarquia$colunas_id <- setdiff(names(experimental), "Tratamento")
        # Registra o sorteio confirmado sem inferir uma análise automática para os novos fluxos.
        if (!is.null(delineamento_rv()$metadados_coleta)) parte$sorteio <- list(metodo = tipo_exp, semente = delineamento_rv()$seed, parametros = list(disposicao = delineamento_rv()$disposicao), unidades_selecionadas = experimental)
        # No reversível, unidade e período identificam avaliações dependentes.
        if (identical(tipo_exp, "DQL") && identical(delineamento_rv()$aplicacao, "reversivel")) {
          parte$unidade_coluna <- names(experimental)[2]
          parte$hierarquia$repeticao_temporal <- TRUE
          parte$hierarquia$momentos <- unique(experimental$Período)
          parte$eixos <- list(tempo = list(coluna = "Período", nomes = unique(experimental$Período)))
        }
        parte$eixos$grupos <- list(coluna = "Tratamento", niveis = length(unique(experimental$Tratamento)))
        # Conserva os papéis dos fatores mesmo quando a ficha usa os nomes informados.
        if (!is.null(delineamento_rv()$coleta_espacial) && is.element(tipo_exp, c("fatorial", "superficie", "fatorial_dbc", "split_plot"))) {
          # Recupera os nomes na ordem A/B do contrato da disposição.
          nomes_fatores <- delineamento_rv()$geometria$metadados$nomes_fatores
          # Reproduz a proteção contra nomes reservados usada na coleta.
          colunas_fatores <- if (all(is.element(nomes_fatores, names(experimental)))) nomes_fatores else paste(c("Fator A", "Fator B"), nomes_fatores, sep = ": ")
          # Registra os eixos sem inferir uma análise automática.
          parte$eixos$fator_a <- list(coluna = colunas_fatores[1], nome = nomes_fatores[1])
          # Mantém o segundo fator separado do tratamento combinado.
          parte$eixos$fator_b <- list(coluna = colunas_fatores[2], nome = nomes_fatores[2])
          # No split-plot, explicita os dois níveis de casualização nos arquivos exportados.
          if (identical(tipo_exp, "split_plot")) parte$hierarquia <- utils::modifyList(parte$hierarquia, list(parcela_coluna = "Parcela", subparcela_coluna = "Subparcela", fator_principal_coluna = colunas_fatores[1], fator_subdividido_coluna = colunas_fatores[2], unidade_fator_principal = "Parcela"))
        }
        if (isTRUE(observacoes_croqui()$ativa)) {
          o <- observacoes_croqui()
          parte$unidade_coluna <- "UE"
          parte$hierarquia$subamostra_coluna <- if (o$k > 1) o$coluna else ""
          parte$hierarquia$observacoes_por_ue <- o$k
          parte$hierarquia$unidade_observada <- o$unidade
          parte$hierarquia$repeticao_temporal <- o$t > 1
          parte$hierarquia$momentos <- if (o$t > 1) o$rotulos else NULL
          if (o$t > 1) parte$eixos$tempo <- list(coluna = "Avaliação", nomes = o$rotulos)
        }
        # Só o DIC tem passagem validada para uma análise; nos demais a sugestão fica NULL.
        if (!identical(tipo_exp, "dic")) parte["analise_sugerida"] <- list(NULL)
      }
      parte
    })

    # Ficha consolidada: a enviada pelos outros módulos (delineamento, n, sorteio)
    # com a parte desta tela por cima. É ela que vai para a planilha e para o projeto.
    ficha_consolidada <- reactive({
      recebida <- if (is.function(ficha_destino_rv)) ficha_destino_rv() else NULL
      ficha <- ficha_mesclar(recebida, ficha_analise())
      if (is.null(ficha$origem)) {
        ficha$origem <- if (identical(modo, "sorteio")) "Sorteio do marco amostral" else "Planejamento de variáveis observacionais"
      }
      ficha
    })

    observeEvent(input$enviar_ficha_analises, {
      if (is.function(ficha_destino_rv)) ficha_destino_rv(ficha_consolidada())
      f <- ficha_consolidada()
      showNotification(
        if (!is.null(f$hierarquia$efeito_aleatorio)) {
          sprintf("Ficha enviada. O modelo misto receberá %s como efeito aleatório e %s como unidade dentro dele.",
            f$unidade_coluna, ficha_subamostra_coluna(f))
        } else if (ficha_tem_subamostras(f)) {
          "Ficha enviada. A ANOVA com subamostras receberá UE e id_subunidade automaticamente."
        } else {
          "Ficha enviada. Como cada linha representa uma unidade, a ANOVA comum é a sugestão inicial."
        },
        type = "message", duration = 7
      )
    }, ignoreInit = TRUE)

    # Dicionário completo: colunas estruturais herdadas do sorteio + variáveis de resposta declaradas.
    dicionario_completo <- reactive({
      d <- especificacao()
      d$guia_analise <- vapply(d$tipo, guia_analise_planejada, character(1), delineamento_rv = delineamento_rv)
      base <- contexto_observacional()
      # Na superfície de resposta, os fatores também são números com unidade: entram no dicionário.
      if (!is.null(contexto_experimental()) && identical(delineamento_rv()$design_type, "superficie"))
        return(rbind(planejar_sup_dicionario(delineamento_rv(), names(contexto_experimental())), d[, setdiff(names(d), "artigo")]))
      if (is.null(base) || !is.null(contexto_experimental())) return(d)
      id <- sorteio_atual()$registro$id
      estruturais <- names(base)
      # O tipo de cada coluna estrutural é deduzido do conteúdo: identificador, número ou categoria.
      tipo_estrutural <- vapply(estruturais, function(col) dplyr::case_when(
        col == id ~ "Identificador",
        is.numeric(base[[col]]) ~ "Quantitativa contínua",
        TRUE ~ "Qualitativa nominal"
      ), character(1))
      e <- data.frame(
        nome_extenso = estruturais, nome_reduzido = estruturais, tipo = tipo_estrutural,
        papel = "Estrutural (marco amostral)", unidade = "", faixa_ou_niveis = "",
        descricao = "Preenchida pelo sorteio", stringsAsFactors = FALSE
      )
      e$guia_analise <- vapply(e$tipo, guia_analise_variavel, character(1))
      rbind(e, d)
    })

    # Abas da planilha de coleta: os dados, o dicionário e, se houve sorteio, o registro dele.
    abas_planilha <- reactive({
      if (isTRUE(observacoes_croqui()$t > 1)) return(experimental_abas_avaliacoes(planilha(), observacoes_croqui()))
      abas <- list(coleta = planilha(), dicionario = dicionario_completo())
      s <- if (is.null(contexto_experimental())) sorteio_atual() else NULL
      if (!is.null(s)) abas$registro_sorteio <- tabela_registro_sorteio(s$registro)
      # A ficha de planejamento viaja com a planilha, como metadados em aba própria.
      abas$ficha_planejamento <- ficha_tabela(ficha_consolidada())
      # O cabeçalho físico acompanha os mesmos dados no Excel e no Projeto R.
      if (!is.null(delineamento_rv) && !is.null(delineamento_rv()$metadados_coleta)) abas$disposicao <- delineamento_rv()$metadados_coleta
      abas
    })

    output$seletor_avaliacao <- renderUI({
      o <- observacoes_croqui(); req(isTRUE(o$t > 1))
      selectInput(session$ns("avaliacao_ficha"), "Avaliação", choices = c("Todas" = "todas", stats::setNames(as.character(seq_len(o$t)), o$rotulos)), selected = "todas", width = "100%")
    })
    output$planilha <- renderDT({
      dados <- planilha()
      o <- observacoes_croqui()
      if (isTRUE(o$t > 1) && !is.null(input$avaliacao_ficha) && input$avaliacao_ficha != "todas") {
        indice <- suppressWarnings(as.integer(input$avaliacao_ficha))
        if (!is.na(indice) && is.element(indice, seq_len(o$t))) dados <- dados[dados$Avaliação == o$rotulos[indice], , drop = FALSE]
      }
      ficha_compacta <- em_colunas && !is.null(delineamento_rv) &&
        isTRUE(is.element(delineamento_rv()$design_type, c("DIC", "DBC", "DQL", "fatorial", "superficie", "fatorial_dbc", "split_plot")))
      opcoes <- list(pageLength = if (em_colunas) 10 else 12, scrollX = TRUE, dom = "tip", language = preparo_idioma_tabela())
      if (ficha_compacta) {
        # A largura acompanha o cabeçalho inteiro; a primeira coluna nem sempre é UE.
        opcoes$autoWidth <- TRUE
        coluna_ue <- which(names(dados) == "UE") - 1L
        opcoes$columnDefs <- c(
          if (length(coluna_ue)) list(list(targets = coluna_ue, className = "dt-center exp-ficha-ue", width = "3.5rem")),
          list(list(targets = "_all", className = "dt-center", width = "7.2rem")))
      }
      # A vírgula decimal é só da tela: na planilha, o valor continua número.
      if (ficha_compacta && identical(delineamento_rv()$design_type, "superficie"))
        opcoes$columnDefs <- c(list(list(targets = match(planejar_sup_colunas(delineamento_rv(), names(dados)), names(dados)) - 1L, className = "dt-center", width = "7.2rem",
          render = DT::JS("function(v, tipo) { return tipo === 'display' && v !== null ? String(v).replace('.', ',') : v; }"))), opcoes$columnDefs)
      datatable(dados, rownames = FALSE, options = opcoes,
        class = paste("stripe hover", if (ficha_compacta) "exp-ficha-uniforme" else ""))
    })
    output$dicionario <- renderDT({
      datatable(dicionario_completo(), rownames = FALSE, options = list(pageLength = if (em_colunas) 10 else 12, scrollX = TRUE, dom = "tip", language = preparo_idioma_tabela()), class = "stripe hover")
    })
    # Os fatores têm metadados de análise próprios; as caixas não participam do sorteio.
    fatores_metodo_atuais <- reactive({
      if (is.null(delineamento_rv) || is.null(delineamento_rv())) return(list())
      metodo_fatores(delineamento_rv())
    })
    catalogo_fatores_metodo <- reactiveVal(list())
    numero_fatores_metodo <- reactiveVal(0L)
    observe({
      fatores <- fatores_metodo_atuais()
      catalogo_fatores_metodo(fatores)
      numero_fatores_metodo(length(fatores))
      # Atualizar o rótulo preserva o estado e a unidade já informados.
      for (i in seq_along(fatores)) updateCheckboxInput(session, paste0("fator_quantitativo_", i),
        label = paste0(fatores[[i]]$nome, ": níveis quantitativos"))
    })
    fatores_metodo <- reactive(catalogo_fatores_metodo())
    avisos_quantitativos <- reactiveVal(character())
    output$fatores_quantitativos <- renderUI({
      n <- numero_fatores_metodo()
      # Na superfície de resposta, os fatores já são números, com a unidade dada no planejamento.
      if (!is.null(delineamento_rv()) && identical(isolate(delineamento_rv())$design_type, "superficie")) return(NULL)
      if (!n) return(NULL)
      fatores <- isolate(fatores_metodo())
      # Os controles só são recriados quando muda o número de fatores.
      div(class = "met-fatores", lapply(seq_len(n), function(i) {
        f <- fatores[[i]]
        tagList(div(class = "met-fator-linha",
          checkboxInput(session$ns(paste0("fator_quantitativo_", i)), label = span(title = "Os níveis deste fator são valores numéricos (doses, densidades, temperaturas)", paste0(f$nome, ": níveis quantitativos")), value = isTRUE(isolate(input[[paste0("fator_quantitativo_", i)]])) && metodo_niveis_numericos(f$niveis)),
          conditionalPanel(sprintf("input['%s']", session$ns(paste0("fator_quantitativo_", i))), textInput(session$ns(paste0("fator_unidade_", i)), "Unidade dos níveis", value = isolate(input[[paste0("fator_unidade_", i)]]) %||% "", placeholder = "peixes/m³"))))
      }))
    })
    observe({
      fatores <- fatores_metodo_atuais(); anteriores <- isolate(avisos_quantitativos()); avisos <- character()
      for (i in seq_along(fatores)) {
        chave <- as.character(i)
        invalido <- !metodo_niveis_numericos(fatores[[i]]$niveis)
        marcado <- isTRUE(input[[paste0("fator_quantitativo_", i)]])
        if (invalido && (marcado || is.element(chave, names(anteriores)))) avisos[chave] <- paste0(fatores[[i]]$nome, ": informe pelo menos dois níveis numéricos distintos. A opção quantitativa foi desmarcada.")
        if (invalido && marcado) updateCheckboxInput(session, paste0("fator_quantitativo_", i), value = FALSE)
      }
      avisos_quantitativos(avisos)
    })
    output$aviso_fatores_quantitativos <- renderUI({ if (length(avisos_quantitativos())) p(class = "met-aviso-fator", role = "status", paste(avisos_quantitativos(), collapse = " ")) })
    quantitativos_metodo <- reactive(lapply(seq_along(fatores_metodo()), function(i) list(quantitativo = isTRUE(input[[paste0("fator_quantitativo_", i)]]), unidade = input[[paste0("fator_unidade_", i)]] %||% "")))
    metodologia_conteudo <- reactive({
      if (!em_colunas || is.null(delineamento_rv)) return(NULL)
      plano <- delineamento_rv()
      if (is.null(plano)) return(NULL)
      if (!isTRUE(plano$observacoes$ativa)) {
        o <- plano$observacoes %||% experimental_observacoes()
        if (identical(input$medidas_repetidas, "sim")) {
          nomes <- trimws(unlist(strsplit(input$ocasioes %||% "", ",", fixed = TRUE))); nomes <- nomes[nzchar(nomes)]
          if (length(nomes)) { o$t <- length(nomes); o$rotulos <- nomes }
        }
        if (identical(input$relacao_ue, "subunidade")) {
          if (identical(input$caminho_subunidade, "hierarquico")) o$k <- max(1L, as.integer(input$n_subunidades %||% 1L)) else plano$metodo_agregar_subunidades <- TRUE
        }
        o$ativa <- o$k > 1 || o$t > 1; plano$observacoes <- o
      }
      metodologia_experimental_conteudo(especificacao(), plano,
        unidade = input$unidade %||% "tanque", unidade_livre = input$unidade_livre,
        quantitativos = quantitativos_metodo(), tempo = "futuro",
        relacao_ue = input$relacao_ue, caminho_subunidade = input$caminho_subunidade,
        medidas_repetidas = input$medidas_repetidas, ocasioes = input$ocasioes)
    })
    metodologia_aguardando <- function() div(class = "met-nota", "Gere o croqui para compor a metodologia com o planejamento e as variáveis declaradas.")
    output$metodo_resumo <- renderUI({ c <- metodologia_conteudo(); req(c); metodo_resumo_ui(c) })
    output$metodologia_relato <- renderUI({
      c <- metodologia_conteudo()
      if (is.null(c)) return(metodologia_aguardando())
      metodo_secoes_ui(c, session$ns)
    })
    output$metodologia_variaveis <- renderUI({
      div(class = "met-modelo-grade",
        div(class = "met-modelo-coluna", h6("Hipóteses"), uiOutput(session$ns("metodo_hipoteses_controles")), uiOutput(session$ns("metodo_hipoteses")),
          h6("Pressupostos"), uiOutput(session$ns("metodo_pressupostos"))),
        div(class = "met-modelo-coluna", h6("Modelo estatístico"), uiOutput(session$ns("metodo_modelo_completo"))))
    })
    catalogo_variaveis_metodo <- reactiveVal(NULL)
    catalogo_fontes_metodo <- reactiveVal(NULL)
    observe({
      c <- metodologia_conteudo()
      if (is.null(c) || !is.null(c$invalido)) return()
      # reactiveVal só invalida os controles quando as opções de fato mudam.
      catalogo_variaveis_metodo(stats::setNames(as.character(seq_len(nrow(c$especificacao))), c$especificacao$nome_extenso))
      pares <- c$pares
      catalogo_fontes_metodo(if (length(pares) > 3) stats::setNames(vapply(pares, function(h) h$id, character(1)), vapply(pares, function(h) h$titulo, character(1))) else character())
    })
    output$metodo_hipoteses_controles <- renderUI({
      tagList(uiOutput(session$ns("metodo_seletor_variavel")), uiOutput(session$ns("metodo_seletor_fonte")))
    })
    output$metodo_seletor_variavel <- renderUI({
      choices <- catalogo_variaveis_metodo(); req(choices)
      atual <- isolate(input$metodo_variavel) %||% unname(choices[1])
      if (!is.element(atual, choices)) atual <- unname(choices[1])
      div(class = "met-botoes met-variaveis", radioButtons(session$ns("metodo_variavel"), NULL, choices = choices, selected = atual, inline = TRUE))
    })
    output$metodo_seletor_fonte <- renderUI({
      choices <- catalogo_fontes_metodo()
      if (!length(choices)) return(NULL)
      atual <- isolate(input$metodo_fonte) %||% unname(choices[1])
      if (!is.element(atual, choices)) atual <- unname(choices[1])
      div(class = "met-botoes met-fontes", radioButtons(session$ns("metodo_fonte"), NULL, choices = choices, selected = atual, inline = TRUE))
    })
    variavel_metodo_indice <- reactive({
      c <- metodologia_conteudo(); req(c)
      i <- suppressWarnings(as.integer(input$metodo_variavel %||% 1)); if (is.na(i)) i <- 1L
      max(1L, min(nrow(c$especificacao), i))
    })
    output$metodo_modelo_completo <- renderUI({
      c <- metodologia_conteudo()
      if (is.null(c)) return(metodologia_aguardando())
      if (!is.null(c$invalido)) return(p(c$invalido))
      tipo <- c$especificacao$tipo[variavel_metodo_indice()]
      if (!identical(tipo, "Quantitativa contínua")) return(p(class = "met-nota", "Para esta escala de resposta: ", metodo_orientacao_tipo(tipo), ". O modelo e o quadro da ANOVA são apresentados para respostas contínuas."))
      tagList(metodo_modelo_ui(c), h6("Quadro da ANOVA"), metodo_quadro_ui(c$quadro),
        planejamento_analises_ui(planejamento_id_experimental(delineamento_rv()$design_type)))
    })
    output$metodo_pressupostos <- renderUI({
      c <- metodologia_conteudo(); req(c, is.null(c$invalido))
      itens <- if (identical(c$especificacao$tipo[variavel_metodo_indice()], "Quantitativa contínua")) c$pressupostos_metodo else c("Independência entre UEs: casualização e condução do experimento.", "Avaliar a distribuição e a dispersão conforme a família escolhida.")
      tagList(tags$ul(class = "met-pressupostos", lapply(itens, tags$li)),
        if (identical(c$especificacao$tipo[variavel_metodo_indice()], "Quantitativa contínua")) metodo_alerta_subamostras_ui(c$contexto) else if (c$contexto$observacoes$k > 1) p(class = "met-pseudorrepeticao", "As subamostras da mesma UE não acrescentam repetições independentes."))
    })
    output$metodo_hipoteses <- renderUI({
      c <- metodologia_conteudo(); req(c, is.null(c$invalido))
      indice <- suppressWarnings(as.integer(input$metodo_variavel %||% 1)); if (is.na(indice)) indice <- 1L
      if (!identical(c$especificacao$tipo[max(1L, min(nrow(c$especificacao), indice))], "Quantitativa contínua")) return(p(class = "met-nota", "As hipóteses desta escala devem ser formuladas para a família escolhida: ", metodo_orientacao_tipo(c$especificacao$tipo[variavel_metodo_indice()]), "."))
      pares <- metodo_hipoteses(c$contexto, c$especificacao, indice)
      if (length(pares) > 3) {
        ids <- vapply(pares, function(h) h$id, character(1)); pos <- match(input$metodo_fonte %||% ids[1], ids)
        if (is.na(pos)) pos <- 1L
        pares <- pares[pos]
      }
      metodo_hipoteses_ui(pares, metodo_nota_controle(c$contexto))
    })
    output$baixar_planilha <- downloadHandler(
      filename = function() paste0("planilha_coleta_", format(Sys.Date(), "%Y-%m-%d"), ".xlsx"),
      content = function(file) experimental_escrever_xlsx(abas_planilha(), file, if (!is.null(delineamento_rv)) delineamento_rv())
    )
    output$baixar_relatorio <- downloadHandler(
      filename = function() paste0("relatorio_planejamento_variaveis_", format(Sys.Date(), "%Y-%m-%d"), ".docx"),
      content = function(file) {
        if (em_colunas && !is.null(delineamento_rv)) {
          conteudo <- metodologia_conteudo()
          req(!is.null(conteudo))
          metodologia_dic_exportar_docx(conteudo, file, plano = delineamento_rv(), ficha = planilha())
          return(invisible(NULL))
        }
        pasta <- tempfile("planejamento_variaveis_")
        dir.create(pasta)
        antigo <- getwd()
        on.exit(setwd(antigo), add = TRUE)
        on.exit(unlink(pasta, recursive = TRUE), add = TRUE)
        utils::write.csv(planilha(), file.path(pasta, "planilha.csv"), row.names = FALSE, fileEncoding = "UTF-8")
        utils::write.csv(dicionario_completo(), file.path(pasta, "dicionario.csv"), row.names = FALSE, fileEncoding = "UTF-8")
        abas <- abas_planilha()
        secao_sorteio <- if (!is.null(abas$registro_sorteio)) {
          utils::write.csv(abas$registro_sorteio, file.path(pasta, "registro_sorteio.csv"), row.names = FALSE, fileEncoding = "UTF-8")
          c("# Sorteio das unidades", "", "As unidades foram sorteadas do marco amostral com semente registrada, o que permite refazer o mesmo sorteio.", "",
            "```{r}", "#| echo: false", "registro <- read.csv('registro_sorteio.csv', check.names = FALSE)", "knitr::kable(registro)", "```", "")
        } else character()
        writeLines(c(
          "---", "title: \"Planejamento de Variáveis\"", "format:", "  docx: default", "---", "",
          "# Unidade amostral", "", "Cada linha da planilha representa uma unidade amostral e, portanto, uma réplica do estudo.", "",
          secao_sorteio,
          "# Dicionário de dados", "", "```{r}", "#| echo: false", "dicionario <- read.csv('dicionario.csv', check.names = FALSE)", "knitr::kable(dicionario)", "```", "",
          "# Modelo da planilha de coleta", "", "```{r}", "#| echo: false", "planilha <- read.csv('planilha.csv', check.names = FALSE)", "knitr::kable(utils::head(planilha, 20))", "```", "",
          "# Próximos passos", "", "Use o guia do dicionário para localizar, na Trilha, o caminho de análise adequado a cada variável."
        ), file.path(pasta, "relatorio.qmd"), useBytes = TRUE)
        setwd(pasta)
        system2("quarto", c("render", "relatorio.qmd", "--to", "docx"))
        resultado <- file.path(pasta, "relatorio.docx")
        if (!file.exists(resultado)) stop("Não foi possível gerar o Word. Verifique se o Quarto está instalado.", call. = FALSE)
        file.copy(resultado, file, overwrite = TRUE)
      }
    )
    output$baixar_dicionario <- downloadHandler(
      filename = function() paste0("dicionario_variaveis_", format(Sys.Date(), "%Y-%m-%d"), ".csv"),
      content = function(file) utils::write.csv(dicionario_completo(), file, row.names = FALSE, fileEncoding = "UTF-8")
    )
    output$baixar_projeto <- downloadHandler(
      filename = function() paste0("planejamento_variaveis_", format(Sys.Date(), "%Y-%m-%d"), ".zip"),
      content = function(file) {
        pasta <- file.path(tempdir(), paste0("planejamento_variaveis_", as.integer(Sys.time())))
        dir.create(pasta, recursive = TRUE)
        dir.create(file.path(pasta, "dados"))
        utils::write.csv(planilha(), file.path(pasta, "dados", "planilha_coleta.csv"), row.names = FALSE, fileEncoding = "UTF-8")
        experimental_escrever_xlsx(abas_planilha(), file.path(pasta, "dados", "planilha_coleta.xlsx"), if (!is.null(delineamento_rv)) delineamento_rv())
        utils::write.csv(dicionario_completo(), file.path(pasta, "dados", "dicionario_variaveis.csv"), row.names = FALSE, fileEncoding = "UTF-8")
        descricao_linhas <- if (!is.null(delineamento_rv) && identical(delineamento_rv()$design_type, "split_plot")) {
          "Cada linha identifica uma subparcela. As parcelas são as réplicas do fator principal; subparcelas da mesma parcela compartilham esse nível de casualização. Preserve Bloco, Parcela e Subparcela."
        } else if (!is.null(delineamento_rv) && identical(delineamento_rv()$design_type, "DQL") && identical(delineamento_rv()$aplicacao, "reversivel")) {
          "Cada linha é uma avaliação de uma unidade em um período. A mesma unidade recebe todos os tratamentos em períodos diferentes; essas linhas não são réplicas independentes. Preserve Período e o identificador da unidade."
        } else "A primeira coluna identifica a unidade amostral. Cada linha é uma réplica definida pelo delineamento."
        if (isTRUE(observacoes_croqui()$ativa)) descricao_linhas <- paste("Cada linha identifica UE × avaliação × observação; preserve esses identificadores. Observações e avaliações não são repetições independentes.", descricao_linhas[grepl("parcelas", descricao_linhas)], experimental_resumo_observacoes(delineamento_rv()))
        leia_me <- c("# Planejamento de variáveis", "", "Abra `dados/planilha_coleta.xlsx` para registrar a coleta.", "", descricao_linhas, "Consulte `dados/dicionario_variaveis.csv` antes de importar a planilha na Trilha.")
        # Com sorteio, o projeto leva o marco, a função e o script que refazem o mesmo sorteio.
        s <- if (is.null(contexto_experimental())) sorteio_atual() else NULL
        if (!is.null(s)) {
          dir.create(file.path(pasta, "R"))
          writexl::write_xlsx(list(marco_amostral = s$marco %||% s$sorteados,
                                   registro_sorteio = tabela_registro_sorteio(s$registro)),
                              file.path(pasta, "dados", "marco_amostral.xlsx"))
          file.copy("templates/funcoes_sorteio.R", file.path(pasta, "R", "funcoes_sorteio.R"), overwrite = TRUE)
          writeLines(codigo_sorteio(s$registro), file.path(pasta, "sorteio.R"), useBytes = TRUE)
          leia_me <- c(leia_me, "", "## Sorteio", "", "`sorteio.R` refaz o sorteio a partir de `dados/marco_amostral.xlsx`, com a mesma semente, usando `R/funcoes_sorteio.R`.")
        }
        # A ficha completa vai como objeto R em dados/, para o projeto relê-la.
        leia_me <- c(leia_me, ficha_salvar_projeto(ficha_consolidada(), pasta))
        writeLines(leia_me, file.path(pasta, "README.md"), useBytes = TRUE)
        antigo <- getwd(); on.exit(setwd(antigo), add = TRUE); setwd(dirname(pasta)); zip::zip(file, files = basename(pasta))
      }
    )
    # Expõe a ficha para usos futuros sem duplicar as regras de coerência.
    list(planilha = planilha, especificacao = especificacao, ficha = ficha_consolidada)
  })
}
