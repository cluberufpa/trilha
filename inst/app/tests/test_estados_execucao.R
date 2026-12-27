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

# Duas proporções e McNemar, com os conjuntos da ClaRa. O motor antigo e o
# código de estudo, do projeto com várias análises, chegam ao mesmo p.
conferir_duas <- function(estado, dados, esperado) {
  antigo <- trilha_executar(list(tipo = estado$tipo, parametros = estado$parametros), dados)
  ambiente <- new.env()
  ambiente$dados <- dados
  eval(parse(text = exportacao_codigo_estudo(list(tipo = estado$tipo, parametros = estado$parametros),
                                            incluir_carregamento = FALSE)), ambiente)
  p_antigo <- if (identical(estado$tipo, "mcnemar")) antigo$objeto$p.value else
    if (identical(estado$parametros$teste_usado, "exato")) antigo$objeto$fisher$p.value else
      antigo$objeto$teste_proporcoes$p.value
  stopifnot(isTRUE(all.equal(estado$resultado_resumo$p_valor, esperado)),
            isTRUE(all.equal(p_antigo, esperado)),
            isTRUE(all.equal(ambiente$teste$p.value, esperado)))
}
lebistes <- as.data.frame(clara::carregar_dados("lebistes_parasitos"))
testServer(mod_proporcoes_server, args = list(tipo = "duas", data_rv = reactiveVal(lebistes), import_info = info_rv), {
  session$setInputs(fonte = "vars", var_1 = "sexo", var_2 = "presenca_parasito", evento = "1",
                    teste = "auto", hipotese = "bilateral", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  # Com os juvenis são três grupos: a tela manda filtrar.
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("filtre", as.character(erro)))
})
lebistes <- lebistes[lebistes$sexo != "juvenil", ]
testServer(mod_proporcoes_server, args = list(tipo = "duas", data_rv = reactiveVal(lebistes), import_info = info_rv), {
  for (h in c("bilateral", "maior", "menor")) {
    session$setInputs(fonte = "vars", var_1 = "sexo", var_2 = "presenca_parasito", evento = "1",
                      teste = "auto", hipotese = h, confianca = "0.95")
    session$setInputs(executar_analise = match(h, c("bilateral", "maior", "menor")))
    lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[h]]
    conferir_duas(estado_execucao(), lebistes,
      prop.test(c(722, 501), c(1951, 1520), correct = FALSE, alternative = lado)$p.value)
  }
})
testServer(mod_proporcoes_server, args = list(tipo = "duas", data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "manual", man_linhas = "Tanque", man_colunas = "Condição",
    lin_1 = "A", lin_2 = "B", col_1 = "Sadio", col_2 = "Doente", cel_1_1 = 9, cel_1_2 = 1,
    cel_2_1 = 2, cel_2_2 = 8, evento = "Doente", teste = "auto", hipotese = "menor", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(identical(estado$parametros$teste_usado, "exato"),
            identical(estado$base_contexto_override$base_tipo, "entrada_manual"))
  conferir_duas(estado, dados_teste, fisher.test(matrix(c(1, 8, 9, 2), 2), alternative = "less")$p.value)
})
garoupas <- as.data.frame(clara::carregar_dados("garoupa_pcr_histologia"))
garoupas <- garoupas[garoupas$replica == "2", ]
testServer(mod_proporcoes_server, args = list(tipo = "mcnemar", data_rv = reactiveVal(garoupas), import_info = info_rv), {
  passo <- 0
  for (teste in c("auto", "exato")) for (h in c("bilateral", "maior", "menor")) {
    session$setInputs(fonte = "vars", var_1 = "histologia", var_2 = "pcr", evento = "positivo",
                      teste = teste, hipotese = h, confianca = "0.95")
    passo <- passo + 1
    session$setInputs(executar_analise = passo)
    lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[h]]
    z <- (28 - 3) / sqrt(31)
    conferir_duas(estado_execucao(), garoupas,
      if (teste == "exato") binom.test(28, 31, alternative = lado)$p.value else
        c(bilateral = 2 * pnorm(-z), maior = pnorm(-z), menor = pnorm(z))[[h]])
  }
})
testServer(mod_proporcoes_server, args = list(tipo = "mcnemar", data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(fonte = "manual", col_1 = "não", col_2 = "sim", cel_1_1 = 6, cel_1_2 = 9,
    cel_2_1 = 1, cel_2_2 = 4, evento = "sim", teste = "auto", hipotese = "bilateral", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(identical(estado$parametros$teste_usado, "exato"),
            identical(estado$parametros$antes, "antes"))
  conferir_duas(estado, dados_teste, binom.test(9, 10)$p.value)
})

# Correlação, com as solhas da ClaRa: a tela, o motor antigo e o código de
# estudo chegam ao mesmo p do cor.test().
solhas <- as.data.frame(clara::carregar_dados("solha_baltico_2008_t4"))
testServer(mod_correlacao_server, args = list(data_rv = reactiveVal(solhas), import_info = info_rv), {
  passo <- 0
  pares <- list(pearson = c("profundidade_m", "temperatura_fundo_c"),
                spearman = c("oxigenio_dissolvido_mg_l", "cpue_g"))
  for (metodo in names(pares)) for (h in c("bilateral", "maior", "menor")) {
    v <- pares[[metodo]]
    session$setInputs(var_x = v[1], var_y = v[2], metodo = metodo, hipotese = h, confianca = "0.95",
                      rotulo_x = "", rotulo_y = "", titulo_grafico = "")
    passo <- passo + 1
    session$setInputs(executar_analise = passo)
    lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[h]]
    esperado <- suppressWarnings(cor.test(solhas[[v[1]]], solhas[[v[2]]], method = metodo,
                                          alternative = lado, exact = FALSE))
    estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    antigo <- trilha_executar(item, solhas)
    ambiente <- new.env()
    ambiente$dados <- solhas
    eval(parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)
    stopifnot(
      identical(estado$analise_id, "correlacao"),
      isTRUE(all.equal(estado$resultado_resumo$p_valor, esperado$p.value)),
      isTRUE(all.equal(estado$resultado_resumo$estatistica, unname(esperado$estimate))),
      isTRUE(all.equal(antigo$objeto$p.value, esperado$p.value)),
      isTRUE(all.equal(ambiente$teste$p.value, esperado$p.value)),
      inherits(antigo$grafico, "ggplot"), nzchar(antigo$narrativa))
    if (metodo == "pearson") {
      ic <- as.numeric(cor.test(solhas[[v[1]]], solhas[[v[2]]])$conf.int)
      stopifnot(isTRUE(all.equal(c(estado$resultado_resumo$ic_inf, estado$resultado_resumo$ic_sup), ic)),
                isTRUE(all.equal(as.numeric(ambiente$teste$conf.int), ic)))
    }
  }
  # A mesma coluna duas vezes: a tela explica, em vez de dar r = 1.
  session$setInputs(var_x = "cpue_g", var_y = "cpue_g", executar_analise = passo + 1)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("diferentes", as.character(erro)))
})

