# Execute de inst/app. A tela da regressão múltipla roda a ClaRa: a chamada que
# ela avalia é a que o Projeto R escreve, os números batem com o lm(), a
# categoria de referência vai escrita, nada é escolhido pela tela, os dados que
# não servem são explicados, e a análise sai pela rota ClaRa e pelo projeto com
# várias análises.
source("app.R", encoding = "UTF-8")

pinguins <- as.data.frame(clara::carregar_dados("pinguins"))
solha <- as.data.frame(clara::carregar_dados("solha_baltico_2008_t4"))
camaroes <- as.data.frame(clara::carregar_dados("camarao_vannamei_biometria"))
abalone <- as.data.frame(clara::carregar_dados("abalone_adultos"))
barbo <- as.data.frame(clara::carregar_dados("morfometria_barbo"))
medidas <- c("comprimento_nadadeira_mm", "comprimento_bico_mm", "profundidade_bico_mm")

casos <- list(
  pinguins = list(dados = pinguins, resposta = "massa_g", preditores = c(medidas, "especie"),
                  referencia = c(especie = "Gentoo"), cor = "especie", r2 = 0.847, tela = "Gentoo, a referência"),
  solha = list(dados = solha, resposta = "log_cpue_g", r2 = 0.613, tela = "Durbin-Watson", ordem = TRUE,
               preditores = c("temperatura_fundo_c", "salinidade", "oxigenio_dissolvido_mg_l", "profundidade_m")),
  camaroes = list(dados = camaroes, resposta = "peso_g", preditores = c("comprimento_cm", "cefalotorax_cm"),
                  r2 = 0.934, tela = "A linha 65 pesa muito"),
  abalone = list(dados = abalone, resposta = "peso_carne_g", r2 = 0.796, tela = "colinearidade alta",
                 preditores = c("comprimento_mm", "diametro_mm", "altura_mm")),
  barbo = list(dados = barbo, resposta = "altura_maxima_corpo", r2 = 0.898, tela = "não houve evidência de relação",
               preditores = c("distancia_dorsal_pelvica", "comprimento_cabeca", "diametro_horizontal_olho",
                              "comprimento_pre_anal")))
ajustar <- function(caso) {
  d <- na.omit(caso$dados[c(caso$resposta, caso$preditores)])
  for (coluna in names(caso$referencia)) d[[coluna]] <- relevel(factor(d[[coluna]]), ref = caso$referencia[[coluna]])
  lm(reformulate(caso$preditores, caso$resposta), d)
}

for (caso in casos) {
  modelo <- ajustar(caso)
  stopifnot(identical(round(summary(modelo)$r.squared, 3), caso$r2))
  testServer(mod_regressao_multipla_server, args = list(data_rv = reactiveVal(caso$dados)), {
    session$setInputs(resposta = caso$resposta, preditores = caso$preditores, cor = caso$cor %||% "",
                      confianca = "0.95", autocorrelacao = isTRUE(caso$ordem), rotulos = "", titulo_grafico = "")
    # Sem mexer na caixa, a referência é a primeira categoria.
    if (length(caso$referencia)) {
      stopifnot(identical(parametros()$referencia, list(especie = "Adelie")),
                grepl("Referência de especie", output$referencias_ui$html, fixed = TRUE))
      session$setInputs(ref_1 = "Gentoo", ref_2 = "Gentoo", ref_3 = "Gentoo")
    } else stopifnot(!length(parametros()$referencia))
    stopifnot(identical(exec_ctrl$estado(), "aguardando"))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    tudo <- paste(output$clara_ui$html, output$juntos_ui$html, output$diagnosticos_ui$html)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_multipla_clara_chamada(item, "tela")),
      identical(estado$tipo, "regressao_multipla"), isTRUE(execucoes_validar_estado(estado)),
      isTRUE(all.equal(r$resultado$coeficientes$estimativa, unname(coef(modelo)))),
      isTRUE(all.equal(estado$resultado_resumo$r2, summary(modelo)$r.squared)),
      grepl(caso$tela, tudo, fixed = TRUE), grepl("Todos os preditores escolhidos ficaram no modelo", tudo, fixed = TRUE),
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
    stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "multipla_clara"),
              exportacao_validar_manifesto(manifesto)$ok,
              isTRUE(all.equal(motor$tabela$Estimativa, unname(coef(modelo)))),
              inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE),
              isTRUE(all.equal(unname(coef(ambiente$modelo)), unname(coef(modelo)))))
    # Mudar um preditor pede nova execução.
    session$setInputs(preditores = rev(caso$preditores)[1:2])
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
  })
}

# A resposta sai da lista dos preditores; datas e códigos não entram.
stopifnot(!is.element("massa_g", multipla_colunas(pinguins, "massa_g")),
          !is.element("codigo", multipla_colunas(data.frame(codigo = letters, x = 1:26, z = 26:1), "x")))

# O que não serve: a tela explica.
problemas <- list(
  list(pinguins, "massa_g", medidas[1], "Linear Simples"),
  list(pinguins, "massa_g", c("especie", "ilha"), "comparar_fatores"),
  list(transform(pinguins, soma = comprimento_bico_mm + profundidade_bico_mm), "massa_g",
       c("comprimento_bico_mm", "profundidade_bico_mm", "soma"), "já está inteiro"),
  list(transform(pinguins, grande = as.numeric(massa_g > 4000)), "grande", medidas, "prever_ocorrencia"),
  list(pinguins[1:7, ], "massa_g", medidas, "linhas"))
for (caso in problemas) {
  testServer(mod_regressao_multipla_server, args = list(data_rv = reactiveVal(caso[[1]])), {
    session$setInputs(resposta = caso[[2]], preditores = caso[[3]], cor = "", confianca = "0.95",
                      rotulos = "", titulo_grafico = "", executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[4]], mensagem, fixed = TRUE))
  })
}
testServer(mod_regressao_multipla_server, args = list(data_rv = reactiveVal(pinguins[1:30, ])), {
  session$setInputs(resposta = "massa_g", preditores = medidas, cor = "", confianca = "0.95",
                    rotulos = "zz = Nada", titulo_grafico = "", executar_analise = 1)
  mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
  stopifnot(grepl("não é uma coluna", mensagem, fixed = TRUE),
            grepl("É pouco", output$tamanho_ui$html, fixed = TRUE))
})

# O aviso "em desenvolvimento" saiu do menu.
codigo_app <- paste(readLines("app.R", encoding = "UTF-8"), collapse = "\n")
stopifnot(!grepl("Módulo em Desenvolvimento", codigo_app, fixed = TRUE))

cat("OK: regressão linear múltipla em ClaRa, da tela à rota do Projeto R.\n")
