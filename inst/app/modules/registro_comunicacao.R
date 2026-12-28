# Estado editorial da Comunicação de Resultados — Fase 3D
# ---------------------------------------------------------------------------
# O registro analítico continua sendo a fonte da verdade do que foi executado.
# Este arquivo guarda apenas decisões editoriais do relatório: ordem, inclusão
# e componentes escolhidos (os campos ainda se chamam incluir_word/saidas_word,
# de quando a Trilha gerava o Word; hoje o relatório nasce no Projeto R).
# Desmarcar um item nunca remove a execução do Projeto R.

comunicacao_rotulos_saidas <- execucoes_rotulos_saidas

# Rótulos de uma execução específica. A maioria das análises usa os rótulos
# gerais acima; a ANOVA de experimentos (tipo "anova_dois_fatores") ganha
# títulos próprios por delineamento, com os nomes das colunas da planilha:
# DBC e DQL não têm células nem combinações, e o fatorial tem as médias com
# letras (efeitos principais ou desdobramento).
comunicacao_rotulos_execucao <- function(execucao) {
  rotulos <- comunicacao_rotulos_saidas
  p <- execucao$parametros %||% list()
  if (!identical(execucao$tipo, "anova_dois_fatores")) return(rotulos)
  delineamento <- as.character(p$delineamento %||% "fatorial")
  tratamento <- as.character(p$fator_a %||% "tratamento")
  if (delineamento %in% c("dbc", "dql")) {
    rotulos[["tabela"]] <- if (identical(delineamento, "dql"))
      "Tabela da ANOVA em quadrado latino (DQL)" else
      "Tabela da ANOVA em blocos casualizados (DBC)"
    rotulos[["celulas"]] <- sprintf("Médias dos tratamentos (%s)", tratamento)
    rotulos[["comparacoes"]] <- sprintf("Comparações entre os tratamentos de %s (Tukey)", tratamento)
    rotulos[["grafico"]] <- sprintf("Gráfico das médias de %s", tratamento)
    rotulos[["grafico_combinacoes"]] <- if (identical(delineamento, "dql"))
      "Croqui do quadrado latino com a resposta" else
      sprintf("Perfis dos blocos (%s)", as.character(p$bloco %||% p$fator_b %||% "bloco"))
  } else {
    fator_b <- as.character(p$fator_b %||% "fator B")
    rotulos[["tabela"]] <- if (identical(delineamento, "fatorial_dbc"))
      "Tabela da ANOVA fatorial em blocos casualizados" else "Tabela da ANOVA fatorial"
    rotulos[["medias"]] <- sprintf("Médias de %s e %s com letras (Tukey)", tratamento, fator_b)
    rotulos[["comparacoes"]] <- "Comparações de Tukey"
  }
  rotulos
}

# O console cru NAO entra no relatorio. Ele continua existindo na interface,
# para o aluno reconhecer a saida do R sem a camada da Trilha, e continua no
# objeto do replay para quem quiser inspecionar. Mas nao e oferecido como
# conteudo do Word: relatorio de artigo e tese nao leva despejo de console.
#
# A exclusao fica aqui, num lugar so, e vale para todas as analises.
comunicacao_saidas_fora_do_relatorio <- "console"

comunicacao_saidas_relatorio <- function() {
  setdiff(names(comunicacao_rotulos_saidas), comunicacao_saidas_fora_do_relatorio)
}

comunicacao_estado_vazio <- function() {
  list(versao = 1L, ordem = character(), itens = list())
}

comunicacao_saidas_padrao <- function(execucao) {
  disponiveis <- intersect(
    unique(as.character(execucao$saidas_disponiveis %||% character())),
    comunicacao_saidas_relatorio()
  )
  principais <- intersect(c("narrativa", "tabela", "grafico"), disponiveis)
  # Na ANOVA de experimentos, as médias com letras são o resultado que o
  # leitor procura: entram de saída, ao lado da tabela.
  if (identical(execucao$tipo, "anova_dois_fatores")) {
    letras <- if ("medias" %in% disponiveis) "medias" else intersect("celulas", disponiveis)
    return(intersect(c("narrativa", "tabela", letras, "grafico"), disponiveis))
  }
  # Na ANOVA de um fator e na regressão linear, comece com todo o conteúdo; escolhas posteriores
  # do pesquisador continuam sendo preservadas pela sincronização.
  if (execucao$tipo %in% c(
    "anova_um_fator", "anova_mista_subamostras", "parcelas_subdivididas", "regressao_linear", "regressao_multipla", "superficie", "doses", "regressao_poisson",
    "regressao_binomial_negativa"
  )) return(disponiveis)
  if (length(principais)) principais else head(disponiveis, 1L)
}

comunicacao_sincronizar <- function(estado, registro_execucoes) {
  if (!is.list(estado) || is.null(estado$ordem) || is.null(estado$itens))
    estado <- comunicacao_estado_vazio()
  if (!is.list(registro_execucoes)) registro_execucoes <- list()

  ids <- names(registro_execucoes)
  if (is.null(ids)) ids <- character()
  ordem <- c(intersect(estado$ordem, ids), setdiff(ids, estado$ordem))
  itens <- list()

  for (id in ordem) {
    execucao <- registro_execucoes[[id]]
    anterior <- estado$itens[[id]]
    disponiveis <- intersect(
      unique(as.character(execucao$saidas_disponiveis %||% character())),
      comunicacao_saidas_relatorio()
    )
    if (is.null(anterior)) {
      incluir <- TRUE
      selecionadas <- comunicacao_saidas_padrao(execucao)
    } else {
      incluir <- isTRUE(anterior$incluir_word)
      # Uma seleção vazia pode ser intencional e deve ser preservada.
      selecionadas <- intersect(
        unique(as.character(anterior$saidas_selecionadas %||% character())),
        disponiveis
      )
    }
    itens[[id]] <- list(
      execucao_id = id,
      incluir_word = incluir,
      saidas_selecionadas = selecionadas
    )
  }

  list(versao = 1L, ordem = ordem, itens = itens)
}

