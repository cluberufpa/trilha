# Leitura e conferência da planilha importada
# ---------------------------------------------------------------------------
# A linha de leitura que a tela roda é a que o código da importação escreve
# (preparo_leitura_linhas, em mod_arrumar.R). Este arquivo decide os ajustes da
# leitura (codificação do CSV, colunas e linhas vazias, nomes repetidos) e
# confere o que chegou. A conferência só avisa: cada item diz o problema e o que
# fazer, na Trilha ou no Excel. Nenhum valor muda aqui.

# O que as pessoas escrevem no lugar de uma célula vazia.
importacao_marcas_vazio <- c("", "-", "NA", "N/A", "n/d", "#N/D")

# O Excel em português grava o CSV comum em Windows-1252; o "CSV UTF-8" leva uma
# marca no começo (BOM). Sem dizer isso ao R, os acentos chegam quebrados.
importacao_codificacao <- function(caminho) {
  bytes <- readBin(caminho, "raw", n = file.size(caminho))
  if (length(bytes) >= 3L && identical(as.integer(bytes[1:3]), c(239L, 187L, 191L))) return("UTF-8-BOM")
  bytes <- bytes[bytes != as.raw(0)]
  if (validUTF8(rawToChar(bytes))) "" else "windows-1252"
}

importacao_e_csv <- function(info) identical(tolower(tools::file_ext(info$file_name %||% "")), "csv")

# Lê o arquivo de `info$datapath` com o mesmo código que a tela mostra. Devolve a
# tabela, a `info` completa (com os ajustes que a leitura precisou) e o relato.
importacao_ler <- function(info) {
  csv <- importacao_e_csv(info)
  info$retirar_vazias <- info$retirar_linhas <- info$reparar_nomes <- FALSE
  info$aparar <- TRUE
  if (csv) info$codificacao <- importacao_codificacao(info$datapath)
  rodar <- function(info) {
    info$file_name <- info$datapath
    ambiente <- new.env(parent = globalenv())
    eval(parse(text = preparo_leitura_linhas(info, "dados")), envir = ambiente)
    as.data.frame(ambiente$dados)
  }
  avisos <- character()
  df <- withCallingHandlers(suppressMessages(rodar(info)), warning = function(w) {
    avisos <<- c(avisos, conditionMessage(w)); invokeRestart("muffleWarning")
  })
  vazia <- vapply(df, function(x) all(is.na(x)), logical(1))
  sem_nome <- grepl("^([.]{3}[0-9]+)?$", names(df))
  linhas_vazias <- if (ncol(df)) sum(rowSums(!is.na(df)) == 0) else 0L
  info$retirar_vazias <- any(vazia & sem_nome)
  info$retirar_linhas <- linhas_vazias > 0
  info$reparar_nomes <- anyDuplicated(names(df)) > 0 || any(!nzchar(names(df))) ||
    (info$retirar_vazias && any(sem_nome | grepl("[.]{3}[0-9]+$", names(df))))
  if (info$retirar_vazias || info$retirar_linhas || info$reparar_nomes)
    df <- suppressWarnings(suppressMessages(rodar(info)))
  marcas <- if (isTRUE(info$vazios)) tryCatch({
    sem <- info; sem$vazios <- FALSE
    texto <- suppressWarnings(suppressMessages(rodar(sem)))
    if (identical(dim(texto), dim(df))) vapply(seq_along(df), function(j)
      sum(is.na(df[[j]]) & trimws(as.character(texto[[j]])) %in% setdiff(importacao_marcas_vazio, ""), na.rm = TRUE),
      numeric(1)) else 0
  }, error = function(e) 0) else 0
  info$marcas <- sum(marcas)
  list(df = df, info = info, relato = list(
    colunas_vazias = sum(vazia & sem_nome), linhas_vazias = linhas_vazias, marcas = sum(marcas),
    cabecalho = importacao_linha_cabecalho(info), avisos = avisos))
}

