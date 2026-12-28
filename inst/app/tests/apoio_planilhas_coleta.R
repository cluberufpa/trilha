# Baixa, preenche e importa de volta a planilha de coleta de cada delineamento.
# Usado por test_planilhas_coleta_experimentais.R e test_planilhas_coleta_observacionais.R.

# Preenche como um aluno cuidadoso: um valor em cada resposta, a data em que
# mediu; o que é opcional (observações, motivo de ausência) fica em branco.
coleta_preencher <- function(origem, aba, respostas) {
  d <- as.data.frame(readxl::read_excel(origem, sheet = aba))
  faltam <- setdiff(respostas, names(d))
  if (length(faltam)) stop("sem coluna para a resposta: ", paste(faltam, collapse = ", "))
  set.seed(1)
  for (r in respostas) d[[r]] <- round(rnorm(nrow(d), 25, 3), 1)
  for (r in grep("^data($|_coleta|_real|_medicao)", names(d), value = TRUE)) if (all(is.na(d[[r]]))) d[[r]] <- as.Date("2026-10-15") + seq_len(nrow(d)) %/% 7
  destino <- tempfile(fileext = ".xlsx")
  writexl::write_xlsx(stats::setNames(list(d), aba), destino)
  destino
}

coleta_conferir <- function(arquivo, aba) {
  info <- list(source = "local", file_name = "coleta.xlsx", datapath = arquivo, excel_sheet = aba, vazios = TRUE)
  info$linha_cabecalho <- importacao_linha_sugerida(info)
  lido <- importacao_ler(info)
  c(lido, list(itens = importacao_conferir(lido$df, lido$relato, lido$info)$itens))
}

falhas <- character(); contagem <- 0L

conferir <- function(caso, arquivo, aba = "coleta", respostas, linhas = NULL) {
  r <- tryCatch({
    lido <- coleta_conferir(coleta_preencher(arquivo, aba, respostas), aba)
    c(vapply(lido$itens, function(i) paste0(i$id, ": ", i$problema), character(1)),
      if (length(lido$relato$avisos)) paste("aviso:", lido$relato$avisos),
      if (!all(vapply(lido$df[respostas], is.numeric, logical(1)))) "resposta não ficou numérica",
      if (!is.null(linhas) && nrow(lido$df) != linhas) sprintf("%d linhas no lugar de %d", nrow(lido$df), linhas))
  }, error = function(e) paste("ERRO:", conditionMessage(e)))
  contagem <<- contagem + 1L
  if (length(r)) falhas <<- c(falhas, paste0(caso, " > ", r))
  cat(if (length(r)) "[x]" else "[ok]", caso, "\n")
}

fechar <- function() {
  if (length(falhas)) { cat(unique(falhas), sep = "\n"); stop(length(unique(falhas)), " ponto(s) na importação das planilhas de coleta") }
  cat("OK:", contagem, "planilhas de coleta baixadas, preenchidas e importadas sem ponto a corrigir.\n")
}
