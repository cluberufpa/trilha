source(if (file.exists("modules/observacoes_experimentais.R")) "modules/observacoes_experimentais.R" else "inst/app/modules/observacoes_experimentais.R", encoding = "UTF-8", local = TRUE)
source(if (file.exists("modules/mod_disposicao_unidades.R")) "modules/mod_disposicao_unidades.R" else "inst/app/modules/mod_disposicao_unidades.R", encoding = "UTF-8", local = TRUE)
source(if (file.exists("modules/disposicao_experimental.R")) "modules/disposicao_experimental.R" else "inst/app/modules/disposicao_experimental.R", encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "conceitos_planejamento.R"))) file.path("modules", "conceitos_planejamento.R") else file.path("inst", "app", "modules", "conceitos_planejamento.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "conceitos_dic.R"))) file.path("modules", "conceitos_dic.R") else file.path("inst", "app", "modules", "conceitos_dic.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "planejamento_experimental.R"))) file.path("modules", "planejamento_experimental.R") else file.path("inst", "app", "modules", "planejamento_experimental.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "conceitos_experimentais.R"))) file.path("modules", "conceitos_experimentais.R") else file.path("inst", "app", "modules", "conceitos_experimentais.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists("modules/planejamento_superficie.R")) "modules/planejamento_superficie.R" else "inst/app/modules/planejamento_superficie.R", encoding = "UTF-8", local = TRUE)
# Módulo de Planejamento Experimental e Geração de Croqui - Trilha
library(shiny)
library(bslib)
library(ggplot2)
library(DT)

if (file.exists("templates/funcoes_experimental_design.R")) {
  source("templates/funcoes_experimental_design.R")
}

# Separar e limpar níveis digitados pelo usuário
parse_levels <- function(text) {
  planejamento_niveis(text)
}

