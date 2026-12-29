# Registro de tratamentos + pipeline de preparo para a Trilha
# ---------------------------------------------------------------------------
# A ESPINHA do preparo de dados: uma trilha ORDENADA e capturavel de etapas.
# Cada TIPO de tratamento e uma entrada do registro `tratamentos`, com quatro
# funcoes puras (contrato):
#   rotulo(p)      -> texto curto para o chip da trilha
#   validar(df, p) -> NULL se OK, ou mensagem de erro (checa antes de aplicar)
#   aplicar(df, p) -> data.frame transformado (df -> df)
#   codigo(p)      -> string com o fragmento de codigo R equivalente
# O dataset ativo e o REPLAY do pipeline sobre os dados brutos (ordem LOGICA).

# --- Helpers puros -----------------------------------------------------------

trat_bt <- function(x) {
  ok <- grepl("^[A-Za-z.][A-Za-z0-9._]*$", x) & !grepl("^\\.[0-9]", x)
  ifelse(ok, x, paste0("`", x, "`"))
}

trat_num_txt <- function(x) {
  if (is.null(x) || length(x) == 0 || is.na(x)) return("0")
  format(x, scientific = FALSE, trim = TRUE)
}

trat_q <- function(v) paste(encodeString(as.character(v), quote = '"'), collapse = ", ")

# Mensagens comuns: dizem o que aconteceu e o que fazer.
trat_sem_coluna <- function(nomes) sprintf(paste(
  "Não existe a coluna '%s' nesta altura do preparo: outra etapa mudou o nome dela ou a retirou.",
  "Mude a ordem das etapas, ou remova esta e faça de novo com o nome atual."), paste(nomes, collapse = "', '"))
trat_nao_numerica <- function(nome) sprintf(
  "A coluna '%s' é de texto. Antes, use Variáveis e categorias > Definir tipos e escolha Número.", nome)
# O que impede usar a coluna como número, ou NULL.
trat_exigir_numero <- function(df, nome) {
  if (is.null(nome) || !length(nome) || !nzchar(nome)) return("Escolha uma coluna numérica.")
  if (!nome %in% names(df)) return(trat_sem_coluna(nome))
  if (!is.numeric(df[[nome]])) return(trat_nao_numerica(nome))
  if (all(is.na(df[[nome]]))) return(sprintf("A coluna '%s' só tem valores ausentes.", nome))
  NULL
}
trat_exigir_nome <- function(nome) if (is.null(nome) || !nzchar(trimws(nome))) "Dê um nome à coluna nova."

# Roda o código que vai para o projeto e devolve a base. Os tratamentos cujo
# resultado depende de detalhes (acento, ordem alfabética) usam esta função: a
# tela e o projeto não têm como divergir.
trat_rodar_codigo <- function(df, codigo) {
  ambiente <- new.env(parent = asNamespace("stats"))
  ambiente$dados <- df
  eval(parse(text = codigo), envir = ambiente)
  as.data.frame(ambiente$dados)
}

# O erro de uma fórmula, em português.
trat_erro_formula <- function(erro) {
  m <- conditionMessage(erro)
  nome <- sub(".*['‘’\"“]([^'‘’\"”]+)['‘’\"”].*", "\\1", m)
  if (grepl("object|objeto", m) && grepl("not found|não encontrado", m)) return(sprintf(
    "Não existe a coluna '%s'. Confira a escrita; nomes com espaço, acento ou parênteses vão entre crases: `Peso (g)`.", nome))
  if (grepl("could not find function|não foi possível encontrar a função", m)) return(sprintf("Não existe a função %s() no R básico. Confira a escrita.", nome))
  if (grepl("non-numeric|não-numérico|não numérico", m)) return("A fórmula usa uma coluna de texto. Antes, use Variáveis e categorias > Definir tipos e escolha Número.")
  if (grepl("unexpected|inesperado", m)) return("A fórmula está incompleta ou tem um sinal fora do lugar. Confira parênteses e operações; o decimal da fórmula é com ponto (0.5).")
  paste("A fórmula não pôde ser calculada:", m)
}

# O valor mais frequente. No empate, o menor (na ordem do sort(): números do
# menor para o maior, textos em ordem alfabética, fatores na ordem dos
# níveis), como o "most_frequent" do scikit-learn e o moda() / trilha_moda()
# do código exportado: a tela e o projeto chegam ao mesmo valor.
trat_moda <- function(x) {
  valores <- x[!is.na(x)]
  if (!length(valores)) return(NA)
  ux <- sort(unique(valores))
  ux[which.max(tabulate(match(valores, ux)))]
}

# Coluna numérica sem nenhum valor repetido: não há moda, e o empate escolheria
# o menor valor. Para números, a média ou a mediana dizem mais.
trat_sem_moda <- function(x) {
  valores <- x[!is.na(x)]
  is.numeric(x) && length(valores) > 1L && !anyDuplicated(valores)
}

# As categorias de uma coluna: na ordem do fator, se ela já é um; se não, em
# ordem alfabética (ou numérica), a que o R usaria sozinho.
trat_niveis <- function(x) levels(droplevels(as.factor(x)))

# As colunas que têm categorias para ordenar.
trat_cols_ordenaveis <- function(df, maximo = 50L) names(df)[vapply(df, function(x)
  (is.character(x) || is.factor(x) || is.logical(x)) &&
    length(trat_niveis(x)) >= 2L && length(trat_niveis(x)) <= maximo, logical(1))]

trat_cols_num <- function(df) names(df)[vapply(df, is.numeric, logical(1))]

