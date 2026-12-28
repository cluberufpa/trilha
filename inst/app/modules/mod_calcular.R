# Variável calculada e reescala por prefixo: as contas que Preparar Base
# Compartilhada e Preparar Bases Derivadas usam. A tela é a do preparo.

# Prefixos do Sistema Internacional (potências de mil).
calc_prefixos <- data.frame(
  simbolo = c("p", "n", "µ", "m", "", "k", "M", "G", "T"),
  nome    = c("pico", "nano", "micro", "mili", "(base)", "quilo", "mega", "giga", "tera"),
  fator   = c(1e-12, 1e-9, 1e-6, 1e-3, 1, 1e3, 1e6, 1e9, 1e12),
  stringsAsFactors = FALSE
)

# Rótulos amigáveis para o seletor de prefixo (ex.: "quilo  (k · 10^3)").
calc_prefixo_choices <- function() {
  rot <- ifelse(
    calc_prefixos$simbolo == "",
    "base  (× 1)",
    sprintf("%s  (%s · 10^%d)", calc_prefixos$nome, calc_prefixos$simbolo,
            as.integer(round(log10(calc_prefixos$fator))))
  )
  stats::setNames(calc_prefixos$simbolo, rot)
}

# Fator de um prefixo (10^n). Vetorizado; NA se símbolo desconhecido.
calc_fator <- function(simbolo) calc_prefixos$fator[match(simbolo, calc_prefixos$simbolo)]

# Escolhe o prefixo que traz a magnitude típica para a faixa [1, 1000).
# Usa a mediana dos valores absolutos não nulos.
calc_prefixo_auto <- function(x) {
  x <- suppressWarnings(as.numeric(x))
  x <- x[is.finite(x) & x != 0]
  if (!length(x)) return("")
  m <- stats::median(abs(x), na.rm = TRUE)
  if (!is.finite(m) || m <= 0) return("")
  e <- 3 * floor(log10(m) / 3)                       # expoente múltiplo de 3
  e <- max(-12, min(12, e))
  calc_prefixos$simbolo[which.min(abs(log10(calc_prefixos$fator) - e))]
}

# --- Suporte ao construtor GUIADO --------------------------------------------

# Funções externas oferecidas (envolvem a expressão): rótulo -> token.
calc_funcoes_choices <- c(
  "(nenhuma)"            = "nenhuma",
  "log natural (ln)"     = "ln",
  "log base 10"          = "log10",
  "raiz quadrada"        = "sqrt",
  "exponencial (e^x)"    = "exp",
  "valor absoluto"       = "abs"
)
# token -> nome da função em R.
calc_func_r <- c(ln = "log", log10 = "log10", sqrt = "sqrt", exp = "exp", abs = "abs")

# Operadores binários: rótulo -> símbolo R (ou "nenhum").
calc_ops_choices <- c(
  "(nenhum)"          = "nenhum",
  "somar  (+)"        = "+",
  "subtrair  (−)" = "-",
  "multiplicar  (×)" = "*",
  "dividir  (÷)"  = "/",
  "potência  (^)"  = "^"
)

# Cerca com crase nomes que não são identificadores R válidos.
calc_bt <- function(x) {
  ok <- grepl("^[A-Za-z.][A-Za-z0-9._]*$", x) & !grepl("^\\.[0-9]", x)
  ifelse(ok, x, paste0("`", x, "`"))
}

# Número -> texto sem notação científica (para entrar na fórmula).
calc_num_txt <- function(x) {
  if (is.null(x) || length(x) == 0 || is.na(x)) return("0")
  format(x, scientific = FALSE, trim = TRUE)
}

# Monta a expressão R do modo guiado: funcao( A op B ).
# b_tipo: "coluna" ou "numero". Devolve a string da fórmula (RHS do mutate).
calc_montar_expr <- function(funcao, a_col, op, b_tipo, b_col, b_num) {
  a <- calc_bt(a_col)
  if (identical(op, "nenhum") || op == "") {
    base <- a
  } else {
    b <- if (identical(b_tipo, "coluna")) calc_bt(b_col) else calc_num_txt(b_num)
    base <- sprintf("(%s %s %s)", a, op, b)
  }
  if (!identical(funcao, "nenhuma") && funcao != "" && funcao %in% names(calc_func_r)) {
    sprintf("%s(%s)", calc_func_r[[funcao]], base)
  } else {
    base
  }
}

# Avalia uma expressão (guiada ou livre) no ambiente do data.frame.
# Devolve um vetor do tamanho de nrow(df); recicla constantes.
calc_avaliar <- function(expr, df) {
  val <- eval(parse(text = expr), envir = df, enclos = baseenv())
  if (length(val) == 1L) val <- rep(val, nrow(df))
  val
}

# Valida a expressão ANTES de aplicar. Devolve NULL se OK, ou a mensagem.
calc_validar_expr <- function(nome, expr, df) {
  if (!nzchar(trimws(nome)))  return("Dê um nome à variável nova.")
  if (!nzchar(trimws(expr)))  return("A fórmula está vazia.")
  parsed <- tryCatch(parse(text = expr), error = function(e) e)
  if (inherits(parsed, "error"))
    return(paste0("Fórmula inválida: ", conditionMessage(parsed)))
  val <- tryCatch(calc_avaliar(expr, df), error = function(e) e)
  if (inherits(val, "error"))
    return(paste0("Não consegui calcular: ", conditionMessage(val),
                  " (confira os nomes das colunas)."))
  if (!is.numeric(val) && !is.logical(val))
    return("O resultado precisa ser numérico. Ajuste a fórmula.")
  if (length(val) != nrow(df))
    return(sprintf("O resultado tem %d valores, mas os dados têm %d linhas.",
                   length(val), nrow(df)))
  NULL
}
