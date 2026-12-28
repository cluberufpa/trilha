# Preparo: a tela e o código dão a mesma base, com a planilha suja
# Executar a partir de inst/app. Sem Shiny e sem Word: leva poucos segundos.
#
# Para cada trilha (inteira, reordenada, sem um passo do meio), a base da tela
# (replay_pipeline) é comparada com a do script que a Trilha entrega, rodado à
# parte. Um passo que não pode mais rodar avisa e diz o que fazer.
suppressMessages({ library(shiny); library(bslib); library(dplyr); library(tidyr) })
`%||%` <- function(a, b) if (is.null(a)) b else a
for (f in c("importacao_conferencia", "utils_export", "mod_arrumar", "mod_organizar_variaveis", "mod_agrupar_sumarizar",
            "registro_tratamentos", "registro_bases", "exportacao_comunicacao"))
  suppressMessages(source(file.path("modules", paste0(f, ".R")), encoding = "UTF-8"))
source(file.path("tests", "apoio_planilha_suja.R"), encoding = "UTF-8")

# O código das etapas, uma a uma, partindo da mesma base. A ordem das linhas e
# os níveis dos fatores também têm de ser os mesmos.
pelo_codigo <- function(dados, trilha) {
  ambiente <- new.env(parent = globalenv()); ambiente$dados <- dados
  codigo <- unlist(lapply(Filter(function(e) isTRUE(e$ativa), trilha), function(e) tratamentos[[e$tipo]]$codigo(e$params)))
  utils::capture.output(suppressMessages(suppressWarnings(eval(parse(text = codigo), ambiente))))
  as.data.frame(ambiente$dados)
}
iguais <- function(dados, trilha, nome) {
  tela <- replay_pipeline(dados, trilha)
  # As etapas com erro ficam fora da base da tela; o código delas também.
  for (i in names(tela$erros)) trilha[[as.integer(i)]]$ativa <- FALSE
  # O número das linhas não faz parte da base.
  sem_nomes <- function(df) { df <- as.data.frame(df); rownames(df) <- NULL; attr(df, "trilha_contingencia") <- NULL; df }
  comparacao <- all.equal(sem_nomes(tela$df), sem_nomes(pelo_codigo(dados, trilha)))
  if (!isTRUE(comparacao)) stop(nome, ": a tela e o código divergem.\n", paste(comparacao, collapse = "\n"), call. = FALSE)
  tela
}
diz_o_que_fazer <- function(m) grepl("Mude|Escolha|Escreva|Dê|use |Use |Antes|Remova|Corrija|escolha|Confira", m)

dados <- suja_ler()
trilha <- suja_trilha()
stopifnot(setequal(setdiff(names(tratamentos), vapply(trilha, `[[`, "", "tipo")),
  c("filtrar", "sortear_amostra", "agrupar_sumarizar", "contingencia")))   # estes são das derivadas
completa <- iguais(dados, trilha, "trilha inteira")
base <- completa$df
stopifnot(!length(completa$erros), nrow(base) == 45L, !anyNA(base$peso_g), !anyNA(base$comprimento_cm), !any(base$peso_g == 0),
  setequal(base$especie, c("Pescada Amarela", "Pescada Gó", "Corvina")), setequal(base$porto, c("Bragança", "Vigia", "Salinópolis")),
  inherits(base$data, "Date"), sum(is.na(base$sexo)) == sum(is.na(base$femea)), sum(is.na(base$sexo)) >= 2L)

# O CSV chega à mesma base que o Excel, a menos do arredondamento da leitura.
do_csv <- iguais(suja_ler("Coleta-desarrumada.csv"), trilha, "CSV")
stopifnot(!length(do_csv$erros), isTRUE(all.equal(do_csv$df, base, check.attributes = FALSE)))

# Retirar um passo do meio, qualquer um; e trocar cada par de vizinhos.
for (i in seq_along(trilha)) {
  sem <- iguais(dados, trilha[-i], paste("sem a etapa", i))
  stopifnot(all(vapply(sem$erros, diz_o_que_fazer, logical(1))))
  if (i < length(trilha)) {
    trocada <- trilha; trocada[c(i, i + 1L)] <- trocada[c(i + 1L, i)]
    trocada <- iguais(dados, trocada, paste("etapas", i, "e", i + 1L, "trocadas"))
    stopifnot(all(vapply(trocada$erros, diz_o_que_fazer, logical(1))))
  }
}
# Sem o Renomear, quase tudo perde a coluna, e o aviso explica.
stopifnot(length(replay_pipeline(dados, trilha[-1])$erros) >= 8L)

