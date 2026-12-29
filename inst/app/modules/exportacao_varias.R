# O Projeto R com várias análises, em ClaRa.
#
# Não há um segundo jogo de moldes. Cada análise nasce como nasceria num projeto
# só dela (o mesmo molde, a mesma chamada, a mesma figura) e daqui sai o miolo:
# as seções da análise, no roteiro e no relatório. O que é comum entra uma vez só:
# bibliotecas, planilha, bases, registro do ambiente, dados e referências.
#
# A ordem da montagem:
#   1. exportacao_varias_sufixos()   o nome curto de cada análise (resultado_massa);
#   2. exportacao_varias_pecas()     o roteiro, o relatório e o README de cada uma;
#   3. exportacao_varias_bases()     a compartilhada e as derivadas, uma vez cada;
#   4. exportacao_varias_script(), _qmd() e _readme()  os três arquivos.

# ---- 1. Os nomes ------------------------------------------------------------------

# O nome curto do tipo, para distinguir duas análises da mesma resposta.
exportacao_varias_tipos <- c(
  anova_um_fator = "anova", teste_t_two_ind = "t", teste_t_one_val = "t",
  teste_t_paired = "t", anova_dois_fatores = "experimento", ancova = "ancova",
  parcelas_subdivididas = "parcelas", anova_mista_subamostras = "subamostras",
  anova_medidas_repetidas = "repetidas", friedman = "friedman",
  mann_whitney = "medianas", kruskal_wallis = "medianas", wilcoxon_pareado = "medianas",
  regressao_linear = "reta", regressao_logistica = "logistica", curva = "curva",
  regressao_multipla = "multipla", superficie = "superficie", doses = "doses", tendencia = "tendencia",
  regressao_poisson = "contagem", regressao_binomial_negativa = "contagem",
  qui_quadrado = "qui", qui_quadrado_aderencia = "aderencia", proporcao_uma = "proporcao",
  proporcao_duas = "proporcoes", mcnemar = "mcnemar", correlacao = "correlacao",
  qui_quadrado_variancia = "variancia", teste_f_variancias = "variancias",
  estatistica_descritiva = "descricao", pca = "pca", hca = "arvore", kmeans = "kmeans",
  escalonamento = "mapa", permanova = "permanova",
  grafico_linhas = "linhas", descricao_exploratoria = "exploracao")

# Um nome de coluna em até duas palavras, sem a unidade: massa_g vira massa.
exportacao_varias_curto <- function(coluna) {
  palavras <- strsplit(exportacao_nome_seguro(as.character(coluna)[1], ""), "_", fixed = TRUE)[[1]]
  palavras <- palavras[nzchar(palavras)]
  unidades <- c("g", "kg", "mg", "ug", "t", "mm", "cm", "m", "km", "um", "m2", "ha", "l", "ml",
                "h", "min", "s", "dia", "dias", "ppt", "ppm", "pct", "n", "c", "mosm", "u", "ui")
  palavras <- palavras[seq_along(palavras) == 1L | !is.element(palavras, unidades)]
  paste(utils::head(palavras, 2L), collapse = "_")
}

# O sufixo de cada análise: a resposta; se repetir, a resposta e o tipo; se
# ainda repetir, também os grupos; por fim, um número.
exportacao_varias_sufixos <- function(itens) {
  candidatos <- lapply(itens, function(item) {
    p <- item$parametros %||% list()
    tipo <- unname(exportacao_varias_tipos[as.character(item$tipo)])
    if (is.na(tipo)) tipo <- "analise"
    primeiro <- function(...) {
      x <- unlist(list(...), use.names = FALSE)
      x <- as.character(x)[!is.na(x) & nzchar(as.character(x)) & as.character(x) != "none"]
      if (length(x)) exportacao_varias_curto(x[1]) else ""
    }
    juntar <- function(...) {
      partes <- c(...)
      paste(unique(partes[nzchar(partes)]), collapse = "_")
    }
    # As análises de muitas variáveis, ou sem resposta, levam o nome delas.
    if (is.element(tipo, c("descricao", "pca", "arvore", "kmeans", "mapa", "permanova", "correlacao"))) {
      variavel <- primeiro(p$variaveis, p$variavel_1)
      return(c(tipo, juntar(tipo, variavel), juntar(tipo, variavel, primeiro(p$grupo, p$grupos, p$variavel_2))))
    }
    resposta <- primeiro(p$resposta, p$variavel, p$variavel_1, p$depois, p$y)
    if (!nzchar(resposta)) resposta <- if (identical(tipo, "exploracao")) primeiro(p$analise, tipo) else tipo
    grupos <- primeiro(p$fator, p$grupo, p$grupos, p$fator_a, p$condicao, p$momento, p$preditor,
                       p$doses, p$preditores, p$x, p$outra, p$data)
    c(resposta, juntar(resposta, tipo), juntar(resposta, tipo, grupos))
  })
  # Um nome que a ClaRa usa por dentro (ou uma função dela) não serve: o código
  # que mostrar_codigo = TRUE imprime poderia confundir os dois.
  internos <- ls(asNamespace("clara"), all.names = TRUE)
  choca <- function(sufixo) any(is.element(
    paste(c("resultado", "textos", "casas", "efeito", "base", "legenda_medias",
            "grafico_principal", "grafico_dispersao", "grafico_semelhancas", "grafico_medias"), sufixo, sep = "_"), internos))
  nivel <- vapply(candidatos, function(x) if (choca(x[1])) 2L else 1L, integer(1))
  escolher <- function() vapply(seq_along(candidatos), function(i) candidatos[[i]][nivel[i]], character(1))
  for (volta in 1:2) {
    nomes <- escolher()
    repetidos <- is.element(nomes, nomes[duplicated(nomes)])
    nivel[repetidos] <- pmin(nivel[repetidos] + 1L, 3L)
  }
  make.unique(escolher(), sep = "_")
}

# ---- 2. As peças de cada análise ----------------------------------------------------

