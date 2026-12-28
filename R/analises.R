# Apoio das análises da Trilha
# -----------------------------------------------------------------------------
# As análises rodam na ClaRa, o pacote `clara`. Aqui ficam só as funções de
# apoio que a tela "ANOVA fatorial, DBC e DQL" e a receita de preparo usam. As
# contas em R comum que conferem a ClaRa vivem nos testes:
# inst/app/tests/apoio_contas_r_comum.R.

utils::globalVariables(c(
  ".data", "ic_inferior", "ic_superior", "fator_a", "fator_b", "letras", "resposta", "media"
))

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

