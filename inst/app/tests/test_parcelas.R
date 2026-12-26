# Execute de inst/app. A tela das parcelas subdivididas roda a ClaRa: a chamada
# que ela avalia é a que o Projeto R escreve, os números batem com o aov() com
# Error(), o engano do erro único aparece marcado, os dados que não servem são
# explicados, e a análise sai pela rota ClaRa e pelo projeto com várias análises.
source("app.R", encoding = "UTF-8")

recifes <- as.data.frame(clara::carregar_dados("recifes_ostras_heatmap"))
enobieta <- as.data.frame(clara::carregar_dados("enobieta_baci"))
barragem <- stats::aggregate(riqueza_taxons ~ local_id + condicao + periodo,
                             data = droplevels(subset(enobieta, baci_elegivel)), FUN = mean)
# Não há conjunto real com blocos: três rações em tanques, duas densidades por
# tanque e quatro blocos, simulados.
set.seed(7)
blocos <- expand.grid(densidade = c("baixa", "alta"), racao = c("A", "B", "C"), bloco = 1:4,
                      stringsAsFactors = FALSE)
blocos$tanque <- paste0("B", blocos$bloco, blocos$racao)
blocos$ganho <- 20 + 2 * blocos$bloco + rep(rnorm(12, sd = 2), each = 2) + 4 * (blocos$racao == "C") -
  3 * (blocos$densidade == "alta") + rnorm(24)

casos <- list(
  verao = list(dados = subset(recifes, estacao == "verão" & ano == 2021),
               colunas = c("riqueza_especies_zona", "sitio", "zona_recife", "id_recife", ""),
               f = c(45.62, 21.11, 4.92), gl = c(18, 36, 36), parcelas = 21L, fora = 12L),
  inverno = list(dados = subset(recifes, estacao == "inverno" & ano == 2020 & sitio != "OP-CR"),
                 colunas = c("riqueza_especies_zona", "sitio", "zona_recife", "id_recife", ""),
                 f = c(14.87, 11.48, 1.60), gl = c(9, 18, 18), parcelas = 11L, fora = 12L),
  barragem = list(dados = barragem,
                  colunas = c("riqueza_taxons", "condicao", "periodo", "local_id", ""),
                  f = c(3.67, 0.64, 2.33), gl = c(6, 12, 12), parcelas = 8L, fora = 0L),
  blocos = list(dados = blocos, colunas = c("ganho", "racao", "densidade", "tanque", "bloco"),
                f = NULL, gl = c(6, 9, 9), parcelas = 12L, fora = 0L))

# O F de cada teste, direto do aov() com Error(), só com as parcelas completas.
f_do_aov <- function(dados, k) {
  d <- data.frame(y = dados[[k[1]]], a = factor(dados[[k[2]]]), b = factor(dados[[k[3]]]), p = dados[[k[4]]])
  if (nzchar(k[5])) d$bloco <- factor(dados[[k[5]]])
  d <- d[stats::complete.cases(d), ]
  d <- droplevels(d[stats::ave(rep(1, nrow(d)), d$p, FUN = sum) == nlevels(d$b), ])
  d$p <- factor(d$p)
  m <- summary(if (nzchar(k[5])) aov(y ~ bloco + a * b + Error(p), d) else aov(y ~ a * b + Error(p), d))
  entre <- m[[1]][[1]]; dentro <- m[[2]][[1]]
  c(entre[grep("^a", trimws(rownames(entre))), "F value"], dentro[1:2, "F value"])
}

entradas <- function(k) list(resposta = k[1], fator_a = k[2], fator_b = k[3], parcela = k[4], bloco = k[5],
                             confianca = "0.95")
