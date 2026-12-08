# Painéis sob demanda (nao_suspender); no app já vem carregado, nos testes do módulo isolado, não.
if (!exists("nao_suspender", mode = "function")) source(if (file.exists(file.path("modules", "paineis_sob_demanda.R"))) file.path("modules", "paineis_sob_demanda.R") else file.path("inst", "app", "modules", "paineis_sob_demanda.R"), encoding = "UTF-8")
# Recortes de apresentação: preservam o arquivo original, sem repetir a orientação em Tipos.
monitoramento_recorte_referencia <- function(inicio, fim, descricao) {
  shiny::div(role = "img", `aria-label` = descricao,
    style = sprintf("position:relative;width:100%%;height:0;padding-top:%.8f%%;overflow:hidden;", 100 * (fim - inicio) / 1665),
    shiny::tags$img(src = "monit_serie_unica-original.webp", alt = "",
      style = sprintf("position:absolute;left:0;top:0;width:100%%;height:auto;margin-top:-%.8f%%;", 100 * inicio / 1665)))
}

monitoramento_referencia_ui <- function(arquivo, descricao) {
  if (identical(arquivo, "monit_serie_unica-original.webp")) return(shiny::tagList(
    monitoramento_recorte_referencia(0, 970, descricao),
    monitoramento_recorte_referencia(1790, 2048, "Erros comuns e cuidados na série única")))
  shiny::tags$img(src = arquivo, alt = descricao, style = "width:100%;height:auto;object-fit:contain")
}

# Primeiro painel da referência: apresentado ao lado dos esquemas da série única.
# O enquadramento usa a imagem original, sem modificar o arquivo nem redesenhar seus elementos.
monitoramento_hierarquia_espacial_ui <- function(reduzir = FALSE) {
  shiny::tagList(
  shiny::tags$svg(
    class = "mon-hierarquia-espacial",
    xmlns = "http://www.w3.org/2000/svg", viewBox = "40 130 730 425",
    role = "img", `aria-label` = "Série única: hierarquia no espaço, com P1 em roxo e subamostras em verde-água",
    style = if (reduzir) "display:block;width:80%;height:auto;margin-inline:auto;" else "display:block;width:100%;height:auto;",
    shiny::tags$image(href = "monit_serie_unica-original.webp",
      x = "0", y = "0", width = "1665", height = "2048"),
    shiny::tags$rect(x = "326", y = "351", width = "66", height = "40",
      rx = "20", fill = "#EFE7F7", stroke = "#7652A3", `stroke-width` = "2"),
    shiny::tags$text(x = "359", y = "378", `text-anchor` = "middle",
      `font-family` = "Arial, sans-serif", `font-size` = "17", `font-weight` = "700",
      fill = "#7652A3", "P1")
  ),
  shiny::tags$ul(class = "mon-hierarquia-legenda",
    style = "width:100%;margin:8px 0 0;padding:0;list-style:none;background:white;font-size:13px;line-height:1.4;",
    shiny::tags$li(style = "display:flex;align-items:baseline;gap:7px;margin-bottom:5px;", shiny::tags$span(`aria-hidden` = "true", style = "display:inline-block;flex:0 0 11px;width:11px;height:11px;border-radius:3px;background:#123F60;"), shiny::span(shiny::strong(style = "color:#123F60", "Local: "), "a região onde o ponto está. Com um ponto só, a região não tem réplica: a conclusão vale para o ponto, não para a região.")),
    shiny::tags$li(style = "display:flex;align-items:baseline;gap:7px;margin-bottom:5px;", shiny::tags$span(`aria-hidden` = "true", style = "display:inline-block;flex:0 0 11px;width:11px;height:11px;border-radius:3px;background:#7652A3;"), shiny::span(shiny::strong(style = "color:#7652A3", "Sítio (ponto fixo): "), "é sempre o mesmo, com o código repetido em todas as linhas. É o objeto que a série descreve, e não uma nova réplica a cada data.")),
    shiny::tags$li(style = "display:flex;align-items:baseline;gap:7px;margin-bottom:5px;", shiny::tags$span(`aria-hidden` = "true", style = "display:inline-block;flex:0 0 11px;width:11px;height:11px;border-radius:3px;background:#60B6B9;"), shiny::span(shiny::strong(style = "color:#60B6B9", "Subamostra: "), "garrafas, arrastos ou despescas da mesma coleta. Não aumenta o número de pontos independentes.")),
    shiny::tags$li(style = "display:flex;align-items:baseline;gap:7px;margin-bottom:5px;", shiny::tags$span(`aria-hidden` = "true", style = "display:inline-block;flex:0 0 11px;width:11px;height:11px;border-radius:3px;background:#EC9C35;"), shiny::span(shiny::strong(style = "color:#EC9C35", "Campanha: "), "repetição no tempo. Campanhas vizinhas podem se parecer (autocorrelação): 60 campanhas não equivalem a 60 réplicas independentes."))
  )
  )
}

monitoramento_erros_comuns_ui <- function() {
  shiny::div(class = "mon-erros-comuns",
    style = "margin-top:12px;padding:12px 14px;background:#FFF2E9;border:1px solid #FF714D;border-radius:10px;color:#0F3B5F;font-size:13px;line-height:1.4;",
    shiny::h5(style = "margin:0 0 8px;color:#F16D48;font-size:16px;font-weight:700;", "Erros comuns na série única"),
    shiny::tags$ol(style = "margin:0;padding-left:20px;",
      shiny::tags$li(shiny::strong("Contar cada mês como réplica independente: "), "com autocorrelação, 60 medidas valem bem menos que 60 réplicas."),
      shiny::tags$li(shiny::strong("Somar subamostras ao n: "), "as coletas do mesmo dia não são réplicas independentes do ponto (Hurlbert, 1984)."),
      shiny::tags$li(shiny::strong("Generalizar para a região: "), "um ponto fixo descreve a si mesmo; a região precisa de vários pontos."),
      shiny::tags$li(shiny::strong("Série curta demais: "), "com poucos ciclos completos, o ciclo se confunde com a tendência."),
      shiny::tags$li(shiny::strong("Mudar o método no meio da série: "), "troca de petrecho, equipe ou calendário pode criar uma falsa tendência; registre a mudança.")
    )
  )
}

# Painel didático próprio das outras duas variantes, sem alterar o plano de coleta.
monitoramento_painel_espacial_ui <- function(tipo) {
  paralelas <- identical(tipo, "paralelas")
  arquivo <- if (paralelas) "monit_series_paralelas-original.webp" else "monit_covariavel-original.webp"
  largura <- if (paralelas) 1632 else 1600
  itens <- list(
    c("Local: ", if (paralelas) "a região estudada. A replicação espacial depende da seleção e da independência dos pontos." else "a região estudada. Com um ponto, a associação observada vale para esse ponto.", "#123F60"),
    c("Sítio (ponto fixo): ", if (paralelas) "cada ponto tem sua própria série; pontos próximos podem ser dependentes." else "um ou vários pontos onde Y e as covariáveis são acompanhados. A figura ilustra um ponto.", "#7652A3"),
    c("Subamostra: ", "observações dentro de ponto e campanha; não aumentam o número de pontos independentes.", "#60B6B9")
  )
  if (!paralelas) itens <- c(itens, list(c("Covariável X: ", "variável explicativa medida na escala declarada: por observação, por ponto e campanha ou comum à campanha. Não é réplica.", "#5B8FB9")))
  itens <- c(itens, list(c("Campanha: ", if (paralelas) "mesma ocasião para os pontos. Campanhas vizinhas podem apresentar autocorrelação e não multiplicam a replicação espacial." else "ocasião que vincula X e Y no calendário. Uma defasagem relaciona Y com X de campanhas anteriores.", "#EC9C35")))
  erros <- if (paralelas) c(
    "Multiplicar pontos por meses para obter o n: registros não equivalem a réplicas espaciais independentes.",
    "Chamar pontos vizinhos de réplicas da região: avalie a distribuição e a dependência espacial.",
    "Usar calendários diferentes entre pontos: fases distintas do ciclo podem criar diferenças aparentes.",
    "Ler sincronia como confirmação independente: pontos próximos podem responder juntos ao mesmo processo.",
    "Trocar ou perder pontos sem registrar: a composição da série muda; preserve códigos e motivos."
  ) else c(
    "Correlacionar séries brutas: tendência e sazonalidade compartilhadas podem produzir correlação espúria.",
    "Procurar a melhor defasagem entre muitas: defina defasagens plausíveis antes de examinar os resultados.",
    "Contar cada mês como réplica independente: a autocorrelação afeta a incerteza da análise.",
    "Usar X de outro lugar sem declarar: registre fonte, escala, data e distância.",
    "Ler associação como causa: associação e defasagem não demonstram causalidade."
  )
  shiny::tagList(
    shiny::tags$svg(class = "mon-hierarquia-espacial", xmlns = "http://www.w3.org/2000/svg",
      viewBox = if (paralelas) "40 125 710 390" else "40 125 700 415",
      role = "img", `aria-label` = "A hierarquia no espaço",
      style = "display:block;width:100%;height:auto;",
      shiny::tags$image(href = arquivo, x = "0", y = "0", width = largura, height = "2048"),
      lapply(seq_len(if (paralelas) 4L else 1L), function(i) {
        x <- if (paralelas) c(72, 186, 301, 415)[i] else 207
        y <- if (paralelas) 344 else 333
        shiny::tagList(
          shiny::tags$rect(x = x, y = y, width = 64, height = 40, rx = 20,
            fill = "#EFE7F7", stroke = "#7652A3", `stroke-width` = 2),
          shiny::tags$text(x = x + 32, y = y + 27, `text-anchor` = "middle",
            `font-family` = "Arial, sans-serif", `font-size` = 17,
            `font-weight` = 700, fill = "#7652A3", paste0("P", i))
        )
      })),
    shiny::tags$ul(class = "mon-hierarquia-legenda", style = "list-style:none;padding:0;margin:5px 0 0;width:100%;",
      lapply(itens, function(item) shiny::tags$li(style = "display:flex;align-items:baseline;gap:7px;",
        shiny::tags$span(`aria-hidden` = "true", style = paste0("flex:0 0 11px;width:11px;height:11px;border-radius:3px;background:", item[3], ";")),
        shiny::span(shiny::strong(style = paste0("color:", item[3]), item[1]), item[2])))),
    shiny::div(class = "mon-erros-comuns", style = "background:#FFF2E9;border:1px solid #FF714D;border-radius:10px;color:#0F3B5F;",
      shiny::h5(style = "color:#F16D48;font-weight:700;", if (paralelas) "Erros comuns nas séries paralelas" else "Erros comuns na série com covariável"),
      shiny::tags$ol(style = "margin:0;padding-left:20px;", lapply(erros, shiny::tags$li)))
  )
}

# Catálogo didático; não aplica valores ilustrativos ao plano.
variantes_monitoramento <- function() list(
  unica = list(rotulo = "Série única", arquivo = "monit_serie_unica", exemplo = "exemplo_curral",
    pergunta = "Existe tendência? Há sazonalidade? Como a resposta varia?",
    analises = "STL, regressão temporal, GAM sazonal ou ARIMA conforme os dados. Mann–Kendall e Sen exigem atenção à sazonalidade e à autocorrelação."),
  paralelas = list(rotulo = "Séries paralelas", arquivo = "monit_series_paralelas", exemplo = "exemplo_caete",
    pergunta = "Os pontos apresentam tendências e ciclos semelhantes? Existe sincronia?",
    analises = "Modelos por estação, GLS, GAM/GAMM ou modelos hierárquicos. Efeito aleatório para estação depende da pergunta, do número de estações e da população de interesse. Sincronia exige avaliar tendência, sazonalidade e dependência."),
  covariavel = list(rotulo = "Série com covariável", arquivo = "monit_covariavel", exemplo = "exemplo_camarao",
    pergunta = "Como X se associa a Y? A associação é contemporânea ou defasada?",
    analises = "Regressão com erros correlacionados, defasagens, ARIMAX/SARIMAX ou GAM/GAMM. CCF é exploratória: retirar apenas a tendência pode ser insuficiente. Associação e defasagem não demonstram causalidade."))

# Campanhas identificam ocasiões; registros preservam observações originais.
calendario_monitoramento <- function(inicio, fim, frequencia, dia = 1L) {
  if (fim < inicio) stop("O fim deve ser posterior ou igual ao início.", call. = FALSE)
  if (frequencia == "cada15") return(seq(inicio, fim, by = "15 days"))
  if (!frequencia %in% c("mensal", "quinzenal")) return(datas_da_serie(inicio, fim, frequencia))
  meses <- seq(primeiro_do_mes(inicio), primeiro_do_mes(fim), by = "month")
  dias <- if (frequencia == "quinzenal") c(1L, 16L) else as.integer(dia)
  datas <- as.Date(character())
  for (mes in format(meses, "%Y-%m")) {
    base <- as.Date(paste0(mes, "-01"))
    ultimo <- as.integer(format(seq(base, by = "month", length.out = 2)[2] - 1, "%d"))
    datas <- c(datas, base + pmin(dias, ultimo) - 1L)
  }
  sort(unique(datas[datas >= inicio & datas <= fim]))
}

# Linhas com separador explícito; erros são apresentados antes da exportação.
linhas_monitoramento <- function(texto, colunas) {
  linhas <- trimws(strsplit(texto %||% "", "\n", fixed = TRUE)[[1]])
  linhas <- linhas[nzchar(linhas)]
  if (!length(linhas)) return(NULL)
  partes <- strsplit(paste0(linhas, "|__fim__"), "|", fixed = TRUE)
  partes <- lapply(partes, function(x) trimws(head(x, -1L)))
  if (any(lengths(partes) != length(colunas))) stop(paste("Use", length(colunas), "campos separados por | em cada linha."), call. = FALSE)
  out <- as.data.frame(do.call(rbind, partes), stringsAsFactors = FALSE)
  names(out) <- colunas
  out
}

campanhas_monitoramento <- function(cfg) {
  ids <- cfg$ponto_ids %||% sprintf("P%02d", seq_along(cfg$locais))
  tab <- expand.grid(ponto_id = ids, campanha_id = sprintf("C%03d", seq_along(cfg$datas)), stringsAsFactors = FALSE)
  tab$data_prevista <- rep(format(cfg$datas), each = length(ids))
  tab$janela_fim <- format(as.Date(tab$data_prevista) + (cfg$janela_dias %||% 0L))
  tab$quantidade <- cfg$observacoes %||% 1L
  individuais <- cfg$campanhas_individuais
  if (!is.null(individuais)) {
    chave <- paste(tab$ponto_id, tab$campanha_id)
    outra <- paste(individuais$ponto_id, individuais$campanha_id)
    if (anyDuplicated(outra) || any(!outra %in% chave)) stop("Confira códigos de ponto e campanha; não repita combinações.", call. = FALSE)
    ix <- match(outra, chave)
    datas <- suppressWarnings(as.Date(individuais$data_prevista, format = "%Y-%m-%d"))
    qtd <- suppressWarnings(as.numeric(individuais$quantidade))
    if (anyNA(datas) || anyNA(qtd) || any(!is.finite(qtd) | qtd < 0 | qtd > 10000 | qtd != floor(qtd))) stop("Use datas válidas e quantidades inteiras de 0 a 10000.", call. = FALSE)
    if (any(datas < as.Date(tab$data_prevista[ix]) | datas > as.Date(tab$janela_fim[ix]))) stop("As datas por ponto devem estar dentro da janela da campanha.", call. = FALSE)
    tab$data_prevista[ix] <- format(datas)
    tab$quantidade[ix] <- as.integer(qtd)
  }
  tab
}
contagem_monitoramento <- function(cfg) c(pontos = length(cfg$locais), ocasioes = length(cfg$datas),
  observacoes = cfg$observacoes %||% 1L, registros = sum(campanhas_monitoramento(cfg)$quantidade))

