# Execute de inst/app. A tela das contagens roda a ClaRa: a chamada que ela
# avalia é a que o Projeto R escreve, os números batem com o glm() e o
# glm.nb(), o automático escolhe pelo teste entre as duas famílias, os dados
# que não são contagem são explicados, e a análise sai pela rota ClaRa e pelo
# projeto com várias análises.
source("app.R", encoding = "UTF-8")

recifes <- as.data.frame(clara::carregar_dados("recifes_ostras_heatmap"))
salvelino <- as.data.frame(clara::carregar_dados("salvelino_formalina_remocao"))
molinesias <- as.data.frame(clara::carregar_dados("molinesias_parasitos"))
larvas <- as.data.frame(clara::carregar_dados("larvas_peixes_captura"))
lebistes <- as.data.frame(clara::carregar_dados("lebistes_parasitos"))
lebistes <- droplevels(subset(lebistes, is.element(sexo, c("fêmea", "macho"))))

razao <- function(formula, dados, nb = TRUE) {
  modelo <- if (nb) MASS::glm.nb(formula, data = dados) else stats::glm(formula, stats::poisson(), dados)
  unname(exp(utils::tail(stats::coef(modelo), 1)))
}
casos <- list(
  recifes = list(dados = recifes, resposta = "riqueza_especies_zona", preditor = "estacao",
                 familia = "poisson", rt = razao(riqueza_especies_zona ~ estacao, recifes, FALSE), muda = FALSE),
  salvelino = list(dados = salvelino, resposta = "ovos_eclodidos", preditor = "remocao_semanal",
                   ajuste = "formalina", esforco = "ovos_iniciais", unidade = "ovo incubado",
                   familia = "binomial_negativa", muda = FALSE,
                   rt = razao(ovos_eclodidos ~ formalina + remocao_semanal + offset(log(ovos_iniciais)), salvelino)),
  molinesias = list(dados = molinesias, resposta = "parasitos_total_n", preditor = "especie", ajuste = "local",
                    familia = "binomial_negativa", rt = razao(parasitos_total_n ~ local + especie, molinesias), muda = TRUE),
  larvas = list(dados = larvas, resposta = "numero_larvas", preditor = "estacao", ajuste = "local",
                esforco = "esforco_h", unidade = "hora", familia = "binomial_negativa", muda = TRUE,
                rt = razao(numero_larvas ~ local + estacao + offset(log(esforco_h)), larvas)),
  lebistes = list(dados = lebistes, resposta = "contagem_parasitos", preditor = "sexo",
                  familia = "binomial_negativa", rt = razao(contagem_parasitos ~ sexo, lebistes), muda = FALSE))
# As razões de taxas conferidas para a sessão 13.
stopifnot(identical(round(vapply(casos, function(x) x$rt, 0), 3)[c("recifes", "salvelino", "lebistes")],
                    c(recifes = 0.717, salvelino = 8.881, lebistes = 0.613)))

entradas <- function(caso, familia = "auto") list(
  resposta = caso$resposta, preditor = caso$preditor, ajuste = caso$ajuste %||% "", esforco = caso$esforco %||% "",
  rotulo_esforco = caso$unidade %||% "", familia = familia, confianca = "0.95")

for (caso in casos) {
  testServer(mod_regressao_contagem_server, args = list(dados_rv = reactive(caso$dados)), {
    do.call(session$setInputs, entradas(caso))
    stopifnot(identical(exec_ctrl$estado(), "aguardando"))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    tela <- as.character(output$clara_ui$html)
    familias <- as.character(output$caminhos_ui$html)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_contagem_clara_chamada(item, "tela")),
      identical(estado$parametros$familia_usada, caso$familia),
      identical(estado$tipo, contagem_tipo_execucao(caso$familia)),
      identical(estado$analise_id, "regressao_contagem"),
      isTRUE(all.equal(utils::tail(r$resultado$coeficientes$razao_taxas, 1), caso$rt, tolerance = 1e-5)),
      isTRUE(execucoes_validar_estado(estado)),
      grepl("teste entre as duas famílias", tela, fixed = TRUE),
      # O offset se explica na tela, com o nome da unidade.
      identical(grepl("offset", tela, fixed = TRUE), !is.null(caso$esforco)),
      is.null(caso$unidade) || grepl(paste("por", caso$unidade), tela, fixed = TRUE),
      grepl("conferência", familias, fixed = TRUE),
      identical(grepl("mudou a conclusão", familias, fixed = TRUE), caso$muda),
      grepl("Zeros observados", as.character(output$diagnosticos_ui$html), fixed = TRUE),
      !grepl("{{", codigo(), fixed = TRUE), !grepl("<<", codigo(), fixed = TRUE))
    invisible(output$grafico); invisible(output$qq); invisible(output$residuos)
    invisible(parse(text = codigo()))
    # O pesquisador escolhe a outra família: ela vai escrita na chamada.
    outra <- setdiff(c("poisson", "binomial_negativa"), caso$familia)
    session$setInputs(familia = outra)
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
    session$setInputs(executar_analise = 2)
    stopifnot(any(grepl("familia +=", resultado_rv()$chamada)),
              any(grepl(outra, resultado_rv()$chamada, fixed = TRUE)),
              identical(estado_execucao()$tipo, contagem_tipo_execucao(outra)),
              grepl("escolha sua", as.character(output$clara_ui$html), fixed = TRUE),
              # O Poisson com superdispersão aparece em vermelho.
              identical(grepl("alert-danger", as.character(output$clara_ui$html), fixed = TRUE), outra == "poisson"))
  })
}

