# =============================================================================

utils::globalVariables(c(
  ".data", "Coluna", "Frequ\u00eancia", "Linha", "ic_inferior",
  "ic_superior", "id", "media", "momento", "valor", "fator_a", "fator_b",
  "letras", "resposta"
))
# Funcoes de analise da Trilha
# -----------------------------------------------------------------------------
# Estas sao as funcoes que o ALUNO usa. Elas aparecem nos scripts do Projeto R
# exportado e tem ajuda em portugues: digite ?trilha_anova, por exemplo.
#
# Nao confundir com as funcoes de inst/app/templates/, que sao internas da
# interface: aquelas a IDE chama, estas a pessoa chama.
#
# Convencao dos nomes:
#   catalyser_<analise>()  executa uma analise e devolve todos os componentes
#   trilha_executar()   escolhe a analise certa a partir da configuracao
#   as demais sao apoio: preparo, conferencia e apresentacao
# =============================================================================

# Funções canônicas do Projeto R integrado da Trilha
# -----------------------------------------------------------------------------
# Este arquivo é copiado para o projeto exportado. Cada script de execução
# chama trilha_executar() com a configuração registrada na IDE e a base
# correspondente. A camada de apresentação é deliberadamente separada.

trilha_ou <- function(x, padrao) {
  if (is.null(x) || !length(x)) padrao else x
}

trilha_num <- function(x, digitos = 3L) {
  if (!length(x) || is.na(x[[1]])) return("NA")
  formatC(as.numeric(x[[1]]), digits = digitos, format = "f", decimal.mark = ",")
}

trilha_p <- function(x) {
  if (!length(x) || is.na(x[[1]])) return("p não disponível")
  if (x[[1]] < 0.001) "p < 0,001" else paste0("p = ", trilha_num(x[[1]], 3L))
}

trilha_colunas <- function(dados, colunas) {
  ausentes <- setdiff(unique(colunas), names(dados))
  if (length(ausentes)) {
    stop(
      sprintf("A base não contém a(s) coluna(s): %s.", paste(ausentes, collapse = ", ")),
      call. = FALSE
    )
  }
  invisible(TRUE)
}

trilha_formula <- function(resposta, preditor) {
  stats::reformulate(preditor, response = resposta)
}

#' Letras de diferenca a partir das comparacoes de Tukey
#'
#' Traduz uma tabela de comparacoes par a par nas letrinhas que aparecem sobre as
#' barras: **grupos que compartilham ao menos uma letra nao apresentaram
#' evidencia de diferenca entre si**. A letra "a" fica com o grupo de maior media.
#'
#' E a convencao usada em artigos de pesca e agronomia. O algoritmo e o classico
#' "inserir e absorver": comeca com todos os grupos numa letra so e, a cada par
#' com evidencia de diferenca, quebra as letras que contem os dois.
#'
#' @param pares Matriz 2 x n com os nomes dos dois grupos de cada comparacao.
#' @param p_ajustado Vetor de p ajustados, na mesma ordem das colunas de `pares`.
#' @param medias Vetor **nomeado** com a media de cada grupo.
#' @param alfa Limiar de decisao (padrao 0,05).
#' @return Vetor de caracteres nomeado por grupo.
#' @examples
#' medias <- c(alto = 30, medio = 20, baixo = 10)
#' pares <- matrix(
#'   c("medio", "alto", "baixo", "alto", "baixo", "medio"),
#'   nrow = 2
#' )
#' # Apenas os extremos diferem entre si:
#' trilha_letras_tukey(pares, c(0.9, 0.001, 0.9), medias)
#' @export
trilha_letras_tukey <- function(pares, p_ajustado, medias, alfa = 0.05) {
  grupos <- names(medias)
  if (!length(grupos)) return(character())
  if (length(grupos) == 1L) return(stats::setNames("a", grupos))

  colunas <- list(grupos)
  for (k in which(!is.na(p_ajustado) & p_ajustado < alfa)) {
    a <- pares[1, k]
    b <- pares[2, k]
    if (!(a %in% grupos) || !(b %in% grupos)) next
    novas <- list()
    for (col in colunas) {
      if (a %in% col && b %in% col) {
        novas[[length(novas) + 1L]] <- setdiff(col, a)
        novas[[length(novas) + 1L]] <- setdiff(col, b)
      } else {
        novas[[length(novas) + 1L]] <- col
      }
    }
    novas <- unique(lapply(Filter(function(x) length(x) > 0L, novas), sort))
    manter <- rep(TRUE, length(novas))
    for (i in seq_along(novas)) {
      for (j in seq_along(novas)) {
        if (i != j && manter[i] && manter[j] &&
            length(novas[[i]]) < length(novas[[j]]) &&
            all(novas[[i]] %in% novas[[j]])) {
          manter[i] <- FALSE
        }
      }
    }
    colunas <- novas[manter]
  }

  chave <- vapply(colunas, function(col) max(medias[col], na.rm = TRUE), numeric(1))
  colunas <- colunas[order(chave, decreasing = TRUE)]
  alfabeto <- if (length(colunas) <= length(letters)) letters else
    c(letters, paste0(rep(letters, each = length(letters)), letters))

  saida <- stats::setNames(rep("", length(grupos)), grupos)
  for (k in seq_along(colunas)) {
    for (g in colunas[[k]]) saida[[g]] <- paste0(saida[[g]], alfabeto[k])
  }
  saida
}

#' Valor mais frequente de um vetor
#'
#' O R tem `mean()` e `median()`, mas nao tem moda. Esta funcao preenche a lacuna
#' e e usada quando a trilha de preparo imputa um dado faltante pela moda.
#'
#' @param x Um vetor de qualquer tipo.
#' @return O valor mais frequente, ignorando os ausentes.
#' @examples
#' trilha_moda(c("norte", "sul", "norte", NA))
#' @export
trilha_moda <- function(x) {
  valores <- x[!is.na(x)]
  if (!length(valores)) return(NA)
  nomes <- names(sort(table(valores), decreasing = TRUE))
  utils::type.convert(nomes[[1]], as.is = TRUE)
}

#' Conferir uma base reconstruida contra a fotografia exportada
#'
#' O chunk `tratar` do `relatorio.qmd` exportado reconstroi a base a partir da
#' planilha bruta. A Trilha tambem exportou uma fotografia do que estava na tela. Esta
#' funcao compara as duas e diz, em portugues, se o projeto reproduz o que voce
#' viu.
#'
#' A comparacao e tolerante ao que a ida e volta pelo Excel muda sem alterar o
#' significado (um inteiro que volta como decimal, por exemplo) e intolerante ao
#' que importa: numero de linhas, nomes de colunas e valores.
#'
#' @param reconstruida A base que o script acabou de montar.
#' @param caminho_fotografia Caminho do `.rds` exportado pela Trilha.
#' @param rotulo Nome que aparece nas mensagens.
#' @return `TRUE` quando as bases sao equivalentes, `FALSE` caso contrario
#'   (invisivel nos dois casos). Nunca interrompe o relatorio.
#' @export
trilha_conferir_base <- function(reconstruida, caminho_fotografia,
                                    rotulo = "base compartilhada") {
  if (!file.exists(caminho_fotografia)) {
    cat(sprintf("[%s] Fotografia ausente em '%s'; conferência não realizada.\n",
                rotulo, caminho_fotografia))
    return(invisible(FALSE))
  }
  fotografia <- as.data.frame(readRDS(caminho_fotografia))
  reconstruida <- as.data.frame(reconstruida)

  divergencias <- character()
  if (!identical(nrow(reconstruida), nrow(fotografia))) {
    divergencias <- c(divergencias, sprintf(
      "número de linhas (reconstruída: %d; fotografia: %d)",
      nrow(reconstruida), nrow(fotografia)
    ))
  }
  faltando <- setdiff(names(fotografia), names(reconstruida))
  sobrando <- setdiff(names(reconstruida), names(fotografia))
  if (length(faltando))
    divergencias <- c(divergencias, paste("colunas ausentes:", paste(faltando, collapse = ", ")))
  if (length(sobrando))
    divergencias <- c(divergencias, paste("colunas a mais:", paste(sobrando, collapse = ", ")))

  comuns <- intersect(names(fotografia), names(reconstruida))
  if (identical(nrow(reconstruida), nrow(fotografia))) {
    for (coluna in comuns) {
      a <- reconstruida[[coluna]]
      b <- fotografia[[coluna]]
      igual <- if (is.numeric(a) && is.numeric(b)) {
        isTRUE(all.equal(as.numeric(a), as.numeric(b), tolerance = 1e-8))
      } else {
        isTRUE(all.equal(as.character(a), as.character(b)))
      }
      if (!igual) divergencias <- c(divergencias, sprintf("valores da coluna '%s'", coluna))
    }
  }

  if (!length(divergencias)) {
    cat(sprintf(
      "[%s] Reconstruída a partir da planilha e idêntica à fotografia: %d linhas e %d colunas.\n",
      rotulo, nrow(reconstruida), ncol(reconstruida)
    ))
    return(invisible(TRUE))
  }
  cat(sprintf("[%s] ATENÇÃO — a reconstrução divergiu da fotografia em: %s.\n",
              rotulo, paste(divergencias, collapse = "; ")))
  cat(sprintf("[%s] Use a fotografia ('%s') como referência e reveja o preparo.\n",
              rotulo, caminho_fotografia))
  invisible(FALSE)
}

# Toda exclusão de dado faltante é explícita e contada. As análises que dependem
# de casos completos usam este helper para nunca descartar linha em silêncio.
#' Manter apenas os casos completos, contando o que saiu
#'
#' Remove as linhas que tem dado faltante em qualquer uma das colunas indicadas e
#' devolve, junto, quantas ficaram e quantas sairam. E o habito que a Trilha
#' adota em todas as analises: **nenhuma linha e descartada em silencio**.
#'
#' @param dados Um data.frame.
#' @param colunas Nomes das colunas que precisam estar preenchidas.
#' @return Lista com `dados` (o subconjunto completo), `n` e `descartadas`.
#' @examples
#' dados <- data.frame(x = c(1, 2, NA, 4), y = c("a", "b", "c", NA))
#' preparo <- trilha_completos(dados, c("x", "y"))
#' preparo$n
#' preparo$descartadas
#' @export
trilha_completos <- function(dados, colunas) {
  colunas <- unique(as.character(colunas))
  trilha_colunas(dados, colunas)
  mantidas <- stats::complete.cases(dados[colunas])
  list(
    dados = dados[mantidas, , drop = FALSE],
    n = sum(mantidas),
    descartadas = sum(!mantidas)
  )
}

#' Formatar uma tabela no tema visual da Trilha
#'
#' Aplica a identidade Ocean Gradient a um data.frame: cabecalho azul-marinho
#' com letras brancas, sem grade interna, primeira coluna a esquerda. E o mesmo
#' tema de `flextable_ocean()`, no EAPACaderno, para que a tabela
#' saia igual no livro, no caderno do pesquisador e no Word exportado pela IDE.
#'
#' A fonte e Times New Roman porque e a fonte do modelo de pagina do Word
#' (`custom-reference.docx`): assim a tabela nao destoa do corpo do texto.
#'
#' @param x Um data.frame ou matriz.
#' @return Um objeto `flextable`, ou uma tabela `knitr::kable` se o pacote
#'   flextable nao estiver instalado.
#' @export
trilha_tabela_ocean <- function(x) {
  x <- as.data.frame(x, check.names = FALSE)
  if (!requireNamespace("flextable", quietly = TRUE)) {
    return(knitr::kable(x, digits = 3))
  }
  ft <- flextable::flextable(x)
  ft <- flextable::theme_booktabs(ft)                          # linha so em cima e embaixo
  ft <- flextable::bg(ft, bg = "#0F3B5F", part = "header")     # cabecalho azul-marinho (NAVY)
  ft <- flextable::color(ft, color = "white", part = "header")
  ft <- flextable::bold(ft, bold = TRUE, part = "header")
  ft <- flextable::font(ft, fontname = "Times New Roman", part = "all")
  ft <- flextable::fontsize(ft, size = 10, part = "all")
  ft <- flextable::align(ft, align = "center", part = "all")   # tudo centralizado ...
  ft <- flextable::align(ft, j = 1, align = "left", part = "all")  # ... menos a primeira coluna
  ft <- flextable::padding(ft, padding = 4, part = "all")
  flextable::autofit(ft)
}

#' Exibir um componente de resultado no formato certo
#'
#' Cada componente de uma analise pede uma forma de exibicao: tabela vira
#' flextable, grafico e impresso, texto e escrito. Esta funcao olha o que
#' recebeu e escolhe sozinha.
#'
#' @param x Um componente devolvido por [trilha_executar()].
#' @return O proprio objeto, de forma invisivel, depois de exibi-lo.
#' @export
trilha_mostrar <- function(x) {
  if (is.null(x)) {
    cat("*Componente não produzido por esta execução.*\n")
    return(invisible(NULL))
  }
  if (is.data.frame(x) || is.matrix(x) || is.table(x)) {
    return(trilha_tabela_ocean(as.data.frame(x, check.names = FALSE)))
  }
  if (inherits(x, "ggplot")) {
    print(x)
    return(invisible(x))
  }
  if (is.function(x)) {
    x()
    return(invisible(NULL))
  }
  if (is.character(x)) {
    cat(paste(x, collapse = "\n"), "\n")
    return(invisible(x))
  }
  print(x)
  invisible(x)
}

