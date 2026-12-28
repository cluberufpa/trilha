# Execute de inst/app. A tela das doses roda a ClaRa: a chamada que ela avalia é a
# que o Projeto R escreve, os números batem com o aov(), o grau automático é o que
# os testes indicam e vai escrito, a dose de máxima só se relata quando os dados
# permitem, e a análise sai pela rota ClaRa e pelo projeto com várias análises.
source("app.R", encoding = "UTF-8")

tilapias <- as.data.frame(clara::carregar_dados("tilapia_microalgas"))
nanno <- tilapias[tilapias$tipo_microalga != "tetraselmis", ]
tetra <- tilapias[tilapias$tipo_microalga != "nannochloropsis", ]
whitefish <- as.data.frame(clara::carregar_dados("whitefish_salinidade"))
whitefish$tanque <- paste(whitefish$id_tanque, whitefish$grupo_temperatura)
# SIMULADOS, só para o teste: blocos e doses com espaços desiguais.
set.seed(20)
em_blocos <- expand.grid(bloco = paste0("B", 1:4), dose = c(0, 5, 10, 20, 40))
em_blocos$peso <- 20 + .9 * em_blocos$dose - .018 * em_blocos$dose^2 +
  c(-2, 0, 1, 3)[as.integer(em_blocos$bloco)] + rnorm(20)

camaroes <- as.data.frame(clara::carregar_dados("camarao_saponina"))
casos <- list(
  saponina = list(dados = camaroes, y = "sod_u_ml", x = "saponina_g_kg", unidade = "tanque", f = 10.49, grau = 2,
                  conclusao = "maximo", tela = "6,35"),
  maximo = list(dados = nanno, y = "sobrevivencia_pct", x = "nivel_substituicao_pct",
                f = 36.6, grau = 2, conclusao = "maximo", tela = "alert-success"),
  fora = list(dados = nanno, y = "peso_final_medio_g", x = "nivel_substituicao_pct", f = NA, grau = 2,
              conclusao = "fora_da_faixa", tela = "alert-warning"),
  reta = list(dados = tetra, y = "triglicerideos_mg_dl", x = "nivel_substituicao_pct", f = NA, escolhido = "1", grau = 1,
              conclusao = "sem_curva", tela = "alta de ajuste"),
  tanques = list(dados = whitefish, y = "lactato_mmol_l", x = "salinidade_ppt", unidade = "tanque",
                 f = .15, grau = 0, conclusao = "sem_curva", tela = "média geral"),
  blocos = list(dados = em_blocos, y = "peso", x = "dose", blocos = "bloco", f = NA, grau = 2,
                conclusao = "maximo", tela = "descontada a variação entre os blocos"))
ajustar <- function(caso) {
  d <- stats::na.omit(caso$dados[c(caso$y, caso$x, caso$blocos, caso$unidade)])
  names(d) <- c("y", "x", if (!is.null(caso$blocos)) "b", if (!is.null(caso$unidade)) "u")
  if (!is.null(caso$unidade)) d <- aggregate(y ~ x + u, d, mean)
  tabela <- anova(if (is.null(caso$blocos)) lm(y ~ factor(x), d) else lm(y ~ b + factor(x), d))
  tabela["factor(x)", "F value"]
}

for (caso in casos) {
  f <- ajustar(caso)
  testServer(mod_doses_server, args = list(data_rv = reactiveVal(caso$dados)), {
    session$setInputs(resposta = caso$y, doses = caso$x, blocos = caso$blocos %||% "", unidade = caso$unidade %||% "",
                      grau = caso$escolhido %||% "auto", confianca = "0.95", rotulo_resposta = "", rotulo_doses = "",
                      rotulo_unidade = "", titulo_grafico = "")
    stopifnot(identical(exec_ctrl$estado(), "aguardando"), grepl("doses: 0", output$tamanho_ui$html, fixed = TRUE))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    tudo <- paste(output$clara_ui$html, output$ponto_ui$html, output$diagnosticos_ui$html)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_doses_clara_chamada(item, "tela")),
      any(grepl(sprintf("grau += %d", caso$grau), r$chamada)),
      identical(estado$tipo, "doses"), isTRUE(execucoes_validar_estado(estado)),
      isTRUE(all.equal(estado$resultado_resumo$estatistica, f)),
      is.na(caso$f) || identical(round(f, 2), caso$f),
      identical(estado$resultado_resumo$grau, as.integer(caso$grau)),
      # No automático, o grau usado é o que os testes indicam.
      !is.null(caso$escolhido) || r$resultado$sugestao == caso$grau,
      identical(estado$resultado_resumo$conclusao, caso$conclusao),
      grepl(caso$tela, tudo), identical(grepl("alert-success", tudo), identical(caso$conclusao, "maximo")),
      !grepl("{{", codigo(), fixed = TRUE), !grepl("<<", codigo(), fixed = TRUE), !grepl(">NA<", tudo, fixed = TRUE))
    invisible(output$grafico); invisible(output$qq); invisible(output$residuos)
    invisible(parse(text = codigo()))

    # A rota ClaRa, a reexecução e o código do projeto com várias análises.
    execucao <- c(item, list(incluir_word = TRUE, estado_dependencia = "Atualizada", saidas_word = c("narrativa", "tabela")))
    manifesto <- list(secoes_globais = list(), execucoes = list(e = execucao))
    motor <- trilha_executar(item, caso$dados)
    ambiente <- new.env()
    ambiente$dados <- caso$dados
    invisible(utils::capture.output(eval(
      parse(text = exportacao_codigo_estudo(execucao, incluir_carregamento = FALSE)), ambiente)))
    stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "doses_clara"),
              exportacao_validar_manifesto(manifesto)$ok,
              isTRUE(all.equal(motor$tabela$F[motor$tabela$Fonte == caso$x], f)),
              identical(nrow(motor$descritivos), nrow(r$resultado$resumo)),
              inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE),
              isTRUE(all.equal(anova(ambiente$modelo_anova)["factor(dose)", "F value"], f)),
              caso$grau == 0 || !is.null(caso$blocos) ||
                isTRUE(all.equal(unname(coef(ambiente$modelo)), r$resultado$coeficientes$estimativa)))
    # Mudar o grau pede nova execução.
    session$setInputs(grau = "3")
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
  })
}