trat_aplica_op <- function(x, op, limiar) {
  switch(op,
    ">=" = x >= limiar, ">" = x > limiar,
    "<=" = x <= limiar, "<" = x < limiar,
    x >= limiar)
}

# Fator de um prefixo SI (potencia de dez). Vazio/NULL = base (1).
trat_fator_si <- function(sim) {
  if (is.null(sim) || !nzchar(sim)) return(1)
  switch(sim,
    "p" = 1e-12, "n" = 1e-9, "µ" = 1e-6, "u" = 1e-6, "m" = 1e-3,
    "k" = 1e3, "M" = 1e6, "G" = 1e9, "T" = 1e12, 1)
}

# Operadores de filtro de linha (6 comparacoes).
trat_filtro_op <- function(x, op, v) {
  switch(op, ">=" = x >= v, ">" = x > v, "<=" = x <= v,
            "<" = x < v, "==" = x == v, "!=" = x != v, x == v)
}

trat_contingencia_codigo <- function(p) {
  linha <- trat_bt(p$linha)
  coluna <- trat_bt(p$coluna)
  linhas <- c(
    sprintf("dados <- dados |> dplyr::filter(!is.na(%s), !is.na(%s)) |> droplevels()", linha, coluna),
    sprintf(
      "dados <- dados |> dplyr::count(%s, %s, name = \"n\") |> tidyr::complete(%s, %s, fill = list(n = 0))",
      linha, coluna, linha, coluna
    )
  )
  if (!identical(p$percentual, "none")) {
    escopo <- switch(
      p$percentual,
      row = sprintf("dplyr::group_by(%s)", linha),
      col = sprintf("dplyr::group_by(%s)", coluna),
      total = NULL
    )
    if (!is.null(escopo)) linhas <- c(linhas, sprintf("dados <- dados |> %s", escopo))
    linhas <- c(
      linhas,
      "dados <- dados |> dplyr::mutate(percentual = 100 * n / sum(n))",
      if (!is.null(escopo)) "dados <- dados |> dplyr::ungroup()" else NULL
    )
  }
  paste(linhas, collapse = "\n")
}

# =============================================================================
# REGISTRO DE TRATAMENTOS
# =============================================================================

# A edição de variáveis também é uma etapa: pode suceder cálculos e limpeza.
trat_organizar_codigo <- function(p) {
  linhas <- strsplit(organizar_variaveis_codigo(p$renomear, p$tipos, p$recodes, p$selecionar, p$ordens,
    p$recodes_fator %||% character()), "\n", fixed = TRUE)[[1]]
  linhas[trimws(linhas) == "print(dados_organizados)"] <- "dados <- dados_organizados"
  linhas
}

trat_organizar_aplicar <- function(df, p) {
  ambiente <- new.env(parent = baseenv())
  ambiente$dados <- df
  eval(parse(text = trat_organizar_codigo(p)), envir = ambiente)
  as.data.frame(ambiente$dados)
}

# O que impede ordenar as categorias de uma coluna, ou NULL. Uma categoria fora
# da lista viraria NA em silêncio: a etapa para e diz qual é.
trat_ordem_impede <- function(x, niveis, nome) {
  if (is.numeric(x) || inherits(x, c("Date", "POSIXt"))) return(sprintf(paste(
    "A coluna '%s' é de números ou datas, que já têm a sua ordem.",
    "Se os números são só nomes de grupos, use antes Definir tipos e escolha Texto."), nome))
  if (length(niveis) < 2L || anyDuplicated(niveis)) return(sprintf(
    "Para ordenar '%s', são precisas duas ou mais categorias diferentes.", nome))
  fora <- setdiff(trat_niveis(x), niveis)
  if (length(fora)) return(sprintf(paste(
    "A ordem de '%s' não diz onde fica: %s. Outra etapa mudou as categorias.",
    "Remova esta etapa e ordene de novo."), nome, paste(fora, collapse = ", ")))
  NULL
}

trat_organizar_validar <- function(df, p) {
  mapa <- p$renomear %||% character()
  if (length(falta <- setdiff(names(mapa), names(df)))) return(trat_sem_coluna(falta))
  nomes <- names(df)
  nomes[match(names(mapa), nomes)] <- unname(mapa)
  usadas <- unique(c(names(p$recodes), names(p$tipos), names(p$ordens), p$selecionar))
  if (length(falta <- setdiff(usadas, nomes))) return(trat_sem_coluna(falta))
  if (!is.null(p$selecionar) && !length(p$selecionar)) return("Marque ao menos uma coluna.")
  tryCatch({
    if (length(p$ordens)) {
      antes <- trat_organizar_aplicar(df, p[setdiff(names(p), c("ordens", "selecionar"))])
      for (coluna in names(p$ordens)) {
        erro <- trat_ordem_impede(antes[[coluna]], p$ordens[[coluna]], coluna)
        if (!is.null(erro)) return(erro)
      }
    }
    trat_organizar_aplicar(df, p)
    NULL
  }, error = function(e) conditionMessage(e))
}

# As colunas em que uma etapa desfez a ordem das categorias: eram fator, numa
# ordem que não é a alfabética, e viraram texto.
trat_ordem_desfeita <- function(antes, depois, etapa) {
  mapa <- if (identical(etapa$tipo, "organizar")) etapa$params$renomear %||% character() else character()
  perdidas <- vapply(names(antes), function(nome) {
    x <- antes[[nome]]
    novo <- if (nome %in% names(mapa)) unname(mapa[[nome]]) else nome
    is.factor(x) && is.character(depois[[novo]]) && !identical(levels(x), levels(factor(levels(x))))
  }, logical(1))
  names(antes)[perdidas]
}

