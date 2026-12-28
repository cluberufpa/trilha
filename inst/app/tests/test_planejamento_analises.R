# Do planejamento à análise: toda tela que o planejamento indica existe no menu,
# com o mesmo nome e no menu que a dica diz; e todo atalho da página inicial abre algo.
library(shiny)
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
for (m in c("planejamento_analises.R", "registro_variantes.R", "mod_conceitos_coleta.R"))
  source(file.path("inst/app/modules", m), encoding = "UTF-8")
source("inst/app/modules/mod_monitoramento.R", encoding = "UTF-8")

# O menu, lido do próprio app.R: cada nav_menu e os títulos dentro dele.
app <- parse("inst/app/app.R", encoding = "UTF-8", keep.source = FALSE)
menus <- list()
nome_de <- function(x) if (is.call(x)) paste(deparse(x[[1]]), collapse = "") else ""
texto_de <- function(x) if (is.character(x)) x else if (is.call(x)) gsub("<br>", " ", paste(unlist(lapply(as.list(x)[-1], texto_de)), collapse = "")) else ""
percorrer <- function(x, menu = "") {
  if (!is.call(x)) return(invisible())
  f <- sub("^bslib::", "", nome_de(x))
  if (f == "nav_menu") menu <- texto_de(x$title)
  if (f %in% c("nav_panel", "painel_sob_demanda") && !is.null(x$title)) menus[[length(menus) + 1L]] <<- c(menu = menu, tela = texto_de(x$title))
  for (i in seq_along(x)) if (i > 1L && !identical(x[[i]], quote(expr = ))) percorrer(x[[i]], menu)
}
for (e in as.list(app)) percorrer(e)
menus <- as.data.frame(do.call(rbind, menus))
stopifnot(nrow(menus) > 60L, "ANOVA de um fator" %in% menus$tela)

indicadas <- planejamento_menus()
for (tela in names(indicadas)) {
  onde <- menus$menu[menus$tela == tela]
  if (!length(onde)) stop("A tela indicada não existe no menu: ", tela)
  if (!indicadas[[tela]] %in% onde) stop(tela, " está em ", onde, ", e não em ", indicadas[[tela]])
}
variantes <- list(transversal = names(variantes_transversal()), gradiente = names(variantes_gradiente()),
  impacto = names(variantes_impacto()), monitoramento = names(variantes_monitoramento()), longitudinal = NA, dic = NA, dbc = NA, dql = NA, fatorial = NA, superficie = NA, fatorial_dbc = NA, split_plot = NA)
usadas <- character()
for (plano in names(variantes)) for (v in variantes[[plano]]) {
  itens <- planejamento_analises(plano, if (!is.na(v)) v)
  stopifnot(length(itens) > 0L)
  for (item in itens) {
    stopifnot(nzchar(item$quando), all(item$telas %in% names(indicadas)), length(item$telas) > 0L || nzchar(item$nota))
    usadas <- c(usadas, item$telas)
  }
  html <- as.character(planejamento_analises_ui(plano, if (!is.na(v)) v))
  stopifnot(grepl("Depois da coleta, na Trilha", html, fixed = TRUE))
}
# O Monitoramento leva à tendência no tempo, qualquer que seja o tipo de série.
for (v in variantes$monitoramento) stopifnot(any(vapply(planejamento_analises("monitoramento", v),
  function(i) identical(i$telas, "Tendência no tempo") && grepl("ao longo do tempo", i$quando) && grepl("data_prevista", i$nota), logical(1))))
stopifnot(setequal(usadas, names(indicadas)))
stopifnot(length(planejamento_analises("inexistente")) == 0L, is.null(planejamento_analises_ui("inexistente")))
stopifnot(identical(vapply(c("DIC", "DBC", "DQL", "fatorial", "superficie", "split_plot"), planejamento_id_experimental, character(1), USE.NAMES = FALSE),
  c("dic", "dbc", "dql", "fatorial", "superficie", "split_plot")))
# Os atalhos do caminho da pesquisa.
stopifnot(all(destinos_caminho_pesquisa() %in% menus$tela))
# Os nomes de telas citados entre aspas curvas nos conceitos existem.
citadas <- unlist(lapply(conceitos_coleta(), function(t) regmatches(unlist(t), gregexpr("“[^”]+”", unlist(t)))))
citadas <- gsub("[“”]", "", unique(unlist(citadas)))
internas <- c("Para comparar", "Para estimar", "Comparação de médias", "Delineamentos experimentais", "Depois da coleta",
  "Configurações do planejamento e croqui", "Variáveis do experimento")
faltam <- setdiff(citadas, c(menus$tela, internas))
if (length(faltam)) stop("Nome citado que não existe no menu: ", paste(faltam, collapse = "; "))
cat("OK:", length(indicadas), "telas de análise indicadas,", length(citadas), "nomes citados e os atalhos existem no menu.\n")