comunicacao_definir_item <- function(estado, id, incluir_word = NULL,
                                     saidas_selecionadas = NULL,
                                     saidas_disponiveis = comunicacao_saidas_relatorio()) {
  if (is.null(estado$itens[[id]]))
    stop("A execução não pertence ao estado editorial.", call. = FALSE)
  item <- estado$itens[[id]]
  if (!is.null(incluir_word)) item$incluir_word <- isTRUE(incluir_word)
  if (!is.null(saidas_selecionadas)) {
    item$saidas_selecionadas <- intersect(
      unique(as.character(saidas_selecionadas)),
      intersect(saidas_disponiveis, comunicacao_saidas_relatorio())
    )
  }
  estado$itens[[id]] <- item
  estado
}

comunicacao_mover <- function(estado, id, direcao) {
  posicao <- match(id, estado$ordem)
  if (is.na(posicao) || !direcao %in% c(-1L, 1L)) return(estado)
  destino <- posicao + direcao
  if (destino < 1L || destino > length(estado$ordem)) return(estado)
  nova_ordem <- estado$ordem
  nova_ordem[c(posicao, destino)] <- nova_ordem[c(destino, posicao)]
  estado$ordem <- nova_ordem
  estado
}

# Nome sugerido para o Projeto R: o da primeira análise registrada, na mesma
# raiz dos chunks: o tipo da análise inteiro mais a primeira palavra da
# variável. `anova-peso-g` vira `anova_peso`, o teste t do peso vira
# `teste_t_peso` e a ANCOVA do comprimento, `ancova_comprimento`.
# Sem análise registrada, devolve NULL e a tela usa o nome da planilha.
comunicacao_nome_primeira_analise <- function(registro_execucoes) {
  if (!is.list(registro_execucoes) || !length(registro_execucoes)) return(NULL)
  ids <- names(registro_execucoes)
  # Os IDs são sequenciais (execucao_0001, ...): o menor é a primeira feita.
  primeira <- if (!is.null(ids)) registro_execucoes[[sort(ids)[[1]]]] else registro_execucoes[[1]]
  raiz <- tryCatch(exportacao_raiz_chunk(primeira), error = function(e) "")
  if (!nzchar(raiz) || identical(raiz, "analise")) return(NULL)
  # A raiz da mesma execução sem parâmetros é só o tipo (`teste-t`); o que
  # sobra depois dele é a variável, da qual fica a primeira palavra.
  sem_variavel <- primeira
  sem_variavel$parametros <- list()
  tipo <- tryCatch(exportacao_raiz_chunk(sem_variavel), error = function(e) "")
  if (identical(raiz, tipo)) {
    # Tipos sem regra própria na raiz (Mann-Whitney, Kruskal-Wallis...) não
    # trazem a variável; ela vem dos parâmetros, quando houver.
    p <- primeira$parametros %||% list()
    variavel <- as.character(p$resposta %||% p$variavel %||% p$variavel_1 %||% p$y %||% "")
    variavel <- strsplit(exportacao_nome_seguro(variavel, ""), "_", fixed = TRUE)[[1]]
    if (!length(variavel) || !nzchar(variavel[[1]])) return(exportacao_nome_seguro(tipo))
    return(exportacao_nome_seguro(paste(tipo, variavel[[1]], sep = "_")))
  }
  if (!nzchar(tipo) || !startsWith(raiz, paste0(tipo, "-")))
    return(exportacao_nome_curto(raiz))
  variavel <- strsplit(substring(raiz, nchar(tipo) + 2L), "-", fixed = TRUE)[[1]][[1]]
  exportacao_nome_seguro(paste(tipo, variavel, sep = "_"))
}

comunicacao_manifesto <- function(estado, registro_execucoes,
                                  estados_dependencia = list(), secoes_globais = list()) {
  estado <- comunicacao_sincronizar(estado, registro_execucoes)
  execucoes <- lapply(estado$ordem, function(id) {
    execucao <- registro_execucoes[[id]]
    item <- estado$itens[[id]]
    list(
      id = id,
      analise_id = execucao$analise_id,
      tipo = execucao$tipo,
      titulo = execucao$titulo,
      base_id = execucao$base_id,
      base_objeto = execucao$base_objeto,
      base_tipo = execucao$base_tipo,
      parametros = execucao$parametros,
      codigo_r = execucao$codigo_r,
      incluir_word = isTRUE(item$incluir_word),
      saidas_word = item$saidas_selecionadas,
      saidas_disponiveis = execucao$saidas_disponiveis,
      estado_dependencia = estados_dependencia[[id]] %||% "Não verificada"
    )
  })
  names(execucoes) <- estado$ordem
  list(
    versao = 1L,
    total_execucoes = length(execucoes),
    total_word = sum(vapply(execucoes, `[[`, logical(1), "incluir_word")),
    secoes_globais = secoes_globais,
    execucoes = execucoes
  )
}