#' Estatistica descritiva de uma ou mais variaveis
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis` (nomes das colunas) e `medida` (`"media"`,
#'   `"mediana"` ou `"frequencias"`), com `grupos` (ate dois),
#'   `amplitude_classe`, `acumulada`, `rotulos` e `casas` opcionais. Sem
#'   `medida`, vale o formato antigo: `grupo` e `metricas` (quais colunas
#'   exibir).
#' @return Lista com `narrativa`, `tabela`, `console` e, com `medida`, `grafico`.
#' @export
trilha_resumo_descritivo <- function(dados, p) {
  if (length(p$medida)) return(trilha_descritiva_medida(dados, p))
  variaveis <- unique(as.character(p$variaveis))
  grupo <- trilha_ou(p$grupo, "none")
  trilha_colunas(dados, c(variaveis, if (!identical(grupo, "none")) grupo))

  uma_linha <- function(x, variavel, grupo_valor = NULL) {
    x_num <- suppressWarnings(as.numeric(x))
    data.frame(
      Variável = variavel,
      Grupo = if (is.null(grupo_valor)) "Todos" else as.character(grupo_valor),
      N = sum(!is.na(x_num)),
      Ausentes = sum(is.na(x_num)),
      Média = mean(x_num, na.rm = TRUE),
      Mediana = stats::median(x_num, na.rm = TRUE),
      `Desvio-padrão` = stats::sd(x_num, na.rm = TRUE),
      Variância = stats::var(x_num, na.rm = TRUE),
      Mínimo = min(x_num, na.rm = TRUE),
      Máximo = max(x_num, na.rm = TRUE),
      Q1 = unname(stats::quantile(x_num, 0.25, na.rm = TRUE)),
      Q3 = unname(stats::quantile(x_num, 0.75, na.rm = TRUE)),
      check.names = FALSE
    )
  }

  linhas <- list()
  for (variavel in variaveis) {
    if (identical(grupo, "none")) {
      linhas[[length(linhas) + 1L]] <- uma_linha(dados[[variavel]], variavel)
    } else {
      indices <- split(seq_len(nrow(dados)), as.character(dados[[grupo]]), drop = TRUE)
      for (nivel in names(indices)) {
        linhas[[length(linhas) + 1L]] <- uma_linha(
          dados[[variavel]][indices[[nivel]]], variavel, nivel
        )
      }
    }
  }
  tabela <- do.call(rbind, linhas)
  metricas <- p$metricas
  manter <- c("Variável", "Grupo")
  if (is.null(metricas) || isTRUE(metricas$n)) manter <- c(manter, "N")
  if (is.null(metricas) || isTRUE(metricas$nas)) manter <- c(manter, "Ausentes")
  if (is.null(metricas) || isTRUE(metricas$media)) manter <- c(manter, "Média")
  if (is.null(metricas) || isTRUE(metricas$mediana)) manter <- c(manter, "Mediana")
  if (is.null(metricas) || isTRUE(metricas$desvio_padrao)) manter <- c(manter, "Desvio-padrão")
  if (is.null(metricas) || isTRUE(metricas$variancia)) manter <- c(manter, "Variância")
  if (is.null(metricas) || isTRUE(metricas$minimo_maximo)) manter <- c(manter, "Mínimo", "Máximo")
  if (is.null(metricas) || isTRUE(metricas$quartis)) manter <- c(manter, "Q1", "Q3")
  tabela <- tabela[intersect(unique(manter), names(tabela))]

  list(
    narrativa = sprintf(
      "Foram resumidas %d variável(is) em %d linha(s) de resultado.",
      length(variaveis), nrow(tabela)
    ),
    tabela = tabela,
    console = utils::capture.output(print(tabela))
  )
}

# A descrição registrada pela tela "Descritiva e frequências", em R comum:
# uma linha por variável e grupo, nas medidas, ou por categoria, nas
# frequências. Os números são os de clara::descrever_variaveis().
trilha_descritiva_medida <- function(dados, p) {
  variaveis <- as.character(unlist(p$variaveis))
  grupos <- as.character(unlist(p$grupos))
  trilha_colunas(dados, c(variaveis, grupos))
  casas <- as.integer(trilha_ou(p$casas, 2L))
  amplitude <- suppressWarnings(as.numeric(trilha_ou(p$amplitude_classe, NA)))
  rotulo <- function(coluna) {
    x <- trimws(as.character(trilha_ou(as.list(p$rotulos)[[coluna]], "")))
    if (nzchar(x)) x else coluna
  }
  escrever <- function(x, casas) formatC(x, format = "f", digits = casas, decimal.mark = ",")

  # As linhas com o grupo informado, uma parte por grupo, na ordem dos níveis.
  d <- as.data.frame(dados)
  if (length(grupos)) d <- d[stats::complete.cases(d[grupos]), , drop = FALSE]
  if (!nrow(d)) stop("Nenhuma linha tem o grupo informado.", call. = FALSE)
  chave <- if (length(grupos)) interaction(lapply(d[grupos], function(x) droplevels(as.factor(x))),
                                           sep = ", ", lex.order = TRUE, drop = TRUE) else
    factor(rep("Todos", nrow(d)))
  nome_grupo <- if (length(grupos)) paste(vapply(grupos, rotulo, ""), collapse = ", ") else "Grupo"

  linhas <- list()
  figura <- list()
  for (variavel in variaveis) {
    x <- d[[variavel]]
    if (identical(p$medida, "frequencias")) {
      if (is.finite(amplitude)) {
        posicao <- floor(round(x / amplitude, 8))
        posicoes <- seq(min(posicao, na.rm = TRUE), max(posicao, na.rm = TRUE))
        numero <- function(v) format(round(v, 8), decimal.mark = ",", scientific = FALSE, trim = TRUE)
        x <- factor(posicao, levels = posicoes,
                    labels = paste(vapply(posicoes * amplitude, numero, ""), "a",
                                   vapply((posicoes + 1) * amplitude, numero, "")))
      } else x <- droplevels(as.factor(x))
      contagens <- table(x, chave)
      for (g in levels(chave)) {
        n <- as.vector(contagens[, g])
        porcentagem <- 100 * n / sum(n)
        linha <- data.frame(Variável = rotulo(variavel), Grupo = g, Categoria = levels(x), n = n,
                            `%` = escrever(porcentagem, 1), check.names = FALSE)
        if (isTRUE(p$acumulada) && !length(grupos)) {
          linha[["n acumulado"]] <- cumsum(n)
          linha[["% acumulada"]] <- escrever(100 * cumsum(n) / sum(n), 1)
        }
        linhas[[length(linhas) + 1L]] <- linha
        figura[[length(figura) + 1L]] <- data.frame(
          variavel = rotulo(variavel), grupo = g, categoria = levels(x), valor = porcentagem)
      }
    } else {
      if (!is.numeric(x)) stop("A média e a mediana pedem variáveis numéricas.", call. = FALSE)
      for (g in levels(chave)) {
        v <- x[chave == g]
        presentes <- v[!is.na(v)]
        quartis <- stats::quantile(presentes, c(0.25, 0.75), names = FALSE)
        media <- mean(presentes); dp <- stats::sd(presentes)
        faixa <- function(a, b) paste(escrever(a, casas), "a", escrever(b, casas))
        linhas[[length(linhas) + 1L]] <- data.frame(
          Variável = rotulo(variavel), Grupo = g, n = length(presentes), Faltantes = sum(is.na(v)),
          if (identical(p$medida, "mediana")) data.frame(
            Mediana = escrever(stats::median(presentes), casas), `Q1 a Q3` = faixa(quartis[1], quartis[2]),
            check.names = FALSE) else data.frame(
            `Média ± DP` = paste(escrever(media, casas), "±", escrever(dp, casas)),
            `CV (%)` = if (all(presentes >= 0) && media > 0) escrever(100 * dp / media, 1) else "",
            check.names = FALSE),
          `Mínimo a máximo` = faixa(min(presentes), max(presentes)), check.names = FALSE)
        if (length(presentes)) figura[[length(figura) + 1L]] <- data.frame(
          variavel = rotulo(variavel), grupo = g, valor = presentes)
      }
    }
  }
  tabela <- do.call(rbind, linhas)
  if (length(grupos)) names(tabela)[2] <- nome_grupo else tabela$Grupo <- NULL

  figura <- do.call(rbind, figura)
  figura$grupo <- factor(figura$grupo, levels = levels(chave))
  figura$variavel <- factor(figura$variavel, levels = unique(figura$variavel))
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    grafico <- if (identical(p$medida, "frequencias")) {
      figura$categoria <- factor(figura$categoria, levels = unique(figura$categoria))
      ggplot2::ggplot(figura, ggplot2::aes(x = .data$categoria, y = .data$valor)) +
        ggplot2::geom_col(fill = "#2E7D8F") +
        ggplot2::labs(x = if (length(variaveis) == 1L) rotulo(variaveis), y = "Porcentagem (%)") +
        (if (length(grupos) || length(variaveis) > 1L)
          ggplot2::facet_wrap(if (length(grupos)) c("variavel", "grupo") else "variavel", scales = "free_x"))
    } else {
      ggplot2::ggplot(figura, ggplot2::aes(x = .data$grupo, y = .data$valor)) +
        ggplot2::geom_boxplot(fill = "#62B6B7", colour = "#0F3B5F", width = 0.5) +
        ggplot2::labs(x = if (length(grupos)) nome_grupo, y = if (length(variaveis) == 1L) rotulo(variaveis)) +
        (if (length(variaveis) > 1L) ggplot2::facet_wrap("variavel", scales = "free_y"))
    }
    grafico <- grafico + ggplot2::theme_classic(base_size = 12)
  }
  fora <- nrow(dados) - nrow(d)
  list(
    narrativa = paste0(
      "Foram descritas ", nrow(d), " observações",
      if (length(grupos)) paste0(", por ", nome_grupo),
      if (fora > 0) paste0("; ", fora, " ficaram de fora por falta do grupo"),
      ". O resumo descreve a amostra e não testa diferenças."),
    tabela = tabela, grafico = grafico,
    console = utils::capture.output(print(tabela, row.names = FALSE))
  )
}

#' Regressao linear ou logistica
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `preditor` e, opcionalmente, `grupo` e
#'   `regressao_por_grupo`.
#' @param logistica `TRUE` para regressao logistica binaria.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `pressupostos`,
#'   `diagnosticos`, `console` e `objeto`.
#' @export
trilha_regressao <- function(dados, p, logistica = FALSE) {
  resposta <- p$resposta
  preditor <- p$preditor
  grupo <- trilha_ou(p$grupo, "none")
  por_grupo <- isTRUE(p$regressao_por_grupo) && !identical(grupo, "none")
  colunas <- c(resposta, preditor, if (por_grupo) grupo)
  trilha_colunas(dados, colunas)
  d <- dados[stats::complete.cases(dados[colunas]), , drop = FALSE]
  if (nrow(d) < 3L) stop("A regressão precisa de pelo menos três observações completas.", call. = FALSE)

  if (logistica) {
    y <- d[[resposta]]
    # O evento escolhido na tela (a categoria que vale 1), quando registrado.
    evento <- p$evento
    if (length(evento) == 1L && !is.na(evento) && nzchar(as.character(evento))) {
      if (length(unique(as.character(y[!is.na(y)]))) != 2L)
        stop("A resposta logística precisa ter exatamente dois níveis.", call. = FALSE)
      if (!is.element(as.character(evento), as.character(y)))
        stop("O evento '", evento, "' não é uma categoria da resposta.", call. = FALSE)
      y <- as.integer(as.character(y) == as.character(evento))
    }
    if (is.logical(y)) y <- as.integer(y)
    if (is.factor(y) || is.character(y)) {
      niveis <- unique(as.character(y[!is.na(y)]))
      if (length(niveis) != 2L) stop("A resposta logística precisa ter exatamente dois níveis.", call. = FALSE)
      y <- as.integer(factor(y, levels = niveis)) - 1L
    }
    if (!all(y %in% c(0, 1))) stop("A resposta logística deve estar codificada em 0/1.", call. = FALSE)
    d[[resposta]] <- y
  }

  ajustar <- function(df) {
    if (logistica) {
      stats::glm(trilha_formula(resposta, preditor), data = df, family = stats::binomial())
    } else {
      stats::lm(trilha_formula(resposta, preditor), data = df)
    }
  }
  tabela_coeficientes <- function(ajuste, nome_grupo = NULL) {
    tabela <- as.data.frame(summary(ajuste)$coefficients, check.names = FALSE)
    tabela$Termo <- rownames(tabela)
    rownames(tabela) <- NULL
    tabela <- tabela[c("Termo", setdiff(names(tabela), "Termo"))]
    if (!is.null(nome_grupo)) tabela <- cbind(Grupo = nome_grupo, tabela)
    tabela
  }

  if (por_grupo) {
    partes <- split(d, as.character(d[[grupo]]), drop = TRUE)
    insuficientes <- names(Filter(function(x) {
      nrow(x) < 3L || (logistica && length(unique(x[[resposta]])) < 2L)
    }, partes))
    if (length(insuficientes)) {
      stop(
        sprintf("Os grupos sem dados suficientes para a regressão são: %s.", paste(insuficientes, collapse = ", ")),
        call. = FALSE
      )
    }
    ajustes <- lapply(partes, ajustar)
    coeficientes <- do.call(rbind, Map(tabela_coeficientes, ajustes, names(ajustes)))
    rownames(coeficientes) <- NULL
    linhas_narrativa <- Map(function(ajuste, nome) {
      sm <- summary(ajuste)
      p_modelo <- sm$coefficients[min(2L, nrow(sm$coefficients)), ncol(sm$coefficients)]
      if (logistica) {
        sprintf("%s: N = %d, AIC = %s e %s para o preditor", nome, stats::nobs(ajuste), trilha_num(stats::AIC(ajuste), 2L), trilha_p(p_modelo))
      } else {
        sprintf("%s: N = %d, R² = %s e %s para o preditor", nome, stats::nobs(ajuste), trilha_num(sm$r.squared), trilha_p(p_modelo))
      }
    }, ajustes, names(ajustes))
    narrativa <- sprintf(
      "Foram ajustadas regressões de %s em função de %s por %s (%s).",
      resposta, preditor, grupo, paste(unlist(linhas_narrativa), collapse = "; ")
    )
    diagnosticos <- do.call(rbind, Map(function(ajuste, nome) {
      sm <- summary(ajuste)
      data.frame(
        Grupo = nome, N = stats::nobs(ajuste),
        R2 = if (logistica) NA_real_ else sm$r.squared,
        AIC = stats::AIC(ajuste), check.names = FALSE
      )
    }, ajustes, names(ajustes)))
    if (logistica) {
      pressupostos <- "A resposta foi validada como binária (0/1) em cada grupo. Examine observações influentes e a forma funcional."
    } else {
      pressupostos <- do.call(rbind, Map(function(ajuste, nome) {
        residuos <- stats::residuals(ajuste)
        shapiro <- if (length(residuos) >= 3L && length(residuos) <= 5000L) stats::shapiro.test(residuos) else NULL
        data.frame(
          Grupo = nome,
          W = if (is.null(shapiro)) NA_real_ else unname(shapiro$statistic),
          `p (Shapiro-Wilk)` = if (is.null(shapiro)) NA_real_ else shapiro$p.value,
          check.names = FALSE
        )
      }, ajustes, names(ajustes)))
    }
    console <- unlist(Map(function(ajuste, nome) {
      c(paste0("--- Grupo: ", nome, " ---"), utils::capture.output(print(summary(ajuste))))
    }, ajustes, names(ajustes)), use.names = FALSE)
    objeto <- ajustes
  } else {
    ajuste <- ajustar(d)
    sm <- summary(ajuste)
    coeficientes <- tabela_coeficientes(ajuste)
    p_modelo <- sm$coefficients[min(2L, nrow(sm$coefficients)), ncol(sm$coefficients)]

    if (logistica) {
      narrativa <- sprintf(
        "A regressão logística de %s em função de %s foi ajustada com %d observações (AIC = %s; %s para o preditor).",
        resposta, preditor, nrow(d), trilha_num(stats::AIC(ajuste), 2L), trilha_p(p_modelo)
      )
      diagnosticos <- data.frame(
        Indicador = c("N", "AIC", "Desvio residual"),
        Valor = c(nrow(d), stats::AIC(ajuste), stats::deviance(ajuste))
      )
      pressupostos <- "A resposta foi validada como binária (0/1). Examine observações influentes e a forma funcional antes da interpretação final."
    } else {
      narrativa <- sprintf(
        "A regressão linear de %s em função de %s foi ajustada com %d observações (R² = %s; %s para o preditor).",
        resposta, preditor, nrow(d), trilha_num(sm$r.squared, 3L), trilha_p(p_modelo)
      )
      shapiro <- if (nrow(d) >= 3L && nrow(d) <= 5000L) stats::shapiro.test(stats::residuals(ajuste)) else NULL
      pressupostos <- if (is.null(shapiro)) {
        "O teste de Shapiro-Wilk dos resíduos não foi calculado para este tamanho amostral."
      } else {
        sprintf("Normalidade dos resíduos (Shapiro-Wilk): W = %s; %s.", trilha_num(shapiro$statistic), trilha_p(shapiro$p.value))
      }
      diagnosticos <- data.frame(
        Indicador = c("N", "R²", "R² ajustado", "AIC"),
        Valor = c(nrow(d), sm$r.squared, sm$adj.r.squared, stats::AIC(ajuste))
      )
    }
    console <- utils::capture.output(print(sm))
    objeto <- ajuste
  }

  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    estetica <- if (por_grupo) {
      ggplot2::aes(x = .data[[preditor]], y = .data[[resposta]], color = .data[[grupo]])
    } else {
      ggplot2::aes(x = .data[[preditor]], y = .data[[resposta]])
    }
    pontos <- if (por_grupo) {
      ggplot2::geom_point(alpha = 0.75)
    } else {
      ggplot2::geom_point(color = "#2E7D8F", alpha = 0.75)
    }
    curva <- if (por_grupo) {
      ggplot2::geom_smooth(
        method = if (logistica) "glm" else "lm",
        method.args = if (logistica) list(family = "binomial") else list(),
        formula = y ~ x,
        se = TRUE
      )
    } else {
      ggplot2::geom_smooth(
        method = if (logistica) "glm" else "lm",
        method.args = if (logistica) list(family = "binomial") else list(),
        formula = y ~ x,
        se = TRUE, color = "#E76F51"
      )
    }
    grafico <- ggplot2::ggplot(d, estetica) +
      pontos + curva +
      ggplot2::theme_minimal(base_size = 11) +
      ggplot2::theme(axis.title = ggplot2::element_text(size = 10), axis.text = ggplot2::element_text(size = 9)) +
      ggplot2::labs(x = preditor, y = resposta,
        subtitle = if (por_grupo && !logistica) paste(vapply(names(ajustes), function(g) {
          sprintf("%s: R² = %s", g, trilha_num(summary(ajustes[[g]])$r.squared))
        }, character(1)), collapse = "\n") else NULL)
  }

  graficos_estudo <- list()
  if (!logistica && requireNamespace("ggplot2", quietly = TRUE)) {
    modelos_estudo <- if (por_grupo) ajustes else list(Global = ajuste)
    dd <- do.call(rbind, Map(function(modelo, nome) {
      data.frame(grupo = nome, observacao = seq_len(stats::nobs(modelo)),
        ajustado = stats::fitted(modelo), residuo = stats::residuals(modelo),
        padronizado = stats::rstandard(modelo), cook = stats::cooks.distance(modelo))
    }, modelos_estudo, names(modelos_estudo)))
    tema_estudo <- ggplot2::theme_classic(base_size = 11) +
      ggplot2::theme(axis.title = ggplot2::element_text(size = 10))
    graficos_estudo$grafico_residuos <- ggplot2::ggplot(dd, ggplot2::aes(ajustado, residuo)) +
      ggplot2::geom_point() + ggplot2::geom_hline(yintercept = 0, linetype = 2) +
      ggplot2::facet_wrap(~grupo, scales = "free") + tema_estudo +
      ggplot2::labs(x = "Valor ajustado", y = "Resíduo", title = "Linearidade e variância por modelo")
    graficos_estudo$grafico_qq <- ggplot2::ggplot(dd, ggplot2::aes(sample = padronizado)) +
      ggplot2::stat_qq() + ggplot2::stat_qq_line() + ggplot2::facet_wrap(~grupo, scales = "free") + tema_estudo +
      ggplot2::labs(x = "Quantil teórico", y = "Resíduo padronizado", title = "Normalidade dos resíduos por modelo")
    graficos_estudo$grafico_dispersao <- ggplot2::ggplot(dd, ggplot2::aes(ajustado, sqrt(abs(padronizado)))) +
      ggplot2::geom_point() + ggplot2::facet_wrap(~grupo, scales = "free") + tema_estudo +
      ggplot2::labs(x = "Valor ajustado", y = "Raiz do resíduo padronizado absoluto", title = "Dispersão e homocedasticidade por modelo")
    graficos_estudo$grafico_influencia <- ggplot2::ggplot(dd, ggplot2::aes(observacao, cook)) +
      ggplot2::geom_col(width = .5, fill = "#0F3B5F") + ggplot2::facet_wrap(~grupo, scales = "free") + tema_estudo +
      ggplot2::labs(x = "Observação dentro do grupo", y = "Distância de Cook", title = "Influência das observações por modelo")
  }
  c(list(
    narrativa = narrativa,
    tabela = coeficientes,
    grafico = grafico,
    pressupostos = pressupostos,
    diagnosticos = diagnosticos,
    console = console,
    objeto = objeto
  ), graficos_estudo)
}

#' Regressão de Poisson ou binomial negativa para uma contagem
#'
#' Relaciona uma contagem com um preditor. Os números e as frases são os de
#' `clara::relacionar_variaveis()` com `familia`: a razão de taxas, a dispersão,
#' os zeros e o mesmo teste nas duas famílias.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta` e `preditor`. Opcionais: `ajuste` (a variável
#'   cujo efeito se desconta), `esforco` (horas, área ou volume, com o valor
#'   medido), `nivel_confianca` e os rótulos `rotulo_resposta`,
#'   `rotulo_preditor`, `rotulo_esforco` e `rotulo_ajuste`. Os registros antigos,
#'   com `preditores` (até dois), `offset` e `usar_offset`, continuam valendo.
#' @param familia `"poisson"` ou `"binomial_negativa"`.
#' @return Lista com narrativa, tabelas, gráfico, pressupostos, console e o
#'   resultado da ClaRa.
#' @export
trilha_regressao_contagem <- function(dados, p,
                                          familia = c("poisson", "binomial_negativa")) {
  familia <- match.arg(familia)
  escrito <- function(x) if (length(x) && nzchar(trimws(x[[1]]))) trimws(as.character(x[[1]]))
  resposta <- trilha_ou(escrito(p$resposta), "")
  antigos <- unique(as.character(unlist(p$preditores)))
  if (length(antigos) > 2L) {
    stop("Este registro tem mais de dois preditores. Refaça a análise com um preditor e, se for o caso, uma variável descontada.", call. = FALSE)
  }
  # Com [[ ]]: p$preditor, num registro antigo, casaria com `preditores`.
  preditor <- trilha_ou(escrito(p[["preditor"]]), utils::tail(antigos, 1))
  ajuste <- trilha_ou(escrito(p$ajuste), if (length(antigos) == 2L) antigos[[1]])
  esforco <- trilha_ou(escrito(p$esforco), if (isTRUE(p$usar_offset)) escrito(p$offset))
  if (!nzchar(resposta)) stop("Escolha a variável de contagem.", call. = FALSE)
  if (!length(preditor)) stop("Escolha o preditor.", call. = FALSE)
  trilha_colunas(dados, c(resposta, preditor, esforco, ajuste))
  resultado <- do.call(clara::relacionar_variaveis, c(
    list(as.data.frame(dados), resposta = as.name(resposta), preditor = as.name(preditor), familia = familia,
         rotulo_resposta = trilha_ou(escrito(p$rotulo_resposta), resposta),
         rotulo_preditor = trilha_ou(escrito(p$rotulo_preditor), preditor),
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95))),
    if (length(esforco)) c(list(esforco = as.name(esforco)), list(rotulo_esforco = escrito(p$rotulo_esforco))),
    if (length(ajuste)) c(list(ajustar_por = as.name(ajuste)), list(rotulo_ajuste = escrito(p$rotulo_ajuste)))))
  textos <- clara::escrever_resultados(resultado)
  coeficientes <- resultado$coeficientes
  tabela <- data.frame(
    Termo = trimws(paste(coeficientes$variavel, coeficientes$categoria)), Estimativa = coeficientes$estimativa,
    `Erro-padrão` = coeficientes$ep, z = coeficientes$z, `p-valor` = coeficientes$p,
    `Razão de taxas` = coeficientes$razao_taxas, `IC inferior` = coeficientes$ic_inf,
    `IC superior` = coeficientes$ic_sup, check.names = FALSE)
  pressupostos <- resultado$pressupostos
  ajuste_do_modelo <- resultado$ajuste
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*p*).
    narrativa = gsub("*", "", trimws(paste(textos$amostra, textos$teste, textos$razao, textos$familia,
                                           textos$caminhos)), fixed = TRUE),
    descritivos = as.data.frame(resultado$resumo),
    tabela = tabela,
    grafico = if (resultado$nomes$numerico) clara::grafico_dispersao(resultado, explicacao = FALSE) else
      clara::grafico_medias(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = paste0(vapply(pressupostos$p, trilha_p, character(1)), ": ", pressupostos$leitura),
      check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("N", "Linhas excluídas", "AIC", "GL residuais", "Dispersão de Pearson",
                    if (identical(familia, "binomial_negativa")) "Theta"),
      Valor = c(ajuste_do_modelo$n, resultado$amostra$excluidas, ajuste_do_modelo$aic, ajuste_do_modelo$gl,
                ajuste_do_modelo$dispersao, if (identical(familia, "binomial_negativa")) resultado$familias$theta)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

#' Regressao linear multipla
#'
#' Relaciona uma resposta numérica com vários preditores juntos. Os números e as
#' frases são os de `clara::modelar_resposta()`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `preditores` (dois ou mais) e, com preditores
#'   de categorias, `referencia` (uma categoria para cada um, com o nome da
#'   coluna). Opcionais: `rotulos` (uma lista com o nome de cada coluna), `cor`
#'   (a coluna que só colore os pontos), `autocorrelacao` e `nivel_confianca`.
#' @return Lista com `narrativa`, `descritivos` (o que cada preditor
#'   acrescenta), `tabela`, `grafico`, `pressupostos`, `diagnosticos`, `console`
#'   e `objeto` (o `lm`), pela ClaRa.
#' @export
trilha_regressao_multipla <- function(dados, p) {
  preditores <- unique(as.character(unlist(p$preditores)))
  cor <- as.character(trilha_ou(p$cor, ""))
  cor <- cor[nzchar(cor)]
  trilha_colunas(dados, c(p$resposta, preditores, cor))
  escritos <- unlist(p$rotulos)
  rotulo <- function(coluna) unname(ifelse(is.element(coluna, names(escritos)), escritos[coluna], coluna))
  rotulos <- escritos[intersect(preditores, names(escritos))]
  referencia <- unlist(p$referencia)
  resultado <- do.call(clara::modelar_resposta, c(
    list(as.data.frame(dados), resposta = as.name(p$resposta),
         preditores = as.call(c(as.name("c"), lapply(preditores, as.name))),
         rotulo_resposta = rotulo(p$resposta),
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)),
         avaliar_autocorrelacao = isTRUE(p$autocorrelacao)),
    if (length(referencia)) list(referencia = referencia),
    if (length(rotulos)) list(rotulos = rotulos)))
  textos <- clara::escrever_resultados(resultado)
  coeficientes <- resultado$coeficientes
  contribuicao <- resultado$preditores
  pressupostos <- resultado$pressupostos
  ajuste <- resultado$ajuste
  nomes <- function(x) unname(resultado$nomes$rotulos[x])
  termo <- ifelse(coeficientes$preditor == "intercepto", "Intercepto", nomes(coeficientes$preditor))
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*p*).
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$teste, textos$coeficientes,
      textos$sem_evidencia, textos$efeito, textos$colinearidade, textos$alerta))), fixed = TRUE),
    descritivos = data.frame(Preditor = nomes(contribuicao$preditor), GL = contribuicao$gl, F = contribuicao$f,
      `p-valor` = contribuicao$p, `R² parcial` = contribuicao$r2_parcial, VIF = contribuicao$vif, check.names = FALSE),
    tabela = data.frame(
      Termo = ifelse(nzchar(coeficientes$categoria), paste0(termo, ": ", coeficientes$categoria), termo),
      Estimativa = coeficientes$estimativa, `Erro-padrão` = coeficientes$ep, t = coeficientes$t,
      `p-valor` = coeficientes$p, `IC inferior` = coeficientes$ic_inf, `IC superior` = coeficientes$ic_sup,
      check.names = FALSE),
    grafico = do.call(clara::grafico_dispersao, c(list(resultado, explicacao = FALSE),
      if (length(cor)) list(colorir_por = as.name(cor), rotulo_cores = rotulo(cor)))),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = paste0(vapply(pressupostos$p, trilha_p, character(1)), ": ", pressupostos$leitura),
      check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("N", "Linhas excluídas", "R²", "R² ajustado", "Erro padrão dos resíduos", "GL residuais",
                    "Maior VIF"),
      Valor = c(ajuste$n, resultado$amostra$excluidas, ajuste$r2, ajuste$r2_ajustado, ajuste$erro_padrao,
                ajuste$gl_residuos, max(contribuicao$vif))),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' Superficie de resposta