covariaveis_monitoramento <- function(cfg) {
  cadastro <- cfg$covariaveis_cadastro
  if (!isTRUE(cfg$tem_covariaveis) && !identical(cfg$variante, "covariavel")) return(NULL)
  if (is.null(cadastro)) return(NULL)
  out <- list()
  for (i in seq_len(nrow(cadastro))) {
    cv <- cadastro[i, ]
    if (!cv$escala %in% c("observacao", "ponto_campanha", "campanha", "outra")) stop("Escala de covariável: observacao, ponto_campanha, campanha ou outra.", call. = FALSE)
    chaves <- campanhas_monitoramento(cfg)
    if (cv$escala == "observacao") {
      chaves <- chaves[rep(seq_len(nrow(chaves)), chaves$quantidade), , drop = FALSE]
      chaves$observacao_id <- as.integer(unlist(lapply(campanhas_monitoramento(cfg)$quantidade, seq_len)))
      chaves <- chaves[c("ponto_id", "campanha_id", "observacao_id")]
    } else if (cv$escala == "campanha") chaves <- unique(chaves["campanha_id"])
    else if (cv$escala == "outra") chaves <- data.frame(registro_id = character(), chave_externa = character())
    else chaves <- chaves[c("ponto_id", "campanha_id")]
    chaves[[paste0("cov_", limpar_nome(cv$nome), if (nzchar(cv$unidade)) paste0("_", limpar_nome(cv$unidade)) else "")]] <- rep(NA_real_, nrow(chaves))
    chaves$data_fonte <- rep("", nrow(chaves))
    out[[paste0("cov_", i)]] <- chaves
  }
  out
}

tabela_plano_monitoramento <- function(cfg) {
  campanhas <- campanhas_monitoramento(cfg)
  tab <- montar_tabela(cfg$datas, cfg$locais, cfg$hora, cfg$medidas$coluna,
    cfg$esforco_col, cfg$indices$coluna, TRUE, cfg$responsavel)
  tab <- tab[rep(seq_len(nrow(tab)), campanhas$quantidade), , drop = FALSE]
  cp <- campanhas[rep(seq_len(nrow(campanhas)), campanhas$quantidade), , drop = FALSE]
  tab$sistema <- rep(cfg$sistema %||% "", nrow(tab))
  tab$ponto_id <- cp$ponto_id
  tab$campanha_id <- cp$campanha_id
  tab$data <- cp$data_prevista
  tab$data_prevista <- cp$data_prevista
  tab$janela_fim <- cp$janela_fim
  tab$observacao_id <- as.integer(unlist(lapply(campanhas$quantidade, seq_len)))
  tab$status_coleta <- rep("prevista", nrow(tab))
  tab$motivo_ausencia <- rep("", nrow(tab))
  # Compatibilidade para planos anteriores, sem cadastro de escalas.
  if (is.null(cfg$covariaveis_cadastro) && identical(cfg$variante, "covariavel") && nzchar(trimws(cfg$covariaveis %||% ""))) {
    nomes <- trimws(strsplit(cfg$covariaveis, "\n", fixed = TRUE)[[1]])
    nomes <- paste0("cov_", limpar_nome(nomes[nzchar(nomes)]))
    if (anyDuplicated(nomes) || any(nomes %in% names(tab))) stop("Use nomes distintos para as covariáveis.", call. = FALSE)
    for (nome in nomes) tab[[nome]] <- rep(NA_real_, nrow(tab))
  }
  attr(tab, "vinculadas") <- c(list(campanhas = campanhas), covariaveis_monitoramento(cfg))
  rownames(tab) <- NULL
  tab
}

# Delineamento observacional Monitoramento (série temporal): poucos locais
# medidos muitas vezes ao longo do tempo (desembarque, chuva, temperatura em
# estação fixa, maré). A tela entrega um protótipo de tabela tidy em Excel
# (abas dados e metadados, com fórmulas prontas nos índices) para o pesquisador
# preencher em campo e ajustar depois; a sub-aba Tabela mostra a tabela
# completa, paginada pelo DT. As seis abas seguem o transversal comparativo,
# com conteúdo próprio para séries temporais; o
# módulo autossuficiente: não lê nem grava na ficha de planejamento.
# Único módulo do app que usa openxlsx (fórmulas e cor de célula) e
# shinyWidgets (seletor de mês/ano); o restante segue com writexl e shiny.

# ---- Funções puras (testáveis fora do Shiny) --------------------------------

# Limpa um nome para virar coluna da tabela: minúsculas, sem acentos nem espaços.
limpar_nome <- function(texto) {
  # Troca letras acentuadas pela base ASCII (ç vira c, ã vira a).
  sem_acento <- iconv(texto, from = "UTF-8", to = "ASCII//TRANSLIT")
  # Se a conversão falhar num caractere estranho, segue com o texto original.
  sem_acento[is.na(sem_acento)] <- texto[is.na(sem_acento)]
  # Tudo que não for letra ou número vira um sublinhado (espaços e sinais inclusos).
  limpo <- gsub("[^a-z0-9]+", "_", tolower(trimws(sem_acento)))
  # Junta sublinhados repetidos e tira os que sobrarem nas pontas.
  limpo <- gsub("_+", "_", limpo)
  gsub("^_|_$", "", limpo)
}

# Nome sugerido quando o campo fica vazio; um nome próprio substitui a sugestão.
nome_coluna_monitoramento <- function(nome, unidade, coluna = "") {
  texto <- if (nzchar(trimws(coluna))) coluna else paste(nome, unidade)
  limpo <- limpar_nome(texto)
  if (grepl("^[0-9]", limpo)) limpo <- paste0("v_", limpo)
  limpo
}

# Primeiro dia do mês de uma data, base das sequências mensais e quinzenais.
primeiro_do_mes <- function(d) {
  # Recompõe a data só com ano e mês, fixando o dia 1.
  as.Date(format(d, "%Y-%m-01"))
}

# Todas as datas da série entre início e fim, conforme a frequência escolhida.
datas_da_serie <- function(inicio, fim, frequencia) {
  # Se as pontas vierem trocadas, fecha o período na data de início (orientar não é bloquear).
  if (fim < inicio) fim <- inicio
  # Mensal e quinzenal andam por mês fechado, então as pontas caem no dia 1.
  ini <- if (frequencia %in% c("mensal", "quinzenal")) primeiro_do_mes(inicio) else inicio
  fim_ref <- if (frequencia %in% c("mensal", "quinzenal")) primeiro_do_mes(fim) else fim
  # O switch despacha a frequência; não há if/else aninhado.
  switch(frequencia,
    # Diária: uma data por dia, do início ao fim.
    diaria = seq(ini, fim_ref, by = "1 day"),
    # Semanal: o seq() de semanas preserva o dia da semana da data de início.
    semanal = seq(ini, fim_ref, by = "1 week"),
    cada15 = seq(ini, fim_ref, by = "15 days"),
    # Mensal: sempre o primeiro dia de cada mês do período.
    mensal = seq(ini, fim_ref, by = "1 month"),
    quinzenal = {
      # Um seq() mensal gera os dias 1; somando 15 dias temos os dias 16.
      meses <- seq(ini, fim_ref, by = "1 month")
      # Junta as duas quinzenas e ordena o calendário.
      candidatas <- sort(c(meses, meses + 15))
      # Mantém só as datas dentro do período, comparando mês com mês.
      candidatas[candidatas >= ini & primeiro_do_mes(candidatas) <= primeiro_do_mes(fim)]
    },
    stop("Frequência desconhecida.", call. = FALSE)
  )
}

# Reúne as definições da aba 1 numa configuração única, já com nomes de coluna.
montar_config <- function(inicio, fim, frequencia, horario, hora_real,
                          locais_raw, tem_esforco, unidade_esforco,
                          medidas_raw, indices_marcados,
                          data_real = FALSE, responsavel = FALSE) {
  # O calendário vem da função pura de datas.
  datas <- datas_da_serie(inicio, fim, frequencia)
  # Locais sem nome digitado ganham um rótulo numerado, para a tabela nunca ficar sem coluna.
  locais <- trimws(locais_raw)
  locais <- ifelse(nzchar(locais), locais, sprintf("local_%d", seq_along(locais)))
  # Só entram as medidas com nome preenchido; linha vazia é ignorada, sem erro.
  medidas <- medidas_raw[nzchar(trimws(medidas_raw$nome)), , drop = FALSE]
  # A coluna da medida junta nome e unidade já limpos (captura + kg vira captura_kg).
  medidas$coluna <- vapply(seq_len(nrow(medidas)), function(i) {
    nome_coluna_monitoramento(medidas$nome[i], medidas$unidade[i],
      if ("nome_coluna" %in% names(medidas)) medidas$nome_coluna[i] else "")
  }, character(1))
  # A unidade limpa do esforço serve ao nome da coluna e ao sufixo dos índices.
  uni <- limpar_nome(unidade_esforco)
  # Sem unidade digitada, a coluna fica só "esforco".
  esforco_col <- if (tem_esforco) paste0("esforco_", if (nzchar(uni)) uni else "esforco") else NULL
  # O sufixo do índice repete a unidade do esforço (captura_kg_por_viagens).
  sufixo <- if (nzchar(uni)) uni else "esforco"
  # Marcados e com nome: só essas linhas de medida viram índice.
  marcar <- indices_marcados & nzchar(trimws(medidas_raw$nome))
  # As colunas das medidas marcadas, na ordem em que aparecem na tabela.
  colunas_marcadas <- medidas$coluna[match(which(marcar), which(nzchar(trimws(medidas_raw$nome))))]
  # Uma linha por índice: coluna nova, colunas de origem e a marca de CPUE.
  # Sem esforço ou sem índice marcado, a tabela nasce vazia, já com as quatro
  # colunas (montar um data.frame com colunas de tamanho zero e uma de tamanho
  # um quebra com "arguments imply differing number of rows").
  if (tem_esforco && length(colunas_marcadas) > 0) {
    indices <- data.frame(
      coluna = paste0(colunas_marcadas, "_por_", sufixo),
      coluna_medida = colunas_marcadas,
      coluna_esforco = esforco_col,
      cpue = grepl("^captura", limpar_nome(medidas_raw$nome[which(marcar)])),
      stringsAsFactors = FALSE
    )
  } else {
    indices <- data.frame(
      coluna = character(0), coluna_medida = character(0),
      coluna_esforco = character(0), cpue = logical(0),
      stringsAsFactors = FALSE
    )
  }
  # Rótulo por extenso da frequência, usado nos metadados e na tela.
  rotulo_freq <- c(diaria = "Diária", semanal = "Semanal", quinzenal = "Duas vezes por mês (dias 1 e 16)", mensal = "Mensal", cada15 = "A cada 15 dias")[[frequencia]]
  nomes <- c("data", "local", "hora", "data_real", "responsavel", "observacao", "observacao_id", "status_coleta", "sistema", "ponto_id", "campanha_id", "data_prevista", "janela_fim", "motivo_ausencia",
    medidas$coluna, esforco_col, indices$coluna)
  if (any(!nzchar(medidas$coluna))) stop("Informe um nome de coluna com letras ou números.", call. = FALSE)
  if (anyDuplicated(nomes)) stop("Use nomes de coluna diferentes entre si e dos campos data, local, hora, data_real, responsavel e observacao.", call. = FALSE)
  # A configuração sai numa lista única, pronta para a tabela, o Excel e os metadados.
  list(
    datas = datas, locais = locais, hora = hora_real, horario = horario,
    frequencia = frequencia, frequencia_rotulo = rotulo_freq,
    medidas = medidas, tem_esforco = tem_esforco, unidade_esforco = unidade_esforco,
    esforco_col = esforco_col, indices = indices,
    data_real = data_real, responsavel = responsavel
  )
}

# Monta a tabela tidy da série: uma linha por data e local, na ordem data → local.
montar_tabela <- function(datas, locais, hora, colunas_medidas, coluna_esforco, colunas_indices,
                         data_real = FALSE, responsavel = FALSE) {
  # A coluna de datas repete cada data uma vez por local (a data anda devagar).
  # A coluna de locais percorre todos os locais dentro de cada data.
  tab <- data.frame(
    data = format(rep(datas, each = length(locais)), "%Y-%m-%d"),
    local = rep(locais, times = length(datas)),
    stringsAsFactors = FALSE
  )
  # A coluna de hora só existe quando o pesquisador pede registrar a hora real.
  if (hora) tab$hora <- ""
  if (data_real) tab$data_real <- ""
  if (responsavel) tab$responsavel <- ""
  # Cada medida vira uma coluna numérica vazia, pronta para o campo.
  for (cm in colunas_medidas) tab[[cm]] <- NA_real_
  # A coluna de esforço só existe quando o registro de esforço está ligado.
  if (!is.null(coluna_esforco)) tab[[coluna_esforco]] <- NA_real_
  # As colunas de índice nascem vazias; no Excel recebem a fórmula pronta.
  for (ci in colunas_indices) tab[[ci]] <- NA_real_
  # A coluna de observação sempre existe: é o caderno de ocorrências da série.
  tab$observacao <- ""
  tab
}

