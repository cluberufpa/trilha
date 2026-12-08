# Executar de catalyser/inst/app. Exercita o formulário e as duas saídas reais.
library(shiny)
if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("../../R/impacto_areas.R", encoding = "UTF-8")
source("../../R/escalas_amostrais.R", encoding = "UTF-8")
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("modules/registro_variantes.R", encoding = "UTF-8")
source("modules/mod_planejamento_observacional.R", encoding = "UTF-8")

destino <- Sys.getenv("TRANSVERSAL_PREVIA", unset = tempfile("transversal_"))
dir.create(destino, recursive = TRUE, showWarnings = FALSE)
testServer(mod_planejamento_observacional_server,
  args = list(tipo = "transversal_comparativo", ficha_destino_rv = NULL), {
    session$setInputs(fator_nome = "especie",
      fator_niveis = "Tambaqui, Gurijuba, Pescada-amarela, Pescada-corvina, Uritinga",
      n_uas = 5, tipo_pool = "desigual", pool_grupo_1 = 2, pool_grupo_2 = 1,
      pool_grupo_3 = 1, pool_grupo_4 = 3, pool_grupo_5 = 3,
      pergunta = "Como a composição lipídica das bexigas natatórias varia entre espécies?",
      unidade_item = "bexiga natatória",
      n_vars_resposta = 1, var_nome_1 = "lipidios", var_unidade_1 = "%")
    session$flushReact()
    coleta <- tabela_coleta_dados()
    resumo <- resumo_transversal()
    stopifnot(nrow(coleta) == 25L, !anyDuplicated(coleta$ua),
      sum(resumo[["Itens previstos"]]) == 50L,
      identical(resumo[["Itens por UA"]], c(2L, 1L, 1L, 3L, 3L)),
      all(coleta$lipidios == ""), all(coleta$lote_origem == ""))
    texto <- texto_metodologia_artigo_str()
    stopifnot(grepl("Será realizado", texto), grepl("A definir", texto),
      grepl("bexiga natatória", texto, fixed = TRUE),
      any(grepl("bexiga natatória", dicionario_dados()$descricao, fixed = TRUE)),
      identical(ficha()$hierarquia$item_por_ua, "bexiga natatória"),
      !grepl("foi aplicada|Foram analisadas", texto))
    excel <- file.path(destino, "coleta_transversal.xlsx")
    word <- file.path(destino, "metodologia_transversal.docx")
    escrever_excel_transversal(coleta, orientacoes_transversal(), excel)
    escrever_word_transversal(word, input$pergunta, texto, resumo,
      dicionario_dados(), cuidados_transversal, coleta, esquema_transversal(),
      item = input$unidade_item)
    ggplot2::ggsave(file.path(destino, "esquema_transversal.png"), esquema_transversal(),
      width = 10, height = 6.1, dpi = 150, bg = "white")
    stopifnot(identical(openxlsx::getSheetNames(excel), c("coleta", "orientacoes")),
      nrow(openxlsx::read.xlsx(excel, sheet = "coleta")) == 25L)
    conteudo <- officer::docx_summary(officer::read_docx(word))$text
    stopifnot(any(grepl("Distribuição prevista", conteudo)),
      any(grepl("50 itens ou unidades físicas", conteudo)),
      any(grepl("bexiga natatória", conteudo, fixed = TRUE)),
      any(grepl("Planilha de coleta", conteudo)))
    # O Word contém a figura e duas seções horizontais, seguidas de retrato.
    pasta_doc <- tempfile("word_xml_")
    dir.create(pasta_doc)
    utils::unzip(word, exdir = pasta_doc)
    xml <- xml2::read_xml(file.path(pasta_doc, "word", "document.xml"))
    ns <- xml2::xml_ns(xml)
    paginas <- xml2::xml_find_all(xml, "//w:sectPr/w:pgSz", ns)
    stopifnot(sum(xml2::xml_attr(paginas, "orient") == "landscape", na.rm = TRUE) == 2L,
      length(xml2::xml_find_all(xml, "//w:drawing", ns)) == 1L,
      length(xml2::xml_find_all(xml, "//w:tbl", ns)) == 3L)
    unlink(pasta_doc, recursive = TRUE)
    # Uma resposta não pode sobrescrever o identificador da UA.
    session$setInputs(var_nome_1 = "ua")
    stopifnot(inherits(try(tabela_coleta_dados(), silent = TRUE), "try-error"))
    session$setInputs(var_nome_1 = "lipidios")
    session$flushReact()
    # Categorias podem ter números distintos de UAs, com pool próprio.
    session$setInputs(uas_grupo_1 = 2, uas_grupo_2 = 3, uas_grupo_3 = 4,
      uas_grupo_4 = 5, uas_grupo_5 = 6)
    session$flushReact()
    coleta_desigual <- tabela_coleta_dados()
    resumo_desigual <- resumo_transversal()
    stopifnot(nrow(coleta_desigual) == 20L,
      identical(resumo_desigual$UAs, 2:6),
      sum(resumo_desigual[["Itens previstos"]]) == 44L,
      identical(as.integer(table(factor(coleta_desigual$especie,
        levels = resumo_desigual$Grupo))), 2:6),
      !anyDuplicated(coleta_desigual$ua),
      grepl("20 unidades amostrais", texto_metodologia_artigo_str(), fixed = TRUE),
      !grepl("unidades amostrais por grupo", texto_metodologia_artigo_str(), fixed = TRUE))
    escrever_excel_transversal(coleta_desigual, orientacoes_transversal(),
      file.path(destino, "coleta_transversal_uas_desiguais.xlsx"))
    stopifnot(nrow(openxlsx::read.xlsx(file.path(destino,
      "coleta_transversal_uas_desiguais.xlsx"), sheet = "coleta")) == 20L)
    word_desigual <- file.path(destino, "metodologia_transversal_uas_desiguais.docx")
    escrever_word_transversal(word_desigual, input$pergunta,
      texto_metodologia_artigo_str(), resumo_desigual, dicionario_dados(),
      cuidados_transversal, coleta_desigual, esquema_transversal())
    stopifnot(any(grepl("20 unidades amostrais",
      officer::docx_summary(officer::read_docx(word_desigual))$text, fixed = TRUE)))
    session$setInputs(tipo_transversal = "dois_fatores", fator_nome = "especie",
      fator_niveis = "Espécie A, Espécie B", fator2_nome = "sexo",
      fator2_niveis = "Fêmea, Macho")
    session$flushReact()
    dupla <- tabela_coleta_dados()
    stopifnot(nrow(dupla) == 20L, all(c("especie", "sexo") %in% names(dupla)),
      all(table(dupla$especie, dupla$sexo) == 5L),
      sum(resumo_transversal()[["Itens previstos"]]) == 20L,
      "sexo" %in% dicionario_dados()$coluna,
      grepl("especie e sexo", texto_metodologia_artigo_str(), fixed = TRUE))
    session$setInputs(pool_combinacao_1 = 2)
    session$flushReact()
    stopifnot(sum(resumo_transversal()[["Itens previstos"]]) == 25L,
      sum(tabela_coleta_dados()$pool) == 25L)
    escrever_excel_transversal(tabela_coleta_dados(), orientacoes_transversal(),
      file.path(destino, "coleta_transversal_dois_fatores.xlsx"))
    escrever_word_transversal(file.path(destino, "metodologia_transversal_dois_fatores.docx"),
      input$pergunta, texto_metodologia_artigo_str(), resumo_transversal(),
      dicionario_dados(), cuidados_transversal, tabela_coleta_dados(), esquema_transversal())
    ggplot2::ggsave(file.path(destino, "esquema_transversal_dois_fatores.png"), esquema_transversal(),
      width = 10, height = 6.1, dpi = 150, bg = "white")
    # A variante grava o desenho e as análises previstas na ficha.
    stopifnot(identical(ficha()$variante, "dois_fatores"),
      length(ficha()$analises_previstas) == 0L,
      is.null(ficha()$analise_sugerida))
    session$setInputs(tipo_transversal = "um_fator")
    session$flushReact()
    stopifnot(!"sexo" %in% names(tabela_coleta_dados()))

    # Cenário usado pela atividade externa: três faixas, cinco estações por
    # faixa, uma amostra por estação e coordenadas previstas; pool = 1 não é
    # amostra composta.
    session$setInputs(fator_nome = "faixa_ambiental",
      fator_niveis = "Estuário interno, Estuário externo, Costa",
      uas_grupo_1 = 5, uas_grupo_2 = 5, uas_grupo_3 = 5,
      pool_grupo_1 = 1, pool_grupo_2 = 1, pool_grupo_3 = 1,
      unidade_item = "garrafa de água (1 L)",
      tipo_unidade = "estacao", registrar_coordenadas = TRUE, precisao_gps_m = 5,
      espacamento_minimo_m = "", justificativa_espacamento = "Piloto com maré e hidrodinâmica.",
      n_vars_resposta = 1, var_nome_1 = "salinidade", var_unidade_1 = "psu")
    session$flushReact()
    coleta_estacoes <- tabela_coleta_dados()
    stopifnot(nrow(coleta_estacoes) == 15L,
      identical(as.integer(table(factor(coleta_estacoes$faixa_ambiental,
        levels = c("Estuário interno", "Estuário externo", "Costa")))), rep(5L, 3)),
      all(coleta_estacoes$pool == 1L),
      all(c("latitude_wgs84", "longitude_wgs84", "precisao_gps_m") %in% names(coleta_estacoes)),
      all(coleta_estacoes$latitude_wgs84 == ""),
      all(coleta_estacoes$longitude_wgs84 == ""),
      all(coleta_estacoes$precisao_gps_m == 5L))
    texto_estacoes <- texto_metodologia_artigo_str()
    stopifnot(grepl("Não haverá amostra composta", texto_estacoes, fixed = TRUE),
      grepl("garrafa de água (1 L)", texto_estacoes, fixed = TRUE),
      grepl("hidrodinâmica", texto_estacoes, ignore.case = TRUE),
      grepl("5 m", texto_estacoes, fixed = TRUE),
      all(c("latitude_wgs84", "longitude_wgs84", "precisao_gps_m") %in% dicionario_dados()$coluna),
      any(grepl("Hidrodinâmica e estudo-piloto", orientacoes_transversal()$campo, fixed = TRUE)),
      any(grepl("Item ou porção física", orientacoes_transversal()$campo, fixed = TRUE)),
      identical(ficha()$hierarquia$localizacao_planejada$precisao_horizontal_m, 5L))
    stopifnot(any(grepl("Estação ou ponto de coleta", orientacoes_contexto()$orientacao, fixed = TRUE)))
    excel_estacoes <- file.path(destino, "coleta_estacoes_ambientais.xlsx")
    escrever_excel_transversal(coleta_estacoes, orientacoes_transversal(), excel_estacoes)
    stopifnot(all(c("latitude_wgs84", "longitude_wgs84", "precisao_gps_m") %in%
      names(openxlsx::read.xlsx(excel_estacoes, sheet = "coleta"))))
})
ui <- as.character(mod_planejamento_observacional_ui("teste", "transversal_comparativo"))
stopifnot(!grepl("teste-baixar_projeto|teste-baixar_dicionario", ui),
  grepl("teste-baixar_planilha", ui), grepl("teste-baixar_relatorio", ui))
