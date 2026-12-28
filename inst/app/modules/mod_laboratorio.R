# Laboratório de Conceitos — catálogo e Visão geral
# Este catálogo é a única fonte para a lista de opções e para o mapa pedagógico.
# Cada item pode ter `grupo`; os cabeçalhos do menu nascem daí.
# PENDENCIA-V2: os itens com status "Em construção" (placeholders) viram visualizadores; ver Pendencias_CatalyseR.md.

# Números dos simuladores no padrão da Trilha: vírgula decimal e p como no relatório.
lab_num <- function(x, casas = 2) formatC(x, format = "f", digits = casas, decimal.mark = ",")
lab_p <- function(p) if (is.na(p)) "p = NA" else if (p < 0.001) "p < 0,001" else paste("p =", lab_num(p, 3))

# Valor de um controle dos simuladores, ou o padrão enquanto ele ainda não existe
# (os controles nascem dentro de renderUI e chegam vazios na primeira rodada).
lab_valor <- function(input, id, padrao) {
  valor <- input[[id]]
  if (is.null(valor)) padrao else valor
}

# Eixos dos gráficos com vírgula decimal.
lab_eixo <- function(x) ifelse(is.na(x), NA, format(x, decimal.mark = ",", trim = TRUE))

# Seletor da barra do limite central. A terceira opção é uma faixa em torno das
# médias, e não um intervalo de confiança, que sai de uma amostra só.
lab_barra_ui <- function(ns) {
  shiny::tagList(
    shiny::radioButtons(ns("barra"), "Barra em torno da média:",
      choices = c("Erro-padrão (EP)" = "ep", "Desvio-padrão da população (σ)" = "dp", "Faixa de 95% das médias" = "ic"),
      selected = "ep"),
    shiny::uiOutput(ns("explica_barra")))
}

# O que a barra mede, para o aluno comparar as três escolhas.
lab_barra_explicacao <- function(barra, medias = FALSE) {
  if (is.null(barra)) barra <- "ep"
  texto <- if (medias) switch(barra,
    ep = "EP = σ / √n: é o espalhamento das médias. Aumente n e veja a barra e o histograma encolherem juntos.",
    dp = "σ: espalhamento das observações da população. Não muda com n; as médias ficam bem mais juntas que isso.",
    ic = "Média ± 1,96 × EP: faixa onde caem cerca de 95% das médias amostrais.") else switch(barra,
    ep = "EP = DP / √n: mostra a precisão da média. Aumente as observações e veja a barra encolher.",
    dp = "DP: mostra o espalhamento dos dados. Aumentar as observações não o diminui.",
    ic = "IC 95% ≈ média ± t × EP: faixa plausível para a média verdadeira de cada grupo.")
  shiny::p(class = "small text-muted", style = "margin-top:-6px;", texto)
}

# ---- Cenário dos simuladores do teste t e da ANOVA ------------------------------
# O aluno escolhe a população de cada grupo (média, desvio-padrão e forma) e vê a
# amostra que sai dela. Por padrão a amostra é "fiel": cada grupo sai com a média e
# o desvio-padrão exatos dos controles, para variâncias iguais parecerem iguais no
# gráfico. A chave "Variação de amostragem" liga o sorteio de verdade.

# Controles comuns. `topo` recebe o que só um dos simuladores tem (número de grupos).
lab_cenario_ui <- function(ns, topo = NULL, n_padrao = 12) {
  observacoes <- shiny::sliderInput(ns("n_por_grupo"), "Observações em cada grupo:", min = 3, max = 50, value = n_padrao, step = 1, width = "100%")
  shiny::tagList(
    if (is.null(topo)) observacoes else bslib::layout_columns(col_widths = c(4, 8), gap = "10px", fill = FALSE, topo, observacoes),
    shiny::radioButtons(ns("variancias"), "Desvios-padrão (homocedasticidade):", inline = TRUE,
      choices = c("Iguais" = "iguais", "Diferentes" = "diferentes")),
    shiny::uiOutput(ns("grupos_ui")),
    shiny::radioButtons(ns("forma"), "Forma da população (normalidade):", inline = TRUE,
      choices = c("Normal" = "normal", "Assimétrica" = "assimetrica", "Extremos" = "extremos")),
    shiny::div(class = "lab-cenario-rodape",
      shiny::checkboxInput(ns("sorteio"), "Variação de amostragem", FALSE),
      shiny::actionButton(ns("nova_simulacao"), "Nova simulação", icon = shiny::icon("rotate"), class = "btn-primary btn-sm")),
    shiny::uiOutput(ns("nota_simulacao")))
}

# Seletor da barra, numa linha acima do gráfico.
lab_barra_linha_ui <- function(ns) {
  shiny::div(class = "lab-barra-linha",
    shiny::selectInput(ns("barra"), "Barra:", selectize = FALSE, width = "230px",
      choices = c("Erro-padrão (EP)" = "ep", "Desvio-padrão (DP)" = "dp", "Intervalo de confiança de 95%" = "ic")),
    shiny::uiOutput(ns("explica_barra")))
}

# Um slider sem rótulo, guardando o valor já escolhido (o rótulo vem da linha do grupo).
lab_slider <- function(session, input, id, padrao, min, max, passo) {
  atual <- shiny::isolate(lab_valor(input, id, padrao))
  shiny::sliderInput(session$ns(id), NULL, min = min, max = max, value = atual, step = passo, width = "100%")
}