#'
#' Relaciona uma resposta numérica com dois preditores numéricos, os seus
#' quadrados e a interação. Os números e as frases são os de
#' `clara::modelar_superficie()`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta` e `preditores` (dois). Opcionais: `rotulos` (uma
#'   lista com o nome de cada coluna), `falta_de_ajuste` (`TRUE` quando as
#'   combinações repetidas são unidades separadas), `autocorrelacao` e
#'   `nivel_confianca`.
#' @return Lista com `narrativa`, `descritivos` (os testes, em ordem), `tabela`
#'   (os coeficientes), `grafico`, `pressupostos`, `diagnosticos`, `console` e
#'   `objeto` (o `lm`), pela ClaRa.
#' @export
trilha_superficie <- function(dados, p) {
  preditores <- unique(as.character(unlist(p$preditores)))
  trilha_colunas(dados, c(p$resposta, preditores))
  escritos <- unlist(p$rotulos)
  rotulos <- escritos[intersect(preditores, names(escritos))]
  resultado <- do.call(clara::modelar_superficie, c(
    list(as.data.frame(dados), resposta = as.name(p$resposta),
         preditores = as.call(c(as.name("c"), lapply(preditores, as.name))),
         rotulo_resposta = if (is.element(p$resposta, names(escritos))) unname(escritos[p$resposta]) else p$resposta,
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)),
         avaliar_falta_de_ajuste = isTRUE(p$falta_de_ajuste),
         avaliar_autocorrelacao = isTRUE(p$autocorrelacao)),
    if (length(rotulos)) list(rotulos = rotulos)))
  textos <- clara::escrever_resultados(resultado)
  testes <- resultado$testes
  falta <- resultado$falta_de_ajuste
  coeficientes <- resultado$coeficientes
  pressupostos <- resultado$pressupostos
  ajuste <- resultado$ajuste
  nomes <- unname(resultado$nomes$rotulos)
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*p*).
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$teste, textos$curva,
      textos$interacao, textos$ponto, textos$extremos, if (!is.null(falta)) textos$falta_de_ajuste,
      textos$alerta))), fixed = TRUE),
    descritivos = data.frame(
      Teste = c("Superfície inteira", "Segunda ordem", "Interação", paste0(nomes, ", inteiro"),
                if (!is.null(falta)) "Falta de ajuste"),
      GL = c(testes$gl, falta$gl), `GL residuais` = c(testes$gl_residuos, falta$gl_repeticoes),
      F = c(testes$f, falta$f), `p-valor` = c(testes$p, falta$p), check.names = FALSE),
    tabela = data.frame(
      Termo = c("Intercepto", nomes, paste0(nomes, "²"), paste(nomes, collapse = " × ")),
      Estimativa = coeficientes$estimativa, `De -1 a 1` = coeficientes$codificado,
      `Erro-padrão` = coeficientes$ep, t = coeficientes$t, `p-valor` = coeficientes$p,
      `IC inferior` = coeficientes$ic_inf, `IC superior` = coeficientes$ic_sup, check.names = FALSE),
    grafico = clara::grafico_contornos(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = paste0(vapply(pressupostos$p, trilha_p, character(1)), ": ", pressupostos$leitura),
      check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("N", "Linhas excluídas", "Combinações", "R²", "R² ajustado", "R² do plano",
                    "Erro padrão dos resíduos", "GL residuais"),
      Valor = c(ajuste$n, resultado$amostra$excluidas, resultado$repeticoes$combinacoes, ajuste$r2,
                ajuste$r2_ajustado, ajuste$r2_plano, ajuste$erro_padrao, ajuste$gl_residuos)),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' Resposta as doses, por polinomios ortogonais
#'
#' Analisa um fator com níveis numéricos. Os números e as frases são os de
#' `clara::modelar_doses()`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `doses` e `grau_usado` (0 a 3). Opcionais:
#'   `blocos`, `unidade` (quem recebeu a dose, quando há subamostras),
#'   `rotulo_resposta`, `rotulo_doses`, `rotulo_unidade` e `nivel_confianca`.
#' @return Lista com `narrativa`, `descritivos` (as médias por dose), `tabela` (a
#'   ANOVA com o efeito dividido), `grafico`, `pressupostos`, `diagnosticos`,
#'   `console` e `objeto` (o `aov`), pela ClaRa.
#' @export
trilha_doses <- function(dados, p) {
  escrito <- function(x) {
    x <- trimws(as.character(trilha_ou(x, "")))
    if (nzchar(x[1])) x[1] else NULL
  }
  blocos <- escrito(p$blocos)
  unidade <- escrito(p$unidade)
  trilha_colunas(dados, c(p$resposta, p$doses, blocos, unidade))
  resultado <- do.call(clara::modelar_doses, c(
    list(as.data.frame(dados), resposta = as.name(p$resposta), doses = as.name(p$doses)),
    if (!is.null(blocos)) list(blocos = as.name(blocos)),
    if (!is.null(unidade)) list(unidade = as.name(unidade), rotulo_unidade = escrito(p$rotulo_unidade)),
    list(grau = as.numeric(trilha_ou(p$grau_usado, trilha_ou(p$grau, 1))),
         rotulo_resposta = escrito(p$rotulo_resposta), rotulo_doses = escrito(p$rotulo_doses),
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)))))
  textos <- clara::escrever_resultados(resultado)
  anova <- resultado$anova
  termos <- resultado$termos
  falta <- resultado$falta_de_ajuste
  pressupostos <- resultado$pressupostos
  resumo <- resultado$resumo
  ajuste <- resultado$ajuste
  antes <- anova[anova$fonte != "Resíduos", ]
  erro <- anova[anova$fonte == "Resíduos", ]
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*p*).
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$teste, textos$termos,
      textos$grau, textos$falta_de_ajuste, textos$equacao, textos$ponto, textos$alerta))), fixed = TRUE),
    descritivos = data.frame(
      Dose = resumo[[p$doses]], n = resumo$n, `Média` = resumo$media, DP = resumo$dp,
      `IC inferior` = resumo$ic_inf, `IC superior` = resumo$ic_sup, `Pela curva` = resumo$estimada,
      check.names = FALSE),
    tabela = data.frame(
      Fonte = c(antes$fonte, paste("  Componente", termos$termo), if (!is.null(falta)) "  Falta de ajuste", "Resíduos"),
      GL = c(antes$gl, termos$gl, falta$gl, erro$gl), SQ = c(antes$sq, termos$sq, falta$sq, erro$sq),
      QM = c(antes$qm, termos$sq / termos$gl, falta$sq / falta$gl, erro$qm),
      F = c(antes$f, termos$f, falta$f, NA), `p-valor` = c(antes$p, termos$p, falta$p, NA), check.names = FALSE),
    grafico = clara::grafico_dispersao(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = paste0(vapply(pressupostos$p, trilha_p, character(1)), ": ", pressupostos$leitura),
      check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Unidades", "Linhas excluídas", "Doses", "Grau usado", "Grau que os testes indicam",
                    "R² das doses", "CV (%)", "GL do erro"),
      Valor = c(resultado$amostra$unidades, resultado$amostra$excluidas, nrow(resumo), ajuste$grau,
                resultado$sugestao, ajuste$r2_doses, resultado$cv, ajuste$gl_erro)),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo_anova
  )
}

#' Tendencia no tempo de um acompanhamento
#'
#' Diz se a resposta aumenta ou diminui ao longo dos anos, descontado o mês do ano.
#' Os números e as frases são os de `clara::modelar_tendencia()`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `data` e `mudanca` (`"unidade"` ou
#'   `"porcentagem"`). Opcionais: `pontos`, `rotulo_resposta`, `rotulo_pontos` e
#'   `nivel_confianca`.
#' @return Lista com `narrativa`, `descritivos` (os meses do ano), `tabela` (a
#'   mudança por ano e no período), `grafico`, `pressupostos`, `diagnosticos`,
#'   `console` e `objeto` (o `gls`), pela ClaRa.
#' @export
trilha_tendencia <- function(dados, p) {
  escrito <- function(x) {
    x <- trimws(as.character(trilha_ou(x, "")))
    if (nzchar(x[1])) x[1] else NULL
  }
  pontos <- escrito(p$pontos)
  trilha_colunas(dados, c(p$resposta, p$data, pontos))
  resultado <- do.call(clara::modelar_tendencia, c(
    list(as.data.frame(dados), resposta = as.name(p$resposta), data = as.name(p$data)),
    if (!is.null(pontos)) list(pontos = as.name(pontos), rotulo_pontos = escrito(p$rotulo_pontos)),
    list(mudanca = as.character(trilha_ou(p$mudanca, "unidade")), rotulo_resposta = escrito(p$rotulo_resposta),
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)))))
  textos <- clara::escrever_resultados(resultado)
  tendencia <- resultado$tendencia
  periodo <- resultado$periodo
  pressupostos <- resultado$pressupostos
  resumo <- resultado$resumo
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*p*).
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$teste, textos$periodo,
      textos$mes, textos$autocorrelacao, textos$alerta))), fixed = TRUE),
    descritivos = data.frame(
      `Mês` = as.character(resumo$mes), Anos = resumo$anos_medidos, `Média` = resumo$media,
      Estimada = resumo$estimada, `IC inferior` = resumo$ic_inf, `IC superior` = resumo$ic_sup, check.names = FALSE),
    tabela = data.frame(
      Termo = c("Mudança por ano", "Mudança no período", "Mês do ano"),
      Estimativa = c(tendencia$mudanca, periodo$mudanca, NA), `IC inferior` = c(tendencia$ic_inf, periodo$ic_inf, NA),
      `IC superior` = c(tendencia$ic_sup, periodo$ic_sup, NA),
      Estatística = c(tendencia$t, NA, resultado$mes$f), `p-valor` = c(tendencia$p, NA, resultado$mes$p), check.names = FALSE),
    grafico = clara::grafico_dispersao(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = paste0(vapply(pressupostos$p, trilha_p, character(1)), ": ", pressupostos$leitura),
      check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Meses com dado", "Meses faltando", "Linhas excluídas", "Pontos",
                    "Correlação entre coletas vizinhas", "GL da tendência"),
      Valor = c(resultado$amostra$meses, resultado$amostra$faltando, resultado$amostra$excluidas,
                resultado$amostra$pontos, resultado$autocorrelacao$phi, resultado$autocorrelacao$gl)),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' Teste t de Student, nas tres variantes
#'
#' @param dados Um data.frame.
#' @param p Lista com `tipo_teste` (`"one_val"`, `"two_ind"` ou `"paired"`) e as
#'   variaveis correspondentes.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `pressupostos`,
#'   `diagnosticos`, `console` e `objeto`.
#' @export
trilha_teste_t <- function(dados, p) {
  tipo <- p$tipo_teste
  alternativa <- trilha_ou(p$alternativa, "two.sided")
  conf <- as.numeric(trilha_ou(p$nivel_confianca, 0.95))
  grafico <- NULL
  pressupostos <- NULL
  graficos_estudo <- list()

  if (identical(tipo, "one_val")) {
    trilha_colunas(dados, p$variavel)
    x <- dados[[p$variavel]]
    teste <- stats::t.test(x, mu = as.numeric(p$media_hipotetica), alternative = alternativa, conf.level = conf)
    valido <- x[!is.na(x)]
    if (length(valido) >= 3L && length(valido) <= 5000L) {
      sh <- stats::shapiro.test(valido)
      pressupostos <- sprintf("Normalidade da variável (Shapiro-Wilk): W = %s; %s.", trilha_num(sh$statistic), trilha_p(sh$p.value))
    }
    if (requireNamespace("ggplot2", quietly = TRUE)) {
      dg <- data.frame(valor = valido)
      grafico <- ggplot2::ggplot(dg, ggplot2::aes(x = valor)) +
        ggplot2::geom_histogram(bins = 15, fill = "#62B6B7", color = "white") +
        ggplot2::geom_vline(xintercept = as.numeric(p$media_hipotetica), color = "#E76F51", linetype = 2) +
        ggplot2::theme_minimal(base_size = 12) + ggplot2::labs(x = p$variavel, y = "Frequência")
    }
  } else if (identical(tipo, "two_ind")) {
    trilha_colunas(dados, c(p$resposta, p$grupo))
    teste <- stats::t.test(
      trilha_formula(p$resposta, p$grupo), data = dados,
      var.equal = isTRUE(p$variancias_iguais), alternative = alternativa, conf.level = conf
    )
    grupos <- split(dados[[p$resposta]], dados[[p$grupo]], drop = TRUE)
    # Normalidade dentro de cada grupo (Shapiro-Wilk): um p-valor por grupo.
    sh <- lapply(grupos, function(x) {
      x <- x[!is.na(x)]
      if (length(x) >= 3L && length(x) <= 5000L) stats::shapiro.test(x)$p.value else NA_real_
    })
    # Homocedasticidade: teste de Levene (igualdade de variancias entre os grupos),
    # o mesmo usado na ANOVA e no projeto exportado. O grupo entra como fator para
    # o Levene. Quando a igualdade de variancias for duvidosa, o t de Welch
    # (var.equal = FALSE) e a escolha segura.
    p_variancia <- tryCatch({
      dados_levene <- data.frame(
        resposta = dados[[p$resposta]],
        grupo = factor(dados[[p$grupo]])
      )
      car::leveneTest(resposta ~ grupo, data = dados_levene)[["Pr(>F)"]][1]
    }, error = function(e) NA_real_)
    # Reune normalidade (por grupo) e homocedasticidade numa so tabela de pressupostos.
    pressupostos <- data.frame(
      Pressuposto = c(paste0("Normalidade (Shapiro-Wilk) - grupo ", names(sh)),
                      "Homocedasticidade (Levene)"),
      `p-valor` = c(unlist(sh), p_variancia),
      check.names = FALSE
    )
    if (requireNamespace("ggplot2", quietly = TRUE)) {
      # Cada haste é o IC bilateral da média do grupo, separado do IC da diferença.
      dg <- data.frame(grupo = factor(dados[[p$grupo]]), valor = dados[[p$resposta]])
      dg <- droplevels(dg[stats::complete.cases(dg), , drop = FALSE])
      resumos <- lapply(split(dg$valor, dg$grupo), function(x) {
        media <- mean(x)
        dp <- stats::sd(x)
        margem <- stats::qt((1 + conf) / 2, df = length(x) - 1) * dp / sqrt(length(x))
        data.frame(media = media, dp = dp, inferior = media - margem, superior = media + margem)
      })
      resumo <- do.call(rbind, resumos)
      resumo$grupo <- factor(rownames(resumo), levels = levels(dg$grupo))
      # Letras vêm do teste escolhido; não são inferidas da sobreposição dos ICs.
      resumo$letra <- if (teste$p.value >= 1 - conf) rep("a", nrow(resumo)) else
        ifelse(seq_len(nrow(resumo)) == which.max(resumo$media), "a", "b")
      faixa <- range(c(0, dg$valor, resumo$inferior, resumo$superior), na.rm = TRUE)
      resumo$y_letra <- max(faixa) + .06 * diff(faixa)
      resumo$rotulo <- paste(formatC(resumo$media, digits = 2, format = "f", decimal.mark = ","), "±",
        formatC(resumo$dp, digits = 2, format = "f", decimal.mark = ","))
      grafico <- ggplot2::ggplot(dg, ggplot2::aes(x = grupo, y = valor, fill = grupo)) +
        ggplot2::geom_col(data = resumo, ggplot2::aes(y = media), width = .30, alpha = .22, show.legend = FALSE) +
        ggplot2::geom_point(ggplot2::aes(color = grupo), position = ggplot2::position_jitter(width = .08, height = 0, seed = 123), alpha = .7, show.legend = FALSE) +
        ggplot2::geom_errorbar(data = resumo, ggplot2::aes(y = media, ymin = inferior, ymax = superior), width = .08, color = "#0F3B5F") +
        ggplot2::geom_point(data = resumo, ggplot2::aes(y = media), shape = 18, size = 3, color = "#0F3B5F") +
        ggplot2::geom_text(data = resumo, ggplot2::aes(y = media, label = rotulo), nudge_x = .05, hjust = 0, vjust = .5, fontface = "bold", size = 3.2, color = "#0F3B5F") +
        ggplot2::geom_text(data = resumo, ggplot2::aes(y = y_letra, label = letra), size = 4, fontface = "bold", color = "#0F3B5F") +
        ggplot2::scale_x_discrete(expand = ggplot2::expansion(add = c(.6, .9))) +
        ggplot2::scale_fill_manual(values = c("#0F3B5F", "#E89B3C")) +
        ggplot2::scale_color_manual(values = c("#0F3B5F", "#E89B3C")) +
        ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, .12))) +
        ggplot2::theme_classic(base_size = 11) +
        ggplot2::theme(legend.position = "none", axis.title = ggplot2::element_text(size = 10),
          axis.text = ggplot2::element_text(size = 9), plot.subtitle = ggplot2::element_text(size = 9)) +
        ggplot2::labs(x = p$grupo, y = p$resposta, title = "Médias com IC",
          subtitle = paste(strwrap(sprintf("Pontos: observações; losango: média; rótulo: média ± DP; hastes: IC bilateral de %.0f%% da média. Letras iguais: sem diferença significativa.", 100 * conf), width = 60), collapse = "\n"))
      # Exploração e diagnósticos separados da figura de resultados.
      dg$ajustado <- resumo$media[match(dg$grupo, resumo$grupo)]
      dg$residuo <- dg$valor - dg$ajustado
      tema_estudo <- ggplot2::theme_classic(base_size = 11) +
        ggplot2::theme(legend.position = "none", axis.title = ggplot2::element_text(size = 10))
      graficos_estudo$grafico_caixa <- ggplot2::ggplot(dg, ggplot2::aes(grupo, valor, fill = grupo)) +
        ggplot2::geom_boxplot(width = .45, alpha = .22, outlier.shape = NA) +
        ggplot2::geom_point(position = ggplot2::position_jitter(width = .08, height = 0, seed = 123)) +
        ggplot2::scale_fill_manual(values = c("#0F3B5F", "#E89B3C")) + tema_estudo +
        ggplot2::labs(x = p$grupo, y = p$resposta, title = "Distribuição das observações")
      graficos_estudo$grafico_residuos <- ggplot2::ggplot(dg, ggplot2::aes(ajustado, residuo, color = grupo)) +
        ggplot2::geom_point() + ggplot2::geom_hline(yintercept = 0, linetype = 2) + tema_estudo +
        ggplot2::labs(x = "Média ajustada do grupo", y = "Resíduo", title = "Resíduos versus valores ajustados")
      graficos_estudo$grafico_qq <- ggplot2::ggplot(dg, ggplot2::aes(sample = residuo)) +
        ggplot2::stat_qq() + ggplot2::stat_qq_line() + ggplot2::facet_wrap(~grupo, scales = "free") + tema_estudo +
        ggplot2::labs(x = "Quantil teórico", y = "Quantil observado", title = "Normalidade dentro de cada grupo")
      graficos_estudo$grafico_dispersao <- ggplot2::ggplot(dg, ggplot2::aes(grupo, abs(residuo), fill = grupo)) +
        ggplot2::geom_boxplot(width = .45, alpha = .22, outlier.shape = NA) +
        ggplot2::geom_point(position = ggplot2::position_jitter(width = .08, height = 0, seed = 123)) +
        ggplot2::scale_fill_manual(values = c("#0F3B5F", "#E89B3C")) + tema_estudo +
        ggplot2::labs(x = p$grupo, y = "Resíduo absoluto", title = "Dispersão dos resíduos por grupo")
    }
  } else if (identical(tipo, "paired")) {
    trilha_colunas(dados, c(p$variavel_1, p$variavel_2))
    teste <- stats::t.test(
      dados[[p$variavel_1]], dados[[p$variavel_2]], paired = TRUE,
      alternative = alternativa, conf.level = conf
    )
    diferencas <- dados[[p$variavel_1]] - dados[[p$variavel_2]]
    diferencas <- diferencas[!is.na(diferencas)]
    if (length(diferencas) >= 3L && length(diferencas) <= 5000L) {
      sh <- stats::shapiro.test(diferencas)
      pressupostos <- sprintf("Normalidade das diferenças (Shapiro-Wilk): W = %s; %s.", trilha_num(sh$statistic), trilha_p(sh$p.value))
    }
    if (requireNamespace("ggplot2", quietly = TRUE)) {
      dg <- data.frame(
        id = rep(seq_len(nrow(dados)), 2L),
        momento = factor(rep(c(p$variavel_1, p$variavel_2), each = nrow(dados)), levels = c(p$variavel_1, p$variavel_2)),
        valor = c(dados[[p$variavel_1]], dados[[p$variavel_2]])
      )
      grafico <- ggplot2::ggplot(dg, ggplot2::aes(x = momento, y = valor, group = id)) +
        ggplot2::geom_line(alpha = 0.25, color = "#2E7D8F") +
        ggplot2::geom_point(color = "#0F3B5F") + ggplot2::theme_minimal(base_size = 12)
    }
  } else {
    stop("Tipo de teste t não reconhecido.", call. = FALSE)
  }

  tabela <- data.frame(
    Estatística = unname(as.numeric(teste$statistic)),
    `Graus de liberdade` = unname(as.numeric(teste$parameter)),
    `p-valor` = teste$p.value,
    `IC inferior` = unname(teste$conf.int[1]),
    `IC superior` = unname(teste$conf.int[2]),
    check.names = FALSE
  )
  narrativa <- sprintf(
    "O teste t resultou em t = %s, gl = %s e %s; IC de %.0f%% [%s; %s].",
    trilha_num(teste$statistic), trilha_num(teste$parameter, 1L), trilha_p(teste$p.value),
    100 * conf, trilha_num(teste$conf.int[1]), trilha_num(teste$conf.int[2])
  )
  c(list(
    narrativa = narrativa, tabela = tabela, grafico = grafico,
    pressupostos = pressupostos,
    diagnosticos = data.frame(Indicador = "Estimativa", Valor = unname(teste$estimate)[1]),
    console = utils::capture.output(print(teste)), objeto = teste
  ), graficos_estudo)
}

