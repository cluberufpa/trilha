# Árvore completa, revisão de ramo e integração Shiny.
library(shiny)
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
# Ler os catálogos canônicos sem carregar os motores dos módulos.
for (item in list(c("longitudinal_plano.R", "variantes_longitudinal"), c("mod_monitoramento.R", "variantes_monitoramento"))) {
  expressoes <- parse(file.path("inst/app/modules", item[[1]]), encoding = "UTF-8")
  for (expressao in expressoes) if (is.call(expressao) && identical(expressao[[1]], as.name("<-")) && identical(expressao[[2]], as.name(item[[2]]))) eval(expressao)
}
source("inst/app/modules/mod_escolha_delineamento.R", encoding = "UTF-8")
source("inst/app/modules/mod_conceitos_coleta.R", encoding = "UTF-8")
arvore <- arvore_escolha_delineamento()
resultados <- resultados_escolha_delineamento()
percursos <- list()
visitar <- function(no = "inicio", caminho = list()) {
  if (is.null(arvore[[no]])) {
    stopifnot(no %in% names(resultados))
    percursos[[length(percursos) + 1L]] <<- caminho
    return(invisible(NULL))
  }
  for (id in names(arvore[[no]]$opcoes)) visitar(arvore[[no]]$opcoes[[id]]$destino,
    append(caminho, list(list(no = no, opcao = id))))
}
visitar()
for (caminho in percursos) {
  estado <- estado_escolha_delineamento(caminho)
  stopifnot(!is.null(estado$resultado), length(estado$passos) == length(caminho))
  stopifnot(nzchar(as.character(painel_escolha_delineamento(estado))))
  for (i in seq_along(caminho)) {
    parcial <- estado_escolha_delineamento(head(caminho, i - 1L))
    stopifnot(estado$atual %in% candidatos_escolha_delineamento(parcial$atual))
  }
}
stopifnot(setequal(candidatos_escolha_delineamento(), names(resultados)))
stopifnot(identical(estado_escolha_delineamento(list(list(no="invalido",opcao="sim")))$atual, "inicio"))
stopifnot(length(conceitos_coleta()) == 9L)
stopifnot(nzchar(as.character(conceitos_planejamento_apoio_ui("observacional"))))
stopifnot(nzchar(as.character(conceitos_planejamento_apoio_ui("experimental"))))
mapa <- catalogo_mapa_delineamentos()
exemplos <- pergunta1_exemplos()
stopifnot(length(exemplos$experimental) == 8L, length(exemplos$observacional) == 8L)
stopifnot(sum(vapply(c(exemplos$experimental, exemplos$observacional), function(x) !is.null(x$selo), logical(1))) == 7L)
seguro <- as.character(pergunta1_texto_ui("**destaque** <script>alert(1)</script>"))
stopifnot(grepl("<strong>destaque</strong>", seguro, fixed=TRUE),
  !grepl("<script>", seguro, fixed=TRUE), grepl("&lt;script&gt;", seguro, fixed=TRUE))
stopifnot(length(mapa$observacional) == 5L, length(mapa$experimental) == 7L)
stopifnot(identical(vapply(mapa$observacional, function(x) x$quantidade, integer(1)),
  c(transversal=4L, longitudinal=3L, gradiente=4L, impacto=4L, monitoramento=3L)))
stopifnot(all(vapply(mapa$experimental, function(x) is.null(x$quantidade), logical(1))))
for (caminho in percursos) {
  estado <- estado_escolha_delineamento(caminho)
  html <- as.character(mapa_delineamentos_ui(candidatos_escolha_delineamento(estado$atual)))
  stopifnot(grepl(paste0('data-mapa-grupo="', estado$atual, '"'), html, fixed=TRUE))
}
# Cada percurso tem o destino que se espera dele, escrito à mão: uma resposta que
# passe a levar a outro delineamento aparece aqui.
esperado <- c(
  "experimental > duas" = "split_plot",
  "experimental > uma > nenhum > um" = "dic", "experimental > uma > nenhum > dois > comparar" = "fatorial", "experimental > uma > nenhum > dois > melhor" = "superficie",
  "experimental > uma > um > um" = "dbc", "experimental > uma > um > dois" = "fatorial_dbc",
  "experimental > uma > dois" = "dql",
  "observacional > impacto" = "impacto", "observacional > gradiente" = "gradiente",
  "observacional > grupos > mesmas" = "longitudinal", "observacional > grupos > novas" = "transversal",
  "observacional > tempo > trajetorias" = "longitudinal", "observacional > tempo > serie" = "monitoramento", "observacional > tempo > novas" = "transversal")