# Monta a aba metadados do Excel: duas colunas, campo e valor, com tudo da aba 1.
montar_metadados <- function(cfg) {
  # Cada linha dos metadados é um par campo e valor.
  linha <- function(campo, valor) data.frame(campo = campo, valor = valor, stringsAsFactors = FALSE)
  # O período vai com as datas reais do calendário gerado.
  met <- rbind(
    linha("delineamento", "Monitoramento (série temporal)"),
    linha("período", paste(format(min(cfg$datas)), "a", format(max(cfg$datas)))),
    linha("frequência", cfg$frequencia_rotulo),
    linha("horário da coleta", if (nzchar(trimws(cfg$horario))) cfg$horario else "não definido"),
    linha("registra hora real de cada coleta", if (cfg$hora) "sim" else "não"),
    linha("locais", paste(cfg$locais, collapse = ", ")),
    linha("coordenadas", ""),
    linha("registra esforço", if (cfg$tem_esforco) "sim" else "não")
  )
  met <- rbind(met,
    linha("inclui data efetiva", if (isTRUE(cfg$data_real)) "sim" else "não"),
    linha("inclui responsável", if (isTRUE(cfg$responsavel)) "sim" else "não"))
  # A unidade do esforço só aparece quando o esforço está ligado.
  if (cfg$tem_esforco) met <- rbind(met, linha("unidade do esforço", cfg$unidade_esforco))
  # Uma linha por medida, com sua unidade.
  for (i in seq_len(nrow(cfg$medidas))) {
    met <- rbind(met, linha(paste0("medida: ", cfg$medidas$nome[i]),
                            if (nzchar(trimws(cfg$medidas$unidade[i]))) cfg$medidas$unidade[i] else "sem unidade"),
      linha(paste0("coluna: ", cfg$medidas$nome[i]), cfg$medidas$coluna[i]))
  }
  # Uma linha por índice, com a fórmula descrita em palavras.
  for (i in seq_len(nrow(cfg$indices))) {
    descricao <- paste0(cfg$indices$coluna_medida[i], " dividido por ", cfg$indices$coluna_esforco[i],
                        if (cfg$indices$cpue[i]) " (CPUE)" else "")
    met <- rbind(met, linha(paste0("índice: ", cfg$indices$coluna[i]), descricao))
  }
  # Protocolo e responsável ficam vazios, para o pesquisador completar.
  met <- rbind(met, linha("protocolo", ""), linha("responsável", ""),
    linha("zero e ausência", "Zero observado é válido; medida não obtida fica vazia. Preserve local e data e registre o motivo em observacao."),
    linha("alcance", "Mudanças estão associadas aos locais e ao período acompanhados; a série, por si só, não identifica suas causas."))
  for (nome in names(contagem_monitoramento(cfg))) met <- rbind(met, linha(nome, as.character(contagem_monitoramento(cfg)[[nome]])))
  for (campo in c("variante", "sistema", "selecao", "procedimento", "observacoes", "agregacao", "falhas", "covariaveis", "fontes_covariaveis")) {
    if (!is.null(cfg[[campo]])) met <- rbind(met, linha(campo, as.character(cfg[[campo]])))
  }
  for (campo in c("pergunta", "finalidades", "alcance", "tipo_medida", "tipo_observacao", "descricao_observacao", "obtencao", "padronizacao", "janela_dias", "metodologia_editada")) if (!is.null(cfg[[campo]])) met <- rbind(met, linha(campo, as.character(cfg[[campo]])))
  met <- rbind(met, linha("hierarquia", "Sistema → pontos → campanhas → observações"),
    linha("chave dos dados", "ponto_id + campanha_id + observacao_id"),
    linha("data", "Alias legado de data_prevista; data_real é efetiva e começa vazia"),
    linha("local", "Nome do ponto; ponto_id é seu código estável"),
    linha("campanhas", "Uma linha por ponto e campanha, inclusive quantidade prevista zero"),
    linha("status_coleta", "prevista; realizada; não realizada; registro ausente. Ausência não é zero; registre motivo_ausencia"),
    linha("resumo para análise", "Regra documentada, não calculada; originais preservados"))
  if (!is.null(cfg$covariaveis_cadastro)) for (i in seq_len(nrow(cfg$covariaveis_cadastro))) met <- rbind(met, linha(paste0("cov_", i), paste(paste(names(cfg$covariaveis_cadastro), cfg$covariaveis_cadastro[i, ], sep = ": "), collapse = "; ")))
  for (i in seq_along(cfg$locais)) met <- rbind(met, linha((cfg$ponto_ids %||% sprintf("P%02d", seq_along(cfg$locais)))[i], cfg$locais[i]))
  met
}

# Escreve o Excel com as abas dados e metadados; os índices levam fórmula pronta.
escrever_excel <- function(caminho, tab, metadados, indices) {
  # O arquivo nasce de uma pasta de trabalho do openxlsx.
  wb <- openxlsx::createWorkbook()
  # A aba dados recebe a tabela tidy como está.
  openxlsx::addWorksheet(wb, "dados")
  openxlsx::writeData(wb, "dados", tab)
  # A cor suave marca as colunas que não se digita (têm fórmula).
  estilo_indice <- openxlsx::createStyle(fgFill = "#E4F0EF")
  # Cada índice vira uma coluna de fórmulas medida ÷ esforço, linha a linha.
  for (i in if (nrow(tab)) seq_len(nrow(indices)) else integer()) {
    # As posições das três colunas na tabela viram letras de planilha.
    col_indice <- which(names(tab) == indices$coluna[i])
    col_medida <- which(names(tab) == indices$coluna_medida[i])
    col_esforco <- which(names(tab) == indices$coluna_esforco[i])
    lm <- openxlsx::int2col(col_medida)
    le <- openxlsx::int2col(col_esforco)
    # As linhas da fórmula começam na 2, porque a linha 1 é o cabeçalho.
    linhas <- seq_len(nrow(tab)) + 1
    # A fórmula retorna vazio quando falta a medida, falta o esforço ou o esforço é zero.
    formulas <- sprintf('=IF(OR(%s%d="",%s%d="",%s%d=0),"",%s%d/%s%d)',
                        lm, linhas, le, linhas, le, linhas, lm, linhas, le, linhas)
    # Escreve a coluna inteira de uma vez, a partir da segunda linha.
    openxlsx::writeFormula(wb, "dados", x = formulas, startCol = col_indice, startRow = 2)
    # Pinta a coluna do índice, cabeçalho incluso, com a cor de não digitar.
    openxlsx::addStyle(wb, "dados", style = estilo_indice,
                       rows = seq_len(nrow(tab) + 1), cols = col_indice, gridExpand = TRUE)
  }
  # A aba metadados recebe o quadro campo e valor.
  openxlsx::addWorksheet(wb, "metadados")
  openxlsx::writeData(wb, "metadados", metadados)
  # Grava o arquivo no caminho pedido pelo download.
  for (nome in names(attr(tab, "vinculadas"))) {
    openxlsx::addWorksheet(wb, nome)
    openxlsx::writeData(wb, nome, attr(tab, "vinculadas")[[nome]])
  }
  openxlsx::saveWorkbook(wb, caminho, overwrite = TRUE)
}

# Rótulos em português da paginação do DT, no mesmo texto do preparo; ficam
# aqui para o módulo continuar testável sem puxar o exportador inteiro.
idioma_tabela_monitoramento <- function() {
  list(
    search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
    zeroRecords = "Nenhuma ocorrência encontrada", emptyTable = "Nenhum dado disponível",
    infoEmpty = "0 linhas", info = "Mostrando _START_ a _END_ de _TOTAL_ linhas",
    infoFiltered = "(consulta sobre _MAX_ linhas)",
    paginate = list(first = "Primeira", previous = "Anterior",
                    "next" = "Próxima", last = "Última")
  )
}

# Infográfico do plano, sem inventar respostas ou trajetórias observadas.
# Mostramos apenas cinco datas no esquema; a quadrícula contém todo o calendário.
desenhar_plano_monitoramento <- function(cfg) {
  n <- length(cfg$datas)
  pos <- unique(as.integer(round(seq(1, n, length.out = min(n, 5L)))))
  xs <- seq(4.8, 14.6, length.out = length(pos))
  ys <- 4.8 + rev(seq_along(cfg$locais) - 1) * 1.25
  topo <- max(ys) + 1.15
  quebra <- function(x, largura = 27) paste(strwrap(x, width = largura), collapse = "\n")
  p <- ggplot2::ggplot()
  texto <- function(x, y, label, size = 3.3, bold = FALSE, colour = "#0F3B5F") {
    p <<- p + ggplot2::annotate("text", x = x, y = y, label = label,
      size = size, fontface = if (bold) "bold" else "plain", colour = colour, lineheight = 1.1)
  }
  caixa <- function(xmin, xmax, ymin, ymax, fill) {
    p <<- p + ggplot2::annotate("rect", xmin = xmin, xmax = xmax,
      ymin = ymin, ymax = ymax, fill = fill, colour = NA)
  }
  texto(1.6, topo, "PONTOS MONITORADOS", bold = TRUE)
  for (j in seq_along(pos)) {
    caixa(xs[j] - 0.9, xs[j] + 0.9, topo - 0.4, topo + 0.4, "#CBDCE9")
    texto(xs[j], topo + 0.12, format(cfg$datas[pos[j]], "%d/%m/%Y"), size = 3.0, bold = TRUE)
    texto(xs[j], topo - 0.2, sprintf("C%03d", pos[j]), size = 2.8)
  }
  for (i in seq_along(cfg$locais)) {
    y <- ys[i]
    caixa(0, 16, y - 0.5, y + 0.5, if (i %% 2) "#F1F7F8" else "#FAFCFC")
    texto(1.6, y + 0.12, quebra(cfg$locais[i], 20), size = 3.4, bold = TRUE)
    texto(1.6, y - 0.32, (cfg$ponto_ids %||% sprintf("P%02d", seq_along(cfg$locais)))[i], size = 2.8)
    if (length(xs) > 1) p <- p + ggplot2::annotate("segment", x = min(xs), xend = max(xs),
      y = y, yend = y, colour = "#62B6B7", linewidth = 0.8)
    for (j in seq_along(pos)) {
      p <- p + ggplot2::annotate("point", x = xs[j], y = y, size = 5,
        shape = 21, fill = "#2E7D8F", colour = "#0F3B5F")
      texto(xs[j], y - 0.32, "mesmo ponto", size = 2.7)
    }
  }
  texto(8, 3.8, "OBSERVAÇÕES EM CADA PONTO E CAMPANHA", bold = TRUE)
  fundos <- c("#CBDCE9", "#E6F3F1", "#FBEAD1")
  for (i in 1:3) caixa((i - 1) * 5.4, (i - 1) * 5.4 + 5.1, 1.6, 3.4, fundos[i])
  texto(2.55, 3.03, "1. Medir", bold = TRUE, size = 3.8)
  medidas <- paste(cfg$medidas$nome, ifelse(nzchar(cfg$medidas$unidade),
    paste0("(", cfg$medidas$unidade, ")"), ""))
  rotulo <- if (!length(medidas)) "Defina as respostas na aba Definições" else
    paste(utils::head(medidas, 3), collapse = "; ")
  if (length(medidas) > 3) rotulo <- paste0(rotulo, "; + ", length(medidas) - 3, " na ficha")
  texto(2.55, 2.25, quebra(rotulo), size = 3.0)
  texto(7.95, 3.03, "2. Registrar o esforço", bold = TRUE, size = 3.8)
  texto(7.95, 2.25, quebra(if (cfg$tem_esforco) paste("Esforço em", cfg$unidade_esforco,
    if (nrow(cfg$indices)) "· índice = medida / esforço" else "· mesma definição em toda a série") else
    "Esforço não informado no plano\nManter o protocolo de medição"), size = 3.0)
  texto(13.35, 3.03, "3. Preencher a ficha", bold = TRUE, size = 3.8)
  texto(13.35, 2.25, "1 linha por ponto × campanha × observação\nZero observado ≠ medida ausente\nPreservar códigos e motivo da ausência", size = 3.0)
  texto(8, 1.03, sprintf("%d pontos · %d campanhas · %d registros previstos",
    length(cfg$locais), n, unname(contagem_monitoramento(cfg)["registros"])), bold = TRUE, size = 3.9)
  texto(8, 0.46, sprintf("Frequência %s · %s a %s", tolower(cfg$frequencia_rotulo),
    format(min(cfg$datas), "%d/%m/%Y"), format(max(cfg$datas), "%d/%m/%Y")))
  p + ggplot2::coord_cartesian(xlim = c(-0.1, 16.2), ylim = c(0, topo + 0.55), expand = FALSE) +
    ggplot2::labs(title = "Monitoramento: acompanhar os mesmos pontos ao longo do tempo",
      subtitle = if (n > length(pos)) sprintf("Esquema com %d de %d datas. O calendário completo está nas tabelas de coleta.", length(pos), n) else
        "Cada ponto é uma visita prevista; as linhas ligam revisitas ao mesmo local.",
      caption = "Revisitas não criam novos locais amostrais. A dependência temporal deverá ser considerada na análise.\nO esquema não comprova independência espacial e a série, sozinha, não identifica causas das mudanças.") +
    tema_desenho_monitoramento()
}

tema_desenho_monitoramento <- function() {
  ggplot2::theme_void(base_size = 12) + ggplot2::theme(
    plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 15),
    plot.subtitle = ggplot2::element_text(size = 10, margin = ggplot2::margin(b = 12)),
    plot.caption = ggplot2::element_text(hjust = 0, size = 10, margin = ggplot2::margin(t = 12)),
    plot.background = ggplot2::element_rect(fill = "white", colour = NA),
    plot.margin = ggplot2::margin(12, 16, 12, 16))
}

# Uma célula por mês: a contagem usa todas as datas, inclusive meses parciais.
# Na vista anual mostramos os dias; por local mostramos o esforço em visitas.
desenhar_calendario_monitoramento <- function(cfg, ano, por_local = FALSE) {
  datas <- cfg$datas[format(cfg$datas, "%Y") == as.character(ano)]
  meses <- c("jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez")
  linhas <- if (por_local) cfg$locais else as.character(ano)
  grade <- expand.grid(mes = 1:12, linha = seq_along(linhas))
  contagens <- tabulate(as.integer(format(datas, "%m")), nbins = 12)
  grade$n <- contagens[grade$mes]
  grade$rotulo <- ifelse(grade$n == 0, "—", as.character(grade$n))
  p <- ggplot2::ggplot(grade, ggplot2::aes(x = mes, y = linha)) +
    ggplot2::geom_tile(ggplot2::aes(fill = n > 0), width = 0.94, height = 0.86) +
    ggplot2::scale_fill_manual(values = c("FALSE" = "#EEF2F3", "TRUE" = "#E6F3F1"), guide = "none")
  if (por_local) {
    p <- p + ggplot2::geom_text(ggplot2::aes(label = rotulo), colour = "#0F3B5F", size = 4)
  } else {
    # Os dias ocupam cinco fileiras dentro do mês, sem simular datas adicionais.
    pontos <- data.frame(mes = as.integer(format(datas, "%m")), dia = as.integer(format(datas, "%d")))
    pontos$x <- pontos$mes - 0.35 + ((pontos$dia - 1) %% 7) * 0.115
    pontos$y <- 0.72 + ((pontos$dia - 1) %/% 7) * 0.12
    p <- p + ggplot2::geom_point(data = pontos, ggplot2::aes(x = x, y = y),
      inherit.aes = FALSE, colour = "#2E7D8F", size = 2) +
      ggplot2::geom_text(ggplot2::aes(y = linha + 0.33,
        label = ifelse(n == 0, "—", paste(n, ifelse(n == 1, "visita", "visitas")))), colour = "#0F3B5F", size = 3)
  }
  p + ggplot2::scale_x_continuous(breaks = 1:12, labels = meses, position = "top") +
    ggplot2::scale_y_reverse(breaks = seq_along(linhas),
      labels = vapply(linhas, function(x) paste(strwrap(x, 22), collapse = "\n"), character(1))) +
    ggplot2::coord_cartesian(xlim = c(0.5, 12.5), ylim = c(0.5, length(linhas) + 0.5), expand = FALSE) +
    ggplot2::labs(title = if (por_local) paste("Visitas previstas por local ·", ano) else paste("Quadrícula de coletas ·", ano),
      subtitle = if (por_local) "Número na célula = visitas no mês. Todos os locais seguem o mesmo calendário." else
        "Cada ponto é um dia previsto de coleta em todos os locais; a contagem é por local.",
      caption = sprintf("%d datas por local · %d locais · %d registros neste ano. Traço = nenhuma visita prevista.\n%s",
        length(datas), length(cfg$locais), length(datas) * length(cfg$locais) * (cfg$observacoes %||% 1L),
        if (por_local) "Repetir a coleta no tempo não aumenta o número de locais amostrais." else
          "Posições dentro da célula: dias 1–7, 8–14, 15–21, 22–28 e 29–31, de cima para baixo.")) +
    tema_desenho_monitoramento() + ggplot2::theme(
      axis.text.x = ggplot2::element_text(colour = "#0F3B5F", size = 11),
      axis.text.y = ggplot2::element_text(colour = "#0F3B5F", size = 11))
}