mod_experimental_design_ui_legado <- function(id, variaveis_ui = NULL, tipo_fixo = NULL,
                                       ficha_downloads_ui = NULL, ficha_conteudo_ui = NULL,
                                       metodologia_ui = NULL) {
  ns <- NS(id)
  escolhas_tipo <- c("DIC (Inteiramente Casualizado)" = "DIC",
                     "DBC (Blocos Casualizados)" = "DBC",
                     "DQL (Quadrado Latino)" = "DQL",
                     "Fatorial (em DIC)" = "fatorial",
                     "Parcelas Subdivididas (Split-Plot)" = "split_plot")
  layout_integrado <- !is.null(tipo_fixo) && tipo_fixo %in% c("DIC", "DBC", "DQL", "fatorial", "split_plot")
  # Os mesmos controles entram na aba do DIC, sem duplicar seus bindings.
  configuracao_ui <- div(
        card(
          card_header("Configuração do Planejamento"),
          card_body(
            style = "padding: 12px 15px;",
            if (is.null(tipo_fixo)) {
              selectInput(ns("design_type"), "Tipo de Delineamento", choices = escolhas_tipo)
            } else {
              # A mesma entrada mantém o servidor comum; no menu aberto, o
              # tipo vem do item clicado e não aparece como um segundo seletor.
              tags$div(style = "display:none;",
                selectInput(ns("design_type"), "Tipo de Delineamento", choices = escolhas_tipo,
                            selected = tipo_fixo)
              )
            },
            
            # Painel Condicional para DIC
            conditionalPanel(
              condition = sprintf("input['%s'] == 'DIC'", ns("design_type")),
              textInput(ns("dic_factor_name"), "Nome do Fator:", value = "Tratamento"),
              textInput(ns("dic_levels"), "Níveis do Fator (separados por vírgula):", value = "A, B, C"),
              numericInput(ns("dic_reps"), "Número de Repetições:", value = 5, min = 1),
              div(class = if (layout_integrado) "exp-dic-dimensoes",
                numericInput(ns("dic_nrows"), "Linhas do Croqui:", value = 5, min = 1),
                numericInput(ns("dic_ncols"), "Colunas do Croqui:", value = 3, min = 1)
              ),
              helpText("DIC: Grade recomendada = Níveis x Repetições.")
            ),
            
            # Painel Condicional para DBC
            conditionalPanel(
              condition = sprintf("input['%s'] == 'DBC'", ns("design_type")),
              div(class = "exp-config-fatores",
              textInput(ns("dbc_factor_name"), "Nome do Fator:", value = "Tratamento"),
              textInput(ns("dbc_levels"), "Níveis do Fator (separados por vírgula):", value = "A, B, C")
              ),
              div(class = "exp-config-numeros",
              numericInput(ns("dbc_blocks"), "Número de Blocos:", value = 4, min = 1),
              numericInput(ns("dbc_nrows"), "Linhas do Croqui (igual a Blocos):", value = 4, min = 1),
              numericInput(ns("dbc_ncols"), "Colunas do Croqui (igual a Níveis):", value = 3, min = 1)
              ),
              helpText("DBC: Por padrão, Linhas = Blocos e Colunas = Níveis.")
            ),
            
            # Painel Condicional para DQL
            conditionalPanel(
              condition = sprintf("input['%s'] == 'DQL'", ns("design_type")),
              textInput(ns("dql_factor_name"), "Nome do Fator:", value = "Tratamento"),
              textInput(ns("dql_levels"), "Níveis do Fator (separados por vírgula):", value = "A, B, C"),
              helpText("Linhas e colunas: K x K, necessariamente iguais ao número de tratamentos. O DQL não permite escolher medidas diferentes sem deixar de ser um quadrado latino.")
            ),
            
            # Painel Condicional para Fatorial
            conditionalPanel(
              condition = sprintf("input['%s'] == 'fatorial'", ns("design_type")),
              div(class = "exp-config-fatores",
              textInput(ns("fat_factor_a_name"), "Nome do Fator A:", value = "Adubo"),
              textInput(ns("fat_factor_a_levels"), "Níveis de A (separados por vírgula):", value = "A1, A2"),
              textInput(ns("fat_factor_b_name"), "Nome do Fator B:", value = "Irrigacao"),
              textInput(ns("fat_factor_b_levels"), "Níveis de B (separados por vírgula):", value = "I1, I2, I3")
              ),
              div(class = "exp-config-numeros",
              numericInput(ns("fat_reps"), "Número de Repetições:", value = 3, min = 1),
              numericInput(ns("fat_nrows"), "Linhas do Croqui:", value = 6, min = 1),
              numericInput(ns("fat_ncols"), "Colunas do Croqui:", value = 3, min = 1)
              ),
              helpText("Fatorial: Grade recomendada = (Níveis de A x Níveis de B) x Repetições.")
            ),
            
            # Painel Condicional para Split-Plot
            conditionalPanel(
              condition = sprintf("input['%s'] == 'split_plot'", ns("design_type")),
              div(class = "exp-config-fatores",
              textInput(ns("sp_factor_main_name"), "Fator Principal (Parcela):", value = "Espacamento"),
              textInput(ns("sp_factor_main_levels"), "Níveis do Fator Principal:", value = "E1, E2"),
              textInput(ns("sp_factor_sub_name"), "Fator Subdividido (Subparcela):", value = "Variedade"),
              textInput(ns("sp_factor_sub_levels"), "Níveis do Fator Subdividido:", value = "V1, V2, V3")
              ),
              div(class = "exp-config-numeros",
              numericInput(ns("sp_blocks"), "Número de Blocos:", value = 3, min = 1),
              numericInput(ns("sp_nrows"), "Linhas do Croqui (igual a Blocos):", value = 3, min = 1),
              numericInput(ns("sp_ncols"), "Colunas do Croqui (Main x Sub):", value = 6, min = 1)
              ),
              helpText("Split-Plot: Por padrão, Linhas = Blocos e Colunas = Níveis Principal x Níveis Subdividido.")
            ),
            
            hr(style = "margin: 10px 0;"),
            textInput(ns("response_var"), "Variável(is) de Resposta (separe por vírgula):", value = "Produtividade"),
            helpText("Cada nome vira uma coluna vazia no croqui/planilha para o discente coletar os dados. Ex.: Produtividade, Altura, Peso."),
            numericInput(ns("seed"), "Semente Aleatória:", value = 42, min = 1),
            actionButton(ns("btn_generate"), "Gerar Croqui", class = "btn-primary w-100")
          )
        )
      )
  croqui_ui <- div(`data-planejamento-layout` = "amplo",
    plotOutput(ns("plot_croqui"), height = "450px"))
  tabela_ficha_ui <- if (is.null(ficha_conteudo_ui)) {
    div(`data-planejamento-layout` = "amplo", DTOutput(ns("table_unidades")))
  } else ficha_conteudo_ui
  ficha_ui <- if (layout_integrado && !is.null(ficha_downloads_ui)) {
    div(class = "exp-ficha-grade", `data-planejamento-layout` = "amplo",
      div(class = "exp-ficha-tabela", tabela_ficha_ui),
      tags$aside(class = "exp-ficha-downloads", `aria-label` = "Baixar arquivos da ficha",
        ficha_downloads_ui))
  } else tagList(tabela_ficha_ui, ficha_downloads_ui)
  resultados_ui <- div(class = "exp-resultados", navset_card_tab(
        nav_panel(
          title = if (layout_integrado) "Configurações do planejamento e croqui" else "Croqui",
          value = "Croqui",
          icon = icon("table-cells"),
          card_body(
            style = "padding: 10px 15px;",
            if (layout_integrado) div(class = "exp-dic-planejamento",
              configuracao_ui,
              div(class = "exp-dic-croqui", croqui_ui)
            ) else croqui_ui
          )
        ),
        if (!is.null(variaveis_ui)) nav_panel(
          title = "Variáveis do experimento",
          icon = icon("list-check"),
          card_body(
            style = "padding: 10px 15px;",
            p(if (layout_integrado) "Depois de gerar o croqui, descreva as variáveis que serão medidas. Tratamento e unidade experimental devem continuar identificáveis na planilha." else "Depois de gerar o croqui, descreva as variáveis que serão medidas. Tratamento, bloco e unidade experimental devem continuar identificáveis na planilha."),
            variaveis_ui
          )
        ),
        nav_panel(
          title = "Ficha de campo",
          icon = icon("table"),
          card_body(
            style = "padding: 10px 15px;",
            ficha_ui
          )
        ),
        nav_panel(
          title = if (layout_integrado) "Metodologia" else "Descrição",
          value = "Descrição",
          icon = icon("file-lines"),
          card_body(
            style = "padding: 10px 15px;",
            if (!(layout_integrado && !is.null(metodologia_ui))) uiOutput(ns("report_descritivo")),
            metodologia_ui,
            NULL
          )
        ),
        nav_panel("Conceitos de apoio", value = "conceitos_apoio", icon = icon("book-open"),
          card_body(if (identical(tipo_fixo, "DIC")) conceitos_dic_ui() else if (layout_integrado) conceitos_experimentais_ui(tipo_fixo) else conceitos_planejamento_apoio_ui("experimental")))
      ))
  exportacao_ui <- div(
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
              "No RStudio, abra o projeto e use Render para gerar o caderno HTML e o Word."
            )
          )
        )
      )
  div(class = if (layout_integrado) paste("exp-estudio exp-padrao", if (identical(tipo_fixo, "DIC")) "exp-dic" else paste0("exp-", tolower(tipo_fixo))) else "exp-estudio",
    `data-experimental-tipo` = tipo_fixo,
    tags$head(tags$link(rel = "stylesheet", href = "planejamento-observacional.css?v=20261101-cabecalhos"),
      tags$script(src = "planejamento-observacional.js")),
    if (layout_integrado) resultados_ui else layout_columns(
      class = "exp-grade",
      col_widths = c(1, 1, 1),
      style = "grid-template-columns: var(--exp-colunas, 2.5fr 7fr 2.5fr) !important;",
      configuracao_ui, resultados_ui, exportacao_ui
    )
  )
}

