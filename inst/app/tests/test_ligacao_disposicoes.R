# Execute na raiz: Rscript --vanilla inst/app/tests/test_ligacao_disposicoes.R
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
setwd("inst/app")
library(shiny)
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
dir.create("../../outputs/disposicoes-integradas", recursive = TRUE, showWarnings = FALSE)
planos <- list(
  DIC = gerar_delineamento_dic("Ração", c("A", "B", "C"), 4, 4, 3, 42, "Peso"),
  DBC = gerar_delineamento_dbc("Ração", c("A", "B", "C"), 4, 4, 3, 42, "Peso"),
  DQL = gerar_delineamento_dql("Ração", c("A", "B", "C"), 42, "Peso"),
  fatorial = gerar_delineamento_fatorial("Ração", c("A1", "A2"), "Densidade", c("B1", "B2", "B3"), 3, 6, 3, 42, "Peso"),
  superficie = planejar_sup_sortear(list(fator_a_name = "Temperatura", fator_a_unidade = "°C", fator_a_levels = planejar_sup_niveis(22, 27),
    fator_b_name = "Proteína", fator_b_unidade = "%", fator_b_levels = planejar_sup_niveis(28, 40), reps = 2, seed = 42), "Peso"),
  fatorial_dbc = gerar_delineamento_fatorial_dbc("Ração", c("A1", "A2"), "Densidade", c("B1", "B2", "B3"), 3, 42, "Peso"),
  split_plot = gerar_delineamento_split_plot("Manejo", c("A1", "A2"), "Ração", c("B1", "B2", "B3"), 3, 3, 6, 42, "Peso"))
stopifnot(nrow(experimental_compatibilidade()) == 7L,
  identical(planos$DBC$df$Tratamento, c("A","C","B","A","B","C","B","C","A","C","B","A")),
  all(table(planos$fatorial_dbc$df$Bloco, planos$fatorial_dbc$df$Tratamento) == 1))