# Uma linha por grupo: nome, média e, com desvios diferentes, o DP do grupo.
# Com desvios iguais, um só slider de DP vale para todos e fica acima da tabela.
# Os títulos dizem "da população" (μ, σ): são os parâmetros de onde a amostra sai,
# não o que a amostra mostra, e o painel de resultado compara um com o outro.
lab_grupos_ui <- function(session, input, rotulos, medias_padrao, desvios_padrao, diferentes) {
  classe <- paste("lab-grupo-linha", if (diferentes) "lab-com-dp" else "")
  shiny::tagList(
    if (!diferentes) shiny::tagList(
      shiny::div(class = "lab-grupo-linha lab-grupo-cabecalho", shiny::span(""), shiny::span("DP da população (σ)")),
      shiny::div(class = "lab-grupo-linha lab-dp-comum", shiny::span(class = "lab-grupo-nome", "Todos"),
        lab_slider(session, input, "desvio", 2, 0.2, 8, 0.1))),
    shiny::div(class = paste(classe, "lab-grupo-cabecalho"), shiny::span(""), shiny::span("Média da população (μ)"),
      if (diferentes) shiny::span("DP da população (σ)")),
    lapply(seq_along(rotulos), function(i) shiny::div(class = classe,
      shiny::span(class = "lab-grupo-nome", rotulos[i]),
      lab_slider(session, input, paste0("media_", i), medias_padrao[i], 0, 25, 0.5),
      if (diferentes) lab_slider(session, input, paste0("desvio_", i), desvios_padrao[i], 0.2, 8, 0.1))))
}

# Liga os controles do cenário e devolve o cenário escolhido (reativo).
# `rotulos` é uma função reativa com os nomes dos grupos.
lab_cenario_server <- function(input, output, session, rotulos, medias_padrao, desvios_padrao) {
  output$nota_simulacao <- shiny::renderUI(shiny::p(class = "lab-nota",
    if (isTRUE(input$sorteio)) "Ligada: cada simulação sorteia outra amostra; médias, DPs e p variam, mais ainda com poucas observações."
    else "Desligada: cada grupo tem a média e o DP exatos dos controles; a simulação só muda os pontos de lugar."))
  output$grupos_ui <- shiny::renderUI(
    lab_grupos_ui(session, input, rotulos(), medias_padrao, desvios_padrao, identical(input$variancias, "diferentes")))
  output$explica_barra <- shiny::renderUI(lab_barra_explicacao(input$barra))
  shiny::reactive({
    k <- length(rotulos())
    medias <- vapply(seq_len(k), function(i) lab_valor(input, paste0("media_", i), medias_padrao[i]), numeric(1))
    desvios <- if (identical(input$variancias, "diferentes"))
      vapply(seq_len(k), function(i) lab_valor(input, paste0("desvio_", i), desvios_padrao[i]), numeric(1))
    else rep(lab_valor(input, "desvio", 2), k)
    list(rotulos = rotulos(), medias = medias, desvios = desvios, n = lab_valor(input, "n_por_grupo", 12),
      forma = lab_valor(input, "forma", "normal"), iguais = !identical(input$variancias, "diferentes"),
      fiel = !isTRUE(input$sorteio), rodada = lab_valor(input, "nova_simulacao", 0))
  })
}

# Sorteios padronizados (média 0 e desvio-padrão 1 na população) de cada forma.
lab_sortear_z <- function(n, forma) switch(forma,
  assimetrica = stats::rexp(n) - 1,              # exponencial: cauda longa à direita
  # normal contaminada: 1 valor em 10 vem de uma curva 5 vezes mais larga (DP total = 1)
  extremos = stats::rnorm(n) * ifelse(stats::runif(n) < 0.1, 5, 1) / sqrt(3.4),
  stats::rnorm(n))
lab_densidade_z <- function(z, forma) switch(forma,
  assimetrica = ifelse(z >= -1, exp(-(z + 1)), 0),
  extremos = 0.9 * stats::dnorm(z, sd = 1 / sqrt(3.4)) + 0.1 * stats::dnorm(z, sd = 5 / sqrt(3.4)),
  stats::dnorm(z))

# Amostra de cada grupo: média + DP × z. Na amostra fiel, z é padronizado na própria
# amostra, e o grupo sai com a média e o DP exatos. Cada grupo tem seus sorteios:
# mudar a média, o DP ou o número de grupos não troca os sorteios dos outros grupos.
lab_simular_cenario <- function(cenario, semente) {
  set.seed(semente + cenario$rodada)
  z <- lapply(seq_along(cenario$rotulos), function(i) {
    v <- lab_sortear_z(cenario$n, cenario$forma)
    if (cenario$fiel) (v - mean(v)) / stats::sd(v) else v
  })
  data.frame(
    grupo = factor(rep(cenario$rotulos, each = cenario$n), levels = cenario$rotulos),
    valor = unlist(Map(function(m, s, v) m + s * v, cenario$medias, cenario$desvios, z)))
}

# Pressupostos lidos na amostra: normalidade dos resíduos (Shapiro-Wilk) e
# homogeneidade das variâncias (Levene centrado na mediana, como car::leveneTest).
lab_pressupostos <- function(dados) {
  # Cada resíduo é dividido pelo DP do seu grupo: assim o Shapiro-Wilk olha só a
  # forma. Sem isso, grupos com espalhamentos diferentes misturam duas larguras de
  # curva e a normalidade "falha" por causa da heterocedasticidade, não da forma.
  residuos <- dados$valor - stats::ave(dados$valor, dados$grupo)
  residuos <- residuos / stats::ave(dados$valor, dados$grupo, FUN = stats::sd)
  shapiro <- tryCatch(stats::shapiro.test(residuos)$p.value, error = function(e) NA_real_)
  afastamento <- abs(dados$valor - stats::ave(dados$valor, dados$grupo, FUN = stats::median))
  levene <- tryCatch(stats::anova(stats::lm(afastamento ~ dados$grupo))[["Pr(>F)"]][1], error = function(e) NA_real_)
  desvios <- tapply(dados$valor, dados$grupo, stats::sd)
  list(shapiro = shapiro, levene = levene, razao = max(desvios) / min(desvios))
}

