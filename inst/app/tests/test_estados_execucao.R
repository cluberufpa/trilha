# Teste de integração dos estados analíticos da Fase 3C
# Executar a partir de inst/app.

source("app.R", encoding = "UTF-8")

dados_teste <- data.frame(
  ano = rep(2021:2025, each = 4),
  captura_t = seq(10, 48, by = 2),
  esforco_h = seq(5, 24),
  cpue = seq(2, 9.6, by = 0.4),
  comprimento_cm = seq(20, 39),
  peso_g = seq(100, 480, by = 20),
  ocorrencia = rep(c(0, 1), 10),
  sexo = factor(rep(c("F", "M"), 10)),
  maturidade = factor(rep(c("Imaturo", "Maduro"), each = 2, times = 5)),
  stringsAsFactors = FALSE
)

dados_rv <- reactive(dados_teste)
info_rv <- reactive(list(
  source = "local", file_name = "teste.xlsx", excel_sheet = "dados",
  csv_header = TRUE, csv_sep = ",", csv_dec = "."
))

# A base de treino traz seis grafias de sexo. O teste t não pode colapsá-las
# silenciosamente: precisa orientar a recodificação e executar após a correção.
dados_sexo_inconsistente <- data.frame(
  cpue = seq(1, 6),
  sexo = c("f", "F", "Femea", "m", "M", "Macho"),
  stringsAsFactors = FALSE
)
mensagem_sexo <- teste_t_validar_duas_amostras(
  dados_sexo_inconsistente, "cpue", "sexo"
)
stopifnot(
  grepl("exatamente duas categorias", mensagem_sexo, fixed = TRUE),
  grepl("Foram encontradas 6", mensagem_sexo, fixed = TRUE),
  grepl("Criar e Editar Variáveis e Níveis", mensagem_sexo, fixed = TRUE)
)
dados_sexo_inconsistente$sexo <- c("F", "F", "F", "M", "M", "M")
stopifnot(is.null(teste_t_validar_duas_amostras(
  dados_sexo_inconsistente, "cpue", "sexo"
)))

testServer(mod_descr_stats_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    vars_selected = c("captura_t", "cpue"), var_group = "sexo",
    show_n = TRUE, show_nas = TRUE, show_mean = TRUE, show_median = TRUE,
    show_sd = TRUE, show_var = FALSE, show_minmax = TRUE, show_quartiles = TRUE
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "descr_stats"),
    identical(estado$parametros$grupo, "sexo"),
    "tabela" %in% estado$saidas_disponiveis
  )
})

testServer(mod_regression_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    var_y = "peso_g", var_x = "comprimento_cm", var_group = "none",
    model_type = "linear", grp_reg = FALSE, show_eq = TRUE,
    graph_theme = "minimal", custom_title = "", custom_label_x = "", custom_label_y = ""
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "regression"),
    identical(estado$parametros$resposta, "peso_g"),
    is.finite(estado$resultado_resumo$r2)
  )
})

# A logística roda a ClaRa (prever_ocorrencia()); o evento, a categoria
# que vale 1, vai no registro e na chamada.
testServer(mod_logistica_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    var_y = "ocorrencia", evento = "1", var_x = "comprimento_cm",
    probabilidades = c("0.5", "0.25"), nome_pontos = "L", rotulo_evento = "", rotulo_x = "",
    titulo_grafico = ""
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "logistic_regression"),
    identical(estado$tipo, "regressao_logistica"),
    identical(estado$parametros$evento, "1"),
    identical(estado$parametros$evento_tipo, "numero"),
    is.finite(estado$resultado_resumo$aic),
    identical(names(estado$resultado_resumo$pontos), c("L25", "L50")),
    identical(estado$parametros$probabilidades, c(0.25, 0.5))
  )
})

testServer(mod_parametric_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    test_type = "two_ind", two_var_y = "captura_t", two_var_x = "sexo",
    two_var_equal = FALSE, alternative = "two.sided", conf_level = 95,
    graph_theme = "minimal", custom_title = "", custom_label_x = "", custom_label_y = ""
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "parametric"),
    identical(estado$parametros$resposta, "captura_t"),
    is.finite(estado$resultado_resumo$p_valor)
  )
})

testServer(mod_lines_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    var_x = "ano", var_y = "captura_t", var_group = "none",
    show_points = TRUE, line_w = 1, graph_theme = "minimal",
    legend_pos = "right", custom_title = "Captura por ano",
    custom_label_x = "Ano", custom_label_y = "Captura (t)"
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "lines"),
    identical(estado$parametros$x, "ano"),
    identical(estado$parametros$y, "captura_t")
  )
})

testServer(mod_qui_quadrado_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "vars", resposta = "maturidade", grupos = "sexo",
                    evento = "", teste = "auto")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "np_qui_quadrado"),
    identical(estado$parametros$fonte, "vars"),
    is.element(estado$parametros$teste_usado, c("qui_quadrado", "exato")),
    is.finite(estado$resultado_resumo$p_valor)
  )
})

