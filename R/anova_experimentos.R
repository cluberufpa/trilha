# ANOVA de experimentos: um motor só para os delineamentos com dois ou mais
# fatores de controle.
# -----------------------------------------------------------------------------
# DBC, quadrado latino (DQL), fatorial e fatorial em blocos são a mesma ANOVA
# com fórmulas diferentes:
#
#   dbc          resposta ~ bloco + tratamento
#   dql          resposta ~ linha + coluna + tratamento
#   fatorial     resposta ~ fator_a * fator_b
#   fatorial_dbc resposta ~ bloco + fator_a * fator_b
#
# Todos saem com as mesmas peças: tabela da ANOVA (soma de quadrados Tipo II,
# que não depende da ordem dos fatores quando faltam parcelas), CV%, médias
# com letras do Tukey e, no fatorial com interação significativa, o
# desdobramento (um fator dentro de cada nível do outro). As médias e as
# comparações vêm do emmeans: com dados completos são as médias de sempre;
# com parcelas perdidas, são as médias ajustadas pelo modelo.
#
# A tela da Trilha, a Comunicação e o replay do Projeto R usam este mesmo
# arquivo. A execução fica registrada como tipo "anova_dois_fatores", com o
# parâmetro `delineamento` dizendo qual fórmula usar.

anova_exp_delineamentos <- c(
  fatorial = "Fatorial A × B (DIC)",
  fatorial_dbc = "Fatorial A × B em blocos (DBC)",
  dbc = "Blocos casualizados (DBC)",
  dql = "Quadrado latino (DQL)"
)

anova_exp_eh_fatorial <- function(delineamento) {
  delineamento %in% c("fatorial", "fatorial_dbc")
}

anova_exp_texto <- function(x, padrao = "") {
  x <- as.character(trilha_ou(x, ""))
  if (!length(x) || is.na(x[[1]]) || !nzchar(trimws(x[[1]]))) padrao else x[[1]]
}

# Títulos e rótulos dos gráficos: texto vazio vira NULL, e o gráfico usa o
# nome da coluna.
anova_exp_texto_ou_nulo <- function(x) {
  x <- anova_exp_texto(x)
  if (nzchar(x)) x else NULL
}

# Papéis das colunas, lidos dos parâmetros registrados. No DBC o bloco veio,
# desde a 0.3.12, em `fator_b`; `bloco` também é aceito.
anova_exp_papeis <- function(p) {
  delineamento <- anova_exp_texto(p$delineamento, "fatorial")
  if (!delineamento %in% names(anova_exp_delineamentos))
    stop(sprintf("Delineamento desconhecido: '%s'. Use fatorial, fatorial_dbc, dbc ou dql.",
                 delineamento), call. = FALSE)
  papeis <- list(
    delineamento = delineamento,
    resposta = anova_exp_texto(p$resposta),
    fator_a = anova_exp_texto(p$fator_a),
    fator_b = if (anova_exp_eh_fatorial(delineamento)) anova_exp_texto(p$fator_b) else "",
    bloco = switch(delineamento,
                   dbc = anova_exp_texto(p$bloco, anova_exp_texto(p$fator_b)),
                   fatorial_dbc = anova_exp_texto(p$bloco),
                   ""),
    linha = if (identical(delineamento, "dql")) anova_exp_texto(p$linha) else "",
    coluna = if (identical(delineamento, "dql")) anova_exp_texto(p$coluna) else ""
  )
  papeis
}

# Colunas que o delineamento usa, com o nome interno de cada papel.
anova_exp_colunas <- function(papeis) {
  internos <- switch(papeis$delineamento,
    fatorial = c("fator_a", "fator_b"),
    fatorial_dbc = c("bloco", "fator_a", "fator_b"),
    dbc = c("bloco", "fator_a"),
    dql = c("linha", "coluna", "fator_a")
  )
  colunas <- vapply(internos, function(papel) papeis[[papel]], character(1))
  c(resposta = papeis$resposta, colunas)
}

anova_exp_nome_papel <- function(papel, delineamento) {
  switch(papel,
    resposta = "a resposta",
    fator_a = if (anova_exp_eh_fatorial(delineamento)) "o fator A" else "o tratamento",
    fator_b = "o fator B",
    bloco = "o bloco",
    linha = "a linha",
    coluna = "a coluna"
  )
}

#' Conferir os dados de uma ANOVA de experimento
#'
#' Devolve `NULL` quando os dados servem ao delineamento escolhido, ou uma
#' frase em português dizendo o que falta.
#'
#' @param dados Um data.frame com uma linha por parcela.
#' @param p Lista de parâmetros, como em [trilha_anova_experimento()].
#' @return `NULL` ou uma mensagem.
#' @export
trilha_anova_experimento_validar <- function(dados, p) {
  papeis <- tryCatch(anova_exp_papeis(p), error = function(e) conditionMessage(e))
  if (is.character(papeis)) return(papeis)
  if (!is.data.frame(dados)) return("A base precisa ser um data.frame.")
  delineamento <- papeis$delineamento
  colunas <- anova_exp_colunas(papeis)
  vazias <- names(colunas)[!nzchar(colunas)]
  if (length(vazias)) {
    return(sprintf("Escolha %s.", paste(vapply(vazias, anova_exp_nome_papel, character(1),
                                              delineamento = delineamento), collapse = " e ")))
  }
  ausentes <- setdiff(colunas, names(dados))
  if (length(ausentes))
    return(sprintf("A base não contém: %s.", paste(ausentes, collapse = ", ")))
  if (anyDuplicated(colunas))
    return("Cada papel do delineamento precisa de uma coluna diferente.")
  if (!is.numeric(dados[[papeis$resposta]]))
    return(sprintf("A resposta '%s' precisa ser numérica.", papeis$resposta))

  completos <- stats::complete.cases(dados[unname(colunas)])
  d <- dados[completos, unname(colunas), drop = FALSE]
  names(d) <- names(colunas)
  for (papel in setdiff(names(colunas), "resposta")) {
    niveis <- length(unique(d[[papel]]))
    if (niveis < 2L)
      return(sprintf("%s ('%s') precisa ter pelo menos dois níveis com dados.",
                     sub("^(.)", "\\U\\1", anova_exp_nome_papel(papel, delineamento), perl = TRUE),
                     colunas[[papel]]))
  }
  if (identical(delineamento, "fatorial")) {
    contagens <- table(d$fator_a, d$fator_b)
    if (any(contagens < 2L)) {
      ruins <- which(contagens < 2L, arr.ind = TRUE)
      nomes <- apply(ruins, 1L, function(i)
        paste(rownames(contagens)[i[[1]]], colnames(contagens)[i[[2]]], sep = " × "))
      return(sprintf(
        "Cada célula do fatorial precisa de pelo menos duas observações: %s. Se cada combinação aparece uma só vez em cada bloco, escolha o fatorial em blocos (DBC).",
        paste(nomes, collapse = "; ")))
    }
  }
  if (identical(delineamento, "fatorial_dbc")) {
    contagens <- table(d$fator_a, d$fator_b)
    if (any(contagens < 1L))
      return("Há combinações dos dois fatores sem nenhuma parcela; o fatorial precisa de todas elas.")
  }
  # Graus de liberdade do resíduo: parcelas menos parâmetros do modelo.
  parametros <- switch(delineamento,
    fatorial = length(unique(d$fator_a)) * length(unique(d$fator_b)),
    fatorial_dbc = length(unique(d$fator_a)) * length(unique(d$fator_b)) +
      length(unique(d$bloco)) - 1L,
    dbc = length(unique(d$fator_a)) + length(unique(d$bloco)) - 1L,
    dql = length(unique(d$fator_a)) + length(unique(d$linha)) +
      length(unique(d$coluna)) - 2L
  )
  if (nrow(d) - parametros < 1L)
    return("Há poucas parcelas para estimar o resíduo deste delineamento.")
  NULL
}

