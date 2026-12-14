# Executar na raiz: Rscript -e "Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8'); source('inst/app/tests/test_lab_simuladores.R', encoding='UTF-8')"
# Simuladores do teste t e da ANOVA no Laboratório: amostra fiel aos controles,
# variação de amostragem, 3 ou 4 grupos, formas não normais e teste indicado.
setwd("inst/app")
suppressPackageStartupMessages(library(shiny))
source("modules/mod_laboratorio.R", encoding = "UTF-8")
source("modules/mod_lab_anova.R", encoding = "UTF-8")
source("modules/mod_lab_teste_t.R", encoding = "UTF-8")
source("modules/mod_lab_modelo_linear.R", encoding = "UTF-8")

testServer(mod_lab_anova_server, {
  session$setInputs(grupos = "3", n_por_grupo = 12, variancias = "iguais", desvio = 2, forma = "normal",
    sorteio = FALSE, barra = "ep", nova_simulacao = 0, media_1 = 8, media_2 = 10, media_3 = 12)
  s <- simulacao()
  medias <- tapply(s$dados$valor, s$dados$grupo, mean); dps <- tapply(s$dados$valor, s$dados$grupo, sd)
  # Amostra fiel: cada grupo sai com a média e o DP exatos dos controles.
  stopifnot(nlevels(s$dados$grupo) == 3, isTRUE(all.equal(as.vector(medias), c(8, 10, 12))), isTRUE(all.equal(as.vector(dps), rep(2, 3))),
    s$testes$indicado == 1L, s$testes$tabela$teste[1] == "ANOVA clássica")
  f1 <- s$testes$tabela$p[1]
  # Nova simulação muda os pontos, mas não o F da amostra fiel.
  session$setInputs(nova_simulacao = 1)
  stopifnot(!identical(simulacao()$dados$valor, s$dados$valor), isTRUE(all.equal(simulacao()$testes$tabela$p[1], f1)))
  # Variação de amostragem: o DP observado se afasta do escolhido.
  session$setInputs(sorteio = TRUE)
  dps <- tapply(simulacao()$dados$valor, simulacao()$dados$grupo, sd)
  stopifnot(!isTRUE(all.equal(as.vector(dps), rep(2, 3))))
  # Quatro grupos e desvios diferentes: Welch é o indicado; o Levene acusa a diferença.
  session$setInputs(sorteio = FALSE, grupos = "4", variancias = "diferentes", desvio_1 = 1, desvio_2 = 2, desvio_3 = 3, desvio_4 = 6, media_4 = 14)
  s <- simulacao()
  stopifnot(nlevels(s$dados$grupo) == 4, s$testes$indicado == 2L,
    isTRUE(all.equal(as.vector(tapply(s$dados$valor, s$dados$grupo, sd)), c(1, 2, 3, 6))),
    lab_pressupostos(s$dados)$razao == 6)
  # População assimétrica e com extremos: o não paramétrico é o indicado.
  for (forma in c("assimetrica", "extremos")) {
    session$setInputs(forma = forma)
    s <- simulacao()
    stopifnot(s$testes$indicado == 3L, s$testes$tabela$teste[3] == "Kruskal-Wallis",
      isTRUE(all.equal(as.vector(tapply(s$dados$valor, s$dados$grupo, mean)), c(8, 10, 12, 14))))
  }
  # Os quatro desenhos saem sem erro.
  invisible(ggplot2::ggplot_build(lab_grafico_grupos(s$dados, "ic", c("#0F3B5F", "#2E7D8F", "#E89B3C", "#E76F51"), "ANOVA", s$cenario)))
  invisible(ggplot2::ggplot_build(lab_curva_h0(s$testes$curva, s$testes$nome_curva)))
  html <- as.character(lab_pressupostos_ui(s$dados, s$cenario, s$testes))
  stopifnot(grepl("Shapiro-Wilk", html), grepl("Levene", html), grepl("indicado", html))
})
# Levene em três casos: detectou (alerta); não detectou com DPs parecidos (ok);
# não detectou com razão alta (cautela, sem o ícone de alerta).
local({
  cen <- function(n, dp) list(rotulos = paste("Grupo", 1:3), medias = c(8, 10, 12), desvios = dp, n = n,
    forma = "normal", iguais = length(unique(dp)) == 1, fiel = FALSE, rodada = 0)
  html <- function(c) { d <- lab_simular_cenario(c, 20260922L); as.character(lab_pressupostos_ui(d, c, lab_testes(d, c))) }
  iguais <- html(cen(12, rep(2, 3))); pequeno <- html(cen(4, c(1, 3, 7))); grande <- html(cen(30, c(1, 3, 7)))
  stopifnot(grepl("Nada contra a igualdade dos espalhamentos", iguais), !grepl("triangle-exclamation", iguais),
    grepl("Levene não detectou diferença, mas a razão entre DPs é alta", pequeno), !grepl("triangle-exclamation", pequeno),
    grepl("pouco poder para perceber outra forma", pequeno),
    grepl("Levene detectou espalhamentos diferentes", grande), grepl("triangle-exclamation", grande))
  # Leitura com sorteio: média da amostra acima do DP, com o valor escolhido entre parênteses.
  c <- cen(12, rep(2, 3)); d <- lab_simular_cenario(c, 20260922L)
  leitura <- as.character(lab_leitura_ui(d, c, lab_testes(d, c), c$desvios))
  stopifnot(grepl("Média da amostra \\(escolhida\\):\\s*</b>\\s*1 7,09 \\(8,00\\)", leitura),
    regexpr("Média da amostra", leitura) < regexpr("DP da amostra", leitura))
  # Faixa das médias: μ ± 1,96·σ/√n, só da população; encolhe com n.
  faixa <- function(n) { c <- cen(n, c(1, 3, 7)); b <- ggplot2::layer_data(lab_grafico_grupos(lab_simular_cenario(c, 1L), "ep", "#000", "x", c), 2); b$ymax - b$ymin }
  stopifnot(isTRUE(all.equal(faixa(4), 2 * 1.96 * c(1, 3, 7) / 2)), all(faixa(30) < faixa(4)))
  stopifnot(grepl("± 1 erro-padrão", as.character(lab_legenda_grafico("ep"))),
    grepl("intervalo de confiança de 95%", as.character(lab_legenda_grafico("ic"))))
})
cat("OK: Levene em três casos, média da amostra na leitura, faixa das médias e legenda.\n")
cat("OK: ANOVA — amostra fiel, nova simulação, variação de amostragem, 4 grupos, Welch e formas não normais.\n")