dados_cont_tidy <- data.frame(
  especie = c("a", "a", "b", "b"),
  local = c("norte", "sul", "norte", "sul"),
  n = c(10L, 5L, 3L, 12L),
  stringsAsFactors = FALSE
)
attr(dados_cont_tidy, "trilha_contingencia") <- list(
  var_row = "especie", var_col = "local", freq = "n", percentual = "none"
)
dados_cont_tidy_rv <- reactiveVal(dados_cont_tidy)

testServer(mod_qui_quadrado_server, args = list(data_rv = dados_cont_tidy_rv, import_info = info_rv), {
  session$setInputs(fonte = "tidy", resposta = "local", grupos = "especie",
                    frequencia = "n", evento = "sul", teste = "auto")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$parametros$fonte, "tidy"),
    sum(estado$parametros$tabela) == 30,
    is.finite(estado$resultado_resumo$p_valor),
    is.null(estado$base_contexto_override)
  )
  # O projeto com várias análises refaz a tabela pelo motor antigo.
  antigo <- trilha_qui_quadrado(dados_cont_tidy, estado$parametros)
  stopifnot(isTRUE(all.equal(unname(antigo$objeto$statistic), estado$resultado_resumo$estatistica)))
})

# A tabela digitada na tela não depende da base importada, e vai inteira no
# registro da execução.
testServer(mod_qui_quadrado_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "manual", man_nrow = 2, man_ncol = 2, evento = "", teste = "auto",
    man_grupos = "Tanque de cultivo", man_resposta = "Condição",
    rowlab_1 = "A", rowlab_2 = "B", collab_1 = "Sadio", collab_2 = "Doente",
    cell_1_1 = 9, cell_1_2 = 1, cell_2_1 = 2, cell_2_2 = 8)
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$parametros$teste_usado, "exato"),
    identical(estado$parametros$rotulo_grupos, "Tanque de cultivo"),
    sum(estado$parametros$tabela_digitada$contagem) == 20,
    identical(estado$base_contexto_override$base_tipo, "entrada_manual")
  )
})

# Uma proporção: o evento contra a referência, e o motor antigo, do projeto com
# várias análises, chega ao mesmo p.
testServer(mod_referencia_server, args = list(tipo = "uma", data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "vars", resposta = "sexo", evento = "F", referencia = 40,
                    hipotese = "maior", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  esperado <- binom.test(10, 20, p = 0.4, alternative = "greater")$p.value
  antigo <- trilha_proporcao_uma(dados_teste, estado$parametros)
  stopifnot(
    identical(estado$tipo, "proporcao_uma"),
    isTRUE(all.equal(estado$resultado_resumo$p_valor, esperado)),
    isTRUE(all.equal(antigo$objeto$p.value, esperado))
  )
  # A referência nos extremos não tem teste.
  session$setInputs(referencia = 100)
  session$setInputs(executar_analise = 2)
  stopifnot(inherits(try(resultado_rv(), silent = TRUE), "try-error"))
})

# Aderência digitada: 1:1 é o padrão, e a razão escrita muda o p.
testServer(mod_referencia_server, args = list(tipo = "aderencia", data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "manual", man_n = 2, man_resposta = "Sexo", teste = "auto", confianca = "0.95",
    man_nome_1 = "Fêmea", man_nome_2 = "Macho", man_cont_1 = 34, man_cont_2 = 58)
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$parametros$teste_usado, "qui_quadrado"),
    identical(estado$base_contexto_override$base_tipo, "entrada_manual"),
    isTRUE(all.equal(estado$resultado_resumo$p_valor, chisq.test(c(34, 58))$p.value))
  )
  session$setInputs(esperada_1 = 1, esperada_2 = 2)
  session$setInputs(executar_analise = 2)
  estado <- estado_execucao()
  esperado <- chisq.test(c(34, 58), p = c(1, 2) / 3)$p.value
  antigo <- trilha_aderencia(dados_teste, estado$parametros)
  # O código do projeto com várias análises, rodado como o aluno o lê.
  ambiente <- new.env()
  eval(parse(text = exportacao_codigo_estudo(list(tipo = estado$tipo, parametros = estado$parametros),
                                            incluir_carregamento = FALSE)), ambiente)
  stopifnot(
    isTRUE(all.equal(estado$resultado_resumo$p_valor, esperado)),
    isTRUE(all.equal(antigo$objeto$p.value, esperado)),
    isTRUE(all.equal(ambiente$teste$p.value, esperado))
  )
})

testServer(mod_pca_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    vars_selected = c("captura_t", "esforco_h", "cpue"),
    scale = TRUE, show_labels = FALSE, graph_theme = "minimal",
    # A semente da permutação, com o valor padrão da tela.
    seed = 2026, quanti_sup = character(0), quali_sup = "", comparar_imputacao = FALSE
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "pca"),
    length(estado$parametros$variaveis) == 3L,
    is.finite(estado$resultado_resumo$variancia_pc1)
  )
})

testServer(mod_hca_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    vars_selected = c("captura_t", "esforco_h", "cpue"),
    distance_method = "euclidean", linkage_method = "ward.D2",
    k_groups = 3, scale = TRUE, label_var = "", show_labels = FALSE
  )
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "hca"),
    identical(estado$resultado_resumo$numero_grupos, 3),
    estado$resultado_resumo$n == nrow(dados_teste)
  )
})

cat("OK: estados de execução dos oito módulos da Fase 3C\n")
