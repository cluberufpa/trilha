# Execute de inst/app. As duas telas de variâncias rodam a ClaRa: a chamada que
# elas avaliam é a que o Projeto R escreve, os números batem com o R comum, o
# automático escolhe pelo Shapiro-Wilk, os dados que não servem são explicados,
# e a análise sai pela rota ClaRa e pelo projeto com várias análises.
source("app.R", encoding = "UTF-8")

pescada <- as.data.frame(clara::carregar_dados("captura_pescada_amarela"))
camaroes <- as.data.frame(clara::carregar_dados("camarao_vannamei_biometria"))
artemia <- as.data.frame(clara::carregar_dados("artemia_racao"))
pinguins <- as.data.frame(clara::carregar_dados("pinguins"))
femeas <- subset(pinguins, especie == "Adelie" & sexo == "fêmea")

# O F do Levene centrado na mediana, pela ANOVA das distâncias até ela.
levene <- function(y, g) {
  distancias <- abs(y - stats::ave(y, g, FUN = stats::median))
  stats::anova(stats::lm(distancias ~ g))[["F value"]][1]
}
f_de <- function(d, k) unname(stats::var.test(stats::reformulate(k[2], k[1]), data = d)$statistic)

casos <- list(
  pescada = list(tipo = "duas", dados = pescada, colunas = c("peso_balanca", "periodo_sazonal"),
                 normal = TRUE, estatistica = f_de(pescada, c("peso_balanca", "periodo_sazonal")),
                 cv = FALSE, teste = "Teste F"),
  camaroes = list(tipo = "duas", dados = camaroes, colunas = c("peso_g", "origem"),
                  normal = FALSE, estatistica = levene(camaroes$peso_g, factor(camaroes$origem)),
                  cv = TRUE, teste = "Levene"),
  artemia = list(tipo = "duas", dados = artemia, colunas = c("taxa_crescimento_mg_dia", "racao"),
                 normal = TRUE, estatistica = f_de(artemia, c("taxa_crescimento_mg_dia", "racao")),
                 cv = FALSE, teste = "Teste F"),
  femeas = list(tipo = "uma", dados = femeas, colunas = "massa_g", referencia = 300,
                normal = TRUE, estatistica = 72 * var(femeas$massa_g) / 300^2, cv = FALSE,
                teste = "qui-quadrado"))
stopifnot(identical(round(vapply(casos, function(x) x$estatistica, 0), 2),
                    c(pescada = 1.46, camaroes = 14.63, artemia = 0.97, femeas = 58.05)))

entradas <- function(caso, normalidade = "auto", alternativa = "two.sided")
  c(list(resposta = caso$colunas[1], normalidade = normalidade, alternativa = alternativa, confianca = "0.95"),
    if (caso$tipo == "uma") list(dp_referencia = caso$referencia) else list(grupo = caso$colunas[2]))

for (caso in casos) {
  testServer(mod_variancias_server, args = list(dados_rv = reactive(caso$dados), tipo = caso$tipo), {
    do.call(session$setInputs, entradas(caso))
    stopifnot(identical(exec_ctrl$estado(), "aguardando"))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    tela <- as.character(output$clara_ui$html)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_variancias_clara_chamada(item, "tela")),
      identical(estado$parametros$normalidade_usada, caso$normal),
      isTRUE(all.equal(estado$resultado_resumo$estatistica, caso$estatistica)),
      isTRUE(execucoes_validar_estado(estado)),
      grepl("Shapiro-Wilk", tela, fixed = TRUE), grepl(caso$teste, tela, ignore.case = TRUE),
      identical(grepl("coeficiente de variação foi de", tela, fixed = TRUE), caso$cv),
      grepl("conferência", as.character(output$caminhos_ui$html), fixed = TRUE),
      grepl("Q-Q", as.character(output$diagnosticos_ui$html), fixed = TRUE))
    invisible(output$grafico); invisible(output$qq)
    if (caso$tipo == "duas") invisible(output$residuos)
    invisible(parse(text = codigo()))
    # O pesquisador escolhe o outro caminho: a escolha vai escrita na chamada.
    session$setInputs(normalidade = if (caso$normal) "nao" else "sim")
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
    session$setInputs(executar_analise = 2)
    stopifnot(any(grepl(paste0("normalidade +=", " ", !caso$normal), resultado_rv()$chamada)),
              grepl("escolha sua", as.character(output$clara_ui$html), fixed = TRUE),
              # O caminho que depende do pressuposto rejeitado aparece em vermelho.
              identical(grepl("alert-danger", as.character(output$clara_ui$html), fixed = TRUE), !caso$normal))
  })
}

