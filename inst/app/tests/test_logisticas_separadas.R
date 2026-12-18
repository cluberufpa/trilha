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
  mod_nonlinear_ui("teste_curva_logistica", "logistico")
)$html

stopifnot(
  grepl("Modelo Logístico Sigmoidal", html_curva, fixed = TRUE),
  !grepl("Base utilizada", html_curva, fixed = TRUE)
)

codigo_app <- paste(readLines("app.R", encoding = "UTF-8"), collapse = "\n")
stopifnot(
  grepl('title = "Logística Binária"', codigo_app, fixed = TRUE),
  grepl('mod_logistica_ui("logistic_regression")', codigo_app, fixed = TRUE),
  grepl('mod_logistica_server("logistic_regression"', codigo_app, fixed = TRUE),
  !grepl("is_logistic", codigo_app, fixed = TRUE),
  grepl('title = "Curva Logística"', codigo_app, fixed = TRUE),
  grepl('mod_nonlinear_ui("logistico", "logistico")', codigo_app, fixed = TRUE),
  grepl('mod_nonlinear_server("logistico", dados_analise, import_info, "logistico")',
        codigo_app, fixed = TRUE)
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

# Exercita diretamente o motor canônico da curva logística não linear.
motor <- new.env(parent = globalenv())
source("templates/funcoes_crescimento.R", local = motor, encoding = "UTF-8")

x <- seq(0, 12, length.out = 80)
y <- 42 / (1 + exp(-0.75 * (x - 5.5))) + 0.15 * sin(x)
dados_curva <- data.frame(tempo = x, comprimento_cm = y)

ajuste_curva <- motor$ajustar_curva(
  dados_curva,
  var_y = "comprimento_cm",
  var_x = "tempo",
  tipo = "logistico"
)

stopifnot(
  identical(ajuste_curva$tipo, "logistico"),
  inherits(ajuste_curva$modelo, "nls"),
  all(c("Linf", "k", "tm") %in% names(ajuste_curva$params)),
  is.finite(ajuste_curva$pseudo_r2),
  ajuste_curva$pseudo_r2 > 0.99
)

cat("OK: regressão logística binária e curva logística não linear permanecem separadas\n")
