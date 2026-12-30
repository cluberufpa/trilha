# Execute de inst/app. A tela da superfície de resposta roda a ClaRa: a chamada
# que ela avalia é a que o Projeto R escreve, os números batem com o lm(), o
# ponto estacionário só se relata quando os dados permitem, os dados que não
# servem são explicados, e a análise sai pela rota ClaRa e pelo projeto com
# várias análises.
source("app.R", encoding = "UTF-8")
source("tests/apoio_contas_r_comum.R", encoding = "UTF-8")

artemia <- as.data.frame(clara::carregar_dados("artemia_eclosao"))
solha <- as.data.frame(clara::carregar_dados("solha_baltico_2008_t4"))
camaroes <- as.data.frame(clara::carregar_dados("camarao_vannamei_biometria"))
truta <- as.data.frame(clara::carregar_dados("truta_riacho_crescimento"))
# SIMULADOS, só para o teste: nenhum conjunto da ClaRa tem um máximo a relatar.
set.seed(19)
tanques <- expand.grid(temperatura = c(20, 23, 26, 29, 32), salinidade = c(10, 15, 20, 25, 30), tanque = 1:3)
tanques$sobrevivencia <- 88 - .55 * (tanques$temperatura - 26.5)^2 - .13 * (tanques$salinidade - 19)^2 + rnorm(75, 0, 4)

casos <- list(
  artemia = list(dados = artemia, resposta = "eclosao_pct", preditores = c("fotoperiodo_h", "temperatura_c"),
                 f = 26.12, conclusao = "impreciso", tela = "sua região de confiança"),
  sela = list(dados = solha, resposta = "log_cpue_g", preditores = c("temperatura_fundo_c", "salinidade"),
              f = 22.96, conclusao = "sela", tela = "não, é uma sela"),
  fora = list(dados = solha, resposta = "log_cpue_g", preditores = c("oxigenio_dissolvido_mg_l", "profundidade_m"),
              f = 5.41, conclusao = "fora_da_regiao", tela = "fica fora da região medida"),
  camaroes = list(dados = camaroes, resposta = "peso_g", preditores = c("comprimento_cm", "cefalotorax_cm"),
                  f = 21.07, conclusao = "sela", tela = "Falta de ajuste", falta = TRUE),
  truta = list(dados = truta, resposta = "crescimento_especifico_pct_dia", preditores = c("racao_g", "massa_inicial_g"),
               f = 1.3, conclusao = "sem_curva", tela = "um plano basta|Um plano, com um coeficiente por preditor"),
  tanques = list(dados = tanques, resposta = "sobrevivencia", preditores = c("temperatura", "salinidade"),
                 f = NA, conclusao = "maximo", tela = "alert-success", falta = TRUE))
ajustar <- function(caso) {
  y <- caso$resposta; a <- caso$preditores[1]; b <- caso$preditores[2]
  lm(as.formula(sprintf("%s ~ %s + %s + I(%s^2) + I(%s^2) + %s:%s", y, a, b, a, b, a, b)), caso$dados, tol = 1e-14)
}

