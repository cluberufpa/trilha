# Execute de inst/app. A tela da ANOVA com subamostras roda a ClaRa: a chamada
# que ela avalia é a que o Projeto R escreve, os números batem com o aov() das
# médias por unidade e com o nlme::lme(), o erro da pseudorreplicação aparece
# marcado, os dados que não servem são explicados, e a análise sai pela rota
# ClaRa e pelo projeto com várias análises.
source("app.R", encoding = "UTF-8")

dados_clara <- function(nome) {
  ambiente <- new.env()
  utils::data(list = nome, package = "clara", envir = ambiente)
  as.data.frame(ambiente[[nome]])
}
enobieta <- dados_clara("enobieta_baci")
whitefish <- dados_clara("whitefish_salinidade")
casos <- list(
  riqueza = list(dados = subset(enobieta, campanha == "2017-11"), resposta = "riqueza_taxons",
                 fator = "condicao", unidade = "local_id",
                 f = c(4.39, 4.39, 16.87), p = c(0.081, 0.081, 0.000), unidades = 8L),
  shannon = list(dados = subset(enobieta, campanha == "2020-11"), resposta = "shannon",
                 fator = "condicao", unidade = "local_id",
                 f = c(8.20, 7.24, 7.24), p = c(0.012, 0.016, 0.002), unidades = 11L),
  osmolaridade = list(dados = subset(whitefish, dia == 252), resposta = "osmolaridade_total_mosm",
                      fator = "salinidade_ppt", unidade = "id_tanque",
                      f = c(1.77, 2.08, 2.96), p = c(0.232, 0.187, 0.071), unidades = 11L))

for (caso in casos) {
  medias <- stats::aggregate(caso$dados[[caso$resposta]],
                             list(grupo = factor(caso$dados[[caso$fator]]), unidade = caso$dados[[caso$unidade]]),
                             mean, na.rm = TRUE)
  referencia <- summary(aov(x ~ grupo, data = medias))[[1]]
  testServer(mod_anova_mista_server, args = list(dados_rv = reactive(caso$dados)), {
    session$setInputs(resposta = caso$resposta, fator = caso$fator, unidade = caso$unidade,
                      confianca = "0.95")
    stopifnot(identical(exec_ctrl$estado(), "aguardando"))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = "anova_mista_subamostras", parametros = estado$parametros)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_subamostras_clara_chamada(item, "tela")),
      isTRUE(all.equal(r$resultado$anova$f[1], referencia[["F value"]][1])),
      identical(round(r$resultado$caminhos$f, 2), caso$f),
      identical(round(r$resultado$caminhos$p, 3), caso$p),
      identical(estado$tipo, "anova_mista_subamostras"),
      identical(estado$resultado_resumo$n_unidades, caso$unidades),
      isTRUE(execucoes_validar_estado(estado)),
      grepl("médias por unidade", as.character(output$clara_ui$html), fixed = TRUE),
      grepl("pseudorreplicação", as.character(output$caminhos_ui$html), fixed = TRUE),
      grepl("Tukey", as.character(output$pares_ui$html), fixed = TRUE),
      grepl("Levene", as.character(output$diagnosticos_ui$html), fixed = TRUE))
    invisible(output$grafico); invisible(output$caixas); invisible(output$figura_pares)
    invisible(output$residuos); invisible(output$qq)
    invisible(parse(text = codigo()))
    stopifnot(grepl("lme(", codigo(), fixed = TRUE))
    session$setInputs(confianca = "0.99")
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
  })
}

# A sugestão inicial das colunas acha a unidade e o fator que não muda nela.
sugestao <- subamostras_sugerir(casos$riqueza$dados)
stopifnot(identical(sugestao$unidade, "local_id"), identical(sugestao$fator, "condicao"),
          identical(sugestao$resposta, "riqueza_taxons"))

# Código da unidade repetido de um grupo para outro, ou a mesma coluna em dois
# papéis: a tela explica.
repetido <- casos$riqueza$dados
repetido$local_id <- substring(repetido$local_id, 2)
for (caso in list(list("local_id", "código único"), list("condicao", "colunas diferentes"))) {
  testServer(mod_anova_mista_server, args = list(dados_rv = reactive(repetido)), {
    session$setInputs(resposta = "riqueza_taxons", fator = "condicao", unidade = caso[[1]],
                      confianca = "0.95")
    session$setInputs(executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[2]], mensagem, fixed = TRUE))
  })
}

# ---- A rota ClaRa e o projeto com várias análises ------------------------------
# Um registro antigo, com a coluna da subamostra, segue valendo.
item <- list(tipo = "anova_mista_subamostras", incluir_word = TRUE, estado_dependencia = "Atualizada",
             saidas_word = c("narrativa", "tabela"),
             parametros = list(resposta = "riqueza_taxons", fator = "condicao", unidade = "local_id",
                               subamostra = "subamostra_surber", nivel_confianca = .95))
manifesto <- list(secoes_globais = list(), execucoes = list(e = item))
stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "subamostras_clara"),
          exportacao_validar_manifesto(manifesto)$ok)

motor <- trilha_anova_mista(casos$riqueza$dados, item$parametros)
stopifnot(identical(round(motor$tabela$F, 2), casos$riqueza$f),
          grepl("errado", motor$tabela$Conta[3], fixed = TRUE),
          inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE))

ambiente <- new.env()
ambiente$dados <- ambiente$dados_analise <- casos$riqueza$dados
invisible(utils::capture.output(eval(
  parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)))
stopifnot(round(summary(ambiente$modelo_simples)[[1]][["F value"]][1], 2) == 4.39,
          round(nlme::anova.lme(ambiente$modelo_misto)[["F-value"]][2], 2) == 4.39)

# A ficha do planejamento não entra aqui: o planejamento acontece antes da
# coleta e não precisa estar ligado às análises (decisão do professor,
# 10/10/2026). O que a tela de variáveis de coleta põe na ficha, inclusive
# as subamostras do sorteio por conglomerados, é conferido em
# test_sortear_marco.R.

cat("OK: ANOVA com subamostras em ClaRa, da tela à rota do Projeto R.\n")