# A minuta completa vai para o Word; a tela resume as mesmas definições.
conteudo_metodologia_monitoramento <- function(cfg) {
  campos <- c(pergunta = "Pergunta", sistema = "Sistema ou região", finalidades = "Finalidades", selecao = "Escolha dos pontos", alcance = "Alcance pretendido", tipo_medida = "Tipos de medida", descricao_observacao = "Unidade de registro", tipo_observacao = "Tipo de observação", obtencao = "Obtenção", procedimento = "Método e instrumento", padronizacao = "Padronização", agregacao = "Resumo para análise (regra documentada; não executada)", falhas = "Falhas e mudanças", covariaveis = "Covariáveis: nome, unidade, fonte, escala, correspondência e defasagem", fontes_covariaveis = "Detalhes das fontes")
  preenchidos <- vapply(names(campos), function(n) cfg[[n]] %||% "", character(1))
  preenchidos <- preenchidos[nzchar(trimws(preenchidos))]
  contagem <- contagem_monitoramento(cfg)
  texto <- c(
    paste0("Monitoramento observacional com ", length(cfg$locais), " pontos fixos (", paste(paste(cfg$ponto_ids %||% sprintf("P%02d", seq_along(cfg$locais)), cfg$locais), collapse = "; "), ")."),
    paste0(unname(campos[names(preenchidos)]), ": ", preenchidos, "."),
    sprintf("Calendário: %s a %s, frequência %s; %d campanhas; janela de %d dias após cada data. Datas efetivas serão preenchidas após a coleta.", format(min(cfg$datas)), format(max(cfg$datas)), cfg$frequencia_rotulo, length(cfg$datas), cfg$janela_dias %||% 0),
    sprintf("Quantidade padrão: %d observações por ponto e campanha; %d registros previstos, considerando exceções. Há %d combinações ponto–campanha. Esses totais não representam automaticamente unidades independentes.", cfg$observacoes %||% 1, contagem["registros"], nrow(campanhas_monitoramento(cfg))),
    if (nrow(cfg$medidas)) paste("Respostas:", paste(paste0(cfg$medidas$nome, " (", cfg$medidas$unidade, "; coluna ", cfg$medidas$coluna, ")"), collapse = "; ")),
    if (cfg$tem_esforco) paste("Esforço por observação registrado em", cfg$unidade_esforco, if (nrow(cfg$indices)) paste("; índices:", paste(cfg$indices$coluna, collapse = ", ")) else "") else "O plano atual não prevê uma coluna de esforço.",
    "Sistema → pontos → campanhas → observações. Os registros originais serão preservados. Zero observado, coleta não realizada e registro ausente serão distinguidos. A interpretação considerará dependência temporal e espacial; associação não demonstra causalidade.")
  if (nzchar(trimws(cfg$metodologia_editada %||% ""))) texto <- strsplit(cfg$metodologia_editada, "\n", fixed = TRUE)[[1]]
  list(paragrafos = texto, protocolo = c("Defina unidades, seleção e condições comparáveis antes da coleta.", "Confira códigos, calendário, respostas, covariáveis e o alcance das conclusões."),
    revisao = c("Justifique frequência e duração pelos ciclos do fenômeno; não há mínimo universal de campanhas.", "Avalie autocorrelação, sazonalidade, dependência espacial, distribuição da resposta e calendário irregular.", "Parear meses não elimina dependência temporal; teste t pareado e Wilcoxon não são recomendações automáticas.", "Correlação cruzada é exploratória. Tendência, sazonalidade e busca de múltiplas defasagens podem criar associações aparentes; o maior pico não prova atraso causal.", "Monitoramento pergunta como a série varia com tendência, ciclos e dependência. Longitudinal comparativo pergunta como trajetórias de unidades ou grupos diferem. Há sobreposição; o número de datas não decide sozinho."))
}

escrever_word_monitoramento <- function(caminho, cfg) {
  conteudo <- conteudo_metodologia_monitoramento(cfg)
  doc <- officer::read_docx()
  doc <- officer::body_set_default_section(doc, officer::prop_section(
    page_size = officer::page_size(width = 8.27, height = 11.69),
    page_margins = officer::page_mar(top = 0.8, bottom = 0.8, left = 0.9, right = 0.9)))
  paragrafo <- function(texto, bullet = FALSE) {
    doc <<- officer::body_add_fpar(doc, officer::fpar(
      officer::ftext(paste0(if (bullet) "• " else "", texto),
        officer::fp_text(font.family = "Calibri", font.size = 11)),
      fp_p = officer::fp_par(text.align = if (bullet) "left" else "justify", padding.bottom = 7)))
  }
  titulo <- function(texto) doc <<- officer::body_add_par(doc, texto, style = "heading 1")
  doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext("Planejamento do monitoramento",
    officer::fp_text(font.family = "Cambria", font.size = 20, bold = TRUE, color = "#0F3B5F"))))
  paragrafo("Trilha · Minuta para revisão antes da coleta. Este documento reúne as definições da série, a metodologia prevista e os pontos do protocolo que ainda precisam ser completados.")
  titulo("Metodologia prevista")
  for (texto in conteudo$paragrafos) paragrafo(texto)
  titulo("Resumo do plano")
  resumo <- data.frame(Item = c("Pontos monitorados", "Campanhas", "Observações (padrão)", "Registros previstos", "Medidas", "Índices"),
    Quantidade = c(length(cfg$locais), length(cfg$datas), cfg$observacoes %||% 1L, contagem_monitoramento(cfg)["registros"],
      nrow(cfg$medidas), nrow(cfg$indices)))
  ft <- flextable::flextable(resumo)
  ft <- flextable::theme_booktabs(ft)
  ft <- flextable::font(ft, fontname = "Calibri", part = "all")
  ft <- flextable::bg(ft, bg = "#0F3B5F", part = "header")
  ft <- flextable::color(ft, color = "white", part = "header")
  doc <- flextable::body_add_flextable(doc, flextable::autofit(ft))
  if (nrow(cfg$medidas)) {
    campos <- cfg$medidas[c("nome", "unidade", "coluna")]
    names(campos) <- c("Medida", "Unidade", "Coluna na ficha")
    ft_campos <- flextable::theme_booktabs(flextable::flextable(campos))
    doc <- flextable::body_add_flextable(doc, flextable::autofit(ft_campos))
  }
  opcionais <- c(if (isTRUE(cfg$data_real)) "data_real", if (isTRUE(cfg$responsavel)) "responsavel")
  if (length(opcionais)) paragrafo(paste("Campos opcionais incluídos na ficha:", paste(opcionais, collapse = ", "), "."))
  # O infográfico ganha uma página horizontal, como nos outros delineamentos.
  secao <- function(horizontal = FALSE) officer::block_section(officer::prop_section(
    page_size = officer::page_size(width = 8.27, height = 11.69,
      orient = if (horizontal) "landscape" else "portrait"),
    page_margins = officer::page_mar(top = 0.7, bottom = 0.7, left = 0.9, right = 0.9),
    type = "nextPage"))
  doc <- officer::body_end_block_section(doc, secao())
  titulo("Esquema do delineamento")
  imagem <- tempfile(fileext = ".png")
  on.exit(unlink(imagem), add = TRUE)
  altura <- max(6.2, 4.7 + 0.65 * length(cfg$locais))
  ggplot2::ggsave(imagem, desenhar_plano_monitoramento(cfg), width = 12, height = altura,
    dpi = 180, bg = "white")
  fator <- min(9.5 / 12, 5.5 / altura)
  doc <- officer::body_add_img(doc, imagem, width = 12 * fator, height = altura * fator, style = "centered")
  doc <- officer::body_end_block_section(doc, secao(TRUE))
  titulo("Campos e vínculos das tabelas")
  paragrafo("Sistema → pontos → campanhas → observações. A chave dos registros é ponto_id + campanha_id + observacao_id. data_prevista é planejamento; data_real fica vazia até a coleta. local conserva o nome do ponto e data é alias legado de data_prevista. status_coleta distingue prevista, realizada, não realizada e registro ausente; motivo_ausencia documenta a ocorrência. Zero observado é diferente de ausência.")
  paragrafo("A planilha campanhas conserva cada combinação, inclusive quantidades zero. Covariáveis são exportadas em cov_1, cov_2 etc., com chaves de observação, ponto–campanha ou campanha. Na escala outra, complete registro_id e chave_externa conforme a correspondência declarada. O módulo documenta a regra de resumo sem calcular médias.")
  titulo("Protocolo a completar")
  for (texto in conteudo$protocolo) paragrafo(texto, TRUE)
  titulo("Cuidados e revisão")
  for (texto in conteudo$revisao) paragrafo(texto, TRUE)
  titulo("Modelo de leitura da série")
  paragrafo("Para interpretar uma série, distinguem-se o nível de referência do local, a tendência ao longo do tempo, um possível padrão sazonal e a variação residual. O componente residual pode conservar dependência temporal. A decomposição aditiva é uma representação didática, e não um modelo já ajustado pelo painel; sua adequação e a forma de análise precisam ser avaliadas após a coleta.")
  titulo("Base de curadoria")
  paragrafo("Adaptado do Guia Painel Monitoramento do Ecossistema EAPA (setembro de 2026), especialmente as seções de exemplos, cuidados essenciais e lista de verificação. Referências de apoio do guia: Hurlbert (1984), Legg e Nagy (2006), Krumme et al. (2015), Diele et al. (2005, 2010) e Hyndman e Athanasopoulos (2021).")
  print(doc, target = caminho)
  invisible(caminho)
}