# A ordem dos grupos aparece, e a hipótese unilateral a segue.
testServer(mod_variancias_server, args = list(dados_rv = reactive(pescada), tipo = "duas"), {
  do.call(session$setInputs, entradas(casos$pescada, "sim", "greater"))
  session$setInputs(executar_analise = 1)
  esperado <- stats::var.test(peso_balanca ~ periodo_sazonal, data = pescada, alternative = "greater")
  stopifnot(grepl("O primeiro grupo é chuvoso; o segundo, seco.", as.character(output$ordem_ui$html), fixed = TRUE),
            isTRUE(all.equal(resultado_rv()$resultado$teste$p, esperado$p.value)))
})

# Os dados que não servem: a tela explica.
problemas <- list(
  list("uma", femeas, list(resposta = "massa_g", dp_referencia = NA), "Escreva o desvio padrão de referência"),
  list("uma", femeas, list(resposta = "massa_g", dp_referencia = -1), "maior que zero"),
  list("duas", pinguins, list(resposta = "massa_g", grupo = ""), "Escolha a resposta e o grupo"),
  list("duas", pinguins, list(resposta = "massa_g", grupo = "especie"), "há 3 com dados"),
  list("duas", artemia[c(1:3, 11:20), ], list(resposta = "taxa_crescimento_mg_dia", grupo = "racao"), "pelo menos 5"))
for (caso in problemas) {
  testServer(mod_variancias_server, args = list(dados_rv = reactive(caso[[2]]), tipo = caso[[1]]), {
    do.call(session$setInputs, c(caso[[3]], list(confianca = "0.95", normalidade = "auto")))
    session$setInputs(executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[4]], mensagem, fixed = TRUE))
  })
}

# ---- A rota ClaRa e o projeto com várias análises ------------------------------
parametros_de <- function(caso) c(
  if (caso$tipo == "uma") list(variavel = caso$colunas, desvio_hipotetico = caso$referencia) else
    list(resposta = caso$colunas[1], grupo = caso$colunas[2]),
  list(alternativa = "two.sided", nivel_confianca = .95))
for (caso in casos) {
  tipo <- variancias_tipo_execucao(caso$tipo)
  item <- list(tipo = tipo, incluir_word = TRUE, estado_dependencia = "Atualizada",
               saidas_word = c("narrativa", "tabela"),
               parametros = c(parametros_de(caso), list(normalidade_usada = caso$normal)))
  manifesto <- list(secoes_globais = list(), execucoes = list(e = item))
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "variancias_clara"),
            exportacao_validar_manifesto(manifesto)$ok)

  motor <- trilha_executar(list(tipo = tipo, parametros = item$parametros), caso$dados)
  coluna <- if (caso$tipo == "uma") "Qui-quadrado" else "F"
  stopifnot(isTRUE(all.equal(motor$tabela[[coluna]], caso$estatistica)),
            inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE))

  ambiente <- new.env()
  ambiente$dados <- ambiente$dados_analise <- caso$dados
  invisible(utils::capture.output(eval(
    parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)))
  do_codigo <- if (caso$tipo == "uma") ambiente$qui_quadrado else
    if (caso$normal) unname(ambiente$resultado$statistic) else ambiente$levene[["F value"]][1]
  stopifnot(isTRUE(all.equal(do_codigo, caso$estatistica)))
}

# As casas do desvio padrão seguem o tamanho dele.
stopifnot(identical(vapply(c(1954, 269, 14.6, 1.46, 0.36, 0.012), variancias_casas, 0L), c(0L, 0L, 1L, 2L, 2L, 4L)))

# Um registro antigo, sem a escolha do caminho, continua no teste que a tela
# antiga fazia: o F.
antigo <- list(tipo = "teste_f_variancias", parametros = parametros_de(casos$camaroes))
stopifnot(any(grepl("normalidade     = TRUE", exportacao_variancias_clara_chamada(antigo, "tela"), fixed = TRUE)))

cat("OK: variâncias em ClaRa, das telas à rota do Projeto R.\n")
