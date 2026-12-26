# Execute de inst/app. As telas do Friedman e da ANOVA de medidas repetidas
# rodam a ClaRa: a chamada que elas avaliam é a que o Projeto R escreve, os
# números batem com o friedman.test(), o aov() com Error() e o mauchly.test(),
# a correção automática segue o Mauchly, quem não tem todas as medidas sai, e
# as duas análises saem pela rota ClaRa.
source("app.R", encoding = "UTF-8")

dados_clara <- function(nome) {
  ambiente <- new.env()
  utils::data(list = nome, package = "clara", envir = ambiente)
  as.data.frame(ambiente[[nome]])
}
sensorial <- dados_clara("tilapia_sensorial")
empilhar <- function(atributo) {
  colunas <- paste0(atributo, c("_controle", "_lippia", "_ocimum"))
  data.frame(id_avaliador = rep(sensorial$id_avaliador, 3),
             tratamento = rep(c("controle", "lippia", "ocimum"), each = nrow(sensorial)),
             nota = unlist(sensorial[colunas], use.names = FALSE))
}
percas <- dados_clara("percas_hipoxia")
percas <- droplevels(subset(percas, grupo == "Aquecimento agudo a 23 °C" &
                              is.element(saturacao_ar_pct, c(30, 50, 70, 90))))
esgana <- dados_clara("esgana_gata_ruido")
info <- reactive(list(source = "local", file_name = "dados.xlsx"))

# ---- Friedman ----------------------------------------------------------------
for (caso in list(list("aroma", 18.00, "holm"), list("sabor", 3.28, "bh"))) {
  base <- empilhar(caso[[1]])
  referencia <- friedman.test(nota ~ tratamento | id_avaliador, data = base)
  testServer(mod_repetidas_server,
             args = list(data_rv = reactive(base), import_info = info, tipo = "friedman"), {
    session$setInputs(resposta = "nota", grupo = "tratamento", individuo = "id_avaliador",
                      ajuste_p = caso[[3]], confianca = "0.95")
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = "friedman", parametros = estado$parametros)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_repetidas_clara_chamada(item, "tela")),
      isTRUE(all.equal(unname(r$resultado$teste$x2), unname(referencia$statistic))),
      isTRUE(all.equal(unname(r$resultado$teste$p), referencia$p.value)),
      round(estado$resultado_resumo$estatistica, 2) == caso[[2]],
      identical(estado$resultado_resumo$n, 122L), identical(estado$resultado_resumo$grupos, 3L),
      identical(estado$parametros$bloco, "id_avaliador"),
      identical(estado$parametros$ajuste_p, caso[[3]]),
      grepl("Kendall", as.character(output$clara_ui$html), fixed = TRUE),
      grepl("Dunn", as.character(output$pares_ui$html), fixed = TRUE),
      nzchar(as.character(output$diagnosticos_ui$html)))
    invisible(output$grafico)
    invisible(parse(text = codigo()))
  })
}