# O projeto de uma análise só, em texto: roteiro, relatório, README e as partes da
# receita. No lugar das seções escritas pelo pesquisador vão marcas, para separar o
# que é sugestão de redação do que o molde sempre traz (as frases de textos$...).
exportacao_varias_pecas <- function(item, sufixo, contexto) {
  item$incluir_word <- TRUE
  item$sufixo_projeto <- sufixo
  manifesto <- list(execucoes = stats::setNames(list(item), item$id),
                    secoes_globais = as.list(exportacao_varias_marcas))
  entrada <- exportacao_molde_projeto_entrada(manifesto)
  if (is.null(entrada)) stop(exportacao_mensagem_sem_molde(list(item)), call. = FALSE)
  # A tabela digitada na tela é a planilha desta análise, sem o preparo da outra.
  digitada <- exportacao_tabela_digitada(manifesto)
  info <- contexto$import_info
  if (!is.null(digitada)) {
    info <- list(source = "local", file_name = paste0("tabela_", sufixo, ".xlsx"))
    contexto$pipeline <- list()
    contexto$base_externa <- NULL
    contexto$dados_analise <- digitada
  }
  receita <- list(manifesto = manifesto, import_info = info, pipeline = contexto$pipeline,
    registro_bases = contexto$registro_bases, base_externa = contexto$base_externa,
    dados_analise = contexto$dados_analise, cache_bases = contexto$cache_bases)
  partes <- do.call(exportacao_clara_receita_partes, receita)
  manifesto$clara <- do.call(exportacao_clara_receita, receita)
  script <- exportacao_molde_projeto_script(entrada, manifesto, "projeto", contexto$registro_bases,
    contexto$pipeline, contexto$base_externa, info, contexto$templates_dir)
  qmd <- exportacao_molde_projeto_qmd(entrada, "relatorio.qmd", manifesto, "", info, contexto$templates_dir)
  readme <- exportacao_molde_projeto_readme(entrada, manifesto, "projeto", info, contexto$templates_dir)
  sem_texto <- manifesto
  sem_texto$secoes_globais <- list()
  sugestoes <- entrada$marcadores_qmd(item, sem_texto, info)[c("INTRODUCAO", "METODOS", "DISCUSSAO", "CONCLUSAO")]
  list(item = item, sufixo = sufixo, partes = partes, script = script, qmd = qmd, readme = readme,
       digitada = digitada, import_info = info, extras = if (!is.null(entrada$extras)) entrada$extras(item),
       sugestoes = stats::setNames(sugestoes, names(exportacao_varias_marcas)),
       assunto = sub('^subtitle: "Modelo de relatório científico · (.*)"$', "\\1",
                     grep("^subtitle: ", qmd, value = TRUE)[1]))
}

# Troca, no código de uma análise, os nomes que se repetiriam: resultado vira
# resultado_massa, e base vira a base desta análise. Só mexe nos nomes que são
# objetos do roteiro: uma coluna que se chame "resultado" fica como está.
exportacao_varias_renomear <- function(linhas, sufixo, base, outros = character()) {
  linhas <- enc2utf8(linhas)
  texto <- parse(text = linhas, keep.source = TRUE, encoding = "UTF-8")
  if (!length(texto)) return(linhas)
  dados <- utils::getParseData(texto, includeText = TRUE)
  criados <- exportacao_varias_criados(texto)
  novos <- c(outros, exportacao_varias_novos(criados, sufixo), base = base)
  folhas <- dados[dados$terminal & dados$token != "COMMENT", ]
  folhas <- folhas[order(folhas$line1, folhas$col1), ]
  # As expressões do roteiro (as de fora) e a função que cada uma chama.
  raizes <- attr(texto, "srcref")
  dentro_de <- function(linha) which(vapply(raizes, function(r) linha >= r[1] && linha <= r[3], logical(1)))[1]
  trocar <- list()
  for (i in which(folhas$token == "SYMBOL" & is.element(folhas$text, names(novos)))) {
    seguinte <- if (i < nrow(folhas)) folhas$text[i + 1L] else ""
    anterior <- if (i > 1L) folhas$token[i - 1L] else ""
    if (identical(anterior, "'$'")) next
    raiz <- texto[[dentro_de(folhas$line1[i])]]
    salvar <- is.call(raiz) && is.element(paste(deparse(raiz[[1]]), collapse = ""),
                                          c("salvar_tabelas", "salvar_figuras"))
    argumento <- identical(anterior, "EQ_SUB") && i > 2L
    objeto <- is.element(seguinte, c("$", "<-", "|>")) || is.symbol(raiz) ||
      (salvar && argumento) || (argumento && identical(folhas$text[i - 2L], folhas$text[i]))
    if (objeto) trocar[[length(trocar) + 1L]] <- folhas[i, c("line1", "col1", "col2", "text")]
  }
  crescimento <- integer(length(linhas))
  for (alvo in rev(trocar)) {
    linha <- linhas[alvo$line1]
    stopifnot(identical(substr(linha, alvo$col1, alvo$col2), alvo$text))
    novo <- novos[[alvo$text]]
    linhas[alvo$line1] <- paste0(substr(linha, 1L, alvo$col1 - 1L), novo, substr(linha, alvo$col2 + 1L, nchar(linha)))
    crescimento[alvo$line1] <- crescimento[alvo$line1] + nchar(novo) - nchar(alvo$text)
  }
  # Os comentários citam os objetos (resultado$pares): acompanham a troca. Os do fim
  # da linha voltam, quando cabe, à coluna em que estavam.
  comentarios <- dados[dados$token == "COMMENT", ]
  for (k in rev(seq_len(nrow(comentarios)))) {
    i <- comentarios$line1[k]
    inicio <- comentarios$col1[k] + crescimento[i]
    antes <- substr(linhas[i], 1L, inicio - 1L)
    depois <- substr(linhas[i], inicio, nchar(linhas[i]))
    folga <- nchar(antes) - nchar(sub(" +$", "", antes))
    if (crescimento[i] > 0L && nzchar(trimws(antes)) && folga > 2L)
      antes <- substr(antes, 1L, nchar(antes) - min(crescimento[i], folga - 2L))
    linhas[i] <- paste0(antes, exportacao_varias_renomear_texto(depois, novos))
  }
  exportacao_varias_alinhar(linhas)
}

# As listas de tabelas (resultado$anova  # o que ela traz) voltam a ter os
# comentários numa coluna só.
exportacao_varias_alinhar <- function(linhas) {
  forma <- "^([a-z][A-Za-z0-9_]*\\$[A-Za-z0-9_]+) +(# .*)$"
  lista <- grepl(forma, linhas)
  grupos <- cumsum(c(TRUE, lista[-1] != lista[-length(lista)]))
  for (g in unique(grupos[lista])) {
    onde <- which(grupos == g)
    codigo <- sub(forma, "\\1", linhas[onde])
    linhas[onde] <- paste0(formatC(codigo, width = -max(nchar(codigo))), "  ", sub(forma, "\\2", linhas[onde]))
  }
  linhas
}

# Os objetos que um trecho cria, e os nomes que passam a ter.
exportacao_varias_criados <- function(expressoes) unique(unlist(lapply(expressoes, function(x)
  if (is.call(x) && identical(x[[1]], as.name("<-")) && is.symbol(x[[2]])) as.character(x[[2]]))))
exportacao_varias_novos <- function(criados, sufixo) {
  criados <- setdiff(criados, "base")
  if (!length(criados)) return(character())
  stats::setNames(paste(criados, sufixo, sep = "_"), criados)
}

# A mesma troca num texto (comentário, legenda, `r textos$teste`).
exportacao_varias_renomear_texto <- function(linhas, novos) {
  # Um nome que também é palavra (resultado, textos) só muda antes do $; os outros
  # (grafico_principal), sempre, menos quando são a função de mesmo nome.
  for (nome in names(novos)) linhas <- gsub(paste0("(?<![A-Za-z0-9_.$])", nome,
    if (grepl("_", nome, fixed = TRUE)) "(?![A-Za-z0-9_(])" else "(?=\\$)"), novos[[nome]], linhas, perl = TRUE)
  linhas
}