# Os três testes lado a lado: o clássico (variâncias iguais), o de Welch e o não paramétrico.
# `indicado` é o que o cenário escolhido pede: forma não normal → não paramétrico;
# normal com desvios diferentes → Welch; normal com desvios iguais → clássico.
lab_testes <- function(dados, cenario) {
  dois <- nlevels(dados$grupo) == 2
  if (dois) {
    student <- stats::t.test(valor ~ grupo, data = dados, var.equal = TRUE)
    welch <- stats::t.test(valor ~ grupo, data = dados, var.equal = FALSE)
    np <- suppressWarnings(stats::wilcox.test(valor ~ grupo, data = dados, exact = FALSE))
    tab <- data.frame(teste = c("t de Student", "t de Welch", "Mann-Whitney"),
      estatistica = c(paste0("t = ", lab_num(student$statistic)), paste0("t = ", lab_num(welch$statistic)), paste0("W = ", lab_num(np$statistic, 0))),
      p = c(student$p.value, welch$p.value, np$p.value), stringsAsFactors = FALSE)
    curva <- list(classico = list(valor = unname(student$statistic), gl = unname(student$parameter)),
      welch = list(valor = unname(welch$statistic), gl = unname(welch$parameter)))
  } else {
    classica <- stats::oneway.test(valor ~ grupo, data = dados, var.equal = TRUE)
    welch <- stats::oneway.test(valor ~ grupo, data = dados, var.equal = FALSE)
    np <- stats::kruskal.test(valor ~ grupo, data = dados)
    tab <- data.frame(teste = c("ANOVA clássica", "ANOVA de Welch", "Kruskal-Wallis"),
      estatistica = c(paste0("F = ", lab_num(classica$statistic)), paste0("F = ", lab_num(welch$statistic)), paste0("H = ", lab_num(np$statistic))),
      p = c(classica$p.value, welch$p.value, np$p.value), stringsAsFactors = FALSE)
    curva <- list(classico = list(valor = unname(classica$statistic), gl = unname(classica$parameter)),
      welch = list(valor = unname(welch$statistic), gl = unname(welch$parameter)))
  }
  indicado <- if (!identical(cenario$forma, "normal")) 3L else if (cenario$iguais) 1L else 2L
  list(tabela = tab, indicado = indicado, curva = if (indicado == 1L) curva$classico else curva$welch,
    nome_curva = if (indicado == 1L) tab$teste[1] else tab$teste[2])
}

# Por que o teste indicado é aquele, em uma frase.
lab_motivo_teste <- function(cenario, dois) {
  if (!identical(cenario$forma, "normal")) return(paste("População não normal (veja a curva): o",
    if (dois) "Mann-Whitney" else "Kruskal-Wallis", "não supõe a curva normal e compara os valores pela ordem, e não pelas médias.",
    "Com poucos dados, o Shapiro-Wilk pode não perceber."))
  if (cenario$iguais) return(paste("População normal e desvios iguais: vale o", if (dois) "t de Student." else "ANOVA clássica, que junta a variação de todos os grupos num só erro." ))
  paste("População normal, mas desvios diferentes: o", if (dois) "t de Welch" else "ANOVA de Welch", "não supõe variâncias iguais.")
}

# Cartão "Pressupostos e testes": o que a amostra mostra e os três testes lado a lado.
lab_pressupostos_ui <- function(dados, cenario, testes) {
  pr <- lab_pressupostos(dados)
  ok <- function(p) is.finite(p) && p >= 0.05
  # estado: "bom" (check), "alerta" (triângulo, só quando o teste detecta o problema)
  # ou "cautela" (informação: o teste não detectou, mas não detectar não é provar).
  linha <- function(titulo, valor, estado, texto) shiny::div(class = "lab-pressuposto",
    shiny::div(class = "lab-pressuposto-titulo", shiny::icon(
      switch(estado, bom = "circle-check", alerta = "triangle-exclamation", "circle-info"),
      style = paste0("color:", switch(estado, bom = "#2E7D8F", alerta = "#E76F51", "#6C757D"))), " ", titulo),
    shiny::div(class = "small", shiny::tags$b(valor), " ", texto))
  # Com poucas observações, os dois testes de pressuposto quase nunca acusam nada.
  poucas <- nrow(dados) < 30
  normal <- if (!ok(pr$shapiro)) list("alerta", "Os resíduos fogem da normal.")
    else if (poucas) list("cautela", "Nada contra a normal, mas com poucas observações o teste tem pouco poder para perceber outra forma.")
    else list("bom", "Nada contra a normal.")
  # Levene: p sozinho engana com n pequeno; a razão entre DPs ajuda a ler o "não detectou".
  espalhamento <- if (!ok(pr$levene)) list("alerta", "Levene detectou espalhamentos diferentes entre os grupos.")
    else if (pr$razao <= 2) list("bom", "Nada contra a igualdade dos espalhamentos.")
    else list("cautela", "Levene não detectou diferença, mas a razão entre DPs é alta. Com poucas observações por grupo, o teste tem pouco poder para perceber espalhamentos diferentes.")
  tab <- testes$tabela
  shiny::tagList(
    linha("Normalidade dos resíduos", paste0("Shapiro-Wilk (resíduo ÷ DP do grupo): ", lab_p(pr$shapiro), "."), normal[[1]], normal[[2]]),
    linha("Homocedasticidade", paste0("Levene: ", lab_p(pr$levene), "."), espalhamento[[1]],
      paste0("Maior DP ÷ menor = ", lab_num(pr$razao), ". ", espalhamento[[2]])),
    shiny::tags$table(class = "table table-sm lab-testes mb-1",
      shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Teste"), shiny::tags$th("Estatística"), shiny::tags$th("p"))),
      shiny::tags$tbody(lapply(seq_len(nrow(tab)), function(i) shiny::tags$tr(
        class = if (i == testes$indicado) "lab-teste-indicado" else NULL,
        shiny::tags$td(if (i == testes$indicado) "✓ ", tab$teste[i]),
        shiny::tags$td(tab$estatistica[i]), shiny::tags$td(sub("^p ", "", lab_p(tab$p[i]))))))),
    shiny::p(class = "lab-nota", shiny::tags$b("✓ indicado: "), lab_motivo_teste(cenario, nlevels(dados$grupo) == 2)))
}