esquema_monitoramento_svg <- function(cfg) {
  esc <- function(x) as.character(htmltools::htmlEscape(x))
  cp <- campanhas_monitoramento(cfg)
  ids <- cfg$ponto_ids %||% sprintf("P%02d", seq_along(cfg$locais))
  pts <- ids
  com_covariaveis <- isTRUE(cfg$tem_covariaveis) || identical(cfg$variante, "covariavel")
  anos <- unique(format(as.Date(cp$data_prevista), "%Y"))
  linhas <- expand.grid(ano = anos, ponto = pts, stringsAsFactors = FALSE)
  h <- max(820, 750 + 38*nrow(linhas), 630 + 76*length(pts))
  txt <- function(x,y,s,size=18,color="#0F3B5F",bold=FALSE) sprintf('<text x="%s" y="%s" font-family="Arial,sans-serif" font-size="%s" font-weight="%s" fill="%s">%s</text>',x,y,size,if(bold) "700" else "400",color,esc(s))
  centro <- function(x,y,s,size=18,color="#0F3B5F",bold=FALSE) sub('<text ', '<text text-anchor="middle" ', txt(x,y,s,size,color,bold), fixed=TRUE)
  rect <- function(x,y,w,z,fill,stroke="#CEDFE7",rx=12) sprintf('<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" stroke="%s" stroke-width="1.5"/>',x,y,w,z,rx,fill,stroke)
  path <- function(d,color="#2E7D8F",dash=FALSE) sprintf('<path d="%s" fill="none" stroke="%s" stroke-width="2"%s/>',d,color,if(dash) ' stroke-dasharray="7 6"' else '')
  circle <- function(x,y,r,color) sprintf('<circle cx="%s" cy="%s" r="%s" fill="%s"/>',x,y,r,color)
  sistema <- if(nzchar(cfg$sistema %||% "")) cfg$sistema else "Sistema ou região a definir"
  unidade <- if(nzchar(cfg$descricao_observacao %||% "")) cfg$descricao_observacao else "Unidade de registro a definir"
  p <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 %d" style="display:block;width:100%%;height:auto" role="img" aria-label="Plano de monitoramento: hierarquia no espaço e no tempo"><rect width="1600" height="%d" fill="white"/>',h,h),
    txt(30,45,if(com_covariaveis) "Monitoramento por série com covariável: espaço e tempo" else if(length(ids)==1) "Monitoramento por série única: quem é réplica de quê?" else "Monitoramento por séries paralelas: espaço e tempo",25.6,bold=TRUE),
    rect(25,110,760,h-145,"white"),rect(805,110,770,h-145,"white"),
    circle(65,150,20,"#0F3B5F"),txt(59,157,"1",20,"white",TRUE),txt(100,158,"A hierarquia no espaço",25,bold=TRUE),
    circle(845,150,20,"#0F3B5F"),txt(839,157,"2",20,"white",TRUE),txt(880,158,"A hierarquia no tempo",25,bold=TRUE),
    rect(90,205,360,58,"#0F3B5F"),txt(110,241,substr(sistema,1,32),20,"white",TRUE),
    txt(510,206,"Os mesmos pontos, de novo",17,"#E9982F",TRUE))
  if(length(ids)==1) {
    for(gx in c(115,205)) p <- c(p,
      path(sprintf("M270,263 C270,285 %d,280 %d,302",gx,gx),"#93AAB9",TRUE),
      sprintf('<ellipse cx="%d" cy="320" rx="28" ry="20" fill="white" stroke="#93AAB9" stroke-width="1.5" stroke-dasharray="5 5"/>',gx),
      txt(gx-5,326,"?",18,"#93AAB9"),txt(gx-30,359,"não",14,"#8198A8"),txt(gx-40,379,"amostrado",14,"#8198A8"))
  }
  for(i in seq_along(pts)) {
    y <- if(length(ids)==1) 320 else 345 + ((i-1) %/% 4)*125
    x <- if(length(pts)==1) 305 else {
      85 + ((i-1) %% 4) * 112
    }
    p <- c(p,path(sprintf("M270,263 C270,%d %d,%d %d,%d",y-35,x,y-35,x,y-18)),rect(x-48,y-18,96,36,"#E3F2F3","#2E7D8F",18),centro(x,y+6,if(length(ids)>1 && grepl("^P[0-9]+$",pts[i])) paste("Ponto",sub("^P","",pts[i])) else substr(pts[i],1,9),if(length(ids)>1) 14 else 17,"#2E7D8F",TRUE))
    q <- cp$quantidade[cp$ponto_id==pts[i]]
    # Símbolos seguem a quantidade planejada; excedentes ficam explícitos.
    n_simbolos <- min(12L, max(c(0L, q)))
    for(k in seq_len(n_simbolos)) {
      cx <- x-(min(n_simbolos, 4L)-1)*10+((k-1) %% 4)*20
      cy <- y+43+((k-1) %/% 4)*18
      p <- c(p,path(sprintf("M%d,%d L%d,%d",x,y+18,cx,cy-7)),circle(cx,cy,7,"#60B5B8"))
    }
    if (length(unique(q)) > 1L || max(c(0L,q)) > 12L) p <- c(p, centro(x,y+109,paste0("n = ",paste(range(q),collapse="–")),13))
  }
  if(length(ids)==1 && any(cp$quantidade>0) && max(cp$quantidade)<=4) {
    p <- c(p,path("M268,377 Q268,385 282,385 H294 Q305,385 305,394 Q305,385 316,385 H330 Q344,385 344,377","#0F3B5F"),
      centro(305,412,"x̄",25,bold=TRUE))
  }
  cps <- unique(cp$campanha_id)
  vis <- if(length(cps)>4) c(head(cps,3),tail(cps,1)) else cps
  for(j in seq_along(vis)) {
    y <- 250+(j-1)*72
    p <- c(p,rect(530,y,175,42,"#ED9C32","#ED9C32",21),centro(617.5,y+28,paste("Campanha",match(vis[j],cps)),18,"white",TRUE),
      txt(713,y+28,"→",22),txt(747,y+28,"x̄",24,bold=TRUE))
    if(j==3 && length(cps)>4) p <- c(p,txt(607,y+62,"⋮",22,"#ED9C32"))
  }
  # O ponto mais à direita da primeira fileira se liga à primeira campanha.
  ponto_ligado <- min(length(pts), 4L)
  origem_x <- if(length(pts)==1) 353 else 85 + (ponto_ligado-1)*112 + 48
  origem_y <- if(length(pts)==1) 320 else 345
  p <- c(p,
    '<defs><marker id="monitoramento-seta-campanha" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 Z" fill="#ED9C32"/></marker></defs>',
    sprintf('<path d="M%s,%s C%s,%s 495,271 527,271" fill="none" stroke="#ED9C32" stroke-width="2" stroke-dasharray="7 6" marker-end="url(#monitoramento-seta-campanha)"/>', origem_x,origem_y,origem_x+30,origem_y))
  meses <- c("J","F","M","A","M","J","J","A","S","O","N","D")
  for(m in 1:12) p <- c(p,rect(944+(m-1)*48,207,41,29,"#ED9C32","#ED9C32",14),txt(958+(m-1)*48,228,meses[m],16,"white",TRUE))
  for(i in seq_len(nrow(linhas))) {
    y <- 249+(i-1)*38
    tab <- cp[cp$ponto_id==linhas$ponto[i] & format(as.Date(cp$data_prevista),"%Y")==linhas$ano[i],]
    p <- c(p,txt(825,y+22,paste(linhas$ponto[i],linhas$ano[i]),15,bold=TRUE))
    for(m in 1:12) {
      sub <- tab[format(as.Date(tab$data_prevista),"%m")==sprintf("%02d",m),]
      n <- sum(sub$quantidade>0)
      p <- c(p,paste0('<g><title>',esc(paste(sub$campanha_id,sub$data_prevista,paste0("observações: ",sub$quantidade),collapse="; ")), '</title>'),rect(944+(m-1)*48,y,41,31,if(n>0) "#2E7D8F" else "#EDF2F5",rx=6),if(n>0) txt(957+(m-1)*48,y+22,n,16,"white"),'</g>')
    }
  }
  base <- 270+38*nrow(linhas)
  p <- c(p,txt(825,base,"Célula: campanhas previstas no mês; cor uniforme, sem resultados.",16),txt(825,base+25,"Linha: ponto e ano. Coluna: o mesmo mês ao longo dos anos.",16))
  tb <- base+60
  p <- c(p,rect(825,tb,725,34,"#0F3B5F",rx=5))
  xs <- c(840,935,1100,1170,1250,1440)
  cabecalhos <- c("ponto","data","ano","mês","campanha","n_obs")
  for(k in seq_along(xs)) p <- c(p,txt(xs[k],tb+23,cabecalhos[k],15,"white",TRUE))
  # Primeiras campanhas e última combinação tornam a extensão temporal visível.
  indices <- if(length(ids)>1) unique(c(match(ids,cp$ponto_id), nrow(cp))) else if(nrow(cp)>3) c(1L,2L,nrow(cp)) else seq_len(nrow(cp))
  amostra <- cp[indices,,drop=FALSE]
  ano_inicial <- min(as.integer(format(as.Date(cp$data_prevista),"%Y")))
  for(i in seq_len(nrow(amostra))) {
    y <- tb+34+(i-1)*33
    p <- c(p,rect(825,y,725,33,if(i%%2) "#E7F0F4" else "#F5F8FA",stroke="none",rx=0))
    data <- as.Date(amostra$data_prevista[i])
    valores <- c(amostra$ponto_id[i],format(data,"%Y-%m-%d"),
      as.integer(format(data,"%Y"))-ano_inicial+1L,as.integer(format(data,"%m")),
      amostra$campanha_id[i],amostra$quantidade[i])
    for(k in seq_along(xs)) p <- c(p,txt(xs[k],y+23,valores[k],15))
  }
  ly <- if(length(ids)==1) 460 else 465+((length(pts)-1) %/% 4)*125
  if(length(ids)==1) {
    legenda <- list(
      c("#0F3B5F", "Local: a região onde o ponto está. Com um ponto só,", "a região não tem réplica: a conclusão vale para o ponto,", "não para a região."),
      c("#2E7D8F", "Sítio (ponto fixo): é sempre o mesmo, com o código", "repetido em todas as linhas. Não é réplica de nada:", "é o objeto que a série descreve."),
      c("#60B5B8", "Subamostra: garrafas, arrastos, despescas da mesma", "coleta. Vira média e não aumenta o n.", ""),
      c("#ED9C32", "Campanha: réplica do tempo. Mas campanhas vizinhas", "se parecem (autocorrelação): as campanhas previstas", paste0("(",length(cfg$datas),") não equivalem a réplicas independentes.")))
    y <- ly
    for(i in seq_along(legenda)) {
      textos <- legenda[[i]][-1]
      textos <- textos[nzchar(textos)]
      p <- c(p,rect(50,y,18,18,legenda[[i]][1],stroke="none",rx=4))
      for(k in seq_along(textos)) p <- c(p,txt(80,y+15+(k-1)*20,textos[k],14,bold=k==1))
      y <- y+20*length(textos)+12
    }
  } else {
    legenda <- list(c("#0F3B5F","Local/sistema: região onde os pontos estão distribuídos."),c("#2E7D8F","Pontos: séries distintas; a seleção limita a generalização."),c("#60B5B8",paste0("Observação: ",substr(unidade,1,57))),c("#ED9C32","Campanhas: repetição no tempo, com possível autocorrelação."))
    for(i in seq_along(legenda)) p <- c(p,rect(50,ly+(i-1)*41,18,18,legenda[[i]][1],stroke="none",rx=4),txt(80,ly+15+(i-1)*41,legenda[[i]][2],16))
  }
  total_y <- tb+34+33*nrow(amostra)+28
  p <- c(p,txt(825,total_y,sprintf("%d %s × %d campanhas = %d combinações",length(ids),if(length(ids)==1) "ponto" else "pontos",length(cfg$datas),nrow(cp)),14,bold=TRUE),
    txt(825,total_y+22,paste(sum(cp$quantidade),"registros originais previstos; respostas ainda vazias."),14,bold=TRUE))
  nota <- sprintf("Exibição: %d de %d pontos e %d de %d linhas ponto–ano. Todas as campanhas permanecem nas tabelas.",length(pts),length(ids),nrow(linhas),length(ids)*length(anos))
  nota_y <- total_y+44
  for(linha in strwrap(nota,width=90)) {
    p <- c(p,txt(825,nota_y,linha,14,bold=TRUE))
    nota_y <- nota_y+19
  }
  # Ajusta cada moldura ao seu conteúdo; o grupo inteiro sobe após retirar o subtítulo.
  fundo_esquerdo <- if(length(ids)==1) y+12 else ly+3*41+34
  fundo_direito <- max(nota_y+8, total_y+35)
  p[p == rect(25,110,760,h-145,"white")] <- rect(25,110,760,fundo_esquerdo-110,"white")
  p[p == rect(805,110,770,h-145,"white")] <- rect(805,110,770,fundo_direito-110,"white")
  if (com_covariaveis) {
    cv <- cfg$covariaveis_cadastro
    cy <- fundo_esquerdo + 24
    p <- c(p, rect(50,cy,710,42,"#FFF3DF","#ED9C32"), txt(65,cy+28,"Covariáveis vinculadas às medições",19,bold=TRUE))
    cy <- cy+67
    escalas <- c(observacao="por subamostra/observação", ponto_campanha="por ponto e campanha", campanha="por campanha (comum aos pontos)", outra="em tabela externa vinculada")
    textos <- if (!is.null(cv) && nrow(cv)>0) vapply(seq_len(nrow(cv)), function(i) paste0(cv$nome[i], if(nzchar(cv$unidade[i])) paste0(" (",cv$unidade[i],")") else "", " — ",escalas[[cv$escala[i]]]), character(1)) else "Defina as covariáveis e sua escala no Plano de Coletas e Medições."
    for (texto in textos) for (linha in strwrap(texto,width=68)) { p <- c(p,txt(65,cy,linha,16)); cy <- cy+23 }
    p <- c(p,txt(65,cy+8,"Valores a medir; covariáveis não acrescentam réplicas.",16))
    novo_fundo <- cy+30
    p[p == rect(25,110,760,fundo_esquerdo-110,"white")] <- rect(25,110,760,novo_fundo-110,"white")
    fundo_esquerdo <- novo_fundo
  }
  altura_final <- max(fundo_esquerdo,fundo_direito)-35
  p[1] <- sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 %s" style="display:block;width:100%%;height:auto" role="img" aria-label="Plano de monitoramento: hierarquia no espaço e no tempo"><rect width="1600" height="%s" fill="white"/>',altura_final,altura_final)
  p <- c(p[1:2], '<g transform="translate(0,-45)">', p[-(1:2)], '</g></svg>')
  htmltools::HTML(paste(p,collapse=""))
}

# ---- Interface ---------------------------------------------------------------

