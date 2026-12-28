# Executar a partir de catalyser/inst/app.
# Delineamento Monitoramento (série temporal): calendário, nomes de coluna,
# tabela tidy, metadados, Excel com fórmula, desenho e Word.
library(shiny)
if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source(file.path("modules", "ficha_planejamento.R"), encoding = "UTF-8")
source(file.path("modules", "mod_monitoramento.R"), encoding = "UTF-8")

# 1. Nomes de coluna limpos: sem acento, sem sinal, minúsculos, unidade junto.
stopifnot(
  identical(limpar_nome("Captura (kg)"), "captura_kg"),
  identical(limpar_nome("Produção"), "producao"),
  identical(limpar_nome("Peso  médio"), "peso_medio"),
  identical(limpar_nome("CPUE"), "cpue")
)

# 2. O calendário segue a frequência, sempre com seq() de datas.
mensal <- datas_da_serie(as.Date("2026-01-15"), as.Date("2026-06-20"), "mensal")
stopifnot(
  length(mensal) == 6L,
  all(format(mensal, "%d") == "01"),
  identical(min(mensal), as.Date("2026-01-01")),
  identical(max(mensal), as.Date("2026-06-01"))
)
quinzenal <- datas_da_serie(as.Date("2026-01-10"), as.Date("2026-03-20"), "quinzenal")
stopifnot(
  length(quinzenal) == 6L,
  identical(format(quinzenal, "%d"), c("01", "16", "01", "16", "01", "16"))
)
semanal <- datas_da_serie(as.Date("2026-01-05"), as.Date("2026-01-25"), "semanal")
stopifnot(
  length(semanal) == 3L,
  all(weekdays(semanal) == weekdays(as.Date("2026-01-05")))  # 05/01/2026 é segunda
)
diaria <- datas_da_serie(as.Date("2026-03-01"), as.Date("2026-03-10"), "diaria")
stopifnot(length(diaria) == 10L, identical(diaria, seq(as.Date("2026-03-01"), as.Date("2026-03-10"), by = "1 day")))
# Pontas trocadas não quebram: o período fecha na data de início.
stopifnot(length(datas_da_serie(as.Date("2026-05-10"), as.Date("2026-05-01"), "diaria")) == 1L)

# 3. A configuração reúne a aba 1: locais sem nome ganham rótulo, medida vazia sai,
#    esforço vira coluna e o índice marcado vira coluna _por_ com marca de CPUE.
cfg <- montar_config(
  inicio = as.Date("2026-01-01"), fim = as.Date("2027-12-01"), frequencia = "mensal",
  horario = "06h", hora_real = TRUE,
  locais_raw = c("Porto", ""),
  tem_esforco = TRUE, unidade_esforco = "viagens",
  medidas_raw = data.frame(nome = c("captura", ""), unidade = c("kg", ""), stringsAsFactors = FALSE),
  indices_marcados = c(TRUE, FALSE)
)
stopifnot(
  length(cfg$datas) == 24L,
  identical(cfg$locais, c("Porto", "Ponto 2")),
  nrow(cfg$medidas) == 1L, identical(cfg$medidas$coluna, "captura_kg"),
  identical(cfg$esforco_col, "esforco_viagens"),
  nrow(cfg$indices) == 1L,
  identical(cfg$indices$coluna, "captura_kg_por_viagens"),
  identical(cfg$indices$coluna_medida, "captura_kg"),
  isTRUE(cfg$indices$cpue)
)
# Sem esforço não há coluna de esforço nem índice, mesmo com a caixa marcada.
sem_esforco <- montar_config(
  inicio = as.Date("2026-01-01"), fim = as.Date("2026-06-01"), frequencia = "mensal",
  horario = "", hora_real = FALSE, locais_raw = "Rio",
  tem_esforco = FALSE, unidade_esforco = "viagens",
  medidas_raw = data.frame(nome = "captura", unidade = "kg", stringsAsFactors = FALSE),
  indices_marcados = TRUE
)
stopifnot(is.null(sem_esforco$esforco_col), nrow(sem_esforco$indices) == 0L)
# Regressão: sem nenhum índice marcado (o estado em que a tela abre), a tabela
# de índices nasce vazia sem erro, com esforço desligado ou ligado.
padrao <- montar_config(
  inicio = as.Date("2026-01-01"), fim = as.Date("2027-12-01"), frequencia = "mensal",
  horario = "", hora_real = FALSE, locais_raw = c("Porto", "Praia"),
  tem_esforco = FALSE, unidade_esforco = "viagens",
  medidas_raw = data.frame(nome = "captura", unidade = "kg", stringsAsFactors = FALSE),
  indices_marcados = FALSE
)
sem_marcar <- montar_config(
  inicio = as.Date("2026-01-01"), fim = as.Date("2027-12-01"), frequencia = "mensal",
  horario = "", hora_real = FALSE, locais_raw = "Porto",
  tem_esforco = TRUE, unidade_esforco = "viagens",
  medidas_raw = data.frame(nome = "captura", unidade = "kg", stringsAsFactors = FALSE),
  indices_marcados = FALSE
)
stopifnot(
  nrow(padrao$indices) == 0L, nrow(sem_marcar$indices) == 0L,
  identical(names(padrao$indices), c("coluna", "coluna_medida", "coluna_esforco", "cpue"))
)

