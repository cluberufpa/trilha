# Interface da camada física; recebe unidades já sorteadas.
source(if (file.exists("modules/disposicao_unidades.R")) "modules/disposicao_unidades.R" else "inst/app/modules/disposicao_unidades.R", local = TRUE, encoding = "UTF-8")

# Completa os estados que serão fornecidos pelas regras do segundo prompt.
disposicao_estados <- function(meta) {
  # Parte de seis disposições disponíveis na camada genérica.
  estados <- stats::setNames(lapply(disposicoes_catalogo()$id, function(id) list(estado = "disponivel", mensagem = "")), disposicoes_catalogo()$id)
  # Aplica estados explícitos sem criar regras estatísticas aqui.
  for (id in names(meta$estados)) {
    # Rejeita nomes e estados desconhecidos.
    if (!is.element(id, names(estados)) || !is.element(meta$estados[[id]]$estado, c("disponivel", "alerta", "indisponivel"))) stop("Estado inválido: ", id)
    # Exige uma explicação para alertas e bloqueios.
    if (meta$estados[[id]]$estado != "disponivel" && (is.null(meta$estados[[id]]$mensagem) || !nzchar(meta$estados[[id]]$mensagem))) stop("Informe o motivo: ", id)
    # Atualiza o estado e sua mensagem.
    estados[[id]] <- utils::modifyList(estados[[id]], meta$estados[[id]])
  }
  # Mantém Grade disponível como retorno seguro.
  if (estados$grade$estado != "disponivel") stop("Grade deve permanecer disponível.")
  # Devolve os seis estados normalizados.
  estados
}

# Apresenta os controles para inserir abaixo dos fatores no segundo prompt.
mod_disposicao_unidades_ui <- function(id, compacto = FALSE) {
  # Isola os IDs para coexistir com os cinco experimentais.
  ns <- shiny::NS(id)
  # Agrupa os cartões e os parâmetros com estilos locais.
  shiny::div(class = paste("disposicao-unidades", if (compacto) "disp-compacta"),
    shiny::tags$head(shiny::tags$link(rel = "stylesheet", href = "disposicao-unidades.css?v=1")),
    shiny::h6("Disposição das unidades ", shiny::tags$span(title = "● verde: disponível; ● âmbar: com alerta; ● cinza: indisponível. Um clique no cartão cinza explica o motivo.", tabindex = "0", class = "disp-info", "ⓘ")),
    shiny::uiOutput(ns("cartoes")),
    if (!compacto) shiny::div(class = "disp-legenda", shiny::span(class = "disp-disponivel", "●"), " disponível ", shiny::span(class = "disp-alerta", "●"), " com alerta ", shiny::span(class = "disp-indisponivel", "●"), " indisponível"),
    shiny::div(style = "display:none", shiny::textInput(ns("tipo"), NULL, "grade"), shiny::checkboxInput(ns("tem_grupos"), NULL, FALSE)),
    shiny::conditionalPanel(sprintf("['grade','serpentina'].includes(input['%s']) && !input['%s']", ns("tipo"), ns("tem_grupos")),
      shiny::div(class = "disp-parametros", shiny::numericInput(ns("linhas"), "Linhas", 4, min = 1), shiny::numericInput(ns("colunas"), "Colunas", 3, min = 1))),
    shiny::conditionalPanel(sprintf("input['%s'] === 'serpentina'", ns("tipo")), shiny::selectInput(ns("canto"), "Início", c("Superior esquerdo" = "superior", "Inferior esquerdo" = "inferior"))),
    shiny::conditionalPanel(sprintf("input['%s'] === 'estante'", ns("tipo")), shiny::selectInput(ns("prateleira_1"), "Prateleira 1", c("Topo" = "topo", "Base" = "base"))),
    shiny::conditionalPanel(sprintf("input['%s'] === 'linear'", ns("tipo")), shiny::div(class = "disp-linear-campos", shiny::textInput(ns("gradiente"), "Gradiente", "Correnteza"), shiny::selectInput(ns("sentido"), "Sentido", c("Esquerda para direita" = "direita", "Direita para esquerda" = "esquerda")))),
    shiny::conditionalPanel(sprintf("input['%s'] === 'agrupamentos'", ns("tipo")), shiny::textInput(ns("nomes_grupos"), "Nomes dos grupos", "")),
    shiny::conditionalPanel(sprintf("input['%s'] === 'radial'", ns("tipo")), shiny::textInput(ns("fonte"), "Fonte", "Fonte")),
    shiny::conditionalPanel(sprintf("['estante','linear','agrupamentos','radial'].includes(input['%s']) && !input['%s']", ns("tipo"), ns("tem_grupos")), shiny::uiOutput(ns("quantidade_ui"))),
    shiny::uiOutput(ns("ajuda_grupos")), shiny::uiOutput(ns("aviso")), shiny::uiOutput(ns("explicacao")))
}