#' ANOVA de medidas repetidas
#'
#' Compara as médias de três ou mais ocasiões ou condições medidas na mesma
#' unidade. É o motor dos projetos exportados até a 0.3.50; os números e as frases são
#' os de `clara::comparar_medias()` com `individuo`. Os dados devem estar em
#' formato longo, com uma linha por unidade e ocasião; a unidade sem todas as
#' medidas sai da análise.
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `sujeito`, `momento`, `nivel_confianca` e
#'   `esfericidade_usada` (`TRUE` não corrige os graus de liberdade; sem ela,
#'   entra a correção de Greenhouse-Geisser). Opcionais: `rotulo_resposta` e
#'   `rotulo_grupos`.
#' @return Lista com narrativa, tabela, gráfico, pressupostos e o resultado.
#' @export
trilha_anova_medidas_repetidas <- function(dados, p) {
  resultado <- trilha_repetidas_clara(clara::comparar_medias, dados, p, p$momento, p$sujeito,
                                      esfericidade = isTRUE(p$esfericidade_usada))
  textos <- clara::escrever_resultados(resultado)
  anova <- resultado$anova
  tabela <- data.frame(
    `Fonte de variação` = c("Indivíduos", "Ocasião ou condição", "Resíduo"),
    `Graus de liberdade` = anova$gl, `Soma de quadrados` = anova$sq,
    `Quadrado médio` = anova$qm, F = anova$f, `p-valor` = anova$p, check.names = FALSE
  )
  if (!isTRUE(p$esfericidade_usada))
    tabela[["p (Greenhouse-Geisser)"]] <- c(NA_real_, resultado$teste$p, NA_real_)
  pressupostos <- resultado$pressupostos
  efeito <- clara::medir_efeito(resultado)
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*F*, *p*).
    narrativa = gsub("*", "", paste(textos$amostra, textos$teste, textos$efeito, textos$comparacoes), fixed = TRUE),
    tabela = tabela,
    grafico = clara::grafico_medias(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = ifelse(is.na(pressupostos$p), pressupostos$leitura,
                         paste0(trilha_p(pressupostos$p), ": ", pressupostos$leitura)), check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Linhas excluídas", "Unidades completas", "Épsilon de Greenhouse-Geisser", efeito$medida),
      Valor = c(resultado$amostra$excluidas, resultado$amostra$individuos, resultado$teste$epsilon, efeito$valor)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

# As duas análises com o mesmo indivíduo em várias condições: chama a função da
# ClaRa com as colunas escolhidas na tela.
trilha_repetidas_clara <- function(funcao, dados, p, grupo, individuo, ...) {
  colunas <- as.character(c(trilha_ou(p$resposta, ""), trilha_ou(grupo, ""), trilha_ou(individuo, "")))
  trilha_colunas(dados, colunas)
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  do.call(funcao, list(
    as.data.frame(dados), resposta = as.name(colunas[1]), grupos = as.name(colunas[2]),
    individuo = as.name(colunas[3]),
    rotulo_resposta = rotulo(p$rotulo_resposta, colunas[1]),
    rotulo_grupos = rotulo(p$rotulo_grupos, colunas[2]),
    confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)), ...))
}

#' ANOVA com subamostras
#'
#' Compara as médias dos grupos quando cada unidade independente (tanque, rio,
#' praia) foi medida em várias subamostras. É o motor dos projetos exportados até
#' a 0.3.50; os números e as frases são os de `clara::comparar_medias()` com
#' `unidade`: a ANOVA das médias por unidade, com o modelo misto ao lado, para
#' conferir, e a conta que trata cada subamostra como réplica, marcada como erro.
#'
#' @param dados Um data.frame em formato longo, uma linha por subamostra.
#' @param p Lista com `resposta`, `fator`, `unidade` e `nivel_confianca`.
#'   Opcionais: `rotulo_resposta`, `rotulo_grupos` e `rotulo_unidade`. A coluna
#'   `subamostra` dos registros antigos não é mais necessária.
#' @return Lista com narrativa, tabelas, gráfico, pressupostos e o resultado.
#' @export
trilha_anova_mista <- function(dados, p) {
  colunas <- c(trilha_ou(p$resposta, ""), trilha_ou(p$fator, ""), trilha_ou(p$unidade, ""))
  trilha_colunas(dados, colunas)
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  resultado <- do.call(clara::comparar_medias, list(
    as.data.frame(dados), resposta = as.name(colunas[1]), grupos = as.name(colunas[2]),
    unidade = as.name(colunas[3]),
    rotulo_resposta = rotulo(p$rotulo_resposta, colunas[1]),
    rotulo_grupos = rotulo(p$rotulo_grupos, colunas[2]),
    rotulo_unidade = rotulo(p$rotulo_unidade, colunas[3]),
    confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95))))
  textos <- clara::escrever_resultados(resultado)
  caminhos <- resultado$caminhos
  resumo <- resultado$resumo
  pressupostos <- resultado$pressupostos
  efeito <- clara::medir_efeito(resultado)
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*F*, *p*).
    narrativa = gsub("*", "", paste(textos$amostra, textos$teste, textos$misto, textos$efeito,
                                    textos$comparacoes), fixed = TRUE),
    descritivos = data.frame(
      Grupo = as.character(resumo[[1]]), Unidades = resumo$n, Subamostras = resumo$subamostras,
      `Média das unidades` = resumo$media, `DP entre unidades` = resumo$dp,
      Letra = unname(resumo$letra), check.names = FALSE),
    tabela = data.frame(
      Conta = sprintf("%s (%s)", caminhos$caminho, caminhos$uso), `Réplicas` = caminhos$replicas,
      `GL do fator` = caminhos$gl, `GL do erro` = caminhos$gl_residuos, F = caminhos$f,
      `p-valor` = caminhos$p, check.names = FALSE),
    grafico = clara::grafico_medias(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = ifelse(is.na(pressupostos$p), pressupostos$leitura,
                         paste0(trilha_p(pressupostos$p), ": ", pressupostos$leitura)), check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Linhas excluídas", "Unidades independentes", efeito$medida),
      Valor = c(resultado$amostra$excluidas, resultado$amostra$unidades, efeito$valor)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

#' ANOVA em parcelas subdivididas
#'
#' Compara dois fatores quando um deles foi aplicado à parcela inteira (o
#' tanque) e o outro, às partes dela. É o motor dos projetos exportados até a 0.3.50; os
#' números e as frases são os de `clara::comparar_fatores()` com `parcela`: a
#' ANOVA com dois erros, com o modelo misto ao lado, para conferir.
#'
#' @param dados Um data.frame em formato longo, uma linha por subparcela.
#' @param p Lista com `resposta`, `fator_a` (o da parcela), `fator_b` (o da
#'   subparcela), `parcela` e `nivel_confianca`. Opcionais: `bloco` e os rótulos
#'   `rotulo_resposta`, `rotulo_fator_a`, `rotulo_fator_b` e `rotulo_parcela`.
#' @return Lista com narrativa, tabelas, gráfico, pressupostos e o resultado.
#' @export
trilha_parcelas_subdivididas <- function(dados, p) {
  colunas <- c(trilha_ou(p$resposta, ""), trilha_ou(p$fator_a, ""), trilha_ou(p$fator_b, ""),
               trilha_ou(p$parcela, ""))
  bloco <- trilha_ou(p$bloco, "")
  trilha_colunas(dados, c(colunas, if (nzchar(bloco)) bloco))
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  resultado <- do.call(clara::comparar_fatores, c(list(
    as.data.frame(dados), resposta = as.name(colunas[1]), fator_a = as.name(colunas[2]),
    fator_b = as.name(colunas[3]), parcela = as.name(colunas[4])),
    if (nzchar(bloco)) list(blocos = as.name(bloco)),
    list(rotulo_resposta = rotulo(p$rotulo_resposta, colunas[1]),
         rotulo_fator_a = rotulo(p$rotulo_fator_a, colunas[2]),
         rotulo_fator_b = rotulo(p$rotulo_fator_b, colunas[3]),
         rotulo_parcela = rotulo(p$rotulo_parcela, colunas[4]),
         confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)))))
  textos <- clara::escrever_resultados(resultado)
  resumo <- resultado$resumo
  anova <- resultado$anova
  pares <- resultado$pares
  erros <- resultado$erros
  pressupostos <- resultado$pressupostos
  efeito <- clara::medir_efeito(resultado)
  descritivos <- data.frame(
    as.character(resumo[[1]]), as.character(resumo[[2]]), n = resumo$n,
    `Média` = resumo$media, DP = resumo$dp, check.names = FALSE)
  names(descritivos)[1:2] <- c(resultado$nomes$rotulo_fator_a, resultado$nomes$rotulo_fator_b)
  if (is.element("letra", names(resumo))) descritivos$Letras <- unname(resumo$letra)
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*F*, *p*).
    narrativa = gsub("*", "", paste(textos$amostra, textos$teste, textos$misto, textos$efeito,
                                    textos$comparacoes), fixed = TRUE),
    descritivos = descritivos,
    tabela = data.frame(
      Fonte = anova$fonte, GL = anova$gl, SQ = anova$sq, QM = anova$qm, F = anova$f,
      `p-valor` = anova$p, check.names = FALSE),
    comparacoes = data.frame(
      Fator = pares$fator, `Dentro de` = ifelse(is.na(pares$dentro_de), "média sobre o outro", pares$dentro_de),
      `Comparação` = pares$comparacao, `Diferença` = pares$diferenca,
      `IC inferior` = pares$ic_inf, `IC superior` = pares$ic_sup, `p ajustado` = pares$p_ajustado,
      check.names = FALSE),
    grafico = clara::grafico_interacao(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = ifelse(is.na(pressupostos$p), pressupostos$leitura,
                         paste0(trilha_p(pressupostos$p), ": ", pressupostos$leitura)), check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Linhas excluídas", "Parcelas completas", "Parcelas incompletas, de fora",
                    "CV entre parcelas (%)", "CV entre subparcelas (%)",
                    paste(efeito$medida, efeito$efeito, sep = ": ")),
      Valor = c(resultado$amostra$excluidas, resultado$amostra$parcelas,
                resultado$amostra$parcelas_excluidas, erros$cv[1:2], efeito$valor)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