# ---- Médias e comparações pelo emmeans -------------------------------------

# Médias de `termo` (dentro de cada nível de `por`, se houver) com IC, as
# comparações de Tukey e as letras. A ordem dos contrastes "pairwise" do
# emmeans é a de utils::combn() sobre os níveis, o que dá os pares das letras.
anova_exp_medias_tukey <- function(modelo, termo, por = NULL, conf = 0.95,
                                   alfa = 0.05) {
  em <- suppressMessages(emmeans::emmeans(modelo, specs = termo, by = por,
                                          level = conf))
  medias <- as.data.frame(summary(em))
  names(medias)[names(medias) == "emmean"] <- "media"
  names(medias)[names(medias) %in% c("lower.CL", "asymp.LCL")] <- "ic_inferior"
  names(medias)[names(medias) %in% c("upper.CL", "asymp.UCL")] <- "ic_superior"
  contrastes <- suppressMessages(graphics::pairs(em, adjust = "tukey"))
  pares <- as.data.frame(summary(contrastes, infer = c(TRUE, TRUE), level = conf))
  names(pares)[names(pares) %in% c("lower.CL", "asymp.LCL")] <- "ic_inferior"
  names(pares)[names(pares) %in% c("upper.CL", "asymp.UCL")] <- "ic_superior"

  grupos <- if (is.null(por)) list(rep(TRUE, nrow(medias))) else
    split(seq_len(nrow(medias)), medias[[por]])
  grupos_pares <- if (is.null(por)) list(rep(TRUE, nrow(pares))) else
    split(seq_len(nrow(pares)), pares[[por]])
  medias$letras <- ""
  pares$nivel_1 <- ""
  pares$nivel_2 <- ""
  for (g in seq_along(grupos)) {
    i_med <- if (is.logical(grupos[[g]])) which(grupos[[g]]) else grupos[[g]]
    i_par <- if (is.logical(grupos_pares[[g]])) which(grupos_pares[[g]]) else grupos_pares[[g]]
    niveis <- as.character(medias[[termo]][i_med])
    if (length(niveis) < 2L) {
      medias$letras[i_med] <- "a"
      next
    }
    combinacoes <- utils::combn(niveis, 2)
    pares$nivel_1[i_par] <- combinacoes[1, ]
    pares$nivel_2[i_par] <- combinacoes[2, ]
    letras <- trilha_letras_tukey(
      combinacoes, pares$p.value[i_par],
      stats::setNames(medias$media[i_med], niveis), alfa = alfa
    )
    medias$letras[i_med] <- unname(letras[niveis])
  }
  list(medias = medias, pares = pares, emmeans = em, contrastes = contrastes)
}

# Tabela de pares em português. `rotulo_por` vira a coluna "Dentro de".
anova_exp_tabela_pares <- function(res, termo, nome_termo, por = NULL,
                                   nome_por = NULL, efeito = NULL) {
  pares <- res$pares
  saida <- data.frame(
    `Comparação` = paste(pares$nivel_1, "-", pares$nivel_2),
    `Diferença estimada` = pares$estimate,
    `IC inferior` = pares$ic_inferior,
    `IC superior` = pares$ic_superior,
    `p ajustado` = pares$p.value,
    check.names = FALSE, stringsAsFactors = FALSE
  )
  if (!is.null(por))
    saida <- cbind(`Dentro de` = paste(nome_por, "=", pares[[por]]), saida,
                   stringsAsFactors = FALSE)
  if (!is.null(efeito))
    saida <- cbind(Fator = efeito, saida, stringsAsFactors = FALSE)
  saida
}

# ---- Gráficos ---------------------------------------------------------------
# Mantêm a identidade Ocean Gradient sem acrescentar dependências: a
# composição em dois painéis é feita pela interface, enquanto o replay
# preserva cada gráfico como um objeto ggplot independente.

anova2_paleta_ocean <- function(n, nomes = NULL) {
  n <- max(1L, as.integer(n))
  base <- c("#2E7D8F", "#E76F51", "#0F3B5F", "#E89B3C", "#62B6B7")
  cores <- if (n <= length(base)) base[seq_len(n)] else
    grDevices::colorRampPalette(base)(n)
  if (!is.null(nomes) && length(nomes) == n) names(cores) <- nomes
  cores
}

anova2_tema_ocean <- function(tema = "minimal", base_size = 12) {
  tema_base <- switch(
    as.character(trilha_ou(tema, "minimal")),
    classic = ggplot2::theme_classic(base_size = base_size),
    bw = ggplot2::theme_bw(base_size = base_size),
    gray = ggplot2::theme_gray(base_size = base_size),
    light = ggplot2::theme_light(base_size = base_size),
    ggplot2::theme_minimal(base_size = base_size)
  )
  tema_base + ggplot2::theme(
    plot.title = ggplot2::element_text(colour = "#0F3B5F", face = "bold", size = base_size),
    plot.subtitle = ggplot2::element_text(colour = "#2E7D8F"),
    axis.title = ggplot2::element_text(colour = "#0F3B5F"),
    axis.text = ggplot2::element_text(colour = "#0F3B5F"),
    panel.grid.minor = ggplot2::element_blank(),
    panel.grid.major.x = ggplot2::element_blank(),
    panel.grid.major.y = ggplot2::element_line(colour = "#E6EDF2"),
    legend.position = "bottom",
    legend.title = ggplot2::element_text(colour = "#0F3B5F", face = "bold")
  )
}

anova2_rotulo_media <- function(x, dig = 2L) {
  ifelse(is.na(x), "-",
         formatC(as.numeric(x), format = "f", digits = dig, decimal.mark = ","))
}