# Uma explicação que o roteiro já deu não se repete na análise seguinte: só os
# comentários soltos (no começo da linha), sem os títulos numerados nem os avisos
# do que conferir, que valem para cada análise.
exportacao_varias_sem_repetir <- function(linhas, vistos) {
  comentario <- grepl("^# ", linhas)
  grupos <- cumsum(c(TRUE, comentario[-1] != comentario[-length(comentario)]))
  manter <- rep(TRUE, length(linhas))
  for (g in unique(grupos[comentario])) {
    onde <- which(grupos == g)
    bloco <- linhas[onde]
    if (any(grepl("^# [0-9]+[.]|O QUE CONFERIR", bloco))) next
    chave <- paste(bloco, collapse = "\n")
    if (exists(chave, envir = vistos, inherits = FALSE)) manter[onde] <- FALSE else
      assign(chave, TRUE, envir = vistos)
  }
  linhas <- linhas[manter]
  vazia <- !nzchar(trimws(linhas))
  linhas[!(vazia & c(FALSE, vazia[-length(vazia)]))]
}

exportacao_varias_regua <- function(titulo) paste(titulo, strrep("-", max(4L, 75L - nchar(titulo))))

exportacao_varias_aparar <- function(linhas) {
  while (length(linhas) && !nzchar(trimws(linhas[1]))) linhas <- linhas[-1]
  while (length(linhas) && !nzchar(trimws(linhas[length(linhas)]))) linhas <- linhas[-length(linhas)]
  linhas
}

# ---- 3. As bases --------------------------------------------------------------------

# As colunas que o passo do fator prepara, com os seus níveis.
exportacao_varias_fatores <- function(passo) {
  codigo <- passo[!grepl("^\\s*#", passo)]
  if (!length(codigo)) return(list())
  chamada <- parse(text = codigo, encoding = "UTF-8")[[1]]
  lapply(as.list(chamada)[-1], function(x) eval(x$levels, baseenv()))
}

# Cada base uma vez: a planilha e a compartilhada; cada derivada, num salto a partir
# dela; e as tabelas digitadas, cada uma da sua planilha. O fator (as categorias na
# ordem da tela) entra na base quando todas as análises que a usam concordam; se não,
# a análise ganha uma base sua, na seção dela.
exportacao_varias_bases <- function(pecas, contexto) {
  chaves <- vapply(pecas, function(x) if (!is.null(x$digitada)) paste0("digitada_", x$sufixo) else
    if (x$partes$ramo) x$item$base_id else "compartilhada", character(1))
  # Duas análises da mesma tabela digitada leem uma planilha só.
  for (i in which(startsWith(chaves, "digitada_"))) for (j in seq_len(i - 1L))
    if (!is.null(pecas[[j]]$digitada) && identical(pecas[[i]]$digitada, pecas[[j]]$digitada)) {
      chaves[i] <- chaves[j]
      break
    }
  nomes_alunos <- vapply(unique(chaves[!startsWith(chaves, "digitada_") & chaves != "compartilhada"]),
    function(id) as.character(bases_obter(contexto$registro_bases, id)$nome_r), character(1))
  nome_geral <- if (is.element("base_compartilhada", nomes_alunos)) "base_geral" else "base_compartilhada"

  # A receita, sem os prefixos do dplyr: a biblioteca já está carregada.
  limpar <- function(linhas) {
    # Alguns passos trazem duas linhas num texto só, como o sorteio com a semente.
    linhas <- unlist(lapply(linhas, function(x) if (nzchar(x)) strsplit(x, "\n", fixed = TRUE)[[1]] else x))
    linhas <- linhas[!grepl("^library\\((dplyr|tidyr)\\)$", trimws(linhas))]
    linhas <- exportacao_clara_sem_in(gsub("dplyr::", "", linhas, fixed = TRUE))
    exportacao_varias_aparar(exportacao_sanitizar_molde(linhas))
  }
  preparo <- function(item) exportacao_preparo_anova(list(execucoes = list(item)), contexto$import_info,
    contexto$pipeline, contexto$registro_bases, contexto$base_externa)
  geral <- function(linhas) gsub("\\bbase_compartilhada\\b", nome_geral, linhas)
  comum <- preparo(list(id = "x", incluir_word = TRUE, base_tipo = "compartilhada"))
  corte <- length(comum)
  stopifnot(identical(comum[corte], "dados <- base_compartilhada"))
  bases <- list()
  if (any(!startsWith(chaves, "digitada_"))) bases$compartilhada <- list(
    nome = nome_geral, titulo = "A base compartilhada, da planilha ao último passo da trilha.",
    receita = geral(limpar(comum[-corte])), df = as.data.frame(contexto$dados_analise))
  for (chave in unique(chaves)) {
    if (identical(chave, "compartilhada")) next
    peca <- pecas[[match(chave, chaves)]]
    if (startsWith(chave, "digitada_")) {
      nome <- paste0("base_", peca$sufixo)
      bases[[chave]] <- list(nome = nome, digitada = peca$digitada,
        titulo = "As contagens digitadas na tela da Trilha, numa planilha própria.",
        arquivo = exportacao_nome_planilha(peca$import_info),
        receita = c(sprintf('%s <- read_excel(here("dados", "%s"),', nome, exportacao_nome_planilha(peca$import_info)),
                    sprintf('%s sheet = "%s")', strrep(" ", nchar(nome) + 14L), exportacao_aba_planilha(peca$import_info))),
        df = as.data.frame(peca$digitada))
      next
    }
    registro <- bases_obter(contexto$registro_bases, chave)
    linhas <- preparo(list(id = "x", incluir_word = TRUE, base_tipo = "derivada", base_id = chave))
    inicio <- match("# Preparo específico da base escolhida para a ANOVA.", linhas)
    linhas <- limpar(linhas[-seq_len(inicio)])
    abre <- grepl("^dados <- base_compartilhada( \\|>)?$", linhas)
    if (sum(grepl("^dados(\\$|\\[| <-)", linhas)) == 1L && sum(abre) == 1L) {
      linhas[abre] <- sub("^dados", registro$nome_r, linhas[abre])
      linhas <- sub("guarda o resultado em dados.", sprintf("guarda o resultado em %s.", registro$nome_r),
                    linhas, fixed = TRUE)
    } else linhas <- c(linhas, sprintf("%s <- dados", registro$nome_r))
    amigavel <- trimws(registro$nome_amigavel %||% "")
    bases[[chave]] <- list(nome = registro$nome_r, receita = geral(linhas),
      titulo = sprintf("Base derivada%s, num salto a partir da compartilhada.",
                       if (nzchar(amigavel)) sprintf(' "%s"', amigavel) else ""),
      df = as.data.frame(contexto$cache_bases[[chave]]$df))
  }

  # Quem usa cada coluna como fator, e com que ordem.
  fatores <- lapply(pecas, function(x) exportacao_varias_fatores(x$partes$passo_fator))
  proprios <- lapply(pecas, function(x) list())
  for (chave in names(bases)) {
    usam <- which(chaves == chave)
    comuns <- list()
    for (coluna in unique(unlist(lapply(fatores[usam], names)))) {
      com <- usam[vapply(fatores[usam], function(x) is.element(coluna, names(x)), logical(1))]
      ordens <- lapply(fatores[com], `[[`, coluna)
      da_tela <- levels(droplevels(as.factor(bases[[chave]]$df[[coluna]])))
      concordam <- length(unique(ordens)) == 1L && (length(com) == length(usam) ||
        (!is.numeric(bases[[chave]]$df[[coluna]]) && identical(ordens[[1]], da_tela)))
      if (concordam) comuns[[coluna]] <- ordens[[1]] else
        for (i in com) proprios[[i]][[coluna]] <- fatores[[i]][[coluna]]
    }
    bases[[chave]]$fatores <- comuns
  }
  # As derivadas nascem da compartilhada: o fator só fica nela se não mudar nenhuma
  # delas (a ordem das linhas de um resumo, por exemplo).
  if (length(bases$compartilhada$fatores) && length(bases) > 1L) {
    sem <- bases
    sem$compartilhada$fatores <- list()
    a <- exportacao_varias_avaliar(bases, contexto)
    b <- exportacao_varias_avaliar(sem, contexto)
    outras <- vapply(bases[names(bases) != "compartilhada"], `[[`, character(1), "nome")
    if (!all(vapply(outras, function(nome) identical(as.data.frame(a[[nome]]), as.data.frame(b[[nome]])), logical(1)))) {
      for (i in which(chaves == "compartilhada")) proprios[[i]] <- fatores[[i]]
      bases <- sem
    }
  }
  nomes <- vapply(bases, `[[`, character(1), "nome")
  da_analise <- vapply(seq_along(pecas), function(i) {
    if (!length(proprios[[i]])) return(nomes[[chaves[i]]])
    nome <- paste0("base_", pecas[[i]]$sufixo)
    if (is.element(nome, nomes)) paste0(nome, "_analise") else nome
  }, character(1))
  # Confere com a tela antes de escrever, como no projeto de uma análise: sem o
  # passo do fator, que muda o tipo das doses e dos anos usados como grupos.
  prontas <- exportacao_varias_avaliar(lapply(bases, function(base) {
    base$fatores <- list()
    base
  }), contexto)
  for (base in bases) if (!exportacao_bases_iguais(prontas[[base$nome]], base$df))
    stop(sprintf("O preparo exportado não reproduziu a base %s da Trilha. A exportação foi interrompida para não gerar resultados diferentes.",
                 base$nome), call. = FALSE)
  list(bases = bases, chaves = chaves, da_analise = da_analise, proprios = proprios)
}