testServer(mod_lab_teste_t_server, {
  session$setInputs(n_por_grupo = 15, variancias = "iguais", desvio = 2, forma = "normal", sorteio = FALSE,
    barra = "ep", nova_simulacao = 0, media_1 = 10, media_2 = 13)
  s <- simulacao()
  stopifnot(nlevels(s$dados$grupo) == 2, s$testes$tabela$teste[s$testes$indicado] == "t de Student",
    isTRUE(all.equal(as.vector(tapply(s$dados$valor, s$dados$grupo, sd)), c(2, 2))))
  session$setInputs(variancias = "diferentes", desvio_1 = 1, desvio_2 = 4)
  stopifnot(simulacao()$testes$tabela$teste[simulacao()$testes$indicado] == "t de Welch")
  session$setInputs(forma = "assimetrica")
  stopifnot(simulacao()$testes$tabela$teste[simulacao()$testes$indicado] == "Mann-Whitney")
  invisible(ggplot2::ggplot_build(lab_curva_h0(simulacao()$testes$curva, simulacao()$testes$nome_curva)))
})
cat("OK: teste t — Student, Welch e Mann-Whitney conforme o cenário.\n")
# Um modelo, vários testes: o t é a inclinação de uma reta com x = 0/1, e os
# coeficientes da ANOVA de um fator são saltos a partir da referência.
testServer(mod_lab_ml_dois_server, {
  session$setInputs(media_1 = 300, media_2 = 330, desvio = 25, n_por_grupo = 10, reta = TRUE, sorteio = FALSE, nova_simulacao = 0)
  r <- resultado()
  # Amostra fiel: intercepto = média do controle; inclinação = diferença.
  stopifnot(isTRUE(all.equal(r$b0, 300)), isTRUE(all.equal(r$b1, 30)),
    isTRUE(all.equal(abs(r$t_lm), abs(r$t_student))), isTRUE(all.equal(r$p_lm, r$p_student)))
  session$setInputs(media_2 = 280)
  stopifnot(isTRUE(all.equal(resultado()$b1, -20)))
  invisible(ggplot2::ggplot_build(lab_ml_grafico_dois(resultado(), c("Controle", "Ração nova"), reta = TRUE)))
  invisible(ggplot2::ggplot_build(lab_ml_grafico_dois(resultado(), c("Controle", "Ração nova"), reta = FALSE)))
  stopifnot(grepl("t.test", as.character(output$modelo$html)))
})
cat("OK: dois grupos — intercepto, inclinação = diferença e o mesmo t do teste t.\n")

testServer(mod_lab_ml_saltos_server, {
  session$setInputs(grupos = "4", media_1 = 300, media_2 = 330, media_3 = 315, media_4 = 285, desvio = 25,
    n_por_grupo = 8, referencia = "Ração A", matriz = TRUE, sorteio = FALSE, nova_simulacao = 0)
  r <- resultado()
  stopifnot(isTRUE(all.equal(r$intercepto, 300)),
    isTRUE(all.equal(unname(r$saltos), c(0, 30, 15, -15))))
  f <- r$F
  # Outra referência: os saltos mudam; as médias e o F, não.
  session$setInputs(referencia = "Ração B")
  r <- resultado()
  stopifnot(isTRUE(all.equal(r$intercepto, 330)), isTRUE(all.equal(unname(r$saltos), c(-30, 0, -15, -45))),
    isTRUE(all.equal(r$F, f)), isTRUE(all.equal(unname(r$medias), c(300, 330, 315, 285))),
    identical(unname(unlist(r$matriz[2, -1])), c(1L, 0L, 0L, 0L)))
  invisible(ggplot2::ggplot_build(lab_ml_grafico_saltos(dados(), r)))
  stopifnot(grepl("codificação 0/1", as.character(output$modelo$html)), grepl("ref = &quot;Ração B&quot;|ref = \"Ração B\"", as.character(output$modelo$html)))
  # Três rações: a referência que sumiu volta para a primeira.
  session$setInputs(grupos = "3", referencia = "Ração D")
  stopifnot(length(resultado()$saltos) == 3, resultado()$referencia == "Ração A")
})
cat("OK: vários grupos — saltos a partir da referência, F igual com qualquer referência.\n")
setwd("../..")