# Leitura da rodada, com o teste indicado.
lab_leitura_ui <- function(dados, cenario, testes, desvios) {
  i <- testes$indicado
  p <- testes$tabela$p[i]
  significativo <- is.finite(p) && p < 0.05
  shiny::tags$div(
    class = if (significativo) "lab-leitura alert alert-success mt-1 mb-0" else "lab-leitura alert alert-light border mt-1 mb-0",
    shiny::tags$p(style = "margin-bottom: 4px;", shiny::tags$b(paste0(testes$tabela$teste[i], ": ", testes$tabela$estatistica[i], "; ", lab_p(p), ". ")),
      # O teste de postos não compara médias: a frase acompanha o teste indicado.
      if (i == 3L) { if (significativo) "Os valores de um grupo tendem a ser maiores que os de outro: há evidência contra a hipótese de distribuições iguais."
        else "A diferença entre os grupos não se destacou da variação dentro deles. Isso não prova grupos iguais; só falta evidência contra a igualdade." }
      else if (significativo) "A diferença entre as médias é grande em relação à variação dentro dos grupos: há evidência contra a hipótese de médias iguais."
      else "A diferença entre as médias não se destacou da variação dentro dos grupos. Isso não prova médias iguais; só falta evidência contra elas."),
    if (!cenario$fiel) {
      # Na amostra, entre parênteses o valor escolhido para a população.
      por_grupo <- function(observados, escolhidos) paste(paste0(sub("Grupo ", "", names(observados)), " ",
        lab_num(observados), " (", lab_num(escolhidos[seq_along(observados)]), ")"), collapse = " · ")
      grupos <- split(dados$valor, dados$grupo)
      shiny::tagList(
        shiny::tags$p(class = "lab-amostra-linha", shiny::tags$b("Média da amostra (escolhida): "),
          por_grupo(vapply(grupos, mean, numeric(1)), cenario$medias)),
        shiny::tags$p(class = "lab-amostra-linha", shiny::tags$b("DP da amostra (escolhido): "),
          por_grupo(vapply(grupos, stats::sd, numeric(1)), desvios)))
    })
}

# Pontos de cada grupo, a média (losango coral) com a barra preta e, à direita,
# a curva da população de onde a amostra saiu: a largura da curva mostra o
# desvio-padrão (homocedasticidade) e o desenho mostra a forma (normalidade).
lab_grafico_grupos <- function(dados, barra, cores, titulo, cenario = NULL) {
  if (is.null(barra)) barra <- "ep"
  grupos <- levels(dados$grupo)
  resumo <- do.call(rbind, lapply(split(dados$valor, dados$grupo), function(v) {
    n <- length(v); dp <- stats::sd(v); ep <- dp / sqrt(n)
    data.frame(media = mean(v), meia = switch(barra, ep = ep, dp = dp, ic = stats::qt(0.975, n - 1) * ep))
  }))
  com_curva <- !is.null(cenario)
  deslocar <- if (com_curva) -0.14 else 0
  resumo$x <- match(rownames(resumo), grupos) + deslocar
  # O espalhamento lateral é fixo (sem sorteio), para não mexer nos números aleatórios.
  ordem <- stats::ave(seq_len(nrow(dados)), dados$grupo, FUN = seq_along)
  dados$x <- as.integer(dados$grupo) + deslocar + ((ordem %% 7) / 6 - 0.5) * 0.2
  nome_barra <- switch(barra, ep = "± 1 erro-padrão", dp = "± 1 desvio-padrão", ic = "intervalo de confiança de 95%")
  cores <- rep(cores, length.out = length(grupos))
  grafico <- ggplot2::ggplot()
  if (com_curva) {
    faixa <- switch(cenario$forma, assimetrica = c(-1, 4.5), extremos = c(-4.5, 4.5), c(-3.3, 3.3))
    z <- seq(faixa[1], faixa[2], length.out = 160)
    curvas <- do.call(rbind, lapply(seq_along(grupos), function(i) {
      d <- lab_densidade_z(z, cenario$forma)
      largura <- d / max(d) * 0.32
      base <- i + 0.06
      data.frame(grupo = grupos[i], x = c(base, base + largura, base), y = cenario$medias[i] + cenario$desvios[i] * c(z[1], z, z[length(z)]))
    }))
    curvas$grupo <- factor(curvas$grupo, levels = grupos)
    # Onde caem cerca de 95% das médias de amostras de tamanho n: μ ± 1,96·σ/√n.
    # Só a população (μ, σ) e o n entram aqui, nunca a amostra: a faixa encolhe
    # quando n cresce, e o losango de cada sorteio cai dentro dela quase sempre.
    meia_faixa <- 1.96 * cenario$desvios / sqrt(cenario$n)
    esperado <- data.frame(x = seq_along(grupos), mu = cenario$medias,
      baixo = cenario$medias - meia_faixa, alto = cenario$medias + meia_faixa)
    grafico <- grafico + ggplot2::geom_polygon(data = curvas, ggplot2::aes(x = x, y = y, fill = grupo, group = grupo),
      alpha = 0.28, colour = "#4F5963", linewidth = 0.35, show.legend = FALSE) +
      ggplot2::scale_fill_manual(values = cores) +
      ggplot2::geom_rect(data = esperado, ggplot2::aes(xmin = x + 0.005, xmax = x + 0.06, ymin = baixo, ymax = alto),
        fill = "#6C757D", alpha = 0.35, inherit.aes = FALSE) +
      # Média verdadeira: do losango até o pico da curva, para medir a distância entre os dois.
      ggplot2::geom_segment(data = esperado, ggplot2::aes(x = x - 0.26, xend = x + 0.38, y = mu, yend = mu),
        colour = "#495057", linewidth = 0.55, linetype = "22", inherit.aes = FALSE)
  }
  grafico +
    ggplot2::geom_point(data = dados, ggplot2::aes(x = x, y = valor, colour = grupo), alpha = 0.55, size = 2, show.legend = FALSE) +
    ggplot2::geom_errorbar(data = resumo, ggplot2::aes(x = x, ymin = media - meia, ymax = media + meia),
      width = 0.14, linewidth = 0.9, colour = "black") +
    ggplot2::geom_point(data = resumo, ggplot2::aes(x = x, y = media), shape = 23, size = 3.4, fill = "#E76F51", colour = "black", stroke = 0.6) +
    ggplot2::scale_colour_manual(values = cores) +
    ggplot2::scale_x_continuous(breaks = seq_along(grupos), labels = grupos, limits = c(0.5, length(grupos) + 0.5)) +
    # Com a curva (simuladores), a legenda é longa e vai em HTML abaixo do gráfico
    # (lab_legenda_grafico), que quebra a linha conforme a largura; o título repetiria a aba.
    ggplot2::labs(title = if (com_curva) NULL else titulo,
      subtitle = if (com_curva) NULL else paste0("Losango coral: média do grupo. Barra preta: ", nome_barra, "."),
      x = NULL, y = "Valor simulado") +
    ggplot2::scale_y_continuous(labels = lab_eixo) +
    ggplot2::theme_minimal(base_size = 13) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F"),
      plot.subtitle = ggplot2::element_text(colour = "#495057", size = 10.5),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.x = ggplot2::element_blank())
}