# Em que linha está o cabeçalho: a primeira quase tão cheia quanto a mais cheia
# das vinte primeiras. Um título ocupa uma célula só. NA quando não dá para dizer.
importacao_linha_cabecalho <- function(info, linhas = 20L) {
  topo <- tryCatch(suppressWarnings(suppressMessages({
    if (importacao_e_csv(info)) {
      utils::read.table(info$datapath, sep = info$csv_sep %||% ",", quote = "\"", header = FALSE, nrows = linhas,
        fill = TRUE, blank.lines.skip = FALSE, comment.char = "", colClasses = "character",
        fileEncoding = info$codificacao %||% "", col.names = paste0("V", 1:200), na.strings = "", strip.white = TRUE)
    } else {
      readxl::read_excel(info$datapath, sheet = info$excel_sheet, col_names = FALSE, col_types = "text",
        range = readxl::cell_limits(c(1L, 1L), c(linhas, NA)))
    }
  })), error = function(e) NULL)
  if (is.null(topo) || !nrow(topo)) return(NA_integer_)
  cheias <- rowSums(!is.na(topo))
  if (max(cheias) < 3L) return(NA_integer_)
  which(cheias >= 0.7 * max(cheias))[1]
}

# A linha que a tela propõe: a do cabeçalho; sem certeza, a primeira. A planilha
# que só tem linhas vazias no alto também vai para a linha certa.
importacao_linha_sugerida <- function(info) {
  if (importacao_e_csv(info)) info$codificacao <- importacao_codificacao(info$datapath)
  linha <- importacao_linha_cabecalho(info)
  if (is.na(linha)) 1L else linha
}

# O separador de coluna e o de decimal que o CSV parece usar. O Excel em
# português grava ponto e vírgula entre colunas e vírgula no decimal.
importacao_csv_sugerido <- function(caminho) tryCatch({
  linhas <- iconv(readLines(caminho, n = 50L, warn = FALSE), from = if (identical(importacao_codificacao(caminho), "windows-1252")) "windows-1252" else "UTF-8", to = "UTF-8", sub = "")
  linhas <- gsub('"[^"]*"', "x", linhas[nzchar(trimws(linhas))])
  conta <- function(s) stats::median(lengths(regmatches(linhas, gregexpr(s, linhas, fixed = TRUE))))
  sep <- if (conta(";") >= 1) ";" else if (conta("\t") >= 1) "\t" else ","
  campos <- trimws(unlist(strsplit(linhas, sep, fixed = TRUE)))
  virgula <- sep != "," && any(grepl("^-?[0-9]+,[0-9]+$", campos)) && !any(grepl("^-?[0-9]+[.][0-9]+$", campos))
  list(sep = sep, dec = if (virgula) "," else ".")
}, error = function(e) list(sep = ",", dec = "."))

# ---- A conferência -----------------------------------------------------------

importacao_lista <- function(x, n = 4L) {
  x <- unique(as.character(x))
  paste0(paste(utils::head(x, n), collapse = ", "), if (length(x) > n) sprintf(" e mais %d", length(x) - n))
}

importacao_ler_numero <- function(x) suppressWarnings(as.numeric(gsub(",", ".", trimws(as.character(x)), fixed = TRUE)))

importacao_parece_data <- function(x) grepl("^\\s*([0-9]{1,2}[/.-][0-9]{1,2}[/.-][0-9]{2,4}|[0-9]{4}[/.-][0-9]{1,2}[/.-][0-9]{1,2})\\s*$", x)

# Onde se resolve cada ponto. A ordem é a do trabalho: acertar a leitura, corrigir
# a planilha e, por último, preparar a base.
importacao_lugares <- c(leitura = "Aqui, nas opções à esquerda", excel = "No Excel, antes de seguir",
  trilha = "Na Trilha, em Preparar base compartilhada")
importacao_onde <- function(id) if (id %in% c("separador", "cabecalho", "decimal")) "leitura" else
  if (id %in% c("vazia", "leitura", "total", "data_serial", "data_invalida", "numero_impedido")) "excel" else "trilha"