# A receita completa de uma base: os passos e, no fim, o fator.
exportacao_varias_receita <- function(base) {
  if (!length(base$fatores)) return(base$receita)
  linhas <- base$receita
  ultima <- max(which(nzchar(trimws(linhas)) & !grepl("^\\s*#", linhas)))
  linhas[ultima] <- paste0(linhas[ultima], " |>")
  c(linhas, exportacao_varias_passo(base$fatores))
}

exportacao_varias_passo <- function(fatores) exportacao_clara_passo_fatores(
  lapply(fatores, function(niveis) factor(niveis, levels = niveis)), names(fatores))

# Roda as receitas aqui, ainda na Trilha, e devolve as bases prontas.
exportacao_varias_avaliar <- function(bases, contexto) {
  funcoes <- new.env(parent = asNamespace("stats"))
  for (pacote in c("tidyr", "dplyr")) for (nome in getNamespaceExports(pacote))
    assign(nome, getExportedValue(pacote, nome), envir = funcoes)
  funcoes$here <- function(...) paste(..., sep = "/")
  funcoes$read_excel <- function(caminho, ...) {
    for (base in bases) if (identical(basename(caminho), base$arquivo)) return(as.data.frame(base$digitada))
    stop("Planilha não encontrada: ", caminho)
  }
  eval(parse(text = contexto$auxiliares, encoding = "UTF-8"), funcoes)
  ambiente <- new.env(parent = funcoes)
  ambiente$dados_brutos <- as.data.frame(contexto$dados_brutos)
  for (base in bases) eval(parse(text = exportacao_varias_receita(base), encoding = "UTF-8"), ambiente)
  ambiente
}

# ---- 4. Os arquivos -------------------------------------------------------------------

exportacao_varias_script <- function(pecas, montagem, contexto, titulo) {
  bases <- montagem$bases
  numero <- 0L
  secao <- function(texto) {
    numero <<- numero + 1L
    exportacao_varias_regua(sprintf("# %d. %s", numero, texto))
  }
  lista <- vapply(seq_along(pecas), function(i) sprintf("#   %d. %s (%s)", i + 3L, pecas[[i]]$titulo,
                                                        pecas[[i]]$assunto), character(1))
  modelo <- pecas[[1]]$script
  preparar <- modelo[seq.int(grep("^# 1[.] ", modelo)[1] + 1L, grep("^# 2[.] ", modelo)[1] - 1L)]
  ultimo <- max(grep("^# [0-9]+[.] Registrar o ambiente", modelo))
  da_planilha <- !is.null(bases$compartilhada)
  # Seção 3: cada base, com o carimbo das linhas.
  blocos <- unlist(lapply(seq_along(bases), function(k) {
    base <- bases[[k]]
    c(strwrap(sprintf("3.%d %s", k, base$titulo), 76L, prefix = "# "),
      sprintf("# Carimbo: %d linhas, como na Trilha.", nrow(base$df)),
      exportacao_varias_receita(base),
      sprintf("stopifnot(nrow(%s) == %dL)", base$nome, nrow(base$df)), "",
      if (k == length(bases)) c(
        sprintf("# 3.%d %s, para abrir no Excel.", k + 1L, if (length(bases) > 1L)
          "As bases prontas, e uma cópia de cada uma" else "A base pronta, e uma cópia dela"),
        "# O QUE CONFERIR: medidas devem ser número (dbl) e categorias, texto (chr)",
        "# ou fator (fct).",
        sprintf("glimpse(%s)", vapply(bases, `[[`, character(1), "nome")), "",
        exportacao_varias_quebrar("salvar_tabelas", c(vapply(bases, `[[`, character(1), "nome"),
                                                      'pasta = here("saida", "tabelas")')), ""))
  }))
  vistos <- new.env()
  analises <- unlist(lapply(seq_along(pecas), function(i)
    exportacao_varias_secao(pecas[[i]], i + 3L, montagem, i, vistos)))
  cabecalho <- c(
    paste0("# ", toupper(titulo), ": ROTEIRO DE ANÁLISE EM ClaRa"),
    "# x========================================================================x",
    if (length(pecas) == 1L) "# A análise, na seção 4:" else "# As análises, cada uma na sua seção:",
    lista, "#",
    "# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O). As seções 1 a 3",
    "# valem para todas; depois delas, cada análise roda sem as outras.",
    "# Os objetos de cada análise levam o nome dela no fim:",
    strwrap(paste0(paste0("resultado_", vapply(pecas, `[[`, character(1), "sufixo")), collapse = ", "), 76L,
            initial = "# ", prefix = "# "), "#",
    "# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender",
    "# uma: ajuda(salvar_tabelas). Para ver o R por trás dela, acrescente",
    "# mostrar_codigo = TRUE à chamada.",
    "# Este roteiro é o caderno de estudo: aqui se explora e se confere.",
    "# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e",
    "# roda sozinho. Por isso, uma escolha mudada aqui (rótulo, confiança,",
    "# figura) precisa ser mudada lá também.", "")
  # As bibliotecas são as de todas as análises, uma vez cada.
  corpo <- c(contexto$auxiliares, blocos, analises)
  fixas <- c("here", "clara")
  extras <- setdiff(exportacao_molde_pacotes(corpo), c(fixas, "flextable", "lubridate"))
  preparar <- preparar[!grepl("^library\\(", preparar) | grepl("^library\\((here|clara)\\)", preparar)]
  posicao <- grep("^library\\(clara\\)", preparar)
  preparar <- append(preparar, paste0("library(", sort(unique(c("dplyr", "ggplot2", "readxl", extras))), ")"),
                     posicao - 1L)
  c(cabecalho, secao("Preparar o ambiente"), preparar,
    secao("Ler a planilha"),
    if (da_planilha) exportacao_clara_importar(contexto$import_info) else c(
      "# As contagens foram digitadas na Trilha: cada tabela viajou na sua planilha,",
      "# lida na seção 3."), "",
    secao(if (length(bases) > 1L) "Preparar as bases" else "Preparar a base"),
    contexto$auxiliares,
    if (length(bases) > 1L) c("# Cada base nasce uma vez, aqui, e cada análise usa a que foi escolhida na",
                              "# Trilha.") else "# A base nasce uma vez, aqui, e serve a todas as análises.",
    "# O carimbo é o número de linhas que a Trilha mostrou. Se a receita mudar esse",
    "# número, stopifnot() para o roteiro.", "", blocos, analises,
    exportacao_varias_regua(sprintf("# %d. Registrar o ambiente", length(pecas) + 4L)),
    modelo[seq.int(ultimo + 1L, length(modelo))])
}

