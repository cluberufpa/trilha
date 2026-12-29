# "Ordenar categorias" na Base Compartilhada e nas derivadas: o motor, as telas, o
# que acontece quando outra etapa vem depois, e o código do projeto.
source("app.R", local = TRUE)
suppressPackageStartupMessages(library(dplyr))
dados <- data.frame(tamanho = rep(c("Grande", "Médio", "Pequeno"), each = 4), sexo = rep(c("M", "F"), 6),
  peso = c(23, 24, 22, 25, 18, 17, 19, 18, 13, 14, 15, 13), stringsAsFactors = FALSE)
certa <- c("Pequeno", "Médio", "Grande")
etapa <- function(tipo, ...) list(tipo = tipo, ativa = TRUE, params = list(...))
ordenar <- etapa("organizar", ordens = list(tamanho = certa))
refazer <- function(...) replay_pipeline(dados, list(...))

# ---- O motor, e o código que dá o mesmo resultado -------------------------------
r <- refazer(ordenar)
stopifnot(identical(levels(r$df$tamanho), certa), identical(as.character(r$df$tamanho), dados$tamanho), !length(r$avisos))
codigo <- organizar_variaveis_codigo(ordens = list(tamanho = certa))
stopifnot(grepl('tamanho = factor(tamanho, levels = c("Pequeno", "Médio", "Grande"))', codigo, fixed = TRUE),
  lengths(regmatches(codigo, gregexpr("factor(", codigo, fixed = TRUE))) == 1L)

# ---- Uma etapa depois da ordem --------------------------------------------------
# Filtrar mantém a ordem das que ficam.
r <- refazer(ordenar, etapa("filtrar", coluna = "tamanho", origem = "categorica", niveis = c("Grande", "Pequeno")))
stopifnot(identical(trat_niveis(r$df$tamanho), c("Pequeno", "Grande")), !length(r$avisos))
# Recodificar troca o nome e mantém o lugar; juntar duas categorias também.
r <- refazer(ordenar, etapa("organizar", recodes = list(tamanho = c("Pequeno" = "P")), recodes_fator = "tamanho"))
stopifnot(identical(levels(r$df$tamanho), c("P", "Médio", "Grande")), !length(r$avisos))
r <- refazer(ordenar, etapa("organizar", recodes = list(tamanho = c("Pequeno" = "Menor", "Médio" = "Menor")), recodes_fator = "tamanho"))
stopifnot(identical(levels(r$df$tamanho), c("Menor", "Grande")))
# Datas e valores lógicos continuam a se recodificar, como texto.
outros <- data.frame(dia = as.Date("2026-02-28"), vivo = TRUE)
r <- replay_pipeline(outros, list(etapa("organizar", recodes = list(dia = c("2026-02-28" = "Fevereiro"), vivo = c("TRUE" = "Sim")))))
stopifnot(!length(r$erros), identical(r$df, data.frame(dia = "Fevereiro", vivo = "Sim")))
# Mudar o tipo para texto, ou corrigir o texto, desfaz a ordem: a receita avisa.
for (depois in list(etapa("organizar", tipos = list(tamanho = "texto")),
                    etapa("padronizar_texto", coluna = "tamanho", metodo = "minusculas"))) {
  r <- refazer(ordenar, depois)
  stopifnot(identical(names(r$avisos), "2"), grepl("desfez a ordem das categorias de tamanho", r$avisos[["2"]], fixed = TRUE),
    !length(refazer(depois, etapa("organizar", ordens = list(tamanho = trat_niveis(refazer(depois)$df$tamanho)[c(3, 2, 1)])))$avisos))
}
# Mudar as categorias antes da ordem para a etapa, com a explicação.
r <- refazer(etapa("organizar", recodes = list(tamanho = c("Pequeno" = "P"))), ordenar)
stopifnot(length(r$erros) == 1L, grepl("tamanho", r$erros[[1]]))
stopifnot(length(refazer(etapa("organizar", ordens = list(peso = c("13", "14"))))$erros) == 1L,
  identical(trat_cols_ordenaveis(dados), c("tamanho", "sexo")))

