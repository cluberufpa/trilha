# Execute de inst/app. A tela da tendência no tempo roda a ClaRa: a chamada que ela
# avalia é a que o Projeto R escreve, os números batem com o gls(), a planilha do
# Monitoramento entra sem preparo, e a análise sai pela rota ClaRa. O que daria
# ignorar a autocorrelação aparece na tela e no roteiro, e nunca no Word.
source("app.R", encoding = "UTF-8")
source("tests/apoio_contas_r_comum.R", encoding = "UTF-8")
source("tests/apoio_tendencia.R", encoding = "UTF-8")

tubaroes <- as.data.frame(clara::carregar_dados("cpue_tubarao"))
pescada <- as.data.frame(clara::carregar_dados("captura_pescada_amarela"))
anchova <- as.data.frame(clara::carregar_dados("anchova_norte_california"))
planilha <- tendencia_planilha_monitoramento()

casos <- list(
  tubaroes = list(dados = tubaroes, y = "cpue", data = "data", pontos = "embarcacao", mudanca = "porcentagem",
                  mudou = -11.6, tela = c("diminuiu", "3 ficaram sem dado", "Todos vão para o mesmo lado")),
  pescada = list(dados = pescada, y = "peso_balanca", data = "mes_ano", pontos = "embarcacao", mudanca = "unidade",
                 mudou = 441, tela = c("não houve evidência", "A conclusão mudaria", "menos de cinco anos")),
  anchova = list(dados = anchova, y = "desembarque_lb", data = "data", pontos = "", mudanca = "porcentagem",
                 mudou = -19.4, tela = "não foi a mesma no período todo"),
  planilha = list(dados = planilha, y = "captura_kg", data = "data_prevista", pontos = "local", mudanca = "unidade",
                  mudou = NA, tela = c("diminuiu", "1 ficou sem dado")))

for (caso in casos) testServer(mod_tendencia_server, args = list(data_rv = reactiveVal(caso$dados)), {
  session$setInputs(resposta = caso$y, data = caso$data, pontos = caso$pontos, mudanca = caso$mudanca,
                    confianca = "0.95", rotulo_resposta = "", rotulo_pontos = "", titulo_grafico = "")
  stopifnot(identical(exec_ctrl$estado(), "aguardando"), grepl("meses com dado", output$tamanho_ui$html, fixed = TRUE))
  session$setInputs(executar_analise = 1)
  r <- resultado_rv(); estado <- estado_execucao()
  item <- list(tipo = estado$tipo, parametros = estado$parametros)
  esperado <- tendencia_esperada(caso$dados, estado$parametros)
  tudo <- paste(output$clara_ui$html, output$caminhos_ui$html, output$diagnosticos_ui$html)
  stopifnot(
    identical(exec_ctrl$estado(), "atualizada"),
    identical(r$chamada, exportacao_tendencia_clara_chamada(item, "tela")),
    identical(estado$tipo, "tendencia"), isTRUE(execucoes_validar_estado(estado)),
    isTRUE(all.equal(estado$resultado_resumo$estatistica, esperado, tolerance = 1e-4)),
    is.na(caso$mudou) || abs(estado$resultado_resumo$mudanca_por_ano - caso$mudou) < 0.5 * 10^(-(caso$mudou %% 1 != 0)),
    all(vapply(caso$tela, grepl, logical(1), x = tudo, fixed = TRUE)),
    grepl("Ignorando a autocorrelação", output$caminhos_ui$html, fixed = TRUE),
    !grepl("Ignorando a autocorrelação", output$clara_ui$html, fixed = TRUE),
    identical(grepl("Cada ponto sozinho", tudo, fixed = TRUE), nzchar(caso$pontos)),
    !grepl("{{", codigo(), fixed = TRUE), !grepl("<<", codigo(), fixed = TRUE), !grepl(">NA<|NaN", tudo))
  invisible(output$grafico); invisible(output$qq); invisible(output$residuos)
  invisible(parse(text = codigo()))

  # A rota ClaRa e a reexecução.
  execucao <- c(item, list(incluir_word = TRUE, estado_dependencia = "Atualizada", saidas_word = c("narrativa", "tabela")))
  manifesto <- list(secoes_globais = list(), execucoes = list(e = execucao))
  motor <- trilha_executar(item, caso$dados)
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "tendencia_clara"),
            exportacao_validar_manifesto(manifesto)$ok,
            isTRUE(all.equal(motor$tabela$Estatística[1], esperado, tolerance = 1e-4)),
            inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE))
  # Mudar uma escolha pede nova execução.
  session$setInputs(confianca = "0.9")
  stopifnot(identical(exec_ctrl$estado(), "pendente"))
})