# Cada item: o que foi visto (`problema`) e o que fazer (`acao`). `feito` lista o
# que a leitura já resolveu.
importacao_conferir <- function(df, relato = list(), info = list()) {
  itens <- list(); feito <- character()
  item <- function(id, problema, acao) itens[[length(itens) + 1L]] <<- list(id = id, problema = problema, acao = acao, onde = importacao_onde(id))
  arquivo <- !identical(info$source, "package")
  csv <- arquivo && importacao_e_csv(info)
  nomes <- names(df)
  plural <- function(n, um, varios) sprintf(if (n == 1) um else varios, n)

  if (arquivo && isTRUE(info$linha_cabecalho > 1)) feito <- c(feito, sprintf(
    "Os nomes das colunas foram lidos na linha %d; o que está acima dela ficou de fora.", as.integer(info$linha_cabecalho)))
  if (csv && !identical(info$csv_sep, ",")) feito <- c(feito, sprintf("Leitura com %s entre as colunas e %s no decimal.",
    c(";" = "ponto e vírgula", "\t" = "tabulação")[[info$csv_sep]], if (identical(info$csv_dec, ",")) "vírgula" else "ponto"))
  if ((relato$marcas %||% 0) > 0) feito <- c(feito, paste0(
    plural(relato$marcas, "%d célula com traço ou NA escrito foi lida como vazia.",
           "%d células com traço ou NA escrito foram lidas como vazias."),
    " Se quiserem dizer outra coisa, desmarque a opção à esquerda."))
  if ((relato$colunas_vazias %||% 0) > 0) feito <- c(feito,
    plural(relato$colunas_vazias, "%d coluna sem nome e sem dados foi deixada de fora.", "%d colunas sem nome e sem dados foram deixadas de fora."))
  if ((relato$linhas_vazias %||% 0) > 0) feito <- c(feito,
    plural(relato$linhas_vazias, "%d linha em branco foi deixada de fora.", "%d linhas em branco foram deixadas de fora."))
  if (nzchar(info$codificacao %||% "")) feito <- c(feito, "Os acentos do CSV foram lidos no padrão do Excel.")

  # Problemas de leitura: enquanto existirem, os outros avisos só confundem.
  if (csv && ncol(df) == 1L) {
    achado <- c(";" = "Ponto e Vírgula (;)", "\t" = "Tabulação (Tab)", "," = "Vírgula (,)")
    achado <- achado[vapply(names(achado), function(s) any(grepl(s, c(nomes, utils::head(as.character(df[[1]]), 5)), fixed = TRUE)), logical(1))]
    if (length(achado)) {
      item("separador", "A tabela inteira ficou numa coluna só.",
        sprintf("À esquerda, em Separador de Coluna, escolha %s.", achado[[1]]))
      return(list(feito = feito, itens = itens))
    }
  }
  linha <- relato$cabecalho %||% NA_integer_
  atual <- as.integer(info$linha_cabecalho %||% 1L)
  if (arquivo && !is.na(linha) && linha > atual && !isFALSE(info$csv_header)) {
    item("cabecalho", sprintf("Os nomes das colunas parecem estar na linha %d da planilha, e não na linha %d.", linha, atual),
      sprintf("À esquerda, em Linha dos nomes das colunas, escreva %d.", linha))
    return(list(feito = feito, itens = itens))
  }
  if (!nrow(df)) {
    item("vazia", "Esta tabela não tem nenhuma linha de dados.",
      if (csv) "Confira o arquivo no Excel e importe de novo." else "Escolha outra aba, à esquerda.")
    return(list(feito = feito, itens = itens))
  }
  if (length(relato$avisos)) item("leitura", sprintf("O leitor da planilha avisou: %s", importacao_lista(relato$avisos, 2L)),
    "Confira essas células no Excel: o valor pode ter ficado vazio. Corrija e importe de novo.")

  texto <- vapply(df, function(x) is.character(x) || is.factor(x), logical(1))
  repetidos <- unique(sub("[.]{3}[0-9]+$", "", nomes[grepl(".[.]{3}[0-9]+$", nomes)]))
  if (length(repetidos)) item("nomes_repetidos", sprintf("Há colunas com o mesmo nome: %s. A Trilha acrescentou a posição de cada uma (%s).",
      importacao_lista(repetidos), importacao_lista(nomes[grepl(".[.]{3}[0-9]+$", nomes)])),
    "Use Renomear variáveis e dê a cada uma o seu nome.")
  sem_nome <- grepl("^[.]{3}[0-9]+$", nomes)
  if (any(sem_nome)) item("sem_nome", sprintf("Há colunas com dados e sem nome: %s.", importacao_lista(nomes[sem_nome])),
    "Use Renomear variáveis.")

  # A linha de total se esconde na última linha de dados.
  padrao_total <- "^\\s*(sub)?(total|totais|soma|m[ée]dia|m[ée]dias)( geral)?\\s*:?\\s*$"
  # "Média" ao lado de "Baixa" e "Alta" é uma categoria, e não uma linha de médias.
  de_faixa <- function(x) any(grepl("^(baix|alt|pequen|grande|fina|grossa|fraca|forte|leve)", trimws(x), ignore.case = TRUE), na.rm = TRUE)
  de_total <- which(rowSums(as.data.frame(lapply(df[texto], function(x) {
    x <- as.character(x)
    grepl(padrao_total, x, ignore.case = TRUE) & !(grepl("^\\s*m[ée]dia", x, ignore.case = TRUE) & de_faixa(x))
  }))) > 0)
  if (any(texto) && length(de_total)) item("total", sprintf("A linha %s da prévia, com a palavra %s, parece de total ou de média, e não uma observação.", importacao_lista(de_total),
      importacao_lista(Filter(function(v) grepl(padrao_total, v, ignore.case = TRUE), unlist(lapply(df[de_total, texto, drop = FALSE], as.character))))),
    "Apague essa linha no Excel e importe de novo. Se ela ficar, entra nas contas.")
  dados <- if (length(de_total)) df[-de_total, , drop = FALSE] else df

  # Texto que é número, texto que é data.
  numeros <- decimais <- character()
  for (nome in nomes[vapply(df, is.character, logical(1))]) {
    x <- trimws(as.character(dados[[nome]])); x <- x[!is.na(x) & nzchar(x)]
    if (!length(x)) next
    data <- importacao_parece_data(x)
    serial <- grepl("^[34][0-9]{4}([.][0-9]+)?$", x)
    if (mean(data) >= 0.5 || (any(data) && mean(data | serial) >= 0.8)) {
      if (any(serial)) {
        item("data_serial", sprintf("Em %s, há datas do Excel misturadas com datas em texto: %s apareceram como número.", nome, importacao_lista(x[serial], 3L)),
          "No Excel, escreva todas do mesmo jeito (12/03/2026), com a coluna formatada como Texto, e importe de novo. Confira o dia e o mês das que viraram número: o Excel pode ter trocado os dois.")
        next
      }
      ruim <- x[vapply(x, function(v) inherits(tryCatch(preparo_converter_data(v), error = identity), "error"), logical(1))]
      if (length(ruim)) item("data_invalida", sprintf("Em %s, há datas que não existem ou não foram entendidas: %s.", nome, importacao_lista(ruim)),
        "Corrija no Excel e importe de novo; ou, na Trilha, troque o valor em Recodificar categorias, antes de definir o tipo Data.")
      else item("data_texto", sprintf("%s foi lida como texto, mas parece data.", nome),
        "Use Definir tipos e escolha Data.")
      next
    }
    ok <- !is.na(importacao_ler_numero(x))
    if (mean(ok) >= 0.6) {
      ruins <- x[!ok]
      if (length(ruins)) item("numero_impedido", sprintf("%s parece número, mas tem valores que não são: %s.", nome, importacao_lista(ruins)),
        "Deixe só o número na célula, no Excel, e importe de novo; ou troque o valor em Recodificar categorias. Depois, escolha Número em Definir tipos.")
      else if (csv && identical(info$csv_dec %||% ".", ".") && all(!grepl(".", x, fixed = TRUE)) && any(grepl(",", x, fixed = TRUE)))
        decimais <- c(decimais, nome)
      else numeros <- c(numeros, nome)
    }
  }
  if (length(decimais)) item("decimal", paste(importacao_lista(decimais, 8L), if (length(decimais) == 1L)
      "foi lida como texto por causa da vírgula decimal." else "foram lidas como texto por causa da vírgula decimal."),
    "À esquerda, em Separador de Decimal, escolha Vírgula (,).")
  if (length(numeros)) item("numero_texto", paste(importacao_lista(numeros, 8L), if (length(numeros) == 1L)
      "foi lida como texto, mas parece número." else "foram lidas como texto, mas parecem números."),
    paste0(if (length(de_total)) "Depois de apagar a linha de total, confira de novo. Se continuar texto, use"
      else "Use", " Definir tipos e escolha Número. Um código, como o número do tanque, pode ficar como texto."))

  # Um zero solto entre medidas sempre maiores que ele.
  for (nome in nomes) {
    x <- importacao_ler_numero(dados[[nome]]); x <- x[!is.na(x)]
    if (!arquivo || inherits(df[[nome]], c("Date", "POSIXt")) || length(x) < 8L) next
    positivos <- x[x > 0]
    if (any(x == 0) && all(x >= 0) && mean(x == 0) <= 0.1 && length(positivos) && min(positivos) > 0.1 * stats::median(positivos) &&
        stats::median(positivos) >= 5)
      item("zero", sprintf("Em %s, há zero em %d linha(s), e os outros valores ficam longe dele.", nome, sum(x == 0)),
        "Zero é medida ou falta de medida? Se faltou medir, use Limpeza > Marcar valor como ausente.")
  }

  # Categorias: grafias diferentes do mesmo nome, e traço entre espaços.
  categorias <- nomes[texto & vapply(dados, function(x) {
    u <- unique(tolower(trimws(as.character(x[!is.na(x)]))))
    length(u) >= 2L && length(u) <= max(12, 0.3 * nrow(dados)) && mean(!is.na(importacao_ler_numero(u))) < 0.5 && !any(importacao_parece_data(u))
  }, logical(1))]
  for (nome in categorias) {
    x <- as.character(dados[[nome]])
    troca <- arrumar_sugerir_recode(x)
    if (length(troca)) item("grafias", sprintf("Em %s, o mesmo nome aparece escrito de mais de um jeito: %s.", nome,
        importacao_lista(c(rbind(unname(troca), names(troca))), 4L)),
      "Use Recodificar categorias > Detectar variações.")
    com_traco <- unique(x[grepl(" - ", x, fixed = TRUE)])
    if (length(com_traco)) item("traco", sprintf("%s tem um traço entre espaços no nome das categorias: %s. As comparações entre grupos não o aceitam; sem os espaços (A-1), sim.", nome, importacao_lista(com_traco, 3L)),
      "Se for usar essa coluna como grupo, use Limpeza > Padronizar texto > Trocar hífen por espaço.")
  }
  duplicadas <- sum(duplicated(df))
  if (duplicadas) item("duplicadas", plural(duplicadas, "%d linha está repetida, igual a outra em todas as colunas.", "%d linhas estão repetidas, iguais a outras em todas as colunas."),
    "Se foi digitada duas vezes, use Limpeza > Remover duplicatas. Dois indivíduos com as mesmas medidas não são repetição.")
  list(feito = feito, itens = itens)
}