# Curvas da pesca, com os conjuntos da ClaRa: a tela, o motor do projeto com
# várias análises e o código de estudo chegam aos parâmetros do lm() e do nls().
conferir_curva <- function(estado, dados, esperado) {
  item <- list(tipo = estado$tipo, parametros = estado$parametros)
  antigo <- trilha_executar(item, dados)
  ambiente <- new.env(); ambiente$dados <- dados
  eval(parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)
  stopifnot(identical(estado$tipo, "curva"),
            isTRUE(all.equal(unname(unlist(estado$resultado_resumo[1:length(esperado)])), esperado, tolerance = 1e-5)),
            isTRUE(all.equal(antigo$objeto$coeficientes$estimativa, esperado, tolerance = 1e-5)),
            isTRUE(all.equal(unname(ambiente$parametros), esperado, tolerance = 1e-5)),
            inherits(antigo$grafico, "ggplot"), !grepl("*", antigo$narrativa, fixed = TRUE),
            grepl("mostrar_codigo = TRUE", estado$codigo_r, fixed = TRUE))
  ambiente
}
ruffes <- as.data.frame(clara::carregar_dados("ruffe_biometria"))
testServer(mod_curva_server, args = list(data_rv = reactiveVal(ruffes), import_info = info_rv, curva = "potencia"), {
  session$setInputs(var_y = "peso_g", var_x = "comprimento_total_mm", referencia = 3, confianca = "0.95",
                    rotulo_x = "", rotulo_y = "", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  reta <- lm(log(peso_g) ~ log(comprimento_total_mm), ruffes)
  b <- coef(summary(reta))[2, ]
  p <- 2 * pt(-abs((b[[1]] - 3) / b[[2]]), df.residual(reta))
  ambiente <- conferir_curva(estado, ruffes, c(exp(coef(reta)[[1]]), b[[1]]))
  stopifnot(identical(estado$analise_id, "curva_potencia"), identical(estado$resultado_resumo$n, 736L),
            isTRUE(all.equal(estado$resultado_resumo$p_valor, p)), isTRUE(all.equal(ambiente$p_b, p)))
  # Sem a referência, só a estimativa do b.
  session$setInputs(referencia = NA, executar_analise = 2)
  stopifnot(is.null(estado_execucao()$resultado_resumo$p_valor), is.null(resultado_rv()$resultado$teste))
  session$setInputs(var_x = "peso_g", executar_analise = 3)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("diferentes", as.character(erro)))
})
haemulons <- as.data.frame(clara::carregar_dados("haemulon_crescimento"))
# Dado inventado: peixes que ainda crescem quase em reta, sem idades velhas.
# Nenhum conjunto da ClaRa cobre o ajuste que não sai.
em_reta <- data.frame(idade_anos = rep(1:5, each = 4))
em_reta$comprimento_total_mm <- 50 * em_reta$idade_anos + 0.8 * em_reta$idade_anos^2 + rep(c(-2, 1, 2, -1), 5)
base_curva <- reactiveVal(haemulons)
testServer(mod_curva_server, args = list(data_rv = base_curva, import_info = info_rv, curva = "von_bertalanffy"), {
  session$setInputs(var_y = "comprimento_total_mm", var_x = "idade_anos", confianca = "0.95",
                    rotulo_x = "", rotulo_y = "", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  esperado <- coef(nls(comprimento_total_mm ~ L * (1 - exp(-k * (idade_anos - t0))), haemulons,
                       start = list(L = 320, k = 0.4, t0 = -1)))
  invisible(conferir_curva(estado_execucao(), haemulons, unname(esperado)))
  base_curva(em_reta)
  session$setInputs(executar_analise = 2)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("mais velh", as.character(erro)))
})
# As outras quatro curvas, com os conjuntos da ClaRa.
curva_na_tela <- function(dados, curva, y, x, esperado, ...) {
  testServer(mod_curva_server, args = list(data_rv = reactiveVal(dados), import_info = info_rv, curva = curva), {
    session$setInputs(var_y = y, var_x = x, confianca = "0.95", rotulo_x = "", rotulo_y = "", titulo_grafico = "", ...)
    session$setInputs(executar_analise = 1)
    estado <- estado_execucao()
    invisible(conferir_curva(estado, dados, esperado))
    stopifnot(identical(estado$analise_id, paste0("curva_", curva)),
              identical(is.null(estado$resultado_resumo$p_valor), curva != "polinomial"))
  })
}
secagem <- as.data.frame(clara::carregar_dados("secagem_bagre"))
solhas_idade <- as.data.frame(clara::carregar_dados("platycephalus_crescimento"))
cangulos <- as.data.frame(clara::carregar_dados("cangulo_crescimento"))
molinesias <- as.data.frame(clara::carregar_dados("molinesias_crescimento"))
reta <- coef(lm(log(energia_mj) ~ tempo_min, secagem))
curva_na_tela(secagem, "exponencial", "energia_mj", "tempo_min", c(exp(reta[[1]]), reta[[2]]))
curva_na_tela(solhas_idade, "logaritmica", "comprimento_cm", "idade_decimal",
              unname(coef(lm(comprimento_cm ~ log(idade_decimal), solhas_idade))))
