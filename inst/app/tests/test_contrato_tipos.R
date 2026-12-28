# Rodar a partir de inst/app: Rscript tests/test_contrato_tipos.R
# Teste isolado do contrato que bloqueia um ZIP com execução sem molde.
Sys.setlocale("LC_CTYPE", "English_United States.utf8")
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source(file.path("modules", "registro_execucoes.R"), encoding = "UTF-8")
source(file.path("modules", "mod_proporcoes_referencia.R"), encoding = "UTF-8")
source(file.path("modules", "mod_proporcoes.R"), encoding = "UTF-8")
source(file.path("modules", "exportacao_comunicacao.R"), encoding = "UTF-8")

tipos <- vapply(c("uma", "aderencia"), referencia_tipo_execucao, character(1))
stopifnot(identical(tipos, c(uma = "proporcao_uma", aderencia = "qui_quadrado_aderencia")))
duas <- vapply(c("duas", "mcnemar"), duas_tipo_execucao, character(1))
stopifnot(identical(duas, c(duas = "proporcao_duas", mcnemar = "mcnemar")))
tipos <- c(tipos, duas, correlacao = "correlacao", curva = "curva", descritiva = "estatistica_descritiva", pca = "pca",
           hca = "hca", kmeans = "kmeans", escalonamento = "escalonamento", permanova = "permanova", multipla = "regressao_multipla",
           superficie = "superficie", doses = "doses", tendencia = "tendencia")
stopifnot(all(vapply(tipos, execucoes_tipo_reconstruivel, logical(1))))

manifesto <- list(execucoes = list(execucao_0001 = list(
  tipo = "proporcao_uma", estado_dependencia = "Atualizada",
  incluir_word = FALSE, saidas_word = character(),
  parametros = list(resposta = "sexo", evento = "fêmea", referencia = 0.5, hipotese = "two.sided")
)))
stopifnot(exportacao_validar_manifesto(manifesto)$ok)
manifesto$execucoes$execucao_0001$tipo <- "frequencias_proporcoes"
validacao <- exportacao_validar_manifesto(manifesto)
stopifnot(
  !validacao$ok,
  any(grepl("frequencias_proporcoes. Execute de novo", validacao$mensagens, fixed = TRUE))
)
cat("OK: tipos das proporções e bloqueio de execução sem molde\n")
