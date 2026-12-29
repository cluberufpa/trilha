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

# Monitoramento: os três tipos, com nome de ponto com hífen, esforço e covariável.
for (v in names(variantes_monitoramento())) for (n_obs in c(1, 3)) testServer(mod_monitoramento_server, {
  session$setInputs(tipo_monitoramento = v, estrutura_espacial = if (v == "paralelas") "paralelas" else "unica", tem_covariaveis = v == "covariavel",
    covariaveis = "chuva | mm | estação | campanha | total do mês na região | 1 mês\nsalinidade | PSU | sonda | observação | mesma amostra | sem defasagem",
    inicio = as.Date("2024-01-01"), fim = as.Date("2026-12-31"), frequencia = "mensal", dia_mensal = 15, janela_dias = 5, hora_real = "nao",
    local_1 = "Praia-Norte", local_2 = "Praia-Sul", medida_nome_1 = "captura", medida_unidade_1 = "kg", observacoes = n_obs,
    tem_esforco = "sim", unidade_esforco = "viagens", indice_1 = TRUE, sistema = "Costa de Bragança-PA")
  session$flushReact()
  tab <- tabela_plano_monitoramento(cfg()); caso <- paste("monitoramento", v, n_obs)
  respostas <- c("captura_kg", "esforco_viagens", grep("^cov_", names(tab), value = TRUE))
  # Com uma visita por mês a chuva do mês entra na aba dados; com três, só a salinidade.
  stopifnot(length(respostas) == 2L + (v == "covariavel") * (if (n_obs == 1) 2L else 1L), nrow(tab) == 36L * n_obs * (if (v == "paralelas") 2L else 1L))
  conferir(caso, output$baixar_excel, "dados", respostas, nrow(tab))
  lido <- as.data.frame(readxl::read_excel(output$baixar_excel, sheet = "dados"))
  stopifnot(inherits(lido$data_prevista, "POSIXt"), is.numeric(lido$observacao_id), all(grepl("^Praia-", lido$local)), identical(names(lido), names(tab)))
})

# "Média" entre "Baixa" e "Alta" é uma faixa; sozinha, numa linha de resumo, é a média.
total <- function(x) any(vapply(importacao_conferir(data.frame(g = x, y = seq_along(x) + 0.5))$itens, function(i) i$id == "total", logical(1)))
stopifnot(!total(rep(c("Baixa", "Média", "Alta"), 3)), total(c("Vigia", "Bragança", "Média")), total(c("Baixa", "Alta", "Total")))

fechar()