for (grau in 2:3) curva_na_tela(cangulos, "polinomial", "peso_medio_g", "comprimento_cm", grau = as.character(grau),
  unname(coef(lm(peso_medio_g ~ poly(comprimento_cm, grau, raw = TRUE), cangulos))))
# SSlogis() é a mesma curva, com a escala 1/r.
esperado <- coef(nls(comprimento_padrao_cm ~ SSlogis(idade_dias, A, m, escala), molinesias))
curva_na_tela(molinesias, "logistica", "comprimento_padrao_cm", "idade_dias",
              c(esperado[["A"]], 1 / esperado[["escala"]], esperado[["m"]]))

# Descobrindo o Modelo: o AICc na unidade da resposta, para todas.
base_descobrir <- reactiveVal(secagem)
testServer(mod_model_discovery_server, args = list(data_rv = base_descobrir), {
  session$setInputs(var_y = "massa_peixe_kg", var_x = "tempo_min", executar_analise = 1)
  r <- comparacao_rv()
  modelo <- lm(massa_peixe_kg ~ tempo_min, secagem)
  # O logLik da exponencial na unidade da resposta é o da distribuição lognormal.
  no_log <- lm(log(massa_peixe_kg) ~ tempo_min, secagem)
  s <- sqrt(mean(residuals(no_log)^2))
  aicc <- function(loglik, k, n = nrow(secagem)) -2 * loglik + 2 * k + 2 * k * (k + 1) / (n - k - 1)
  exponencial <- aicc(sum(dlnorm(secagem$massa_peixe_kg, fitted(no_log), s, log = TRUE)), 3)
  stopifnot(identical(r$tabela$id[1], "reta"), round(r$tabela$r2[1], 3) == 0.993,
            isTRUE(all.equal(r$tabela$aicc[1], aicc(as.numeric(logLik(modelo)), 3))),
            isTRUE(all.equal(r$tabela$aicc[r$tabela$id == "exponencial"], exponencial)),
            # Zeros e queda: a tela diz por que a curva ficou de fora.
            identical(names(r$fora), c("potencia", "von_bertalanffy", "logistica", "logaritmica")),
            grepl("a reta", descobrir_frases(r)), inherits(descobrir_figura(r, r$tabela$id), "ggplot"))
  # O script da aba dá a mesma tabela.
  ambiente <- new.env(); ambiente$base <- secagem
  diferencas <- eval(parse(text = descobrir_codigo(r)), ambiente)
  stopifnot(identical(names(diferencas), r$tabela$id), isTRUE(all.equal(unname(diferencas), r$tabela$delta)))
  # A melhor pelo AICc não é a que passa mais perto dos pontos: a tela explica.
  base_descobrir(solhas_idade)
  session$setInputs(var_y = "comprimento_cm", var_x = "idade_decimal", executar_analise = 2)
  r <- comparacao_rv()
  stopifnot(identical(r$tabela$id[1:2], c("potencia", "von_bertalanffy")), !length(r$fora),
            grepl("Von Bertalanffy (R² = 0,744", descobrir_frases(r), fixed = TRUE))
  session$setInputs(var_x = "comprimento_cm", executar_analise = 3)
  erro <- try(comparacao_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("diferentes", as.character(erro)))
})
# As colunas com que cada tela abre.
stopifnot(
  identical(curva_colunas_padrao(names(secagem)[vapply(secagem, is.numeric, NA)], "exponencial"),
            list(x = "tempo_min", y = "energia_mj")),
  identical(curva_colunas_padrao(names(solhas_idade)[vapply(solhas_idade, is.numeric, NA)], "logaritmica"),
            list(x = "idade_decimal", y = "comprimento_cm")),
  identical(curva_colunas_padrao(names(molinesias)[vapply(molinesias, is.numeric, NA)], "logistica"),
            list(x = "idade_dias", y = "comprimento_padrao_cm")),
  identical(curva_colunas_padrao(names(haemulons)[vapply(haemulons, is.numeric, NA)], "von_bertalanffy"),
            list(x = "idade_anos", y = "comprimento_total_mm")),
  identical(curva_colunas_padrao(names(ruffes)[vapply(ruffes, is.numeric, NA)], "potencia"),
            list(x = "comprimento_total_mm", y = "peso_g")))

