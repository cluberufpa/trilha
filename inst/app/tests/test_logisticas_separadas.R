# Teste focal: regressão logística binária e curva logística não linear
# devem permanecer como análises distintas.

source("app.R", encoding = "UTF-8")

# A logística binária tem tela própria, que roda a ClaRa
# (prever_ocorrencia()), com o evento escolhido na tela.
html_binaria <- htmltools::renderTags(
  mod_logistica_ui("teste_logistica_binaria")
)$html

stopifnot(
  grepl("Configuração — Regressão Logística Binária", html_binaria, fixed = TRUE),
  grepl("Evento (a categoria que vale 1)", html_binaria, fixed = TRUE),
  grepl("Curva de Probabilidade", html_binaria, fixed = TRUE),
  grepl('value="0.25"', html_binaria, fixed = TRUE),
  grepl("Pontos da curva", html_binaria, fixed = TRUE),
  !grepl("Normalidade (Q-Q Plot)", html_binaria, fixed = TRUE)
)

html_curva <- htmltools::renderTags(
  mod_curva_ui("teste_curva_logistica", "logistica")
)$html

stopifnot(
  grepl("Configuração — Curva logística", html_curva, fixed = TRUE),
  grepl("Não é a regressão logística", html_curva, fixed = TRUE),
  !grepl("Evento (a categoria que vale 1)", html_curva, fixed = TRUE)
)

codigo_app <- paste(readLines("app.R", encoding = "UTF-8"), collapse = "\n")
stopifnot(
  grepl('title = "Logística Binária"', codigo_app, fixed = TRUE),
  grepl('mod_logistica_ui("logistic_regression")', codigo_app, fixed = TRUE),
  grepl('mod_logistica_server("logistic_regression"', codigo_app, fixed = TRUE),
  !grepl("is_logistic", codigo_app, fixed = TRUE),
  grepl('title = "Logística (crescimento em S)"', codigo_app, fixed = TRUE),
  grepl('curva_painel("logistico", "logistica"', codigo_app, fixed = TRUE),
  grepl('logistico = "logistica"', codigo_app, fixed = TRUE),
  # As telas antigas das curvas saíram: todas passam por modelar_curva().
  !grepl("mod_nonlinear", codigo_app, fixed = TRUE),
  !file.exists("modules/mod_nonlinear.R"), !file.exists("templates/funcoes_crescimento.R")
)

# A tela da regressão linear não carrega mais o caminho antigo da logística
# (glm), que saiu dela quando a logística ganhou tela própria. Os rótulos da
# reta valem em qualquer aba (test_regressao_interface.R confere isso).
codigo_regressao <- paste(
  readLines("modules/mod_regression.R", encoding = "UTF-8"),
  collapse = "\n"
)
stopifnot(
  grepl("Os rótulos da reta são preservados, qualquer que seja a aba em exibição",
        codigo_regressao, fixed = TRUE),
  !grepl("is_logistic", codigo_regressao, fixed = TRUE),
  !grepl("glm(", codigo_regressao, fixed = TRUE)
)

# A curva logística é a de modelar_curva(), com os peixes da ClaRa.
molinesias <- as.data.frame(clara::carregar_dados("molinesias_crescimento"))
ajuste_curva <- curva_clara_rodar(molinesias, list(
  resposta = "comprimento_padrao_cm", preditor = "idade_dias", curva = "logistica"))$resultado
stopifnot(
  identical(ajuste_curva$nomes$analise, "curva_logistica"),
  inherits(ajuste_curva$modelo, "nls"),
  identical(ajuste_curva$coeficientes$parametro, c("Assíntota", "r", "Ponto médio")),
  isTRUE(all.equal(round(ajuste_curva$coeficientes$estimativa, c(2, 4, 1)), c(4.32, 0.0224, 41.9)))
)

cat("OK: regressão logística binária e curva logística não linear permanecem separadas\n")