obtido <- stats::setNames(vapply(percursos, function(p) estado_escolha_delineamento(p)$atual, character(1)),
  vapply(percursos, function(p) paste(vapply(p, function(r) r$opcao, character(1)), collapse = " > "), character(1)))
stopifnot(setequal(names(obtido), names(esperado)), identical(obtido[names(esperado)], esperado))
# Ninguém chega ao fim sem delineamento, sem tela no menu e sem análise indicada.
app <- paste(readLines("inst/app/app.R", encoding = "UTF-8", warn = FALSE), collapse = "\n")
observacionais <- c("Transversal comparativo", "Longitudinal Comparativo", "Estudo de gradiente", "Estudos de impacto")
fonte_obs <- paste(readLines("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8", warn = FALSE), collapse = "\n")
for (id in names(resultados)) {
  fonte <- if (resultados[[id]]$alvo %in% observacionais) fonte_obs else app
  stopifnot(grepl(paste0('titulo = "', resultados[[id]]$alvo, '"'), fonte, fixed = TRUE) ||
    grepl(paste0('title = "', resultados[[id]]$alvo, '"'), fonte, fixed = TRUE))
  stopifnot(length(planejamento_analises(id)) > 0L)
}
alvo <- NULL
shiny::testServer(mod_escolha_delineamento_server, args = list(on_abrir = function(x) alvo <<- x), {
  # O mapa abre os doze módulos sem responder nem preencher o planejamento.
  for (grupo in names(resultados)) {
    session$setInputs(abrir_grupo = grupo)
    stopifnot(identical(alvo, resultados[[grupo]]$alvo), estado()$atual == "inicio", length(caminho()) == 0L)
  }
  session$setInputs(abrir_grupo = "inexistente")
  stopifnot(identical(alvo, resultados$split_plot$alvo))
  session$setInputs(responder = list(no="inicio", opcao="experimental"))
  session$setInputs(responder = list(no="exp_escalas", opcao="uma"))
  session$setInputs(responder = list(no="exp_blocos", opcao="nenhum"))
  session$setInputs(responder = list(no="exp_fatores", opcao="dois"))
  stopifnot(estado()$atual == "exp_objetivo")
  session$setInputs(responder = list(no="exp_objetivo", opcao="comparar"))
  stopifnot(estado()$atual == "fatorial")
  session$setInputs(acao="abrir")
  stopifnot(identical(alvo, "Fatorial (em DIC)"))
  session$setInputs(revisar=1)
  stopifnot(length(caminho()) == 0L)
  session$setInputs(responder = list(no="inicio", opcao="observacional"))
  alvo_anterior <- alvo
  session$setInputs(abrir_grupo="dic")
  stopifnot(identical(alvo, alvo_anterior))
  session$setInputs(abrir_grupo="transversal")
  stopifnot(identical(alvo, "Transversal comparativo"), estado()$atual == "obs_objetivo", length(caminho()) == 1L)
  session$setInputs(responder = list(no="exp_blocos", opcao="dois"))
  stopifnot(estado()$atual == "obs_objetivo", length(caminho()) == 1L)
  session$setInputs(responder = list(no="obs_objetivo", opcao="impacto"))
  stopifnot(estado()$atual == "impacto")
  session$setInputs(acao="reiniciar")
  stopifnot(estado()$atual == "inicio", length(caminho()) == 0L)
})
cat("OK:", length(percursos), "percursos, 12 destinos, candidatos, revisão, evento obsoleto, reinício, apoio e navegação direta pelo mapa.\n")