# O quadro acima da prévia.
importacao_conferencia_ui <- function(conferencia) {
  if (!length(conferencia$itens) && !length(conferencia$feito)) return(NULL)
  n <- length(conferencia$itens)
  div(class = "importacao-conferencia mb-3",
    if (n) div(class = "alert alert-warning py-2 px-3 mb-2", style = "font-size:0.86rem;",
      strong(icon("triangle-exclamation"), if (n == 1) " Um ponto para conferir" else sprintf(" %d pontos para conferir", n)),
      # Uma planilha com muitos pontos não empurra a prévia para fora da tela.
      div(style = "max-height:19rem; overflow-y:auto;", lapply(names(importacao_lugares), function(lugar) {
        itens <- Filter(function(i) identical(i$onde, lugar), conferencia$itens)
        if (length(itens)) tagList(div(class = "fw-bold mt-2", importacao_lugares[[lugar]]),
          tags$ul(class = "mb-0 ps-3", lapply(itens, function(i) tags$li(class = "mb-1", i$problema, " ", strong(i$acao)))))
      }))),
    if (length(conferencia$feito)) div(class = "alert alert-light border py-2 px-3 mb-0", style = "font-size:0.84rem;",
      strong(icon("circle-check"), " Já resolvido na leitura"),
      tags$ul(class = "mb-0 mt-1 ps-3", lapply(conferencia$feito, tags$li))))
}

