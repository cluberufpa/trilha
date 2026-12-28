# Ligação entre o sorteio existente e a disposição física; não altera casualizações.

# Mantém a compatibilidade em uma única tabela editável por delineamento.
experimental_compatibilidade <- function() {
  # Cada linha registra os seis estados da mesma página.
  data.frame(tipo = c("DIC", "DBC", "DQL", "fatorial", "superficie", "fatorial_dbc", "split_plot"),
    grade = "disponivel", serpentina = "disponivel",
    estante = c("alerta", "disponivel", "indisponivel", "alerta", "alerta", "disponivel", "disponivel"),
    linear = c("alerta", "disponivel", "indisponivel", "alerta", "alerta", "disponivel", "disponivel"),
    agrupamentos = c("alerta", "disponivel", "indisponivel", "alerta", "alerta", "disponivel", "disponivel"),
    radial = c("alerta", "disponivel", "indisponivel", "alerta", "alerta", "disponivel", "indisponivel"))
}

# Guarda os alertas aprovados sem duplicá-los no fatorial em DIC.
experimental_alertas_dic <- function() {
  # Usa exatamente os textos recebidos no Prompt 2.
  list(estante = "As prateleiras ficam em alturas diferentes e podem receber luz e temperatura diferentes. No DIC, o sorteio ignora as prateleiras. Se você suspeita dessa diferença, o DBC com cada prateleira como bloco é mais adequado.",
    linear = "Ao longo da fila o ambiente pode mudar, como a correnteza ou a distância da costa. No DIC, o sorteio ignora essa direção. Se existe um gradiente, o DBC com trechos da fila como blocos é mais adequado.",
    agrupamentos = "Os grupos existem fisicamente, mas o sorteio do DIC não os leva em conta. Se os grupos diferem entre si, como galpões ou viveiros diferentes, cada um deveria ser um bloco no DBC.",
    radial = "As unidades mais próximas da fonte recebem um efeito mais forte do que as distantes. No DIC, o sorteio ignora essa distância. Se a fonte influencia a resposta, o DBC com cada anel como bloco é mais adequado.")
}

# Converte o sorteio para o contrato mínimo preservando a identidade original da UE.
experimental_unidades_disposicao <- function(plano) {
  # Recupera as linhas originais sem modificar o objeto recebido.
  d <- plano$df; tipo <- plano$design_type
  # Distingue blocos, linhas do DQL e ausência de grupos.
  grupo <- switch(tipo, DBC = d$Bloco, DQL = d$Linha, fatorial_dbc = d$Bloco, split_plot = d$Bloco, rep(NA_integer_, nrow(d)))
  # Usa a posição sorteada dentro do grupo, nunca os nomes dos tratamentos.
  ordem <- if (all(is.na(grupo))) seq_len(nrow(d)) else ave(seq_len(nrow(d)), grupo, FUN = seq_along)
  # Conserva o tratamento completo e a UE que identifica a linha de origem.
  u <- data.frame(grupo = grupo, ordem_no_grupo = as.integer(ordem), tratamento = as.character(d$Tratamento), cor = as.character(d$Tratamento), ue_sorteada = d$UE, stringsAsFactors = FALSE)
  # Entrega a coluna cruzada do quadrado latino.
  if (identical(tipo, "DQL")) u$coluna <- d$Coluna
  # Usa os fatores explícitos, sem separar rótulos por hífen.
  if (is.element(tipo, c("fatorial", "superficie", "fatorial_dbc"))) {
    # A cor identifica o nível do primeiro fator.
    u$cor <- as.character(d$Fator_A)
    # O contorno identifica o nível do segundo fator.
    u$contorno <- as.character(d$Fator_B)
    # Conserva as colunas dos fatores para a ficha.
    u$fator_a <- as.character(d$Fator_A); u$fator_b <- as.character(d$Fator_B)
    # Mostra a combinação completa sem abreviar nomes dos níveis.
    u$tratamento <- paste0(u$fator_a, if (identical(tipo, "superficie")) " × ", u$fator_b)
  }
  # Conserva as duas hierarquias das parcelas subdivididas em blocos.
  if (identical(tipo, "split_plot")) {
    # Vincula cada subparcela à parcela principal sorteada.
    u$parcela <- d$Parcela
    # Mantém os níveis dos dois fatores como dados explícitos.
    u$fator_a <- as.character(d$Fator_Main); u$fator_b <- as.character(d$Fator_Sub)
    # Usa a cor do fator aplicado à subparcela.
    u$cor <- u$fator_b
    # Mostra os dois níveis dentro da unidade desenhada.
    u$tratamento <- paste0(u$fator_a, u$fator_b)
  }
  # Devolve a tabela pronta, na ordem do sorteio recebido.
  u
}

