# Executar da raiz; preservação do registro anterior e propagação dos novos campos.
library(shiny)
if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/ficha_planejamento.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")
testServer(mod_planejamento_observacional_server,
  args = list(tipo = "transversal_comparativo", ficha_destino_rv = NULL), {
    session$setInputs(tipo_transversal = "um_fator", n_vars_resposta = 2)
    inicial <- xml2::read_html(paste(as.character(output$ui_vars_resposta_campos), collapse = "\n"))
    stopifnot(all(xml2::xml_attr(xml2::xml_find_all(inicial, "//input[contains(@id,'var_nome_') or contains(@id,'var_unidade_')]"), "value") == ""))
    anterior <- "Estuário Caeté; período a confirmar após autorização."
    session$setInputs(local_periodo = anterior, fator_nome = "habitat", fator_niveis = "A, B",
      tipo_unidade = "naturais", unidade_item = "amostra de água", uas_grupo_1 = 3, uas_grupo_2 = 7,
      var_nome_1 = "temperatura", var_unidade_1 = "°C", var_nome_2 = "salinidade", var_unidade_2 = "PSU",
      criterios_coleta = "Selecionar unidades elegíveis dentro de cada grupo.",
      procedimentos_coleta = "Refrigerar e medir sob o mesmo protocolo.")
    stopifnot(identical(input$local_periodo, anterior), identical(local_periodo_transversal(), anterior),
      grepl(anterior, texto_metodologia_artigo_str(), fixed = TRUE), nrow(tabela_coleta_dados()) == 10L)
    session$setInputs(periodo_coleta = "Outubro de 2026", origem_lotes = TRUE,
      origem_lotes_detalhes = "Registrar barco e lote; selecionar unidades em diferentes lotes.", repeticoes_bancada = TRUE)
    stopifnot(identical(input$local_periodo, anterior),
      grepl("Outubro de 2026", local_periodo_transversal(), fixed = TRUE),
      grepl("Registrar barco e lote", texto_metodologia_artigo_str(), fixed = TRUE),
      any(grepl("Outubro de 2026", orientacoes_transversal()$orientacao, fixed = TRUE)),
      any(grepl("Registrar barco e lote", orientacoes_transversal()$orientacao, fixed = TRUE)),
      identical(ficha()$hierarquia$plano_coletas_medicoes$local_registro, anterior),
      identical(ficha()$hierarquia$plano_coletas_medicoes$periodo, "Outubro de 2026"),
      isTRUE(ficha()$hierarquia$plano_coletas_medicoes$repeticoes_bancada),
      nrow(tabela_coleta_dados()) == 10L, attr(esquema_transversal(), "transversal_layout")$total_uas == 10L)
    session$setInputs(origem_lotes = FALSE)
    stopifnot(nzchar(input$origem_lotes_detalhes), identical(origem_lotes_transversal(), ""),
      !grepl("Registrar barco e lote", texto_metodologia_artigo_str(), fixed = TRUE))
    session$setInputs(origem_lotes = TRUE, n_vars_resposta = 3)
    campos <- xml2::read_html(paste(as.character(output$ui_vars_resposta_campos), collapse = "\n"))
    stopifnot(identical(xml2::xml_attr(xml2::xml_find_first(campos, "//input[contains(@id,'var_nome_1')]"), "value"), "temperatura"),
      identical(xml2::xml_attr(xml2::xml_find_first(campos, "//input[contains(@id,'var_nome_3')]"), "value"), ""),
      grepl("Registrar barco e lote", texto_metodologia_artigo_str(), fixed = TRUE))
    cat("OK: registro antigo intacto; período, origem, medições e contagens ligados às saídas; sem preenchimento por exemplos.\n")
  })