# 4. A tabela tidy: 24 datas × 2 locais = 48 linhas; hora logo após local;
#    observação sempre existe; a data anda devagar e o local percorre.
tab <- montar_tabela(cfg$datas, cfg$locais, cfg$hora, cfg$medidas$coluna,
                     cfg$esforco_col, cfg$indices$coluna)
stopifnot(
  nrow(tab) == 48L,
  identical(names(tab), c("data", "local", "hora", "captura_kg",
                          "esforco_viagens", "captura_kg_por_viagens", "observacao")),
  identical(tab$data[1:2], rep(format(cfg$datas[1], "%Y-%m-%d"), 2)),
  identical(tab$local[1:2], c("Porto", "Ponto 2")),
  all(is.na(tab$captura_kg)), all(tab$observacao == "")
)

# 5. Os metadados reproduzem a aba 1, com o índice descrito em palavras.
met <- montar_metadados(cfg)
stopifnot(
  any(met$campo == "delineamento" & met$valor == "Monitoramento (série temporal)"),
  any(met$campo == "frequência" & met$valor == "Mensal"),
  any(met$campo == "locais" & grepl("Porto", met$valor, fixed = TRUE)),
  any(met$campo == "unidade do esforço" & met$valor == "viagens"),
  any(grepl("^índice: captura_kg_por_viagens$", met$campo) &
        grepl("dividido por esforco_viagens (CPUE)", met$valor, fixed = TRUE))
)

# 6. O Excel sai com as duas abas e a fórmula viva nas colunas de índice.
if (requireNamespace("openxlsx", quietly = TRUE)) {
  alvo <- tempfile(fileext = ".xlsx")
  escrever_excel(alvo, tab, met, cfg$indices)
  partes <- utils::unzip(alvo, list = TRUE)$Name
  stopifnot(all(c("xl/worksheets/sheet1.xml", "xl/worksheets/sheet2.xml") %in% partes))
  extraido <- tempfile("xlsx_"); dir.create(extraido)
  utils::unzip(alvo, exdir = extraido)
  folha_dados <- readLines(file.path(extraido, "xl", "worksheets", "sheet1.xml"),
                           encoding = "UTF-8", warn = FALSE)
  stopifnot(any(grepl("IF(OR(", folha_dados, fixed = TRUE)))
  unlink(c(alvo, extraido), recursive = TRUE)
} else {
  message("openxlsx ausente: teste do Excel pulado.")
}

# 7. Configuração reativa e resumo ao vivo: 12 datas, 2 locais e um índice;
#    a série curta mostra os dois avisos gentis (nada bloqueia).
testServer(mod_monitoramento_server, args = list(), {
  session$setInputs(
    inicio = as.Date("2026-01-01"), fim = as.Date("2026-12-01"), frequencia = "mensal",
    horario = "", hora_real = "nao", tem_esforco = "sim", unidade_esforco = "viagens",
    local_1 = "Porto", local_2 = "Praia",
    medida_nome_1 = "captura", medida_unidade_1 = "kg", indice_1 = TRUE
  )
  session$flushReact()
  c0 <- cfg()
  stopifnot(length(c0$datas) == 12L, length(c0$locais) == 2L, nrow(c0$indices) == 1L)
  # Série curta: o resumo avisa (nada bloqueia).
  res <- output$resumo
  html <- if (is.list(res) && !is.null(res$html)) as.character(res$html) else as.character(res)
  stopifnot(
    any(grepl("2 pontos · 12 campanhas · 24 linhas", html, fixed = TRUE)),
    any(grepl("24 combinações de ponto e campanha não são 24 locais", html, fixed = TRUE)),
    any(grepl("menos de dois anos", html, fixed = TRUE)),
    any(grepl("tendência", html, fixed = TRUE))
  )
})

