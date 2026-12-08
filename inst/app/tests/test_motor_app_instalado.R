# O app.R, quando roda do pacote instalado, não tem a pasta R/ ao lado: copia
# do namespace da trilha uma lista fixa de funções do motor (funcoes_motor).
# Em desenvolvimento (load_all) a pasta R/ existe e é lida inteira, então uma
# função esquecida na lista só quebra na versão instalada, a dos alunos.
# Este teste confere que toda função definida nos arquivos que o app.R lê da
# pasta R/ está na lista e existe no pacote.

raiz <- normalizePath(".")
while (!file.exists(file.path(raiz, "DESCRIPTION")) && dirname(raiz) != raiz) raiz <- dirname(raiz)
stopifnot(file.exists(file.path(raiz, "DESCRIPTION")))

app <- readLines(file.path(raiz, "inst", "app", "app.R"), encoding = "UTF-8")

# Os arquivos do motor que o app.R carrega com source() em desenvolvimento.
fontes <- regmatches(app, regexpr('file\\.path\\("\\.\\.", "\\.\\.", "R", "[^"]+\\.R"\\)', app))
arquivos <- unique(sub('.*"R", "([^"]+)"\\)$', "\\1", fontes))
stopifnot(length(arquivos) > 0)

definidas <- unlist(lapply(arquivos, function(a) {
  e <- new.env()
  sys.source(file.path(raiz, "R", a), envir = e, keep.source = FALSE)
  nomes <- ls(e, all.names = TRUE)
  nomes[vapply(nomes, function(n) is.function(get(n, envir = e)), logical(1))]
}))

ini <- grep("funcoes_motor <- c\\(", app)
fim <- ini + grep("^  \\)", app[ini:length(app)])[1] - 1
lista <- eval(parse(text = paste(app[ini:fim], collapse = "\n"))[[1]][[3]])

# Só precisam estar na lista as funções que o app chama (app.R e módulos);
# as auxiliares chamadas só por outras funções do motor se resolvem no
# próprio namespace do pacote.
codigo_app <- unlist(lapply(
  c(file.path(raiz, "inst", "app", "app.R"),
    list.files(file.path(raiz, "inst", "app", "modules"), pattern = "\\.R$", full.names = TRUE)),
  readLines, encoding = "UTF-8", warn = FALSE))
codigo_app <- codigo_app[!grepl("^\\s*#", codigo_app)]
usadas <- definidas[vapply(definidas, function(f)
  any(grepl(paste0("(^|[^A-Za-z0-9_.])", f, "\\("), codigo_app)), logical(1))]

faltam <- setdiff(usadas, lista)
if (length(faltam)) {
  stop("Funções do motor fora de funcoes_motor no app.R (a versão instalada não as acha): ",
       paste(faltam, collapse = ", "), call. = FALSE)
}

if (requireNamespace("trilha", quietly = TRUE)) {
  ns <- asNamespace("trilha")
  ausentes <- lista[!vapply(lista, exists, logical(1), envir = ns, inherits = FALSE)]
  if (length(ausentes)) {
    message("Aviso: o pacote trilha carregado não tem: ", paste(ausentes, collapse = ", "),
            " (reinstale o pacote para conferir).")
  }
}

cat(sprintf("OK: as %d funções do motor que o app chama (%s) estão em funcoes_motor.\n",
            length(usadas), paste(arquivos, collapse = ", ")))
