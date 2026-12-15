# Execute de inst/app. As telas do Mann-Whitney, do Wilcoxon pareado e do
# Kruskal-Wallis rodam a ClaRa: a chamada que elas avaliam é a que o Projeto
# R escreve, os números batem com o wilcox.test() nas três hipóteses
# (bilateral, maior e menor) e com o kruskal.test() e o p.adjust() nos três
# ajustes do Dunn, as abas se montam sem erro e os três testes saem pela
# rota ClaRa das medianas (o pareado, pela sua).
source("app.R", encoding = "UTF-8")

artemias <- as.data.frame(EAPADados::artemia)
info_rv <- reactive(list(source = "package", package_dataset = "artemia"))
alternativas_r <- c(two.sided = "bilateral", greater = "maior", less = "menor")

for (alternativa in names(alternativas_r)) {
  testServer(mod_nonparametric_server,
             args = list(data_rv = reactive(artemias), import_info = info_rv,
                         fixed_test = "mannwhitney"), {
    session$setInputs(mw_y = "taxa_crescimento_mg_dia", mw_x = "racao", mw_alt = alternativa,
                      active_tab = "Resultado do Teste")
    session$setInputs(executar_analise = 1)
    res <- test_results()
    estado <- estado_execucao()
    referencia <- wilcox.test(taxa_crescimento_mg_dia ~ racao, data = artemias, exact = FALSE,
                              conf.int = TRUE, alternative = alternativa)
    item <- list(tipo = "mann_whitney", parametros = estado$parametros)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      inherits(res$clara$resultado, "clara_medianas"),
      # A chamada da tela é a que o estado registrado escreve no projeto.
      identical(res$clara$chamada, exportacao_medianas_clara_chamada(item, "tela")),
      identical(res$clara$resultado$nomes$alternativa, alternativas_r[[alternativa]]),
      isTRUE(all.equal(res$clara$resultado$teste$p, referencia$p.value)),
      isTRUE(all.equal(estado$resultado_resumo$p_valor, referencia$p.value)),
      identical(estado$tipo, "mann_whitney"),
      identical(estado$parametros$alternativa, alternativa)
    )
    # O painel, a figura e o código se montam sem erro, e o código é R válido.
    stopifnot(grepl("comparar_medianas", as.character(output$clara_ui$html), fixed = TRUE))
    invisible(output$test_plot)
    invisible(parse(text = r_code_np()))
  })
}

# Três grupos não são um Mann-Whitney: a tela pede o Kruskal-Wallis.
tres <- rbind(artemias, data.frame(racao = "C", taxa_crescimento_mg_dia = c(3, 3.4, 3.9)))
testServer(mod_nonparametric_server,
           args = list(data_rv = reactive(tres), import_info = info_rv, fixed_test = "mannwhitney"), {
  session$setInputs(mw_y = "taxa_crescimento_mg_dia", mw_x = "racao", mw_alt = "two.sided")
  session$setInputs(executar_analise = 1)
  mensagem <- tryCatch({ test_results(); "" }, error = function(e) conditionMessage(e))
  stopifnot(grepl("Kruskal-Wallis", mensagem, fixed = TRUE))
})

# O Mann-Whitney sai pela rota ClaRa das medianas e passa na validação do
# manifesto; com a ClaRa desligada (registros antigos), não há rota para ele.
manifesto <- list(secoes_globais = list(), execucoes = list(e = list(
  tipo = "mann_whitney", incluir_word = TRUE, estado_dependencia = "Atualizada",
  saidas_word = c("narrativa", "tabela"),
  parametros = list(resposta = "taxa_crescimento_mg_dia", grupo = "racao",
                    alternativa = "less", nivel_confianca = .95))))
stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "medianas_clara"),
          exportacao_validar_manifesto(manifesto)$ok)
manifesto$codigo_clara <- FALSE
stopifnot(is.null(exportacao_molde_projeto_entrada(manifesto)))

# Kruskal-Wallis: as quatro rações dos bagres, nos três ajustes do Dunn.
bagres <- as.data.frame(EAPADados::isoproteica_bagre)
info_bagres <- reactive(list(source = "package", package_dataset = "isoproteica_bagre"))
referencia_kw <- kruskal.test(peso_g ~ racao, data = bagres)
metodos_r <- c(holm = "holm", bonferroni = "bonferroni", bh = "BH")
for (ajuste in names(metodos_r)) {
  testServer(mod_nonparametric_server,
             args = list(data_rv = reactive(bagres), import_info = info_bagres,
                         fixed_test = "kruskal"), {
    session$setInputs(kw_y = "peso_g", kw_x = "racao", kw_padjust = ajuste,
                      active_tab = "Resultado do Teste")
    session$setInputs(executar_analise = 1)
    res <- test_results()
    estado <- estado_execucao()
    item <- list(tipo = "kruskal_wallis", parametros = estado$parametros)
    pares <- res$clara$resultado$pares
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(res$clara$chamada, exportacao_medianas_clara_chamada(item, "tela")),
      isTRUE(all.equal(unname(res$clara$resultado$teste$h), unname(referencia_kw$statistic))),
      isTRUE(all.equal(pares$p_ajustado, p.adjust(pares$p, method = metodos_r[[ajuste]]))),
      identical(estado$tipo, "kruskal_wallis"),
      identical(estado$parametros$ajuste_p, ajuste),
      identical(estado$resultado_resumo$grupos, 4L)
    )
    html <- as.character(output$clara_ui$html)
    stopifnot(grepl("Comparações de Dunn", html, fixed = TRUE),
              grepl(c(holm = "Holm", bonferroni = "Bonferroni", bh = "Benjamini-Hochberg")[[ajuste]],
                    html, fixed = TRUE))
    invisible(output$test_plot)
    invisible(parse(text = r_code_np()))
  })
}