# Compõe estados, cores e rótulos a partir do tipo real do sorteio.
experimental_metadados_disposicao <- function(plano, aplicacao = "espacial", unidade = "Animal", duracao = "", adaptacao = "") {
  # Recupera a linha única da tabela de compatibilidade.
  tipo <- plano$design_type; tabela <- experimental_compatibilidade()
  # Verifica o tipo antes de construir os estados.
  if (!is.element(tipo, tabela$tipo)) stop("Tipo experimental desconhecido: ", tipo)
  # Converte a linha da configuração em estados nomeados.
  linha <- tabela[tabela$tipo == tipo, , drop = FALSE]
  # Define as mensagens dos estados que exigem explicação.
  mensagens <- experimental_alertas_dic()
  # Usa o motivo específico do quadrado latino espacial.
  if (identical(tipo, "DQL")) mensagens <- stats::setNames(rep(list("O quadrado latino precisa de linhas e colunas cruzadas, por isso só funciona na grade e na serpentina."), 4), c("estante", "linear", "agrupamentos", "radial"))
  # Usa o motivo específico da parcela subdividida no arranjo radial.
  if (identical(tipo, "split_plot")) mensagens$radial <- "Os anéis não comportam parcelas divididas de forma clara, porque as subparcelas de uma mesma parcela ficariam espalhadas pelo anel."
  # Monta o contrato genérico dos cartões.
  estados <- stats::setNames(lapply(disposicoes_catalogo()$id, function(id) list(estado = linha[[id]], mensagem = if (linha[[id]] == "disponivel") "" else mensagens[[id]])), disposicoes_catalogo()$id)
  # Identifica grupos estatísticos sem converter estruturas físicas em blocos.
  tem_grupos <- is.element(tipo, c("DBC", "DQL", "fatorial_dbc", "split_plot"))
  # Reutiliza as cores dos tratamentos nos delineamentos de um fator.
  cores <- plano$level_colors
  # Reutiliza uma paleta contrastante para as chaves de fator.
  paleta <- c("#FF6B6B", "#4D96FF", "#6BCB77", "#FFE66D", "#B983FF", "#FF9F29", "#35858B", "#FF8AAE")
  # Associa a primeira pista visual ao fator A nos fatoriais.
  if (is.element(tipo, c("fatorial", "fatorial_dbc"))) cores <- stats::setNames(rep(paleta, length.out = length(plano$fator_a_levels)), plano$fator_a_levels)
  # Com fatores numéricos, a cor é uma escala, do menor ao maior valor.
  if (identical(tipo, "superficie")) cores <- planejar_sup_cores(plano$fator_a_levels)
  # Associa as cores às subparcelas mantendo a parcela principal identificada pelo contorno.
  if (identical(tipo, "split_plot")) cores <- stats::setNames(rep(paleta, length.out = length(plano$fator_sub_levels)), plano$fator_sub_levels)
  # Usa os nomes declarados dos fatores nas duas legendas.
  nomes_fatores <- if (identical(tipo, "split_plot")) c(plano$fator_main_name, plano$fator_sub_name) else c(plano$fator_a_name, plano$fator_b_name)
  # Na legenda, os fatores numéricos aparecem com a unidade e do menor ao maior valor.
  legenda <- if (identical(tipo, "superficie")) list(rotulos_fatores = c(planejar_sup_rotulo(plano$fator_a_name, plano$fator_a_unidade), planejar_sup_rotulo(plano$fator_b_name, plano$fator_b_unidade)),
    niveis_fatores = list(plano$fator_a_levels, plano$fator_b_levels))
  # Entrega os metadados que não participam do sorteio.
  c(legenda, list(nome = experimental_tipo_info(tipo)$sigla, tipo = tipo, tem_grupos = tem_grupos, rotulo_grupo = if (identical(tipo, "DQL")) "Linha" else "Bloco", estados = estados, cores = cores, semente = plano$seed, nomes_fatores = nomes_fatores, aplicacao = aplicacao, unidade = unidade, duracao = duracao, adaptacao = adaptacao, parcelas_lado_a_lado = identical(tipo, "split_plot")))
}