exportacao_varias_quebrar <- function(funcao, argumentos) {
  recuo <- strrep(" ", nchar(funcao) + 1L)
  linhas <- paste0(c(paste0(funcao, "("), rep(recuo, length(argumentos) - 1L)), argumentos,
                   c(rep(",", length(argumentos) - 1L), ")"))
  unname(linhas)
}

# A seção de uma análise no roteiro: as seções do projeto dela, um nível abaixo.
exportacao_varias_secao <- function(peca, numero, montagem, i, vistos) {
  script <- peca$script
  cortes <- grep("^# [0-9]+[.] .* -{3,}$", script)
  titulos <- sub("^# [0-9]+[.] (.*?) -+$", "\\1", script[cortes])
  numeros <- as.integer(sub("^# ([0-9]+)[.] .*$", "\\1", script[cortes]))
  miolo <- which(numeros > 3L & titulos != "Registrar o ambiente")
  # O que o cabeçalho do projeto diz desta análise: a pergunta e o que ela pede.
  regua <- grep("^# x=+x$", script)[1]
  fim <- regua + match("#", script[seq.int(regua + 1L, cortes[1] - 1L)])
  pergunta <- script[seq.int(regua + 1L, fim - 1L)]
  base <- montagem$da_analise[i]
  proprio <- montagem$proprios[[i]]
  sub <- if (length(proprio)) 1L else 0L
  partes <- unlist(lapply(seq_along(miolo), function(k) {
    j <- miolo[k]
    linhas <- script[seq.int(cortes[j] + 1L, cortes[j + 1L] - 1L)]
    linhas <- sub(sprintf("^# %d[.]([0-9]+) ", numeros[j]), sprintf("# %d.%d.\\1 ", numero, k + sub + 1L), linhas)
    if (identical(titulos[j], "Salvar cópias")) {
      # As bases já foram copiadas na seção 3; cada análise tem a sua pasta.
      onde <- grep("^salvar_tabelas\\(base += base,", linhas)
      if (length(onde)) {
        linhas[onde + 1L] <- paste0("salvar_tabelas(", trimws(linhas[onde + 1L], "left"))
        linhas <- linhas[-onde]
      }
      linhas <- gsub('here\\("saida", "(tabelas|figuras)"\\)', sprintf('here("saida", "\\1", "%s")', peca$sufixo), linhas)
    }
    c(exportacao_varias_regua(sprintf("## %d.%d %s", numero, k + sub + 1L, titulos[j])), linhas)
  }))
  partes <- exportacao_varias_sem_repetir(partes, vistos)
  partes <- exportacao_varias_renomear(partes, peca$sufixo, base)
  carimbo <- exportacao_varias_renomear(peca$partes$carimbo, peca$sufixo, base)
  c(exportacao_varias_regua(sprintf("# %d. %s", numero, peca$titulo)), pergunta,
    if (!isTRUE(peca$incluida)) "# Esta análise não foi marcada para o relatório: fica só aqui, para estudo.",
    sprintf("# Base: %s.", montagem$bases[[montagem$chaves[i]]]$nome), "",
    if (length(proprio)) c(
      exportacao_varias_regua(sprintf("## %d.1 A base desta análise", numero)),
      exportacao_varias_propria(montagem, i), ""),
    exportacao_varias_regua(sprintf("## %d.%d Conferir com a tela", numero, sub + 1L)),
    "# O QUE CONFERIR: a tabela calculada pelo R deve repetir o que a Trilha",
    "# mostrou ao exportar, escrito aqui embaixo.",
    carimbo, "", partes)
}

# A base que só uma análise usa: as categorias dela, na ordem dela.
exportacao_varias_propria <- function(montagem, i) c(
  "# As categorias, só para esta análise: outra usa a mesma base de outro jeito.",
  sprintf("%s <- %s |>", montagem$da_analise[i], montagem$bases[[montagem$chaves[i]]]$nome),
  grep("^\\s*#", exportacao_varias_passo(montagem$proprios[[i]]), value = TRUE, invert = TRUE))