#' Teste de Friedman para k condições pareadas
#'
#' Compara três ou mais condições observadas nos mesmos indivíduos ou blocos,
#' pelos postos. É o motor dos projetos exportados até a 0.3.50; os números e as frases
#' são os de `clara::comparar_medianas()` com `individuo`. A base deve estar no
#' formato longo; o bloco sem todas as condições sai da análise.
#'
#' @param dados Um data.frame no formato longo.
#' @param p Lista com `resposta`, `condicao`, `bloco`, `ajuste_p` (`"holm"`,
#'   `"bonferroni"` ou `"bh"`) e `nivel_confianca`. Opcionais: `rotulo_resposta`
#'   e `rotulo_grupos`.
#' @return Lista com narrativa, tabela, comparações, gráfico e diagnóstico.
#' @export
trilha_friedman <- function(dados, p) {
  resultado <- trilha_repetidas_clara(clara::comparar_medianas, dados, p, p$condicao, p$bloco,
                                      ajuste_p = as.character(trilha_ou(p$ajuste_p, "holm")))
  textos <- clara::escrever_resultados(resultado)
  alfa <- 1 - resultado$nomes$confianca
  pares <- resultado$pares
  pressupostos <- resultado$pressupostos
  efeito <- unname(resultado$teste$x2) / (resultado$amostra$individuos * resultado$teste$gl)
  list(
    narrativa = gsub("*", "", paste(textos$amostra, textos$teste, textos$efeito, textos$comparacoes), fixed = TRUE),
    tabela = data.frame(
      `Qui-quadrado de Friedman` = unname(resultado$teste$x2),
      `Graus de liberdade` = unname(resultado$teste$gl),
      `p-valor` = resultado$teste$p,
      `Condições` = nrow(resultado$resumo),
      `Blocos completos` = resultado$amostra$individuos,
      check.names = FALSE),
    comparacoes = data.frame(
      Par = pares$comparacao, `Diferença dos postos médios` = pares$diferenca_postos,
      `p ajustado` = pares$p_ajustado,
      Leitura = ifelse(pares$p_ajustado < alfa, "Há evidência de diferença", "Sem evidência de diferença"),
      check.names = FALSE),
    grafico = clara::grafico_medianas(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = pressupostos$pressuposto,
      Resultado = sprintf("%s: %s", trilha_num(pressupostos$valor), pressupostos$leitura), check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Linhas excluídas", "Blocos completos", "W de Kendall"),
      Valor = c(resultado$amostra$excluidas, resultado$amostra$individuos, efeito)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

#' Teste de McNemar para duas respostas binárias pareadas
#'
#' Compara proporções em duas medições feitas nas mesmas unidades, como antes e
#' depois ou dois métodos aplicados ao mesmo indivíduo.
#'
#' @param dados Um data.frame, com uma linha por par.
#' @param p Lista com `variavel_1`, `variavel_2` e `correcao`. Opcionais:
#'   `frequencia` (coluna das contagens), `evento`, `teste_usado`
#'   (`"qui_quadrado"` ou `"exato"`) e `hipotese` (`"bilateral"`, `"maior"` ou
#'   `"menor"`: o evento na segunda medição contra a primeira).
#' @return Lista com narrativa, tabela, gráfico e resultado do teste.
#' @export
trilha_mcnemar <- function(dados, p) {
  variavel_1 <- as.character(trilha_ou(p$variavel_1, ""))
  variavel_2 <- as.character(trilha_ou(p$variavel_2, ""))
  dados <- trilha_linhas_contadas(dados, p)
  trilha_colunas(dados, c(variavel_1, variavel_2))
  if (identical(variavel_1, variavel_2)) {
    stop("Escolha duas variáveis binárias diferentes.", call. = FALSE)
  }
  d <- dados[stats::complete.cases(dados[c(variavel_1, variavel_2)]), c(variavel_1, variavel_2), drop = FALSE]
  if (!nrow(d)) stop("Não há pares completos para o teste de McNemar.", call. = FALSE)
  antes <- as.character(d[[variavel_1]])
  depois <- as.character(d[[variavel_2]])
  niveis <- sort(unique(c(antes, depois)))
  if (length(niveis) != 2L) {
    stop("As duas respostas precisam compartilhar exatamente duas categorias.", call. = FALSE)
  }
  tabela_pares <- table(factor(antes, levels = niveis), factor(depois, levels = niveis))
  if (any(dim(tabela_pares) != 2L)) stop("O McNemar exige uma tabela 2 por 2.", call. = FALSE)
  teste <- stats::mcnemar.test(tabela_pares, correct = isTRUE(p$correcao))
  discordantes <- tabela_pares[1, 2] + tabela_pares[2, 1]
  # O teste e a hipótese que a tela escolheu. O qui-quadrado continua na frase.
  evento <- as.character(trilha_ou(p$evento, niveis[2]))
  outra <- setdiff(niveis, evento)
  ganharam <- tabela_pares[outra, evento]
  hipotese <- trilha_ou(p$hipotese, "bilateral")
  origem_p <- ""
  if (identical(p$teste_usado, "exato")) {
    lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[hipotese]]
    teste$p.value <- stats::binom.test(ganharam, discordantes, alternative = lado)$p.value
    origem_p <- " (p do teste exato)"
  } else if (!identical(hipotese, "bilateral")) {
    z <- (2 * ganharam - discordantes) / sqrt(discordantes)
    teste$p.value <- stats::pnorm(z, lower.tail = identical(hipotese, "menor"))
  }
  if (!identical(hipotese, "bilateral"))
    origem_p <- paste0(origem_p, sprintf(", na hipótese unilateral (%s %s em %s)", evento, hipotese, variavel_2))
  tabela <- as.data.frame.matrix(tabela_pares, stringsAsFactors = FALSE, check.names = FALSE)
  tabela <- data.frame(`Primeira medição` = rownames(tabela), tabela,
                       row.names = NULL, check.names = FALSE)
  names(tabela)[-1L] <- paste0("Segunda: ", names(tabela)[-1L])
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    proporcoes <- data.frame(
      Medição = c(variavel_1, variavel_2),
      Categoria = evento,
      `Proporção` = c(mean(antes == evento), mean(depois == evento)),
      check.names = FALSE
    )
    grafico <- ggplot2::ggplot(proporcoes, ggplot2::aes(x = .data$Medição, y = .data$Proporção, fill = .data$Medição)) +
      ggplot2::geom_col(show.legend = FALSE) +
      ggplot2::scale_fill_manual(values = c("#0F3B5F", "#2E7D8F")) +
      ggplot2::scale_y_continuous(labels = function(x) paste0(round(100 * x), "%"), limits = c(0, 1)) +
      ggplot2::theme_minimal(base_size = 12) +
      ggplot2::labs(title = paste("Proporção de", evento, "em duas medições pareadas"), x = NULL, y = "Proporção")
  }
  leitura <- if (teste$p.value < 1 - trilha_ou(p$confianca, 0.95)) {
    "Há evidência de mudança nas proporções marginais entre as duas medições."
  } else {
    "Não há evidência de mudança nas proporções marginais entre as duas medições."
  }
  list(
    narrativa = sprintf("O teste de McNemar comparou %d pares completos: qui-quadrado(1) = %s e %s%s. %s",
                        nrow(d), trilha_num(teste$statistic), trilha_p(teste$p.value), origem_p, leitura),
    tabela = tabela, grafico = grafico,
    pressupostos = data.frame(
      Verificação = c("Pares completos", "Resposta binária", "Independência entre pares"),
      Resultado = c(nrow(d), paste(niveis, collapse = " e "), "Depende do planejamento da coleta"),
      check.names = FALSE
    ),
    diagnosticos = data.frame(Indicador = c("Pares discordantes", "Correção de continuidade"),
                              Valor = c(discordantes, if (isTRUE(p$correcao)) "Usada" else "Não usada")),
    console = utils::capture.output(print(teste)), objeto = teste
  )
}

#' Correlação de Pearson ou de Spearman
#'
#' Mede quanto duas variáveis numéricas variam juntas. É o motor dos projetos
#' exportados até a 0.3.50; a tela e os projetos novos usam a ClaRa.
#'
#' @param dados Um data.frame, com uma linha por observação.
#' @param p Lista com `variavel_1`, `variavel_2` e `metodo` (`"pearson"` ou
#'   `"spearman"`). Opcionais: `hipotese` (`"bilateral"`, `"maior"` ou
#'   `"menor"`), `nivel_confianca`, `rotulo_1` e `rotulo_2`.
#' @return Lista com narrativa, tabela, gráfico, pressupostos e o teste.
#' @export
trilha_correlacao <- function(dados, p) {
  colunas <- as.character(c(trilha_ou(p$variavel_1, ""), trilha_ou(p$variavel_2, "")))
  trilha_colunas(dados, colunas)
  if (identical(colunas[1], colunas[2])) stop("Escolha duas variáveis diferentes.", call. = FALSE)
  d <- as.data.frame(dados[stats::complete.cases(dados[colunas]), colunas, drop = FALSE])
  if (!all(vapply(d, is.numeric, logical(1)))) stop("A correlação usa duas variáveis numéricas.", call. = FALSE)
  if (nrow(d) < 4L) stop("A correlação precisa de pelo menos quatro observações completas.", call. = FALSE)
  spearman <- identical(p$metodo, "spearman")
  hipotese <- as.character(trilha_ou(p$hipotese, "bilateral"))
  confianca <- as.numeric(trilha_ou(p$nivel_confianca, 0.95))
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  rotulos <- c(rotulo(p$rotulo_1, colunas[1]), rotulo(p$rotulo_2, colunas[2]))
  x <- d[[1]]; y <- d[[2]]; n <- nrow(d)
  # Com valores repetidos, o p do Spearman vem da distribuição t.
  empates <- anyDuplicated(x) > 0L || anyDuplicated(y) > 0L
  lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[hipotese]]
  teste <- if (spearman) stats::cor.test(x, y, method = "spearman", alternative = lado, exact = !empates) else
    stats::cor.test(x, y, method = "pearson", alternative = lado)
  coeficiente <- unname(teste$estimate)
  # O intervalo, sempre dos dois lados, pela transformação z de Fisher; no
  # Spearman, com o erro padrão de Bonett e Wright (2000).
  erro <- sqrt((if (spearman) 1 + coeficiente^2 / 2 else 1) / (n - 3))
  limites <- tanh(atanh(coeficiente) + c(-1, 1) * stats::qnorm((1 + confianca) / 2) * erro)
  simbolo <- if (spearman) "\u03c1" else "r"
  metodo <- if (spearman) "Spearman" else "Pearson"
  rotulo_ic <- sprintf("IC %s%%", format(100 * confianca, decimal.mark = ","))
  intervalo <- paste(trilha_num(limites[1]), "a", trilha_num(limites[2]))
  lado_texto <- c(bilateral = "", maior = " positiva", menor = " negativa")[[hipotese]]
  leitura <- if (teste$p.value < 1 - confianca) {
    sprintf("Há evidência de correlação %s.", if (coeficiente > 0) "positiva" else "negativa")
  } else {
    sprintf("Não há evidência de correlação%s.", lado_texto)
  }
  tabela <- data.frame(Variáveis = paste(rotulos, collapse = " e "), n = n,
                       Coeficiente = trilha_num(coeficiente), IC = intervalo,
                       p = trilha_p(teste$p.value), check.names = FALSE)
  names(tabela)[3:4] <- c(paste(simbolo, "de", metodo), rotulo_ic)
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    grafico <- ggplot2::ggplot(d, ggplot2::aes(x = .data[[colunas[1]]], y = .data[[colunas[2]]])) +
      ggplot2::geom_point(colour = "#2E7D8F", size = 2.2, alpha = 0.7) +
      ggplot2::theme_classic(base_size = 12) +
      ggplot2::labs(x = rotulos[1], y = rotulos[2])
    if (!spearman) grafico <- grafico +
      ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = FALSE, linetype = "dashed",
                           linewidth = 0.8, colour = "#0F3B5F")
  }
  pressupostos <- if (spearman) {
    data.frame(Verificação = c("Valores repetidos (empates)", "Forma da relação"),
               Resultado = c(if (empates) "Há; o p vem da distribuição t" else "Não há",
                             "Só sobe ou só desce: confira na dispersão"), check.names = FALSE)
  } else {
    normal <- vapply(d, function(v) if (n <= 5000L && length(unique(v)) > 1L)
      stats::shapiro.test(v)$p.value else NA_real_, numeric(1))
    data.frame(Verificação = c(paste("Normalidade de", rotulos, "(Shapiro-Wilk)"), "Forma da relação"),
               Resultado = c(ifelse(is.na(normal), "Não testada", vapply(normal, trilha_p, character(1))),
                             "Linha reta: confira na dispersão"), check.names = FALSE)
  }
  list(
    narrativa = sprintf("A correlação de %s entre %s e %s, em %d observações, foi %s = %s (%s: %s; %s%s). %s",
                        metodo, rotulos[1], rotulos[2], n, simbolo, trilha_num(coeficiente), rotulo_ic,
                        intervalo, trilha_p(teste$p.value),
                        if (identical(hipotese, "bilateral")) "" else ", teste unilateral", leitura),
    tabela = tabela, grafico = grafico, pressupostos = pressupostos,
    console = utils::capture.output(print(teste)), objeto = teste
  )
}

#' Curvas com nome
#'
#' Ajusta uma curva com nome. É o motor dos projetos exportados até a 0.3.50; os
#' números e as frases são os de `clara::modelar_curva()`.
#'
#' @param dados Um data.frame, com uma linha por observação.
#' @param p Lista com `resposta`, `preditor` e `curva` (`"potencia"`,
#'   `"von_bertalanffy"`, `"logistica"`, `"exponencial"`, `"logaritmica"` ou
#'   `"polinomial"`, esta com `grau`, 2 ou 3). Opcionais: `referencia` (só na
#'   potência, o valor de b para comparar), `nivel_confianca`, `rotulo_resposta` e `rotulo_preditor`.
#' @return Lista com narrativa, tabela, gráfico, pressupostos e o resultado.
#' @export
trilha_curva <- function(dados, p) {
  colunas <- as.character(c(trilha_ou(p$resposta, ""), trilha_ou(p$preditor, "")))
  trilha_colunas(dados, colunas)
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  referencia <- suppressWarnings(as.numeric(trilha_ou(p$referencia, NA_real_)))[1]
  resultado <- do.call(clara::modelar_curva, list(
    as.data.frame(dados), resposta = as.name(colunas[1]), preditor = as.name(colunas[2]),
    curva = as.character(p$curva),
    grau = if (identical(p$curva, "polinomial")) as.integer(trilha_ou(p$grau, 2L)),
    referencia = if (identical(p$curva, "potencia") && is.finite(referencia)) referencia,
    rotulo_resposta = rotulo(p$rotulo_resposta, colunas[1]),
    rotulo_preditor = rotulo(p$rotulo_preditor, colunas[2]),
    confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95))))
  textos <- clara::escrever_resultados(resultado)
  coeficientes <- resultado$coeficientes
  # Quatro algarismos significativos: o a da potência costuma ser minúsculo.
  numero <- function(x) vapply(x, function(v) formatC(v, digits = 4, format = "fg", flag = "#",
                                                       decimal.mark = ","), character(1))
  tabela <- data.frame(Parâmetro = coeficientes$parametro, Estimativa = numero(coeficientes$estimativa),
                       EP = numero(coeficientes$ep),
                       IC = paste(numero(coeficientes$ic_inf), "a", numero(coeficientes$ic_sup)),
                       check.names = FALSE)
  names(tabela)[4] <- sprintf("IC %s%%", format(100 * resultado$nomes$confianca, decimal.mark = ","))
  pressupostos <- resultado$pressupostos
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*b*, *p*).
    narrativa = gsub("*", "", paste(textos$teste, textos$equacao, textos$ajuste), fixed = TRUE),
    tabela = tabela,
    grafico = clara::grafico_dispersao(resultado, explicacao = FALSE),
    pressupostos = data.frame(Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
                              Resultado = vapply(pressupostos$p, trilha_p, character(1)), check.names = FALSE),
    console = utils::capture.output(print(summary(resultado$modelo))), objeto = resultado
  )
}

# As peças comuns das duas comparações de variâncias: a chamada da ClaRa com as
# escolhas da tela e o que os projetos exportados até a 0.3.50 mostram.
trilha_variancias <- function(dados, p, resposta, comparacao) {
  if (!is.numeric(dados[[resposta]])) stop("A resposta precisa ser numérica.", call. = FALSE)
  rotulo <- function(x, padrao) if (length(x) && nzchar(trimws(x[[1]]))) trimws(x[[1]]) else padrao
  alternativas <- c(two.sided = "bilateral", greater = "maior", less = "menor")
  alternativa <- as.character(trilha_ou(p$alternativa, "two.sided"))
  if (!is.element(alternativa, names(alternativas))) stop("Escolha uma hipótese alternativa válida.", call. = FALSE)
  com_grupos <- !is.null(comparacao$grupos)
  resultado <- do.call(clara::comparar_variancias, c(
    list(as.data.frame(dados), resposta = as.name(resposta)), comparacao,
    list(normalidade = !isFALSE(p$normalidade_usada),
         rotulo_resposta = rotulo(p$rotulo_resposta, resposta)),
    if (com_grupos) list(rotulo_grupos = rotulo(p$rotulo_grupos, as.character(comparacao$grupos))),
    list(confianca = as.numeric(trilha_ou(p$nivel_confianca, 0.95)),
         alternativa = alternativas[[alternativa]])))
  textos <- clara::escrever_resultados(resultado)
  resumo <- resultado$resumo
  efeito <- clara::medir_efeito(resultado)
  pressupostos <- resultado$pressupostos
  descritivos <- data.frame(
    n = resumo$n, `Média` = resumo$media, DP = resumo$dp, `DP: IC inferior` = resumo$dp_inf,
    `DP: IC superior` = resumo$dp_sup, `Variância` = resumo$variancia, `CV (%)` = resumo$cv, check.names = FALSE)
  if (com_grupos) descritivos <- stats::setNames(
    cbind(as.character(resumo[[1]]), descritivos), c(resultado$nomes$rotulo_grupos, names(descritivos)))
  list(
    # Sem o itálico do Markdown das frases da ClaRa (*F*, *p*).
    narrativa = gsub("*", "", trimws(paste(textos$amostra, textos$teste, textos$efeito, trilha_ou(textos$cv, ""),
                                           textos$conferencia)), fixed = TRUE),
    descritivos = descritivos,
    grafico = clara::grafico_boxplot(resultado, explicacao = FALSE),
    pressupostos = data.frame(
      Verificação = sprintf("%s (%s)", pressupostos$pressuposto, pressupostos$teste),
      Resultado = ifelse(is.na(pressupostos$p), pressupostos$leitura,
                         paste0(trilha_p(pressupostos$p), ": ", pressupostos$leitura)), check.names = FALSE),
    diagnosticos = data.frame(
      Indicador = c("Linhas excluídas", efeito$medida),
      Valor = c(resultado$amostra$excluidas, efeito$valor)),
    console = utils::capture.output(print(resultado)), objeto = resultado
  )
}

#' Uma variância contra um valor de referência
#'
#' Compara o desvio padrão de uma medida com um valor de referência. Os números e
#' as frases são os de `clara::comparar_variancias()` com `dp_referencia`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `variavel`, `desvio_hipotetico`, `alternativa`
#'   (`"two.sided"`, `"greater"` ou `"less"`) e `nivel_confianca`. Opcionais:
#'   `normalidade_usada` (`TRUE`, o padrão, usa o qui-quadrado; `FALSE`, o método
#'   de Bonett) e `rotulo_resposta`.
#' @return Lista com narrativa, tabelas, gráfico, pressupostos e o resultado.
#' @export
trilha_variancia_uma <- function(dados, p) {
  variavel <- as.character(trilha_ou(p$variavel, ""))
  trilha_colunas(dados, variavel)
  saida <- trilha_variancias(dados, p, variavel,
                             list(dp_referencia = as.numeric(trilha_ou(p$desvio_hipotetico, NA_real_))))
  teste <- saida$objeto$teste
  saida$tabela <- data.frame(
    `Desvio padrão` = teste$dp, `Desvio padrão de referência` = teste$dp_referencia,
    `DP: IC inferior` = teste$ic_inf, `DP: IC superior` = teste$ic_sup,
    Estatística = teste$estatistica, `Graus de liberdade` = teste$gl, `p-valor` = teste$p, check.names = FALSE)
  names(saida$tabela)[5] <- if (identical(teste$teste, "Bonett")) "z" else "Qui-quadrado"
  saida
}

#' Comparação das variâncias de dois grupos
#'
#' Compara a variação de uma medida em dois grupos. Os números e as frases são os
#' de `clara::comparar_variancias()` com `grupos`.
#'
#' @param dados Um data.frame.
#' @param p Lista com `resposta`, `grupo`, `alternativa` (`"two.sided"`,
#'   `"greater"` ou `"less"`) e `nivel_confianca`. Opcionais: `normalidade_usada`
#'   (`TRUE`, o padrão, usa o teste F; `FALSE`, o Levene centrado na mediana, com o
#'   intervalo de Bonett), `rotulo_resposta` e `rotulo_grupos`.
#' @return Lista com narrativa, tabelas, gráfico, pressupostos e o resultado.
#' @export
trilha_variancias_duas <- function(dados, p) {
  resposta <- as.character(trilha_ou(p$resposta, ""))
  grupo <- as.character(trilha_ou(p$grupo, ""))
  trilha_colunas(dados, c(resposta, grupo))
  saida <- trilha_variancias(dados, p, resposta, list(grupos = as.name(grupo)))
  teste <- saida$objeto$teste
  saida$tabela <- data.frame(
    `Comparação` = teste$comparacao, Teste = teste$teste, `Razão dos DP` = teste$razao_dp,
    `IC inferior` = teste$razao_dp_inf, `IC superior` = teste$razao_dp_sup,
    `Razão das variâncias` = teste$razao, F = teste$f, `GL numerador` = teste$gl1,
    `GL denominador` = teste$gl2, `p-valor` = teste$p, check.names = FALSE)
  saida
}

