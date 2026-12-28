# Duas análises sem função na ClaRa: o gráfico de linhas e a exploração ("Conhecer as
# Variáveis" e vizinhas). O código delas é R comum (ggplot2 e as funções da tela), mas
# o projeto é o mesmo das outras: a mesma receita, o mesmo roteiro e o mesmo relatório.
# Os dois moldes só têm o que o montador usa (exportacao_varias.R): uma delas sozinha
# também sai por ele, como projeto de uma análise.

# ---- Gráfico de linhas ----------------------------------------------------------------
exportacao_linhas_parametros <- function(item) {
  p <- item$parametros
  grupo <- as.character(p$grupo %||% "none")
  list(x = as.character(p$x), y = as.character(p$y),
    grupo = if (nzchar(grupo) && !identical(grupo, "none")) grupo,
    pontos = isTRUE(p$mostrar_pontos), espessura = as.numeric(p$espessura_linha %||% 1),
    tema = if (is.element(p$tema, c("classic", "bw", "gray", "light"))) p$tema else "minimal",
    legenda = as.character(p$posicao_legenda %||% "right"),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    rotulo_x = exportacao_clara_rotulo(p$rotulo_x, p$x), rotulo_y = exportacao_clara_rotulo(p$rotulo_y, p$y))
}

exportacao_linhas_pontos <- function(item) {
  q <- exportacao_linhas_parametros(item)
  colunas <- vapply(c(q$x, q$y, q$grupo), exportacao_nome_clara, character(1), USE.NAMES = FALSE)
  c("resultado <- base |>", sprintf("  filter(%s)", paste0("!is.na(", colunas, ")", collapse = ", ")))
}

# As dez cores da tela, na mesma ordem.
exportacao_linhas_cores <- c("#0F3B5F", "#2E7D8F", "#62B6B7", "#E89B3C", "#E76F51",
                             "#8FBF9F", "#B5651D", "#9D8DF1", "#C44536", "#3D5A80")

exportacao_linhas_figura <- function(item, forma = c("script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_linhas_parametros(item)
  nome <- function(x) exportacao_nome_clara(x)
  aspas <- function(x) encodeString(x, quote = '"')
  relatorio <- identical(forma, "relatorio")
  espessura <- format(q$espessura, decimal.mark = ".")
  c(if (is.null(q$grupo)) sprintf("  ggplot(aes(x = %s, y = %s, group = 1)) +", nome(q$x), nome(q$y)) else c(
      sprintf("  ggplot(aes(x = %s, y = %s,", nome(q$x), nome(q$y)),
      sprintf("             colour = factor(%s), group = factor(%s))) +", nome(q$grupo), nome(q$grupo))),
    if (is.null(q$grupo)) sprintf('  geom_line(linewidth = %s, colour = "#0F3B5F") +', espessura) else
      sprintf("  geom_line(linewidth = %s) +", espessura),
    if (q$pontos) if (is.null(q$grupo)) '  geom_point(size = 2.4, colour = "#2E7D8F") +' else "  geom_point(size = 2.4) +",
    if (!is.null(q$grupo)) c(
      sprintf('  scale_colour_manual(values = c(%s,', paste(aspas(exportacao_linhas_cores[1:5]), collapse = ", ")),
      sprintf('                                 %s)) +', paste(aspas(exportacao_linhas_cores[6:10]), collapse = ", "))),
    sprintf("  theme_%s(base_size = 12%s) +", q$tema, if (relatorio) ', base_family = "serif"' else ""),
    if (!is.null(q$grupo)) sprintf("  theme(legend.position = %s) +", aspas(q$legenda)),
    # No Word, o título fica na legenda da figura.
    sprintf("  labs(title = %s, x = %s, y = %s%s)", if (relatorio || !nzchar(q$titulo)) "NULL" else aspas(q$titulo),
            aspas(q$rotulo_x), aspas(q$rotulo_y),
            if (is.null(q$grupo)) "" else paste0(", colour = ", aspas(q$grupo))))
}

exportacao_linhas_textos <- function(item) {
  q <- exportacao_linhas_parametros(item)
  colunas <- exportacao_clara_lista(c(q$rotulo_x, q$rotulo_y, q$grupo))
  c("textos <- list(",
    '  amostra = paste("A figura reúne", resultado |> nrow(), "das", base |> nrow(),',
    sprintf("                  %s),", encodeString(paste0("observações da base, as que têm ", colunas, " preenchidos."),
                                                  quote = '"')),
    sprintf("  legenda_figura = %s", encodeString(paste0(q$rotulo_y, " ao longo de ", q$rotulo_x,
      if (!is.null(q$grupo)) paste0(", com uma linha para cada categoria de ", q$grupo), "."), quote = '"')),
    ")")
}

exportacao_linhas_marcadores_script <- function(item) {
  q <- exportacao_linhas_parametros(item)
  list(TITULO_COMENTARIO = toupper(q$titulo),
    PERGUNTA_COMENTARIO = sprintf("como %s muda ao longo de %s?", q$rotulo_y, q$rotulo_x),
    CHAMADA_PONTOS = exportacao_linhas_pontos(item), FIGURA_PRINCIPAL = exportacao_linhas_figura(item),
    TEXTOS = exportacao_linhas_textos(item))
}

exportacao_linhas_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_linhas_parametros(item)
  c(exportacao_clara_secoes(manifesto, list(
    introducao = sprintf("Este estudo mostra como %s muda ao longo de %s.", q$rotulo_y, q$rotulo_x),
    metodos = c("*Sugestão de redação: complete a origem dos dados, o período, o local e o que cada ponto representa.*", "",
      "Os valores foram ligados por linhas, na ordem do eixo horizontal, sem resumo nem teste. A figura foi construída no R [@rcore2025], com o `ggplot2` [@wickham2016]."),
    discussao = "*Sugestão para desenvolver a discussão: descreva as subidas, as quedas e os pontos em que as linhas se separam, e compare-os com estudos do mesmo tema.*",
    conclusao = sprintf("A figura descreve o percurso de %s, sem testar diferenças.", q$rotulo_y))), list(
    TITULO_RELATORIO = "Título do trabalho (preencher)", SUBTITULO = "gráfico de linhas",
    TRECHO_PREPARO_QMD = manifesto$clara$qmd, CHAMADA_PONTOS = exportacao_linhas_pontos(item),
    FIGURA_PRINCIPAL = exportacao_linhas_figura(item, "relatorio"), TEXTOS = exportacao_linhas_textos(item)))
}