# Os nomes e o título vão para a chamada e a figura.
item <- list(tipo = "doses", parametros = list(resposta = "peso", doses = "dose", blocos = "bloco", unidade = "",
  grau = "2", grau_usado = 2L, nivel_confianca = .9, rotulo_resposta = "Peso (g)", rotulo_doses = "Dose (g/kg)",
  titulo_grafico = "Pacu"))
chamada <- paste(exportacao_doses_clara_chamada(item, "script"), collapse = "\n")
stopifnot(grepl('rotulo_resposta = "Peso (g)"', chamada, fixed = TRUE), grepl("blocos          = bloco", chamada, fixed = TRUE),
          grepl("confianca       = 0.9", chamada, fixed = TRUE), !grepl("unidade", chamada, fixed = TRUE),
          grepl('"Pacu"', paste(exportacao_doses_clara_figura(item, "script"), collapse = " "), fixed = TRUE))

# As colunas que a tela oferece: quantidades com 3 a 12 valores.
colunas <- transform(em_blocos, dois = rep(1:2, 10), medida = seq_len(20))
stopifnot(identical(doses_colunas(colunas, "doses"), "dose"), is.element("bloco", doses_colunas(colunas, "blocos")),
          identical(doses_coluna_padrao(c("id_tanque", "ano", "dose_g")), "dose_g"))

# O que não serve: a tela explica.
problemas <- list(
  list(em_blocos, "peso", "", "", "2", "Escolha a resposta e as doses"),
  list(em_blocos, "peso", "dose", "dose", "2", "colunas diferentes"),
  list(em_blocos[em_blocos$bloco == "B1", ], "peso", "dose", "", "2", "sem repetição"),
  list(nanno, "sobrevivencia_pct", "nivel_substituicao_pct", "", "3", "o maior grau é 2"),
  list(transform(em_blocos, dose = letters[as.integer(factor(dose))]), "peso", "dose", "", "1", "comparar_medias()"))
for (caso in problemas) {
  testServer(mod_doses_server, args = list(data_rv = reactiveVal(caso[[1]])), {
    session$setInputs(resposta = caso[[2]], doses = caso[[3]], blocos = caso[[4]], unidade = "", grau = caso[[5]],
                      confianca = "0.95", rotulo_resposta = "", rotulo_doses = "", rotulo_unidade = "",
                      titulo_grafico = "", executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[6]], mensagem, fixed = TRUE))
  })
}

# As telas vizinhas apontam para esta: a polinomial e as da ANOVA, só quando o
# fator tem quantidades.
stopifnot(any(grepl("Doses (polinômios ortogonais)", curva_telas$polinomial$ler, fixed = TRUE)),
          grepl("Doses (polinômios ortogonais)", as.character(doses_aviso_ui(factor(c(0, 5, 10)), "dose")), fixed = TRUE),
          is.null(doses_aviso_ui(c("a", "b", "c"), "racao")), is.null(doses_aviso_ui(c(1, 2, 1), "sexo")))
testServer(mod_anova_server, args = list(data_rv = reactiveVal(em_blocos), import_info = reactiveVal(NULL)), {
  session$setInputs(var_y = "peso", var_x = "dose")
  stopifnot(grepl("forma da resposta", output$aviso_doses$html, fixed = TRUE))
  session$setInputs(var_x = "bloco")
  stopifnot(is.null(output$aviso_doses$html) || !nzchar(output$aviso_doses$html))
})
testServer(mod_anova_dois_fatores_server, args = list(data_rv = reactiveVal(em_blocos)), {
  session$setInputs(delineamento = "dbc", var_a = "dose")
  stopifnot(grepl("forma da resposta", output$aviso_doses$html, fixed = TRUE))
})

cat("OK: doses por polinômios ortogonais em ClaRa, da tela à rota do Projeto R.\n")