# O relatório: um YAML, as bases, os resultados de cada análise e as seis seções,
# com um subtítulo por análise. Só entram as análises marcadas para o Word.
exportacao_varias_qmd <- function(pecas, montagem, contexto, secoes) {
  incluidas <- which(vapply(pecas, function(x) isTRUE(x$incluida), logical(1)))
  modelo <- pecas[[1]]$qmd
  yaml <- modelo[seq_len(which(modelo == "---")[2])]
  yaml[grep("^title: ", yaml)] <- 'title: "Título do trabalho (preencher)"'
  yaml[grep("^subtitle: ", yaml)] <- sprintf('subtitle: "Modelo de relatório científico · %s"',
    if (length(incluidas) == 1L) pecas[[incluidas]]$assunto else sprintf("%d análises", length(incluidas)))
  altura_padrao <- "4"
  yaml <- sub("^( +fig-height: ).*$", paste0("\\1", altura_padrao), yaml)
  inicio <- seq.int(which(modelo == "---")[2] + 1L, grep("^#\\| label: dados-e-analise", modelo) - 2L)
  sem_comentario <- function(x) x[nzchar(trimws(x)) & !grepl("^\\s*#", x)]
  usadas <- if (length(incluidas)) unique(montagem$chaves[incluidas]) else names(montagem$bases)
  # Uma derivada traz com ela a compartilhada, de onde nasce.
  if (any(!startsWith(usadas, "digitada_"))) usadas <- union("compartilhada", usadas)
  usadas <- intersect(names(montagem$bases), usadas)
  dados <- c("```{r}", "#| label: dados-e-bases", "#| include: false",
    "# A planilha e as receitas de R/analise.R (seções 2 e 3).",
    if (is.element("compartilhada", usadas)) c(
      sprintf('dados_brutos <- read_excel(here("dados", "%s"),', exportacao_nome_planilha(contexto$import_info)),
      sprintf('                           sheet = "%s")', exportacao_aba_planilha(contexto$import_info))),
    sem_comentario(contexto$auxiliares),
    unlist(lapply(montagem$bases[usadas], function(base) c(sem_comentario(exportacao_varias_receita(base)),
      sprintf("stopifnot(nrow(%s) == %dL)", base$nome, nrow(base$df))))),
    "```", "")
  vistos <- new.env()
  prontas <- lapply(incluidas, function(i) exportacao_varias_miolo_qmd(pecas[[i]], montagem, i, vistos, altura_padrao))
  # Duas legendas iguais não se distinguem: a tabela ganha o título da análise.
  legendas <- unlist(lapply(prontas, function(x) grep('^#\\| tbl-cap: "', x$resultados, value = TRUE)))
  repetidas <- unique(legendas[duplicated(legendas)])
  # Um parágrafo que já apareceu não se repete.
  ditos <- character()
  novidade <- function(texto, geral) {
    blocos <- strsplit(paste(texto, collapse = "\n"), "\n[ \t]*\n")[[1]]
    blocos <- blocos[nzchar(trimws(blocos))]
    lembrete <- startsWith(blocos, "*Sugestão")
    if (geral) blocos <- blocos[!lembrete]
    novos <- blocos[!is.element(blocos, ditos)]
    escritos <- exportacao_varias_sem_rotina(novos, ditos)
    ditos <<- c(ditos, novos)
    list(texto = unlist(lapply(escritos, function(b) c(strsplit(b, "\n", fixed = TRUE)[[1]], ""))),
         cortou = any(is.element(setdiff(blocos, novos), blocos[!startsWith(blocos, "*Sugestão")])))
  }
  escrito <- function(nome) {
    texto <- paste(as.character(secoes[[nome]] %||% ""), collapse = "\n")
    if (nzchar(trimws(texto))) c(strsplit(texto, "\n", fixed = TRUE)[[1]], "")
  }
  preencher <- function(linhas, nome, texto) exportacao_preencher_template(
    sub(exportacao_varias_marcas[[nome]], "{{TEXTO}}", linhas, fixed = TRUE), list(TEXTO = texto))
  varias <- length(incluidas) > 1L
  # Na introdução e na conclusão, que não têm subtítulos, uma sugestão vale para todas.
  gerais <- if (varias) list(
    introducao = paste("*Sugestão de redação: comece pelo que une as perguntas deste trabalho, adapte",
      "os parágrafos abaixo e acrescente referências do seu tema.*"),
    conclusao = paste("*Sugestão de redação: retome as perguntas da introdução, na mesma ordem, e revise",
      "as sínteses abaixo depois de examinar os pressupostos. Não acrescente resultados que não tenham",
      "sido apresentados.*"))
  geral <- function(nome) if (is.null(escrito(nome)) && !is.null(gerais[[nome]])) c(gerais[[nome]], "")
  por_analise <- function(nome) unlist(lapply(prontas, function(x) {
    # O texto do pesquisador vale no lugar das sugestões, menos nos métodos: os
    # testes de cada análise continuam descritos, depois do que ele escreveu.
    sugestao <- strsplit(paste(x$sugestoes[[nome]], collapse = "\n"), "\n", fixed = TRUE)[[1]]
    if (!is.null(escrito(nome))) sugestao <- if (identical(nome, "metodos"))
      exportacao_sem_lembrete(sugestao) else character()
    resto <- novidade(preencher(x$secoes[[nome]], nome, sugestao), !is.null(gerais[[nome]]))
    if (!length(resto$texto)) return(NULL)
    # Sem subtítulos na conclusão, o nome da análise abre a síntese dela.
    if (varias && identical(nome, "conclusao")) resto$texto[1] <- paste0("*", x$titulo, ".* ", resto$texto[1])
    c(if (varias && is.element(nome, c("metodos", "discussao"))) c(paste("##", x$titulo), ""), resto$texto,
      if (resto$cortou && identical(nome, "metodos")) c("Os demais procedimentos foram os mesmos já descritos.", ""))
  }))
  resultados <- unlist(lapply(prontas, function(x) {
    linhas <- x$resultados
    iguais <- is.element(linhas, repetidas)
    linhas[iguais] <- sub('^(#\\| tbl-cap: ")', paste0("\\1", gsub('["\\\\]', "'", x$titulo), ". "), linhas[iguais])
    c(if (varias) c(paste("##", x$titulo), ""), exportacao_varias_aparar(linhas), "")
  }))
  if (!length(incluidas)) resultados <- c(
    "<!-- Nenhuma análise foi marcada para o relatório na Trilha. Todas estão em",
    "R/analise.R: copie de lá as chamadas que quiser mostrar aqui. -->", "")
  final <- modelo[seq.int(grep("^# Disponibilidade dos dados", modelo), length(modelo))]
  c(yaml, modelo[inicio], dados, unlist(lapply(prontas, `[[`, "chunks")),
    "# Introdução", "", escrito("introducao"), geral("introducao"), por_analise("introducao"),
    "# Material e métodos", "", escrito("metodos"), por_analise("metodos"),
    "# Resultados", "", resultados,
    "# Discussão", "", escrito("discussao"), por_analise("discussao"),
    "# Conclusão", "", escrito("conclusao"), geral("conclusao"), por_analise("conclusao"), final)
}

# As frases que dizem o R e o ggplot2 saem dos métodos de uma análise quando
# outra, antes dela, já os citou.
exportacao_varias_sem_rotina <- function(blocos, ditos) {
  ja <- function(chave) any(grepl(chave, ditos, fixed = TRUE))
  r <- "As\\s+análises\\s+foram\\s+feitas\\s+no\\s+R\\s+\\[@rcore2025\\]"
  figura <- "\\s+`ggplot2`\\s+\\[@wickham2016\\]\\."
  frases <- c(if (ja("@rcore2025")) paste0(r, "\\."),
    if (ja("@wickham2016")) paste0("As\\s+figuras\\s+foram\\s+construídas\\s+com\\s+o", figura),
    if (ja("@rcore2025") && ja("@wickham2016")) c(paste0(r, ",\\s+e\\s+a\\s+figura,\\s+com\\s+o", figura),
      paste0("A figura foi construída no R \\[@rcore2025\\], com o", figura),
      # Aqui a frase fica, sem o fim: "explorados com tabelas e gráficos".
      paste0("no R \\[@rcore2025\\], com o", sub("\\\\.$", "(?=\\\\.)", figura))))
  for (frase in frases) blocos <- gsub(paste0("[ \n]*", frase), "", blocos, perl = TRUE)
  blocos <- sub("^\\s+", "", blocos)
  blocos[nzchar(blocos)]
}