# Legenda do gráfico "Amostra e população": o que vem da população (curva, μ, faixa)
# e o que vem da amostra (pontos, losango, barra). O fim muda com a barra escolhida.
lab_legenda_grafico <- function(barra) {
  if (is.null(barra)) barra <- "ep"
  shiny::p(class = "lab-legenda",
    "Curva: população (μ e σ escolhidos). Traço tracejado: média verdadeira (μ). ",
    "Faixa sombreada: onde caem cerca de 95% das médias de amostras desse tamanho. ",
    "Pontos: amostra sorteada. Losango e barra: calculados a partir dos pontos ",
    switch(barra, ep = "(barra: ± 1 erro-padrão).", dp = "(barra: ± 1 desvio-padrão).",
      ic = "(barra: intervalo de confiança de 95% da média)."))
}

# Curva da estatística sob H0 (t ou F), com o valor crítico e o valor obtido.
lab_curva_h0 <- function(curva, nome) {
  if (length(curva$gl) == 1) {
    critico <- stats::qt(0.975, df = curva$gl)
    limite <- max(stats::qt(0.9975, df = curva$gl), abs(curva$valor) * 1.1, critico * 1.1)
    x <- seq(-limite, limite, length.out = 400)
    dados <- data.frame(x = x, densidade = stats::dt(x, df = curva$gl))
    linhas_criticas <- c(-critico, critico); letra <- "t"
  } else {
    critico <- stats::qf(0.95, curva$gl[1], curva$gl[2])
    limite <- max(stats::qf(0.995, curva$gl[1], curva$gl[2]), curva$valor * 1.1, critico * 1.1)
    x <- seq(0, limite, length.out = 400)
    dados <- data.frame(x = x, densidade = stats::df(x, curva$gl[1], curva$gl[2]))
    linhas_criticas <- critico; letra <- "F"
  }
  ggplot2::ggplot(dados, ggplot2::aes(x = x, y = densidade)) +
    ggplot2::geom_line(colour = "#0F3B5F", linewidth = 0.9) +
    ggplot2::geom_vline(xintercept = linhas_criticas, colour = "#E89B3C", linewidth = 0.9, linetype = "dashed") +
    ggplot2::geom_vline(xintercept = curva$valor, colour = "#E76F51", linewidth = 0.9) +
    ggplot2::scale_x_continuous(labels = lab_eixo) +
    ggplot2::labs(title = paste(letra, "sob H0 —", nome), subtitle = paste0("Crítico (α = 5%): ", lab_num(critico), "  |  obtido: ", lab_num(curva$valor)),
      x = letra, y = NULL) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 11),
      plot.subtitle = ggplot2::element_text(size = 9), panel.grid.minor = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_blank())
}