stopifnot(grepl("teste-ui_amostra_categorias", ui),
  !grepl('id="teste-n_uas"|id="teste-tipo_pool"', ui),
  !grepl("teste-usar_exercicio_faixas", ui), grepl("teste-registrar_coordenadas", ui))
stopifnot(grepl("teste-unidade_item", ui), grepl("garrafa de água", ui, fixed = TRUE))
stopifnot(grepl('data-value="Definições"', ui), grepl('data-value="Desenho"', ui), grepl('data-value="Resumo"', ui),
  lengths(regmatches(ui, gregexpr('id="teste-baixar_planilha"', ui))) == 1L,
  lengths(regmatches(ui, gregexpr('id="teste-baixar_relatorio"', ui))) == 1L)
# Variantes do transversal: seletor na aba Tipo, campos e análises previstas.
stopifnot(grepl("teste-tipo_transversal", ui), grepl("teste-variante_analises", ui),
  !grepl("teste-usar_fator2", ui), grepl("teste-fator2_nome", ui))
testServer(mod_planejamento_observacional_server,
           args = list(tipo = "transversal_comparativo", ficha_destino_rv = NULL), {
  session$flushReact()
  f <- ficha()
  # Nenhum teste é assumido pelo formulário.
  stopifnot(identical(f$variante, "um_fator"), length(f$analises_previstas) == 0L,
            is.null(f$eixos$segundo_fator))
  # Tempo como fator: o segundo fator vira o tempo (UAs diferentes em cada tempo).
  session$setInputs(tipo_transversal = "tempo_fator", fator2_nome = "sexo", ocasioes_transversal = "T1, T2, T3", unidades_tempo = "novas")
  session$flushReact()
  f <- ficha()
  stopifnot(identical(f$variante, "tempo_fator"), length(f$analises_previstas) == 0L,
            identical(f$eixos$segundo_fator$coluna, "tempo"),
            identical(f$eixos$segundo_fator$nomes, c("T1", "T2", "T3")))
  # Sítios dentro de categorias: a comparação ambiental é a das categorias.
  session$setInputs(tipo_transversal = "sitios_categorias", comparacao_ambiental = "faixas")
  session$flushReact()
  f <- ficha()
  stopifnot(identical(f$variante, "sitios_categorias"), is.null(f$eixos$segundo_fator),
            length(f$analises_previstas) == 0L,
            any(grepl("réplica é o ambiente", as.character(output$aviso_comparacao_ambiental), fixed = TRUE)))
  # Mexer nas caixas vale: a sugerida passa a ser a primeira marcada.
  session$setInputs(tipo_transversal = "um_fator")
  session$setInputs(analises_previstas = c("kruskal_wallis", "anova_um_fator"))
  f <- ficha()
  stopifnot(identical(f$analises_previstas, c("kruskal_wallis", "anova_um_fator")),
            is.null(f$analise_sugerida))
})
testServer(mod_planejamento_observacional_server,
           args = list(tipo = "transversal_comparativo", ficha_destino_rv = NULL), {
  session$setInputs(fator_nome = "habitat", fator_niveis = "Manguezal, Praia", tipo_unidade = "estacao",
    tipo_transversal = "sitios_categorias", uas_grupo_1 = 2, uas_grupo_2 = 3,
    sitios_categoria_1 = "M1, M2", sitios_categoria_2 = "P1, P2, P3", amostras_compostas = FALSE,
    n_vars_resposta = 1, var_nome_1 = "salinidade", var_unidade_1 = "PSU")
  session$flushReact()
  stopifnot(nrow(tabela_coleta_dados()) == 5L,
    identical(tabela_coleta_dados()$sitio, c("M1", "M2", "P1", "P2", "P3")),
    "sitio" %in% dicionario_dados()$coluna,
    identical(ficha()$hierarquia$sitios_por_categoria$Manguezal, c("M1", "M2")),
    grepl("M1: 1 UAs; M2: 1 UAs", texto_metodologia_artigo_str(), fixed = TRUE))
  # Sítios aninhados (17/10/2026): o mesmo código em categorias diferentes
  # indica lugares distintos, e a planilha continua com uma linha por UA.
  session$setInputs(sitios_categoria_2 = "M1, P2, P3")
  stopifnot(nrow(tabela_coleta_dados()) == 5L)
  session$setInputs(sitios_categoria_2 = "P1, P2, P3", tipo_transversal = "um_fator",
    amostras_compostas = TRUE, pool_grupo_1 = 2, pool_grupo_2 = 3)
  stopifnot(sum(resumo_transversal()[["Itens previstos"]]) == 13L,
    !grepl("contribuirá com a mesma", texto_metodologia_artigo_str()),
    any(grepl("Formação do pool", pendencias_transversal())))
  session$setInputs(protocolo_pool = "Cada item contribuirá com 2 g; não compartilhar itens entre UAs.",
    repeticoes_bancada = TRUE, origem_lotes = TRUE)
  stopifnot(grepl("2 g", texto_metodologia_artigo_str(), fixed = TRUE),
    any(grepl("bancada", cuidados_transversal_plano())), any(grepl("lote", cuidados_transversal_plano())))
  session$setInputs(amostras_compostas = FALSE)
  stopifnot(sum(resumo_transversal()[["Itens previstos"]]) == 5L)
  session$setInputs(amostras_compostas = TRUE)
  stopifnot(sum(resumo_transversal()[["Itens previstos"]]) == 13L)
  session$setInputs(tipo_transversal = "tempo_fator", ocasioes_transversal = "Seca, Chuva", unidades_tempo = "novas")
  stopifnot(nrow(tabela_coleta_dados()) == 20L, "tempo" %in% names(tabela_coleta_dados()),
    grepl("unidades diferentes", texto_metodologia_artigo_str()),
    grepl("UAs diferentes em cada ocasião", esquema_transversal()$labels$subtitle, fixed = TRUE))
  session$setInputs(unidades_tempo = "repetidas")
  stopifnot(inherits(try(tabela_coleta_dados(), silent = TRUE), "try-error"),
    inherits(try(esquema_transversal(), silent = TRUE), "try-error"),
    grepl("reenquadramento", texto_metodologia_artigo_str()))
  session$setInputs(var_nome_1 = "", var_unidade_1 = "", n_vars_resposta = 3)
  campos <- xml2::read_html(paste(as.character(output$ui_vars_resposta_campos), collapse = "\n"))
  for (sufixo in c("var_nome_1", "var_unidade_1")) {
    campo <- xml2::xml_find_first(campos, paste0("//input[contains(@id, '", sufixo, "')]"))
    stopifnot(identical(xml2::xml_attr(campo, "value"), ""))
  }
  session$setInputs(contexto_ambiental = TRUE, comparacao_ambiental = "faixas")
  stopifnot(identical(comparacao_ambiental_efetiva(), "faixas"))
  session$setInputs(contexto_ambiental = FALSE)
  stopifnot(identical(comparacao_ambiental_efetiva(), "na"), identical(input$comparacao_ambiental, "faixas"))
  session$setInputs(contexto_ambiental = TRUE)
  stopifnot(identical(comparacao_ambiental_efetiva(), "faixas"))
})
cat("Transversal: planilha e Word verificados. Prévia em", destino, "\n")