#' ANOVA de um fator
#'
#' Compara a media de uma variavel numerica entre tres ou mais grupos e devolve,
#' de uma vez, tudo o que um relatorio precisa: resumo por grupo com media e
#' desvio-padrao, tabela da ANOVA, tamanhos de efeito, comparacoes de Tukey com
#' letras de diferenca, testes de pressupostos, grafico de barras e a narrativa
#' em portugues.
#'
#' Linhas com dado faltante na resposta ou no fator sao removidas e **contadas**:
#' o numero aparece em `diagnosticos`. Nada some em silencio.
#'
#' @param dados Um data.frame com as observacoes individuais (uma linha por
#'   individuo, nao medias ja calculadas).
#' @param p Lista de parametros com, no minimo, `resposta` (a variavel numerica)
#'   e `fator` (a variavel de grupo). Aceita ainda `nivel_confianca` (padrao
#'   0,95), `titulo_grafico`, `rotulo_x`, `rotulo_y` e `tema`.
#' @return Lista com `narrativa`, `descritivos`, `tabela`, `comparacoes`,
#'   `grafico`, `pressupostos`, `diagnosticos`, `console` e `objeto`.
#' @seealso [trilha_letras_tukey()] para as letras de diferenca.
#' @examples
#' \dontrun{
#' resultado <- trilha_anova(
#'   dados_analise,
#'   list(resposta = "profundidade_m", fator = "especie")
#' )
#' resultado$grafico       # pontos com média (losango), IC e letras
#' resultado$descritivos   # media +- DP e letras
#' cat(resultado$narrativa)
#' }
#' @export
trilha_anova <- function(dados, p) {
  metodo <- match.arg(as.character(trilha_ou(p$metodo, "classica")), c("classica", "welch", "auto"))
  resposta <- p$resposta
  fator <- p$fator
  conf <- as.numeric(trilha_ou(p$nivel_confianca, 0.95))
  if (length(conf) != 1L || !is.finite(conf) || conf <= 0 || conf >= 1)
    stop("O nível de confiança precisa estar entre zero e um.", call. = FALSE)
  alfa <- 1 - conf
  texto_ou <- function(x, padrao) {
    x <- as.character(trilha_ou(x, ""))
    if (!length(x) || !nzchar(trimws(x[[1]]))) padrao else x[[1]]
  }
  trilha_colunas(dados, c(resposta, fator))
  if (!is.numeric(dados[[resposta]]))
    stop(sprintf("A resposta '%s' precisa ser numérica para a ANOVA.", resposta), call. = FALSE)
  if (identical(resposta, fator))
    stop("A resposta e o fator precisam ser variáveis diferentes.", call. = FALSE)

  preparo <- trilha_completos(dados, c(resposta, fator))
  d <- preparo$dados[c(resposta, fator)]
  names(d) <- c("resposta", "fator")
  d$fator <- droplevels(as.factor(d$fator))
  excluidos <- preparo$descartadas
  if (nlevels(d$fator) < 2L)
    stop("A ANOVA precisa de pelo menos dois grupos com dados.", call. = FALSE)
  if (any(table(d$fator) < 2L))
    stop("Cada grupo precisa de pelo menos duas observações.", call. = FALSE)

  modelo <- stats::aov(resposta ~ fator, data = d)
  resumo <- summary(modelo)[[1]]
  df_entre <- resumo$Df[1]; df_dentro <- resumo$Df[2]
  sq_entre <- resumo$`Sum Sq`[1]; sq_dentro <- resumo$`Sum Sq`[2]
  qm_entre <- resumo$`Mean Sq`[1]; qm_dentro <- resumo$`Mean Sq`[2]
  f_anova <- resumo$`F value`[1]; p_anova <- resumo$`Pr(>F)`[1]
  if (!is.finite(f_anova) || !is.finite(p_anova))
    stop("A ANOVA não forneceu resultado finito. Confira a variação da resposta nos grupos.", call. = FALSE)
  sq_total <- sq_entre + sq_dentro
  eta2 <- sq_entre / sq_total
  omega2 <- (sq_entre - df_entre * qm_dentro) / (sq_total + qm_dentro)

  niveis <- levels(d$fator)
  resumo_grupos <- do.call(rbind, lapply(niveis, function(nivel) {
    valores <- d$resposta[d$fator == nivel]
    n_grupo <- length(valores)
    margem <- if (n_grupo > 1L) {
      stats::qt(1 - (1 - conf) / 2, df = n_grupo - 1L) *
        stats::sd(valores) / sqrt(n_grupo)
    } else NA_real_
    data.frame(
      grupo = nivel, n = n_grupo, media = mean(valores),
      desvio = stats::sd(valores),
      ic_inferior = mean(valores) - margem,
      ic_superior = mean(valores) + margem,
      stringsAsFactors = FALSE
    )
  }))
  rownames(resumo_grupos) <- NULL

  tabela <- data.frame(
    `Fonte de variação` = c("Entre grupos (fator)", "Dentro dos grupos (resíduos)", "Total"),
    `Graus de liberdade` = c(df_entre, df_dentro, df_entre + df_dentro),
    `Soma de quadrados` = c(sq_entre, sq_dentro, sq_total),
    `Quadrado médio` = c(qm_entre, qm_dentro, NA_real_),
    `F` = c(f_anova, NA_real_, NA_real_),
    `p-valor` = c(p_anova, NA_real_, NA_real_),
    check.names = FALSE, stringsAsFactors = FALSE
  )

  levene <- if (requireNamespace("car", quietly = TRUE)) {
    tryCatch(car::leveneTest(resposta ~ fator, data = d, center = stats::median),
             error = function(e) NULL)
  } else NULL
  levene_p <- if (is.null(levene)) NA_real_ else as.numeric(levene[["Pr(>F)"]][1])
  recomendado <- if (is.na(levene_p) || levene_p < alfa) "welch" else "classica"
  metodo_usado <- if (metodo == "auto") recomendado else metodo
  post_teste <- if (metodo_usado == "welch") "Games-Howell" else "Tukey"
  motivo <- if (is.na(levene_p)) "Levene não forneceu resultado válido" else
    if (levene_p < alfa) "Levene apresentou evidência de variâncias diferentes" else
      "Levene não apresentou evidência para rejeitar a igualdade das variâncias"
  texto_metodo <- paste0(if (metodo == "auto") "Escolha automática: " else "Escolha explícita: ",
    if (metodo_usado == "welch") "ANOVA de Welch" else "ANOVA clássica", " com ", post_teste,
    ". ", motivo, "; alfa = ", trilha_num(alfa, 3L), ". ",
    if (metodo != "auto" && metodo != recomendado)
      "A escolha explícita difere da recomendação do diagnóstico. " else "",
    "Não rejeitar H0 no Levene não comprova igualdade das variâncias. ")
  aviso_comparacoes <- ""
  efeito_aviso <- ""
  efeito_df <- NULL
  if (metodo_usado == "welch") {
    if (any(!is.finite(resumo_grupos$desvio) | resumo_grupos$desvio <= 0))
      stop("Welch e Games-Howell precisam de variância positiva em cada grupo.", call. = FALSE)
    welch <- stats::oneway.test(resposta ~ fator, data = d, var.equal = FALSE)
    df_entre <- unname(welch$parameter[["num df"]]); df_dentro <- unname(welch$parameter[["denom df"]])
    f_anova <- unname(welch$statistic); p_anova <- welch$p.value
    tabela <- data.frame(`Fonte de variação` = c("Welch (numerador)", "Welch (denominador)"),
      `Graus de liberdade` = c(df_entre, df_dentro), `Soma de quadrados` = NA_real_,
      `Quadrado médio` = NA_real_, F = c(f_anova, NA_real_), `p-valor` = c(p_anova, NA_real_),
      check.names = FALSE)
    ef <- effectsize::F_to_omega2(f_anova, df_entre, df_dentro, ci = conf, alternative = "two.sided")
    eta2 <- NA_real_; omega2 <- ef$Omega2_partial[1]
    efeito_df <- data.frame(Medida = "Ômega quadrado aproximado (Welch)", Valor = omega2,
      IC_Inferior = ef$CI_low[1], IC_Superior = ef$CI_high[1])
    efeito_aviso <- paste("Aproximação: max(0, (F - 1) * gl1 / (F * gl1 + gl2 + 1)).",
      "O IC bilateral usa F não central e também é aproximado.",
      "Esta medida não é a decomposição clássica da variância explicada.")
    menores <- resumo_grupos$grupo[resumo_grupos$n < 6L]
    if (length(menores)) aviso_comparacoes <- paste0("Games-Howell: menos de seis observações em ",
      paste(menores, collapse = ", "), ". O cálculo foi mantido, mas requer cautela. ")
  }
  tukey <- tryCatch(stats::TukeyHSD(modelo, conf.level = conf), error = function(e) NULL)
  comparacoes <- if (is.null(tukey)) NULL else {
    bruto <- as.data.frame(tukey[[1]])
    saida <- data.frame(
      `Par comparado` = rownames(bruto),
      `Diferença estimada` = bruto$diff,
      `IC inferior` = bruto$lwr,
      `IC superior` = bruto$upr,
      `p ajustado` = bruto$`p adj`,
      `Evidência` = ifelse(bruto$`p adj` < alfa,
                           "Há evidência de diferença", "Sem evidência de diferença"),
      check.names = FALSE, stringsAsFactors = FALSE
    )
    rownames(saida) <- NULL
    saida
  }

  if (metodo_usado == "welch") {
    # Diferença sempre é o segundo grupo menos o primeiro, como no Tukey.
    combos <- utils::combn(seq_along(niveis), 2L)
    i <- combos[1, ]; j <- combos[2, ]
    v <- resumo_grupos$desvio^2 / resumo_grupos$n
    erro <- sqrt(v[i] + v[j])
    gl <- (v[i] + v[j])^2 / (v[i]^2 / (resumo_grupos$n[i] - 1) +
      v[j]^2 / (resumo_grupos$n[j] - 1))
    diferenca <- resumo_grupos$media[j] - resumo_grupos$media[i]
    margem <- stats::qtukey(conf, length(niveis), gl) * erro / sqrt(2)
    padj <- stats::ptukey(abs(diferenca) / erro * sqrt(2), length(niveis), gl, lower.tail = FALSE)
    comparacoes <- data.frame(`Par comparado` = paste0(niveis[j], "-", niveis[i]),
      `Diferença estimada` = diferenca, `IC inferior` = diferenca - margem,
      `IC superior` = diferenca + margem, `p ajustado` = padj,
      `Evidência` = ifelse(padj < alfa, "Há evidência de diferença", "Sem evidência de diferença"),
      check.names = FALSE)
  }
  # --- Letras de diferença ---------------------------------------------------
  # Os pares são reconstruídos a partir dos níveis, e não quebrando o nome
  # "b-a" no hífen: nomes de espécie podem conter hífen ou espaço.
  medias_por_grupo <- stats::setNames(resumo_grupos$media, resumo_grupos$grupo)
  letras <- if (!is.null(comparacoes) && length(niveis) > 1L) {
    combos <- utils::combn(niveis, 2L)
    posicao <- match(paste0(combos[2, ], "-", combos[1, ]), comparacoes[["Par comparado"]])
    trilha_letras_tukey(
      pares = combos[c(2L, 1L), , drop = FALSE],
      p_ajustado = comparacoes[["p ajustado"]][posicao],
      medias = medias_por_grupo, alfa = alfa
    )
  } else {
    stats::setNames(rep("a", length(niveis)), niveis)
  }
  resumo_grupos$letras <- unname(letras[resumo_grupos$grupo])

  formatar <- function(x, dig = 2L) vapply(
    x, function(v) if (is.na(v)) "-" else
      formatC(as.numeric(v), format = "f", digits = dig, decimal.mark = ","),
    character(1), USE.NAMES = FALSE
  )
  descritivos <- data.frame(
    Grupo = resumo_grupos$grupo,
    n = resumo_grupos$n,
    `Média ± DP` = paste(formatar(resumo_grupos$media), "±", formatar(resumo_grupos$desvio)),
    `IC da média` = ifelse(
      is.na(resumo_grupos$ic_inferior), "não estimável",
      sprintf("[%s; %s]", formatar(resumo_grupos$ic_inferior), formatar(resumo_grupos$ic_superior))
    ),
    `Diferença` = resumo_grupos$letras,
    check.names = FALSE, stringsAsFactors = FALSE
  )
  names(descritivos)[4] <- sprintf("IC %.0f%% da média", 100 * conf)

  residuos <- stats::residuals(modelo)
  shapiro <- if (length(residuos) >= 3L && length(residuos) <= 5000L) {
    tryCatch(stats::shapiro.test(residuos), error = function(e) NULL)
  } else NULL
  bartlett <- tryCatch(stats::bartlett.test(resposta ~ fator, data = d), error = function(e) NULL)

  estat <- function(x, campo) {
    if (is.null(x)) return(NA_real_)
    unname(as.numeric(x[[campo]][[1]]))
  }
  pressupostos <- data.frame(
    Pressuposto = c(
      "Normalidade dos resíduos (Shapiro-Wilk)",
      "Homogeneidade de variâncias (Levene, centro na mediana)",
      "Homogeneidade de variâncias (Bartlett — informação adicional)"
    ),
    `Estatística` = c(
      estat(shapiro, "statistic"),
      if (is.null(levene)) NA_real_ else suppressWarnings(as.numeric(levene[["F value"]][1])),
      estat(bartlett, "statistic")
    ),
    `p-valor` = c(
      estat(shapiro, "p.value"),
      if (is.null(levene)) NA_real_ else suppressWarnings(as.numeric(levene[["Pr(>F)"]][1])),
      estat(bartlett, "p.value")
    ),
    check.names = FALSE, stringsAsFactors = FALSE
  )

  diagnosticos <- data.frame(
    Indicador = c("n analisado", "Casos excluídos", "Grupos", "Eta quadrado (η²)", "Ômega quadrado (ω²)"),
    Valor = c(nrow(d), excluidos, nlevels(d$fator), eta2, omega2),
    check.names = FALSE
  )

  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    grafico_dados <- resumo_grupos
    grafico_dados$fator <- factor(grafico_dados$grupo, levels = niveis)
    cores <- rep(c("#0F3B5F", "#2E7D8F", "#62B6B7", "#E89B3C", "#E76F51"),
                 length.out = length(niveis))
    tema <- switch(
      texto_ou(p$tema, "minimal"),
      classic = ggplot2::theme_classic(base_size = 12),
      bw = ggplot2::theme_bw(base_size = 12),
      gray = ggplot2::theme_gray(base_size = 12),
      light = ggplot2::theme_light(base_size = 12),
      ggplot2::theme_minimal(base_size = 12)
    )
    # Pontos individuais com média (losango), IC e letras de Tukey. Em pontos,
    # a comparação é a posição, não o comprimento a partir do zero: o eixo Y
    # fica livre para se ajustar aos dados (Weissgerber et al., 2015). A letra
    # fica acima do maior entre o limite do IC e o ponto mais alto do grupo —
    # cálculo local, sem alterar resumo_grupos, que alimenta outras saídas.
    grafico_dados$y_max <- vapply(
      grafico_dados$grupo,
      function(g) max(d$resposta[d$fator == g]),
      numeric(1)
    )
    grafico_dados$y_letra <- pmax(grafico_dados$ic_superior, grafico_dados$y_max)
    grafico <- ggplot2::ggplot(grafico_dados, ggplot2::aes(x = fator)) +
      ggplot2::geom_jitter(
        data = d,
        ggplot2::aes(y = resposta, color = fator),
        width = 0.10, size = 2.2, alpha = 0.7, show.legend = FALSE
      ) +
      ggplot2::geom_errorbar(
        ggplot2::aes(ymin = ic_inferior, ymax = ic_superior),
        width = 0.15, linewidth = 0.8, color = "#0F3B5F"
      ) +
      ggplot2::geom_point(
        ggplot2::aes(y = media),
        shape = 18, size = 4.4, color = "#0F3B5F"
      ) +
      ggplot2::geom_text(
        ggplot2::aes(y = y_letra, label = letras),
        vjust = -0.9, fontface = "bold", size = 4.6, color = "#0F3B5F"
      ) +
      ggplot2::scale_color_manual(values = cores) +
      ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0.05, 0.12))) +
      tema +
      ggplot2::labs(
        title = texto_ou(p$titulo_grafico, sprintf("%s por %s", resposta, fator)),
        x = texto_ou(p$rotulo_x, fator),
        y = texto_ou(p$rotulo_y, resposta),
        subtitle = sprintf(
          "Pontos = observações; losango = média; hastes = IC %.0f%% da média\nMesma letra = sem evidência de diferença (%s)",
          100 * conf, post_teste
        )
      )
  }

  pares <- if (is.null(comparacoes)) character() else
    comparacoes[["Par comparado"]][comparacoes[["p ajustado"]] < alfa]

  # A narrativa não repete o que as tabelas ao lado já mostram.
  # As médias por grupo ficam no resumo por grupo, e os p de Shapiro-Wilk e
  # Levene, na tabela de pressupostos. Os projetos já
  # exportados usam este texto no Word.
  leitura_efeito <- if (is.na(eta2)) "-" else if (eta2 < 0.01) "muito pequeno" else
    if (eta2 < 0.06) "pequeno" else if (eta2 < 0.14) "médio" else "grande"

  narrativa <- paste0(
    sprintf(
      "A pergunta analisada foi se a média de '%s' difere entre os %d grupos de '%s' (%s). ",
      texto_ou(p$rotulo_y, resposta), nlevels(d$fator), texto_ou(p$rotulo_x, fator), paste(niveis, collapse = ", ")
    ),
    sprintf(
      "Entraram %d observações completas%s. ",
      nrow(d),
      if (excluidos > 0)
        sprintf(", depois de excluir %d linha(s) com dados faltantes na resposta ou no fator", excluidos)
      else " (nenhuma linha foi excluída por dados faltantes)"
    ),
    if (!is.na(p_anova) && p_anova < alfa)
      "Rejeitou-se H0 de igualdade das médias: "
    else
      "Não houve evidência suficiente para rejeitar H0 de igualdade das médias: ",
    sprintf("F(%s; %s) = %s, %s. ", trilha_num(df_entre, if (metodo_usado == "welch") 2L else 0L), trilha_num(df_dentro, if (metodo_usado == "welch") 2L else 0L), trilha_num(f_anova), trilha_p(p_anova)),
    if (metodo_usado == "welch") paste0("Ômega quadrado aproximado = ", trilha_num(omega2, 3L), ". ", efeito_aviso, " ") else sprintf(
      "O fator explicou %s%% da variação da resposta (η² = %s; ω² = %s), efeito %s pela convenção de Cohen. ",
      trilha_num(100 * eta2, 1L), trilha_num(eta2), trilha_num(omega2), leitura_efeito
    ),
    if (!is.na(p_anova) && p_anova < alfa) {
      if (length(pares))
        sprintf(
          paste0(
            "Entre os %d pares comparados por Tukey, houve evidência de diferença em %s. ",
            "A interpretação principal decorre da ANOVA global e do plano analítico definido antes da coleta, não de uma varredura de pares. "
          ),
          nrow(comparacoes), paste(pares, collapse = "; ")
        )
      else
        paste0(
          "Nenhum par isolado apresentou evidência de diferença no teste de Tukey — ",
          "situação possível quando o efeito global é modesto e o ajuste para comparações múltiplas é conservador. "
        )
    } else {
      "Isso não significa que as médias sejam iguais; significa que estes dados não permitiram detectar diferença. "
    },
    "As médias e dispersões de cada grupo estão no resumo por grupo; os testes de ",
    "normalidade dos resíduos e de homogeneidade de variâncias, na tabela de pressupostos, ",
    "que deve ser lida junto com os gráficos de resíduos e o Q-Q plot. ",
    "A ANOVA compara médias entre grupos observados; por si só, não estabelece relação de causa e efeito."
  )

  narrativa <- paste0(texto_metodo, aviso_comparacoes,
    gsub("Tukey", post_teste, narrativa, fixed = TRUE))

  console <- c(
    utils::capture.output(print(if (metodo_usado == "welch") welch else summary(modelo))),
    "",
    if (metodo_usado == "welch") utils::capture.output(print(comparacoes)) else
      if (is.null(tukey)) "Tukey HSD indisponível." else utils::capture.output(print(tukey)),
    "",
    if (is.null(shapiro)) "Shapiro-Wilk não calculado." else utils::capture.output(print(shapiro)),
    "",
    if (is.null(levene)) "Teste de Levene indisponível (pacote 'car' ausente)." else utils::capture.output(print(levene))
  )

  list(
    metodo = metodo, metodo_usado = metodo_usado, post_teste = post_teste,
    efeito_df = efeito_df, aviso_comparacoes = aviso_comparacoes,
    narrativa = narrativa,
    descritivos = descritivos,
    tabela = tabela,
    comparacoes = comparacoes,
    grafico = grafico,
    pressupostos = pressupostos,
    diagnosticos = diagnosticos,
    console = console,
    objeto = modelo
  )
}