# Os métodos que a trilha não usa, e os tratamentos das bases derivadas.
e <- suja_etapa
outras <- list(
  e("tratar_na", coluna = "__num__", metodo = "media", valor = NULL), e("tratar_na", coluna = "sexo", metodo = "moda", valor = NULL),
  e("tratar_na", coluna = "leitor_3", metodo = "constante", valor = 4), e("remover_duplicatas", colunas = NULL),
  e("padronizar_texto", coluna = "porto", metodo = "maiusculas"), e("marcar_ausente", coluna = "porto", valor = "Vigia", numerica = FALSE),
  e("dicotomizar", coluna = "peso_g", origem = "numerica", operador = ">=", limiar = 500, nome = "grande"),
  e("padronizar", coluna = "peso_g", metodo = "normalizar", nome = "peso_01"), e("padronizar", coluna = "peso_g", metodo = "centralizar", nome = "peso_c"),
  e("binning", coluna = "leitor_1", n = 6, metodo = "quantil", nome = "idade_classe"), e("binning", coluna = "peso_g", n = 4, metodo = "igual", nome = "peso_classe"),
  e("calcular", nome = "desvios", expr = "(peso_g - mean(peso_g)) / sd(peso_g)"),
  e("reescalar", coluna = "comprimento_cm", simbolo = "m", nome = "comp_m"),
  e("filtrar", coluna = "peso_g", origem = "numerica", operador = ">", valor = 300), e("filtrar", coluna = "especie", origem = "categorica", niveis = c("Pescada Gó", "Corvina")),
  e("sortear_amostra", coluna = "especie", n = 5, semente = 42), e("sortear_amostra", coluna = "", n = 12, semente = 7),
  e("agrupar_sumarizar", grupos = c("porto", "especie"), variaveis = c("peso_g", "comprimento_cm"), funcoes = c("n", "media", "dp"), ordenar = TRUE),
  e("agrupar_sumarizar", grupos = "especie", variaveis = "peso_g", funcoes = "mediana", ordenar = FALSE),
  e("contingencia", linha = "porto", coluna = "especie", percentual = "row"))
for (et in outras) {
  r <- iguais(base, list(et), tratamentos[[et$tipo]]$rotulo(et$params))
  if (length(r$erros)) stop(et$tipo, ": ", r$erros[[1]])
}

# Entradas erradas: cada recusa explica.
erradas <- list(e("calcular", nome = "a", expr = "peso / 2"), e("calcular", nome = "a", expr = "porto * 2"), e("calcular", nome = "a", expr = "peso_g *"),
  e("calcular", nome = "a", expr = "medias(peso_g)"), e("calcular", nome = "", expr = "peso_g"), e("binning", coluna = "porto", n = 3, metodo = "igual", nome = "x"),
  e("padronizar", coluna = "nada", metodo = "zscore", nome = "x"), e("marcar_ausente", coluna = "peso_g", valor = "", numerica = TRUE),
  e("filtrar", coluna = "porto", origem = "numerica", operador = ">", valor = 3), e("sortear_amostra", coluna = "", n = NA, semente = 1),
  e("tratar_na", coluna = "porto", metodo = "media", valor = NULL), e("dicotomizar", coluna = "porto", origem = "numerica", operador = ">", limiar = 1, nome = "x"))
for (et in erradas) {
  m <- replay_pipeline(base, list(et))$erros[[1]]
  cat("  ", et$tipo, "->", m, "\n")
  stopifnot(length(m) == 1L, diz_o_que_fazer(m))
}

# Empilhar a parte larga, com a vírgula decimal no meio.
larga <- data.frame(peixe = 1:3, leitor_1 = c("3,5", "4", NA), leitor_2 = c("3", "4,5", "5"))
cfg <- list(modo = "empilhar", metodo = "delim", delim = "_", regex = "", novas = c("quem", "leitor"), cols_medida = c("leitor_1", "leitor_2"),
  values_to = "idade", como_numero = TRUE, virgula = TRUE, saida = "longo", wider_names = "")
stopifnot(identical(arrumar_aplicar(cfg, larga)$idade, c(3.5, 3, 4, 4.5, NA, 5)))

# Nomes simples: sem acento, espaço nem repetição, prontos para o código.
simples <- organizar_nomes_simples(names(dados))
stopifnot(all(make.names(simples) == simples), !anyDuplicated(simples), "peso_g_7" %in% simples, "comprimento_total_cm" %in% simples)
# Uma etapa com erro não vai ao projeto, e a mensagem diz qual é e o que fazer.
suppressMessages(source(file.path("modules", "exportacao_comunicacao.R"), encoding = "UTF-8"))
com_erro <- c(suja_trilha()[1:2], list(suja_etapa("tratar_na", coluna = "nao_tem", metodo = "remover", valor = NULL)))
mensagem <- tryCatch(exportacao_conferir_etapas(suja_ler(), com_erro), error = conditionMessage)
stopifnot(grepl("etapa 3", mensagem), grepl("nao_tem", mensagem), grepl("desative ou remova", mensagem),
  isTRUE(exportacao_conferir_etapas(suja_ler(), suja_trilha())))

cat("OK - planilha suja: a tela e o código dão a mesma base em", 2L * length(trilha) + length(outras) + 1L, "preparos\n")