# Reserva o painel direito ao croqui proporcional.
mod_disposicao_unidades_croqui_ui <- function(id) {
  # Compartilha o namespace dos controles.
  ns <- shiny::NS(id)
  # Deixa a altura acompanhar o formato sem rolagem interna.
  shiny::div(class = "disp-croqui", `data-planejamento-layout` = "amplo", shiny::uiOutput(ns("area_croqui")))
}

# Apresenta a ficha e o download que usam a tabela do croqui.
mod_disposicao_unidades_ficha_ui <- function(id) {
  # Compartilha o namespace dos controles.
  ns <- shiny::NS(id)
  # Mantém largura total e paginação na ficha.
  shiny::div(`data-planejamento-layout` = "amplo", shiny::uiOutput(ns("cabecalho_ficha")), DT::DTOutput(ns("ficha")), shiny::downloadButton(ns("baixar_ficha"), "Planilha de coleta (.xlsx)", class = "btn-success"))
}

# Liga a interface a uma tabela reativa já sorteada.
mod_disposicao_unidades_server <- function(id, unidades, metadados, respostas = shiny::reactive("Resposta"), parametros_iniciais = list()) {
  # Executa os controles sem observar o botão de sorteio.
  shiny::moduleServer(id, function(input, output, session) {
    # Separa a escolha da mensagem de tentativa bloqueada.
    selecionada <- shiny::reactiveVal("grade"); bloqueio <- shiny::reactiveVal("")
    # Guarda uma quantidade própria para cada estrutura física.
    quantidades <- shiny::reactiveValues(estante = 3L, linear = 3L, agrupamentos = 3L, radial = 3L)
    # Lembra a escolha de cada tipo quando a rota legada troca de delineamento.
    memoria <- new.env(parent = emptyenv())
    # Mantém a chave anterior separada da seleção física.
    chave_anterior <- shiny::reactiveVal(NULL)
    # Restaura a escolha antes de verificar a compatibilidade do destino.
    shiny::observeEvent(metadados()$tipo, {
      # Recupera o novo tipo e o tipo deixado pelo usuário.
      chave <- metadados()$tipo; anterior <- shiny::isolate(chave_anterior())
      # Ignora atualizações de metadados que não trocam o tipo.
      if (identical(chave, anterior)) return()
      # Salva a escolha do tipo anterior sem reexecutar sorteios.
      if (!is.null(anterior)) memoria[[anterior]] <- shiny::isolate(selecionada())
      # Recupera a escolha própria do destino quando já houver uma.
      escolha <- if (exists(chave, envir = memoria, inherits = FALSE)) memoria[[chave]] else shiny::isolate(selecionada())
      # Limpa a mensagem do tipo anterior antes de restaurar a escolha do destino.
      bloqueio("")
      # Mantém a tentativa visível para o observador de compatibilidade explicar o retorno.
      selecionada(escolha)
      # Registra o destino para a próxima troca.
      chave_anterior(chave)
    }, priority = 20)
    # Normaliza os estados fornecidos pelo delineamento.
    estados <- shiny::reactive(disposicao_estados(metadados()))
    # Atualiza as regras quando o chamador troca os metadados.
    shiny::observe({
      # Informa ao navegador quais campos são editáveis.
      shiny::updateCheckboxInput(session, "tem_grupos", value = isTRUE(metadados()$tem_grupos))
      # Retorna à Grade se a seleção atual ficar indisponível.
      if (estados()[[selecionada()]]$estado == "indisponivel") {
        # Explica a troca automática em vez de perder a escolha silenciosamente.
        nome <- disposicoes_catalogo()$nome[match(selecionada(), disposicoes_catalogo()$id)]
        selecionada("grade"); bloqueio(paste0("A disposição ", nome, " não se aplica a este delineamento. Voltamos para a grade."))
      }
    })
    # Aplica as dimensões herdadas uma única vez.
    shiny::observeEvent(TRUE, {
      # Usa as linhas fornecidas pelo chamador quando presentes.
      if (!is.null(parametros_iniciais$linhas)) shiny::updateNumericInput(session, "linhas", value = parametros_iniciais$linhas)
      # Usa as colunas fornecidas pelo chamador quando presentes.
      if (!is.null(parametros_iniciais$colunas)) shiny::updateNumericInput(session, "colunas", value = parametros_iniciais$colunas)
    }, once = TRUE)
    # Sincroniza a chave que controla a visibilidade dos campos.
    shiny::observe(shiny::updateTextInput(session, "tipo", value = selecionada()))
    # Registra cada clique no seu próprio cartão.
    for (chave in disposicoes_catalogo()$id) local({
      # Captura a chave para o observador correto.
      id_cartao <- chave
      # Trata o clique sem modificar a tabela nem a semente recebidas.
      shiny::observeEvent(input[[paste0("escolher_", id_cartao)]], {
        # Consulta o estado vigente antes de selecionar.
        estado <- estados()[[id_cartao]]
        # Explica o bloqueio mantendo a disposição anterior.
        if (estado$estado == "indisponivel") { bloqueio(estado$mensagem); return() }
        # Limpa o bloqueio anterior e seleciona o cartão permitido.
        bloqueio(""); selecionada(id_cartao)
      })
    })
    # Monta os cartões com estado e seleção acessíveis.
    output$cartoes <- shiny::renderUI({
      # Recupera o catálogo dos seis cartões.
      catalogo <- disposicoes_catalogo()
      # Organiza os cartões em três colunas e duas linhas.
      shiny::div(class = "disp-cartoes", role = "group", `aria-label` = "Disposição das unidades", lapply(seq_len(nrow(catalogo)), function(i) {
        # Recupera nome, ícone e estado do cartão.
        item <- catalogo[i, ]; estado <- estados()[[item$id]]$estado
        # Permite explicar um bloqueio por clique sem selecionar o cartão.
        shiny::actionButton(session$ns(paste0("escolher_", item$id)), label = shiny::tagList(shiny::icon(item$icone), shiny::span(item$nome), shiny::span(class = paste0("disp-ponto disp-", estado), `aria-hidden` = "true", "●")), class = paste("disp-cartao", if (selecionada() == item$id) "selecionado", if (estado == "indisponivel") "indisponivel"), `aria-pressed` = tolower(as.character(selecionada() == item$id)), `aria-disabled` = tolower(as.character(estado == "indisponivel")), title = paste(item$nome, switch(estado, disponivel = "disponível", alerta = "com alerta", "indisponível")))
      }))
    })
    # Mostra os textos aprovados e os motivos fornecidos pelo chamador.
    output$explicacao <- shiny::renderUI({
      # Recupera a explicação da disposição selecionada.
      catalogo <- disposicoes_catalogo(); meta <- metadados(); estado <- estados()[[selecionada()]]
      # Apresenta apenas a disposição, seu alerta e o motivo de eventual bloqueio.
      texto <- catalogo$texto[match(selecionada(), catalogo$id)]
      # Identifica alertas e motivos sem repetir a faixa do delineamento.
      mensagem <- if (nzchar(bloqueio())) bloqueio() else if (estado$estado == "alerta") estado$mensagem else ""
      # Usa expansão natural para consultar o texto inteiro, sem rolagem interna.
      shiny::tags$details(class = paste("disp-explicacao", if (nzchar(mensagem)) "com-alerta"),
        shiny::tags$summary(
          shiny::span(class = "disp-resumo-texto", shiny::strong("Disposição. "), texto),
          if (nzchar(mensagem)) shiny::span(class = "disp-resumo-alerta", shiny::strong(if (nzchar(bloqueio())) "Motivo. " else "Alerta. "), mensagem),
          shiny::span(class = "disp-ver-mais", "ver mais")),
        shiny::div(class = "disp-texto-completo", shiny::p(shiny::strong("Disposição. "), texto),
          if (nzchar(mensagem)) shiny::p(shiny::strong(if (nzchar(bloqueio())) "Motivo. " else "Alerta. "), mensagem)))
    })
    # Guarda a quantidade física ao editar o campo correspondente.
    shiny::observeEvent(input$n_estruturas, {
      # Atualiza apenas disposições com estruturas editáveis.
      if (is.element(selecionada(), c("estante", "linear", "agrupamentos", "radial")) && !isTRUE(metadados()$tem_grupos)) quantidades[[selecionada()]] <- input$n_estruturas
    }, ignoreInit = TRUE)
    # Nomeia o campo de quantidade conforme a estrutura física.
    output$quantidade_ui <- shiny::renderUI({
      # Recupera a disposição selecionada.
      tipo <- selecionada()
      # Evita acessar quantidades inexistentes na grade e na fila.
      if (!is.element(tipo, c("estante", "linear", "agrupamentos", "radial"))) return(NULL)
      # Preserva a quantidade anterior sem reconstruir o campo a cada edição.
      shiny::numericInput(session$ns("n_estruturas"), switch(tipo, estante = "Prateleiras", linear = "Trechos", agrupamentos = "Grupos físicos", radial = "Anéis"), shiny::isolate(quantidades[[tipo]]), min = 1)
    })
    # Explica a quantidade de estruturas determinada pelos grupos.
    output$ajuda_grupos <- shiny::renderUI({
      # Consulta os metadados e aguarda a tabela de entrada.
      meta <- metadados(); shiny::req(unidades())
      # Mostra a quantidade sem criar um campo editável.
      if (isTRUE(meta$tem_grupos)) shiny::helpText(paste(switch(selecionada(), estante = "Cada prateleira é", radial = "Cada anel é", linear = "Cada trecho é", agrupamentos = "Cada agrupamento é", "Cada linha é"), if (identical(meta$rotulo_grupo, "Linha")) "uma linha" else "um bloco", sprintf(" (%d).", length(unique(unidades()$grupo)))))
    })
    # Recalcula somente a disposição quando os parâmetros físicos mudam.
    geometria <- shiny::reactive({
      # Aguarda a tabela fornecida pelo chamador.
      shiny::req(unidades())
      # Reúne parâmetros de posição e apresentação.
      p <- list(linhas = input$linhas, colunas = input$colunas, canto = input$canto, prateleira_1 = input$prateleira_1, gradiente = input$gradiente, sentido = input$sentido, nomes_grupos = input$nomes_grupos, fonte = input$fonte, semente = metadados()$semente)
      # Usa a quantidade específica da estrutura selecionada.
      p$n_estruturas <- if (is.element(selecionada(), c("estante", "linear", "agrupamentos", "radial"))) quantidades[[selecionada()]] else 1L
      # Remove campos ainda não enviados pelo navegador para usar os padrões.
      p <- p[!vapply(p, is.null, logical(1))]
      # Converte erros de dimensão em mensagens visíveis.
      tryCatch(dispor_unidades(unidades(), selecionada(), metadados(), p), error = function(e) { shiny::validate(shiny::need(FALSE, conditionMessage(e))) })
    })
    # Compartilha a ficha entre a tela e o download.
    ficha <- shiny::reactive(ficha_disposicao(geometria(), respostas()))
    # Expõe o aviso discreto de distribuição desigual.
    output$aviso <- shiny::renderUI(if (nzchar(geometria()$aviso)) shiny::helpText(geometria()$aviso))
    # Ajusta a altura do croqui ao seu formato.
    output$area_croqui <- shiny::renderUI({
      # Recupera a extensão das unidades e dos contornos.
      z <- geometria(); x <- c(z$dados$x, z$auxiliares$contornos$x); y <- c(z$dados$y, z$auxiliares$contornos$y)
      # Usa a largura efetiva quando disponível.
      largura <- session$clientData[[paste0("output_", session$ns("croqui"), "_width")]]
      # Mantém uma largura inicial no primeiro desenho.
      if (is.null(largura) || largura <= 0) largura <- 850
      # Deixa figuras altas continuarem no fluxo natural da página.
      altura <- max(360, largura * (diff(range(y)) + 5) / (diff(range(x)) + 5) + 100)
      # Reserva a saída do gráfico com altura proporcional.
      shiny::plotOutput(session$ns("croqui"), height = paste0(round(altura), "px"))
    })
    # Desenha em proporção fixa com as cores recebidas.
    output$croqui <- shiny::renderPlot({
      # Recupera a largura real para dimensionar as fontes.
      largura <- session$clientData[[paste0("output_", session$ns("croqui"), "_width")]]
      # Desenha sem qualquer chamada de casualização.
      plotar_disposicao(geometria(), largura = if (is.null(largura) || largura <= 0) 850 else largura)
    }, res = 96)
    # Mostra os mesmos metadados que acompanham o Excel.
    output$cabecalho_ficha <- shiny::renderUI({
      # Recupera o cabeçalho da ficha.
      m <- ficha()$metadados
      # Exibe delineamento, disposição e semente.
      shiny::p(class = "small", paste(m$Delineamento, m$Disposição, paste("Semente:", m$Semente), sep = " · "))
    })
    # Conserva todas as UEs acessíveis com dez linhas por página.
    output$ficha <- DT::renderDT(DT::datatable(ficha()$coleta, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE)))
    # Exporta coleta e metadados pelo writexl já usado no projeto.
    output$baixar_ficha <- shiny::downloadHandler(filename = function() paste0("coleta_", selecionada(), ".xlsx"), content = function(arquivo) writexl::write_xlsx(ficha(), arquivo))
    # Devolve os objetos reativos para a integração futura.
    list(disposicao = selecionada, geometria = geometria, ficha = ficha)
  })
}
