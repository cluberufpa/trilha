# Agrupar e sumarizar: a conferência e o código da etapa, que Preparar Bases
# Derivadas usa. O resultado tem uma linha por grupo.

agrupar_funcoes <- c(
  "Número de observações (n)" = "n",
  "Soma" = "soma",
  "Média" = "media",
  "Mediana" = "mediana",
  "Mínimo" = "minimo",
  "Máximo" = "maximo",
  "Desvio-padrão" = "desvio_padrao"
)

agrupar_bt <- function(x) {
  ok <- grepl("^[A-Za-z.][A-Za-z0-9._]*$", x) & !grepl("^\\.[0-9]", x)
  ifelse(ok, x, paste0("`", gsub("`", "\\\\`", x, fixed = TRUE), "`"))
}

agrupar_nome_saida <- function(variavel, funcao) {
  if (identical(funcao, "n")) return("n")
  paste0(variavel, "_", funcao)
}

agrupar_validar <- function(df, grupos, variaveis, funcoes) {
  if (!length(grupos)) return("Escolha pelo menos uma variável de agrupamento.")
  if (any(!grupos %in% names(df))) return("Uma variável de agrupamento não existe mais na base.")
  if (!length(funcoes)) return("Escolha pelo menos uma medida-resumo.")
  precisa_numerica <- any(funcoes != "n")
  if (precisa_numerica && !length(variaveis))
    return("Escolha pelo menos uma variável numérica para os resumos.")
  if (length(variaveis) && any(!variaveis %in% names(df)))
    return("Uma variável de resposta não existe mais na base.")
  nao_numericas <- variaveis[!vapply(df[variaveis], is.numeric, logical(1))]
  if (length(nao_numericas))
    return(sprintf("Estas variáveis não são numéricas: %s.", paste(nao_numericas, collapse = ", ")))
  NULL
}

agrupar_exprs_codigo <- function(variaveis, funcoes) {
  exprs <- character(0)
  if ("n" %in% funcoes) exprs <- c(exprs, "n = dplyr::n()")
  mapa <- c(soma = "sum", media = "mean", mediana = "median",
            minimo = "min", maximo = "max", desvio_padrao = "sd")
  for (v in variaveis) {
    for (f in intersect(names(mapa), funcoes)) {
      nome <- agrupar_bt(agrupar_nome_saida(v, f))
      coluna <- agrupar_bt(v)
      expressao <- if (f %in% c("minimo", "maximo")) {
        sprintf("if (all(is.na(%s))) NA_real_ else %s(%s, na.rm = TRUE)",
                coluna, mapa[[f]], coluna)
      } else {
        sprintf("%s(%s, na.rm = TRUE)", mapa[[f]], coluna)
      }
      exprs <- c(exprs, sprintf("%s = %s", nome, expressao))
    }
  }
  exprs
}