# O miolo de uma análise no relatório, com os nomes e os rótulos dela.
exportacao_varias_miolo_qmd <- function(peca, montagem, i, vistos, altura_padrao) {
  linhas <- peca$qmd
  rotulo <- gsub("_", "-", peca$sufixo, fixed = TRUE)
  # Os rótulos das tabelas e figuras, e as citações deles (no texto e no código).
  rotulos <- sub("^#\\| label: ", "", grep("^#\\| label: (tbl|fig)-", linhas, value = TRUE))
  for (nome in rotulos[!endsWith(rotulos, paste0("-", rotulo))]) {
    linhas <- sub(paste0("^#\\| label: ", nome, "$"), paste0("#| label: ", nome, "-", rotulo), linhas)
    linhas <- gsub(paste0("@", nome, "(?![A-Za-z0-9-])"), paste0("@", nome, "-", rotulo), linhas, perl = TRUE)
  }
  altura <- sub("^ +fig-height: ", "", grep("^ +fig-height: ", linhas, value = TRUE))
  if (!identical(altura, altura_padrao)) {
    figuras <- grep("^#\\| label: fig-", linhas)
    for (k in rev(figuras)) if (!any(grepl("^#\\| fig-height", linhas[k + 1:4])))
      linhas <- append(linhas, paste0("#| fig-height: ", altura), k)
  }
  cercas <- grep("^```", linhas)
  abre <- cercas[c(TRUE, FALSE)]
  fecha <- cercas[c(FALSE, TRUE)]
  dentro <- unlist(Map(seq.int, abre + 1L, fecha - 1L))
  # Os objetos que os chunks criam: os mesmos nomes valem no texto.
  criados <- exportacao_varias_criados(parse(text = linhas[dentro], encoding = "UTF-8"))
  criados <- setdiff(criados, c("dados_brutos", "base", "moda", "converter_datas"))
  novos <- exportacao_varias_novos(criados, peca$sufixo)
  k <- match("#| label: dados-e-analise", linhas)
  chunk <- function(inicio) seq.int(inicio, fecha[fecha > inicio][1])
  analise <- linhas[chunk(k - 1L)]
  analise <- analise[seq.int(grep("^stopifnot\\(nrow\\(base\\) == ", analise) + 1L, length(analise) - 1L)]
  apresentacao <- linhas[chunk(match("#| label: apresentacao", linhas) - 1L)]
  preparar <- function(codigo) exportacao_varias_renomear(
    exportacao_varias_aparar(exportacao_varias_sem_repetir(codigo, vistos)), peca$sufixo, montagem$da_analise[i], novos)
  chunks <- c("```{r}", paste0("#| label: analise-", rotulo), "#| include: false",
    if (length(montagem$proprios[[i]])) c(exportacao_varias_propria(montagem, i)[-1], ""),
    preparar(analise), "```", "",
    "```{r}", paste0("#| label: apresentacao-", rotulo), "#| include: false",
    preparar(apresentacao[seq.int(4L, length(apresentacao) - 1L)]), "```", "")
  # As seções, já com os nomes trocados no texto, nas legendas e no código.
  corpo <- linhas
  for (j in seq_along(abre)) if (abre[j] > grep("^# Introdução", linhas)[1]) {
    onde <- seq.int(abre[j] + 1L, fecha[j] - 1L)
    corpo[onde] <- exportacao_varias_renomear_chunk(linhas[onde], novos, montagem$da_analise[i], peca$sufixo)
  }
  fora <- setdiff(seq_along(corpo), dentro)
  corpo[fora] <- exportacao_varias_renomear_texto(corpo[fora], novos)
  titulos <- c(introducao = "# Introdução", metodos = "# Material e métodos", resultados = "# Resultados",
               discussao = "# Discussão", conclusao = "# Conclusão", fim = "# Disponibilidade dos dados e do código")
  onde <- match(titulos, corpo)
  stopifnot(!anyNA(onde), !is.unsorted(onde))
  secoes <- lapply(seq_len(5L), function(s) exportacao_varias_aparar(corpo[seq.int(onde[s] + 1L, onde[s + 1L] - 1L)]))
  names(secoes) <- names(titulos)[1:5]
  list(titulo = peca$titulo, chunks = chunks, secoes = secoes[names(exportacao_varias_marcas)],
       sugestoes = lapply(peca$sugestoes, exportacao_varias_renomear_texto, novos),
       resultados = exportacao_varias_sem_avisos(secoes$resultados, vistos))
}

# Nos chunks das tabelas e figuras, os objetos vêm dos chunks de cima.
exportacao_varias_renomear_chunk <- function(linhas, novos, base, sufixo) {
  opcoes <- grepl("^#\\|", linhas)
  linhas[!opcoes] <- exportacao_varias_renomear(linhas[!opcoes], sufixo, base, novos)
  linhas[opcoes] <- exportacao_varias_renomear_texto(linhas[opcoes], novos)
  for (nome in names(novos))
    linhas[opcoes] <- sub(paste0("!expr ", nome, "$"), paste0("!expr ", novos[[nome]]), linhas[opcoes])
  linhas
}

# Os avisos em <!-- ... --> que se repetem de uma análise para outra saem.
exportacao_varias_sem_avisos <- function(linhas, vistos) {
  abre <- grep("^<!--", linhas)
  remover <- integer()
  for (i in abre) {
    fim <- i - 1L + grep("-->", linhas[seq.int(i, length(linhas))], fixed = TRUE)[1]
    chave <- paste(linhas[i:fim], collapse = "\n")
    if (exists(chave, envir = vistos, inherits = FALSE)) remover <- c(remover, i:fim) else
      assign(chave, TRUE, envir = vistos)
  }
  if (length(remover)) linhas <- linhas[-remover]
  vazia <- !nzchar(trimws(linhas))
  linhas[!(vazia & c(FALSE, vazia[-length(vazia)]))]
}