# A planilha do Monitoramento: a importação não aponta nada a corrigir, e a tela abre com
# a data do plano, o nome do ponto e a medida, sem o usuário escolher nada.
stopifnot(
  !length(importacao_conferir(planilha, list(), list(source = "local", file_name = "m.xlsx"))$itens),
  identical(tendencia_data_padrao(tendencia_colunas(planilha, "data")), "data_prevista"),
  identical(tendencia_pontos_padrao(tendencia_colunas(planilha, "pontos")), "local"),
  identical(setdiff(pca_colunas_padrao(pca_colunas(planilha, "variaveis")), c("ano", "mes", "dia", "observacao_id"))[1], "captura_kg"),
  identical(tendencia_data_padrao(tendencia_colunas(tubaroes, "data")), "data"),
  identical(tendencia_pontos_padrao(tendencia_colunas(tubaroes, "pontos")), "embarcacao"),
  !length(tendencia_colunas(tubaroes["cpue"], "data")), identical(tendencia_pontos_padrao(character()), ""))

# Os nomes e o título vão para a chamada e a figura.
item <- list(tipo = "tendencia", parametros = list(resposta = "cpue", data = "data", pontos = "", mudanca = "porcentagem",
  nivel_confianca = .9, rotulo_resposta = "CPUE (kg/dia)", rotulo_pontos = "", titulo_grafico = "Tubarões"))
chamada <- paste(exportacao_tendencia_clara_chamada(item, "script"), collapse = "\n")
stopifnot(grepl('rotulo_resposta = "CPUE (kg/dia)"', chamada, fixed = TRUE), grepl('"porcentagem"', chamada, fixed = TRUE),
          grepl("confianca       = 0.9", chamada, fixed = TRUE), !grepl("pontos", chamada, fixed = TRUE),
          grepl('"Tubarões"', paste(exportacao_tendencia_clara_figura(item, "script"), collapse = " "), fixed = TRUE))

# O relatório não traz a conta que ignora a autocorrelação; o roteiro traz.
molde <- function(arquivo) paste(readLines(file.path("templates/tendencia_clara", arquivo), encoding = "UTF-8"), collapse = "\n")
stopifnot(!grepl("caminhos|regressão comum", molde("relatorio.qmd")), grepl("resultado$caminhos", molde("analise_projeto.R"), fixed = TRUE),
          !grepl("ignor|regressão comum", paste(unlist(exportacao_tendencia_clara_textos(item)), collapse = " ")))

# O que não serve: a tela explica, com o que fazer.
problemas <- list(
  list(transform(tubaroes, data = format(data)), "cpue", "data", "unidade", "nenhuma coluna de data"),
  list(tubaroes, "cpue", "", "unidade", "Escolha a resposta e a data"),
  list(tubaroes[tubaroes$ano < 1996, ], "cpue", "data", "unidade", "menos de três anos"),
  list(transform(tubaroes, cpue = ifelse(ano == 2000, 0, cpue)), "cpue", "data", "porcentagem", "logaritmo"),
  list(tubaroes[tubaroes$mes == 5, ], "cpue", "data", "unidade", "mesmo mês do ano"))
for (caso in problemas) testServer(mod_tendencia_server, args = list(data_rv = reactiveVal(caso[[1]])), {
  session$setInputs(resposta = caso[[2]], data = caso[[3]], pontos = "", mudanca = caso[[4]], confianca = "0.95",
                    rotulo_resposta = "", rotulo_pontos = "", titulo_grafico = "", executar_analise = 1)
  mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
  if (!grepl(caso[[5]], mensagem, fixed = TRUE)) stop("Esperava '", caso[[5]], "' e veio: ", mensagem)
})

# A Linear simples aponta para cá quando o eixo X é o tempo, e só então.
stopifnot(grepl("Tendência no tempo", as.character(tendencia_aviso_ui(1995:2007, "ano")), fixed = TRUE),
          is.null(tendencia_aviso_ui(1:10, "comprimento_cm")))
testServer(mod_regression_server, args = list(data_rv = reactiveVal(tubaroes)), {
  session$setInputs(var_x = "ano", var_y = "cpue")
  stopifnot(grepl("Tendência no tempo", output$aviso_tempo$html, fixed = TRUE))
})
# A análise antiga não voltou.
stopifnot(!file.exists("modules/mod_series_temporais.R"))

cat("OK: tendência no tempo em ClaRa, da planilha do Monitoramento à rota do Projeto R.\n")
