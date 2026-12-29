# Importação: a planilha suja, as mensagens e a troca de conjunto
# Executar a partir de inst/app.
#
# Regra: toda mensagem diz o que fazer. Cancelar a troca não muda nada.
source("app.R", encoding = "UTF-8")

pasta <- tempfile("importacao_teste_"); dir.create(pasta)
ler <- function(arquivo, ...) {
  info <- utils::modifyList(list(source = "local", file_name = basename(arquivo), datapath = arquivo, vazios = TRUE), list(...))
  if (importacao_e_csv(info)) info <- utils::modifyList(importacao_csv_sugerido(arquivo) |> stats::setNames(c("csv_sep", "csv_dec")), info) else
    info$excel_sheet <- info$excel_sheet %||% readxl::excel_sheets(arquivo)[1]
  info$linha_cabecalho <- info$linha_cabecalho %||% importacao_linha_sugerida(info)
  lido <- importacao_ler(info)
  c(lido, list(conferencia = importacao_conferir(lido$df, lido$relato, lido$info)))
}
ids <- function(l) vapply(l$conferencia$itens, `[[`, character(1), "id")
planilha <- function(..., nomes = TRUE) { f <- tempfile(tmpdir = pasta, fileext = ".xlsx"); writexl::write_xlsx(list(...), f, col_names = nomes); f }
texto <- function(linhas, codificacao = "UTF-8") {
  f <- tempfile(tmpdir = pasta, fileext = ".csv"); con <- file(f, "wb")
  writeBin(iconv(paste0(paste(linhas, collapse = "\r\n"), "\r\n"), "UTF-8", codificacao, toRaw = TRUE)[[1]], con); close(con); f
}

# ---- 1. A planilha suja, no Excel e no CSV do Excel brasileiro --------------
sujeira <- function(linhas = 40L) {
  corpo <- data.frame(
    a = as.character(seq_len(linhas)), b = c("31/02/2026", rep("12/03/2026", linhas - 1L)),
    c = rep(c("Bragança", "BRAGANÇA ", "Vigia", "Vigia"), length.out = linhas),
    d = rep(c("Pescada-gó", "Corvina"), length.out = linhas),
    e = sub(".", ",", as.character(20.5 + seq_len(linhas)), fixed = TRUE),
    f = c("0", as.character(100L + seq_len(linhas - 1L))), g = c("-", "n/d", rep("5", linhas - 2L)))
  corpo <- rbind(corpo, corpo[linhas, ])
  rbind(c("Coleta de março", rep(NA, 6)), rep(NA, 7),
    c("Nº", "Data", "Porto", "Espécie", "Comprimento (cm)", "Peso (g)", "Peso (g)"),
    as.matrix(corpo), c("Total", rep(NA, 4), "4940", NA))
}
suja <- sujeira()
excel <- planilha(coletas = as.data.frame(suja), notas = data.frame(x = "anotação"), nomes = FALSE)
lx <- ler(excel)
stopifnot(lx$info$linha_cabecalho == 3L, identical(names(lx$df)[6:7], c("Peso (g)...6", "Peso (g)...7")),
  is.na(lx$df[[7]][1]), is.na(lx$df[[7]][2]),
  setequal(ids(lx), c("nomes_repetidos", "total", "data_invalida", "numero_texto", "zero", "grafias", "duplicadas")))

linhas <- apply(replace(suja, is.na(suja), ""), 1, function(v) paste(c(v, ""), collapse = ";"))
lc <- ler(texto(linhas, "windows-1252"))
stopifnot(identical(lc$info$csv_sep, ";"), identical(lc$info$csv_dec, ","), lc$info$linha_cabecalho == 3L,
  identical(names(lc$df), names(lx$df)), is.numeric(lc$df[["Comprimento (cm)"]]), "Bragança" %in% lc$df$Porto,
  !"numero_texto" %in% ids(lc) || !grepl("Comprimento", lc$conferencia$itens[[match("numero_texto", ids(lc))]]$problema),
  any(grepl("coluna sem nome", lc$conferencia$feito)), any(grepl("linha 3", lc$conferencia$feito)))

# O código mostrado refaz a mesma tabela numa sessão com outro objeto.
for (l in list(lx, lc)) {
  i <- l$info; i$file_name <- i$datapath; amb <- new.env()
  suppressMessages(eval(parse(text = preparo_leitura_linhas(i, "x")), amb))
  stopifnot(identical(as.data.frame(amb$x), l$df))
}

# ---- 2. Cada mensagem diz o que fazer ----------------------------------------
for (l in list(lx, lc)) for (i in l$conferencia$itens)
  stopifnot(nzchar(i$problema), grepl("Use|use |Apague|Corrija|escolha|escreva|troque", i$acao), i$onde %in% names(importacao_lugares))