exportacao_varias_readme <- function(pecas, montagem, contexto, nome_projeto, pacotes, titulo) {
  secao <- function(peca, nome) {
    linhas <- peca$readme
    inicio <- match(paste("##", nome), linhas)
    if (is.na(inicio)) return(character())
    fim <- c(grep("^## ", linhas), length(linhas) + 1L)
    exportacao_varias_aparar(linhas[seq.int(inicio + 1L, min(fim[fim > inicio]) - 1L)])
  }
  # Uma vez para cada tipo de texto: duas ANOVAs leem a figura do mesmo jeito.
  ler <- character()
  vistos <- character()
  for (peca in pecas) {
    metodo <- grep("^## Método", peca$readme, value = TRUE)
    texto <- c(secao(peca, "Como ler a figura principal"),
               if (length(metodo)) c("", unlist(lapply(sub("^## ", "", metodo), secao, peca = peca))),
               if (length(secao(peca, "O método"))) c("", secao(peca, "O método")))
    chave <- paste(texto, collapse = "\n")
    if (is.element(chave, vistos)) next
    vistos <- c(vistos, chave)
    novos <- exportacao_varias_novos(c("resultado", "textos", "casas", "efeito"), peca$sufixo)
    ler <- c(ler, paste("###", peca$titulo), "", exportacao_varias_renomear_texto(texto, novos), "")
  }
  planilhas <- c(if (!is.null(montagem$bases$compartilhada)) exportacao_nome_planilha(contexto$import_info),
                 unlist(lapply(montagem$bases, `[[`, "arquivo"), use.names = FALSE))
  largura <- max(28L, nchar(planilhas) + 2L)
  tabela_bases <- vapply(montagem$bases, function(base) sprintf("| `%s` | %s | %d |", base$nome,
    base$titulo, nrow(base$df)), character(1))
  arquivos_r <- unlist(lapply(pecas, function(x) names(x$extras)))
  linhas <- readLines(file.path(contexto$templates_dir, "varias_clara", "README.md"), encoding = "UTF-8", warn = FALSE)
  if (!length(arquivos_r)) linhas <- linhas[linhas != "{{ARQUIVOS_R}}"]
  exportacao_preencher_template(linhas, list(
    TITULO = titulo, PROJETO_RPROJ = paste0(nome_projeto, ".Rproj"),
    PLANILHAS = paste0("│   ", ifelse(seq_along(planilhas) == length(planilhas), "└── ", "├── "),
                       formatC(planilhas, width = -largura), "planilha, entrada preservada"),
    ARQUIVOS_R = if (length(arquivos_r)) paste0("│   ├── ", formatC(arquivos_r, width = -largura), "função de exploração"),
    ANALISES = vapply(pecas, function(x) sprintf("| %s%s | %s | `resultado_%s`, `textos_%s` |", x$titulo,
      if (isTRUE(x$incluida)) "" else " (só no roteiro)", x$assunto, x$sufixo, x$sufixo), character(1)),
    BASES = tabela_bases, SUFIXO = pecas[[1]]$sufixo,
    LEITURAS = exportacao_varias_aparar(ler), VERSAO_CLARA = exportacao_versao_clara(),
    PACOTES_INSTALAR = exportacao_molde_pacotes_texto(pacotes),
    AMBIENTE_COMPUTACIONAL = exportacao_ambiente_computacional(pacotes)))
}

# ---- A porta de entrada ----------------------------------------------------------------

# Devolve tudo o que o projeto com várias análises grava: os textos dos arquivos e as
# planilhas. Quem escreve no disco é exportacao_criar_projeto().
exportacao_varias_projeto <- function(manifesto, nome_projeto, contexto) {
  itens <- unname(manifesto$execucoes)
  sufixos <- exportacao_varias_sufixos(itens)
  funcoes <- readLines(file.path(contexto$templates_dir, "clara_auxiliares.R"), encoding = "UTF-8", warn = FALSE)
  pecas <- Map(exportacao_varias_pecas, itens, sufixos, MoreArgs = list(contexto = contexto))
  # Dois títulos iguais ganham o nome da análise.
  titulos <- vapply(itens, function(x) trimws(as.character(x$titulo %||% x$tipo)), character(1))
  iguais <- is.element(titulos, titulos[duplicated(titulos)])
  titulos[iguais] <- sprintf("%s (%s)", titulos[iguais], gsub("_", " ", sufixos[iguais]))
  for (i in seq_along(pecas)) {
    pecas[[i]]$titulo <- titulos[i]
    pecas[[i]]$incluida <- isTRUE(itens[[i]]$incluir_word)
  }
  # moda() e converter_datas(), se alguma receita as usa.
  contexto$auxiliares <- exportacao_clara_auxiliares(funcoes,
    unlist(lapply(pecas, function(x) exportacao_sanitizar_molde(x$partes$receita))))
  montagem <- exportacao_varias_bases(pecas, contexto)
  secoes <- manifesto$secoes_globais %||% list()
  titulo <- trimws(paste(as.character(secoes$titulo %||% ""), collapse = " "))
  if (!nzchar(titulo)) titulo <- gsub("_", " ", nome_projeto)
  script <- exportacao_varias_script(pecas, montagem, contexto, titulo)
  extras <- unlist(unname(lapply(pecas, `[[`, "extras")), recursive = FALSE)
  pacotes <- sort(c(setdiff(exportacao_molde_pacotes(c(script, unlist(extras))), c("trilha", "clara", "remotes")), "remotes"))
  # Um nome criado duas vezes seria um resultado trocado pelo outro.
  expressoes <- parse(text = script, encoding = "UTF-8")
  criados <- unlist(lapply(expressoes, function(x) exportacao_varias_criados(list(x))))
  repetidos <- setdiff(criados[duplicated(criados)], c("dados", "dados_organizados", "dados_arrumados", "cols_medida"))
  if (length(repetidos)) stop("Dois objetos do projeto ficariam com o mesmo nome: ",
                              paste(repetidos, collapse = ", "), ".", call. = FALSE)
  list(script = script, extras = extras,
       qmd = exportacao_clara_capa(exportacao_varias_qmd(pecas, montagem, contexto, secoes), secoes),
       readme = exportacao_varias_readme(pecas, montagem, contexto, nome_projeto, pacotes, titulo),
       usa_planilha = !is.null(montagem$bases$compartilhada),
       digitadas = lapply(Filter(function(x) !is.null(x$digitada), montagem$bases), `[`, c("arquivo", "digitada")))
}

# Grava o projeto com várias análises na pasta de destino e devolve o caminho.
exportacao_varias_gravar <- function(destino, nome_projeto, manifesto, import_info, contexto) {
  nome_projeto <- exportacao_nome_projeto(nome_projeto)
  # Tudo se monta antes de criar a pasta: um erro não deixa um projeto pela metade.
  arquivos <- exportacao_varias_projeto(manifesto, nome_projeto, contexto)
  projeto <- exportacao_clara_pasta(destino, nome_projeto, contexto$templates_dir)
  if (arquivos$usa_planilha) exportacao_salvar_planilha(contexto$dados_brutos,
    file.path(projeto, "dados", exportacao_nome_planilha(import_info)), aba = exportacao_aba_planilha(import_info))
  for (x in arquivos$digitadas)
    exportacao_salvar_planilha(x$digitada, file.path(projeto, "dados", x$arquivo), aba = "dados")
  writeLines(arquivos$script, file.path(projeto, "R", "analise.R"), useBytes = TRUE)
  for (nome in names(arquivos$extras))
    writeLines(arquivos$extras[[nome]], file.path(projeto, "R", nome), useBytes = TRUE)
  writeLines(arquivos$qmd, file.path(projeto, "relatorios", "relatorio.qmd"), useBytes = TRUE)
  writeLines(arquivos$readme, file.path(projeto, "README.md"), useBytes = TRUE)
  projeto
}
