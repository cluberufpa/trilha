Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
source("R/impacto_areas.R", encoding = "UTF-8")
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")
for (tipo in names(catalogo_delineamentos_observacionais())) {
  ui <- mod_planejamento_observacional_ui(paste0("teste_", tipo), tipo)
  doc <- xml2::read_html(htmltools::renderTags(ui)$html)
  stopifnot(length(xml2::xml_find_all(doc, "//*[@data-obs-delineamento]")) == 1L,
    length(xml2::xml_find_all(doc, "//script[starts-with(@src,'planejamento-observacional.js')]")) == 1L,
    length(xml2::xml_find_all(doc, "//link[starts-with(@href,'planejamento-observacional.css')]")) == 1L)
  ids <- xml2::xml_attr(xml2::xml_find_all(doc, "//*[@id]"), "id")
  # As abas (tab-1234-1) levam um número sorteado pelo Shiny; quando dois coincidem,
  # www/abas-sem-repetir.js renumera na página.
  stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
  cat("OK:", tipo, "componente compartilhado e IDs únicos.\n")
}
stopifnot(identical(obs_tabela_opcoes()$scrollX, FALSE), obs_tabela_opcoes()$pageLength == 10L)
source("inst/app/tests/test_transversal_definicoes_ui.R", encoding = "UTF-8")
source("inst/app/modules/mod_monitoramento.R", encoding = "UTF-8")
doc_mon <- xml2::read_html(htmltools::renderTags(mod_monitoramento_ui("monitoramento"))$html)
stopifnot(length(xml2::xml_find_all(doc_mon, "//*[@data-obs-delineamento='monitoramento']")) == 1L)
ids_mon <- xml2::xml_attr(xml2::xml_find_all(doc_mon, "//*[@id]"), "id")
stopifnot(!anyDuplicated(ids_mon[!grepl("^tab-[0-9]+-", ids_mon)]), all(paste0("monitoramento-metodologia_",c("esquerda","direita")) %in% ids_mon))
cat("OK: monitoramento integrado ao mesmo componente, com IDs únicos.\n")
