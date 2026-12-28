# As contas do Laboratório contra o R comum e contra simulações grandes, e os
# extremos dos controles. Executar a partir de inst/app.
if (.Platform$OS.type == "windows") invisible(Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8"))
if (!file.exists("app.R")) setwd("inst/app")
suppressPackageStartupMessages(library(shiny))
for (m in c("mod_laboratorio", "mod_lab_tlc", "mod_lab_anova", "mod_lab_teste_t", "mod_lab_modelo_linear"))
  source(file.path("modules", paste0(m, ".R")), encoding = "UTF-8")
igual <- function(a, b, tol = 1e-8) stopifnot(isTRUE(all.equal(unname(as.numeric(a)), unname(as.numeric(b)), tolerance = tol)))
# Figura sem erro, sem camada vazia e sem nada cortado pela escala.
figura <- function(g) {
  avisos <- character()
  b <- withCallingHandlers({ b <- ggplot2::ggplot_build(g); ggplot2::ggplot_gtable(b); b },
    warning = function(w) { avisos <<- c(avisos, conditionMessage(w)); invokeRestart("muffleWarning") })
  if (length(avisos)) stop("a figura avisou: ", avisos[1])
  stopifnot(all(vapply(b$data, nrow, integer(1)) > 0))
}
cen <- function(medias, dp, n, forma = "normal", fiel = TRUE, rodada = 0) list(rotulos = paste("Grupo", seq_along(medias)),
  medias = medias, desvios = rep_len(dp, length(medias)), n = n, forma = forma, iguais = length(unique(dp)) == 1, fiel = fiel, rodada = rodada)

# ---- 1. As três populações têm média 0 e DP 1 ------------------------------
set.seed(1)
for (forma in c("normal", "assimetrica", "extremos")) {
  z <- lab_sortear_z(1e6, forma)
  stopifnot(abs(mean(z)) < 0.01, abs(sd(z) - 1) < 0.01)
  f <- function(x) lab_densidade_z(x, forma)
  baixo <- if (forma == "assimetrica") -1 else -30
  igual(integrate(f, baixo, 30, subdivisions = 500)$value, 1, 1e-4)
  igual(integrate(function(x) x^2 * f(x), baixo, 30, subdivisions = 500)$value, 1, 1e-3)
  # A curva desenhada é a da amostra: mesma proporção abaixo de -0,5, 0 e 1.
  for (q in c(-0.5, 0, 1)) stopifnot(abs(mean(z <= q) - integrate(f, baixo, q, subdivisions = 500)$value) < 0.005)
}

# ---- 2. Testes e pressupostos, contra as funções do R -----------------------
for (k in 2:4) for (rodada in 0:4) {
  c0 <- cen(c(8, 10, 12, 14)[seq_len(k)], c(1, 2, 3, 6)[seq_len(k)], 9, fiel = FALSE, rodada = rodada)
  d <- lab_simular_cenario(c0, 11L); t <- lab_testes(d, c0); pr <- lab_pressupostos(d)
  if (k == 2) {
    x <- d$valor[d$grupo == "Grupo 1"]; y <- d$valor[d$grupo == "Grupo 2"]
    sp <- sqrt((var(x) + var(y)) / 2); est <- (mean(x) - mean(y)) / (sp * sqrt(2 / 9))
    igual(t$tabela$p[1], 2 * pt(-abs(est), 16))
    igual(t$tabela$p[2], t.test(x, y)$p.value)
    igual(t$tabela$p[3], wilcox.test(x, y, exact = FALSE)$p.value)
  } else {
    igual(t$tabela$p[1], anova(lm(valor ~ grupo, d))[1, 5])
    igual(t$tabela$p[2], oneway.test(valor ~ grupo, d)$p.value)
    igual(t$tabela$p[3], kruskal.test(d$valor, d$grupo)$p.value)
  }
  igual(pr$levene, car::leveneTest(valor ~ grupo, data = d)[1, 3])
}

# ---- 3. Com médias iguais, 5% das amostras dão p < 0,05 ----------------------
p <- vapply(1:1500, function(r) lab_testes(d <- lab_simular_cenario(c0 <- cen(c(10, 10), 2, 12, fiel = FALSE, rodada = r), 1L), c0)$tabela$p[1], numeric(1))
stopifnot(abs(mean(p < 0.05) - 0.05) < 0.015)
# A faixa sombreada: cerca de 95% das médias caem em μ ± 1,96·σ/√n.
m <- vapply(1:1500, function(r) mean(lab_simular_cenario(cen(c(10, 10), 2, 12, fiel = FALSE, rodada = r), 1L)$valor[1:12]), numeric(1))
stopifnot(abs(mean(abs(m - 10) <= 1.96 * 2 / sqrt(12)) - 0.95) < 0.015)

# ---- 4. Extremos dos controles: teste t e ANOVA -----------------------------
vez <- 0L
for (medias in list(c(0, 25), c(10, 10), c(0, 25, 0, 25), c(10, 10, 10))) for (dp in list(0.2, 8, c(0.2, 8)))
  for (n in c(3, 50)) for (forma in c("normal", "assimetrica", "extremos")) for (fiel in c(TRUE, FALSE)) {
    c0 <- cen(medias, dp, n, forma, fiel); d <- lab_simular_cenario(c0, 7L); t <- lab_testes(d, c0)
    stopifnot(all(is.finite(t$tabela$p)), !grepl("NA|NaN|Inf|-0,0", paste(t$tabela$estatistica, collapse = " ")))
    html <- paste(as.character(lab_pressupostos_ui(d, c0, t)), as.character(lab_leitura_ui(d, c0, t, c0$desvios)))
    stopifnot(!grepl("NaN|Inf|p = NA", html))
    # Com o teste de postos, a leitura não fala em diferença entre médias.
    if (forma != "normal") stopifnot(!grepl("diferença entre as médias", html))
    # Uma figura a cada cinco combinações: passa por todos os valores de cada controle.
    vez <- vez + 1L
    if (vez %% 5 != 1) next
    figura(lab_grafico_grupos(d, "ic", c("#0F3B5F", "#2E7D8F", "#E89B3C", "#E76F51"), "x", c0))
    figura(lab_curva_h0(t$curva, t$nome_curva))
  }

# ---- 5. Limite central ------------------------------------------------------
testServer(mod_lab_tlc_server, {
  for (pop in c("uniforme", "exponencial", "binomial")) for (n in c(1, 2, 100)) {
    session$setInputs(populacao = pop, n = n, repeticoes = 2000, barra = "ep", nova_simulacao = 0)
    s <- medias_amostrais()
    # A média e o desvio teóricos, contra um milhão de sorteios do R comum.
    set.seed(5); x <- switch(pop, uniforme = runif(1e6), exponencial = rexp(1e6), binomial = rbinom(1e6, 10, 0.2))
    igual(s$media_teorica, mean(x), 0.005); igual(s$desvio_populacao, sd(x), 0.005)
    igual(s$erro_padrao_teorico, sd(x) / sqrt(n), 0.005)
    stopifnot(abs(mean(s$valores) - s$media_teorica) < 5 * s$erro_padrao_teorico / sqrt(2000), abs(sd(s$valores) / s$erro_padrao_teorico - 1) < 0.1)
    q <- lab_tlc_quebras(s$valores, n, pop == "binomial")
    h <- hist(s$valores, breaks = q, plot = FALSE)
    stopifnot(sum(h$counts) == 2000, length(h$counts) <= 30, pop != "binomial" || n > 2 || all(h$counts[-length(h$counts)] > 0))
    invisible(output$grafico)
  }
})

# ---- 6. Um modelo, vários testes ----------------------------------------------
for (medias in list(c(200, 400), c(400, 200), c(300, 300), c(300, 305))) for (dp in c(5, 80)) for (n in c(3, 30)) {
  d <- lab_ml_dados(c("Controle", "Ração nova"), medias, dp, n, TRUE, 0, 3L); r <- lab_ml_dois(d)
  igual(r$b1, diff(medias)); igual(r$b0, medias[1]); igual(r$p_lm, t.test(valor ~ grupo, d, var.equal = TRUE)$p.value)
  for (reta in c(TRUE, FALSE)) figura(lab_ml_grafico_dois(r, c("Controle", "Ração nova"), reta))
}
for (medias in list(c(200, 400, 200, 400), c(300, 330, 315, 285))) for (n in c(3, 30)) for (ref in lab_ml_racoes) {
  d <- lab_ml_dados(lab_ml_racoes, medias, 5, n, TRUE, 0, 3L); r <- lab_ml_saltos(d, ref)
  igual(r$saltos, medias - medias[match(ref, lab_ml_racoes)]); igual(r$F, oneway.test(valor ~ grupo, d, var.equal = TRUE)$statistic)
  figura(lab_ml_grafico_saltos(d, r))
}
stopifnot(identical(lab_ml_sinal(-1e-13), "0,0"), identical(lab_ml_sinal(30), "+30,0"), identical(lab_ml_sinal(-12.5), "−12,5"))
cat("OK: contas do Laboratório iguais às do R comum e às simulações; extremos dos controles sem erro nem figura vazia.\n")