# Descrição e frequências, com os conjuntos da ClaRa: a tela, o motor do
# projeto com várias análises e o código de estudo dão os números do R.
pinguins <- as.data.frame(clara::carregar_dados("pinguins"))
testServer(mod_descritiva_server, args = list(data_rv = reactiveVal(pinguins), import_info = info_rv), {
  session$setInputs(medida = "media", variaveis = c("massa_g", "comprimento_bico_mm"),
                    grupos = c("especie", "sexo"), casas = "1", amplitude = NA, acumulada = TRUE,
                    titulo_grafico = "")
  do.call(session$setInputs, stats::setNames(list("Massa (g)"), descricao_id_rotulo("massa_g")))
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  p <- estado$parametros
  certo <- aggregate(massa_g ~ sexo + especie, pinguins, function(x) c(mean(x), sd(x), length(x)))$massa_g
  resumo <- resultado_rv()$resultado$resumo
  massa <- resumo[resumo$variavel == "massa_g", ]
  stopifnot(identical(estado$analise_id, "estatistica_descritiva"), !p$acumulada, is.na(p$amplitude_classe),
            identical(p$rotulos$massa_g, "Massa (g)"), identical(p$rotulos$sexo, ""),
            identical(estado$resultado_resumo$n, 333L), identical(estado$resultado_resumo$excluidas, 11L),
            isTRUE(all.equal(cbind(massa$media, massa$dp, massa$n), unname(certo))),
            grepl("mostrar_codigo = TRUE", estado$codigo_r, fixed = TRUE))
  antigo <- trilha_executar(list(tipo = estado$tipo, parametros = p), pinguins)
  stopifnot(nrow(antigo$tabela) == 12L, inherits(antigo$grafico, "ggplot"),
            identical(antigo$tabela[["Média ± DP"]][1:6],
                      sprintf("%s ± %s", clara::formatar_numero(certo[, 1], 1), clara::formatar_numero(certo[, 2], 1))))
  ambiente <- new.env(); ambiente$dados <- pinguins
  eval(parse(text = exportacao_codigo_estudo(list(tipo = estado$tipo, parametros = p),
                                             incluir_carregamento = FALSE)), ambiente)

  # Nas frequências, a base troca as colunas oferecidas; uma medida numérica
  # sem amplitude recebe a orientação da tela.
  session$setInputs(medida = "frequencias", variaveis = "massa_g", grupos = character(), executar_analise = 2)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("amplitude", as.character(erro)))
  session$setInputs(amplitude = 500, executar_analise = 3)
  p <- estado_execucao()$parametros
  certo <- as.vector(table(floor(pinguins$massa_g / 500)))
  frequencias <- resultado_rv()$resultado$frequencias
  antigo <- trilha_executar(list(tipo = "estatistica_descritiva", parametros = p), pinguins)
  ambiente$dados <- pinguins
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "estatistica_descritiva", parametros = p),
                                             incluir_carregamento = FALSE)), ambiente)
  stopifnot(p$acumulada, identical(as.integer(frequencias$n), certo), identical(antigo$tabela$n, certo),
            identical(antigo$tabela[["n acumulado"]], cumsum(certo)),
            identical(antigo$tabela$Categoria, frequencias$categoria),
            identical(as.vector(ambiente$contagens), certo))
  # A mesma coluna nos dois lugares.
  session$setInputs(variaveis = "sexo", grupos = "sexo", amplitude = NA, executar_analise = 4)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("num lugar só", as.character(erro)))
})
# As colunas oferecidas: medidas numéricas, categorias e poucos grupos.
stopifnot(identical(descricao_colunas(pinguins, "medidas"), names(pinguins)[vapply(pinguins, is.numeric, NA)]),
          all(is.element(c("especie", "sexo"), descricao_colunas(pinguins, "grupos"))),
          !is.element("massa_g", descricao_colunas(pinguins, "grupos")))