exportacao_linhas_marcadores_readme <- function(item, nome_projeto, import_info) list(
  TITULO = nome_projeto, LEITURA_FIGURA = c(
    "Cada linha liga as observações na ordem do eixo horizontal. Uma linha que sobe e",
    "desce num mesmo ponto do eixo indica várias observações ali: resuma-as antes, numa",
    "base derivada, para ver o percurso da média."))

# ---- Exploração ---------------------------------------------------------------------------
# A função explorar(), com o código que a tela rodou, vai num arquivo ao lado do roteiro.
exportacao_exploracao_funcao <- function(item) paste(c("explorar", item$sufixo_projeto), collapse = "_")

exportacao_exploracao_arquivo <- function(item) {
  codigo <- unlist(strsplit(trilha_codigo_descricao(item$parametros), "\n", fixed = TRUE), use.names = FALSE)
  nome <- exportacao_exploracao_funcao(item)
  stats::setNames(list(c(
    paste0("# ", as.character(item$titulo %||% "Exploração dos dados")),
    "#",
    "# A exploração da Trilha, em R comum: o mesmo código que a tela rodou, dentro de",
    "# uma função. Ela recebe a base e devolve uma lista com a narrativa, a tabela e,",
    "# conforme a pergunta, a figura. As escolhas da tela estão nas primeiras linhas.",
    paste(nome, "<- function(dados) {"),
    ifelse(nzchar(trimws(codigo)), paste0("  ", codigo), ""), "  resultado", "}")), paste0(nome, ".R"))
}

exportacao_exploracao_parametros <- function(item) {
  p <- item$parametros
  modo <- as.character(p$analise)
  saidas <- item$saidas_disponiveis %||% c("narrativa", "tabela", "grafico")
  variavel <- as.character(p$variavel %||% "a variável")
  de <- paste(c(variavel, if (is.element(modo, c("relacao", "correlacao", "dispersao", "marginais"))) p$outra), collapse = " e ")
  list(modo = modo, de = de, tem = function(x) is.element(x, saidas),
    # A tabela de valores atípicos tem uma linha por observação: fica no roteiro.
    tabela_no_word = is.element("tabela", saidas) && !is.element(modo, c("outliers", "estrutura")),
    pergunta = switch(modo, panorama = "que dados há nesta base?",
      relacao = sprintf("%s variam juntas?", de), normalidade = sprintf("%s segue uma distribuição normal?", de),
      outliers = sprintf("que valores de %s pedem conferência?", de),
      transformacoes = sprintf("alguma transformação ajuda a ler %s?", de),
      resumo_continuas = "como se distribuem as variáveis contínuas?", sprintf("como se distribui %s?", de)),
    legenda = switch(modo, panorama = "Um retrato de cada variável da base.",
      relacao = sprintf("Relação entre %s.", de), normalidade = sprintf("Quantis de %s contra os da distribuição normal.", de),
      outliers = sprintf("Valores de %s, com os que pedem conferência.", de),
      transformacoes = sprintf("Distribuição de %s em cada transformação.", de), sprintf("Distribuição de %s.", de)),
    legenda_tabela = switch(modo, panorama = "As variáveis da base, com o tipo e os valores ausentes.",
      sprintf("Resumo da exploração de %s.", de)))
}

