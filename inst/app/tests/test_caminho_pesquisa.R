# Os atalhos do caminho abrem destinos conhecidos sem responder ao guia.
library(shiny)
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
for (item in list(c("longitudinal_plano.R", "variantes_longitudinal"), c("mod_monitoramento.R", "variantes_monitoramento"))) {
  for (expressao in parse(file.path("inst/app/modules", item[[1]]), encoding = "UTF-8")) {
    if (is.call(expressao) && identical(expressao[[1]], as.name("<-")) && identical(expressao[[2]], as.name(item[[2]]))) eval(expressao)
  }
}
source("inst/app/modules/mod_conceitos_coleta.R", encoding = "UTF-8")
stopifnot(length(etapas_caminho_pesquisa()) == 8L)
abertos <- character()
shiny::testServer(mod_conceitos_coleta_server, args = list(on_abrir = function(alvo) abertos <<- c(abertos, alvo)), {
  session$flushReact()
  stopifnot(length(abertos) == 0L)
  destinos <- destinos_caminho_pesquisa()
  for (acao in names(destinos)) {
    do.call(session$setInputs, stats::setNames(list(1L), paste0("abrir_", acao)))
    stopifnot(identical(tail(abertos, 1L), unname(destinos[[acao]])))
  }
  stopifnot(identical(abertos, unname(destinos)))
  session$setInputs(abrir_planejamento = 1L)
  stopifnot(length(abertos) == length(destinos))
})
cat("OK: oito etapas e cinco destinos externos conhecidos; planejamento conserva sua navegação interna.\n")