# O rótulo escrito vale para a categoria ou a variável escolhida: na troca,
# a tela o limpa. Os rótulos que o servidor manda limpar ficam anotados aqui.
limpos <- character()
rotulos_limpos <- function(modulo, dados, inicio, trocas) {
  limpos <<- character()
  original <- updateTextInput
  assign("updateTextInput", function(session, inputId, ..., value = NULL) {
    if (identical(value, "")) limpos <<- c(limpos, inputId)
    original(session, inputId, ..., value = value)
  }, envir = globalenv())
  on.exit(rm("updateTextInput", envir = globalenv()))
  testServer(modulo, args = list(data_rv = reactiveVal(dados), import_info = info_rv), {
    do.call(session$setInputs, inicio)
    limpos <<- character()
    do.call(session$setInputs, trocas)
  })
  sort(unique(limpos))
}
inicio <- list(var_y = "maturidade", evento = "Imaturo", var_x = "peso_g",
               rotulo_evento = "estar imaturo", rotulo_x = "Peso (g)")
stopifnot(
  identical(rotulos_limpos(mod_logistica_server, dados_teste, inicio, list(evento = "Maduro")), "rotulo_evento"),
  identical(rotulos_limpos(mod_logistica_server, dados_teste, inicio, list(var_y = "sexo")), "rotulo_evento"),
  identical(rotulos_limpos(mod_logistica_server, dados_teste, inicio, list(var_x = "cpue")), "rotulo_x"),
  identical(rotulos_limpos(mod_logistica_server, dados_teste, inicio, list(nome_pontos = "L")), character()),
  identical(rotulos_limpos(mod_correlacao_server, dados_teste,
    list(var_x = "peso_g", var_y = "cpue", rotulo_x = "Peso (g)", rotulo_y = "CPUE"),
    list(var_y = "captura_t")), "rotulo_y"))

# PCA, com os caranguejos: o automático lê a análise paralela, e o motor do
# projeto com várias análises e o código de estudo dão os números do prcomp().
caranguejos <- as.data.frame(clara::carregar_dados("crabs_morfometria"))
medidas <- c("largura_lobo_frontal_mm", "largura_posterior_mm", "comprimento_carapaca_mm",
             "largura_carapaca_mm", "profundidade_corpo_mm")
testServer(mod_pca_server, args = list(data_rv = reactiveVal(caranguejos), import_info = info_rv), {
  session$setInputs(variaveis = medidas, padronizar = "sim", retencao = "automatica", componentes = 2,
                    grupo = "sexo", eixo_x = "1", eixo_y = "2", setas = 10,
                    rotulos = "largura_posterior_mm = Largura posterior\n", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  p <- estado$parametros
  certo <- prcomp(caranguejos[medidas], scale. = TRUE)
  proporcao <- certo$sdev^2 / sum(certo$sdev^2)
  stopifnot(identical(estado$analise_id, "pca"), identical(p$componentes_usadas, 1L),
            identical(p$rotulos, list(largura_posterior_mm = "Largura posterior")),
            isTRUE(all.equal(estado$resultado_resumo$variancia_pc1, 100 * proporcao[1])),
            identical(estado$resultado_resumo$n, 200L),
            grepl("mostrar_codigo = TRUE", estado$codigo_r, fixed = TRUE))
  antigo <- trilha_executar(list(tipo = "pca", parametros = p), caranguejos)
  stopifnot(isTRUE(all.equal(antigo$tabela[["Variância (%)"]], 100 * proporcao)),
            inherits(antigo$grafico, "ggplot"), inherits(antigo$objeto, "prcomp"),
            identical(names(antigo$diagnosticos), c("Variável", "CP1", "Representação (%)")))
  ambiente <- new.env(); ambiente$dados <- caranguejos
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "pca", parametros = p),
                                             incluir_carregamento = FALSE)), ambiente)
  stopifnot(isTRUE(all.equal(abs(ambiente$cargas[, 1]), abs(cor(caranguejos[medidas], certo$x)[, 1]))))

  # O número escolhido vale, mesmo acima da análise paralela.
  session$setInputs(retencao = "numero", componentes = 3, padronizar = "nao", executar_analise = 2)
  p <- estado_execucao()$parametros
  stopifnot(identical(p$componentes_usadas, 3L), !p$padronizar,
            isTRUE(all.equal(resultado_rv()$resultado$variancia$autovalor,
                             prcomp(caranguejos[medidas])$sdev^2)))

  # O que a tela recusa, com o que fazer.
  recusa <- function(texto, ...) {
    session$setInputs(..., executar_analise = input$executar_analise + 1)
    erro <- try(resultado_rv(), silent = TRUE)
    stopifnot(inherits(erro, "try-error"), grepl(texto, as.character(erro), fixed = TRUE))
  }
  recusa("vai de 1 a 5", componentes = 9)
  recusa("duas componentes diferentes", componentes = 2, eixo_y = "1")
  recusa("vai até a CP5", eixo_y = "6")
  recusa("não é uma coluna", eixo_y = "2", rotulos = "largura = Largura")
  recusa("Com duas, a correlação", rotulos = "", variaveis = medidas[1:2])
})
# As colunas já marcadas deixam de fora códigos, datas e contagens de unidades.
stopifnot(identical(pca_colunas_padrao(pca_colunas(caranguejos, "variaveis")), medidas),
          is.element("sexo", pca_colunas(caranguejos, "grupo")),
          !is.element("id_caranguejo", pca_colunas(caranguejos, "grupo")),
          !any(is.element(c("n_peixes", "ano"), pca_colunas_padrao(c("n_peixes", "ano", "a", "b", "c")))))