anova2_grafico_interacao_celulas <- function(
    celulas, fator_a, fator_b, resposta, niveis_a, niveis_b,
    nivel_confianca = 0.95, titulo = NULL, rotulo_x = NULL, rotulo_y = NULL,
    tema = "minimal") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- celulas
  d$fator_a <- factor(d$fator_a, levels = niveis_a)
  d$fator_b <- factor(d$fator_b, levels = niveis_b)
  cores <- anova2_paleta_ocean(length(niveis_b), niveis_b)
  formas <- stats::setNames(rep(c(16, 15, 17, 18, 8, 3), length.out = length(niveis_b)),
                            niveis_b)
  ggplot2::ggplot(d, ggplot2::aes(x = fator_a, y = media, colour = fator_b,
                                  shape = fator_b, group = fator_b)) +
    ggplot2::geom_line(linewidth = 1.05) +
    ggplot2::geom_point(size = 3) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = ic_inferior, ymax = ic_superior),
                           width = 0.12, linewidth = 0.75) +
    ggplot2::scale_colour_manual(values = cores) +
    ggplot2::scale_shape_manual(values = formas) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.06, 0.12))) +
    anova2_tema_ocean(tema) +
    ggplot2::labs(
      title = titulo,
      subtitle = sprintf("Médias observadas por célula; hastes = IC %.0f%%",
                         100 * nivel_confianca),
      x = rotulo_x, y = rotulo_y, colour = fator_b, shape = fator_b
    )
}

# Barras das combinações. Com a interação significativa, cada barra leva as
# letras do desdobramento (minúscula: fator A dentro de B; maiúscula: B dentro de A).
anova2_grafico_combinacoes_celulas <- function(
    celulas, fator_a, fator_b, resposta, niveis_a, niveis_b,
    nivel_confianca = 0.95, titulo = NULL, rotulo_x = NULL, rotulo_y = NULL,
    tema = "minimal") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- celulas
  d$fator_a <- factor(d$fator_a, levels = niveis_a)
  d$fator_b <- factor(d$fator_b, levels = niveis_b)
  com_letras <- "letras" %in% names(d) && any(nzchar(d$letras))
  d$rotulo_media <- if (com_letras) paste(anova2_rotulo_media(d$media), d$letras) else
    anova2_rotulo_media(d$media)
  cores <- anova2_paleta_ocean(length(niveis_b), niveis_b)
  posicao <- ggplot2::position_dodge(width = 0.78)
  ggplot2::ggplot(d, ggplot2::aes(x = fator_a, y = media, fill = fator_b, group = fator_b)) +
    ggplot2::geom_col(position = posicao, width = 0.68, colour = "white", linewidth = 0.3) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = ic_inferior, ymax = ic_superior),
                           position = posicao, width = 0.13, linewidth = 0.7,
                           colour = "#0F3B5F") +
    ggplot2::geom_text(ggplot2::aes(y = ic_superior, label = rotulo_media),
                       position = posicao, vjust = -0.55, size = 3, colour = "#0F3B5F") +
    ggplot2::scale_fill_manual(values = cores) +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.04, 0.18))) +
    ggplot2::expand_limits(y = 0) +
    anova2_tema_ocean(tema) +
    ggplot2::labs(
      title = titulo,
      subtitle = if (com_letras)
        sprintf("Hastes = IC %.0f%%; minúscula compara %s dentro de %s, maiúscula o contrário (Tukey)",
                100 * nivel_confianca, fator_a, fator_b) else
        sprintf("Valores sobre as barras; hastes = IC %.0f%%", 100 * nivel_confianca),
      x = rotulo_x, y = rotulo_y, fill = fator_b
    )
}

# Médias dos tratamentos (DBC e DQL) com IC e letras do Tukey.
anova_exp_grafico_medias <- function(r, titulo = NULL, rotulo_x = NULL,
                                     rotulo_y = NULL, tema = "minimal") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- r$medias_tratamentos
  d$nivel <- factor(d$nivel, levels = r$niveis_a)
  sigla <- if (identical(r$delineamento, "dql")) "DQL" else "DBC"
  ggplot2::ggplot(d, ggplot2::aes(x = nivel, y = media)) +
    ggplot2::geom_col(fill = "#2E7D8F", width = 0.62, colour = "white") +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = ic_inferior, ymax = ic_superior),
                           width = 0.15, linewidth = 0.7, colour = "#0F3B5F") +
    ggplot2::geom_text(ggplot2::aes(y = ic_superior, label = letras),
                       vjust = -0.6, size = 4, colour = "#0F3B5F", fontface = "bold") +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.02, 0.15))) +
    ggplot2::expand_limits(y = 0) +
    anova2_tema_ocean(tema) +
    ggplot2::labs(
      title = trilha_ou(titulo, sprintf("Médias de %s por %s (%s)", r$resposta, r$fator_a, sigla)),
      subtitle = sprintf("Hastes = IC %.0f%%; letras iguais = sem diferença (Tukey)",
                         100 * r$nivel_confianca),
      x = trilha_ou(rotulo_x, r$fator_a), y = trilha_ou(rotulo_y, r$resposta)
    )
}

# DBC: um perfil por bloco. Linhas paralelas indicam que o efeito do
# tratamento é o mesmo em todos os blocos (aditividade).
anova_exp_grafico_blocos <- function(r, rotulo_x = NULL, rotulo_y = NULL,
                                     tema = "minimal") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- stats::aggregate(resposta ~ fator_a + bloco, data = r$dados, FUN = mean)
  niveis_bloco <- levels(r$dados$bloco)
  d$fator_a <- factor(d$fator_a, levels = r$niveis_a)
  d$bloco <- factor(d$bloco, levels = niveis_bloco)
  cores <- anova2_paleta_ocean(length(niveis_bloco), niveis_bloco)
  ggplot2::ggplot(d, ggplot2::aes(x = fator_a, y = resposta, colour = bloco, group = bloco)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::geom_point(size = 2.6) +
    ggplot2::scale_colour_manual(values = cores) +
    anova2_tema_ocean(tema) +
    ggplot2::labs(
      title = sprintf("Perfis dos blocos: %s", r$bloco),
      subtitle = "Linhas paralelas = efeito do tratamento igual em todos os blocos",
      x = trilha_ou(rotulo_x, r$fator_a), y = trilha_ou(rotulo_y, r$resposta),
      colour = r$bloco
    )
}

# DQL: o quadrado como foi montado, com a resposta em cor e o tratamento
# escrito em cada parcela. Ajuda a ver se sobrou gradiente entre linhas ou
# colunas e se o quadrado está completo.
anova_exp_grafico_quadrado <- function(r, tema = "minimal") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- r$dados
  ggplot2::ggplot(d, ggplot2::aes(x = coluna, y = linha, fill = resposta)) +
    ggplot2::geom_tile(colour = "white", linewidth = 1) +
    ggplot2::geom_text(ggplot2::aes(label = fator_a), colour = "white",
                       fontface = "bold", size = 4) +
    ggplot2::scale_fill_gradient(low = "#62B6B7", high = "#0F3B5F") +
    ggplot2::scale_y_discrete(limits = rev) +
    anova2_tema_ocean(tema) +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   legend.position = "right") +
    ggplot2::labs(
      title = sprintf("Quadrado latino: %s em cada parcela", r$fator_a),
      subtitle = "Cada tratamento deve aparecer uma vez em cada linha e coluna",
      x = r$coluna, y = r$linha, fill = r$resposta
    )
}