#' Grafico de linhas
#'
#' Monta um grafico de linhas com o visual da Trilha. Antes de desenhar,
#' descarta as observacoes sem valor em X ou em Y e informa quantas foram: o
#' ggplot2 faria isso com um aviso discreto, e aqui a exclusao fica explicita.
#'
#' @param dados Um data.frame.
#' @param p Lista com `x` e `y` (nomes das colunas) e, opcionalmente, `grupo`
#'   para uma linha por categoria, `mostrar_pontos`, `espessura_linha`, `tema`,
#'   `posicao_legenda`, `titulo_grafico`, `rotulo_x` e `rotulo_y`.
#' @return Lista com `grafico` (objeto ggplot) e `observacoes` (quantas entraram
#'   e quantas foram descartadas).
#' @examples
#' \dontrun{
#' resultado <- trilha_linhas(
#'   dados_analise,
#'   list(x = "id", y = "comprimento_cm", grupo = "none", mostrar_pontos = TRUE)
#' )
#' resultado$grafico
#' resultado$observacoes
#' }
#' @export
trilha_linhas <- function(dados, p) {
  if (!requireNamespace("ggplot2", quietly = TRUE)) stop("O pacote ggplot2 é necessário para o gráfico.", call. = FALSE)
  texto_ou <- function(x, padrao) {
    x <- as.character(trilha_ou(x, ""))
    if (!length(x) || !nzchar(trimws(x[[1]]))) padrao else x[[1]]
  }
  grupo <- trilha_ou(p$grupo, "none")
  # O ggplot2 descartaria as linhas incompletas com um aviso discreto. Aqui a
  # exclusão é explícita e contada, como na ANOVA.
  preparo <- trilha_completos(dados, c(p$x, p$y, if (!identical(grupo, "none")) grupo))
  dados <- preparo$dados
  if (!nrow(dados))
    stop("Nenhuma observação tem os dois eixos preenchidos; o gráfico ficaria vazio.", call. = FALSE)
  aes <- if (identical(grupo, "none")) {
    ggplot2::aes(x = .data[[p$x]], y = .data[[p$y]], group = 1)
  } else {
    ggplot2::aes(x = .data[[p$x]], y = .data[[p$y]], color = .data[[grupo]], group = .data[[grupo]])
  }
  camada_linha <- if (identical(grupo, "none")) {
    ggplot2::geom_line(
      linewidth = as.numeric(trilha_ou(p$espessura_linha, 1)), color = "#0F3B5F"
    )
  } else {
    ggplot2::geom_line(linewidth = as.numeric(trilha_ou(p$espessura_linha, 1)))
  }
  grafico <- ggplot2::ggplot(dados, aes) +
    camada_linha
  if (isTRUE(p$mostrar_pontos)) {
    grafico <- grafico + if (identical(grupo, "none")) {
      ggplot2::geom_point(size = 2.4, color = "#2E7D8F")
    } else {
      ggplot2::geom_point(size = 2.4)
    }
  }
  if (!identical(grupo, "none")) {
    cores <- rep(
      c("#0F3B5F", "#2E7D8F", "#62B6B7", "#E89B3C", "#E76F51"),
      length.out = length(unique(dados[[grupo]]))
    )
    grafico <- grafico + ggplot2::scale_color_manual(values = cores)
  }
  tema <- switch(
    texto_ou(p$tema, "minimal"),
    classic = ggplot2::theme_classic(base_size = 14),
    bw = ggplot2::theme_bw(base_size = 14),
    gray = ggplot2::theme_gray(base_size = 14),
    light = ggplot2::theme_light(base_size = 14),
    ggplot2::theme_minimal(base_size = 14)
  )
  grafico <- grafico +
    tema +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = 16, color = "#0F3B5F"),
      plot.subtitle = ggplot2::element_text(size = 12, color = "#495057"),
      axis.title = ggplot2::element_text(color = "#212529"),
      legend.position = texto_ou(p$posicao_legenda, "right"),
      legend.title = ggplot2::element_text(face = "bold")
    ) +
    ggplot2::labs(
      title = texto_ou(p$titulo_grafico, sprintf("%s ao longo de %s", p$y, p$x)),
      x = texto_ou(p$rotulo_x, p$x),
      y = texto_ou(p$rotulo_y, p$y),
      color = if (!identical(grupo, "none")) grupo else NULL
    )
  list(
    grafico = grafico,
    observacoes = data.frame(
      Indicador = c("Observações plotadas", "Descartadas por dados faltantes"),
      Valor = c(preparo$n, preparo$descartadas),
      check.names = FALSE
    )
  )
}

#' Teste qui-quadrado de independencia
#'
#' @param dados Um data.frame.
#' @param p Lista com `var_row` e `var_col`, ou `tabela` ja pronta.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `diagnosticos`, `console`
#'   e `objeto`.
#' @export
trilha_qui_quadrado <- function(dados, p) {
  if (!is.null(p$tabela)) {
    tab <- as.table(p$tabela)
  } else {
    trilha_colunas(dados, c(p$var_row, p$var_col))
    tab <- table(dados[[p$var_row]], dados[[p$var_col]], useNA = "no")
  }
  teste <- suppressWarnings(stats::chisq.test(tab, correct = isTRUE(p$yates)))
  tabela <- as.data.frame.matrix(tab, stringsAsFactors = FALSE)
  tabela <- cbind(Categoria = rownames(tabela), tabela, row.names = NULL)
  residuos <- as.data.frame.matrix(round(teste$stdres, 3), stringsAsFactors = FALSE)
  residuos <- cbind(Categoria = rownames(residuos), residuos, row.names = NULL)
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    dg <- as.data.frame(tab)
    names(dg) <- c("Linha", "Coluna", "Frequência")
    grafico <- ggplot2::ggplot(dg, ggplot2::aes(x = Linha, y = Frequência, fill = Coluna)) +
      ggplot2::geom_col(position = "dodge") +
      ggplot2::scale_fill_manual(values = c("#2E7D8F", "#E89B3C", "#62B6B7", "#E76F51")) +
      ggplot2::theme_minimal(base_size = 12)
  }
  list(
    narrativa = sprintf(
      "O teste qui-quadrado resultou em χ² = %s, gl = %s e %s.",
      trilha_num(teste$statistic), trilha_num(teste$parameter, 0L), trilha_p(teste$p.value)
    ),
    tabela = tabela, grafico = grafico, diagnosticos = residuos,
    console = utils::capture.output(print(teste)), objeto = teste
  )
}

# As contagens de cada categoria de uma variável: as digitadas na tela
# (`contagens`), as de uma coluna (`frequencia`) ou uma por linha.
# As linhas de uma tabela já contada ou digitada, repetidas pela contagem: uma
# linha por observação (ou por par), como os motores antigos esperam.
trilha_linhas_contadas <- function(dados, p) {
  if (!is.null(p$tabela_digitada)) dados <- p$tabela_digitada
  frequencia <- as.character(trilha_ou(p$frequencia, ""))
  if (!nzchar(frequencia)) return(dados)
  trilha_colunas(dados, frequencia)
  vezes <- as.numeric(dados[[frequencia]])
  vezes[is.na(vezes)] <- 0
  dados[rep(seq_len(nrow(dados)), vezes), , drop = FALSE]
}

trilha_contagens <- function(dados, p) {
  if (!is.null(p$contagens)) return(p$contagens)
  frequencia <- as.character(trilha_ou(p$frequencia, ""))
  trilha_colunas(dados, c(p$variavel, if (nzchar(frequencia)) frequencia))
  pesos <- if (nzchar(frequencia)) as.numeric(dados[[frequencia]]) else rep(1, nrow(dados))
  x <- as.character(dados[[p$variavel]])
  usar <- !is.na(x) & !is.na(pesos)
  contagens <- tapply(pesos[usar], factor(x[usar], levels = unique(x[usar])), sum)
  stats::setNames(as.numeric(contagens), names(contagens))
}

#' Uma proporcao com intervalo de confianca e teste binomial
#'
#' @param dados Um data.frame com uma variavel categórica.
#' @param p Lista com `variavel`, `sucesso`, `referencia`, `confianca`,
#'   `alternativa` e `desenho`; opcionais, `frequencia` (a coluna das
#'   contagens) ou `contagens` (as contagens prontas, com nomes).
#' @return Lista com narrativa, tabela, grafico, diagnosticos, console e objeto.
trilha_proporcao_uma <- function(dados, p) {
  if (!identical(p$desenho, "independente"))
    stop("Esta análise atende somente unidades independentes; pares, blocos e agrupamentos precisam de outro caminho.", call. = FALSE)
  contagens <- trilha_contagens(dados, p)
  if (!p$sucesso %in% names(contagens))
    stop("Escolha qual categoria representa o sucesso.", call. = FALSE)
  n <- sum(contagens)
  sucessos <- contagens[[p$sucesso]]
  outras <- setdiff(names(contagens), p$sucesso)
  outras <- if (length(outras) == 1L) outras else "Outras categorias"
  referencia <- as.numeric(p$referencia)
  confianca <- as.numeric(p$confianca)
  if (!is.finite(referencia) || referencia < 0 || referencia > 1)
    stop("A proporção de referência deve estar entre 0 e 1.", call. = FALSE)
  if (!is.finite(confianca) || confianca <= 0 || confianca >= 1)
    stop("O nível de confiança deve estar entre 0 e 1.", call. = FALSE)
  teste <- stats::binom.test(sucessos, n, p = referencia,
                             alternative = trilha_ou(p$alternativa, "two.sided"),
                             conf.level = confianca)
  proporcao <- sucessos / n
  tabela <- data.frame(
    Resultado = c(p$sucesso, outras),
    Contagem = c(sucessos, n - sucessos),
    `Proporção` = c(proporcao, 1 - proporcao),
    check.names = FALSE
  )
  diagnosticos <- data.frame(
    Indicador = c("Unidades válidas", "Sucessos", "Denominador", "Referência", "Método do IC e teste"),
    Valor = c(n, sucessos, n, referencia, "Binomial exato"),
    check.names = FALSE
  )
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    grafico <- ggplot2::ggplot(tabela, ggplot2::aes(x = .data$Resultado, y = .data$Proporção, fill = .data$Resultado)) +
      ggplot2::geom_col(show.legend = FALSE) +
      ggplot2::geom_hline(yintercept = referencia, linetype = 2, colour = "#E76F51") +
      ggplot2::scale_y_continuous(labels = function(z) paste0(round(100 * z), "%"), limits = c(0, 1)) +
      ggplot2::scale_fill_manual(values = c("#2E7D8F", "#62B6B7")) +
      ggplot2::theme_minimal(base_size = 12) +
      ggplot2::labs(x = NULL, y = "Proporção", title = "Uma proporção", subtitle = "Linha tracejada: proporção de referência")
  }
  list(
    narrativa = sprintf("Entre %.0f unidades independentes válidas, %.0f foram classificadas como %s (%s%%; IC de %d%%: %s a %s). Contra a referência de %s, o teste binomial exato %s.",
      n, sucessos, p$sucesso, trilha_num(100 * proporcao, 1L), round(100 * confianca),
      trilha_num(100 * teste$conf.int[1], 1L), trilha_num(100 * teste$conf.int[2], 1L),
      trilha_num(referencia, 3L), trilha_p(teste$p.value)),
    tabela = tabela, grafico = grafico, diagnosticos = diagnosticos,
    console = utils::capture.output(print(teste)), objeto = teste
  )
}

#' Comparacao entre duas proporcoes independentes
#'
#' @param dados Um data.frame com resposta binária e dois grupos independentes.
#' @param p Lista com `resposta`, `grupo`, `sucesso`, `confianca`, `correcao` e
#'   `desenho`. Opcionais: `frequencia` (coluna das contagens), `teste_usado`
#'   (`"qui_quadrado"` ou `"exato"`) e `hipotese` (`"bilateral"`, `"maior"` ou
#'   `"menor"`: o primeiro grupo contra o segundo).
#' @return Lista com narrativa, tabela, grafico, diagnosticos, console e objeto.
trilha_proporcao_duas <- function(dados, p) {
  if (!identical(p$desenho, "independente"))
    stop("Esta análise atende dois grupos independentes; pares, blocos e agrupamentos precisam de outro caminho.", call. = FALSE)
  dados <- trilha_linhas_contadas(dados, p)
  trilha_colunas(dados, c(p$resposta, p$grupo))
  d <- dados[stats::complete.cases(dados[c(p$resposta, p$grupo)]), c(p$resposta, p$grupo), drop = FALSE]
  resposta <- as.character(d[[p$resposta]])
  grupo <- as.character(d[[p$grupo]])
  niveis_resposta <- unique(resposta)
  # Os grupos na ordem dos níveis, a mesma da tela.
  niveis_grupo <- levels(droplevels(as.factor(d[[p$grupo]])))
  if (length(niveis_resposta) != 2L)
    stop("A resposta deve ter exatamente duas categorias válidas.", call. = FALSE)
  if (length(niveis_grupo) != 2L)
    stop("A comparação exige exatamente dois grupos independentes.", call. = FALSE)
  if (!p$sucesso %in% niveis_resposta)
    stop("Escolha qual categoria representa o sucesso.", call. = FALSE)
  contagens <- vapply(niveis_grupo, function(g) sum(grupo == g), numeric(1))
  sucessos <- vapply(niveis_grupo, function(g) sum(grupo == g & resposta == p$sucesso), numeric(1))
  if (any(contagens == 0)) stop("Cada grupo precisa ter ao menos uma unidade válida.", call. = FALSE)
  confianca <- as.numeric(p$confianca)
  if (!is.finite(confianca) || confianca <= 0 || confianca >= 1)
    stop("O nível de confiança deve estar entre 0 e 1.", call. = FALSE)
  teste <- stats::prop.test(sucessos, contagens, correct = isTRUE(p$correcao), conf.level = confianca)
  tab <- rbind(sucessos, contagens - sucessos)
  rownames(tab) <- c(p$sucesso, setdiff(niveis_resposta, p$sucesso))
  colnames(tab) <- niveis_grupo
  # O intervalo da diferença é sempre dos dois lados; a hipótese só muda o p.
  hipotese <- trilha_ou(p$hipotese, "bilateral")
  lado <- c(bilateral = "two.sided", maior = "greater", menor = "less")[[hipotese]]
  teste$p.value <- stats::prop.test(sucessos, contagens, correct = isTRUE(p$correcao),
                                    alternative = lado)$p.value
  fisher <- stats::fisher.test(tab, alternative = lado)
  proporcoes <- sucessos / contagens
  tabela <- data.frame(
    Grupo = niveis_grupo, Sucessos = sucessos, Denominador = contagens,
    `Proporção` = proporcoes, check.names = FALSE
  )
  esperado_minimo <- min(stats::chisq.test(tab, correct = FALSE)$expected)
  usar_fisher <- if (is.null(p$teste_usado)) esperado_minimo < 5 else identical(p$teste_usado, "exato")
  diagnosticos <- data.frame(
    Indicador = c("Diferença (primeiro − segundo)", "Menor frequência esperada", "Teste de Fisher (p)", "Método principal"),
    Valor = c(proporcoes[1] - proporcoes[2], esperado_minimo, fisher$p.value,
              if (usar_fisher) "Teste exato de Fisher para o p; teste de duas proporções para IC" else if (isTRUE(p$correcao)) "Teste de duas proporções com correção de continuidade" else "Teste de duas proporções sem correção de continuidade"),
    check.names = FALSE
  )
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    grafico <- ggplot2::ggplot(tabela, ggplot2::aes(x = .data$Grupo, y = .data$Proporção, fill = .data$Grupo)) +
      ggplot2::geom_col(show.legend = FALSE) +
      ggplot2::scale_y_continuous(labels = function(z) paste0(round(100 * z), "%"), limits = c(0, 1)) +
      ggplot2::scale_fill_manual(values = c("#0F3B5F", "#E89B3C")) +
      ggplot2::theme_minimal(base_size = 12) +
      ggplot2::labs(x = NULL, y = "Proporção de sucesso", title = "Comparação entre duas proporções")
  }
  unilateral <- if (identical(hipotese, "bilateral")) "" else
    sprintf(" A hipótese é unilateral: proporção %s em %s.", hipotese, niveis_grupo[1])
  alerta <- if (usar_fisher) sprintf(" O p do teste exato de Fisher (%s) é a referência para a decisão; o intervalo da diferença continua sendo apresentado como aproximação.", trilha_p(fisher$p.value)) else ""
  list(
    narrativa = sprintf("A proporção de %s foi %s%% em %s e %s%% em %s; a diferença estimada (primeiro − segundo) foi %s ponto(s) percentual(is) (IC de %d%%: %s a %s). O teste de duas proporções %s.%s%s",
      p$sucesso, trilha_num(100 * proporcoes[1], 1L), niveis_grupo[1], trilha_num(100 * proporcoes[2], 1L), niveis_grupo[2],
      trilha_num(100 * (proporcoes[1] - proporcoes[2]), 1L), round(100 * confianca),
      trilha_num(100 * teste$conf.int[1], 1L), trilha_num(100 * teste$conf.int[2], 1L), trilha_p(teste$p.value), alerta, unilateral),
    tabela = tabela, grafico = grafico, diagnosticos = diagnosticos,
    console = c(utils::capture.output(print(teste)), "", "Teste exato de Fisher:", utils::capture.output(print(fisher))),
    objeto = list(teste_proporcoes = teste, fisher = fisher)
  )
}

#' Qui-quadrado de aderencia
#'
#' @param dados Um data.frame com uma variável categórica.
#' @param p Lista com `variavel`, `esperadas` e `desenho`; opcionais,
#'   `teste_usado`, `frequencia` e `contagens`.
#' @return Lista com narrativa, tabela, grafico, diagnosticos, console e objeto.
trilha_aderencia <- function(dados, p) {
  if (!identical(p$desenho, "independente"))
    stop("Esta análise atende unidades independentes; pares, blocos e agrupamentos precisam de outro caminho.", call. = FALSE)
  contagens <- trilha_contagens(dados, p)
  categorias <- names(contagens)
  if (length(categorias) < 2L) stop("A aderência exige ao menos duas categorias válidas.", call. = FALSE)
  esperadas <- as.numeric(p$esperadas[categorias])
  if (length(esperadas) != length(categorias) || any(!is.finite(esperadas)) || any(esperadas < 0))
    stop("Informe uma proporção esperada não negativa para cada categoria.", call. = FALSE)
  if (abs(sum(esperadas) - 1) > 1e-8)
    stop("As proporções esperadas devem somar 1 (ou 100%).", call. = FALSE)
  observadas <- unname(contagens)
  teste <- suppressWarnings(stats::chisq.test(observadas, p = esperadas))
  # O teste que a tela escolheu: com esperadas pequenas, o exato (duas
  # categorias) ou o p por Monte Carlo. O qui-quadrado continua na frase.
  teste_usado <- trilha_ou(p$teste_usado, "qui_quadrado")
  origem_p <- ""
  if (identical(teste_usado, "exato")) {
    teste$p.value <- stats::binom.test(observadas[1], sum(observadas), p = esperadas[1])$p.value
    origem_p <- " (p do teste binomial exato)"
  } else if (identical(teste_usado, "monte_carlo")) {
    set.seed(2026)
    sorteios <- stats::rmultinom(100000, size = sum(observadas), prob = esperadas)
    qui <- colSums((sorteios - teste$expected)^2 / teste$expected)
    teste$p.value <- (sum(qui >= teste$statistic - 1e-9) + 1) / 100001
    origem_p <- " (p por Monte Carlo)"
  }
  esperadas_n <- as.numeric(teste$expected)
  if (identical(teste_usado, "qui_quadrado") && is.null(p$razao) &&
      (any(esperadas_n < 1) || mean(esperadas_n < 5) > .2)) {
    stop("A aproximação qui-quadrado não é adequada: há frequência esperada menor que 1 ou mais de 20% das frequências esperadas são menores que 5. Reúna categorias de modo justificável ou use outro procedimento.", call. = FALSE)
  }
  tabela <- data.frame(
    Categoria = categorias, Observada = observadas, Esperada = esperadas_n,
    `Proporção esperada` = esperadas, check.names = FALSE
  )
  diagnosticos <- data.frame(
    Indicador = c("Unidades válidas", "Menor frequência esperada", "Regra de aproximação"),
    Valor = c(sum(observadas), min(esperadas_n), if (min(esperadas_n) < 5) "Aproximação qui-quadrado fragilizada" else "Frequências esperadas não menores que 5"),
    check.names = FALSE
  )
  grafico <- NULL
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    longo <- rbind(data.frame(Categoria = categorias, Tipo = "Observada", Frequência = observadas),
                   data.frame(Categoria = categorias, Tipo = "Esperada", Frequência = esperadas_n))
    grafico <- ggplot2::ggplot(longo, ggplot2::aes(x = .data$Categoria, y = .data$Frequência, fill = .data$Tipo)) +
      ggplot2::geom_col(position = "dodge") +
      ggplot2::scale_fill_manual(values = c("Observada" = "#2E7D8F", "Esperada" = "#E89B3C")) +
      ggplot2::theme_minimal(base_size = 12) +
      ggplot2::labs(x = NULL, y = "Frequência", title = "Contagens observadas e esperadas")
  }
  alerta <- if (min(esperadas_n) < 5) " Atenção: há frequência esperada menor que 5; interprete a aproximação com cautela." else ""
  list(
    narrativa = sprintf("O qui-quadrado de aderência comparou %.0f unidades independentes às proporções esperadas definidas pela pergunta: χ² = %s, gl = %d e %s%s.%s",
      sum(observadas), trilha_num(teste$statistic), as.integer(teste$parameter), trilha_p(teste$p.value), origem_p, alerta),
    tabela = tabela, grafico = grafico, diagnosticos = diagnosticos,
    console = utils::capture.output(print(teste)), objeto = teste
  )
}