# Um registro antigo, sem componentes_usadas, ainda roda.
antigo <- trilha_executar(list(tipo = "pca", parametros = list(
  variaveis = medidas, padronizar = TRUE, variavel_grupo = "sexo", semente = 2026L)), caranguejos)
stopifnot(inherits(antigo$grafico, "ggplot"), nrow(antigo$tabela) == 5L)

# Agrupamento: o automático lê a silhueta, e o número vai escrito no registro.
peixes <- as.data.frame(clara::carregar_dados("peixes_morfometria_multivariada"))
corpo <- c("da", "dalc", "dauc", "dlc", "dod", "dopl")
testServer(mod_agrupamentos_server, args = list(data_rv = reactiveVal(peixes), import_info = info_rv), {
  session$setInputs(variaveis = corpo, padronizar = "sim", distancia = "euclidiana", ligacao = "ward",
                    corte = "automatico", numero_grupos = 3, grupo = "especie", nomes = "",
                    rotulos = "da = Distância anal\n", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  p <- estado$parametros
  arvore <- hclust(dist(scale(peixes[corpo])), "ward.D2")
  silhuetas <- vapply(2:8, function(k)
    mean(cluster::silhouette(cutree(arvore, k), dist(scale(peixes[corpo])))[, 3]), 1)
  stopifnot(identical(estado$analise_id, "hca"), identical(p$numero_grupos_usado, 3L),
            which.max(silhuetas) + 1L == 3L,
            isTRUE(all.equal(estado$resultado_resumo$silhueta, max(silhuetas))),
            identical(estado$resultado_resumo$n, 299L),
            grepl("mostrar_codigo = TRUE", estado$codigo_r, fixed = TRUE),
            grepl("Lepomis gibbosus", output$clara_ui$html, fixed = TRUE),
            grepl("este", output$quantos_ui$html, fixed = TRUE))
  refeito <- trilha_executar(list(tipo = "hca", parametros = p), peixes)
  grupos <- cutree(arvore, 3)
  # O mesmo agrupamento, com qualquer numeração.
  stopifnot(sum(table(refeito$tabela$Grupo, grupos) > 0) == 3L,
            inherits(refeito$grafico, "ggplot"), inherits(refeito$objeto, "hclust"))
  ambiente <- new.env(); ambiente$dados <- peixes
  grDevices::pdf(NULL)
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "hca", parametros = p),
                                             incluir_carregamento = FALSE)), ambiente)
  grDevices::dev.off()
  stopifnot(isTRUE(all.equal(ambiente$arvore$height, arvore$height)))

  # O número escolhido vale, mesmo contra a silhueta.
  session$setInputs(corte = "numero", numero_grupos = 5, padronizar = "nao", ligacao = "media",
                    executar_analise = 2)
  p <- estado_execucao()$parametros
  stopifnot(identical(p$numero_grupos_usado, 5L), !p$padronizar,
            isTRUE(all.equal(resultado_rv()$resultado$modelo$height,
                             hclust(dist(peixes[corpo]), "average")$height)))

  # O que a tela recusa, com o que fazer.
  recusa <- function(texto, ...) {
    session$setInputs(..., executar_analise = input$executar_analise + 1)
    erro <- try(resultado_rv(), silent = TRUE)
    stopifnot(inherits(erro, "try-error"), grepl(texto, as.character(erro), fixed = TRUE))
  }
  recusa("vai de 1", numero_grupos = 0)
  recusa("só vale com a distância euclidiana", numero_grupos = 3, distancia = "manhattan", ligacao = "ward")
  recusa("até 80 observações", ligacao = "media", nomes = "especie")
  recusa("não é uma coluna", nomes = "", rotulos = "largura = Largura")
  recusa("duas variáveis ou mais", rotulos = "", variaveis = corpo[1])
})
# Uma nuvem só, esticada pelo tamanho: o automático não corta.
r <- agrupamento_clara_rodar(caranguejos, list(variaveis = medidas, padronizar = TRUE, distancia = "euclidiana",
  ligacao = "ward", corte = "automatico", grupo = "sexo", nomes = "", rotulos = list(), titulo_grafico = ""))
stopifnot(identical(r$parametros$numero_grupos_usado, 1L))
# Um registro antigo, com os nomes do R, ainda roda; o que saiu diz o que fazer.
antigo <- list(variaveis = medidas, padronizar = TRUE, distancia = "euclidean", ligacao = "average",
               numero_grupos = 4L, mostrar_rotulos = FALSE, variavel_rotulo = "none")