tratamentos <- list(
  organizar = list(
    rotulo = function(p) {
      itens <- character()
      if (length(p$renomear)) itens <- c(itens, paste0("Renomear ",
        paste(paste(names(p$renomear), "→", unname(p$renomear)), collapse = ", ")))
      if (length(p$tipos)) itens <- c(itens, paste0("Definir tipos: ",
        paste(paste(names(p$tipos), "→", unlist(p$tipos, use.names = FALSE)), collapse = ", ")))
      for (coluna in names(p$recodes)) {
        mapa <- p$recodes[[coluna]]
        itens <- c(itens, sprintf("Recodificar %s (%s)", coluna,
          paste(paste(names(mapa), "→", unname(mapa)), collapse = ", ")))
      }
      for (coluna in names(p$ordens)) itens <- c(itens,
        sprintf("Ordenar %s (%s)", coluna, paste(p$ordens[[coluna]], collapse = ", ")))
      if (!is.null(p$selecionar)) itens <- c(itens,
        paste0("Escolher colunas: ", paste(p$selecionar, collapse = ", ")))
      if (length(itens)) paste(itens, collapse = "; ") else "Organizar variáveis e categorias"
    },
    validar = trat_organizar_validar,
    aplicar = trat_organizar_aplicar,
    codigo = trat_organizar_codigo
  ),

  tratar_na = list(
    rotulo = function(p) {
      alvo <- if (identical(p$coluna, "__num__")) "colunas numéricas" else p$coluna
      met <- c(remover = "remover linhas", media = "imputar media",
               mediana = "imputar mediana", moda = "imputar moda",
               constante = "valor constante")[p$metodo]
      if (identical(p$metodo, "constante")) met <- paste("substituir por", trat_num_txt(p$valor))
      sprintf("Tratar NA de %s (%s)", alvo, met)
    },
    validar = function(df, p) {
      if (identical(p$coluna, "__num__")) {
        if (!length(trat_cols_num(df))) return("Não há coluna numérica para tratar. Se há números lidos como texto, use Definir tipos e escolha Número.")
      } else if (!p$coluna %in% names(df)) {
        return(trat_sem_coluna(p$coluna))
      }
      if (identical(p$metodo, "constante") && (is.null(p$valor) || is.na(p$valor)))
        return("Escreva o valor que vai no lugar dos ausentes.")
      if (p$metodo %in% c("media", "mediana") && !identical(p$coluna, "__num__") &&
          !is.numeric(df[[p$coluna]]))
        return(trat_nao_numerica(p$coluna))
      NULL
    },
    # Aviso que não impede a etapa (opcional no contrato): a moda numa
    # coluna numérica em que nenhum valor se repete.
    avisar = function(df, p) {
      if (!identical(p$metodo, "moda")) return(NULL)
      cols <- if (identical(p$coluna, "__num__")) trat_cols_num(df) else p$coluna
      sem_moda <- cols[vapply(cols, function(c) trat_sem_moda(df[[c]]), logical(1))]
      if (!length(sem_moda)) return(NULL)
      sprintf(paste("Em %s nenhum valor se repete: não há moda, e o menor valor foi usado.",
                    "Para números, prefira a mediana."), paste(sem_moda, collapse = ", "))
    },
    aplicar = function(df, p) {
      cols <- if (identical(p$coluna, "__num__")) trat_cols_num(df) else p$coluna
      if (identical(p$metodo, "remover")) {
        keep <- stats::complete.cases(df[, cols, drop = FALSE])
        return(df[keep, , drop = FALSE])
      }
      for (c in cols) {
        x <- df[[c]]
        imp <- switch(p$metodo,
          media     = mean(x, na.rm = TRUE),
          mediana   = stats::median(x, na.rm = TRUE),
          moda      = trat_moda(x),
          constante = p$valor)
        x[is.na(x)] <- imp
        df[[c]] <- x
      }
      df
    },
    codigo = function(p) {
      if (identical(p$metodo, "remover")) {
        if (identical(p$coluna, "__num__"))
          return("dados <- tidyr::drop_na(dados, dplyr::where(is.numeric))")
        return(sprintf("dados <- tidyr::drop_na(dados, %s)", trat_bt(p$coluna)))
      }
      fun <- switch(p$metodo,
        media     = "mean(., na.rm = TRUE)",
        mediana   = "median(., na.rm = TRUE)",
        moda      = "trat_moda(.)",
        constante = trat_num_txt(p$valor))
      if (identical(p$coluna, "__num__")) {
        sprintf("dados <- dados |> dplyr::mutate(dplyr::across(dplyr::where(is.numeric), ~ replace(., is.na(.), %s)))", fun)
      } else {
        col <- trat_bt(p$coluna)
        # replace() preserva a classe de datas e fatores, como a execução na IDE.
        sprintf("dados <- dados |> dplyr::mutate(%s = replace(%s, is.na(%s), %s))",
                col, col, col, sub("\\.", col, fun))
      }
    }
  ),

  dicotomizar = list(
    rotulo = function(p) {
      if (identical(p$origem, "numerica"))
        sprintf("Dicotomizar %s = (%s %s %s)", p$nome, p$coluna, p$operador, trat_num_txt(p$limiar))
      else
        sprintf("Dicotomizar %s = (%s em {%s})", p$nome, p$coluna, paste(p$niveis_1, collapse = ", "))
    },
    validar = function(df, p) {
      if (!is.null(trat_exigir_nome(p$nome))) return("Dê um nome à variável 0/1.")
      if (!p$coluna %in% names(df))
        return(trat_sem_coluna(p$coluna))
      if (identical(p$origem, "numerica")) {
        if (is.null(p$limiar) || is.na(p$limiar)) return("Escreva o limiar, em número.")
        return(trat_exigir_numero(df, p$coluna))
      } else {
        if (is.null(p$niveis_1) || !length(p$niveis_1)) return("Escolha ao menos uma categoria para virar 1.")
      }
      NULL
    },
    aplicar = function(df, p) {
      if (identical(p$origem, "numerica")) {
        x <- suppressWarnings(as.numeric(df[[p$coluna]]))
        df[[p$nome]] <- as.integer(trat_aplica_op(x, p$operador, p$limiar))
      } else {
        # Quem está sem a categoria continua ausente; não vira 0.
        x <- as.character(df[[p$coluna]])
        df[[p$nome]] <- ifelse(is.na(x), NA_integer_, as.integer(x %in% p$niveis_1))
      }
      df
    },
    codigo = function(p) {
      col <- trat_bt(p$coluna); nome <- trat_bt(p$nome)
      if (identical(p$origem, "numerica"))
        sprintf("dados <- dados |> dplyr::mutate(%s = as.integer(%s %s %s))",
                nome, col, p$operador, trat_num_txt(p$limiar))
      else
        sprintf("dados <- dados |> dplyr::mutate(%s = ifelse(is.na(%s), NA_integer_, as.integer(%s %%in%% c(%s))))",
                nome, col, col, trat_q(p$niveis_1))
    }
  ),

  padronizar = list(
    rotulo = function(p) {
      met <- c(zscore = "z-score: (x − média) ÷ desvio-padrão",
               centralizar = "x − média",
               normalizar = "0–1: (x − mínimo) ÷ (máximo − mínimo)")[p$metodo]
      sprintf("Padronizar '%s' (%s) -> %s", p$coluna, met, p$nome)
    },
    validar = function(df, p) {
      if (!is.null(m <- trat_exigir_nome(p$nome) %||% trat_exigir_numero(df, p$coluna))) return(m)
      x <- df[[p$coluna]]
      if (identical(p$metodo, "zscore") && !isTRUE(stats::sd(x, na.rm = TRUE) > 0))
        return("Todos os valores são iguais: não dá para calcular o escore z.")
      if (identical(p$metodo, "normalizar") && diff(range(x, na.rm = TRUE)) == 0)
        return("Todos os valores são iguais: não dá para normalizar de 0 a 1.")
      NULL
    },
    aplicar = function(df, p) {
      x <- suppressWarnings(as.numeric(df[[p$coluna]]))
      df[[p$nome]] <- switch(p$metodo,
        zscore      = (x - mean(x, na.rm = TRUE)) / stats::sd(x, na.rm = TRUE),
        centralizar = x - mean(x, na.rm = TRUE),
        normalizar  = (x - min(x, na.rm = TRUE)) / (max(x, na.rm = TRUE) - min(x, na.rm = TRUE)))
      df
    },
    codigo = function(p) {
      col <- trat_bt(p$coluna); nome <- trat_bt(p$nome)
      expr <- switch(p$metodo,
        zscore      = sprintf("(%s - mean(%s, na.rm = TRUE)) / sd(%s, na.rm = TRUE)", col, col, col),
        centralizar = sprintf("%s - mean(%s, na.rm = TRUE)", col, col),
        normalizar  = sprintf("(%s - min(%s, na.rm = TRUE)) / (max(%s, na.rm = TRUE) - min(%s, na.rm = TRUE))", col, col, col, col))
      sprintf("dados <- dados |> dplyr::mutate(%s = %s)", nome, expr)
    }
  ),

  binning = list(
    rotulo = function(p) {
      met <- c(igual = "amplitude igual", quantil = "por quantis")[p$metodo]
      sprintf("Classes de '%s' (%d, %s) -> %s", p$coluna, as.integer(p$n), met, p$nome)
    },
    validar = function(df, p) {
      if (!is.null(m <- trat_exigir_nome(p$nome) %||% trat_exigir_numero(df, p$coluna))) return(m)
      if (is.null(p$n) || is.na(p$n) || p$n < 2) return("Escolha ao menos 2 classes.")
      if (length(unique(df[[p$coluna]][!is.na(df[[p$coluna]])])) < 2L)
        return("Todos os valores são iguais: não há o que dividir em classes.")
      NULL
    },
    aplicar = function(df, p) {
      x <- suppressWarnings(as.numeric(df[[p$coluna]])); n <- as.integer(p$n)
      df[[p$nome]] <- if (identical(p$metodo, "quantil")) {
        br <- stats::quantile(x, probs = seq(0, 1, length.out = n + 1), na.rm = TRUE)
        cut(x, breaks = unique(br), include.lowest = TRUE)
      } else {
        cut(x, breaks = n, include.lowest = TRUE)
      }
      df
    },
    codigo = function(p) {
      col <- trat_bt(p$coluna); nome <- trat_bt(p$nome); n <- as.integer(p$n)
      if (identical(p$metodo, "quantil"))
        sprintf("dados <- dados |> dplyr::mutate(%s = cut(%s, breaks = unique(quantile(%s, probs = seq(0, 1, length.out = %d), na.rm = TRUE)), include.lowest = TRUE))",
                nome, col, col, n + 1L)
      else
        sprintf("dados <- dados |> dplyr::mutate(%s = cut(%s, breaks = %d, include.lowest = TRUE))",
                nome, col, n)
    }
  ),

  remover_duplicatas = list(
    rotulo = function(p) {
      if (is.null(p$colunas) || !length(p$colunas)) "Remover duplicatas (linhas idênticas)"
      else sprintf("Remover duplicatas por %s", paste(p$colunas, collapse = ", "))
    },
    validar = function(df, p) {
      falta <- setdiff(p$colunas %||% character(0), names(df))
      if (length(falta)) return(trat_sem_coluna(falta))
      NULL
    },
    aplicar = function(df, p) {
      if (is.null(p$colunas) || !length(p$colunas)) dplyr::distinct(df)
      else dplyr::distinct(df, dplyr::across(tidyselect::all_of(p$colunas)), .keep_all = TRUE)
    },
    codigo = function(p) {
      if (is.null(p$colunas) || !length(p$colunas)) "dados <- dplyr::distinct(dados)"
      else sprintf("dados <- dplyr::distinct(dados, %s, .keep_all = TRUE)",
                   paste(vapply(p$colunas, trat_bt, character(1)), collapse = ", "))
    }
  ),

  padronizar_texto = list(
    rotulo = function(p) {
      met <- c(squish = "remover espaços extras", minusculas = "minúsculas", maiusculas = "MAIÚSCULAS",
               titulo = "Iniciais Maiúsculas", hifen = "trocar hífen por espaço")[p$metodo]
      sprintf("Padronizar texto de '%s' (%s)", p$coluna, met)
    },
    validar = function(df, p) {
      if (!p$coluna %in% names(df)) return(trat_sem_coluna(p$coluna))
      NULL
    },
    aplicar = function(df, p) trat_rodar_codigo(df, tratamentos$padronizar_texto$codigo(p)),
    codigo = function(p) {
      col <- trat_bt(p$coluna)
      if (identical(p$metodo, "hifen")) return(sprintf(
        'dados <- dados |> dplyr::mutate(%s = stringr::str_squish(stringr::str_replace_all(as.character(%s), "-", " ")))', col, col))
      fun <- switch(p$metodo,
        squish = "stringr::str_squish", minusculas = "stringr::str_to_lower",
        maiusculas = "stringr::str_to_upper", titulo = "stringr::str_to_title")
      sprintf("dados <- dados |> dplyr::mutate(%s = %s(as.character(%s)))", col, fun, col)
    }
  ),

  # ---- Um valor que quer dizer "não medido" (0, 999, n/i) vira ausente --------
  marcar_ausente = list(
    rotulo = function(p) sprintf("Marcar como ausente o valor %s em %s", p$valor, p$coluna),
    validar = function(df, p) {
      if (is.null(p$coluna) || !p$coluna %in% names(df)) return(trat_sem_coluna(p$coluna %||% ""))
      if (is.null(p$valor) || !nzchar(trimws(p$valor))) return("Escreva o valor que quer dizer ausência: 0, 999, n/i...")
      x <- df[[p$coluna]]
      if (inherits(x, c("Date", "POSIXt"))) return("Este tratamento serve a números e textos. Numa data errada, corrija a planilha.")
      if (is.numeric(x) && is.na(importacao_ler_numero(p$valor))) return(sprintf("A coluna '%s' é numérica: escreva um número.", p$coluna))
      achou <- if (is.numeric(x)) x == importacao_ler_numero(p$valor) else as.character(x) == p$valor
      if (!any(achou, na.rm = TRUE)) return(sprintf("O valor %s não aparece em '%s' nesta altura do preparo.", p$valor, p$coluna))
      # O código não vê os dados: a etapa guarda se a coluna é numérica.
      if (!identical(isTRUE(p$numerica), is.numeric(x))) return("O tipo da coluna mudou depois desta etapa. Remova-a e faça de novo.")
      NULL
    },
    aplicar = function(df, p) trat_rodar_codigo(df, tratamentos$marcar_ausente$codigo(p)),
    codigo = function(p) {
      col <- trat_bt(p$coluna)
      if (isTRUE(p$numerica)) sprintf("dados <- dados |> dplyr::mutate(%s = replace(%s, %s %%in%% %s, NA))",
        col, col, col, trat_num_txt(importacao_ler_numero(p$valor)))
      else sprintf("dados <- dados |> dplyr::mutate(%s = replace(as.character(%s), %s %%in%% %s, NA))", col, col, col, trat_q(p$valor))
    }
  ),

  # ---- Calcular variável (expressão livre sobre as colunas) ------------------
  calcular = list(
    rotulo = function(p) sprintf("Calcular %s = %s", p$nome, p$expr),
    validar = function(df, p) {
      if (is.null(p$nome) || !nzchar(trimws(p$nome))) return("Dê um nome à variável calculada.")
      if (is.null(p$expr) || !nzchar(trimws(p$expr))) return("Escreva ou monte a fórmula.")
      val <- tryCatch(eval(parse(text = p$expr), envir = df, enclos = asNamespace("stats")), error = function(e) e)
      if (inherits(val, "error")) return(trat_erro_formula(val))
      if (!is.numeric(val) && !is.logical(val)) return("O resultado da fórmula precisa ser um número.")
      if (length(val) != nrow(df) && length(val) != 1L) return("A fórmula precisa dar um valor para cada linha, ou um só para todas.")
      NULL
    },
    aplicar = function(df, p) {
      val <- eval(parse(text = p$expr), envir = df, enclos = asNamespace("stats"))
      if (length(val) == 1L) val <- rep(val, nrow(df))
      df[[p$nome]] <- val
      df
    },
    codigo = function(p) sprintf("dados <- dados |> dplyr::mutate(%s = %s)", trat_bt(p$nome), p$expr)
  ),

  # ---- Reescalar por prefixo SI (dividir por potencia de dez) -----------------
  reescalar = list(
    rotulo = function(p) {
      divisor <- format(trat_fator_si(p$simbolo), scientific = FALSE,
        trim = TRUE, big.mark = ".", decimal.mark = ",")
      sprintf("Reescalar %s → %s (÷ %s)", p$coluna, p$nome, divisor)
    },
    validar = function(df, p) {
      trat_exigir_nome(p$nome) %||% trat_exigir_numero(df, p$coluna)
    },
    aplicar = function(df, p) {
      df[[p$nome]] <- suppressWarnings(as.numeric(df[[p$coluna]])) / trat_fator_si(p$simbolo)
      df
    },
    codigo = function(p) sprintf("dados <- dados |> dplyr::mutate(%s = %s / %s)",
                                 trat_bt(p$nome), trat_bt(p$coluna), trat_num_txt(trat_fator_si(p$simbolo)))
  ),

  # ---- Agrupar / sumarizar (base derivada reduzida) --------------------------
  agrupar_sumarizar = list(
    rotulo = function(p) {
      sprintf(
        "Agrupar por %s; resumir %s (%s)",
        paste(p$grupos, collapse = ", "),
        if (length(p$variaveis)) paste(p$variaveis, collapse = ", ") else "contagens",
        paste(p$funcoes, collapse = ", ")
      )
    },
    validar = function(df, p) {
      agrupar_validar(
        df,
        p$grupos %||% character(0),
        p$variaveis %||% character(0),
        p$funcoes %||% character(0)
      )
    },
    aplicar = function(df, p) {
      trat_rodar_codigo(df, tratamentos$agrupar_sumarizar$codigo(p))
    },
    codigo = function(p) {
      grupos <- paste(vapply(p$grupos, trat_bt, character(1)), collapse = ", ")
      exprs <- agrupar_exprs_codigo(p$variaveis, p$funcoes)
      linhas <- c(
        sprintf("dados <- dados |> dplyr::group_by(%s) |> dplyr::summarise(", grupos),
        paste0("  ", exprs, ","),
        "  .groups = \"drop\"",
        ")"
      )
      if (isTRUE(p$ordenar))
        linhas <- c(linhas, sprintf(
          "dados <- dados |> dplyr::arrange(%s)",
          paste(vapply(p$grupos, trat_bt, character(1)), collapse = ", ")
        ))
      paste(linhas, collapse = "\n")
    }
  ),

  # ---- Tabela de contingência em formato tidy -------------------------------
  contingencia = list(
    rotulo = function(p) {
      pct <- c(
        none = "somente contagens",
        row = "percentual por linha",
        col = "percentual por coluna",
        total = "percentual do total"
      )[[p$percentual %||% "none"]]
      sprintf("Contingência tidy: %s × %s (%s)", p$linha, p$coluna, pct)
    },
    validar = function(df, p) {
      if (is.null(p$linha) || !p$linha %in% names(df))
        return("Escolha uma variável válida para as linhas.")
      if (is.null(p$coluna) || !p$coluna %in% names(df))
        return("Escolha uma variável válida para as colunas.")
      if (identical(p$linha, p$coluna))
        return("As variáveis de linha e coluna precisam ser diferentes.")
      validos <- df[!is.na(df[[p$linha]]) & !is.na(df[[p$coluna]]), , drop = FALSE]
      if (length(unique(validos[[p$linha]])) < 2L ||
          length(unique(validos[[p$coluna]])) < 2L)
        return("A contingência exige pelo menos dois níveis válidos em cada variável.")
      if (!p$percentual %in% c("none", "row", "col", "total"))
        return("Tipo de percentual inválido.")
      NULL
    },
    aplicar = function(df, p) {
      tidy <- trat_rodar_codigo(df, trat_contingencia_codigo(p))
      # O qui-quadrado reconhece por aqui a base que já é uma contagem.
      attr(tidy, "trilha_contingencia") <- list(var_row = p$linha, var_col = p$coluna, freq = "n", percentual = p$percentual)
      tidy
    },
    codigo = trat_contingencia_codigo
  ),

  # ---- Filtrar linhas (por condicao numerica ou por niveis categoricos) ------
  filtrar = list(
    rotulo = function(p) {
      if (identical(p$origem, "numerica"))
        sprintf("Filtrar: manter %s %s %s", p$coluna, p$operador, trat_num_txt(p$valor))
      else
        sprintf("Filtrar: manter %s em {%s}", p$coluna, paste(p$niveis, collapse = ", "))
    },
    validar = function(df, p) {
      if (!p$coluna %in% names(df)) return(trat_sem_coluna(p$coluna))
      if (identical(p$origem, "numerica")) {
        if (is.null(p$valor) || is.na(p$valor)) return("Escreva o valor de comparação.")
        return(trat_exigir_numero(df, p$coluna))
      } else if (is.null(p$niveis) || !length(p$niveis)) return("Escolha ao menos uma categoria para manter.")
      NULL
    },
    aplicar = function(df, p) {
      if (identical(p$origem, "numerica")) {
        x <- suppressWarnings(as.numeric(df[[p$coluna]]))
        keep <- !is.na(x) & trat_filtro_op(x, p$operador, p$valor)
      } else {
        keep <- as.character(df[[p$coluna]]) %in% p$niveis
      }
      df[keep, , drop = FALSE]
    },
    codigo = function(p) {
      col <- trat_bt(p$coluna)
      if (identical(p$origem, "numerica"))
        sprintf("dados <- dados |> dplyr::filter(%s %s %s)", col, p$operador, trat_num_txt(p$valor))
      else
        sprintf("dados <- dados |> dplyr::filter(%s %%in%% c(%s))", col, trat_q(p$niveis))
    }
  ),

  # ---- Sortear subamostra aleatoria (simples ou n por grupo) ------------------
  # Base derivada de sorteio reprodutivel: a semente fixa garante que o app e
  # o codigo R exportado devolvem exatamente as mesmas linhas.
  sortear_amostra = list(
    rotulo = function(p) {
      if (is.null(p$coluna) || !nzchar(p$coluna))
        sprintf("Sortear %d linhas (semente %d)", as.integer(p$n), as.integer(p$semente))
      else
        sprintf("Sortear %d linhas por grupo de '%s' (semente %d)",
                as.integer(p$n), p$coluna, as.integer(p$semente))
    },
    validar = function(df, p) {
      n <- as.integer(p$n)
      if (is.null(p$n) || is.na(n) || n < 1L) return("Escreva quantas linhas sortear: 1 ou mais.")
      if (is.null(p$semente) || is.na(as.integer(p$semente))) return("Escreva a semente do sorteio, um número inteiro. Ex.: 42.")
      if (!is.null(p$coluna) && nzchar(p$coluna)) {
        if (!p$coluna %in% names(df))
          return(trat_sem_coluna(p$coluna))
        if (anyNA(df[[p$coluna]]))
          return("Há valores ausentes na coluna de grupos. Trate os dados faltantes antes de sortear.")
        contagens <- table(df[[p$coluna]])
        # Um filtro pode manter niveis do fator sem nenhuma linha restante.
        contagens <- contagens[contagens > 0L]
        if (!length(contagens)) return("A coluna de grupos está vazia.")
        pequenos <- contagens[contagens < n]
        if (length(pequenos))
          return(sprintf(
            "n = %d excede o tamanho do(s) grupo(s): %s. Reduza n ou escolha outra coluna.",
            n, paste(sprintf("%s (%d)", names(pequenos), as.integer(pequenos)), collapse = ", ")))
      } else if (nrow(df) < n) {
        return(sprintf("A base tem apenas %d linhas; n = %d excede o total.", nrow(df), n))
      }
      NULL
    },
    aplicar = function(df, p) {
      # set.seed dentro de aplicar: o replay e deterministico mesmo quando a
      # etapa e reordenada ou recalculada.
      set.seed(as.integer(p$semente))
      if (!is.null(p$coluna) && nzchar(p$coluna)) {
        df <- df |>
          dplyr::group_by(dplyr::across(tidyselect::all_of(p$coluna)), .drop = TRUE) |>
          dplyr::slice_sample(n = as.integer(p$n)) |>
          dplyr::ungroup()
      } else {
        df <- dplyr::slice_sample(df, n = as.integer(p$n))
      }
      as.data.frame(df)
    },
    codigo = function(p) {
      n <- as.integer(p$n)
      # O codigo exportado tambem confere os grupos: editar a entrada no R
      # nao deve criar um grupo NA ou truncar silenciosamente a subamostra.
      conferir <- if (!is.null(p$coluna) && nzchar(p$coluna)) c(
        "# Sorteamos apenas grupos presentes; faltantes precisam ser tratados antes.",
        "local({",
        sprintf("  grupos <- dados[[%s]]", encodeString(p$coluna, quote = '"')),
        '  if (anyNA(grupos)) stop("Há valores ausentes na coluna de grupos. Trate os dados faltantes antes de sortear.", call. = FALSE)',
        "  contagens <- table(grupos)",
        "  contagens <- contagens[contagens > 0L]",
        '  if (!length(contagens)) stop("A coluna de grupos está vazia.", call. = FALSE)',
        sprintf("  pequenos <- contagens[contagens < %d]", n),
        sprintf('  if (length(pequenos)) stop(sprintf("n = %d excede o tamanho do(s) grupo(s): %%s. Reduza n ou escolha outra coluna.",', n),
        '    paste(sprintf("%s (%d)", names(pequenos), as.integer(pequenos)), collapse = ", ")), call. = FALSE)',
        "})"
      ) else character()
      sorteio <- if (!is.null(p$coluna) && nzchar(p$coluna))
        sprintf("dados <- dados |> dplyr::group_by(%s, .drop = TRUE) |> dplyr::slice_sample(n = %d) |> dplyr::ungroup()",
                trat_bt(p$coluna), n)
      else
        sprintf("dados <- dados |> dplyr::slice_sample(n = %d)", n)
      paste(c(conferir, sprintf("set.seed(%d)", as.integer(p$semente)), sorteio), collapse = "\n")
    }
  )
)