# Cria apenas o novo sorteio fatorial em blocos, mantendo os cinco motores existentes.
gerar_delineamento_fatorial_dbc <- function(fator_a_name, fator_a_levels, fator_b_name, fator_b_levels, blocks, seed, response_var = "Resposta") {
  # Exige uma quantidade inteira positiva de blocos antes de sortear.
  blocks <- disposicao_inteiro(blocks, "Blocos")
  # Fixa a semente uma vez antes dos sorteios independentes por bloco.
  set.seed(seed)
  # Enumera todas as combinações na mesma convenção do fatorial atual.
  combinacoes <- expand.grid(B = fator_b_levels, A = fator_a_levels, stringsAsFactors = FALSE)
  # Sorteia todas as combinações uma vez dentro de cada bloco.
  partes <- lapply(seq_len(blocks), function(bloco) {
    # Permuta as combinações sem retirar nenhuma do bloco.
    sorteada <- combinacoes[sample.int(nrow(combinacoes)), , drop = FALSE]
    # Conserva fatores e bloco em colunas próprias.
    data.frame(Bloco = bloco, Fator_A = sorteada$A, Fator_B = sorteada$B, Tratamento = paste0(sorteada$A, " × ", sorteada$B), Repeticao = bloco, stringsAsFactors = FALSE)
  })
  # Reúne os blocos na ordem da coleta inicial.
  d <- do.call(rbind, partes); rownames(d) <- NULL
  # Registra os identificadores e coordenadas da grade de referência.
  d$UE <- seq_len(nrow(d)); d$Linha <- d$Bloco; d$Coluna <- rep(seq_len(nrow(combinacoes)), blocks)
  # Conserva o rótulo completo de cada combinação.
  d$Rotulo <- paste0(d$Fator_A, d$Fator_B)
  # Reserva as respostas para a coleta.
  for (nome in response_var) d[[nome]] <- NA_real_
  # Reutiliza a paleta dos croquis atuais.
  cores <- stats::setNames(rep(c("#FF6B6B", "#4D96FF", "#6BCB77", "#FFE66D", "#B983FF", "#FF9F29"), length.out = nrow(combinacoes)), paste0(combinacoes$A, " × ", combinacoes$B))
  # Associa a cor legada ao tratamento completo para os consumidores existentes.
  d$Cor <- unname(cores[d$Tratamento])
  # Devolve a estrutura já utilizada pelo planejamento e pela metodologia.
  list(error = FALSE, df = d, level_colors = cores, fator_a_name = fator_a_name, fator_a_levels = fator_a_levels, fator_b_name = fator_b_name, fator_b_levels = fator_b_levels, blocks = blocks, reps = blocks, nrows = blocks, ncols = nrow(combinacoes), seed = seed, response_var = response_var, design_type = "fatorial_dbc")
}

# Monta os identificadores da coleta física sem tocar nas respostas declaradas no módulo de variáveis.
experimental_coleta_espacial <- function(plano, geometria) {
  # Recupera o número da unidade física e a chave da linha original.
  d <- geometria$dados; original <- plano$df[match(d$ue_sorteada, plano$df$UE), , drop = FALSE]
  # Inicia a ficha no contrato comum do módulo de disposição.
  coleta <- ficha_disposicao(geometria, character())$coleta
  # Preserva o tratamento original completo na ficha, incluindo combinações com separador.
  coleta$Tratamento <- original$Tratamento[order(d$ue)]
  # Recupera as linhas na mesma ordem da ficha.
  original <- original[order(d$ue), , drop = FALSE]
  # Acrescenta os fatores explícitos com os nomes informados pelo pesquisador.
  if (is.element(plano$design_type, c("fatorial", "superficie", "fatorial_dbc", "split_plot"))) {
    # Distingue fatores com nomes iguais ou reservados sem sobrescrever identificadores.
    nomes <- geometria$metadados$nomes_fatores
    # Usa um prefixo semântico apenas quando o nome já existe ou está duplicado.
    if (anyDuplicated(c(names(coleta), nomes)) || any(!nzchar(nomes))) nomes <- paste(c("Fator A", "Fator B"), nomes, sep = ": ")
    # Conserva a associação dos fatores sem interpretar o rótulo combinado.
    coleta[[nomes[1]]] <- if (identical(plano$design_type, "split_plot")) original$Fator_Main else original$Fator_A
    # Conserva o fator B na mesma linha da unidade.
    coleta[[nomes[2]]] <- if (identical(plano$design_type, "split_plot")) original$Fator_Sub else original$Fator_B
    # Na superfície de resposta, os níveis são números: é assim que a análise os lê.
    if (identical(plano$design_type, "superficie")) for (nome in nomes) coleta[[nome]] <- planejar_sup_valor(coleta[[nome]])
    # Ordena os identificadores conforme a ficha solicitada.
    coleta <- coleta[, c(setdiff(names(coleta), "Tratamento"), "Tratamento"), drop = FALSE]
  }
  # Conserva o identificador inequívoco da subparcela para os projetos e a hierarquia.
  if (identical(plano$design_type, "split_plot")) coleta$Subparcela <- original$Subparcela
  # Devolve a coleta física, ainda sem respostas.
  coleta
}

# Usa um único nome válido para a unidade na tela, no desenho e nas saídas.
experimental_nome_unidade <- function(unidade) {
  # Recupera o texto sem aceitar nomes reservados da coleta temporal.
  nome <- if (is.null(unidade) || !length(unidade)) "" else trimws(as.character(unidade[1]))
  # Recorre ao padrão quando o texto está vazio ou conflita com outro identificador.
  if (!nzchar(nome) || is.element(nome, c("Período", "Tratamento"))) "Animal" else nome
}