# Página dos simuladores: controles à esquerda; gráfico e leitura no centro;
# pressupostos, testes e a curva sob H0 à direita. fill = FALSE: os cartões ficam
# com a altura do conteúdo (presos à janela, em 768 px o gráfico encolhia).
lab_simulador_layout <- function(ns, controles) {
  bslib::layout_columns(
    # Três colunas só em tela larga: com a barra lateral aberta, em 1200 px os
    # controles ficavam cortados.
    col_widths = bslib::breakpoints(sm = 12, lg = c(5, 7, 12), xxl = c(4, 5, 3)), fill = FALSE, class = "lab-simulador",
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("sliders"), " Experimente")),
      bslib::card_body(controles)),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("chart-column"), " Amostra e população")),
      bslib::card_body(
        lab_barra_linha_ui(ns),
        shiny::plotOutput(ns("grafico"), height = "240px", fill = FALSE),
        shiny::uiOutput(ns("legenda")),
        shiny::uiOutput(ns("leitura")))),
    bslib::card(
      bslib::card_header(shiny::tagList(shiny::icon("list-check"), " Pressupostos e testes")),
      bslib::card_body(
        shiny::uiOutput(ns("pressupostos")),
        shiny::plotOutput(ns("curva"), height = "125px", fill = FALSE))),
    shiny::tags$style(shiny::HTML("
      .lab-simulador .card-body { padding: 10px 14px; }
      .lab-simulador .card-body { gap: 6px !important; }
      .lab-simulador .card-body > .bslib-grid { margin-bottom: 0 !important; }
      .lab-simulador .lab-cenario-rodape { display:flex; flex-wrap: wrap; align-items:center; justify-content:space-between; gap:4px 8px; margin-top: 2px; }
      .lab-simulador .lab-cenario-rodape .form-group, .lab-simulador .lab-cenario-rodape .checkbox { margin: 0; }
      .lab-simulador .irs--shiny .irs-min, .lab-simulador .irs--shiny .irs-max { display: none !important; }
      .lab-simulador .lab-cenario-rodape .btn { white-space: nowrap; }
      .lab-simulador .lab-grupo-cabecalho { line-height: 1; margin-top: 2px; }
      .lab-simulador .lab-grupo-linha + .lab-grupo-linha { margin-top: -4px; }
      .lab-simulador .form-group.shiny-input-container .irs { margin-top: -4px; }
      .lab-simulador .lab-grupo-linha .irs { margin-top: 0 !important; }
      .lab-simulador .lab-barra-linha { display:flex; flex-wrap: wrap; align-items:center; gap:10px; }
      .lab-simulador .lab-barra-linha .form-group { margin: 0; display:flex; align-items:center; gap:6px; flex: none; }
      .lab-simulador .lab-barra-linha select { width: 200px; }
      .lab-simulador .lab-barra-linha > .shiny-html-output { flex: 1 1 180px; min-width: 0; }
      .lab-simulador .lab-barra-linha p { margin: 0 !important; font-size: 0.74rem; line-height: 1.2; }
      .lab-simulador .lab-cenario-titulo { color:#0F3B5F; font-weight:700; margin:2px 0 -4px; }
      .lab-simulador .form-group { margin-bottom: 4px; }
      .lab-simulador .control-label { margin-bottom: 0; }
      .lab-simulador .checkbox { margin: 2px 0 0; }
      .lab-simulador .lab-nota { font-size: 0.78rem; color:#6c757d; margin: 0 0 6px; line-height: 1.25; }
      .lab-simulador select.form-control { padding: 2px 8px; height: 30px; font-size: 0.88rem; }
      .lab-simulador .irs--shiny .irs-grid { display:none; }
      .lab-simulador .irs--shiny { height: 44px; }
      .lab-pressuposto { margin-bottom: 6px; line-height: 1.25; }
      .lab-simulador .lab-grupo-linha { display:grid; grid-template-columns: 70px 1fr; gap: 0 10px; align-items:center; }
      .lab-simulador .lab-grupo-linha.lab-com-dp { grid-template-columns: 62px 1fr 1fr; }
      .lab-simulador .lab-grupo-linha .form-group { margin-bottom: 0 !important; }
      .lab-simulador .lab-grupo-nome { font-weight: 700; color:#0F3B5F; font-size: 0.85rem; }
      .lab-simulador .lab-grupo-cabecalho span { font-size: 0.8rem; font-weight: 700; color:#495057; text-align:center; }
      .lab-simulador .lab-dp-comum { margin-bottom: 2px; }
      .lab-simulador .lab-amostra-linha { margin: 0; font-size: 0.78rem; line-height: 1.3; }
      .lab-simulador .lab-legenda { margin: -4px 0 0; font-size: 0.74rem; line-height: 1.25; color: #495057; }
      .lab-simulador .lab-leitura.alert { padding: 6px 10px; font-size: 0.9rem; line-height: 1.35; }
      .lab-pressuposto-titulo { font-weight: 700; color:#0F3B5F; font-size: 0.92rem; }
      .lab-testes { font-size: 0.85rem; margin-top: 4px; }
      .lab-testes td, .lab-testes th { padding: 3px 4px; }
      .lab-teste-indicado td { background:#E7F3F3; font-weight: 700; }
      .lab-badge { background:#2E7D8F; color:#fff; font-size:0.68rem; margin-left:4px; }")))
}

# Liga gráfico, leitura, pressupostos e curva de um simulador.
lab_simulador_saidas <- function(input, output, cenario, semente, cores, titulo) {
  simulacao <- shiny::reactive({
    cen <- cenario()
    dados <- lab_simular_cenario(cen, semente)
    list(cenario = cen, dados = dados, testes = lab_testes(dados, cen))
  })
  output$grafico <- shiny::renderPlot({
    s <- simulacao()
    lab_grafico_grupos(s$dados, input$barra, cores, titulo, s$cenario)
  })
  output$legenda <- shiny::renderUI(lab_legenda_grafico(input$barra))
  output$leitura <- shiny::renderUI({
    s <- simulacao()
    lab_leitura_ui(s$dados, s$cenario, s$testes, s$cenario$desvios)
  })
  output$pressupostos <- shiny::renderUI({
    s <- simulacao()
    lab_pressupostos_ui(s$dados, s$cenario, s$testes)
  })
  output$curva <- shiny::renderPlot({
    s <- simulacao()
    lab_curva_h0(s$testes$curva, s$testes$nome_curva)
  })
  simulacao
}

# Guarda a ideia de um visualizador que ainda não existe. Nada marcado assim aparece
# no menu nem nas abas: ao ficar pronto, troque a tela, e ele volta sozinho.
lab_placeholder <- function(titulo, desc, icone = "flask") {
  structure(class = c("lab_em_construcao", "shiny.tag"), bslib::card(
    bslib::card_header(shiny::tagList(shiny::icon(icone), " ", titulo)),
    bslib::card_body(
      shiny::div(class = "alert alert-info", style = "margin-bottom:10px;", shiny::icon("hammer"), " Visualizador em construção."),
      shiny::p(desc),
      shiny::helpText("Quando for implementado, continuará autocontido: controles, gráfico e explicação, sem acessar dados de pesquisa.")
    )
  ))
}

lab_item <- function(id, titulo, icone, status, classe, descricao, observar, tela, grupo = NULL) {
  list(id = id, titulo = titulo, icone = icone, status = status, classe = classe,
       descricao = descricao, observar = observar, tela = tela, grupo = grupo)
}

# Um item do menu que reúne variações do mesmo conceito em abas (segunda faixa,
# como nos resultados das análises). Cada aba é um par c(título, conteúdo).
lab_abas <- function(id, titulo, ...) {
  abas <- Filter(function(a) !inherits(a$tela, "lab_em_construcao"), list(...))
  paineis <- lapply(abas, function(a) {
    bslib::nav_panel(title = a$titulo, icon = if (!is.null(a$icone)) shiny::icon(a$icone), a$tela)
  })
  do.call(bslib::navset_card_tab, c(list(id = id, title = titulo), paineis))
}

lab_aba <- function(titulo, tela, icone = NULL) list(titulo = titulo, tela = tela, icone = icone)

# A ordem daqui é a ordem usada tanto na lista do menu quanto no mapa pedagógico.
# Os grupos seguem a pergunta que o aluno faz, não o nome da técnica.
# Só entra o que está pronto; `todos = TRUE` devolve também o que está em construção.
laboratorio_catalogo <- function(todos = FALSE) {
  itens <- list(
    lab_item("lab_visao_geral", "Visão geral", "compass", "Disponível", "success",
      "Um mapa pedagógico para escolher o conceito antes de experimentar.",
      "Escolha um item na barra lateral para entender a pergunta e o que observar.",
      function() mod_laboratorio_ui("laboratorio")),

    # ---- Da amostra à população -------------------------------------------
    lab_item("lab_lgn", "Lei dos Grandes Números", "arrow-trend-up", "Em construção", "secondary",
      "Mostrará a média acumulada se aproximando do valor esperado à medida que novas observações são acrescentadas.",
      "A ideia conversa diretamente com precisão de estimativas e tamanho amostral.",
      function() lab_placeholder("Lei dos Grandes Números", "A média amostral converge para o valor esperado à medida que n aumenta.", "arrow-trend-up"),
      grupo = "Da amostra à população"),
    lab_item("lab_tlc", "Teorema do Limite Central", "bell", "Disponível", "success",
      "Mostra por que as médias de muitas amostras tendem a formar uma distribuição aproximadamente normal, mesmo quando a população não tem formato de sino.",
      "Varie n e veja as médias se concentrarem perto do valor verdadeiro.",
      function() lab_abas("lab_tabs_tlc", "Teorema do Limite Central",
        lab_aba("Média", mod_lab_tlc_ui("lab_tlc"), "bell"),
        lab_aba("Proporção", lab_placeholder("Limite Central para proporções", "A proporção amostral se aproxima da normal quando n cresce, e mais devagar quando p está perto de 0 ou 1.", "percent"), "percent")),
      grupo = "Da amostra à população"),
    lab_item("lab_ic", "Intervalo de confiança", "bullseye", "Em construção", "secondary",
      "Mostrará muitas amostras e seus intervalos de confiança, alguns cobrindo e outros não cobrindo o parâmetro verdadeiro.",
      "A confiança é uma propriedade do procedimento repetido, não uma probabilidade retrospectiva de um único intervalo.",
      function() lab_placeholder("Intervalo de confiança", "100 amostras, 100 intervalos: cerca de 95% contêm a média verdadeira.", "bullseye"),
      grupo = "Da amostra à população"),

    # ---- Distribuições ------------------------------------------------------
    lab_item("lab_distribuicoes", "Distribuições", "chart-line", "Em construção", "secondary",
      "Reunirá as distribuições que aparecem nos testes: Normal (com a escala z), Binomial, Poisson, t de Student, F e qui-quadrado, com parâmetros, áreas e quantis.",
      "Cada curva aparece quando o conceito é necessário, sem virar uma lista para decorar.",
      function() lab_abas("lab_tabs_distribuicoes", "Distribuições",
        lab_aba("Normal (z)", lab_placeholder("Distribuição Normal e a normal padrão (z)", "Áreas sob a curva, média e desvio-padrão; a escala z é a normal com média 0 e desvio-padrão 1.", "circle-nodes"), "circle-nodes"),
        lab_aba("Binomial", lab_placeholder("Distribuição Binomial", "Cálculo e simulação de probabilidades binomiais (n, p).", "cubes"), "cubes"),
        lab_aba("Poisson", lab_placeholder("Distribuição de Poisson", "Contagens de eventos raros e a relação entre média e variância.", "dice"), "dice"),
        lab_aba("t de Student", lab_placeholder("Distribuição t de Student", "Forma da curva conforme os graus de liberdade, comparada à normal; quantis e áreas.", "wave-square"), "wave-square"),
        lab_aba("F", lab_placeholder("Distribuição F", "Forma da curva conforme os graus de liberdade do numerador e do denominador; área acima do F observado.", "chart-area"), "chart-area"),
        lab_aba("Qui-quadrado", lab_placeholder("Distribuição qui-quadrado", "Forma da curva conforme os graus de liberdade; área acima do valor observado.", "chart-simple"), "chart-simple")),
      grupo = "Distribuições"),

    # ---- Testando hipóteses -------------------------------------------------
    lab_item("lab_h0_pvalor", "O p-valor", "chart-area", "Em construção", "secondary",
      "Mostrará a distribuição esperada sob a hipótese nula, a estatística observada e a área correspondente ao p-valor, e como o mesmo p-valor surge por permutação.",
      "É a ponte entre uma curva teórica e a evidência contra H0.",
      function() lab_abas("lab_tabs_pvalor", "O p-valor",
        lab_aba("Distribuição sob H0", lab_placeholder("Distribuição sob H0", "A distribuição nula, a estatística observada e a região crítica.", "chart-area"), "chart-area"),
        lab_aba("Permutação", lab_placeholder("O p-valor por permutação", "Embaralhar os rótulos dos grupos muitas vezes e ver onde cai o valor observado.", "shuffle"), "shuffle")),
      grupo = "Testando hipóteses"),
    lab_item("lab_erros_poder", "Erros e poder do teste", "scale-balanced", "Em construção", "secondary",
      "Mostrará os erros tipo I e tipo II e como o poder do teste cresce com o tamanho do efeito, o n e o nível de significância.",
      "Ajuda a entender por que um p-valor alto não prova ausência de efeito.",
      function() lab_placeholder("Erros e poder do teste", "Erro tipo I, erro tipo II e poder, variando efeito, n e alfa.", "scale-balanced"),
      grupo = "Testando hipóteses"),
    lab_item("lab_simulador_testes", "Simulador de testes", "flask-vial", "Disponível", "success",
      "Reúne simuladores para ver como diferença, variação e tamanho amostral se combinam em cada teste. Há um para o teste t e outro para a ANOVA.",
      "Mude as médias, n e o desvio-padrão; p alto não equivale a ausência de efeito.",
      function() lab_abas("lab_tabs_simulador", "Simulador de testes",
        lab_aba("Teste t", mod_lab_teste_t_ui("lab_teste_t"), "arrows-left-right"),
        lab_aba("ANOVA", mod_lab_anova_ui("lab_anova"), "chart-column"),
        lab_aba("Qui-quadrado", lab_placeholder("Simulador do qui-quadrado", "Tabelas de contagem, esperado sob independência e a estatística qui-quadrado.", "table-cells"), "table-cells"),
        lab_aba("Correlação", lab_placeholder("Simulador da correlação", "Nuvem de pontos, coeficiente de correlação e p-valor conforme força e n.", "chart-line"), "chart-line")),
      grupo = "Testando hipóteses"),

    # ---- O modelo por trás dos testes ---------------------------------------
    lab_item("lab_modelo_linear", "Um modelo, vários testes", "shapes", "Disponível", "success",
      "Mostra que o teste t, a ANOVA e a regressão são o mesmo modelo linear, lm(), mudando só o tipo de x. Com dois grupos codificados 0 e 1, a inclinação da reta é a diferença entre as médias; com vários grupos, cada coeficiente é o salto da média de um grupo em relação à referência.",
      "Troque o grupo de referência: os saltos mudam, mas as médias e o F continuam os mesmos.",
      function() lab_abas("lab_tabs_modelo_linear", "Um modelo, vários testes",
        lab_aba("Dois grupos", mod_lab_ml_dois_ui("lab_ml_dois"), "arrows-left-right"),
        lab_aba("Vários grupos", mod_lab_ml_saltos_ui("lab_ml_saltos"), "stairs"),
        lab_aba("x contínuo", lab_placeholder("x contínuo: a regressão simples", "O mesmo lm(), agora com uma inclinação por unidade de x no lugar dos saltos entre grupos.", "chart-line"), "chart-line"),
        lab_aba("Fator + covariável", lab_placeholder("Fator e covariável: a ANCOVA", "Uma reta por grupo, todas paralelas: o salto entre os grupos fica no intercepto.", "grip-lines"), "grip-lines"),
        lab_aba("Dois fatores", lab_placeholder("Dois fatores e a interação", "Quando as linhas entre os níveis deixam de ser paralelas, há interação.", "table-cells-large"), "table-cells-large")),
      grupo = "O modelo por trás dos testes"),

    # ---- Olhando os dados ---------------------------------------------------
    lab_item("lab_anscombe", "Por que olhar os dados?", "eye", "Em construção", "secondary",
      "Mostrará conjuntos com as mesmas estatísticas resumo e formas totalmente diferentes (Anscombe, Datasaurus).",
      "Números iguais não garantem dados parecidos: o gráfico vem antes do teste.",
      function() lab_placeholder("Por que olhar os dados?", "Mesmas médias, variâncias e correlação, gráficos completamente diferentes.", "eye"),
      grupo = "Olhando os dados"),
    lab_item("lab_teste_fila", "Teste de fila", "users-viewfinder", "Em construção", "secondary",
      "Mostrará o gráfico real escondido entre gráficos gerados sob H0, para o aluno tentar apontar qual é o verdadeiro.",
      "Se você não distingue o gráfico real dos falsos, talvez não haja padrão.",
      function() lab_placeholder("Teste de fila", "Um gráfico real entre vários gerados por permutação: você acha qual?", "users-viewfinder"),
      grupo = "Olhando os dados"),
    lab_item("lab_correlacao", "Correlação e dispersão", "chart-line", "Em construção", "secondary",
      "Mostrará como formas diferentes de nuvem de pontos dão o mesmo r, e como um ponto extremo muda a correlação.",
      "Correlação mede associação linear, não causa nem qualquer forma de relação.",
      function() lab_placeholder("Correlação e dispersão", "Formas de dispersão, valores extremos e o coeficiente de correlação.", "chart-line"),
      grupo = "Olhando os dados")
  )
  if (todos) itens else Filter(function(item) !identical(item$status, "Em construção"), itens)
}

# Monta os itens do menu, com um cabeçalho cada vez que o grupo muda.
laboratorio_paineis <- function() {
  saida <- list()
  grupo_atual <- NULL
  for (item in laboratorio_catalogo()) {
    if (!is.null(item$grupo) && !identical(item$grupo, grupo_atual)) {
      saida[[length(saida) + 1]] <- bslib::nav_item(
        shiny::div(class = "dropdown-header fw-bold text-uppercase small", item$grupo))
      grupo_atual <- item$grupo
    }
    saida[[length(saida) + 1]] <- bslib::nav_panel(
      title = item$titulo, value = item$id, icon = shiny::icon(item$icone), item$tela())
  }
  saida
}

mod_laboratorio_ui <- function(id) {
  ns <- shiny::NS(id)
  catalogo <- laboratorio_catalogo()
  # O aluno lê o título (o nome do vetor); o servidor recebe o código.
  escolhas <- vapply(catalogo, `[[`, character(1), "id")
  names(escolhas) <- vapply(catalogo, `[[`, character(1), "titulo")
  bslib::layout_sidebar(
    fill = FALSE,
    sidebar = bslib::sidebar(
      title = "Visualizadores", width = 290,
      shiny::radioButtons(ns("conceito"), label = NULL, choices = escolhas, selected = "lab_tlc"),
      shiny::helpText("Escolha um item para ler seu propósito antes de abrir a respectiva opção do menu.")
    ),
    shiny::div(style = "padding: 6px 2px 12px;",
      shiny::h4("Laboratório de Conceitos", style = "font-family:'Outfit',sans-serif; font-weight:700; color:#0F3B5F; margin-bottom:2px;"),
      shiny::p(style = "color:#495057; font-size:0.92rem; margin:0;", "Um ", shiny::strong("laboratório visual"), " para aprender fundamentos da estatística com situações artificiais. Nada daqui altera a pesquisa, entra em Inserir análise, Comunicação de Resultados ou Projeto R."),
      shiny::tags$hr(style = "margin:12px 0 10px;"), shiny::uiOutput(ns("conceito_ui"))
    )
  )
}

mod_laboratorio_server <- function(id) {
  shiny::moduleServer(id, function(input, output, session) {
    catalogo <- laboratorio_catalogo()
    nomes <- vapply(catalogo, `[[`, character(1), "id")
    output$conceito_ui <- shiny::renderUI({
      escolha <- input$conceito
      if (is.null(escolha) || !escolha %in% nomes) escolha <- "lab_tlc"
      info <- catalogo[[match(escolha, nomes)]]
      shiny::div(class = "card border-0 shadow-sm", shiny::div(class = "card-body", style = "padding: 18px 20px;",
        shiny::tags$div(shiny::tags$h5(info$titulo, style = "display:inline; color:#0F3B5F; font-weight:700;"), shiny::tags$span(class = paste0("badge bg-", info$classe), style = "margin-left:8px;", info$status)),
        shiny::tags$p(style = "margin:14px 0 10px; font-size:1rem;", info$descricao),
        shiny::div(class = "alert alert-light border mb-0", shiny::tags$b("O que observar: "), info$observar)
      ))
    })
  })
}