# ---- A tela da Base Compartilhada -----------------------------------------------
salva <- NULL
testServer(mod_organizar_variaveis_server, args = list(data_rv = reactive(dados),
  on_etapa = function(etapa) { salva <<- etapa; TRUE }), {
  session$setInputs(abrir_ordenar = 1, ordem_coluna = "tamanho")
  posicoes <- vapply(sort(certa), function(x) regexpr(sprintf('data-nivel="%s"', x), output$ordem_lista$html, fixed = TRUE)[1], integer(1))
  stopifnot(all(posicoes > 0), !is.unsorted(posicoes))
  # A mesma ordem de antes não é um ajuste.
  session$setInputs(confirmar_ordenar = 1)
  stopifnot(!isTRUE(tem_alteracoes()))
  session$setInputs(ordem_niveis = list(coluna = "tamanho", niveis = as.list(certa)), confirmar_ordenar = 2)
  stopifnot(isTRUE(tem_alteracoes()), identical(levels(resultado_final()$tamanho), certa))
  # A ordem de uma coluna não passa para outra.
  session$setInputs(ordem_coluna = "sexo", confirmar_ordenar = 3)
  stopifnot(identical(names(ordens_rv()), "tamanho"))
  session$setInputs(usar_base = 1)
})
# A tela sabe que a coluna já é fator, e a recodificação mantém a ordem.
testServer(mod_organizar_variaveis_server, args = list(data_rv = reactive(replay_pipeline(dados, list(ordenar))$df),
  on_etapa = function(etapa) { recodificada <<- etapa; TRUE }), {
  session$flushReact()
  recodes_rv(list(tamanho = c("Pequeno" = "P")))
  previa <- resultado_final()
  session$setInputs(usar_base = 1)
  r <- refazer(ordenar, recodificada)
  stopifnot(identical(levels(r$df$tamanho), c("P", "Médio", "Grande")), identical(levels(previa$tamanho), levels(r$df$tamanho)))
})
stopifnot(identical(salva$tipo, "organizar"), identical(salva$params$ordens, list(tamanho = certa)),
  identical(levels(replay_pipeline(dados, list(salva))$df$tamanho), certa))

# ---- A tela das bases derivadas --------------------------------------------------
registros <- reactiveVal(list()); caches <- reactiveVal(list())
testServer(mod_bases_derivadas_server, args = list(dados_analise_rv = reactive(dados),
  registro_bases_rv = registros, cache_bases_rv = caches, revisao_origem_rv = reactiveVal(1L)), {
  session$setInputs(nome_amigavel = "Tamanhos", finalidade = "geral", nome_r = "base_tamanhos", descricao = "", criar = 1)
  id <- registros()[[1]]$id
  session$setInputs(base_escolhida = id, grupo_acoes = "variaveis", ramo_tipo = "ordenar_categorias", ramo_ord_col = "tamanho")
  stopifnot(grepl('data-coluna="tamanho"', output$parametros_etapa$html, fixed = TRUE))
  session$setInputs(adicionar_etapa = 1)
  stopifnot(!length(registros()[[1]]$etapas))
  session$setInputs(ramo_ord_niveis = list(coluna = "tamanho", niveis = as.list(certa)), adicionar_etapa = 2, recalcular = 1)
  stopifnot(identical(levels(caches()[[id]]$df$tamanho), certa), is.character(dados_raiz()$tamanho),
    grepl("Ordenar tamanho (Pequeno, Médio, Grande)", output$receita_ramo$html, fixed = TRUE))
  # Uma etapa que desfaz a ordem deixa o aviso na receita.
  session$setInputs(grupo_acoes = "limpeza", ramo_tipo = "padronizar_texto", ramo_txt_col = "tamanho", ramo_txt_metodo = "minusculas")
  registro_bases_rv(bases_adicionar_etapa(registros(), id, "padronizar_texto", list(coluna = "tamanho", metodo = "minusculas"), dados))
  session$setInputs(recalcular = 2)
  stopifnot(grepl("desfez a ordem", output$receita_ramo$html, fixed = TRUE))
})

# ---- A exploração segue a ordem escolhida ----------------------------------------
desigual <- rbind(dados, dados[1:4, ])
ordenada <- replay_pipeline(desigual, list(ordenar))$df
barras <- function(d) levels(exploracao_retratos(d["tamanho"])[[1]]$data$categoria)
stopifnot(identical(rev(barras(ordenada)), certa), identical(rev(barras(desigual))[1], "Grande"))
cat("OK: Ordenar categorias vale na base, nas telas, nas etapas seguintes e na exploração.\n")