# Usa controles compactos nas seis páginas, mantendo a rota legada sem tipo fixo.
mod_experimental_design_ui <- function(id, variaveis_ui = NULL, tipo_fixo = NULL,
                                      ficha_downloads_ui = NULL, ficha_conteudo_ui = NULL,
                                      metodologia_ui = NULL) {
  # Conserva a página legada e seus bindings quando não há tipo fixo.
  if (is.null(tipo_fixo)) return(shiny::tagList(
    shiny::div(style = "display:none", shiny::checkboxInput(shiny::NS(id)("rota_legada"), NULL, TRUE)),
    mod_experimental_design_ui_legado(id, variaveis_ui, tipo_fixo, ficha_downloads_ui, ficha_conteudo_ui, metodologia_ui)))
  # Isola os controles de cada delineamento.
  ns <- shiny::NS(id)
  # Transfere ajuda fixa para um ícone consultável por mouse ou teclado.
  ajuda <- function(rotulo, texto) shiny::tagList(rotulo, " ", shiny::tags$span(class = "exp-info", title = texto, tabindex = "0", "ⓘ"))
  # Usa nomes e níveis lado a lado com os IDs existentes.
  fator <- function(prefixo, nome, niveis, titulo = "Fator") shiny::div(class = "exp-config-fatores",
    shiny::textInput(ns(paste0(prefixo, "_name")), paste0(titulo, ": nome"), nome),
    shiny::textInput(ns(paste0(sub("_factor$", "", prefixo), "_levels")), ajuda("Níveis", "Separe os níveis por vírgula."), niveis))
  # Mantém os IDs antigos de dimensões para compatibilidade da rota de sorteio.
  dimensoes <- function(prefixo, linhas, colunas) shiny::div(style = "display:none",
    shiny::numericInput(ns(paste0(prefixo, "_nrows")), "Linhas", linhas, min = 1),
    shiny::numericInput(ns(paste0(prefixo, "_ncols")), "Colunas", colunas, min = 1))
  # Reutiliza o cadastro dos fatores nas duas formas de casualização fatorial.
  fatores_ui <- switch(tipo_fixo,
    DIC = fator("dic_factor", "Tratamento", "A, B, C"),
    DBC = fator("dbc_factor", "Tratamento", "A, B, C"),
    DQL = shiny::tagList(fator("dql_factor", "Tratamento", "A, B, C"),
      shiny::radioButtons(ns("dql_aplicacao"), "Aplicação", c("Espacial" = "espacial", "Reversível (crossover)" = "reversivel"), inline = TRUE),
      shiny::conditionalPanel(sprintf("input['%s'] === 'reversivel'", ns("dql_aplicacao")),
        shiny::div(class = "exp-crossover-campos", shiny::textInput(ns("dql_unidade"), "Nome da unidade", "Animal"), shiny::textInput(ns("dql_duracao"), "Duração do período", ""), shiny::textInput(ns("dql_adaptacao"), "Adaptação entre períodos", "")))),
    fatorial = shiny::tagList(fator("fat_factor_a", "Ração", "R1, R2", "Fator A"), fator("fat_factor_b", "Temperatura", "T1, T2, T3", "Fator B")),
    superficie = planejar_sup_campos_ui(ns),
    fatorial_dbc = shiny::tagList(fator("fat_factor_a", "Ração", "R1, R2", "Fator A"), fator("fat_factor_b", "Temperatura", "T1, T2, T3", "Fator B")),
    split_plot = shiny::tagList(fator("sp_factor_main", "Salinidade", "S1, S2", "Parcela: fator A"), fator("sp_factor_sub", "Ração", "R1, R2, R3", "Subparcela: fator B")))
  # Mantém repetições e blocos no seu nível estatístico correto.
  quantidade_ui <- switch(tipo_fixo,
    DIC = shiny::tagList(shiny::numericInput(ns("dic_reps"), "Repetições por tratamento", 5, min = 2), dimensoes("dic", 5, 3)),
    DBC = shiny::tagList(shiny::numericInput(ns("dbc_blocks"), ajuda("Blocos", "Cada bloco contém todos os tratamentos. Linhas e colunas da grade acompanham blocos e níveis."), 4, min = 2), dimensoes("dbc", 4, 3)),
    DQL = NULL,
    fatorial = shiny::tagList(shiny::numericInput(ns("fat_reps"), "Repetições por combinação", 3, min = 2), dimensoes("fat", 6, 3)),
    superficie = shiny::tagList(shiny::numericInput(ns("sup_reps"), ajuda("Repetições por combinação", "Quantas unidades diferentes, como tanques, recebem cada combinação. Medir de novo a mesma unidade não conta."), 3, min = 2),
      shiny::uiOutput(ns("sup_total"), class = "exp-sup-niveis"), planejar_sup_orientacao_ui()),
    fatorial_dbc = shiny::numericInput(ns("fat_blocks"), "Blocos", 3, min = 2),
    split_plot = shiny::tagList(shiny::numericInput(ns("sp_blocks"), "Blocos", 3, min = 2), dimensoes("sp", 3, 6)))
  # Mantém os controles no painel esquerdo sem rolagem interna.
  configuracao_ui <- bslib::card(class = "exp-config-compacta",
    bslib::card_header("Configuração do planejamento"), bslib::card_body(
      shiny::div(style = "display:none", shiny::selectInput(ns("design_type"), NULL, choices = c("DIC", "DBC", "DQL", "fatorial", "superficie", "fatorial_dbc", "split_plot"), selected = tipo_fixo)),
      fatores_ui, quantidade_ui,
      shiny::textInput(ns("response_var"), ajuda("Respostas", "Cada nome vira uma coluna vazia na ficha. Separe as respostas por vírgula, como Peso, Comprimento."), if (identical(tipo_fixo, "superficie")) "Ganho de massa" else "Peso final"),
      shiny::conditionalPanel(sprintf("input['%s'] !== 'DQL' || input['%s'] !== 'reversivel'", ns("design_type"), ns("dql_aplicacao")),
        shiny::div(class = "exp-observacoes-linha",
          shiny::numericInput(ns("observacoes_ue"), ajuda("Observações por UE", "Quantos indivíduos ou amostras serão medidos dentro de cada unidade experimental. Exemplo: 5 peixes por tanque. Eles não são repetições: o número de repetições continua sendo o número de UEs por tratamento."), 1, min = 1, max = 30, step = 1),
          shiny::conditionalPanel(sprintf("input['%s'] > 1", ns("observacoes_ue")), shiny::textInput(ns("unidade_observada"), "Unidade observada", "peixe")),
          # Uma superfície por vez: a tela de análise não junta avaliações no tempo.
          if (!identical(tipo_fixo, "superficie")) shiny::numericInput(ns("avaliacoes_tempo"), ajuda("Avaliações no tempo", "Quantas vezes cada unidade experimental será medida ao longo do experimento, como em biometrias periódicas. As avaliações não são repetições: são medidas da mesma UE em momentos diferentes."), 1, min = 1, max = 12, step = 1),
          if (!identical(tipo_fixo, "superficie")) shiny::conditionalPanel(sprintf("input['%s'] > 1", ns("avaliacoes_tempo")), shiny::textInput(ns("rotulos_avaliacoes"), "Rótulos", "", placeholder = "Dia 0, Dia 15, Dia 30")))),
      shiny::conditionalPanel(sprintf("input['%s'] === 'DQL' && input['%s'] === 'reversivel'", ns("design_type"), ns("dql_aplicacao")), shiny::p(class = "exp-crossover-nota", "No reversível, cada período já é uma avaliação no tempo.")),
      shiny::div(class = "exp-semente-gerar", shiny::numericInput(ns("seed"), "Semente aleatória", 42, min = 1), shiny::actionButton(ns("btn_generate"), "Gerar Croqui", class = "btn-primary")),
      shiny::conditionalPanel(sprintf("input['%s'] !== 'DQL' || input['%s'] !== 'reversivel'", ns("design_type"), ns("dql_aplicacao")), mod_disposicao_unidades_ui(ns("espacial"), compacto = TRUE)),
      shiny::conditionalPanel(sprintf("input['%s'] === 'DQL' && input['%s'] === 'reversivel'", ns("design_type"), ns("dql_aplicacao")),
        shiny::p(class = "exp-crossover-nota", "No reversível, o croqui mostra cada unidade ao longo dos períodos, não a posição no espaço."),
        shiny::div(class = "disp-explicacao", "Cada unidade recebe todos os tratamentos, um em cada período, e serve de controle para si mesma. O quadrado latino garante que cada tratamento apareça uma vez em cada período e uma vez em cada unidade, separando o efeito do tratamento do efeito do período. O intervalo de adaptação evita que o efeito de um tratamento contamine o período seguinte."))))
  # Reutiliza a ficha e seus quatro downloads na largura inteira.
  tabela_ui <- if (is.null(ficha_conteudo_ui)) DT::DTOutput(ns("table_unidades")) else ficha_conteudo_ui
  # Mantém downloads à direita, com empilhamento responsivo fora da aba de croqui.
  ficha_ui <- shiny::div(class = "exp-ficha-grade", `data-planejamento-layout` = "amplo", shiny::div(class = "exp-ficha-tabela", shiny::uiOutput(ns("cabecalho_ficha_espacial")), tabela_ui), shiny::tags$aside(class = "exp-ficha-downloads", ficha_downloads_ui))
  # Mantém os nomes internos das abas e os bindings existentes.
  shiny::div(class = paste("exp-estudio exp-padrao exp-espacial", paste0("exp-", tolower(tipo_fixo))), `data-experimental-tipo` = tipo_fixo,
    shiny::tags$head(shiny::tags$link(rel = "stylesheet", href = "planejamento-observacional.css?v=20261101-cabecalhos"), shiny::tags$link(rel = "stylesheet", href = "experimental-disposicao.css?v=20261228-sup4"), shiny::tags$script(src = "planejamento-observacional.js")),
    shiny::div(class = "exp-resultados", bslib::navset_card_tab(
      bslib::nav_panel("Configurações do planejamento e croqui", value = "Croqui", icon = shiny::icon("table-cells"),
        bslib::card_body(shiny::div(class = "exp-dic-planejamento", configuracao_ui, shiny::div(class = "exp-dic-croqui", `data-planejamento-layout` = "amplo", shiny::uiOutput(ns("resumo_observacoes")), shiny::plotOutput(ns("plot_croqui"), height = "450px"))))),
      if (!is.null(variaveis_ui)) bslib::nav_panel("Variáveis do experimento", icon = shiny::icon("list-check"), bslib::card_body(variaveis_ui)),
      bslib::nav_panel("Ficha de campo", icon = shiny::icon("table"), bslib::card_body(ficha_ui)),
      bslib::nav_panel("Metodologia", value = "Descrição", icon = shiny::icon("file-lines"), bslib::card_body(if (is.null(metodologia_ui)) shiny::uiOutput(ns("report_descritivo")) else metodologia_ui)),
      bslib::nav_panel("Conceitos de apoio", value = "conceitos_apoio", icon = shiny::icon("book-open"), bslib::card_body(shiny::uiOutput(ns("conceitos_observacoes")), if (identical(tipo_fixo, "DIC")) conceitos_dic_ui() else conceitos_experimentais_ui(tipo_fixo))))))
}