exportacao_exploracao_marcadores_script <- function(item) {
  q <- exportacao_exploracao_parametros(item)
  list(TITULO_COMENTARIO = "Exploração", PERGUNTA_COMENTARIO = q$pergunta,
    FUNCAO = exportacao_exploracao_funcao(item), ARQUIVO_FUNCAO = names(exportacao_exploracao_arquivo(item)),
    TABELAS_SCRIPT = c("resultado$tabela", if (q$tem("console")) c("", "# A saída do R, como ele a escreve.",
      'cat(resultado$console, sep = "\\n")')),
    FIGURA_SCRIPT = if (q$tem("grafico")) c("grafico_principal <- resultado$grafico", "", "grafico_principal") else
      "# Esta exploração não tem figura.",
    SALVAR_SCRIPT = c("salvar_tabelas(exploracao = resultado$tabela,", '               pasta      = here("saida", "tabelas"))',
      if (q$tem("grafico")) c("", "salvar_figuras(exploracao = grafico_principal,",
        '               pasta      = here("saida", "figuras"),', "               largura    = 16,                 # em centímetros",
        "               altura     = 12)")))
}

exportacao_exploracao_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_exploracao_parametros(item)
  resultados <- c(
    if (q$tem("grafico")) c("A @fig-exploracao mostra os dados.", "", "```{r}", "#| label: fig-exploracao",
      sprintf("#| fig-cap: %s", encodeString(q$legenda, quote = '"')),
      if (identical(q$modo, "panorama")) c("#| fig-width: 10", "#| fig-height: 9"),
      # A legenda já diz o que a figura mostra; o título da tela não cabe na página.
      paste0("resultado$grafico", if (is.element(q$modo, c("retrato", "relacao"))) " + labs(title = NULL)"), "```", ""),
    if (q$tabela_no_word) c("A @tbl-exploracao traz os números.", "", "```{r}", "#| label: tbl-exploracao",
      sprintf("#| tbl-cap: %s", encodeString(q$legenda_tabela, quote = '"')),
      "resultado$tabela |>", "  head(30) |>",
      # As colunas de orientação da tela são longas demais para a página.
      if (is.element(q$modo, c("panorama", "transformacoes")))
        "  select(-any_of(c(\"Pistas para começar\", \"Condição\"))) |>",
      if (identical(q$modo, "transformacoes"))
        "  mutate(across(where(is.logical), \\(x) if_else(x, \"Sim\", \"Não\"))) |>",
      "  mutate(across(starts_with(\"p_valor\"), formatar_p),",
      "         across(where(is.numeric), \\(x) formatC(x, digits = 4, format = \"fg\", decimal.mark = \",\"))) |>",
      "  exibir_tabela()", "```"))
  c(exportacao_clara_secoes(manifesto, list(
    introducao = sprintf("Antes das análises, explorou-se a base: %s", q$pergunta),
    metodos = c("*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral e as unidades de medida.*", "",
      "Os dados foram explorados com tabelas e gráficos no R [@rcore2025], com o `ggplot2` [@wickham2016]. A exploração orienta as análises e não substitui o teste planejado."),
    discussao = "*Sugestão: a exploração raramente entra na discussão. Use-a para justificar as escolhas das análises e apague este item, se couber.*",
    conclusao = character())), list(
    TITULO_RELATORIO = "Título do trabalho (preencher)", SUBTITULO = "exploração dos dados",
    TRECHO_PREPARO_QMD = manifesto$clara$qmd, FUNCAO = exportacao_exploracao_funcao(item),
    ARQUIVO_FUNCAO = names(exportacao_exploracao_arquivo(item)), RESULTADOS = resultados))
}

exportacao_exploracao_marcadores_readme <- function(item, nome_projeto, import_info) list(
  TITULO = nome_projeto, LEITURA_FIGURA = c(
    "A exploração mostra como os dados são, antes de qualquer teste: valores isolados,",
    "assimetria, categorias raras e lacunas. Ela sugere caminhos, e a escolha da análise",
    sprintf("continua sendo da pergunta e do delineamento. O código está em `R/%s`.",
            names(exportacao_exploracao_arquivo(item)))))

# ---- O registro ----------------------------------------------------------------------------
exportacao_r_comum_molde <- function(tipo, pasta, script, qmd, readme, extras = NULL) c(
  molde_clara(tipo, pasta, marcadores_script = script, marcadores_qmd = qmd, marcadores_readme = readme,
    seleciona = function(manifesto) {
      item <- exportacao_clara_execucao_unica(manifesto)
      !is.null(item) && identical(as.character(item$tipo), tipo)
    }), list(so_montador = TRUE, extras = extras))
molde_projeto_registro$linhas_clara <- exportacao_r_comum_molde("grafico_linhas", "linhas_clara",
  exportacao_linhas_marcadores_script, exportacao_linhas_marcadores_qmd, exportacao_linhas_marcadores_readme)
molde_projeto_registro$exploracao_clara <- exportacao_r_comum_molde("descricao_exploratoria", "exploracao_clara",
  exportacao_exploracao_marcadores_script, exportacao_exploracao_marcadores_qmd,
  exportacao_exploracao_marcadores_readme, exportacao_exploracao_arquivo)