# ---- A troca de conjunto -----------------------------------------------------

# O que some quando outro conjunto entra. Vazio: a troca pode ser direta.
importacao_perdas <- function(reestruturacao = NULL, pipeline = list(), bases = list(), execucoes = list(), textos = FALSE) {
  nomes <- function(x, campo) importacao_lista(vapply(x, `[[`, character(1), campo), 5L)
  n <- function(x, um, varios) sprintf(if (length(x) == 1L) um else varios, length(x))
  c(if (!is.null(reestruturacao)) sprintf("a reorganização da planilha (%s)", reestruturacao),
    if (length(pipeline)) n(pipeline, "%d etapa da Base Compartilhada", "%d etapas da Base Compartilhada"),
    if (length(bases)) paste0(n(bases, "%d base derivada: ", "%d bases derivadas: "), nomes(bases, "nome_amigavel")),
    if (length(execucoes)) paste0(n(execucoes, "%d análise registrada: ", "%d análises registradas: "), nomes(execucoes, "titulo")),
    if (isTRUE(textos)) "os textos escritos em Comunicação de resultados")
}

# A planilha corrigida: outro conjunto com as mesmas colunas. A reorganização
# (empilhar, alargar, separar) guarda o resultado e o código; o código roda de
# novo nos dados novos. Só serve se, nos dados antigos, ele dá o que está em uso.
# Devolve NULL quando não dá para refazer.
importacao_refazer_organizacao <- function(origem, em_uso, antigo, novo) {
  codigo <- exportacao_organizacao_anova(origem)
  if (!length(codigo)) return(NULL)
  rodar <- function(df) {
    ambiente <- new.env(parent = asNamespace("stats"))
    for (pacote in c("dplyr", "tidyr")) for (nome in getNamespaceExports(pacote))
      assign(nome, getExportedValue(pacote, nome), envir = ambiente)
    ambiente$dados <- df
    eval(parse(text = codigo), envir = ambiente)
    as.data.frame(ambiente$dados)
  }
  tryCatch(if (isTRUE(all.equal(rodar(antigo), as.data.frame(em_uso), check.attributes = FALSE))) rodar(novo),
    error = function(e) NULL)
}