# O que impede o sorteio: número apagado ou fora do limite, e níveis repetidos.
experimental_problema_entrada <- function(tipo, input) {
  inteiro <- function(id, nome, minimo) {
    v <- suppressWarnings(as.numeric(input[[id]]))
    if (!length(v) || !is.finite(v[1]) || v[1] != floor(v[1]) || v[1] < minimo)
      paste0(sprintf("%s: informe um número inteiro, de %d em diante.", nome, minimo),
        if (minimo == 2) " Sem repetir os tratamentos, não há como estimar o erro.")
  }
  niveis <- function(id, nome) if (anyDuplicated(tolower(parse_levels(input[[id]]))))
    sprintf("%s: há níveis repetidos. Escreva cada nível uma vez.", nome)
  unlist(c(inteiro("seed", "Semente", 0), switch(tipo,
    DIC = c(niveis("dic_levels", "Níveis do fator"), inteiro("dic_reps", "Repetições", 2)),
    DBC = c(niveis("dbc_levels", "Níveis do fator"), inteiro("dbc_blocks", "Blocos", 2)),
    DQL = niveis("dql_levels", "Níveis do fator"),
    fatorial = c(niveis("fat_factor_a_levels", "Fator A"), niveis("fat_factor_b_levels", "Fator B"), inteiro("fat_reps", "Repetições", 2)),
    superficie = inteiro("sup_reps", "Repetições", 2),
    fatorial_dbc = c(niveis("fat_factor_a_levels", "Fator A"), niveis("fat_factor_b_levels", "Fator B"), inteiro("fat_blocks", "Blocos", 2)),
    split_plot = c(niveis("sp_factor_main_levels", "Fator da parcela"), niveis("sp_factor_sub_levels", "Fator da subparcela"), inteiro("sp_blocks", "Blocos", 2)))))[1]
}