for (caso in casos) {
  referencia <- f_do_aov(caso$dados, caso$colunas)
  if (!is.null(caso$f)) stopifnot(identical(round(referencia, 2), caso$f))
  testServer(mod_parcelas_server, args = list(dados_rv = reactive(caso$dados)), {
    do.call(session$setInputs, entradas(caso$colunas))
    stopifnot(identical(exec_ctrl$estado(), "aguardando"))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = "parcelas_subdivididas", parametros = estado$parametros)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_parcelas_clara_chamada(item, "tela")),
      isTRUE(all.equal(r$resultado$caminhos$f[1:3], referencia)),
      isTRUE(all.equal(r$resultado$caminhos$gl_erro[1:3], caso$gl)),
      identical(estado$resultado_resumo$n_parcelas, caso$parcelas),
      identical(as.integer(r$resultado$amostra$parcelas_excluidas), caso$fora),
      isTRUE(execucoes_validar_estado(estado)),
      grepl("ANOVA com dois erros", as.character(output$clara_ui$html), fixed = TRUE),
      grepl("errado: ignora as parcelas", as.character(output$erros_ui$html), fixed = TRUE),
      identical(grepl("ficaram de fora", as.character(output$erros_ui$html), fixed = TRUE), caso$fora > 0L),
      grepl("Tukey", as.character(output$pares_ui$html), fixed = TRUE),
      grepl("Mauchly", as.character(output$diagnosticos_ui$html), fixed = TRUE))
    invisible(output$grafico); invisible(output$residuos); invisible(output$qq)
    invisible(parse(text = codigo()))
    stopifnot(grepl(sprintf("Error(%s)", caso$colunas[4]), codigo(), fixed = TRUE))
    session$setInputs(confianca = "0.99")
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
  })
}

# A sugestão inicial das colunas acha a parcela, o fator dela e o da subparcela.
sugestao <- parcelas_sugerir(casos$verao$dados)
stopifnot(identical(sugestao$parcela, "id_recife"), identical(sugestao$fator_a, "sitio"),
          identical(sugestao$fator_b, "zona_recife"))
sugestao <- parcelas_sugerir(blocos)
stopifnot(identical(unlist(sugestao, use.names = FALSE), c("tanque", "racao", "densidade", "ganho")))

# Fatores trocados, código da parcela repetido e a mesma coluna em dois papéis:
# a tela explica.
repetido <- blocos
repetido$tanque <- repetido$bloco
problemas <- list(
  list(blocos, c("ganho", "densidade", "racao", "tanque", ""), "trocados"),
  list(repetido, c("ganho", "racao", "densidade", "tanque", ""), "código único"),
  list(blocos, c("ganho", "racao", "racao", "tanque", ""), "colunas diferentes"))
for (caso in problemas) {
  testServer(mod_parcelas_server, args = list(dados_rv = reactive(caso[[1]])), {
    do.call(session$setInputs, entradas(caso[[2]]))
    session$setInputs(executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[3]], mensagem, fixed = TRUE))
  })
}

# ---- A rota ClaRa e o projeto com várias análises ------------------------------
for (caso in casos[c("verao", "blocos")]) {
  k <- caso$colunas
  item <- list(tipo = "parcelas_subdivididas", incluir_word = TRUE, estado_dependencia = "Atualizada",
               saidas_word = c("narrativa", "tabela"),
               parametros = list(resposta = k[1], fator_a = k[2], fator_b = k[3], parcela = k[4],
                                 bloco = k[5], nivel_confianca = .95))
  manifesto <- list(secoes_globais = list(), execucoes = list(e = item))
  referencia <- f_do_aov(caso$dados, k)
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "parcelas_clara"),
            exportacao_validar_manifesto(manifesto)$ok)

  motor <- trilha_parcelas_subdivididas(caso$dados, item$parametros)
  stopifnot(isTRUE(all.equal(motor$tabela$F[match(k[2], motor$tabela$Fonte)], referencia[1])),
            inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE))

  ambiente <- new.env()
  ambiente$dados <- ambiente$dados_analise <- caso$dados
  invisible(utils::capture.output(eval(
    parse(text = exportacao_codigo_estudo(item, incluir_carregamento = FALSE)), ambiente)))
  dentro <- summary(ambiente$modelo_parcelas)[["Error: Within"]][[1]]
  stopifnot(isTRUE(all.equal(dentro[["F value"]][1:2], referencia[2:3])))
}

cat("OK: parcelas subdivididas em ClaRa, da tela à rota do Projeto R.\n")
