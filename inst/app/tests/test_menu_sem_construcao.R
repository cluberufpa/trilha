# O menu só mostra o que funciona: nada "em construção" ou "em preparação" chega à
# tela, e o que está guardado continua no código.
options(warn = 1)
suppressPackageStartupMessages({library(shiny); library(bslib); library(ggplot2)})
if (!file.exists("app.R")) setwd("inst/app")
for (m in c("mod_laboratorio", "mod_lab_tlc", "mod_lab_anova", "mod_lab_teste_t", "mod_lab_modelo_linear"))
  source(file.path("modules", paste0(m, ".R")), encoding = "UTF-8")

ids <- function(x) vapply(x, `[[`, character(1), "id")
visiveis <- laboratorio_catalogo()
todos <- laboratorio_catalogo(todos = TRUE)
stopifnot(
  identical(ids(visiveis), c("lab_visao_geral", "lab_tlc", "lab_simulador_testes", "lab_modelo_linear")),
  length(todos) == 12L, all(ids(visiveis) %in% ids(todos)))

# As telas, com todas as abas, e o catálogo.
html <- paste(c(vapply(visiveis, function(i) as.character(i$tela()), ""),
  as.character(do.call(navbarPage, c(list("x"), laboratorio_paineis()))),
  unlist(lapply(visiveis, `[`, c("descricao", "status")))), collapse = "\n")
stopifnot(!grepl("em construção|em preparação|virá depois|virão depois", html, ignore.case = TRUE),
  grepl("Teste t", html), grepl("Vários grupos", html), !grepl("Fator + covariável", html, fixed = TRUE))

# Na Visão geral, a lista mostra os títulos, e cada escolha abre o seu texto.
geral <- as.character(mod_laboratorio_ui("laboratorio"))
stopifnot(grepl("<span>Simulador de testes</span>", geral, fixed = TRUE), !grepl("<span>lab_", geral, fixed = TRUE),
  grepl('value="lab_tlc" checked', geral, fixed = TRUE))
testServer(mod_laboratorio_server, {
  for (item in visiveis) {
    session$setInputs(conceito = item$id)
    stopifnot(grepl(item$titulo, as.character(output$conceito_ui$html), fixed = TRUE))
  }
})

# Nenhum cabeçalho de grupo ficou sem item, e o menu dos mapas só tem os dois prontos.
app <- paste(readLines("app.R", encoding = "UTF-8", warn = FALSE), collapse = "\n")
mapas <- sub("(?s).*title = HTML\\(\"Mapear e<br>analisar\"\\)(.*?)\"Comunicar\".*", "\\1", app, perl = TRUE)
stopifnot(nchar(mapas) < 2000, grepl("Coroplético", mapas), grepl("Bolhas proporcionais", mapas),
  !grepl("mapas_em_preparacao|Densidade|Analisando o espaço", mapas),
  grepl("mapas_itens_guardados <- function", app, fixed = TRUE))
cat("OK: o menu só mostra o que funciona.\n")
