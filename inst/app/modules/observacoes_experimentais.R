# Camada de observações: expande a coleta sem participar da casualização.
experimental_observacoes <- function(k = 1, t = 1, unidade = "peixe", rotulos = "", reversivel = FALSE, colunas = character()) {
  limitar <- function(x, maximo) {
    n <- suppressWarnings(as.numeric(x)[1])
    if (!length(n) || !is.finite(n)) return(1L)
    as.integer(max(1, min(maximo, floor(n))))
  }
  k <- if (reversivel) 1L else limitar(k, 30)
  t <- if (reversivel) 1L else limitar(t, 12)
  if (is.null(unidade) || !length(unidade) || is.na(unidade[1]) || !nzchar(trimws(unidade[1]))) unidade <- "peixe"
  unidade <- trimws(unidade[1])
  coluna <- paste0(toupper(substr(unidade, 1, 1)), substring(unidade, 2))
  # Protege os identificadores que já vieram do delineamento.
  if (is.element(tolower(coluna), tolower(c(colunas, "Avaliação")))) coluna <- paste("Observação:", coluna)
  coluna <- tail(make.unique(c(colunas, "Avaliação", coluna)), 1)
  padrao <- paste("Avaliação", seq_len(t))
  informados <- trimws(unlist(strsplit(if (is.null(rotulos)) "" else rotulos, ",", fixed = TRUE)))
  informados <- informados[nzchar(informados)]
  invalido <- t > 1 && length(informados) > 0 && (length(informados) != t || anyDuplicated(tolower(informados)) > 0)
  nomes <- if (t > 1 && length(informados) == t && !invalido) informados else padrao
  list(k = k, t = t, unidade = unidade, coluna = coluna, rotulos = nomes, ativa = k > 1 || t > 1,
    aviso = if (invalido) sprintf("Informe %d rótulos distintos, separados por vírgula. Usando Avaliação 1 a %d.", t, t) else "")
}

experimental_expandir_observacoes <- function(base, opcoes) {
  if (!isTRUE(opcoes$ativa)) return(base)
  # Avaliação primeiro; dentro dela, a ordem física das UEs e depois a observação.
  indice <- rep(rep(seq_len(nrow(base)), each = opcoes$k), times = opcoes$t)
  dados <- base[indice, , drop = FALSE]
  rownames(dados) <- NULL
  if (opcoes$t > 1) dados <- cbind(data.frame(Avaliação = rep(opcoes$rotulos, each = nrow(base) * opcoes$k), check.names = FALSE), dados)
  if (opcoes$k > 1) dados[[opcoes$coluna]] <- rep(seq_len(opcoes$k), times = nrow(base) * opcoes$t)
  dados
}

experimental_resumo_observacoes <- function(plano) {
  o <- plano$observacoes
  if (is.null(o) || !isTRUE(o$ativa)) return("")
  paste(sprintf("%d observação(ões) por UE (%s)", o$k, o$unidade), sprintf("%d avaliação(ões): %s", o$t, paste(o$rotulos, collapse = ", ")), sep = " · ")
}

experimental_repeticoes_observacoes <- function(plano) {
  o <- plano$observacoes
  if (is.null(o) || o$k <= 1) return("")
  n <- as.integer(table(plano$df$Tratamento))
  r <- if (length(unique(n)) == 1) as.character(n[1]) else paste(range(n), collapse = "–")
  total <- if (length(unique(n)) == 1) as.character(n[1] * o$k) else paste(range(n * o$k), collapse = "–")
  paste0("Repetições = ", r, ", não ", total, ". Contam-se UEs por tratamento, não indivíduos ou amostras (", o$unidade, ").",
    if (identical(plano$design_type, "split_plot")) " Para o fator principal, as réplicas são as parcelas; preserve os dois níveis de casualização." else "")
}

experimental_abas_avaliacoes <- function(dados, opcoes) {
  # Nomes válidos e distintos no Excel, mantendo os rótulos completos nos dados.
  nomes <- opcoes$rotulos
  for (caractere in c("[", "]", ":", "*", "?", "/", "\\")) nomes <- gsub(caractere, "-", nomes, fixed = TRUE)
  nomes <- gsub("^'+|'+$", "", trimws(nomes))
  nomes[!nzchar(nomes)] <- "Avaliação"
  usados <- "todas"
  for (i in seq_along(nomes)) {
    candidato <- substr(nomes[i], 1, 31); sufixo <- 1L
    while (is.element(tolower(candidato), usados)) {
      cauda <- paste0(" (", sufixo, ")")
      candidato <- paste0(substr(nomes[i], 1, 31 - nchar(cauda)), cauda); sufixo <- sufixo + 1L
    }
    nomes[i] <- candidato; usados <- c(usados, tolower(candidato))
  }
  abas <- lapply(opcoes$rotulos, function(rotulo) dados[dados$Avaliação == rotulo, , drop = FALSE])
  names(abas) <- nomes
  c(abas, list(Todas = dados))
}

# Mantém as tabelas tidy e registra o cabeçalho nas páginas impressas do Excel.
experimental_escrever_xlsx <- function(abas, arquivo, plano = NULL) {
  da_coleta <- names(abas) == "coleta" | vapply(abas, function(a) "Avaliação" %in% names(a), logical(1))
  abas[da_coleta] <- lapply(abas[da_coleta], planejamento_tipos_excel)
  writexl::write_xlsx(abas, arquivo)
  if (is.null(plano$observacoes) || !isTRUE(plano$observacoes$ativa)) return(invisible(arquivo))
  pasta <- tempfile("cabecalho_coleta_"); dir.create(pasta)
  on.exit(unlink(pasta, recursive = TRUE), add = TRUE)
  utils::unzip(arquivo, exdir = pasta)
  cabecalho <- paste(experimental_tipo_info(plano$design_type)$sigla, plano$disposicao, paste("Semente:", plano$seed), experimental_resumo_observacoes(plano), sep = " · ")
  # O cabeçalho impresso tem limite de 255 caracteres; os rótulos completos ficam na coluna Avaliação.
  cabecalho <- substr(cabecalho, 1, 240)
  cabecalho <- htmltools::htmlEscape(gsub("&", "&&", cabecalho, fixed = TRUE))
  for (xml in list.files(file.path(pasta, "xl", "worksheets"), pattern = "^sheet[0-9]+[.]xml$", full.names = TRUE)) {
    conteudo <- paste(readLines(xml, warn = FALSE, encoding = "UTF-8"), collapse = "")
    conteudo <- sub("</worksheet>", paste0("<headerFooter><oddHeader>&amp;C", cabecalho, "</oddHeader></headerFooter></worksheet>"), conteudo, fixed = TRUE)
    writeLines(conteudo, xml, useBytes = TRUE)
  }
  novo <- tempfile(fileext = ".xlsx")
  on.exit(unlink(novo), add = TRUE)
  zip::zipr(novo, files = list.files(pasta, all.files = TRUE, no.. = TRUE), root = pasta)
  if (!file.copy(novo, arquivo, overwrite = TRUE)) stop("Não foi possível salvar a ficha Excel.")
  invisible(arquivo)
}