# Monta a coleta temporal do quadrado latino sem executar outro sorteio.
experimental_coleta_reversivel <- function(plano, unidade = "Animal") {
  # Ordena primeiro por período e depois pela unidade acompanhada.
  d <- plano$df[order(plano$df$Coluna, plano$df$Linha), , drop = FALSE]
  # Evita nomes vazios ou que sobrescrevam as outras colunas.
  unidade <- experimental_nome_unidade(unidade)
  # Usa o nome informado para identificar a unidade repetida.
  coleta <- data.frame(Período = d$Coluna, check.names = FALSE)
  # Mantém o mesmo animal/tanque ao longo dos períodos.
  coleta[[unidade]] <- paste(unidade, d$Linha)
  # Associa o tratamento já sorteado à unidade em cada período.
  coleta$Tratamento <- d$Tratamento
  # Devolve o cronograma real da coleta.
  coleta
}

# Desenha o DQL reversível como cronograma de unidades por período.
plotar_dql_reversivel <- function(plano) {
  # Usa o mesmo incremento de um ponto dos croquis espaciais.
  mais_um_ponto <- 1 / ggplot2::.pt
  # Usa a mesma tabela do quadrado latino espacial.
  d <- plano$df; k <- length(plano$levels_vec)
  # Reserva uma faixa entre períodos somente quando foi informada adaptação.
  adaptacao <- nzchar(trimws(plano$adaptacao)); passo <- if (adaptacao) 1.45 else 1.15
  # Posiciona as células de tratamento em linhas do tempo.
  d$x <- (d$Coluna - 1) * passo; d$y <- -d$Linha
  # Inicia o cronograma sem distorcer o tratamento sorteado.
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y))
  # Mostra faixas de adaptação como intervalos, sem acrescentar observações.
  if (adaptacao && k > 1) {
    # Calcula as faixas entre períodos consecutivos.
    intervalos <- data.frame(xmin = (seq_len(k - 1) - 1) * passo + 0.55, xmax = seq_len(k - 1) * passo - 0.55)
    # Desenha a faixa cinza e seu rótulo fora das células.
    p <- p + ggplot2::geom_rect(data = intervalos, ggplot2::aes(xmin = xmin, xmax = xmax, ymin = -k - 0.45, ymax = -0.55), inherit.aes = FALSE, fill = "#E7E9EC", color = NA) + ggplot2::geom_text(data = intervalos, ggplot2::aes(x = (xmin + xmax) / 2, y = -(k + 1) / 2, label = "adaptação"), inherit.aes = FALSE, angle = 90, size = 3.2 + mais_um_ponto, color = "#64727D")
  }
  # Mantém cores e rótulos completos dos tratamentos nos períodos.
  p <- p + ggplot2::geom_tile(ggplot2::aes(fill = Tratamento), width = 1, height = 0.75, color = "white", linewidth = 1) + ggplot2::geom_text(ggplot2::aes(label = Tratamento), size = 3.5 + mais_um_ponto, color = "#172B3A", fontface = "bold")
  # Indica o sentido do tempo acima das unidades.
  p <- p + ggplot2::annotate("segment", x = -0.4, xend = (k - 1) * passo + 0.4, y = -0.2, yend = -0.2, arrow = grid::arrow(length = grid::unit(2, "mm")), color = "#2E7D8F")
  # Usa unidade e período como eixos sem sugerir posição física.
  p + ggplot2::scale_x_continuous(breaks = (seq_len(k) - 1) * passo, labels = paste("Período", seq_len(k)), position = "top") + ggplot2::scale_y_continuous(breaks = -seq_len(k), labels = paste(plano$nome_unidade, seq_len(k))) + ggplot2::scale_fill_manual(values = plano$level_colors, name = NULL) + ggplot2::labs(title = "DQL reversível · unidades ao longo dos períodos", subtitle = paste0("Semente: ", plano$seed, if (nzchar(plano$duracao_periodo)) paste0(" · Período: ", plano$duracao_periodo), if (adaptacao) paste0(" · Adaptação: ", plano$adaptacao)), x = NULL, y = NULL) + ggplot2::theme_minimal(base_size = 11) + ggplot2::theme(panel.grid = ggplot2::element_blank(), legend.position = "bottom", legend.text = ggplot2::element_text(size = 10), legend.title = ggplot2::element_text(size = 10), plot.subtitle = ggplot2::element_text(size = 10), axis.text = ggplot2::element_text(size = 10), plot.title = ggplot2::element_text(size = 12, color = "#0F3B5F", face = "bold"), plot.margin = ggplot2::margin(8, 12, 8, 12))
}
