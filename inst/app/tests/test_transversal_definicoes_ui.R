# Executar da raiz de TRILHA. Verifica posição e unicidade dos campos movidos.
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")
ui <- mod_planejamento_observacional_ui("teste", tipo = "transversal_comparativo")
doc <- xml2::read_html(htmltools::renderTags(ui)$html)
grupos <- xml2::xml_find_first(doc, "//*[contains(concat(' ',normalize-space(@class),' '),' obs-grupos-quantidades ')]")
protocolo <- xml2::xml_find_first(doc, "//*[contains(concat(' ',normalize-space(@class),' '),' obs-protocolo-transversal ')]")
stopifnot(!inherits(grupos, "xml_missing"), !inherits(protocolo, "xml_missing"))
ids_grupos <- xml2::xml_attr(xml2::xml_find_all(grupos, ".//*[@id]"), "id")
esquerda_grupos <- xml2::xml_find_first(grupos, ".//*[contains(concat(' ',normalize-space(@class),' '),' obs-grupos-identificacao ')]")
direita_grupos <- xml2::xml_find_first(grupos, ".//*[contains(concat(' ',normalize-space(@class),' '),' obs-quantidades-coluna ')]")
stopifnot(length(xml2::xml_find_all(esquerda_grupos, ".//*[@id='teste-fator2_nome']")) == 1L,
  length(xml2::xml_find_all(esquerda_grupos, ".//*[@id='teste-fator2_niveis']")) == 1L,
  length(xml2::xml_find_all(direita_grupos, ".//*[@id='teste-fator2_niveis']")) == 0L,
  xml2::xml_attr(xml2::xml_find_first(esquerda_grupos, ".//*[@id='teste-fator2_niveis']"), "value") == "Nível 1, Nível 2")
ids_protocolo <- xml2::xml_attr(xml2::xml_find_all(protocolo, ".//*[@id]"), "id")
paineis <- xml2::xml_find_all(protocolo, ".//*[contains(concat(' ',normalize-space(@class),' '),' obs-def-painel ')]")
ids_coluna <- lapply(paineis, function(x) xml2::xml_attr(xml2::xml_find_all(x, ".//*[@id]"), "id"))
stopifnot(length(paineis) == 2L,
  all(paste0("teste-", c("ui_vars_resposta_campos", "procedimentos_coleta", "repeticoes_bancada")) %in% ids_coluna[[1]]),
  all(paste0("teste-", c("local_periodo", "periodo_coleta", "criterios_coleta", "origem_lotes", "origem_lotes_detalhes")) %in% ids_coluna[[2]]),
  !any(paste0("teste-", c("tipo_unidade", "unidade_item", "n_uas", "ui_amostra_categorias")) %in% ids_protocolo))
stopifnot(all(paste0("teste-", c("pergunta", "tipo_unidade", "amostras_compostas", "ui_amostra_categorias", "sitios_transversal_campos")) %in% ids_grupos),
  all(paste0("teste-", c("ui_vars_resposta_campos", "adicionar_resposta", "procedimentos_coleta")) %in% ids_protocolo),
  !"teste-ui_vars_resposta_campos" %in% ids_grupos,
  !"teste-ui_amostra_categorias" %in% ids_protocolo)
ids <- xml2::xml_attr(xml2::xml_find_all(doc, "//*[@id]"), "id")
stopifnot(!any(paste0("teste-", c("exemplo_transversal", "usar_exemplo_transversal",
  "confirmar_exemplo_transversal", "previa_exemplo_transversal", "estado_exemplo_transversal")) %in% ids))
# A lista de exemplos da aba Tipo saiu a pedido do autor (16/10/2026, ver
# docs/REVISAO_TRANSVERSAL_LAYOUT_EXEMPLOS.md); os exemplos ficam no seletor.
stopifnot(length(xml2::xml_find_all(doc, "//ul[@class='obs-exemplos-orientacao']")) == 0L)
rotulos <- function(id) trimws(xml2::xml_text(xml2::xml_find_all(doc, sprintf("//*[@id='%s']/li/a", id))))
stopifnot(
  identical(rotulos("teste-etapas"), c("Tipo", "Definições", "Desenho", "Tabelas de coleta", "Metodologia", "Resumo", "Conceitos de apoio")),
  identical(rotulos("teste-definicoes_transversal"), c("Grupos e Quantidades", "Plano de Coletas e Medições")),
  identical(rotulos("teste-metodologia_transversal"), c("Texto metodológico", "Modelo e cuidados")))
# As abas (tab-1234-1) levam um número sorteado pelo Shiny; a página renumera os repetidos.
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]),
  "Grupos e Quantidades" %in% xml2::xml_text(xml2::xml_find_all(doc, "//a[@data-value='grupos_quantidades']")))
tipos <- obs_tipos_unidade(TRUE)
stopifnot(length(tipos) == 14L, !anyDuplicated(unname(tipos)),
  all(c("na", "naturais", "instaladas", "estacao", "transecto", "parcela", "agua", "sedimento", "lote", "outro") %in% tipos),
  length(obs_tipos_unidade(FALSE)) == 3L)
cat("OK: blocos nas subabas corretas, IDs únicos, 14 opções de UA e três opções gerais preservadas.\n")