# `manter`: as colunas são as mesmas, e o preparo pode ser refeito nos dados novos.
importacao_modal_troca <- function(perdas, novo, tem_analises = FALSE, manter = FALSE) {
  if (manter) return(modalDialog(
    title = "A planilha tem as mesmas colunas", easyClose = FALSE,
    p("Você vai abrir ", strong(novo, .noWS = "after"), ". Se é a mesma planilha, corrigida, mantenha o que já fez:"),
    tags$ul(lapply(perdas, tags$li)),
    p("A Trilha refaz a Base Compartilhada com os dados novos. As bases derivadas e as análises ficam na lista, para você recalcular e executar de novo."),
    p(class = "mb-0", "Se são outros dados, comece do zero: tudo da lista acima é apagado."),
    footer = tagList(
      actionButton("troca_manter", "Manter e refazer com os dados novos", class = "btn-primary"),
      actionButton("troca_cancelar", "Cancelar", class = "btn-outline-primary"),
      actionButton("troca_confirmar", "Começar do zero", class = "btn-outline-danger"))))
  modalDialog(
    title = "Trocar de conjunto de dados?", easyClose = FALSE,
    p("Você vai abrir ", strong(novo, .noWS = "after"), ". Ao trocar, a Trilha começa um trabalho novo e apaga:"),
    tags$ul(lapply(perdas, tags$li)),
    p(class = "mb-0", if (tem_analises)
      "Para guardar o que já fez, gere o Projeto R antes de trocar. Se cancelar, nada muda."
      else "Se cancelar, nada muda."),
    footer = tagList(
      actionButton("troca_cancelar", "Cancelar e continuar com os dados atuais", class = "btn-primary"),
      if (tem_analises) actionButton("troca_projeto", "Ir gerar o Projeto R", class = "btn-outline-primary"),
      actionButton("troca_confirmar", "Trocar e apagar", class = "btn-outline-danger")))
}

# A Base Compartilhada mudou: diz, na hora, o que ficou para trás e o que fazer.
importacao_aviso_mudanca <- function(bases = list(), execucoes = list()) {
  bases <- Filter(function(b) length(b$etapas %||% list()) > 0L, bases)
  nomes <- function(x, campo) importacao_lista(vapply(x, `[[`, character(1), campo), 5L)
  if (!length(bases) && !length(execucoes)) return(NULL)
  paste(c("A Base Compartilhada mudou.",
    if (length(bases)) paste0("Recalcule em Preparar bases derivadas: ", nomes(bases, "nome_amigavel"), "."),
    if (length(execucoes)) paste0(if (length(bases)) "Depois, execute" else "Execute",
      " de novo e atualize: ", nomes(execucoes, "titulo"), ".")), collapse = " ")
}