stopifnot(identical(trilha_executar(list(tipo = "hca", parametros = antigo), caranguejos)$objeto$method, "average"))
antigo$ligacao <- "single"
saiu <- try(trilha_executar(list(tipo = "hca", parametros = antigo), caranguejos), silent = TRUE)
stopifnot(inherits(saiu, "try-error"), grepl("refaça a análise na tela", saiu, fixed = TRUE))

# K-means: o mesmo módulo, com o outro método. Não há distância nem ligação.
testServer(mod_agrupamentos_server, args = list(data_rv = reactiveVal(peixes), import_info = info_rv, metodo = "kmeans"), {
  session$setInputs(variaveis = corpo, padronizar = "sim", corte = "automatico", numero_grupos = 3,
                    grupo = "especie", setas = 4, rotulos = "da = Distância anal\n", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  p <- estado$parametros
  x <- scale(peixes[corpo])
  dividir <- function(k) { set.seed(1); kmeans(x, k, nstart = 50, iter.max = 100) }
  silhuetas <- vapply(2:8, function(k) mean(cluster::silhouette(dividir(k)$cluster, dist(x))[, 3]), 1)
  k <- which.max(silhuetas) + 1L
  stopifnot(identical(estado$analise_id, "kmeans"), identical(estado$tipo, "kmeans"),
            identical(p$numero_grupos_usado, k), identical(p$setas, 4L),
            is.null(p$distancia), is.null(p$ligacao),
            isTRUE(all.equal(estado$resultado_resumo$silhueta, max(silhuetas))),
            grepl('metodo           = "kmeans"', estado$codigo_r, fixed = TRUE),
            grepl("setas         = 4", estado$codigo_r, fixed = TRUE),
            grepl("Lepomis gibbosus", output$clara_ui$html, fixed = TRUE),
            grepl("cotovelo", output$quantos_ui$html, fixed = TRUE),
            grepl("Onde a tentativa parou", output$quantos_ui$html, fixed = TRUE),
            grepl("arredondados", output$conferir_ui$html, fixed = TRUE))
  refeito <- trilha_executar(list(tipo = "kmeans", parametros = p), peixes)
  stopifnot(sum(table(refeito$tabela$Grupo, dividir(k)$cluster) > 0) == k,
            inherits(refeito$grafico, "ggplot"), inherits(refeito$objeto, "kmeans"))
  ambiente <- new.env(); ambiente$dados <- peixes
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "kmeans", parametros = p),
                                             incluir_carregamento = FALSE)), ambiente)
  stopifnot(identical(sort(ambiente$grupos$size), sort(refeito$objeto$size)))
  # Uma escolha na faixa e outra fora dela.
  session$setInputs(corte = "numero", numero_grupos = 0, executar_analise = 2)
  erro <- try(resultado_rv(), silent = TRUE)
  stopifnot(inherits(erro, "try-error"), grepl("sem dividir", erro, fixed = TRUE))
  session$setInputs(numero_grupos = 2, padronizar = "nao", setas = NA, executar_analise = 3)
  p <- estado_execucao()$parametros
  stopifnot(identical(p$numero_grupos_usado, 2L), !p$padronizar, identical(p$setas, 5L))
})
# O tamanho dos caranguejos não passa da nuvem: o automático não divide.
r <- agrupamento_clara_rodar(caranguejos, list(variaveis = medidas, padronizar = TRUE, corte = "automatico",
  grupo = "sexo", setas = 5L, rotulos = list(), titulo_grafico = ""), "kmeans")
stopifnot(identical(r$parametros$numero_grupos_usado, 1L), inherits(agrupamento_clara_figura(r, "kmeans"), "ggplot"))

# PCoA e NMDS: uma base com uma coluna por espécie sugere as espécies e a
# Bray-Curtis; a troca de método troca a conta.
rios <- as.data.frame(clara::carregar_dados("enobieta_baci"))
taxons <- grep("^n_", names(rios), value = TRUE)
rios_campanha <- aggregate(rios[taxons], rios[c("local_id", "campanha", "condicao")], mean)
sugestao <- escolha_sugerir(rios)
stopifnot(setequal(sugestao$variaveis, taxons), identical(sugestao$distancia, "bray_curtis"),
          identical(escolha_sugerir(caranguejos)$distancia, "euclidiana"),
          identical(escolha_prefixo(taxons, names(rios)), "n_"),
          identical(escolha_prefixo(taxons[-1], names(rios)), ""),
          identical(permanova_unidade_provavel(rios, "condicao", taxons), "local_id"),
          identical(permanova_unidade_provavel(caranguejos, "sexo", medidas), ""))
