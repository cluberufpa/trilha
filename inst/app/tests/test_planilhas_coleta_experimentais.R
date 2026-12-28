# Baixa a planilha de coleta de cada delineamento, preenche com valores
# inventados e importa de volta: a conferência não pode ter nada a corrigir.
if (.Platform$OS.type == "windows") invisible(Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8"))
if (!file.exists("app.R")) setwd("inst/app")
source("app.R", encoding = "UTF-8")
source("tests/apoio_planilhas_coleta.R", encoding = "UTF-8")
# ---- Experimentais: o croqui e a ficha de coleta, com e sem subamostras ------
planos <- new.env()
for (tipo in c("DIC", "DBC", "DQL", "fatorial", "superficie", "fatorial_dbc", "split_plot")) testServer(mod_experimental_design_server, {
  session$setInputs(design_type = tipo, response_var = "Peso final, Comprimento", seed = 42,
    dic_factor_name = "Ração", dic_levels = "A, B, C", dic_reps = 4,
    dbc_factor_name = "Ração", dbc_levels = "A, B, C", dbc_blocks = 4,
    dql_factor_name = "Ração", dql_levels = "A, B, C, D", dql_aplicacao = "espacial",
    fat_factor_a_name = "Ração", fat_factor_a_levels = "Pescada-amarela, Tilápia", fat_factor_b_name = "Densidade", fat_factor_b_levels = "10, 20, 30", fat_reps = 3, fat_blocks = 3,
    sp_factor_main_name = "Manejo", sp_factor_main_levels = "A1, A2", sp_factor_sub_name = "Ração", sp_factor_sub_levels = "B1, B2, B3", sp_blocks = 3,
    sup_a_nome = "Temperatura", sup_a_unidade = "°C", sup_a_menor = 22, sup_a_maior = 27, sup_b_nome = "Proteína na ração", sup_b_unidade = "%", sup_b_menor = 28, sup_b_maior = 40, sup_reps = 2,
    observacoes_ue = 1, avaliacoes_tempo = 1, btn_generate = 1)
  session$flushReact()
  planos[[tipo]] <- plano_apresentado()
  session$setInputs(observacoes_ue = 5, avaliacoes_tempo = if (tipo != "superficie") 3, rotulos_avaliacoes = "Dia 0, Dia 30, Dia 60"); session$flushReact()
  planos[[paste0(tipo, " com peixes e tempo")]] <- plano_apresentado()
  if (tipo == "DQL") { session$setInputs(dql_aplicacao = "reversivel"); session$flushReact(); planos[["DQL reversível"]] <- plano_apresentado() }
})
for (caso in sort(ls(planos))) {
  p <- planos[[caso]]
  testServer(mod_planejamento_variaveis_server, args = list(delineamento_rv = reactiveVal(p), em_colunas = TRUE), {
    session$setInputs(n_variaveis = 2, nome_1 = "Peso final", nome_2 = "Comprimento", relacao_ue = "propria", medidas_repetidas = "nao", unidade = "tanque")
    session$flushReact()
    aba <- if (isTRUE(p$observacoes$t > 1)) "Todas" else "coleta"
    conferir(caso, output$baixar_planilha, aba, c("peso_final", "comprimento"), nrow(p$coleta_planejada))
  })
}

# ---- O sorteio de "Como amostrar" ---------------------------------------------
marco <- data.frame(id = sprintf("B%03d", 1:60), porto = rep(c("Bragança", "Vigia", "Curuçá"), c(30, 20, 10)))
for (metodo in c("aas", "estratificada")) {
  sorteio <- do.call(sortear_marco, c(list(marco, metodo, 42, id = "id", n = 12), if (metodo == "estratificada") list(estrato = "porto")))
  sorteio$marco <- marco
  testServer(mod_planejamento_variaveis_server, args = list(modo = "sorteio", estrutura_rv = reactiveVal(sorteio)), {
    session$setInputs(n_variaveis = 1, nome_1 = "Captura", relacao_ue = "propria", medidas_repetidas = "nao", unidade = "barco")
    session$flushReact()
    conferir(paste("sorteio", metodo), output$baixar_planilha, "coleta", "captura", 12)
  })
}

# ---- Entradas que não podem derrubar a tela ---------------------------------
stopifnot(identical(planejamento_niveis("Pescada-amarela, 10-20, -5, , A - B"), c("Pescada amarela", "10 a 20", "-5", "A B")),
  is.null(experimental_problema_entrada("DIC", list(dic_levels = "A, B", dic_reps = 2, seed = 1))),
  grepl("níveis repetidos", experimental_problema_entrada("DIC", list(dic_levels = "A, B, a", dic_reps = 2, seed = 1))),
  grepl("Repetições", experimental_problema_entrada("DIC", list(dic_levels = "A, B", dic_reps = NA, seed = 1))),
  grepl("Semente", experimental_problema_entrada("DQL", list(dql_levels = "A, B, C", seed = NA))))

fechar()
