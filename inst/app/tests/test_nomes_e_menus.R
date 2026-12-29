# O que o aluno lê: o nome antigo da ferramenta não volta a nenhuma tela, planilha
# ou molde; todo caminho citado na Ajuda existe no menu; e as colunas das telas
# seguem uma regra só. Análise nenhuma roda aqui.
suppressPackageStartupMessages({library(shiny); library(bslib)})
if (!file.exists("app.R")) setwd("inst/app")
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("modules/mod_ajuda.R", encoding = "UTF-8")
ler <- function(f) paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
antigo <- "catalys"

# ---- 1. O nome antigo ----------------------------------------------------------
# Todo arquivo de texto que chega ao aluno: código das telas, moldes do projeto,
# estilos e scripts da página, o pacote e a página de instalação.
raiz <- if (file.exists("../../DESCRIPTION")) "../.." else NULL
textos <- c("app.R", list.files(c("modules", "templates", "www"), full.names = TRUE, recursive = TRUE),
  if (!is.null(raiz)) file.path(raiz, c("DESCRIPTION", "NAMESPACE", "README.md", "como_instalar_trilha.qmd",
    "instalar_trilha.R")), if (!is.null(raiz)) list.files(file.path(raiz, c("R", "man")), full.names = TRUE))
textos <- textos[file.exists(textos) & grepl("[.](R|Rd|qmd|md|css|scss|js|html|yml|yaml|csl|bib|csv|txt)$|DESCRIPTION$|NAMESPACE$", textos)]
stopifnot(length(textos) > 120L)
com_nome <- Filter(function(f) grepl(antigo, ler(f), ignore.case = TRUE), textos)
if (length(com_nome)) stop("O nome antigo voltou em: ", paste(com_nome, collapse = ", "))

# Planilhas e Word são pacotes .zip: a busca é em cada parte, inclusive nas
# propriedades do arquivo, que o Excel e o Word mostram.
pacotes <- list.files(c("dados", "templates", "www"), "[.](xlsx|docx)$", full.names = TRUE, recursive = TRUE)
stopifnot(length(pacotes) >= 2L)
for (f in pacotes) {
  pasta <- tempfile("pacote_"); dir.create(pasta)
  utils::unzip(f, exdir = pasta)
  partes <- list.files(pasta, "[.](xml|rels)$", full.names = TRUE, recursive = TRUE, all.files = TRUE)
  achou <- vapply(partes, function(p) length(grep(antigo, readLines(p, warn = FALSE), ignore.case = TRUE, useBytes = TRUE)) > 0L, logical(1))
  unlink(pasta, recursive = TRUE)
  if (any(achou)) stop("O nome antigo está dentro de ", f, " (", paste(basename(partes[achou]), collapse = ", "), ").")
}

# ---- 2. Os caminhos citados na Ajuda e no Sobre ----------------------------------
app <- parse("app.R", encoding = "UTF-8", keep.source = FALSE)
caminhos <- character()
texto_de <- function(x) if (is.character(x)) x else if (is.call(x))
  gsub("<br>", " ", paste(unlist(lapply(as.list(x)[-1], texto_de)), collapse = "")) else ""
percorrer <- function(x, menu = NULL) {
  if (!is.call(x)) return(invisible())
  f <- sub("^bslib::", "", paste(deparse(x[[1]]), collapse = ""))
  titulo <- if (is.call(x) && !is.null(names(x)) && !is.null(x$title)) texto_de(x$title)
  if (f %in% c("nav_menu", "list") && !is.null(titulo) && nzchar(titulo)) { menu <- titulo; caminhos <<- c(caminhos, titulo) }
  if (f %in% c("nav_panel", "painel_sob_demanda", "curva_painel") && !is.null(titulo))
    caminhos <<- c(caminhos, paste(c(menu, titulo), collapse = " > "))
  for (i in seq_along(x)) if (i > 1L && !identical(x[[i]], quote(expr = ))) percorrer(x[[i]], menu)
}
for (e in as.list(app)) percorrer(e)
topicos <- c(ajuda_topicos(), sobre_topicos())
citados <- unique(unlist(lapply(topicos, function(t) ajuda_caminhos(t$texto))))
stopifnot(length(caminhos) > 60L, length(citados) > 25L)
fora <- setdiff(citados, caminhos)
if (length(fora)) stop("A Ajuda cita telas que não existem no menu: ", paste(fora, collapse = "; "))

# Nomes de menus que já não existem, citados em qualquer tela.
extintos <- c("Preparar Base Compartilhada", "Explorar Dataset", "Lineares e MLG", "Descobrindo o Modelo", "Projeto de Comunicação",
              "Preparando Dados", "Explorando os Dados", "Modelos de Regressão", "Calcular Variável",
              "Comunicar Resultados", "Exportação de Análise Única")
telas <- c("app.R", list.files("modules", "[.]R$", full.names = TRUE))
for (f in telas) {
  textos_f <- utils::getParseData(parse(f, encoding = "UTF-8", keep.source = TRUE))
  textos_f <- textos_f$text[textos_f$token == "STR_CONST"]
  achou <- extintos[vapply(extintos, function(x) any(grepl(x, textos_f, fixed = TRUE)), logical(1))]
  if (length(achou)) stop(f, " cita um menu que não existe mais: ", paste(achou, collapse = ", "))
}

# A busca da Ajuda ignora acentos e maiúsculas, e aceita qualquer sinal.
stopifnot("explorar" %in% names(ajuda_buscar(ajuda_topicos(), "MÉDIANA")),
  "projeto" %in% names(ajuda_buscar(ajuda_topicos(), "relatorio")),
  length(ajuda_buscar(ajuda_topicos(), "(")) >= 0L,
  length(ajuda_buscar(ajuda_topicos(), "")) == length(ajuda_topicos()),
  !grepl("[[", as.character(ajuda_html(ajuda_topicos()$caminho$texto)), fixed = TRUE))
testServer(mod_ajuda_server, args = list(topicos = ajuda_topicos()), {
  session$setInputs(busca = "")
  stopifnot(grepl("O caminho na Trilha", output$texto$html, fixed = TRUE))
  session$setInputs(topico_projeto = 1)
  stopifnot(grepl("relatorio.qmd", output$texto$html, fixed = TRUE))
  session$setInputs(busca = "zzzz")
  stopifnot(grepl("Nenhum assunto", output$lista$html, fixed = TRUE))
})

# ---- 3. As três colunas ----------------------------------------------------------
# Só colunas_analise() monta as três colunas de uma tela. Quem repetir a medida
# à mão deixa de se empilhar em janela estreita.
css <- ler("www/layout-sidebar.css")
stopifnot(grepl("container-type: inline-size", css, fixed = TRUE), grepl("@container", css, fixed = TRUE))
for (f in telas) {
  corpo <- gsub("[[:space:]]", "", ler(f))
  if (grepl("col_widths=c\\(3,(6|6\\.5|7),(2|2\\.5|3)\\)", corpo)) stop(f, " fixa três colunas fora de colunas_analise().")
}
cat("OK: nome, menus citados e colunas das telas.\n")