mod_experimental_design_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # Armazena o resultado do delineamento gerado
    delineamento_rv <- reactiveVal(NULL)
    
    # Geração do croqui: sorteia com os valores atuais do formulário.
    gerar_croqui <- function(avisar = TRUE) {
      type <- input$design_type
      # Um campo apagado ou um nível repetido vira aviso, e não uma sessão que cai.
      problema <- experimental_problema_entrada(type, input)
      if (!is.null(problema)) {
        if (avisar) showNotification(problema, type = "error")
        return()
      }
      resp <- parse_levels(input$response_var)   # vetor: uma coluna por resposta
      if (length(resp) == 0) resp <- "Resposta"
      resp <- resp[!duplicated(tolower(resp))]
      
      res <- NULL
      
      if (type == "DIC") {
        levels_vec <- parse_levels(input$dic_levels)
        if (length(levels_vec) < 2) {
          showNotification("Erro: O fator de entrada deve possuir pelo menos 2 níveis.", type = "error")
          return()
        }
        res <- gerar_delineamento_dic(
          factor_name = input$dic_factor_name,
          levels_vec = levels_vec,
          reps = input$dic_reps,
          nrows = if (isTRUE(input$rota_legada)) input$dic_nrows else input$dic_reps,
          ncols = if (isTRUE(input$rota_legada)) input$dic_ncols else length(levels_vec),
          seed = input$seed,
          response_var = resp
        )
      } else if (type == "DBC") {
        levels_vec <- parse_levels(input$dbc_levels)
        if (length(levels_vec) < 2) {
          showNotification("Erro: O fator de entrada deve possuir pelo menos 2 níveis.", type = "error")
          return()
        }
        res <- gerar_delineamento_dbc(
          factor_name = input$dbc_factor_name,
          levels_vec = levels_vec,
          blocks = input$dbc_blocks,
          nrows = if (isTRUE(input$rota_legada)) input$dbc_nrows else input$dbc_blocks,
          ncols = if (isTRUE(input$rota_legada)) input$dbc_ncols else length(levels_vec),
          seed = input$seed,
          response_var = resp
        )
      } else if (type == "DQL") {
        levels_vec <- parse_levels(input$dql_levels)
        if (length(levels_vec) < 2) {
          showNotification("Erro: O fator de entrada deve possuir pelo menos 2 níveis.", type = "error")
          return()
        }
        res <- gerar_delineamento_dql(
          factor_name = input$dql_factor_name,
          levels_vec = levels_vec,
          seed = input$seed,
          response_var = resp
        )
      } else if (type == "fatorial") {
        levels_a <- parse_levels(input$fat_factor_a_levels)
        levels_b <- parse_levels(input$fat_factor_b_levels)
        if (length(levels_a) < 2 || length(levels_b) < 2) {
          showNotification("Erro: Ambos os fatores A e B devem possuir pelo menos 2 níveis.", type = "error")
          return()
        }
        res <- gerar_delineamento_fatorial(
          fator_a_name = input$fat_factor_a_name,
          fator_a_levels = levels_a,
          fator_b_name = input$fat_factor_b_name,
          fator_b_levels = levels_b,
          reps = input$fat_reps,
          nrows = if (isTRUE(input$rota_legada)) input$fat_nrows else input$fat_reps,
          ncols = if (isTRUE(input$rota_legada)) input$fat_ncols else length(levels_a) * length(levels_b),
          seed = input$seed,
          response_var = resp
        )
      } else if (type == "superficie") {
        # O menor e o maior valor viram três níveis; o sorteio é o do fatorial.
        cfg <- planejar_sup_configuracao(input)
        problema <- planejar_sup_problema(cfg, resp)
        if (!is.null(problema)) {
          if (avisar) showNotification(problema, type = "error")
          return()
        }
        res <- planejar_sup_sortear(cfg, resp)
      } else if (type == "fatorial_dbc") {
        # Lê os mesmos dois fatores usados no fatorial inteiramente casualizado.
        levels_a <- parse_levels(input$fat_factor_a_levels)
        # Mantém os níveis de B explícitos, sem interpretar rótulos combinados.
        levels_b <- parse_levels(input$fat_factor_b_levels)
        # Exige dois níveis por fator e uma quantidade válida de blocos.
        if (length(levels_a) < 2 || length(levels_b) < 2) {
          showNotification("Ambos os fatores precisam de pelo menos dois níveis.", type = "error")
          return()
        }
        # Sorteia todas as combinações uma vez dentro de cada bloco.
        res <- gerar_delineamento_fatorial_dbc(input$fat_factor_a_name, levels_a, input$fat_factor_b_name, levels_b, input$fat_blocks, input$seed, resp)
      } else if (type == "split_plot") {
        levels_main <- parse_levels(input$sp_factor_main_levels)
        levels_sub <- parse_levels(input$sp_factor_sub_levels)
        if (length(levels_main) < 2 || length(levels_sub) < 2) {
          showNotification("Erro: Ambos os fatores (principal e subdividido) devem possuir pelo menos 2 níveis.", type = "error")
          return()
        }
        res <- gerar_delineamento_split_plot(
          fator_main_name = input$sp_factor_main_name,
          fator_main_levels = levels_main,
          fator_sub_name = input$sp_factor_sub_name,
          fator_sub_levels = levels_sub,
          blocks = input$sp_blocks,
          nrows = if (isTRUE(input$rota_legada)) input$sp_nrows else input$sp_blocks,
          ncols = if (isTRUE(input$rota_legada)) input$sp_ncols else length(levels_main) * length(levels_sub),
          seed = input$seed,
          response_var = resp
        )
      }
      
      if (!is.null(res)) {
        if (res$error) {
          showModal(modalDialog(
            title = "Aviso: Grade Insuficiente",
            res$message,
            easyClose = TRUE,
            footer = modalButton("OK")
          ))
        } else {
          # Guarda o tipo para orientar a análise futura sem precisar reconstruir o croqui.
          res$design_type <- type
          delineamento_rv(res)
          # Sincroniza o tamanho inicial do croqui com o sorteio confirmado.
          updateNumericInput(session, "espacial-linhas", value = res$nrows)
          # A edição posterior dessas dimensões apenas redesenha.
          updateNumericInput(session, "espacial-colunas", value = res$ncols)
          if (avisar) showNotification("Croqui gerado com sucesso!", type = "message")
        }
      }
    }
    observeEvent(input$btn_generate, gerar_croqui())
    for (f in c("a", "b")) local({
      fator <- f
      output[[paste0("sup_", fator, "_niveis")]] <- renderUI(planejar_sup_niveis_ui(planejar_sup_configuracao(input), fator))
    })
    output$sup_total <- renderUI(planejar_sup_total_ui(planejar_sup_configuracao(input)$reps))

    # Primeiro croqui: o painel já abre com o sorteio dos valores iniciais.
    # (O antigo "clique simulado" mudava o valor do botão pelo servidor, o que
    # um actionButton não aceita; com os menus montados sob demanda, o painel
    # abria em branco até o primeiro clique.) Só observa se ainda não há croqui
    # e se o formulário já chegou do navegador; o sorteio em si fica isolado,
    # para editar os campos depois não sortear de novo.
    observe({
      if (is.null(delineamento_rv()) && !is.null(input$design_type) && !is.null(input$seed)) {
        isolate(gerar_croqui(avisar = FALSE))
      }
    })

    # A escolha do tipo também atualiza o croqui, a ficha e a descrição. Os
    # controles visíveis já mudam no navegador; esta reinicialização aplica os
    # valores próprios do novo delineamento à sua estrutura gerada.
    observeEvent(input$design_type, {
      delineamento_rv(NULL)
    }, ignoreInit = TRUE)
    
    # 1. Renderizar Croqui
    # Respostas não alteram a casualização. Sua edição atualiza o relato e as
    # colunas vazias do resultado, sem exigir um novo sorteio nos experimentais.
    observeEvent(input$response_var, {
      res <- isolate(delineamento_rv())
      if (is.null(res)) return()
      respostas <- parse_levels(input$response_var)
      if (!length(respostas)) respostas <- "Resposta"
      respostas <- respostas[!duplicated(tolower(respostas))]
      if (identical(respostas, res$response_var)) return()
      estruturais <- c("UE", "Linha", "Coluna", "Bloco", "Tratamento", "Repeticao", "Fator_A", "Fator_B", "Fator_Main", "Fator_Sub", "Parcela", "Subparcela", "Rotulo", "Cor")
      remover <- intersect(setdiff(res$response_var, estruturais), names(res$df))
      res$df[remover] <- NULL
      for (nome in setdiff(respostas, estruturais)) res$df[[nome]] <- NA_real_
      res$response_var <- respostas
      delineamento_rv(res)
    }, ignoreNULL = TRUE)

    # Converte somente a tabela do sorteio confirmado, sem observar configurações ainda não geradas.
    unidades_espaciais <- reactive({
      # Aguarda o primeiro sorteio válido.
      req(delineamento_rv())
      # Mantém uma chave de origem independente da numeração de coleta.
      experimental_unidades_disposicao(delineamento_rv())
    })
    # Compõe regras da disposição e campos temporais sem gerar novos tratamentos.
    metadados_espaciais <- reactive({
      # Usa sempre o tipo efetivamente sorteado.
      req(delineamento_rv())
      # Trocar a aplicação do DQL altera somente apresentação e ordem da coleta.
      experimental_metadados_disposicao(delineamento_rv(), if (is.null(input$dql_aplicacao)) "espacial" else input$dql_aplicacao, if (is.null(input$dql_unidade)) "Animal" else input$dql_unidade, if (is.null(input$dql_duracao)) "" else input$dql_duracao, if (is.null(input$dql_adaptacao)) "" else input$dql_adaptacao)
    })
    # Reutiliza o módulo de disposição, isolado do evento Gerar Croqui.
    espacial <- mod_disposicao_unidades_server("espacial", unidades_espaciais, metadados_espaciais,
      respostas = reactive(delineamento_rv()$response_var))
    # Lê a configuração corrente sem executar ou modificar o sorteio confirmado.
    configuracao_metodo <- reactive({
      res <- delineamento_rv(); if (is.null(res)) return(NULL)
      valor <- function(id, padrao) if (is.null(input[[id]])) padrao else input[[id]]
      niveis <- function(id, padrao) if (is.null(input[[id]])) padrao else parse_levels(input[[id]])
      cfg <- list(seed = valor("seed", res$seed))
      prefixo <- switch(res$design_type, DIC = "dic", DBC = "dbc", DQL = "dql", NULL)
      if (!is.null(prefixo)) {
        cfg$factor_name <- valor(paste0(prefixo, "_factor_name"), res$factor_name)
        cfg$levels_vec <- niveis(paste0(prefixo, "_levels"), res$levels_vec)
        if (identical(res$design_type, "DIC")) cfg$reps <- valor("dic_reps", res$reps)
        if (identical(res$design_type, "DBC")) cfg$blocks <- valor("dbc_blocks", res$blocks)
      } else if (identical(res$design_type, "split_plot")) {
        cfg$fator_main_name <- valor("sp_factor_main_name", res$fator_main_name)
        cfg$fator_main_levels <- niveis("sp_factor_main_levels", res$fator_main_levels)
        cfg$fator_sub_name <- valor("sp_factor_sub_name", res$fator_sub_name)
        cfg$fator_sub_levels <- niveis("sp_factor_sub_levels", res$fator_sub_levels)
        cfg$blocks <- valor("sp_blocks", res$blocks)
      } else if (identical(res$design_type, "superficie")) {
        # Campo apagado ou faixa invertida não muda o texto: vale o último sorteio.
        atual <- planejar_sup_configuracao(input)
        cfg <- if (is.null(planejar_sup_problema(atual)) && isTRUE(atual$reps >= 2 && atual$reps == floor(atual$reps)) && !is.na(atual$seed)) atual else res[names(atual)]
      } else {
        cfg$fator_a_name <- valor("fat_factor_a_name", res$fator_a_name)
        cfg$fator_a_levels <- niveis("fat_factor_a_levels", res$fator_a_levels)
        cfg$fator_b_name <- valor("fat_factor_b_name", res$fator_b_name)
        cfg$fator_b_levels <- niveis("fat_factor_b_levels", res$fator_b_levels)
        if (identical(res$design_type, "fatorial")) cfg$reps <- valor("fat_reps", res$reps) else cfg$blocks <- valor("fat_blocks", res$blocks)
      }
      cfg
    })
    # Entrega apresentação e coleta aos consumidores mantendo df como fotografia do sorteio.
    plano_apresentado <- reactive({
      # Copia o resultado já sorteado para acrescentar apenas apresentação.
      res <- delineamento_rv()
      # Mantém o contrato anterior: antes do primeiro sorteio, o consumidor recebe NULL.
      if (is.null(res)) return(NULL)
      # Conserva a tabela e o croqui anteriores na rota sem tipo fixo.
      if (isTRUE(input$rota_legada)) return(res)
      # Guarda os campos temporais no planejamento exportado.
      res$aplicacao <- if (is.null(input$dql_aplicacao)) "espacial" else input$dql_aplicacao
      # Registra o nome da unidade acompanhada no reversível.
      res$nome_unidade <- experimental_nome_unidade(input$dql_unidade)
      # Conserva duração e adaptação como textos de protocolo.
      res$duracao_periodo <- if (is.null(input$dql_duracao)) "" else input$dql_duracao; res$adaptacao <- if (is.null(input$dql_adaptacao)) "" else input$dql_adaptacao
      # Mantém a tabela espacial ligada à ficha pelo número da coleta.
      res$geometria <- espacial$geometria()
      # Escolhe a coleta temporal somente no DQL reversível.
      reversivel <- identical(res$design_type, "DQL") && identical(res$aplicacao, "reversivel")
      # Mantém os identificadores de parcela e fatores na ficha física.
      res$coleta_espacial <- if (reversivel) experimental_coleta_reversivel(res, res$nome_unidade) else experimental_coleta_espacial(res, res$geometria)
      # As medições expandem somente a coleta; df e a geometria sorteada permanecem intactos.
      res$observacoes <- experimental_observacoes(input$observacoes_ue, input$avaliacoes_tempo, input$unidade_observada, input$rotulos_avaliacoes, reversivel, names(res$coleta_espacial))
      res$coleta_planejada <- experimental_expandir_observacoes(res$coleta_espacial, res$observacoes)
      # Registra o nome visível da disposição para os cabeçalhos e metadados.
      res$disposicao <- if (reversivel) "Reversível (crossover)" else disposicoes_catalogo()$nome[match(espacial$disposicao(), disposicoes_catalogo()$id)]
      # Mantém a semente do sorteio, mesmo se o campo ainda não foi confirmado pelo botão.
      res$metadados_coleta <- data.frame(Delineamento = experimental_tipo_info(res$design_type)$sigla, Disposição = res$disposicao, Semente = res$seed, Aplicação = if (reversivel) "Unidades × períodos" else "Espacial", check.names = FALSE)
      if (identical(res$design_type, "superficie")) {
        res$metadados_coleta$Primeiro_fator <- paste0(planejar_sup_rotulo(res$fator_a_name, res$fator_a_unidade), ": ", planejar_sup_lista(res$fator_a_levels))
        res$metadados_coleta$Segundo_fator <- paste0(planejar_sup_rotulo(res$fator_b_name, res$fator_b_unidade), ": ", planejar_sup_lista(res$fator_b_levels))
      }
      if (res$observacoes$ativa) {
        res$metadados_coleta$Observações_por_UE <- res$observacoes$k
        res$metadados_coleta$Unidade_observada <- res$observacoes$unidade
        res$metadados_coleta$Avaliações <- paste(res$observacoes$rotulos, collapse = ", ")
      }
      # A metodologia pode descrever o projeto editado antes de confirmar outro croqui.
      res$config_metodo <- configuracao_metodo()
      res$metodo_pendente <- any(vapply(names(res$config_metodo), function(nome) !isTRUE(all.equal(res$config_metodo[[nome]], res[[nome]], check.attributes = FALSE)), logical(1)))
      # Devolve o mesmo objeto de planejamento com a camada física acrescentada.
      res
    })
    output$resumo_observacoes <- renderUI({
      res <- plano_apresentado(); req(res)
      o <- res$observacoes
      if (!isTRUE(o$ativa)) return(NULL)
      tagList(
        div(class = "exp-observacoes-titulo",
          strong(paste("Esquema de distribuição:", res$geometria$metadados$nome, "em", res$disposicao)),
          if (o$t > 1) span(class = "exp-avaliacoes-badge", title = paste(o$t, "avaliações:", paste(o$rotulos, collapse = ", ")), paste(o$t, "avaliações:", paste(o$rotulos, collapse = ", ")))),
        if (o$k > 1) p(class = "exp-repeticoes-nota disp-explicacao", experimental_repeticoes_observacoes(res)),
        if (nzchar(o$aviso)) p(class = "exp-observacoes-aviso", role = "status", o$aviso))
    })
    output$conceitos_observacoes <- renderUI({
      res <- plano_apresentado(); req(res)
      o <- res$observacoes
      tagList(
        if (isTRUE(o$k > 1)) tags$details(class = "exp-conceito-observacoes", tags$summary("Unidade experimental e unidade observacional (pseudorrepetição)"), p("A UE recebe o tratamento; a unidade observada é medida dentro dela. Cinco peixes em cada um de quatro tanques fornecem 20 observações, mas quatro repetições. Use a média por tanque ou um modelo que reconheça esse agrupamento.")),
        if (isTRUE(o$t > 1)) tags$details(class = "exp-conceito-observacoes", tags$summary("Medidas repetidas no tempo"), p("Biometrias periódicas acompanham a mesma UE. Medir os tanques nos dias 0, 30 e 60 não cria novos tanques nem novas repetições. A análise deve considerar a correlação entre avaliações da mesma UE.")))
    })
    # Desenha o resultado efetivamente sorteado na disposição escolhida.
    output$plot_croqui <- renderPlot({
      # Usa a coleta e o desenho derivados da mesma tabela original.
      res <- plano_apresentado(); req(res)
      # Mantém o exportador gráfico anterior na rota legada.
      if (isTRUE(input$rota_legada)) return(plotar_croqui(res, res$design_type))
      # No reversível, o desenho representa o tempo em vez de posição física.
      if (identical(res$design_type, "DQL") && identical(res$aplicacao, "reversivel")) return(plotar_dql_reversivel(res))
      # Usa a largura real do painel para dimensionar o croqui.
      largura <- session$clientData[[paste0("output_", ns("plot_croqui"), "_width")]]
      # Mantém uma largura inicial antes da primeira medição do navegador.
      if (is.null(largura) || largura <= 0) largura <- 900
      # Reutiliza as geometrias do Prompt 1 com as pistas visuais do delineamento.
      altura <- session$clientData[[paste0("output_", ns("plot_croqui"), "_height")]]
      plotar_disposicao(res$geometria, largura = largura, altura = altura, observacoes = res$observacoes)
    }, res = 96)
    # Mostra a semente e a disposição acima da ficha sem repetir o delineamento na caixa explicativa.
    output$cabecalho_ficha_espacial <- renderUI({
      # Recupera os metadados usados também pelo Excel e pelo projeto.
      res <- plano_apresentado(); req(res)
      # Lê o cabeçalho apenas depois do primeiro sorteio.
      m <- res$metadados_coleta; req(m)
      # Mantém o cabeçalho fora das linhas tidy da coleta.
      p(class = "small exp-ficha-cabecalho", paste(c(m$Delineamento, m$Disposição, paste("Semente:", m$Semente), if (isTRUE(res$observacoes$ativa)) experimental_resumo_observacoes(res)), collapse = " · "))
    })
    
    # 2. Renderizar Tabela Tidy (DT)
    output$table_unidades <- renderDT({
      res <- delineamento_rv()
      req(res)
      
      df_tab <- if (isTRUE(input$rota_legada)) res$df else plano_apresentado()$coleta_espacial
      # Remover a coluna de Cor interna para a visualização na tabela do usuário
      if ("Cor" %in% names(df_tab)) {
        df_tab$Cor <- NULL
      }
      
      # Mapear cores para estilização do DT datatable
      # (deixa as linhas do DT coloridas de acordo com o croqui)
      dt_tbl <- datatable(
        df_tab,
        options = list(pageLength = 10, dom = "rtip"),
        rownames = FALSE,
        class = "cell-border stripe"
      )
      
      # Adicionar formatação de cores nas células de tratamento do DT
      # Para cada tratamento, aplica a respectiva cor de fundo
      level_colors <- res$level_colors
      for (t in names(level_colors)) {
        dt_tbl <- formatStyle(
          dt_tbl,
          "Tratamento",
          target = "row",
          backgroundColor = styleEqual(t, level_colors[t]),
          fontWeight = styleEqual(t, "bold")
        )
      }
      
      dt_tbl
    })
    
    # 3. Renderizar Descrição Metodológica
    output$report_descritivo <- renderUI({
      res <- plano_apresentado()
      req(res)
      
      tagList(
        h6("Relato do Delineamento Experimental", style = "font-weight: 700; color: #0f3b5f; margin-bottom: 12px;"),
        div(
          class = "alert alert-light",
          style = "border-left: 4px solid #0F3B5F; background-color: #f8f9fa; color: #333333; font-size: 0.9rem; line-height: 1.5; padding: 12px 15px; margin-bottom: 0;",
          relatar_delineamento(res, input$design_type)
        )
      )
    })
    
    # Devolve o croqui para que o planejamento de variáveis reutilize fator, bloco e repetição.
    plano_apresentado
  })
}
