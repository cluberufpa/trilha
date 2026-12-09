source(if (file.exists("modules/metodologia_experimental.R")) "modules/metodologia_experimental.R" else "inst/app/modules/metodologia_experimental.R", encoding = "UTF-8", local = TRUE)
# Textos canônicos da metodologia: os mesmos parágrafos alimentam tela e Word.
# Não ajusta modelos nem apresenta resultados antes da coleta.
metodologia_dic_conteudo <- function(especificacao, plano, unidade = "tanque", unidade_livre = "",
                                     relacao_ue = "ue", caminho_subunidade = "agregar",
                                     medidas_repetidas = "nao", ocasioes = "") {
  texto <- function(x, vazio = "") {
    if (is.null(x) || !length(x) || is.na(x[[1]]) || !nzchar(trimws(x[[1]]))) vazio else trimws(x[[1]])
  }
  juntar <- function(x) {
    if (length(x) < 2) return(paste(x, collapse = ""))
    paste0(paste(head(x, -1), collapse = ", "), " e ", tail(x, 1))
  }
  artigos <- c(tanque = "um tanque", peixe = "um peixe", individuo = "um indivíduo",
    local = "um local de coleta", baia = "uma baia", animal = "um animal", grupo = "um grupo de animais")
  unidade_nome <- if (identical(unidade, "outro")) paste0("uma unidade identificada como “", texto(unidade_livre, "a especificar"), "”") else texto(artigos[unidade], "uma unidade a especificar")
  subunidades <- identical(relacao_ue, "subunidade")
  hierarquico <- subunidades && identical(caminho_subunidade, "hierarquico")
  repetidas <- identical(medidas_repetidas, "sim")
  ocasioes_v <- trimws(unlist(strsplit(texto(ocasioes), ",", fixed = TRUE)))
  ocasioes_v <- ocasioes_v[nzchar(ocasioes_v)]
  o <- plano$observacoes
  if (isTRUE(o$ativa)) {
    subunidades <- o$k > 1; hierarquico <- o$k > 1
    repetidas <- o$t > 1; ocasioes_v <- if (repetidas) o$rotulos else character()
  }
  nomes <- vapply(seq_len(nrow(especificacao)), function(i) texto(especificacao$nome_extenso[i], especificacao$nome_reduzido[i]), character(1))
  continuas <- especificacao$tipo == "Quantitativa contínua"
  simples <- !hierarquico && !repetidas
  n_ue <- length(unique(plano$df$UE))
  tratamentos <- length(unique(plano$df$Tratamento))
  gl_residual <- n_ue - tratamentos
  estimavel <- tratamentos >= 2 && gl_residual > 0
  gaussiano <- any(continuas) && simples && estimavel
  tipo <- if (is.null(plano$design_type)) "DIC" else plano$design_type
  info <- experimental_tipo_info(tipo)
  modelo <- if (!identical(tipo, "DIC")) experimental_modelo_referencia(plano) else NULL
  if (!is.null(modelo)) gaussiano <- any(continuas) && simples && modelo$estimavel

  # Os nomes editados em Variáveis também compõem o relato exportado.
  plano_relato <- plano
  plano_relato$response_var <- nomes
  relato <- relatar_delineamento(plano_relato, tipo)
  registro <- if (hierarquico) {
    sprintf("Cada registro corresponde a %s como subunidade, vinculada à unidade experimental (UE). A UE é a unidade de replicação do tratamento.", unidade_nome)
  } else if (subunidades) {
    "As medições nas subunidades serão resumidas pela média de cada unidade experimental (UE), preservando a UE como réplica independente."
  } else {
    sprintf("A unidade experimental corresponde a %s, que recebe um tratamento e constitui uma réplica independente.", unidade_nome)
  }
  if (identical(tipo, "split_plot")) registro <- paste(
    "A ficha identifica bloco, parcela e subparcela. A parcela recebe o fator principal; a subparcela recebe o fator subdividido. Subparcelas da mesma parcela não são repetições independentes do fator principal.",
    if (subunidades) "As medições adicionais dentro da subparcela devem conservar esse vínculo na agregação ou no modelo hierárquico." else "")
  # No crossover, cada registro é uma avaliação da mesma unidade em outro período.
  if (identical(tipo, "DQL") && identical(plano$aplicacao, "reversivel")) registro <- sprintf("A ficha contém %d unidades acompanhadas em %d períodos. Cada linha identifica uma unidade em um período, sem acrescentar réplicas independentes. A ordem da coleta é período e depois unidade.", length(plano$levels_vec), length(plano$levels_vec))
  # Mantém as avaliações adicionais separadas dos períodos que definem o crossover.
  temporal <- if (identical(tipo, "DQL") && identical(plano$aplicacao, "reversivel")) "O modelo considera unidade, período e tratamento e a dependência entre avaliações da mesma unidade." else if (repetidas) {
    if (length(ocasioes_v)) sprintf("Estão previstas avaliações nas ocasiões %s, vinculadas à mesma UE.", juntar(ocasioes_v)) else "Estão previstas avaliações repetidas; as ocasiões ainda precisam ser definidas."
  } else "Está prevista uma ocasião de avaliação por unidade."
  if (isTRUE(o$ativa)) {
    registro <- paste(if (identical(tipo, "split_plot")) "A parcela recebe o fator principal e a subparcela recebe o fator subdividido. As parcelas são as réplicas do fator principal." else "A unidade experimental (UE) recebe o tratamento e permanece como unidade de replicação.",
      if (o$k > 1) sprintf("Serão medidos %d indivíduos ou amostras (%s) por UE. Serão usadas médias por UE ou um modelo misto com efeito aleatório de UE; essas %d observações não aumentam o número de repetições.", o$k, o$unidade, o$k) else "Será registrada uma observação por UE em cada avaliação.")
    temporal <- if (o$t > 1) sprintf("Cada UE será avaliada em %d momentos: %s. A análise de medidas repetidas deverá considerar a correlação entre avaliações da mesma UE.", o$t, paste(o$rotulos, collapse = ", ")) else "Está prevista uma ocasião de avaliação por unidade."
  }
  unidades_respostas <- vapply(seq_len(nrow(especificacao)), function(i) {
    u <- texto(especificacao$unidade[[i]])
    if (nzchar(u)) paste0(nomes[[i]], " (", u, ")") else ""
  }, character(1))
  unidades_respostas <- unidades_respostas[nzchar(unidades_respostas)]
  detalhes <- vapply(seq_len(nrow(especificacao)), function(i) {
    d <- texto(especificacao$descricao[[i]])
    faixa <- texto(especificacao$faixa_ou_niveis[[i]])
    if (nzchar(faixa)) d <- paste0(d, if (nzchar(d)) "; " else "", "faixa ou níveis previstos: ", faixa)
    if (nzchar(d)) paste0(nomes[[i]], ": ", d, if (grepl("[.!?]$", d)) "" else ".") else ""
  }, character(1))
  coleta <- c(paste(registro, temporal),
    if (length(unidades_respostas)) paste0("Unidades de medida: ", juntar(unidades_respostas), "."),
    detalhes[nzchar(detalhes)])

  orientacao_tipo <- function(tipo) switch(tipo,
    "Quantitativa discreta, de contagem" = "considerar Poisson, avaliando a dispersão; sobredispersão pode justificar binomial negativa. Registrar a exposição se o esforço de observação variar.",
    "Binária, de dois níveis" = "considerar um modelo binomial com ligação logit; em proporções agregadas, registrar sucessos e total de tentativas.",
    "Qualitativa nominal" = "comparar as frequências das categorias entre tratamentos com um procedimento compatível com a estrutura dos registros.",
    "Qualitativa ordinal" = "preservar a ordem das categorias e definir um modelo ordinal ou outro procedimento justificado.",
    "Data ou tempo" = "definir se o registro representa data, duração ou tempo até um evento antes de escolher a análise.",
    "Identificador" = "usar os códigos para vincular registros, sem tratá-los como resposta numérica.",
    "definir a análise de acordo com a escala da resposta."
  )
  analise <- character()
  if (any(continuas)) {
    analise <- if (gaussiano) {
      if (is.null(modelo)) sprintf("Para %s, prevê-se ANOVA de um fator, com os níveis de %s como efeitos fixos e a UE como unidade de análise.", juntar(nomes[continuas]), texto(plano$factor_name, "tratamento")) else paste0("Para ", juntar(nomes[continuas]), ", ", modelo$analise)
    } else if (!simples) {
      sprintf("Para %s, a comparação entre tratamentos deverá preservar a dependência dos registros da mesma UE.", juntar(nomes[continuas]))
    } else "O plano não permite a comparação usual por ANOVA: são necessários dois ou mais tratamentos e graus de liberdade residuais positivos."
  }
  if (hierarquico) analise <- c(analise, "O modelo deverá considerar o agrupamento das subunidades por UE; subunidades não aumentam o número de repetições independentes do tratamento.")
  if (repetidas) analise <- c(analise, "Considerar ocasião, possível interação com tratamento e correlação entre medições da mesma UE; a estrutura de covariância ainda será definida.")
  for (tipo in unique(especificacao$tipo[!continuas])) {
    analise <- c(analise, paste0(juntar(nomes[especificacao$tipo == tipo]), ": ", orientacao_tipo(tipo)))
  }
  conteudo <- list(relato = relato, coleta = coleta, gaussiano = gaussiano,
    equacao = "Yᵢⱼ = μ + τᵢ + εᵢⱼ",
    termos = "Yᵢⱼ: resposta da UE j no tratamento i; μ: média geral; τᵢ: efeito do tratamento; εᵢⱼ: erro aleatório.",
    estrutura = sprintf("%d tratamentos · %d UEs · %d graus de liberdade residuais (N − t).", tratamentos, n_ue, gl_residual),
    hipotese = "Hipótese global: igualdade das médias dos tratamentos; a alternativa é que pelo menos uma média difira.",
    pressupostos = "Erros independentes, normais, com média zero e variância comum σ². A independência decorre da condução do experimento; normalidade e homogeneidade serão avaliadas pelos resíduos.",
    analise = analise,
    definicoes = "Contrastes, nível de significância e controle da multiplicidade ainda devem ser definidos no plano de análise.",
    nota = "Texto do planejamento; adapte-o ao protocolo efetivamente realizado.",
    sigla = info$sigla, fonte = info$fonte,
    modelo_titulo = "Modelo de um fator · efeitos fixos")
  if (!is.null(modelo)) {
    for (campo in c("equacao", "termos", "estrutura", "hipotese", "pressupostos")) conteudo[[campo]] <- modelo[[campo]]
    conteudo$modelo_titulo <- paste("Modelo de referência ·", info$sigla)
  }
  conteudo
}