# ---- Medidas repetidas -------------------------------------------------------
# Percas: três peixes sem todas as medidas saem; o Mauchly não rejeita, e a
# escolha automática não corrige.
testServer(mod_repetidas_server,
           args = list(data_rv = reactive(percas), import_info = info, tipo = "anova_medidas_repetidas"), {
  session$setInputs(resposta = "consumo_o2_mg_kg_h", grupo = "saturacao_ar_pct", individuo = "id_peixe",
                    correcao = "auto", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  r <- resultado_rv(); estado <- estado_execucao()
  stopifnot(
    identical(r$chamada, exportacao_repetidas_clara_chamada(
      list(tipo = "anova_medidas_repetidas", parametros = estado$parametros), "tela")),
    round(estado$resultado_resumo$estatistica, 2) == 33.63,
    identical(estado$resultado_resumo$n, 13L),
    isTRUE(estado$parametros$esfericidade_usada),
    any(grepl("esfericidade    = TRUE", r$chamada, fixed = TRUE)),
    grepl("Mauchly", as.character(output$clara_ui$html), fixed = TRUE),
    grepl("não ter todas as medidas", as.character(output$diagnosticos_ui$html), fixed = TRUE))
  invisible(output$grafico); invisible(output$figura_pares)
  invisible(output$residuos); invisible(output$qq)
  invisible(parse(text = codigo()))
  # Escolha escrita: sempre corrigir.
  session$setInputs(correcao = "sempre")
  session$setInputs(executar_analise = 2)
  stopifnot(isFALSE(estado_execucao()$parametros$esfericidade_usada),
            any(grepl("= FALSE", resultado_rv()$chamada, fixed = TRUE)))
})

# Esgana-gata: o Mauchly rejeita, e a escolha automática corrige. O F é o do
# aov() com Error().
referencia <- summary(aov(velocidade_mm_s ~ ruido_visual + Error(factor(id_peixe)), data = esgana))
f_aov <- referencia[["Error: Within"]][[1]][["F value"]][1]
testServer(mod_repetidas_server,
           args = list(data_rv = reactive(esgana), import_info = info, tipo = "anova_medidas_repetidas"), {
  session$setInputs(resposta = "velocidade_mm_s", grupo = "ruido_visual", individuo = "id_peixe",
                    correcao = "auto", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  r <- resultado_rv(); estado <- estado_execucao()
  stopifnot(isTRUE(all.equal(unname(r$resultado$teste$f), f_aov)), round(f_aov, 2) == 373.70,
            round(r$resultado$teste$epsilon, 3) == 0.898,
            isFALSE(estado$parametros$esfericidade_usada),
            r$resultado$teste$gl_residuos < 429)
})

# Duas condições, ou a mesma coluna em dois papéis: a tela explica.
testServer(mod_repetidas_server,
           args = list(data_rv = reactive(percas), import_info = info, tipo = "anova_medidas_repetidas"), {
  session$setInputs(resposta = "consumo_o2_mg_kg_h", grupo = "id_peixe", individuo = "id_peixe",
                    correcao = "auto", confianca = "0.95")
  session$setInputs(executar_analise = 1)
  mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
  stopifnot(grepl("colunas diferentes", mensagem, fixed = TRUE))
})

# ---- A rota ClaRa e o projeto com várias análises ------------------------------
execucao <- function(tipo, parametros) list(tipo = tipo, incluir_word = TRUE,
  estado_dependencia = "Atualizada", saidas_word = c("narrativa", "tabela"), parametros = parametros)
itens <- list(
  friedman_clara = execucao("friedman", list(resposta = "nota", condicao = "tratamento",
    bloco = "id_avaliador", ajuste_p = "holm", nivel_confianca = .95)),
  repetidas_clara = execucao("anova_medidas_repetidas", list(resposta = "velocidade_mm_s",
    momento = "ruido_visual", sujeito = "id_peixe", correcao = "auto", esfericidade_usada = FALSE,
    nivel_confianca = .95)))
for (pasta in names(itens)) {
  manifesto <- list(secoes_globais = list(), execucoes = list(e = itens[[pasta]]))
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, pasta),
            exportacao_validar_manifesto(manifesto)$ok)
}
# O motor da Comunicação dá os mesmos números da tela, e o código que o projeto
# com várias análises escreve roda sozinho e dá o mesmo teste.
motor <- trilha_friedman(empilhar("aroma"), itens$friedman_clara$parametros)
stopifnot(round(motor$tabela[["Qui-quadrado de Friedman"]], 2) == 18.00, inherits(motor$grafico, "ggplot"))
motor <- trilha_anova_medidas_repetidas(esgana, itens$repetidas_clara$parametros)
stopifnot(isTRUE(all.equal(motor$tabela$F[2], f_aov)), motor$tabela[["p (Greenhouse-Geisser)"]][2] < .001)

rodar_codigo <- function(item, dados) {
  ambiente <- new.env()
  ambiente$dados <- ambiente$dados_analise <- dados
  linhas <- exportacao_codigo_estudo(item, incluir_carregamento = FALSE)
  saida <- NULL
  invisible(utils::capture.output(saida <- eval(parse(text = linhas), ambiente)))
  ambiente$ultimo <- saida
  ambiente
}
ambiente <- rodar_codigo(itens$friedman_clara, empilhar("aroma"))
stopifnot(isTRUE(all.equal(unname(ambiente$posteste$p_ajustado), unname(p.adjust(
  2 * pnorm(-abs(ambiente$z)), "holm")))), round(ambiente$posteste$p_ajustado[3], 3) == 0.007)
ambiente <- rodar_codigo(itens$repetidas_clara, esgana)
stopifnot(isTRUE(all.equal(summary(ambiente$modelo)[[1]][["F value"]][2], f_aov)))

cat("OK: Friedman e medidas repetidas em ClaRa, da tela à rota do Projeto R.\n")