# =============================================================================
# PIPELINE: replay + geracao do script de preparo
# =============================================================================

replay_pipeline <- function(base, pipeline, reg = tratamentos) {
  df <- base
  erros <- list()
  avisos <- list()
  for (i in seq_along(pipeline)) {
    et <- pipeline[[i]]
    if (!isTRUE(et$ativa)) next
    tt <- reg[[et$tipo]]
    if (is.null(tt)) { erros[[as.character(i)]] <- "tipo de tratamento desconhecido"; next }
    msg <- tryCatch(tt$validar(df, et$params), error = function(e) conditionMessage(e))
    if (!is.null(msg)) { erros[[as.character(i)]] <- msg; next }
    antes <- df
    df <- tryCatch(tt$aplicar(df, et$params),
                   error = function(e) { erros[[as.character(i)]] <<- conditionMessage(e); df })
    perdidas <- trat_ordem_desfeita(antes, df, et)
    if (length(perdidas)) avisos[[as.character(i)]] <- sprintf(
      "Esta etapa desfez a ordem das categorias de %s: elas voltaram à ordem alfabética. Ordene depois desta etapa.",
      paste(perdidas, collapse = ", "))
  }
  list(df = df, erros = erros, avisos = avisos)
}

gerar_script_preparo <- function(pipeline, info, reg = tratamentos, base_extra = NULL) {
  if (!is.null(base_extra) && nzchar(base_extra)) {
    linhas <- c(
      "# Script gerado pela Trilha - Preparação dos dados (trilha)",
      "# --- Base reorganizada (empilhar, alargar, separar) ---",
      base_extra,
      "dados <- dados_arrumados   # a base já vem arrumada",
      ""
    )
  } else {
    leitura <- preparo_leitura_linhas(info %||% list(excel_sheet = "SUA_ABA"), "dados")
    linhas <- c(
      "# Script gerado pela Trilha - Preparação dos dados (trilha)",
      "library(tidyverse)",
      "",
      "# 1. Dados de entrada (ajuste o caminho/aba se necessário)",
      leitura, ""
    )
  }
  ativos <- Filter(function(et) isTRUE(et$ativa), pipeline)
  if (!length(ativos)) {
    linhas <- c(linhas, "# (nenhuma etapa de preparo ainda)")
  }
  n <- 0L
  for (et in ativos) {
    tt <- reg[[et$tipo]]; if (is.null(tt)) next
    n <- n + 1L
    linhas <- c(linhas,
      sprintf("# Etapa %d: %s", n, tt$rotulo(et$params)),
      tt$codigo(et$params), "")
  }
  linhas <- c(linhas, "print(dados)")
  paste(linhas, collapse = "\n")
}