testServer(mod_escalonamentos_server, args = list(data_rv = reactiveVal(rios_campanha), import_info = info_rv), {
  session$setInputs(variaveis = taxons, distancia = "bray_curtis", transformar = "raiz", padronizar = "sim",
                    metodo = "pcoa", dimensoes = "2", eixos = "1,2", grupo = "condicao", contorno = TRUE,
                    setas = 6, rotulos = "", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  p <- estado$parametros
  d <- vegan::vegdist(sqrt(rios_campanha[taxons]), "bray")
  autovalores <- cmdscale(d, eig = TRUE)$eig
  stopifnot(identical(estado$tipo, "escalonamento"), identical(p$prefixo, "n_"), is.null(p$padronizar),
            isTRUE(all.equal(estado$resultado_resumo$variacao,
                             sum(autovalores[1:2]) / sum(autovalores[autovalores > 0]))),
            grepl('starts_with("n_")', estado$codigo_r, fixed = TRUE),
            grepl("Concordância", output$conferir_ui$html, fixed = TRUE),
            grepl("Representação", output$clara_ui$html, fixed = TRUE))
  ambiente <- new.env(); ambiente$dados <- rios_campanha
  grDevices::pdf(NULL)
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "escalonamento", parametros = p), incluir_carregamento = FALSE)), ambiente)
  session$setInputs(metodo = "nmds", executar_analise = 2)
  p <- estado_execucao()$parametros
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "escalonamento", parametros = p), incluir_carregamento = FALSE)), ambiente)
  grDevices::dev.off()
  stopifnot(isTRUE(all.equal(ambiente$mapa$stress, estado_execucao()$resultado_resumo$stress, tolerance = 1e-6)),
            isTRUE(all.equal(trilha_executar(list(tipo = "escalonamento", parametros = p), rios_campanha)$objeto$stress,
                             ambiente$mapa$stress, tolerance = 1e-6)))
  recusa <- function(texto, ...) {
    session$setInputs(..., executar_analise = input$executar_analise + 1)
    erro <- try(resultado_rv(), silent = TRUE)
    stopifnot(inherits(erro, "try-error"), grepl(texto, as.character(erro), fixed = TRUE))
  }
  recusa("duas variáveis ou mais", variaveis = taxons[1])
  recusa("não é uma coluna", variaveis = taxons, rotulos = "zz = Nada")
})

# PERMANOVA: sem a unidade, a tela avisa; com ela, a conta é a das médias.
testServer(mod_permanova_server, args = list(data_rv = reactiveVal(rios), import_info = info_rv), {
  session$setInputs(variaveis = taxons, distancia = "bray_curtis", transformar = "raiz", padronizar = "sim",
                    grupo = "condicao", unidade = "", permutacoes = "999", semente = 1, ajuste_p = "holm", setas = 5,
                    rotulos = "condicao = Condição", titulo_grafico = "")
  session$setInputs(executar_analise = 1)
  stopifnot(grepl("Cada linha é mesmo independente", output$clara_ui$html, fixed = TRUE))
  session$setInputs(unidade = "local_id", executar_analise = 2)
  estado <- estado_execucao()
  p <- estado$parametros
  medias <- aggregate(rios[taxons], rios[c("local_id", "condicao")], mean)
  certo <- vegan::adonis2(vegan::vegdist(sqrt(medias[taxons]), "bray") ~ medias$condicao, permutations = 9)
  stopifnot(identical(estado$tipo, "permanova"), isTRUE(all.equal(estado$resultado_resumo$f, certo$F[1])),
            identical(estado$resultado_resumo$n, 11L), identical(estado$resultado_resumo$conclusao, "posicao"),
            !grepl("Cada linha é mesmo independente", output$clara_ui$html, fixed = TRUE),
            grepl("Menor p corrigido", output$pares_ui$html, fixed = TRUE),
            grepl("errado", output$conferir_ui$html, fixed = TRUE),
            grepl("espalha", output$espalhamento_ui$html, fixed = TRUE))
  refeito <- trilha_executar(list(tipo = "permanova", parametros = p), rios)
  ambiente <- new.env(); ambiente$dados <- rios
  eval(parse(text = exportacao_codigo_estudo(list(tipo = "permanova", parametros = p), incluir_carregamento = FALSE)), ambiente)
  stopifnot(isTRUE(all.equal(refeito$objeto$F[1], certo$F[1])), isTRUE(all.equal(ambiente$modelo$F[1], certo$F[1])))
  recusa <- function(texto, ...) {
    session$setInputs(..., executar_analise = input$executar_analise + 1)
    erro <- try(resultado_rv(), silent = TRUE)
    stopifnot(inherits(erro, "try-error"), grepl(texto, as.character(erro), fixed = TRUE))
  }
  recusa("duas colunas diferentes", unidade = "condicao")
  recusa("medidas repetidas ou blocos", unidade = "campanha")
  recusa("Escreva a semente", unidade = "local_id", semente = NA)
})
# O hierárquico com as espécies: a mesma distância do vegan.
r <- agrupamento_clara_rodar(rios_campanha, list(variaveis = taxons, prefixo = "n_", distancia = "bray_curtis",
  transformar = "raiz", ligacao = "media", corte = "automatico", grupo = "", nomes = "", rotulos = list(), titulo_grafico = ""))
stopifnot(isTRUE(all.equal(r$resultado$modelo$height,
                           hclust(vegan::vegdist(sqrt(rios_campanha[taxons]), "bray"), "average")$height)))

cat("OK: estados de execução dos oito módulos da Fase 3C\n")