#' Analise de componentes principais
#'
#' Roda `clara::explorar_semelhancas()` com `metodo = "pca"`: os números são os
#' da tela e os do Projeto R.
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis` (três ou mais) e `padronizar`; opcionais,
#'   `componentes_usadas`, `grupo` (só colore os pontos), `rotulos`, `eixos` e
#'   `setas`. Sem `componentes_usadas`, como nos registros antigos, vale o
#'   número da análise paralela, no mínimo 1.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `diagnosticos`, `console`
#'   e `objeto` (o modelo de `prcomp()`).
#' @export
trilha_pca <- function(dados, p) {
  variaveis <- unique(as.character(unlist(p$variaveis)))
  grupo <- as.character(trilha_ou(p[["grupo"]], ""))
  grupo <- grupo[nzchar(grupo)]
  trilha_colunas(dados, c(variaveis, grupo))
  rotulos <- unlist(p$rotulos)
  rotulos <- rotulos[intersect(variaveis, names(rotulos))]
  colunas <- as.call(c(as.name("c"), lapply(variaveis, as.name)))
  rodar <- function(componentes) do.call(clara::explorar_semelhancas, list(
    as.data.frame(dados), variaveis = colunas, metodo = "pca", padronizar = isTRUE(p$padronizar),
    componentes = componentes, rotulos = if (length(rotulos)) rotulos))
  componentes <- p$componentes_usadas
  if (is.null(componentes)) componentes <- max(1L, as.integer(rodar(1L)$retencao$componentes[1]))
  resultado <- rodar(as.integer(componentes))
  textos <- clara::escrever_resultados(resultado)
  variancia <- resultado$variancia
  cargas <- resultado$cargas[is.element(resultado$cargas$componente, paste0("CP", seq_len(componentes))), ]
  lidas <- unique(as.character(cargas$componente))
  diagnosticos <- data.frame(Variável = unname(resultado$nomes$rotulos[variaveis]), check.names = FALSE)
  for (cp in lidas) diagnosticos[[cp]] <- cargas$correlacao[cargas$componente == cp]
  diagnosticos[["Representação (%)"]] <- 100 * resultado$variaveis$representacao
  eixos <- as.integer(trilha_ou(p$eixos, c(1L, 2L)))
  rotulo_cores <- trilha_ou(unlist(p$rotulos)[grupo], grupo)
  if (length(rotulo_cores) && is.na(rotulo_cores)) rotulo_cores <- grupo
  list(
    # Sem o itálico do Markdown das frases da ClaRa.
    narrativa = gsub("*", "", trimws(paste(textos$amostra, textos$variancia, textos$cargas,
                                           textos$limites)), fixed = TRUE),
    tabela = data.frame(
      Componente = as.character(variancia$componente), Autovalor = variancia$autovalor,
      `Variância (%)` = 100 * variancia$proporcao, `Acumulada (%)` = 100 * variancia$acumulada,
      check.names = FALSE),
    grafico = do.call(clara::grafico_dispersao, c(
      list(resultado, eixos = eixos, setas = as.integer(trilha_ou(p$setas, 10L)), explicacao = FALSE),
      if (length(grupo)) list(colorir_por = as.name(grupo), rotulo_cores = unname(rotulo_cores)))),
    diagnosticos = diagnosticos,
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' Agrupamento hierarquico
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis`, `padronizar`, `distancia` (`"euclidiana"`,
#'   `"manhattan"`, `"bray_curtis"`, com `transformar`, ou `"jaccard"`), `ligacao` (`"ward"`, `"media"` ou `"completa"`),
#'   `numero_grupos_usado` e, opcionalmente, `grupo` (o grupo conhecido),
#'   `nomes` e `rotulos`. Os nomes dos registros antigos (`"euclidean"`,
#'   `"ward.D2"`, `numero_grupos`) continuam valendo.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `diagnosticos`, `console`
#'   e `objeto`, pela ClaRa.
#' @export
trilha_hca <- function(dados, p) trilha_agrupar(dados, p, "hierarquico")

#' Agrupamento por k-means
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis`, `padronizar`, `numero_grupos_usado` e,
#'   opcionalmente, `grupo` (o grupo conhecido), `setas` e `rotulos`.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `diagnosticos`, `console`
#'   e `objeto`, pela ClaRa.
#' @export
trilha_kmeans <- function(dados, p) trilha_agrupar(dados, p, "kmeans")

# O que os dois agrupamentos têm em comum: só a distância, a ligação e a figura
# mudam de um para o outro.
trilha_agrupar <- function(dados, p, metodo) {
  arvore <- identical(metodo, "hierarquico")
  variaveis <- unique(as.character(unlist(p$variaveis)))
  de_papel <- function(...) {
    x <- as.character(trilha_ou(..., ""))
    if (length(x) == 1L && !is.na(x) && !is.element(x, c("", "none"))) x
  }
  conhecido <- de_papel(p[["grupo"]])
  # No registro antigo, a coluna dos nomes vinha em variavel_rotulo.
  nomes <- de_papel(trilha_ou(p[["nomes"]], if (isTRUE(p$mostrar_rotulos)) p$variavel_rotulo))
  trilha_colunas(dados, c(variaveis, conhecido, nomes))
  # Os nomes do registro antigo eram os do dist() e do hclust().
  distancia <- as.character(trilha_ou(p$distancia, "euclidiana"))
  ligacao <- as.character(trilha_ou(p$ligacao, "ward"))
  distancia <- switch(distancia, euclidean = , euclidiana = "euclidiana", manhattan = "manhattan",
    bray_curtis = , jaccard = distancia,
    stop("A distância ", distancia, " saiu da Trilha: refaça a análise na tela, com a euclidiana ou ",
         "a de Manhattan.", call. = FALSE))
  ligacao <- switch(ligacao, ward.D2 = , ward = "ward", average = , media = "media",
    complete = , completa = "completa",
    stop("A ligação ", ligacao, " saiu da Trilha: refaça a análise na tela, com a de Ward, a média ou ",
         "a completa.", call. = FALSE))
  rotulos <- unlist(p$rotulos)
  rotulo_conhecido <- unname(rotulos[intersect(conhecido, names(rotulos))])
  rotulos <- rotulos[intersect(variaveis, names(rotulos))]
  de_especies <- arvore && is.element(distancia, c("bray_curtis", "jaccard"))
  resultado <- do.call(clara::formar_grupos, c(
    list(as.data.frame(dados), variaveis = as.call(c(as.name("c"), lapply(variaveis, as.name))),
         metodo = metodo, padronizar = if (!de_especies) isTRUE(p$padronizar), distancia = if (arvore) distancia,
         transformar = if (arvore && identical(distancia, "bray_curtis")) p$transformar,
         ligacao = if (arvore) ligacao, numero_grupos = as.integer(trilha_ou(p$numero_grupos_usado, trilha_ou(p$numero_grupos, 2L))),
         rotulos = if (length(rotulos)) rotulos),
    if (length(conhecido)) list(grupo_conhecido = as.name(conhecido), rotulo_conhecido = if (length(rotulo_conhecido)) rotulo_conhecido)))
  textos <- clara::escrever_resultados(resultado)
  observacoes <- as.data.frame(resultado$observacoes)
  tabela <- data.frame(Linha = observacoes$linha_da_base, Grupo = observacoes$grupo)
  if (length(nomes)) tabela <- cbind(Nome = as.character(dados[[nomes]])[tabela$Linha], tabela)
  avaliacao <- resultado$avaliacao
  # Os nomes só cabem até 80 pontas.
  if (nrow(observacoes) > 80L) nomes <- NULL
  list(
    # Sem o itálico do Markdown das frases da ClaRa.
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(
      textos$amostra, textos$quantos, textos$grupos, textos$perfil, textos$conhecido, textos$limites))), fixed = TRUE),
    tabela = tabela,
    grafico = if (!arvore) clara::grafico_dispersao(resultado, setas = as.integer(trilha_ou(p$setas, 5L)), explicacao = FALSE) else do.call(clara::grafico_dendrograma, c(
      list(resultado, explicacao = FALSE), if (length(nomes)) list(nomes_por = as.name(nomes)))),
    diagnosticos = data.frame(Grupos = avaliacao$numero_grupos, Silhueta = avaliacao$silhueta,
                              `Menor grupo (n)` = avaliacao$menor_grupo, check.names = FALSE),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

# As escolhas de distância na forma dos argumentos da ClaRa.
trilha_distancia <- function(p) {
  especies <- is.element(p$distancia, c("bray_curtis", "jaccard"))
  c(list(distancia = p$distancia),
    if (!especies) list(padronizar = isTRUE(p$padronizar)),
    if (identical(p$distancia, "bray_curtis")) list(transformar = p$transformar))
}

#' PCoA e NMDS: o mapa das distancias
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis`, `metodo` (`"pcoa"` ou `"nmds"`), `distancia`,
#'   `padronizar` ou `transformar`, conforme a distância, e `dimensoes`;
#'   opcionais, `grupo` (só colore os pontos), `contorno`, `eixos`, `setas` e
#'   `rotulos`.
#' @return Lista com `narrativa`, `tabela`, `grafico`, `diagnosticos`, `console`
#'   e `objeto`, pela ClaRa.
#' @export
trilha_escalonamento <- function(dados, p) {
  variaveis <- unique(as.character(unlist(p$variaveis)))
  grupo <- as.character(trilha_ou(p[["grupo"]], ""))
  grupo <- grupo[nzchar(grupo)]
  trilha_colunas(dados, c(variaveis, grupo))
  rotulos <- unlist(p$rotulos)
  rotulo_cores <- unname(rotulos[intersect(grupo, names(rotulos))])
  rotulos <- rotulos[intersect(variaveis, names(rotulos))]
  resultado <- do.call(clara::explorar_semelhancas, c(
    list(as.data.frame(dados), variaveis = as.call(c(as.name("c"), lapply(variaveis, as.name))), metodo = p$metodo),
    trilha_distancia(p),
    list(dimensoes = as.integer(p$dimensoes), rotulos = if (length(rotulos)) rotulos)))
  textos <- clara::escrever_resultados(resultado)
  cargas <- resultado$cargas
  eixos <- unique(as.character(cargas$componente))
  tabela <- data.frame(Variável = unname(resultado$nomes$rotulos[as.character(resultado$variaveis$variavel)]), check.names = FALSE)
  for (eixo in utils::head(eixos, p$dimensoes)) tabela[[eixo]] <- cargas$correlacao[as.character(cargas$componente) == eixo]
  list(
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$ajuste, textos$cargas, textos$limites))), fixed = TRUE),
    tabela = tabela,
    grafico = do.call(clara::grafico_dispersao, c(
      list(resultado, eixos = as.integer(trilha_ou(p$eixos, c(1L, 2L))), setas = as.integer(trilha_ou(p$setas, 8L)), explicacao = FALSE),
      if (length(grupo)) list(colorir_por = as.name(grupo), contorno = isTRUE(p$contorno),
                              rotulo_cores = if (length(rotulo_cores)) rotulo_cores else grupo))),
    diagnosticos = data.frame(Verificação = resultado$verificacoes$verificacao, Valor = resultado$verificacoes$valor,
                              Leitura = resultado$verificacoes$leitura, check.names = FALSE),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' PERMANOVA: comparar grupos por varias variaveis
#'
#' @param dados Um data.frame.
#' @param p Lista com `variaveis`, `grupo`, `distancia`, `padronizar` ou
#'   `transformar`, conforme a distância, `permutacoes` e `semente`; opcionais,
#'   `unidade`, `ajuste_p`, `setas` e `rotulos`.
#' @return Lista com `narrativa`, `tabela`, `comparacoes`, `grafico`,
#'   `diagnosticos`, `console` e `objeto` (o de `vegan::adonis2()`), pela ClaRa.
#' @export
trilha_permanova <- function(dados, p) {
  variaveis <- unique(as.character(unlist(p$variaveis)))
  unidade <- as.character(trilha_ou(p[["unidade"]], ""))
  unidade <- unidade[nzchar(unidade)]
  trilha_colunas(dados, c(variaveis, p$grupo, unidade))
  escritos <- unlist(p$rotulos)
  rotulo <- function(coluna) unname(escritos[intersect(coluna, names(escritos))])
  rotulos <- escritos[intersect(variaveis, names(escritos))]
  resultado <- do.call(clara::comparar_perfis, c(
    list(as.data.frame(dados), variaveis = as.call(c(as.name("c"), lapply(variaveis, as.name))), grupos = as.name(p$grupo)),
    if (length(unidade)) list(unidade = as.name(unidade)),
    if (length(unidade) && length(rotulo(unidade))) list(rotulo_unidade = rotulo(unidade)),
    if (length(rotulo(p$grupo))) list(rotulo_grupos = rotulo(p$grupo)),
    trilha_distancia(p),
    list(permutacoes = as.integer(trilha_ou(p$permutacoes, 999L)), semente = as.integer(trilha_ou(p$semente, 1L)),
         ajuste_p = trilha_ou(p$ajuste_p, "holm")),
    if (length(rotulos)) list(rotulos = rotulos)))
  textos <- clara::escrever_resultados(resultado)
  testes <- rbind(
    data.frame(Teste = "PERMANOVA", resultado$permanova[c("fonte", "gl", "sq", "f", "p")]),
    data.frame(Teste = "Dispersão", resultado$dispersao[c("fonte", "gl", "sq", "f", "p")]))
  names(testes) <- c("Teste", "Fonte", "GL", "SQ", "F", "p")
  list(
    narrativa = gsub("*", "", trimws(gsub(" +", " ", paste(textos$amostra, textos$teste, textos$efeito, textos$dispersao,
                                                           textos$conclusao, textos$comparacoes, textos$limites))), fixed = TRUE),
    tabela = testes,
    comparacoes = data.frame(Par = resultado$pares$comparacao, F = resultado$pares$f, `R²` = resultado$pares$r2,
                             `p corrigido` = resultado$pares$p_ajustado, check.names = FALSE),
    grafico = clara::grafico_dispersao(resultado, setas = as.integer(trilha_ou(p$setas, 8L)), explicacao = FALSE),
    diagnosticos = data.frame(Verificação = resultado$verificacoes$verificacao, Valor = resultado$verificacoes$valor,
                              Leitura = resultado$verificacoes$leitura, check.names = FALSE),
    console = utils::capture.output(print(resultado)), objeto = resultado$modelo
  )
}

#' Executar uma analise registrada na Trilha
#'
#' Cada vez que voce clica em "Adicionar aos resultados" na Trilha, a
#' configuracao daquela analise e congelada: qual base, quais variaveis, qual
#' nivel de confianca. Esta funcao pega essa configuracao e refaz a analise,
#' devolvendo tudo pronto para o relatorio.
#'
#' E a funcao que os scripts do projeto exportado chamam na ultima secao. Voce
#' raramente precisa dela para aprender: para isso, leia a PARTE 2 do script,
#' onde a analise aparece escrita passo a passo.
#'
#' @param execucao A configuracao congelada, lida de
#'   `metadados/registro_execucoes.rds`.
#' @param dados A base sobre a qual a analise roda.
#' @return Uma lista com os componentes da analise. Quais existem depende do
#'   metodo; na ANOVA, por exemplo: `narrativa`, `descritivos`, `tabela`,
#'   `comparacoes`, `grafico`, `pressupostos`, `diagnosticos` e `objeto` (o
#'   modelo do R, para quem quiser inspecionar).
#' @examples
#' \dontrun{
#' analises <- readRDS(file.path("metadados", "registro_execucoes.rds"))
#' resultado <- trilha_executar(analises[["execucao_0001"]], dados)
#' resultado$grafico
#' resultado$tabela
#' }
#' @export
trilha_executar <- function(execucao, dados = NULL) {
  p <- execucao$parametros
  tipo <- execucao$tipo
  if (identical(tipo, "grafico_linhas") &&
      (is.null(p$titulo_grafico) || !nzchar(trimws(as.character(p$titulo_grafico))))) {
    p$titulo_grafico <- execucao$titulo
  }
  resultado <- switch(
    tipo,
    descricao_exploratoria = trilha_descricao(dados, p),
    estatistica_descritiva = trilha_resumo_descritivo(dados, p),
    regressao_linear = trilha_regressao(dados, p, logistica = FALSE),
    regressao_multipla = trilha_regressao_multipla(dados, p),
    superficie = trilha_superficie(dados, p),
    doses = trilha_doses(dados, p),
    tendencia = trilha_tendencia(dados, p),
    regressao_logistica = trilha_regressao(dados, p, logistica = TRUE),
    regressao_poisson = trilha_regressao_contagem(dados, p, familia = "poisson"),
    regressao_binomial_negativa = trilha_regressao_contagem(dados, p, familia = "binomial_negativa"),
    teste_t_one_val = trilha_teste_t(dados, p),
    teste_t_two_ind = trilha_teste_t(dados, p),
    teste_t_paired = trilha_teste_t(dados, p),
    anova_um_fator = trilha_anova(dados, p),
    anova_mista_subamostras = trilha_anova_mista(dados, p),
    anova_medidas_repetidas = trilha_anova_medidas_repetidas(dados, p),
    parcelas_subdivididas = trilha_parcelas_subdivididas(dados, p),
    friedman = trilha_friedman(dados, p),
    anova_dois_fatores = trilha_anova_dois_fatores(dados, p),
    qui_quadrado_variancia = trilha_variancia_uma(dados, p),
    teste_f_variancias = trilha_variancias_duas(dados, p),
    grafico_linhas = trilha_linhas(dados, p),
    qui_quadrado = trilha_qui_quadrado(dados, p),
    proporcao_uma = trilha_proporcao_uma(dados, p),
    proporcao_duas = trilha_proporcao_duas(dados, p),
    qui_quadrado_aderencia = trilha_aderencia(dados, p),
    mcnemar = trilha_mcnemar(dados, p),
    correlacao = trilha_correlacao(dados, p),
    curva = trilha_curva(dados, p),
    pca = trilha_pca(dados, p),
    hca = trilha_hca(dados, p),
    kmeans = trilha_kmeans(dados, p),
    escalonamento = trilha_escalonamento(dados, p),
    permanova = trilha_permanova(dados, p),
    stop(sprintf("O tipo de execução '%s' ainda não possui replay no exportador integrado.", tipo), call. = FALSE)
  )
  resultado$execucao <- execucao
  class(resultado) <- c("resultado_catalyser", "list")
  resultado
}