for (caso in casos) {
  modelo <- ajustar(caso)
  testServer(mod_superficie_server, args = list(data_rv = reactiveVal(caso$dados)), {
    session$setInputs(resposta = caso$resposta, preditor_1 = caso$preditores[1], preditor_2 = caso$preditores[2],
                      confianca = "0.95", falta_de_ajuste = isTRUE(caso$falta), autocorrelacao = FALSE,
                      rotulos = "", titulo_grafico = "")
    stopifnot(identical(exec_ctrl$estado(), "aguardando"),
              grepl("linhas completas", output$tamanho_ui$html, fixed = TRUE))
    session$setInputs(executar_analise = 1)
    r <- resultado_rv(); estado <- estado_execucao()
    item <- list(tipo = estado$tipo, parametros = estado$parametros)
    tudo <- paste(output$clara_ui$html, output$ponto_ui$html, output$diagnosticos_ui$html)
    stopifnot(
      identical(exec_ctrl$estado(), "atualizada"),
      identical(r$chamada, exportacao_superficie_clara_chamada(item, "tela")),
      identical(estado$parametros[c("giro", "altura")], list(giro = -40, altura = 20)),
      identical(estado$tipo, "superficie"), isTRUE(execucoes_validar_estado(estado)),
      isTRUE(all.equal(r$resultado$coeficientes$estimativa, unname(coef(modelo)))),
      isTRUE(all.equal(estado$resultado_resumo$r2, summary(modelo)$r.squared)),
      is.na(caso$f) || identical(round(estado$resultado_resumo$estatistica, 2), caso$f),
      identical(estado$resultado_resumo$conclusao, caso$conclusao),
      grepl(caso$tela, tudo), identical(grepl("alert-success", tudo), identical(caso$conclusao, "maximo")),
      identical(is.null(r$resultado$falta_de_ajuste), !isTRUE(caso$falta)),
      !grepl("{{", codigo(), fixed = TRUE), !grepl("<<", codigo(), fixed = TRUE), !grepl(">NA<", tudo, fixed = TRUE))
    invisible(output$grafico); invisible(output$qq); invisible(output$residuos)
    invisible(parse(text = codigo()))

    # A rota ClaRa e a reexecução, que os projetos já exportados usam.
    execucao <- c(item, list(incluir_word = TRUE, estado_dependencia = "Atualizada", saidas_word = c("narrativa", "tabela")))
    manifesto <- list(secoes_globais = list(), execucoes = list(e = execucao))
    motor <- trilha_executar(item, caso$dados)
    stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "superficie_clara"),
              exportacao_validar_manifesto(manifesto)$ok,
              isTRUE(all.equal(motor$tabela$Estimativa, unname(coef(modelo)))),
              identical(nrow(motor$descritivos), if (isTRUE(caso$falta)) 6L else 5L),
              inherits(motor$grafico, "ggplot"), !grepl("*", motor$narrativa, fixed = TRUE))
    # O ângulo da figura em 3D muda a figura e o roteiro, e não pede nova execução.
    invisible(output$grafico_3d)
    session$setInputs(giro = 35, altura = 200); session$elapse(500)
    figura <- superficie_clara_figura_3d(resultado_rv(), angulo())
    stopifnot(identical(exec_ctrl$estado(), "atualizada"), inherits(figura, "clara_figura_3d"),
              grepl("theta = 35, phi = 90", figura$receita, fixed = TRUE),
              identical(estado_execucao()$parametros$giro, 35), grepl("giro += 35,", codigo()),
              identical(superficie_angulo("", NULL), list(giro = -40, altura = 20)))
    invisible(output$grafico_3d); invisible(parse(text = codigo()))
    # Mudar um preditor pede nova execução.
    session$setInputs(confianca = "0.9")
    stopifnot(identical(exec_ctrl$estado(), "pendente"))
  })
}

# Os rótulos, a ordem da coleta e o título vão para a chamada e a figura.
item <- list(tipo = "superficie", parametros = list(resposta = "log_cpue_g", preditores = casos$sela$preditores,
  rotulos = list(log_cpue_g = "ln(CPUE)", salinidade = "Salinidade"), titulo_grafico = "Solha",
  falta_de_ajuste = FALSE, autocorrelacao = TRUE, nivel_confianca = .9))
chamada <- paste(exportacao_superficie_clara_chamada(item, "script"), collapse = "\n")
stopifnot(grepl('rotulo_resposta         = "ln(CPUE)"', chamada, fixed = TRUE),
          grepl('c(salinidade = "Salinidade")', chamada, fixed = TRUE),
          grepl("avaliar_autocorrelacao  = TRUE", chamada, fixed = TRUE),
          grepl("avaliar_falta_de_ajuste = FALSE", chamada, fixed = TRUE),
          grepl('"Solha"', paste(exportacao_superficie_clara_figura(item, "script"), collapse = " "), fixed = TRUE))

# Só as colunas com três valores ou mais podem ser preditoras.
stopifnot(!is.element("dois", superficie_colunas(transform(tanques, dois = rep(1:2, length.out = 75)))))

# O que não serve: a tela explica.
cruz <- tanques[tanques$temperatura == 26 | tanques$salinidade == 20, ]
problemas <- list(
  list(tanques, "temperatura", "temperatura", FALSE, "três colunas diferentes"),
  list(tanques, "temperatura", "", FALSE, "os dois preditores"),
  list(cruz, "temperatura", "salinidade", FALSE, "preciso cruzar os valores"),
  list(tanques[tanques$tanque == 1, ], "temperatura", "salinidade", TRUE, "Não há combinações repetidas"),
  list(tanques[c(1, 7, 13, 19, 25, 3), ], "temperatura", "salinidade", FALSE, "pelo menos 9"))
for (caso in problemas) {
  testServer(mod_superficie_server, args = list(data_rv = reactiveVal(caso[[1]])), {
    session$setInputs(resposta = "sobrevivencia", preditor_1 = caso[[2]], preditor_2 = caso[[3]], confianca = "0.95",
                      falta_de_ajuste = caso[[4]], rotulos = "", titulo_grafico = "", executar_analise = 1)
    mensagem <- tryCatch({ resultado_rv(); "" }, error = conditionMessage)
    stopifnot(grepl(caso[[5]], mensagem, fixed = TRUE))
  })
}

# As telas vizinhas apontam para esta.
stopifnot(grepl("Superfície de resposta", as.character(mod_regressao_multipla_ui("m")), fixed = TRUE),
          any(grepl("Superfície de resposta", curva_telas$polinomial$ler, fixed = TRUE)))

cat("OK: superfície de resposta em ClaRa, da tela à rota do Projeto R.\n")