um <- ler(texto(c("a;b;c", "1;2;3", "2;3;4")), csv_sep = ",", linha_cabecalho = 1L)
stopifnot(identical(ids(um), "separador"), grepl("Ponto e Vírgula", um$conferencia$itens[[1]]$acao))
errada <- ler(excel, linha_cabecalho = 1L)
stopifnot(identical(ids(errada), "cabecalho"), grepl("escreva 3", errada$conferencia$itens[[1]]$acao))
ponto <- ler(texto(c("a;b;c", "1;2,5;x", "2;3,5;y", "3;4,5;z")), csv_dec = ".")
stopifnot(identical(ids(ponto), "decimal"))
serial <- importacao_conferir(data.frame(d = c("46100", "12/03/2026", "13/03/2026", "46102", "14/03/2026")), info = list(source = "local", file_name = "x.xlsx"))
stopifnot(identical(serial$itens[[1]]$id, "data_serial"), grepl("Excel", serial$itens[[1]]$acao))
# Planilha arrumada: nenhum aviso.
limpa <- ler(planilha(data.frame(peixe = 1:30, sexo = rep(c("F", "M"), 15), peso = 100 + 1:30)))
stopifnot(!length(limpa$conferencia$itens), !length(limpa$conferencia$feito), limpa$info$linha_cabecalho == 1L)
# Linhas vazias no alto não viram aviso de cabeçalho.
stopifnot(identical(names(limpa$df), c("peixe", "sexo", "peso")))

# ---- 3. Número que não é número: recusa, em vez de apagar -------------------
stopifnot(is.null(arrumar_impede_tipo(c("12,5", "3", NA), "numero")),
  grepl("12 cm", arrumar_impede_tipo(c("12 cm", "3"), "numero", "Comprimento")),
  identical(arrumar_converter_tipo(c("12,5", "3"), "numero"), c(12.5, 3)))

# ---- 4. A troca de conjunto ---------------------------------------------------
# Só a importação interessa aqui: as telas das análises, que pedem dezenas de
# entradas do navegador, ficam mudas.
for (f in grep("^(mod_.*|paineis_sob_demanda|.*_painel)_server$", ls(), value = TRUE))
  assign(f, function(...) { nada <- shiny::reactive(NULL); list(dados = nada, contexto = nada, codigo = nada, grupo = nada, estado = nada) })
