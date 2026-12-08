# Executar da raiz de TRILHA. Conferência dos seis estudos do compêndio,
# adaptados ao cadastro existente, sem respostas simuladas ou análise automática.
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
exemplos <- exemplos_transversal()
pdf <- exemplos[vapply(exemplos, function(e) !is.null(e$codigo_pdf), logical(1))]
stopifnot(length(exemplos) == 11L, length(pdf) == 6L,
  identical(vapply(pdf, function(e) e$codigo_pdf, character(1)),
    stats::setNames(paste0("E", 1:6), paste0("pdf_e", 1:6))),
  all(c("peixes", "agua", "ostras", "sitios", "ocasioes") %in% names(exemplos)))
# Os casos do PDF compartilham estruturas; não são seis fatores/delineamentos.
stopifnot(identical(vapply(pdf, function(e) e$variante, character(1)),
  stats::setNames(c(rep("um_fator", 3), "dois_fatores", rep("sitios_categorias", 2)), names(pdf))),
  identical(vapply(pdf, function(e) sum(e$uas), integer(1)),
    stats::setNames(c(75L, 120L, 80L, 120L, 24L, 30L), names(pdf))))
for (e in exemplos) {
  niveis <- length(strsplit(e$campos$fator_niveis, ",", fixed = TRUE)[[1]])
  if (e$variante == "dois_fatores") niveis <- niveis * length(strsplit(e$campos$fator2_niveis, ",", fixed = TRUE)[[1]])
  if (e$variante == "tempo_fator") niveis <- niveis * length(strsplit(e$campos$ocasioes_transversal, ",", fixed = TRUE)[[1]])
  stopifnot(length(e$uas) == niveis, length(e$pools) == niveis,
    all(e$uas >= 1L), all(e$pools >= 1L),
    !anyDuplicated(names(e$respostas)), length(e$respostas) >= 1L,
    is.null(e$campos$analises_previstas), is.null(e$campos$analise_planejada_transversal))
  if (!is.null(e$sitios)) {
    codigos <- lapply(e$sitios, function(x) trimws(strsplit(x, ",", fixed = TRUE)[[1]]))
    stopifnot(length(codigos) == niveis, all(lengths(codigos) == e$uas),
      !anyDuplicated(unlist(codigos)))
  }
}
# A adaptação não trata indivíduos como áreas nem demarcação como tratamento.
stopifnot(pdf$pdf_e2$campos$fator_nome == "area",
  pdf$pdf_e2$campos$comparacao_ambiental == "especificos",
  pdf$pdf_e6$campos$tipo_unidade == "estacao",
  names(pdf$pdf_e4$respostas) == "resposta_fisiologica",
  pdf$pdf_e4$respostas[[1]] == "a definir")
cat("OK: seis estudos, onze exemplos editáveis, distribuição por estrutura, quantidades e códigos coerentes\n")
