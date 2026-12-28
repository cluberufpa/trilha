# Baixa a planilha de coleta de cada delineamento, preenche com valores
# inventados e importa de volta: a conferência não pode ter nada a corrigir.
if (.Platform$OS.type == "windows") invisible(Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8"))
if (!file.exists("app.R")) setwd("inst/app")
source("app.R", encoding = "UTF-8")
source("tests/apoio_planilhas_coleta.R", encoding = "UTF-8")
# ---- Observacionais: cada variante, com a planilha do botão ------------------
observacional <- function(tipo, campo, variantes, entradas = list()) for (v in variantes)
  testServer(mod_planejamento_observacional_server, args = list(tipo = tipo, ficha_destino_rv = NULL), {
    do.call(session$setInputs, c(stats::setNames(list(v), campo),
      list(n_vars_resposta = 1, var_nome_1 = "peso", var_unidade_1 = "g"), entradas))
    session$flushReact()
    n <- tryCatch(nrow(tabela_coleta_dados()), error = function(e) NULL)
    arquivo <- tryCatch(output$baixar_planilha, error = function(e) { falhas <<- c(falhas, paste(tipo, v, "não gerou a planilha:", conditionMessage(e))); NULL })
    if (!is.null(arquivo)) conferir(paste(tipo, v), arquivo, "coleta", "peso", n)
  })
observacional("transversal_comparativo", "tipo_transversal", names(variantes_transversal()),
  list(fator_nome = "especie", fator_niveis = "Tambaqui, Pescada-amarela", n_uas = 5, unidades_tempo = "novas"))
observacional("longitudinal", "tipo_longitudinal", names(variantes_longitudinal()),
  list(fator_nome = "grupo", fator_niveis = "A, B", long_quantidades = "4, 4", momentos = "0, 30, 60", coluna_unidade = "ua",
    long_modo_tempo = "dias", data_inicial = "2027-02-01", long_sitios = "1; Norte; 2\n1; Sul; 3\n2; Leste; 1\n2; Oeste; 2"))
observacional("gradiente", "tipo_gradiente", names(variantes_gradiente()),
  list(n_estacoes = 8, estacao_inicio = 50, estacao_fim = 400, modo_estacoes = "igual", faixas_nomes = "Baixa, Média, Alta",
    uas_por_faixa = "2, 3, 4", gradiente_grupos = "A, B", gradiente_grupos_n = "4, 6", valores_eixo2 = "2,5,10,4,8,3,9,6"))
observacional("impacto", "tipo_impacto", names(variantes_impacto()),
  list(fator_nome = "situacao", fator_niveis = "Impacto, Referência", n_uas = 3, n_referencia = 3, coluna_unidade = "sitio",
    impacto_antes = 2, impacto_depois = 2, impacto_intervalo = 3, impacto_inicio = "2028-01-01",
    impacto_primeira_antes = "2027-04-15", impacto_primeira_depois = "2028-01-15", impacto_subamostras = 2))

# "Média" entre "Baixa" e "Alta" é uma faixa; sozinha, numa linha de resumo, é a média.
total <- function(x) any(vapply(importacao_conferir(data.frame(g = x, y = seq_along(x) + 0.5))$itens, function(i) i$id == "total", logical(1)))
stopifnot(!total(rep(c("Baixa", "Média", "Alta"), 3)), total(c("Vigia", "Bragança", "Média")), total(c("Baixa", "Alta", "Total")))

fechar()