# 7b. O estado em que a aba abre (esforço desligado, nenhum índice marcado)
#     também rende o resumo e a tabela completa sem erro de R.
testServer(mod_monitoramento_server, args = list(), {
  session$setInputs(
    inicio = as.Date("2026-01-01"), fim = as.Date("2027-12-01"), frequencia = "mensal",
    horario = "", hora_real = "nao", tem_esforco = "nao",
    local_1 = "Porto", local_2 = "Praia",
    medida_nome_1 = "captura", medida_unidade_1 = "kg", indice_1 = FALSE
  )
  session$flushReact()
  c0 <- cfg()
  stopifnot(nrow(c0$indices) == 0L, is.null(c0$esforco_col))
  res <- output$resumo
  html <- if (is.list(res) && !is.null(res$html)) as.character(res$html) else as.character(res)
  stopifnot(
    any(grepl("24 campanhas · 48 linhas", html, fixed = TRUE)),
    !any(grepl("differing number of rows", html, fixed = TRUE))
  )
  # A tabela paginada traz todas as linhas, não só as primeiras: no JSON do
  # DT, cada local aparece uma vez por data (24 datas × 2 locais = 48).
  dt <- output$tabela
  stopifnot(
    is.character(dt), length(dt) == 1,
    length(gregexpr('"Porto"', dt, fixed = TRUE)[[1]]) == 24,
    length(gregexpr('"Praia"', dt, fixed = TRUE)[[1]]) == 24
  )
})

# 8. Uma única data e resposta vazia também devem formar desenhos válidos.
cfg_unica <- sem_esforco
cfg_unica$datas <- as.Date("2026-05-10")
cfg_unica$medidas <- cfg_unica$medidas[FALSE, ]
stopifnot(length(ggplot2::ggplot_build(desenhar_plano_monitoramento(cfg_unica))$data) > 0L)
stopifnot(length(ggplot2::ggplot_build(desenhar_plano_monitoramento(cfg))$data) > 0L)

# 9. Um ponto só: nada de "1 pontos", e a unidade é dita com todas as letras.
texto_unico <- paste(conteudo_metodologia_monitoramento(sem_esforco)$paragrafos, collapse = " ")
svg_unico <- as.character(esquema_monitoramento_svg(sem_esforco))
met_unico <- montar_metadados(sem_esforco)
stopifnot(!grepl("\\b1 (pontos|campanhas|registros|observações|dias)", paste(texto_unico, svg_unico)),
  grepl("A unidade é um ponto só, Rio", texto_unico, fixed = TRUE), grepl("e não 6 locais", texto_unico, fixed = TRUE),
  met_unico$valor[met_unico$campo == "unidade"] == mon_unidade_texto(sem_esforco), grepl("não são mais locais", svg_unico, fixed = TRUE))

# 10. A troca de datas e de frequência chega ao desenho; erro de preenchimento vira aviso claro.
testServer(mod_monitoramento_server, args = list(), {
  session$setInputs(
    inicio = as.Date("2027-01-01"), fim = as.Date("2028-12-01"), frequencia = "mensal",
    horario = "", hora_real = "nao", tem_esforco = "nao",
    local_1 = "Porto", local_2 = "Praia",
    medida_nome_1 = "captura", medida_unidade_1 = "kg", indice_1 = FALSE
  )
  session$flushReact()
  stopifnot(nzchar(output$desenho$src), is.null(mon_ciclo_texto(modifyList(cfg(), list(datas = cfg()$datas)))))
  # Coleta no dia 15 e fim no dia 1: dezembro fica de fora, e a tela avisa.
  stopifnot(is.null(mon_mes_perdido(as.Date("2026-01-01"), as.Date("2027-12-31"), "mensal", 31)),
    grepl("12/2027", mon_mes_perdido(as.Date("2026-01-01"), as.Date("2027-12-01"), "mensal", 15)),
    is.null(mon_ciclo_texto(list(datas = calendario_monitoramento(as.Date("2026-01-01"), as.Date("2027-12-31"), "mensal")))))
  session$setInputs(fim = as.Date("2027-12-01"), frequencia = "quinzenal")
  stopifnot(length(cfg()$datas) == 24L)
  recusa <- function(texto, ...) { session$setInputs(...); e <- tryCatch(cfg(), error = identity); stopifnot(inherits(e, "shiny.silent.error"), grepl(texto, conditionMessage(e), fixed = TRUE)) }
  recusa("depois do início", fim = as.Date("2026-01-01"))
  recusa("mesmo nome", fim = as.Date("2027-12-01"), local_2 = "porto")
  recusa("nomes de coluna diferentes", local_2 = "Praia", medida_nome_1 = "local", medida_unidade_1 = "")
  recusa("até 20.000", medida_nome_1 = "captura", frequencia = "diaria", observacoes = 100)
  session$setInputs(observacoes = 1, frequencia = "mensal", local_1 = "Praia-Norte")
  stopifnot(identical(cfg()$locais, c("Praia Norte", "Praia")))
})

# 11. O Word reúne o mesmo plano da tela e leva o esquema como imagem.
metodo <- conteudo_metodologia_monitoramento(cfg)
stopifnot(any(grepl("48 registros", metodo$paragrafos, fixed = TRUE)),
  any(grepl("captura_kg_por_viagens", metodo$paragrafos, fixed = TRUE)),
  any(grepl("não prevê uma coluna de esforço", conteudo_metodologia_monitoramento(sem_esforco)$paragrafos, fixed = TRUE)))