iniciar_sob_demanda <- function(...) NULL
enviar <- function(session, arquivo, nome) session$setInputs(file_upload = data.frame(name = nome, size = 1, type = "", datapath = arquivo))
testServer(server, {
  # O navegador devolve as opções de leitura que a tela propôs.
  responder <- function(aba = NULL, linha = 1, vazios = TRUE) {
    n <- arquivo_rv()$n; abas <- arquivo_rv()$abas
    if (length(abas)) do.call(session$setInputs, stats::setNames(list(aba %||% abas[1]), paste0("leitura_aba_", n)))
    k <- if (length(abas)) match(aba %||% abas[1], abas) else 1L
    do.call(session$setInputs, stats::setNames(list(vazios, linha), c(paste0("leitura_vazios_", n), paste0("leitura_linha_", n, "_", k))))
  }
  session$setInputs(data_source = "local")
  stopifnot(!is.null(raw_data()), identical(fonte_rv()$rotulo, "Arquivo Padrão"))
  # Sem trabalho feito, a troca é direta.
  enviar(session, excel, "coletas.xlsx"); responder(linha = 3)
  stopifnot(identical(names(raw_data()), names(lx$df)), is.null(troca_pendente_rv()),
    identical(import_info()$file_name, "coletas.xlsx"), import_info()$linha_cabecalho == 3L)

  # Com trabalho feito: avisa, e cancelar não muda nada.
  pipeline_rv(list(list(tipo = "remover_duplicatas", params = list(colunas = NULL), ativa = TRUE)))
  registro_bases_rv(bases_adicionar(bases_vazio(), bases_novo_registro("base_1", "Só Corvina", "base_corvina")))
  session$flushReact()
  estado <- function() list(raw_data(), fonte_rv(), pipeline_rv(), registro_bases_rv(), cache_bases_rv(), registro_execucoes_rv(),
    contador_execucoes_rv(), revisao_dados_analise_rv(), dados_analise(), import_info(), arquivo_rv())
  antes <- estado()
  outro <- planilha(outra = data.frame(x = 1:5, y = 2:6))
  enviar(session, outro, "outra.xlsx"); responder()
  stopifnot(identical(troca_pendente_rv()$rotulo, "outra.xlsx"))
  perdas <- perdas_da_troca()
  stopifnot(length(perdas) == 2L, grepl("1 etapa", perdas[1]), grepl("Só Corvina", perdas[2]))
  session$setInputs(troca_cancelar = 1)
  stopifnot(identical(estado(), antes), is.null(troca_pendente_rv()))

  # Ir gerar o Projeto R também não muda nada; nem os exemplos da ClaRa.
  session$setInputs(package_origem = "clara", package_dataset = "artemia_racao"); session$setInputs(data_source = "package")
  stopifnot(grepl("artemia_racao", troca_pendente_rv()$rotulo), identical(raw_data(), antes[[1]]))
  session$setInputs(troca_projeto = 1); session$setInputs(data_source = "local")
  stopifnot(identical(estado(), antes), !restaurando_rv())

  # Um arquivo que não abre não apaga o trabalho.
  ruim <- file.path(pasta, "ruim.xlsx"); writeLines("isto não é uma planilha", ruim)
  enviar(session, ruim, "ruim.xlsx")
  stopifnot(identical(estado()[1:9], antes[1:9]))

  # Marcar "Conjuntos de exemplo" sem escolher um não pede nada.
  session$setInputs(package_dataset = ""); session$setInputs(data_source = "package")
  stopifnot(is.null(troca_pendente_rv()), identical(estado()[1:9], antes[1:9]))
  session$setInputs(data_source = "local")

  # A mesma planilha, corrigida: as colunas são as mesmas, e o preparo fica.
  corrigida <- lx$df; corrigida[[1]][1] <- "999"
  novo_arquivo <- planilha(coletas = corrigida)
  enviar(session, novo_arquivo, "coletas-corrigida.xlsx"); responder()
  stopifnot(mesmas_colunas(troca_pendente_rv()),
    grepl("troca_manter", as.character(importacao_modal_troca(perdas, "x", manter = TRUE)), fixed = TRUE),
    !grepl("troca_manter", as.character(importacao_modal_troca(perdas, "x")), fixed = TRUE))
  revisao <- revisao_dados_analise_rv()
  session$setInputs(troca_manter = 1)
  stopifnot(identical(as.character(raw_data()[[1]][1]), "999"), identical(pipeline_rv(), antes[[3]]), identical(registro_bases_rv(), antes[[4]]),
    identical(import_info()$file_name, "coletas-corrigida.xlsx"), revisao_dados_analise_rv() > revisao,
    identical(as.character(dados_analise()[[1]][1]), "999"), is.null(troca_pendente_rv()))

  # Mudar a leitura do mesmo arquivo é outra base: também avisa.
  enviar(session, outro, "outra.xlsx"); responder()
  stopifnot(!is.null(troca_pendente_rv()))
  session$setInputs(troca_confirmar = 1)
  stopifnot(identical(names(raw_data()), c("x", "y")), !length(pipeline_rv()), !length(registro_bases_rv()),
    identical(names(current_data()), c("x", "y")), identical(import_info()$file_name, "outra.xlsx"))
})

# A Base Compartilhada mudou: o aviso nomeia as derivadas e as análises, nessa ordem.
etapa <- list(list(tipo = "filtrar", params = list(), ativa = TRUE))
stopifnot(is.null(importacao_aviso_mudanca()),
  is.null(importacao_aviso_mudanca(list(list(nome_amigavel = "Vazia", etapas = list())))),
  identical(importacao_aviso_mudanca(list(list(nome_amigavel = "Corvina", etapas = etapa)), list(list(titulo = "ANOVA do peso"))),
    paste("A Base Compartilhada mudou. Recalcule em Preparar bases derivadas: Corvina.",
      "Depois, execute de novo e atualize: ANOVA do peso.")))
# Com a planilha reorganizada, o código da reorganização roda nos dados novos.
largo <- data.frame(tanque = c("a", "b"), t1 = c(1, 2), t2 = c(3, 4))
novo_largo <- transform(largo, t2 = c(30, 4))
codigo <- "dados_organizados <- dados |>\n  tidyr::pivot_longer(c(t1, t2), names_to = 'tempo', values_to = 'peso')\nprint(dados_organizados)"
empilhar <- function(d) as.data.frame(tidyr::pivot_longer(d, c(t1, t2), names_to = "tempo", values_to = "peso"))
origem <- list(fonte = "Empilhar", codigo = codigo)
stopifnot(identical(importacao_refazer_organizacao(origem, empilhar(largo), largo, novo_largo), empilhar(novo_largo)),
  is.null(importacao_refazer_organizacao(origem, empilhar(novo_largo), largo, novo_largo)),
  is.null(importacao_refazer_organizacao(list(codigo = "x <- 1"), largo, largo, novo_largo)))

unlink(pasta, recursive = TRUE)
cat("OK - importação: planilha suja, mensagens e troca de conjunto\n")
