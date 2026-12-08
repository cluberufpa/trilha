# Execute na raiz: Rscript --vanilla inst/app/tests/test_subamostras_tempo.R
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
setwd("inst/app")
library(shiny)
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
out <- "../../outputs/subamostras-tempo"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
padrao <- experimental_observacoes()
b <- data.frame(UE = 1:3, Tratamento = c("A", "B", "C"))
stopifnot(identical(experimental_expandir_observacoes(b, padrao), b), !padrao$ativa,
  experimental_observacoes(100, 100)$k == 30, experimental_observacoes(0, NA)$t == 1,
  experimental_observacoes(5, 3, rotulos = "Dia 0, Dia 30")$aviso != "",
  identical(experimental_observacoes(5, 3, rotulos = "Dia 0, Dia 30")$rotulos, paste("Avaliação", 1:3)),
  !experimental_observacoes(5, 3, reversivel = TRUE)$ativa,
  experimental_observacoes(unidade = "UE", colunas = names(b))$coluna != "UE")
n <- experimental_observacoes(5, 3, rotulos = "Todas, A/B, a:b")
x <- experimental_expandir_observacoes(b, n)
a <- experimental_abas_avaliacoes(x, n)
stopifnot(length(a) == 4, !anyDuplicated(tolower(names(a))), tail(names(a), 1) == "Todas", !any(grepl("[/]", names(a))))
integrados <- new.env(parent = emptyenv())
for (tipo in c("DIC", "DBC", "DQL", "fatorial", "fatorial_dbc", "split_plot")) testServer(mod_experimental_design_server, {
  session$setInputs(design_type = tipo, response_var = "Peso, Comprimento", seed = 42,
    dic_factor_name = "Ração", dic_levels = "A, B, C", dic_reps = 4,
    dbc_factor_name = "Ração", dbc_levels = "A, B, C", dbc_blocks = 4,
    dql_factor_name = "Ração", dql_levels = "A, B, C", dql_aplicacao = "espacial",
    fat_factor_a_name = "Ração", fat_factor_a_levels = "A1, A2", fat_factor_b_name = "Densidade", fat_factor_b_levels = "B1, B2, B3", fat_reps = 3, fat_blocks = 3,
    sp_factor_main_name = "Manejo", sp_factor_main_levels = "A1, A2", sp_factor_sub_name = "Ração", sp_factor_sub_levels = "B1, B2, B3", sp_blocks = 3,
    observacoes_ue = 1, avaliacoes_tempo = 1, btn_generate = 1)
  session$flushReact()
  inicial <- plano_apresentado(); sorteio <- delineamento_rv()$df
  stopifnot(identical(inicial$coleta_espacial, inicial$coleta_planejada))
  rng <- .Random.seed
  session$setInputs(avaliacoes_tempo = 3, rotulos_avaliacoes = "")
  session$flushReact()
  temporal <- plano_apresentado()
  stopifnot(nrow(temporal$coleta_planejada) == nrow(sorteio) * 3, !is.element("Peixe", names(temporal$coleta_planejada)), identical(temporal$geometria$dados, inicial$geometria$dados), identical(temporal$df, sorteio))
  session$setInputs(avaliacoes_tempo = 1)
  session$flushReact()
  session$setInputs(observacoes_ue = 5, unidade_observada = "peixe")
  session$flushReact()
  p <- plano_apresentado()
  stopifnot(identical(sorteio, p$df), identical(rng, .Random.seed), identical(inicial$geometria$dados, p$geometria$dados), nrow(p$coleta_planejada) == nrow(sorteio) * 5)
  if (tipo == "DBC") stopifnot(nrow(p$coleta_planejada) == 60, grepl("Repetições = 4, não 20", experimental_repeticoes_observacoes(p), fixed = TRUE))
  session$setInputs(avaliacoes_tempo = 3, rotulos_avaliacoes = "Dia 0, Dia 30, Dia 60", seed = 99)
  session$flushReact(); p <- plano_apresentado()
  stopifnot(identical(p$df, sorteio), p$seed == 42, identical(inicial$geometria$dados, p$geometria$dados), nrow(p$coleta_planejada) == nrow(sorteio) * 15,
    identical(p$coleta_planejada$Peixe[1:10], rep(1:5, 2)), identical(unique(p$coleta_planejada$Avaliação), c("Dia 0", "Dia 30", "Dia 60")))
  if (tipo == "DBC") stopifnot(nrow(p$coleta_planejada) == 180)
  integrados[[tipo]] <- p
  if (tipo == "DQL") {
    session$setInputs(dql_aplicacao = "reversivel"); session$flushReact()
    stopifnot(!plano_apresentado()$observacoes$ativa, identical(plano_apresentado()$coleta_planejada, plano_apresentado()$coleta_espacial), nrow(plano_apresentado()$coleta_planejada) == 9)
  }
})
for (tipo in ls(integrados)) {
  p <- integrados[[tipo]]; rv <- reactiveVal(p)
  testServer(mod_planejamento_variaveis_server, args = list(delineamento_rv = rv, em_colunas = TRUE), {
    # Os campos antigos não podem duplicar a expansão definida no croqui.
    session$setInputs(n_variaveis = 2, nome_1 = "Peso", nome_2 = "Comprimento", relacao_ue = "subunidade", caminho_subunidade = "hierarquico", n_subunidades = 20, medidas_repetidas = "sim", ocasioes = "X, Y", unidade = "tanque")
    session$flushReact()
    stopifnot(nrow(planilha()) == nrow(p$coleta_planejada), all(is.na(planilha()$peso)), length(abas_planilha()) == 4,
      identical(ficha_analise()$hierarquia$subamostra_coluna, "Peixe"), identical(ficha_analise()$hierarquia$momentos, p$observacoes$rotulos), is.null(ficha_analise()$analise_sugerida))
    if (tipo == "split_plot") stopifnot(ficha_analise()$hierarquia$unidade_fator_principal == "Parcela")
    arquivo <- file.path(out, paste0(tipo, ".xlsx"))
    experimental_escrever_xlsx(abas_planilha(), arquivo, p)
    stopifnot(identical(readxl::excel_sheets(arquivo), c("Dia 0", "Dia 30", "Dia 60", "Todas")), nrow(readxl::read_excel(arquivo, sheet = "Todas")) == nrow(planilha()), nrow(readxl::read_excel(arquivo, sheet = "Dia 30")) == nrow(p$df) * 5)
    pasta <- tempfile(); dir.create(pasta); utils::unzip(arquivo, exdir = pasta)
    xml <- paste(readLines(file.path(pasta, "xl/worksheets/sheet1.xml"), warn = FALSE, encoding = "UTF-8"), collapse = "")
    stopifnot(grepl("oddHeader", xml), grepl("Semente: 42", xml, fixed = TRUE), grepl("5 observação", xml, fixed = TRUE))
    unlink(pasta, recursive = TRUE)
    conteudo <- metodologia_conteudo()
    stopifnot(any(grepl("5 indivíduos", conteudo$coleta)), any(grepl("3 momentos", conteudo$coleta)), !conteudo$gaussiano)
    if (tipo == "DBC") {
      docx <- file.path(out, "DBC-metodologia.docx")
      metodologia_dic_exportar_docx(conteudo, docx)
      lido <- officer::docx_summary(officer::read_docx(docx))$text
      stopifnot(any(grepl("cinco peixes", lido)), any(grepl("Dia 0, Dia 30 e Dia 60", lido)))
    }
  })
  # Confere a quantidade de pontos sem depender da escala do desenho.
  for (k in c(2, 5, 8, 12, 30)) {
    o <- p$observacoes; o$k <- k
    g <- plotar_disposicao(p$geometria, observacoes = o)
    pontos <- Filter(function(camada) inherits(camada$geom, "GeomPoint"), g$layers)
    stopifnot(length(pontos) == 1, nrow(pontos[[1]]$data) == nrow(p$df) * if (k > 8) 3 else k)
    if (is.element(k, c(5, 8, 12))) ggplot2::ggsave(file.path(out, paste0(tipo, "-k", k, ".png")), g, width = 8, height = 5.7, dpi = 96, bg = "white")
  }
}
cat("OK: seis delineamentos; DBC 60/180 registros; sorteio/RNG/geometria preservados; 4 abas Excel; hierarquia e Word condicionais.\n")
