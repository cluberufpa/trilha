# Execute de inst/app. A tela da regressão linear roda a ClaRa, com uma reta
# só ou uma reta por grupo: a chamada que ela avalia é a que o Projeto R
# escreve, os números batem com o lm() e as abas se montam sem erro.
source("app.R", encoding = "UTF-8")

siris <- as.data.frame(clara::carregar_dados("crabs_morfometria"))
info_rv <- reactive(list(source = "package", package = "clara", package_dataset = "crabs_morfometria"))
referencia <- lm(largura_posterior_mm ~ comprimento_carapaca_mm, data = siris)

entradas <- function(session, grupo = "none", por_grupo = FALSE, autocorrelacao = FALSE,
                     y = "largura_posterior_mm", x = "comprimento_carapaca_mm") {
  session$setInputs(
    var_y = y, var_x = x, var_group = grupo, grp_reg = por_grupo,
    avaliar_autocorrelacao = autocorrelacao, conf_level = 95, show_eq = TRUE,
    custom_title = "", custom_label_x = "Carapaça (mm)", custom_label_y = "Largura (mm)",
    rotulo_grupo = "Grupo medido", active_tab = "Tabela de Resultados"
  )
  session$setInputs(executar_analise = 1)
}

# 1. Uma reta só, sem grupo e com a cor por sexo.
for (grupo in c("none", "sexo")) {
  testServer(mod_regression_server, args = list(data_rv = reactive(siris), import_info = info_rv), {
    entradas(session, grupo = grupo, autocorrelacao = identical(grupo, "sexo"))
    r <- clara_rv()
    estado <- estado_execucao()
    item <- list(tipo = "regressao_linear", parametros = estado$parametros)
    stopifnot(
      inherits(r$resultado, "clara_regressao"),
      # A chamada da tela é a que o estado registrado escreve no projeto.
      identical(r$chamada, exportacao_regressao_clara_chamada(item, "tela")),
      isTRUE(all.equal(r$resultado$coeficientes$estimativa, unname(coef(referencia)))),
      isTRUE(all.equal(r$resultado$ajuste$r2, summary(referencia)$r.squared)),
      identical(nrow(r$resultado$pressupostos), if (identical(grupo, "sexo")) 3L else 2L),
      identical(r$resultado$nomes$rotulo_resposta, "Largura (mm)")
    )
    # O painel, as três figuras e o código se montam sem erro.
    stopifnot(grepl("relacionar_variaveis", as.character(output$tabela_resultados_ui$html), fixed = TRUE))
    invisible(output$fit_plot)
    invisible(output$resid_fit_plot)
    invisible(output$qq_plot)
    stopifnot(any(grepl("relacionar_variaveis(", r_code_text(), fixed = TRUE)),
              grepl("lm(largura_posterior_mm ~ comprimento_carapaca_mm", r_code_text(), fixed = TRUE))
  })
}

# 2. Uma reta por grupo, nas três conclusões: inclinações diferentes, retas
#    paralelas e uma reta só. O F é o da comparação de modelos do anova().
casos <- list(
  list(dados = "crabs_morfometria", y = "largura_posterior_mm", x = "comprimento_carapaca_mm",
       g = "sexo", conclusao = "inclinacoes_diferentes", passo = "supõe retas paralelas"),
  list(dados = "pinguins", y = "comprimento_bico_mm", x = "massa_g",
       g = "especie", conclusao = "paralelas", passo = "ANCOVA"),
  list(dados = "abalone_adultos", y = "diametro_mm", x = "comprimento_mm",
       g = "sexo", conclusao = "uma_reta", passo = "regressão linear simples"))
for (caso in casos) {
  dados <- as.data.frame(clara::carregar_dados(caso$dados))
  modelo <- function(direita) lm(reformulate(direita, caso$y), data = dados)
  comparacao <- anova(modelo(c(caso$x, caso$g)), modelo(paste(caso$x, caso$g, sep = "*")))
  testServer(mod_regression_server, args = list(data_rv = reactive(dados), import_info = info_rv), {
    entradas(session, grupo = caso$g, por_grupo = TRUE, y = caso$y, x = caso$x)
    r <- clara_rv()
    estado <- estado_execucao()
    item <- list(tipo = "regressao_linear", parametros = estado$parametros)
    html <- as.character(output$tabela_resultados_ui$html)
    stopifnot(
      inherits(r$resultado, "clara_retas"),
      identical(r$chamada, exportacao_regressao_clara_chamada(item, "tela")),
      any(grepl("grupos", r$chamada, fixed = TRUE)),
      identical(r$resultado$conclusao, caso$conclusao),
      isTRUE(all.equal(r$resultado$teste$f[1], comparacao$F[2])),
      isTRUE(all.equal(estado$resultado_resumo$p_inclinacoes, comparacao$`Pr(>F)`[2])),
      identical(r$resultado$nomes$rotulo_grupos, "Grupo medido"),
      # As duas perguntas, os pares e o próximo passo estão na tela.
      grepl("As retas são iguais?", html, fixed = TRUE),
      grepl("Comparações das inclinações", html, fixed = TRUE),
      grepl(caso$passo, html, fixed = TRUE),
      grepl("uma reta por", estado$titulo, fixed = TRUE),
      grepl("grupos", r_code_text(), fixed = TRUE),
      !grepl("EAPADados", r_code_text(), fixed = TRUE))
    invisible(parse(text = r_code_text()))
    invisible(output$fit_plot)
    invisible(output$resid_fit_plot)
    invisible(output$qq_plot)
  })
}

# 3. O que não serve é explicado, antes ou pela ClaRa.
p <- function(...) utils::modifyList(list(resposta = "largura_posterior_mm",
  preditor = "comprimento_carapaca_mm", grupo = "sexo", regressao_por_grupo = TRUE), list(...))
siris$codigo <- seq_len(nrow(siris))
stopifnot(is.null(regressao_validar(siris, p())),
  grepl("200 categorias", regressao_validar(siris, p(grupo = "codigo")), fixed = TRUE),
  is.null(regressao_validar(siris, p(grupo = "codigo", regressao_por_grupo = FALSE))),
  grepl("numérica", regressao_validar(siris, p(resposta = "sexo"))),
  grepl("diferentes", regressao_validar(siris, p(preditor = "largura_posterior_mm"))),
  is.element("sexo", regressao_colunas_grupo(siris)),
  !is.element("largura_posterior_mm", regressao_colunas_grupo(siris)))

# 4. Cada forma sai pelo seu molde em ClaRa. Com a ClaRa desligada (registros
#    antigos, com a base guardada), pelo exportador geral, sem molde.
item <- function(por_grupo, grupo = "sexo") list(tipo = "regressao_linear", incluir_word = TRUE,
  parametros = p(grupo = grupo, tipo_modelo = "linear", regressao_por_grupo = por_grupo,
                 nivel_confianca = .95))
molde_de <- function(item, ...) exportacao_molde_projeto_entrada(
  list(secoes_globais = list(), execucoes = list(e = item), ...))$pasta
stopifnot(identical(molde_de(item(FALSE)), "regressao_clara"),
  identical(molde_de(item(TRUE, "none")), "regressao_clara"),
  identical(molde_de(item(TRUE)), "retas_clara"),
  is.null(molde_de(item(TRUE), codigo_clara = FALSE)))
# Um registro anterior, sem o rótulo dos grupos, usa o nome da coluna.
stopifnot(any(grepl('rotulo_grupos *= "sexo"', exportacao_regressao_clara_chamada(item(TRUE), "tela"))))

cat("OK: tela da regressão linear com a ClaRa (uma reta, cor por grupo e uma reta por grupo).\n")