anova_exp_grafico_diagnostico <- function(r, tipo = c("residuos", "qq"),
                                          tema = "minimal") {
  tipo <- match.arg(tipo)
  if (!requireNamespace("ggplot2", quietly = TRUE)) return(NULL)
  d <- data.frame(ajustado = r$ajustados, residuo = r$residuos)
  if (identical(tipo, "residuos")) {
    return(ggplot2::ggplot(d, ggplot2::aes(x = ajustado, y = residuo)) +
      ggplot2::geom_hline(yintercept = 0, linetype = 2, colour = "#E76F51") +
      ggplot2::geom_point(colour = "#2E7D8F", alpha = 0.8, size = 2.4) +
      anova2_tema_ocean(tema) +
      ggplot2::labs(title = "Resíduos versus valores ajustados",
                    subtitle = "Procure uma faixa sem funil nem curva",
                    x = "Valor ajustado", y = "Resíduo"))
  }
  ggplot2::ggplot(d, ggplot2::aes(sample = residuo)) +
    ggplot2::stat_qq(colour = "#2E7D8F", size = 2.2) +
    ggplot2::stat_qq_line(colour = "#E76F51") +
    anova2_tema_ocean(tema) +
    ggplot2::labs(title = "Normalidade dos resíduos (QQ)",
                  subtitle = "Pontos perto da reta = resíduos aproximadamente normais",
                  x = "Quantil teórico", y = "Resíduo")
}

#' Gráficos de uma ANOVA de experimento
#'
#' Refaz os dois gráficos principais com outros títulos, rótulos ou tema, sem
#' reajustar o modelo. A tela da Trilha usa esta função para mudar a exibição
#' na hora.
#'
#' @param r Resultado de [trilha_anova_experimento()].
#' @param titulo,rotulo_x,rotulo_y Textos; `NULL` usa os nomes das colunas.
#' @param tema Tema do ggplot2: `"minimal"`, `"classic"`, `"bw"`, `"gray"`
#'   ou `"light"`.
#' @return Lista com `grafico` e `grafico_combinacoes`.
#' @export
trilha_anova_experimento_graficos <- function(r, titulo = NULL, rotulo_x = NULL,
                                              rotulo_y = NULL, tema = "minimal") {
  titulo <- anova_exp_texto_ou_nulo(titulo)
  rotulo_x <- anova_exp_texto_ou_nulo(rotulo_x)
  rotulo_y <- anova_exp_texto_ou_nulo(rotulo_y)
  if (anova_exp_eh_fatorial(r$delineamento)) {
    return(list(
      grafico = anova2_grafico_interacao_celulas(
        r$celulas_grafico, r$fator_a, r$fator_b, r$resposta, r$niveis_a, r$niveis_b,
        nivel_confianca = r$nivel_confianca,
        titulo = trilha_ou(titulo, sprintf("Perfis de médias: %s × %s", r$fator_a, r$fator_b)),
        rotulo_x = trilha_ou(rotulo_x, r$fator_a), rotulo_y = trilha_ou(rotulo_y, r$resposta),
        tema = tema),
      grafico_combinacoes = anova2_grafico_combinacoes_celulas(
        r$celulas_grafico, r$fator_a, r$fator_b, r$resposta, r$niveis_a, r$niveis_b,
        nivel_confianca = r$nivel_confianca,
        titulo = sprintf("Médias das combinações: %s × %s", r$fator_a, r$fator_b),
        rotulo_x = trilha_ou(rotulo_x, r$fator_a), rotulo_y = trilha_ou(rotulo_y, r$resposta),
        tema = tema)
    ))
  }
  list(
    grafico = anova_exp_grafico_medias(r, titulo, rotulo_x, rotulo_y, tema),
    grafico_combinacoes = if (identical(r$delineamento, "dql"))
      anova_exp_grafico_quadrado(r, tema) else
      anova_exp_grafico_blocos(r, rotulo_x, rotulo_y, tema)
  )
}

# ---- O motor ----------------------------------------------------------------

