# Executar na raiz com locale UTF-8, como nos demais testes de planejamento.
setwd("inst/app")
library(shiny)
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/escolhas_distancia.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
stopifnot(grepl("exp-grade", as.character(mod_experimental_design_ui("legado")), fixed = TRUE))
planos <- list(
  DBC = gerar_delineamento_dbc("Ração", c("A", "B", "C"), 4, 4, 3, 2027, "Peso"),
  DQL = gerar_delineamento_dql("Ração", c("A", "B", "C", "D"), 2027, "Peso"),
  fatorial = gerar_delineamento_fatorial("Ração", c("A1", "A2"), "Densidade", c("B1", "B2", "B3"), 3, 6, 3, 2027, "Peso"),
  split_plot = gerar_delineamento_split_plot("Manejo", c("A1", "A2"), "Ração", c("B1", "B2", "B3"), 3, 3, 6, 2027, "Peso"))
stopifnot(all(table(planos$DBC$df$Bloco, planos$DBC$df$Tratamento) == 1),
  all(table(planos$DQL$df$Linha, planos$DQL$df$Tratamento) == 1),
  all(table(planos$DQL$df$Coluna, planos$DQL$df$Tratamento) == 1),
  all(table(planos$fatorial$df$Fator_A, planos$fatorial$df$Fator_B) == 3),
  identical(planos$fatorial$df$Tratamento, paste0(planos$fatorial$df$Fator_A, " × ", planos$fatorial$df$Fator_B)),
  length(unique(planos$split_plot$df$Parcela)) == 6,
  !anyDuplicated(planos$split_plot$df$Subparcela),
  all(table(planos$split_plot$df$Parcela, planos$split_plot$df$Fator_Sub) == 1),
  gerar_delineamento_split_plot("A", c("a", "b"), "B", c("x", "y"), 3, 1, 1, 42)$error)

for (tipo in names(planos)) {
  res <- planos[[tipo]]
  res$design_type <- tipo
  plano <- reactiveVal(res)
  respostas <- reactiveVal("Peso, Comprimento, Sobrevivência")
  testServer(mod_planejamento_variaveis_server,
    args = list(delineamento_rv = plano, em_colunas = TRUE, respostas_rv = respostas), {
      session$setInputs(n_variaveis = 3, unidade = "tanque", relacao_ue = "ue", medidas_repetidas = "nao")
      session$flushReact()
      stopifnot(nrow(planilha()) == nrow(res$df), all(especificacao()$papel == "Resposta"),
        all(setdiff(names(res$df), c("Peso", "Rotulo", "Cor")) %in% names(planilha())),
        all(c("peso", "comprimento", "sobrevivencia") %in% names(planilha())),
        is.null(ficha_analise()$analise_sugerida))
      session$setInputs(unidade_1 = "g", descricao_1 = "Massa final por unidade", reduzido_1 = "massa_final")
      session$flushReact()
      respostas("Sobrevivência, Peso, Comprimento")
      session$flushReact()
      stopifnot(especificacao()$nome_reduzido[[2]] == "massa_final", especificacao()$unidade[[2]] == "g")
      texto <- metodologia_conteudo()
      stopifnot(texto$gaussiano, grepl("Peso", texto$relato), texto$sigla == experimental_tipo_info(tipo)$sigla)
      if (tipo == "split_plot") stopifnot(grepl("6 parcelas principais e 18 subparcelas", texto$relato, fixed = TRUE))
      arquivo <- tempfile(fileext = ".docx")
      metodologia_dic_exportar_docx(texto, arquivo)
      word <- officer::docx_summary(officer::read_docx(arquivo))$text
      stopifnot(all(is.element(c(unname(texto$secoes$texto), texto$modelo$equacao, texto$pressupostos_metodo), word)))
      unlink(arquivo)
      arquivo <- tempfile(fileext = ".xlsx")
      writexl::write_xlsx(abas_planilha(), arquivo)
      coleta <- readxl::read_excel(arquivo, sheet = "coleta")
      stopifnot(nrow(coleta) == nrow(res$df), all(names(planilha()) %in% names(coleta)))
      unlink(arquivo)
      session$setInputs(medidas_repetidas = "sim", ocasioes = "0, 30 dias")
      stopifnot(!metodologia_conteudo()$gaussiano, nrow(planilha()) == 2 * nrow(res$df))
    })
  temas <- conceitos_experimentais(tipo)
  stopifnot(length(temas) == if (tipo == "DQL") 10L else 8L, all(vapply(temas, function(x) length(x$pontos) >= 3, logical(1))))
  cat("OK:", tipo, "— sorteio, identificadores, respostas, metadados, Word, Excel, medições e conceitos.\n")
}

for (tipo in names(planos)) testServer(mod_experimental_design_server, {
  session$setInputs(design_type = tipo, response_var = "Peso", seed = 2027,
    dbc_factor_name = "Ração", dbc_levels = "A, B, C", dbc_blocks = 4, dbc_nrows = 4, dbc_ncols = 3,
    dql_factor_name = "Ração", dql_levels = "A, B, C",
    fat_factor_a_name = "Ração", fat_factor_a_levels = "A1, A2", fat_factor_b_name = "Densidade", fat_factor_b_levels = "B1, B2, B3", fat_reps = 3, fat_nrows = 6, fat_ncols = 3,
    sp_factor_main_name = "Manejo", sp_factor_main_levels = "A1, A2", sp_factor_sub_name = "Ração", sp_factor_sub_levels = "B1, B2, B3", sp_blocks = 3, sp_nrows = 3, sp_ncols = 6, btn_generate = 1)
  session$flushReact()
  df <- delineamento_rv()$df
  session$setInputs(response_var = "Peso, Comprimento, PESO")
  session$flushReact()
  stopifnot(identical(delineamento_rv()$response_var, c("Peso", "Comprimento")),
    identical(df[, setdiff(names(df), "Peso")], delineamento_rv()$df[, setdiff(names(df), "Peso")]))
})
cat("OK: os quatro delineamentos atualizam respostas sem novo sorteio.\n")
