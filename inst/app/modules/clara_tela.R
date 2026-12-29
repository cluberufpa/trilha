# Núcleo comum das telas que rodam a ClaRa
# -----------------------------------------------------------------------------
# A regra das telas com ClaRa: a chamada que a tela roda é a que o Projeto R
# escreve. Cada tela monta o texto da chamada com a função do exportador
# (exportacao_<analise>_clara_chamada(item, "tela")) e o entrega a
# clara_tela_rodar(), que o avalia com a base da tela e devolve o pacote que
# todas as telas mostram: a chamada, o resultado, o tamanho de efeito, as
# frases e a versão da ClaRa. A figura principal segue a mesma regra, com
# exportacao_<analise>_clara_figura(item, "tela") e clara_tela_figura().
#
# Telas que usam este arquivo: ANOVA de um fator, ANOVA fatorial/DBC/DQL,
# ANCOVA, teste t (as três formas), regressão linear (uma reta ou uma por
# grupo; simples e múltipla), superfície de resposta, doses, tendência no tempo, correlação, ANOVA com subamostras,
# parcelas subdivididas, variâncias (uma e duas), contagens,
# curvas (as seis de modelar_curva()), PCA, agrupamentos, PCoA e NMDS, PERMANOVA, "Comparar curvas", logística,
# proporções, medianas (Mann-Whitney, Kruskal-Wallis e Wilcoxon pareado) e a
# descritiva, que não faz teste.

# Avalia o texto de uma chamada num ambiente que enxerga a ClaRa, com os
# objetos que ele cita (base, ou resultado nas figuras), e devolve o valor.
clara_tela_avaliar <- function(chamada, objetos) {
  ambiente <- list2env(objetos, parent = asNamespace("clara"))
  eval(parse(text = chamada, encoding = "UTF-8")[[1]], envir = ambiente)
}

# Roda a análise como o projeto vai rodar e devolve o que as telas mostram.
# `...` acrescenta campos próprios de uma tela (o tipo, o método usado). Na
# descrição dos dados e nas curvas não há tamanho de efeito: efeito = FALSE.
clara_tela_rodar <- function(chamada, df, parametros = NULL, ..., efeito = TRUE, casas = 2) {
  resultado <- tryCatch(clara_tela_avaliar(chamada, list(base = df)), error = function(e) {
    # A ClaRa diz o problema; o caminho na Trilha é este.
    if (!grepl("traço entre espaços", conditionMessage(e))) stop(e)
    stop(paste(conditionMessage(e), "Na Trilha: Preparar base compartilhada > Limpeza > Padronizar texto > Trocar hífen por espaço; depois, execute de novo."), call. = FALSE)
  })
  c(list(
    parametros = parametros,
    chamada = chamada,
    resultado = resultado,
    efeito = if (efeito) clara::medir_efeito(resultado),
    textos = clara::escrever_resultados(resultado, casas = casas),
    versao_clara = as.character(utils::packageVersion("clara"))
  ), list(...))
}

# Desenha a figura principal a partir do resultado: as linhas da figura vêm
# do exportador, sem a primeira linha ("resultado |>"), que entra aqui.
clara_tela_figura <- function(linhas, resultado) {
  clara_tela_avaliar(c("resultado |>", linhas), list(resultado = resultado))
}

# O R comum por trás de uma chamada: a mesma chamada, com
# mostrar_codigo = TRUE no fim, alinhado aos outros argumentos. Devolve as
# linhas que a ClaRa imprime.
clara_tela_codigo <- function(chamada, base) {
  recuo <- strrep(" ", regexpr("(", chamada[2], fixed = TRUE)[[1]])
  # Só as linhas que abrem um argumento; as de baixo de um c(...) ficam fora.
  linhas <- c(substring(chamada[2], nchar(recuo) + 1L),
              sub(paste0("^", recuo, "(?=[a-z_])"), "", chamada[-(1:2)], perl = TRUE))
  linhas <- linhas[grepl("^[a-z_]+\\s*=", linhas)]
  nomes <- sub("^([a-z_]+)\\s*=.*$", "\\1", linhas)
  largura <- max(nchar(c(nomes, "mostrar_codigo")))
  ultima <- length(chamada)
  chamada[ultima] <- sub("[)]$", ",", chamada[ultima])
  chamada <- c(chamada, sprintf("%s%-*s = TRUE)", recuo, largura, "mostrar_codigo"))
  utils::capture.output(invisible(clara_tela_avaliar(chamada, list(base = base))))
}

# As frases da ClaRa trazem o itálico do Markdown (*p*, *F*, *t*), que o
# Word mostra em itálico. Na tela, os asteriscos viram <em>.
clara_frases_html <- function(frases) {
  frases <- as.character(frases)
  texto <- htmltools::htmlEscape(paste(frases[nzchar(frases)], collapse = " "))
  htmltools::HTML(gsub("\\*([^* ][^*]*)\\*", "<em>\\1</em>", texto))
}

# Uma tabela qualquer no tema cinza da ClaRa, pronta para a tela.
clara_tela_tabela <- function(tabela) {
  flextable::htmltools_value(clara::exibir_tabela(tabela, tema = "cinza"))
}

# O título de uma seção dentro das abas de resultado.
clara_tela_titulo <- function(texto) {
  shiny::h6(texto, style = "font-family: 'Outfit'; font-weight: 700; color: #0F3B5F; margin-top: 6px;")
}