metodologia_dic_relato_ui <- function(conteudo) {
  tagList(
    h6("Relato do delineamento experimental"),
    div(class = "dic-met-texto-publicacao dic-met-relato", p(conteudo$relato)),
    h6("Mensuração prevista"),
    div(class = "dic-met-coleta", lapply(conteudo$coleta, p)),
    p(class = "dic-met-rodape", conteudo$nota)
  )
}

metodologia_dic_ui <- function(especificacao = NULL, plano = NULL, ..., conteudo = NULL) {
  if (is.null(conteudo)) conteudo <- metodologia_dic_conteudo(especificacao, plano, ...)
  tagList(
    div(class = "dic-met-modelo-grade",
      if (conteudo$gaussiano) div(class = "dic-met-modelo",
        h6(conteudo$modelo_titulo),
        div(class = "dic-met-equacao", role = "math", conteudo$equacao),
        p(conteudo$termos), p(class = "dic-met-gl", conteudo$estrutura)),
      div(class = "dic-met-modelo-texto",
        h6("Análise prevista"), lapply(conteudo$analise, p),
        if (conteudo$gaussiano) tagList(p(conteudo$hipotese), p(conteudo$pressupostos)),
        p(class = "dic-met-definicoes", conteudo$definicoes))
    ),
    p(class = "dic-met-rodape", "Modelo de planejamento; ajuste e resultados após a coleta. ",
      tags$a(href = conteudo$fonte, target = "_blank", rel = "noopener noreferrer", "Referência do delineamento."))
  )
}