for (tipo in names(planos)) {
  p <- planos[[tipo]]; p$design_type <- tipo; planos[[tipo]] <- p
  u <- experimental_unidades_disposicao(p)
  meta <- experimental_metadados_disposicao(p)
  antes <- p$df
  for (disposicao in disposicoes_catalogo()$id) {
    if (meta$estados[[disposicao]]$estado == "indisponivel") next
    z <- dispor_unidades(u, disposicao, meta, list(linhas = p$nrows, colunas = p$ncols, n_estruturas = 4))
    coleta <- experimental_coleta_espacial(p, z)
    stopifnot(identical(p$df, antes), identical(u$ue_sorteada, p$df$UE), identical(coleta$Tratamento, p$df$Tratamento[match(z$dados$ue_sorteada[order(z$dados$ue)], p$df$UE)]))
    if (tipo == "split_plot") {
      stopifnot(all(is.element(c("Parcela", "Manejo", "Ração", "Subparcela"), names(coleta))))
      for (parcela in unique(z$dados$parcela)) {
        q <- z$dados[z$dados$parcela == parcela, ]
        stopifnot(length(unique(q$y)) == 1L)
      }
    }
    if (is.element(tipo, c("fatorial", "fatorial_dbc"))) stopifnot(all(is.element(c("Ração", "Densidade", "Tratamento"), names(coleta))), all(is.element(c("contorno", "fator_a", "fator_b"), names(z$dados))))
    if (tipo == "superficie") stopifnot(is.numeric(coleta$Temperatura), is.numeric(coleta$Proteína), all(table(coleta$Temperatura, coleta$Proteína) == 2L), all(is.element(c("contorno", "fator_a", "fator_b"), names(z$dados))))
    ggplot2::ggsave(paste0("../../outputs/disposicoes-integradas/", tipo, "-", disposicao, ".png"), plotar_disposicao(z), width = 11, height = 6.5, dpi = 96, bg = "white")
  }
  stopifnot(length(conceitos_experimentais(if (tipo == "DIC") "DBC" else tipo)) == if (tipo %in% c("DQL", "superficie")) 10L else 8L)
  if (tipo != "DIC") stopifnot(nzchar(experimental_modelo_referencia(p)$equacao))
}
p <- planos$DQL
p$aplicacao <- "reversivel"; p$nome_unidade <- "Tanque"; p$duracao_periodo <- "21 dias"; p$adaptacao <- "7 dias"
f <- experimental_coleta_reversivel(p, "Tanque")
stopifnot(identical(names(f), c("Período", "Tanque", "Tratamento")), identical(f$Período, rep(1:3, each = 3)), all(table(f$Tanque, f$Tratamento) == 1), all(table(f$Período, f$Tratamento) == 1))
ggplot2::ggsave("../../outputs/disposicoes-integradas/DQL-reversivel.png", plotar_dql_reversivel(p), width = 11, height = 6.5, dpi = 96, bg = "white")
stopifnot(grepl("reversível", relatar_delineamento(p, "DQL")), grepl("período", experimental_modelo_referencia(p)$analise))
# Exercita a ligação reativa de cada página e a separação entre sorteio e disposição.
integrados <- new.env(parent = emptyenv())
for (tipo in names(planos)) testServer(mod_experimental_design_server, {
  session$setInputs(design_type = tipo, response_var = "Peso, Comprimento", seed = 42,
    dic_factor_name = "Ração", dic_levels = "A, B, C", dic_reps = 4, dic_nrows = 4, dic_ncols = 3,
    dbc_factor_name = "Ração", dbc_levels = "A, B, C", dbc_blocks = 4, dbc_nrows = 4, dbc_ncols = 3,
    dql_factor_name = "Ração", dql_levels = "A, B, C", dql_aplicacao = "espacial", dql_unidade = "Animal", dql_duracao = "21 dias", dql_adaptacao = "7 dias",
    fat_factor_a_name = "Ração", fat_factor_a_levels = "A1, A2", fat_factor_b_name = "Densidade", fat_factor_b_levels = "B1, B2, B3", fat_reps = 3, fat_blocks = 3, fat_nrows = 6, fat_ncols = 3,
    sup_a_nome = "Temperatura", sup_a_unidade = "°C", sup_a_menor = 22, sup_a_maior = 27, sup_b_nome = "Proteína", sup_b_unidade = "%", sup_b_menor = 28, sup_b_maior = 40, sup_reps = 2,
    sp_factor_main_name = "Manejo", sp_factor_main_levels = "A1, A2", sp_factor_sub_name = "Ração", sp_factor_sub_levels = "B1, B2, B3", sp_blocks = 3, sp_nrows = 3, sp_ncols = 6, btn_generate = 1)
  session$flushReact()
  sorteio <- delineamento_rv()$df
  stopifnot(nrow(plano_apresentado()$coleta_espacial) == nrow(sorteio))
  session$setInputs(`espacial-escolher_serpentina` = 1)
  session$flushReact()
  stopifnot(identical(delineamento_rv()$df, sorteio), plano_apresentado()$disposicao == "Serpentina")
  if (tipo == "DQL") {
    session$setInputs(dql_aplicacao = "reversivel")
    session$flushReact()
    stopifnot(identical(delineamento_rv()$df, sorteio), identical(names(plano_apresentado()$coleta_espacial), c("Período", "Animal", "Tratamento")))
  }
  # Guarda o resultado para testar o consumidor em uma sessão independente.
  integrados[[tipo]] <- plano_apresentado()
})
# A ficha do módulo de variáveis recebe a mesma ordem e os metadados espaciais.
for (tipo in names(planos)) {
  integrado <- integrados[[tipo]]
  rv <- reactiveVal(integrado)
  testServer(mod_planejamento_variaveis_server, args = list(delineamento_rv = rv, em_colunas = TRUE), {
    session$setInputs(n_variaveis = 2, nome_1 = "Peso", nome_2 = "Comprimento", relacao_ue = "ue", medidas_repetidas = "nao", unidade = "tanque")
    session$flushReact()
    stopifnot(identical(planilha()[names(integrado$coleta_espacial)], integrado$coleta_espacial), is.element("disposicao", names(abas_planilha())))
    stopifnot(is.null(ficha_analise()$analise_sugerida))
    if (is.element(integrado$design_type, c("fatorial", "superficie", "fatorial_dbc", "split_plot"))) stopifnot(is.element(ficha_analise()$eixos$fator_a$coluna, names(planilha())), is.element(ficha_analise()$eixos$fator_b$coluna, names(planilha())))
    if (identical(integrado$design_type, "split_plot")) stopifnot(ficha_analise()$hierarquia$unidade_fator_principal == "Parcela")
    conteudo <- metodologia_conteudo()
    stopifnot(nzchar(conteudo$relato))
    arquivo <- tempfile(fileext = ".xlsx")
    writexl::write_xlsx(abas_planilha(), arquivo)
    lida <- readxl::read_excel(arquivo, sheet = "coleta")
    stopifnot(nrow(lida) == nrow(integrado$coleta_espacial))
    unlink(arquivo)
  })
}
# A rota sem tipo fixo mantém dimensões livres e a tabela antiga.
testServer(mod_experimental_design_server, {
  session$setInputs(rota_legada = TRUE, design_type = "DIC", response_var = "Peso", dic_factor_name = "Ração", dic_levels = "A, B, C", dic_reps = 4, dic_nrows = 4, dic_ncols = 4, seed = 42, btn_generate = 1)
  session$flushReact()
  stopifnot(plano_apresentado()$nrows == 4, plano_apresentado()$ncols == 4, is.null(plano_apresentado()$coleta_espacial), identical(plano_apresentado()$df, delineamento_rv()$df))
})
# Antes de gerar, os consumidores continuam recebendo NULL.
testServer(mod_experimental_design_server, { stopifnot(is.null(plano_apresentado())) })
cat("OK: sete delineamentos ligados, novo fatorial em DBC, crossover, sorteios preservados, fichas e exportações.\n")
