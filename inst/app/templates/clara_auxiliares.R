# As duas funções que uma receita de preparo pode usar e que não vêm de pacote.
# O exportador copia a definição para o roteiro e para o relatório quando a
# receita as chama (exportacao_clara_auxiliares).

# moda() ------------------------------------------------------------------
#
# O que faz: devolve o valor mais frequente de um vetor, ignorando os
#            ausentes. O R tem mean() e median(), mas não tem moda; esta
#            função preenche a lacuna quando a Trilha de Preparo imputa um
#            dado faltante pela moda.
#
# Argumentos:
#   x - um vetor de qualquer tipo (números, textos, fatores...)
#
# Exemplo:  moda(c("norte", "sul", "norte", NA))  ->  "norte"
#
moda <- function(x) {
  valores <- x[!is.na(x)]                                  # ignora os ausentes
  if (!length(valores)) return(NA)                         # tudo ausente: não há moda
  nomes <- names(sort(table(valores), decreasing = TRUE))  # contagem, da maior para a menor
  utils::type.convert(nomes[[1]], as.is = TRUE)            # devolve o valor no tipo original
}

# converter_datas() -------------------------------------------------------
#
# O que faz: converte uma coluna de texto em datas, aceitando dia-mês-ano
#            ou ano-mês-dia, com barra, traço ou ponto (12/09/2026,
#            2026-09-12, 12.09.2026). Datas já reconhecidas pelo R ou
#            importadas do Excel também passam. Valores que não forem datas
#            interrompem a conversão e são listados para correção nos dados
#            originais.
#
# Argumentos:
#   x - coluna a converter: Date, POSIXt, texto ou fator
#
# Retorna: um vetor da classe Date, com o mesmo comprimento de x.
#
converter_datas <- function(x) {

  # Preserva datas já reconhecidas; nas datas do Excel, retira o horário.
  if (inherits(x, "Date"))   return(x)
  if (inherits(x, "POSIXt")) return(as.Date(x, tz = "UTC"))

  # Remove espaços das extremidades e trata células vazias como dados ausentes.
  texto <- trimws(as.character(x))
  texto[texto == ""] <- NA_character_

  # dmy = dia, mês, ano; ymd = ano, mês, dia. O pacote reconhece os separadores.
  resultado <- lubridate::parse_date_time(
    texto,
    orders = c("dmy", "ymd"),
    quiet = TRUE,  # A mensagem sobre datas inválidas será apresentada abaixo.
    tz = "UTC"    # Mantém uma referência fixa de horário durante a conversão.
  )

  # Aceita algarismos, barras, traços e pontos; não ignora texto extra na célula.
  tem_texto_extra <- grepl("[^0-9/.-]", texto)
  # Detecta valores preenchidos que precisam ser corrigidos na origem.
  problema <- !is.na(texto) & (is.na(resultado) | tem_texto_extra)
  if (any(problema)) {
    # Lista os valores distintos para você localizar na planilha original.
    exemplos <- paste(unique(texto[problema]), collapse = ", ")
    stop(
      sprintf(
        paste0(
          "%d valor(es) não reconhecido(s) como data: %s. ",
          "Corrija esses valores nos dados originais. Use dia-mês-ano ou ano-mês-dia. ",
          "Nenhum valor desta coluna foi convertido."
        ),
        sum(problema), exemplos
      ),
      call. = FALSE
    )
  }

  # Devolve somente as datas, sem horário.
  as.Date(resultado, tz = "UTC")
}