# Exportação nativa em R: não depende de uma instalação externa do Quarto.
metodologia_dic_exportar_docx <- function(conteudo, arquivo, plano = NULL, ficha = NULL) {
  if (!is.null(conteudo$secoes)) return(metodologia_experimental_exportar_docx(conteudo, arquivo, incluir_modelo = TRUE, plano = plano, ficha = ficha))
  doc <- officer::read_docx()
  doc <- officer::body_add_fpar(doc, officer::fpar(
    officer::ftext(paste("Planejamento experimental —", conteudo$sigla),
      officer::fp_text(font.family = "Calibri", font.size = 18, bold = TRUE, color = "#0F3B5F"))))
  doc <- officer::body_add_par(doc, "Relato do delineamento", style = "heading 1")
  doc <- officer::body_add_par(doc, conteudo$relato)
  doc <- officer::body_add_par(doc, "Mensuração prevista", style = "heading 2")
  for (paragrafo in conteudo$coleta) doc <- officer::body_add_par(doc, paragrafo)
  doc <- officer::body_add_par(doc, "Modelo de referência", style = "heading 1")
  if (conteudo$gaussiano) {
    doc <- officer::body_add_fpar(doc, officer::fpar(
      officer::ftext(conteudo$equacao, officer::fp_text(font.family = "Cambria Math", font.size = 14)),
      fp_p = officer::fp_par(text.align = "center")))
    doc <- officer::body_add_par(doc, conteudo$termos)
    doc <- officer::body_add_par(doc, conteudo$estrutura)
  }
  for (paragrafo in conteudo$analise) doc <- officer::body_add_par(doc, paragrafo)
  if (conteudo$gaussiano) {
    doc <- officer::body_add_par(doc, conteudo$hipotese)
    doc <- officer::body_add_par(doc, conteudo$pressupostos)
  }
  doc <- officer::body_add_par(doc, conteudo$definicoes)
  doc <- officer::body_add_par(doc, conteudo$nota)
  gerado <- tempfile(fileext = ".docx")
  on.exit(unlink(gerado), add = TRUE)
  print(doc, target = gerado)
  if (!file.copy(gerado, arquivo, overwrite = TRUE)) stop("Não foi possível salvar o relatório Word.", call. = FALSE)
  invisible(arquivo)
}