# Dois grupos não são um Kruskal-Wallis: a tela pede o Mann-Whitney.
testServer(mod_nonparametric_server,
           args = list(data_rv = reactive(artemias), import_info = info_rv, fixed_test = "kruskal"), {
  session$setInputs(kw_y = "taxa_crescimento_mg_dia", kw_x = "racao", kw_padjust = "holm")
  session$setInputs(executar_analise = 1)
  mensagem <- tryCatch({ test_results(); "" }, error = function(e) conditionMessage(e))
  stopifnot(grepl("Mann-Whitney", mensagem, fixed = TRUE))
})

# O Kruskal-Wallis também sai pela rota das medianas.
manifesto_kw <- list(secoes_globais = list(), execucoes = list(e = list(
  tipo = "kruskal_wallis", incluir_word = TRUE, estado_dependencia = "Atualizada",
  saidas_word = c("narrativa", "tabela"),
  parametros = list(resposta = "peso_g", grupo = "racao", ajuste_p = "bh", nivel_confianca = .95))))
stopifnot(identical(exportacao_molde_projeto_entrada(manifesto_kw)$pasta, "medianas_clara"),
          exportacao_validar_manifesto(manifesto_kw)$ok)

# Wilcoxon pareado: o peso de 14 peixes no início e no fim. A variável 1
# é antes, a 2 é depois, e a diferença é depois menos antes (o caminho
# antigo fazia 1 menos 2). Com um empate em |d|, o p é o aproximado.
pesagens <- data.frame(
  peso_antes  = c(21, 24, 19, 26, 22, 20, 25, 23, 18, 27, 24, 20, 22, NA),
  peso_depois = c(23, 29, 20, 26, 28, 21, 31, 24, 22, 29, 23, 19, 27, 25))
completos <- stats::na.omit(pesagens)
info_pesagens <- reactive(list(source = "local", file_name = "pesagens.xlsx"))
for (alternativa in names(alternativas_r)) {
  testServer(mod_nonparametric_server,
             args = list(data_rv = reactive(pesagens), import_info = info_pesagens,
                         fixed_test = "wilcoxon"), {
    session$setInputs(wil_1 = "peso_antes", wil_2 = "peso_depois", wil_alt = alternativa,
                      active_tab = "Resultado do Teste")
    session$setInputs(executar_analise = 1)
    res <- test_results()
    estado <- estado_execucao()
    referencia <- suppressWarnings(wilcox.test(completos$peso_depois, completos$peso_antes,
      paired = TRUE, exact = FALSE, conf.int = TRUE, alternative = alternativa))
    item <- list(tipo = "wilcoxon_pareado", parametros = estado$parametros)
    resultado <- res$clara$resultado
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(resultado$nomes$analise, "wilcoxon_pareado"),
      identical(res$clara$chamada, exportacao_wilcoxon_clara_chamada(item, "tela")),
      identical(resultado$nomes$alternativa, alternativas_r[[alternativa]]),
      isTRUE(all.equal(unname(resultado$teste$p), referencia$p.value)),
      isTRUE(all.equal(unname(resultado$teste$deslocamento), unname(referencia$estimate))),
      isTRUE(all.equal(estado$resultado_resumo$estatistica, unname(referencia$statistic))),
      identical(estado$resultado_resumo$n, 13L),
      is.null(estado$resultado_resumo$grupos),
      identical(estado$tipo, "wilcoxon_pareado"),
      identical(estado$parametros$variavel_1, "peso_antes"),
      identical(estado$parametros$alternativa, alternativa)
    )
    html <- as.character(output$clara_ui$html)
    stopifnot(grepl("peso_antes", html, fixed = TRUE),
              grepl("Resumo das medidas e da diferença", html, fixed = TRUE),
              grepl("Restaram 13 pares", html, fixed = TRUE))
    invisible(output$test_plot)
    invisible(parse(text = r_code_np()))
  })
}

# A mesma coluna duas vezes não é um par: a tela pede duas variáveis.
testServer(mod_nonparametric_server,
           args = list(data_rv = reactive(pesagens), import_info = info_pesagens,
                       fixed_test = "wilcoxon"), {
  session$setInputs(wil_1 = "peso_antes", wil_2 = "peso_antes", wil_alt = "two.sided")
  session$setInputs(executar_analise = 1)
  mensagem <- tryCatch({ test_results(); "" }, error = function(e) conditionMessage(e))
  stopifnot(grepl("duas variáveis diferentes", mensagem, fixed = TRUE))
})

# O Wilcoxon pareado sai pela sua rota ClaRa; com a ClaRa desligada, não há
# molde para ele.
manifesto_wil <- list(secoes_globais = list(), execucoes = list(e = list(
  tipo = "wilcoxon_pareado", incluir_word = TRUE, estado_dependencia = "Atualizada",
  saidas_word = c("narrativa", "tabela"),
  parametros = list(variavel_1 = "peso_antes", variavel_2 = "peso_depois",
                    alternativa = "greater", nivel_confianca = .95))))
stopifnot(identical(exportacao_molde_projeto_entrada(manifesto_wil)$pasta, "medianas_pareadas_clara"),
          exportacao_validar_manifesto(manifesto_wil)$ok)
manifesto_wil$codigo_clara <- FALSE
stopifnot(is.null(exportacao_molde_projeto_entrada(manifesto_wil)))

cat("OK: telas do Mann-Whitney e do Wilcoxon pareado (três hipóteses cada) e do Kruskal-Wallis (três ajustes) com a ClaRa.\n")