word <- tempfile(fileext = ".docx")
escrever_word_monitoramento(word, cfg)
partes_word <- utils::unzip(word, list = TRUE)$Name
stopifnot("word/document.xml" %in% partes_word, any(grepl("^word/media/", partes_word)))
con <- unz(word, "word/document.xml", encoding = "UTF-8")
xml_word <- paste(readLines(con, warn = FALSE), collapse = "")
close(con)
stopifnot(grepl("Metodologia prevista", xml_word, fixed = TRUE),
  grepl("Protocolo a completar", xml_word, fixed = TRUE),
  grepl("48 registros", xml_word, fixed = TRUE))
unlink(word)

# Nomes personalizados alimentam a ficha e as fórmulas; nomes reservados não
# podem substituir identificadores ou registros da coleta.
args_nomes <- list(inicio = as.Date("2026-01-01"), fim = as.Date("2026-02-01"),
  frequencia = "mensal", horario = "", hora_real = FALSE, locais_raw = "Porto",
  tem_esforco = TRUE, unidade_esforco = "viagens",
  medidas_raw = data.frame(nome = "captura", unidade = "kg", nome_coluna = "Captura total"),
  indices_marcados = TRUE, data_real = TRUE, responsavel = TRUE)
cfg_nomes <- do.call(montar_config, args_nomes)
stopifnot(identical(cfg_nomes$medidas$coluna, "captura_total"),
  identical(cfg_nomes$indices$coluna, "captura_total_por_viagens"),
  identical(nome_coluna_monitoramento("peso", "g", "2 medidas"), "v_2_medidas"))
tab_nomes <- montar_tabela(cfg_nomes$datas, cfg_nomes$locais, cfg_nomes$hora,
  cfg_nomes$medidas$coluna, cfg_nomes$esforco_col, cfg_nomes$indices$coluna,
  cfg_nomes$data_real, cfg_nomes$responsavel)
stopifnot(all(c("data_real", "responsavel", "captura_total") %in% names(tab_nomes)))
excel_nomes <- tempfile(fileext = ".xlsx")
escrever_excel(excel_nomes, tab_nomes, montar_metadados(cfg_nomes), cfg_nomes$indices)
stopifnot(identical(names(openxlsx::read.xlsx(excel_nomes, sheet = "dados",
  skipEmptyCols = FALSE)), names(tab_nomes)))
unlink(excel_nomes)
word_nomes <- tempfile(fileext = ".docx")
escrever_word_monitoramento(word_nomes, cfg_nomes)
texto_nomes <- officer::docx_summary(officer::read_docx(word_nomes))$text
stopifnot(any(grepl("captura_total", texto_nomes, fixed = TRUE)),
  any(grepl("data_real", texto_nomes, fixed = TRUE)),
  any(grepl("responsavel", texto_nomes, fixed = TRUE)))
unlink(word_nomes)
args_nomes$medidas_raw$nome_coluna <- "local"
stopifnot(inherits(try(do.call(montar_config, args_nomes), silent = TRUE), "try-error"))
args_nomes$medidas_raw <- data.frame(nome = c("altura", "peso"), unidade = c("mm", "g"),
  nome_coluna = c("valor", "valor"))
args_nomes$indices_marcados <- c(FALSE, FALSE)
stopifnot(inherits(try(do.call(montar_config, args_nomes), silent = TRUE), "try-error"))
testServer(mod_monitoramento_server, {
  session$setInputs(inicio = as.Date("2026-01-01"), fim = as.Date("2026-02-01"),
    frequencia = "mensal", medida_nome_1 = "captura", medida_unidade_1 = "kg",
    medida_coluna_1 = "cap_kg", data_real = TRUE, responsavel = TRUE,
    tem_esforco = "sim", unidade_esforco = "viagens", indice_1 = TRUE)
  stopifnot(cfg()$medidas$coluna == "cap_kg", cfg()$data_real, cfg()$responsavel,
    grepl('data_real', output$tabela, fixed = TRUE), grepl('responsavel', output$tabela, fixed = TRUE))
  session$setInputs(add_medida = 1)
  stopifnot(medidas_vals()$nome_coluna[1] == "cap_kg", nrow(medidas_vals()) == 2L)
  session$setInputs(tem_esforco = "nao")
  stopifnot(medidas_vals()$nome_coluna[1] == "cap_kg", cfg()$medidas$coluna[1] == "cap_kg")
})

cat("OK: monitoramento — calendário, tabela, metadados, Excel, ficha, infográficos, Word, nomes tidy e campos opcionais\n")