mod_monitoramento_ui <- function(id) {
  ns <- shiny::NS(id)

  # O mesmo componente dos demais observacionais mede as colunas pela janela.
  estilo <- shiny::tags$style(shiny::HTML("
    .mon-estudio .form-group { margin-bottom: 8px; }
    .mon-estudio .control-label { font-size: 0.85rem; margin-bottom: 4px; }
    .mon-estudio .card, .mon-estudio .card-body, .mon-estudio .tab-content, .mon-estudio .tab-pane {
      overflow: visible !important; height: auto !important; min-height: 0; }
    .mon-estudio .card-body { display: block !important; padding: 10px 12px; }
    .mon-card { background: #ffffff; border: 1px solid #dbe5e8; border-radius: 10px;
      padding: 10px 12px; box-shadow: 0 1px 3px rgba(15, 59, 95, 0.03); min-width: 0; }
    .mon-card h5 { color: #0F3B5F; font-size: 0.92rem; font-weight: 700;
      background: #cbdce9; padding: 8px 10px; border-radius: 4px; margin: 0 0 8px; }
    .mon-card p, .mon-card ul { margin-bottom: 8px; }
    .mon-coluna { display: flex; flex-direction: column; gap: 10px; min-width: 0; }
    .mon-definicoes { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 16px; align-items: start; }
    .mon-definicoes > * { min-width: 0; }
    .mon-definicoes .shiny-input-container { width: 100%; min-width: 0; }
    .mon-definicoes .control-label { display: block; }
    .mon-linha { display: flex; gap: 8px; align-items: flex-end; margin-bottom: 8px; }
    .mon-linha .shiny-input-container { flex: 1 1 0; min-width: 0; margin-bottom: 0; }
    .mon-rem { flex: 0 0 30px; margin-bottom: 0; min-height: 31px; padding: 3px 8px; }
    .mon-datas { display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
    .mon-datas > div, .mon-medida-campos > div { min-width: 0; }
    .mon-medida-campos { flex-wrap: nowrap; }
    /* Série única: legenda e cuidados compactos, preservando todo o conteúdo. */
    .mon-estudio .mon-hierarquia-legenda { margin-top: 5px !important; }
    .mon-estudio .mon-hierarquia-legenda li,
    .mon-estudio .mon-erros-comuns li { font-size: 12px !important; line-height: 1.3 !important; }
    .mon-estudio .mon-hierarquia-legenda li { margin-bottom: 3px !important; }
    .mon-estudio .mon-erros-comuns { margin-top: 8px !important; padding: 9px 11px !important; }
    .mon-estudio .mon-erros-comuns h5 { font-size: 14px !important; margin-bottom: 5px !important; }
    .mon-estudio .mon-erros-comuns li { margin-bottom: 2px !important; }
    /* O autor dispensou o aviso nesta apresentação; a extensão segue acessível. */
    .mon-estudio .obs-layout-aviso:has(+ .obs-layout-grade .mon-erros-comuns) { display: none !important; }
    .mon-medida-campos .shiny-input-container { margin-bottom: 0; }
    .mon-datas .input-group { width: 100% !important; }
    .mon-datas .input-group > .form-control { min-width: 0; padding: 6px 8px; }
    .mon-datas .input-group > button { flex: 0 0 32px; width: 32px; padding: 6px 4px; }
    .mon-frequencia { margin: 8px 0; }
    .mon-frequencia .shiny-options-group { display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 4px; }
    .mon-frequencia .radio-inline { margin-left: 0; }
    .mon-respostas { display: flex; flex-direction: column; gap: 4px;
      border-bottom: 1px solid #dbe5e8; margin-bottom: 10px; padding-bottom: 6px; }
    .mon-opcional { margin-top: 10px; border-top: 1px solid #dbe5e8; padding-top: 10px; }
    .mon-estudio .mon-card li { margin-bottom: 4px; }
    .mon-estudio .mon-card li:last-child { margin-bottom: 0; }
    .mon-modelo { background: #E6F3F1; padding: 8px; border-radius: 8px;
      color: #0F3B5F; font-size: 1.2rem; text-align: center; margin: 6px 0; }
    .mon-download-word, .mon-download-word:hover, .mon-download-word:focus {
      background-color: #0d6efd !important; border-color: #0d6efd !important; color: white !important; }
    @media (max-width: 767px) { .mon-definicoes { grid-template-columns: minmax(0, 1fr); } }
    @media (max-width: 575px) { .mon-datas { grid-template-columns: minmax(0, 1fr); } }
  "))

  shiny::div(class = "mon-estudio obs-estudio obs-layout-global", `data-obs-delineamento` = "monitoramento",
    estilo,
    shiny::tags$link(rel = "stylesheet", href = "planejamento-observacional.css"),
    shiny::tags$script(src = "planejamento-observacional.js", defer = NA),
    bslib::navset_card_tab(
      id = ns("abas"),
      bslib::nav_panel("Tipos", value = "Tipo", icon = shiny::icon("code-branch"),
        bslib::card_body(fillable = FALSE,
          shiny::div(class = "mon-definicoes",
            shiny::div(class = "mon-card",
              shiny::selectInput(ns("tipo_monitoramento"), "Tipo de monitoramento:",
                choices = c("Série única" = "unica", "Séries paralelas" = "paralelas", "Série com covariável" = "covariavel"), selectize = FALSE),
              shiny::radioButtons(ns("figura_monitoramento"), NULL,
                choices = c("Esquema geral" = "geral", "Exemplo aplicado" = "exemplo"), selected = "geral", inline = TRUE),
              shiny::uiOutput(ns("monitoramento_figura")),
              shiny::p(class = "small text-muted mb-1", "Esquema ilustrativo: não preenche o plano. Covariáveis podem acompanhar um ou vários pontos. Campanhas não são réplicas independentes e observações não viram média automaticamente."),
              shiny::actionLink(ns("monitoramento_ampliar"), "Ampliar figura para ler os detalhes")),
            shiny::div(class = "mon-card",
              shiny::uiOutput(ns("monitoramento_hierarquia_espacial")),
              shiny::conditionalPanel(sprintf("!['unica', 'paralelas', 'covariavel'].includes(input['%s'])", ns("tipo_monitoramento")),
              shiny::p("Um ou mais sistemas ou pontos fixos são acompanhados em muitas datas, permitindo estudar tendência, sazonalidade, autocorrelação e relações com variáveis ambientais."),
              shiny::uiOutput(ns("monitoramento_guia")),
              shiny::tags$ul(
                shiny::tags$li("Transversal: observações em um recorte temporal."),
                shiny::tags$li("Longitudinal comparativo: acompanha unidades para comparar sua evolução entre ocasiões ou grupos."),
                shiny::tags$li("Monitoramento: a sequência temporal e sua dependência são centrais à pergunta e à análise.")),
              shiny::p("Mais datas não criam novos pontos independentes; mais pontos não substituem duração suficiente para estudar ciclos. A seleção e a dependência entre pontos limitam a generalização."),
              shiny::tags$details(shiny::tags$summary("Exemplos e intervenção"),
                shiny::p("Lipídios e reprodução: série única, possivelmente com covariáveis. Telemetria de viveiro: alta frequência. ENSO: covariável e defasagem. Exemplos ilustrativos, sem dados reais documentados."),
                shiny::p("Série temporal interrompida exige intervenção, períodos anterior e posterior e mudanças de nível e tendência. Consulte também Impacto (BA/BACI); esse desenho exige planejamento próprio, sem uma quarta variante automática."))
              ))))),

      bslib::nav_panel("Definições", icon = shiny::icon("sliders"),
        bslib::navset_tab(id = ns("definicoes"),
          bslib::nav_panel("Sistema e pontos", value = "Sistema e pontos",
            shiny::div(class = "mon-definicoes",
              shiny::div(class = "mon-card",
                shiny::textInput(ns("pergunta"), "Pergunta do estudo:"),
                shiny::checkboxGroupInput(ns("finalidades"), "Finalidade:",
                  c("Variação temporal", "Tendência", "Sazonalidade", "Sincronia entre séries", "Associação com covariáveis")),
                shiny::textInput(ns("sistema"), "Sistema ou região estudada:"),
                shiny::radioButtons(ns("estrutura_espacial"), "Estrutura espacial:",
                  c("Série única — um ponto" = "unica", "Séries paralelas — vários pontos" = "paralelas"), inline = TRUE),
                shiny::textAreaInput(ns("selecao"), "Critério de escolha e distribuição dos pontos:", rows = 2),
                shiny::radioButtons(ns("alcance"), "Alcance pretendido das conclusões:", c("Pontos acompanhados", "Região mais ampla")),
                shiny::p(class = "small", "A seleção, distribuição e dependência entre pontos limitam a generalização. Mais campanhas não criam novos pontos independentes.")),
              shiny::div(class = "mon-card",
                shiny::conditionalPanel(sprintf("input['%s'] == 'unica'", ns("estrutura_espacial")),
                  shiny::tags$details(class = "mb-3",
                    shiny::tags$summary("Qual pergunta orientar: mudança ou tendência?"),
                    shiny::p(class = "small", "Referência didática para definir a pergunta; os modelos são exemplos e não são ajustados neste módulo."),
                    monitoramento_recorte_referencia(970, 1790, "Série única: comparação entre dois momentos ou tendência ao longo da série; modelos, limites e frases metodológicas"),
                    shiny::actionLink(ns("orientacao_unica_ampliar"), "Ampliar orientações"))),
                shiny::h5("Pontos monitorados"),
                shiny::p(class = "small", "Códigos estáveis identificam os pontos. Série única usa o primeiro; os demais cadastros ficam preservados."),
                shiny::uiOutput(ns("ui_locais")),
                shiny::conditionalPanel(sprintf("input['%s'] == 'paralelas'", ns("estrutura_espacial")),
                  shiny::actionButton(ns("add_local"), "+ ponto", class = "btn-sm btn-outline-primary")),
                shiny::p(class = "small", "Sistema → pontos → campanhas → observações. Os pontos cadastrados pertencem ao mesmo sistema; use a descrição para explicitar sua distribuição.")))),
          bslib::nav_panel("Calendário de campanhas", value = "Tempo e calendário",
            shiny::div(class = "mon-definicoes",
              shiny::div(class = "mon-card",
                shiny::h5("Quando coletar"),
                shiny::div(class = "mon-datas", shiny::uiOutput(ns("ui_inicio")), shiny::uiOutput(ns("ui_fim"))),
                shiny::radioButtons(ns("frequencia"), "Frequência:", c("Diária" = "diaria", "Semanal" = "semanal", "Mensal" = "mensal", "Duas vezes por mês (1 e 16)" = "quinzenal", "A cada 15 dias" = "cada15"), selected = "mensal", inline = TRUE),
                shiny::conditionalPanel(sprintf("input['%s'] == 'mensal'", ns("frequencia")), shiny::numericInput(ns("dia_mensal"), "Dia do mês (meses curtos: último dia):", 1, min = 1, max = 31)),
                shiny::checkboxInput(ns("irregular"), "Datas personalizadas", FALSE),
                shiny::conditionalPanel(sprintf("input['%s']", ns("irregular")), shiny::textAreaInput(ns("datas_irregulares"), "Datas previstas (AAAA-MM-DD, separadas por vírgula):", rows = 2)),
                shiny::textInput(ns("horario"), "Horário ou condição prevista (ex.: preamar):"),
                shiny::numericInput(ns("janela_dias"), "Janela após cada data prevista (dias):", 0, min = 0, max = 365),
                shiny::p(class = "small", "Calendário comum aos pontos. Dias 1 e 16 não são um intervalo constante de 15 dias. Data efetiva permanece vazia até a coleta.")),
              shiny::div(class = "mon-card",
                shiny::h5("Confira as campanhas"), shiny::uiOutput(ns("calendario_sintese")),
                DT::DTOutput(ns("campanhas_preview")),
                shiny::radioButtons(ns("hora_real"), "Incluir hora efetiva?", c("Não" = "nao", "Sim" = "sim"), inline = TRUE),
                shiny::p(class = "small", "Data efetiva: coluna sempre incluída e inicialmente vazia."),
                shiny::tags$details(shiny::tags$summary("Datas por ponto e quantidades diferentes"),
                  shiny::p(class = "small", "Uma linha por exceção: ponto | campanha | data prevista | quantidade. Ex.: P01 | C001 | 2026-01-02 | 3. A data deve caber na janela; zero indica nenhuma observação prevista e permanece no cadastro de campanhas."),
                  shiny::textAreaInput(ns("campanhas_individuais"), "Exceções ao calendário e à quantidade comum:", rows = 3))))),
          bslib::nav_panel("Plano de Coletas e Medições", value = "Locais, esforço e respostas",
            shiny::div(class = "mon-definicoes",
              shiny::div(class = "mon-card", shiny::h5("O que medir"),
                shiny::uiOutput(ns("ui_medidas")), shiny::actionButton(ns("add_medida"), "+ medida", class = "btn-sm btn-outline-primary"),
                shiny::textInput(ns("tipo_medida"), "Tipo de medida (por variável):", placeholder = "Ex.: captura: massa; abundância: contagem"),
                shiny::textAreaInput(ns("procedimento"), "Método, instrumento e procedimento:", rows = 2),
                shiny::checkboxInput(ns("tem_covariaveis"), "Incluir covariáveis", FALSE),
                shiny::conditionalPanel(sprintf("input['%s']", ns("tem_covariaveis")),
                  shiny::p(class = "small", "Uma linha: nome | unidade | fonte | escala | correspondência | defasagem e justificativa. Escalas: observacao, ponto_campanha, campanha ou outra. Ex.: chuva | mm | estação | campanha | acumulado regional mensal | 1 mês, hipótese de recrutamento."),
                  shiny::textAreaInput(ns("covariaveis"), "Cadastro das covariáveis:", rows = 3),
                  shiny::textInput(ns("fontes_covariaveis"), "Detalhes das fontes ou chaves externas (escala outra):"),
                  shiny::p(class = "small", "Covariáveis têm tabelas vinculadas na sua escala. Repetir um valor de campanha não cria medições independentes. Em calendário irregular, campanhas de defasagem não equivalem a meses."))),
              shiny::div(class = "mon-card", shiny::h5("Como obter os registros"),
                shiny::selectInput(ns("tipo_observacao"), "O que representa cada observação dentro do ponto e da campanha?", c("Selecione" = "", "Subamostra de campo" = "campo", "Leitura técnica repetida da mesma amostra" = "tecnica", "Indivíduo coletado" = "individuo", "Outra unidade de registro" = "outra")),
                shiny::textInput(ns("descricao_observacao"), "Descreva a unidade de registro:"), shiny::uiOutput(ns("observacao_ajuda")),
                shiny::numericInput(ns("observacoes"), "Quantidade prevista por ponto e campanha:", 1, min = 1, max = 10000),
                shiny::textAreaInput(ns("obtencao"), "Forma de obtenção ou seleção:", rows = 2),
                shiny::textInput(ns("padronizacao"), "Padronização das condições (horário, maré etc.):"),
                shiny::textAreaInput(ns("agregacao"), "Como as observações serão resumidas para análise, se necessário?", rows = 2),
                shiny::p(class = "small", "A regra é documentada, não executada. Os registros originais são preservados."),
                shiny::tags$details(shiny::tags$summary("Esforço, responsável e falhas"),
                  shiny::radioButtons(ns("tem_esforco"), "Registrar esforço em cada observação?", c("Não" = "nao", "Sim" = "sim"), inline = TRUE),
                  shiny::textInput(ns("unidade_esforco"), "Unidade de esforço:", value = "viagens"),
                  shiny::checkboxInput(ns("responsavel"), "Incluir responsável", FALSE),
                  shiny::textAreaInput(ns("falhas"), "Procedimento para falhas, ausências e mudanças de protocolo:", rows = 2))))))),

      bslib::nav_panel("Esboço do desenho", value = "Desenho", icon = shiny::icon("diagram-project"),
        bslib::card_body(fillable = FALSE,
          shiny::div(`data-planejamento-layout` = "amplo",
          bslib::navset_tab(id = ns("vistas_desenho"),
            bslib::nav_panel("Estrutura da série",
              shiny::uiOutput(ns("ui_desenho"))),
            bslib::nav_panel("Protocolo e medidas",
              shiny::uiOutput(ns("ui_protocolo_medidas")))
          )))),
      # Ficha: tabela completa, paginada; download disponível no Resumo.
      bslib::nav_panel("Tabelas de coleta", value = "Ficha do delineamento", icon = shiny::icon("table"),
        bslib::card_body(fillable = FALSE,
          shiny::div(`data-planejamento-layout` = "amplo",
          shiny::p(class = "small text-muted", "Registros originais por ponto, campanha e observação. Situação: prevista, realizada, não realizada ou registro ausente; descreva o motivo. Zero é um valor observado, diferente de ausência."),
          shiny::uiOutput(ns("seletor_tabela")),
          DT::DTOutput(ns("tabela")),
          shiny::uiOutput(ns("covariaveis_tabelas")),

          shiny::p(class = "small text-muted mt-2 mb-0",
            "Preserve ponto_id, campanha_id e observacao_id. data e local são aliases legados. Tabelas cov_ usam as chaves de sua escala; escala outra requer completar o vínculo externo. Colunas coloridas têm fórmulas.")
        ))
      ),

      bslib::nav_panel("Metodologia", value = "Metodologia principal", icon = shiny::icon("paragraph"),
        bslib::navset_tab(id = ns("metodologia_abas"),
          bslib::nav_panel("Metodologia", icon = shiny::icon("paragraph"),
            bslib::card_body(fillable = FALSE,
              shiny::h5("Metodologia do monitoramento"),
              shiny::tags$details(shiny::tags$summary("Editar minuta metodológica"),
                shiny::actionButton(ns("preparar_minuta"), "Copiar texto atual para edição"),
                shiny::textAreaInput(ns("metodologia_editada"), "Minuta editável (vazia: usar texto gerado):", rows = 8),
                shiny::p(class = "small", "A minuta preenchida alimenta tela e Word. Após mudar o plano, revise-a ou limpe o campo para voltar ao texto gerado.")),
              shiny::p(class = "small text-muted", "Texto baseado nas definições da série; complete o protocolo de coleta antes de usar no artigo."),
              shiny::div(class = "mon-definicoes",
                shiny::uiOutput(ns("metodologia_esquerda")),
                shiny::uiOutput(ns("metodologia_direita"))))),
          # Modelo e cuidados: orientações preservadas em duas colunas.
          bslib::nav_panel("Modelos e cuidados", value = "Modelo e cuidados", icon = shiny::icon("book-open"),
            bslib::card_body(fillable = FALSE,
              shiny::div(class = "mon-compacto",
              shiny::div(class = "mon-definicoes",
                shiny::div(class = "mon-coluna",
                shiny::div(class = "mon-card",
                  shiny::conditionalPanel(sprintf("input['%s'] == 'unica'", ns("tipo_monitoramento")),
                    shiny::tags$details(shiny::tags$summary("Entenda a série única e seus limites"),
              shiny::p("Um ou mais sistemas ou pontos fixos são acompanhados em muitas datas, permitindo estudar tendência, sazonalidade, autocorrelação e relações com variáveis ambientais."),
              shiny::tags$ul(
                shiny::tags$li("Transversal: observações em um recorte temporal."),
                shiny::tags$li("Longitudinal comparativo: acompanha unidades para comparar sua evolução entre ocasiões ou grupos."),
                shiny::tags$li("Monitoramento: a sequência temporal e sua dependência são centrais à pergunta e à análise.")),
              shiny::p("Mais datas não criam novos pontos independentes; mais pontos não substituem duração suficiente para estudar ciclos. A seleção e a dependência entre pontos limitam a generalização."),
              shiny::tags$details(shiny::tags$summary("Exemplos e intervenção"),
                shiny::p("Lipídios e reprodução: série única, possivelmente com covariáveis. Telemetria de viveiro: alta frequência. ENSO: covariável e defasagem. Exemplos ilustrativos, sem dados reais documentados."),
                shiny::p("Série temporal interrompida exige intervenção, períodos anterior e posterior e mudanças de nível e tendência. Consulte também Impacto (BA/BACI); esse desenho exige planejamento próprio, sem uma quarta variante automática."))
                    )),
                  shiny::h5("Possibilidades por pergunta"),
                  shiny::tags$ul(
                    shiny::tags$li("Tendência e sazonalidade: decomposição, regressão temporal ou GAM, conforme calendário e dados."),
                    shiny::tags$li("Comparação de períodos: considerar fases do ciclo e dependência; pareamento não elimina autocorrelação."),
                    shiny::tags$li("Trajetórias e sincronia: modelos por ponto, GLS ou modelos hierárquicos, conforme a pergunta."),
                    shiny::tags$li("Covariáveis e defasagens: regressão com erros correlacionados, GAM ou ARIMAX, conforme distribuição e calendário.")),
                  shiny::uiOutput(ns("monitoramento_modelos")),
                  shiny::p(class = "mb-0", "A sequência temporal é central. Duração e frequência dependem da pergunta e dos ciclos, sem limiar universal de ocasiões.")
                ),
                shiny::div(class = "mon-card",
                  shiny::h5("Modelo de leitura da série"),
                  shiny::div(class = "mon-modelo", "Y", shiny::tags$sub("i,t"),
                    " = μ", shiny::tags$sub("i"), " + T", shiny::tags$sub("i"), "(t) + S",
                    shiny::tags$sub("i"), "(t) + ε", shiny::tags$sub("i,t")),
                  shiny::tags$ul(class = "mb-1",
                    shiny::tags$li(shiny::strong("Y: "), "resposta no local i e na data t; μ: nível do local."),
                    shiny::tags$li(shiny::strong("T: "), "tendência; ", shiny::strong("S: "), "padrão sazonal."),
                    shiny::tags$li(shiny::strong("ε: "), "resíduo, que pode ter dependência temporal.")),
                  shiny::p(class = "small mb-0", "Esquema aditivo didático; o painel não ajusta o modelo. A adequação depende dos dados.")),
                shiny::div(class = "mon-card",
                  shiny::h5("O exemplo dos currais"),
                  shiny::p(class = "mb-0", "Observações dentro da ocasião não aumentam o número de pontos independentes; podem melhorar a precisão ou integrar análise hierárquica. Profundidades, marés e horários podem exigir representação explícita."))),
                shiny::div(class = "mon-coluna",
                shiny::div(class = "mon-card",
                  shiny::h5("Antes de começar"),
                  shiny::tags$ul(class = "mb-0",
                    shiny::tags$li("Defina pergunta, locais fixos e coordenadas."),
                    shiny::tags$li("Justifique frequência e duração pelos ciclos do fenômeno."),
                    shiny::tags$li("Registre método, horário, esforço e responsável.")
                  )
                ),
                shiny::div(class = "mon-card",
                  shiny::h5("Durante a coleta"),
                  shiny::tags$ul(class = "mb-0",
                    shiny::tags$li("Mantenha condições comparáveis; confira marés e defesos."),
                    shiny::tags$li("Zero é observado; ausência fica vazia, com motivo."),
                    shiny::tags$li("Anote ocorrências e mudanças de método ou equipamento.")
                  )
                ),
                shiny::div(class = "mon-card",
                  shiny::h5("Revisão mensal"),
                  shiny::tags$ul(class = "mb-0",
                    shiny::tags$li("Revise lacunas, valores inesperados e protocolo."),
                    shiny::tags$li("Considere dependência temporal e entre locais.")
                  )
                ))
              )),
              shiny::p(class = "small text-muted mb-0",
                "Este painel não ajusta modelos. Avalie autocorrelação, dependência espacial, distribuição e irregularidade. Tendência, sazonalidade e busca de muitas defasagens influenciam a correlação cruzada; seu maior pico não comprova causalidade.")
            )
          )
        )),

      bslib::nav_panel("Resumo", icon = shiny::icon("clipboard-check"),
        bslib::card_body(fillable = FALSE,
          shiny::h5("Resumo do planejamento"),
          shiny::uiOutput(ns("resumo")),
          shiny::div(class = "mon-definicoes",
            shiny::tableOutput(ns("resumo_tabela")),
            shiny::div(
              shiny::div(class = "d-flex flex-wrap gap-2",
                shiny::downloadButton(ns("baixar_excel"), "Planilha Excel (.xlsx)", class = "btn-success"),
                shiny::downloadButton(ns("baixar_word"), "Planejamento Word (.docx)", class = "btn-primary mon-download-word")),
              shiny::p(class = "small text-muted mt-2", "Este módulo planeja as coletas e exporta as tabelas. Os resultados, as datas efetivas e as ocorrências de campo serão preenchidos na planilha.")))))
    )
  )
}

# ---- Servidor ----------------------------------------------------------------

# O módulo é autossuficiente: as definições da série moram no Excel que ele
# gera, não na ficha de planejamento.
mod_monitoramento_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    # Tipo e estrutura espacial representam a mesma decisão; trocar preserva o cadastro.
    shiny::observeEvent(input$tipo_monitoramento, {
      tipo <- input$tipo_monitoramento
      if (tipo %in% c("unica", "paralelas") && !identical(input$estrutura_espacial, tipo)) {
        shiny::updateRadioButtons(session, "estrutura_espacial", selected = tipo)
      }
      if (identical(tipo, "covariavel")) shiny::updateCheckboxInput(session, "tem_covariaveis", value = TRUE)
    }, priority = 200)
    shiny::observeEvent(input$estrutura_espacial, {
      estrutura <- input$estrutura_espacial
      if (!identical(input$tipo_monitoramento, "covariavel") && !identical(input$tipo_monitoramento, estrutura)) {
        shiny::updateSelectInput(session, "tipo_monitoramento", selected = estrutura)
      }
    }, ignoreInit = TRUE)
    variante_atual <- shiny::reactive(variantes_monitoramento()[[input$tipo_monitoramento %||% "unica"]])
    figura_atual <- shiny::reactive({
      v <- variante_atual()
      paste0(v$arquivo, "_", if (identical(input$figura_monitoramento, "exemplo")) v$exemplo else "generico", ".svg")
    })
    output$monitoramento_figura <- shiny::renderUI(monitoramento_referencia_ui(figura_atual(),
      paste(variante_atual()$rotulo, "esquema ilustrativo")))
    output$monitoramento_hierarquia_espacial <- shiny::renderUI({
      tipo <- input$tipo_monitoramento %||% "unica"
      if (!((input$figura_monitoramento %||% "geral") %in% c("geral", "exemplo"))) return(NULL)
      if (tipo %in% c("paralelas", "covariavel")) return(monitoramento_painel_espacial_ui(tipo))
      shiny::tagList(
        monitoramento_hierarquia_espacial_ui(),
        if (identical(input$figura_monitoramento, "geral")) monitoramento_erros_comuns_ui()
      )
    })
    output$monitoramento_modelos <- shiny::renderUI(shiny::p(variantes_monitoramento()[[if (isTRUE(cfg()$tem_covariaveis)) "covariavel" else cfg()$variante]]$analises))
    output$monitoramento_guia <- shiny::renderUI(shiny::tagList(
      shiny::h5(variante_atual()$pergunta), shiny::p(variante_atual()$analises)))
    shiny::observeEvent(input$monitoramento_ampliar, shiny::showModal(shiny::modalDialog(
      title = variante_atual()$rotulo, size = "xl", easyClose = TRUE,
      monitoramento_referencia_ui(figura_atual(), variante_atual()$rotulo),
      footer = shiny::modalButton("Voltar ao planejamento"))))


    shiny::observeEvent(input$orientacao_unica_ampliar, shiny::showModal(shiny::modalDialog(
      title = "Série única: mudança ou tendência?", size = "xl", easyClose = TRUE,
      monitoramento_recorte_referencia(970, 1790, "Dois caminhos de análise para a série única"),
      footer = shiny::modalButton("Voltar às definições"))))

    # ---- Faixa 1: seletores de data -----------------------------------------
    # Quando a frequência é mensal, o seletor mostra mês e ano; nas demais, a data completa.
    # O valor digitado se preserva quando a frequência muda de tipo de seletor.
    padrao_inicio <- as.Date("2026-01-01")
    padrao_fim <- as.Date("2027-12-01")
    seletor_data <- function(campo, rotulo, padrao) {
      valor <- shiny::isolate(input[[campo]]) %||% padrao
      shiny::dateInput(session$ns(campo), rotulo, value = valor,
        format = "yyyy-mm-dd", language = "pt-BR")
    }
    output$ui_inicio <- shiny::renderUI(seletor_data("inicio", "Início:", padrao_inicio))
    output$ui_fim <- shiny::renderUI(seletor_data("fim", "Fim:", padrao_fim))

    # ---- Faixa 2: locais dinâmicos ------------------------------------------
    # Os valores dos campos moram num vetor reativo; o número de linhas é o tamanho dele.
    locais_vals <- shiny::reactiveVal(c("", ""))
    codigos_vals <- shiny::reactiveVal(c("P01", "P02"))
    proximo_codigo <- 3L
    ler_codigos <- function() vapply(seq_along(shiny::isolate(codigos_vals())), function(j) shiny::isolate(input[[paste0("ponto_codigo_", j)]]) %||% shiny::isolate(codigos_vals())[j], character(1))
    # Lê o que está digitado nos campos de local neste momento.
    ler_locais <- function() {
      vapply(seq_along(shiny::isolate(locais_vals())), function(j) {
        shiny::isolate(input[[paste0("local_", j)]]) %||% shiny::isolate(locais_vals())[j]
      }, character(1))
    }
    shiny::observeEvent(input$add_local, {
      if (length(locais_vals()) >= 12L) return()
      codigos_vals(c(ler_codigos(), sprintf("P%02d", proximo_codigo)))
      proximo_codigo <<- proximo_codigo + 1L
      locais_vals(c(ler_locais(), ""))
    })
    # Um observador por linha possível (limite de 12 locais).
    lapply(seq_len(12), function(i) {
      shiny::observeEvent(input[[paste0("rem_local_", i)]], {
        vals <- ler_locais()
        if (length(vals) <= 1L) return()
        codigos_vals(ler_codigos()[-i])
        locais_vals(vals[-i])
      }, ignoreInit = TRUE)
    })
    output$ui_locais <- shiny::renderUI({
      vals <- locais_vals()
      codigos <- codigos_vals()
      indices <- if (identical(input$estrutura_espacial, "unica")) 1L else seq_along(vals)
      shiny::tagList(lapply(indices, function(i) {
        shiny::div(class = "mon-linha",
          shiny::textInput(session$ns(paste0("ponto_codigo_", i)), "Código:", value = codigos[i]),
          shiny::textInput(session$ns(paste0("local_", i)),
            label = "Nome do ponto:",
            value = vals[i], placeholder = sprintf("Ponto %d", i)),
          if (length(vals) > 1L && !identical(input$estrutura_espacial, "unica")) {
            shiny::actionButton(session$ns(paste0("rem_local_", i)), "\u00d7",
              class = "btn-sm btn-outline-danger mon-rem")
          }
        )
      }))
    })

    shiny::observeEvent(input$estrutura_espacial, {
      codigos_vals(ler_codigos())
      locais_vals(ler_locais())
    }, ignoreInit = TRUE, priority = 100)

    # ---- Faixa 3: medidas dinâmicas -----------------------------------------
    # As medidas moram num quadro reativo de nome e unidade; começa com captura em kg.
    medidas_vals <- shiny::reactiveVal(data.frame(nome = "captura", unidade = "kg", nome_coluna = "", stringsAsFactors = FALSE))
    # Lê o que está digitado nos campos de medida neste momento. Campo que
    # ainda não existe na página (tela recém-aberta) mantém o valor guardado.
    ler_medidas <- function() {
      atuais <- shiny::isolate(medidas_vals())
      n <- nrow(atuais)
      ler <- function(campo, coluna) vapply(seq_len(n), function(j)
        shiny::isolate(input[[paste0(campo, j)]]) %||% atuais[[coluna]][j], character(1))
      data.frame(
        nome = ler("medida_nome_", "nome"),
        unidade = ler("medida_unidade_", "unidade"),
        nome_coluna = ler("medida_coluna_", "nome_coluna"),
        stringsAsFactors = FALSE
      )
    }
    shiny::observeEvent(input$add_medida, {
      medidas_vals(rbind(ler_medidas(), data.frame(nome = "", unidade = "", nome_coluna = "", stringsAsFactors = FALSE)))
    })
    # Um observador por linha possível (limite de 10 medidas).
    lapply(seq_len(10), function(i) {
      shiny::observeEvent(list(input[[paste0("medida_nome_", i)]], input[[paste0("medida_unidade_", i)]],
        input[[paste0("medida_coluna_", i)]]), {
        sugestao <- nome_coluna_monitoramento(input[[paste0("medida_nome_", i)]] %||% "",
          input[[paste0("medida_unidade_", i)]] %||% "")
        shiny::updateTextInput(session, paste0("medida_coluna_", i),
          placeholder = if (nzchar(sugestao)) sugestao else "Ex.: captura_kg")
        coluna <- nome_coluna_monitoramento(input[[paste0("medida_nome_", i)]] %||% "",
          input[[paste0("medida_unidade_", i)]] %||% "", input[[paste0("medida_coluna_", i)]] %||% "")
        shiny::updateCheckboxInput(session, paste0("indice_", i),
          label = paste0("calcular ", coluna, " por unidade de esforço",
            if (grepl("^captura", limpar_nome(input[[paste0("medida_nome_", i)]] %||% ""))) " (CPUE)" else ""))
      })
      shiny::observeEvent(input[[paste0("medida_coluna_", i)]], {
        atual <- input[[paste0("medida_coluna_", i)]]
        limpo <- nome_coluna_monitoramento("", "", atual)
        if (!identical(atual, limpo)) shiny::updateTextInput(session, paste0("medida_coluna_", i), value = limpo)
      }, ignoreInit = TRUE)
      shiny::observeEvent(input[[paste0("rem_medida_", i)]], {
        vals <- ler_medidas()
        if (nrow(vals) <= 1L) return()
        medidas_vals(vals[-i, , drop = FALSE])
      }, ignoreInit = TRUE)
    })
    # Ligar ou desligar o esforço redesenha as linhas, então os valores se sincronizam antes.
    shiny::observeEvent(input$tem_esforco, {
      medidas_vals(ler_medidas())
      codigos_vals(ler_codigos())
      locais_vals(ler_locais())
    }, ignoreInit = TRUE)
    output$ui_medidas <- shiny::renderUI({
      medidas_vals()
      input$tem_esforco
      vals <- shiny::isolate(medidas_vals())
      shiny::tagList(lapply(seq_len(nrow(vals)), function(i) {
        # O nome limpo da medida neste momento rotula a caixa de índice da linha.
        coluna <- nome_coluna_monitoramento(vals$nome[i], vals$unidade[i], vals$nome_coluna[i])
        shiny::div(
          shiny::div(class = "mon-respostas",
            shiny::div(class = "mon-linha mon-medida-campos",
              shiny::textInput(session$ns(paste0("medida_nome_", i)),
                label = "Medida:", value = vals$nome[i], placeholder = "Ex.: captura"),
              shiny::textInput(session$ns(paste0("medida_unidade_", i)),
                label = "Unidade:", value = vals$unidade[i], placeholder = "Ex.: kg"),
              shiny::textInput(session$ns(paste0("medida_coluna_", i)),
                label = "Nome da coluna:", value = vals$nome_coluna[i],
                placeholder = if (nzchar(coluna)) coluna else "Ex.: captura_kg"),
              if (nrow(vals) > 1L) {
                shiny::actionButton(session$ns(paste0("rem_medida_", i)), "\u00d7",
                  class = "btn-sm btn-outline-danger mon-rem")
              })
          ),
          if (identical(input$tem_esforco, "sim") && nzchar(coluna)) {
            shiny::div(class = "small mb-1", style = "margin-left: 2px;",
              shiny::checkboxInput(session$ns(paste0("indice_", i)),
                label = shiny::tags$span(
                  sprintf("calcular %s por unidade de esforço", coluna),
                  if (grepl("^captura", limpar_nome(vals$nome[i]))) shiny::tags$span(class = "text-muted", " (CPUE)")
                ),
                value = shiny::isolate(input[[paste0("indice_", i)]]) %||% FALSE)
            )
          }
        )
      }))
    })

    # Os controles dinâmicos inicializam mesmo nas subabas ainda não visitadas.
    # Assim, calendário e metodologia recebem os valores padrão do plano inteiro.
    nao_suspender(output, c("ui_inicio", "ui_fim", "ui_locais", "ui_medidas"))

    # ---- Configuração reativa -------------------------------------------------
    # Tudo o que a aba 1 define, reunido e com os nomes de coluna prontos.
    cfg <- shiny::reactive({
      shiny::req(input$inicio, input$fim, input$frequencia)
      n_med <- nrow(medidas_vals())
      c0 <- montar_config(
        inicio = input$inicio, fim = input$fim, frequencia = input$frequencia,
        horario = input$horario %||% "", hora_real = identical(input$hora_real, "sim"),
        locais_raw = vapply(seq_along(locais_vals()), function(j) input[[paste0("local_", j)]] %||% "", character(1)),
        tem_esforco = identical(input$tem_esforco, "sim"),
        unidade_esforco = input$unidade_esforco %||% "viagens",
        medidas_raw = data.frame(
          nome = vapply(seq_len(n_med), function(j) input[[paste0("medida_nome_", j)]] %||% "", character(1)),
          unidade = vapply(seq_len(n_med), function(j) input[[paste0("medida_unidade_", j)]] %||% "", character(1)),
          nome_coluna = vapply(seq_len(n_med), function(j) input[[paste0("medida_coluna_", j)]] %||% "", character(1)),
          stringsAsFactors = FALSE
        ),
        indices_marcados = vapply(seq_len(n_med), function(j) isTRUE(input[[paste0("indice_", j)]]), logical(1)),
        data_real = isTRUE(input$data_real), responsavel = isTRUE(input$responsavel)
      )
      c0$variante <- input$estrutura_espacial %||% input$tipo_monitoramento %||% "paralelas"
      c0$ponto_ids <- vapply(seq_along(locais_vals()), function(j) input[[paste0("ponto_codigo_", j)]] %||% codigos_vals()[j], character(1))
      shiny::validate(shiny::need(all(nzchar(trimws(c0$ponto_ids))) && !anyDuplicated(c0$ponto_ids), "Informe códigos de ponto únicos e não vazios."))
      # A seleção não apaga os pontos já editados; a série única usa o primeiro.
      if (identical(c0$variante, "unica")) { c0$locais <- c0$locais[1]; c0$ponto_ids <- c0$ponto_ids[1] }
      c0$observacoes <- as.integer(input$observacoes %||% 1L)
      shiny::validate(shiny::need(is.finite(c0$observacoes) && c0$observacoes >= 1 && c0$observacoes <= 10000,
        "Informe de 1 a 10000 observações por ocasião."))
      for (campo in c("sistema", "pergunta", "alcance", "tipo_medida", "tipo_observacao", "descricao_observacao", "obtencao", "padronizacao", "metodologia_editada", "selecao", "procedimento", "agregacao", "falhas")) c0[[campo]] <- input[[campo]] %||% ""
      c0$finalidades <- paste(input$finalidades, collapse = ", ")
      c0$data_real <- TRUE
      c0$tem_covariaveis <- isTRUE(input$tem_covariaveis) || (is.null(input$estrutura_espacial) && c0$variante == "covariavel")
      c0$covariaveis <- if (c0$tem_covariaveis) input$covariaveis %||% "" else ""
      c0$fontes_covariaveis <- if (c0$tem_covariaveis) input$fontes_covariaveis %||% "" else ""
      if (c0$tem_covariaveis && !is.null(input$estrutura_espacial)) {
        c0$covariaveis_cadastro <- tryCatch(linhas_monitoramento(c0$covariaveis, c("nome", "unidade", "fonte", "escala", "correspondencia", "defasagem")), error = function(e) shiny::validate(shiny::need(FALSE, conditionMessage(e))))
        if (!is.null(c0$covariaveis_cadastro)) {
          nomes <- limpar_nome(c0$covariaveis_cadastro$nome)
          shiny::validate(shiny::need(all(nzchar(nomes)) && !anyDuplicated(nomes), "Use nomes distintos para as covariáveis."))
        }
      }
      c0$janela_dias <- as.integer(input$janela_dias %||% 0L)
      c0$campanhas_individuais <- tryCatch(linhas_monitoramento(input$campanhas_individuais, c("ponto_id", "campanha_id", "data_prevista", "quantidade")), error = function(e) shiny::validate(shiny::need(FALSE, conditionMessage(e))))
      if (!is.null(input$estrutura_espacial)) c0$datas <- calendario_monitoramento(as.Date(input$inicio), as.Date(input$fim), input$frequencia, input$dia_mensal %||% 1L)
      if (isTRUE(input$irregular)) {
        datas <- trimws(unlist(strsplit(input$datas_irregulares %||% "", "[,;[:space:]]+")))
        datas <- suppressWarnings(as.Date(datas, format = "%Y-%m-%d"))
        shiny::validate(shiny::need(length(datas) > 0 && !anyNA(datas), "Informe datas válidas para o calendário irregular."))
        c0$datas <- sort(unique(datas))
        c0$frequencia_rotulo <- "Irregular"
      }
      shiny::validate(shiny::need(length(c0$datas) > 0, "Nenhuma campanha no período; confira as datas."))
      tryCatch({campanhas_monitoramento(c0); covariaveis_monitoramento(c0)}, error = function(e) shiny::validate(shiny::need(FALSE, conditionMessage(e))))
      c0

    })

    output$observacao_ajuda <- shiny::renderUI(shiny::p(class = "small", switch(input$tipo_observacao %||% "",
      campo = "Subamostras de campo descrevem a variação dentro da coleta; sua independência depende do plano.",
      tecnica = "Leituras técnicas avaliam repetibilidade da mesma amostra; não são novas unidades de campo.",
      individuo = "Identifique os indivíduos e sua seleção; podem compartilhar condições no ponto e na campanha.",
      "Descreva o registro. Nenhuma observação é classificada automaticamente como réplica independente.")))
    output$calendario_sintese <- shiny::renderUI(shiny::p(sprintf("%d campanhas · %d dias entre primeira e última · %d pontos", length(cfg()$datas), as.integer(max(cfg()$datas) - min(cfg()$datas)), length(cfg()$locais))))
    output$campanhas_preview <- DT::renderDT(DT::datatable(campanhas_monitoramento(cfg()), rownames = FALSE,
      options = list(pageLength = 10, language = idioma_tabela_monitoramento())), server = FALSE)
    output$seletor_tabela <- shiny::renderUI({
      escolhas <- c("Registros originais" = "dados", "Campanhas por ponto" = "campanhas")
      cvs <- covariaveis_monitoramento(cfg())
      if (length(cvs)) escolhas <- c(escolhas, stats::setNames(names(cvs), vapply(seq_along(cvs), function(i) paste0("Covariável: ", cfg()$covariaveis_cadastro$nome[i]), character(1))))
      atual <- shiny::isolate(input$tabela_escolhida) %||% "dados"
      shiny::selectInput(session$ns("tabela_escolhida"), "Tabela para consultar:", escolhas, selected = if (atual %in% escolhas) atual else "dados")
    })
    output$covariaveis_tabelas <- shiny::renderUI(shiny::p(class = "small", "Todas as tabelas têm paginação e são exportadas integralmente. Covariáveis comuns a uma campanha aparecem uma vez por campanha. Quantidade zero permanece no cadastro de campanhas."))
    output$ui_desenho <- shiny::renderUI({
      shiny::div(style = "width:100%", esquema_monitoramento_svg(cfg()))
    })
    output$ui_protocolo_medidas <- shiny::renderUI({
      shiny::plotOutput(session$ns("desenho"), height = paste0(430 + 65 * length(cfg()$locais), "px"))
    })
    output$desenho <- shiny::renderPlot(desenhar_plano_monitoramento(cfg()),
      width = 2400, height = function() 2 * (430 + 65 * length(cfg()$locais)), res = 220)
    # Os seletores conservam o ano enquanto ele pertencer ao novo período.
    seletor_ano <- function(campo) {
      anos <- unique(format(cfg()$datas, "%Y"))
      atual <- shiny::isolate(input[[campo]])
      shiny::selectInput(session$ns(campo), "Ano do calendário:", choices = anos,
        selected = if (!is.null(atual) && atual %in% anos) atual else anos[1], width = "180px")
    }
    output$ui_ano_calendario <- shiny::renderUI(seletor_ano("ano_calendario"))
    output$ui_ano_locais <- shiny::renderUI(seletor_ano("ano_locais"))
    ano_do_plano <- function(campo) {
      anos <- unique(format(cfg()$datas, "%Y"))
      atual <- input[[campo]]
      if (!is.null(atual) && atual %in% anos) atual else anos[1]
    }
    output$calendario <- shiny::renderPlot({
      desenhar_calendario_monitoramento(cfg(), ano_do_plano("ano_calendario"))
    }, width = 2000, height = 440, res = 200)
    output$ui_desenho_locais <- shiny::renderUI({
      shiny::plotOutput(session$ns("desenho_locais"), height = paste0(230 + 60 * length(cfg()$locais), "px"))
    })
    output$desenho_locais <- shiny::renderPlot({
      desenhar_calendario_monitoramento(cfg(), ano_do_plano("ano_locais"), por_local = TRUE)
    }, width = 2000, height = function() 2 * (230 + 60 * length(cfg()$locais)), res = 200)
    shiny::observeEvent(input$preparar_minuta, {
      c0 <- cfg(); c0$metodologia_editada <- ""
      shiny::updateTextAreaInput(session, "metodologia_editada", value = paste(conteudo_metodologia_monitoramento(c0)$paragrafos, collapse = "\n\n"))
    })
    metodologia_paineis <- shiny::reactive({
      conteudo <- conteudo_metodologia_monitoramento(cfg())
      n <- ceiling(length(conteudo$paragrafos) / 2)
      list(esquerda = shiny::div(class = "mon-coluna",
        shiny::div(class = "mon-card", shiny::h5("Texto metodológico previsto"),
          lapply(head(conteudo$paragrafos, n), shiny::p))),
        direita = shiny::div(class = "mon-coluna",
          shiny::div(class = "mon-card", shiny::h5("Protocolo e interpretação"),
            lapply(tail(conteudo$paragrafos, -n), shiny::p)),
          shiny::tags$details(shiny::tags$summary("Protocolo a completar e cuidados"),
            lapply(c(conteudo$protocolo, conteudo$revisao), shiny::p))))
    })
    output$metodologia <- shiny::renderUI(shiny::div(class = "mon-definicoes",
      metodologia_paineis()$esquerda, metodologia_paineis()$direita))
    output$metodologia_esquerda <- shiny::renderUI(metodologia_paineis()$esquerda)
    output$metodologia_direita <- shiny::renderUI(metodologia_paineis()$direita)
    output$resumo_tabela <- shiny::renderTable({
      c0 <- cfg()
      data.frame(Item = c("Pontos monitorados", "Campanhas", "Observações por combinação (padrão)", "Registros previstos", "Medidas", "Índices"),
        Quantidade = c(contagem_monitoramento(c0), nrow(c0$medidas), nrow(c0$indices)))
    }, striped = TRUE, bordered = TRUE, spacing = "s", rownames = FALSE)

    # ---- Resumo ao vivo --------------------------------------------------------
    output$resumo <- shiny::renderUI({
      c0 <- cfg()
      n_datas <- length(c0$datas)
      duracao_dias <- as.numeric(max(c0$datas) - min(c0$datas))
      shiny::tagList(
        shiny::p(class = "mb-1", shiny::tags$b(
          sprintf("%d datas (ocasiões) · %d pontos · %d linhas (registros previstos)", n_datas, length(c0$locais), unname(contagem_monitoramento(c0)["registros"])))),
        shiny::p(sprintf("%d combinações ponto–campanha; %d registros originais. Um resumo por combinação pode produzir até %d valores por variável, conforme a regra definida; não é calculado neste módulo.", nrow(campanhas_monitoramento(c0)), contagem_monitoramento(c0)["registros"], sum(campanhas_monitoramento(c0)$quantidade > 0))),
        shiny::p(class = "small", sprintf("%d observações como quantidade padrão por ponto e campanha; %d registros esperados, considerando exceções. Registros não equivalem a réplicas independentes. A tendência e sazonalidade exigem duração e frequência adequadas.", c0$observacoes, contagem_monitoramento(c0)["registros"]))
      )
    })

    # ---- Aba 2: tabela completa e download --------------------------------------
    # A tabela aparece inteira, paginada pelo DT, com as células vazias como no
    # Excel. Como é uma tabela de planejamento (poucas milhares de linhas no
    # máximo), o DT roda no cliente, sem idas ao servidor a cada página.
    output$tabela <- DT::renderDT({
      c0 <- cfg()
      tab <- tabela_plano_monitoramento(c0)
      escolha <- input$tabela_escolhida %||% "dados"
      if (escolha == "campanhas") tab <- campanhas_monitoramento(c0)
      else if (escolha != "dados" && escolha %in% names(covariaveis_monitoramento(c0))) tab <- covariaveis_monitoramento(c0)[[escolha]]
      DT::datatable(tab, rownames = FALSE, options = list(
        pageLength = 10, lengthMenu = c(1, 3, 5, 10, 12, 24, 48, 96), scrollX = TRUE,
        language = idioma_tabela_monitoramento()
      ))
    }, server = FALSE)

    # O download entrega as abas dados e metadados, sem nenhuma validação que impeça.
    output$baixar_excel <- shiny::downloadHandler(
      filename = function() paste0("monitoramento_serie_", format(Sys.Date(), "%Y-%m-%d"), ".xlsx"),
      content = function(file) {
        c0 <- cfg()
        tab <- tabela_plano_monitoramento(c0)
        escrever_excel(file, tab, montar_metadados(c0), c0$indices)
      }
    )
    output$baixar_word <- shiny::downloadHandler(
      filename = function() paste0("planejamento_monitoramento_", format(Sys.Date(), "%Y-%m-%d"), ".docx"),
      content = function(file) escrever_word_monitoramento(file, cfg())
    )
    nao_suspender(output, c("ui_desenho", "ui_protocolo_medidas", "ui_desenho_locais", "metodologia_esquerda", "metodologia_direita"))
  })
}
