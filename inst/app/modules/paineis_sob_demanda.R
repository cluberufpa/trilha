# Painéis montados sob demanda
#
# A página da Trilha tem 75 menus. Montar todos de uma vez deixa a abertura
# lenta: a página fica com uns 20 mil elementos e mais de mil campos que o
# navegador e o Shiny precisam ligar antes de a tela responder.
#
# Um painel declarado com painel_sob_demanda() entra na página vazio, só com
# um uiOutput. O conteúdo é montado quando o menu é aberto pela primeira vez:
# o Shiny não calcula saídas escondidas, e o painel fica escondido até ser
# escolhido. Depois de montado, o conteúdo fica na página até o fim da sessão,
# com o que o pesquisador digitou; trocar de menu não o refaz.
#
# O servidor do módulo pode nascer de dois jeitos. Normalmente, no server, na
# abertura da sessão: aí o servidor tem de aguentar, até o menu ser aberto,
# campos que ainda não existem (input$x = NULL). Ou com iniciar_sob_demanda(),
# no fim deste arquivo, só quando o menu é aberto: é o caso dos menus de
# planejamento e de análise, porque iniciar todos os módulos na abertura da
# sessão custa caro a todo aluno, até ao que nunca abre o menu. Três cuidados:
# - os valores iniciais que o servidor manda aos campos (update*Input) na
#   abertura da sessão ficam guardados no navegador e são entregues quando o
#   painel monta (www/paineis-sob-demanda.js);
# - saídas que o módulo calcula mesmo escondidas usam nao_suspender(), abaixo;
# - mensagens próprias (sendCustomMessage) enviadas na abertura se perderiam:
#   painel que depende delas fica fora (por isso "Como amostrar" é montado
#   desde o início).
# Ao pôr um painel novo aqui, compare os valores dos campos com e sem a
# montagem sob demanda (por exemplo, Shiny.shinyapp.$inputValues no navegador).
#
# A árvore de tags de cada painel é feita uma vez por processo e guardada:
# os ids dos módulos são fixos, então ela é igual para todas as sessões.

.paineis_sob_demanda <- new.env(parent = emptyenv())

# Declara o painel. `conteudo` é uma função sem argumentos que devolve a
# interface do menu (o que antes ia direto dentro do nav_panel).
painel_sob_demanda <- function(id, title, icon = NULL, conteudo) {
  stopifnot(is.character(id), length(id) == 1, is.function(conteudo))
  assign(id, list(conteudo = conteudo, tags = NULL), envir = .paineis_sob_demanda)
  bslib::nav_panel(
    title = title, icon = icon,
    shiny::uiOutput(paste0("sob_demanda_", id), class = "painel-sob-demanda")
  )
}

# Liga, no server, a saída de cada painel declarado. Para cada painel, guarda
# na sessão um sinal "montado", que passa a TRUE depois que o conteúdo chega
# ao navegador.
paineis_sob_demanda_server <- function(output, session = shiny::getDefaultReactiveDomain()) {
  montados <- list()
  for (id in ls(.paineis_sob_demanda)) local({
    pid <- id
    montado <- shiny::reactiveVal(FALSE)
    montados[[pid]] <<- montado
    output[[paste0("sob_demanda_", pid)]] <- shiny::renderUI({
      painel <- get(pid, envir = .paineis_sob_demanda)
      if (is.null(painel$tags)) {
        painel$tags <- shiny::isolate(painel$conteudo())
        assign(pid, painel, envir = .paineis_sob_demanda)
      }
      session$onFlushed(function() montado(TRUE), once = TRUE)
      painel$tags
    })
  })
  session$userData$paineis_montados <- montados
  invisible(NULL)
}

# Substitui outputOptions(output, id, suspendWhenHidden = FALSE) nos módulos
# dos painéis sob demanda. Essas saídas são calculadas mesmo escondidas (por
# exemplo, numa subaba ainda não visitada). Num painel ainda não montado, os
# campos de que elas dependem não existem; calculá-las daria erro e trabalho à
# toa na abertura da sessão. Então a opção só vale depois que o painel monta.
# Fora de um painel sob demanda, vale na hora, como antes.
nao_suspender <- function(output, ids, session = shiny::getDefaultReactiveDomain()) {
  aplicar <- function() {
    for (id in ids) shiny::outputOptions(output, id, suspendWhenHidden = FALSE)
  }
  raiz <- sub("-.*$", "", session$ns("x"))
  montado <- session$userData$paineis_montados[[raiz]]
  # Fora de um painel sob demanda, ou com o módulo iniciado depois de o painel
  # montar (iniciar_sob_demanda), a opção vale na hora.
  if (is.null(montado) || isTRUE(shiny::isolate(montado()))) return(aplicar())
  shiny::observeEvent(montado(), aplicar(), ignoreInit = TRUE, once = TRUE)
  invisible(NULL)
}

# Inicia o servidor de um painel sob demanda só quando o menu é aberto, depois
# de os campos do painel chegarem ao servidor. `iniciar` é uma função sem
# argumentos que chama os *_server do painel (no app.R, um bloco por menu:
# seletor de base, análise e registro, na mesma ordem de antes).
# Só serve para módulo que não devolve nada usado fora do próprio painel e
# que não escreve em valores compartilhados sem um clique do pesquisador.
iniciar_sob_demanda <- function(id, iniciar, session = shiny::getDefaultReactiveDomain()) {
  stopifnot(is.function(iniciar))
  montado <- session$userData$paineis_montados[[id]]
  if (is.null(montado)) return(invisible(iniciar()))
  iniciado <- FALSE
  comecar <- function() {
    if (iniciado) return(invisible(NULL))
    iniciado <<- TRUE
    aviso$destroy()
    reserva$destroy()
    shiny::isolate(iniciar())
  }
  # O navegador avisa quando os campos do painel já estão ligados
  # (www/paineis-sob-demanda.js): o módulo começa vendo os valores deles,
  # como acontecia quando tudo nascia na abertura da sessão.
  aviso <- shiny::observeEvent(session$input$sob_demanda_pronto, {
    if (identical(session$input$sob_demanda_pronto, id)) comecar()
  })
  # Reserva: se o aviso não chegar, o módulo começa 3 s depois de o painel montar.
  vezes <- 0L
  reserva <- shiny::observe({
    if (!isTRUE(montado())) return()
    vezes <<- vezes + 1L
    if (vezes == 1L) return(shiny::invalidateLater(3000))
    comecar()
  })
  invisible(NULL)
}

# As três colunas das telas de análise: as escolhas, o resultado e a figura.
# Quando sobra pouca largura ao lado do menu, uma vai para baixo da outra. A
# regra é uma só e está em www/layout-sidebar.css, na classe trilha-colunas.
colunas_analise <- function(...) {
  div(class = "trilha-colunas-area", bslib::layout_columns(
    col_widths = c(1, 1, 1), fill = FALSE, fillable = FALSE, class = "trilha-colunas", ...))
}
