# Executar na raiz: Rscript -e "Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8'); source('inst/app/tests/test_relatorio_planejamento_word.R', encoding='UTF-8')"
# O Word da ficha de campo de um experimento traz o croqui, a tabela dos
# tratamentos com as cores do croqui, as variáveis de resposta e a ficha.
setwd("inst/app")
suppressPackageStartupMessages(library(shiny))
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")

casos <- list(
  DIC = list(design_type = "DIC", dic_factor_name = "Ração", dic_levels = "R1, R2, R3, R4", dic_reps = 5, dic_nrows = 5, dic_ncols = 4),
  DBC = list(design_type = "DBC", dbc_factor_name = "Ração", dbc_levels = "R1, R2, R3, R4", dbc_blocks = 4, dbc_nrows = 4, dbc_ncols = 4),
  fatorial = list(design_type = "fatorial", fat_factor_a_name = "Ração", fat_factor_a_levels = "A1, A2", fat_factor_b_name = "Densidade", fat_factor_b_levels = "B1, B2, B3", fat_reps = 3, fat_nrows = 6, fat_ncols = 3),
  superficie = list(design_type = "superficie", sup_a_nome = "Temperatura", sup_a_unidade = "°C", sup_a_menor = 22, sup_a_maior = 27, sup_b_nome = "Proteína na ração", sup_b_unidade = "%", sup_b_menor = 28, sup_b_maior = 40, sup_reps = 3),
  DQL_reversivel = list(design_type = "DQL", dql_factor_name = "Ração", dql_levels = "A, B, C", dql_aplicacao = "reversivel", dql_unidade = "Vaca"))
for (nome in names(casos)) {
  plano <- NULL
  testServer(mod_experimental_design_server, {
    do.call(session$setInputs, c(casos[[nome]], list(response_var = "Peso, Comprimento", seed = 42, observacoes_ue = 1, avaliacoes_tempo = 1)))
    session$setInputs(btn_generate = 1); session$flushReact()
    plano <<- session$getReturned()()
  })
  testServer(mod_planejamento_variaveis_server, args = list(delineamento_rv = reactiveVal(plano), em_colunas = TRUE, respostas_rv = reactiveVal("Peso, Comprimento")), {
    session$setInputs(n_variaveis = 2, unidade = "tanque", relacao_ue = "ue", medidas_repetidas = "nao", mostrar_detalhes = FALSE)
    session$flushReact()
    arquivo <- tempfile(fileext = ".docx")
    metodologia_dic_exportar_docx(metodologia_conteudo(), arquivo, plano = plano, ficha = planilha())
    doc <- officer::read_docx(arquivo)
    texto <- officer::docx_summary(doc)
    xml <- paste(as.character(doc$doc_obj$get()), collapse = "")
    pasta <- tempfile(); utils::unzip(arquivo, exdir = pasta)
    imagens <- list.files(file.path(pasta, "word", "media"))
    cores <- plano$geometria$metadados$cores %||% plano$level_colors
    stopifnot(
      length(imagens) == 1L,
      any(startsWith(texto$text, "Figura 1.")), any(startsWith(texto$text, "Tabela 1.")),
      any(startsWith(texto$text, "Tabela 2.")), any(startsWith(texto$text, "Tabela 3.")),
      all(c("Metodologia", "Modelo e hipóteses", "Resumo do planejamento") %in% texto$text),
      all(c("Peso", "Comprimento") %in% texto$text[texto$content_type == "table cell"]),
      # A célula do tratamento leva a mesma cor do croqui.
      all(vapply(toupper(sub("#", "", cores)), function(cor) grepl(cor, xml, fixed = TRUE), logical(1))))
    if (nome == "DBC") {
      # O resumo diz quantos blocos há; a legenda do croqui e a da ficha explicam como os blocos aparecem.
      celulas <- texto$text[texto$content_type == "table cell"]
      stopifnot("Blocos" %in% celulas, "4 (cada bloco recebe os 4 tratamentos uma vez)" %in% celulas,
        any(grepl("contornos tracejados delimitam os blocos", texto$text, fixed = TRUE)),
        any(grepl("Uma linha escura separa os blocos", texto$text, fixed = TRUE)),
        any(grepl("β: efeito do bloco", texto$text, fixed = TRUE)))
    }
    if (nome == "superficie") {
      # Os níveis saem com vírgula e unidade, e o texto não promete comparar médias.
      todo <- paste(texto$text, collapse = "\n")
      stopifnot(grepl("22; 24,5 e 27 °C", todo, fixed = TRUE), "24,5" %in% texto$text, !grepl("24.5", todo, fixed = TRUE),
        grepl("superfície de resposta de segunda ordem", todo, fixed = TRUE), grepl("falta de ajuste", todo, fixed = TRUE),
        !grepl("Tukey|análise de variância|comparação de médias", todo))
    }
    if (nome == "DQL_reversivel") {
      # A tabela dos tratamentos não repete período nem unidade, que variam dentro do tratamento.
      celulas <- texto[texto$content_type == "table cell", ]
      tabela_trat <- celulas[celulas$doc_index == celulas$doc_index[celulas$text == "Avaliações (unidade × período)"][1], ]
      stopifnot("Unidades acompanhadas" %in% texto$text, !any(tabela_trat$text %in% c("Vaca", "Período")))
    }
    unlink(c(arquivo, pasta), recursive = TRUE)
  })
  cat("ok:", nome, "\n")
}
setwd("../..")
cat("test_relatorio_planejamento_word.R: OK\n")