#' ANOVA de experimentos: fatorial, DBC, quadrado latino e fatorial em blocos
#'
#' Um só motor para os delineamentos experimentais com mais de um fator de
#' controle. A fórmula sai do delineamento:
#'
#' * `"fatorial"`: `resposta ~ fator_a * fator_b`;
#' * `"fatorial_dbc"`: `resposta ~ bloco + fator_a * fator_b`;
#' * `"dbc"`: `resposta ~ bloco + tratamento` (o tratamento em `fator_a`);
#' * `"dql"`: `resposta ~ linha + coluna + tratamento`.
#'
#' A tabela usa soma de quadrados Tipo II (`car::Anova`), que não depende da
#' ordem dos fatores quando faltam parcelas. As médias e o Tukey vêm do
#' `emmeans`. No fatorial, se a interação for significativa, a função faz o
#' desdobramento (cada fator dentro de cada nível do outro); se não for,
#' compara os níveis de cada fator pela média sobre o outro.
#'
#' @param dados Um data.frame com uma linha por parcela.
#' @param p Lista com `delineamento`, `resposta`, `fator_a` e, conforme o
#'   delineamento, `fator_b`, `bloco` (no DBC também aceito em `fator_b`),
#'   `linha` e `coluna`; aceita ainda `nivel_confianca`, `titulo_grafico`,
#'   `rotulo_x`, `rotulo_y` e `tema`.
#' @return Lista com narrativa, tabela da ANOVA, CV, médias com letras,
#'   comparações, tamanhos de efeito, gráficos, pressupostos, diagnósticos,
#'   console e o objeto `aov` em `objeto`.
#' @examples
#' set.seed(1)
#' dados <- expand.grid(racao = c("R1", "R2", "R3"), tanque = paste0("B", 1:4))
#' dados$ganho <- 50 + as.integer(dados$racao) * 3 + rnorm(12)
#' r <- trilha_anova_experimento(dados, list(
#'   delineamento = "dbc", resposta = "ganho", fator_a = "racao", bloco = "tanque"
#' ))
#' r$tabela
#' r$celulas
#' @export
trilha_anova_experimento <- function(dados, p) {
  mensagem <- trilha_anova_experimento_validar(dados, p)
  if (!is.null(mensagem)) stop(mensagem, call. = FALSE)
  papeis <- anova_exp_papeis(p)
  delineamento <- papeis$delineamento
  fatorial <- anova_exp_eh_fatorial(delineamento)
  colunas <- anova_exp_colunas(papeis)
  conf <- suppressWarnings(as.numeric(trilha_ou(p$nivel_confianca, 0.95))[[1]])
  if (!is.finite(conf) || conf <= 0 || conf >= 1) conf <- 0.95
  alfa <- 1 - conf

  preparo <- trilha_completos(dados, unname(colunas))
  d <- preparo$dados[unname(colunas)]
  names(d) <- names(colunas)
  d$resposta <- as.numeric(d$resposta)
  for (papel in setdiff(names(colunas), "resposta"))
    d[[papel]] <- droplevels(as.factor(d[[papel]]))
  rownames(d) <- NULL
  niveis_a <- levels(d$fator_a)
  niveis_b <- if (fatorial) levels(d$fator_b) else character()

  formula_txt <- switch(delineamento,
    fatorial = "resposta ~ fator_a * fator_b",
    fatorial_dbc = "resposta ~ bloco + fator_a * fator_b",
    dbc = "resposta ~ bloco + fator_a",
    dql = "resposta ~ linha + coluna + fator_a"
  )
  modelo <- stats::aov(stats::as.formula(formula_txt), data = d)

  # Tabela Tipo II. Com dados completos ela é idêntica à sequencial do aov().
  an <- as.data.frame(car::Anova(modelo, type = 2))
  termos <- trimws(rownames(an))
  residuo <- match("Residuals", termos)
  df_res <- an$Df[residuo]
  ss_res <- an$`Sum Sq`[residuo]
  qm_res <- ss_res / df_res
  ss_total <- sum((d$resposta - mean(d$resposta))^2)
  cv <- 100 * sqrt(qm_res) / mean(d$resposta)
  rotulo_termo <- function(termo) switch(termo,
    bloco = sprintf("Blocos (%s)", papeis$bloco),
    linha = sprintf("Linhas (%s)", papeis$linha),
    coluna = sprintf("Colunas (%s)", papeis$coluna),
    fator_a = if (fatorial) sprintf("Fator A (%s)", papeis$fator_a) else
      sprintf("Tratamentos (%s)", papeis$fator_a),
    fator_b = sprintf("Fator B (%s)", papeis$fator_b),
    `fator_a:fator_b` = sprintf("Interação %s × %s", papeis$fator_a, papeis$fator_b),
    Residuals = "Resíduos",
    termo
  )
  efeitos <- setdiff(termos, "Residuals")
  linhas_ef <- match(efeitos, termos)
  tabela <- data.frame(
    `Fonte de variação` = c(vapply(c(efeitos, "Residuals"), rotulo_termo, character(1)), "Total"),
    `Graus de liberdade` = as.integer(c(an$Df[linhas_ef], df_res, nrow(d) - 1L)),
    `Soma de quadrados` = c(an$`Sum Sq`[linhas_ef], ss_res, ss_total),
    `Quadrado médio` = c(an$`Sum Sq`[linhas_ef] / an$Df[linhas_ef], qm_res, NA_real_),
    `F` = c(an$`F value`[linhas_ef], NA_real_, NA_real_),
    `p-valor` = c(an$`Pr(>F)`[linhas_ef], NA_real_, NA_real_),
    check.names = FALSE, stringsAsFactors = FALSE
  )
  rownames(tabela) <- NULL
  pega <- function(termo, coluna) {
    i <- match(termo, termos)
    if (is.na(i)) NA_real_ else as.numeric(an[[coluna]][i])
  }

  ss_ef <- an$`Sum Sq`[linhas_ef]
  df_ef <- an$Df[linhas_ef]
  efeito <- data.frame(
    Efeito = vapply(efeitos, rotulo_termo, character(1)),
    `Eta² parcial` = ss_ef / (ss_ef + ss_res),
    `Ômega²` = (ss_ef - df_ef * qm_res) / (ss_total + qm_res),
    check.names = FALSE, stringsAsFactors = FALSE
  )
  rownames(efeito) <- NULL

  contagens <- if (fatorial) table(d$fator_a, d$fator_b) else NULL
  balanceado <- switch(delineamento,
    fatorial = length(unique(as.vector(contagens))) == 1L,
    fatorial_dbc = all(table(d$fator_a, d$fator_b, d$bloco) == 1L),
    dbc = all(table(d$fator_a, d$bloco) == 1L),
    dql = nlevels(d$fator_a) == nlevels(d$linha) && nlevels(d$fator_a) == nlevels(d$coluna) &&
      all(table(d$fator_a, d$linha) == 1L) && all(table(d$fator_a, d$coluna) == 1L)
  )
  # No DQL, várias observações na mesma célula (linha x coluna) quase sempre
  # são subamostras da parcela (os peixes de um tanque, as medidas de um
  # animal). Tratá-las como parcelas infla os graus de liberdade do resíduo:
  # o caminho é resumir cada célula numa base derivada. Vale só quando o
  # desenho é um quadrado (tantas linhas e colunas quanto tratamentos, um só
  # tratamento por célula); fora disso, o aviso é o de quadrado incompleto.
  # Guarda o maior número de observações numa célula (1 no quadrado comum).
  por_celula_dql <- if (identical(delineamento, "dql")) max(table(d$linha, d$coluna)) else NA_integer_
  celulas_repetidas <- isTRUE(por_celula_dql > 1L) &&
    nlevels(d$fator_a) == nlevels(d$linha) && nlevels(d$fator_a) == nlevels(d$coluna) &&
    all(tapply(as.character(d$fator_a), list(d$linha, d$coluna),
               function(x) length(unique(x))) == 1L, na.rm = TRUE)

  # ---- Médias, comparações e letras ----
  p_interacao <- if (fatorial) pega("fator_a:fator_b", "Pr(>F)") else NA_real_
  interacao_significativa <- fatorial && !is.na(p_interacao) && p_interacao < alfa
  celulas <- NULL
  celulas_grafico <- NULL
  medias <- NULL
  medias_tratamentos <- NULL
  comparacoes <- NULL
  console_comparacoes <- character()
  if (fatorial) {
    # Médias observadas por célula, com IC da própria célula (para os gráficos).
    celulas <- do.call(rbind, lapply(niveis_a, function(a) {
      do.call(rbind, lapply(niveis_b, function(b) {
        valores <- d$resposta[d$fator_a == a & d$fator_b == b]
        n <- length(valores)
        media <- mean(valores)
        margem <- if (n > 1L) stats::qt(1 - alfa / 2, df = n - 1L) * stats::sd(valores) / sqrt(n) else NA_real_
        data.frame(fator_a = a, fator_b = b, n = n, media = media,
                   desvio = if (n > 1L) stats::sd(valores) else NA_real_,
                   ic_inferior = media - margem, ic_superior = media + margem,
                   letras = "", stringsAsFactors = FALSE)
      }))
    }))
    rownames(celulas) <- NULL
    if (interacao_significativa) {
      a_em_b <- anova_exp_medias_tukey(modelo, "fator_a", por = "fator_b", conf = conf, alfa = alfa)
      b_em_a <- anova_exp_medias_tukey(modelo, "fator_b", por = "fator_a", conf = conf, alfa = alfa)
      minuscula <- stats::setNames(a_em_b$medias$letras,
                                   paste(a_em_b$medias$fator_a, a_em_b$medias$fator_b, sep = "\r"))
      maiuscula <- stats::setNames(toupper(b_em_a$medias$letras),
                                   paste(b_em_a$medias$fator_a, b_em_a$medias$fator_b, sep = "\r"))
      media_modelo <- stats::setNames(a_em_b$medias$media,
                                      paste(a_em_b$medias$fator_a, a_em_b$medias$fator_b, sep = "\r"))
      chave <- paste(celulas$fator_a, celulas$fator_b, sep = "\r")
      celulas$letras <- paste0(minuscula[chave], maiuscula[chave])
      # Tabela de dupla entrada: linhas = níveis de A, colunas = níveis de B.
      medias <- data.frame(nivel = niveis_a, stringsAsFactors = FALSE)
      for (b in niveis_b) {
        k <- paste(niveis_a, b, sep = "\r")
        medias[[paste(papeis$fator_b, "=", b)]] <-
          paste(anova2_rotulo_media(media_modelo[k]), paste0(minuscula[k], maiuscula[k]))
      }
      names(medias)[1] <- papeis$fator_a
      comparacoes <- rbind(
        anova_exp_tabela_pares(a_em_b, "fator_a", papeis$fator_a, por = "fator_b",
                               nome_por = papeis$fator_b, efeito = papeis$fator_a),
        anova_exp_tabela_pares(b_em_a, "fator_b", papeis$fator_b, por = "fator_a",
                               nome_por = papeis$fator_a, efeito = papeis$fator_b)
      )
      console_comparacoes <- c(
        sprintf("Desdobramento: %s dentro de cada nível de %s (Tukey)", papeis$fator_a, papeis$fator_b),
        utils::capture.output(print(a_em_b$contrastes)), "",
        sprintf("Desdobramento: %s dentro de cada nível de %s (Tukey)", papeis$fator_b, papeis$fator_a),
        utils::capture.output(print(b_em_a$contrastes)))
    } else {
      so_a <- anova_exp_medias_tukey(modelo, "fator_a", conf = conf, alfa = alfa)
      so_b <- anova_exp_medias_tukey(modelo, "fator_b", conf = conf, alfa = alfa)
      medias <- data.frame(
        Fator = c(rep(papeis$fator_a, nrow(so_a$medias)), rep(papeis$fator_b, nrow(so_b$medias))),
        `Nível` = c(as.character(so_a$medias$fator_a), as.character(so_b$medias$fator_b)),
        `Média` = c(so_a$medias$media, so_b$medias$media),
        `IC inferior` = c(so_a$medias$ic_inferior, so_b$medias$ic_inferior),
        `IC superior` = c(so_a$medias$ic_superior, so_b$medias$ic_superior),
        Letras = c(so_a$medias$letras, so_b$medias$letras),
        check.names = FALSE, stringsAsFactors = FALSE
      )
      comparacoes <- rbind(
        anova_exp_tabela_pares(so_a, "fator_a", papeis$fator_a, efeito = papeis$fator_a),
        anova_exp_tabela_pares(so_b, "fator_b", papeis$fator_b, efeito = papeis$fator_b)
      )
      console_comparacoes <- c(
        sprintf("Efeito principal de %s (Tukey, média sobre %s)", papeis$fator_a, papeis$fator_b),
        utils::capture.output(print(so_a$contrastes)), "",
        sprintf("Efeito principal de %s (Tukey, média sobre %s)", papeis$fator_b, papeis$fator_a),
        utils::capture.output(print(so_b$contrastes)))
    }
    celulas_grafico <- celulas
    celulas <- data.frame(
      a = celulas$fator_a, b = celulas$fator_b, n = celulas$n,
      `Média` = celulas$media, DP = celulas$desvio,
      `IC inferior` = celulas$ic_inferior, `IC superior` = celulas$ic_superior,
      check.names = FALSE, stringsAsFactors = FALSE
    )
    names(celulas)[1:2] <- c(papeis$fator_a, papeis$fator_b)
  } else {
    trat <- anova_exp_medias_tukey(modelo, "fator_a", conf = conf, alfa = alfa)
    n_trat <- table(d$fator_a)
    medias_tratamentos <- data.frame(
      nivel = as.character(trat$medias$fator_a),
      n = as.integer(n_trat[as.character(trat$medias$fator_a)]),
      media = trat$medias$media,
      ic_inferior = trat$medias$ic_inferior,
      ic_superior = trat$medias$ic_superior,
      letras = trat$medias$letras,
      stringsAsFactors = FALSE
    )
    celulas <- data.frame(
      nivel = medias_tratamentos$nivel, n = medias_tratamentos$n,
      `Média` = medias_tratamentos$media,
      DP = as.numeric(tapply(d$resposta, d$fator_a, stats::sd)[medias_tratamentos$nivel]),
      `IC inferior` = medias_tratamentos$ic_inferior,
      `IC superior` = medias_tratamentos$ic_superior,
      Letras = medias_tratamentos$letras,
      check.names = FALSE, stringsAsFactors = FALSE
    )
    names(celulas)[1] <- papeis$fator_a
    comparacoes <- anova_exp_tabela_pares(trat, "fator_a", papeis$fator_a)
    console_comparacoes <- c(
      sprintf("Tratamentos de %s (Tukey, descontado%s)", papeis$fator_a,
              if (identical(delineamento, "dql")) "s linhas e colunas" else " o bloco"),
      utils::capture.output(print(trat$contrastes)))
  }

  # ---- Pressupostos ----
  residuos <- stats::residuals(modelo)
  ajustados <- stats::fitted(modelo)
  shapiro <- if (length(residuos) >= 3L && length(residuos) <= 5000L && stats::sd(residuos) > 0)
    tryCatch(stats::shapiro.test(residuos), error = function(e) NULL) else NULL
  levene <- tryCatch(
    if (identical(delineamento, "fatorial"))
      car::leveneTest(d$resposta, interaction(d$fator_a, d$fator_b, drop = TRUE, sep = " × "),
                      center = stats::median)
    else if (identical(delineamento, "fatorial_dbc"))
      car::leveneTest(residuos, interaction(d$fator_a, d$fator_b, drop = TRUE, sep = " × "),
                      center = stats::median)
    else car::leveneTest(residuos, d$fator_a, center = stats::median),
    error = function(e) NULL)
  # Aditividade de Tukey (1 g.l.): o efeito do tratamento é o mesmo em todos
  # os blocos (ou linhas e colunas)? É o pressuposto que ocupa o lugar da
  # interação nos delineamentos sem repetição dentro do bloco.
  aditividade <- if (delineamento %in% c("dbc", "dql")) tryCatch({
    if (df_res < 2L) stop("poucos graus de liberdade")
    d2 <- d
    d2$.ajustado2 <- ajustados^2
    formula_aditiva <- stats::as.formula(paste(formula_txt, "+ .ajustado2"))
    cmp <- stats::anova(stats::lm(stats::as.formula(formula_txt), data = d2),
                        stats::lm(formula_aditiva, data = d2))
    c(f = cmp$F[2], p = cmp$`Pr(>F)`[2])
  }, error = function(e) c(f = NA_real_, p = NA_real_)) else NULL
  estat <- function(x, campo) if (is.null(x)) NA_real_ else
    suppressWarnings(unname(as.numeric(x[[campo]][[1]])))
  pressupostos <- data.frame(
    Pressuposto = c(
      "Normalidade dos resíduos (Shapiro-Wilk)",
      switch(delineamento,
        fatorial = "Homogeneidade das variâncias por célula (Levene)",
        fatorial_dbc = "Homogeneidade das variâncias por combinação (Levene nos resíduos)",
        "Homogeneidade das variâncias entre tratamentos (Levene nos resíduos)"),
      if (identical(delineamento, "dbc")) "Aditividade bloco + tratamento (Tukey, 1 g.l.)",
      if (identical(delineamento, "dql")) "Aditividade linha + coluna + tratamento (Tukey, 1 g.l.)"
    ),
    `Estatística` = c(estat(shapiro, "statistic"),
                      if (is.null(levene)) NA_real_ else estat(levene, "F value"),
                      if (!is.null(aditividade)) unname(aditividade[["f"]])),
    `p-valor` = c(estat(shapiro, "p.value"),
                  if (is.null(levene)) NA_real_ else estat(levene, "Pr(>F)"),
                  if (!is.null(aditividade)) unname(aditividade[["p"]])),
    check.names = FALSE, stringsAsFactors = FALSE
  )

  # ---- Narrativa ----
  leitura_p <- function(pv, feminino = FALSE) {
    fim <- if (feminino) "a" else "o"
    if (is.na(pv)) paste0("não estimad", fim) else
      if (pv < alfa) paste0("significativ", fim) else paste0("não significativ", fim)
  }
  f_txt <- function(termo) sprintf("F(%s; %s) = %s; %s", trilha_num(pega(termo, "Df"), 0L),
                                   trilha_num(df_res, 0L), trilha_num(pega(termo, "F value"), 2L),
                                   trilha_p(pega(termo, "Pr(>F)")))
  abertura <- switch(delineamento,
    fatorial = sprintf("A pergunta foi se '%s' varia conforme '%s' e '%s', num fatorial inteiramente casualizado. ",
                       papeis$resposta, papeis$fator_a, papeis$fator_b),
    fatorial_dbc = sprintf("A pergunta foi se '%s' varia conforme '%s' e '%s', num fatorial em blocos casualizados (blocos de '%s'). ",
                           papeis$resposta, papeis$fator_a, papeis$fator_b, papeis$bloco),
    dbc = sprintf("A pergunta foi se '%s' difere entre os tratamentos de '%s', controlando a variação entre os blocos de '%s' (delineamento em blocos casualizados, DBC). ",
                  papeis$resposta, papeis$fator_a, papeis$bloco),
    dql = sprintf("A pergunta foi se '%s' difere entre os tratamentos de '%s', controlando duas fontes de variação, as linhas de '%s' e as colunas de '%s' (quadrado latino, DQL). ",
                  papeis$resposta, papeis$fator_a, papeis$linha, papeis$coluna)
  )
  entrada <- paste0(
    sprintf("Entraram %d parcelas", nrow(d)),
    if (preparo$descartadas > 0L)
      sprintf("; %d linha(s) foram excluídas por dados faltantes. ", preparo$descartadas) else ". "
  )
  equilibrio <- switch(delineamento,
    fatorial = if (balanceado) "As células têm o mesmo número de repetições. " else
      sprintf("O delineamento é desequilibrado (repetições por célula: %s); por isso a tabela usa somas de quadrados do Tipo II, que não dependem da ordem dos fatores. ",
              paste(paste(celulas[[1]], celulas[[2]], sep = " × "), celulas$n, sep = " = ", collapse = "; ")),
    fatorial_dbc = if (balanceado) sprintf("Cada combinação aparece uma vez em cada um dos %d blocos. ", nlevels(d$bloco)) else
      "Atenção: os blocos não estão completos (há combinação sem parcela ou repetida no bloco); as médias são ajustadas pelo modelo. ",
    dbc = if (balanceado) "Cada tratamento aparece uma vez em cada bloco. " else
      "Atenção: os blocos não estão completos (há tratamento sem parcela ou repetido no bloco); as médias são ajustadas pelo modelo. ",
    dql = if (balanceado) sprintf("O quadrado é completo: cada um dos %d tratamentos aparece uma vez em cada linha e em cada coluna. ", nlevels(d$fator_a)) else
      if (celulas_repetidas) sprintf(paste(
        "Atenção: há até %d observações em cada célula do quadrado (linha × coluna), e o DQL usa uma parcela por célula.",
        "Se elas são subamostras da mesma parcela, os graus de liberdade do resíduo estão inflados e os p-valores, pequenos demais;",
        "resuma cada célula pela média numa base derivada (Agrupar e sumarizar por linha, coluna e tratamento) e rode o DQL nela. "),
        por_celula_dql) else
      "Atenção: o quadrado não é completo (algum tratamento falta ou se repete numa linha ou coluna); as médias são ajustadas pelo modelo. "
  )
  resultado_txt <- if (fatorial) {
    paste0(
      sprintf("A interação %s × %s foi %s (%s). ", papeis$fator_a, papeis$fator_b,
              leitura_p(p_interacao, feminino = TRUE), f_txt("fator_a:fator_b")),
      if (interacao_significativa) paste0(
        sprintf("Como o efeito de '%s' depende de '%s', os efeitos principais não se leem sozinhos: a tabela de médias faz o desdobramento. ",
                papeis$fator_a, papeis$fator_b),
        sprintf("Nela, letras minúsculas iguais na mesma coluna indicam níveis de '%s' sem diferença dentro daquele nível de '%s', e maiúsculas iguais na mesma linha indicam níveis de '%s' sem diferença dentro daquele nível de '%s' (Tukey, %s = %s). ",
                papeis$fator_a, papeis$fator_b, papeis$fator_b, papeis$fator_a, "α", trilha_num(alfa, 2L))
      ) else paste0(
        sprintf("Sem interação, cada fator se lê pela média sobre o outro: o efeito de '%s' foi %s (%s) e o de '%s' foi %s (%s). ",
                papeis$fator_a, leitura_p(pega("fator_a", "Pr(>F)")), f_txt("fator_a"),
                papeis$fator_b, leitura_p(pega("fator_b", "Pr(>F)")), f_txt("fator_b")),
        "Na tabela de médias, letras iguais dentro do mesmo fator indicam níveis sem diferença (Tukey). "
      ),
      if (identical(delineamento, "fatorial_dbc"))
        sprintf("A diferença entre blocos foi %s (%s). ", leitura_p(pega("bloco", "Pr(>F)"), feminino = TRUE), f_txt("bloco"))
    )
  } else {
    paste0(
      sprintf("O efeito dos tratamentos foi %s (%s). ", leitura_p(pega("fator_a", "Pr(>F)")), f_txt("fator_a")),
      if (identical(delineamento, "dbc")) {
        p_bloco <- pega("bloco", "Pr(>F)")
        sprintf("A diferença entre blocos %s (%s), %s. ",
                if (is.na(p_bloco)) "não foi estimada" else if (p_bloco < alfa) "foi significativa" else "não foi significativa",
                f_txt("bloco"),
                if (!is.na(p_bloco) && p_bloco < alfa) "o que mostra que o bloqueio valeu a pena" else
                  "o que sugere que o bloqueio foi pouco útil neste ensaio")
      } else {
        sprintf("O efeito das linhas foi %s (%s), e o das colunas, %s (%s). ",
                leitura_p(pega("linha", "Pr(>F)")), f_txt("linha"),
                leitura_p(pega("coluna", "Pr(>F)")), f_txt("coluna"))
      },
      "Letras iguais na tabela de médias indicam tratamentos sem diferença (Tukey). "
    )
  }
  fecho <- switch(delineamento,
    dbc = "No DBC não se testa interação: o modelo supõe que o efeito do tratamento é o mesmo em todos os blocos (aditividade).",
    dql = "O quadrado latino supõe aditividade: o efeito do tratamento não muda de uma linha ou coluna para outra.",
    "Confira os pressupostos e o gráfico de perfis antes de concluir."
  )
  narrativa <- paste0(abertura, entrada, equilibrio, resultado_txt,
                      sprintf("O coeficiente de variação do experimento foi de %s%%. ", trilha_num(cv, 1L)),
                      fecho)

  console <- c(
    sprintf("Modelo: %s", formula_txt),
    utils::capture.output(print(car::Anova(modelo, type = 2))),
    sprintf("CV (%%) = %s", trilha_num(cv, 2L)), "",
    console_comparacoes, "",
    if (is.null(shapiro)) "Shapiro-Wilk não calculado." else utils::capture.output(print(shapiro)), "",
    if (is.null(levene)) "Levene não calculado." else utils::capture.output(print(levene))
  )

  diagnosticos <- data.frame(
    Indicador = c("Delineamento", "Parcelas analisadas", "Casos excluídos", "CV (%)",
                  if (fatorial) "Interação significativa",
                  switch(delineamento, fatorial = "Células equilibradas",
                         dql = "Quadrado completo", "Blocos completos")),
    Valor = c(unname(anova_exp_delineamentos[[delineamento]]), nrow(d), preparo$descartadas,
              trilha_num(cv, 2L),
              if (fatorial) if (interacao_significativa) "sim" else "não",
              if (balanceado) "sim" else "não"),
    check.names = FALSE, stringsAsFactors = FALSE
  )

  r <- list(
    delineamento = delineamento, formula = formula_txt,
    resposta = papeis$resposta, dep_var = papeis$resposta,
    fator_a = papeis$fator_a, fator_b = papeis$fator_b, bloco = papeis$bloco,
    linha = papeis$linha, coluna = papeis$coluna,
    dados = d, n = nrow(d), excluidos = preparo$descartadas,
    nivel_confianca = conf, alfa = alfa,
    niveis_a = niveis_a, niveis_b = niveis_b,
    modelo = modelo, objeto = modelo,
    narrativa = narrativa, tabela = tabela, cv = cv, efeito = efeito,
    celulas = celulas, celulas_grafico = celulas_grafico,
    medias = medias, medias_tratamentos = medias_tratamentos,
    comparacoes = comparacoes, interacao_significativa = interacao_significativa,
    pressupostos = pressupostos, diagnosticos = diagnosticos,
    residuos = residuos, ajustados = ajustados,
    delineamento_balanceado = balanceado,
    dql_por_celula = if (celulas_repetidas) por_celula_dql else NA_integer_,
    tamanhos_celula = if (fatorial) stats::setNames(as.vector(t(contagens)),
      as.vector(outer(niveis_b, niveis_a, function(b, a) paste(a, b, sep = " × ")))) else NULL,
    df_a = pega("fator_a", "Df"), df_b = pega(if (fatorial) "fator_b" else "bloco", "Df"),
    df_interacao = if (fatorial) pega("fator_a:fator_b", "Df") else NA_real_,
    f_a = pega("fator_a", "F value"), f_b = pega(if (fatorial) "fator_b" else "bloco", "F value"),
    f_interacao = if (fatorial) pega("fator_a:fator_b", "F value") else NA_real_,
    p_a = pega("fator_a", "Pr(>F)"), p_b = pega(if (fatorial) "fator_b" else "bloco", "Pr(>F)"),
    p_interacao = p_interacao,
    console = console
  )
  graficos <- trilha_anova_experimento_graficos(
    r, titulo = p$titulo_grafico, rotulo_x = p$rotulo_x, rotulo_y = p$rotulo_y,
    tema = anova_exp_texto(p$tema, "minimal"))
  r$grafico <- graficos$grafico
  r$grafico_combinacoes <- graficos$grafico_combinacoes
  r$grafico_residuos <- anova_exp_grafico_diagnostico(r, "residuos")
  r$grafico_qq <- anova_exp_grafico_diagnostico(r, "qq")
  r
}

#' ANOVA de dois fatores (fatorial, DBC, quadrado latino)
#'
#' Nome antigo e estável de [trilha_anova_experimento()], que é a função que
#' as execuções registradas como `"anova_dois_fatores"` chamam no replay.
#'
#' @inheritParams trilha_anova_experimento
#' @return O mesmo de [trilha_anova_experimento()].
#' @export
trilha_anova_dois_fatores <- function(dados, p) {
  trilha_anova_experimento(dados, p)
}

#' ANOVA em blocos casualizados (DBC)
#'
#' Atalho de [trilha_anova_experimento()] com `delineamento = "dbc"`: o
#' tratamento em `fator_a` e o bloco em `bloco` (ou em `fator_b`).
#'
#' @inheritParams trilha_anova_experimento
#' @return O mesmo de [trilha_anova_experimento()].
#' @export
trilha_anova_dbc <- function(dados, p) {
  p$delineamento <- "dbc"
  trilha_anova_experimento(dados, p)
}