# Preditor numérico: a figura é a curva, e a tela avisa sobre códigos de grupos.
set.seed(5)
doses <- data.frame(dose = rep(1:20, 3))
doses$copepodes <- stats::rpois(60, exp(3 - 0.08 * doses$dose))
testServer(mod_regressao_contagem_server, args = list(dados_rv = reactive(doses)), {
  session$setInputs(resposta = "copepodes", preditor = "dose", esforco = "", ajuste = "", familia = "auto",
                    confianca = "0.95")
  session$setInputs(executar_analise = 1)
  item <- list(tipo = estado_execucao()$tipo, parametros = estado_execucao()$parametros)
  stopifnot(isTRUE(item$parametros$preditor_numerico),
            any(grepl("grafico_dispersao", exportacao_contagem_clara_figura(item, "script"), fixed = TRUE)),
            grepl("Preditor numérico", as.character(output$preditor_ui$html), fixed = TRUE),
            grepl("A cada unidade", as.character(output$clara_ui$html), fixed = TRUE))
  invisible(output$grafico); invisible(output$residuos)
})

# O que não é contagem: a tela explica.
problemas <- list(
  list(larvas, list(resposta = "numero_larvas", preditor = ""), "Escolha a contagem e o preditor"),
  list(larvas, list(resposta = "numero_larvas", preditor = "local", esforco = "numero_larvas"), "colunas diferentes"),
  list(transform(larvas, cpue = numero_larvas / esforco_h), list(resposta = "cpue", preditor = "local"), "CPUE"),
  list(molinesias, list(resposta = "infectado_01", preditor = "especie"), "presença ou ausência"),
  list(transform(larvas, esforco_h = 0), list(resposta = "numero_larvas", preditor = "local", esforco = "esforco_h"), "maior que zero"))
for (caso in problemas) {
  testServer(mod_regressao_contagem_server, args = list(dados_rv = reactive(caso[[1]])), {
    do.call(session$setInputs, utils::modifyList(list(esforco = "", ajuste = "", familia = "auto", confianca = "0.95"), caso[[2]]))
    session$setInputs(executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[3]], mensagem, fixed = TRUE))
  })
}

# ---- A rota ClaRa e o projeto com várias análises ------------------------------
for (caso in casos) {
  tipo <- contagem_tipo_execucao(caso$familia)
  item <- list(tipo = tipo, incluir_word = TRUE, estado_dependencia = "Atualizada",
               saidas_word = c("narrativa", "tabela"),
               parametros = list(resposta = caso$resposta, preditor = caso$preditor, ajuste = caso$ajuste %||% "",
                                 esforco = caso$esforco %||% "", familia_usada = caso$familia,
                                 preditor_numerico = FALSE, nivel_confianca = .95))
  manifesto <- list(secoes_globais = list(), execucoes = list(e = item))
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "contagem_clara"),
            exportacao_validar_manifesto(manifesto)$ok)
  motor <- trilha_executar(list(tipo = tipo, parametros = item$parametros), caso$dados)
  ambiente <- new.env()
  ambiente$dados <- ambiente$dados_analise <- caso$dados
  invisible(utils::capture.output(eval(
    parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)))
  stopifnot(isTRUE(all.equal(utils::tail(motor$tabela[["Razão de taxas"]], 1), caso$rt, tolerance = 1e-5)),
            inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE),
            isTRUE(all.equal(unname(exp(utils::tail(stats::coef(ambiente$modelo), 1))), caso$rt, tolerance = 1e-5)))
}

# Um registro da tela antiga, com vários preditores e offset, continua valendo
# no projeto com várias análises, e fica fora da rota ClaRa.
antigo <- list(tipo = "regressao_binomial_negativa", incluir_word = TRUE, estado_dependencia = "Atualizada",
               saidas_word = "tabela",
               parametros = list(resposta = "ovos_eclodidos", preditores = c("formalina", "remocao_semanal"),
                                 offset = "ovos_iniciais", usar_offset = TRUE))
ambiente <- new.env()
ambiente$dados <- ambiente$dados_analise <- salvelino
invisible(utils::capture.output(eval(
  parse(text = exportacao_codigo_estudo(antigo, incluir_carregamento = FALSE)), ambiente)))
motor <- trilha_executar(antigo[c("tipo", "parametros")], salvelino)
stopifnot(!exportacao_contagem_clara_aceita(list(secoes_globais = list(), execucoes = list(e = antigo))),
          isTRUE(all.equal(unname(exp(stats::coef(ambiente$modelo)[3])), casos$salvelino$rt, tolerance = 1e-5)),
          isTRUE(all.equal(motor$tabela[["Razão de taxas"]][3], casos$salvelino$rt, tolerance = 1e-5)))

# A ordem do menu é uma decisão pedagógica e deve permanecer explícita.
codigo_app <- paste(readLines("app.R", encoding = "UTF-8"), collapse = "\n")
posicoes <- vapply(c(
  'title = "Correlação"', 'title = "Linear Simples"', 'title = "Linear Múltipla"',
  'title = "Logística Binária"', 'title = "Poisson e Binomial Negativa"',
  'title = "Descobrindo o Modelo"', 'title = "Potência (peso e comprimento)"',
  'title = "Exponencial (porcentagem constante)"',
  'title = HTML("Estatística<br>Multivariada")'
), function(titulo) regexpr(titulo, codigo_app, fixed = TRUE)[[1]], integer(1))
stopifnot(all(posicoes > 0), identical(posicoes, sort(posicoes)))

cat("OK: contagens em ClaRa, da tela à rota do Projeto R.\n")