# =============================================================================
# DESENHO da trilha como SVG (renderiza ao vivo no modulo)
# =============================================================================

trat_xml_esc <- function(s) {
  s <- gsub("&", "&amp;", s, fixed = TRUE)
  s <- gsub("<", "&lt;",  s, fixed = TRUE)
  s <- gsub(">", "&gt;",  s, fixed = TRUE)
  gsub('"', "&quot;", s, fixed = TRUE)
}

trat_encurta <- function(s, n = 42) {
  if (nchar(s) > n) paste0(substr(s, 1, n - 1), "…") else s
}

desenhar_trilha_svg <- function(pipeline, erros = list(), reg = tratamentos, base_label = "dados brutos") {
  W  <- 340; bh <- 40; gap <- 10; x <- 10; bw <- W - 2 * x; ry <- 8
  y0 <- 8
  n  <- length(pipeline)
  total <- n + 1L
  H  <- y0 + total * (bh + gap) + 2

  cx <- function(txt, y, fill, accent, tcol, strike = FALSE, glyph = "") {
    dec <- if (strike) ' text-decoration="line-through"' else ""
    paste0(
      sprintf('<rect x="%d" y="%d" width="%d" height="%d" rx="%d" fill="%s" stroke="%s" stroke-width="1.5"/>',
              x, y, bw, bh, ry, fill, accent),
      sprintf('<rect x="%d" y="%d" width="6" height="%d" rx="3" fill="%s"/>', x, y, bh, accent),
      sprintf('<text x="%d" y="%d" font-family="Calibri, system-ui, sans-serif" font-size="14" font-weight="600" fill="%s"%s>%s%s</text>',
              x + 16, y + 25, tcol, dec, glyph, trat_xml_esc(txt)))
  }

  partes <- character(0)
  partes <- c(partes, cx(base_label, y0, "#0F3B5F", "#0F3B5F", "#FFFFFF"))

  if (n == 0) {
    y <- y0 + (bh + gap)
    partes <- c(partes, sprintf(
      '<rect x="%d" y="%d" width="%d" height="%d" rx="%d" fill="none" stroke="#B9C6CE" stroke-width="1.5" stroke-dasharray="5 4"/><text x="%d" y="%d" font-family="Calibri, system-ui, sans-serif" font-size="13" fill="#9AA7AE" font-style="italic">+ adicione um tratamento acima</text>',
      x, y, bw, bh, ry, x + 16, y + 25))
  } else {
    for (i in seq_len(n)) {
      et <- pipeline[[i]]
      rot <- tryCatch(reg[[et$tipo]]$rotulo(et$params), error = function(e) et$tipo)
      rot <- trat_encurta(sprintf("%d - %s", i, rot))
      y <- y0 + i * (bh + gap)
      err <- erros[[as.character(i)]]
      if (!is.null(err)) {
        partes <- c(partes, cx(rot, y, "#FDEDE8", "#E76F51", "#B23A22", glyph = "! "))
      } else if (!isTRUE(et$ativa)) {
        partes <- c(partes, cx(rot, y, "#F0F0F0", "#BBBBBB", "#8A8A8A", strike = TRUE))
      } else {
        partes <- c(partes, cx(rot, y, "#EAF2F3", "#2E7D8F", "#0F3B5F"))
      }
    }
  }

  paste0(sprintf('<svg viewBox="0 0 %d %d" width="100%%" xmlns="http://www.w3.org/2000/svg" role="img">', W, H),
         paste(partes, collapse = ""), '</svg>')
}

if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a)) b else a
