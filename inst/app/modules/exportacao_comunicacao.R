# Exportação da Comunicação de Resultados — o Projeto R
# -----------------------------------------------------------------------------
# O manifesto editorial escolhe o que entra no relatório. O registro central de
# execuções, por sua vez, sempre é preservado integralmente no Projeto R.
#
# Desde a Fase D (set/2026) a Trilha não gera o Word: ela gera só o Projeto
# R, e o Word (e o caderno HTML) nascem no RStudio, quando o pesquisador clica
# em Render. O projeto exportado é o par do EAPACaderno:
#
#   R/analise.R              o código, comentado, em trechos "## ---- nome ----"
#   relatorios/relatorio.qmd o texto, com o código limpo copiado do script;
#                            a primeira linha de cada chunk diz "# fonte: ..."
#   R/funcoes.R              atualizar_codigo() e conferir_codigo(), que ligam
#                            os dois (template inst/app/templates/funcoes.R)
#
# O exportador gera o script, gera o relatório com as cascas dos chunks e
# chama o MESMO atualizar_codigo() que o pesquisador vai usar depois.

exportacao_nome_seguro <- function(x, padrao = "analise") {
  x <- trimws(as.character(x %||% ""))
  x <- iconv(x, from = "", to = "ASCII//TRANSLIT", sub = "")
  x <- tolower(gsub("[^A-Za-z0-9]+", "_", x))
  x <- gsub("^_+|_+$", "", x)
  if (!nzchar(x)) padrao else x
}

# Nome curto independente do título: no máximo duas palavras.
exportacao_nome_curto <- function(x, padrao = "analise") {
  nome <- exportacao_nome_seguro(x, padrao)
  palavras <- strsplit(nome, "_", fixed = TRUE)[[1]]
  nome <- paste(head(palavras[nzchar(palavras)], 2L), collapse = "_")
  # Nomes reservados do Windows não podem identificar pastas.
  if (toupper(nome) %in% c("CON", "PRN", "AUX", "NUL", paste0("COM", 1:9), paste0("LPT", 1:9)))
    nome <- paste0(nome, "_analise")
  nome
}

# O título informado para o projeto conserva todas as palavras.
# O helper curto continua servindo aos nomes legados de bases e às sugestões.
exportacao_nome_projeto <- function(x) {
  nome <- exportacao_nome_seguro(x)
  if (toupper(nome) %in% c("CON", "PRN", "AUX", "NUL", paste0("COM", 1:9), paste0("LPT", 1:9)))
    nome <- paste0(nome, "_analise")
  if (nchar(nome) > 80L) stop("Use um nome de projeto com até 80 caracteres após retirar os acentos.", call. = FALSE)
  nome
}

exportacao_origem_texto <- function(info = list()) {
  !identical(info$source, "package") &&
    tolower(tools::file_ext(info$file_name %||% "")) %in% c("csv", "txt", "tsv")
}

exportacao_sugerir_nome_projeto <- function(info = list()) {
  origem <- if (identical(info$source, "package")) info$package_dataset else {
    aba <- if (exportacao_origem_texto(info)) "" else as.character(info$excel_sheet %||% "")
    if (nzchar(aba) && !grepl("^[0-9]+$", aba)) sub("^[0-9]+[ ._-]*", "", aba)
    else tools::file_path_sans_ext(basename(info$file_name %||% "analise"))
  }
  exportacao_nome_curto(origem)
}

exportacao_dput_texto <- function(x) {
  paste(capture.output(dput(x)), collapse = "\n")
}

# Escreve uma lista de parâmetros como código R legível, um item por linha,
# com listas aninhadas recuadas. É o que aparece no chunk de apresentação do
# relatório: os parâmetros exatamente como foram escolhidos na tela.
exportacao_lista_r <- function(x, recuo = 0L) {
  espaco <- strrep(" ", recuo)
  if (!is.list(x) || is.data.frame(x) || !length(x)) {
    valor <- paste(capture.output(dput(x)), collapse = " ")
    return(gsub("\\s+", " ", valor))
  }
  nomes <- names(x) %||% rep("", length(x))
  itens <- vapply(seq_along(x), function(i) {
    valor <- exportacao_lista_r(x[[i]], recuo + 2L)
    if (nzchar(nomes[[i]])) {
      sprintf("%s  %s = %s", espaco, nomes[[i]], valor)
    } else {
      sprintf("%s  %s", espaco, valor)
    }
  }, character(1))
  paste0("list(\n", paste(itens, collapse = ",\n"), "\n", espaco, ")")
}

# Nome de objeto R a partir da raiz do chunk: `anova-profundidade-m` vira
# `anova_profundidade_m`. É o objeto que guarda o resultado de uma análise.
exportacao_nome_resultado <- function(raiz) {
  nome <- gsub("-", "_", raiz, fixed = TRUE)
  if (!grepl("^[A-Za-z]", nome)) nome <- paste0("resultado_", nome)
  nome
}

exportacao_validar_manifesto <- function(manifesto, exigir_word = FALSE) {
  mensagens <- character()
  if (!is.list(manifesto) || !length(manifesto$execucoes %||% list())) {
    mensagens <- c(mensagens, "Registre ao menos uma execução antes de exportar.")
  }
  execucoes <- manifesto$execucoes %||% list()
  # Uma rota ClaRa refaz a análise com a ClaRa, sem trilha_executar(): o
  # tipo não precisa estar entre os reconstruíveis do caminho antigo.
  rota_clara <- length(execucoes) > 0L && exportacao_tudo_em_clara(manifesto)
  sem_replay <- if (rota_clara) integer() else which(!vapply(execucoes, function(x)
    execucoes_tipo_reconstruivel(x$tipo), logical(1)))
  if (length(sem_replay)) {
    ids <- names(execucoes)
    if (is.null(ids)) ids <- rep("", length(execucoes))
    detalhes <- vapply(sem_replay, function(i) {
      id <- if (nzchar(ids[[i]])) ids[[i]] else paste0("item ", i)
      sprintf("%s (%s)", id, as.character(execucoes[[i]]$tipo %||% "sem tipo"))
    }, character(1))
    mensagens <- c(mensagens, sprintf(
      "Estas execuções não têm reconstrução no Projeto R: %s. Corrija o tipo ou retire a execução do registro antes de exportar.",
      paste(detalhes, collapse = ", ")
    ))
  }
  desatualizadas <- names(Filter(
    function(x) !identical(x$estado_dependencia, "Atualizada"), execucoes
  ))
  if (length(desatualizadas)) {
    mensagens <- c(
      mensagens,
      sprintf(
        "Atualize as execuções dependentes antes de exportar: %s.",
        paste(desatualizadas, collapse = ", ")
      )
    )
  }
  if (isTRUE(exigir_word)) {
    incluidas <- Filter(function(x) isTRUE(x$incluir_word), execucoes)
    if (!length(incluidas)) mensagens <- c(mensagens, "Selecione ao menos uma execução para o relatório.")
    sem_conteudo <- names(Filter(
      function(x) isTRUE(x$incluir_word) && !length(x$saidas_word), execucoes
    ))
    if (length(sem_conteudo)) {
      mensagens <- c(
        mensagens,
        sprintf("Escolha o conteúdo do relatório para: %s.", paste(sem_conteudo, collapse = ", "))
      )
    }
  }
  list(ok = !length(mensagens), mensagens = mensagens)
}

# ---- Trechos do script: instalar, pacotes, importar e tratar -----------------
# O Projeto R exportado segue o EAPACaderno, o projeto-modelo do ecossistema
# EAPA, em programação literária. Cada função abaixo devolve um TRECHO de
# R/analise.R: o marcador "## ---- nome ----", os comentários que explicam e o
# código. O relatório recebe só o código (atualizar_codigo() tira as linhas de
# comentário), num chunk cuja primeira linha diz de que trecho ele veio.
# O trecho `importar` lê a planilha e deixa `dados_brutos` na memória; o
# `tratar` aplica as operações estruturais e a trilha de tratamentos, confere
# contra a fotografia e deixa `dados_analise`.

exportacao_marcador <- function(nome) sprintf("## ---- %s ----", nome)

# Casca de um chunk do relatório: as opções e a linha "# fonte:". O corpo é
# preenchido depois, por atualizar_codigo(), a partir do script.
exportacao_casca_chunk <- function(label, fontes = label, opcoes = character()) {
  c(
    "```{r}",
    sprintf("#| label: %s", label),
    opcoes,
    sprintf("# fonte: %s", paste(fontes, collapse = ", ")),
    "```"
  )
}

exportacao_trecho_instalar <- function() {
  c(
    exportacao_marcador("instalar"),
    "# Instala só o que ainda falta. Rode uma única vez, ao preparar um computador",
    "# novo, antes do primeiro Render (o relatório precisa do here logo no início).",
    "# No relatório o chunk é eval: false, então nunca instala nada no Render.",
    "",
    "# Pacotes do CRAN usados na leitura, no preparo, nas análises e nas saídas.",
    "pacotes <- c(",
    "  \"here\", \"readxl\", \"readr\", \"writexl\", \"dplyr\", \"tidyr\", \"tibble\",",
    "  \"ggplot2\", \"GGally\", \"patchwork\", \"stringr\", \"purrr\", \"lubridate\", \"knitr\", \"rmarkdown\",",
    "  \"flextable\", \"car\", \"multcompView\", \"effectsize\", \"remotes\",",
    "  \"broom\", \"performance\"",
    ")",
    "",
    "faltando <- pacotes[!pacotes %in% rownames(installed.packages())]",
    "",
    "if (length(faltando)) {",
    "  install.packages(faltando, repos = \"https://cloud.r-project.org\")",
    "}",
    "",
    "# Os dois pacotes do ecossistema vêm do GitHub. As dependências acompanham.",
    "if (!\"EAPADados\" %in% rownames(installed.packages()) ||",
    "    packageVersion(\"EAPADados\") < package_version(\"0.1.10\")) {",
    "  remotes::install_github(\"astuciasnor/EAPADados\", upgrade = \"never\")",
    "}",
    "if (!\"trilha\" %in% rownames(installed.packages()) ||",
    "    packageVersion(\"trilha\") < package_version(\"0.1.18\")) {",
    "  remotes::install_github(\"cluberufpa/trilha\", upgrade = \"never\")",
    "}",
    "# Depois de instalar ou atualizar, reinicie o R antes de executar a análise.",
    ""
  )
}

exportacao_trecho_pacotes <- function() {
  c(
    exportacao_marcador("pacotes"),
    "# Carrega os pacotes e as funções de apoio.",
    "# Rode antes de qualquer etapa da análise.",
    "",
    "# here() monta os caminhos a partir da raiz do projeto (onde está o .Rproj),",
    "# permitindo que o mesmo arquivo funcione em computadores diferentes.",
    "library(here)",
    "source(here(\"R\", \"funcoes.R\"))",
    "",
    "# Leitura da planilha.",
    "library(readxl)",
    "library(dplyr)",
    "library(tidyr)",
    "library(lubridate)",
    "library(ggplot2)",
    "library(GGally)",
    "library(patchwork)",
    "library(car)",
    "library(multcompView)",
    "library(effectsize)",
    "library(EAPADados)",
    "",
    "# As funções de análise: as mesmas que a Trilha usou na tela, para o",
    "# resultado ser idêntico. ?trilha_anova mostra a ajuda de qualquer uma.",
    "if (!requireNamespace(\"trilha\", quietly = TRUE) ||",
    "    getNamespaceVersion(\"trilha\") < package_version(\"0.1.18\")) {",
    "  stop(\"Este projeto requer trilha >= 0.1.18. Atualize e reinicie o R: \",",
    "       \"remotes::install_github('cluberufpa/trilha')\", call. = FALSE)",
    "}",
    "library(trilha)",
    "",
    "# As receitas das bases estão nos trechos de preparo deste script."
  )
}

exportacao_nome_planilha <- function(import_info = list()) {
  origem <- if (identical(import_info$source, "package")) {
    import_info$package_dataset
  } else if (!exportacao_origem_texto(import_info) &&
             nzchar(as.character(import_info$excel_sheet %||% ""))) {
    sub("^[0-9]+[ ._-]*", "", as.character(import_info$excel_sheet))
  } else {
    tools::file_path_sans_ext(basename(import_info$file_name %||% ""))
  }
  paste0(exportacao_nome_seguro(origem, "dados_brutos"), ".xlsx")
}

exportacao_aba_planilha <- function(import_info = list()) {
  aba <- if (identical(import_info$source, "package")) {
    import_info$package_dataset
  } else if (exportacao_origem_texto(import_info)) {
    "dados"
  } else {
    import_info$excel_sheet
  }
  aba <- trimws(as.character(aba %||% ""))
  if (!nzchar(aba)) "dados" else substr(aba, 1, 31)
}

# De onde veio a planilha do projeto. Num conjunto de exemplo é o nome dele:
# nessa hora, file_name guarda só a planilha padrão da Trilha.
exportacao_arquivo_origem <- function(import_info, planilha) {
  origem <- if (identical(import_info$source, "package")) import_info$package_dataset else import_info$file_name
  basename(origem %||% import_info$package_dataset %||% planilha)
}

# Trecho `importar`: da planilha ao data.frame bruto, sem mexer em nada.
exportacao_trecho_importar <- function(import_info = list()) {
  planilha <- exportacao_nome_planilha(import_info)
  aba <- exportacao_aba_planilha(import_info)
  c(
    exportacao_marcador("importar"),
    "# Lê a planilha como ela veio, sem mexer em nada. Sai dados_brutos.",
    sprintf("# Entrada: dados/brutos/%s, com somente a aba utilizada.", planilha),
    sprintf("# Arquivo de origem: %s.", exportacao_arquivo_origem(import_info, planilha)),
    "",
    "# Se quiser rodar o projeto com outra planilha de mesma estrutura, troque",
    "# o caminho e a aba abaixo. A planilha é somente-leitura: nunca a edite.",
    sprintf("caminho_planilha <- here(\"dados\", \"brutos\", \"%s\")", planilha),
    sprintf("aba_planilha <- \"%s\"", aba),
    "",
    "dados_brutos <- as.data.frame(read_excel(caminho_planilha, sheet = aba_planilha))",
    "",
    "# Primeira olhada: quantas linhas e colunas vieram, e o tipo de cada coluna.",
    "# O QUE CONFERIR: números lidos como texto (chr) são o sinal de problema",
    "# mais comum, e vêm de vírgula decimal ou de um traço no lugar do vazio.",
    "str(dados_brutos)",
    ""
  )
}

# Passo 2: operações estruturais (Pivotar/Separar/Organizar).
#
# As promoções atuais guardam a sequência executável, sem repetir a importação.
# Registros antigos sem essa sequência ainda usam a base salva e conservam o
# código original comentado, com essa limitação explícita no projeto.
exportacao_bloco_estrutural <- function(base_externa = NULL, import_info = list()) {
  sequencia <- exportacao_organizacao_anova(base_externa)
  if (!exportacao_anova_usa_base_resolvida(base_externa) &&
      (length(sequencia) || length(import_info$preparo_importacao))) {
    return(c(
      "# Escolhas da importação e reestruturações, na ordem registrada na IDE.",
      exportacao_preparo_importacao(import_info),
      if (length(sequencia)) c("library(dplyr)", "library(tidyr)", sequencia),
      "base_resolvida <- dados", ""
    ))
  }
  codigo <- trimws(as.character(base_externa$codigo %||% ""))
  if (!nzchar(codigo)) {
    return(c(
      "# -----------------------------------------------------------------------",
      "# 2. Operações estruturais",
      "# -----------------------------------------------------------------------",
      "# Nenhuma mudança estrutural foi promovida: a base resolvida é a própria",
      "# planilha bruta.",
      "base_resolvida <- dados_brutos",
      ""
    ))
  }
  c(
    "# -----------------------------------------------------------------------",
    "# 2. Operações estruturais",
    "# -----------------------------------------------------------------------",
    "# Houve mudança estrutural promovida na Trilha (Pivotar/Separar ou",
    "# Criar e Editar Variáveis e Níveis). Para o projeto reproduzir exatamente a base que você",
    "# viu na tela, o script carrega a fotografia materializada na exportação.",
    "base_resolvida <- as.data.frame(readRDS(here(\"dados\", \"processados\", \"base_resolvida.rds\")))",
    "",
    "# Código registrado da operação estrutural, para estudo. Ele parte da",
    "# planilha; se houver mais de um bloco, execute um de cada vez.",
    paste0("# > ", strsplit(codigo, "\n", fixed = TRUE)[[1]]),
    ""
  )
}

# Passo 3: a trilha de tratamentos compartilhados.
exportacao_bloco_trilha <- function(pipeline, reg = tratamentos) {
  linhas <- c(
    "# -----------------------------------------------------------------------",
    "# 3. Trilha de tratamentos compartilhados",
    "# -----------------------------------------------------------------------",
    "# A ordem abaixo é a ordem lógica registrada na Trilha de Preparo.",
    "dados <- base_resolvida",
    ""
  )
  ativas <- Filter(function(et) isTRUE(et$ativa), pipeline %||% list())
  if (!length(ativas)) {
    linhas <- c(linhas, "# Nenhum tratamento compartilhado foi registrado.", "")
  }
  for (i in seq_along(ativas)) {
    etapa <- ativas[[i]]
    tratamento <- reg[[etapa$tipo]]
    if (is.null(tratamento)) stop("Há um tratamento sem gerador de código na trilha.", call. = FALSE)
    linhas <- c(
      linhas,
      sprintf("# Etapa %d: %s", i, tratamento$rotulo(etapa$params)),
      gsub("trat_moda(", "trilha::trilha_moda(", tratamento$codigo(etapa$params), fixed = TRUE),
      ""
    )
  }
  c(linhas, "dados_analise <- dados", "")
}

# Trecho `tratar`: da planilha bruta à Base Compartilhada (`dados_analise`).
exportacao_trecho_tratar <- function(pipeline, base_externa = NULL,
                                     reg = tratamentos, import_info = list()) {
  c(
    exportacao_marcador("tratar"),
    "# Transforma a planilha na Base Compartilhada, exatamente como aconteceu na",
    "# Trilha: primeiro as operações estruturais, depois a Trilha de Preparo, na",
    "# ordem lógica registrada. Sai dados_analise, conferido contra a fotografia da IDE.",
    "",
    exportacao_encadear_preparo(c(
      exportacao_bloco_estrutural(base_externa, import_info),
      exportacao_bloco_trilha(pipeline, reg)), saida = "dados_analise"),
    "# -----------------------------------------------------------------------",
    "# 4. Conferência",
    "# -----------------------------------------------------------------------",
    "# A Trilha também exportou uma fotografia de `dados_analise`. A função",
    "# abaixo compara a base reconstruída com ela e avisa se algo divergir.",
    "# O QUE CONFERIR: a mensagem deve dizer que a base é idêntica à fotografia.",
    "trilha_conferir_base(",
    "  dados_analise,",
    "  here(\"dados\", \"processados\", \"base_compartilhada.rds\"),",
    "  rotulo = \"Base Compartilhada\"",
    ")",
    ""
  )
}

# Nome legível de cada tipo de análise (para textos e rótulos).
exportacao_tipo_legivel <- function(tipo) {
  legiveis <- c(
    anova_um_fator = "anova_um_fator",
    anova_mista_subamostras = "anova_mista_com_subamostras",
    anova_medidas_repetidas = "anova_medidas_repetidas",
    parcelas_subdivididas = "parcelas_subdivididas",
    friedman = "friedman_grupos_pareados",
    anova_dois_fatores = "anova_dois_fatores",
    ancova = "ancova",
    qui_quadrado_variancia = "qui_quadrado_para_variancia",
    teste_f_variancias = "teste_f_duas_variancias",
    grafico_linhas = "grafico_de_linhas",
    regressao_linear = "regressao_linear",
    regressao_multipla = "regressao_multipla",
    superficie = "superficie_de_resposta",
    doses = "resposta_as_doses",
    regressao_logistica = "regressao_logistica",
    correlacao = "correlacao",
    curva = "curva",
    regressao_poisson = "regressao_poisson",
    regressao_binomial_negativa = "regressao_binomial_negativa",
    teste_t_one_val = "teste_t_uma_amostra",
    teste_t_two_ind = "teste_t_duas_amostras",
    teste_t_paired = "teste_t_pareado",
    estatistica_descritiva = "estatistica_descritiva",
    qui_quadrado = "qui_quadrado",
    proporcao_uma = "uma_proporcao",
    proporcao_duas = "duas_proporcoes",
    qui_quadrado_aderencia = "qui_quadrado_aderencia",
    mcnemar = "mcnemar_pares_binarios",
    pca = "pca",
    hca = "agrupamentos",
    kmeans = "agrupamentos_kmeans",
    escalonamento = "pcoa_nmds",
    permanova = "permanova"
  )
  chave <- as.character(tipo %||% "")
  if (chave %in% names(legiveis)) return(unname(legiveis[[chave]]))
  exportacao_nome_seguro(chave, "analise")
}

#' Frase curta com a pergunta que a análise responde
#'
#' Abre a seção de cada análise no relatório, para o leitor saber, na primeira
#' linha, o que está prestes a ler.
exportacao_pergunta <- function(execucao) {
  p <- execucao$parametros %||% list()
  switch(
    as.character(execucao$tipo %||% ""),
    anova_dois_fatores = switch(as.character(p$delineamento %||% "fatorial"),
      dbc = sprintf("'%s' difere entre os tratamentos de '%s', descontada a variação entre os blocos de '%s'?",
                    p$resposta, p$fator_a, p$bloco %||% p$fator_b),
      dql = sprintf("'%s' difere entre os tratamentos de '%s', descontadas as linhas de '%s' e as colunas de '%s'?",
                    p$resposta, p$fator_a, p$linha, p$coluna),
      fatorial_dbc = sprintf("'%s' varia conforme '%s' e '%s', descontados os blocos de '%s'?",
                             p$resposta, p$fator_a, p$fator_b, p$bloco),
      sprintf("'%s' varia conforme '%s' e '%s'?",
              p$resposta, p$fator_a, p$fator_b)),
    parcelas_subdivididas = sprintf(
      "o efeito de '%s', aplicado à parcela, sobre '%s' depende de '%s', aplicado à subparcela?",
      p$fator_a, p$resposta, p$fator_b),
    anova_um_fator = sprintf("a média de '%s' difere entre os grupos de '%s'?",
                             p$resposta, p$fator),
    ancova = sprintf("com '%s' no mesmo valor, a média de '%s' difere entre os grupos de '%s'?",
                     p$covariavel, p$resposta, p$fator),
    anova_mista_subamostras = sprintf(
      "a média de '%s' difere entre os grupos de '%s', respeitando '%s' como unidade?",
      p$resposta, p$fator, p$unidade
    ),
    anova_medidas_repetidas = sprintf("a média de '%s' muda entre as ocasiões de '%s' na mesma unidade?",
                                      p$resposta, p$momento),
    friedman = sprintf("'%s' difere entre as condições de '%s' nos mesmos blocos de '%s'?",
                       p$resposta, p$condicao, p$bloco),
    grafico_linhas = sprintf("como '%s' se comporta ao longo de '%s'?", p$y, p$x),
    regressao_linear = sprintf("'%s' varia em função de '%s'?", p$resposta, p$preditor),
    regressao_multipla = sprintf("como '%s' varia com %s, considerados juntos?", p$resposta,
                                 paste0("'", unlist(p$preditores), "'", collapse = ", ")),
    superficie = sprintf("que combinação de %s acompanha a maior, ou a menor, resposta em '%s'?",
                         paste0("'", unlist(p$preditores), "'", collapse = " e "), p$resposta),
    doses = sprintf("como '%s' muda com as doses de '%s'?", p$resposta, p$doses),
    regressao_logistica = sprintf("o que prevê a ocorrência de '%s'?", p$resposta),
    correlacao = sprintf("'%s' e '%s' variam juntas?", p$variavel_1, p$variavel_2),
    curva = sprintf("que curva descreve '%s' em função de '%s'?", p$resposta, p$preditor),
    regressao_poisson = sprintf("como a contagem de '%s' varia com %s?", p$resposta,
                                paste0("'", exportacao_contagem_colunas(p)$preditores, "'", collapse = " e ")),
    regressao_binomial_negativa = sprintf("como a contagem de '%s' varia com %s?", p$resposta,
                                          paste0("'", exportacao_contagem_colunas(p)$preditores, "'", collapse = " e ")),
    teste_t_two_ind = sprintf("a média de '%s' difere entre os dois grupos de '%s'?",
                              p$resposta, p$grupo),
    teste_t_one_val = sprintf("a média de '%s' difere do valor de referência?", p$variavel),
    teste_t_paired = sprintf("houve mudança entre '%s' e '%s'?", p$variavel_1, p$variavel_2),
    qui_quadrado_variancia = sprintf("o desvio padrão de '%s' difere da referência definida?", p$variavel),
    teste_f_variancias = sprintf("a variância de '%s' difere entre os grupos de '%s'?", p$resposta, p$grupo),
    estatistica_descritiva = "como se distribuem as variáveis escolhidas?",
    pca = "que observações se parecem, e que variáveis as separam?",
    escalonamento = "que observações se parecem, pela distância escolhida?",
    permanova = sprintf("os grupos de '%s' diferem quando se olham todas as variáveis juntas?", p$grupo),
    hca = , kmeans = "que observações se parecem a ponto de formar grupos?",
    qui_quadrado = sprintf("'%s' e '%s' são independentes?", p$var_row, p$var_col),
    proporcao_uma = sprintf("a proporção de '%s' difere da referência definida?", p$sucesso),
    proporcao_duas = sprintf("a proporção de '%s' difere entre os grupos de '%s'?", p$sucesso, p$grupo),
    qui_quadrado_aderencia = sprintf("as contagens de '%s' seguem as proporções esperadas?", p$variavel),
    mcnemar = sprintf("a resposta binária muda entre '%s' e '%s' nos mesmos pares?", p$variavel_1, p$variavel_2),
    execucao$titulo %||% "ver o título acima"
  )
}

exportacao_yaml_texto <- function(x) {
  encodeString(as.character(x %||% ""), quote = '"')
}

# Identificação preenchida em Comunicação de Resultados, comum aos modelos.
exportacao_identificacao_documento <- function(globais = list(), titulo_padrao,
                                                subtitulo_padrao = "") {
  titulo <- trimws(as.character(globais$titulo %||% ""))
  if (!nzchar(titulo)) titulo <- titulo_padrao
  subtitulo <- trimws(as.character(globais$subtitulo %||% subtitulo_padrao))
  autores <- unlist(strsplit(as.character(globais$autores %||% ""), "\r\n|\r|\n"))
  autores <- trimws(autores[nzchar(trimws(autores))])
  author_yaml <- if (length(autores)) c(
    "author:",
    unlist(lapply(autores, function(nome) c(
      paste0("  - name: ", exportacao_yaml_texto(nome)),
      '    affiliation: ""'
    )), use.names = FALSE)
  ) else "author: []"
  list(titulo = titulo, subtitulo = subtitulo, autores_yaml = author_yaml)
}

# Código de estudo da ANOVA de experimentos (tipo "anova_dois_fatores"): o
# que o aluno escreveria no RStudio para cada delineamento. As colunas da
# planilha ganham nomes curtos de papel (resposta, tratamento, bloco...), para
# a fórmula do modelo se ler como a do livro.
exportacao_codigo_anova_experimento <- function(p, texto_r, numero_r) {
  delineamento <- as.character(p$delineamento %||% "fatorial")
  fatorial <- delineamento %in% c("fatorial", "fatorial_dbc")
  bloco <- p$bloco %||% p$fator_b
  papeis <- switch(delineamento,
    fatorial = c(fator_a = p$fator_a, fator_b = p$fator_b),
    fatorial_dbc = c(bloco = p$bloco, fator_a = p$fator_a, fator_b = p$fator_b),
    dbc = c(bloco = bloco, tratamento = p$fator_a),
    dql = c(linha = p$linha, coluna = p$coluna, tratamento = p$fator_a)
  )
  formula <- switch(delineamento,
    fatorial = "resposta ~ fator_a * fator_b",
    fatorial_dbc = "resposta ~ bloco + fator_a * fator_b",
    dbc = "resposta ~ bloco + tratamento",
    dql = "resposta ~ linha + coluna + tratamento"
  )
  explicacao <- switch(delineamento,
    fatorial = "#    Fatorial: os dois fatores e a interação entre eles.",
    fatorial_dbc = "#    Fatorial em blocos: o bloco desconta a variação do local; depois, A, B e A × B.",
    dbc = "#    DBC: o bloco desconta a variação do local; sem interação (aditividade).",
    dql = "#    DQL: linha e coluna descontam duas fontes de variação; sem interação."
  )
  c(
    "# 1. Declarar as colunas da planilha e o nível de confiança.",
    sprintf("variavel_resposta <- %s", texto_r(p$resposta)),
    vapply(names(papeis), function(papel)
      sprintf("variavel_%s <- %s", papel, texto_r(papeis[[papel]])), character(1),
      USE.NAMES = FALSE),
    sprintf("nivel_confianca <- %s", numero_r(p$nivel_confianca %||% 0.95)),
    "",
    "# 2. Manter casos completos e dar a cada coluna o nome do seu papel.",
    sprintf("colunas_anova <- c(variavel_resposta, %s)",
            paste0("variavel_", names(papeis), collapse = ", ")),
    "dados_anova <- dados[stats::complete.cases(dados[colunas_anova]), colunas_anova, drop = FALSE]",
    sprintf("names(dados_anova) <- %s", texto_r(c("resposta", names(papeis)))),
    vapply(names(papeis), function(papel)
      sprintf("dados_anova$%s <- droplevels(as.factor(dados_anova$%s))", papel, papel),
      character(1), USE.NAMES = FALSE),
    switch(delineamento,
      fatorial = "table(dados_anova$fator_a, dados_anova$fator_b)  # repetições por célula",
      fatorial_dbc = "table(dados_anova$fator_a, dados_anova$fator_b)  # uma parcela por bloco em cada célula",
      dbc = "table(dados_anova$tratamento, dados_anova$bloco)  # uma parcela por célula",
      dql = "table(dados_anova$linha, dados_anova$coluna)  # uma parcela por célula do quadrado"),
    "",
    "# 3. Ajustar o modelo do delineamento.",
    explicacao,
    sprintf("modelo_anova <- stats::aov(%s, data = dados_anova)", formula),
    "",
    "# 4. Tabela da ANOVA com somas de quadrados do Tipo II: não dependem da",
    "#    ordem dos fatores quando faltam parcelas; com dados completos, dão o",
    "#    mesmo que summary(modelo_anova).",
    "tabela_anova <- car::Anova(modelo_anova, type = 2)",
    "",
    "# 5. Coeficiente de variação: raiz do QM do resíduo sobre a média geral.",
    "qm_residuo <- tabela_anova['Residuals', 'Sum Sq'] / tabela_anova['Residuals', 'Df']",
    "cv_percentual <- 100 * sqrt(qm_residuo) / mean(dados_anova$resposta)",
    "",
    if (fatorial) c(
      "# 6. A interação decide como comparar as médias (Tukey pelo emmeans).",
      "#    Com interação, compara-se um fator dentro de cada nível do outro",
      "#    (desdobramento); sem ela, cada fator pela média sobre o outro.",
      "p_interacao <- tabela_anova['fator_a:fator_b', 'Pr(>F)']",
      "if (p_interacao < 1 - nivel_confianca) {",
      "  medias_a <- emmeans::emmeans(modelo_anova, ~ fator_a | fator_b, level = nivel_confianca)",
      "  medias_b <- emmeans::emmeans(modelo_anova, ~ fator_b | fator_a, level = nivel_confianca)",
      "} else {",
      "  # O emmeans avisa 'involvement in interactions' porque o modelo tem a",
      "  # interação; como ela não foi significativa, a média sobre o outro fator vale.",
      "  medias_a <- emmeans::emmeans(modelo_anova, ~ fator_a, level = nivel_confianca)",
      "  medias_b <- emmeans::emmeans(modelo_anova, ~ fator_b, level = nivel_confianca)",
      "}",
      "tukey_a <- pairs(medias_a, adjust = 'tukey')",
      "tukey_b <- pairs(medias_b, adjust = 'tukey')"
    ) else c(
      "# 6. Médias dos tratamentos, já descontados os efeitos de controle, e",
      "#    Tukey entre elas (emmeans).",
      "medias_tratamentos <- emmeans::emmeans(modelo_anova, ~ tratamento, level = nivel_confianca)",
      "tukey_tratamentos <- pairs(medias_tratamentos, adjust = 'tukey')"
    ),
    "",
    "# 7. Pressupostos: normalidade dos resíduos e variâncias iguais.",
    "teste_shapiro <- stats::shapiro.test(stats::residuals(modelo_anova))",
    switch(delineamento,
      fatorial = "teste_levene <- car::leveneTest(dados_anova$resposta, interaction(dados_anova$fator_a, dados_anova$fator_b), center = stats::median)",
      fatorial_dbc = "teste_levene <- car::leveneTest(stats::residuals(modelo_anova), interaction(dados_anova$fator_a, dados_anova$fator_b), center = stats::median)",
      "teste_levene <- car::leveneTest(stats::residuals(modelo_anova), dados_anova$tratamento, center = stats::median)"),
    if (!fatorial) c(
      "#    Aditividade de Tukey (1 g.l.): o efeito do tratamento é o mesmo em",
      "#    todo o experimento? Um p pequeno pede cautela com o modelo aditivo.",
      "dados_anova$ajustado2 <- stats::fitted(modelo_anova)^2",
      "teste_aditividade <- stats::anova(",
      sprintf("  stats::lm(%s, data = dados_anova),", formula),
      sprintf("  stats::lm(%s + ajustado2, data = dados_anova)", formula),
      ")"
    ),
    "",
    "tabela_anova",
    "cv_percentual",
    if (fatorial) c("medias_a", "medias_b", "tukey_a", "tukey_b") else
      c("medias_tratamentos", "tukey_tratamentos"),
    "teste_shapiro",
    "teste_levene",
    if (!fatorial) "teste_aditividade"
  )
}

exportacao_codigo_estudo <- function(execucao, incluir_carregamento = TRUE,
                                     incluir_cabecalho = TRUE) {
  p <- execucao$parametros %||% list()
  texto_r <- function(x) exportacao_dput_texto(as.character(x))
  numero_r <- function(x) exportacao_dput_texto(as.numeric(x))
  vetor_r <- function(x) exportacao_dput_texto(as.character(x %||% character()))
  # As contagens de cada categoria: as digitadas na tela, as de uma coluna da
  # base ou uma observação por linha.
  contagens_r <- function(p) {
    if (!is.null(p$contagens)) {
      sprintf("contagens <- %s", exportacao_referencia_r(p$contagens))
    } else if (exportacao_clara_escrito(p$frequencia)) {
      sprintf("contagens <- tapply(dados[[%s]], dados[[%s]], sum, na.rm = TRUE)",
              texto_r(p$frequencia), texto_r(p$variavel))
    } else sprintf("contagens <- table(dados[[%s]])", texto_r(p$variavel))
  }
  # A tabela 2 x 2 das duas proporções e do McNemar, das mesmas três fontes.
  tabela_2x2_r <- function(p, linhas, colunas) {
    digitada <- p$tabela_digitada
    if (!is.null(digitada)) {
      m <- stats::xtabs(digitada[[p$frequencia]] ~ digitada[[linhas]] + digitada[[colunas]])
      nomes <- function(x) paste0("c(", paste(vapply(x, texto_r, ""), collapse = ", "), ")")
      return(c(sprintf("tabela <- matrix(c(%s), nrow = 2, byrow = TRUE,", paste(t(m), collapse = ", ")),
               sprintf("                 dimnames = list(%s, %s))", nomes(rownames(m)), nomes(colnames(m)))))
    }
    if (exportacao_clara_escrito(p$frequencia))
      return(sprintf("tabela <- xtabs(dados[[%s]] ~ dados[[%s]] + dados[[%s]], drop.unused.levels = TRUE)",
                     texto_r(p$frequencia), texto_r(linhas), texto_r(colunas)))
    sprintf("tabela <- table(droplevels(dados[c(%s, %s)]))", texto_r(linhas), texto_r(colunas))
  }
  alternativa_r <- function(p) c(bilateral = "two.sided", maior = "greater", menor = "less")[[p$hipotese %||% "bilateral"]]
  # A matriz de distâncias, das mesmas escolhas que a ClaRa escreve.
  distancias_r <- function(p) switch(as.character(p$distancia %||% "euclidiana"),
    jaccard = c(
      "# Jaccard: só a presença ou a ausência de cada variável conta.",
      "distancias <- vegan::vegdist(completos, method = \"jaccard\", binary = TRUE)"),
    bray_curtis = c(
      if (identical(as.character(p$transformar), "raiz"))
        "matriz <- sqrt(completos)  # os valores muito altos pesam menos" else "matriz <- completos",
      "distancias <- vegan::vegdist(matriz, method = \"bray\")"),
    c(if (isTRUE(p$padronizar)) "matriz <- scale(completos)  # o mesmo peso para todas" else
        "matriz <- as.matrix(completos)  # cada variável na sua unidade",
      sprintf("distancias <- stats::dist(matriz, method = %s)",
              texto_r(if (identical(as.character(p$distancia), "manhattan")) "manhattan" else "euclidean"))))
  # Este bloco só aparece quando o código de estudo é lido isolado (fora do
  # relatório). No relatório a base já está montada pelos chunks anteriores, e
  # `incluir_carregamento` é FALSE — nada de instrução duplicada.
  carregar <- if (identical(execucao$base_tipo, "derivada")) {
    c(
      "# Antes de rodar este bloco, construa a base desta análise: rode, em",
      "# R/analise.R, os trechos `pacotes`, `importar`, `tratar` e depois o",
      sprintf("# trecho '%s-base', que deixa '%s' na memória.",
              exportacao_raiz_chunk(execucao), execucao$base_objeto),
      sprintf("dados <- %s", execucao$base_objeto)
    )
  } else if (identical(execucao$base_tipo, "compartilhada") ||
             identical(execucao$base_id, "dados_analise")) {
    c(
      "# Antes de rodar este bloco, rode os trechos `pacotes`, `importar` e",
      "# `tratar` de R/analise.R: eles deixam `dados_analise` na memória.",
      "dados <- dados_analise"
    )
  } else {
    "# A tabela desta execução está preservada nos parâmetros registrados."
  }

  # Poisson e Binomial Negativa compartilham a preparação; só muda o motor do ajuste.
  codigo_contagem <- function(familia) {
    k <- exportacao_contagem_colunas(p)
    preditores <- vetor_r(k$preditores)
    colunas <- vetor_r(c(k$resposta, k$preditores, k$offset))
    offset <- if (!is.null(k$offset)) c(
      "# O esforço entra pelo logaritmo, com o coeficiente fixo em 1 (offset).",
      sprintf("dados_modelo$.trilha_offset_log <- log(dados_modelo[[%s]])", texto_r(k$offset))
    ) else character()
    termos <- if (!is.null(k$offset)) {
      sprintf("c(%s, %s)", preditores, texto_r("offset(.trilha_offset_log)"))
    } else {
      preditores
    }
    ajuste <- if (identical(familia, "poisson")) {
      "modelo <- stats::glm(formula_modelo, data = dados_modelo, family = stats::poisson())"
    } else {
      "modelo <- MASS::glm.nb(formula_modelo, data = dados_modelo)"
    }
    c(
      sprintf("variaveis_modelo <- %s", colunas),
      "dados_modelo <- dados[stats::complete.cases(dados[variaveis_modelo]), variaveis_modelo, drop = FALSE]",
      offset,
      sprintf("formula_modelo <- stats::reformulate(%s, response = %s)", termos, texto_r(p$resposta)),
      ajuste,
      "dispersao_pearson <- sum(stats::residuals(modelo, type = 'pearson')^2) / stats::df.residual(modelo)",
      "summary(modelo)"
    )
  }

  codigo <- switch(
    execucao$tipo,
    descricao_exploratoria = trilha_codigo_descricao(p),
    regressao_linear = c(
      sprintf(
        "formula_modelo <- stats::reformulate(%s, response = %s)",
        texto_r(p$preditor), texto_r(p$resposta)
      ),
      "modelo <- stats::lm(formula_modelo, data = dados)",
      "summary(modelo)"
    ),
    regressao_multipla = c(
      sprintf("variaveis_modelo <- %s", vetor_r(c(p$resposta, unlist(p$preditores)))),
      "# Só as linhas com a resposta e todos os preditores.",
      "dados_modelo <- stats::na.omit(as.data.frame(dados)[variaveis_modelo])",
      if (length(p$referencia)) c(
        "# A categoria de referência: as outras são comparadas com ela.",
        sprintf("dados_modelo[[%s]] <- stats::relevel(factor(dados_modelo[[%s]], ordered = FALSE), ref = %s)",
                vapply(names(p$referencia), texto_r, ""), vapply(names(p$referencia), texto_r, ""),
                vapply(unlist(p$referencia), texto_r, ""))),
      sprintf("modelo <- stats::lm(stats::reformulate(%s, response = %s), data = dados_modelo)",
              vetor_r(unlist(p$preditores)), texto_r(p$resposta)),
      "summary(modelo)",
      "stats::drop1(modelo, test = \"F\")  # cada preditor, com os outros no modelo",
      "car::vif(modelo)                   # os preditores repetem a mesma informação?"
    ),
    doses = local({
      preenchida <- function(x) length(x) > 0L && nzchar(as.character(x)[[1]])
      blocos <- preenchida(p$blocos); unidade <- preenchida(p$unidade)
      grau <- as.integer(p$grau_usado %||% 1L)
      controle <- if (blocos) "bloco + " else ""
      c(
        sprintf("variaveis_modelo <- %s", vetor_r(c(p$resposta, p$doses, if (blocos) p$blocos, if (unidade) p$unidade))),
        "dados_modelo <- stats::na.omit(as.data.frame(dados)[variaveis_modelo])",
        sprintf("names(dados_modelo) <- %s", vetor_r(c("resposta", "dose", if (blocos) "bloco", if (unidade) "unidade"))),
        if (blocos) "dados_modelo$bloco <- factor(dados_modelo$bloco)",
        if (unidade) c(
          "# A dose foi dada à unidade: entra a média das subamostras de cada uma.",
          sprintf("dados_modelo <- stats::aggregate(resposta ~ dose + %sunidade, data = dados_modelo, FUN = mean)", controle)),
        "# A ANOVA, com as doses como fator: o erro vem das repetições.",
        sprintf("modelo_anova <- stats::aov(resposta ~ %sfactor(dose), data = dados_modelo)", controle),
        "summary(modelo_anova)",
        "# O efeito das doses dividido: linear, quadrático, cúbico e o resto. Cada termo",
        "# entra depois dos anteriores, e todos são testados com o erro da ANOVA.",
        "maior_grau <- min(3, length(unique(dados_modelo$dose)) - 1)",
        "termos <- stats::poly(dados_modelo$dose, maior_grau)",
        sprintf("partes <- c(%ssprintf(\"termos[, %%d]\", seq_len(maior_grau)), \"factor(dose)\")",
                if (blocos) "\"bloco\", " else ""),
        "stats::anova(stats::lm(stats::reformulate(partes, \"resposta\"), data = dados_modelo))",
        sprintf("# A curva de grau %d, na unidade das doses.", grau),
        sprintf("modelo <- stats::lm(resposta ~ %s%s, data = dados_modelo)", controle,
                if (grau == 0L) "1" else paste(c("dose", "I(dose^2)", "I(dose^3)")[seq_len(grau)], collapse = " + ")),
        "stats::coef(modelo)",
        if (grau == 2L) c(
          "# A dose em que a parábola vira. Só se relata com o termo quadrático",
          "# significativo e dentro da faixa testada.",
          "-stats::coef(modelo)[['dose']] / (2 * stats::coef(modelo)[['I(dose^2)']])")
      )
    }),
    superficie = local({
      nome <- function(x) if (identical(make.names(x), x)) x else sprintf("`%s`", x)
      y <- nome(p$resposta); a <- nome(unlist(p$preditores)[1]); b <- nome(unlist(p$preditores)[2])
      c(
        sprintf("variaveis_modelo <- %s", vetor_r(c(p$resposta, unlist(p$preditores)))),
        "# Só as linhas com a resposta e os dois preditores.",
        "dados_modelo <- stats::na.omit(as.data.frame(dados)[variaveis_modelo])",
        "# A superfície: os dois preditores, os quadrados e a interação.",
        sprintf("modelo <- stats::lm(%s ~ %s + %s + I(%s^2) + I(%s^2) + %s:%s, data = dados_modelo, tol = 1e-14)",
                y, a, b, a, b, a, b),
        "summary(modelo)",
        "# A curva é necessária? A superfície contra o plano.",
        sprintf("plano <- stats::lm(%s ~ %s + %s, data = dados_modelo)", y, a, b),
        "stats::anova(plano, modelo)",
        "# O ponto estacionário: máximo, mínimo ou sela? Os sinais dos autovalores dizem",
        "# (dois negativos, máximo; dois positivos, mínimo; um de cada, sela).",
        "b <- unname(stats::coef(modelo))",
        "curvas <- matrix(c(b[4], b[6] / 2, b[6] / 2, b[5]), nrow = 2)",
        "solve(curvas, -b[2:3] / 2, tol = 0)",
        "eigen(curvas)$values"
      )
    }),
    regressao_logistica = c(
      sprintf(
        "formula_modelo <- stats::reformulate(%s, response = %s)",
        texto_r(p$preditor), texto_r(p$resposta)
      ),
      "modelo <- stats::glm(formula_modelo, data = dados, family = stats::binomial())",
      "summary(modelo)"
    ),
    regressao_poisson = codigo_contagem("poisson"),
    regressao_binomial_negativa = codigo_contagem("binomial_negativa"),
    teste_t_one_val = c(
      sprintf(
        paste0(
          "resultado <- stats::t.test(dados[[%s]], mu = %s, ",
          "alternative = %s, conf.level = %s)"
        ),
        texto_r(p$variavel), numero_r(p$media_hipotetica),
        texto_r(p$alternativa), numero_r(p$nivel_confianca)
      ),
      "resultado"
    ),
    teste_t_two_ind = c(
      sprintf(
        "formula_teste <- stats::reformulate(%s, response = %s)",
        texto_r(p$grupo), texto_r(p$resposta)
      ),
      sprintf(
        paste0(
          "resultado <- stats::t.test(formula_teste, data = dados, ",
          "alternative = %s, conf.level = %s, var.equal = %s)"
        ),
        texto_r(p$alternativa), numero_r(p$nivel_confianca),
        if (isTRUE(p$variancias_iguais)) "TRUE" else "FALSE"
      ),
      "resultado"
    ),
    teste_t_paired = c(
      sprintf(
        paste0(
          "resultado <- stats::t.test(dados[[%s]], dados[[%s]], paired = TRUE, ",
          "alternative = %s, conf.level = %s)"
        ),
        texto_r(p$variavel_1), texto_r(p$variavel_2),
        texto_r(p$alternativa), numero_r(p$nivel_confianca)
      ),
      "resultado"
    ),
    friedman = c(
      "# 1. Declarar a resposta, a condição e o bloco que se repete.",
      sprintf("resposta <- %s", texto_r(p$resposta)),
      sprintf("condicao <- %s", texto_r(p$condicao)),
      sprintf("bloco <- %s", texto_r(p$bloco)),
      "",
      "# 2. Ficar só com os blocos que têm todas as condições.",
      "dados_friedman <- dados[stats::complete.cases(dados[c(resposta, condicao, bloco)]), c(resposta, condicao, bloco)]",
      "names(dados_friedman) <- c('valor', 'condicao', 'bloco')",
      "presencas <- stats::xtabs(~ bloco + condicao, data = dados_friedman) > 0",
      "blocos_completos <- rownames(presencas)[rowSums(presencas) == ncol(presencas)]",
      "dados_friedman <- dados_friedman[as.character(dados_friedman$bloco) %in% blocos_completos, ]",
      "dados_friedman$condicao <- factor(dados_friedman$condicao)",
      "dados_friedman$bloco <- factor(dados_friedman$bloco)",
      "",
      "# 3. Aplicar o teste de Friedman para condições pareadas.",
      "resultado <- stats::friedman.test(valor ~ condicao | bloco, data = dados_friedman)",
      "",
      "# 4. Comparar os pares pelos postos médios (Dunn para medidas repetidas).",
      "n <- nlevels(dados_friedman$bloco)",
      "k <- nlevels(dados_friedman$condicao)",
      "dados_friedman$posto <- stats::ave(dados_friedman$valor, dados_friedman$bloco, FUN = rank)",
      "postos_medios <- tapply(dados_friedman$posto, dados_friedman$condicao, mean)",
      "erro <- sqrt(2 * sum((dados_friedman$posto - (k + 1) / 2)^2) / (n^2 * (k - 1)))",
      "pares <- utils::combn(names(postos_medios), 2)",
      "z <- (postos_medios[pares[2, ]] - postos_medios[pares[1, ]]) / erro",
      "posteste <- data.frame(",
      "  par = paste(pares[2, ], pares[1, ], sep = '-'),",
      sprintf("  p_ajustado = stats::p.adjust(2 * stats::pnorm(-abs(z)), method = %s)",
              texto_r(if (identical(p$ajuste_p, "bh")) "BH" else p$ajuste_p %||% "holm")),
      ")",
      "resultado",
      "posteste"
    ),
    correlacao = c(
      "# 1. As observações com as duas medidas.",
      sprintf("pares <- dados[stats::complete.cases(dados[c(%s, %s)]), ]", texto_r(p$variavel_1), texto_r(p$variavel_2)),
      sprintf("x <- pares[[%s]]", texto_r(p$variavel_1)),
      sprintf("y <- pares[[%s]]", texto_r(p$variavel_2)),
      "",
      if (identical(p$metodo, "spearman")) c(
        "# 2. O ρ de Spearman, nos postos. Com valores repetidos, o p é aproximado.",
        "empates <- anyDuplicated(x) > 0 || anyDuplicated(y) > 0",
        sprintf("teste <- stats::cor.test(x, y, method = 'spearman', alternative = %s, exact = !empates)",
                texto_r(alternativa_r(p)))) else c(
        "# 2. O r de Pearson, com o intervalo de confiança dos dois lados.",
        sprintf("teste <- stats::cor.test(x, y, method = 'pearson', alternative = %s)", texto_r(alternativa_r(p))),
        sprintf("teste$conf.int <- stats::cor.test(x, y, conf.level = %s)$conf.int",
                format(p$nivel_confianca %||% .95, decimal.mark = "."))),
      "teste"
    ),
    curva = c(
      "# 1. As observações com as duas medidas.",
      sprintf("y <- dados[[%s]]", texto_r(p$resposta)),
      sprintf("x <- dados[[%s]]", texto_r(p$preditor)),
      "medidas <- stats::na.omit(data.frame(x, y))",
      "",
      switch(as.character(p$curva %||% "potencia"),
        potencia = c(
        "# 2. A curva y = a * x^b é uma reta nos logaritmos.",
        "modelo <- stats::lm(log(y) ~ log(x), data = medidas)",
        "reta <- stats::coef(summary(modelo))",
        "parametros <- c(a = exp(reta[1, 1]), b = reta[2, 1])",
        if (is.finite(suppressWarnings(as.numeric(p$referencia %||% NA)))) c(
          "",
          sprintf("# 3. O b comparado com %s.", format(as.numeric(p$referencia), decimal.mark = ",")),
          sprintf("t_b <- (reta[2, 1] - %s) / reta[2, 2]", numero_r(p$referencia)),
          "p_b <- 2 * stats::pt(-abs(t_b), df = stats::df.residual(modelo))",
          "c(t = t_b, p = p_b)")),
        von_bertalanffy = c(
        "# 2. O ponto de partida: com k fixo, a curva vira uma reta em exp(-k * x).",
        "#    De 100 valores de k, fica o de menor soma dos resíduos ao quadrado.",
        "amplitude <- diff(range(medidas$x))",
        "ks <- exp(seq(log(0.01), log(100), length.out = 100)) / amplitude",
        "reta_com_k <- function(k) stats::lm(y ~ exp(-k * (x - min(x))), data = medidas)",
        "k_inicial <- ks[which.min(sapply(ks, function(k) stats::deviance(reta_com_k(k))))]",
        "reta <- stats::coef(reta_com_k(k_inicial))",
        "inicio <- list(linf = reta[[1]], k = k_inicial,",
        "               t0 = min(medidas$x) + log(-reta[[2]] / reta[[1]]) / k_inicial)",
        "",
        "# 3. A curva de Von Bertalanffy, por mínimos quadrados não lineares.",
        "modelo <- stats::nls(y ~ linf * (1 - exp(-k * (x - t0))), data = medidas, start = inicio)",
        "parametros <- stats::coef(modelo)"),
        exponencial = c(
        "# 2. A curva y = a * exp(b * x) é uma reta no logaritmo da resposta.",
        "modelo <- stats::lm(log(y) ~ x, data = medidas)",
        "reta <- stats::coef(modelo)",
        "parametros <- c(a = exp(reta[[1]]), b = reta[[2]])",
        "100 * (exp(parametros[[\"b\"]]) - 1)  # a mudança, em %, a cada unidade do preditor"),
        logaritmica = c(
        "# 2. A curva y = a + b * ln(x) é uma reta no logaritmo do preditor.",
        "modelo <- stats::lm(y ~ log(x), data = medidas)",
        "parametros <- stats::coef(modelo)",
        "parametros[[2]] * log(2)  # a mudança da resposta cada vez que o preditor dobra"),
        polinomial = c(
        sprintf("# 2. A curva de grau %s: o preditor e as potências dele.", p$grau %||% 2),
        sprintf("modelo <- stats::lm(y ~ x + I(x^2)%s, data = medidas)", if (identical(as.integer(p$grau %||% 2L), 3L)) " + I(x^3)" else ""),
        "parametros <- stats::coef(modelo)",
        "stats::coef(summary(modelo))  # a última linha testa o termo de maior grau"),
        logistica = c(
        "# 2. O ponto de partida: com r e o ponto médio fixos, a melhor assíntota sai",
        "#    de uma reta pela origem. Fica o par de menor soma dos resíduos ao quadrado.",
        "amplitude <- diff(range(medidas$x))",
        "pares <- expand.grid(r = exp(seq(log(0.5), log(100), length.out = 30)) / amplitude,",
        "                     ponto_medio = seq(min(medidas$x) - amplitude, max(medidas$x) + amplitude, length.out = 60))",
        "reta_com_par <- function(r, ponto_medio) {",
        "  s <- 1 / (1 + exp(-r * (medidas$x - ponto_medio)))",
        "  assintota <- sum(medidas$y * s) / sum(s^2)",
        "  c(assintota = assintota, soma = sum((medidas$y - assintota * s)^2))",
        "}",
        "retas <- mapply(reta_com_par, pares$r, pares$ponto_medio)",
        "melhor <- which.min(retas[\"soma\", ])",
        "inicio <- list(assintota = retas[[\"assintota\", melhor]], r = pares$r[melhor],",
        "               ponto_medio = pares$ponto_medio[melhor])",
        "",
        "# 3. A curva logística, por mínimos quadrados não lineares.",
        "modelo <- stats::nls(y ~ assintota / (1 + exp(-r * (x - ponto_medio))), data = medidas, start = inicio)",
        "parametros <- stats::coef(modelo)")),
      "",
      "parametros",
      sprintf("stats::confint(modelo, level = %s)", format(p$nivel_confianca %||% .95, decimal.mark = "."))
    ),
    mcnemar = c(
      "# 1. A tabela dos pares: a primeira medida nas linhas, a segunda nas colunas.",
      tabela_2x2_r(p, p$variavel_1, p$variavel_2),
      "",
      "# 2. O McNemar, sem correção de continuidade. Só os pares discordantes informam.",
      "teste <- stats::mcnemar.test(tabela, correct = FALSE)",
      if (length(p$niveis) == 2L) c(
        sprintf("ganharam <- tabela[%s, %s]", texto_r(setdiff(p$niveis, p$evento)), texto_r(p$evento)),
        sprintf("perderam <- tabela[%s, %s]", texto_r(p$evento), texto_r(setdiff(p$niveis, p$evento)))),
      if (identical(p$teste_usado, "exato")) c(
        "# Poucos discordantes: o p vem do teste binomial exato.",
        sprintf("teste$p.value <- binom.test(ganharam, ganharam + perderam, alternative = %s)$p.value",
                texto_r(alternativa_r(p)))) else
      if (!identical(p$hipotese %||% "bilateral", "bilateral")) c(
        "# A hipótese é unilateral: o p vem da raiz do qui-quadrado com sinal.",
        sprintf("teste$p.value <- pnorm((ganharam - perderam) / sqrt(ganharam + perderam), lower.tail = %s)",
                if (identical(p$hipotese, "menor")) "TRUE" else "FALSE")),
      "teste"
    ),
    anova_medidas_repetidas = c(
      sprintf("resposta <- %s", texto_r(p$resposta)),
      sprintf("sujeito <- %s", texto_r(p$sujeito)),
      sprintf("momento <- %s", texto_r(p$momento)),
      "dados_repetidos <- dados[stats::complete.cases(dados[c(resposta, sujeito, momento)]), c(resposta, sujeito, momento)]",
      "names(dados_repetidos) <- c('valor', 'sujeito', 'momento')",
      "dados_repetidos$sujeito <- factor(dados_repetidos$sujeito)",
      "dados_repetidos$momento <- factor(dados_repetidos$momento)",
      "presencas <- stats::xtabs(~ sujeito + momento, data = dados_repetidos) > 0",
      "sujeitos_completos <- rownames(presencas)[rowSums(presencas) == ncol(presencas)]",
      "dados_repetidos <- droplevels(dados_repetidos[dados_repetidos$sujeito %in% sujeitos_completos, ])",
      "modelo <- stats::aov(valor ~ sujeito + momento, data = dados_repetidos)",
      "summary(modelo)",
      if (!isTRUE(p$esfericidade_usada)) c(
        "",
        "# A correção de Greenhouse-Geisser: o p está em G-G Pr.",
        "medidas <- tapply(dados_repetidos$valor, dados_repetidos[c('sujeito', 'momento')], mean)",
        "anova(stats::lm(medidas ~ 1), X = ~ 1, test = 'Spherical')")
    ),
    qui_quadrado_variancia = c(
      sprintf("variavel <- %s", texto_r(p$variavel)),
      sprintf("desvio_referencia <- %s", numero_r(p$desvio_hipotetico)),
      sprintf("alternativa <- %s", texto_r(p$alternativa)),
      "x <- dados[[variavel]]",
      "x <- x[is.finite(x)]",
      "gl <- length(x) - 1L",
      "qui_quadrado <- gl * stats::var(x) / desvio_referencia^2",
      "p_inferior <- stats::pchisq(qui_quadrado, gl)",
      "p_superior <- stats::pchisq(qui_quadrado, gl, lower.tail = FALSE)",
      "p_valor <- if (alternativa == 'less') p_inferior else if (alternativa == 'greater') p_superior else min(1, 2 * min(p_inferior, p_superior))",
      "c(qui_quadrado = qui_quadrado, gl = gl, p_valor = p_valor)",
      "",
      "# O qui-quadrado supõe distribuição normal, mesmo em amostras grandes.",
      "stats::shapiro.test(x)"
    ),
    teste_f_variancias = c(
      sprintf("resposta <- %s", texto_r(p$resposta)),
      sprintf("grupo <- %s", texto_r(p$grupo)),
      sprintf("alternativa <- %s", texto_r(p$alternativa)),
      sprintf("nivel_confianca <- %s", numero_r(p$nivel_confianca %||% 0.95)),
      "formula_teste <- stats::reformulate(grupo, response = resposta)",
      "resultado <- stats::var.test(formula_teste, data = dados, alternative = alternativa, conf.level = nivel_confianca)",
      "resultado",
      "",
      "# O teste F supõe distribuição normal em cada grupo, mesmo em amostras grandes.",
      "# O Levene centrado na mediana não a supõe: é a ANOVA das distâncias até ela.",
      "completas <- stats::complete.cases(dados[c(resposta, grupo)])",
      "valores <- dados[[resposta]][completas]",
      "grupos <- droplevels(factor(dados[[grupo]][completas]))",
      "tapply(valores, grupos, stats::shapiro.test)",
      "distancias <- abs(valores - stats::ave(valores, grupos, FUN = stats::median))",
      "levene <- stats::anova(stats::lm(distancias ~ grupos))",
      "levene"
    ),
    anova_um_fator = c(
      "# 1. Declarar as variáveis e o nível de confiança.",
      sprintf("variavel_resposta <- %s", texto_r(p$resposta)),
      sprintf("variavel_fator <- %s", texto_r(p$fator)),
      sprintf("nivel_confianca <- %s", numero_r(p$nivel_confianca %||% 0.95)),
      "",
      "# 2. Manter casos completos e declarar o fator.",
      "dados_anova <- dados[",
      "  stats::complete.cases(dados[c(variavel_resposta, variavel_fator)]),",
      "  ,",
      "  drop = FALSE",
      "]",
      "dados_anova[[variavel_fator]] <- droplevels(as.factor(dados_anova[[variavel_fator]]))",
      "",
      "# 3. Resumir a resposta em cada grupo antes do teste.",
      "resumo_por_grupo <- dados_anova |>",
      "  dplyr::group_by(.data[[variavel_fator]]) |>",
      "  dplyr::summarise(",
      "    n = dplyr::n(),",
      "    media = mean(.data[[variavel_resposta]]),",
      "    desvio_padrao = stats::sd(.data[[variavel_resposta]]),",
      "    .groups = 'drop'",
      "  )",
      "",
      "# 4. Ajustar a ANOVA de um fator.",
      sprintf(
        "formula_anova <- stats::reformulate(%s, response = %s)",
        "variavel_fator", "variavel_resposta"
      ),
      "modelo_anova <- stats::aov(formula_anova, data = dados_anova)",
      "tabela_anova <- summary(modelo_anova)",
      "",
      "# 5. Comparar pares e verificar os pressupostos.",
      "comparacoes_tukey <- stats::TukeyHSD(modelo_anova, conf.level = nivel_confianca)",
      "teste_levene <- car::leveneTest(",
      "  dados_anova[[variavel_resposta]],",
      "  dados_anova[[variavel_fator]],",
      "  center = stats::median",
      ")",
      "teste_shapiro <- stats::shapiro.test(stats::residuals(modelo_anova))",
      "",
      "# 6. Calcular tamanhos de efeito.",
      "eta_quadrado <- effectsize::eta_squared(modelo_anova)",
      "omega_quadrado <- effectsize::omega_squared(modelo_anova)",
      "",
      "# 7. Letras de diferença: grupos com a mesma letra não diferiram.",
      "#    Ajuda completa: ?trilha_letras_tukey",
      "combinacoes <- utils::combn(levels(dados_anova[[variavel_fator]]), 2)",
      "letras_diferenca <- trilha_letras_tukey(",
      "  pares = combinacoes[c(2, 1), , drop = FALSE],",
      "  p_ajustado = comparacoes_tukey[[1]][, 'p adj'],",
      "  medias = tapply(",
      "    dados_anova[[variavel_resposta]],",
      "    dados_anova[[variavel_fator]],",
      "    mean",
      "  )",
      ")",
      "",
      "# 8. Examinar os objetos principais.",
      "resumo_por_grupo",
      "tabela_anova",
      "comparacoes_tukey",
      "letras_diferenca",
      "teste_levene",
      "teste_shapiro",
      "eta_quadrado",
      "omega_quadrado"
    ),
    parcelas_subdivididas = c(
      "# 1. O papel de cada coluna: o fator A é o da parcela inteira; o B, o da subparcela.",
      sprintf("variavel_resposta <- %s", texto_r(p$resposta)),
      sprintf("variavel_fator_a <- %s", texto_r(p$fator_a)),
      sprintf("variavel_fator_b <- %s", texto_r(p$fator_b)),
      sprintf("variavel_parcela <- %s", texto_r(p$parcela)),
      if (nzchar(p$bloco %||% "")) sprintf("variavel_bloco <- %s", texto_r(p$bloco)),
      "",
      "# 2. Só as linhas completas; a parcela sem alguma das subparcelas sai inteira.",
      if (nzchar(p$bloco %||% ""))
        "variaveis_modelo <- c(variavel_resposta, variavel_fator_a, variavel_fator_b, variavel_parcela, variavel_bloco)" else
        "variaveis_modelo <- c(variavel_resposta, variavel_fator_a, variavel_fator_b, variavel_parcela)",
      "dados_modelo <- as.data.frame(dados)[variaveis_modelo]",
      "dados_modelo <- dados_modelo[stats::complete.cases(dados_modelo), , drop = FALSE]",
      if (nzchar(p$bloco %||% ""))
        "names(dados_modelo) <- c('resposta', 'fator_a', 'fator_b', 'parcela', 'bloco')" else
        "names(dados_modelo) <- c('resposta', 'fator_a', 'fator_b', 'parcela')",
      "dados_modelo[-1] <- lapply(dados_modelo[-1], function(x) droplevels(factor(x)))",
      "medidas_por_parcela <- table(dados_modelo$parcela)",
      "completas <- names(medidas_por_parcela)[medidas_por_parcela == nlevels(dados_modelo$fator_b)]",
      "dados_modelo <- droplevels(dados_modelo[is.element(dados_modelo$parcela, completas), , drop = FALSE])",
      "",
      "# 3. A ANOVA com dois erros: Error(parcela) separa o erro entre parcelas, que",
      "# testa o fator A, do erro entre subparcelas, que testa o B e a interação.",
      if (nzchar(p$bloco %||% ""))
        "modelo_parcelas <- stats::aov(resposta ~ bloco + fator_a * fator_b + Error(parcela), data = dados_modelo)" else
        "modelo_parcelas <- stats::aov(resposta ~ fator_a * fator_b + Error(parcela), data = dados_modelo)",
      "summary(modelo_parcelas)",
      "",
      "# 4. A conferência: o modelo misto, com a parcela como efeito aleatório.",
      if (nzchar(p$bloco %||% ""))
        "modelo_misto <- nlme::lme(resposta ~ bloco + fator_a * fator_b, random = ~1 | parcela, data = dados_modelo)" else
        "modelo_misto <- nlme::lme(resposta ~ fator_a * fator_b, random = ~1 | parcela, data = dados_modelo)",
      "nlme::anova.lme(modelo_misto)"
    ),
    anova_mista_subamostras = c(
      "# 1. Declarar o que cada coluna representa no estudo.",
      sprintf("variavel_resposta <- %s", texto_r(p$resposta)),
      sprintf("variavel_fator <- %s", texto_r(p$fator)),
      sprintf("variavel_unidade <- %s", texto_r(p$unidade)),
      "",
      "# 2. Manter casos completos sem perder os identificadores.",
      "variaveis_modelo <- c(variavel_resposta, variavel_fator, variavel_unidade)",
      "dados_modelo <- dados[stats::complete.cases(dados[variaveis_modelo]), variaveis_modelo, drop = FALSE]",
      "names(dados_modelo) <- c('resposta', 'fator', 'unidade')",
      "dados_modelo$fator <- factor(dados_modelo$fator)",
      "dados_modelo$unidade <- factor(dados_modelo$unidade)",
      "",
      "# 3. A análise: uma média por unidade independente.",
      "medias_por_unidade <- stats::aggregate(",
      "  dados_modelo$resposta,",
      "  list(unidade = dados_modelo$unidade, fator = dados_modelo$fator),",
      "  mean",
      ")",
      "names(medias_por_unidade)[3] <- 'resposta_media'",
      "modelo_simples <- stats::aov(resposta_media ~ fator, data = medias_por_unidade)",
      "",
      "# 4. A conferência: o modelo misto mantém as subamostras e declara a unidade.",
      "modelo_misto <- nlme::lme(",
      "  resposta ~ fator, random = ~1 | unidade,",
      "  data = dados_modelo, method = 'REML'",
      ")",
      "",
      "# 5. O erro da pseudorreplicação: cada subamostra como réplica. Não use.",
      "modelo_ingenuo <- stats::aov(resposta ~ fator, data = dados_modelo)",
      "",
      "# 6. A conclusão vem das médias por unidade; o modelo misto confere.",
      "summary(modelo_simples)",
      "stats::TukeyHSD(modelo_simples)",
      "nlme::anova.lme(modelo_misto)",
      "nlme::VarCorr(modelo_misto)",
      "summary(modelo_ingenuo)"
    ),
    anova_dois_fatores = exportacao_codigo_anova_experimento(p, texto_r, numero_r),
    grafico_linhas = c(
      "# 1. Declarar as variáveis e os textos do gráfico.",
      sprintf("variavel_x <- %s", texto_r(p$x)),
      sprintf("variavel_y <- %s", texto_r(p$y)),
      sprintf("variavel_grupo <- %s", texto_r(p$grupo %||% "none")),
      sprintf("titulo_grafico <- %s",
              texto_r(p$titulo_grafico %||% execucao$titulo %||%
                        sprintf("%s ao longo de %s", p$y, p$x))),
      sprintf("rotulo_x <- %s", texto_r(p$rotulo_x %||% p$x)),
      sprintf("rotulo_y <- %s", texto_r(p$rotulo_y %||% p$y)),
      "",
      "# 2. Manter só as observações com os dois eixos preenchidos.",
      "#    O ggplot2 descartaria as incompletas com um aviso discreto; aqui a",
      "#    exclusão fica explícita e contada.",
      if (identical(p$grupo %||% "none", "none")) {
        "colunas_grafico <- c(variavel_x, variavel_y)"
      } else {
        "colunas_grafico <- c(variavel_x, variavel_y, variavel_grupo)"
      },
      "dados_grafico <- dados[",
      "  stats::complete.cases(dados[colunas_grafico]),",
      "  ,",
      "  drop = FALSE",
      "]",
      "cat(",
      "  nrow(dados_grafico), 'observações plotadas;',",
      "  nrow(dados) - nrow(dados_grafico), 'descartadas por dados faltantes.\\n'",
      ")",
      "",
      "# 3. Construir o mapeamento estético.",
      if (identical(p$grupo %||% "none", "none")) {
        "mapeamento <- ggplot2::aes(x = .data[[variavel_x]], y = .data[[variavel_y]], group = 1)"
      } else {
        c(
          "dados_grafico[[variavel_grupo]] <- as.factor(dados_grafico[[variavel_grupo]])",
          "mapeamento <- ggplot2::aes(",
          "  x = .data[[variavel_x]], y = .data[[variavel_y]],",
          "  color = .data[[variavel_grupo]], group = .data[[variavel_grupo]]",
          ")"
        )
      },
      "",
      "# 4. Montar o gráfico em camadas.",
      "grafico_linhas <- ggplot2::ggplot(dados_grafico, mapeamento) +",
      if (identical(p$grupo %||% "none", "none")) {
        sprintf("  ggplot2::geom_line(linewidth = %s, color = '#0F3B5F') +",
                numero_r(p$espessura_linha %||% 1))
      } else {
        sprintf("  ggplot2::geom_line(linewidth = %s) +",
                numero_r(p$espessura_linha %||% 1))
      },
      if (isTRUE(p$mostrar_pontos)) {
        if (identical(p$grupo %||% "none", "none")) {
          "  ggplot2::geom_point(size = 2.4, color = '#2E7D8F') +"
        } else {
          "  ggplot2::geom_point(size = 2.4) +"
        }
      } else NULL,
      if (!identical(p$grupo %||% "none", "none"))
        "  ggplot2::scale_color_manual(values = c('#0F3B5F', '#2E7D8F', '#62B6B7', '#E89B3C', '#E76F51')) +" else NULL,
      sprintf(
        "  %s +",
        switch(
          as.character(p$tema %||% "minimal"),
          classic = "ggplot2::theme_classic(base_size = 14)",
          bw = "ggplot2::theme_bw(base_size = 14)",
          gray = "ggplot2::theme_gray(base_size = 14)",
          light = "ggplot2::theme_light(base_size = 14)",
          "ggplot2::theme_minimal(base_size = 14)"
        )
      ),
      "  ggplot2::theme(",
      "    plot.title = ggplot2::element_text(face = 'bold', size = 16, color = '#0F3B5F'),",
      sprintf("    legend.position = %s", texto_r(p$posicao_legenda %||% "right")),
      "  ) +",
      "  ggplot2::labs(",
      "    title = titulo_grafico, x = rotulo_x, y = rotulo_y,",
      if (identical(p$grupo %||% "none", "none"))
        "    color = NULL" else "    color = variavel_grupo",
      "  )",
      "",
      "# 5. Exibir o gráfico.",
      "grafico_linhas"
    ),
    estatistica_descritiva = {
      grupos <- as.character(unlist(p$grupos))
      amplitude <- suppressWarnings(as.numeric(p$amplitude_classe %||% NA))
      frequencias <- identical(p$medida, "frequencias")
      variaveis <- as.character(unlist(p$variaveis))
      por <- sprintf("dados[%s]", vetor_r(grupos))
      if (frequencias) c(
        if (length(grupos)) c("# As linhas com o grupo informado.",
          sprintf("dados <- dados[stats::complete.cases(%s), ]", por), ""),
        unlist(lapply(variaveis, function(variavel) c(
          sprintf("# Contagem e porcentagem de %s.", variavel),
          if (is.finite(amplitude)) c(
            sprintf("amplitude <- %s", numero_r(amplitude)),
            sprintf("categorias <- floor(round(dados[[%s]] / amplitude, 8)) * amplitude  # o limite inferior",
                    texto_r(variavel))) else
            sprintf("categorias <- dados[[%s]]", texto_r(variavel)),
          if (length(grupos)) c(
            sprintf("contagens <- table(categorias, interaction(%s, drop = TRUE, sep = ', '))", por),
            "contagens", "round(100 * prop.table(contagens, margin = 2), 1)") else c(
            "contagens <- table(categorias)",
            "contagens", "round(100 * prop.table(contagens), 1)"), "")))) else
      if (!is.null(p$medida)) c(
        "# n, medida central, dispersão e quartis de uma variável, sem os valores que faltam.",
        "resumir <- function(x) {",
        "  x <- x[!is.na(x)]",
        "  c(n = length(x), media = mean(x), dp = sd(x), mediana = median(x),",
        "    q1 = quantile(x, 0.25, names = FALSE), q3 = quantile(x, 0.75, names = FALSE))",
        "}",
        "",
        unlist(lapply(variaveis, function(variavel) c(
          sprintf("# %s", variavel),
          if (length(grupos)) sprintf("aggregate(dados[%s], by = %s, FUN = resumir)", texto_r(variavel), por) else
            sprintf("resumir(dados[[%s]])", texto_r(variavel)), "")))) else c(
        sprintf("variaveis <- %s", vetor_r(p$variaveis)),
        "summary(dados[variaveis])")
    },
    proporcao_uma = c(
      "# Unidades independentes; ausências na resposta não entram no denominador.",
      contagens_r(p),
      sprintf("teste <- binom.test(contagens[[%s]], sum(contagens), p = %s,", texto_r(p$sucesso), numero_r(p$referencia)),
      sprintf("                    alternative = %s, conf.level = %s)",
              texto_r(p$alternativa %||% "two.sided"), numero_r(p$confianca %||% .95)),
      "teste"
    ),
    proporcao_duas = c(
      "# 1. A tabela 2 x 2: os grupos nas linhas, a resposta nas colunas.",
      tabela_2x2_r(p, p$grupo, p$resposta),
      sprintf("eventos <- tabela[, %s]", texto_r(p$sucesso)),
      "totais <- rowSums(tabela)",
      "",
      "# 2. A diferença entre as duas proporções, primeiro grupo menos o segundo.",
      sprintf("teste <- prop.test(eventos, totais, correct = %s, alternative = %s, conf.level = %s)",
              if (isTRUE(p$correcao)) "TRUE" else "FALSE", texto_r(alternativa_r(p)), numero_r(p$confianca %||% .95)),
      if (identical(p$teste_usado, "exato")) c(
        "# Esperadas pequenas: o p vem do teste exato de Fisher.",
        sprintf("teste$p.value <- fisher.test(cbind(eventos, totais - eventos), alternative = %s)$p.value",
                texto_r(alternativa_r(p)))),
      "teste"
    ),
    qui_quadrado_aderencia = c(
      "# Unidades independentes; as partes esperadas vêm da hipótese ou da literatura.",
      contagens_r(p),
      sprintf("esperadas <- %s", exportacao_referencia_r(p$razao %||% p$esperadas)),
      if (is.element(p$teste_usado %||% "qui_quadrado", "exato")) c(
        "# Duas categorias e esperadas pequenas: o p vem do teste binomial exato.",
        "teste <- binom.test(contagens[[names(esperadas)[1]]], sum(contagens),",
        "                    p = esperadas[[1]] / sum(esperadas))") else
      if (is.element(p$teste_usado %||% "qui_quadrado", "monte_carlo")) c(
        "# Esperadas pequenas: o p vem de um sorteio (Monte Carlo).",
        "set.seed(2026)",
        "teste <- chisq.test(as.vector(contagens[names(esperadas)]), p = esperadas, rescale.p = TRUE,",
        "                    simulate.p.value = TRUE, B = 10000)") else
        "teste <- chisq.test(as.vector(contagens[names(esperadas)]), p = esperadas, rescale.p = TRUE)",
      "teste"
    ),
    qui_quadrado = c(
      if (identical(p$fonte, "tidy"))
        sprintf(
          "tabela <- stats::xtabs(dados[[%s]] ~ dados[[%s]] + dados[[%s]])",
          texto_r(p$frequencia %||% "n"), texto_r(p$var_row), texto_r(p$var_col)
        ) else
        sprintf(
          "tabela <- table(dados[[%s]], dados[[%s]])",
          texto_r(p$var_row), texto_r(p$var_col)
        ),
      sprintf(
        "resultado <- stats::chisq.test(tabela, correct = %s)",
        if (isTRUE(p$yates)) "TRUE" else "FALSE"
      ),
      "resultado"
    ),
    pca = c(
      sprintf("variaveis <- %s", vetor_r(p$variaveis)),
      "# Só as linhas com todas as variáveis.",
      "completos <- stats::na.omit(dados[variaveis])",
      sprintf(
        "modelo_pca <- stats::prcomp(completos, center = TRUE, scale. = %s)",
        if (isTRUE(p$padronizar)) "TRUE" else "FALSE"
      ),
      "# A variação que cada componente explica.",
      "summary(modelo_pca)",
      "",
      "# As cargas: a correlação de cada variável com cada componente.",
      "cargas <- stats::cor(completos, modelo_pca$x)",
      "cargas"
    ),
    hca = c(
      sprintf("variaveis <- %s", vetor_r(p$variaveis)),
      "# Só as linhas com todas as variáveis.",
      "completos <- stats::na.omit(dados[variaveis])",
      distancias_r(p),
      sprintf("arvore <- stats::hclust(distancias, method = %s)",
              texto_r(switch(as.character(p$ligacao %||% "ward"),
                             media = , average = "average", completa = , complete = "complete", "ward.D2"))),
      "plot(arvore, labels = FALSE)",
      if (!identical(as.integer(p$numero_grupos_usado %||% p$numero_grupos), 1L))
        sprintf("table(stats::cutree(arvore, k = %s))", numero_r(p$numero_grupos_usado %||% p$numero_grupos))
    ),
    escalonamento = c(
      sprintf("variaveis <- %s", vetor_r(p$variaveis)),
      "# Só as linhas com todas as variáveis.",
      "completos <- stats::na.omit(dados[variaveis])",
      distancias_r(p),
      if (identical(as.character(p$metodo), "nmds")) c(
        "# O começo é sorteado: até 50 tentativas, e fica a melhor.",
        "set.seed(1)",
        sprintf("mapa <- vegan::metaMDS(distancias, k = %s, trymax = 50, trace = 0)", numero_r(p$dimensoes)),
        "mapa$stress",
        "plot(mapa$points, asp = 1)") else c(
        sprintf("mapa <- stats::cmdscale(distancias, k = %s, eig = TRUE)", numero_r(p$dimensoes)),
        "# A variação de cada eixo, em %.",
        "utils::head(100 * mapa$eig / sum(mapa$eig[mapa$eig > 0]), 6)",
        "plot(mapa$points, asp = 1)")
    ),
    permanova = c(
      sprintf("variaveis <- %s", vetor_r(p$variaveis)),
      sprintf("grupo <- %s", texto_r(p$grupo)),
      "# Só as linhas com o grupo e todas as variáveis.",
      if (nzchar(p$unidade %||% "")) c(
        sprintf("unidade <- %s", texto_r(p$unidade)),
        "linhas <- stats::na.omit(dados[c(variaveis, grupo, unidade)])",
        "# Uma linha por unidade, com a média: a unidade é a réplica.",
        "completos <- stats::aggregate(linhas[variaveis], linhas[c(grupo, unidade)], mean)") else
        "completos <- stats::na.omit(dados[c(variaveis, grupo)])",
      "grupos <- droplevels(as.factor(completos[[grupo]]))",
      "completos <- completos[variaveis]",
      distancias_r(p),
      "# O p vem de sortear os grupos de novo; set.seed() repete o sorteio.",
      sprintf("set.seed(%s)", numero_r(p$semente %||% 1L)),
      sprintf("modelo <- vegan::adonis2(distancias ~ grupos, permutations = %s)", numero_r(p$permutacoes)),
      "modelo",
      "",
      "# O espalhamento de cada grupo em torno do seu centro.",
      "dispersao <- vegan::betadisper(distancias, grupos)",
      sprintf("set.seed(%s)", numero_r(p$semente %||% 1L)),
      sprintf("vegan::permutest(dispersao, permutations = %s)", numero_r(p$permutacoes))
    ),
    kmeans = c(
      sprintf("variaveis <- %s", vetor_r(p$variaveis)),
      "# Só as linhas com todas as variáveis.",
      "completos <- stats::na.omit(dados[variaveis])",
      if (isTRUE(p$padronizar)) "matriz <- scale(completos)  # o mesmo peso para todas" else
        "matriz <- as.matrix(completos)  # cada variável na sua unidade",
      "# Os primeiros centros são sorteados: 50 começos, e fica o melhor.",
      "set.seed(1)",
      sprintf("grupos <- stats::kmeans(matriz, centers = %s, nstart = 50, iter.max = 100)",
              numero_r(p$numero_grupos_usado)),
      "grupos$size",
      "grupos$centers"
    ),
    NULL
  )

  if (is.null(codigo) || !length(codigo)) {
    codigo_registrado <- trimws(as.character(execucao$codigo_r %||% ""))
    codigo <- if (nzchar(codigo_registrado)) {
      strsplit(codigo_registrado, "\n", fixed = TRUE)[[1]]
    } else {
      c(
        "# Este tipo de análise ainda não tem código passo a passo; o trecho",
        "# -resultado, logo abaixo, a refaz pela função da Trilha.",
        "resultado <- trilha_executar(execucao, dados)"
      )
    }
  }
  # Na rota legada de várias análises, o roteiro clássico não pode ensinar
  # um cálculo diferente do método novo que o painel registrou.
  if (identical(execucao$tipo, "anova_um_fator") &&
      !identical(as.character(p$metodo %||% "classica"), "classica")) {
    parametros <- strsplit(exportacao_lista_r(p, 0L), "\n", fixed = TRUE)[[1]]
    codigo <- c(
      "# Esta comunicação reúne análises na rota legada de um QMD.",
      "# Welch e a escolha automática são reproduzidos pelo motor do pacote.",
      "# Para estudar os cálculos linha a linha, exporte esta ANOVA sozinha:",
      "# o molde novo mostra todo o percurso em R/analise.R.",
      "parametros_anova <-", parametros,
      "resultado_anova <- trilha::trilha_anova(dados, parametros_anova)",
      "tabela_anova <- resultado_anova$tabela",
      "comparacoes_anova <- resultado_anova$comparacoes",
      "metodo_anova <- resultado_anova$metodo_usado",
      "resultado_anova$narrativa"
    )
  }
  c(
    if (isTRUE(incluir_cabecalho)) c(
      "# Código R essencial desta execução.",
      "# Este trecho pode ser executado linha a linha no RStudio."
    ) else NULL,
    if (isTRUE(incluir_carregamento)) c(carregar, "") else NULL,
    Filter(Negate(is.null), codigo)
  )
}

# ---- Labels dos chunks do QMD ----------------------------------------------
# Um chunk chamado `execucao_0001_narrativa` não ajuda ninguém a se localizar no
# arquivo. Os labels passam a dizer a intenção científica: `anova-modelo`,
# `anova-tukey`, `linhas-comprimento-cm-grafico`.

exportacao_slug_chunk <- function(x, padrao = "analise") {
  gsub("_", "-", exportacao_nome_seguro(x, padrao), fixed = TRUE)
}

# Sufixo por componente. `tabela` vira `modelo` na ANOVA porque é a tabela do
# modelo ajustado, e `comparacoes` vira `tukey` pelo nome do método.
exportacao_sufixo_componente <- function(tipo, componente) {
  especificos <- if (identical(tipo, "anova_um_fator")) {
    c(tabela = "modelo", comparacoes = "tukey", descritivos = "resumo-grupos")
  } else if (identical(tipo, "anova_dois_fatores")) {
    c(tabela = "modelo", celulas = "celulas", medias = "medias", efeito = "efeitos",
      comparacoes = "tukey", grafico_combinacoes = "combinacoes")
  } else {
    c(comparacoes = "comparacoes", descritivos = "resumo-grupos")
  }
  if (componente %in% names(especificos)) return(unname(especificos[[componente]]))
  exportacao_slug_chunk(componente, "resultado")
}

# Raiz do label de uma execução: tipo abreviado + a variável que a distingue.
# Duas execuções do gráfico de linhas com Y diferente recebem raízes diferentes.
exportacao_raiz_chunk <- function(execucao) {
  p <- execucao$parametros %||% list()
  partes <- switch(
    as.character(execucao$tipo %||% ""),
    anova_um_fator = c("anova", p$resposta),
    anova_mista_subamostras = c("anova-mista", p$resposta),
    anova_medidas_repetidas = c("anova-repetidas", p$resposta),
    parcelas_subdivididas = c("parcelas", p$resposta),
    friedman = c("friedman", p$resposta),
    anova_dois_fatores = c("anova2", p$resposta),
    ancova = c("ancova", p$resposta),
    grafico_linhas = c("linhas", p$y),
    regressao_linear = c("regressao", p$resposta),
    regressao_logistica = c("regressao-logistica", p$resposta),
    regressao_poisson = c("regressao-poisson", p$resposta),
    regressao_binomial_negativa = c("regressao-binomial-negativa", p$resposta),
    teste_t_one_val = c("teste-t", p$variavel),
    teste_t_two_ind = c("teste-t", p$resposta),
    teste_t_paired = c("teste-t-pareado", p$variavel_1),
    qui_quadrado_variancia = c("qui-quadrado-variancia", p$variavel),
    teste_f_variancias = c("teste-f-variancias", p$resposta),
    estatistica_descritiva = c("descritiva", head(p$variaveis, 1)),
    descricao_exploratoria = c(p$analise, p$variavel, p$outra, p$grupo),
    qui_quadrado = c("qui-quadrado", p$var_row),
    mcnemar = c("mcnemar", p$variavel_1),
    correlacao = c("correlacao", p$variavel_1, p$variavel_2),
    curva = c("curva", p$curva, p$resposta),
    proporcao_duas = c("duas-proporcoes", p$resposta),
    c(exportacao_slug_chunk(execucao$tipo, "analise"))
  )
  partes <- Filter(function(x) length(x) && nzchar(as.character(x)[[1]]), partes)
  exportacao_slug_chunk(paste(unlist(partes), collapse = "-"), "analise")
}

# O Quarto falha com labels repetidos. Esta função resolve as raízes de todas as
# execuções de uma vez e desempata com o ID quando duas coincidem.
exportacao_raizes_chunk <- function(execucoes) {
  ids <- names(execucoes)
  if (is.null(ids) || !length(ids)) return(stats::setNames(character(), character()))
  raizes <- vapply(execucoes, exportacao_raiz_chunk, character(1), USE.NAMES = FALSE)
  duplicadas <- raizes %in% raizes[duplicated(raizes)]
  # exportacao_slug_chunk() trata um nome por chamada; percorrer é mais seguro
  # do que assumir vetorização.
  if (any(duplicadas)) {
    sufixos <- vapply(
      ids[duplicadas], exportacao_slug_chunk, character(1),
      padrao = "execucao", USE.NAMES = FALSE
    )
    raizes[duplicadas] <- paste0(raizes[duplicadas], "-", sufixos)
  }
  stats::setNames(raizes, ids)
}

# Uma linha de comentário por componente, para o trecho dizer o que mostra.
exportacao_comentario_componente <- function(componente, rotulo) {
  frases <- c(
    narrativa = "O texto em português, pronto para o relatório.",
    descritivos = "Resumo por grupo: n, média e desvio padrão.",
    tabela = "A tabela do modelo ajustado.",
    medias = "Médias com letras: letras iguais, sem diferença pelo Tukey.",
    comparacoes = "Comparações par a par: quem difere de quem.",
    grafico = "O gráfico, como apareceu na Trilha.",
    pressupostos = "Os testes de pressupostos do modelo.",
    diagnosticos = "Os gráficos de diagnóstico dos resíduos."
  )
  if (componente %in% names(frases)) return(paste0("# ", frases[[componente]]))
  sprintf("# %s desta análise, como na Trilha.", rotulo)
}

# Nome do trecho (e do chunk) de um componente: `anova-profundidade-m-tukey`.
exportacao_nome_componente <- function(execucao_id, componente,
                                       raiz_chunk = NULL, tipo = NULL) {
  if (is.null(raiz_chunk)) {
    exportacao_slug_chunk(paste(execucao_id, componente), "resultado")
  } else {
    paste0(raiz_chunk, "-", exportacao_sufixo_componente(tipo, componente))
  }
}

# Trecho de um componente: a chamada que mostra a narrativa, uma tabela ou um
# gráfico do resultado. [[ ]] em vez de $: o $ do R completa nomes pela
# metade, e `grafico` poderia virar `grafico_combinacoes` sem ninguém perceber.
# Figuras de estudo exclusivas do HTML para o teste t independente acompanhado.
exportacao_figuras_estudo_t <- list(
  grafico_caixa = "Exploração: distribuição por grupo",
  grafico_residuos = "Diagnóstico: resíduos versus valores ajustados",
  grafico_qq = "Diagnóstico: normalidade dentro de cada grupo",
  grafico_dispersao = "Diagnóstico: dispersão por grupo",
  grafico_influencia = "Diagnóstico: influência das observações"
)

exportacao_trecho_componente <- function(variavel, execucao_id, componente,
                                         raiz_chunk = NULL, tipo = NULL,
                                        execucao = NULL) {
  rotulos <- if (is.null(execucao)) comunicacao_rotulos_saidas else
    comunicacao_rotulos_execucao(execucao)
  rotulo <- as.list(rotulos)[[componente]] %||% exportacao_figuras_estudo_t[[componente]] %||% componente
  nome <- exportacao_nome_componente(execucao_id, componente, raiz_chunk, tipo)
  expressao <- if (identical(componente, "console")) {
    sprintf(
      "cat('```text\\n', paste(%s[[\"console\"]], collapse = '\\n'), '\\n```\\n')",
      variavel
    )
  } else {
    sprintf("trilha_mostrar(%s[[\"%s\"]])", variavel, componente)
  }
  c(
    exportacao_marcador(nome),
    exportacao_comentario_componente(componente, rotulo),
    sprintf("# Usa %s, do trecho %s-resultado.", variavel, raiz_chunk %||% "..."),
    expressao,
    ""
  )
}

# O chunk do componente no relatório: um título de terceiro nível e a casca.
# `results: asis` porque trilha_mostrar() escreve markdown direto.
exportacao_chunk_componente <- function(execucao_id, componente,
                                        raiz_chunk = NULL, tipo = NULL,
                                        execucao = NULL) {
  rotulos <- if (is.null(execucao)) comunicacao_rotulos_saidas else
    comunicacao_rotulos_execucao(execucao)
  rotulo <- as.list(rotulos)[[componente]] %||% exportacao_figuras_estudo_t[[componente]] %||% componente
  nome <- exportacao_nome_componente(execucao_id, componente, raiz_chunk, tipo)
  c(
    sprintf("### %s", rotulo),
    "",
    exportacao_casca_chunk(nome, opcoes = c("#| results: asis",
      if (isTRUE(tipo %in% c("teste_t_two_ind", "regressao_linear")) &&
          componente %in% c("grafico", names(exportacao_figuras_estudo_t)))
        c("#| fig-width: 6", "#| fig-height: 4"))),
    ""
  )
}

# Trecho de apresentação: a análise refeita pela função da Trilha, com os
# parâmetros escritos por extenso. É o que alimenta as tabelas, os gráficos e
# a narrativa do relatório, e não depende de nenhum arquivo de metadados.
exportacao_trecho_resultado <- function(item, raiz, variavel) {
  configuracao <- list(
    tipo = item$tipo,
    titulo = item$titulo,
    parametros = item$parametros %||% list()
  )
  lista <- strsplit(exportacao_lista_r(configuracao, 0L), "\n", fixed = TRUE)[[1]]
  lista[length(lista)] <- paste0(lista[length(lista)], ",")
  c(
    exportacao_marcador(paste0(raiz, "-resultado")),
    "# A mesma análise, agora pela função da Trilha, que devolve narrativa,",
    "# tabelas e gráficos já formatados, com os parâmetros abaixo exatamente como",
    "# você escolheu na tela.",
    sprintf("# Sai %s, o objeto que os trechos de apresentação mostram.", variavel),
    sprintf("%s <- trilha_executar(", variavel),
    paste0("  ", lista),
    "  dados_da_analise",
    ")",
    ""
  )
}

# Tipos cujo código de estudo já foi humanizado e testado de ponta a ponta.
# Só esses rodam de verdade no relatório; os demais ficam como código para
# leitura (eval: false), até ganharem o mesmo tratamento.
exportacao_tipos_com_codigo_vivo <- c(
  "anova_um_fator", "anova_mista_subamostras", "anova_medidas_repetidas", "anova_dois_fatores",
  "parcelas_subdivididas", "friedman", "mcnemar", "correlacao", "curva",
  "qui_quadrado_variancia", "teste_f_variancias", "grafico_linhas", "descricao_exploratoria",
  "proporcao_uma", "proporcao_duas", "qui_quadrado_aderencia",
  "regressao_poisson", "regressao_binomial_negativa"
)

exportacao_codigo_vivo <- function(item) {
  as.character(item$tipo %||% "") %in% exportacao_tipos_com_codigo_vivo
}

# Trecho da análise passo a passo: o código que o aluno escreveria no RStudio.
exportacao_trecho_analise <- function(item, raiz) {
  codigo_estudo <- exportacao_codigo_estudo(
    item, incluir_carregamento = FALSE, incluir_cabecalho = FALSE
  )
  c(
    exportacao_marcador(paste0(raiz, "-analise")),
    "# A análise passo a passo, o que você escreveria no RStudio para fazê-la sem",
    "# a Trilha. Usa dados_da_analise, do trecho anterior.",
    if (exportacao_codigo_vivo(item)) c(
      "# NO RELATÓRIO: roda de verdade, em silêncio (output: false); as saídas",
      "# formatadas vêm do trecho -resultado. Para ver os objetos crus, rode as",
      "# linhas aqui, uma a uma."
    ) else c(
      "# NO RELATÓRIO: este tipo de análise ainda não tem o código passo a passo",
      "# validado, então o chunk fica só para leitura (eval: false); as saídas",
      "# vêm do trecho -resultado."
    ),
    "dados <- dados_da_analise",
    "",
    codigo_estudo,
    ""
  )
}

# Trecho que constrói a base de uma análise.
#
# A Base Compartilhada NÃO é construída aqui: ela vem do trecho tratar. Este
# cuida apenas do salto de um passo até a base derivada.
exportacao_trecho_base <- function(item, raiz, registro_bases) {
  base <- bases_obter(registro_bases, item$base_id)
  if (identical(item$base_tipo, "derivada") && !is.null(base)) {
    receita <- strsplit(
      bases_codigo(base, incluir_print = FALSE), "\n", fixed = TRUE
    )[[1]]
    receita <- exportacao_encadear_preparo(receita, entrada = "dados_analise", saida = base$nome_r)
    receita <- gsub("trat_moda(", "trilha::trilha_moda(", receita, fixed = TRUE)
    return(c(
      exportacao_marcador(paste0(raiz, "-base")),
      "# Constrói a base desta análise num salto só a partir de dados_analise, com",
      "# a receita registrada na Trilha. Sai dados_da_analise, lido adiante.",
      receita,
      sprintf("dados_da_analise <- %s", base$nome_r),
      "# Se alterar esta receita, confira a base antes de salvar e renderizar:",
      sprintf('# saveRDS(dados_da_analise, here("dados", "processados", "%s"))', exportacao_rds_base(item)),
      ""
    ))
  }
  c(
    exportacao_marcador(paste0(raiz, "-base")),
    "# Esta análise usa a própria Base Compartilhada, sem preparo adicional.",
    "# Sai dados_da_analise, lido pelos trechos seguintes.",
    "dados_da_analise <- dados_analise",
    ""
  )
}

# Os IDs das derivadas são únicos e estáveis, inclusive se os nomes se parecem.
exportacao_rds_base <- function(item) {
  if (identical(item$base_tipo, "derivada")) {
    paste0(exportacao_nome_seguro(item$base_id), ".rds")
  } else "base_compartilhada.rds"
}

exportacao_trecho_carregar_base <- function(item = NULL, raiz = NULL) {
  if (is.null(item)) return(c(
    exportacao_marcador("carregar-compartilhada"),
    "# O relatório lê a base preparada; a receita completa fica acima, para estudo.",
    "# Depois de alterar o preparo, confira os dados e salve o RDS para adotá-los:",
    '# saveRDS(dados_analise, here("dados", "processados", "base_compartilhada.rds"))',
    'dados_analise <- readRDS(here("dados", "processados", "base_compartilhada.rds"))', ""
  ))
  arquivo <- exportacao_rds_base(item)
  c(exportacao_marcador(paste0(raiz, "-carregar-base")),
    "# O Render começa pela base já preparada, preservando os tipos das colunas.",
    "# Para adotar uma mudança na receita acima, confira os dados e execute:",
    sprintf('# saveRDS(dados_da_analise, here("dados", "processados", "%s"))', arquivo),
    sprintf('dados_da_analise <- readRDS(here("dados", "processados", "%s"))', arquivo), "")
}

# ---- O script: R/analise.R ---------------------------------------------------
# Cabeçalho na voz do EAPACaderno, depois os trechos na ordem do relatório.

exportacao_cabecalho_script <- function(nome_projeto) {
  c(
    sprintf("# %s — a análise, comentada ----", nome_projeto),
    "#",
    "# Este script é o código do relatório (relatorios/relatorio.qmd) com as",
    "# explicações que o relatório não mostra. Aqui se aprende; lá se apresenta.",
    "# Foi gerado pela Trilha a partir do que você fez na tela: cada análise",
    "# aparece em código R, passo a passo, para você ler, rodar e adaptar.",
    "#",
    "# COMO RODAR",
    "# Reinicie o R (Session > Restart R) e execute as linhas em ordem, com",
    "# Ctrl+Enter; o resultado aparece no Console, no Plots ou no Viewer.",
    "# Ctrl+Shift+O abre o menu de seções e lista todos os trechos.",
    "#",
    "# SCRIPT E RELATÓRIO",
    "# Cada trecho começa com um marcador \"## ---- nome ----\", e no relatório a",
    "# primeira linha de cada chunk diz de quais trechos ele vem (\"# fonte: ...\").",
    "# O código se edita aqui, nunca no relatório; depois rode o chunk \"atualizar\"",
    "# do relatório, que copia o código sem os comentários. Se algo ficar diferente,",
    "# o Render para e avisa qual chunk está defasado.",
    "#",
    "# PEQUENO VOCABULÁRIO",
    "# <- guarda um resultado em um objeto; |> passa o resultado à próxima função.",
    "# mutate()/summarise() criam colunas; filter() escolhe linhas; select() colunas.",
    "# ~ escreve uma relação em modelos; $ e [[ ]] acessam um componente nomeado.",
    "# NA indica ausência de dado, não zero.",
    "#",
    "# O CAMINHO DOS DADOS",
    "# importar -> tratar (a Base Compartilhada, dados_analise) -> por análise:",
    "# leitura do RDS, análise passo a passo e apresentação dos resultados.",
    "# Na ANOVA, modelo, pressupostos e Tukey ficam em trechos separados.",
    "#",
    "# SEGURANÇA E REPRODUÇÃO",
    "# O trecho instalar só instala o que falta; dar Source no script inteiro",
    "# instala pacotes ausentes, o que é aceitável, mas leva tempo e pede internet.",
    "# A planilha bruta nunca é alterada; a conferência do trecho tratar compara",
    "# a base reconstruída com a fotografia exportada pela Trilha.",
    "# Não use Source como substituto de Render: o script não produz HTML/DOCX.",
    "#",
    "",
    ""
  )
}

# ---- Caminho dedicado: ANOVA de um fator (modelo EAPACaderno, CRAN puro) -----
# Quando a exportacao e uma unica ANOVA de um fator, o script e o relatorio saem
# de arquivos-modelo em templates/anova_um_fator/, com os marcadores trocados
# pelos nomes reais (planilha, aba, resposta, fator). O restante do fluxo (copiar
# templates e sincronizar os chunks) é compartilhado. O código comentado do
# script alimenta o relatório; a ANOVA isolada dispensa a pasta metadados.
exportacao_execucoes_incluidas <- function(manifesto) {
  Filter(function(x) isTRUE(x$incluir_word), manifesto$execucoes %||% list())
}

# Cliques repetidos em versões anteriores podem ter guardado a mesma análise.
# Só reúne cópias exatas: outras bases, parâmetros ou escolhas editoriais ficam.
exportacao_sem_execucoes_repetidas <- function(manifesto) {
  campos <- c("tipo", "titulo", "parametros", "base_id", "base_tipo", "base_objeto",
    "base_versao_receita", "revisao_origem", "codigo_r", "incluir_word", "saidas_word",
    "estado_dependencia")
  vistos <- list()
  manter <- vapply(manifesto$execucoes %||% list(), function(item) {
    chave <- item[campos]
    if (any(vapply(vistos, identical, logical(1), chave))) return(FALSE)
    vistos[[length(vistos) + 1L]] <<- chave
    TRUE
  }, logical(1))
  manifesto$execucoes <- manifesto$execucoes[manter]
  manifesto$total_execucoes <- length(manifesto$execucoes)
  manifesto$total_word <- length(exportacao_execucoes_incluidas(manifesto))
  manifesto
}

exportacao_anova_simples <- function(manifesto) {
  itens <- manifesto$execucoes %||% list()
  inc <- exportacao_execucoes_incluidas(manifesto)
  # Como os seletores de regressão e teste t: uma única execução, incluída no
  # Word, do tipo migrado. O isTRUE() é redundante (length(inc) == 1L já exige
  # a marcação), mas mantém os três seletores com a mesma forma de ler.
  length(itens) == 1L && length(inc) == 1L &&
    isTRUE(itens[[1]]$incluir_word) &&
    identical(as.character(inc[[1]]$tipo %||% ""), "anova_um_fator")
}

# A função de datas mora no pacote Trilha. Retira somente sua
# definição dos blocos registrados, preservando chamadas e demais operações.
# Usa as linhas da expressão R, inclusive em receitas salvas antes deste ajuste.
exportacao_preparo_sem_funcao_data <- function(codigo) {
  linhas <- strsplit(paste(codigo, collapse = "\n"), "\n", fixed = TRUE)[[1]]
  expressoes <- parse(text = linhas, keep.source = TRUE)
  referencias <- attr(expressoes, "srcref")
  remover <- integer()
  for (i in seq_along(expressoes)) {
    x <- expressoes[[i]]
    if (is.call(x) && identical(x[[1]], as.name("<-")) &&
        identical(x[[2]], as.name("converter_data")) &&
        is.call(x[[3]]) && identical(x[[3]][[1]], as.name("function"))) {
      inicio <- referencias[[i]][1]
      # Leva junto apenas o cabeçalho explicativo imediatamente anterior.
      while (inicio > 1L && grepl("^\\s*(#|$)", linhas[inicio - 1L]) &&
             !grepl("^## ---- ", linhas[inicio - 1L])) inicio <- inicio - 1L
      remover <- c(remover, seq.int(inicio, referencias[[i]][3]))
    }
  }
  if (length(remover)) linhas <- linhas[-unique(remover)]
  # Atualiza também receitas guardadas quando a função viajava no script.
  gsub("\\bconverter_data\\s*\\(", "trilha::converter_datas(", linhas)
}

# As edições de variáveis já trazem código que parte da base corrente.
# Cada confirmação deve alimentar a próxima, em vez de apenas imprimir a prévia.
exportacao_organizacao_anova <- function(base_externa) {
  if (!is.null(base_externa$codigo_sequencial)) return(base_externa$codigo_sequencial)
  codigo <- trimws(as.character(base_externa$codigo %||% ""))
  if (!nzchar(codigo)) return(character())
  expressoes <- tryCatch(parse(text = codigo), error = function(e) NULL)
  if (!length(expressoes)) return(NULL)
  organizacao <- vapply(expressoes, function(x) {
    is.call(x) && (
      (identical(x[[1]], as.name("<-")) && identical(x[[2]], as.name("dados_organizados"))) ||
      identical(x, quote(print(dados_organizados)))
    )
  }, logical(1))
  if (!all(organizacao) ||
      !identical(expressoes[[length(expressoes)]], quote(print(dados_organizados)))) return(NULL)
  linhas <- strsplit(codigo, "\n", fixed = TRUE)[[1]]
  linhas[trimws(linhas) == "print(dados_organizados)"] <- "dados <- dados_organizados"
  linhas
}

exportacao_anova_usa_base_resolvida <- function(base_externa) {
  isTRUE(base_externa$usar_snapshot_anova) ||
    is.null(exportacao_organizacao_anova(base_externa))
}

# A mesma receita de importação alimenta a ANOVA e o exportador geral.
exportacao_preparo_importacao <- function(import_info = list()) {
  texto_r <- function(x) encodeString(as.character(x), quote = '"')
  coluna_r <- function(x) if (identical(make.names(x), x)) x else encodeString(x, quote = "`")
  vetor_r <- function(x) paste0("c(", paste(texto_r(x), collapse = ", "), ")")
  linhas <- "dados <- dados_brutos"
  preparo <- import_info$preparo_importacao %||% list()
  if ("Date" %in% unlist(preparo$tipos)) linhas <- c(preparo_codigo_data(), "", linhas)
  colunas <- preparo$colunas %||% character()
  if (length(colunas) && !identical(colunas, preparo$colunas_originais)) linhas <- c(linhas,
    "# Colunas escolhidas na importação.",
    sprintf("dados <- dados |> dplyr::select(dplyr::all_of(%s))", vetor_r(colunas)))
  for (nome in names(preparo$recodificacoes)) {
    if (length(colunas) && !nome %in% colunas) next
    mapa <- unlist(preparo$recodificacoes[[nome]])
    if (!length(mapa)) next
    pares <- paste(paste0(texto_r(names(mapa)), " = ", texto_r(unname(mapa))), collapse = ", ")
    col <- coluna_r(nome)
    linhas <- c(linhas, paste("# Recodificação de", nome),
      sprintf("dados <- dados |> dplyr::mutate(%s = dplyr::recode(as.character(%s), %s))", col, col, pares))
  }
  for (nome in names(preparo$tipos)) {
    if (length(colunas) && !nome %in% colunas) next
    # Evita reconverter colunas que já chegaram no tipo solicitado.
    original <- preparo$classes_originais[[nome]]
    if (identical(original, preparo$tipos[[nome]]) &&
        !length(preparo$recodificacoes[[nome]])) next
    col <- coluna_r(nome)
    expr <- switch(preparo$tipos[[nome]],
      numeric = sprintf('as.numeric(gsub(",", ".", as.character(%s), fixed = TRUE))', col),
      integer = sprintf('as.integer(gsub(",", ".", as.character(%s), fixed = TRUE))', col),
      factor = sprintf("factor(%s)", col), character = sprintf("as.character(%s)", col),
      logical = sprintf("as.logical(%s)", col), Date = sprintf("trilha::converter_datas(%s)", col), NULL)
    if (!is.null(expr)) linhas <- c(linhas, sprintf("dados <- dados |> dplyr::mutate(%s = %s)", col, expr))
  }
  for (nome in names(preparo$filtros_niveis)) {
    manter <- preparo$filtros_niveis[[nome]]
    if (length(colunas) && !nome %in% colunas) next
    if (!length(manter) || !identical(preparo$tipos[[nome]], "factor")) next
    linhas <- c(linhas, paste("# Níveis selecionados de", nome),
      sprintf("dados <- dados |> dplyr::filter(%s %%in%% %s)", coluna_r(nome), vetor_r(manter)))
  }
  for (nome in names(preparo$filtros_faixas)) {
    faixa <- preparo$filtros_faixas[[nome]]
    if (length(colunas) && !nome %in% colunas) next
    if (length(faixa) != 2L || !preparo$tipos[[nome]] %in% c("numeric", "integer")) next
    col <- coluna_r(nome)
    linhas <- c(linhas, paste("# Faixa selecionada de", nome),
      sprintf("dados <- dados |> dplyr::filter(%s >= %s, %s <= %s)",
              col, format(faixa[1], digits = 17, decimal.mark = "."),
              col, format(faixa[2], digits = 17, decimal.mark = ".")))
  }
  for (nome in names(preparo$renomes)) {
    if (length(colunas) && !nome %in% colunas) next
    novo <- unname(preparo$renomes[[nome]])
    if (!identical(nome, novo)) linhas <- c(linhas,
      sprintf("dados <- dados |> dplyr::rename(%s = %s)", coluna_r(novo), coluna_r(nome)))
  }
  linhas
}

# Enxuga somente sequências de transformações conhecidas, sem alterar a receita.
# Operações com lógica própria (if, for, funções, contingência) ficam como vieram.
exportacao_encadear_preparo <- function(linhas, entrada = "dados_brutos", saida = "dados") {
  expressoes <- tryCatch(parse(text = linhas), error = function(e) NULL)
  if (!length(expressoes)) return(linhas)
  aliases <- unique(c(entrada, saida, "dados", "dados_brutos", "dados_organizados", "dados_arrumados", "base_resolvida",
               "dados_analise", "base_compartilhada"))
  pacotes <- character()
  # group_by() e summarise() vêm do Agrupar e sumarizar: resumem cada grupo
  # numa linha (as médias das células de um DQL, por exemplo).
  funcoes_dplyr <- c("select", "rename", "mutate", "filter", "arrange", "distinct",
                     "group_by", "summarise")
  funcoes_tidyr <- c("drop_na", "pivot_longer", "pivot_wider", "separate_wider_delim", "extract")
  receitas <- list()
  receitas[[entrada]] <- list(origem = entrada, passos = list())
  reconhecer <- function(x) {
    if (is.symbol(x)) return(receitas[[as.character(x)]])
    if (!is.call(x) || length(x) < 2L) return(NULL)
    funcao <- paste(deparse(x[[1]]), collapse = "")
    permitidas <- c(paste0("dplyr::", funcoes_dplyr), paste0("tidyr::", funcoes_tidyr),
      funcoes_dplyr, funcoes_tidyr, "as.data.frame")
    if (!funcao %in% permitidas) return(NULL)
    anterior <- reconhecer(x[[2]])
    if (is.null(anterior)) return(NULL)
    argumentos <- as.list(x)[-(1:2)]
    if (any(vapply(argumentos, function(a) any(all.names(a) %in% aliases), logical(1)))) return(NULL)
    passo <- as.call(c(list(x[[1]]), argumentos))
    if (funcao %in% c(funcoes_dplyr, funcoes_tidyr)) {
      pacote <- if (funcao %in% funcoes_dplyr) "dplyr" else "tidyr"
      passo[[1]] <- as.call(list(as.name("::"), as.name(pacote), as.name(funcao)))
    }
    anterior$passos <- c(anterior$passos, list(passo))
    anterior
  }
  for (x in expressoes) {
    # A seleção de medidas do empilhamento é um vetor literal, independente
    # dos dados. Conserva essa configuração antes da cadeia, sem movê-la da IDE.
    if (is.call(x) && identical(x[[1]], as.name("<-")) &&
        identical(x[[2]], as.name("cols_medida")) && is.call(x[[3]]) &&
        identical(x[[3]][[1]], as.name("c")) &&
        all(vapply(as.list(x[[3]])[-1L], is.character, logical(1)))) {
      if (any(grepl("^cols_medida <-", pacotes))) return(linhas)
      pacotes <- c(pacotes, deparse(x))
      next
    }
    if (is.call(x) && identical(x[[1]], as.name("library")) && length(x) == 2L &&
        as.character(x[[2]]) %in% c("dplyr", "tidyr")) {
      pacotes <- unique(c(pacotes, deparse(x)))
      next
    }
    if (!is.call(x) || !identical(x[[1]], as.name("<-")) ||
        !is.symbol(x[[2]]) || !as.character(x[[2]]) %in% aliases) return(linhas)
    receita <- reconhecer(x[[3]])
    if (is.null(receita)) return(linhas)
    receitas[[as.character(x[[2]])]] <- receita
  }
  receita <- receitas[[saida]]
  if (is.null(receita)) return(linhas)
  descricoes <- grep("^# (Etapa |Manter |Renomear |Definir |Colunas |Recodifica|Níveis |Faixa )", linhas, value = TRUE)
  if (any(grepl("^# Etapa ", descricoes))) descricoes <- grep("^# Etapa ", descricoes, value = TRUE)
  comentar <- function(x) {
    funcao <- sub("^.*::", "", paste(deparse(x[[1]]), collapse = ""))
    args <- as.list(x)[-1L]
    nomes <- names(args)
    colunas <- paste(nomes[nzchar(nomes)], collapse = ", ")
    switch(funcao,
      select = "Mantém as colunas indicadas, na ordem escolhida.",
      rename = "Renomeia as colunas: nome novo = nome anterior.",
      mutate = {
        fator <- length(args) == 1L && is.call(args[[1]]) &&
          as.character(args[[1]][[1]])[1] %in% c("as.factor", "factor")
        if (fator && nzchar(colunas)) paste0("Define ", colunas, " como fator (categorias).")
        else if (nzchar(colunas)) paste0("Calcula ou transforma: ", colunas, ".")
        else "Aplica a transformação às colunas selecionadas."
      },
      filter = "Mantém somente as linhas que atendem à condição.",
      arrange = "Ordena as linhas pelas variáveis indicadas.",
      group_by = "Agrupa as linhas pelas variáveis indicadas.",
      summarise = "Resume cada grupo numa linha, com as medidas indicadas.",
      distinct = "Remove repetições conforme as colunas indicadas.",
      drop_na = "Remove linhas com valores ausentes nas colunas indicadas.",
      pivot_longer = "Empilha as colunas de medidas em linhas.",
      pivot_wider = "Distribui os valores em novas colunas.",
      separate_wider_delim = "Separa a coluna usando o delimitador escolhido.",
      extract = "Extrai as partes do texto para as colunas indicadas.",
      as.data.frame = "Mantém a base no formato data.frame.")
  }
  passos <- unlist(lapply(seq_along(receita$passos), function(i) {
    x <- receita$passos[[i]]
    # deparse() quebra as chamadas longas e deixa um espaço no fim da linha.
    codigo <- sub(" +$", "", deparse(x, width.cutoff = 90L))
    if (i < length(receita$passos)) codigo[length(codigo)] <- paste0(tail(codigo, 1L), " |>")
    c(paste0("  # ", comentar(x)), paste0("  ", codigo))
  }), use.names = FALSE)
  c(pacotes, descricoes, if (length(descricoes)) "",
    paste0("# Parte de ", receita$origem, " e guarda o resultado em ", saida, "."),
    if (length(passos)) c(paste0(saida, " <- ", receita$origem, " |>"), passos)
    else paste0(saida, " <- ", receita$origem), "")
}

# Preparo em R comum: as escolhas da importação, a trilha e o ramo da análise.
exportacao_preparo_anova <- function(manifesto, import_info = list(), pipeline = list(),
                                      registro_bases = list(), base_externa = NULL) {
  linhas <- exportacao_preparo_importacao(import_info)
  etapas_codigo <- function(etapas) {
    codigo <- character()
    for (etapa in etapas %||% list()) {
      if (!isTRUE(etapa$ativa)) next
      tratamento <- tratamentos[[etapa$tipo]]
      if (is.null(tratamento)) stop("Há um tratamento sem gerador de código na trilha.", call. = FALSE)
      codigo <- c(codigo, paste0("# ", tratamento$rotulo(etapa$params)), tratamento$codigo(etapa$params))
    }
    codigo
  }
  if (exportacao_anova_usa_base_resolvida(base_externa)) {
    # A fotografia é anterior à trilha: os tratamentos abaixo rodam uma só vez.
    linhas <- c(
      "# Partimos da base preparada e salva pela Trilha antes dos tratamentos.",
      "# Para refazer essas operações a partir do Excel, adapte o registro abaixo.",
      "dados <- base_resolvida",
      "# Registro das operações anteriores, mantido como referência:",
      paste0("# > ", strsplit(base_externa$codigo %||% "", "\n", fixed = TRUE)[[1]])
    )
  } else {
    sequencia <- exportacao_organizacao_anova(base_externa)
    linhas <- c(linhas, if (length(sequencia)) c("library(dplyr)", "library(tidyr)", sequencia))
  }
  linhas <- exportacao_encadear_preparo(
    c(linhas, etapas_codigo(pipeline), "base_compartilhada <- dados"),
    saida = "base_compartilhada")
  linhas <- c(linhas, "dados <- base_compartilhada")
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  if (identical(item$base_tipo, "derivada")) {
    base <- Filter(function(x) identical(x$id, item$base_id), registro_bases)
    if (length(base) != 1L) stop("A base derivada desta ANOVA não foi encontrada.", call. = FALSE)
    ramo <- c("dados <- base_compartilhada", etapas_codigo(base[[1]]$etapas))
    linhas <- c(linhas, "# Preparo específico da base escolhida para a ANOVA.",
      exportacao_encadear_preparo(ramo, entrada = "base_compartilhada", saida = "dados"))
  }
  gsub("trat_moda(", "trilha::trilha_moda(", linhas, fixed = TRUE)
}

# Duas bases com as mesmas colunas, linhas e valores; um fator vale o seu texto.
exportacao_bases_iguais <- function(a, b) {
  a <- as.data.frame(a); b <- as.data.frame(b)
  if (!identical(names(a), names(b)) || nrow(a) != nrow(b)) return(FALSE)
  all(vapply(names(a), function(nome) {
    x <- a[[nome]]; y <- b[[nome]]
    if (is.factor(x)) x <- as.character(x)
    if (is.factor(y)) y <- as.character(y)
    isTRUE(all.equal(x, y, check.attributes = FALSE, tolerance = 1e-8))
  }, logical(1)))
}

# Confere ainda na IDE, antes do ZIP, sem acrescentar manutenção ao projeto.
exportacao_conferir_preparo_anova <- function(codigo, dados_brutos, dados_analise,
                                               manifesto, cache_bases, base_resolvida = NULL) {
  ambiente <- new.env(parent = asNamespace("stats"))
  ambiente$dados_brutos <- as.data.frame(dados_brutos)
  ambiente$base_resolvida <- as.data.frame(base_resolvida)
  tryCatch(eval(parse(text = codigo), envir = ambiente), error = function(e) {
    stop(paste("O preparo não pôde ser reproduzido em R:", conditionMessage(e)), call. = FALSE)
  })
  iguais <- exportacao_bases_iguais
  if (!iguais(ambiente$base_compartilhada, dados_analise)) {
    stop(paste("O preparo exportado não reproduziu a base compartilhada da IDE.",
               "Confira os filtros e a tipagem; a exportação foi interrompida para não gerar resultados diferentes."), call. = FALSE)
  }
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  if (identical(item$base_tipo, "derivada")) {
    esperada <- cache_bases[[item$base_id]]$df
    if (is.null(esperada) || !iguais(ambiente$dados, esperada)) {
      stop("O preparo exportado não reproduziu a base derivada desta análise. Atualize a base e execute a análise novamente.", call. = FALSE)
    }
  }
  invisible(TRUE)
}

exportacao_modelo_anova <- function(arquivo, manifesto, import_info,
                                    templates_dir = "templates", pipeline = list(),
                                    registro_bases = list(), base_externa = NULL) {
  item     <- exportacao_execucoes_incluidas(manifesto)[[1]]
  resposta <- as.character(item$parametros$resposta %||% "resposta")
  fator    <- as.character(item$parametros$fator %||% "grupo")
  identificacao <- exportacao_identificacao_documento(
    manifesto$secoes_globais %||% list(),
    as.character(item$titulo %||% "Analise de variancia"), "ANOVA de um fator"
  )
  titulo <- identificacao$titulo
  # Os rótulos mudam a apresentação; os nomes das colunas continuam no código.
  rotulo_x <- as.character(item$parametros$rotulo_x %||% "")
  rotulo_y <- as.character(item$parametros$rotulo_y %||% "")
  if (!nzchar(trimws(rotulo_x))) rotulo_x <- fator
  if (!nzchar(trimws(rotulo_y))) rotulo_y <- resposta
  planilha <- exportacao_nome_planilha(import_info)
  aba      <- exportacao_aba_planilha(import_info)
  confianca <- as.numeric(item$parametros$nivel_confianca %||% 0.95)
  if (length(confianca) != 1L || !is.finite(confianca) || confianca <= 0 || confianca >= 1)
    stop("O nível de confiança deve estar entre zero e um.", call. = FALSE)
  nome_r <- function(x) if (identical(make.names(x), x)) x else encodeString(x, quote = "`")
  titulo_grafico <- as.character(item$parametros$titulo_grafico %||% "")
  codigo_preparo <- exportacao_preparo_anova(manifesto, import_info, pipeline, registro_bases, base_externa)
  codigo_preparo <- exportacao_preparo_sem_funcao_data(codigo_preparo)
  usa_base_salva <- exportacao_anova_usa_base_resolvida(base_externa)
  if (usa_base_salva) codigo_preparo <- c(
    'base_resolvida <- as.data.frame(readRDS(here("dados", "processados", "base_resolvida.rds")))',
    codigo_preparo
  )

  linhas <- readLines(file.path(templates_dir, "anova_um_fator", arquivo),
                       encoding = "UTF-8", warn = FALSE)
  troca <- c("{{RESPOSTA}}" = resposta, "{{FATOR}}" = fator,
             "{{BASE_RDS}}" = encodeString(exportacao_rds_base(item), quote = '"'),
             "{{PLANILHA}}" = planilha, "{{ABA}}" = aba, "{{TITULO}}" = titulo,
             "{{ARQUIVO_ORIGEM}}" = exportacao_arquivo_origem(import_info, planilha),
             "{{TITULO_YAML}}" = exportacao_yaml_texto(titulo),
             "{{SUBTITULO_YAML}}" = exportacao_yaml_texto(identificacao$subtitulo),
             "{{AUTORES_YAML}}" = paste(identificacao$autores_yaml, collapse = "\n"),
             "{{DESCRICAO_PREPARO}}" = if (usa_base_salva)
               paste("O preparo utiliza a base reorganizada e salva na Trilha, seguida dos tratamentos registrados.",
                     "A planilha original é preservada. As operações que produziram a base salva ficam documentadas no código.") else
               paste("O preparo reproduz as escolhas de importação, as edições de variáveis e os tratamentos registrados.",
                     "A planilha de entrada é preservada."),
             "{{ROTULO_X_R}}" = encodeString(rotulo_x, quote = '"'),
             "{{ROTULO_Y_R}}" = encodeString(rotulo_y, quote = '"'),
             "{{FATOR_R}}" = nome_r(fator), "{{RESPOSTA_R}}" = nome_r(resposta),
             "{{FATOR_STRING}}" = encodeString(fator, quote = '"'),
             "{{RESPOSTA_STRING}}" = encodeString(resposta, quote = '"'),
             "{{PLANILHA_R}}" = encodeString(planilha, quote = '"'),
             "{{ABA_R}}" = encodeString(aba, quote = '"'),
             "{{NIVEL_CONFIANCA}}" = format(confianca, digits = 15, decimal.mark = "."),
             "{{IC_PERCENTUAL}}" = format(100 * confianca, trim = TRUE, decimal.mark = ","),
             "{{TITULO_GRAFICO_R}}" = if (nzchar(trimws(titulo_grafico))) encodeString(titulo_grafico, quote = '"') else "NULL")
  for (marcador in names(troca)) {
    linhas <- gsub(marcador, troca[[marcador]], linhas, fixed = TRUE)
  }
  if (identical(arquivo, "analise.R")) {
    instalar <- which(linhas == "{{INSTALAR}}")
    if (length(instalar) != 1L) stop("Confira o marcador de instalação no modelo ANOVA.", call. = FALSE)
    linhas <- c(head(linhas, instalar - 1L), exportacao_trecho_instalar(),
                tail(linhas, length(linhas) - instalar))
    posicao <- which(linhas == "{{PREPARO}}")
    if (length(posicao) != 1L) stop("Confira o marcador de preparo no modelo ANOVA.", call. = FALSE)
    linhas <- c(head(linhas, posicao - 1L), codigo_preparo, tail(linhas, length(linhas) - posicao))
  }
  if (identical(arquivo, "analise.R") &&
      (!identical(make.names(fator), fator) || !identical(make.names(resposta), resposta))) {
    posicao <- grep("^tukey <- TukeyHSD", linhas)
    codigo_tukey <- c(
      "# Nomes auxiliares permitem usar cabeçalhos de Excel com espaços no Tukey e nas letras.",
      sprintf("dados_tukey <- data.frame(resposta = dados$%s, grupo = dados$%s)", nome_r(resposta), nome_r(fator)),
      "modelo_tukey <- aov(resposta ~ grupo, data = dados_tukey)",
      "tukey <- TukeyHSD(modelo_tukey, conf.level = nivel_confianca)"
    )
    linhas <- c(head(linhas, posicao - 1L), codigo_tukey, tail(linhas, length(linhas) - posicao))
    posicao_letras <- grep("^letras <- multcompView::multcompLetters4", linhas)
    linhas[posicao_letras] <- "letras <- multcompView::multcompLetters4(modelo_tukey, tukey)$grupo$Letters"
  }
  if (identical(arquivo, "relatorio.qmd")) {
    # Os campos preenchidos substituem a orientação inicial de cada seção.
    # Métodos gerais complementam a descrição estatística, que fica no modelo.
    globais <- manifesto$secoes_globais %||% list()
    for (campo in c("introducao", "metodos", "discussao", "conclusao")) {
      inicio <- which(linhas == paste0("<!-- inicio-", campo, " -->"))
      fim <- which(linhas == paste0("<!-- fim-", campo, " -->"))
      if (length(inicio) != 1L || length(fim) != 1L || fim <= inicio) {
        stop(sprintf("Confira os delimitadores da seção '%s' no modelo ANOVA.", campo), call. = FALSE)
      }
      texto <- paste(as.character(globais[[campo]] %||% ""), collapse = "\n")
      conteudo <- if (nzchar(trimws(texto))) {
        strsplit(gsub("\r\n?", "\n", texto), "\n", fixed = TRUE)[[1]]
      } else if (fim > inicio + 1L) {
        linhas[seq.int(inicio + 1L, fim - 1L)]
      } else character()
      linhas <- c(head(linhas, inicio - 1L), conteudo, tail(linhas, length(linhas) - fim))
    }
  }
  linhas
}

# A ANOVA usa os mesmos trechos didáticos tanto sozinha quanto acompanhada.
# Apenas os nomes dos chunks mudam, para distinguir as execuções no documento.
exportacao_anova_trechos <- function(item, raiz, import_info, templates_dir) {
  item$incluir_word <- TRUE
  # Aqui só precisamos dos trechos posteriores à leitura da base; a receita
  # real é gerada uma vez no preparo do projeto e no ramo de cada análise.
  modelo_item <- item
  modelo_item$base_tipo <- "compartilhada"
  manifesto <- list(execucoes = list(modelo_item))
  script <- exportacao_modelo_anova("analise.R", manifesto, import_info, templates_dir)
  qmd <- exportacao_modelo_anova("relatorio.qmd", manifesto, import_info, templates_dir)
  script <- script[seq.int(match("## ---- carregar-bases ----", script),
    match("## ---- fim-do-codigo ----", script) - 1L)]
  script <- sub('"base_compartilhada.rds"',
    encodeString(exportacao_rds_base(item), quote = '"'), script, fixed = TRUE)
  script <- append(script, sprintf("nivel_confianca <- %s",
    format(item$parametros$nivel_confianca %||% .95, digits = 15, decimal.mark = ".")), after = 1L)
  script <- c(script, "## ---- tbl-comparacoes ----",
    "# Diferenças entre pares, intervalos de confiança e p-valores ajustados.",
    "tabela_tukey <- as.data.frame(tukey[[1]])",
    "tabela_tukey$Comparacao <- rownames(tabela_tukey)",
    "tabela_tukey |> dplyr::select(Comparacao, dplyr::everything()) |> flextable_ocean()", "")
  nome <- function(x) {
    if (grepl("^(tbl|fig)-", x)) sub("^(tbl|fig)-", paste0("\\1-", raiz, "-"), x)
    else paste0(raiz, "-", x)
  }
  marcas <- grep("^## ---- .* ----$", script)
  originais <- sub("^## ---- (.*) ----$", "\\1", script[marcas])
  script[marcas] <- paste0("## ---- ", vapply(originais, nome, character(1)), " ----")
  list(script = script, qmd = qmd, nome = nome)
}

exportacao_qmd_anova_acompanhada <- function(item, raiz, import_info, templates_dir) {
  modelo <- exportacao_anova_trechos(item, raiz, import_info, templates_dir)
  nome <- modelo$nome
  qmd <- modelo$qmd
  chunk <- function(rotulo, fonte = rotulo, opcoes = NULL) {
    exportacao_casca_chunk(nome(rotulo), fontes = nome(fonte), opcoes = opcoes)
  }
  apresentacao <- function(rotulo) {
    pos <- match(paste0("#| label: ", rotulo), qmd)
    fim <- pos + match("```", qmd[seq.int(pos + 1L, length(qmd))])
    opcoes <- grep("^#\\| (fig-|tbl-)", qmd[seq.int(pos, fim)], value = TRUE)
    chunk(rotulo, opcoes = opcoes)
  }
  linhas <- c(paste0("## ", item$titulo), "",
    sprintf("Base utilizada: `%s`.", item$base_objeto), "",
    chunk("carregar-bases", opcoes = "#| output: false"), "",
    chunk("preparo", "preparar-analise", "#| output: false"), "",
    chunk("analise-modelo", "analisar", "#| output: false"), "",
    chunk("analise-pressupostos", "analisar-pressupostos", "#| output: false"), "",
    chunk("analise-tukey", "analisar-tukey", "#| output: false"), "",
    chunk("analise-texto", "preparar-resultados-texto", "#| output: false"), "")
  for (componente in item$saidas_word) {
    trecho <- switch(componente,
      narrativa = {
        inicio <- match("`r frase_anova`", qmd)
        fim <- grep("^A @tbl-anova", qmd)[1] - 1L
        c("### Análise de variância", "", qmd[seq.int(inicio, fim)])
      },
      descritivos = c("### Resumo por grupo", "", apresentacao("tbl-resumo")),
      tabela = apresentacao("tbl-anova"),
      comparacoes = c("### Comparações de Tukey", "", chunk("tbl-comparacoes",
        opcoes = '#| tbl-cap: "Comparações entre pares pelo teste de Tukey."')),
      grafico = apresentacao("fig-barras"),
      pressupostos = {
        inicio <- match("## Testes dos pressupostos {.unnumbered}", qmd)
        fim <- match("## Diagnóstico do modelo {.unnumbered}", qmd) - 1L
        c('::::: {.content-visible when-format="html"}',
          sub("^## ", "### ", qmd[seq.int(inicio, fim)]), ":::::")
      },
      diagnosticos = {
        inicio <- match("## Diagnóstico do modelo {.unnumbered}", qmd)
        fim <- inicio + match(":::::", qmd[seq.int(inicio + 1L, length(qmd))]) - 1L
        trecho <- qmd[seq.int(inicio, fim)]
        for (rotulo in c("diagnostico-variancia", "diagnostico-normalidade")) {
          trecho <- sub(paste0("#| label: ", rotulo), paste0("#| label: ", nome(rotulo)), trecho, fixed = TRUE)
          trecho <- sub(paste0("# fonte: ", rotulo), paste0("# fonte: ", nome(rotulo)), trecho, fixed = TRUE)
        }
        c('::::: {.content-visible when-format="html"}', sub("^## ", "### ", trecho), ":::::")
      }, character())
    linhas <- c(linhas, trecho, "")
  }
  linhas
}

# A reta simples tem um roteiro explícito, como a ANOVA, também quando faz
# parte de um relatório com várias análises. Retas por grupo conservam sua rota.
exportacao_regressao_simples <- function(item) {
  identical(item$tipo, "regressao_linear") &&
    !(isTRUE(item$parametros$regressao_por_grupo) &&
      !identical(item$parametros$grupo %||% "none", "none"))
}

exportacao_regressao_trechos <- function(item, raiz, templates_dir = "templates") {
  p <- item$parametros
  linhas <- readLines(file.path(templates_dir, "regressao_linear", "analise.R"),
    encoding = "UTF-8", warn = FALSE)
  formula <- paste(deparse(call("~", as.name(p$resposta), as.name(p$preditor))), collapse = " ")
  # Os rótulos mudam a apresentação; os nomes das colunas seguem no código.
  rotulo_resposta <- as.character(p$rotulo_resposta %||% "")
  rotulo_preditor <- as.character(p$rotulo_preditor %||% "")
  if (!nzchar(trimws(rotulo_resposta))) rotulo_resposta <- p$resposta
  if (!nzchar(trimws(rotulo_preditor))) rotulo_preditor <- p$preditor
  trocas <- list(RESPOSTA = encodeString(p$resposta, quote = '"'),
    PREDITOR = encodeString(p$preditor, quote = '"'), FORMULA = formula,
    CONFIANCA = format(p$nivel_confianca %||% .95, digits = 15, decimal.mark = "."),
    EQUACAO = if (isFALSE(p$mostrar_equacao)) "FALSE" else "TRUE",
    TEMA = encodeString(p$tema %||% "minimal", quote = '"'),
    AUTOCORRELACAO = if (isTRUE(p$avaliar_autocorrelacao)) "TRUE" else "FALSE",
    ROTULO_RESPOSTA_R = encodeString(rotulo_resposta, quote = '"'),
    ROTULO_PREDITOR_R = encodeString(rotulo_preditor, quote = '"'),
    TITULO_R = encodeString(as.character(p$titulo_personalizado %||% ""), quote = '"'))
  for (chave in names(trocas)) {
    linhas <- gsub(paste0("{{", chave, "}}"), trocas[[chave]], linhas, fixed = TRUE)
  }
  marcas <- grep("^## ---- .* ----$", linhas)
  nomes <- sub("^## ---- (.*) ----$", "\\1", linhas[marcas])
  linhas[marcas] <- paste0("## ---- ", raiz, "-", nomes, " ----")
  linhas
}

# ---- Molde do Projeto R: um gerador único guiado por registro ---------------
# Cada análise migrada para a árvore nova (R/analise.R como fonte da verdade,
# dois QMDs que o executam, _quarto.yml, apa.csl e saida/) é uma entrada de
# molde_projeto_registro. Adicionar uma análise são dois passos: criar a pasta
# de templates e registrar a entrada com seletor, prefixo e tabelas de
# marcadores. O gerador único cuida do resto; análises não migradas seguem o
# exportador geral, sem alteração.

# Substitui tanto valores curtos dentro de uma linha quanto blocos inteiros
# marcados por uma linha {{CHAVE}}. Isso mantém os QMDs legíveis como templates.
exportacao_preencher_template <- function(linhas, valores) {
  for (chave in names(valores)) {
    marca <- paste0("{{", chave, "}}")
    valor <- as.character(valores[[chave]] %||% "")
    posicoes <- which(trimws(linhas) == marca)
    if (length(posicoes)) {
      for (i in rev(posicoes)) {
        antes <- if (i > 1L) linhas[seq_len(i - 1L)] else character()
        depois <- if (i < length(linhas)) linhas[seq.int(i + 1L, length(linhas))] else character()
        linhas <- c(antes, valor, depois)
      }
    }
    linhas <- gsub(marca, paste(valor, collapse = " "), linhas, fixed = TRUE)
  }
  linhas
}

# Os trechos gerados nascem com marcadores "## ---- nome ----", da rota legada.
# No molde eles entram DENTRO das seções numeradas do template; o marcador
# perde o sentido e sai, ficando só o corpo comentado.
exportacao_sem_marcador <- function(linhas) {
  linhas[!grepl("^## ---- ", linhas)]
}

# Os blocos gerados herdam títulos internos numerados da rota legada
# ("# 2. Operações estruturais", "# 4. Conferência"). Dentro das seções do
# molde essa numeração colide com a do roteiro; aqui ela sai, fica o título.
exportacao_preparo_sem_numeracao <- function(linhas) {
  sub("^(# )([0-9]+)(\\. )", "\\1", linhas)
}

# No molde, o template já apresenta cada passo com uma frase; as frases
# equivalentes dos trechos legados saem, para o aluno não ler a explicação
# duas vezes (uma no template, outra no bloco gerado).
exportacao_molde_importar <- function(import_info = list()) {
  linhas <- exportacao_sem_marcador(exportacao_trecho_importar(import_info))
  linhas[!grepl("^# Lê a planilha como ela veio", linhas)]
}

# Seção 3 do molde, etapas 3.1 e 3.2: reconstrói o preparo a partir da
# planilha bruta e confere o resultado contra a fotografia que acompanha o
# projeto. Um objeto por etapa: base_reconstruida (a receita) e, na etapa
# 3.3, a base adotada, lida uma única vez de cada RDS.
exportacao_molde_tratar <- function(pipeline, base_externa = NULL,
                                    import_info = list()) {
  linhas <- exportacao_preparo_sem_numeracao(exportacao_sem_marcador(
    exportacao_preparo_sem_funcao_data(
      exportacao_trecho_tratar(pipeline, base_externa, import_info = import_info))))
  inicio <- grep("^# Transforma a planilha na Base Compartilhada", linhas)
  if (length(inicio) && length(linhas) >= inicio[1] + 2L &&
      grepl("^# Trilha: primeiro as operações estruturais", linhas[inicio[1] + 1L]) &&
      grepl("^# ordem lógica registrada", linhas[inicio[1] + 2L])) {
    linhas <- linhas[-(inicio[1]:(inicio[1] + 2L))]
  }
  corte <- grep("^# Conferência", linhas)
  if (length(corte) != 1L) stop("Não localizei a conferência no trecho tratar.", call. = FALSE)
  cadeia <- linhas[seq_len(corte[1] - 1L)]
  cadeia <- cadeia[nzchar(trimws(cadeia))]
  # A régua que abria o bloco legado de conferência fica fora da etapa 3.1.
  cadeia <- cadeia[!grepl("^# -+$", cadeia)]
  # As bibliotecas que o bloco estrutural coleta são carregadas na seção 1.
  cadeia <- cadeia[!grepl("^library\\((dplyr|tidyr)\\)$", trimws(cadeia))]
  # O encadeamento termina em "dados_analise <- dados_brutos" (sem preparo
  # adicional) ou em "... |>" (com os passos da receita).
  sem_preparo <- !any(grepl("\\|>$", cadeia))
  usa_base_resolvida <- any(grepl("base_resolvida", cadeia))
  cadeia <- sub("^dados_analise <- ", "base_reconstruida <- ", cadeia)
  cadeia <- sub("^# Parte de .*$", "", cadeia)
  cadeia <- cadeia[nzchar(cadeia)]
  c(
    "",
    "# 3.1 Reconstruir. A receita registrada, aplicada à planilha bruta: cada",
    if (usa_base_resolvida) "# operação é uma linha do encadeamento, lida de cima para baixo. (A base" else
      "# operação é uma linha do encadeamento, lida de cima para baixo.",
    if (usa_base_resolvida) "# já vem da fotografia estrutural salva pela Trilha.)" else if (sem_preparo)
      "# (Sem preparo adicional, a receita é a própria planilha.)" else NULL,
    cadeia,
    "",
    "# 3.2 Conferir. O projeto traz uma fotografia da base preparada em",
    "# dados/processados/. trilha_conferir_base() compara a receita com ela",
    "# e avisa se algo divergir; a análise segue com a fotografia em qualquer",
    "# caso.",
    "# O QUE CONFERIR: a mensagem deve dizer que as duas bases são idênticas.",
    "trilha_conferir_base(",
    "  base_reconstruida,",
    '  here("dados", "processados", "base_compartilhada.rds"),',
    '  rotulo = "Base Compartilhada"',
    ")"
  )
}

# Etapa 3.3: adota a fotografia como base da análise. A única leitura do RDS
# da Base Compartilhada no roteiro; o ramo da etapa 3.4 repete o padrão.
exportacao_molde_adotar <- function() {
  c(
    "# 3.3 Adotar. A análise parte da fotografia, que preserva os tipos das",
    "# colunas e impede que uma mudança silenciosa no preparo entre no Render.",
    "# Para adotar a sua receita, confira-a acima e grave-a na fotografia:",
    '# saveRDS(base_reconstruida, here("dados", "processados", "base_compartilhada.rds"))',
    'dados_analise <- readRDS(here("dados", "processados", "base_compartilhada.rds"))'
  )
}

# Etapa 3.4: a base desta análise. Base compartilhada pura vira um apelido;
# um ramo derivado ganha receita, conferência e adoção próprias — a mesma
# garantia da etapa 3.2, agora para a fotografia do ramo.
exportacao_molde_base_analise <- function(item, raiz, registro_bases) {
  base <- bases_obter(registro_bases, item$base_id)
  if (identical(item$base_tipo, "derivada") && !is.null(base)) {
    receita <- strsplit(
      bases_codigo(base, incluir_print = FALSE), "\n", fixed = TRUE
    )[[1]]
    receita <- exportacao_encadear_preparo(receita, entrada = "dados_analise", saida = base$nome_r)
    receita <- gsub("trat_moda(", "trilha::trilha_moda(", receita, fixed = TRUE)
    receita <- receita[!grepl("^library\\((dplyr|tidyr)\\)$", trimws(receita))]
    arquivo <- exportacao_rds_base(item)
    rotulo <- trimws(base$nome_amigavel %||% "")
    if (!nzchar(rotulo)) rotulo <- base$nome_r
    return(c(
      "# 3.4 Base desta análise. A análise parte de um ramo da Base",
      "# Compartilhada: a receita abaixo reconstrói o ramo e a conferência",
      "# repete a garantia da etapa 3.2 para a fotografia do próprio ramo.",
      receita,
      "# Confere o ramo reconstruído contra a fotografia antes de adotá-lo.",
      "trilha_conferir_base(",
      sprintf("  %s,", base$nome_r),
      sprintf('  here("dados", "processados", "%s"),', arquivo),
      sprintf('  rotulo = "%s"', rotulo),
      ")",
      "# Para adotar uma mudança na receita do ramo, confira-a e grave a fotografia:",
      sprintf('# saveRDS(%s, here("dados", "processados", "%s"))', base$nome_r, arquivo),
      sprintf('dados_da_analise <- readRDS(here("dados", "processados", "%s"))', arquivo)
    ))
  }
  c(
    "# 3.4 Base desta análise. Aqui ela é a própria Base Compartilhada; quando",
    "# a análise parte de um ramo, esta etapa recebe a receita do ramo.",
    "dados_da_analise <- dados_analise"
  )
}

# Bibliotecas da seção 1, derivadas do uso real: o núcleo que os roteiros
# usam sem qualificar (leitura, manipulação e figuras) mais tudo o que o
# escâner encontra no script e em R/funcoes.R. O que o template já declara
# (here, os pacotes fixos de cada análise e os dois pacotes do GitHub, com
# aviso de instalação) não se repete; cada pacote sai uma única vez.
exportacao_molde_bloco_bibliotecas <- function(pacotes, declaradas = character()) {
  nucleo <- c("readxl", "dplyr", "ggplot2")
  lista <- sort(setdiff(unique(c(nucleo, pacotes)),
                        c(declaradas, "trilha", "EAPADados", "remotes")))
  c(
    "# Bibliotecas da leitura, do preparo e dos gráficos: só o que este",
    "# projeto usa. O README traz a linha de instalação completa.",
    paste0("library(", lista, ")")
  )
}

# Pacotes que o template declara fora do bloco derivado: as chamadas
# library() da seção 1 do próprio template, para não saírem duas vezes.
exportacao_molde_pacotes_declarados <- function(modelo) {
  codigo <- sub("#.*$", "", modelo)
  texto <- paste(codigo, collapse = "\n")
  achados <- unlist(regmatches(texto,
    gregexpr("library\\(\\s*[\"']?([A-Za-z][A-Za-z0-9.]*)", texto, perl = TRUE)),
    use.names = FALSE)
  sub("^library\\(\\s*[\"']?", "", achados)
}

# A conferência fica no pacote catalyser (trilha_conferir_base), como na
# IDE; as demais chamadas que a rota legada escreve com o pacote local são
# reescritas aqui para as funções equivalentes de R/funcoes.R (moda,
# converter_datas), antes de o script ser gravado no projeto. A rota legada
# continua intacta.
exportacao_sanitizar_molde <- function(linhas) {
  # O comentário de datas vem antes das trocas de código: ele também contém
  # "trilha::converter_datas(", que a troca seguinte reescreveria primeiro,
  # impedindo a substituição do comentário inteiro.
  linhas <- gsub(
    "# Datas: use trilha::converter_datas\\(\\); ajuda em \\?trilha::converter_datas\\.",
    "# Datas: use converter_datas(), definida em R/funcoes.R.",
    linhas
  )
  linhas <- gsub("trilha::trilha_moda\\s*\\(", "moda(", linhas)
  linhas <- gsub("trilha::converter_datas\\s*\\(", "converter_datas(", linhas)
  linhas <- gsub("trat_moda\\s*\\(", "moda(", linhas)
  linhas <- gsub("\\bconverter_data\\s*\\(", "converter_datas(", linhas)
  # Comentários dos trechos compartilhados que citam a IDE: o molde os
  # reaproveita com texto neutro; o exportador legado mantém o original.
  trocas <- c(
    "# A Trilha também exportou uma fotografia de `dados_analise`. A função" =
      "# O projeto traz uma fotografia de `dados_analise` em dados/processados/. A função",
    "# Houve mudança estrutural promovida na Trilha (Pivotar/Separar ou" =
      "# Houve mudança estrutural (Pivotar/Separar ou",
    "# viu na tela, o script carrega a fotografia materializada na exportação." =
      "# viu na tela, o script carrega a fotografia que acompanha o projeto.",
    "# Escolhas da importação e reestruturações, na ordem registrada na IDE." =
      "# Escolhas da importação e reestruturações, nesta ordem:",
    "# a receita registrada na Trilha. Sai dados_da_analise, lido adiante." =
      "# a receita registrada. Sai dados_da_analise, lido adiante."
  )
  for (alvo in names(trocas)) linhas[linhas == alvo] <- trocas[[alvo]]
  linhas
}

# Os dois prefixos do molde devolvem dois blocos, que o gerador único encaixa
# nos marcadores do template: a leitura da planilha (seção 2) e o preparo com
# a conferência e a adoção da base desta análise (seção 3, etapas 3.1 a 3.4).
# A seção 1 é montada depois, a partir dos pacotes que esses blocos usam.

# ANOVA e teste t montam os mesmos dois blocos; as etapas 3.1 a 3.3 são as
# mesmas para toda análise, e só a 3.4 depende da base desta análise.
exportacao_molde_projeto_prefixo_preparo <- function(manifesto, nome_projeto, banner,
                                                     registro_bases = list(),
                                                     pipeline = list(), base_externa = NULL,
                                                     import_info = list()) {
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  raizes <- exportacao_raizes_chunk(manifesto$execucoes)
  raiz <- unname(raizes[[item$id]])
  list(
    importar = exportacao_molde_importar(import_info),
    preparo = c(
      exportacao_molde_tratar(pipeline, base_externa, import_info),
      "",
      exportacao_molde_adotar(),
      "",
      exportacao_molde_base_analise(item, raiz, registro_bases)
    )
  )
}

# ---- Geradores únicos --------------------------------------------------------
exportacao_molde_projeto_entrada <- function(manifesto) {
  for (entrada in molde_projeto_registro) {
    if (isTRUE(entrada$seleciona(manifesto))) return(entrada)
  }
  NULL
}

# Cada análise do projeto tem o seu molde em ClaRa? Vale para uma ou várias.
exportacao_tudo_em_clara <- function(manifesto) {
  if (isFALSE(manifesto$codigo_clara)) return(FALSE)
  all(vapply(manifesto$execucoes %||% list(), exportacao_item_em_clara, logical(1)))
}

exportacao_item_em_clara <- function(item) {
  item$incluir_word <- TRUE
  isTRUE(exportacao_molde_projeto_entrada(list(execucoes = list(item), codigo_clara = TRUE))$clara)
}

# As análises que não têm como sair no Projeto R: em geral, as registradas antes
# de a análise passar para a ClaRa.
exportacao_mensagem_sem_molde <- function(itens) {
  titulos <- vapply(itens, function(x) as.character(x$titulo %||% x$tipo %||% "sem título"), character(1))
  sprintf("%s: %s. Execute de novo e clique em Adicionar ao Projeto R, ou retire do registro.",
          if (length(titulos) == 1L) "Esta análise foi registrada num formato que o Projeto R não usa mais" else
            "Estas análises foram registradas num formato que o Projeto R não usa mais",
          paste(titulos, collapse = "; "))
}

exportacao_molde_projeto_script <- function(entrada, manifesto, nome_projeto,
                                            registro_bases = list(), pipeline = list(),
                                            base_externa = NULL, import_info = list(),
                                            templates_dir = "templates") {
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  modelo <- readLines(
    file.path(templates_dir, entrada$pasta, "analise_projeto.R"),
    encoding = "UTF-8", warn = FALSE
  )
  blocos <- entrada$prefixo(manifesto, nome_projeto, registro_bases, pipeline,
                            base_externa, import_info, templates_dir)
  declaradas <- exportacao_molde_pacotes_declarados(modelo)
  # Duas passadas: o corpo nasce com um sentinela no lugar das bibliotecas;
  # o escâner lê o corpo pronto (e R/funcoes.R) e a seção 1 recebe library()
  # só para o que o projeto usa.
  sentinela <- "BIBLIOTECAS_PREPARO_PENDENTES"
  corpo <- exportacao_sanitizar_molde(exportacao_preencher_template(modelo, c(
    entrada$marcadores_script(item),
    list(BIBLIOTECAS_PREPARO = sentinela,
         TRECHO_IMPORTAR = blocos$importar,
         TRECHO_PREPARO = blocos$preparo)
  )))
  # A rota ClaRa não leva R/funcoes.R: só o corpo do script conta.
  funcoes <- if (isTRUE(entrada$clara)) character() else readLines(
    file.path(templates_dir, entrada$apoio %||% "regressao_linear", "funcoes.R"),
    encoding = "UTF-8", warn = FALSE
  )
  pacotes <- exportacao_molde_pacotes(c(corpo, funcoes))
  bloco <- exportacao_molde_bloco_bibliotecas(pacotes, declaradas)
  posicao <- which(corpo == sentinela)
  if (length(posicao) != 1L) stop("Sentinela das bibliotecas não localizada.", call. = FALSE)
  posicao <- posicao[1]
  linhas <- c(corpo[seq_len(posicao - 1L)], bloco, corpo[seq.int(posicao + 1L, length(corpo))])
  if (isTRUE(entrada$clara)) linhas <- exportacao_clara_ajustar_script(linhas)
  linhas
}

# Rota ClaRa: as bibliotecas que só aparecem como pacote:: (flextable,
# lubridate) saem da seção 1 do roteiro, e a planilha é lida direto de
# dados/, sem subpasta.
exportacao_clara_ajustar_script <- function(linhas) {
  linhas <- gsub('here("dados", "brutos", ', 'here("dados", ', linhas, fixed = TRUE)
  linhas <- gsub("# Entrada: dados/brutos/", "# Entrada: dados/", linhas, fixed = TRUE)
  linhas[!grepl("^library\\((flextable|lubridate)\\)$", linhas)]
}

exportacao_molde_projeto_qmd <- function(entrada, arquivo, manifesto, titulo_projeto,
                                         import_info = list(), templates_dir = "templates") {
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  valores <- c(list(
    TITULO = as.character(item$titulo %||% titulo_projeto),
    ARQUIVO_BRUTO = exportacao_nome_planilha(import_info),
    ARQUIVO_BASE = exportacao_rds_base(item)
  ), entrada$marcadores_qmd(item, manifesto, import_info))
  linhas <- readLines(
    file.path(templates_dir, entrada$pasta, arquivo),
    encoding = "UTF-8", warn = FALSE
  )
  exportacao_preencher_template(linhas, valores)
}

# Pacotes que o projeto usa, lidos do script e das funções de apresentação:
# library(pacote) e pacote::funcao(). A lista alimenta o install.packages()
# do README; comentários não contam e os pacotes que acompanham o R
# (base, recommended) ficam de fora.
exportacao_molde_pacotes <- function(linhas) {
  codigo <- sub("#.*$", "", linhas)
  texto <- paste(codigo, collapse = "\n")
  achados <- unlist(regmatches(texto,
    gregexpr("library\\(\\s*[\"']?([A-Za-z][A-Za-z0-9.]*)", texto, perl = TRUE)),
    use.names = FALSE)
  achados <- sub("^library\\(\\s*[\"']?", "", achados)
  qualificados <- unlist(regmatches(texto,
    gregexpr("([A-Za-z][A-Za-z0-9.]*)::", texto, perl = TRUE)), use.names = FALSE)
  achados <- c(achados, sub(":+$", "", qualificados))
  base <- c("base", "stats", "graphics", "grDevices", "utils", "datasets",
            "methods", "grid", "splines", "stats4", "tools", "parallel",
            "compiler", "tcltk")
  sort(setdiff(unique(achados[nzchar(achados)]), base))
}

# O mesmo vetor, pronto para o README: c("a", "b", ...) quebrado em linhas.
# O marcador fica em linha própria no template, para o bloco manter as quebras.
exportacao_molde_pacotes_texto <- function(pacotes) {
  if (!length(pacotes)) return("character()")
  resto <- paste(sprintf("\"%s\"", pacotes), collapse = ", ")
  corpo <- character()
  while (nchar(resto) > 66) {
    cortes <- gregexpr(", ", resto, fixed = TRUE)[[1]]
    cortes <- cortes[cortes > 0 & cortes < 66]
    if (!length(cortes)) break
    corte <- max(cortes)
    corpo <- c(corpo, substr(resto, 1, corte))
    resto <- trimws(substr(resto, corte + 2, nchar(resto)))
  }
  corpo <- c(corpo, resto)
  saida <- c(
    paste0("c(", corpo[1]),
    if (length(corpo) > 1L) paste0("  ", corpo[-1]) else NULL
  )
  saida[length(saida)] <- paste0(saida[length(saida)], ")")
  # Recuado dentro do install.packages( ) do README.
  paste0("  ", saida)
}

# Versão da ClaRa com que a tela rodou e o projeto foi exportado: a do pacote
# clara instalado, a mesma que o README pede ao pesquisador.
exportacao_versao_clara <- function() {
  as.character(utils::packageVersion("clara"))
}

# Metadados da máquina exportadora; o script registra novamente no Render.
# A revisão só aparece quando é um commit do GitHub; um pacote do CRAN
# aparece como CRAN. Na rota ClaRa, o pacote clara entra na tabela, logo
# abaixo do R.
exportacao_ambiente_computacional <- function(pacotes, clara = FALSE) {
  # O projeto em ClaRa não usa o EAPADados: não entra na tabela dele.
  nomes <- sort(unique(c("trilha", if (!isTRUE(clara)) "EAPADados", pacotes)))
  linha_pacote <- function(nome, rotulo = nome) {
    descricao <- suppressWarnings(utils::packageDescription(nome))
    if (!is.list(descricao)) return(paste("|", rotulo, "| não instalado | não registrado |"))
    revisao <- descricao$RemoteSha %||% ""
    if (!grepl("^[0-9a-f]{7,40}$", revisao)) {
      revisao <- if (identical(descricao$Repository, "CRAN")) "CRAN" else "não registrada"
    }
    paste("|", rotulo, "|", descricao$Version, "|", revisao, "|")
  }
  linhas <- vapply(setdiff(nomes, "clara"), linha_pacote, character(1))
  quarto <- Sys.getenv("QUARTO_PATH", unname(Sys.which("quarto")))
  versao <- if (nzchar(quarto) && file.exists(quarto)) {
    paste(system2(quarto, "--version", stdout = TRUE), collapse = " ")
  } else "não encontrado na exportação"
  c("| Componente | Versão | Origem ou revisão GitHub |", "|---|---|---|",
    paste("| R |", getRversion(), "| |"),
    if (isTRUE(clara)) linha_pacote("clara", "ClaRa (pacote `clara`)"),
    paste("| Quarto |", versao, "| |"), linhas)
}

exportacao_molde_projeto_readme <- function(entrada, manifesto, nome_projeto,
                                            import_info = list(),
                                            templates_dir = "templates",
                                            pacotes = NULL) {
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  linhas <- readLines(
    file.path(templates_dir, entrada$pasta, "README.md"),
    encoding = "UTF-8", warn = FALSE
  )
  exportacao_preencher_template(linhas, c(
    entrada$marcadores_readme(item, nome_projeto, import_info),
    list(PACOTES_INSTALAR = exportacao_molde_pacotes_texto(pacotes),
         AMBIENTE_COMPUTACIONAL = exportacao_ambiente_computacional(pacotes,
           clara = isTRUE(entrada$clara)))
  ))
}

# ---- Tabelas de marcadores por análise --------------------------------------
# Cada análise migrada fornece três tabelas: marcadores do script (nomes de
# variáveis, rótulos e confiança que entram em R/analise.R), marcadores dos
# QMDs (seções autorais, com sugestões padrão quando vazias) e marcadores do
# README. Os textos padrão de cada tipo moram em exportacao_textos_<tipo>.
exportacao_anova_marcadores_script <- function(item) {
  p <- item$parametros
  rotulo <- function(x, padrao) {
    x <- as.character(x %||% "")
    if (nzchar(trimws(x))) x else padrao
  }
  resposta <- as.character(p$resposta %||% "resposta")
  fator <- as.character(p$fator %||% "grupo")
  rotulo_resposta <- rotulo(p$rotulo_y, resposta)
  rotulo_fator <- rotulo(p$rotulo_x, fator)
  list(
    TITULO_COMENTARIO = toupper(as.character(item$titulo %||% "ANOVA DE UM FATOR")),
    PERGUNTA_COMENTARIO = sprintf("a média de %s difere entre os grupos de %s?", rotulo_resposta, rotulo_fator),
    RESPOSTA_R = encodeString(resposta, quote = '"'),
    FATOR_R = encodeString(fator, quote = '"'),
    ROTULO_RESPOSTA_R = encodeString(rotulo_resposta, quote = '"'),
    ROTULO_FATOR_R = encodeString(rotulo_fator, quote = '"'),
    METODO_R = encodeString(as.character(p$metodo %||% "classica"), quote = '"'),
    CONFIANCA = format(p$nivel_confianca %||% .95, digits = 15, decimal.mark = "."),
    TITULO_R = encodeString(as.character(p$titulo_grafico %||% ""), quote = '"')
  )
}

exportacao_anova_marcadores_qmd <- function(item, manifesto, import_info) {
  globais <- manifesto$secoes_globais %||% list()
  sugestoes <- exportacao_textos_anova(item)
  secao <- function(nome, padrao) {
    texto <- paste(as.character(globais[[nome]] %||% ""), collapse = "\n")
    if (nzchar(trimws(texto))) texto else padrao
  }
  list(
    INTRODUCAO = secao("introducao", sugestoes$introducao),
    METODOS = secao("metodos", sugestoes$metodos),
    DISCUSSAO = secao("discussao", sugestoes$discussao),
    CONCLUSAO = secao("conclusao", sugestoes$conclusao)
  )
}

exportacao_anova_marcadores_readme <- function(item, nome_projeto, import_info) {
  p <- item$parametros
  rotulo <- function(x, padrao) {
    x <- as.character(x %||% "")
    if (nzchar(trimws(x))) x else padrao
  }
  list(
    TITULO = as.character(item$titulo %||% nome_projeto),
    PROJETO_RPROJ = paste0(nome_projeto, ".Rproj"),
    ARQUIVO_BRUTO = exportacao_nome_planilha(import_info),
    RESPOSTA = rotulo(p$rotulo_y, as.character(p$resposta %||% "resposta")),
    FATOR = rotulo(p$rotulo_x, as.character(p$fator %||% "grupo")),
    IC = format(100 * (p$nivel_confianca %||% .95), trim = TRUE, decimal.mark = ",")
  )
}

# ---- ANOVA em ClaRa -------------------------------------------------------
# A rota ClaRa escreve R/analise.R e o relatório com as funções da ClaRa
# (o pacote clara, carregado com library(clara)), em vez do roteiro passo a
# passo. Vale para a ANOVA de um fator nos três métodos da tela: clássica,
# Welch e automático. É a rota padrão desde a Fase 3 (10/10/2026); só os
# registros antigos que dependem da fotografia da base (codigo_clara = FALSE,
# posto pelo exportador) saem pelo exportador geral.
exportacao_anova_clara_aceita <- function(manifesto) {
  if (isFALSE(manifesto$codigo_clara) || !isTRUE(exportacao_anova_simples(manifesto))) {
    return(FALSE)
  }
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  # Com dois grupos, comparar_medias() faz o teste t, e o projeto sai pela
  # rota ClaRa do teste t (exportacao_teste_t_clara_aceita()). A contagem é a
  # que exportacao_criar_projeto() faz na base; sem ela, segue a ANOVA.
  grupos <- suppressWarnings(as.integer(item$resultado_resumo$grupos %||% NA_integer_))
  if (length(grupos) == 1L && !is.na(grupos) && grupos < 3L) return(FALSE)
  !is.na(exportacao_anova_clara_metodo(item))
}

# O método que o script em ClaRa escreve: "classica" ou "welch". A ClaRa
# nunca escolhe o teste pelo Levene; no automático, quem escolheu foi a
# Trilha, e o script recebe a escolha já feita (metodo_usado), escrita em
# variancias_iguais. Sem essa escolha registrada, a rota ClaRa não se aplica.
exportacao_anova_clara_metodo <- function(item) {
  p <- item$parametros
  metodo <- as.character(p$metodo %||% "classica")
  if (identical(metodo, "auto")) metodo <- as.character(p$metodo_usado %||% "")
  if (length(metodo) == 1L && is.element(metodo, c("classica", "welch"))) metodo else NA_character_
}

# Os trechos de texto que mudam com o método, no script, no relatório e no
# README. Na clássica, o Tukey; no Welch, o Games-Howell.
exportacao_anova_clara_textos_metodo <- function(item) {
  welch <- identical(exportacao_anova_clara_metodo(item), "welch")
  automatico <- identical(as.character(item$parametros$metodo %||% "classica"), "auto")
  pos_teste <- if (welch) "Games-Howell" else "Tukey"
  arquivo_pares <- if (welch) "games_howell" else "tukey"
  list(
    welch = welch,
    VARIANCIAS_IGUAIS_CLARA = if (welch) "FALSE" else "TRUE",
    NOTA_VARIANCIAS = if (welch) "# FALSE: ANOVA de Welch; TRUE: ANOVA clássica" else
      "# TRUE: ANOVA clássica; FALSE: ANOVA de Welch",
    POS_TESTE = pos_teste,
    NOME_ANOVA = if (welch) "ANOVA de Welch" else "ANOVA",
    COMENTARIO_COMPARAR = c(
      if (welch) c("# Resumo, ANOVA de Welch, pressupostos (Shapiro-Wilk em cada grupo),",
                   "# Games-Howell e letras, numa função só. Os rótulos ficam no resultado:",
                   "# gráficos e textos os usam.") else
        c("# Resumo, ANOVA, pressupostos (Shapiro-Wilk e Levene), Tukey e letras,",
          "# numa função só. Os rótulos ficam no resultado: gráficos e textos os usam."),
      if (automatico) c(
        "# O método veio da escolha automática da Trilha: o Levene",
        if (welch) "# indicou variâncias diferentes, e a ANOVA de Welch foi a escolhida." else
          "# não indicou variâncias diferentes, e a ANOVA clássica foi a escolhida.",
        "# A escolha fica escrita em variancias_iguais; para mudá-la, troque ali.")),
    COMENTARIO_EFEITO = if (welch)
      "# Tamanho de efeito: ω² aproximado, convertido do F de Welch, com intervalo." else
      "# Tamanho de efeito: η² e ω², com intervalo e a leitura de Cohen.",
    COMENTARIO_PRESSUPOSTOS = if (welch) "Shapiro-Wilk em cada grupo, com a leitura" else
      "Shapiro-Wilk e Levene, com a leitura",
    # O nome antes do = vira o nome do arquivo; os = ficam alinhados.
    ARQUIVO_PARES = formatC(arquivo_pares, width = -nchar("testes_pressupostos")),
    ARQUIVO_PARES_CSV = paste0(arquivo_pares, ".csv"),
    METODO_README = if (welch) c(
      "Este roteiro usa a ANOVA de Welch com Games-Howell, que não supõem variâncias",
      "iguais (`variancias_iguais = FALSE`). Para a ANOVA clássica com Tukey, troque",
      "para `variancias_iguais = TRUE` no script e no relatório.") else c(
      "Este roteiro usa a ANOVA clássica com Tukey (`variancias_iguais = TRUE`). Se",
      "o Levene indicar variâncias diferentes, o roteiro e o relatório avisam; nesse",
      "caso, troque para `variancias_iguais = FALSE` no script e no relatório, e a",
      "ClaRa faz a ANOVA de Welch com Games-Howell.")
  )
}

# Nome de coluna para uma chamada da ClaRa: sem aspas quando é um nome
# válido no R (peso_g); entre crases quando não é, para a ClaRa poder
# recusá-lo com a mensagem amigável dela.
exportacao_nome_clara <- function(x) {
  x <- as.character(x)
  if (identical(make.names(x), x)) x else paste0("`", gsub("`", "", x, fixed = TRUE), "`")
}

# Título do relatório na rota ClaRa: o que o pesquisador escreveu na tela;
# sem isso, um lugar marcado para preencher. O título automático da tela
# ("peso_g entre grupos de racao") usa os nomes crus das colunas e não serve
# para um documento.
exportacao_anova_clara_titulo <- function(item) {
  titulo <- trimws(as.character(item$parametros$titulo_grafico %||% ""))
  if (nzchar(titulo)) titulo else "Título do trabalho (preencher)"
}

exportacao_anova_clara_marcadores <- function(item) {
  p <- item$parametros
  base <- exportacao_anova_marcadores_script(item)
  titulo_tela <- trimws(as.character(p$titulo_grafico %||% ""))
  base$TITULO_COMENTARIO <- toupper(if (nzchar(titulo_tela)) titulo_tela else "ANOVA de um fator")
  larguras <- nchar(c(base$ROTULO_RESPOSTA_R, base$ROTULO_FATOR_R))
  alinhar <- strrep(" ", max(larguras) - larguras + 2L)
  c(base, list(
    RESPOSTA_CLARA = exportacao_nome_clara(p$resposta %||% "resposta"),
    FATOR_CLARA = exportacao_nome_clara(p$fator %||% "grupo"),
    # Espaços que alinham os dois comentários dos rótulos na mesma coluna.
    ESPACO_ROTULO_RESPOSTA = alinhar[1],
    ESPACO_ROTULO_FATOR = alinhar[2],
    # Ao lado dos rótulos, o que eles fazem; o exemplo só aparece enquanto o
    # rótulo ainda é o nome cru da coluna, para o aluno ver onde trocar.
    NOTA_ROTULO_RESPOSTA = paste0("no texto e na figura",
      if (!nzchar(trimws(as.character(p$rotulo_y %||% "")))) ', ex.: "Peso final (g)"'),
    NOTA_ROTULO_FATOR = paste0("no texto e na figura",
      if (!nzchar(trimws(as.character(p$rotulo_x %||% "")))) ', ex.: "Ração"')
  ), exportacao_anova_clara_textos_metodo(item))
}

# A chamada da ClaRa que a tela roda e o projeto escreve, numa fonte só. As
# três formas têm os mesmos argumentos, com os mesmos valores; mudam só os
# comentários:
#   "tela"      sem comentários: a tela da ANOVA avalia este texto;
#   "script"    R/analise.R, com o que cada rótulo faz ao lado do argumento;
#   "relatorio" relatorio.qmd, com o comentário na linha de cima.
# test_clara_projeto_render.R confere que as três dão a mesma expressão.
exportacao_anova_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  m <- exportacao_anova_clara_marcadores(item)
  recuo <- strrep(" ", nchar("  comparar_medias("))
  argumento <- function(nome, valor) sprintf("%-17s = %s", nome, valor)
  rotulo_resposta <- argumento("rotulo_resposta", m$ROTULO_RESPOSTA_R)
  rotulo_grupos <- argumento("rotulo_grupos", m$ROTULO_FATOR_R)
  variancias <- paste0(argumento("variancias_iguais", m$VARIANCIAS_IGUAIS_CLARA), ")")
  linhas <- switch(forma,
    tela = c(rotulo_resposta = paste0(rotulo_resposta, ","),
             rotulo_grupos = paste0(rotulo_grupos, ","),
             confianca = paste0(argumento("confianca", m$CONFIANCA), ","),
             variancias = variancias),
    script = c(paste0(rotulo_resposta, ",", m$ESPACO_ROTULO_RESPOSTA, "# ", m$NOTA_ROTULO_RESPOSTA),
               paste0(rotulo_grupos, ",", m$ESPACO_ROTULO_FATOR, "# ", m$NOTA_ROTULO_FATOR),
               paste0(argumento("confianca", m$CONFIANCA), ","),
               paste0(variancias, "  ", m$NOTA_VARIANCIAS)),
    relatorio = c(paste0("# ", m$NOTA_ROTULO_RESPOSTA, ":"),
                  paste0(rotulo_resposta, ","),
                  paste0("# ", m$NOTA_ROTULO_FATOR, ":"),
                  paste0(rotulo_grupos, ","),
                  paste0(argumento("confianca", m$CONFIANCA), ","),
                  paste0(m$NOTA_VARIANCIAS, ":"),
                  variancias))
  c("resultado <- base |>",
    paste0("  comparar_medias(", argumento("resposta", m$RESPOSTA_CLARA), ","),
    paste0(recuo, argumento("grupos", m$FATOR_CLARA), ","),
    paste0(recuo, unname(linhas)))
}

# Material e métodos da rota ClaRa: só o método que o script usa (clássica
# com Tukey ou Welch com Games-Howell), e os gráficos de resíduos ficam no
# roteiro, não no Word. O texto comum da ANOVA fala dos dois e não serve aqui.
exportacao_anova_clara_metodos <- function(item) {
  comum <- exportacao_textos_anova(item)$metodos
  if (identical(exportacao_anova_clara_metodo(item), "welch")) {
    return(c(comum[1:2], sub("usou análise de variância de um fator,",
      "usou a análise de variância de um fator de Welch, que não supõe variâncias iguais,",
      comum[3], fixed = TRUE), "", paste(
      "A normalidade da resposta foi avaliada em cada grupo pelo teste de Shapiro-Wilk, lido junto",
      "com os gráficos de resíduos, que acompanham o roteiro de análise [@kozak2018]. As médias foram",
      "comparadas par a par pelo teste de Games-Howell, que usa o erro e os graus de liberdade de cada",
      "par, e as letras, obtidas com o pacote `multcompView` [@graves2026], resumem os p-valores",
      "ajustados no nível de significância adotado. O tamanho de efeito foi descrito por um ω²",
      "aproximado, convertido do F de Welch, com intervalo de confiança também aproximado, pelo",
      "pacote `effectsize` [@benshachar2020; @effectsizeConversao]. As figuras foram construídas com",
      "o `ggplot2` [@wickham2016].")))
  }
  c(comum[1:3], "", paste(
    "A homogeneidade das variâncias foi avaliada pelo teste de Levene, do pacote `car` [@fox2019],",
    "e a normalidade dos resíduos pelo teste de Shapiro-Wilk. Os testes formais foram lidos junto",
    "com os gráficos de resíduos, que acompanham o roteiro de análise [@kozak2018]. As médias foram",
    "comparadas par a par pelo teste de Tukey, e as letras, obtidas com o pacote `multcompView`",
    "[@graves2026], resumem os p-valores ajustados no nível de significância adotado. O tamanho de",
    "efeito foi descrito por η² e ω², com intervalos de confiança, pelo pacote `effectsize`",
    "[@benshachar2020]. As figuras foram construídas com o `ggplot2` [@wickham2016]."))
}

exportacao_anova_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  valores <- exportacao_anova_marcadores_qmd(item, manifesto, import_info)
  escrito <- paste(as.character(manifesto$secoes_globais$metodos %||% ""), collapse = "\n")
  if (!nzchar(trimws(escrito))) valores$METODOS <- exportacao_anova_clara_metodos(item)
  marcadores <- exportacao_anova_clara_marcadores(item)
  c(valores,
    marcadores,
    list(TRECHO_PREPARO_QMD = manifesto$clara$qmd,
         CHAMADA_COMPARAR = exportacao_anova_clara_chamada(item, "relatorio"),
         FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, "relatorio"),
         TITULO_RELATORIO = exportacao_anova_clara_titulo(item)),
    list(TBL_ANOVA_CAP = exportacao_anova_clara_legenda_anova(marcadores$welch)))
}

# A legenda da tabela da ANOVA no relatório; a tabela sai de exibir_teste(),
# da ClaRa. A de Welch não tem SQ nem QM, e o GL do denominador tem casas
# decimais, por causa da correção de Welch.
exportacao_anova_clara_legenda_anova <- function(welch) {
  if (isTRUE(welch)) {
    return(paste("ANOVA de Welch, que não supõe variâncias iguais.",
                 "GL: graus de liberdade, com a correção de Welch no denominador."))
  }
  paste("Análise de variância de um fator. GL: graus de liberdade;",
        "SQ: soma de quadrados; QM: quadrado médio.")
}

exportacao_anova_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  valores <- exportacao_anova_marcadores_readme(item, nome_projeto, import_info)
  titulo_tela <- trimws(as.character(item$parametros$titulo_grafico %||% ""))
  valores$TITULO <- if (nzchar(titulo_tela)) titulo_tela else nome_projeto
  # Na árvore do README, a descrição da planilha na mesma coluna das outras.
  valores$ARQUIVO_BRUTO_ARVORE <- formatC(valores$ARQUIVO_BRUTO,
    width = -max(27L, nchar(valores$ARQUIVO_BRUTO) + 2L))
  metodo <- exportacao_anova_clara_textos_metodo(item)
  c(valores, metodo[c("POS_TESTE", "ARQUIVO_PARES_CSV", "METODO_README")],
    list(VERSAO_CLARA = exportacao_versao_clara()))
}

# ---- A chamada de uma função da ClaRa, nas três formas ----------------------
# Uma chamada como `resultado <- base |> funcao(arg = valor, ...)`, com os
# mesmos argumentos e valores nas três formas; mudam só os comentários:
#   "tela"      sem comentários: a tela avalia este texto;
#   "script"    R/analise.R, com a nota de cada argumento ao lado dele, todas
#               na mesma coluna;
#   "relatorio" relatorio.qmd, com a nota na linha de cima do argumento.
# argumentos: lista nomeada com os valores já escritos como código R, na
# ordem da chamada; notas: textos nomeados pelos argumentos que levam nota.
exportacao_clara_chamada <- function(funcao, argumentos, notas = character(),
                                     forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  largura <- max(nchar(names(argumentos)))
  linhas <- sprintf(paste0("%-", largura, "s = %s"), names(argumentos),
                    vapply(argumentos, as.character, character(1)))
  names(linhas) <- names(argumentos)
  ultima <- length(linhas)
  linhas[-ultima] <- paste0(linhas[-ultima], ",")
  linhas[ultima] <- paste0(linhas[ultima], ")")
  notas <- notas[nzchar(notas) & is.element(names(notas), names(linhas))]
  linhas <- switch(forma,
    tela = linhas,
    script = {
      if (length(notas)) {
        coluna <- max(nchar(linhas[names(notas)])) + 2L
        linhas[names(notas)] <- paste0(formatC(linhas[names(notas)], width = -coluna),
                                       "# ", notas)
      }
      linhas
    },
    relatorio = unlist(lapply(names(linhas), function(nome) {
      c(if (is.element(nome, names(notas))) paste0("# ", notas[[nome]], ":"), linhas[[nome]])
    })))
  recuo <- strrep(" ", nchar(funcao) + 3L)
  c("resultado <- base |>",
    paste0("  ", funcao, "(", linhas[[1]]),
    paste0(recuo, unname(linhas[-1])))
}

# A tela avalia a chamada com clara_tela_avaliar() e mostra o R comum por
# baixo com clara_tela_codigo(), em modules/clara_tela.R.

# ---- Peças comuns das rotas ClaRa ---------------------------------------------
# Toda rota ClaRa tem o mesmo desenho: parâmetros da tela -> chamada ->
# marcadores do roteiro, do relatório e do README. Estas são as peças que
# todas repetiam.

# Um rótulo escrito na tela ou, vazio, o padrão (o nome da coluna).
exportacao_clara_rotulo <- function(x, padrao) {
  if (exportacao_clara_escrito(x)) trimws(as.character(x)[[1]]) else padrao
}

# O pesquisador escreveu este rótulo? Sem ele, a nota da chamada mostra um
# exemplo, para o aluno ver onde trocar.
exportacao_clara_escrito <- function(x) {
  x <- trimws(as.character(x %||% ""))
  length(x) > 0L && nzchar(x[[1]])
}

# O título da figura como argumento da ClaRa: o texto entre aspas, ou NULL.
exportacao_clara_titulo_arg <- function(titulo) {
  if (exportacao_clara_escrito(titulo)) encodeString(trimws(as.character(titulo)[[1]]), quote = '"') else "NULL"
}

# A execução que uma rota ClaRa recebe: o projeto tem uma execução só,
# incluída no Word, e o código em ClaRa (o padrão). NULL se não serve.
exportacao_clara_execucao_unica <- function(manifesto) {
  if (isFALSE(manifesto$codigo_clara)) return(NULL)
  incluidos <- exportacao_execucoes_incluidas(manifesto)
  if (length(manifesto$execucoes %||% list()) != 1L || length(incluidos) != 1L) return(NULL)
  incluidos[[1]]
}

# As quatro seções de texto do relatório: o que o pesquisador escreveu na
# Comunicação ou, enquanto nada, a sugestão da análise.
# No projeto com várias análises, no lugar do texto vão marcas (exportacao_varias.R).
exportacao_varias_marcas <- c(introducao = "@@INTRODUCAO@@", metodos = "@@METODOS@@",
                              discussao = "@@DISCUSSAO@@", conclusao = "@@CONCLUSAO@@")

exportacao_clara_secoes <- function(manifesto, sugestoes) {
  globais <- manifesto$secoes_globais %||% list()
  secao <- function(nome) {
    texto <- paste(as.character(globais[[nome]] %||% ""), collapse = "\n")
    if (nzchar(trimws(texto))) texto else sugestoes[[nome]]
  }
  # Nos métodos, o texto do pesquisador (onde, quando, como) entra antes; a
  # descrição dos testes continua.
  escrito <- paste(as.character(globais$metodos %||% ""), collapse = "\n")
  metodos <- if (nzchar(trimws(escrito)) && !identical(escrito, exportacao_varias_marcas[["metodos"]]))
    c(escrito, "", exportacao_sem_lembrete(sugestoes$metodos)) else secao("metodos")
  list(INTRODUCAO = secao("introducao"), METODOS = metodos,
       DISCUSSAO = secao("discussao"), CONCLUSAO = secao("conclusao"))
}

# Uma sugestão sem o lembrete em itálico ("Sugestão de redação: ..."), quando o
# pesquisador já escreveu a sua parte.
exportacao_sem_lembrete <- function(texto) {
  blocos <- strsplit(paste(texto, collapse = "\n"), "\n[ \t]*\n")[[1]]
  paste(blocos[!grepl("^\\*Sugestão", trimws(blocos))], collapse = "\n\n")
}

# O título, o subtítulo e os autores escritos na Comunicação vão para o cabeçalho
# do relatório; em branco, fica o que o molde traz.
exportacao_clara_capa <- function(linhas, secoes = list()) {
  aspas <- function(x) paste0('"', gsub('"', '\\"', gsub("\\", "\\\\", x, fixed = TRUE), fixed = TRUE), '"')
  fim <- which(linhas == "---")[2]
  trocar <- function(campo, valor) {
    onde <- grep(paste0("^", campo, ": "), linhas[seq_len(fim)])[1]
    linhas <<- append(linhas[-onde], valor, onde - 1L)
    fim <<- fim + length(valor) - 1L
  }
  texto <- function(nome) trimws(paste(as.character(secoes[[nome]] %||% ""), collapse = "\n"))
  if (nzchar(texto("titulo"))) trocar("title", paste("title:", aspas(gsub("\\s+", " ", texto("titulo")))))
  if (nzchar(texto("subtitulo"))) trocar("subtitle", paste("subtitle:", aspas(gsub("\\s+", " ", texto("subtitulo")))))
  autores <- trimws(strsplit(texto("autores"), "\n", fixed = TRUE)[[1]])
  autores <- autores[nzchar(autores)]
  if (length(autores)) trocar("author", if (length(autores) == 1L) paste("author:", aspas(autores)) else
    c("author:", paste("  -", vapply(autores, aspas, character(1)))))
  linhas
}

# Os marcadores que todo README da rota ClaRa tem.
exportacao_clara_readme_comum <- function(titulo, nome_projeto, import_info, confianca) {
  planilha <- exportacao_nome_planilha(import_info)
  list(
    TITULO = if (exportacao_clara_escrito(titulo)) titulo else nome_projeto,
    PROJETO_RPROJ = paste0(nome_projeto, ".Rproj"),
    ARQUIVO_BRUTO = planilha,
    ARQUIVO_BRUTO_ARVORE = formatC(planilha, width = -max(27L, nchar(planilha) + 2L)),
    IC = format(100 * confianca, trim = TRUE, decimal.mark = ","),
    VERSAO_CLARA = exportacao_versao_clara()
  )
}

# Uma entrada do registro dos moldes para uma rota ClaRa: um só QMD (o
# relatório Word), a receita de preparo da ClaRa e as funções da análise.
molde_clara <- function(tipo, pasta, seleciona, marcadores_script, marcadores_qmd,
                        marcadores_readme) {
  list(tipo = tipo, pasta = pasta, apoio = "regressao_linear", clara = TRUE,
       documentos = c(relatorio.qmd = "relatorio.qmd"),
       seleciona = seleciona, prefixo = exportacao_clara_prefixo,
       marcadores_script = marcadores_script, marcadores_qmd = marcadores_qmd,
       marcadores_readme = marcadores_readme)
}


# ---- A figura principal, numa função só -----------------------------------------
# A figura que a tela desenha é a que o projeto escreve, como a chamada da
# análise. Nas três formas: "tela" (sem comentários; a tela avalia o texto),
# "script" (R/analise.R, com as opções ao lado) e "relatorio" (o Word: sem a
# explicação do topo, com a fonte serifada e as casas do relatório). Sem a
# linha "resultado <- base |>": a figura parte do resultado.
exportacao_clara_figura <- function(funcao, argumentos, notas_script = character(),
                                    notas_relatorio = character(),
                                    forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  notas <- switch(forma, script = notas_script, relatorio = notas_relatorio, character())
  exportacao_clara_chamada(funcao, argumentos, notas, forma = forma)[-1]
}

# O que muda entre as formas: a explicação no topo e a fonte.
exportacao_clara_figura_forma <- function(forma) {
  relatorio <- identical(forma, "relatorio")
  list(explicacao = if (relatorio) "FALSE" else "TRUE",
       fonte = if (relatorio) '"serif"' else '"sans"')
}

# As notas que se repetem ao lado das opções das figuras.
exportacao_clara_figura_notas <- c(
  explicacao = "FALSE tira a explicação do topo",
  haste      = '"ic", "ep" ou "dp"',
  cores      = '"ocean", "cinza" ou um vetor',
  fonte      = '"sans" (Arial) ou "serif" (Times)'
)
# No relatório, a haste da figura e a das frases precisam ser a mesma.
exportacao_clara_nota_haste <- c(haste = "se trocar a haste, troque também em escrever_resultados()")

# grafico_medias(): com grupos (ANOVA de um fator, teste t, DBC e DQL), barras
# e letras; sem grupos (uma amostra e pareado), só os pontos e a média.
exportacao_grafico_medias_chamada <- function(titulo, forma = c("script", "relatorio", "tela"),
                                              grupos = TRUE) {
  forma <- match.arg(forma)
  f <- exportacao_clara_figura_forma(forma)
  argumentos <- c(
    list(titulo         = exportacao_clara_titulo_arg(titulo),
         explicacao     = f$explicacao,
         haste          = '"ic"',
         mostrar_barras = if (grupos) "TRUE" else "FALSE"),
    if (grupos) list(largura_barras = "0.3"),
    list(mostrar_pontos   = "TRUE",
         mostrar_media_dp = "TRUE",
         casas            = if (identical(forma, "relatorio")) "casas" else "1"),
    if (grupos) list(angulo_rotulo = "-90", mostrar_letras = "TRUE"),
    list(cores = '"ocean"', tamanho_texto = "12", fonte = f$fonte)
  )
  exportacao_clara_figura("grafico_medias", argumentos,
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_barras = if (!grupos) "TRUE põe uma barra até a média",
      largura_barras = "de 0 a 1",
      casas          = "casas do rótulo: a precisão da medição",
      angulo_rotulo  = "-90: em pé, dentro da barra; 0: deitado"),
    notas_relatorio = exportacao_clara_nota_haste, forma = forma)
}

# grafico_interacao(): o fatorial, uma linha por nível do segundo fator.
exportacao_fatorial_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_fatorial_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_interacao",
    list(titulo         = exportacao_clara_titulo_arg(q$titulo),
         explicacao     = f$explicacao,
         haste          = '"ic"',
         mostrar_pontos = "TRUE",
         mostrar_letras = "TRUE",
         cores          = '"ocean"',
         tamanho_texto  = "12",
         fonte          = f$fonte),
    notas_script = c(exportacao_clara_figura_notas, mostrar_letras = "letras do desdobramento"),
    notas_relatorio = exportacao_clara_nota_haste, forma = forma)
}

# grafico_retas_paralelas(): a ANCOVA. Com retas_livres (a caixa da tela),
# cada grupo com a sua inclinação, para conferir o paralelismo.
exportacao_ancova_clara_figura <- function(item, forma = c("script", "relatorio", "tela"),
                                           retas_livres = FALSE) {
  forma <- match.arg(forma)
  q <- exportacao_ancova_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_retas_paralelas",
    list(titulo               = exportacao_clara_titulo_arg(q$titulo),
         explicacao           = f$explicacao,
         mostrar_letras       = "TRUE",
         mostrar_retas_livres = if (isTRUE(retas_livres)) "TRUE" else "FALSE",
         cores                = '"ocean"',
         tamanho_texto        = "12",
         fonte                = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_retas_livres = "TRUE: a reta de cada grupo, com inclinação própria"),
    forma = forma)
}

# ---- Teste t em ClaRa -------------------------------------------------------
# A rota ClaRa do teste t de duas amostras independentes. Serve à tela do
# teste t (tipo teste_t_two_ind) e à ANOVA de um fator com só dois grupos,
# em que comparar_medias() faz o teste t. Os parâmetros das duas telas têm
# nomes diferentes; exportacao_teste_t_clara_parametros() os põe na mesma
# forma, e daí saem a chamada, os marcadores e os textos.
exportacao_teste_t_clara_parametros <- function(item) {
  p <- item$parametros
  anova <- identical(item$tipo, "anova_um_fator")
  resposta <- as.character(p$resposta %||% "resposta")
  grupo <- as.character((if (anova) p$fator else p$grupo) %||% "grupo")
  # Na ANOVA, o método (clássica ou Welch) diz se as variâncias são iguais;
  # no teste t, a caixa da tela. A hipótese unilateral só existe no teste t.
  variancias_iguais <- if (anova) identical(exportacao_anova_clara_metodo(item), "classica") else
    isTRUE(p$variancias_iguais)
  alternativa_r <- as.character(if (anova) "two.sided" else p$alternativa %||% "two.sided")
  alternativa <- c(two.sided = "bilateral", greater = "maior", less = "menor")[[alternativa_r]]
  list(
    resposta = resposta,
    grupo = grupo,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_y, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_x, grupo),
    rotulo_y_escrito = exportacao_clara_escrito(p$rotulo_y),
    rotulo_x_escrito = exportacao_clara_escrito(p$rotulo_x),
    confianca = p$nivel_confianca %||% .95,
    variancias_iguais = variancias_iguais,
    alternativa = alternativa,
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    nome_teste = paste0("teste t de ", if (variancias_iguais) "Student" else "Welch",
                        if (alternativa != "bilateral") " unilateral")
  )
}

# A rota ClaRa do teste t vale para um projeto com uma execução só: um teste
# t de duas amostras, ou uma ANOVA de um fator com dois grupos.
exportacao_teste_t_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  if (identical(item$tipo, "teste_t_two_ind")) {
    return(is.element(as.character(item$parametros$alternativa %||% "two.sided"),
                      c("two.sided", "greater", "less")))
  }
  grupos <- suppressWarnings(as.integer(item$resultado_resumo$grupos %||% NA_integer_))
  identical(item$tipo, "anova_um_fator") && length(grupos) == 1L && !is.na(grupos) &&
    grupos == 2L && !is.na(exportacao_anova_clara_metodo(item))
}

# A chamada de comparar_medias() do teste t, nas três formas da ANOVA (ver
# exportacao_anova_clara_chamada()): "tela", "script" e "relatorio", com os
# mesmos argumentos. A alternativa vai sempre escrita, mesmo bilateral: é a
# hipótese do estudo, decidida no planejamento.
exportacao_teste_t_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_teste_t_clara_parametros(item)
  exportacao_clara_chamada(
    "comparar_medias",
    argumentos = list(
      resposta          = exportacao_nome_clara(q$resposta),
      grupos            = exportacao_nome_clara(q$grupo),
      rotulo_resposta   = encodeString(q$rotulo_resposta, quote = '"'),
      rotulo_grupos     = encodeString(q$rotulo_grupos, quote = '"'),
      confianca         = format(q$confianca, digits = 15, decimal.mark = "."),
      variancias_iguais = if (q$variancias_iguais) "TRUE" else "FALSE",
      alternativa       = encodeString(q$alternativa, quote = '"')
    ),
    notas = c(
      rotulo_resposta   = paste0("no texto e na figura", if (!q$rotulo_y_escrito) ', ex.: "Peso final (g)"'),
      rotulo_grupos     = paste0("no texto e na figura", if (!q$rotulo_x_escrito) ', ex.: "Ração"'),
      variancias_iguais = if (q$variancias_iguais) "TRUE: teste t de Student; FALSE: de Welch" else
        "FALSE: teste t de Welch; TRUE: de Student",
      alternativa       = '"bilateral", "maior" ou "menor" (1º grupo contra o 2º)'
    ),
    forma = forma)
}

# Os textos padrão das seções do relatório do teste t em ClaRa. Métodos:
# só o teste que o script usa (Student ou Welch; bilateral ou unilateral).
exportacao_teste_t_clara_textos <- function(item) {
  q <- exportacao_teste_t_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- switch(q$alternativa,
    bilateral = "A hipótese alternativa foi bilateral (as médias diferem, em qualquer sentido).",
    maior = "A hipótese alternativa, definida no planejamento, foi unilateral: a média do primeiro grupo maior que a do segundo.",
    menor = "A hipótese alternativa, definida no planejamento, foi unilateral: a média do primeiro grupo menor que a do segundo.")
  pressupostos <- if (q$variancias_iguais) paste(
    "A normalidade da resposta foi avaliada em cada grupo pelo teste de Shapiro-Wilk, e a",
    "igualdade das variâncias pelo teste de Levene, do pacote `car` [@fox2019].") else paste(
    "A normalidade da resposta foi avaliada em cada grupo pelo teste de Shapiro-Wilk; o teste",
    "de Welch não supõe variâncias iguais.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      "O teste t para duas amostras independentes compara a média de uma variável numérica entre dois grupos e avalia se a diferença observada escapa ao acaso.", "",
      sprintf("Neste estudo, comparou-se %s entre os dois grupos de %s.", q$rotulo_resposta, q$rotulo_grupos)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(sprintf("As análises foram feitas no R [@rcore2025]. Compararam-se as médias de %s entre os dois grupos de %s pelo %s, com intervalo de confiança de %s%% e nível de significância de %s.",
                    q$rotulo_resposta, q$rotulo_grupos, q$nome_teste, ic, alfa), hipotese), "",
      paste(pressupostos, "Os testes formais foram lidos junto com os gráficos de resíduos, que",
            "acompanham o roteiro de análise [@kozak2018]. O tamanho de efeito foi descrito pelo d de",
            "Cohen e pelo g de Hedges, com intervalos de confiança, pelo pacote `effectsize`",
            "[@benshachar2020]. As figuras foram construídas com o `ggplot2` [@wickham2016]."), "",
      "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete a magnitude da diferença e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que as médias dos grupos diferem além do esperado pelo acaso, mas não descreve, sozinha, o mecanismo. A significância diz que a diferença existe; o tamanho do efeito diz o quanto ela importa."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os pressupostos.*", "")
  )
}

exportacao_teste_t_clara_marcadores_script <- function(item) {
  q <- exportacao_teste_t_clara_parametros(item)
  unilateral <- q$alternativa != "bilateral"
  titulo <- if (nzchar(q$titulo)) q$titulo else "Teste t de duas amostras"
  list(
    TITULO_COMENTARIO = toupper(titulo),
    PERGUNTA_COMENTARIO = switch(q$alternativa,
      bilateral = sprintf("a média de %s difere entre os dois grupos de %s?", q$rotulo_resposta, q$rotulo_grupos),
      maior = sprintf("a média de %s no primeiro grupo de %s é maior que no segundo?", q$rotulo_resposta, q$rotulo_grupos),
      menor = sprintf("a média de %s no primeiro grupo de %s é menor que no segundo?", q$rotulo_resposta, q$rotulo_grupos)),
    CHAMADA_COMPARAR = exportacao_teste_t_clara_chamada(item, "script"),
    COMENTARIO_COMPARAR = c(
      sprintf("# Resumo, %s, pressupostos e letras, numa função só.", q$nome_teste),
      "# A diferença é a média do primeiro grupo (na ordem dos níveis) menos a do",
      "# segundo. Os rótulos ficam no resultado: gráficos e textos os usam.",
      if (identical(item$tipo, "anova_um_fator")) c(
        "# A análise veio da tela da ANOVA: com dois grupos, comparar_medias()",
        "# faz o teste t, que dá o mesmo p da ANOVA."),
      if (unilateral) c(
        "# A hipótese é unilateral: o intervalo da diferença fica aberto de um lado",
        "# (+∞ ou -∞). Ela precisa ter sido decidida antes de olhar os dados.")),
    NOME_TESTE = q$nome_teste,
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "script"),
    COMENTARIO_PRESSUPOSTOS = if (q$variancias_iguais) "Shapiro-Wilk em cada grupo e Levene, com a leitura" else
      "Shapiro-Wilk em cada grupo, com a leitura"
  )
}

exportacao_teste_t_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_teste_t_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_teste_t_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_teste_t_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    NOME_TESTE = q$nome_teste,
    TBL_TESTE_CAP = paste0(
      toupper(substr(q$nome_teste, 1, 1)), substring(q$nome_teste, 2),
      " para a diferença entre as médias (primeiro grupo menos o segundo). ",
      "IC: intervalo de confiança", if (q$alternativa != "bilateral") ", aberto de um lado", "; ",
      "GL: graus de liberdade.")
  ))
}

exportacao_teste_t_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_teste_t_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    GRUPO = q$rotulo_grupos,
    NOME_TESTE = q$nome_teste,
    HIPOTESE_README = switch(q$alternativa,
      bilateral = "bilateral (`alternativa = \"bilateral\"`): as médias diferem, em qualquer sentido",
      maior = "unilateral (`alternativa = \"maior\"`): a média do primeiro grupo é maior que a do segundo",
      menor = "unilateral (`alternativa = \"menor\"`): a média do primeiro grupo é menor que a do segundo")
  ))
}

# ---- Teste t de uma amostra e pareado em ClaRa ---------------------------------
# A rota ClaRa das duas formas do teste t sem grupos: comparar_medias() com
# referencia (uma amostra) ou com antes e depois (pareado). Os parâmetros da
# tela (variavel e media_hipotetica; variavel_1 e variavel_2) viram uma lista
# só, de onde saem a chamada, os marcadores e os textos. No pareado, a
# variável 1 da tela é antes e a 2 é depois: a diferença é depois menos antes.
exportacao_t_sem_grupos_clara_parametros <- function(item) {
  p <- item$parametros
  pareado <- identical(item$tipo, "teste_t_paired")
  alternativa_r <- as.character(p$alternativa %||% "two.sided")
  alternativa <- c(two.sided = "bilateral", greater = "maior", less = "menor")[[alternativa_r]]
  resposta <- as.character(p$variavel %||% "resposta")
  antes <- as.character(p$variavel_1 %||% "antes")
  depois <- as.character(p$variavel_2 %||% "depois")
  referencia <- suppressWarnings(as.numeric(p$media_hipotetica %||% 0))
  rotulo_antes <- exportacao_clara_rotulo(p$rotulo_1, antes)
  rotulo_depois <- exportacao_clara_rotulo(p$rotulo_2, depois)
  list(
    pareado = pareado,
    resposta = resposta,
    antes = antes,
    depois = depois,
    referencia = referencia,
    referencia_r = format(referencia, digits = 15, decimal.mark = "."),
    referencia_texto = format(referencia, digits = 15, decimal.mark = ","),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_y, if (pareado) "Valor medido" else resposta),
    rotulo_y_escrito = exportacao_clara_escrito(p$rotulo_y),
    rotulo_antes = rotulo_antes,
    rotulo_depois = rotulo_depois,
    confianca = p$nivel_confianca %||% .95,
    alternativa = alternativa,
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    nome_teste = paste0(if (pareado) "teste t pareado" else "teste t de uma amostra",
                        if (alternativa != "bilateral") " unilateral")
  )
}

# A rota vale para um projeto com uma execução só: um teste t de uma amostra,
# com referência numérica, ou um pareado com duas colunas diferentes.
exportacao_t_sem_grupos_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  if (!is.element(item$tipo, c("teste_t_one_val", "teste_t_paired"))) return(FALSE)
  if (!is.element(as.character(item$parametros$alternativa %||% "two.sided"),
                  c("two.sided", "greater", "less"))) return(FALSE)
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  if (q$pareado) !identical(q$antes, q$depois) else
    length(q$referencia) == 1L && is.finite(q$referencia)
}

# A chamada de comparar_medias(), nas três formas (ver
# exportacao_anova_clara_chamada()). A alternativa vai sempre escrita.
exportacao_t_sem_grupos_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  argumentos <- if (q$pareado) list(
    antes           = exportacao_nome_clara(q$antes),
    depois          = exportacao_nome_clara(q$depois),
    rotulo_resposta = texto(q$rotulo_resposta),
    rotulo_antes    = texto(q$rotulo_antes),
    rotulo_depois   = texto(q$rotulo_depois)
  ) else list(
    resposta        = exportacao_nome_clara(q$resposta),
    referencia      = q$referencia_r,
    rotulo_resposta = texto(q$rotulo_resposta)
  )
  argumentos <- c(argumentos, list(
    confianca   = format(q$confianca, digits = 15, decimal.mark = "."),
    alternativa = texto(q$alternativa)
  ))
  exportacao_clara_chamada(
    "comparar_medias",
    argumentos = argumentos,
    notas = c(
      antes           = "a primeira medida de cada indivíduo",
      depois          = "a segunda; a diferença é depois menos antes",
      referencia      = "o valor com que a média é comparada",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_y_escrito) ', ex.: "Peso (g)"'),
      rotulo_antes    = 'nome da 1ª medida, ex.: "Início"',
      rotulo_depois   = 'nome da 2ª medida, ex.: "Fim"',
      alternativa     = if (q$pareado) '"bilateral", "maior" ou "menor" (depois contra antes)' else
        '"bilateral", "maior" ou "menor" (a média contra a referência)'
    )[names(argumentos)[names(argumentos) %in% c("antes", "depois", "referencia", "rotulo_resposta",
                                                   "rotulo_antes", "rotulo_depois", "alternativa")]],
    forma = forma)
}

# A hipótese em palavras, para o README, os métodos e o roteiro.
exportacao_t_sem_grupos_clara_hipotese <- function(q) {
  if (q$pareado) switch(q$alternativa,
    bilateral = sprintf("a média difere entre %s e %s?", q$rotulo_antes, q$rotulo_depois),
    maior = sprintf("a média de %s é maior que a de %s?", q$rotulo_depois, q$rotulo_antes),
    menor = sprintf("a média de %s é menor que a de %s?", q$rotulo_depois, q$rotulo_antes))
  else switch(q$alternativa,
    bilateral = sprintf("a média de %s difere de %s?", q$rotulo_resposta, q$referencia_texto),
    maior = sprintf("a média de %s é maior que %s?", q$rotulo_resposta, q$referencia_texto),
    menor = sprintf("a média de %s é menor que %s?", q$rotulo_resposta, q$referencia_texto))
}

# Os textos padrão das seções do relatório.
exportacao_t_sem_grupos_clara_textos <- function(item) {
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- if (q$alternativa == "bilateral") "A hipótese alternativa foi bilateral." else
    paste0("A hipótese alternativa, definida no planejamento, foi unilateral: ",
           if (q$pareado) sprintf("a média de %s %s que a de %s.", q$rotulo_depois, q$alternativa, q$rotulo_antes)
           else sprintf("a média %s que o valor de referência.", q$alternativa))
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      if (q$pareado) paste(
        "Duas medidas da mesma unidade (o mesmo peixe, o mesmo tanque) permitem estudar a",
        "mudança entre elas. O teste t pareado analisa a média das diferenças de cada par,",
        "o que desconta a variação entre os indivíduos.") else paste(
        "O teste t de uma amostra compara a média de uma variável numérica com um valor de",
        "referência definido antes da análise: uma norma, um valor da literatura ou a meta",
        "da produção."), "",
      if (q$pareado) sprintf("Neste estudo, compararam-se as medidas %sem %s e em %s.",
                             if (q$rotulo_y_escrito) paste0("de ", q$rotulo_resposta, " ") else "",
                             q$rotulo_antes, q$rotulo_depois)
      else sprintf("Neste estudo, comparou-se a média de %s com o valor de referência %s.",
                   q$rotulo_resposta, q$referencia_texto)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(if (q$pareado) sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. A diferença de cada par foi calculada",
        "como %s menos %s, e a média das diferenças foi comparada com zero pelo %s, com",
        "intervalo de confiança de %s%% e nível de significância de %s."),
        q$rotulo_depois, q$rotulo_antes, q$nome_teste, ic, alfa)
        else sprintf(paste(
          "As análises foram feitas no R [@rcore2025]. A média de %s foi comparada com o",
          "valor de referência %s pelo %s, com intervalo de confiança de %s%% e nível de",
          "significância de %s."), q$rotulo_resposta, q$referencia_texto, q$nome_teste, ic, alfa),
        hipotese), "",
      paste(if (q$pareado) "A normalidade das diferenças foi avaliada pelo teste de Shapiro-Wilk e pelo gráfico Q-Q."
            else "A normalidade da resposta foi avaliada pelo teste de Shapiro-Wilk e pelo gráfico Q-Q.",
            if (q$pareado) "O tamanho de efeito foi descrito pelo dz de Cohen e pelo gz de Hedges,"
            else "O tamanho de efeito foi descrito pelo d de Cohen e pelo g de Hedges,",
            "com intervalos de confiança, pelo pacote `effectsize` [@benshachar2020]. As figuras",
            "foram construídas com o `ggplot2` [@wickham2016]."), "",
      if (q$pareado) "A correspondência das duas medidas de cada unidade e a independência entre as unidades dependem do delineamento e devem ser justificadas."
      else "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete a magnitude da diferença e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      if (q$pareado) "Uma diferença estatisticamente significativa indica que a mudança média entre as duas medidas vai além do esperado pelo acaso, mas não identifica, sozinha, a sua causa: sem um grupo de controle, o tempo e outros fatores também mudam entre uma medida e a outra."
      else "Uma diferença estatisticamente significativa indica que a média se afasta do valor de referência além do esperado pelo acaso. A significância diz que a diferença existe; o tamanho do efeito e o intervalo dizem o quanto ela importa."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os pressupostos.*", "")
  )
}

exportacao_t_sem_grupos_clara_marcadores_script <- function(item) {
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  titulo <- if (nzchar(q$titulo)) q$titulo else if (q$pareado) "Teste t pareado" else "Teste t de uma amostra"
  list(
    TITULO_COMENTARIO = toupper(titulo),
    PERGUNTA_COMENTARIO = exportacao_t_sem_grupos_clara_hipotese(q),
    COMENTARIO_GLIMPSE = if (q$pareado) "# A base pronta: as duas medidas devem ser números (dbl), uma linha por indivíduo." else
      "# A base pronta: a resposta deve ser número (dbl).",
    CHAMADA_COMPARAR = exportacao_t_sem_grupos_clara_chamada(item, "script"),
    COMENTARIO_COMPARAR = c(
      sprintf("# Resumo, %s e pressuposto, numa função só.", q$nome_teste),
      if (q$pareado) c(
        "# A diferença de cada par é depois menos antes; o teste compara a média",
        "# das diferenças com zero. Os rótulos ficam no resultado: gráficos e",
        "# textos os usam.") else c(
        "# A diferença é a média menos a referência. Os rótulos ficam no",
        "# resultado: gráficos e textos os usam."),
      if (q$alternativa != "bilateral") c(
        "# A hipótese é unilateral: o intervalo da diferença fica aberto de um lado",
        "# (+∞ ou -∞). Ela precisa ter sido decidida antes de olhar os dados.")),
    COMENTARIO_EFEITO = if (q$pareado)
      "# Tamanho de efeito: dz de Cohen e gz de Hedges (a média das diferenças em DP das diferenças)." else
      "# Tamanho de efeito: d de Cohen e g de Hedges (a distância à referência em DP).",
    COMENTARIO_RESUMO = if (q$pareado) "# n, média, DP, EP e IC de cada medida e da diferença" else
      "# n, média, DP, EP e IC da amostra",
    NOME_TESTE = q$nome_teste,
    COMENTARIO_PRESSUPOSTO = if (q$pareado) "Shapiro-Wilk nas diferenças, com a leitura" else
      "Shapiro-Wilk na resposta, com a leitura",
    COMENTARIO_FIGURA = if (q$pareado) c(
      "# 6.1 Figura principal, a que vai para o artigo: as duas medidas lado a lado,",
      "# com uma linha ligando as de cada indivíduo. Todas as escolhas escritas.") else c(
      "# 6.1 Figura principal, a que vai para o artigo: as observações, a média e a",
      "# linha tracejada da referência. Todas as escolhas escritas."),
    COMENTARIO_QQ = if (q$pareado) "# 6.2 Q-Q: pontos perto da reta, diferenças compatíveis com a normal." else
      "# 6.2 Q-Q: pontos perto da reta, observações compatíveis com a normal.",
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "script", grupos = FALSE),
    NOME_RESUMO = if (q$pareado) "resumo_medidas" else "resumo_amostra"
  )
}

exportacao_t_sem_grupos_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  aberto <- if (q$alternativa != "bilateral") ", aberto de um lado" else ""
  c(exportacao_clara_secoes(manifesto, exportacao_t_sem_grupos_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_t_sem_grupos_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "relatorio", grupos = FALSE),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = q$nome_teste,
    NOME_TESTE = q$nome_teste,
    TBL_TESTE_CAP = paste0(
      toupper(substr(q$nome_teste, 1, 1)), substring(q$nome_teste, 2),
      if (q$pareado) ": a média das diferenças (depois menos antes, em cada par). " else
        ": a média comparada com o valor de referência. ",
      "IC: intervalo de confiança", aberto, "; GL: graus de liberdade."),
    TBL_RESUMO_CAP = if (q$pareado)
      "Média ± desvio padrão (DP) e intervalo de confiança (IC) da média de cada medida e da diferença entre elas." else
      "Média ± desvio padrão (DP) e intervalo de confiança (IC) da média da amostra.",
    FRASE_TABELA = if (q$pareado) "A @tbl-medias resume as duas medidas e a diferença entre elas." else
      "A @tbl-medias resume a amostra.",
    FRASE_FIGURA = if (q$pareado) paste(
      "A @fig-medias apresenta as duas medidas de cada indivíduo, ligadas por uma linha,",
      "com as médias e seus intervalos. Ver cada par preserva a informação que o teste",
      "usa [@weissgerber2015].") else paste(
      "A @fig-medias apresenta as observações, a média com seu intervalo e o valor de",
      "referência. Cada observação aparece como ponto, o que preserva a distribuição dos",
      "dados [@weissgerber2015].")
  ))
}

exportacao_t_sem_grupos_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_t_sem_grupos_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    DESCRICAO = if (q$pareado) "um teste t pareado (duas medidas do mesmo indivíduo)" else
      "um teste t de uma amostra (a média contra um valor de referência)",
    VARIAVEIS_README = if (q$pareado) c(
      sprintf("- primeira medida (antes): **%s**;", q$rotulo_antes),
      sprintf("- segunda medida (depois): **%s**;", q$rotulo_depois)) else c(
      sprintf("- resposta: **%s**;", q$rotulo_resposta),
      sprintf("- valor de referência: **%s**;", q$referencia_texto)),
    NOME_TESTE = q$nome_teste,
    HIPOTESE_README = paste0(
      if (q$alternativa == "bilateral") "bilateral" else "unilateral",
      " (`alternativa = \"", q$alternativa, "\"`): ",
      sub("\\?$", "", exportacao_t_sem_grupos_clara_hipotese(q))),
    METODO_README = if (q$pareado) paste(
      "A diferença de cada par é a segunda medida menos a primeira (`depois`",
      "menos `antes`), e o teste compara a média das diferenças com zero. O",
      "pressuposto é a normalidade das diferenças, não a das medidas.") else paste(
      "A diferença é a média menos o valor de referência, que precisa ter sido",
      "escolhido antes da coleta. O pressuposto é a normalidade da resposta.")
  ))
}

# ---- Variâncias em ClaRa -------------------------------------------------------
# A rota ClaRa das duas telas de variâncias: comparar_variancias() com
# dp_referencia (tipo qui_quadrado_variancia, uma variância) ou com grupos (tipo
# teste_f_variancias, duas). O argumento normalidade vai sempre escrito: na
# tela, o automático escolhe pelo Shapiro-Wilk e guarda a escolha em
# normalidade_usada, como o Levene na ANOVA de um fator. Um registro antigo, sem
# ela, supõe a distribuição normal, que era o que a tela fazia.
exportacao_variancias_clara_parametros <- function(item) {
  p <- item$parametros
  uma <- identical(item$tipo, "qui_quadrado_variancia")
  resposta <- as.character((if (uma) p$variavel else p$resposta) %||% "resposta")
  grupo <- as.character(p$grupo %||% "grupo")
  referencia <- suppressWarnings(as.numeric(p$desvio_hipotetico %||% NA_real_))
  alternativa <- c(two.sided = "bilateral", greater = "maior", less = "menor")[
    as.character(p$alternativa %||% "two.sided")]
  normalidade <- !isFALSE(p$normalidade_usada)
  list(
    uma = uma,
    resposta = resposta,
    grupo = if (!uma) grupo,
    referencia = referencia,
    referencia_r = format(referencia, digits = 15, decimal.mark = "."),
    referencia_texto = format(referencia, digits = 15, decimal.mark = ","),
    normalidade = normalidade,
    automatica = identical(p$normalidade, "auto"),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, grupo),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95,
    alternativa = unname(alternativa),
    # As casas decimais do DP, que a tela escolheu pelo tamanho dele.
    casas = as.integer(p$casas %||% 1L),
    nome_teste = if (uma) {
      if (normalidade) "qui-quadrado para uma variância" else "teste de Bonett para uma variância"
    } else if (normalidade) "teste F para duas variâncias" else "teste de Levene centrado na mediana"
  )
}

# A rota vale para um projeto com uma execução só, com o que comparar.
exportacao_variancias_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !is.element(item$tipo, c("qui_quadrado_variancia", "teste_f_variancias"))) return(FALSE)
  q <- exportacao_variancias_clara_parametros(item)
  if (is.na(q$alternativa)) return(FALSE)
  if (q$uma) length(q$referencia) == 1L && is.finite(q$referencia) && q$referencia > 0 else
    !identical(q$resposta, q$grupo)
}

# A chamada, nas três formas (exportacao_clara_chamada()).
exportacao_variancias_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_variancias_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "comparar_variancias",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta)),
      if (q$uma) list(dp_referencia = q$referencia_r) else list(grupos = exportacao_nome_clara(q$grupo)),
      list(normalidade = if (q$normalidade) "TRUE" else "FALSE",
           rotulo_resposta = texto(q$rotulo_resposta)),
      if (!q$uma) list(rotulo_grupos = texto(q$rotulo_grupos)),
      list(confianca = format(q$confianca, digits = 15, decimal.mark = "."),
           alternativa = texto(q$alternativa))),
    notas = c(
      dp_referencia   = "um desvio padrão, na unidade da medida",
      normalidade     = if (q$uma) "TRUE: qui-quadrado; FALSE: método de Bonett" else
        "TRUE: teste F; FALSE: Levene e Bonett",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso (g)"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Origem"'),
      alternativa     = if (q$uma) '"bilateral", "maior" ou "menor" (o DP contra a referência)' else
        '"bilateral", "maior" ou "menor" (o 1º grupo contra o 2º)'
    ),
    forma = forma)
}

# A figura principal: caixas com as observações e a barra da média ± DP.
exportacao_variancias_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_variancias_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_boxplot",
    list(titulo = exportacao_clara_titulo_arg(q$titulo), explicacao = f$explicacao,
         tamanho_texto = "12", fonte = f$fonte),
    notas_script = exportacao_clara_figura_notas[c("explicacao", "fonte")],
    forma = forma)
}

# A pergunta em palavras, para o roteiro e o README.
exportacao_variancias_clara_pergunta <- function(q) {
  if (q$uma) switch(q$alternativa,
    bilateral = sprintf("o desvio padrão de %s difere de %s?", q$rotulo_resposta, q$referencia_texto),
    maior = sprintf("o desvio padrão de %s é maior que %s?", q$rotulo_resposta, q$referencia_texto),
    menor = sprintf("o desvio padrão de %s é menor que %s?", q$rotulo_resposta, q$referencia_texto))
  else sprintf("a variação de %s %s de %s?", q$rotulo_resposta,
    switch(q$alternativa, bilateral = "difere entre os dois grupos",
           maior = "é maior no primeiro que no segundo grupo",
           menor = "é menor no primeiro que no segundo grupo"), q$rotulo_grupos)
}

# Os textos padrão das seções do relatório.
exportacao_variancias_clara_textos <- function(item) {
  q <- exportacao_variancias_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- if (q$alternativa == "bilateral") "A hipótese alternativa foi bilateral." else
    paste0("A hipótese alternativa, definida no planejamento, foi unilateral: ",
           if (q$uma) sprintf("o desvio padrão %s que a referência.", q$alternativa) else
             sprintf("a variância do primeiro grupo %s que a do segundo.", q$alternativa))
  metodo <- if (q$uma) sprintf(if (q$normalidade) paste(
    "O desvio padrão de %s foi comparado com o valor de referência %s pelo teste qui-quadrado para",
    "uma variância [@zar2010], com o intervalo de confiança de %s%% do desvio padrão e nível de",
    "significância de %s.") else paste(
    "O desvio padrão de %s foi comparado com o valor de referência %s pelo método de Bonett, que não",
    "supõe distribuição normal [@bonett2006dp], com o intervalo de confiança de %s%% do desvio padrão",
    "e nível de significância de %s."), q$rotulo_resposta, q$referencia_texto, ic, alfa) else
    sprintf(if (q$normalidade) paste(
      "As variâncias de %s nos dois grupos de %s foram comparadas pelo teste F [@zar2010], com o",
      "intervalo de confiança de %s%% da razão dos desvios padrão e nível de significância de %s.") else paste(
      "As variâncias de %s nos dois grupos de %s foram comparadas pelo teste de Levene centrado na",
      "mediana [@brown1974], que não supõe distribuição normal. O intervalo de confiança de %s%% da razão",
      "dos desvios padrão foi calculado pelo método de Bonett [@bonett2006razao], e adotou-se nível de",
      "significância de %s."), q$rotulo_resposta, q$rotulo_grupos, ic, alfa)
  conferencia <- if (q$uma) {
    if (q$normalidade) "O resultado foi conferido pelo método de Bonett, que não supõe distribuição normal [@bonett2006dp]." else
      "O resultado foi conferido pelo teste qui-quadrado, que a supõe [@zar2010]."
  } else if (q$normalidade)
    "O resultado foi conferido pelo teste de Levene centrado na mediana, que não supõe distribuição normal [@brown1974]." else
    "O resultado foi conferido pelo teste F, que a supõe [@zar2010]."
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Dois lotes podem ter a mesma média e variações muito diferentes. A uniformidade do tamanho, a",
            "regularidade das capturas e a precisão de um instrumento são perguntas sobre a variação, e não",
            "sobre a média."), "",
      if (q$uma) sprintf("Neste estudo, comparou-se a variação de %s com um desvio padrão de referência de %s.",
                         q$rotulo_resposta, q$referencia_texto) else
        sprintf("Neste estudo, comparou-se a variação de %s entre os dois grupos de %s.",
                q$rotulo_resposta, q$rotulo_grupos)),
    metodos = c(
      if (q$uma) "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral e as unidades de medida. Diga de onde vem o desvio padrão de referência (uma norma, a literatura, a meta do processo).*" else
        "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste("As análises foram feitas no R [@rcore2025].", metodo, hipotese, conferencia), "",
      paste(if (q$uma) "A normalidade da resposta foi avaliada pelo teste de Shapiro-Wilk e pelo gráfico Q-Q." else
              "A normalidade em cada grupo foi avaliada pelo teste de Shapiro-Wilk e pelo gráfico Q-Q.",
            if (q$uma) "O tamanho de efeito foi descrito pela razão entre o desvio padrão e a referência." else
              "O tamanho de efeito foi descrito pela razão dos desvios padrão, e a variação relativa, pelo coeficiente de variação (CV).",
            "As figuras foram construídas com o `ggplot2` [@wickham2016]."), "",
      "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: diga o que uma variação maior ou menor significa no seu problema, compare com outros estudos e inclua as referências consultadas.*", "",
      paste(if (q$uma) "A diferença entre o desvio padrão e a referência não diz a sua causa." else
              "Uma variação diferente não diz a sua causa.",
            "Misturas de tamanhos, idades ou origens, erros de medida e valores extremos também aumentam o",
            "desvio padrão; convém examinar os pontos da figura antes de interpretar.")),
    conclusao = c(
      "*Sugestão de redação: responda à pergunta em poucas frases, com a magnitude, a incerteza e os limites do delineamento.*")
  )
}

exportacao_variancias_clara_marcadores_script <- function(item) {
  q <- exportacao_variancias_clara_parametros(item)
  titulo <- if (nzchar(q$titulo)) q$titulo else if (q$uma) "Uma variância" else "Duas variâncias"
  list(
    TITULO_COMENTARIO = toupper(titulo),
    PERGUNTA_COMENTARIO = exportacao_variancias_clara_pergunta(q),
    COMENTARIO_GLIMPSE = if (q$uma) "# A base pronta: a resposta deve ser número (dbl)." else
      "# A base pronta: a resposta deve ser número (dbl) e os grupos, fator (fct).",
    COMENTARIO_COMPARAR = c(
      "# Resumo, teste e pressuposto, numa função só. normalidade = diz qual dos dois",
      if (q$uma) c("# caminhos conclui: o qui-quadrado, que supõe distribuição normal, ou o método",
                   "# de Bonett, que não a supõe.") else
        c("# caminhos conclui: o teste F, que supõe distribuição normal, ou o Levene com o",
          "# intervalo de Bonett, que não a supõem."),
      if (q$automatica) sprintf("# A Trilha escreveu %s pelo Shapiro-Wilk desta base.",
                                if (q$normalidade) "TRUE" else "FALSE"),
      if (q$uma) c("# A referência vem de uma norma, da literatura ou da meta do processo, e é",
                   "# escolhida antes de olhar os dados."),
      if (q$alternativa != "bilateral") c(
        "# A hipótese é unilateral: o intervalo fica aberto de um lado. Ela precisa ter",
        "# sido decidida antes de olhar os dados.")),
    CHAMADA_COMPARAR = exportacao_variancias_clara_chamada(item, "script"),
    COMENTARIO_EFEITO = if (q$uma)
      "# Tamanho de efeito: quantas vezes o desvio padrão é a referência." else c(
      "# Tamanho de efeito: a razão dos desvios padrão, a das variâncias e a dos",
      "# coeficientes de variação (CV), que compara a variação em relação à média."),
    COMENTARIO_RESUMO = if (q$uma) "# n, média, DP com IC, variância e CV" else
      "# n, média, DP com IC, variância e CV por grupo",
    COMENTARIO_PRESSUPOSTO = if (q$uma) "Shapiro-Wilk na resposta" else "Shapiro-Wilk em cada grupo",
    COMENTARIO_FIGURA = c(
      "# 6.1 Figura principal, a que vai para o artigo: caixas, observações e a barra",
      if (q$uma) "# da média ± DP, com a referência tracejada." else "# da média ± DP, a variação que o teste compara."),
    FIGURA_PRINCIPAL = exportacao_variancias_clara_figura(item, "script"),
    TRECHO_FIGURAS = c(
      "grafico_normal",
      if (!q$uma) c(
      "",
      "# 6.3 Resíduos: a faixa mais alta é a do grupo que varia mais. Um ponto muito",
      "# longe dos outros pode responder sozinho pela diferença.",
      "grafico_ajustados <- resultado |>",
      "  grafico_residuos()",
      "",
      "grafico_ajustados")),
    CASAS = as.character(q$casas),
    TRECHO_CV = if (q$uma) c(
      "# O intervalo do desvio padrão diz com que valores os dados são compatíveis:",
      "textos$precisao") else c(
      "# Médias muito diferentes: o desvio padrão costuma crescer com a média, e o CV",
      "# compara a variação relativa (vazio quando as médias são parecidas).",
      "textos$cv",
      "",
      "# Para testar a variação relativa, compare as variâncias do logaritmo, numa base",
      "# própria: base |> mutate(log_resposta = log(resposta)), só com valores positivos."),
    SALVAR_FIGURAS = c("salvar_figuras(variacao = grafico_variacao,",
                       "               qq       = grafico_normal,",
                       if (!q$uma) "               residuos = grafico_ajustados,")
  )
}

exportacao_variancias_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_variancias_clara_parametros(item)
  citar <- function(x) encodeString(x, quote = '"')
  c(exportacao_clara_secoes(manifesto, exportacao_variancias_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_variancias_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_variancias_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = if (q$uma) "variância contra um valor de referência" else "comparação de duas variâncias",
    CASAS = as.character(q$casas),
    # Só com grupos há CV a comparar.
    FRASE_CV = if (q$uma) "`r textos$precisao`" else "`r textos$cv` `r textos$precisao`",
    TBL_TESTE_CAP = citar(if (q$uma)
      sprintf("Desvio padrão de %s e comparação com a referência.", q$rotulo_resposta) else
      sprintf("Comparação das variâncias de %s entre os grupos de %s.", q$rotulo_resposta, q$rotulo_grupos)),
    TBL_RESUMO_CAP = citar(if (q$uma)
      sprintf("Média, desvio padrão e coeficiente de variação de %s.", q$rotulo_resposta) else
      sprintf("Média, desvio padrão e coeficiente de variação de %s em cada grupo de %s.",
              q$rotulo_resposta, q$rotulo_grupos)),
    FRASE_TABELA = if (q$uma) "A @tbl-resumo resume a amostra." else "A @tbl-resumo resume a variação em cada grupo.",
    FRASE_FIGURA = if (q$uma) paste(
      "A @fig-variacao apresenta as observações, com a média mais e menos um desvio padrão e a",
      "variação de referência.") else paste(
      "A @fig-variacao apresenta as observações de cada grupo, com a média mais e menos um desvio",
      "padrão. Cada observação aparece como ponto, o que preserva a distribuição dos dados",
      "[@weissgerber2015].")
  ))
}

exportacao_variancias_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_variancias_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    DESCRICAO = if (q$uma) "a comparação de uma variância com um valor de referência" else
      "a comparação das variâncias de dois grupos",
    VARIAVEIS_README = c(
      sprintf("- resposta: **%s**;", q$rotulo_resposta),
      if (q$uma) sprintf("- desvio padrão de referência: **%s**;", q$referencia_texto) else
        sprintf("- grupos: **%s**;", q$rotulo_grupos)),
    NOME_TESTE = q$nome_teste,
    PERGUNTA_README = exportacao_variancias_clara_pergunta(q),
    HIPOTESE_README = paste0(if (q$alternativa == "bilateral") "bilateral" else "unilateral",
                             " (`alternativa = \"", q$alternativa, "\"`)"),
    NORMALIDADE_README = if (q$normalidade) "TRUE" else "FALSE",
    METODO_README = if (q$uma) paste(
      "Com `normalidade = TRUE`, conclui o qui-quadrado para uma variância; com `FALSE`, o método de",
      "Bonett, que não supõe distribuição normal. O qui-quadrado depende muito da normalidade, mesmo",
      "em amostras grandes. A referência é um desvio padrão, na unidade da medida; se a sua for uma",
      "variância, tire a raiz com `sqrt()`.") else paste(
      "Com `normalidade = TRUE`, conclui o teste F; com `FALSE`, o Levene centrado na mediana, com o",
      "intervalo de Bonett, que não supõem distribuição normal. O F depende muito da normalidade, mesmo",
      "em amostras grandes.")
  ))
}

# ---- Regressão linear simples em ClaRa --------------------------------------
# A rota ClaRa da regressão linear simples: uma reta só, com
# relacionar_variaveis(). A variável de grupo da tela só colore os pontos de
# grafico_reta(); com "uma reta por grupo" marcada, ela vira o argumento
# grupos, e o projeto sai pelo molde retas_clara, logo adiante. Os parâmetros
# da tela viram uma lista só, de onde saem a chamada, os marcadores e os textos.
exportacao_regressao_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% "resposta")
  preditor <- as.character(p$preditor %||% "preditor")
  grupo <- as.character(p$grupo %||% "none")
  list(
    resposta = resposta,
    preditor = preditor,
    grupo = if (identical(grupo, "none") || !nzchar(grupo)) NULL else grupo,
    por_grupo = nzchar(grupo) && !identical(grupo, "none") && isTRUE(p$regressao_por_grupo),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupo, grupo),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupo),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_preditor = exportacao_clara_rotulo(p$rotulo_preditor, preditor),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_preditor_escrito = exportacao_clara_escrito(p$rotulo_preditor),
    confianca = p$nivel_confianca %||% .95,
    autocorrelacao = isTRUE(p$avaliar_autocorrelacao),
    mostrar_equacao = !isFALSE(p$mostrar_equacao),
    titulo = trimws(as.character(p$titulo_personalizado %||% ""))
  )
}

# A regressão em ClaRa vale para um projeto com uma execução só: uma reta
# linear, sem retas separadas por grupo.
exportacao_regressao_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  exportacao_regressao_clara_simples(item)
}

# Uma reta só: modelo linear e, havendo grupo, sem uma reta por grupo.
exportacao_regressao_clara_simples <- function(item) {
  identical(item$tipo, "regressao_linear") &&
    identical(item$parametros$tipo_modelo %||% "linear", "linear") &&
    !exportacao_regressao_clara_parametros(item)$por_grupo
}

# Uma reta por grupo: o mesmo tipo de registro, com o grupo e a caixa marcada.
exportacao_retas_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(item$tipo, "regressao_linear") &&
    identical(item$parametros$tipo_modelo %||% "linear", "linear") &&
    exportacao_regressao_clara_parametros(item)$por_grupo
}

# A chamada de relacionar_variaveis(), nas três formas da ANOVA (ver
# exportacao_anova_clara_chamada()): "tela", "script" e "relatorio", com os
# mesmos argumentos. avaliar_autocorrelacao vai sempre escrito: é uma decisão
# sobre o delineamento.
exportacao_regressao_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_regressao_clara_parametros(item)
  exportacao_clara_chamada(
    "relacionar_variaveis",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           preditor = exportacao_nome_clara(q$preditor)),
      if (q$por_grupo) list(grupos = exportacao_nome_clara(q$grupo)),
      list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
           rotulo_preditor = encodeString(q$rotulo_preditor, quote = '"')),
      if (q$por_grupo) list(rotulo_grupos = encodeString(q$rotulo_grupos, quote = '"')),
      list(confianca              = format(q$confianca, digits = 15, decimal.mark = "."),
           avaliar_autocorrelacao = if (q$autocorrelacao) "TRUE" else "FALSE")
    ),
    notas = c(
      grupos                 = "uma reta para cada grupo",
      rotulo_resposta        = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso (g)"'),
      rotulo_preditor        = paste0("no texto e na figura", if (!q$rotulo_preditor_escrito) ', ex.: "Comprimento (cm)"'),
      rotulo_grupos          = paste0("no texto e na legenda", if (!q$rotulo_grupos_escrito) ', ex.: "Espécie"'),
      avaliar_autocorrelacao = "TRUE só se a ordem das linhas for a da coleta"
    ),
    forma = forma)
}

# grafico_reta(): a regressão. Com uma reta só, o grupo da tela colore os
# pontos; com uma reta por grupo, a cor já é a do grupo.
exportacao_regressao_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_regressao_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_reta",
    c(list(titulo          = exportacao_clara_titulo_arg(q$titulo),
           explicacao      = f$explicacao,
           mostrar_faixa   = "TRUE",
           mostrar_equacao = if (q$mostrar_equacao) "TRUE" else "FALSE"),
      if (!is.null(q$grupo) && !q$por_grupo) list(
        colorir_por  = exportacao_nome_clara(q$grupo),
        rotulo_cores = encodeString(q$rotulo_grupos, quote = '"')),
      list(cores         = '"ocean"',
           casas         = if (identical(forma, "relatorio")) "casas" else "2",
           tamanho_texto = "12",
           fonte         = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_equacao = if (q$por_grupo) "a equação e o R² de cada reta, na legenda" else
        "a equação da reta e o R² no canto",
      colorir_por     = "só a cor dos pontos; a reta é uma só",
      casas           = "casas dos coeficientes na equação"),
    forma = forma)
}

# Os textos padrão das seções do relatório da regressão em ClaRa.
exportacao_regressao_clara_textos <- function(item, import_info = list()) {
  q <- exportacao_regressao_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  # O exemplo do barbo, que a Trilha traz pronto, ganha os textos próprios.
  barbo <- identical(import_info$source, "package") &&
    identical(import_info$package_dataset, "morfometria_barbo")
  independencia <- if (q$autocorrelacao) paste(
    "A independência das observações foi conferida pelo teste de Durbin-Watson na ordem",
    "das linhas, que corresponde à ordem da coleta.") else paste(
    "A independência das observações depende do delineamento e deve ser justificada pela",
    "unidade amostral.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      if (barbo) paste0("A forma corporal dos peixes pode ser descrita pela relação entre suas medidas morfométricas. No conjunto `morfometria_barbo`, ", exportacao_pacote_dados(import_info), ", as medidas de *Barbus petenyi* já foram corrigidas alometricamente pelo comprimento padrão. Assim, a pergunta se refere à associação entre medidas de forma corporal, e não à velocidade de crescimento dos peixes. O conjunto é um recorte didático de dados disponibilizados no Mendeley Data [@takacs2022].") else
        "A regressão linear simples descreve como uma variável numérica muda, em média, com outra, e quanto da variação da primeira a reta explica.", "",
      sprintf("Neste estudo, examinou-se como %s varia em função de %s.", q$rotulo_resposta, q$rotulo_preditor)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      if (barbo) c(paste0("Utilizou-se o recorte `morfometria_barbo` ", exportacao_pacote_dados(import_info), ". A base de origem reúne indivíduos de cinco populações; filtros e exclusões aplicados neste projeto devem ser descritos. Uma reta conjunta descreve a associação no conjunto analisado e não separa relações dentro de cada população de diferenças entre populações."), ""),
      sprintf("As análises foram feitas no R [@rcore2025]. A relação entre %s (resposta) e %s (preditor) foi descrita por regressão linear simples, ajustada por mínimos quadrados, com intervalo de confiança de %s%% e nível de significância de %s.",
              q$rotulo_resposta, q$rotulo_preditor, ic, alfa), "",
      paste("A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk e a constância da",
            "variância pelo teste de Breusch-Pagan, do pacote `car` [@fox2019]; os testes foram lidos",
            "junto com os gráficos de resíduos [@kozak2018]. Observações com resíduo padronizado acima",
            "de 3, alavancagem acima de 2p/n ou distância de Cook acima de 4/n foram conferidas, sem",
            "exclusão automática. O tamanho de efeito foi descrito pelo R² e pelo r de Pearson, com",
            "intervalos de confiança [@benshachar2020]. As figuras foram construídas com o `ggplot2`",
            "[@wickham2016]."), "",
      independencia),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete a inclinação na unidade das variáveis e o R² no contexto do estudo, com as referências consultadas.*", "",
      if (barbo) "Neste exemplo, uma associação entre medidas corrigidas descreve covariação da forma corporal. Ela não demonstra crescimento individual nem um mecanismo causal. Como a base reúne cinco populações, diferenças entre elas podem contribuir para a associação conjunta; confira a dispersão por população e o delineamento antes de generalizar." else
        "A inclinação descreve a variação média observada na faixa dos dados. A interpretação causal, a extrapolação para fora dessa faixa e a generalização dependem do delineamento e do contexto científico."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os diagnósticos.*", "")
  )
}

exportacao_regressao_clara_marcadores_script <- function(item) {
  q <- exportacao_regressao_clara_parametros(item)
  titulo <- if (nzchar(q$titulo)) q$titulo else "Regressão linear simples"
  list(
    TITULO_COMENTARIO = toupper(titulo),
    PERGUNTA_COMENTARIO = sprintf("como %s varia, em média, em função de %s?",
                                  q$rotulo_resposta, q$rotulo_preditor),
    CHAMADA_RELACIONAR = exportacao_regressao_clara_chamada(item, "script"),
    COMENTARIO_RELACIONAR = c(
      "# Reta, coeficientes, ajuste, pressupostos e influência, numa função só.",
      "# Os rótulos ficam no resultado: gráficos e textos os usam.",
      if (q$autocorrelacao) c(
        "# A ordem das linhas é a ordem da coleta: por isso o Durbin-Watson entra",
        "# (avaliar_autocorrelacao = TRUE).") else c(
        "# A independência vem do delineamento; o Durbin-Watson só entra quando a",
        "# ordem das linhas é a ordem da coleta (avaliar_autocorrelacao = TRUE)."),
      if (!is.null(q$grupo)) c(
        sprintf("# Na tela, os pontos foram coloridos por %s; a reta é uma só, a de", q$grupo),
        "# todas as observações juntas.")),
    FIGURA_RETA = exportacao_regressao_clara_figura(item, "script"),
    COMENTARIO_PRESSUPOSTOS = if (q$autocorrelacao) "Shapiro-Wilk, Breusch-Pagan e Durbin-Watson, com a leitura" else
      "Shapiro-Wilk e Breusch-Pagan nos resíduos, com a leitura"
  )
}

exportacao_regressao_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_regressao_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_regressao_clara_textos(item, import_info)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_RELACIONAR = exportacao_regressao_clara_chamada(item, "relatorio"),
    FIGURA_RETA = exportacao_regressao_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    ROTULO_RESPOSTA = q$rotulo_resposta,
    ROTULO_PREDITOR = q$rotulo_preditor
  ))
}

exportacao_regressao_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_regressao_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    PREDITOR = q$rotulo_preditor
  ))
}

# ---- Uma reta por grupo em ClaRa --------------------------------------------
# A mesma relacionar_variaveis(), com grupos = (ClaRa 0.30.0). A chamada e a
# figura são as da regressão, acima; aqui ficam os textos e os marcadores.
exportacao_retas_clara_textos <- function(item) {
  q <- exportacao_regressao_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("A relação entre duas medidas pode mudar de um grupo para outro: machos e fêmeas, espécies",
            "ou locais podem crescer em proporções diferentes. Comparar as retas de cada grupo",
            "mostra se a mudança está na inclinação, na altura ou em nenhuma das duas."), "",
      sprintf("Neste estudo, examinou-se se a relação entre %s e %s muda com %s.",
              q$rotulo_preditor, q$rotulo_resposta, q$rotulo_grupos)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e como os grupos foram formados.*", "",
      sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. A relação entre %s (resposta) e %s (preditor) foi",
        "descrita por regressão linear, com uma reta para cada grupo de %s, num modelo só, ajustado por",
        "mínimos quadrados, com intervalo de confiança de %s%% e nível de significância de %s."),
        q$rotulo_resposta, q$rotulo_preditor, q$rotulo_grupos, ic, alfa), "",
      paste("As retas foram comparadas por testes F entre modelos, em duas etapas [@zar2010]. Primeiro,",
            "testou-se se as inclinações diferem, comparando o modelo com uma reta por grupo com o de",
            "retas paralelas (a interação entre o preditor e os grupos). Só quando não houve evidência",
            "de inclinações diferentes testou-se se as alturas diferem, comparando as retas paralelas",
            "com uma reta única. As inclinações foram comparadas duas a duas pelo teste de Tukey, com o",
            "pacote `emmeans` [@lenth2026], e as letras, com o `multcompView` [@graves2026]."), "",
      paste("A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk, a constância da",
            "variância ao longo das retas pelo de Breusch-Pagan e a igualdade das variâncias entre os",
            "grupos pelo de Levene, do pacote `car` [@fox2019]; os testes foram lidos junto com os",
            "gráficos de resíduos [@kozak2018]. O tamanho de efeito foi descrito pelo R² e pelo η²",
            "parcial, com intervalos de confiança [@benshachar2020]. As figuras foram construídas com",
            "o `ggplot2` [@wickham2016]."), "",
      if (q$autocorrelacao) paste(
        "A independência das observações foi conferida pelo teste de Durbin-Watson na ordem",
        "das linhas, que corresponde à ordem da coleta.") else paste(
        "A independência das observações depende do delineamento e deve ser justificada pela",
        "unidade amostral.")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as inclinações na unidade das variáveis e diga o que a diferença entre elas, ou a falta de diferença, significa para o organismo estudado, com as referências consultadas.*", "",
      paste("Com inclinações diferentes, a distância entre os grupos depende do valor do preditor, e",
            "não cabe resumi-la num número só. Com retas paralelas, a distância é a mesma em toda a",
            "faixa, e a análise de covariância, que supõe esse paralelismo, compara os grupos com o",
            "preditor no mesmo valor. A comparação só vale na faixa do preditor que os grupos têm em",
            "comum.")),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os diagnósticos.*", "")
  )
}

exportacao_retas_clara_marcadores_script <- function(item) {
  q <- exportacao_regressao_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Regressão com uma reta por grupo"),
    PERGUNTA_COMENTARIO = sprintf("a relação entre %s e %s muda com %s?",
                                  q$rotulo_preditor, q$rotulo_resposta, q$rotulo_grupos),
    CHAMADA_RELACIONAR = exportacao_regressao_clara_chamada(item, "script"),
    COMENTARIO_INDEPENDENCIA = if (q$autocorrelacao) c(
      "# A ordem das linhas é a ordem da coleta: por isso o Durbin-Watson entra",
      "# (avaliar_autocorrelacao = TRUE).") else c(
      "# A independência vem do delineamento; o Durbin-Watson só entra quando a",
      "# ordem das linhas é a ordem da coleta (avaliar_autocorrelacao = TRUE)."),
    FIGURA_RETAS = exportacao_regressao_clara_figura(item, "script")
  )
}

exportacao_retas_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_regressao_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_retas_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_RELACIONAR = exportacao_regressao_clara_chamada(item, "relatorio"),
    FIGURA_RETAS = exportacao_regressao_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    ROTULO_RESPOSTA = q$rotulo_resposta,
    ROTULO_PREDITOR = q$rotulo_preditor,
    ROTULO_GRUPOS = q$rotulo_grupos
  ))
}

exportacao_retas_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  c(exportacao_regressao_clara_marcadores_readme(item, nome_projeto, import_info),
    list(GRUPOS = exportacao_regressao_clara_parametros(item)$rotulo_grupos))
}

# ---- Correlação em ClaRa ---------------------------------------------------
# A rota ClaRa da tela da Correlação (tipo correlacao): correlacionar()
# (ClaRa 0.40.0). O método, Pearson ou
# Spearman, vai sempre escrito. A figura principal é grafico_dispersao().
exportacao_correlacao_clara_parametros <- function(item) {
  p <- item$parametros
  variavel_1 <- as.character(p$variavel_1 %||% "variavel_x")
  variavel_2 <- as.character(p$variavel_2 %||% "variavel_y")
  spearman <- identical(as.character(p$metodo %||% "pearson"), "spearman")
  list(
    x = variavel_1,
    y = variavel_2,
    spearman = spearman,
    metodo = if (spearman) "spearman" else "pearson",
    nome_metodo = if (spearman) "Spearman" else "Pearson",
    hipotese = as.character(p$hipotese %||% "bilateral"),
    rotulo_x = exportacao_clara_rotulo(p$rotulo_1, variavel_1),
    rotulo_y = exportacao_clara_rotulo(p$rotulo_2, variavel_2),
    rotulo_x_escrito = exportacao_clara_escrito(p$rotulo_1),
    rotulo_y_escrito = exportacao_clara_escrito(p$rotulo_2),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_correlacao_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "correlacao")
}

# A chamada de correlacionar(), nas três formas.
exportacao_correlacao_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_correlacao_clara_parametros(item)
  exportacao_clara_chamada(
    "correlacionar",
    argumentos = list(
      variavel_x  = exportacao_nome_clara(q$x),
      variavel_y  = exportacao_nome_clara(q$y),
      metodo      = encodeString(q$metodo, quote = '"'),
      alternativa = encodeString(q$hipotese, quote = '"'),
      rotulo_x    = encodeString(q$rotulo_x, quote = '"'),
      rotulo_y    = encodeString(q$rotulo_y, quote = '"'),
      confianca   = format(q$confianca, digits = 15, decimal.mark = ".")
    ),
    notas = c(
      metodo      = '"pearson" (reta) ou "spearman" (postos)',
      alternativa = '"maior" (positiva) ou "menor" (negativa)',
      rotulo_x    = paste0("no texto e na figura", if (!q$rotulo_x_escrito) ', ex.: "Comprimento (cm)"'),
      rotulo_y    = paste0("no texto e na figura", if (!q$rotulo_y_escrito) ', ex.: "Peso (g)"')
    ),
    forma = forma)
}

# grafico_dispersao(): os pontos, a tendência que guia o olhar e o coeficiente.
exportacao_correlacao_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_correlacao_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    list(titulo              = exportacao_clara_titulo_arg(q$titulo),
         explicacao          = f$explicacao,
         mostrar_tendencia   = "TRUE",
         mostrar_coeficiente = "TRUE",
         casas               = if (identical(forma, "relatorio")) "casas" else "2",
         tamanho_texto       = "12",
         fonte               = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      mostrar_tendencia   = "a linha tracejada, que só guia o olhar",
      mostrar_coeficiente = "o coeficiente, o IC, o p e o n no canto",
      casas               = "casas do coeficiente"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_correlacao_clara_textos <- function(item) {
  q <- exportacao_correlacao_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- switch(q$hipotese, maior = "unilateral (correlação positiva)",
                     menor = "unilateral (correlação negativa)", "bilateral")
  metodo <- if (q$spearman) paste(
    "pelo coeficiente de correlação de Spearman (ρ), calculado nos postos [@spearman1904], que",
    "descreve uma tendência só de subida ou só de descida e não supõe distribuição normal") else paste(
    "pelo coeficiente de correlação de Pearson (*r*), que descreve uma relação em linha reta",
    "[@zar2010]")
  intervalo <- if (q$spearman) paste(
    "pela transformação z de Fisher com o erro padrão de Bonett e Wright [@bonett2000]") else
    "pela transformação z de Fisher [@bonett2000]"
  pressupostos <- if (q$spearman) paste(
    "A forma da relação foi examinada no diagrama de dispersão.") else paste(
    "A normalidade de cada variável foi avaliada pelo teste de Shapiro-Wilk, lido junto com os",
    "gráficos quantil-quantil, e a forma da relação, no diagrama de dispersão.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("A correlação mede quanto duas variáveis numéricas variam juntas, sem apontar qual delas",
            "explica a outra. É o caminho quando as duas foram apenas observadas, sem que uma tenha",
            "sido controlada pelo pesquisador."), "",
      sprintf("Neste estudo, examinou-se se %s e %s variam juntas.", q$rotulo_x, q$rotulo_y)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      sprintf("A associação entre %s e %s foi medida %s. O teste foi %s, com nível de significância de %s, e o intervalo de confiança de %s%% foi obtido %s. O tamanho de efeito foi lido pelos critérios de Cohen [@cohen1988].",
              q$rotulo_x, q$rotulo_y, metodo, hipotese, alfa, ic, intervalo), "",
      paste(pressupostos, "As análises foram feitas no R [@rcore2025], e a figura, com o",
            "`ggplot2` [@wickham2016]."), "",
      paste("A independência das observações depende do delineamento e deve ser justificada pela",
            "unidade amostral.")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete o sentido e a força da correlação, com o seu intervalo, e compare-os com estudos do mesmo tema, incluindo as referências consultadas.*", "",
      paste("Uma terceira variável, ligada às duas, pode produzir a correlação observada. A",
            "interpretação vale para a faixa de valores amostrada.")),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com o coeficiente e o seu intervalo. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_correlacao_clara_marcadores_script <- function(item) {
  q <- exportacao_correlacao_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else paste("Correlação de", q$nome_metodo)),
    PERGUNTA_COMENTARIO = sprintf("%s e %s variam juntas?", q$rotulo_x, q$rotulo_y),
    EXPLICACAO_METODO = if (q$spearman) c(
      "# Aqui, o ρ de Spearman: o r calculado nos postos (a posição de cada valor",
      "# na ordem crescente). Serve a uma relação que só sobe ou só desce, em",
      "# linha reta ou não, e a medidas assimétricas ou com valores extremos.") else c(
      "# Aqui, o r de Pearson, que mede a relação em linha reta. Se a figura",
      "# mostrar uma curva ou pontos extremos, compare com o ρ de Spearman, em",
      "# resultado$coeficientes."),
    CHAMADA_RELACIONAR = exportacao_correlacao_clara_chamada(item, "script"),
    TABELAS_SCRIPT = c(
      sprintf("resultado$teste               # %s, IC, estatística do teste e p", if (q$spearman) "ρ" else "r"),
      "resultado$coeficientes        # o r e o ρ lado a lado, para comparar",
      "resultado$resumo              # cada variável: média, DP, mediana e quartis",
      sprintf("resultado$pressupostos        # %s", if (q$spearman) "a conta dos valores repetidos (empates)" else
        "Shapiro-Wilk de cada variável, com a leitura")),
    FIGURA_PRINCIPAL = exportacao_correlacao_clara_figura(item, "script"),
    TRECHO_QQ = if (q$spearman) c(
      "# O Spearman não supõe distribuição normal: não há Q-Q para conferir.") else c(
      "# 6.2 Q-Q de cada variável: pontos perto da reta, valores compatíveis com",
      "# a normal; caudas que se afastam indicam assimetria ou valores extremos.",
      "grafico_normal <- resultado |>",
      "  grafico_qq()",
      "",
      "grafico_normal"),
    SALVAR_FIGURAS = c(
      "salvar_figuras(dispersao = grafico_principal,",
      if (!q$spearman) "               qq        = grafico_normal,")
  )
}

exportacao_correlacao_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_correlacao_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_correlacao_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_RELACIONAR = exportacao_correlacao_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_correlacao_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    METODO = q$nome_metodo,
    ROTULO_X = q$rotulo_x,
    ROTULO_Y = q$rotulo_y
  ))
}

exportacao_correlacao_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_correlacao_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    METODO = q$nome_metodo,
    HIPOTESE = q$hipotese,
    ROTULO_X = q$rotulo_x,
    ROTULO_Y = q$rotulo_y,
    ARQUIVO_FIGURAS = if (q$spearman) "`saida/figuras/dispersao.png`" else
      "`saida/figuras/dispersao.png`, `qq.png`",
    METODO_README = if (q$spearman) c(
      "O ρ de Spearman é o r calculado nos postos, isto é, na posição de cada valor",
      "na ordem crescente. Vai de -1 a 1 e mede se uma variável só sobe, ou só",
      "desce, quando a outra aumenta, em linha reta ou não. Não supõe distribuição",
      "normal, e um valor extremo pesa pouco. Com valores repetidos (empates), o p",
      "vem da distribuição t; sem eles, das permutações dos postos.") else c(
      "O r de Pearson vai de -1 a 1 e mede quanto os pontos se aproximam de uma",
      "linha reta. Uma relação curva pode ter um r pequeno, e um só ponto extremo",
      "pode criar um r grande: por isso a figura vem antes da conclusão. O teste",
      "supõe cada variável com distribuição perto da normal, o que o Shapiro-Wilk",
      "e os gráficos Q-Q conferem.")
  ))
}

# ---- Curvas da pesca em ClaRa ------------------------------------------------
# A rota ClaRa das telas de curvas (tipo curva): modelar_curva() (ClaRa
# 0.29.0), com a curva sempre escrita e, na polinomial, também o grau. A figura
# principal é grafico_dispersao(). Uma curva nova pede uma entrada nesta lista,
# com os textos dela, e o painel no menu. Em cada entrada: `metodo`, a frase dos
# métodos que diz como a curva foi ajustada; `ic`, de onde vem o intervalo de
# confiança ("t", o do lm(), ou "perfil", o do nls()); `parametros` e
# `exemplos`, para os comentários do roteiro.
exportacao_curva_clara_tipos <- list(
  potencia = list(
    nome = "curva de potência",
    parametros = "a e b",
    exemplos = c("Peso (g)", "Comprimento (cm)"),
    ic = "t",
    logaritmos = TRUE,
    metodo = paste("A curva foi ajustada por mínimos quadrados nessa reta, porque a variação da resposta",
      "aumenta com o tamanho dos indivíduos."),
    pergunta = "como %s aumenta com %s?",
    explicacao = c(
      "# A curva de potência, y = a × x^b, vira uma reta nos logaritmos, e é nela",
      "# que a ClaRa a ajusta: os peixes grandes variam mais no peso do que os",
      "# pequenos, na mesma proporção, e o logaritmo iguala essa variação."),
    introducao = paste("A relação entre o peso e o comprimento, descrita por uma curva de potência,",
      "é usada para estimar o peso de peixes que só foram medidos, para acompanhar a condição do",
      "estoque e para comparar populações. O expoente *b* diz como a forma do corpo muda com o",
      "tamanho: perto de 3, o peso acompanha o cubo do comprimento [@froese2006]."),
    discussao = paste("Um *b* diferente de 3 descreve a amostra, e não só a espécie: ele muda com o sexo,",
      "a maturação, a alimentação, a estação do ano e a faixa de tamanhos medida [@froese2006]."),
    formula = "a × x^b, que vira uma reta nos logaritmos naturais, ln(y) = ln(a) + b × ln(x)",
    readme = c(
      "A curva de potência é y = a × x^b. Nos logaritmos ela vira uma reta, e é nela",
      "que a ClaRa a ajusta, por mínimos quadrados: os peixes grandes variam mais no",
      "peso do que os pequenos, na mesma proporção, e o logaritmo iguala essa",
      "variação. Por isso o R² é o da reta dos logaritmos, e a curva estima a",
      "**mediana** da resposta; para a média, multiplique pelo fator de correção,",
      "em `resultado$ajuste`.",
      "",
      "O `b` diz como a resposta cresce com o preditor. Com peso e comprimento, 3 é o",
      "crescimento isométrico (o peso acompanha o cubo do comprimento), acima de 3 é",
      "alométrico positivo e abaixo, negativo. Com `referencia = 3`, a ClaRa testa se",
      "o `b` difere de 3; com `referencia = NULL`, só o estima.")
  ),
  von_bertalanffy = list(
    nome = "curva de Von Bertalanffy",
    parametros = "Linf, k e t0",
    exemplos = c("Comprimento (cm)", "Idade (anos)"),
    ic = "perfil",
    citacao = " [@vonbertalanffy1938]",
    metodo = paste("O ajuste foi feito por mínimos quadrados não lineares, com a função `nls()`, e o ponto",
      "de partida foi buscado entre 100 valores de *k*."),
    pergunta = "como %s cresce com %s?",
    explicacao = c(
      "# A curva é L = Linf × (1 - exp(-k × (t - t0))). Linf é o comprimento médio",
      "# numa idade muito avançada; k, a rapidez com que os peixes se aproximam",
      "# dele; t0, a idade em que a curva cruza o zero, um ajuste e não uma idade",
      "# de verdade."),
    introducao = paste("A curva de Von Bertalanffy [@vonbertalanffy1938] descreve o comprimento dos",
      "peixes em função da idade e resume o crescimento de uma população em poucos parâmetros,",
      "usados na avaliação de estoques e na comparação entre populações."),
    discussao = paste("Linf e *k* são estimados juntos: quando um sobe, o outro tende a descer. Compare-os",
      "em par com os de outras populações. Peixes muito jovens ou muito velhos que faltam na amostra",
      "aumentam a incerteza dos parâmetros."),
    formula = "Linf × [1 − exp(−*k* × (*t* − *t*0))]",
    readme = c(
      "A curva é L = Linf × (1 - exp(-k × (t - t0))). `Linf` é o comprimento médio",
      "que os peixes teriam numa idade muito avançada; `k`, a rapidez com que se",
      "aproximam dele, por unidade da idade; `t0`, a idade em que a curva cruza o",
      "zero, um ajuste da curva e não uma idade de verdade.",
      "",
      "A curva não vira reta: a ClaRa a ajusta por mínimos quadrados não lineares",
      "(`nls()`), e o ponto de partida sai de uma busca entre 100 valores de `k`. O",
      "intervalo de confiança vem do perfil de verossimilhança e pode ser",
      "assimétrico. O pseudo-R² é a fração da variação que a curva explica.",
      "Quando a curva não se ajusta, a mensagem diz o que falta nos dados, como",
      "idades mais velhas ou mais jovens.")
  ),
  logistica = list(
    nome = "curva logística",
    parametros = "assíntota, r e ponto médio",
    exemplos = c("Comprimento (cm)", "Idade (dias)"),
    ic = "perfil",
    metodo = paste("O ajuste foi feito por mínimos quadrados não lineares, com a função `nls()`, e o ponto",
      "de partida foi buscado entre 1800 pares de *r* e ponto médio."),
    pergunta = "como %s cresce, em S, com %s?",
    explicacao = c(
      "# A curva é y = Assíntota / (1 + exp(-r × (x - ponto médio))): lenta no",
      "# começo, rápida no meio e lenta de novo perto do limite. A assíntota é",
      "# esse limite; o ponto médio, onde a curva chega à metade dele; o r, a",
      "# rapidez do crescimento."),
    introducao = paste("A curva logística descreve um crescimento em S: lento no início, rápido no meio e de",
      "novo lento perto de um limite, a assíntota. É usada para o crescimento de indivíduos nas primeiras",
      "fases da vida e para o de populações com espaço ou alimento limitados."),
    discussao = paste("A assíntota só é bem estimada quando há medidas perto do limite do crescimento. Compare-a",
      "com o tamanho máximo conhecido, e o ponto médio, com a fase de crescimento mais rápido da espécie."),
    formula = "Assíntota / [1 + exp(−*r* × (*x* − ponto médio))]",
    readme = c(
      "A curva é y = Assíntota / (1 + exp(-r × (x - ponto médio))). A `Assíntota` é o",
      "limite de que a curva se aproxima; o `ponto médio`, o valor do preditor em que",
      "ela chega à metade desse limite e cresce mais depressa; o `r`, a rapidez do",
      "crescimento, por unidade do preditor. Não é a regressão logística, que prevê a",
      "probabilidade de um evento.",
      "",
      "A ClaRa a ajusta por mínimos quadrados não lineares (`nls()`), e o ponto de",
      "partida sai de uma busca entre 1800 pares de `r` e ponto médio. O intervalo de",
      "confiança vem do perfil de verossimilhança e pode ser assimétrico. O pseudo-R²",
      "é a fração da variação que a curva explica. Quando a curva não se ajusta, a",
      "mensagem diz que parte do S falta nos dados.")
  ),
  exponencial = list(
    nome = "curva exponencial",
    parametros = "a e b",
    exemplos = c("Energia (MJ)", "Tempo (min)"),
    ic = "t",
    logaritmos = TRUE,
    metodo = paste("A curva foi ajustada por mínimos quadrados nessa reta, porque o que muda em proporção",
      "costuma variar também em proporção."),
    pergunta = "em que porcentagem %s muda a cada unidade de %s?",
    explicacao = c(
      "# A curva exponencial, y = a × exp(b × x), muda sempre na mesma porcentagem.",
      "# No logaritmo da resposta ela vira uma reta, e é nela que a ClaRa a ajusta."),
    introducao = paste("A curva exponencial descreve o que muda sempre na mesma porcentagem: o crescimento de",
      "uma população sem limites, a queda de uma concentração ou o consumo que se acumula cada vez mais",
      "depressa. O *b* é a taxa dessa mudança."),
    discussao = paste("Compare a taxa com a de outros estudos na mesma unidade do preditor. A porcentagem por",
      "unidade e o tempo de dobrar, ou de cair à metade, são mais fáceis de discutir do que o *b*."),
    formula = "a × exp(b × x), que vira uma reta no logaritmo natural da resposta, ln(y) = ln(a) + b × x",
    readme = c(
      "A curva exponencial é y = a × exp(b × x). No logaritmo da resposta ela vira uma",
      "reta, e é nela que a ClaRa a ajusta, por mínimos quadrados: o que muda em",
      "proporção costuma variar também em proporção, e o logaritmo iguala essa",
      "variação. Por isso o R² é o da reta do logaritmo, e a curva estima a",
      "**mediana** da resposta; para a média, multiplique pelo fator de correção, em",
      "`resultado$ajuste`.",
      "",
      "O `a` é o valor da curva quando o preditor é zero. O `b` é a taxa: a resposta",
      "muda 100 × (exp(b) - 1) por cento a cada unidade do preditor e dobra (ou cai à",
      "metade) a cada 0,693 / b unidades. As frases trazem as duas contas.")
  ),
  logaritmica = list(
    nome = "curva logarítmica",
    parametros = "a e b",
    exemplos = c("Comprimento (cm)", "Idade (anos)"),
    ic = "t",
    metodo = "A curva foi ajustada por mínimos quadrados, com o logaritmo natural do preditor.",
    pergunta = "quanto %s muda cada vez que %s dobra?",
    explicacao = c(
      "# A curva logarítmica, y = a + b × ln(x), muda depressa no começo e cada vez",
      "# menos depois. Cada vez que o preditor dobra, a resposta muda a mesma",
      "# quantidade: b × 0,693."),
    introducao = paste("A curva logarítmica descreve uma resposta que muda depressa no começo e cada vez menos",
      "depois, sem chegar a um limite. Cada vez que o preditor dobra, a resposta muda a mesma quantidade."),
    discussao = paste("A curva logarítmica resume os dados, mas não tem um limite: não estima um comprimento",
      "máximo, como faz a de Von Bertalanffy, e cai sem parar quando o preditor se aproxima de zero."),
    formula = "a + b × ln(x)",
    readme = c(
      "A curva logarítmica é y = a + b × ln(x), uma reta no logaritmo do preditor,",
      "ajustada por mínimos quadrados na unidade da resposta. O R² é a fração da",
      "variação da resposta que a curva explica.",
      "",
      "O `a` é o valor da curva quando o preditor vale 1. Cada vez que o preditor",
      "dobra, a resposta muda `b` × 0,693, e as frases trazem esse valor. O preditor",
      "precisa ser maior que zero.")
  ),
  polinomial = list(
    nome = "curva polinomial",
    exemplos = c("Ganho de peso (g)", "Proteína na ração (%)"),
    ic = "t",
    metodo = "A curva foi ajustada por mínimos quadrados.",
    pergunta = "que curva descreve %s em função de %s?",
    explicacao = c(
      "# Uma curva flexível: o preditor e as potências dele. O teste diz se o termo",
      "# de maior grau melhora a curva; se não melhora, fique com o grau abaixo."),
    introducao = paste("Uma curva polinomial descreve uma relação que não é uma reta sem supor um mecanismo.",
      "Com grau 2, é uma parábola, usada para achar a dose ou a temperatura em que a resposta é máxima ou",
      "mínima."),
    discussao = paste("Discuta a forma da curva, e não cada coeficiente. Quando houver uma curva com sentido",
      "para o fenômeno, como a de potência para peso e comprimento, compare as duas."),
    readme = c(
      "A curva polinomial soma o preditor e as potências dele, e é ajustada por mínimos",
      "quadrados na unidade da resposta. O grau vai escrito na chamada: `grau = 2`, uma",
      "parábola, ou `grau = 3`, uma cúbica. A ClaRa nunca escolhe o grau sozinha.",
      "",
      "O teste diz se o termo de maior grau melhora a curva em relação ao grau abaixo;",
      "se não melhora, fique com a curva mais simples. Com grau 2, `resultado$vertice`",
      "traz o ponto de máximo ou de mínimo, com um intervalo aproximado (método delta).",
      "Ele só vai para as frases quando esse intervalo cabe inteiro na faixa medida.",
      "Os coeficientes não têm um sentido biológico próprio.")
  )
)

exportacao_curva_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% "resposta")
  preditor <- as.character(p$preditor %||% "preditor")
  curva <- as.character(p$curva %||% "potencia")
  referencia <- suppressWarnings(as.numeric(p$referencia %||% NA_real_))[1]
  textos <- exportacao_curva_clara_tipos[[curva]]
  polinomial <- identical(curva, "polinomial")
  grau <- suppressWarnings(as.integer(p$grau %||% 2L))[1]
  if (!is.element(grau, 2:3)) grau <- 2L
  if (polinomial) {
    textos$nome <- sprintf("curva polinomial de grau %d", grau)
    textos$parametros <- c("a, b e c", "a, b, c e d")[grau - 1L]
    textos$formula <- paste0("a + b × x + c × x²", if (grau == 3L) " + d × x³")
  }
  list(
    resposta = resposta,
    preditor = preditor,
    curva = curva,
    potencia = identical(curva, "potencia"),
    polinomial = polinomial,
    grau = if (polinomial) grau else NULL,
    vertice = polinomial && grau == 2L,
    textos = textos,
    referencia = if (identical(curva, "potencia") && is.finite(referencia)) referencia else NULL,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_preditor = exportacao_clara_rotulo(p$rotulo_preditor, preditor),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_preditor_escrito = exportacao_clara_escrito(p$rotulo_preditor),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_curva_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "curva") &&
    is.element(as.character(item$parametros$curva %||% ""), names(exportacao_curva_clara_tipos))
}

# A chamada de modelar_curva(), nas três formas. Na potência, a referência vai
# sempre escrita, também quando é NULL: é a escolha de testar ou só estimar b.
# Na polinomial, o grau.
exportacao_curva_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_curva_clara_parametros(item)
  exemplo <- encodeString(q$textos$exemplos, quote = '"')
  exportacao_clara_chamada(
    "modelar_curva",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           preditor = exportacao_nome_clara(q$preditor),
           curva    = encodeString(q$curva, quote = '"')),
      if (q$polinomial) list(grau = as.character(q$grau)),
      if (q$potencia) list(referencia = if (is.null(q$referencia)) "NULL" else
        format(q$referencia, digits = 15, decimal.mark = ".")),
      list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
           rotulo_preditor = encodeString(q$rotulo_preditor, quote = '"'),
           confianca       = format(q$confianca, digits = 15, decimal.mark = "."))
    ),
    notas = c(
      grau            = "2, parábola; 3, cúbica",
      referencia      = "o b para comparar (3, isométrico); NULL só estima",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) paste0(", ex.: ", exemplo[1])),
      rotulo_preditor = paste0("no texto e na figura", if (!q$rotulo_preditor_escrito) paste0(", ex.: ", exemplo[2]))
    ),
    forma = forma)
}

# grafico_dispersao(): os pontos, a curva, a faixa de confiança e a equação.
exportacao_curva_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_curva_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    list(titulo              = exportacao_clara_titulo_arg(q$titulo),
         explicacao          = f$explicacao,
         mostrar_tendencia   = "TRUE",
         mostrar_faixa       = "TRUE",
         mostrar_coeficiente = "TRUE",
         casas               = if (identical(forma, "relatorio")) "casas" else "2",
         tamanho_texto       = "12",
         fonte               = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      mostrar_tendencia   = "a curva ajustada",
      mostrar_faixa       = "o intervalo de confiança da curva",
      mostrar_coeficiente = "a equação e o R² no canto",
      casas               = "casas dos parâmetros na equação"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_curva_clara_textos <- function(item) {
  q <- exportacao_curva_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  ajuste <- paste0(
    q$textos$metodo, " ",
    if (!is.null(q$referencia)) sprintf(
      "O expoente *b* foi comparado com %s%s pelo teste *t*, com nível de significância de %s. ",
      format(q$referencia, decimal.mark = ","),
      if (q$referencia == 3) ", o valor do crescimento isométrico quando se relacionam peso e comprimento," else "", alfa),
    if (q$polinomial) sprintf(
      "O termo de maior grau foi avaliado pelo teste *t*, com nível de significância de %s. ", alfa),
    if (q$vertice) "O intervalo do ponto de máximo ou de mínimo foi aproximado pelo método delta. ",
    if (identical(q$textos$ic, "perfil"))
      sprintf("Os intervalos de confiança de %s%% vieram do perfil de verossimilhança.", ic) else
      sprintf("Os intervalos de confiança foram de %s%%.", ic))
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      q$textos$introducao, "",
      sprintf("Neste estudo, ajustou-se a %s a %s em função de %s.", q$textos$nome,
              q$rotulo_resposta, q$rotulo_preditor)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, o aparelho de coleta, as unidades de medida e os critérios de seleção.*", "",
      sprintf("A relação entre %s (resposta) e %s (preditor) foi descrita por uma %s%s: y = %s. %s",
              q$rotulo_resposta, q$rotulo_preditor, q$textos$nome, q$textos$citacao %||% "",
              q$textos$formula, ajuste), "",
      paste("Nos resíduos, a normalidade foi avaliada pelo teste de Shapiro-Wilk e a variância constante,",
            "pelo de Breusch-Pagan, lidos junto com os gráficos. As análises foram feitas no R [@rcore2025],",
            "e a figura, com o `ggplot2` [@wickham2016]."), "",
      paste("A independência das observações depende do delineamento e deve ser justificada pela",
            "unidade amostral.")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete os parâmetros com os seus intervalos e compare-os com os de outras populações, incluindo as referências consultadas.*", "",
      q$textos$discussao, "",
      "A curva vale para a faixa medida; fora dela, é extrapolação."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com os parâmetros da curva e os seus intervalos. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_curva_clara_marcadores_script <- function(item) {
  q <- exportacao_curva_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else q$textos$nome),
    PERGUNTA_COMENTARIO = sprintf(q$textos$pergunta, q$rotulo_resposta, q$rotulo_preditor),
    EXPLICACAO_CURVA = q$textos$explicacao,
    CHAMADA_CURVA = exportacao_curva_clara_chamada(item, "script"),
    TABELAS_SCRIPT = c(
      sprintf("resultado$coeficientes        # %s: estimativa, EP e IC", q$textos$parametros),
      if (!is.null(q$referencia)) "resultado$teste               # o b contra a referência: t, GL e p",
      if (q$polinomial) "resultado$teste               # o termo de maior grau melhora a curva? t, GL e p",
      if (q$vertice) "resultado$vertice             # o máximo ou o mínimo; na_faixa diz se cabe nos dados",
      sprintf("resultado$ajuste              # n, R² e erro padrão dos resíduos%s",
              if (isTRUE(q$textos$logaritmos)) "; fator de correção" else "")),
    FIGURA_PRINCIPAL = exportacao_curva_clara_figura(item, "script"),
    SALVAR_TESTE = c(
      if (!is.null(q$referencia) || q$polinomial) "               teste               = resultado$teste,",
      if (q$vertice) "               vertice             = resultado$vertice,") %||% character()
  )
}

exportacao_curva_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_curva_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_curva_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_CURVA = exportacao_curva_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_curva_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    NOME_CURVA = q$textos$nome,
    ROTULO_RESPOSTA = q$rotulo_resposta,
    ROTULO_PREDITOR = q$rotulo_preditor
  ))
}

exportacao_curva_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_curva_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    NOME_CURVA = q$textos$nome,
    RESPOSTA = q$rotulo_resposta,
    PREDITOR = q$rotulo_preditor,
    LINHA_REFERENCIA = if (!q$potencia) character() else if (is.null(q$referencia))
      "- valor de referência do b: **nenhum**, só a estimativa;" else
      sprintf("- valor de referência do b: **%s**;", format(q$referencia, decimal.mark = ",")),
    ARQUIVOS_TABELAS = paste0("`saida/tabelas/coeficientes.csv`, ",
      if (!is.null(q$referencia) || q$polinomial) "`teste.csv`, ", if (q$vertice) "`vertice.csv`, ", "`ajuste.csv`"),
    METODO_README = q$textos$readme
  ))
}

# ---- PCA em ClaRa ----------------------------------------------------------
# A rota ClaRa da tela da PCA (tipo pca): explorar_semelhancas() (ClaRa
# 0.36.0), com a padronização e o número de componentes sempre escritos. No
# automático, o número é o que a tela leu na análise paralela, guardado em
# componentes_usadas. A figura principal é o mapa, grafico_dispersao(). Um
# registro antigo, sem componentes_usadas, segue pelo caminho antigo.
exportacao_pca_clara_parametros <- function(item) {
  p <- item$parametros
  variaveis <- as.character(unlist(p$variaveis))
  grupo <- as.character(p$grupo %||% "")
  if (length(grupo) != 1L || is.na(grupo)) grupo <- ""
  escritos <- as.list(p$rotulos)
  escritos <- escritos[vapply(escritos, exportacao_clara_escrito, logical(1))]
  nome_de <- function(coluna) exportacao_clara_rotulo(escritos[[coluna]], coluna)
  list(
    variaveis = variaveis,
    padronizar = isTRUE(p$padronizar),
    componentes = as.integer(p$componentes_usadas %||% 2L),
    automatica = identical(as.character(p$retencao %||% ""), "automatica"),
    grupo = grupo,
    rotulo_grupo = if (nzchar(grupo)) nome_de(grupo) else "",
    # Só os nomes escritos vão para a chamada: os outros são os das colunas.
    rotulos = unlist(escritos[intersect(variaveis, names(escritos))]),
    nomes = vapply(variaveis, nome_de, character(1)),
    eixos = as.integer(p$eixos %||% c(1L, 2L)),
    setas = as.integer(p$setas %||% 10L),
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_pca_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "pca") &&
    !is.null(item$parametros$componentes_usadas)
}

# Os itens de um c(...) em linhas que cabem na tela, alinhados ao primeiro.
# `antes` é a largura do que vem à esquerda do c( na chamada.
exportacao_clara_vetor <- function(itens, antes, por_linha = FALSE) {
  recuo <- strrep(" ", antes + 2L)
  linhas <- character()
  atual <- ""
  for (i in seq_along(itens)) {
    peca <- paste0(itens[i], if (i < length(itens)) "," else ")")
    if (nzchar(atual) && (por_linha || antes + 3L + nchar(atual) + nchar(peca) > 80L)) {
      linhas <- c(linhas, atual)
      atual <- peca
    } else atual <- if (nzchar(atual)) paste(atual, peca) else peca
  }
  paste0("c(", paste(c(linhas, atual), collapse = paste0("\n", recuo)))
}

exportacao_pca_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_pca_clara_parametros(item)
  # "  explorar_semelhancas(" mais o nome do argumento, alinhado, e " = ".
  antes <- nchar("  explorar_semelhancas(") + nchar("componentes") + 3L
  argumentos <- list(
    variaveis   = exportacao_clara_vetor(vapply(q$variaveis, exportacao_nome_clara, "", USE.NAMES = FALSE), antes),
    metodo      = '"pca"',
    padronizar  = if (q$padronizar) "TRUE" else "FALSE",
    componentes = as.character(q$componentes))
  if (length(q$rotulos)) {
    nomes <- vapply(names(q$rotulos), exportacao_nome_clara, "")
    argumentos$rotulos <- exportacao_clara_vetor(
      sprintf("%s = %s", formatC(nomes, width = -max(nchar(nomes))),
              encodeString(unname(q$rotulos), quote = '"')), antes, por_linha = TRUE)
  }
  chamada <- exportacao_clara_chamada(
    "explorar_semelhancas", argumentos,
    notas = c(
      padronizar  = "FALSE: pesa mais a que varia mais",
      componentes = "quantas ler; veja resultado$retencao"),
    forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

# O mapa: pontos e setas nas componentes escolhidas, com o grupo nas cores.
exportacao_pca_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_pca_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    c(list(eixos = sprintf("c(%d, %d)", q$eixos[1], q$eixos[2]),
           setas = as.character(q$setas)),
      if (nzchar(q$grupo)) list(
        colorir_por  = exportacao_nome_clara(q$grupo),
        rotulo_cores = encodeString(q$rotulo_grupo, quote = '"')),
      list(titulo        = exportacao_clara_titulo_arg(q$titulo),
           explicacao    = f$explicacao,
           tamanho_texto = "12",
           fonte         = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      eixos = "as componentes do mapa: horizontal, vertical",
      setas = "quantas variáveis ganham seta; 0 tira todas"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_pca_clara_textos <- function(item) {
  q <- exportacao_pca_clara_parametros(item)
  n <- length(q$variaveis)
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      sprintf("Este estudo pergunta que observações se parecem, considerando %d variáveis ao mesmo tempo, e que variáveis as separam.", n)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(
        sprintf("As %d variáveis foram resumidas por análise de componentes principais [PCA; @jolliffe2016],", n),
        if (q$padronizar) "com as variáveis padronizadas (matriz de correlação), para terem o mesmo peso." else
          "com as variáveis na unidade original (matriz de covariância), em que pesa mais a que varia mais.",
        sprintf("%s %s", if (q$componentes == 1L) "Foi lida 1 componente," else
          sprintf("Foram lidas %d componentes,", q$componentes),
          if (q$automatica)
            "o número mantido pela análise paralela [@horn1965], que compara os autovalores com os de dados embaralhados." else
            "por escolha do estudo; a análise paralela [@horn1965], que compara os autovalores com os de dados embaralhados, serviu de comparação."),
        "As observações sem alguma das variáveis ficaram de fora.",
        "As observações e as variáveis foram desenhadas no mesmo plano [*biplot*; @gabriel1971].",
        "As análises foram feitas no R [@rcore2025], e a figura, com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: dê um nome a cada componente pelo que as variáveis significam (tamanho, forma, enriquecimento em nutrientes) e compare com estudos do mesmo tema.*", ""),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com o que as componentes resumem. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_pca_clara_marcadores_script <- function(item) {
  q <- exportacao_pca_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Análise de componentes principais"),
    PERGUNTA_COMENTARIO = "que observações se parecem, e que variáveis as separam?",
    EXPLICACAO_ESCOLHAS = c(
      if (q$padronizar) c(
        "# padronizar = TRUE dá o mesmo peso a todas as variáveis, o que serve a",
        "# unidades diferentes.") else c(
        "# padronizar = FALSE deixa cada variável na sua unidade: pesa mais a que",
        "# varia mais. Só faz sentido se todas têm a mesma unidade."),
      if (q$automatica) c(
        "# O número de componentes é o que a análise paralela manteve na tela.") else c(
        "# O número de componentes foi escolhido na tela.")),
    CHAMADA_PCA = exportacao_pca_clara_chamada(item, "script"),
    NOTA_CORES = if (nzchar(q$grupo)) c(
      "# As cores não entraram na conta: grupos separados são uma pista, e não um",
      "# teste.") else c(
      "# Para dar uma cor a cada grupo, acrescente colorir_por = nome_da_coluna."),
    FIGURA_PRINCIPAL = exportacao_pca_clara_figura(item, "script")
  )
}

exportacao_pca_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_pca_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_pca_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_PCA = exportacao_pca_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_pca_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)"
  ))
}

exportacao_pca_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_pca_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, .95), list(
    VARIAVEIS = exportacao_clara_lista(q$nomes),
    PESO = if (q$padronizar) "o mesmo para todas (padronizadas)" else "maior para a que varia mais (sem padronizar)",
    COMPONENTES = as.character(q$componentes),
    RETENCAO = if (q$automatica) "pela análise paralela" else "por escolha",
    GRUPO = if (nzchar(q$grupo)) q$rotulo_grupo else "sem grupo"
  ))
}

# ---- Agrupamentos em ClaRa: hierárquico e k-means --------------------------
# A rota ClaRa das duas telas dos agrupamentos: formar_grupos(metodo =
# "hierarquico"), do tipo hca, e metodo = "kmeans", do tipo
# kmeans (ClaRa 0.40.0). A padronização e o número de grupos vão sempre
# escritos; no hierárquico, também a distância e a ligação. No automático, o
# número é o que a silhueta sugeriu na tela, guardado em numero_grupos_usado; 1
# não divide. A figura principal é o dendrograma, grafico_dendrograma(), ou o
# mapa com os centros, grafico_dispersao(). Um registro antigo do hierárquico,
# sem numero_grupos_usado, segue pelo caminho antigo.
exportacao_hca_clara_parametros <- function(item) {
  p <- item$parametros
  # As variáveis e os nomes seguem as regras da PCA.
  comum <- exportacao_pca_clara_parametros(item)
  nomes <- as.character(p$nomes %||% "")
  if (length(nomes) != 1L || is.na(nomes)) nomes <- ""
  distancia <- as.character(p$distancia %||% "euclidiana")
  ligacao <- as.character(p$ligacao %||% "ward")
  # O nome do grupo conhecido entra no meio das frases, com o artigo.
  if (identical(comum$rotulo_grupo, comum$grupo) && nzchar(comum$grupo)) comum$rotulo_grupo <- paste("a coluna", comum$grupo)
  c(comum[c("variaveis", "padronizar", "grupo", "rotulo_grupo", "rotulos", "nomes", "titulo", "setas")], list(
    kmeans = identical(as.character(item$tipo), "kmeans"),
    coluna_nomes = nomes,
    distancia = distancia,
    ligacao = ligacao,
    d = exportacao_distancia_escolhas(p),
    distancia_texto = exportacao_distancia_escolhas(p)$texto,
    ligacao_texto = c(ward = "de Ward", media = "média (UPGMA)", completa = "completa")[[ligacao]],
    numero_grupos = as.integer(p$numero_grupos_usado %||% 1L),
    automatico = identical(as.character(p$corte %||% ""), "automatico")
  ))
}

exportacao_hca_clara_aceita <- function(manifesto, tipo = "hca") {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), tipo) &&
    !is.null(item$parametros$numero_grupos_usado)
}
exportacao_kmeans_clara_aceita <- function(manifesto) exportacao_hca_clara_aceita(manifesto, "kmeans")

exportacao_hca_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_hca_clara_parametros(item)
  maior_nome <- if (nzchar(q$grupo)) "rotulo_conhecido" else "numero_grupos"
  antes <- nchar("  formar_grupos(") + nchar(maior_nome) + 3L
  argumentos <- c(
    list(variaveis  = exportacao_clara_variaveis(item$parametros, q$variaveis, antes),
         metodo     = if (q$kmeans) '"kmeans"' else '"hierarquico"'),
    # A distância do k-means é sempre a euclidiana, e nele não há ligação. Com
    # espécies, a transformação fica no lugar da padronização.
    if (q$kmeans || !q$d$especies) list(padronizar = if (q$padronizar) "TRUE" else "FALSE"),
    if (!q$kmeans) c(q$d$argumentos["distancia"], q$d$argumentos["transformar"][!is.null(q$d$argumentos$transformar)],
                     list(ligacao = encodeString(q$ligacao, quote = '"'))),
    list(numero_grupos = as.character(q$numero_grupos)))
  if (nzchar(q$grupo)) {
    argumentos$grupo_conhecido <- exportacao_nome_clara(q$grupo)
    argumentos$rotulo_conhecido <- encodeString(q$rotulo_grupo, quote = '"')
  }
  if (length(q$rotulos)) {
    nomes <- vapply(names(q$rotulos), exportacao_nome_clara, "")
    argumentos$rotulos <- exportacao_clara_vetor(
      sprintf("%s = %s", formatC(nomes, width = -max(nchar(nomes))),
              encodeString(unname(q$rotulos), quote = '"')), antes, por_linha = TRUE)
  }
  chamada <- exportacao_clara_chamada(
    "formar_grupos", argumentos,
    notas = c(
      padronizar    = "FALSE: pesa mais a que varia mais",
      distancia     = '"euclidiana", "manhattan", "bray_curtis" ou "jaccard"',
      transformar   = '"raiz" ou "nenhuma"',
      ligacao       = '"ward", "media" ou "completa"',
      numero_grupos = if (q$kmeans) "1: sem dividir; veja resultado$sugestao" else
        "1: sem corte; veja resultado$sugestao",
      grupo_conhecido = "só para comparar; não entra na conta",
      rotulo_conhecido = 'com o artigo, como "a espécie"'),
    forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

# O dendrograma: os grupos em cores, a linha do corte e a faixa do grupo
# conhecido. No k-means, o mapa da PCA, com os grupos em cores e os centros.
exportacao_hca_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_hca_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  if (q$kmeans) return(exportacao_clara_figura("grafico_dispersao",
    list(setas         = as.character(q$setas),
         titulo        = exportacao_clara_titulo_arg(q$titulo),
         explicacao    = f$explicacao,
         tamanho_texto = "12",
         fonte         = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      setas = "quantas variáveis ganham seta; 0 tira todas"),
    forma = forma))
  exportacao_clara_figura("grafico_dendrograma",
    c(if (nzchar(q$coluna_nomes)) list(nomes_por = exportacao_nome_clara(q$coluna_nomes)),
      list(titulo        = exportacao_clara_titulo_arg(q$titulo),
           explicacao    = f$explicacao,
           cores         = '"ocean"',
           tamanho_texto = "12",
           fonte         = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "cores", "fonte")],
      nomes_por = "o nome de cada ponta, até 80"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_hca_clara_textos <- function(item) {
  q <- exportacao_hca_clara_parametros(item)
  n <- length(q$variaveis)
  corte <- if (q$kmeans) {
    if (q$numero_grupos == 1L) "As observações não foram divididas em grupos" else
      sprintf("As observações foram divididas em %d grupos", q$numero_grupos)
  } else if (q$numero_grupos == 1L) "A árvore não foi cortada em grupos" else
    sprintf("A árvore foi cortada em %d grupos", q$numero_grupos)
  regra <- if (q$automatico) {
    if (q$numero_grupos == 1L)
      "porque a maior silhueta média [@rousseeuw1987], de 2 a 8 grupos, não passou do que se espera de dados com as mesmas correlações e sem grupos, ou ficou abaixo de 0,25." else
      "o número de maior silhueta média [@rousseeuw1987], que passou do que se espera de dados com as mesmas correlações e sem grupos."
  } else "por escolha do estudo (*diga por quê*); a silhueta média [@rousseeuw1987] serviu de comparação."
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      sprintf("Este estudo pergunta que observações se parecem a ponto de formar grupos, considerando %d variáveis ao mesmo tempo.", n)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(c(
        if (q$kmeans) paste(
          "As observações foram agrupadas por k-means [@hartigan1979], com a distância euclidiana: cada uma fica no",
          "grupo do centro mais próximo. Como os primeiros centros são sorteados, foram feitas 50 tentativas, e ficou",
          "a de menor variação dentro dos grupos.") else
          sprintf("As observações foram reunidas por agrupamento hierárquico, com a distância %s%s e a ligação %s%s.",
                  q$distancia_texto, q$d$referencia, q$ligacao_texto,
                  if (identical(q$ligacao, "ward")) " [@murtagh2014]" else ""),
        if (!q$kmeans && q$d$especies) q$d$metodo else
        if (q$padronizar) sprintf("As %d variáveis foram padronizadas, para terem o mesmo peso.", n) else
          sprintf("As %d variáveis ficaram na unidade original, em que pesa mais a que varia mais.", n),
        paste0(corte, ", ", regra),
        if (q$kmeans) "O mapa das observações usa as duas primeiras componentes principais das mesmas variáveis.",
        if (nzchar(q$grupo) && q$numero_grupos > 1L) sprintf(
          "Os grupos formados foram comparados com %s pelo índice de Rand ajustado [@hubert1985].",
          q$rotulo_grupo),
        "As observações sem alguma das variáveis ficaram de fora.",
        "As análises foram feitas no R [@rcore2025], e a figura, com o `ggplot2` [@wickham2016]."), collapse = " ")),
    discussao = c(
      if (q$numero_grupos > 1L)
        "*Sugestão para desenvolver a discussão: dê um nome a cada grupo pelo que as variáveis significam e diga que informação de fora da conta (o local, a época, a espécie) ajuda a explicá-los.*" else
        "*Sugestão para desenvolver a discussão: diga o que significa não haver grupos claros, como uma variação contínua entre as observações, e compare com estudos do mesmo tema.*", ""),
    conclusao = c(
      if (q$kmeans) "*Sugestão de redação: retome a pergunta da introdução com o que os grupos mostram. Não acrescente resultados que não tenham sido apresentados.*" else
        "*Sugestão de redação: retome a pergunta da introdução com o que a árvore mostra. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_hca_clara_marcadores_script <- function(item) {
  q <- exportacao_hca_clara_parametros(item)
  cortada <- q$numero_grupos > 1L
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else
      if (q$kmeans) "Agrupamento por k-means" else "Agrupamento hierárquico"),
    PERGUNTA_COMENTARIO = "que observações se parecem a ponto de formar grupos?",
    EXPLICACAO_ESCOLHAS = c(
      if (!q$kmeans && q$d$especies) q$d$comentario else if (q$padronizar) c(
        "# padronizar = TRUE dá o mesmo peso a todas as variáveis, o que serve a",
        "# unidades diferentes.") else c(
        "# padronizar = FALSE deixa cada variável na sua unidade: pesa mais a que",
        "# varia mais. Só faz sentido se todas têm a mesma unidade."),
      if (!q$kmeans) c(
        "# A distância mede a diferença entre duas observações; a ligação, entre dois",
        "# grupos. Mudar uma delas pode mudar os grupos."),
      if (q$automatico && cortada) c(
        "# O número de grupos é o que a silhueta sugeriu na tela.") else if (q$automatico) c(
        "# numero_grupos = 1: a silhueta não mostrou grupos claros, e a tela",
        if (q$kmeans) "# não dividiu as observações." else "# deixou a árvore sem corte.") else c(
        "# O número de grupos foi escolhido na tela.")),
    CHAMADA_HCA = exportacao_hca_clara_chamada(item, "script"),
    TRECHO_CONHECIDO = if (nzchar(q$grupo) && cortada) c(
      "",
      "# Os grupos formados contra o grupo conhecido. O índice de Rand ajustado vai",
      "# até 1 (divisões iguais); perto de 0 é o que o acaso daria. Não é um teste.",
      "resultado$conhecido",
      "resultado$concordancia") else "",
    TRECHO_COMECOS = if (cortada) c(
      "",
      "# Os primeiros centros são sorteados. Cada linha é uma tentativa: acima de 1",
      "# em vezes_a_melhor, ela parou numa solução pior. Por isso são 50 tentativas,",
      "# e fica a melhor.",
      "resultado$comecos |>",
      "  count(vezes_a_melhor = round(vezes_a_melhor, 2))") else "",
    NOTA_FIGURA = if (nzchar(q$coluna_nomes)) c(
      "# Estar lado a lado não quer dizer nada: os ramos giram.") else c(
      "# Estar lado a lado não quer dizer nada: os ramos giram. Para dar nome às",
      "# pontas (até 80), acrescente nomes_por = nome_da_coluna."),
    FIGURA_PRINCIPAL = exportacao_hca_clara_figura(item, "script")
  )
}

exportacao_hca_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_hca_clara_parametros(item)
  cortada <- q$numero_grupos > 1L
  c(exportacao_clara_secoes(manifesto, exportacao_hca_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_HCA = exportacao_hca_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_hca_clara_figura(item, "relatorio"),
    TEXTO_TABELA = if (cortada)
      "A @tbl-perfil traz a média de cada variável em cada grupo. `r textos$grupos` `r textos$perfil`" else
      "A @tbl-perfil resume as variáveis que entraram na conta.",
    LEGENDA_TABELA = if (cortada) paste0("Perfil dos grupos formados: média",
      if (q$numero_grupos <= 5L) " (desvio padrão)", " das variáveis.") else
      "Média (desvio padrão) das variáveis do agrupamento.",
    TEXTO_CONHECIDO = if (nzchar(q$grupo) && cortada) c("", "`r textos$conhecido`") else "",
    TEXTO_CAMINHOS = if (cortada) c("`r textos$caminhos`", "") else "",
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)"
  ))
}

exportacao_hca_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_hca_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, .95), list(
    VARIAVEIS = exportacao_clara_lista_curta(q$nomes, 40L),
    PESO = if (!q$kmeans && q$d$especies) paste("valores", q$d$readme) else if (q$padronizar) "o mesmo para todas (padronizadas)" else "maior para a que varia mais (sem padronizar)",
    DISTANCIA = q$distancia_texto,
    LIGACAO = q$ligacao_texto,
    GRUPOS = if (q$numero_grupos == 1L) (if (q$kmeans) "nenhuma divisão" else "nenhum corte") else as.character(q$numero_grupos),
    CORTE = if (q$automatico) "pela silhueta" else "por escolha",
    CONHECIDO = if (nzchar(q$grupo)) q$rotulo_grupo else "nenhum"
  ))
}

# ---- As escolhas de distância, comuns a três telas -------------------------
# Escalonamentos, PERMANOVA e agrupamento hierárquico escrevem as mesmas
# escolhas: a distância e, conforme ela, a padronização (medidas) ou a
# transformação (abundâncias). A Jaccard não pede nenhuma das duas.
exportacao_distancia_escolhas <- function(p) {
  distancia <- as.character(p$distancia %||% "euclidiana")
  especies <- is.element(distancia, c("bray_curtis", "jaccard"))
  raiz <- identical(as.character(p$transformar %||% "raiz"), "raiz")
  list(
    distancia = distancia,
    especies = especies,
    raiz = raiz,
    texto = c(euclidiana = "euclidiana", manhattan = "de Manhattan", bray_curtis = "de Bray-Curtis",
              jaccard = "de Jaccard, só pela presença")[[distancia]],
    referencia = if (identical(distancia, "bray_curtis")) " [@bray1957]" else "",
    argumentos = c(
      list(distancia = encodeString(distancia, quote = '"')),
      if (!especies) list(padronizar = if (isTRUE(p$padronizar)) "TRUE" else "FALSE"),
      if (identical(distancia, "bray_curtis")) list(transformar = if (raiz) '"raiz"' else '"nenhuma"')),
    # Como os valores entraram na conta, em Material e métodos.
    metodo = if (identical(distancia, "jaccard")) "De cada variável, contou só a presença ou a ausência." else
      if (especies) (if (raiz) "Os valores entraram em raiz quadrada, para que os muito altos pesassem menos." else
        "Os valores entraram na escala original.") else
      if (isTRUE(p$padronizar)) "As variáveis foram padronizadas, para terem o mesmo peso." else
        "As variáveis ficaram na unidade original, em que pesa mais a que varia mais.",
    # As mesmas escolhas, em comentário, no roteiro.
    comentario = switch(distancia,
      jaccard = c("# A distância de Jaccard só olha quem está presente: uma ocorrência vale tanto",
                  "# quanto mil."),
      bray_curtis = c("# A distância de Bray-Curtis compara as abundâncias e não conta o zero nas duas",
                      "# observações como semelhança.",
                      if (raiz) "# transformar = \"raiz\" faz os valores muito altos pesarem menos." else
                        "# transformar = \"nenhuma\": os valores muito altos comandam a conta."),
      c("# A distância mede a diferença entre duas observações, em todas as variáveis.",
        if (isTRUE(p$padronizar)) "# padronizar = TRUE dá o mesmo peso a cada uma, o que serve a unidades diferentes." else
          "# padronizar = FALSE: pesa mais a que varia mais; só com a mesma unidade em todas.")),
    readme = if (especies) (if (identical(distancia, "jaccard")) "só a presença" else
      if (raiz) "em raiz quadrada" else "na escala original") else
      if (isTRUE(p$padronizar)) "padronizados, com o mesmo peso" else "na unidade original"
  )
}

# As notas das escolhas de distância, ao lado dos argumentos.
exportacao_distancia_notas <- c(
  distancia   = '"euclidiana", "manhattan", "bray_curtis" ou "jaccard"',
  padronizar  = "FALSE: pesa mais a que varia mais",
  transformar = '"raiz" ou "nenhuma"')

# As variáveis na chamada: c(...), ou starts_with() quando a tela viu que são
# todas as colunas com o mesmo começo de nome.
exportacao_clara_variaveis <- function(p, variaveis, antes) {
  prefixo <- as.character(p$prefixo %||% "")
  if (length(prefixo) == 1L && !is.na(prefixo) && nzchar(prefixo))
    return(sprintf("starts_with(%s)", encodeString(prefixo, quote = '"')))
  exportacao_clara_vetor(vapply(variaveis, exportacao_nome_clara, "", USE.NAMES = FALSE), antes)
}

exportacao_clara_vetor_rotulos <- function(rotulos, antes) {
  nomes <- vapply(names(rotulos), exportacao_nome_clara, "")
  exportacao_clara_vetor(sprintf("%s = %s", formatC(nomes, width = -max(nchar(nomes))),
                                 encodeString(unname(rotulos), quote = '"')), antes, por_linha = TRUE)
}

# As variáveis no README: com muitas, o número e as primeiras.
exportacao_clara_lista_curta <- function(nomes, ate = 15L) {
  if (length(nomes) <= ate) return(exportacao_clara_lista(nomes))
  sprintf("%d colunas (%s, ...)", length(nomes), paste(utils::head(unname(nomes), 5L), collapse = ", "))
}

# ---- Escalonamentos em ClaRa: PCoA e NMDS ----------------------------------
# A rota ClaRa da tela "PCoA e NMDS" (tipo escalonamento):
# explorar_semelhancas(metodo = "pcoa" ou "nmds") (ClaRa 0.39.0), com a
# distância e as dimensões sempre escritas. A figura principal é o mapa,
# grafico_dispersao(). As decisões estão em docs/ESCALONAMENTOS.md.
exportacao_escalonamento_clara_parametros <- function(item) {
  p <- item$parametros
  comum <- exportacao_pca_clara_parametros(item)
  dimensoes <- as.integer(p$dimensoes %||% 2L)
  c(comum[c("variaveis", "grupo", "rotulo_grupo", "rotulos", "nomes", "titulo", "setas")], list(
    nmds = identical(as.character(p$metodo %||% "pcoa"), "nmds"),
    dimensoes = dimensoes,
    eixos = if (dimensoes == 2L) c(1L, 2L) else as.integer(p$eixos %||% c(1L, 2L)),
    contorno = isTRUE(p$contorno) && nzchar(comum$grupo),
    d = exportacao_distancia_escolhas(p)
  ))
}

exportacao_escalonamento_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "escalonamento")
}

exportacao_escalonamento_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_escalonamento_clara_parametros(item)
  argumentos <- c(
    list(variaveis = "", metodo = if (q$nmds) '"nmds"' else '"pcoa"'),
    q$d$argumentos,
    list(dimensoes = as.character(q$dimensoes)))
  antes <- nchar("  explorar_semelhancas(") + max(nchar(names(argumentos))) + 3L
  argumentos$variaveis <- exportacao_clara_variaveis(item$parametros, q$variaveis, antes)
  if (length(q$rotulos)) argumentos$rotulos <- exportacao_clara_vetor_rotulos(q$rotulos, antes)
  chamada <- exportacao_clara_chamada("explorar_semelhancas", argumentos,
    notas = c(exportacao_distancia_notas, metodo = '"pcoa" ou "nmds"', dimensoes = "2 ou 3"), forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

exportacao_escalonamento_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_escalonamento_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    c(if (q$dimensoes > 2L) list(eixos = sprintf("c(%d, %d)", q$eixos[1], q$eixos[2])),
      list(setas = as.character(q$setas)),
      if (nzchar(q$grupo)) list(
        colorir_por  = exportacao_nome_clara(q$grupo),
        rotulo_cores = encodeString(q$rotulo_grupo, quote = '"'),
        contorno     = if (q$contorno) "TRUE" else "FALSE"),
      list(titulo        = exportacao_clara_titulo_arg(q$titulo),
           explicacao    = f$explicacao,
           tamanho_texto = "12",
           fonte         = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      eixos = "os eixos do mapa: horizontal, vertical",
      setas = "quantas variáveis ganham seta; 0 tira todas",
      contorno = "a volta dos pontos de cada grupo"),
    forma = forma)
}

exportacao_escalonamento_clara_textos <- function(item) {
  q <- exportacao_escalonamento_clara_parametros(item)
  n <- length(q$variaveis)
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      sprintf("Este estudo pergunta que observações se parecem, considerando %d variáveis ao mesmo tempo.", n)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(
        sprintf("A diferença entre cada par de observações foi medida pela distância %s%s, com %d variáveis.",
                q$d$texto, q$d$referencia, n),
        q$d$metodo,
        if (q$nmds) sprintf(paste(
          "As distâncias foram desenhadas em %d dimensões por escalonamento multidimensional não métrico [NMDS, @kruskal1964],",
          "que mantém a ordem delas; o stress diz quanto essa ordem se perdeu. Ficou a melhor de várias tentativas,",
          "com começos sorteados."), q$dimensoes) else sprintf(paste(
          "As distâncias foram desenhadas em %d dimensões por análise de coordenadas principais [PCoA, @gower1966],",
          "o escalonamento métrico, que procura manter as próprias distâncias."), q$dimensoes),
        "As observações sem alguma das variáveis ficaram de fora.",
        "As análises foram feitas no R [@rcore2025], com o pacote `vegan` [@oksanen2025], e a figura, com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: diga o que muda ao longo do mapa, pelas variáveis das setas, e que informação de fora da conta (o local, a época, o ambiente) ajuda a explicar as distâncias.*", ""),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com o que o mapa mostra. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_escalonamento_clara_marcadores_script <- function(item) {
  q <- exportacao_escalonamento_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else
      if (q$nmds) "Escalonamento não métrico (NMDS)" else "Coordenadas principais (PCoA)"),
    EXPLICACAO_ESCOLHAS = c(
      if (q$nmds) c(
        "# O NMDS põe as observações num mapa que mantém a ordem das distâncias: as mais",
        "# parecidas ficam mais perto. Os eixos não têm porcentagem.") else c(
        "# A PCoA põe as observações num mapa que procura manter as próprias distâncias.",
        "# Cada eixo diz quanto da variação mostra."),
      q$d$comentario),
    CHAMADA_MAPA = exportacao_escalonamento_clara_chamada(item, "script"),
    EXPLICACAO_AJUSTE = if (q$nmds) c(
      "# O QUE CONFERIR: o stress. Até 0,1, bom; até 0,2, serve para a visão geral;",
      "# acima, o mapa engana. Perto de zero, desconfie: costuma ser falta de dados.",
      "# A melhor solução precisa ter sido encontrada mais de uma vez.") else c(
      "# O QUE CONFERIR: a variação dos eixos lidos. Se for pouca, o mapa mostra só",
      "# parte das distâncias. Autovalores negativos grandes dizem que a distância não",
      "# cabe bem num espaço em linha reta: veja se o NMDS concorda."),
    TRECHO_VARIANCIA = if (q$nmds) character() else "resultado$variancia           # quanto cada eixo mostra",
    NOTA_CORES = if (nzchar(q$grupo)) c(
      "# As cores não entraram na conta: grupos separados são uma pista, e não um",
      "# teste. Para comparar os grupos, a análise é a PERMANOVA.") else c(
      "# Para dar uma cor a cada grupo, acrescente colorir_por = nome_da_coluna."),
    FIGURA_PRINCIPAL = exportacao_escalonamento_clara_figura(item, "script")
  )
}

exportacao_escalonamento_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_escalonamento_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_escalonamento_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    METODO = if (q$nmds) "escalonamento não métrico (NMDS)" else "coordenadas principais (PCoA)",
    CHAMADA_MAPA = exportacao_escalonamento_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_escalonamento_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)"
  ))
}

exportacao_escalonamento_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_escalonamento_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, .95), list(
    METODO = if (q$nmds) "escalonamento não métrico (NMDS)" else "análise de coordenadas principais (PCoA)",
    VARIAVEIS = exportacao_clara_lista_curta(q$nomes),
    DISTANCIA = q$d$texto,
    ESCALA = q$d$readme,
    DIMENSOES = as.character(q$dimensoes),
    GRUPO = if (nzchar(q$grupo)) q$rotulo_grupo else "sem grupo",
    COMO_LER = if (q$nmds) c(
      "- **O NMDS mantém a ordem das distâncias**, e não o tamanho delas. Os eixos não",
      "  têm porcentagem nem unidade: só a posição dos pontos, uns em relação aos",
      "  outros, quer dizer alguma coisa.",
      "- **O stress** diz quanto a ordem se perdeu: até 0,1, bom; até 0,2, serve para a",
      "  visão geral; acima, o mapa engana. Perto de zero, desconfie: costuma ser falta",
      "  de dados, ou uma observação muito diferente que junta todas as outras.",
      "- **O começo é sorteado.** São de 20 a 50 tentativas, sempre com a mesma semente,",
      "  e fica a melhor.") else c(
      "- **A PCoA procura manter as próprias distâncias.** Cada eixo diz quanto da",
      "  variação mostra; se os eixos do mapa mostram pouco, ele conta só parte da",
      "  história.",
      "- **Com a distância euclidiana, ela é a PCA.** Com as outras, algumas distâncias",
      "  podem não caber num espaço em linha reta: aparecem autovalores negativos, e",
      "  `resultado$verificacoes` diz quanto pesam.")
  ))
}

# ---- PERMANOVA em ClaRa ----------------------------------------------------
# A rota ClaRa da tela da PERMANOVA (tipo permanova):
# comparar_perfis() (ClaRa 0.40.0), com a distância, o número de
# permutações e a semente sempre escritos. Com subamostras, unidade = . A
# figura principal é o mapa, grafico_dispersao(). A pseudorreplicação aparece
# na tela e no roteiro, nunca no Word. As decisões estão em docs/PERMANOVA.md.
exportacao_permanova_clara_parametros <- function(item) {
  p <- item$parametros
  comum <- exportacao_pca_clara_parametros(item)
  unidade <- as.character(p$unidade %||% "")
  if (length(unidade) != 1L || is.na(unidade)) unidade <- ""
  c(comum[c("variaveis", "grupo", "rotulo_grupo", "rotulos", "nomes", "titulo", "setas")], list(
    unidade = unidade,
    rotulo_unidade = exportacao_clara_rotulo(as.list(p$rotulos)[[unidade]], unidade),
    permutacoes = as.integer(p$permutacoes %||% 999L),
    semente = as.integer(p$semente %||% 1L),
    ajuste_p = as.character(p$ajuste_p %||% "holm"),
    d = exportacao_distancia_escolhas(p)
  ))
}

exportacao_permanova_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "permanova")
}

exportacao_permanova_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_permanova_clara_parametros(item)
  argumentos <- c(
    list(variaveis = "", grupos = exportacao_nome_clara(q$grupo)),
    if (nzchar(q$unidade)) list(unidade = exportacao_nome_clara(q$unidade)),
    q$d$argumentos,
    list(permutacoes = as.character(q$permutacoes),
         semente     = as.character(q$semente),
         ajuste_p    = encodeString(q$ajuste_p, quote = '"')),
    if (!identical(q$rotulo_grupo, q$grupo)) list(rotulo_grupos = encodeString(q$rotulo_grupo, quote = '"')),
    if (!identical(q$rotulo_unidade, q$unidade)) list(rotulo_unidade = encodeString(q$rotulo_unidade, quote = '"')),
    if (length(q$rotulos)) list(rotulos = ""))
  antes <- nchar("  comparar_perfis(") + max(nchar(names(argumentos))) + 3L
  argumentos$variaveis <- exportacao_clara_variaveis(item$parametros, q$variaveis, antes)
  if (length(q$rotulos)) argumentos$rotulos <- exportacao_clara_vetor_rotulos(q$rotulos, antes)
  chamada <- exportacao_clara_chamada("comparar_perfis", argumentos,
    notas = c(exportacao_distancia_notas,
      unidade = "quem é independente: a réplica",
      permutacoes = "quantos sorteios dão o p",
      semente = "repete o mesmo sorteio",
      ajuste_p = '"holm", "bonferroni" ou "bh", nos pares'), forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

exportacao_permanova_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_permanova_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    list(setas         = as.character(q$setas),
         contorno      = "TRUE",
         titulo        = exportacao_clara_titulo_arg(q$titulo),
         explicacao    = f$explicacao,
         tamanho_texto = "12",
         fonte         = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      setas = "quantas variáveis ganham seta; 0 tira todas",
      contorno = "a volta dos pontos de cada grupo"),
    forma = forma)
}

exportacao_permanova_clara_textos <- function(item) {
  q <- exportacao_permanova_clara_parametros(item)
  n <- length(q$variaveis)
  ajuste <- c(holm = "Holm", bonferroni = "Bonferroni", bh = "Benjamini e Hochberg")[[q$ajuste_p]]
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      sprintf("Este estudo pergunta se os grupos (%s) diferem quando %d variáveis são consideradas ao mesmo tempo.",
              q$rotulo_grupo, n)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(c(
        if (nzchar(q$unidade)) sprintf(paste(
          "A unidade independente foi %s: as subamostras de cada uma entraram pela média, e as permutações",
          "sortearam as unidades."), q$rotulo_unidade),
        sprintf("A diferença entre cada par foi medida pela distância %s%s, com %d variáveis.",
                q$d$texto, q$d$referencia, n),
        q$d$metodo,
        sprintf("Os grupos foram comparados por PERMANOVA [@anderson2001], com %d permutações.", q$permutacoes),
        "Como ela também reage a grupos que se espalham de modo diferente, a dispersão em torno do centro de cada",
        "grupo foi testada à parte [@anderson2006], com o mesmo número de permutações.",
        sprintf("Os pares de grupos foram comparados com o *p* corrigido por %s.", ajuste),
        "O mapa é o da análise de coordenadas principais [PCoA, @gower1966] das mesmas distâncias.",
        "Adotou-se o nível de significância de 5%.",
        "As observações sem alguma das variáveis ficaram de fora.",
        "As análises foram feitas no R [@rcore2025], com o pacote `vegan` [@oksanen2025], e a figura, com o `ggplot2` [@wickham2016]."),
        collapse = " ")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: explique por que as variáveis que mais acompanham os grupos mudariam entre eles e compare com estudos do mesmo tema.*", ""),
    conclusao = c(
      "*Sugestão de redação: responda à pergunta da introdução sem acrescentar resultados que não tenham sido apresentados.*")
  )
}

exportacao_permanova_clara_marcadores_script <- function(item) {
  q <- exportacao_permanova_clara_parametros(item)
  com_unidade <- nzchar(q$unidade)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "PERMANOVA"),
    EXPLICACAO_ESCOLHAS = c(
      q$d$comentario,
      if (com_unidade) c(
        "# unidade = diz quem é independente. As subamostras da mesma unidade entram pela",
        "# média, e o sorteio troca as unidades de grupo, e não as linhas.") else c(
        "# O sorteio troca as linhas de grupo: cada linha precisa ser independente. Se",
        "# várias linhas vêm do mesmo tanque, local ou indivíduo, acrescente unidade = .")),
    CHAMADA_PERMANOVA = exportacao_permanova_clara_chamada(item, "script"),
    TRECHO_PSEUDO = if (com_unidade) c(
      "# A linha \"cada linha como independente (errado)\" mostra a pseudorreplicação: o p",
      "# diminui só porque as subamostras foram contadas como réplicas. Não a relate.") else character(),
    FIGURA_PRINCIPAL = exportacao_permanova_clara_figura(item, "script")
  )
}

exportacao_permanova_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_permanova_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_permanova_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_PERMANOVA = exportacao_permanova_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_permanova_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)"
  ))
}

exportacao_permanova_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_permanova_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, .95), list(
    VARIAVEIS = exportacao_clara_lista_curta(q$nomes),
    GRUPO = q$rotulo_grupo,
    UNIDADE = if (nzchar(q$unidade)) q$rotulo_unidade else "cada linha da base",
    DISTANCIA = q$d$texto,
    ESCALA = q$d$readme,
    PERMUTACOES = as.character(q$permutacoes),
    SEMENTE = as.character(q$semente)
  ))
}

# ---- Descrição e frequências em ClaRa --------------------------------------
# A rota ClaRa da tela "Descritiva e frequências" (tipo
# estatistica_descritiva): descrever_variaveis() (ClaRa 0.27.0), com a medida,
# "media", "mediana" ou "frequencias", sempre escrita. A figura principal é
# grafico_boxplot(), nas medidas, ou grafico_proporcoes(), nas frequências.
# Um registro antigo, com `metricas` e sem `medida`, segue pelo caminho antigo.
exportacao_descricao_clara_parametros <- function(item) {
  p <- item$parametros
  variaveis <- as.character(p$variaveis %||% "variavel")
  grupos <- as.character(unlist(p$grupos))
  grupos <- grupos[nzchar(grupos)]
  medida <- as.character(p$medida %||% "media")
  frequencias <- identical(medida, "frequencias")
  amplitude <- suppressWarnings(as.numeric(p$amplitude_classe %||% NA))
  colunas <- c(variaveis, grupos)
  escritos <- vapply(colunas, function(coluna)
    exportacao_clara_escrito(as.list(p$rotulos)[[coluna]]), logical(1))
  rotulos <- vapply(colunas, function(coluna)
    exportacao_clara_rotulo(as.list(p$rotulos)[[coluna]], coluna), character(1))
  list(
    variaveis = variaveis,
    grupos = grupos,
    medida = medida,
    frequencias = frequencias,
    amplitude = if (frequencias && length(amplitude) == 1L && is.finite(amplitude)) amplitude,
    acumulada = frequencias && !length(grupos) && isTRUE(p$acumulada),
    rotulos = rotulos,
    rotulos_escritos = all(escritos),
    rotulo_variaveis = exportacao_clara_lista(rotulos[variaveis]),
    rotulo_grupos = exportacao_clara_lista(rotulos[grupos]),
    casas = as.integer(p$casas %||% 2L),
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

# "Massa (g)", "Massa (g) e Nadadeira (mm)", "A, B e C".
exportacao_clara_lista <- function(x) {
  x <- unname(x)
  if (length(x) < 2L) return(paste(x, collapse = ""))
  paste(paste(x[-length(x)], collapse = ", "), "e", x[length(x)])
}

exportacao_descricao_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "estatistica_descritiva") &&
    exportacao_clara_escrito(item$parametros$medida)
}

# A chamada de descrever_variaveis(), nas três formas. Os rótulos vão um por
# linha, alinhados dentro do c().
exportacao_descricao_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_descricao_clara_parametros(item)
  colunas <- function(x) {
    x <- vapply(x, exportacao_nome_clara, character(1), USE.NAMES = FALSE)
    if (!length(x)) "NULL" else if (length(x) == 1L) x else paste0("c(", paste(x, collapse = ", "), ")")
  }
  argumentos <- c(
    list(variaveis = colunas(q$variaveis),
         grupos    = colunas(q$grupos),
         medida    = encodeString(q$medida, quote = '"')),
    if (q$frequencias) list(
      amplitude_classe = if (is.null(q$amplitude)) "NULL" else
        format(q$amplitude, digits = 15, decimal.mark = ".", scientific = FALSE),
      acumulada = if (q$acumulada) "TRUE" else "FALSE"),
    list(rotulos = "c(")
  )
  chamada <- exportacao_clara_chamada(
    "descrever_variaveis", argumentos,
    notas = c(
      grupos           = "NULL (sem grupos), uma coluna ou duas",
      medida           = '"media", "mediana" ou "frequencias"',
      amplitude_classe = "a largura das classes de uma medida numérica",
      acumulada        = "TRUE: a soma até cada categoria, sem grupos"),
    forma = forma)
  nomes <- vapply(names(q$rotulos), exportacao_nome_clara, character(1))
  pares <- sprintf("%s = %s", formatC(nomes, width = -max(nchar(nomes))),
                   encodeString(unname(q$rotulos), quote = '"'))
  ultima <- length(chamada)
  # A chamada termina em "rotulos = c()": o primeiro par entra ali, e os
  # outros, abaixo dele.
  inicio <- sub("[)]$", "", chamada[ultima])
  recuo <- strrep(" ", nchar(inicio))
  fins <- c(rep(",", length(pares) - 1L), "))")
  c(chamada[-ultima], paste0(c(inicio, rep(recuo, length(pares) - 1L)), pares, fins))
}

# A figura: um boxplot por grupo, com os valores, nas medidas; barras com a
# porcentagem, nas frequências.
exportacao_descricao_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_descricao_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura(if (q$frequencias) "grafico_proporcoes" else "grafico_boxplot",
    c(list(titulo     = exportacao_clara_titulo_arg(q$titulo),
           explicacao = f$explicacao),
      if (q$frequencias) list(mostrar_contagens = "TRUE"),
      list(tamanho_texto = "12",
           fonte         = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      mostrar_contagens = "a contagem ao lado da porcentagem"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_descricao_clara_textos <- function(item) {
  q <- exportacao_descricao_clara_parametros(item)
  por_grupo <- if (length(q$grupos)) sprintf(", segundo %s", q$rotulo_grupos) else ""
  resumo <- switch(q$medida,
    media = paste("A média e o desvio padrão resumem cada medida; o coeficiente de variação",
                  "compara a dispersão com o tamanho da média [@zar2010]."),
    mediana = paste("A mediana e os quartis (Q1 e Q3) resumem cada medida, porque pesam pouco os",
                    "valores extremos e servem a distribuições assimétricas [@zar2010]."),
    if (is.null(q$amplitude)) "Contou-se cada categoria, e a porcentagem usa o total de observações com a informação." else
      sprintf("Os valores foram contados em classes com amplitude de %s; cada classe inclui o seu limite inferior.",
              format(q$amplitude, decimal.mark = ",", scientific = FALSE)))
  if (q$frequencias && length(q$grupos)) resumo <- paste(
    resumo, "As porcentagens somam 100% dentro de cada grupo.")
  figura <- if (q$frequencias) "" else
    " As hastes da figura chegam ao último valor a até 1,5 vez a distância entre os quartis [@tukey1977]."
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      sprintf("Este estudo descreve %s%s.", q$rotulo_variaveis, por_grupo)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste0(resumo, figura, " Os valores que faltam foram contados e ficaram fora dos resumos. ",
             "As análises foram feitas no R [@rcore2025], e a figura, com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: compare os valores encontrados com os de estudos do mesmo tema e comente o que a forma da distribuição revela.*", "",
      "A generalização para a população depende de como a amostra foi obtida."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com os valores típicos e a variação. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_descricao_clara_marcadores_script <- function(item) {
  q <- exportacao_descricao_clara_parametros(item)
  por_grupo <- if (length(q$grupos)) paste(" por", q$rotulo_grupos) else ""
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else
      if (q$frequencias) "Tabela de frequências" else "Estatística descritiva"),
    PERGUNTA_COMENTARIO = sprintf("como se %s %s%s?", if (length(q$variaveis) > 1L) "distribuem" else "distribui",
                                  q$rotulo_variaveis, por_grupo),
    EXPLICACAO_METODO = switch(q$medida,
      media = c(
        "# Aqui, a média (o valor típico) e o desvio padrão (quanto os valores se",
        "# espalham). Servem a medidas simétricas. Se a ClaRa avisar que a medida é",
        '# assimétrica, compare com medida = "mediana".'),
      mediana = c(
        "# Aqui, a mediana (metade dos valores fica abaixo dela) e os quartis (a",
        "# metade central dos valores fica entre Q1 e Q3). Servem a medidas",
        "# assimétricas, porque os valores extremos pesam pouco."),
      c("# Aqui, a contagem e a porcentagem de cada categoria. Com grupos, as",
        "# porcentagens somam 100% dentro de cada grupo. Uma medida numérica entra",
        "# em classes, com a largura escrita em amplitude_classe.")),
    CHAMADA_DESCREVER = exportacao_descricao_clara_chamada(item, "script"),
    TABELAS_SCRIPT = c(
      if (q$frequencias)
        "resultado$frequencias         # n, total e proporção (de 0 a 1) de cada categoria" else
        "resultado$resumo              # n, faltantes, média, DP, CV, quartis e assimetria",
      if (q$frequencias)
        "resultado$resumo              # quantos valores há e quantos faltam",
      "resultado$amostra             # as linhas da base e as que entraram"),
    FIGURA_COMENTARIO = if (q$frequencias) c(
      "# 6.1 Figura principal: uma barra por categoria, com a porcentagem e a",
      "# contagem. Procure categorias raras e grupos com poucas observações.") else c(
      "# 6.1 Figura principal: a caixa vai de Q1 a Q3, a linha dentro dela é a",
      "# mediana, e os pontos são os valores. Procure assimetria, valores",
      "# isolados e grupos com poucas observações."),
    DICA_FIGURA = if (!q$frequencias) c(
      "# A figura é um ggplot: some o que quiser. Em contagens com muitos zeros,",
      "# uma escala que aproxima os valores altos ajuda a ver:",
      '# grafico_principal + scale_y_continuous(transform = "log1p")') else c(
      "# A figura é um ggplot: some o que quiser, como um tema ou outro título."),
    FIGURA_PRINCIPAL = exportacao_descricao_clara_figura(item, "script"),
    CASAS = as.character(q$casas),
    TABELAS_SALVAR = c(
      if (q$frequencias) "               frequencias = resultado$frequencias,",
      "               resumo      = resultado$resumo,")
  )
}

exportacao_descricao_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_descricao_clara_parametros(item)
  assunto <- paste0(q$rotulo_variaveis, if (length(q$grupos)) paste(" por", q$rotulo_grupos))
  c(exportacao_clara_secoes(manifesto, exportacao_descricao_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_DESCREVER = exportacao_descricao_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_descricao_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = if (q$frequencias) "tabela de frequências" else "estatística descritiva",
    CASAS = as.character(q$casas),
    LEGENDA_TABELA = gsub('"', "'", paste0(if (q$frequencias) "Frequências de " else "Resumo de ", assunto, "."),
                          fixed = TRUE)
  ))
}

exportacao_descricao_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_descricao_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, .95), list(
    VARIAVEIS = q$rotulo_variaveis,
    GRUPOS = if (length(q$grupos)) q$rotulo_grupos else "sem grupos",
    MEDIDA = switch(q$medida, media = "média e desvio padrão", mediana = "mediana e quartis", "frequências"),
    FUNCAO_FIGURA = if (q$frequencias) "grafico_proporcoes" else "grafico_boxplot",
    ARQUIVOS_TABELAS = if (q$frequencias) "`saida/tabelas/frequencias.csv`, `resumo.csv`" else
      "`saida/tabelas/resumo.csv`",
    METODO_README = switch(q$medida,
      media = c(
        "A média é o centro de equilíbrio dos valores, e o desvio padrão diz quanto,",
        "em geral, eles se afastam dela. O coeficiente de variação (CV) é o desvio",
        "padrão em porcentagem da média: serve para comparar a dispersão de medidas",
        "com unidades diferentes. Poucos valores muito altos puxam a média para cima;",
        "quando isso acontece, a ClaRa avisa, e a mediana resume melhor. A troca vai em",
        "`medida =`, no script e no relatório."),
      mediana = c(
        "A mediana deixa metade dos valores de cada lado. Os quartis Q1 e Q3 marcam",
        "onde começa e onde termina a metade central. Um valor extremo pesa pouco",
        "nas três medidas, e por isso elas servem a distribuições assimétricas, como",
        "as contagens de parasitos. A troca pela média vai em `medida =`, no script e",
        "no relatório."),
      c("A frequência é a contagem de cada categoria; a porcentagem divide essa",
        "contagem pelo total de observações com a informação. Com grupos, o total é o",
        "de cada grupo, e as porcentagens de cada um somam 100%. Uma medida numérica",
        "entra em classes: `amplitude_classe` diz a largura delas, e cada classe",
        "inclui o seu limite inferior.")),
    LEITURA_FIGURA = if (q$frequencias) c(
      "Cada barra é uma categoria, com a porcentagem e a contagem escritas. Compare",
      "as porcentagens entre os grupos, e não as contagens, quando os grupos têm",
      "tamanhos diferentes. Uma porcentagem tirada de poucas observações oscila",
      "muito: olhe o n.") else c(
      "A caixa vai de Q1 a Q3, e a linha dentro dela é a mediana. As hastes chegam",
      "ao último valor a até 1,5 vez a altura da caixa. Os pontos são as",
      "observações. Um ponto isolado não é um erro por si só: confira-o na",
      "planilha de campo antes de decidir.")
  ))
}

# ---- Regressão logística em ClaRa ------------------------------------------
# A rota ClaRa da tela da Logística Binária (tipo regressao_logistica):
# prever_ocorrencia() (ClaRa 0.22.0), com a curva da probabilidade do evento
# em função de um preditor numérico, a razão de chances e os pontos da curva
# (o L50 da maturação). O evento, a categoria da resposta que vale 1, vai
# sempre escrito. A figura principal é grafico_probabilidade().
exportacao_logistica_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% "resposta")
  preditor <- as.character(p$preditor %||% "preditor")
  evento <- as.character(p$evento %||% "1")[[1]]
  tipo_evento <- as.character(p$evento_tipo %||% "texto")
  probabilidades <- sort(unique(as.numeric(p$probabilidades %||% 0.5)))
  nome_pontos <- trimws(as.character(p$nome_pontos %||% "X"))
  list(
    resposta = resposta,
    preditor = preditor,
    evento = evento,
    evento_tipo = tipo_evento,
    # O evento como código R: entre aspas, se a resposta for texto; número
    # ou TRUE/FALSE, se ela for número ou lógica.
    evento_r = switch(tipo_evento,
      numero = format(as.numeric(evento), digits = 15, decimal.mark = "."),
      logico = if (isTRUE(as.logical(evento))) "TRUE" else "FALSE",
      encodeString(evento, quote = '"')),
    rotulo_evento = exportacao_clara_rotulo(p$rotulo_evento, evento),
    rotulo_preditor = exportacao_clara_rotulo(p$rotulo_preditor, preditor),
    rotulo_evento_escrito = exportacao_clara_escrito(p$rotulo_evento),
    rotulo_preditor_escrito = exportacao_clara_escrito(p$rotulo_preditor),
    probabilidades = probabilidades,
    probabilidades_r = if (length(probabilidades) == 1L)
      format(probabilidades, digits = 15, decimal.mark = ".") else
      paste0("c(", paste(vapply(probabilidades, format, character(1), digits = 15),
                         collapse = ", "), ")"),
    nome_pontos = if (nzchar(nome_pontos)) nome_pontos else "X",
    # Os nomes dos pontos, como a ClaRa os escreve (L50, L95).
    pontos = paste0(if (nzchar(nome_pontos)) nome_pontos else "X", round(100 * probabilidades)),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

# Uma execução só, incluída no Word, da regressão logística.
exportacao_logistica_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  identical(as.character(item$tipo %||% ""), "regressao_logistica")
}

# A chamada de prever_ocorrencia(), nas três formas
# (exportacao_clara_chamada()).
exportacao_logistica_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_logistica_clara_parametros(item)
  exportacao_clara_chamada(
    "prever_ocorrencia",
    argumentos = list(
      resposta        = exportacao_nome_clara(q$resposta),
      preditor        = exportacao_nome_clara(q$preditor),
      evento          = q$evento_r,
      rotulo_evento   = encodeString(q$rotulo_evento, quote = '"'),
      rotulo_preditor = encodeString(q$rotulo_preditor, quote = '"'),
      probabilidades  = q$probabilidades_r,
      nome_pontos     = encodeString(q$nome_pontos, quote = '"'),
      confianca       = format(q$confianca, digits = 15, decimal.mark = ".")
    ),
    notas = c(
      evento          = "a categoria da resposta que vale 1",
      rotulo_evento   = paste0("no texto e na figura", if (!q$rotulo_evento_escrito) ', ex.: "estar madura"'),
      rotulo_preditor = paste0("no texto e na figura", if (!q$rotulo_preditor_escrito) ', ex.: "Comprimento total (cm)"'),
      probabilidades  = "0.5 dá o ponto de 50%; c(0.5, 0.95) também o de 95%",
      nome_pontos     = '"L" dá L50; "X" dá X50'
    ),
    forma = forma)
}

# grafico_probabilidade(): a curva, a faixa de confiança, as observações (0 e
# 1), a proporção observada por classe do preditor e os pontos da curva.
exportacao_logistica_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_logistica_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_probabilidade",
    list(titulo              = exportacao_clara_titulo_arg(q$titulo),
         explicacao          = f$explicacao,
         mostrar_faixa       = "TRUE",
         mostrar_observacoes = "TRUE",
         mostrar_proporcoes  = "TRUE",
         classes             = "10",
         mostrar_pontos      = "TRUE",
         casas               = if (identical(forma, "relatorio")) "casas" else "1",
         tamanho_texto       = "12",
         fonte               = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_faixa       = "o intervalo de confiança da curva",
      mostrar_observacoes = "os 0 e 1 da planilha, um pouco espalhados",
      mostrar_proporcoes  = "a proporção observada em cada classe",
      classes             = "quantas classes do preditor para as proporções",
      mostrar_pontos      = paste("as linhas tracejadas de", paste(q$pontos, collapse = " e ")),
      casas               = "casas dos pontos no rótulo: a precisão da medição"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_logistica_clara_textos <- function(item) {
  q <- exportacao_logistica_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  pontos <- paste(q$pontos, collapse = " e ")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Muitas perguntas da pesca e da aquicultura têm resposta de sim ou não: o peixe está",
            "maduro ou não, o parasito está presente ou não, o organismo sobreviveu ou não. A",
            "regressão logística descreve como a probabilidade desse evento muda com uma medida",
            "numérica, como o comprimento, e estima o valor em que ela chega a uma porcentagem",
            "escolhida, como o comprimento de primeira maturação (L50)."), "",
      sprintf("Neste estudo, examinou-se como a probabilidade de %s varia com %s.",
              q$rotulo_evento, q$rotulo_preditor)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e como o evento foi avaliado (por exemplo, a maturidade por macroscopia ou por histologia).*", "",
      paste(sprintf(paste(
        "A probabilidade de %s em função de %s foi descrita por regressão logística binária",
        "(modelo linear generalizado com distribuição binomial e ligação logito), ajustada por",
        "máxima verossimilhança no R [@rcore2025; @hosmer2013]. O efeito do preditor foi testado",
        "pela razão de verossimilhança, e os coeficientes, com intervalos de confiança de %s%%",
        "por verossimilhança perfilada, foram convertidos em razão de chances. Os pontos da",
        "curva (%s) e os seus intervalos foram estimados pelo método delta. Adotou-se nível de",
        "significância de %s."),
        q$rotulo_evento, q$rotulo_preditor, ic, pontos, alfa)), "",
      paste(
        "A calibração do modelo foi avaliada pelo teste de Hosmer-Lemeshow, com dez classes de",
        "probabilidade prevista; a linearidade do logito em relação ao preditor, pelo teste de",
        "Box-Tidwell, quando o preditor só tem valores positivos; e o número de eventos por",
        "preditor foi conferido, com pelo menos dez como referência [@hosmer2013]. A",
        "discriminação foi descrita pela área sob a curva ROC (AUC), com o intervalo de Hanley e",
        "McNeil [@hanley1982], e o ajuste pelos R² de McFadden e de Nagelkerke. Observações com",
        "resíduo, alavancagem ou distância de Cook acima dos limites usuais foram conferidas, sem",
        "exclusão automática. A independência das observações depende do delineamento. As",
        "figuras foram construídas com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete a razão de chances e os pontos da curva na unidade do preditor e compare-os com estudos do mesmo organismo, incluindo as referências consultadas.*", "",
      paste("A curva descreve a probabilidade do evento só dentro da faixa observada do preditor:",
            "prolongá-la além dela é extrapolação. Os pontos da curva dependem de como a amostra",
            "foi obtida. Na maturação, por exemplo, o L50 muda com a época da coleta, com o",
            "critério de maturidade e com a seletividade do petrecho, que pode deixar de fora os",
            "menores indivíduos. Uma associação entre o preditor e o evento não demonstra, sozinha,",
            "um mecanismo causal.")),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com a direção da relação, os pontos da curva e a sua incerteza, considerando os pressupostos. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_logistica_clara_marcadores_script <- function(item) {
  q <- exportacao_logistica_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Regressão logística binária"),
    PERGUNTA_COMENTARIO = sprintf("como a probabilidade de %s muda com %s? Em que valor ela chega a %s?",
                                  q$rotulo_evento, q$rotulo_preditor,
                                  paste(paste0(round(100 * q$probabilidades), "%"), collapse = " e ")),
    CHAMADA_PREVER = exportacao_logistica_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_logistica_clara_figura(item, "script"),
    PONTOS = paste(q$pontos, collapse = ", ")
  )
}

exportacao_logistica_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_logistica_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_logistica_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_PREVER = exportacao_logistica_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_logistica_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    TBL_COEFICIENTES_CAP = sprintf(
      "Coeficientes da regressão logística da probabilidade de %s em função de %s, com a razão de chances.",
      q$rotulo_evento, q$rotulo_preditor),
    TBL_PONTOS_CAP = sprintf("Pontos da curva logística: o valor de %s em que a probabilidade de %s chega a cada porcentagem.",
                             q$rotulo_preditor, q$rotulo_evento)
  ))
}

exportacao_logistica_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_logistica_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$resposta,
    EVENTO = q$evento,
    ROTULO_EVENTO = q$rotulo_evento,
    PREDITOR = q$rotulo_preditor,
    PONTOS = paste(q$pontos, collapse = " e ")
  ))
}

# ---- Contagens em ClaRa: Poisson e binomial negativa --------------------------
# A rota ClaRa da tela das contagens (tipos regressao_poisson e
# regressao_binomial_negativa): relacionar_variaveis() com familia (ClaRa
# 0.35.0). A família vai sempre escrita: no automático, a tela escolhe pelo
# teste entre as duas e guarda a escolha em familia_usada. A figura principal é
# grafico_medias(), com categorias, ou grafico_dispersao(), com preditor
# numérico. Os registros da tela antiga traziam vários preditores; até dois,
# o último é o preditor e o outro, o ajuste.
exportacao_contagem_clara_parametros <- function(item) {
  p <- item$parametros
  escrita <- function(x) if (exportacao_clara_escrito(x)) as.character(x)[[1]]
  antigos <- as.character(unlist(p$preditores))
  resposta <- as.character(p$resposta %||% "resposta")
  # Com [[ ]]: p$preditor, num registro antigo, casaria com `preditores`.
  preditor <- as.character(p[["preditor"]] %||% utils::tail(antigos, 1))
  esforco <- escrita(p$esforco) %||% (if (isTRUE(p$usar_offset)) escrita(p$offset))
  ajuste <- escrita(p$ajuste) %||% (if (length(antigos) == 2L) antigos[[1]])
  familia <- p$familia_usada %||%
    (if (identical(item$tipo, "regressao_binomial_negativa")) "binomial_negativa" else "poisson")
  poisson <- identical(familia, "poisson")
  list(
    resposta = resposta,
    preditor = preditor,
    esforco = esforco,
    ajuste = ajuste,
    numerico = isTRUE(p$preditor_numerico),
    familia = familia,
    poisson = poisson,
    automatica = identical(p$familia, "auto"),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_preditor = exportacao_clara_rotulo(p$rotulo_preditor, preditor),
    rotulo_esforco = if (!is.null(esforco)) exportacao_clara_rotulo(p$rotulo_esforco, paste("unidade de", esforco)),
    rotulo_ajuste = if (!is.null(ajuste)) exportacao_clara_rotulo(p$rotulo_ajuste, ajuste),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_preditor_escrito = exportacao_clara_escrito(p$rotulo_preditor),
    rotulo_esforco_escrito = exportacao_clara_escrito(p$rotulo_esforco),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95,
    nome_familia = if (poisson) "regressão de Poisson" else "regressão binomial negativa"
  )
}

# As colunas do modelo, para o código de estudo do projeto com várias análises.
exportacao_contagem_colunas <- function(p) {
  q <- exportacao_contagem_clara_parametros(list(parametros = p))
  list(resposta = q$resposta, offset = q$esforco,
       preditores = if (length(p$preditores)) as.character(unlist(p$preditores)) else c(q$ajuste, q$preditor))
}

# A rota vale para um projeto com uma execução só. O registro da tela antiga
# não diz se o preditor é numérico, e segue no projeto com várias análises.
exportacao_contagem_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !is.element(item$tipo, c("regressao_poisson", "regressao_binomial_negativa"))) return(FALSE)
  if (length(item$parametros$preditores)) return(FALSE)
  q <- exportacao_contagem_clara_parametros(item)
  is.element(q$familia, c("poisson", "binomial_negativa")) &&
    !anyDuplicated(c(q$resposta, q$preditor, q$esforco, q$ajuste))
}

# A chamada, nas três formas (exportacao_clara_chamada()).
exportacao_contagem_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_contagem_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "relacionar_variaveis",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           preditor = exportacao_nome_clara(q$preditor),
           familia  = texto(q$familia)),
      if (!is.null(q$esforco)) list(esforco = exportacao_nome_clara(q$esforco)),
      if (!is.null(q$ajuste)) list(ajustar_por = exportacao_nome_clara(q$ajuste)),
      list(rotulo_resposta = texto(q$rotulo_resposta),
           rotulo_preditor = texto(q$rotulo_preditor)),
      if (!is.null(q$esforco)) list(rotulo_esforco = texto(q$rotulo_esforco)),
      if (!is.null(q$ajuste)) list(rotulo_ajuste = texto(q$rotulo_ajuste)),
      list(confianca = format(q$confianca, digits = 15, decimal.mark = "."))),
    notas = c(
      familia         = '"poisson" ou "binomial_negativa"',
      esforco         = "o valor medido, e não o logaritmo dele",
      ajustar_por     = "desconta o efeito desta variável",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Parasitos por peixe"'),
      rotulo_preditor = paste0("no texto e na figura", if (!q$rotulo_preditor_escrito) ', ex.: "Espécie"'),
      rotulo_esforco  = paste0("uma unidade do esforço", if (!q$rotulo_esforco_escrito) ', ex.: "hora"')
    ),
    forma = forma)
}

# A figura principal: as observações e o que o modelo estima, com o IC.
exportacao_contagem_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_contagem_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  if (q$numerico) return(exportacao_clara_figura("grafico_dispersao",
    list(titulo              = exportacao_clara_titulo_arg(q$titulo),
         explicacao          = f$explicacao,
         mostrar_tendencia   = "TRUE",
         mostrar_faixa       = "TRUE",
         mostrar_coeficiente = "TRUE",
         tamanho_texto       = "12",
         fonte               = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_tendencia   = "a curva que o modelo estima",
      mostrar_faixa       = "o intervalo de confiança da curva",
      mostrar_coeficiente = "a razão de taxas, o IC, o p e o n no canto"),
    forma = forma))
  exportacao_clara_figura("grafico_medias",
    list(titulo           = exportacao_clara_titulo_arg(q$titulo),
         explicacao       = f$explicacao,
         mostrar_pontos   = "TRUE",
         mostrar_media_dp = "TRUE",
         mostrar_letras   = "TRUE",
         cores            = '"ocean"',
         tamanho_texto    = "12",
         fonte            = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_pontos   = "as observações",
      mostrar_media_dp = "o valor estimado, ao lado do losango",
      mostrar_letras   = "letras iguais: sem diferença significativa"),
    forma = forma)
}

exportacao_contagem_clara_pergunta <- function(q) {
  sprintf("%s de %s muda com %s%s?", if (is.null(q$esforco)) "a contagem média" else "a taxa",
          if (is.null(q$esforco)) q$rotulo_resposta else paste(q$rotulo_resposta, "por", q$rotulo_esforco),
          q$rotulo_preditor,
          if (is.null(q$ajuste)) "" else paste0(", descontado o efeito de ", q$rotulo_ajuste))
}

# Os textos padrão das seções do relatório.
exportacao_contagem_clara_textos <- function(item) {
  q <- exportacao_contagem_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  modelo <- if (q$poisson) paste(
    "regressão de Poisson (modelo linear generalizado com ligação logarítmica) [@mccullagh1989]") else paste(
    "regressão binomial negativa, com ligação logarítmica [@hilbe2011], ajustada com o pacote `MASS`",
    "[@venables2002]")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Parasitos num peixe, larvas num arrasto e espécies num recife são contagens: números inteiros, com",
            "zeros frequentes e uma variação que cresce com a média. Esses dados pedem modelos próprios, que",
            "comparam as contagens por uma razão, e não por uma diferença."), "",
      sprintf("Neste estudo, examinou-se se %s", sub("[?]$", ".", exportacao_contagem_clara_pergunta(q)))),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, como a contagem foi feita e os critérios de seleção.*", "",
      paste0("As análises foram feitas no R [@rcore2025]. A contagem de ", q$rotulo_resposta,
             " foi relacionada com ", q$rotulo_preditor, " por ", modelo,
             if (!is.null(q$ajuste)) paste0(", com ", q$rotulo_ajuste, " no modelo, sem interação"), ".",
             if (!is.null(q$esforco)) paste0(
               " Como o esforço variou entre as observações, o logaritmo de `", q$esforco,
               "` entrou como *offset*, e os resultados são taxas por ", q$rotulo_esforco, ".")), "",
      paste0("O efeito foi testado pela razão de verossimilhança e descrito pela razão de taxas, com intervalo de ",
             "confiança de ", ic, "%",
             if (!q$numerico) paste(". As categorias foram comparadas pelas médias estimadas do modelo, com o pacote",
                                    "`emmeans` [@lenth2026] e, quando eram três ou mais, com o ajuste de Tukey"),
             ". Adotou-se nível de significância de ", alfa, "."), "",
      paste("O Poisson supõe que a variância é igual à média. A dispersão de Pearson e o teste da razão de",
            "verossimilhança entre o Poisson e a binomial negativa mediram a variação além disso [@verhoef2007].",
            "A dispersão e o número de zeros foram comparados com 1000 simulações do próprio modelo, e o ajuste",
            "foi examinado pelos resíduos quantílicos [@dunn1996]. As figuras foram construídas com o",
            "`ggplot2` [@wickham2016]."), "",
      "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: diga o que a razão de taxas significa no seu problema, compare com outros estudos e inclua as referências consultadas.*", "",
      paste("Uma razão de taxas não mostra a causa da mudança.",
            if (is.null(q$esforco)) "Se o esforço, a área ou o volume mudou entre as observações e não foi medido, parte da diferença pode vir dele." else
              "O modelo supõe que o dobro do esforço dá, em média, o dobro da contagem; convém dizer por que isso é razoável neste estudo.")),
    conclusao = c(
      "*Sugestão de redação: responda à pergunta em poucas frases, com a magnitude, a incerteza e os limites do delineamento.*")
  )
}

exportacao_contagem_clara_marcadores_script <- function(item) {
  q <- exportacao_contagem_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Regressão de contagem"),
    PERGUNTA_COMENTARIO = strwrap(paste("Pergunta:", exportacao_contagem_clara_pergunta(q)),
                                  width = 78, prefix = "# "),
    COMENTARIO_GLIMPSE = if (q$numerico) "# A base pronta: a contagem deve ser um número inteiro, e o preditor, número." else
      "# A base pronta: a contagem deve ser um número inteiro, e o preditor, fator (fct).",
    COMENTARIO_FAMILIA = c(
      if (q$automatica) c(
        sprintf("# A Trilha escreveu \"%s\" pelo teste entre as duas famílias,", q$familia),
        "# nesta base."),
      if (!is.null(q$esforco)) c(
        "# esforco = recebe o valor medido (horas, m², litros). A contagem fica inteira:",
        "# o modelo compara taxas por unidade de esforço, sem dividir nada antes."),
      if (!is.null(q$ajuste)) c(
        "# ajustar_por = desconta o efeito de mais uma variável, sem interação: supõe que",
        "# a razão de taxas é a mesma em todos os valores dela.")),
    CHAMADA_RELACIONAR = exportacao_contagem_clara_chamada(item, "script"),
    COMENTARIO_RESUMO = if (q$numerico) "# a estimativa no mínimo, na mediana e no máximo do preditor" else
      "# a estimativa em cada categoria, com IC, zeros e letra",
    TRECHO_PARES = if (!q$numerico) "resultado$pares               # a razão entre as categorias (Tukey, se forem três ou mais)",
    COMENTARIO_FIGURA = if (q$numerico) c(
      "# 6.1 Figura principal, a que vai para o artigo: as observações e a curva que o",
      "# modelo estima, com o intervalo de confiança.") else c(
      "# 6.1 Figura principal, a que vai para o artigo: as observações e, no losango, o",
      "# que o modelo estima em cada categoria, com o intervalo de confiança."),
    FIGURA_PRINCIPAL = exportacao_contagem_clara_figura(item, "script"),
    TRECHO_ESFORCO = if (!is.null(q$esforco)) "textos$esforco",
    SALVAR_PARES = if (!q$numerico) "               pares               = resultado$pares,"
  )
}

exportacao_contagem_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_contagem_clara_parametros(item)
  citar <- function(x) encodeString(x, quote = '"')
  o_que <- if (is.null(q$esforco)) paste("Contagem média de", q$rotulo_resposta) else
    paste("Taxa de", q$rotulo_resposta, "por", q$rotulo_esforco)
  c(exportacao_clara_secoes(manifesto, exportacao_contagem_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_RELACIONAR = exportacao_contagem_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_contagem_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = q$nome_familia,
    FRASE_ESFORCO = if (!is.null(q$esforco)) "`r textos$esforco`",
    TBL_COEFICIENTES_CAP = citar(sprintf("Coeficientes da %s de %s em função de %s, com a razão de taxas.",
                                         q$nome_familia, q$rotulo_resposta, q$rotulo_preditor)),
    TBL_RESUMO_CAP = citar(if (q$numerico) sprintf("%s estimada ao longo de %s.", o_que, q$rotulo_preditor) else
      sprintf("%s estimada em cada categoria de %s.", o_que, q$rotulo_preditor)),
    FRASE_TABELA = if (q$numerico) "A @tbl-resumo traz o que o modelo estima no menor, no mediano e no maior valor do preditor." else
      "A @tbl-resumo traz o que se contou e o que o modelo estima em cada categoria.",
    FRASE_FIGURA = if (q$numerico) "A @fig-contagem mostra as observações e a curva que o modelo estima." else paste(
      "A @fig-contagem mostra as observações e o que o modelo estima em cada categoria. Cada observação",
      "aparece como ponto, o que preserva a distribuição dos dados [@weissgerber2015].")
  ))
}

exportacao_contagem_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_contagem_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    DESCRICAO = paste("uma", q$nome_familia),
    VARIAVEIS_README = c(
      sprintf("- contagem: **%s**;", q$rotulo_resposta),
      sprintf("- preditor: **%s** (%s);", q$rotulo_preditor, if (q$numerico) "numérico" else "categorias"),
      if (!is.null(q$esforco)) sprintf("- esforço: **%s**, com taxas por %s;", q$esforco, q$rotulo_esforco),
      if (!is.null(q$ajuste)) sprintf("- efeito descontado: **%s**;", q$rotulo_ajuste)),
    PERGUNTA_README = exportacao_contagem_clara_pergunta(q),
    FAMILIA_README = q$familia,
    NOME_FAMILIA = q$nome_familia,
    FUNCAO_FIGURA = if (q$numerico) "grafico_dispersao" else "grafico_medias",
    LEITURA_FIGURA = if (q$numerico) paste(
      "Os pontos são as observações. A linha é a contagem média (ou a taxa) que o modelo estima em cada valor",
      "do preditor, e a faixa, o seu intervalo de confiança. A curva vale só dentro da faixa observada:",
      "prolongá-la além dela é extrapolação.") else paste(
      "Os pontos são as observações. O losango é a contagem média (ou a taxa) que o modelo estima em cada",
      "categoria, e a haste, o seu intervalo de confiança. Categorias com a mesma letra não diferem entre si.")
  ))
}

# ---- Regressão linear múltipla em ClaRa ----------------------------------------
# A rota ClaRa da tela "Linear Múltipla" (tipo regressao_multipla):
# modelar_resposta() (ClaRa 0.41.0), com os preditores que o pesquisador marcou
# e a categoria de referência sempre escrita. A figura principal é
# grafico_dispersao(), com um painel por preditor numérico. As decisões estão
# em docs/REGRESSAO_MULTIPLA.md.
exportacao_multipla_clara_parametros <- function(item) {
  p <- item$parametros
  preditores <- as.character(unlist(p$preditores))
  referencia <- unlist(p$referencia)
  resposta <- as.character(p$resposta %||% "resposta")
  rotulos <- unlist(p$rotulos)
  nome_de <- function(coluna) unname(ifelse(is.element(coluna, names(rotulos)), rotulos[coluna], coluna))
  cor <- as.character(p$cor %||% "")
  if (length(cor) != 1L || is.na(cor)) cor <- ""
  list(
    resposta = resposta,
    rotulo_resposta = nome_de(resposta),
    preditores = preditores,
    categorias = intersect(preditores, names(referencia)),
    numericos = setdiff(preditores, names(referencia)),
    referencia = referencia[intersect(preditores, names(referencia))],
    # Só os nomes escritos; sem eles, a ClaRa usa o da coluna.
    rotulos = rotulos[intersect(preditores, names(rotulos))],
    nomes = nome_de(preditores),
    nome_de = nome_de,
    cor = cor,
    autocorrelacao = isTRUE(p$autocorrelacao),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_multipla_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "regressao_multipla")
}

# Os painéis da figura: um por preditor numérico, na mesma grade da ClaRa.
exportacao_multipla_paineis <- function(numericos) {
  colunas <- if (numericos == 1L) 1L else if (is.element(numericos, c(2L, 4L))) 2L else 3L
  list(colunas = colunas, linhas = as.integer(ceiling(numericos / colunas)))
}

exportacao_multipla_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_multipla_clara_parametros(item)
  argumentos <- c(
    list(resposta = exportacao_nome_clara(q$resposta), preditores = ""),
    if (length(q$referencia)) list(referencia = ""),
    list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"')),
    if (length(q$rotulos)) list(rotulos = ""),
    list(confianca = format(q$confianca, digits = 15, decimal.mark = ".")),
    if (q$autocorrelacao) list(avaliar_autocorrelacao = "TRUE"))
  antes <- nchar("  modelar_resposta(") + max(nchar(names(argumentos))) + 3L
  argumentos$preditores <- exportacao_clara_vetor(
    vapply(q$preditores, exportacao_nome_clara, "", USE.NAMES = FALSE), antes)
  if (length(q$referencia)) argumentos$referencia <- exportacao_clara_vetor_rotulos(q$referencia, antes)
  if (length(q$rotulos)) argumentos$rotulos <- exportacao_clara_vetor_rotulos(q$rotulos, antes)
  # Com o c(...) em várias linhas, a nota iria parar depois da primeira: só os
  # argumentos de uma linha levam nota.
  notas <- c(
    referencia = "as outras categorias são comparadas com esta",
    rotulo_resposta = paste0("no texto e na figura", if (identical(q$rotulo_resposta, q$resposta)) ', ex.: "Massa (g)"'),
    avaliar_autocorrelacao = "as linhas estão na ordem da coleta")
  notas <- notas[!vapply(names(notas), function(n) grepl("\n", argumentos[[n]] %||% "", fixed = TRUE), logical(1))]
  chamada <- exportacao_clara_chamada("modelar_resposta", argumentos, notas = notas, forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

exportacao_multipla_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_multipla_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    c(if (nzchar(q$cor)) list(
        colorir_por  = exportacao_nome_clara(q$cor),
        rotulo_cores = encodeString(q$nome_de(q$cor), quote = '"')),
      list(titulo              = exportacao_clara_titulo_arg(q$titulo),
           explicacao          = f$explicacao,
           mostrar_tendencia   = "TRUE",
           mostrar_faixa       = "TRUE",
           mostrar_coeficiente = "TRUE",
           tamanho_texto       = "12",
           fonte               = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      colorir_por         = "só dá cor aos pontos",
      mostrar_tendencia   = "o efeito do preditor, com os outros na média",
      mostrar_faixa       = "o intervalo de confiança desse efeito",
      mostrar_coeficiente = "o coeficiente e o p, no alto de cada painel"),
    forma = forma)
}

exportacao_multipla_clara_pergunta <- function(q) {
  sprintf("o que acompanha %s, quando %s são considerados juntos?", q$rotulo_resposta, exportacao_clara_lista(q$nomes))
}

# "Espécie (referência: Adelie)"
exportacao_multipla_referencias <- function(q) exportacao_clara_lista(
  sprintf("%s (%s)", q$nome_de(names(q$referencia)), unname(q$referencia)))

exportacao_multipla_clara_textos <- function(item) {
  q <- exportacao_multipla_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta, diga por que cada preditor foi escolhido e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Quando várias características mudam juntas, olhar uma de cada vez pode enganar: o que parece efeito de uma",
            "pode ser de outra. A regressão linear múltipla considera todas ao mesmo tempo e descreve a relação de cada",
            "uma com a resposta, entre observações com os mesmos valores das outras."), "",
      sprintf("Neste estudo, examinou-se como %s varia com %s.", q$rotulo_resposta, exportacao_clara_lista(q$nomes))),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(c(
        "As análises foram feitas no R [@rcore2025].",
        sprintf("A relação de %s com %s foi descrita por regressão linear múltipla, ajustada por mínimos quadrados, sem interações.",
                q$rotulo_resposta, exportacao_clara_lista(q$nomes)),
        if (length(q$referencia)) sprintf("As categorias foram comparadas com a de referência: %s.",
                                          exportacao_multipla_referencias(q)),
        "Os preditores foram definidos antes da análise, e nenhum foi retirado pelo valor de *p*.",
        sprintf("Adotaram-se intervalos de confiança de %s%% e nível de significância de %s.", ic, alfa)), collapse = " "), "",
      paste("Cada preditor foi testado com os outros no modelo, pelo teste F, e a sua contribuição foi descrita pelo R²",
            "parcial [@cohen1988; @benshachar2020]. A colinearidade foi medida pelo fator de inflação da variância",
            if (length(q$referencia)) "(VIF) e, nas categorias, pelo GVIF [@foxmonette1992]." else "(VIF) [@fox2019]."), "",
      paste("A relação em linha reta foi conferida pelo teste de não aditividade de Tukey; a normalidade dos resíduos,",
            "pelo de Shapiro-Wilk; e a constância da variância, pelo de Breusch-Pagan, com o pacote `car` [@fox2019].",
            "Os testes foram lidos junto com os gráficos dos resíduos [@kozak2018]. Os coeficientes foram também",
            "testados com erros padrão robustos (HC3) [@longervin2000], e o modelo foi refeito sem a observação de maior",
            "distância de Cook [@cook1977]. As figuras foram construídas com o `ggplot2` [@wickham2016]."), "",
      if (q$autocorrelacao) paste("A independência das observações foi conferida pelo teste de Durbin-Watson na ordem",
        "das linhas, que corresponde à ordem da coleta.") else paste(
        "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral.")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete cada coeficiente na unidade das variáveis, diga que preditores andam juntos e que variável não medida poderia explicar parte da relação. Compare com outros estudos.*", ""),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os diagnósticos.*", "")
  )
}

exportacao_multipla_clara_marcadores_script <- function(item) {
  q <- exportacao_multipla_clara_parametros(item)
  linhas <- exportacao_multipla_paineis(length(q$numericos))$linhas
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Regressão linear múltipla"),
    PERGUNTA_COMENTARIO = strwrap(paste("Pergunta:", exportacao_multipla_clara_pergunta(q)),
                                  width = 78, prefix = "# "),
    COMENTARIO_REFERENCIA = if (length(q$referencia)) c(
      "# referencia = é a categoria com que as outras se comparam. Trocá-la muda os",
      "# coeficientes das categorias, e não o modelo: o R² e os outros ficam iguais."),
    COMENTARIO_ORDEM = if (q$autocorrelacao) c(
      "# avaliar_autocorrelacao = TRUE só vale quando as linhas da planilha estão na",
      "# ordem da coleta.") else c(
      "# Se as linhas estão na ordem da coleta, acrescente avaliar_autocorrelacao = TRUE."),
    CHAMADA_MODELAR = exportacao_multipla_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_multipla_clara_figura(item, "script"),
    ALTURA_FIGURA = as.character(if (linhas == 1L) 12L else 9L * linhas)
  )
}

exportacao_multipla_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_multipla_clara_parametros(item)
  citar <- function(x) encodeString(x, quote = '"')
  linhas <- exportacao_multipla_paineis(length(q$numericos))$linhas
  c(exportacao_clara_secoes(manifesto, exportacao_multipla_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_MODELAR = exportacao_multipla_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_multipla_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    TBL_COEFICIENTES_CAP = citar(sprintf("Coeficientes da regressão linear múltipla de %s.", q$rotulo_resposta)),
    TBL_RESUMO_CAP = citar(sprintf("O que cada preditor acrescenta aos outros na explicação de %s.", q$rotulo_resposta)),
    FRASE_FIGURA = paste0("A @fig-multipla mostra a relação de ", q$rotulo_resposta, " com ",
      if (length(q$numericos) == 1L) q$nome_de(q$numericos) else "cada preditor numérico",
      ", descontado o efeito dos outros."),
    ALTURA_FIGURA = as.character(if (linhas == 1L) 3.6 else min(8, 2.7 * linhas))
  ))
}

exportacao_multipla_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_multipla_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    VARIAVEIS_README = c(
      sprintf("- resposta: **%s**;", q$rotulo_resposta),
      sprintf("- preditores numéricos: **%s**;", exportacao_clara_lista(q$nome_de(q$numericos))),
      if (length(q$referencia)) sprintf("- categorias, com a de referência entre parênteses: **%s**;",
                                        exportacao_multipla_referencias(q))),
    PERGUNTA_README = exportacao_multipla_clara_pergunta(q)
  ))
}

# ---- Superfície de resposta em ClaRa ---------------------------------------------
# A rota ClaRa da tela "Superfície de resposta" (tipo superficie):
# modelar_superficie() (ClaRa 0.42.0), com dois preditores numéricos, os
# quadrados e a interação. A figura principal é grafico_contornos(). As decisões
# estão em docs/SUPERFICIE_DE_RESPOSTA.md.
exportacao_superficie_clara_parametros <- function(item) {
  p <- item$parametros
  preditores <- as.character(unlist(p$preditores))
  resposta <- as.character(p$resposta %||% "resposta")
  rotulos <- unlist(p$rotulos)
  nome_de <- function(coluna) unname(ifelse(is.element(coluna, names(rotulos)), rotulos[coluna], coluna))
  list(
    resposta = resposta,
    rotulo_resposta = nome_de(resposta),
    preditores = preditores,
    rotulos = rotulos[intersect(preditores, names(rotulos))],
    nomes = nome_de(preditores),
    falta_de_ajuste = isTRUE(p$falta_de_ajuste),
    autocorrelacao = isTRUE(p$autocorrelacao),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_superficie_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "superficie")
}

exportacao_superficie_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  forma <- match.arg(forma)
  q <- exportacao_superficie_clara_parametros(item)
  argumentos <- c(
    list(resposta = exportacao_nome_clara(q$resposta), preditores = "",
         rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"')),
    if (length(q$rotulos)) list(rotulos = ""),
    list(confianca = format(q$confianca, digits = 15, decimal.mark = "."),
         avaliar_falta_de_ajuste = if (q$falta_de_ajuste) "TRUE" else "FALSE"),
    if (q$autocorrelacao) list(avaliar_autocorrelacao = "TRUE"))
  antes <- nchar("  modelar_superficie(") + max(nchar(names(argumentos))) + 3L
  argumentos$preditores <- exportacao_clara_vetor(
    vapply(q$preditores, exportacao_nome_clara, "", USE.NAMES = FALSE), antes)
  if (length(q$rotulos)) argumentos$rotulos <- exportacao_clara_vetor_rotulos(q$rotulos, antes)
  notas <- c(
    avaliar_falta_de_ajuste = "TRUE só se as repetições são unidades separadas",
    avaliar_autocorrelacao = "as linhas estão na ordem da coleta")
  chamada <- exportacao_clara_chamada("modelar_superficie", argumentos, notas = notas, forma = forma)
  unlist(strsplit(chamada, "\n", fixed = TRUE))
}

exportacao_superficie_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_superficie_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_contornos",
    list(titulo        = exportacao_clara_titulo_arg(q$titulo),
         explicacao    = f$explicacao,
         mostrar_ponto = "TRUE",
         faixas        = "8",
         cores         = '"ocean"',
         tamanho_texto = "12",
         fonte         = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      mostrar_ponto = "o máximo ou o mínimo, só quando se pode relatar",
      faixas        = "quantas faixas de cor, mais ou menos",
      cores         = '"ocean", "cinza" ou cores da menor à maior resposta'),
    forma = forma)
}

exportacao_superficie_clara_pergunta <- function(q) {
  sprintf("que combinação de %s acompanha a maior, ou a menor, resposta em %s?",
          exportacao_clara_lista(q$nomes), q$rotulo_resposta)
}

exportacao_superficie_clara_textos <- function(item) {
  q <- exportacao_superficie_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta, diga por que esses dois preditores foram escolhidos e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Quando dois fatores numéricos agem juntos, o melhor valor de um pode depender do valor do outro, e estudar",
            "um de cada vez pode levar à combinação errada. A superfície de resposta descreve os dois ao mesmo tempo,",
            "com a curva de cada um e a interação entre eles [@boxwilson1951; @myers2016]."), "",
      sprintf("Neste estudo, examinou-se como %s varia com a combinação de %s.", q$rotulo_resposta,
              exportacao_clara_lista(q$nomes))),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, os valores de cada preditor, como foram combinados e sorteados, o número de repetições e a unidade experimental ou amostral.*", "",
      paste(c(
        "As análises foram feitas no R [@rcore2025].",
        sprintf("A variação de %s foi descrita por uma superfície de resposta de segunda ordem, com %s, os seus quadrados e a interação, ajustada por mínimos quadrados.",
                q$rotulo_resposta, exportacao_clara_lista(q$nomes)),
        "No ajuste, cada preditor foi posto numa escala de -1 (menor valor medido) a 1 (maior).",
        sprintf("Adotaram-se intervalos de confiança de %s%% e nível de significância de %s.", ic, alfa)), collapse = " "), "",
      paste("Os três termos de segunda ordem foram testados juntos, pelo teste F, contra o plano formado só pelos dois",
            "preditores; em seguida, a interação e cada preditor com todos os seus termos. O ponto estacionário foi",
            "classificado como máximo, mínimo ou sela pelos autovalores da matriz dos termos de segunda ordem",
            "[@myers2016]. Ele só é relatado como ótimo quando há evidência de curva, quando cai na região cercada pelos",
            "pontos medidos e quando a sua região de confiança [@boxhunter1954] também cabe nela."), "",
      paste(c(
        if (q$falta_de_ajuste) paste("A falta de ajuste foi testada contra a variação entre as repetições da mesma",
                                     "combinação, que são unidades separadas."),
        "A forma da superfície foi conferida pelo teste de não aditividade de Tukey; a normalidade dos resíduos,",
        "pelo de Shapiro-Wilk; e a constância da variância, pelo de Breusch-Pagan, com o pacote `car` [@fox2019].",
        "Os testes foram lidos junto com os gráficos dos resíduos [@kozak2018]. A segunda ordem e a interação foram",
        "também testadas com erros padrão robustos (HC3) [@longervin2000], e o modelo foi refeito sem a observação de",
        "maior distância de Cook [@cook1977]. As figuras foram construídas com o `ggplot2` [@wickham2016]."), collapse = " "), "",
      if (q$autocorrelacao) paste("A independência das observações foi conferida pelo teste de Durbin-Watson na ordem",
        "das linhas, que corresponde à ordem da coleta.") else paste(
        "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral.")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: descreva para que lado a resposta cresce, com os valores da figura. Se houver um ponto de máximo ou de mínimo a relatar, compare-o com outros estudos e proponha um ensaio que o confirme; se não houver, diga em que direção faltam dados.*", ""),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os diagnósticos.*", "")
  )
}

exportacao_superficie_clara_marcadores_script <- function(item) {
  q <- exportacao_superficie_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Superfície de resposta"),
    PERGUNTA_COMENTARIO = strwrap(paste("Pergunta:", exportacao_superficie_clara_pergunta(q)),
                                  width = 78, prefix = "# "),
    COMENTARIO_FALTA = if (q$falta_de_ajuste) c(
      "# avaliar_falta_de_ajuste = TRUE: as linhas com a mesma combinação são unidades",
      "# separadas (tanques, lotes), que passaram pelo experimento inteiro. Se forem",
      "# medidas da mesma unidade, troque por FALSE: o teste acusaria qualquer modelo.") else c(
      "# avaliar_falta_de_ajuste = TRUE compara a superfície com as médias das",
      "# combinações repetidas. Só vale se elas são unidades separadas (tanques, lotes).",
      "# Duas medidas do mesmo tanque, ou dois arrastos quase iguais, não são."),
    COMENTARIO_ORDEM = if (q$autocorrelacao) c(
      "# avaliar_autocorrelacao = TRUE só vale quando as linhas da planilha estão na",
      "# ordem da coleta.") else c(
      "# Se as linhas estão na ordem da coleta, acrescente avaliar_autocorrelacao = TRUE."),
    CHAMADA_MODELAR = exportacao_superficie_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_superficie_clara_figura(item, "script")
  )
}

exportacao_superficie_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_superficie_clara_parametros(item)
  citar <- function(x) encodeString(x, quote = '"')
  c(exportacao_clara_secoes(manifesto, exportacao_superficie_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_MODELAR = exportacao_superficie_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_superficie_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    TBL_TESTES_CAP = citar(sprintf("Testes da superfície de resposta de %s.", q$rotulo_resposta)),
    TBL_COEFICIENTES_CAP = citar(sprintf("Coeficientes da superfície de resposta de %s.", q$rotulo_resposta)),
    # Sem o teste, a frase explica o que faltou ao aluno, e não ao leitor.
    FRASE_FALTA = if (q$falta_de_ajuste) c("`r textos$falta_de_ajuste`", ""),
    FRASE_FIGURA = paste0("A @fig-superficie mostra ", q$rotulo_resposta, " estimada para cada combinação de ",
                          exportacao_clara_lista(q$nomes), ", onde há dados.")
  ))
}

exportacao_superficie_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_superficie_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    VARIAVEIS_README = c(
      sprintf("- resposta: **%s**;", q$rotulo_resposta),
      sprintf("- preditores: **%s**, na horizontal da figura, e **%s**, na vertical;", q$nomes[1], q$nomes[2]),
      sprintf("- falta de ajuste: **%s**;", if (q$falta_de_ajuste)
        "testada, com as repetições como unidades separadas" else "não testada")),
    PERGUNTA_README = exportacao_superficie_clara_pergunta(q)
  ))
}

# ---- Doses, por polinômios ortogonais, em ClaRa ------------------------------------
# A rota ClaRa da tela "Doses (polinômios ortogonais)" (tipo doses):
# modelar_doses() (ClaRa 0.43.0), no DIC e no DBC, com ou sem subamostras. O grau
# vai sempre escrito; no automático da tela, a escolha fica em grau_usado. A figura
# principal é grafico_dispersao(). As decisões estão em docs/POLINOMIOS_ORTOGONAIS.md.
exportacao_doses_clara_parametros <- function(item) {
  p <- item$parametros
  coluna <- function(x) {
    x <- trimws(as.character(x %||% ""))
    if (length(x) && nzchar(x[[1]])) x[[1]] else NULL
  }
  resposta <- as.character(p$resposta %||% "resposta")
  doses <- as.character(p$doses %||% "dose")
  unidade <- coluna(p$unidade)
  automatico <- identical(as.character(p$grau %||% "auto"), "auto")
  list(
    resposta = resposta, doses = doses, blocos = coluna(p$blocos), unidade = unidade,
    automatico = automatico,
    grau = as.integer(p$grau_usado %||% (if (automatico) 1L else p$grau)),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_doses = exportacao_clara_rotulo(p$rotulo_doses, doses),
    rotulo_unidade = if (!is.null(unidade)) exportacao_clara_rotulo(p$rotulo_unidade, unidade),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_doses_escrito = exportacao_clara_escrito(p$rotulo_doses),
    rotulo_unidade_escrito = exportacao_clara_escrito(p$rotulo_unidade),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

exportacao_doses_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  !is.null(item) && identical(as.character(item$tipo %||% ""), "doses")
}

exportacao_doses_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_doses_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "modelar_doses",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           doses    = exportacao_nome_clara(q$doses)),
      if (!is.null(q$blocos)) list(blocos = exportacao_nome_clara(q$blocos)),
      if (!is.null(q$unidade)) list(unidade = exportacao_nome_clara(q$unidade)),
      list(grau            = as.character(q$grau),
           rotulo_resposta = texto(q$rotulo_resposta),
           rotulo_doses    = texto(q$rotulo_doses)),
      if (!is.null(q$unidade)) list(rotulo_unidade = texto(q$rotulo_unidade)),
      list(confianca = format(q$confianca, digits = 15, decimal.mark = "."))),
    notas = c(
      doses           = "o fator, em quantidades",
      blocos          = "o controle local",
      unidade         = "quem recebeu a dose; entra a média de cada uma",
      grau            = c("sem curva: só a média geral", "a reta", "a parábola", "a cúbica")[q$grau + 1L],
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso (g)"'),
      rotulo_doses    = paste0("no texto e na figura", if (!q$rotulo_doses_escrito) ', ex.: "Proteína (%)"'),
      rotulo_unidade  = paste0("no texto", if (!q$rotulo_unidade_escrito) ', ex.: "tanque"')
    ),
    forma = forma)
}

exportacao_doses_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_doses_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_dispersao",
    list(titulo              = exportacao_clara_titulo_arg(q$titulo),
         explicacao          = f$explicacao,
         mostrar_tendencia   = "TRUE",
         mostrar_faixa       = "TRUE",
         mostrar_coeficiente = "TRUE",
         tamanho_texto       = "12",
         fonte               = f$fonte),
    notas_script = c(exportacao_clara_figura_notas[c("explicacao", "fonte")],
      mostrar_tendencia   = "a curva do grau escolhido",
      mostrar_faixa       = "o intervalo de confiança da média",
      mostrar_coeficiente = "a equação e o R² das doses no canto"),
    forma = forma)
}

exportacao_doses_clara_pergunta <- function(q) {
  sprintf("como %s muda com %s?", q$rotulo_resposta, q$rotulo_doses)
}

exportacao_doses_clara_textos <- function(item) {
  q <- exportacao_doses_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  blocos <- !is.null(q$blocos)
  forma <- c("pela média geral, sem curva (grau 0)", "por uma reta (grau 1)", "por uma parábola (grau 2)", "por uma cúbica (grau 3)")[q$grau + 1L]
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta, diga por que essas doses foram escolhidas e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Quando os tratamentos são quantidades de uma mesma coisa, como doses de um aditivo ou densidades, interessa",
            "saber que forma tem a resposta ao longo delas: se sobe, se desce, se tem um ponto de máximo ou de mínimo.",
            "Comparar as médias duas a duas trataria as doses como nomes e perderia essa informação [@pimentelgomes2009]."), "",
      sprintf("Neste estudo, examinou-se como %s muda com %s.", q$rotulo_resposta, q$rotulo_doses)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, as doses e como foram sorteadas, o número de repetições, a unidade experimental, o período e as unidades de medida.*", "",
      paste(c(
        "As análises foram feitas no R [@rcore2025].",
        sprintf("O delineamento foi analisado como %s, com %s como fator quantitativo.",
                if (blocos) "em blocos casualizados" else "inteiramente casualizado", q$rotulo_doses),
        if (!is.null(q$unidade)) sprintf(paste(
          "A dose foi aplicada à unidade (%s), e não a cada subamostra; por isso, cada unidade entrou na análise com a",
          "média das suas subamostras [@hurlbert1984]."), q$rotulo_unidade),
        "O efeito das doses na ANOVA foi dividido em componentes linear, quadrático e cúbico, por polinômios ortogonais",
        "calculados para as doses do experimento, todos testados com o resíduo da ANOVA [@pimentelgomes2009].",
        sprintf("Adotaram-se nível de significância de %s e intervalos de confiança de %s%%.", alfa, ic)), collapse = " "), "",
      paste(c(
        sprintf("A resposta foi descrita %s.", forma),
        if (q$automatico) paste(
          "O grau foi escolhido pelos testes: considerou-se haver efeito quando o teste F das doses ou o componente linear",
          "foi significativo e, nesse caso, adotou-se o maior componente significativo, até o cúbico.") else
          "*Diga aqui por que esse grau foi escolhido, e se ele estava previsto no planejamento.*",
        "O que as médias têm além da curva foi examinado pelo teste da falta de ajuste, quando sobravam componentes para",
        "testar.",
        if (q$grau == 2L) paste(
          "A dose de máxima ou de mínima resposta e o seu intervalo de confiança, pelo método de Fieller [@fieller1954], só",
          "são relatados quando o componente quadrático é significativo e o intervalo cabe na faixa testada.")),
        collapse = " "), "",
      paste(c(
        "A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk e a homogeneidade das variâncias, pelo de",
        "Levene, com o pacote `car` [@fox2019],",
        if (blocos) "e a aditividade entre blocos e doses, pelo de não aditividade de Tukey [@tukey1949],",
        "lidos junto com os gráficos dos resíduos [@kozak2018]. O tamanho de efeito foi descrito pelo η² e pelo ω², com",
        "intervalos de confiança, pelo pacote `effectsize` [@benshachar2020]. As figuras foram construídas com o",
        "`ggplot2` [@wickham2016]."), collapse = " "), "",
      "A independência entre as unidades depende do sorteio das doses e deve ser justificada pelo delineamento."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: descreva a forma da resposta com os valores da figura e procure uma explicação biológica para ela. Se houver uma dose de máxima ou de mínima a relatar, compare-a com outros estudos; se não houver, diga que doses faltou testar. A dose de máxima resposta não é, sozinha, a mais econômica.*", ""),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os pressupostos.*", "")
  )
}

exportacao_doses_clara_marcadores_script <- function(item) {
  q <- exportacao_doses_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Resposta às doses"),
    PERGUNTA_COMENTARIO = strwrap(paste("Pergunta:", exportacao_doses_clara_pergunta(q)), width = 78, prefix = "# "),
    COMENTARIO_DESENHO = c(
      if (!is.null(q$blocos)) c(
        "# blocos: a variação entre os blocos sai do erro antes de se testarem as doses."),
      if (!is.null(q$unidade)) c(
        "# unidade: a dose foi dada à unidade inteira. As subamostras dela viram uma",
        "# média; contar cada uma como repetição daria um p pequeno demais.") else c(
        "# Cada linha é uma unidade que recebeu a dose sozinha, como um tanque. Se há",
        "# vários peixes por tanque, acrescente unidade = a coluna do tanque.")),
    COMENTARIO_GRAU = if (q$automatico) c(
      sprintf("# grau = %d: a Trilha escolheu pelos testes. Há efeito se o F das doses ou o", q$grau),
      "# termo linear é significativo; então, vale o maior termo significativo, até o",
      "# cúbico. Um grau previsto no planejamento vale mais do que esta regra.") else c(
      sprintf("# grau = %d: a forma que você escolheu na tela. Compare com resultado$sugestao,", q$grau),
      "# o grau que os testes indicam."),
    CHAMADA_MODELAR = exportacao_doses_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_doses_clara_figura(item, "script")
  )
}

exportacao_doses_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_doses_clara_parametros(item)
  citar <- function(x) encodeString(x, quote = '"')
  c(exportacao_clara_secoes(manifesto, exportacao_doses_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_MODELAR = exportacao_doses_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_doses_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    TBL_ANOVA_CAP = citar(sprintf("Análise de variância de %s, com o efeito das doses dividido.", q$rotulo_resposta)),
    TBL_MEDIAS_CAP = citar(sprintf("Médias de %s por dose.", q$rotulo_resposta)),
    FRASE_FIGURA = if (q$grau > 0L) "A @fig-doses mostra as médias e a curva." else "A @fig-doses mostra as médias."
  ))
}

exportacao_doses_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_doses_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    VARIAVEIS_README = c(
      sprintf("- resposta: **%s**;", q$rotulo_resposta),
      sprintf("- doses: **%s**;", q$rotulo_doses),
      if (!is.null(q$blocos)) sprintf("- blocos: **%s**;", q$blocos),
      if (!is.null(q$unidade)) sprintf("- unidade que recebeu a dose: **%s**, com a média das subamostras;", q$rotulo_unidade),
      sprintf("- grau da curva: **%d**, %s;", q$grau,
              if (q$automatico) "escolhido pelos testes" else "escolhido na tela")),
    PERGUNTA_README = exportacao_doses_clara_pergunta(q)
  ))
}

# ---- Proporções em ClaRa: o qui-quadrado de independência --------------------
# A rota ClaRa da tela do qui-quadrado (tipo qui_quadrado):
# comparar_proporcoes() (ClaRa 0.23.0), com uma linha por observação ou com a
# coluna das contagens. O teste vai sempre escrito: no automático, a tela
# escolhe pela regra de Cochran e guarda a escolha em teste_usado. A figura
# principal é grafico_proporcoes(). A tabela digitada na tela vira a planilha
# do projeto (exportacao_tabela_digitada()).
exportacao_proporcoes_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% p$var_col %||% "resposta")
  grupos <- as.character(p$grupos %||% p$var_row %||% "grupos")
  texto <- function(x) if (exportacao_clara_escrito(x)) as.character(x)[[1]] else NULL
  teste <- as.character(p$teste_usado %||% p$teste %||% "qui_quadrado")
  list(
    resposta = resposta,
    grupos = grupos,
    frequencia = texto(p$frequencia),
    evento = texto(p$evento),
    teste = teste,
    nome_teste = c(qui_quadrado = "qui-quadrado de independência de Pearson",
                   exato = "teste exato de Fisher",
                   monte_carlo = "qui-quadrado com p por Monte Carlo")[[teste]],
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, grupos),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

# Uma execução só, incluída no Word, com o teste já escolhido. Os registros
# antigos (sem a resposta e os grupos nos parâmetros) ficam no caminho geral.
exportacao_proporcoes_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !identical(as.character(item$tipo %||% ""), "qui_quadrado")) return(FALSE)
  p <- item$parametros %||% list()
  exportacao_clara_escrito(p$resposta) && exportacao_clara_escrito(p$grupos) &&
    is.element(as.character(p$teste_usado %||% p$teste %||% ""),
               c("qui_quadrado", "exato", "monte_carlo"))
}

# A tabela digitada na tela, quando ela é a base da única análise do projeto:
# passa a ser a planilha exportada. NULL nos outros casos.
exportacao_tabela_digitada <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !identical(item$base_tipo, "entrada_manual")) return(NULL)
  item$parametros$tabela_digitada
}

# A chamada de comparar_proporcoes(), nas três formas.
exportacao_proporcoes_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_proporcoes_clara_parametros(item)
  exportacao_clara_chamada(
    "comparar_proporcoes",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           grupos   = exportacao_nome_clara(q$grupos)),
      if (!is.null(q$frequencia)) list(frequencia = exportacao_nome_clara(q$frequencia)),
      list(teste = encodeString(q$teste, quote = '"')),
      if (!is.null(q$evento)) list(evento = encodeString(q$evento, quote = '"')),
      list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
           rotulo_grupos   = encodeString(q$rotulo_grupos, quote = '"'),
           confianca       = format(q$confianca, digits = 15, decimal.mark = "."))
    ),
    notas = c(
      frequencia      = "a coluna com as contagens",
      teste           = '"qui_quadrado", "exato" ou "monte_carlo"',
      evento          = "a categoria em destaque nos textos e na figura",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Situação da amostra"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Local de venda"')
    ),
    forma = forma)
}

# grafico_proporcoes(): a proporção de cada grupo com o intervalo exato e a
# contagem; com uma categoria em destaque, também a proporção do conjunto.
exportacao_proporcoes_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_proporcoes_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_proporcoes",
    c(list(titulo     = exportacao_clara_titulo_arg(q$titulo),
           explicacao = f$explicacao),
      if (!is.null(q$evento)) list(mostrar_geral = "TRUE"),
      list(mostrar_contagens = "TRUE",
           casas             = "1",
           tamanho_texto     = "12",
           fonte             = f$fonte)),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_geral     = "a proporção do conjunto, tracejada, ao fundo",
      mostrar_contagens = 'a porcentagem e a contagem, como "3 de 22"',
      casas             = "casas decimais das porcentagens"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_proporcoes_clara_textos <- function(item) {
  q <- exportacao_proporcoes_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  o_que <- if (is.null(q$evento)) sprintf("a distribuição de %s", q$rotulo_resposta) else
    sprintf("a proporção de %s", q$evento)
  teste <- switch(q$teste,
    qui_quadrado = paste("pelo teste qui-quadrado de independência de Pearson, sem a correção de",
                         "Yates [@agresti2007]"),
    exato = paste("pelo teste exato de Fisher (Fisher-Freeman-Halton em tabelas maiores que",
                  "2 × 2), que não depende das frequências esperadas [@agresti2007]"),
    monte_carlo = paste("pelo qui-quadrado de Pearson, com o p obtido por Monte Carlo (100 000",
                        "tabelas sorteadas com os mesmos totais de linha e de coluna) [@agresti2007]"))
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Muitas perguntas da pesca e da aquicultura comparam proporções: a fraude na venda",
            "do pescado, a razão entre os sexos, a presença de um parasito. Quando a resposta e os",
            "grupos são categorias, a tabela de contingência reúne as contagens, e o teste de",
            "independência avalia se a resposta muda de um grupo para outro."), "",
      sprintf("Neste estudo, examinou-se se %s difere entre os grupos de %s.", o_que, q$rotulo_grupos)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral e como cada observação foi classificada nas categorias.*", "",
      paste(sprintf(paste(
        "As observações foram organizadas numa tabela de contingência de %s por %s. A",
        "independência entre as duas variáveis foi avaliada %s, no R [@rcore2025], com nível de",
        "significância de %s. As frequências esperadas foram conferidas pela regra de Cochran",
        "[@cochran1954]: no máximo 20%% das células abaixo de 5 e nenhuma abaixo de 1."),
        q$rotulo_grupos, q$rotulo_resposta, teste, alfa)), "",
      paste(sprintf(paste(
        "A proporção de cada categoria em cada grupo foi estimada com o intervalo de confiança",
        "exato de %s%% de Clopper-Pearson [@clopper1934]. A força da associação foi medida pelo V",
        "de Cramér, e as células que mais se afastaram do esperado, pelos resíduos padronizados",
        "ajustados [@agresti2007]. A independência das observações depende do delineamento. As",
        "figuras foram construídas com o `ggplot2` [@wickham2016]."), ic))),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as proporções e os seus intervalos e compare-os com estudos do mesmo tema, incluindo as referências consultadas.*", "",
      paste("As proporções representam a população só na medida em que a amostra foi obtida de",
            "forma representativa em cada grupo.")),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com as proporções, os intervalos e a força da associação, considerando os pressupostos. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_proporcoes_clara_marcadores_script <- function(item) {
  q <- exportacao_proporcoes_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Comparação de proporções"),
    PERGUNTA_COMENTARIO = if (is.null(q$evento))
      sprintf("a distribuição de %s difere entre os grupos de %s?", q$rotulo_resposta, q$rotulo_grupos) else
      sprintf("a proporção de %s difere entre os grupos de %s?", q$evento, q$rotulo_grupos),
    EXPLICACAO_TESTE = switch(q$teste,
      qui_quadrado = c(
        "# Aqui, o qui-quadrado de Pearson: compara cada contagem com a esperada",
        "# se a resposta não dependesse dos grupos. Ele pede esperadas suficientes",
        "# (regra de Cochran, em resultado$pressupostos)."),
      exato = c(
        "# Aqui, o exato de Fisher: não depende das frequências esperadas, e por",
        "# isso serve às tabelas com contagens pequenas."),
      monte_carlo = c(
        "# Aqui, o p por Monte Carlo: sorteia 100 000 tabelas com os mesmos totais",
        "# e conta em quantas o qui-quadrado ficou tão grande quanto o observado.")),
    CHAMADA_COMPARAR = exportacao_proporcoes_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_proporcoes_clara_figura(item, "script")
  )
}

exportacao_proporcoes_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_proporcoes_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_proporcoes_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_proporcoes_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_proporcoes_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    TBL_TESTE_CAP = sprintf("Teste de independência entre %s e %s.", q$rotulo_resposta, q$rotulo_grupos),
    TBL_CONTINGENCIA_CAP = sprintf("Observações de %s em cada grupo de %s.", q$rotulo_resposta, q$rotulo_grupos)
  ))
}

exportacao_proporcoes_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_proporcoes_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$resposta,
    GRUPOS = q$grupos,
    DETALHES = c(
      if (!is.null(q$frequencia)) sprintf("- contagens: **%s** (a planilha já traz a tabela contada);", q$frequencia),
      if (!is.null(q$evento)) sprintf("- categoria em destaque: **%s**;", q$evento),
      sprintf("- teste: **%s**;", q$nome_teste))
  ))
}

# ---- Proporções com referência em ClaRa: uma proporção e aderência ----------
# As duas telas de modules/mod_proporcoes_referencia.R (tipos proporcao_uma e
# qui_quadrado_aderencia): comparar_proporcoes(referencia = ), da ClaRa
# 0.24.0. Um número em referencia é a proporção do evento; um número por
# categoria, a razão esperada. As contagens digitadas viram a planilha do
# projeto (exportacao_tabela_digitada()).

# A razão esperada como se escreve em R: c("Fêmea" = 1, "Macho" = 1).
exportacao_referencia_r <- function(razao) {
  numeros <- vapply(as.numeric(razao), format, "", digits = 15, scientific = FALSE, decimal.mark = ".")
  paste0("c(", paste(encodeString(names(razao), quote = '"'), "=", numeros, collapse = ", "), ")")
}

exportacao_referencia_clara_parametros <- function(item) {
  p <- item$parametros
  uma <- identical(as.character(item$tipo), "proporcao_uma")
  resposta <- as.character(p$resposta %||% p$variavel %||% "resposta")
  teste <- if (uma) "exato" else as.character(p$teste_usado %||% p$teste %||% "qui_quadrado")
  porcento <- function(x) paste0(format(round(100 * x, 2), trim = TRUE, decimal.mark = ","), "%")
  numeros <- function(x) vapply(x, format, "", digits = 6, decimal.mark = ",")
  list(
    uma = uma,
    resposta = resposta,
    frequencia = if (exportacao_clara_escrito(p$frequencia)) as.character(p$frequencia)[[1]],
    evento = if (uma) as.character(p$evento),
    referencia = if (uma) format(p$referencia, digits = 15, decimal.mark = ".") else exportacao_referencia_r(p$razao),
    referencia_texto = if (uma) porcento(p$referencia) else
      paste0(paste(numeros(p$razao), collapse = ":"), " (", paste(names(p$razao), collapse = ", "), ")"),
    hipotese = as.character(p$hipotese %||% "bilateral"),
    teste = teste,
    nome_teste = if (uma) "binomial exato" else c(qui_quadrado = "qui-quadrado de aderência",
      exato = "binomial exato", monte_carlo = "aderência com p por Monte Carlo")[[teste]],
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

# Uma execução só, incluída no Word, com a referência no formato novo. Os
# registros antigos (sem resposta nos parâmetros) ficam no caminho geral.
exportacao_referencia_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  p <- item$parametros %||% list()
  if (!exportacao_clara_escrito(p$resposta)) return(FALSE)
  switch(as.character(item$tipo %||% ""),
    proporcao_uma = exportacao_clara_escrito(p$evento) && is.numeric(p$referencia),
    qui_quadrado_aderencia = is.numeric(p$razao) && !is.null(names(p$razao)) &&
      is.element(as.character(p$teste_usado %||% p$teste %||% ""), c("qui_quadrado", "exato", "monte_carlo")),
    FALSE)
}

exportacao_referencia_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_referencia_clara_parametros(item)
  aspas <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "comparar_proporcoes",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta)),
      if (!is.null(q$frequencia)) list(frequencia = exportacao_nome_clara(q$frequencia)),
      list(referencia = q$referencia),
      if (q$uma) list(evento = aspas(q$evento)),
      list(teste = aspas(q$teste)),
      if (q$uma) list(alternativa = aspas(q$hipotese)),
      list(rotulo_resposta = aspas(q$rotulo_resposta),
           confianca       = format(q$confianca, digits = 15, decimal.mark = "."))
    ),
    notas = c(
      frequencia      = "a coluna com as contagens",
      referencia      = if (q$uma) paste0("a proporção esperada, ", q$referencia_texto) else
        "a parte esperada de cada categoria",
      evento          = "a categoria cuja proporção se compara",
      teste           = if (q$uma) "" else '"qui_quadrado", "exato" (duas categorias) ou "monte_carlo"',
      alternativa     = '"bilateral", "maior" ou "menor"',
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_escrito) ', ex.: "Sexo"')
    ),
    forma = forma)
}

# grafico_proporcoes(): as proporções com o intervalo exato e a referência.
exportacao_referencia_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_referencia_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_proporcoes",
    list(titulo            = exportacao_clara_titulo_arg(q$titulo),
         explicacao        = f$explicacao,
         mostrar_geral     = "TRUE",
         mostrar_contagens = "TRUE",
         casas             = "1",
         tamanho_texto     = "12",
         fonte             = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_geral     = if (q$uma) "a referência, tracejada" else "as esperadas, em losangos vazios",
      mostrar_contagens = 'a porcentagem e a contagem, como "3 de 22"',
      casas             = "casas decimais das porcentagens"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_referencia_clara_textos <- function(item) {
  q <- exportacao_referencia_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  teste <- if (q$uma) sprintf(paste(
      "A proporção de %s foi comparada com a referência de %s pelo teste binomial exato, com",
      "hipótese %s, que vale em qualquer tamanho de amostra [@agresti2007]."),
      q$evento, q$referencia_texto,
      c(bilateral = "bilateral", maior = "unilateral (proporção maior que a referência)",
        menor = "unilateral (proporção menor que a referência)")[[q$hipotese]]) else
    paste(sprintf("As contagens de %s foram comparadas com as esperadas pela razão %s", q$rotulo_resposta, q$referencia_texto),
      switch(q$teste,
        qui_quadrado = "pelo qui-quadrado de aderência [@agresti2007].",
        exato = "pelo teste binomial exato, que não depende das frequências esperadas [@agresti2007].",
        monte_carlo = paste("pelo qui-quadrado de aderência, com o p obtido por Monte Carlo (100 000 amostras",
                            "sorteadas com as proporções esperadas) [@agresti2007].")),
      "As frequências esperadas foram conferidas pela regra de Cochran [@cochran1954]: no máximo",
      "20% delas abaixo de 5 e nenhuma abaixo de 1.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta, diga de onde vem a referência e acrescente estudos do seu tema antes de compartilhar o relatório.*", "",
      paste("Muitas perguntas da pesca e da aquicultura comparam uma proporção com um valor",
            "esperado: a razão sexual com a de 1:1, a sobrevivência com a meta do cultivo, a",
            "prevalência de um parasito com a da literatura."), "",
      if (q$uma) sprintf("Neste estudo, examinou-se se a proporção de %s %s %s.", q$evento,
        c(bilateral = "difere de", maior = "é maior que", menor = "é menor que")[[q$hipotese]], q$referencia_texto) else
        sprintf("Neste estudo, examinou-se se as categorias de %s seguem a razão esperada de %s.",
                q$rotulo_resposta, q$referencia_texto)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, como cada observação foi classificada e a origem da referência.*", "",
      paste(teste, sprintf("As análises foram feitas no R [@rcore2025], com nível de significância de %s.", alfa)), "",
      paste(sprintf(paste("Cada proporção foi estimada com o intervalo de confiança exato de %s%% de",
                          "Clopper-Pearson [@clopper1934]."), ic),
            if (q$uma) "A distância até a referência foi medida pelo h de Cohen [@cohen1988]." else
              paste("O afastamento foi medido pelo w de Cohen [@cohen1988], e as categorias que mais se",
                    "afastaram do esperado, pelos resíduos padronizados [@agresti2007]."),
            "A independência das observações depende do delineamento. A figura foi construída com o",
            "`ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as proporções e os seus intervalos e compare-os com estudos do mesmo tema, incluindo as referências consultadas.*", "",
      paste("As proporções representam a população só na medida em que o método de coleta captura",
            "todas as categorias com a mesma chance.")),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com as proporções e os intervalos, considerando os pressupostos. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_referencia_clara_marcadores_script <- function(item) {
  q <- exportacao_referencia_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else if (q$uma) "Uma proporção" else "Aderência"),
    PERGUNTA_COMENTARIO = if (q$uma)
      sprintf("a proporção de %s %s %s?", q$evento,
              c(bilateral = "difere de", maior = "é maior que", menor = "é menor que")[[q$hipotese]], q$referencia_texto) else
      sprintf("as categorias de %s seguem a razão %s?", q$rotulo_resposta, q$referencia_texto),
    EXPLICACAO_TESTE = if (q$uma) c(
        "# O teste binomial exato: se a proporção fosse a da referência, qual seria a",
        "# chance de uma amostra tão distante dela? Vale em qualquer tamanho.") else
      switch(q$teste,
        qui_quadrado = c(
          "# O qui-quadrado de aderência compara cada contagem com a esperada. Pede",
          "# esperadas suficientes (regra de Cochran, em resultado$pressupostos)."),
        exato = c(
          "# Com duas categorias, o p exato vem da distribuição binomial e não depende",
          "# das frequências esperadas."),
        monte_carlo = c(
          "# O p por Monte Carlo: sorteia 100 000 amostras com as proporções esperadas",
          "# e conta em quantas o qui-quadrado ficou tão grande quanto o observado.")),
    CHAMADA_COMPARAR = exportacao_referencia_clara_chamada(item, "script"),
    TABELAS_SCRIPT = if (q$uma) c(
        "resultado$teste               # a proporção, a referência, o IC e o p",
        "resultado$proporcoes          # a proporção de cada categoria, com o IC exato") else c(
        "resultado$teste               # qui-quadrado, graus de liberdade e p",
        "resultado$proporcoes          # observada, esperada e o IC exato",
        "resultado$celulas             # contagens esperadas e resíduo padronizado",
        "resultado$pressupostos        # a regra de Cochran para as esperadas"),
    SALVAR_TABELAS = c(
      "               proporcoes          = resultado$proporcoes,",
      if (!q$uma) c(
      "               celulas             = resultado$celulas,",
      "               testes_pressupostos = resultado$pressupostos,")),
    ALTURA_CM = if (q$uma) "6" else "9",
    FIGURA_PRINCIPAL = exportacao_referencia_clara_figura(item, "script")
  )
}

exportacao_referencia_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_referencia_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_referencia_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_referencia_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_referencia_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = if (q$uma) "uma proporção" else "aderência",
    RESIDUOS_QMD = if (q$uma) "" else "`r textos$residuos` ",
    ALTURA_POL = if (q$uma) "2.2" else "3.4",
    TBL_TESTE_CAP = if (q$uma) sprintf("Proporção de %s comparada com a referência.", q$evento) else
      sprintf("Teste de aderência das categorias de %s.", q$rotulo_resposta),
    TBL_CATEGORIAS_CAP = if (q$uma) sprintf("Observações de cada categoria de %s.", q$rotulo_resposta) else
      sprintf("Contagens observadas e esperadas de %s.", q$rotulo_resposta)
  ))
}

exportacao_referencia_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_referencia_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$resposta,
    DETALHES = c(
      if (!is.null(q$frequencia)) sprintf("- contagens: **%s** (a planilha já traz as contagens);", q$frequencia),
      if (q$uma) sprintf("- categoria de interesse: **%s**;", q$evento),
      sprintf("- referência: **%s**;", q$referencia_texto),
      sprintf("- teste: **%s**;", q$nome_teste)),
    EXPLICACAO_README = if (q$uma) c(
        "O teste binomial exato pergunta: se a proporção na população fosse a da",
        "referência, qual seria a chance de uma amostra tão distante dela? A conta vale",
        "em qualquer tamanho de amostra, até com nenhuma ocorrência.") else c(
        "O teste de aderência pergunta se as contagens seguem as partes esperadas. O p",
        "do qui-quadrado é confiável quando as frequências esperadas bastam: no máximo",
        "20% delas abaixo de 5 e nenhuma abaixo de 1 (regra de Cochran, em",
        "`resultado$pressupostos`). Quando não bastam, usa-se o teste exato, com duas",
        "categorias, ou o p por Monte Carlo. A escolha fica escrita em `teste =`."),
    FIGURA_README = if (q$uma) c(
        "O ponto é a proporção observada, e a barra, o intervalo de confiança exato",
        "(Clopper-Pearson); a linha tracejada marca a referência.") else c(
        "Cada ponto é a proporção observada de uma categoria, e a barra, o intervalo de",
        "confiança exato (Clopper-Pearson); os losangos vazios marcam as esperadas.")
  ))
}

# ---- Duas proporções e McNemar em ClaRa --------------------------------------
# As duas telas de modules/mod_proporcoes.R (tipos proporcao_duas e mcnemar):
# comparar_proporcoes() da ClaRa 0.25.0, com dois grupos e o evento ou com antes
# e depois. No automático, a tela escolhe o teste e guarda a escolha em
# teste_usado. A tabela digitada vira a planilha (exportacao_tabela_digitada()).
exportacao_duas_clara_parametros <- function(item) {
  p <- item$parametros
  pares <- identical(as.character(item$tipo), "mcnemar")
  # As linhas da tabela são os grupos ou a primeira medida; as colunas, a
  # resposta ou a segunda medida.
  linhas <- as.character(if (pares) p$antes else p$grupos)
  colunas <- as.character(if (pares) p$depois else p$resposta)
  rotulos <- if (pares) list(p$rotulo_antes, p$rotulo_depois) else list(p$rotulo_grupos, p$rotulo_resposta)
  evento <- as.character(p$evento)
  teste <- as.character(p$teste_usado %||% p$teste %||% "qui_quadrado")
  rotulo_evento <- exportacao_clara_rotulo(p$rotulo_evento, evento)
  hipotese <- as.character(p$hipotese %||% "bilateral")
  rotulo_linhas <- exportacao_clara_rotulo(rotulos[[1]], linhas)
  rotulo_colunas <- exportacao_clara_rotulo(rotulos[[2]], colunas)
  # O lado da hipótese unilateral: a segunda medida, ou o primeiro grupo.
  lado <- if (pares) rotulo_colunas else as.character(p$niveis %||% "")[1]
  outro <- if (pares) rotulo_linhas else as.character(p$niveis %||% "")[2]
  relacao <- if (identical(hipotese, "bilateral")) {
    if (pares) sprintf("difere entre %s e %s", rotulo_linhas, rotulo_colunas) else
      sprintf("difere entre os dois grupos de %s", rotulo_linhas)
  } else sprintf("é %s em %s que em %s", hipotese, lado, outro)
  list(
    pares = pares, linhas = linhas, colunas = colunas,
    frequencia = if (exportacao_clara_escrito(p$frequencia)) as.character(p$frequencia)[[1]],
    evento = evento, rotulo_evento = rotulo_evento,
    teste = teste,
    nome_teste = if (pares) c(qui_quadrado = "McNemar", exato = "McNemar exato")[[teste]] else
      c(qui_quadrado = "qui-quadrado (duas proporções)", exato = "exato de Fisher")[[teste]],
    hipotese = hipotese, lado = lado, outro = outro,
    pergunta = sprintf("a proporção de %s %s", rotulo_evento, relacao),
    rotulo_linhas = rotulo_linhas, rotulo_colunas = rotulo_colunas,
    linhas_escrito = exportacao_clara_escrito(rotulos[[1]]),
    colunas_escrito = exportacao_clara_escrito(rotulos[[2]]),
    confianca = p$nivel_confianca %||% .95,
    titulo = trimws(as.character(p$titulo_grafico %||% ""))
  )
}

# Uma execução só, incluída no Word, com o teste já escolhido. Os registros
# antigos (sem o evento e os níveis nos parâmetros) ficam no caminho geral.
exportacao_duas_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !is.element(as.character(item$tipo %||% ""), c("proporcao_duas", "mcnemar"))) return(FALSE)
  p <- item$parametros %||% list()
  colunas <- if (identical(as.character(item$tipo), "mcnemar")) list(p$antes, p$depois) else list(p$grupos, p$resposta)
  all(vapply(c(colunas, list(p$evento)), exportacao_clara_escrito, logical(1))) &&
    length(p$niveis) == 2L &&
    is.element(as.character(p$teste_usado %||% p$teste %||% ""), c("qui_quadrado", "exato"))
}

# A chamada de comparar_proporcoes(), nas três formas.
exportacao_duas_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_duas_clara_parametros(item)
  aspas <- function(x) encodeString(x, quote = '"')
  exemplo <- function(escrito, texto) paste0("no texto e na figura", if (!escrito) paste0(', ex.: "', texto, '"'))
  exportacao_clara_chamada(
    "comparar_proporcoes",
    argumentos = c(
      if (q$pares) list(antes  = exportacao_nome_clara(q$linhas),
                        depois = exportacao_nome_clara(q$colunas))
      else list(resposta = exportacao_nome_clara(q$colunas),
                grupos   = exportacao_nome_clara(q$linhas)),
      if (!is.null(q$frequencia)) list(frequencia = exportacao_nome_clara(q$frequencia)),
      list(evento      = aspas(q$evento),
           teste       = aspas(q$teste),
           alternativa = aspas(q$hipotese)),
      if (q$pares) list(rotulo_antes  = aspas(q$rotulo_linhas),
                        rotulo_depois = aspas(q$rotulo_colunas))
      else list(rotulo_resposta = aspas(q$rotulo_colunas),
                rotulo_grupos   = aspas(q$rotulo_linhas)),
      list(rotulo_evento = aspas(q$rotulo_evento),
           confianca     = format(q$confianca, digits = 15, decimal.mark = "."))
    ),
    notas = c(
      depois          = "a diferença é depois menos antes",
      frequencia      = "a coluna com as contagens",
      evento          = "a categoria cuja proporção se compara",
      teste           = '"qui_quadrado" ou "exato"',
      alternativa     = sprintf('"bilateral", "maior" (mais em %s) ou "menor"', q$lado),
      rotulo_antes    = exemplo(q$linhas_escrito, "Histologia"),
      rotulo_depois   = exemplo(q$colunas_escrito, "PCR"),
      rotulo_resposta = exemplo(q$colunas_escrito, "Infecção"),
      rotulo_grupos   = exemplo(q$linhas_escrito, "Sexo"),
      rotulo_evento   = 'completa "a proporção de ..."'
    ),
    forma = forma)
}

# grafico_proporcoes(): as duas proporções, com o intervalo exato e a contagem.
exportacao_duas_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  q <- exportacao_duas_clara_parametros(item)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_proporcoes",
    list(titulo            = exportacao_clara_titulo_arg(q$titulo),
         explicacao        = f$explicacao,
         mostrar_geral     = "TRUE",
         mostrar_contagens = "TRUE",
         casas             = "1",
         tamanho_texto     = "12",
         fonte             = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_geral     = if (q$pares) "a linha que liga as duas medidas" else
        "a proporção do conjunto, tracejada, ao fundo",
      mostrar_contagens = 'a porcentagem e a contagem, como "3 de 22"',
      casas             = "casas decimais das porcentagens"),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_duas_clara_textos <- function(item) {
  q <- exportacao_duas_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- if (identical(q$hipotese, "bilateral")) "bilateral" else
    sprintf("unilateral (proporção %s em %s)", q$hipotese, q$lado)
  if (q$pares) {
    introducao <- paste("Algumas perguntas medem o mesmo indivíduo duas vezes: antes e depois de um",
      "tratamento, ou por dois métodos de diagnóstico. As duas medidas não são independentes, e a",
      "comparação das proporções precisa respeitar os pares.")
    teste <- if (identical(q$teste, "exato"))
      "pelo teste exato de McNemar, o binomial exato nos pares discordantes [@agresti2007]" else
      "pelo teste de McNemar, sem a correção de continuidade [@mcnemar1947; @agresti2007]"
    teste <- sprintf("A proporção de %s foi comparada entre %s e %s, medidos nos mesmos indivíduos, %s, com hipótese %s.",
                     q$rotulo_evento, q$rotulo_linhas, q$rotulo_colunas, teste, hipotese)
    intervalos <- sprintf(paste("A diferença, %s menos %s, foi estimada com o intervalo de confiança",
      "de %s%% de Bonett-Price, próprio para pares [@bonett2012], e cada proporção, com o intervalo",
      "exato de Clopper-Pearson [@clopper1934]. O tamanho de efeito foi o g de Cohen [@cohen1988]."),
      q$rotulo_colunas, q$rotulo_linhas, ic)
    # A ressalva do controle e dos métodos vem logo abaixo, em textos$alerta.
    discussao <- paste("Se as medidas são dois métodos de diagnóstico, saber qual deles acerta mais pede um",
      "diagnóstico de referência, com a sensibilidade e a especificidade de cada um.")
  } else {
    introducao <- paste("Muitas perguntas da pesca e da aquicultura comparam uma proporção entre dois",
      "grupos: a prevalência de um parasito em machos e fêmeas, a sobrevivência em dois tratamentos,",
      "a razão sexual em dois locais.")
    teste <- if (identical(q$teste, "exato"))
      "pelo teste exato de Fisher, que não depende das frequências esperadas [@agresti2007]" else
      "pelo qui-quadrado de duas proporções, sem a correção de Yates [@agresti2007]"
    teste <- paste(sprintf("A proporção de %s foi comparada entre os dois grupos de %s %s, com hipótese %s.",
                           q$rotulo_evento, q$rotulo_linhas, teste, hipotese),
      "As frequências esperadas foram conferidas pela regra de Cochran [@cochran1954].")
    intervalos <- sprintf(paste("A diferença entre as duas proporções foi estimada com o intervalo de",
      "confiança de %s%% de Newcombe [@newcombe1998], e cada proporção, com o intervalo exato de",
      "Clopper-Pearson [@clopper1934]. A força da associação foi medida pelo V de Cramér."), ic)
    discussao <- paste("As proporções representam a população só na medida em que a amostra foi obtida",
      "de forma representativa em cada grupo.")
  }
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      introducao, "",
      sprintf("Neste estudo, examinou-se se %s.", q$pergunta)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral e como cada observação foi classificada.*", "",
      paste(teste, sprintf("As análises foram feitas no R [@rcore2025], com nível de significância de %s.", alfa)), "",
      paste(intervalos, "A figura foi construída com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete a diferença e o seu intervalo e compare-os com estudos do mesmo tema, incluindo as referências consultadas.*", "",
      discussao),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução com as proporções, a diferença e o intervalo, considerando os pressupostos. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_duas_clara_marcadores_script <- function(item) {
  q <- exportacao_duas_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else if (q$pares) "Proporções em pares" else "Duas proporções"),
    PERGUNTA_COMENTARIO = paste0(q$pergunta, "?"),
    EXPLICACAO_TESTE = if (q$pares) c(
        "# Só os pares discordantes, os que mudaram de uma medida para a outra,",
        "# informam o teste: se nada mudou, metade muda para cada lado.",
        if (identical(q$teste, "exato")) c(
          "# Aqui, o p exato, da distribuição binomial, que vale com poucos pares.") else c(
          "# Aqui, o qui-quadrado de McNemar, que pede pelo menos 25 discordantes",
          "# (resultado$pressupostos).")) else
      if (identical(q$teste, "exato")) c(
        "# Aqui, o exato de Fisher: não depende das frequências esperadas, e por",
        "# isso serve às tabelas com contagens pequenas.") else c(
        "# Aqui, o qui-quadrado, o mesmo do prop.test() sem correção. Ele pede",
        "# esperadas suficientes (regra de Cochran, em resultado$pressupostos)."),
    CHAMADA_COMPARAR = exportacao_duas_clara_chamada(item, "script"),
    TABELAS_SCRIPT = c(
      "resultado$teste               # qui-quadrado, graus de liberdade e p",
      "resultado$proporcoes          # as proporções, com o IC exato",
      sprintf("resultado$diferenca           # %s, com o IC", if (q$pares) "depois menos antes" else "primeiro grupo menos o segundo"),
      if (q$pares) "resultado$pares               # quantos pares concordaram e quantos mudaram" else
        "resultado$celulas             # esperadas e resíduo ajustado de cada célula",
      sprintf("resultado$pressupostos        # %s", if (q$pares) "a conta dos pares discordantes" else "a regra de Cochran para as esperadas")),
    SALVAR_TABELAS = c(
      "               proporcoes          = resultado$proporcoes,",
      "               diferenca           = resultado$diferenca,",
      if (q$pares) "               pares               = resultado$pares," else
        "               celulas             = resultado$celulas,",
      "               testes_pressupostos = resultado$pressupostos,"),
    FIGURA_PRINCIPAL = exportacao_duas_clara_figura(item, "script")
  )
}

exportacao_duas_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_duas_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_duas_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_duas_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_duas_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    SUBTITULO = if (q$pares) "proporções em pares (McNemar)" else "duas proporções",
    PARES_QMD = if (q$pares) "`r textos$pares` " else "",
    TBL_TESTE_CAP = sprintf("Comparação da proporção de %s.", q$rotulo_evento),
    TBL_CONTINGENCIA_CAP = if (q$pares) sprintf("Pares por resultado em %s e em %s.", q$rotulo_linhas, q$rotulo_colunas) else
      sprintf("Observações de %s em cada grupo de %s.", q$rotulo_colunas, q$rotulo_linhas)
  ))
}

exportacao_duas_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_duas_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    DETALHES = c(
      if (q$pares) c(sprintf("- primeira medida (antes): **%s**;", q$linhas),
                     sprintf("- segunda medida (depois): **%s**;", q$colunas)) else
        c(sprintf("- resposta: **%s**;", q$colunas), sprintf("- grupos: **%s**;", q$linhas)),
      if (!is.null(q$frequencia)) sprintf("- contagens: **%s** (a planilha já traz a tabela contada);", q$frequencia),
      sprintf("- categoria de interesse: **%s**;", q$evento),
      sprintf("- teste: **%s**, hipótese **%s**;", q$nome_teste, q$hipotese)),
    EXPLICACAO_README = if (q$pares) c(
        "O McNemar compara a proporção de uma categoria em duas medidas do mesmo",
        "indivíduo. Os pares que deram o mesmo nas duas não dizem nada sobre a mudança:",
        "o teste olha só os discordantes. O qui-quadrado pede pelo menos 25 deles; com",
        "menos, usa-se o exato. A escolha fica escrita em `teste =`. A diferença é a",
        "segunda medida menos a primeira, em pontos percentuais.", "",
        "Cada indivíduo entra uma vez só, com as suas duas medidas. Grupos diferentes de",
        "indivíduos pedem o teste de duas proporções.") else c(
        "O teste pergunta se a proporção de uma categoria difere entre dois grupos",
        "independentes. O p do qui-quadrado é confiável quando as frequências esperadas",
        "bastam (regra de Cochran, em `resultado$pressupostos`); quando não bastam,",
        "usa-se o exato de Fisher. A escolha fica escrita em `teste =`. A diferença é o",
        "primeiro grupo menos o segundo, em pontos percentuais.", "",
        "Cada observação entra na contagem uma vez só; duas medidas do mesmo indivíduo",
        "pedem o McNemar."),
    FIGURA_README = c(
      "Cada ponto é uma proporção, e a barra, o intervalo de confiança exato",
      if (q$pares) "(Clopper-Pearson); a linha cinza liga as duas medidas." else
        "(Clopper-Pearson); a linha tracejada e a faixa cinza mostram o conjunto.")
  ))
}

# ---- Medianas em ClaRa ------------------------------------------------------
# A rota ClaRa de comparar_medianas(), que serve a duas telas: o
# Mann-Whitney (tipo mann_whitney, dois grupos, com a hipótese alternativa)
# e o Kruskal-Wallis (tipo kruskal_wallis, três ou mais grupos, com o ajuste
# do p nas comparações de Dunn). Os parâmetros da tela viram uma lista só,
# de onde saem a chamada, os marcadores e os textos.
exportacao_medianas_clara_parametros <- function(item) {
  p <- item$parametros
  kruskal <- identical(item$tipo, "kruskal_wallis")
  resposta <- as.character(p$resposta %||% "resposta")
  grupo <- as.character(p$grupo %||% "grupo")
  alternativa_r <- if (kruskal) "two.sided" else as.character(p$alternativa %||% "two.sided")
  alternativa <- c(two.sided = "bilateral", greater = "maior", less = "menor")[[alternativa_r]]
  ajuste_p <- as.character(p$ajuste_p %||% "holm")
  list(
    kruskal = kruskal,
    resposta = resposta,
    grupo = grupo,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, grupo),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    confianca = p$nivel_confianca %||% .95,
    alternativa = alternativa,
    ajuste_p = ajuste_p,
    nome_ajuste = c(holm = "Holm", bonferroni = "Bonferroni", bh = "Benjamini-Hochberg")[[ajuste_p]],
    nome_teste = if (kruskal) "teste de Kruskal-Wallis" else
      paste0("teste de Mann-Whitney", if (alternativa != "bilateral") " unilateral")
  )
}

# A rota ClaRa das medianas vale para um projeto com uma execução só: um
# Mann-Whitney com uma das três hipóteses, ou um Kruskal-Wallis com um dos
# três ajustes do p.
exportacao_medianas_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  p <- item$parametros %||% list()
  switch(as.character(item$tipo %||% ""),
    mann_whitney = is.element(as.character(p$alternativa %||% "two.sided"),
                              c("two.sided", "greater", "less")),
    kruskal_wallis = is.element(as.character(p$ajuste_p %||% "holm"),
                                c("holm", "bonferroni", "bh")),
    FALSE)
}

# A chamada de comparar_medianas(), nas três formas (exportacao_clara_chamada()).
# No Mann-Whitney, a alternativa vai sempre escrita, mesmo bilateral: é a
# hipótese do estudo. No Kruskal-Wallis, vai o ajuste do p, mesmo Holm.
exportacao_medianas_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_medianas_clara_parametros(item)
  argumentos <- list(
    resposta        = exportacao_nome_clara(q$resposta),
    grupos          = exportacao_nome_clara(q$grupo),
    rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
    rotulo_grupos   = encodeString(q$rotulo_grupos, quote = '"'),
    confianca       = format(q$confianca, digits = 15, decimal.mark = ".")
  )
  if (q$kruskal) {
    argumentos$ajuste_p <- encodeString(q$ajuste_p, quote = '"')
  } else {
    argumentos$alternativa <- encodeString(q$alternativa, quote = '"')
  }
  exportacao_clara_chamada(
    "comparar_medianas",
    argumentos = argumentos,
    notas = c(
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "CPUE (kg)"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Petrecho"'),
      alternativa     = '"bilateral", "maior" ou "menor" (1º grupo contra o 2º)',
      ajuste_p        = 'p do Dunn: "holm", "bonferroni" ou "bh"'
    ),
    forma = forma)
}

# grafico_medianas(): Mann-Whitney e Kruskal-Wallis, com as letras do Dunn.
exportacao_medianas_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_medianas",
    list(explicacao     = f$explicacao,
         mostrar_pontos = "TRUE",
         mostrar_letras = "TRUE",
         cores          = '"ocean"',
         tamanho_texto  = "12",
         fonte          = f$fonte),
    notas_script = exportacao_clara_figura_notas, forma = forma)
}

# Os textos padrão das seções do relatório das medianas em ClaRa.
exportacao_medianas_clara_textos <- function(item) {
  q <- exportacao_medianas_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  comum_metodos <- c(
    paste("A dispersão parecida nos grupos foi avaliada pelo teste de Fligner-Killeen: com",
          "dispersões parecidas, o teste compara as medianas; com dispersões diferentes, as",
          "distribuições inteiras.",
          if (q$kruskal) "O tamanho de efeito foi descrito pelo ε² dos postos" else
            "O tamanho de efeito foi descrito pela correlação bisserial dos postos",
          "com intervalo de confiança, pelo pacote `effectsize` [@benshachar2020]. As figuras",
          "foram construídas com o `ggplot2` [@wickham2016]."), "",
    "A independência das observações depende do delineamento e deve ser justificada pela unidade amostral.")
  conclusao <- c(
    "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar o pressuposto.*", "")
  if (q$kruskal) return(list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      "O teste de Kruskal-Wallis compara três ou mais grupos pelas posições (postos) das observações, sem supor distribuição normal. Ele é útil quando a resposta é assimétrica ou tem valores extremos, situações em que a média representa mal o grupo.", "",
      sprintf("Neste estudo, comparou-se %s entre os grupos de %s.", q$rotulo_resposta, q$rotulo_grupos)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      sprintf("As análises foram feitas no R [@rcore2025]. Os grupos de %s foram comparados quanto a %s pelo teste de Kruskal-Wallis, com nível de significância de %s. Os pares de grupos foram comparados pelo teste de Dunn, com o p ajustado pelo método de %s.",
              q$rotulo_grupos, q$rotulo_resposta, alfa, q$nome_ajuste), "",
      comum_metodos),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as diferenças entre os grupos e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que ao menos um grupo difere dos demais além do esperado pelo acaso, mas não descreve, sozinha, o mecanismo. As comparações de Dunn mostram quais grupos diferem; as medianas e os quartis, de quanto."),
    conclusao = conclusao))
  hipotese <- switch(q$alternativa,
    bilateral = "A hipótese alternativa foi bilateral (os grupos diferem, em qualquer sentido).",
    maior = "A hipótese alternativa, definida no planejamento, foi unilateral: as observações do primeiro grupo tendem a valores maiores que as do segundo.",
    menor = "A hipótese alternativa, definida no planejamento, foi unilateral: as observações do primeiro grupo tendem a valores menores que as do segundo.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      "O teste de Mann-Whitney compara dois grupos pelas posições (postos) das observações, sem supor distribuição normal. Ele é útil quando a resposta é assimétrica ou tem valores extremos, situações em que a média representa mal o grupo.", "",
      sprintf("Neste estudo, comparou-se %s entre os dois grupos de %s.", q$rotulo_resposta, q$rotulo_grupos)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(sprintf("As análises foram feitas no R [@rcore2025]. Os dois grupos de %s foram comparados quanto a %s pelo %s, com nível de significância de %s; o deslocamento entre os grupos foi estimado pela mediana de Hodges-Lehmann, com intervalo de confiança de %s%%.",
                    q$rotulo_grupos, q$rotulo_resposta, q$nome_teste, alfa, ic), hipotese), "",
      comum_metodos),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete o deslocamento entre os grupos e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que os grupos diferem além do esperado pelo acaso, mas não descreve, sozinha, o mecanismo. O deslocamento diz o tamanho típico da diferença entre uma observação de cada grupo, na unidade da resposta."),
    conclusao = conclusao
  )
}

exportacao_medianas_clara_marcadores_script <- function(item) {
  q <- exportacao_medianas_clara_parametros(item)
  pergunta <- if (q$kruskal) {
    sprintf("%s difere entre os grupos de %s?", q$rotulo_resposta, q$rotulo_grupos)
  } else switch(q$alternativa,
    bilateral = sprintf("%s difere entre os dois grupos de %s?", q$rotulo_resposta, q$rotulo_grupos),
    maior = sprintf("%s tende a valores maiores no primeiro grupo de %s que no segundo?", q$rotulo_resposta, q$rotulo_grupos),
    menor = sprintf("%s tende a valores menores no primeiro grupo de %s que no segundo?", q$rotulo_resposta, q$rotulo_grupos))
  list(
    TITULO_COMENTARIO = toupper(q$nome_teste),
    PERGUNTA_COMENTARIO = pergunta,
    CHAMADA_COMPARAR = exportacao_medianas_clara_chamada(item, "script"),
    COMENTARIO_COMPARAR = c(
      sprintf("# Resumo, %s, pressuposto e letras, numa função só.", q$nome_teste),
      if (q$kruskal) c(
        "# Os pares de grupos vêm do teste de Dunn, com o p ajustado; as letras",
        "# resumem os pares. Os rótulos ficam no resultado: gráficos e textos os",
        "# usam.") else c(
        "# O deslocamento é a mediana das diferenças entre uma observação do",
        "# primeiro grupo (na ordem dos níveis) e uma do segundo. Os rótulos ficam",
        "# no resultado: gráficos e textos os usam."),
      if (q$alternativa != "bilateral") c(
        "# A hipótese é unilateral: o intervalo do deslocamento fica aberto de um",
        "# lado (+∞ ou -∞). Ela precisa ter sido decidida antes de olhar os dados.")),
    EFEITO_COMENTARIO = if (q$kruskal) "ε² dos postos" else "correlação bisserial dos postos",
    TABELAS_TESTE = if (q$kruskal) c(
      "resultado$teste               # o teste de Kruskal-Wallis: H, GL e p",
      sprintf("resultado$pares               # Dunn: cada par de grupos, com o p ajustado por %s", q$nome_ajuste)) else
      sprintf("resultado$teste               # o %s: deslocamento, IC, W e p", q$nome_teste),
    FIGURA_MEDIANAS = exportacao_medianas_clara_figura(item, "script")
  )
}

exportacao_medianas_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_medianas_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_medianas_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_medianas_clara_chamada(item, "relatorio"),
    FIGURA_MEDIANAS = exportacao_medianas_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = "Título do trabalho (preencher)",
    NOME_TESTE = q$nome_teste,
    FRASES_RESULTADOS = paste0("`r textos$amostra` `r textos$teste` `r textos$efeito`",
                               if (q$kruskal) " `r textos$comparacoes`"),
    TBL_TESTE_CAP = if (q$kruskal) "Teste de Kruskal-Wallis: estatística H, graus de liberdade (GL) e p." else paste0(
      toupper(substr(q$nome_teste, 1, 1)), substring(q$nome_teste, 2),
      ": deslocamento entre os grupos (primeiro menos o segundo, pela mediana de ",
      "Hodges-Lehmann). IC: intervalo de confiança",
      if (q$alternativa != "bilateral") ", aberto de um lado", ".")
  ))
}

exportacao_medianas_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_medianas_clara_parametros(item)
  dispersao <- c(
    "Com dispersões parecidas nos grupos (teste de Fligner-Killeen), o teste",
    "compara as medianas; com dispersões diferentes, compara as distribuições",
    "inteiras, e as frases dizem isso.")
  metodo <- if (q$kruskal) c(
    "Este roteiro usa o teste de Kruskal-Wallis. Ele ordena todas as",
    "observações, da menor para a maior, e compara as posições (postos) de",
    "cada grupo, sem supor distribuição normal. Havendo diferença, o teste de",
    sprintf("Dunn compara cada par de grupos, com o p ajustado por %s", q$nome_ajuste),
    sprintf("(`ajuste_p = \"%s\"`; as opções são `\"holm\"`, `\"bonferroni\"` e `\"bh\"`),", q$ajuste_p),
    "e as letras resumem os pares: grupos com a mesma letra não diferem.",
    dispersao,
    "Qualquer troca vai no script e no relatório.") else c(
    sprintf("Este roteiro usa o %s, com a hipótese %s.", q$nome_teste, switch(q$alternativa,
      bilateral = "bilateral (`alternativa = \"bilateral\"`): os grupos diferem, em qualquer sentido",
      maior = "unilateral (`alternativa = \"maior\"`): o primeiro grupo tende a valores maiores que o segundo",
      menor = "unilateral (`alternativa = \"menor\"`): o primeiro grupo tende a valores menores que o segundo")),
    "O teste ordena todas as observações, da menor para a maior, e compara as",
    "posições (postos) de cada grupo, sem supor distribuição normal. O",
    "deslocamento é a mediana das diferenças entre uma observação do primeiro",
    "grupo (na ordem dos níveis) e uma do segundo (estimativa de Hodges-Lehmann).",
    dispersao,
    "A hipótese unilateral (`\"maior\"` ou `\"menor\"`) só vale se foi decidida",
    "no planejamento, antes de olhar os dados; nela, o intervalo do",
    "deslocamento fica aberto de um lado (+∞ ou -∞). Qualquer troca vai no",
    "script e no relatório.")
  c(exportacao_clara_readme_comum("", nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    GRUPO = q$rotulo_grupos,
    NOME_TESTE = q$nome_teste,
    METODO_README = metodo
  ))
}


# ---- Wilcoxon pareado em ClaRa ----------------------------------------------
# A rota ClaRa do Wilcoxon pareado: comparar_medianas() com antes e depois.
# Como no teste t pareado, a variável 1 da tela é antes e a 2 é depois: a
# diferença é depois menos antes. Os parâmetros da tela (variavel_1,
# variavel_2, alternativa e nivel_confianca) viram uma lista só, de onde
# saem a chamada, os marcadores e os textos.
exportacao_wilcoxon_clara_parametros <- function(item) {
  p <- item$parametros
  alternativa_r <- as.character(p$alternativa %||% "two.sided")
  alternativa <- c(two.sided = "bilateral", greater = "maior", less = "menor")[[alternativa_r]]
  antes <- as.character(p$variavel_1 %||% "antes")
  depois <- as.character(p$variavel_2 %||% "depois")
  list(
    antes = antes,
    depois = depois,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_y, "Valor medido"),
    rotulo_y_escrito = exportacao_clara_escrito(p$rotulo_y),
    rotulo_antes = exportacao_clara_rotulo(p$rotulo_1, antes),
    rotulo_depois = exportacao_clara_rotulo(p$rotulo_2, depois),
    confianca = p$nivel_confianca %||% .95,
    alternativa = alternativa,
    nome_teste = paste0("teste de Wilcoxon pareado", if (alternativa != "bilateral") " unilateral")
  )
}

# A rota vale para um projeto com uma execução só: um Wilcoxon pareado com
# duas colunas diferentes e uma das três hipóteses.
exportacao_wilcoxon_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  if (!identical(item$tipo, "wilcoxon_pareado")) return(FALSE)
  if (!is.element(as.character(item$parametros$alternativa %||% "two.sided"),
                  c("two.sided", "greater", "less"))) return(FALSE)
  q <- exportacao_wilcoxon_clara_parametros(item)
  !identical(q$antes, q$depois)
}

# A chamada de comparar_medianas() com antes e depois, nas três formas
# (exportacao_clara_chamada()). A alternativa vai sempre escrita.
exportacao_wilcoxon_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_wilcoxon_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "comparar_medianas",
    argumentos = list(
      antes           = exportacao_nome_clara(q$antes),
      depois          = exportacao_nome_clara(q$depois),
      rotulo_resposta = texto(q$rotulo_resposta),
      rotulo_antes    = texto(q$rotulo_antes),
      rotulo_depois   = texto(q$rotulo_depois),
      confianca       = format(q$confianca, digits = 15, decimal.mark = "."),
      alternativa     = texto(q$alternativa)
    ),
    notas = c(
      antes           = "a primeira medida de cada indivíduo",
      depois          = "a segunda; a diferença é depois menos antes",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_y_escrito) ', ex.: "Peso (g)"'),
      rotulo_antes    = 'nome da 1ª medida, ex.: "Antes"',
      rotulo_depois   = 'nome da 2ª medida, ex.: "Depois"',
      alternativa     = '"bilateral", "maior" ou "menor" (depois contra antes)'
    ),
    forma = forma)
}

# grafico_medianas() no Wilcoxon pareado: os pares, sem letras.
exportacao_wilcoxon_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  f <- exportacao_clara_figura_forma(forma)
  exportacao_clara_figura("grafico_medianas",
    list(explicacao     = f$explicacao,
         mostrar_pontos = "TRUE",
         cores          = '"ocean"',
         tamanho_texto  = "12",
         fonte          = f$fonte),
    notas_script = c(exportacao_clara_figura_notas,
      mostrar_pontos = "FALSE tira os pontos e as linhas dos pares"),
    forma = forma)
}

# A hipótese em palavras, para o roteiro e o README.
exportacao_wilcoxon_clara_hipotese <- function(q) {
  switch(q$alternativa,
    bilateral = sprintf("os valores mudam entre %s e %s?", q$rotulo_antes, q$rotulo_depois),
    maior = sprintf("os valores em %s tendem a ser maiores que em %s?", q$rotulo_depois, q$rotulo_antes),
    menor = sprintf("os valores em %s tendem a ser menores que em %s?", q$rotulo_depois, q$rotulo_antes))
}

# Os textos padrão das seções do relatório.
exportacao_wilcoxon_clara_textos <- function(item) {
  q <- exportacao_wilcoxon_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  hipotese <- if (q$alternativa == "bilateral") "A hipótese alternativa foi bilateral." else
    sprintf("A hipótese alternativa, definida no planejamento, foi unilateral: os valores em %s tendem a ser %ses que em %s.",
            q$rotulo_depois, q$alternativa, q$rotulo_antes)
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste(
        "Duas medidas da mesma unidade (o mesmo peixe, o mesmo tanque) permitem estudar a",
        "mudança entre elas. O teste de Wilcoxon pareado ordena as diferenças de cada par",
        "pelo tamanho e confere se elas tendem a um lado do zero, sem supor distribuição",
        "normal. Ele é útil quando as diferenças são assimétricas ou têm valores extremos."), "",
      sprintf("Neste estudo, compararam-se as medidas %sem %s e em %s.",
              if (q$rotulo_y_escrito) paste0("de ", q$rotulo_resposta, " ") else "",
              q$rotulo_antes, q$rotulo_depois)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção.*", "",
      paste(sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. A diferença de cada par foi calculada",
        "como %s menos %s, e as diferenças foram comparadas com zero pelo %s, com nível de",
        "significância de %s; os pares com as duas medidas iguais ficaram fora dos postos.",
        "O deslocamento entre as medidas foi estimado pela mediana de Hodges-Lehmann das",
        "diferenças, com intervalo de confiança de %s%%."),
        q$rotulo_depois, q$rotulo_antes, q$nome_teste, alfa, ic), hipotese), "",
      paste("A simetria das diferenças, pressuposto do teste, foi avaliada pelo coeficiente de",
            "assimetria: com diferenças simétricas, o teste compara a mediana das diferenças",
            "com zero; com assimetria forte, a distribuição das diferenças inteira. O tamanho",
            "de efeito foi descrito pela correlação bisserial dos postos, com intervalo de",
            "confiança, pelo pacote `effectsize` [@benshachar2020]. As figuras foram",
            "construídas com o `ggplot2` [@wickham2016]."), "",
      "A correspondência das duas medidas de cada unidade e a independência entre as unidades dependem do delineamento e devem ser justificadas."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete o deslocamento entre as medidas e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que a mudança entre as duas medidas vai além do esperado pelo acaso, mas não identifica, sozinha, a sua causa: sem um grupo de controle, o tempo e outros fatores também mudam entre uma medida e a outra. O deslocamento diz o tamanho típico da mudança, na unidade da medida."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar o pressuposto.*", "")
  )
}

exportacao_wilcoxon_clara_marcadores_script <- function(item) {
  q <- exportacao_wilcoxon_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(q$nome_teste),
    PERGUNTA_COMENTARIO = exportacao_wilcoxon_clara_hipotese(q),
    CHAMADA_COMPARAR = exportacao_wilcoxon_clara_chamada(item, "script"),
    COMENTARIO_COMPARAR = c(
      sprintf("# Resumo, %s e pressuposto, numa função só.", q$nome_teste),
      "# A diferença de cada par é depois menos antes; o teste ordena as",
      "# diferenças pelo tamanho e confere se tendem a um lado do zero. Os pares",
      "# com as duas medidas iguais ficam fora dos postos. Os rótulos ficam no",
      "# resultado: gráficos e textos os usam.",
      if (q$alternativa != "bilateral") c(
        "# A hipótese é unilateral: o intervalo do deslocamento fica aberto de um",
        "# lado (+∞ ou -∞). Ela precisa ter sido decidida antes de olhar os dados.")),
    NOME_TESTE = q$nome_teste,
    FIGURA_MEDIANAS = exportacao_wilcoxon_clara_figura(item, "script")
  )
}

exportacao_wilcoxon_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_wilcoxon_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_wilcoxon_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_wilcoxon_clara_chamada(item, "relatorio"),
    FIGURA_MEDIANAS = exportacao_wilcoxon_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = "Título do trabalho (preencher)",
    NOME_TESTE = q$nome_teste,
    FRASES_RESULTADOS = "`r textos$amostra` `r textos$teste` `r textos$efeito`",
    TBL_TESTE_CAP = paste0(
      toupper(substr(q$nome_teste, 1, 1)), substring(q$nome_teste, 2),
      ": deslocamento entre as medidas (depois menos antes, pela mediana de ",
      "Hodges-Lehmann das diferenças). IC: intervalo de confiança",
      if (q$alternativa != "bilateral") ", aberto de um lado", ".")
  ))
}

exportacao_wilcoxon_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_wilcoxon_clara_parametros(item)
  c(exportacao_clara_readme_comum("", nome_projeto, import_info, q$confianca), list(
    ROTULO_ANTES = q$rotulo_antes,
    ROTULO_DEPOIS = q$rotulo_depois,
    NOME_TESTE = q$nome_teste,
    METODO_README = c(
      sprintf("Este roteiro usa o %s, com a hipótese %s (`alternativa = \"%s\"`): %s",
              q$nome_teste,
              if (q$alternativa == "bilateral") "bilateral" else "unilateral",
              q$alternativa, sub("\\?$", ".", exportacao_wilcoxon_clara_hipotese(q))),
      "A diferença de cada par é a segunda medida menos a primeira (`depois`",
      "menos `antes`). O teste ordena as diferenças pelo tamanho, sem o sinal, e",
      "confere se elas tendem a um lado do zero, sem supor distribuição normal; os",
      "pares com as duas medidas iguais ficam fora dos postos. O deslocamento é a",
      "estimativa de Hodges-Lehmann das diferenças. O pressuposto é a simetria das",
      "diferenças, medida pelo coeficiente de assimetria: acima de 1 (sem o sinal),",
      "o teste compara a distribuição das diferenças, não só a mediana, e as frases",
      "dizem isso. A hipótese unilateral (`\"maior\"` ou `\"menor\"`) só vale se foi",
      "decidida no planejamento, antes de olhar os dados; nela, o intervalo do",
      "deslocamento fica aberto de um lado (+∞ ou -∞). Qualquer troca vai no",
      "script e no relatório.")
  ))
}


# ---- Medidas repetidas e Friedman em ClaRa ------------------------------------
# A rota ClaRa das duas análises em que o mesmo indivíduo é medido em três ou
# mais condições: a ANOVA de medidas repetidas (tipo anova_medidas_repetidas,
# comparar_medias()) e o Friedman (tipo friedman, comparar_medianas()), as duas
# com individuo =. A tela é a mesma (modules/mod_repetidas.R). Os nomes dos
# parâmetros são os que os registros antigos já usavam: sujeito e momento na
# ANOVA, bloco e condicao no Friedman.
exportacao_repetidas_clara_parametros <- function(item) {
  p <- item$parametros
  friedman <- identical(item$tipo, "friedman")
  resposta <- as.character(p$resposta %||% "resposta")
  grupo <- as.character((if (friedman) p$condicao else p$momento) %||% "condicao")
  individuo <- as.character((if (friedman) p$bloco else p$sujeito) %||% "individuo")
  ajuste_p <- as.character(p$ajuste_p %||% "holm")
  # Sem a escolha registrada, a correção entra: ela vale com ou sem
  # esfericidade.
  esfericidade <- isTRUE(p$esfericidade_usada)
  list(
    friedman = friedman,
    resposta = resposta,
    grupo = grupo,
    individuo = individuo,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, grupo),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    confianca = p$nivel_confianca %||% .95,
    esfericidade = esfericidade,
    automatica = identical(as.character(p$correcao %||% "auto"), "auto") && !is.null(p$esfericidade_usada),
    ajuste_p = ajuste_p,
    nome_ajuste = c(holm = "Holm", bonferroni = "Bonferroni", bh = "Benjamini-Hochberg")[ajuste_p],
    nome_teste = if (friedman) "teste de Friedman" else "ANOVA de medidas repetidas"
  )
}

# A rota vale para um projeto com uma execução só, com três colunas diferentes.
exportacao_repetidas_clara_aceita <- function(manifesto, tipo) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !identical(item$tipo, tipo)) return(FALSE)
  q <- exportacao_repetidas_clara_parametros(item)
  !anyDuplicated(c(q$resposta, q$grupo, q$individuo)) && !is.na(q$nome_ajuste)
}

# A chamada, nas três formas (exportacao_clara_chamada()). Nas medidas
# repetidas, esfericidade vai sempre escrita; no Friedman, o ajuste do p.
exportacao_repetidas_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_repetidas_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  argumentos <- c(
    list(resposta        = exportacao_nome_clara(q$resposta),
         grupos          = exportacao_nome_clara(q$grupo),
         individuo       = exportacao_nome_clara(q$individuo),
         rotulo_resposta = texto(q$rotulo_resposta),
         rotulo_grupos   = texto(q$rotulo_grupos),
         confianca       = format(q$confianca, digits = 15, decimal.mark = ".")),
    if (q$friedman) list(ajuste_p = texto(q$ajuste_p)) else
      list(esfericidade = if (q$esfericidade) "TRUE" else "FALSE"))
  exportacao_clara_chamada(
    if (q$friedman) "comparar_medianas" else "comparar_medias",
    argumentos = argumentos,
    notas = c(
      individuo       = if (q$friedman) "quem (ou qual bloco) foi medido em todas as condições" else
        "quem foi medido em todas as condições",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso (g)"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Dia"'),
      esfericidade    = "FALSE corrige por Greenhouse-Geisser; TRUE não corrige",
      ajuste_p        = 'p dos pares: "holm", "bonferroni" ou "bh"'
    ),
    forma = forma)
}

# A figura principal: grafico_medias() ou grafico_medianas(), com as medidas de
# cada indivíduo ligadas por uma linha.
exportacao_repetidas_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  # Com as linhas dos indivíduos, o rótulo em pé fica ao lado da barra.
  if (!identical(item$tipo, "friedman"))
    return(sub("em pé, dentro da barra", "em pé, ao lado da barra",
               exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, forma), fixed = TRUE))
  exportacao_medianas_clara_figura(item, forma)
}

# A pergunta em palavras.
exportacao_repetidas_clara_pergunta <- function(q) {
  sprintf("%s muda entre as condições de %s, no mesmo indivíduo?", q$rotulo_resposta, q$rotulo_grupos)
}

# Os textos padrão das seções do relatório.
exportacao_repetidas_clara_textos <- function(item) {
  q <- exportacao_repetidas_clara_parametros(item)
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  completos <- paste("Cada indivíduo foi comparado com ele mesmo; por isso, entraram na análise só",
                     "os que tinham todas as medidas.")
  introducao <- function(texto) c(
    "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
    texto, "",
    sprintf("Neste estudo, comparou-se %s entre as condições de %s, medidas nos mesmos indivíduos.",
            q$rotulo_resposta, q$rotulo_grupos))
  metodos <- function(...) c(
    "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida, a ordem em que as medidas foram feitas e os critérios de seleção.*", "",
    ..., "",
    "A independência entre os indivíduos e a ordem das medidas dependem do delineamento e devem ser justificadas. Se todos passaram pelas condições na mesma ordem, o efeito da condição se confunde com o do tempo.")
  conclusao <- c(
    "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os pressupostos.*", "")
  if (q$friedman) return(list(
    introducao = introducao(paste(
      "O teste de Friedman compara três ou mais condições medidas nos mesmos indivíduos (ou",
      "blocos). Ele ordena as condições dentro de cada indivíduo e pergunta se alguma tende a",
      "ficar sempre na frente, sem supor distribuição normal. Serve a notas, escalas e medidas",
      "com valores extremos.")),
    metodos = metodos(
      paste(sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. As condições de %s foram comparadas quanto",
        "a %s pelo teste de Friedman [@friedman1937], com nível de significância de %s."),
        q$rotulo_grupos, q$rotulo_resposta, alfa), completos), "",
      paste(sprintf(paste(
        "Os pares de condições foram comparados pela diferença entre os postos médios (teste de",
        "Dunn para medidas repetidas), com o p ajustado pelo método de %s."), q$nome_ajuste),
        "O tamanho de efeito foi descrito pelo W de Kendall, que mede o quanto os indivíduos",
        "concordam na ordem das condições, com intervalo de confiança, pelo pacote `effectsize`",
        "[@benshachar2020]. As figuras foram construídas com o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as diferenças entre as condições e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que ao menos uma condição tende a ficar à frente ou atrás das outras no mesmo indivíduo. O W de Kendall diz se essa ordem é partilhada por muitos ou por poucos indivíduos; as medianas e os quartis, o tamanho da diferença na escala da resposta."),
    conclusao = conclusao))
  list(
    introducao = introducao(paste(
      "Medir o mesmo indivíduo em várias condições ou ocasiões tira da comparação a diferença",
      "que já existe de um indivíduo para outro. A ANOVA de medidas repetidas usa esse",
      "delineamento e leva em conta que as medidas do mesmo indivíduo se parecem entre si.")),
    metodos = metodos(
      paste(sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. As condições de %s foram comparadas quanto",
        "a %s pela ANOVA de medidas repetidas, com nível de significância de %s."),
        q$rotulo_grupos, q$rotulo_resposta, alfa), completos,
        "A esfericidade foi avaliada pelo teste de Mauchly [@mauchly1940].",
        if (q$esfericidade) "Os graus de liberdade foram usados sem correção." else
          "Os graus de liberdade foram corrigidos pelo épsilon de Greenhouse-Geisser [@greenhouse1959]."), "",
      paste("Os pares de condições foram comparados pelo teste t pareado, com o p e os intervalos",
            "ajustados por Bonferroni: cada par usa as suas próprias diferenças e não depende da",
            "esfericidade. As letras, obtidas com o pacote `multcompView` [@graves2026], resumem os",
            "pares. A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk, lido junto com",
            "os gráficos de resíduos, que acompanham o roteiro de análise [@kozak2018]. O tamanho de",
            "efeito foi descrito pelo η² parcial e pelo η² generalizado, com intervalos de confiança,",
            "pelo pacote `effectsize` [@benshachar2020]. As figuras foram construídas com o `ggplot2`",
            "[@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as diferenças entre as condições e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que a média muda entre as condições além do esperado pelo acaso, mas não identifica, sozinha, a causa: o tempo, o aprendizado e o cansaço também mudam entre uma medida e outra. O η² generalizado se compara com o de estudos que mediram indivíduos diferentes em cada condição; o parcial, não."),
    conclusao = conclusao)
}

exportacao_repetidas_clara_marcadores_script <- function(item) {
  q <- exportacao_repetidas_clara_parametros(item)
  comum <- c(
    "# Quem não tem todas as medidas sai inteiro: veja resultado$incompletos.",
    "# Os rótulos ficam no resultado: gráficos e textos os usam.")
  list(
    TITULO_COMENTARIO = toupper(q$nome_teste),
    PERGUNTA_COMENTARIO = exportacao_repetidas_clara_pergunta(q),
    CHAMADA_COMPARAR = exportacao_repetidas_clara_chamada(item, "script"),
    COMENTARIO_COMPARAR = if (q$friedman) c(
      "# Resumo, teste de Friedman, pares e letras, numa função só. O teste",
      "# ordena as condições dentro de cada indivíduo e compara os postos",
      "# médios; os pares comparam esses mesmos postos.", comum) else c(
      "# Resumo, ANOVA de medidas repetidas, pressupostos (Shapiro-Wilk e",
      "# Mauchly), pares e letras, numa função só.", comum,
      if (q$automatica) c(
        "# A escolha automática da Trilha seguiu o teste de Mauchly:",
        if (q$esfericidade) "# ele não rejeitou a esfericidade, e os graus de liberdade ficam sem correção." else
          "# a esfericidade não se sustentou, e os graus de liberdade são corrigidos.",
        "# A escolha fica escrita em esfericidade; para mudá-la, troque ali.")),
    NOME_AJUSTE = unname(q$nome_ajuste),
    FIGURA_PRINCIPAL = exportacao_repetidas_clara_figura(item, "script")
  )
}

exportacao_repetidas_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_repetidas_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_repetidas_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_repetidas_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_repetidas_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (exportacao_clara_escrito(item$parametros$titulo_grafico))
      trimws(item$parametros$titulo_grafico) else "Título do trabalho (preencher)"
  ))
}

exportacao_repetidas_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_repetidas_clara_parametros(item)
  metodo <- if (q$friedman) c(
    "Este roteiro usa o teste de Friedman. Em cada indivíduo (ou bloco), a menor",
    "medida leva o posto 1, a seguinte o 2, e assim por diante; o teste compara os",
    "postos médios das condições, sem supor distribuição normal. Os pares comparam",
    "esses mesmos postos médios (teste de Dunn para medidas repetidas), com o p",
    sprintf("ajustado por %s (`ajuste_p = \"%s\"`; as opções são `\"holm\"`, `\"bonferroni\"`", q$nome_ajuste, q$ajuste_p),
    "e `\"bh\"`). A letra vai no posto médio, porque duas medianas podem ser iguais",
    "mesmo quando os postos diferem. O tamanho de efeito é o W de Kendall, de 0 a 1:",
    "o quanto os indivíduos concordam na ordem das condições.") else c(
    "Este roteiro usa a ANOVA de medidas repetidas. A conta do F é a de um",
    "delineamento em blocos, com o indivíduo no lugar do bloco; a diferença está nas",
    "medidas, que saem da mesma unidade. Por isso ela pede a esfericidade: as",
    "diferenças entre duas condições devem variar o mesmo tanto, seja qual for o par.",
    if (q$esfericidade) c(
      "Aqui, `esfericidade = TRUE`: os graus de liberdade ficam sem correção. Se o",
      "teste de Mauchly rejeitar a esfericidade, o roteiro e o relatório avisam;",
      "nesse caso, troque para `esfericidade = FALSE` no script e no relatório.") else c(
      "Aqui, `esfericidade = FALSE`: os graus de liberdade são corrigidos pelo épsilon",
      "de Greenhouse-Geisser, e o p vale com ou sem esfericidade."),
    "Os pares são comparados pelo teste t pareado com ajuste de Bonferroni, em que",
    "cada par usa as suas próprias diferenças. O tamanho de efeito é o η² parcial e o",
    "η² generalizado; só o generalizado se compara com estudos que mediram",
    "indivíduos diferentes em cada condição.")
  c(exportacao_clara_readme_comum(item$parametros$titulo_grafico, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    GRUPO = q$rotulo_grupos,
    INDIVIDUO = q$individuo,
    METODO_README = c(metodo, "",
      "Quem não tem todas as medidas sai inteiro da análise, porque cada indivíduo é",
      "comparado com ele mesmo; `resultado$incompletos` diz quem saiu. Se todos",
      "passaram pelas condições na mesma ordem, o efeito da condição se confunde com",
      "o do tempo.")
  ))
}


# ---- Subamostras em ClaRa -----------------------------------------------------
# A rota ClaRa da ANOVA com subamostras (tipo anova_mista_subamostras):
# comparar_medias() com unidade =. A tela é modules/mod_anova_mista.R. Os
# parâmetros resposta, fator e unidade são os que os registros antigos já
# usavam; a coluna subamostra deles não é mais precisa.
exportacao_subamostras_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% "resposta")
  grupo <- as.character(p$fator %||% "grupo")
  unidade <- as.character(p$unidade %||% "unidade")
  list(
    resposta = resposta,
    grupo = grupo,
    unidade = unidade,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, grupo),
    rotulo_unidade = exportacao_clara_rotulo(p$rotulo_unidade, unidade),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    rotulo_unidade_escrito = exportacao_clara_escrito(p$rotulo_unidade),
    confianca = p$nivel_confianca %||% .95
  )
}

# A rota vale para um projeto com uma execução só, com três colunas diferentes.
exportacao_subamostras_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !identical(item$tipo, "anova_mista_subamostras")) return(FALSE)
  q <- exportacao_subamostras_clara_parametros(item)
  !anyDuplicated(c(q$resposta, q$grupo, q$unidade))
}

# A chamada, nas três formas (exportacao_clara_chamada()).
exportacao_subamostras_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_subamostras_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  exportacao_clara_chamada(
    "comparar_medias",
    argumentos = list(
      resposta        = exportacao_nome_clara(q$resposta),
      grupos          = exportacao_nome_clara(q$grupo),
      unidade         = exportacao_nome_clara(q$unidade),
      rotulo_resposta = texto(q$rotulo_resposta),
      rotulo_grupos   = texto(q$rotulo_grupos),
      rotulo_unidade  = texto(q$rotulo_unidade),
      confianca       = format(q$confianca, digits = 15, decimal.mark = ".")),
    notas = c(
      unidade         = "a réplica: de que unidade é cada subamostra",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso (g)"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Ração"'),
      rotulo_unidade  = paste0("no texto e na figura", if (!q$rotulo_unidade_escrito) ', ex.: "Tanque"')
    ),
    forma = forma)
}

# A figura principal: grafico_medias(), com as subamostras de cada unidade numa
# coluna de pontos e a média da unidade por cima. O rótulo em pé fica ao lado
# da barra, fora dos pontos.
exportacao_subamostras_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  forma <- match.arg(forma)
  sub("em pé, dentro da barra", "em pé, ao lado da barra",
      exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, forma), fixed = TRUE)
}

# Os textos padrão das seções do relatório.
exportacao_subamostras_clara_textos <- function(item) {
  q <- exportacao_subamostras_clara_parametros(item)
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Medir vários peixes no mesmo tanque, ou várias amostras no mesmo rio, descreve melhor",
            "aquela unidade, mas não aumenta o número de unidades. Quando o tratamento é dado ao",
            "tanque, a réplica é o tanque; contar cada peixe como réplica é a pseudorreplicação",
            "[@hurlbert1984]."), "",
      sprintf("Neste estudo, comparou-se %s entre os grupos de %s, com %s como unidade independente.",
              q$rotulo_resposta, q$rotulo_grupos, q$rotulo_unidade)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, como as unidades foram escolhidas ou sorteadas, como as subamostras foram tomadas dentro de cada uma, as unidades de medida e os critérios de seleção.*", "",
      paste(sprintf(paste(
        "As análises foram feitas no R [@rcore2025]. Cada unidade (%s) entrou na análise com a média",
        "das suas subamostras, e as médias por unidade foram comparadas entre os grupos de %s pela",
        "ANOVA de um fator, com nível de significância de %s [@murtaugh2007]."),
        q$rotulo_unidade, q$rotulo_grupos, alfa),
        "A conclusão foi conferida por um modelo linear misto ajustado a todas as subamostras, com",
        "a unidade como efeito aleatório, pelo pacote `nlme` [@pinheiro2000]. A correlação",
        "intraclasse, estimada pelas variâncias desse modelo, descreve quanto da variação dentro dos",
        "grupos está entre as unidades."), "",
      paste("Os pares de grupos foram comparados pelo teste de Tukey, também com as médias por unidade.",
            "As letras, obtidas com o pacote `multcompView` [@graves2026], resumem os pares. A",
            "normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk e a homogeneidade das",
            "variâncias, pelo teste de Levene, lidos junto com os gráficos de resíduos, que",
            "acompanham o roteiro de análise [@kozak2018]. O tamanho de efeito foi descrito pelo η² e",
            "pelo ω², com intervalos de confiança, pelo pacote `effectsize` [@benshachar2020]. As",
            "figuras foram construídas com o `ggplot2` [@wickham2016]."), "",
      "A independência entre as unidades depende do delineamento e deve ser justificada."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: interprete as diferenças entre os grupos e o tamanho do efeito no contexto do estudo, com as referências consultadas.*", "",
      "Uma diferença estatisticamente significativa indica que as médias das unidades mudam entre os grupos além do esperado pelo acaso, mas não identifica, sozinha, a causa. A correlação intraclasse ajuda a planejar o próximo estudo: quando ela é alta, mais subamostras por unidade acrescentam pouco, e o esforço rende mais em novas unidades."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os pressupostos.*", "")
  )
}

exportacao_subamostras_clara_marcadores_script <- function(item) {
  q <- exportacao_subamostras_clara_parametros(item)
  list(
    PERGUNTA_COMENTARIO = strwrap(sprintf("%s difere entre os grupos de %s, com %s como réplica?",
                                          q$rotulo_resposta, q$rotulo_grupos, q$rotulo_unidade),
                                  width = 200),
    CHAMADA_COMPARAR = exportacao_subamostras_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_subamostras_clara_figura(item, "script")
  )
}

exportacao_subamostras_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  c(exportacao_clara_secoes(manifesto, exportacao_subamostras_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_subamostras_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_subamostras_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (exportacao_clara_escrito(item$parametros$titulo_grafico))
      trimws(item$parametros$titulo_grafico) else "Título do trabalho (preencher)"
  ))
}

exportacao_subamostras_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_subamostras_clara_parametros(item)
  c(exportacao_clara_readme_comum(item$parametros$titulo_grafico, nome_projeto, import_info, q$confianca),
    list(RESPOSTA = q$rotulo_resposta, GRUPO = q$rotulo_grupos, UNIDADE = q$unidade))
}


# ---- Experimentos em ClaRa: DBC e DQL --------------------------------------
# A rota ClaRa da tela "ANOVA fatorial, DBC e DQL" (tipo anova_dois_fatores)
# quando o delineamento tem um fator só de tratamentos e controle local:
# blocos casualizados (dbc) ou quadrado latino (dql). A ClaRa faz os dois
# com comparar_medias(), com os argumentos blocos = ou linhas = e colunas =
# (ClaRa 0.17.0). O projeto sai com a mesma árvore da ANOVA de um fator: um
# só relatorio.qmd, o R/analise.R em ClaRa com o carimbo, e a planilha em
# dados/. O fatorial e o fatorial em blocos têm a sua rota, logo abaixo.
exportacao_experimento_clara_parametros <- function(item) {
  p <- item$parametros
  delineamento <- as.character(p$delineamento %||% "fatorial")
  resposta <- as.character(p$resposta %||% "resposta")
  tratamento <- as.character(p$fator_a %||% "tratamento")
  # Registros de 0.3.12 guardavam o bloco do DBC em fator_b.
  bloco <- if (identical(delineamento, "dbc")) as.character(p$bloco %||% p$fator_b %||% "bloco")
  dql <- identical(delineamento, "dql")
  list(
    delineamento = delineamento,
    dql = dql,
    resposta = resposta,
    tratamento = tratamento,
    bloco = bloco,
    linha = if (dql) as.character(p$linha %||% "linha"),
    coluna = if (dql) as.character(p$coluna %||% "coluna"),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_y, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_x, tratamento),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_y),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_x),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95,
    nome = if (dql) "quadrado latino (DQL)" else "blocos casualizados (DBC)",
    nome_titulo = if (dql) "Delineamento em quadrado latino" else "Delineamento em blocos casualizados",
    os_controles = if (dql) "as linhas e as colunas" else "os blocos",
    controle_texto = if (dql) sprintf("linhas (%s) e colunas (%s)", p$linha %||% "linha", p$coluna %||% "coluna") else
      sprintf("blocos (%s)", bloco)
  )
}

# Uma execução só, incluída no Word, de um DBC ou de um DQL.
exportacao_experimento_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  identical(as.character(item$tipo %||% ""), "anova_dois_fatores") &&
    is.element(as.character(item$parametros$delineamento %||% "fatorial"), c("dbc", "dql"))
}

# A chamada de comparar_medias() com o controle local, nas três formas
# (exportacao_clara_chamada()). O controle vem logo depois dos tratamentos:
# é o que faz do modelo um DBC ou um DQL.
exportacao_experimento_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_experimento_clara_parametros(item)
  controle <- if (q$dql) list(linhas  = exportacao_nome_clara(q$linha),
                              colunas = exportacao_nome_clara(q$coluna)) else
    list(blocos = exportacao_nome_clara(q$bloco))
  argumentos <- c(
    list(resposta = exportacao_nome_clara(q$resposta),
         grupos   = exportacao_nome_clara(q$tratamento)),
    controle,
    list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
         rotulo_grupos   = encodeString(q$rotulo_grupos, quote = '"'),
         confianca       = format(q$confianca, digits = 15, decimal.mark = "."))
  )
  exportacao_clara_chamada(
    "comparar_medias",
    argumentos = argumentos,
    notas = c(
      grupos          = "os tratamentos comparados",
      blocos          = "DBC: o controle local",
      linhas          = "DQL: as linhas do quadrado",
      colunas         = "DQL: as colunas do quadrado",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Ganho de peso (g)"'),
      rotulo_grupos   = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Ração"')
    ),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_experimento_clara_textos <- function(item) {
  q <- exportacao_experimento_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  desenho <- if (q$dql) paste(
    "No quadrado latino, cada tratamento aparece uma vez em cada linha e uma vez em cada",
    "coluna, e as duas fontes de variação conhecidas (as linhas e as colunas) saem do resíduo.") else paste(
    "Nos blocos casualizados, cada bloco reúne parcelas parecidas entre si e recebe todos os",
    "tratamentos, sorteados dentro dele; a variação entre os blocos sai do resíduo.")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Em experimentos de aquicultura e de pesca, as unidades experimentais raramente são",
            "iguais: tanques em posições diferentes, lotes de animais ou dias de coleta trazem",
            "variação que não interessa à pergunta. O controle local agrupa essa variação para",
            "que ela não esconda o efeito dos tratamentos.", desenho), "",
      sprintf("Neste estudo, comparou-se %s entre os tratamentos de %s, em delineamento em %s.",
              q$rotulo_resposta, q$rotulo_grupos, q$nome)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade experimental, as unidades de medida e como os tratamentos foram sorteados.*", "",
      paste(sprintf(paste(
        "O experimento seguiu o delineamento em %s, com os tratamentos de %s e o controle local",
        "dado por %s. %s foi analisado por análise de variância, com %s no modelo antes dos",
        "tratamentos e sem interação entre eles, com as funções de base do R [@rcore2025]. Os",
        "intervalos de confiança foram de %s%%, e adotou-se nível de significância de %s [@zar2010]."),
        q$nome, q$rotulo_grupos, q$controle_texto, q$rotulo_resposta, q$os_controles, ic, alfa)), "",
      paste(
        "A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk; a homogeneidade das",
        "variâncias entre os tratamentos, pelo teste de Levene sobre os resíduos, do pacote `car`",
        "[@fox2019]; e a aditividade do modelo, pelo teste de não aditividade de Tukey, com 1 grau",
        "de liberdade [@tukey1949]. Os testes formais foram lidos junto com os gráficos de resíduos,",
        "que acompanham o roteiro de análise [@kozak2018]. As médias dos tratamentos foram",
        "comparadas par a par pelo teste de Tukey, e as letras, obtidas com o pacote `multcompView`",
        "[@graves2026], resumem os p-valores ajustados. A precisão do experimento foi descrita pelo",
        "coeficiente de variação (CV), e o tamanho de efeito, por η² e ω² parciais, com intervalos",
        "de confiança, pelo pacote `effectsize` [@benshachar2020]. As figuras foram construídas com",
        "o `ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: comente quais tratamentos se separam, o tamanho das diferenças e a precisão do experimento (o CV) à luz do fenômeno investigado. Compare com estudos do mesmo organismo e inclua as referências consultadas.*", "",
      paste("O p-valor expressa a compatibilidade dos dados com a hipótese nula; o tamanho de efeito",
            "descreve a magnitude da diferença entre os tratamentos, já descontada a variação entre",
            paste0(q$os_controles, "."),
            "Como os tratamentos foram sorteados entre as unidades experimentais, as diferenças",
            "podem ser atribuídas a eles, dentro dos limites do delineamento.")),
    conclusao = c(
      "*Sugestão de redação: responda ao objetivo em poucas frases, considerando a magnitude das diferenças, a incerteza e os limites do delineamento. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_experimento_clara_marcadores_script <- function(item) {
  q <- exportacao_experimento_clara_parametros(item)
  colunas_controle <- if (q$dql) c(q$linha, q$coluna) else q$bloco
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else paste("ANOVA em", q$nome)),
    PERGUNTA_COMENTARIO = sprintf("a média de %s difere entre os tratamentos de %s?",
                                  q$rotulo_resposta, q$rotulo_grupos),
    COMENTARIO_CONTROLE_BASE = if (q$dql) "Linhas e colunas podem ser número ou texto: viram fator na ClaRa." else
      "O bloco pode ser número ou texto: vira fator na ClaRa.",
    COMENTARIO_COMPARAR = c(
      strwrap(sprintf(paste("Delineamento em %s: %s entram no modelo antes dos tratamentos",
                            "e tiram do resíduo a variação que não interessa à pergunta."),
                      q$nome, q$os_controles), width = 74, prefix = "# "),
      "# Resumo, ANOVA, pressupostos (Shapiro-Wilk, Levene e aditividade de",
      "# Tukey), Tukey, letras e CV, numa função só. Os rótulos ficam no",
      "# resultado: gráficos e textos os usam."),
    CHAMADA_COMPARAR = exportacao_experimento_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "script"),
    COMENTARIO_EFEITO = "# Tamanho de efeito: η² e ω² parciais dos tratamentos, com intervalo.",
    FONTES_COMENTARIO = if (q$dql) "com linhas e colunas antes dos tratamentos" else
      "com os blocos antes dos tratamentos"
  )
}

exportacao_experimento_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_experimento_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_experimento_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_experimento_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(q$titulo, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    NOME_DELINEAMENTO_TITULO = q$nome_titulo,
    OS_CONTROLES = q$os_controles,
    TBL_ANOVA_CAP = paste0(
      "Análise de variância do delineamento em ", q$nome, ". GL: graus de liberdade; ",
      "SQ: soma de quadrados; QM: quadrado médio.")
  ))
}

exportacao_experimento_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_experimento_clara_parametros(item)
  metodo <- c(
    sprintf("Este roteiro usa a ANOVA do delineamento em %s, com %s no modelo", q$nome, q$os_controles),
    "antes dos tratamentos e sem interação entre eles. A ClaRa faz sempre a ANOVA",
    "clássica com Tukey: a ANOVA de Welch não tem versão com controle local. Os",
    "pressupostos trazem, além do Shapiro-Wilk dos resíduos e do Levene (sobre os",
    "resíduos, porque a resposta ainda carrega a variação do controle local), o",
    "teste de não aditividade de Tukey: um p pequeno diz que o efeito dos",
    "tratamentos pode mudar entre os níveis do controle local. O coeficiente de",
    "variação (`resultado$cv`) mede a precisão do experimento.",
    "",
    "Com dados completos (todas as parcelas medidas), as médias dos tratamentos",
    "são as médias simples. Se faltar parcela, a ANOVA ainda desconta",
    "o controle local, mas o Tukey fica aproximado; registre a perda no relatório.")
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    NOME_DELINEAMENTO = q$nome,
    OS_CONTROLES = q$os_controles,
    RESPOSTA = q$rotulo_resposta,
    FATOR = q$rotulo_grupos,
    CONTROLE_README = if (q$dql) sprintf("controle local: linhas **%s** e colunas **%s**", q$linha, q$coluna) else
      sprintf("controle local: blocos **%s**", q$bloco),
    METODO_README = metodo
  ))
}


# ---- Fatorial em ClaRa: fatorial e fatorial em blocos ---------------------
# A rota ClaRa do fatorial (delineamento "fatorial" ou "fatorial_dbc" da
# tela "ANOVA fatorial, DBC e DQL"): comparar_fatores() da ClaRa 0.18.0, com
# blocos = no fatorial em blocos. O projeto tem a árvore da ANOVA de um
# fator; a figura principal é grafico_interacao(), e a tabela de médias
# muda com a interação (dupla entrada no desdobramento; médias de cada fator
# sem ela).
exportacao_fatorial_clara_parametros <- function(item) {
  p <- item$parametros
  delineamento <- as.character(p$delineamento %||% "fatorial")
  com_blocos <- identical(delineamento, "fatorial_dbc")
  resposta <- as.character(p$resposta %||% "resposta")
  fator_a <- as.character(p$fator_a %||% "fator_a")
  fator_b <- as.character(p$fator_b %||% "fator_b")
  list(
    delineamento = delineamento,
    com_blocos = com_blocos,
    resposta = resposta,
    fator_a = fator_a,
    fator_b = fator_b,
    bloco = if (com_blocos) as.character(p$bloco %||% "bloco"),
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_y, resposta),
    rotulo_fator_a = exportacao_clara_rotulo(p$rotulo_x, fator_a),
    rotulo_fator_b = exportacao_clara_rotulo(p$rotulo_b, fator_b),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_y),
    rotulo_fator_a_escrito = exportacao_clara_escrito(p$rotulo_x),
    rotulo_fator_b_escrito = exportacao_clara_escrito(p$rotulo_b),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95,
    nome = if (com_blocos) "fatorial em blocos casualizados" else "fatorial inteiramente casualizado",
    nome_titulo = if (com_blocos) "Fatorial em blocos casualizados" else "Experimento fatorial"
  )
}

# Uma execução só, incluída no Word, de um fatorial (com ou sem blocos).
exportacao_fatorial_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  identical(as.character(item$tipo %||% ""), "anova_dois_fatores") &&
    is.element(as.character(item$parametros$delineamento %||% "fatorial"),
               c("fatorial", "fatorial_dbc"))
}

# A chamada de comparar_fatores(), nas três formas (exportacao_clara_chamada()).
exportacao_fatorial_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_fatorial_clara_parametros(item)
  argumentos <- c(
    list(resposta = exportacao_nome_clara(q$resposta),
         fator_a  = exportacao_nome_clara(q$fator_a),
         fator_b  = exportacao_nome_clara(q$fator_b)),
    if (q$com_blocos) list(blocos = exportacao_nome_clara(q$bloco)),
    list(rotulo_resposta = encodeString(q$rotulo_resposta, quote = '"'),
         rotulo_fator_a  = encodeString(q$rotulo_fator_a, quote = '"'),
         rotulo_fator_b  = encodeString(q$rotulo_fator_b, quote = '"'),
         confianca       = format(q$confianca, digits = 15, decimal.mark = "."))
  )
  exportacao_clara_chamada(
    "comparar_fatores",
    argumentos = argumentos,
    notas = c(
      fator_a         = "o primeiro fator: o eixo x da figura",
      fator_b         = "o segundo fator: uma linha por nível",
      blocos          = "o controle local",
      rotulo_resposta = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Ganho de peso (g)"'),
      rotulo_fator_a  = paste0("no texto e na figura", if (!q$rotulo_fator_a_escrito) ', ex.: "Ração"'),
      rotulo_fator_b  = paste0("no texto e na figura", if (!q$rotulo_fator_b_escrito) ', ex.: "Temperatura"')
    ),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_fatorial_clara_textos <- function(item) {
  q <- exportacao_fatorial_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  blocos <- if (q$com_blocos) sprintf(paste(
    "As parcelas foram agrupadas em blocos (%s), e cada bloco recebeu todas as combinações",
    "dos dois fatores; o bloco entrou no modelo antes dos fatores."), q$bloco) else
    "As combinações dos dois fatores foram sorteadas entre as unidades experimentais."
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Em aquicultura e pesca, a resposta de um organismo raramente depende de um fator só:",
            "o efeito de uma ração pode mudar com a temperatura da água, e o de uma densidade, com",
            "a salinidade. O experimento fatorial cruza os níveis de dois fatores e pergunta, além",
            "do efeito de cada um, se o efeito de um depende do nível do outro (a interação)."), "",
      sprintf("Neste estudo, avaliou-se o efeito de %s e de %s sobre %s, em experimento %s.",
              q$rotulo_fator_a, q$rotulo_fator_b, q$rotulo_resposta, q$nome)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade experimental, as unidades de medida e como os tratamentos foram sorteados.*", "",
      paste(sprintf(paste(
        "O experimento seguiu o esquema fatorial, com os níveis de %s cruzados com os de %s.",
        "%s %s foi analisado por análise de variância com os dois fatores e a interação,",
        "com somas de quadrados do Tipo II, pelo pacote `car` [@fox2019], e as funções de base",
        "do R [@rcore2025]. Os intervalos de confiança foram de %s%%, e adotou-se nível de",
        "significância de %s [@zar2010]."),
        q$rotulo_fator_a, q$rotulo_fator_b, blocos, q$rotulo_resposta, ic, alfa)), "",
      paste(
        "A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk, e a homogeneidade",
        "das variâncias entre as combinações dos dois fatores, pelo teste de Levene sobre os",
        "resíduos [@fox2019]. Os testes formais foram lidos junto com os gráficos de resíduos,",
        "que acompanham o roteiro de análise [@kozak2018]. Com interação significativa, cada",
        "fator foi comparado dentro de cada nível do outro (desdobramento); sem ela, cada fator",
        "foi comparado pela média sobre os níveis do outro. As médias e as comparações de Tukey",
        "foram obtidas pelo pacote `emmeans` [@lenth2026], e as letras, com o pacote",
        "`multcompView` [@graves2026]. A precisão do experimento foi descrita pelo coeficiente de",
        "variação (CV), e o tamanho de efeito, por η² e ω² parciais, com intervalos de confiança,",
        "pelo pacote `effectsize` [@benshachar2020]. As figuras foram construídas com o",
        "`ggplot2` [@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: comente a interação (ou a falta dela), quais combinações se separam, o tamanho das diferenças e a precisão do experimento (o CV) à luz do fenômeno investigado. Compare com estudos do mesmo organismo e inclua as referências consultadas.*", "",
      paste("Quando a interação é significativa, o efeito de um fator só se descreve junto com o",
            "nível do outro: falar do efeito médio de um fator esconderia a mudança. Sem interação,",
            "cada fator pode ser lido pela sua média sobre o outro. O p-valor expressa a",
            "compatibilidade dos dados com a hipótese nula; o tamanho de efeito descreve a",
            "magnitude das diferenças.")),
    conclusao = c(
      "*Sugestão de redação: responda ao objetivo em poucas frases, considerando a interação, a magnitude das diferenças, a incerteza e os limites do delineamento. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_fatorial_clara_marcadores_script <- function(item) {
  q <- exportacao_fatorial_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else paste("Experimento", q$nome)),
    PERGUNTA_COMENTARIO = sprintf("o efeito de %s sobre %s depende de %s?",
                                  q$rotulo_fator_a, q$rotulo_resposta, q$rotulo_fator_b),
    COMENTARIO_CONTROLE_BASE = if (q$com_blocos) "O bloco pode ser número ou texto: vira fator na ClaRa." else
      "Os fatores podem ser número ou texto: viram fator na ClaRa.",
    COMENTARIO_COMPARAR = c(
      strwrap(sprintf(paste("Experimento %s: a ANOVA testa cada fator e a interação.",
                            "A interação decide as comparações: com ela, cada fator dentro",
                            "de cada nível do outro (desdobramento); sem ela, cada fator pela",
                            "média sobre o outro."), q$nome), width = 74, prefix = "# "),
      "# Resumo, ANOVA, pressupostos, Tukey, letras e CV, numa função só. Os",
      "# rótulos ficam no resultado: gráficos e textos os usam."),
    CHAMADA_COMPARAR = exportacao_fatorial_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_fatorial_clara_figura(item, "script"),
    FONTES_COMENTARIO = if (q$com_blocos) "com os blocos antes dos fatores" else
      "com os dois fatores e a interação"
  )
}

exportacao_fatorial_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_fatorial_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_fatorial_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_fatorial_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_fatorial_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    NOME_DELINEAMENTO_TITULO = q$nome_titulo,
    ROTULO_A = q$rotulo_fator_a,
    ROTULO_B = q$rotulo_fator_b,
    TBL_ANOVA_CAP = paste0(
      "Análise de variância do experimento ", q$nome, ". GL: graus de liberdade; ",
      "SQ: soma de quadrados; QM: quadrado médio."),
    TBL_MEDIAS_INTERACAO = encodeString(sprintf(
      "Média ± desvio padrão de %s em cada combinação de %s e %s.",
      q$rotulo_resposta, q$rotulo_fator_a, q$rotulo_fator_b), quote = '"'),
    TBL_MEDIAS_PRINCIPAIS = encodeString(sprintf(
      "Médias de %s em cada nível de %s e de %s, com o intervalo de confiança (IC).",
      q$rotulo_resposta, q$rotulo_fator_a, q$rotulo_fator_b), quote = '"')
  ))
}

exportacao_fatorial_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_fatorial_clara_parametros(item)
  metodo <- c(
    sprintf("Este roteiro usa a ANOVA do experimento %s, com os dois fatores e a", q$nome),
    sprintf("interação%s. A tabela usa somas de quadrados do Tipo II: se faltar",
            if (q$com_blocos) ", depois dos blocos" else ""),
    "parcela, a ordem dos fatores não muda o resultado. A interação decide as",
    "comparações de Tukey: com ela, cada fator é comparado dentro de cada nível",
    "do outro (o desdobramento), e cada média leva duas letras; sem ela, cada",
    "fator é comparado pela média sobre os níveis do outro. As médias e as",
    "comparações vêm do pacote emmeans, com o erro do experimento inteiro. Os",
    "pressupostos são o Shapiro-Wilk e o Levene, nos resíduos, e o coeficiente de",
    "variação (`resultado$cv`) mede a precisão do experimento.")
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    NOME_DELINEAMENTO = q$nome,
    RESPOSTA = q$rotulo_resposta,
    FATOR = q$rotulo_fator_a,
    FATOR_B = q$rotulo_fator_b,
    CONTROLE_README = if (q$com_blocos) sprintf("controle local: blocos **%s**", q$bloco) else
      "sem blocos: delineamento inteiramente casualizado",
    METODO_README = metodo
  ))
}


# ---- Parcelas subdivididas em ClaRa ------------------------------------------
# A rota ClaRa das parcelas subdivididas (tipo parcelas_subdivididas):
# comparar_fatores() com parcela =, com ou sem blocos. A tela é
# modules/mod_parcelas.R. O fator A é o da parcela; o B, o da subparcela. A
# figura principal é a do fatorial, grafico_interacao().
exportacao_parcelas_clara_parametros <- function(item) {
  p <- item$parametros
  coluna <- function(x, padrao) as.character(x %||% padrao)
  resposta <- coluna(p$resposta, "resposta")
  fator_a <- coluna(p$fator_a, "fator_a")
  fator_b <- coluna(p$fator_b, "fator_b")
  parcela <- coluna(p$parcela, "parcela")
  bloco <- coluna(p$bloco, "")
  com_blocos <- nzchar(bloco)
  list(
    resposta = resposta, fator_a = fator_a, fator_b = fator_b, parcela = parcela,
    bloco = if (com_blocos) bloco,
    com_blocos = com_blocos,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_fator_a = exportacao_clara_rotulo(p$rotulo_fator_a, fator_a),
    rotulo_fator_b = exportacao_clara_rotulo(p$rotulo_fator_b, fator_b),
    rotulo_parcela = exportacao_clara_rotulo(p$rotulo_parcela, parcela),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_fator_a_escrito = exportacao_clara_escrito(p$rotulo_fator_a),
    rotulo_fator_b_escrito = exportacao_clara_escrito(p$rotulo_fator_b),
    rotulo_parcela_escrito = exportacao_clara_escrito(p$rotulo_parcela),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95
  )
}

# A rota vale para um projeto com uma execução só, com colunas diferentes.
exportacao_parcelas_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item) || !identical(item$tipo, "parcelas_subdivididas")) return(FALSE)
  q <- exportacao_parcelas_clara_parametros(item)
  !anyDuplicated(c(q$resposta, q$fator_a, q$fator_b, q$parcela, q$bloco))
}

# A chamada, nas três formas (exportacao_clara_chamada()).
exportacao_parcelas_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_parcelas_clara_parametros(item)
  texto <- function(x) encodeString(x, quote = '"')
  nota <- function(escrito, exemplo) paste0("no texto e na figura", if (!escrito) sprintf(', ex.: "%s"', exemplo))
  exportacao_clara_chamada(
    "comparar_fatores",
    argumentos = c(
      list(resposta = exportacao_nome_clara(q$resposta),
           fator_a  = exportacao_nome_clara(q$fator_a),
           fator_b  = exportacao_nome_clara(q$fator_b),
           parcela  = exportacao_nome_clara(q$parcela)),
      if (q$com_blocos) list(blocos = exportacao_nome_clara(q$bloco)),
      list(rotulo_resposta = texto(q$rotulo_resposta),
           rotulo_fator_a  = texto(q$rotulo_fator_a),
           rotulo_fator_b  = texto(q$rotulo_fator_b),
           rotulo_parcela  = texto(q$rotulo_parcela),
           confianca       = format(q$confianca, digits = 15, decimal.mark = "."))),
    notas = c(
      fator_a         = "o fator da parcela inteira: o eixo x da figura",
      fator_b         = "o fator das subparcelas: uma linha por nível",
      parcela         = "de que parcela é cada linha",
      blocos          = "o controle local",
      rotulo_resposta = nota(q$rotulo_resposta_escrito, "Ganho de peso (g)"),
      rotulo_fator_a  = nota(q$rotulo_fator_a_escrito, "Temperatura"),
      rotulo_fator_b  = nota(q$rotulo_fator_b_escrito, "Ração"),
      rotulo_parcela  = paste0("nas frases", if (!q$rotulo_parcela_escrito) ', ex.: "Tanque"')
    ),
    forma = forma)
}

# A figura principal é a do fatorial: grafico_interacao().
exportacao_parcelas_clara_figura <- function(item, forma = c("script", "relatorio", "tela")) {
  exportacao_fatorial_clara_figura(item, forma)
}

# Os textos padrão das seções do relatório.
exportacao_parcelas_clara_textos <- function(item) {
  q <- exportacao_parcelas_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  blocos <- if (q$com_blocos) sprintf(paste(
    " As parcelas foram agrupadas em blocos (%s), e o bloco entrou no modelo antes dos fatores,",
    "fora do erro entre parcelas."), q$bloco) else ""
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Nem sempre os dois fatores de um estudo cabem na mesma unidade. A temperatura da água se",
            "aplica ao tanque inteiro; a ração pode mudar de uma gaiola para outra dentro dele. O tanque",
            "é a parcela, e a gaiola, a subparcela. O fator da parcela se compara entre parcelas, e o",
            "da subparcela, dentro delas, e por isso cada um tem o seu erro [@quinn2002]."), "",
      sprintf("Neste estudo, avaliou-se o efeito de %s, na parcela, e de %s, na subparcela, sobre %s.",
              q$rotulo_fator_a, q$rotulo_fator_b, q$rotulo_resposta)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, o que é a parcela e o que é a subparcela, como cada fator foi sorteado e as unidades de medida. Se as subparcelas não foram sorteadas (períodos, profundidades, zonas), diga isso.*", "",
      paste0(sprintf(paste(
        "Cada parcela (%s) recebeu um nível de %s, e as suas subparcelas, os níveis de %s."),
        q$rotulo_parcela, q$rotulo_fator_a, q$rotulo_fator_b), blocos), "",
      paste(sprintf(paste(
        "%s foi analisado no R [@rcore2025] por análise de variância em parcelas subdivididas, com dois",
        "erros: o efeito de %s foi testado com o erro entre parcelas, e o de %s e a interação, com o",
        "erro entre subparcelas [@quinn2002]. Os intervalos de confiança foram de %s%%, e adotou-se",
        "nível de significância de %s."),
        q$rotulo_resposta, q$rotulo_fator_a, q$rotulo_fator_b, ic, alfa),
        "As parcelas sem alguma das subparcelas, quando houve, ficaram fora dessa análise. A conclusão foi conferida",
        "por um modelo linear misto, com a parcela como efeito aleatório, que também aproveita essas parcelas, pelo pacote",
        "`nlme` [@pinheiro2000]."), "",
      paste(
        "Com interação significativa, cada fator foi comparado dentro de cada nível do outro",
        "(desdobramento); sem ela, pela média sobre os níveis do outro. As comparações foram feitas pelo",
        "teste de Tukey, com o pacote `emmeans` [@lenth2026] e o erro de cada comparação; entre parcelas",
        "diferentes, no mesmo nível do fator da subparcela, o erro combina os dois, com os graus de",
        "liberdade de Satterthwaite [@satterthwaite1946]. As letras foram obtidas com o pacote",
        "`multcompView` [@graves2026]."), "",
      paste(
        "A normalidade dos resíduos foi avaliada pelo teste de Shapiro-Wilk, e a homogeneidade das",
        "variâncias, pelo teste de Levene [@fox2019], em cada um dos dois erros, junto com os gráficos de",
        "resíduos, que acompanham o roteiro de análise [@kozak2018]. A esfericidade foi avaliada pelo",
        "teste de Mauchly, com a correção de Greenhouse-Geisser [@greenhouse1959]. A precisão foi",
        "descrita pelo coeficiente de variação (CV) de cada erro, e o tamanho de efeito, pelo η² parcial,",
        "pelo pacote `effectsize` [@benshachar2020]. As figuras foram construídas com o `ggplot2`",
        "[@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: comente a interação (ou a falta dela), quais combinações se separam, o tamanho das diferenças e a precisão de cada erro à luz do fenômeno investigado. Compare com estudos do mesmo organismo e inclua as referências consultadas.*", "",
      paste("Neste delineamento, o fator da parcela costuma ser testado com menos precisão que o da",
            "subparcela, porque a sua réplica é a parcela, e há poucas. A falta de efeito dele pode ser",
            "falta de parcelas. Para testá-lo melhor, é preciso aumentar o número de parcelas; mais",
            "subparcelas ajudam pouco.")),
    conclusao = c(
      "*Sugestão de redação: responda ao objetivo em poucas frases, considerando a interação, a magnitude das diferenças, a incerteza e os limites do delineamento. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_parcelas_clara_marcadores_script <- function(item) {
  q <- exportacao_parcelas_clara_parametros(item)
  list(
    PERGUNTA_COMENTARIO = sprintf("o efeito de %s (parcela) sobre %s depende de %s (subparcela)?",
                                  q$rotulo_fator_a, q$rotulo_resposta, q$rotulo_fator_b),
    CHAMADA_COMPARAR = exportacao_parcelas_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_parcelas_clara_figura(item, "script")
  )
}

exportacao_parcelas_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_parcelas_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_parcelas_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_parcelas_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_parcelas_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    ROTULO_A = q$rotulo_fator_a,
    ROTULO_B = q$rotulo_fator_b,
    TBL_MEDIAS_INTERACAO = encodeString(sprintf(
      "Média ± desvio padrão de %s em cada combinação de %s e %s.",
      q$rotulo_resposta, q$rotulo_fator_a, q$rotulo_fator_b), quote = '"'),
    TBL_MEDIAS_PRINCIPAIS = encodeString(sprintf(
      "Médias de %s em cada nível de %s e de %s, com o intervalo de confiança (IC).",
      q$rotulo_resposta, q$rotulo_fator_a, q$rotulo_fator_b), quote = '"')
  ))
}

exportacao_parcelas_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_parcelas_clara_parametros(item)
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    FATOR = q$rotulo_fator_a,
    FATOR_B = q$rotulo_fator_b,
    PARCELA = q$parcela,
    CONTROLE_README = if (q$com_blocos) sprintf("controle local: blocos **%s**", q$bloco) else "sem blocos"
  ))
}


# ---- ANCOVA em ClaRa -------------------------------------------------------
# A rota ClaRa da tela da ANCOVA (tipo ancova): comparar_medias() com
# covariavel = (ClaRa 0.19.0). A figura principal é
# grafico_retas_paralelas(): a resposta contra a covariável, com a reta de
# cada grupo e as médias ajustadas.
exportacao_ancova_clara_parametros <- function(item) {
  p <- item$parametros
  resposta <- as.character(p$resposta %||% "resposta")
  fator <- as.character(p$fator %||% "grupo")
  covariavel <- as.character(p$covariavel %||% "covariavel")
  list(
    resposta = resposta,
    fator = fator,
    covariavel = covariavel,
    rotulo_resposta = exportacao_clara_rotulo(p$rotulo_resposta, resposta),
    rotulo_grupos = exportacao_clara_rotulo(p$rotulo_grupos, fator),
    rotulo_covariavel = exportacao_clara_rotulo(p$rotulo_covariavel, covariavel),
    rotulo_resposta_escrito = exportacao_clara_escrito(p$rotulo_resposta),
    rotulo_grupos_escrito = exportacao_clara_escrito(p$rotulo_grupos),
    rotulo_covariavel_escrito = exportacao_clara_escrito(p$rotulo_covariavel),
    titulo = trimws(as.character(p$titulo_grafico %||% "")),
    confianca = p$nivel_confianca %||% .95
  )
}

# Uma execução só, incluída no Word, da ANCOVA.
exportacao_ancova_clara_aceita <- function(manifesto) {
  item <- exportacao_clara_execucao_unica(manifesto)
  if (is.null(item)) return(FALSE)
  identical(as.character(item$tipo %||% ""), "ancova")
}

# A chamada de comparar_medias() com a covariável, nas três formas
# (exportacao_clara_chamada()).
exportacao_ancova_clara_chamada <- function(item, forma = c("tela", "script", "relatorio")) {
  q <- exportacao_ancova_clara_parametros(item)
  exportacao_clara_chamada(
    "comparar_medias",
    argumentos = list(
      resposta          = exportacao_nome_clara(q$resposta),
      grupos            = exportacao_nome_clara(q$fator),
      covariavel        = exportacao_nome_clara(q$covariavel),
      rotulo_resposta   = encodeString(q$rotulo_resposta, quote = '"'),
      rotulo_grupos     = encodeString(q$rotulo_grupos, quote = '"'),
      rotulo_covariavel = encodeString(q$rotulo_covariavel, quote = '"'),
      confianca         = format(q$confianca, digits = 15, decimal.mark = ".")
    ),
    notas = c(
      covariavel        = "a medida descontada: as médias saem ajustadas a ela",
      rotulo_resposta   = paste0("no texto e na figura", if (!q$rotulo_resposta_escrito) ', ex.: "Peso final (g)"'),
      rotulo_grupos     = paste0("no texto e na figura", if (!q$rotulo_grupos_escrito) ', ex.: "Ração"'),
      rotulo_covariavel = paste0("no texto e na figura", if (!q$rotulo_covariavel_escrito) ', ex.: "Peso inicial (g)"')
    ),
    forma = forma)
}

# Os textos padrão das seções do relatório, para quem ainda não as escreveu.
exportacao_ancova_clara_textos <- function(item) {
  q <- exportacao_ancova_clara_parametros(item)
  ic <- format(100 * q$confianca, trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - q$confianca, trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      paste("Em aquicultura e pesca, a resposta de um organismo costuma depender também de uma",
            "medida que varia entre os indivíduos antes do tratamento: o peso final depende do",
            "peso inicial; a captura, do esforço de pesca. A análise de covariância (ANCOVA)",
            "compara os grupos descontando essa medida, a covariável, como se todos tivessem",
            "começado do mesmo valor."), "",
      sprintf("Neste estudo, avaliou-se se %s diferiu entre os grupos de %s, com %s como covariável.",
              q$rotulo_resposta, q$rotulo_grupos, q$rotulo_covariavel)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e como os grupos foram formados.*", "",
      paste(sprintf(paste(
        "%s foi analisado por análise de covariância (ANCOVA), com os grupos de %s como fator e",
        "%s como covariável: uma reta para cada grupo, todas com a mesma inclinação. A tabela",
        "usou somas de quadrados do Tipo II, pelo pacote `car` [@fox2019], e as funções de base",
        "do R [@rcore2025]. Os intervalos de confiança foram de %s%%, e adotou-se nível de",
        "significância de %s [@zar2010]."),
        q$rotulo_resposta, q$rotulo_grupos, q$rotulo_covariavel, ic, alfa)), "",
      paste(
        "O paralelismo das retas (a homogeneidade das inclinações) foi avaliado pela interação",
        "entre a covariável e os grupos; a normalidade dos resíduos, pelo teste de Shapiro-Wilk;",
        "e a homogeneidade das variâncias entre os grupos, pelo teste de Levene sobre os resíduos",
        "[@fox2019]. Os testes formais foram lidos junto com os gráficos de resíduos, que",
        "acompanham o roteiro de análise [@kozak2018]. As médias ajustadas, na média geral da",
        "covariável, e as comparações de Tukey entre elas foram obtidas pelo pacote `emmeans`",
        "[@lenth2026], e as letras, com o pacote `multcompView` [@graves2026]. O tamanho de",
        "efeito dos grupos foi descrito por η² e ω² parciais, com intervalos de confiança, pelo",
        "pacote `effectsize` [@benshachar2020]. As figuras foram construídas com o `ggplot2`",
        "[@wickham2016].")),
    discussao = c(
      "*Sugestão para desenvolver a discussão: comente a diferença entre as médias observadas e as ajustadas, o papel da covariável, o tamanho das diferenças e o paralelismo das retas à luz do fenômeno investigado. Compare com estudos do mesmo organismo e inclua as referências consultadas.*", "",
      paste("A ANCOVA responde a uma pergunta diferente da ANOVA: compara os grupos com a",
            "covariável no mesmo valor. Quando os grupos diferem na covariável, as médias",
            "observadas misturam os dois efeitos, e só as ajustadas isolam o efeito dos grupos.",
            "O p-valor expressa a compatibilidade dos dados com a hipótese nula; o tamanho de",
            "efeito descreve a magnitude das diferenças.")),
    conclusao = c(
      "*Sugestão de redação: responda ao objetivo em poucas frases, considerando a magnitude das diferenças, a incerteza e os pressupostos, em especial o paralelismo. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_ancova_clara_marcadores_script <- function(item) {
  q <- exportacao_ancova_clara_parametros(item)
  list(
    TITULO_COMENTARIO = toupper(if (nzchar(q$titulo)) q$titulo else "Análise de covariância (ANCOVA)"),
    PERGUNTA_COMENTARIO = sprintf("com %s no mesmo valor, %s difere entre os grupos de %s?",
                                  q$rotulo_covariavel, q$rotulo_resposta, q$rotulo_grupos),
    CHAMADA_COMPARAR = exportacao_ancova_clara_chamada(item, "script"),
    FIGURA_PRINCIPAL = exportacao_ancova_clara_figura(item, "script")
  )
}

exportacao_ancova_clara_marcadores_qmd <- function(item, manifesto, import_info) {
  q <- exportacao_ancova_clara_parametros(item)
  c(exportacao_clara_secoes(manifesto, exportacao_ancova_clara_textos(item)), list(
    TRECHO_PREPARO_QMD = manifesto$clara$qmd,
    CHAMADA_COMPARAR = exportacao_ancova_clara_chamada(item, "relatorio"),
    FIGURA_PRINCIPAL = exportacao_ancova_clara_figura(item, "relatorio"),
    TITULO_RELATORIO = if (nzchar(q$titulo)) q$titulo else "Título do trabalho (preencher)",
    ROTULO_RESPOSTA = q$rotulo_resposta,
    ROTULO_COVARIAVEL = q$rotulo_covariavel,
    TBL_ANOVA_CAP = paste0(
      "Análise de covariância de ", q$rotulo_resposta, ", com ", q$rotulo_covariavel,
      " como covariável. GL: graus de liberdade; SQ: soma de quadrados; QM: quadrado médio."),
    TBL_MEDIAS_CAP = sprintf(
      "Média observada e média ajustada de %s em cada grupo de %s, com a média de %s.",
      q$rotulo_resposta, q$rotulo_grupos, q$rotulo_covariavel)
  ))
}

exportacao_ancova_clara_marcadores_readme <- function(item, nome_projeto, import_info) {
  q <- exportacao_ancova_clara_parametros(item)
  metodo <- c(
    "Este roteiro usa a análise de covariância (ANCOVA): uma reta para cada",
    "grupo, todas com a mesma inclinação, e os grupos comparados com a",
    "covariável no mesmo valor (a média geral dela). A tabela usa somas de",
    "quadrados do Tipo II: o efeito dos grupos descontada a covariável, e o da",
    "covariável descontados os grupos. As médias ajustadas e as comparações de",
    "Tukey entre elas vêm do pacote emmeans. Os pressupostos são o Shapiro-Wilk",
    "e o Levene, nos resíduos, e o paralelismo das retas (a interação entre a",
    "covariável e os grupos): sem ele, a diferença entre os grupos muda com a",
    "covariável, e as médias ajustadas valem só na média dela.")
  c(exportacao_clara_readme_comum(q$titulo, nome_projeto, import_info, q$confianca), list(
    RESPOSTA = q$rotulo_resposta,
    FATOR = q$rotulo_grupos,
    COVARIAVEL = q$rotulo_covariavel,
    METODO_README = metodo
  ))
}


# Funções auxiliares da receita, na rota ClaRa. O projeto não leva R/funcoes.R:
# quando a receita de preparo usa moda() (imputar a moda) ou converter_datas(),
# a definição delas entra no próprio roteiro, logo antes da receita, copiada
# do arquivo de apoio com os comentários de cima. Sem essas chamadas, não
# entra nada.
exportacao_clara_auxiliares <- function(funcoes, codigo) {
  expressoes <- parse(text = funcoes, keep.source = TRUE)
  posicoes <- attr(expressoes, "srcref")
  blocos <- list()
  for (i in seq_along(expressoes)) {
    x <- expressoes[[i]]
    if (!is.call(x) || !identical(x[[1]], as.name("<-")) || !is.symbol(x[[2]]) ||
        !is.call(x[[3]]) || !identical(x[[3]][[1]], as.name("function"))) next
    nome <- as.character(x[[2]])
    if (!is.element(nome, c("moda", "converter_datas"))) next
    inicio <- posicoes[[i]][1]
    fim <- posicoes[[i]][3]
    # Os comentários colados acima da função (até a linha em branco) vão junto.
    while (inicio > 1L && grepl("^#", funcoes[inicio - 1L]) &&
           !grepl("^# ([0-9]+[.] |=)", funcoes[inicio - 1L])) inicio <- inicio - 1L
    blocos[[nome]] <- funcoes[inicio:fim]
  }
  codigo <- sub("#.*$", "", codigo)
  usadas <- names(blocos)[vapply(names(blocos), function(nome)
    any(grepl(paste0("(^|[^A-Za-z0-9._])", nome, "[(]"), codigo)), logical(1))]
  if (!length(usadas)) return(character())
  c(sprintf("# A receita usa %s, que não vem de pacote: a definição fica aqui.",
            paste0(paste0(usadas, "()"), collapse = " e ")),
    "",
    unlist(lapply(usadas, function(nome) c(blocos[[nome]], "")), use.names = FALSE))
}

# Seção 2 do roteiro em ClaRa: a planilha fica como o read_excel() a entrega,
# uma tibble (o roteiro é tidyverse; nada da ClaRa pede data.frame), e a
# primeira olhada usa glimpse(), a mesma da base na seção 3. O caminho e a
# aba já aparecem no código; o nome do arquivo de origem só fica quando é
# outro (a planilha que o pesquisador importou com outro nome).
exportacao_clara_importar <- function(import_info = list()) {
  linhas <- exportacao_molde_importar(import_info)
  linhas <- sub("as.data.frame(read_excel(caminho_planilha, sheet = aba_planilha))",
                "read_excel(caminho_planilha, sheet = aba_planilha)", linhas, fixed = TRUE)
  linhas <- sub("^str\\(dados_brutos\\)$", "glimpse(dados_brutos)", linhas)
  planilha <- exportacao_nome_planilha(import_info)
  origem <- exportacao_arquivo_origem(import_info, planilha)
  linhas <- linhas[!grepl("^# Entrada: ", linhas)]
  if (identical(tools::file_path_sans_ext(origem), tools::file_path_sans_ext(planilha))) {
    linhas <- linhas[!grepl("^# Arquivo de origem: ", linhas)]
  }
  # Sem linha em branco no começo nem no fim: o molde já separa as seções.
  while (length(linhas) && !nzchar(trimws(linhas[1]))) linhas <- linhas[-1]
  while (length(linhas) && !nzchar(trimws(linhas[length(linhas)]))) linhas <- linhas[-length(linhas)]
  linhas
}

# A ClaRa não usa operadores %...%: na receita da rota ClaRa, `x %in% c(...)`
# vira `is.element(x, c(...))`, com um comentário que diz quais linhas ficam
# (filter) ou quando a coluna nova vale 1 (dicotomizar). O comentário genérico
# do passo encadeado é trocado; um rótulo de etapa é mantido, com o comentário
# novo logo abaixo. As outras rotas continuam com %in%.
exportacao_clara_sem_in <- function(linhas) {
  if (!length(linhas) || !any(grepl("%in%", linhas, fixed = TRUE))) return(linhas)
  texto <- paste(linhas, collapse = "\n")
  padrao <- paste0("(`[^`]+`|[A-Za-z.][A-Za-z0-9._]*) %in% ",
                   "(c\\((?:[^()\"]|\"(?:[^\"\\\\]|\\\\.)*\")*\\))")
  achados <- gregexpr(padrao, texto, perl = TRUE)[[1]]
  if (achados[1] == -1L) return(linhas)
  inicios <- as.integer(achados)
  tamanhos <- attr(achados, "match.length")
  ini_grupos <- attr(achados, "capture.start")
  tam_grupos <- attr(achados, "capture.length")
  comentarios <- list()
  # De trás para a frente, para as posições anteriores continuarem valendo.
  for (k in rev(seq_along(inicios))) {
    coluna <- substr(texto, ini_grupos[k, 1], ini_grupos[k, 1] + tam_grupos[k, 1] - 1L)
    vetor <- substr(texto, ini_grupos[k, 2], ini_grupos[k, 2] + tam_grupos[k, 2] - 1L)
    antes <- substr(texto, 1L, inicios[k] - 1L)
    linha <- lengths(regmatches(antes, gregexpr("\n", antes, fixed = TRUE))) + 1L
    niveis <- tryCatch(eval(parse(text = vetor), envir = baseenv()), error = function(e) NULL)
    if (is.character(niveis) && length(niveis)) {
      lista <- encodeString(niveis, quote = '"')
      lista <- if (length(lista) == 1L) lista else
        paste(paste(lista[-length(lista)], collapse = ", "), "ou", lista[length(lista)])
      nome_coluna <- gsub("`", "", coluna, fixed = TRUE)
      inicio_linha <- sub("^.*\n", "", antes)
      nova <- regmatches(inicio_linha, regexec("mutate\\((`[^`]+`|[A-Za-z.][A-Za-z0-9._]*) = as\\.integer\\($", inicio_linha))[[1]]
      if (grepl("filter\\($", inicio_linha)) {
        comentarios[[as.character(linha)]] <- sprintf(
          "Ficam só as linhas em que %s é %s; as demais saem.", nome_coluna, lista)
      } else if (length(nova) == 2L) {
        comentarios[[as.character(linha)]] <- sprintf(
          "%s vale 1 quando %s é %s, e 0 nos outros casos.",
          gsub("`", "", nova[2], fixed = TRUE), nome_coluna, lista)
      }
    }
    texto <- paste0(antes, "is.element(", coluna, ", ", vetor, ")",
                    substr(texto, inicios[k] + tamanhos[k], nchar(texto)))
  }
  linhas <- strsplit(texto, "\n", fixed = TRUE)[[1]]
  genericos <- "^\\s*# (Mantém somente as linhas que atendem à condição\\.|Calcula ou transforma: .*)$"
  for (i in sort(as.integer(names(comentarios)), decreasing = TRUE)) {
    recuo <- sub("^(\\s*).*$", "\\1", linhas[i])
    novo <- paste0(recuo, "# ", comentarios[[as.character(i)]])
    if (i > 1L && grepl(genericos, linhas[i - 1L])) {
      linhas[i - 1L] <- novo
    } else {
      linhas <- append(linhas, novo, after = i - 1L)
    }
  }
  linhas
}

# O passo que põe os grupos e as categorias como fator, na ordem da tela. Os
# níveis que não cabem numa linha seguem na de baixo.
exportacao_clara_passo_fatores <- function(base, colunas) {
  if (!length(colunas)) return(character())
  linhas <- unlist(lapply(colunas, function(coluna) {
    nome <- exportacao_nome_clara(coluna)
    niveis <- encodeString(levels(droplevels(as.factor(base[[coluna]]))), quote = '"')
    abre <- sprintf("%s = factor(%s, levels = c(", nome, nome)
    recuo <- strrep(" ", nchar(abre))
    saida <- character()
    atual <- abre
    for (i in seq_along(niveis)) {
      peca <- paste0(niveis[i], if (i < length(niveis)) ", " else ")),")
      if (nchar(atual) + nchar(peca) > 78L && !is.element(atual, c(abre, recuo))) {
        saida <- c(saida, sub(" $", "", atual))
        atual <- recuo
      }
      atual <- paste0(atual, peca)
    }
    c(saida, atual)
  }))
  linhas[length(linhas)] <- sub(",$", ")", linhas[length(linhas)])
  c("  # Os grupos e as categorias como fator, na ordem em que a Trilha os mostrou.",
    paste0(c("  mutate(", rep("         ", length(linhas) - 1L)), linhas))
}

# O carimbo das medidas: a média de cada uma, pelo nome da coluna.
# `em_lista` serve às análises de muitas variáveis: uma tabela de uma linha
# não mostraria todas no console.
exportacao_clara_carimbo_medias <- function(base, medidas, numero, em_lista = FALSE) {
  # Com dezenas de colunas (as espécies), bastam as primeiras.
  todas <- length(medidas)
  if (em_lista && todas > 30L) medidas <- medidas[1:10]
  nomes <- make.names(medidas)
  c(if (length(medidas) < todas) sprintf("# As médias das 10 primeiras variáveis, de %d.", todas),
    strwrap(paste0("M", substring(paste0(
      "média de ", medidas, ": ",
      vapply(medidas, function(m) numero(mean(base[[m]], na.rm = TRUE)), ""),
      collapse = "; "), 2), "."),
            width = 76, initial = "# ", prefix = "#   "),
    "base |>",
    if (em_lista) c(
      paste0("  select(", sub("^c[(]", "", exportacao_clara_vetor(
        vapply(medidas, exportacao_nome_clara, ""), nchar("  select(") - 2L)), " |>"),
      "  colMeans(na.rm = TRUE)") else
    if (length(medidas) == 1L) sprintf("  summarise(n = n(), media_%s = mean(%s, na.rm = TRUE))",
                                       nomes, exportacao_nome_clara(medidas)) else c(
      "  summarise(n = n(),",
      sprintf("            media_%s = mean(%s, na.rm = TRUE)%s", nomes,
              vapply(medidas, exportacao_nome_clara, ""),
              c(rep(",", length(medidas) - 1L), ")"))))
}

# Rota ClaRa: a base nasce da planilha e da receita, sem fotografia. A receita
# é a mesma que exportacao_conferir_preparo_anova() já confere contra a base
# da tela antes do ZIP; aqui ela vira um só encadeamento, da planilha até a
# `base` desta análise (trilha, ramo e grupos como fator na ordem mostrada
# na tela), sem nomes intermediários. Em vez da fotografia, o roteiro leva
# um carimbo: linhas, contagem e média por grupo, tirados da base que a
# Trilha mostrou, para o aluno conferir com o R. Só o número de linhas é
# travado com stopifnot(). Devolve os blocos do script e do chunk dos QMDs.
# As partes (os passos de cada base, o fator e o carimbo) ficam numa função à
# parte: o projeto com várias análises usa as mesmas, e monta cada base uma
# vez só (exportacao_varias.R).
exportacao_clara_receita_partes <- function(manifesto, import_info, pipeline, registro_bases,
                                            base_externa, dados_analise, cache_bases) {
  item <- exportacao_execucoes_incluidas(manifesto)[[1]]
  resposta <- as.character(item$parametros$resposta %||% item$parametros$variavel %||%
                             item$parametros$variavel_1 %||% "resposta")
  # Na regressão e nas curvas não há grupos: o carimbo leva as médias da resposta e do
  # preditor, e a base não ganha o passo do fator. No teste t de uma amostra
  # e nos pareados (t e Wilcoxon) também não: o carimbo leva as médias das
  # medidas.
  # Com uma reta por grupo, a regressão segue o caminho dos grupos: o fator na
  # ordem da tela e, no carimbo, a contagem e a média da resposta em cada um.
  retas <- identical(item$tipo, "regressao_linear") &&
    exportacao_regressao_clara_parametros(item)$por_grupo
  # As contagens com preditor numérico seguem o caminho da regressão; com
  # categorias, o dos grupos, e o preditor vira fator.
  de_contagem <- is.element(item$tipo, c("regressao_poisson", "regressao_binomial_negativa"))
  regressao <- (is.element(item$tipo, c("regressao_linear", "curva")) && !retas) ||
    (de_contagem && isTRUE(item$parametros$preditor_numerico))
  # Na correlação, as duas variáveis também entram como medidas.
  pareado <- is.element(item$tipo, c("teste_t_paired", "wilcoxon_pareado", "correlacao"))
  sem_grupos <- regressao || pareado || is.element(item$tipo, c("teste_t_one_val", "qui_quadrado_variancia"))
  medidas <- if (pareado) c(item$parametros$variavel_1, item$parametros$variavel_2) else
    if (regressao) c(resposta, as.character(item$parametros$preditor %||% "preditor")) else resposta
  medidas <- as.character(medidas)
  # Na ANOVA, o fator; no teste t de duas amostras, o grupo.
  # Nos experimentos (DBC e DQL), os tratamentos.
  fator <- as.character(item$parametros$fator %||% item$parametros$grupo %||%
                          item$parametros$fator_a %||% (if (identical(item$tipo, "friedman"))
                            item$parametros$condicao else item$parametros$momento) %||%
                          item$parametros$doses %||% "grupo")
  if (de_contagem && !regressao) fator <- as.character(item$parametros$preditor %||% "preditor")
  # Na regressão logística, o carimbo conta as duas categorias da resposta e
  # dá a média do preditor em cada uma; a resposta não vira fator (o evento
  # vai escrito na chamada).
  logistica <- identical(item$tipo, "regressao_logistica")
  # Nas doses, o carimbo conta as repetições e dá a média em cada dose; a coluna
  # continua numérica, porque a curva precisa das quantidades.
  de_doses <- identical(item$tipo, "doses")
  if (logistica) {
    fator <- resposta
    resposta <- as.character(item$parametros$preditor %||% "preditor")
  }
  # Na tabela de contingência, a resposta e os grupos são categorias: as duas
  # viram fator, e o carimbo leva a contagem de cada combinação.
  # Nas duas proporções, o mesmo; no McNemar, as duas medidas são as duas
  # colunas da tabela, com as mesmas categorias.
  mcnemar <- identical(item$tipo, "mcnemar")
  contingencia <- mcnemar || is.element(item$tipo, c("qui_quadrado", "proporcao_duas"))
  if (contingencia) fator <- as.character(if (mcnemar) item$parametros$antes else item$parametros$grupos)
  if (mcnemar) resposta <- as.character(item$parametros$depois)
  # Uma proporção e aderência: uma variável só, de categorias, que vira fator;
  # o carimbo leva a contagem de cada categoria.
  uma_categorica <- is.element(item$tipo, c("proporcao_uma", "qui_quadrado_aderencia"))
  if (uma_categorica) fator <- resposta
  # Na descrição, várias variáveis e até dois grupos: os grupos e as categorias
  # viram fator, e o carimbo leva a média de cada medida ou a contagem de cada
  # categoria.
  # A PCA, os agrupamentos, os escalonamentos e a PERMANOVA seguem o mesmo caminho: as médias das variáveis e o
  # grupo das cores ou da comparação.
  multivariada <- is.element(item$tipo, c("pca", "hca", "kmeans", "escalonamento", "permanova"))
  # Na regressão múltipla também: as médias da resposta e dos preditores
  # numéricos, e a contagem de cada categoria.
  multipla <- identical(item$tipo, "regressao_multipla")
  if (multipla) multipla_q <- exportacao_multipla_clara_parametros(item)
  # Na superfície de resposta, as médias da resposta e dos dois preditores.
  superficie <- identical(item$tipo, "superficie")
  # O gráfico de linhas e a exploração, em R comum: as médias das medidas e a contagem
  # das categorias que usam.
  em_r_comum <- is.element(item$tipo, c("grafico_linhas", "descricao_exploratoria"))
  descricao <- multivariada || multipla || superficie || em_r_comum || identical(item$tipo, "estatistica_descritiva")
  descritas <- if (multipla) c(multipla_q$resposta, multipla_q$preditores) else
    if (superficie) as.character(c(item$parametros$resposta, unlist(item$parametros$preditores))) else
    as.character(unlist(item$parametros$variaveis))
  ramo <- identical(item$base_tipo, "derivada")
  if (em_r_comum) {
    base_usada <- as.data.frame(if (ramo) cache_bases[[item$base_id]]$df else dados_analise)
    descritas <- setdiff(unique(as.character(unlist(item$parametros[c("x", "y", "variavel", "outra",
      "variaveis", "grupo")]))), c("none", ""))
    if (!length(descritas)) descritas <- names(base_usada)[vapply(base_usada, is.numeric, logical(1))]
  }

  receita <- exportacao_preparo_anova(manifesto, import_info, pipeline, registro_bases, base_externa)
  # dplyr já é carregado na seção 1; sem o prefixo, a receita se lê melhor.
  receita <- receita[!grepl("^library\\((dplyr|tidyr)\\)$", trimws(receita))]
  receita <- gsub("dplyr::", "", receita, fixed = TRUE)
  receita <- exportacao_clara_sem_in(receita)
  # Os passos de uma cadeia "destino <- origem |>" são as linhas recuadas logo
  # abaixo dela. Sem passos, a cadeia é só "destino <- origem". NULL quando a
  # receita não tem essa forma (preparo com lógica própria).
  passos_de <- function(cabecalho) {
    i <- which(receita == paste(cabecalho, "|>"))
    if (length(i) != 1L) return(if (any(receita == cabecalho)) character() else NULL)
    fim <- i
    while (fim < length(receita) && grepl("^  ", receita[fim + 1L])) fim <- fim + 1L
    receita[seq.int(i + 1L, fim)]
  }
  compartilhada <- passos_de("base_compartilhada <- dados_brutos")
  especificos <- if (ramo) passos_de("dados <- base_compartilhada") else character()
  # Linhas de código soltas, fora das duas cadeias (ex.: cols_medida <- c(...)).
  cabecalhos <- c("base_compartilhada <- dados_brutos", "base_compartilhada <- dados_brutos |>",
                  "dados <- base_compartilhada", "dados <- base_compartilhada |>")
  soltas <- receita[nzchar(trimws(receita)) & !grepl("^\\s*#", receita) &
                      !grepl("^  ", receita) & !receita %in% cabecalhos]
  cadeia_unica <- !is.null(compartilhada) && !is.null(especificos) &&
    all(grepl("^cols_medida <- c\\(", soltas))

  col_fator <- exportacao_nome_clara(fator)
  col_resposta <- exportacao_nome_clara(resposta)
  base_tela <- as.data.frame(if (ramo) cache_bases[[item$base_id]]$df else dados_analise)
  numero <- function(x) ifelse(is.finite(x), formatC(x, format = "fg", digits = 4, decimal.mark = ","), "sem dados")
  if (sem_grupos) {
    passo_fator <- character()
  } else if (descricao) {
    frequencias <- identical(as.character(item$parametros$medida), "frequencias")
    de_categorias <- function(colunas) colunas[vapply(colunas, function(coluna)
      is.factor(base_tela[[coluna]]) || is.character(base_tela[[coluna]]), logical(1))]
    # No panorama, todas as colunas de categorias; nos outros, as que o gráfico usa.
    grupos_da_tela <- if (em_r_comum) (if (identical(item$parametros$analise, "panorama")) names(base_tela) else
      descritas) else if (multipla) unique(c(multipla_q$categorias, multipla_q$cor)) else
      as.character(unlist(if (multivariada) item$parametros$grupo else item$parametros$grupos))
    fatores <- de_categorias(c(grupos_da_tela[nzchar(grupos_da_tela)], if (frequencias) descritas))
    passo_fator <- exportacao_clara_passo_fatores(base_tela, fatores)
  } else if (uma_categorica) {
    # Na aderência, a ordem é a da razão esperada; na proporção, a da tela.
    niveis <- names(item$parametros$razao) %||% levels(droplevels(as.factor(base_tela[[resposta]])))
    passo_fator <- c(
      "  # As categorias como fator, na ordem em que a Trilha as mostrou.",
      sprintf("  mutate(%s = factor(%s, levels = c(%s)))", col_resposta, col_resposta,
              paste(encodeString(niveis, quote = '"'), collapse = ", ")))
  } else if (contingencia) {
    # Os níveis na ordem do as.factor(), a que a tela e a ClaRa usam.
    niveis_de <- function(coluna) if (mcnemar) as.character(item$parametros$niveis) else
      levels(droplevels(as.factor(base_tela[[coluna]])))
    vetor_niveis <- function(coluna) paste0(
      "c(", paste(encodeString(niveis_de(coluna), quote = '"'), collapse = ", "), ")")
    passo_fator <- c(
      if (mcnemar) "  # As duas medidas como fator, com as mesmas categorias, na mesma ordem." else
        "  # Os grupos e as categorias como fator, na ordem em que a Trilha os mostrou.",
      sprintf("  mutate(%s = factor(%s, levels = %s),", col_fator, col_fator, vetor_niveis(fator)),
      sprintf("         %s = factor(%s, levels = %s))", col_resposta, col_resposta, vetor_niveis(resposta)))
  } else {
    grupos <- base_tela[[fator]]
    # Como o as.factor() da tela e da ClaRa: 5, 10, 20, e não "10", "20", "5".
    niveis <- if (is.factor(grupos)) levels(grupos) else levels(as.factor(grupos))
    grupos <- factor(as.character(grupos), levels = niveis)
    contagem <- as.vector(table(grupos))
    medias <- as.vector(tapply(base_tela[[resposta]], grupos, mean, na.rm = TRUE))
    niveis_r <- paste0("c(", paste(encodeString(niveis, quote = '"'), collapse = ", "), ")")
    passo_fator <- if (logistica || de_doses) character() else c(
      sprintf("  # Os %s como fator, na ordem em que a Trilha os mostrou.",
              if (!identical(item$tipo, "anova_dois_fatores")) "grupos" else
                if (grepl("^fatorial", as.character(item$parametros$delineamento %||% "fatorial")))
                  "níveis do primeiro fator" else "tratamentos"),
      sprintf("  mutate(%s = factor(%s, levels = %s))", col_fator, col_fator, niveis_r)
    )
    # Nas parcelas subdivididas, o segundo fator também leva a ordem da tela,
    # quando ela não é a alfabética, que se perderia na planilha.
    segundo <- if (identical(item$tipo, "parcelas_subdivididas")) base_tela[[as.character(item$parametros$fator_b)]]
    if (is.factor(segundo) && !identical(levels(segundo), sort(levels(segundo)))) {
      col_b <- exportacao_nome_clara(as.character(item$parametros$fator_b))
      passo_fator <- c(
        "  # Os dois fatores, com os níveis na ordem em que a Trilha os mostrou.",
        sprintf("  mutate(%s = factor(%s, levels = %s),", col_fator, col_fator, niveis_r),
        sprintf("         %s = factor(%s, levels = c(%s)))", col_b, col_b,
                paste(encodeString(levels(droplevels(segundo)), quote = '"'), collapse = ", ")))
    }
  }
  # Nas contagens, a variável descontada também leva a ordem da tela: a
  # primeira categoria é a de referência na tabela dos coeficientes.
  if (de_contagem) {
    papeis <- c(if (!regressao) fator, item$parametros$ajuste)
    papeis <- papeis[nzchar(papeis)]
    papeis <- papeis[!vapply(base_tela[papeis], is.numeric, logical(1))]
    passo_fator <- if (length(papeis)) exportacao_clara_passo_fatores(base_tela, papeis) else character()
  }
  # Com doses, "0: 3" se lê melhor do que "0 3".
  separador <- if (de_doses) ": " else " "
  # Sem grupos, uma média por medida (na regressão, chamadas resposta e
  # preditor; nas outras, pelo nome da coluna).
  carimbo_numeros <- if (descricao) {
    contadas <- if (multipla) multipla_q$categorias else if (em_r_comum)
      descritas[!vapply(base_tela[descritas], is.numeric, logical(1))] else if (frequencias) descritas[!vapply(base_tela[descritas], is.numeric, logical(1)) |
                                             is.na(as.numeric(item$parametros$amplitude_classe %||% NA))]
    medidas <- setdiff(descritas, contadas)
    contar <- function(coluna) {
      contagens <- table(base_tela[[coluna]])
      if (is.factor(base_tela[[coluna]])) contagens <- contagens[levels(droplevels(base_tela[[coluna]]))]
      c(strwrap(paste0("Contagens de ", coluna, ": ",
                       paste(names(contagens), contagens, collapse = "; "), "."),
                width = 76, initial = "# ", prefix = "#   "),
        "base |>",
        sprintf("  count(%s)", exportacao_nome_clara(coluna)))
    }
    c(if (length(medidas)) exportacao_clara_carimbo_medias(base_tela, medidas, numero, em_lista = multivariada || multipla || superficie || (em_r_comum && length(medidas) > 6L)),
      unlist(lapply(contadas, contar)))
  } else if (sem_grupos && !regressao) {
    exportacao_clara_carimbo_medias(base_tela, medidas, numero)
  } else if (sem_grupos) c(
    strwrap(sprintf("Média de %s: %s; média de %s: %s.",
                    medidas[1], numero(mean(base_tela[[medidas[1]]], na.rm = TRUE)),
                    medidas[2], numero(mean(base_tela[[medidas[2]]], na.rm = TRUE))),
            width = 76, initial = "# ", prefix = "#   "),
    "base |>",
    "  summarise(n = n(),",
    sprintf("            media_%s = mean(%s, na.rm = TRUE)%s", c("resposta", "preditor"),
            vapply(medidas, exportacao_nome_clara, ""), c(",", ")"))
  ) else if (uma_categorica) {
    frequencia <- as.character(item$parametros$frequencia %||% "")
    contada <- length(frequencia) == 1L && nzchar(frequencia)
    pesos <- if (contada) as.numeric(base_tela[[frequencia]]) else rep(1, nrow(base_tela))
    contagens <- tapply(pesos, factor(as.character(base_tela[[resposta]]), levels = niveis), sum, na.rm = TRUE)
    contagens[is.na(contagens)] <- 0
    c(strwrap(paste0("Contagens de ", resposta, ": ",
                     paste(niveis, contagens, collapse = "; "), "."),
              width = 76, initial = "# ", prefix = "#   "),
      if (anyNA(base_tela[[resposta]]))
        "# As linhas com NA aparecem na tabela abaixo, mas não entram na análise.",
      "base |>",
      sprintf("  count(%s%s, .drop = FALSE)", col_resposta,
              if (contada) paste0(", wt = ", exportacao_nome_clara(frequencia)) else ""))
  } else if (contingencia) {
    frequencia <- as.character(item$parametros$frequencia %||% "")
    contada <- length(frequencia) == 1L && nzchar(frequencia)
    pesos <- if (contada) as.numeric(base_tela[[frequencia]]) else rep(1, nrow(base_tela))
    contagens <- tapply(pesos, list(factor(base_tela[[fator]], levels = niveis_de(fator)),
                                    factor(base_tela[[resposta]], levels = niveis_de(resposta))),
                        sum, na.rm = TRUE)
    contagens[is.na(contagens)] <- 0
    por_grupo <- vapply(rownames(contagens), function(g) paste0(
      g, ": ", paste(colnames(contagens), contagens[g, ], collapse = ", ")), character(1))
    c(strwrap(paste0("Contagens de ", resposta, " por ", fator, ". ",
                     paste(por_grupo, collapse = "; "), "."),
              width = 76, initial = "# ", prefix = "#   "),
      if (anyNA(base_tela[c(fator, resposta)]))
        "# As linhas com NA aparecem na tabela abaixo, mas não entram na análise.",
      "base |>",
      sprintf("  count(%s, %s%s, .drop = FALSE)", col_fator, col_resposta,
              if (contada) paste0(", wt = ", exportacao_nome_clara(frequencia)) else ""))
  } else c(
    strwrap(paste0("Contagem por ", fator, ": ",
                   paste0(niveis, separador, contagem, collapse = "; "), "."),
            width = 76, initial = "# ", prefix = "#   "),
    strwrap(paste0("Média de ", resposta, ": ",
                   paste0(niveis, separador, numero(medias), collapse = "; "), "."),
            width = 76, initial = "# ", prefix = "#   "),
    "base |>",
    sprintf("  group_by(%s) |>", col_fator),
    sprintf("  summarise(n = n(), media = mean(%s, na.rm = TRUE))", col_resposta)
  )
  list(item = item, ramo = ramo, receita = receita, cadeia_unica = cadeia_unica,
       soltas = soltas, compartilhada = compartilhada, especificos = especificos,
       passo_fator = passo_fator, carimbo = carimbo_numeros, base_tela = base_tela)
}

# Encadeia blocos de passos, pondo o pipe no fim de cada bloco menos o último.
exportacao_clara_encadear <- function(blocos) {
  blocos <- Filter(length, blocos)
  unlist(lapply(seq_along(blocos), function(k) {
    bloco <- blocos[[k]]
    if (k < length(blocos)) bloco[length(bloco)] <- paste0(bloco[length(bloco)], " |>")
    bloco
  }), use.names = FALSE)
}

exportacao_clara_receita <- function(manifesto, import_info, pipeline, registro_bases,
                                     base_externa, dados_analise, cache_bases) {
  partes <- exportacao_clara_receita_partes(manifesto, import_info, pipeline, registro_bases,
                                            base_externa, dados_analise, cache_bases)
  item <- partes$item
  ramo <- partes$ramo
  receita <- partes$receita
  compartilhada <- partes$compartilhada
  especificos <- partes$especificos
  passo_fator <- partes$passo_fator
  if (partes$cadeia_unica) {
    if (ramo && length(especificos)) {
      registro <- bases_obter(registro_bases, item$base_id)
      nome_ramo <- trimws(registro$nome_amigavel %||% registro$nome_r %||% "")
      especificos <- c(sprintf("  # Ramo%s: o preparo específico desta análise.",
                               if (nzchar(nome_ramo)) paste0(" \"", nome_ramo, "\"") else ""),
                       especificos)
    }
    receita_final <- c(partes$soltas, if (length(compartilhada) || length(especificos) || length(passo_fator))
                         "base <- dados_brutos |>" else "base <- dados_brutos",
                       exportacao_clara_encadear(list(compartilhada, especificos, passo_fator)))
  } else {
    # Preparo com lógica própria: a receita fica como veio e a base sai no fim.
    while (length(receita) && !nzchar(trimws(receita[length(receita)]))) receita <- receita[-length(receita)]
    origem <- if (ramo) "dados" else "base_compartilhada"
    receita_final <- c(receita, "",
                       if (length(passo_fator)) sprintf("base <- %s |>", origem) else sprintf("base <- %s", origem),
                       passo_fator)
  }
  travar <- sprintf("stopifnot(nrow(base) == %dL)", nrow(partes$base_tela))
  carimbo <- c(
    "# 3.2 Conferir com a tela. O carimbo é o que a Trilha mostrou ao exportar.",
    "# O QUE CONFERIR: a tabela calculada pelo R deve repetir o carimbo.",
    sprintf("# Carimbo: %d linhas.", nrow(partes$base_tela)),
    partes$carimbo,
    "",
    "# Se a receita mudar o número de linhas, o Render para aqui.",
    travar
  )
  # Sem nenhum passo (regressão sem tratamentos), a base é a própria planilha.
  sem_passos <- identical(trimws(receita_final[nzchar(trimws(receita_final)) &
                                                 !grepl("^\\s*#", receita_final)]),
                          "base <- dados_brutos")
  script <- c(
    if (sem_passos) c(
      "# 3.1 A receita. Nenhum tratamento foi registrado na Trilha: a base desta",
      "# análise é a própria planilha. Um filtro ou uma correção entraria aqui,",
      "# um passo por linha, com o pipe (|>).") else c(
      "# 3.1 A receita. Da planilha à base desta análise, num só encadeamento:",
      "# cada passo é uma linha, lida de cima para baixo."),
    receita_final, "", carimbo
  )

  # Nos QMDs, a mesma leitura e a mesma receita, sem os comentários.
  sem_comentario <- function(x) x[nzchar(trimws(x)) & !grepl("^\\s*#", x)]
  qmd <- c(
    "# A planilha e a receita de R/analise.R (seções 2 e 3).",
    # Em duas linhas, como no script: a planilha e, abaixo, a aba.
    sprintf('dados_brutos <- read_excel(here("dados", "%s"),', exportacao_nome_planilha(import_info)),
    sprintf('                           sheet = "%s")', exportacao_aba_planilha(import_info)),
    sem_comentario(receita_final),
    travar
  )
  list(script = script, qmd = exportacao_sanitizar_molde(qmd))
}

# O prefixo das rotas ClaRa: a leitura da planilha (seção 2) e a receita
# com o carimbo (seção 3), que exportacao_clara_receita() já deixou pronta
# no manifesto. É o mesmo para todas as análises em ClaRa.
exportacao_clara_prefixo <- function(manifesto, nome_projeto, registro_bases, pipeline,
                                     base_externa, import_info, templates_dir) {
  list(importar = exportacao_clara_importar(import_info),
       preparo = manifesto$clara$script)
}

# ---- Registro do molde ------------------------------------------------------
# Uma entrada por análise migrada: seletor (quando o manifesto usa a árvore
# nova), pasta de templates, pasta dos arquivos de apoio, prefixo do script e
# as três tabelas de marcadores. Adicionar uma análise = criar a pasta de
# templates e registrar uma entrada aqui.
# Os desenhos curtos compartilham a apresentação, mas cada script explica seu teste.
exportacao_t_degrau_marcadores_script <- function(item) {
  p <- item$parametros
  pareado <- identical(item$tipo, "teste_t_paired")
  v1 <- as.character(if (pareado) p$variavel_1 else p$variavel)
  v2 <- as.character(p$variavel_2 %||% "")
  list(TITULO_COMENTARIO = toupper(as.character(item$titulo)),
    VARIAVEL_1_R = encodeString(v1, quote = '"'),
    VARIAVEL_2_R = encodeString(v2, quote = '"'),
    ROTULO_1_R = encodeString(as.character(p$rotulo_1 %||% v1), quote = '"'),
    ROTULO_2_R = encodeString(as.character(p$rotulo_2 %||% v2), quote = '"'),
    MU0 = format(as.numeric(p$media_hipotetica %||% 0), digits = 15, decimal.mark = "."),
    CONFIANCA = format(p$nivel_confianca %||% .95, digits = 15, decimal.mark = "."),
    ALTERNATIVA_R = encodeString(p$alternativa %||% "two.sided", quote = '"'))
}

exportacao_t_degrau_marcadores_qmd <- function(item, manifesto, import_info) {
  globais <- manifesto$secoes_globais %||% list()
  pareado <- identical(item$tipo, "teste_t_paired")
  secao <- function(nome, padrao) {
    texto <- paste(as.character(globais[[nome]] %||% ""), collapse = "\n")
    if (nzchar(trimws(texto))) texto else padrao
  }
  list(
    INTRODUCAO = secao("introducao", c(
      "*Complete a pergunta biológica e acrescente referências do organismo estudado.*",
      if (pareado) "Duas medidas da mesma unidade permitem estudar a diferença entre elas. O teste t pareado analisa a média dessas diferenças."
      else "O teste t de uma amostra compara a média de uma resposta numérica com um valor de referência definido antes da análise.")),
    METODOS = secao("metodos", c(
      "*Descreva origem, local, período, unidades e delineamento. Verifique independência e, no pareado, a correspondência real das medidas.*",
      "O teste t foi executado em R [@rcore2025], com a alternativa e a confiança registradas na Trilha. Os casos incompletos foram excluídos apenas nas medidas necessárias. O efeito padronizado usa o DP da resposta, na amostra única, ou o DP das diferenças, no pareado. O IC do efeito é bilateral por t não central. A interpretação exige examinar normalidade e delineamento [@zar2010].")),
    DISCUSSAO = secao("discussao", "*Compare a magnitude e o IC com a questão biológica. Um p-valor não mede importância prática e não demonstra causalidade. Acrescente estudos do seu tema.*"),
    CONCLUSAO = secao("conclusao", "*Responda à pergunta com a estimativa, sua incerteza e os limites do delineamento. A síntese automática precisa da revisão do pesquisador.*")
  )
}

exportacao_t_degrau_marcadores_readme <- function(item, nome_projeto, import_info) {
  list(TITULO = as.character(item$titulo %||% nome_projeto),
    PROJETO_RPROJ = paste0(nome_projeto, ".Rproj"),
    ARQUIVO_BRUTO = exportacao_nome_planilha(import_info))
}

molde_projeto_registro <- list(
  # Teste t de uma amostra e pareado em ClaRa: comparar_medias() com
  # referencia, ou com antes e depois. Vêm antes dos moldes antigos, que
  # ficam para os registros com fotografia da base (codigo_clara = FALSE).
  teste_t_sem_grupos_clara = molde_clara("teste_t_one_val", "teste_t_sem_grupos_clara",
    seleciona = exportacao_t_sem_grupos_clara_aceita,
    marcadores_script = exportacao_t_sem_grupos_clara_marcadores_script,
    marcadores_qmd = exportacao_t_sem_grupos_clara_marcadores_qmd,
    marcadores_readme = exportacao_t_sem_grupos_clara_marcadores_readme),
  teste_t_one_val = list(
    tipo = "teste_t_one_val", pasta = "teste_t_uma_amostra", apoio = "regressao_linear",
    seleciona = function(manifesto) {
      itens <- manifesto$execucoes %||% list()
      length(itens) == 1L && isTRUE(itens[[1]]$incluir_word) &&
        identical(itens[[1]]$tipo, "teste_t_one_val")
    },
    prefixo = function(manifesto, nome_projeto, registro_bases, pipeline,
                       base_externa, import_info, templates_dir) {
      exportacao_molde_projeto_prefixo_preparo(manifesto, nome_projeto,
        "# TESTE T ", registro_bases, pipeline, base_externa, import_info)
    },
    marcadores_script = exportacao_t_degrau_marcadores_script,
    marcadores_qmd = exportacao_t_degrau_marcadores_qmd,
    marcadores_readme = exportacao_t_degrau_marcadores_readme
  ),
  teste_t_paired = list(
    tipo = "teste_t_paired", pasta = "teste_t_pareado", apoio = "regressao_linear",
    seleciona = function(manifesto) {
      itens <- manifesto$execucoes %||% list()
      length(itens) == 1L && isTRUE(itens[[1]]$incluir_word) &&
        identical(itens[[1]]$tipo, "teste_t_paired")
    },
    prefixo = function(manifesto, nome_projeto, registro_bases, pipeline,
                       base_externa, import_info, templates_dir) {
      exportacao_molde_projeto_prefixo_preparo(manifesto, nome_projeto,
        "# TESTE T ", registro_bases, pipeline, base_externa, import_info)
    },
    marcadores_script = exportacao_t_degrau_marcadores_script,
    marcadores_qmd = exportacao_t_degrau_marcadores_qmd,
    marcadores_readme = exportacao_t_degrau_marcadores_readme
  ),

  # Regressão linear simples em ClaRa: uma reta só, relacionar_variaveis().
  regressao_clara = molde_clara("regressao_linear", "regressao_clara",
    seleciona = exportacao_regressao_clara_aceita,
    marcadores_script = exportacao_regressao_clara_marcadores_script,
    marcadores_qmd = exportacao_regressao_clara_marcadores_qmd,
    marcadores_readme = exportacao_regressao_clara_marcadores_readme),
  # Uma reta por grupo: relacionar_variaveis(grupos = ).
  retas_clara = molde_clara("regressao_linear", "retas_clara",
    seleciona = exportacao_retas_clara_aceita,
    marcadores_script = exportacao_retas_clara_marcadores_script,
    marcadores_qmd = exportacao_retas_clara_marcadores_qmd,
    marcadores_readme = exportacao_retas_clara_marcadores_readme),
  # Correlação em ClaRa: correlacionar().
  correlacao_clara = molde_clara("correlacao", "correlacao_clara",
    seleciona = exportacao_correlacao_clara_aceita,
    marcadores_script = exportacao_correlacao_clara_marcadores_script,
    marcadores_qmd = exportacao_correlacao_clara_marcadores_qmd,
    marcadores_readme = exportacao_correlacao_clara_marcadores_readme),
  # As curvas em ClaRa: modelar_curva().
  curva_clara = molde_clara("curva", "curva_clara",
    seleciona = exportacao_curva_clara_aceita,
    marcadores_script = exportacao_curva_clara_marcadores_script,
    marcadores_qmd = exportacao_curva_clara_marcadores_qmd,
    marcadores_readme = exportacao_curva_clara_marcadores_readme),
  # PCA em ClaRa: explorar_semelhancas().
  pca_clara = molde_clara("pca", "pca_clara",
    seleciona = exportacao_pca_clara_aceita,
    marcadores_script = exportacao_pca_clara_marcadores_script,
    marcadores_qmd = exportacao_pca_clara_marcadores_qmd,
    marcadores_readme = exportacao_pca_clara_marcadores_readme),
  # Agrupamento hierárquico em ClaRa: formar_grupos(metodo = "hierarquico").
  agrupamentos_clara = molde_clara("hca", "agrupamentos_clara",
    seleciona = exportacao_hca_clara_aceita,
    marcadores_script = exportacao_hca_clara_marcadores_script,
    marcadores_qmd = exportacao_hca_clara_marcadores_qmd,
    marcadores_readme = exportacao_hca_clara_marcadores_readme),
  # K-means em ClaRa: formar_grupos(metodo = "kmeans").
  kmeans_clara = molde_clara("kmeans", "kmeans_clara",
    seleciona = exportacao_kmeans_clara_aceita,
    marcadores_script = exportacao_hca_clara_marcadores_script,
    marcadores_qmd = exportacao_hca_clara_marcadores_qmd,
    marcadores_readme = exportacao_hca_clara_marcadores_readme),
  # PCoA e NMDS em ClaRa: explorar_semelhancas(metodo = "pcoa" ou "nmds").
  escalonamentos_clara = molde_clara("escalonamento", "escalonamentos_clara",
    seleciona = exportacao_escalonamento_clara_aceita,
    marcadores_script = exportacao_escalonamento_clara_marcadores_script,
    marcadores_qmd = exportacao_escalonamento_clara_marcadores_qmd,
    marcadores_readme = exportacao_escalonamento_clara_marcadores_readme),
  # PERMANOVA em ClaRa: comparar_perfis().
  permanova_clara = molde_clara("permanova", "permanova_clara",
    seleciona = exportacao_permanova_clara_aceita,
    marcadores_script = exportacao_permanova_clara_marcadores_script,
    marcadores_qmd = exportacao_permanova_clara_marcadores_qmd,
    marcadores_readme = exportacao_permanova_clara_marcadores_readme),
  # Descrição e frequências em ClaRa: descrever_variaveis().
  descricao_clara = molde_clara("estatistica_descritiva", "descricao_clara",
    seleciona = exportacao_descricao_clara_aceita,
    marcadores_script = exportacao_descricao_clara_marcadores_script,
    marcadores_qmd = exportacao_descricao_clara_marcadores_qmd,
    marcadores_readme = exportacao_descricao_clara_marcadores_readme),
  # Regressão logística binária em ClaRa: prever_ocorrencia().
  logistica_clara = molde_clara("regressao_logistica", "logistica_clara",
    seleciona = exportacao_logistica_clara_aceita,
    marcadores_script = exportacao_logistica_clara_marcadores_script,
    marcadores_qmd = exportacao_logistica_clara_marcadores_qmd,
    marcadores_readme = exportacao_logistica_clara_marcadores_readme),
  # Contagens em ClaRa: relacionar_variaveis(familia = ).
  multipla_clara = molde_clara("regressao_multipla", "multipla_clara",
    seleciona = exportacao_multipla_clara_aceita,
    marcadores_script = exportacao_multipla_clara_marcadores_script,
    marcadores_qmd = exportacao_multipla_clara_marcadores_qmd,
    marcadores_readme = exportacao_multipla_clara_marcadores_readme),
  # Superfície de resposta em ClaRa: modelar_superficie().
  superficie_clara = molde_clara("superficie", "superficie_clara",
    seleciona = exportacao_superficie_clara_aceita,
    marcadores_script = exportacao_superficie_clara_marcadores_script,
    marcadores_qmd = exportacao_superficie_clara_marcadores_qmd,
    marcadores_readme = exportacao_superficie_clara_marcadores_readme),
  # Resposta às doses em ClaRa: modelar_doses().
  doses_clara = molde_clara("doses", "doses_clara",
    seleciona = exportacao_doses_clara_aceita,
    marcadores_script = exportacao_doses_clara_marcadores_script,
    marcadores_qmd = exportacao_doses_clara_marcadores_qmd,
    marcadores_readme = exportacao_doses_clara_marcadores_readme),
  contagem_clara = molde_clara("regressao_poisson", "contagem_clara",
    seleciona = exportacao_contagem_clara_aceita,
    marcadores_script = exportacao_contagem_clara_marcadores_script,
    marcadores_qmd = exportacao_contagem_clara_marcadores_qmd,
    marcadores_readme = exportacao_contagem_clara_marcadores_readme),
  # Qui-quadrado de independência em ClaRa: comparar_proporcoes().
  proporcoes_clara = molde_clara("qui_quadrado", "proporcoes_clara",
    seleciona = exportacao_proporcoes_clara_aceita,
    marcadores_script = exportacao_proporcoes_clara_marcadores_script,
    marcadores_qmd = exportacao_proporcoes_clara_marcadores_qmd,
    marcadores_readme = exportacao_proporcoes_clara_marcadores_readme),
  # Uma proporção e aderência em ClaRa: comparar_proporcoes(referencia = ).
  proporcoes_referencia_clara = molde_clara("proporcao_uma", "proporcoes_referencia_clara",
    seleciona = exportacao_referencia_clara_aceita,
    marcadores_script = exportacao_referencia_clara_marcadores_script,
    marcadores_qmd = exportacao_referencia_clara_marcadores_qmd,
    marcadores_readme = exportacao_referencia_clara_marcadores_readme),
  # Duas proporções e McNemar em ClaRa: comparar_proporcoes() com dois grupos
  # e o evento, ou com antes e depois.
  duas_proporcoes_clara = molde_clara("proporcao_duas", "duas_proporcoes_clara",
    seleciona = exportacao_duas_clara_aceita,
    marcadores_script = exportacao_duas_clara_marcadores_script,
    marcadores_qmd = exportacao_duas_clara_marcadores_qmd,
    marcadores_readme = exportacao_duas_clara_marcadores_readme),
  # Wilcoxon pareado em ClaRa: comparar_medianas() com antes e depois.
  medianas_pareadas_clara = molde_clara("wilcoxon_pareado", "medianas_pareadas_clara",
    seleciona = exportacao_wilcoxon_clara_aceita,
    marcadores_script = exportacao_wilcoxon_clara_marcadores_script,
    marcadores_qmd = exportacao_wilcoxon_clara_marcadores_qmd,
    marcadores_readme = exportacao_wilcoxon_clara_marcadores_readme),
  # Medidas repetidas e Friedman em ClaRa: comparar_medias() e
  # comparar_medianas() com individuo.
  repetidas_clara = molde_clara("anova_medidas_repetidas", "repetidas_clara",
    seleciona = function(manifesto) exportacao_repetidas_clara_aceita(manifesto, "anova_medidas_repetidas"),
    marcadores_script = exportacao_repetidas_clara_marcadores_script,
    marcadores_qmd = exportacao_repetidas_clara_marcadores_qmd,
    marcadores_readme = exportacao_repetidas_clara_marcadores_readme),
  friedman_clara = molde_clara("friedman", "friedman_clara",
    seleciona = function(manifesto) exportacao_repetidas_clara_aceita(manifesto, "friedman"),
    marcadores_script = exportacao_repetidas_clara_marcadores_script,
    marcadores_qmd = exportacao_repetidas_clara_marcadores_qmd,
    marcadores_readme = exportacao_repetidas_clara_marcadores_readme),
  # Subamostras em ClaRa: comparar_medias() com unidade.
  subamostras_clara = molde_clara("anova_mista_subamostras", "subamostras_clara",
    seleciona = exportacao_subamostras_clara_aceita,
    marcadores_script = exportacao_subamostras_clara_marcadores_script,
    marcadores_qmd = exportacao_subamostras_clara_marcadores_qmd,
    marcadores_readme = exportacao_subamostras_clara_marcadores_readme),
  # Variâncias em ClaRa: uma, contra a referência, ou duas (comparar_variancias()).
  variancias_clara = molde_clara("teste_f_variancias", "variancias_clara",
    seleciona = exportacao_variancias_clara_aceita,
    marcadores_script = exportacao_variancias_clara_marcadores_script,
    marcadores_qmd = exportacao_variancias_clara_marcadores_qmd,
    marcadores_readme = exportacao_variancias_clara_marcadores_readme),
  # Parcelas subdivididas em ClaRa: comparar_fatores() com parcela.
  parcelas_clara = molde_clara("parcelas_subdivididas", "parcelas_clara",
    seleciona = exportacao_parcelas_clara_aceita,
    marcadores_script = exportacao_parcelas_clara_marcadores_script,
    marcadores_qmd = exportacao_parcelas_clara_marcadores_qmd,
    marcadores_readme = exportacao_parcelas_clara_marcadores_readme),
  # Medianas em ClaRa: o Mann-Whitney e o Kruskal-Wallis (comparar_medianas()).
  medianas_clara = molde_clara("mann_whitney", "medianas_clara",
    seleciona = exportacao_medianas_clara_aceita,
    marcadores_script = exportacao_medianas_clara_marcadores_script,
    marcadores_qmd = exportacao_medianas_clara_marcadores_qmd,
    marcadores_readme = exportacao_medianas_clara_marcadores_readme),
  # ANCOVA em ClaRa: comparar_medias() com covariavel.
  ancova_clara = molde_clara("ancova", "ancova_clara",
    seleciona = exportacao_ancova_clara_aceita,
    marcadores_script = exportacao_ancova_clara_marcadores_script,
    marcadores_qmd = exportacao_ancova_clara_marcadores_qmd,
    marcadores_readme = exportacao_ancova_clara_marcadores_readme),
  # Fatorial em ClaRa: fatorial e fatorial em blocos (comparar_fatores()).
  fatorial_clara = molde_clara("anova_dois_fatores", "fatorial_clara",
    seleciona = exportacao_fatorial_clara_aceita,
    marcadores_script = exportacao_fatorial_clara_marcadores_script,
    marcadores_qmd = exportacao_fatorial_clara_marcadores_qmd,
    marcadores_readme = exportacao_fatorial_clara_marcadores_readme),
  # Experimentos em ClaRa: DBC e DQL (comparar_medias() com blocos ou com
  # linhas e colunas).
  experimento_clara = molde_clara("anova_dois_fatores", "experimento_clara",
    seleciona = exportacao_experimento_clara_aceita,
    marcadores_script = exportacao_experimento_clara_marcadores_script,
    marcadores_qmd = exportacao_experimento_clara_marcadores_qmd,
    marcadores_readme = exportacao_experimento_clara_marcadores_readme),
  # Teste t em ClaRa: o teste t de duas amostras e a ANOVA com dois grupos.
  # Vem antes das entradas da ANOVA e do teste t, para aceitar primeiro.
  teste_t_clara = molde_clara("teste_t_two_ind", "teste_t_clara",
    seleciona = exportacao_teste_t_clara_aceita,
    marcadores_script = exportacao_teste_t_clara_marcadores_script,
    marcadores_qmd = exportacao_teste_t_clara_marcadores_qmd,
    marcadores_readme = exportacao_teste_t_clara_marcadores_readme),
  # Vem antes da entrada da ANOVA: quando o pesquisador escolhe a ClaRa e a
  # análise é a ANOVA clássica, esta entrada é a primeira a aceitar.
  anova_clara = molde_clara("anova_um_fator", "anova_clara",
    seleciona = exportacao_anova_clara_aceita,
    marcadores_script = function(item) c(exportacao_anova_clara_marcadores(item),
      list(CHAMADA_COMPARAR = exportacao_anova_clara_chamada(item, "script"),
           FIGURA_PRINCIPAL = exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, "script"))),
    marcadores_qmd = exportacao_anova_clara_marcadores_qmd,
    marcadores_readme = exportacao_anova_clara_marcadores_readme)
)

# Procedimentos por execução no relatório integrado. O texto descreve as
# escolhas registradas, sem inferir delineamento ou resultados pela planilha.
exportacao_metodos_por_analise <- function(manifesto) {
  incluidas <- Filter(function(x) isTRUE(x$incluir_word), manifesto$execucoes %||% list())
  linhas <- character()
  for (item in incluidas) {
    p <- item$parametros %||% list()
    conf <- p$nivel_confianca %||% .95
    percentual <- format(100 * conf, trim = TRUE, decimal.mark = ",")
    alfa <- format(1 - conf, trim = TRUE, decimal.mark = ",")
    texto <- NULL
    if (identical(item$tipo, "teste_t_two_ind")) {
      metodo <- if (isTRUE(p$variancias_iguais)) "de Student, assumindo variâncias iguais" else "de Welch, sem assumir variâncias iguais"
      hipotese <- switch(p$alternativa %||% "two.sided",
        greater = "unilateral (a média do primeiro nível do grupo maior que a do segundo)",
        less = "unilateral (a média do primeiro nível do grupo menor que a do segundo)",
        "bilateral (médias diferentes)")
      texto <- paste0(
        "As médias de `", p$resposta, "` foram comparadas entre os dois níveis de `", p$grupo,
        "` pelo teste t ", metodo, ", com hipótese alternativa ", hipotese,
        ", nível de significância de ", alfa, " e confiança de ", percentual,
        "%. A diferença de médias segue a ordem dos níveis do grupo registrada no script. ",
        "Foram apresentados a estatística t, os graus de liberdade, o p-valor e o intervalo de confiança da diferença. ",
        "A normalidade dentro dos grupos foi examinada pelo teste de Shapiro-Wilk e a igualdade de variâncias pelo teste de Levene, quando calculáveis. ",
        "Levene complementa a avaliação dos pressupostos; o método aplicado segue a escolha registrada. A independência das observações deve ser fundamentada no delineamento.")
    } else if (identical(item$tipo, "regressao_linear") &&
               identical(p$tipo_modelo %||% "linear", "linear")) {
      grupos <- isTRUE(p$regressao_por_grupo) && nzchar(p$grupo %||% "")
      texto <- paste0(
        "A relação entre `", p$resposta, "` (resposta) e `", p$preditor,
        "` (preditor) foi analisada por regressão linear simples, ajustada por mínimos quadrados ordinários",
        if (grupos) paste0(", separadamente para cada nível de `", p$grupo, "`") else " em um ajuste global",
        ". Foram apresentados intercepto, inclinação e R²", if (grupos) " de cada ajuste" else " do ajuste",
        "; a hipótese de inclinação nula foi examinada pelo teste t com nível de significância de ", alfa,
        ". A normalidade dos resíduos foi examinada pelo teste de Shapiro-Wilk, quando calculável",
        if (grupos) ", em cada ajuste" else "",
        ". A interpretação também exige avaliar linearidade, homogeneidade da variância e independência pelo delineamento. ",
        if (grupos) "As retas separadas descrevem as relações em cada grupo; esse procedimento não testa a igualdade das inclinações." else
          "Observações influentes devem ser conferidas no contexto do estudo antes de qualquer exclusão.")
    }
    linhas <- c(linhas, paste0("### ", item$titulo), "",
      if (is.null(texto)) "<!-- Descreva o procedimento desta análise conforme as escolhas do script, seus pressupostos e a pergunta do estudo. -->" else texto, "")
  }
  linhas
}

# Sugestões entram apenas nas seções vazias de um relatório com uma reta.
# Não inferimos local, período, unidade amostral ou causalidade a partir da planilha.
exportacao_textos_regressao <- function(item, import_info = list()) {
  p <- item$parametros
  rotulo <- function(nome, padrao) {
    if (nzchar(trimws(nome %||% ""))) nome else padrao
  }
  resposta <- rotulo(p$rotulo_resposta, p$resposta)
  preditor <- rotulo(p$rotulo_preditor, p$preditor)
  ic <- format(100 * (p$nivel_confianca %||% .95), trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - (p$nivel_confianca %||% .95), trim = TRUE, decimal.mark = ",")
  barbo <- identical(import_info$source, "package") &&
    identical(import_info$package_dataset, "morfometria_barbo")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      if (barbo) {
        paste0("A forma corporal dos peixes pode ser descrita pela relação entre suas medidas morfométricas. No conjunto `morfometria_barbo`, ", exportacao_pacote_dados(import_info), ", as medidas de *Barbus petenyi* já foram corrigidas alometricamente pelo comprimento padrão. Assim, a pergunta se refere à associação entre medidas de forma corporal, e não à velocidade de crescimento dos peixes. O conjunto é um recorte didático de dados disponibilizados no Mendeley Data [@takacs2022].")
      } else {
        "Na pesca e na aquicultura, estudar a relação entre duas medidas ajuda a formular perguntas sobre os organismos e os sistemas de produção. Uma regressão linear simples descreve como o valor médio de uma resposta varia ao longo de um preditor. A interpretação biológica depende da origem dos dados e de como as observações foram obtidas."
      }, "",
      sprintf("Neste estudo, investigou-se a associação entre %s e %s. O objetivo foi estimar a direção e a magnitude dessa associação, quantificar sua incerteza e avaliar se uma reta representa adequadamente a relação na faixa observada.", resposta, preditor)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade amostral, as unidades de medida e os critérios de seleção. Não declare independência sem conferir o delineamento.*", "",
      if (barbo) paste0("Utilizou-se o recorte `morfometria_barbo` ", exportacao_pacote_dados(import_info), ". A base de origem reúne indivíduos de cinco populações; filtros e exclusões aplicados neste projeto devem ser descritos. As medidas já corrigidas pelo tamanho foram mantidas nessa escala. Uma reta conjunta descreve a associação no conjunto analisado e não separa relações dentro de cada população de diferenças entre populações.") else NULL, "",
      sprintf("Ajustou-se uma regressão linear simples por mínimos quadrados ordinários, com %s como resposta e %s como preditor. Foram utilizados os pares completos dessas duas variáveis, com registro das exclusões por dados ausentes. Estimaram-se o intercepto e a inclinação, seus erros padrão e intervalos de confiança de %s%%. A hipótese de inclinação nula foi avaliada pelo teste t, com nível de significância de %s. O ajuste foi descrito por R², R² ajustado e teste F global.", resposta, preditor, ic, alfa), "",
      "A adequação da reta foi examinada por resíduos versus valores ajustados, procurando curvatura e mudanças de dispersão. A normalidade dos erros foi examinada por gráfico Q-Q e teste de Shapiro-Wilk, quando calculável; a constância da variância, pelo teste de Breusch-Pagan. A influência das observações foi investigada pela distância de Cook e pela alavancagem em conjunto com os resíduos padronizados. Esses diagnósticos orientam a investigação dos dados e não constituem regras automáticas de exclusão [@fox2019; @zuur2010].", "",
      if (isTRUE(p$avaliar_autocorrelacao))
        "A autocorrelação foi examinada pelo teste de Durbin-Watson e pelos resíduos na ordem informada. Essa leitura depende de as linhas representarem uma sequência real de coleta, a ser descrita pelo pesquisador; o teste não estabelece independência entre unidades amostrais."
      else "O teste de Durbin-Watson não foi aplicado, pois não foi indicada uma ordem real de coleta. A independência deve ser justificada pela unidade amostral e pelo delineamento, considerando repetições do mesmo indivíduo e agrupamentos por tanque, rio ou população."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: compare a magnitude e o intervalo de confiança da inclinação com estudos do mesmo organismo e na mesma escala. Explique a plausibilidade biológica, os sinais encontrados nos diagnósticos e os limites da amostragem. Inclua as referências consultadas.*", "",
      if (barbo) "Neste exemplo, uma associação entre medidas corrigidas descreve covariação da forma corporal. Ela não demonstra crescimento individual nem um mecanismo causal. Como a base reúne cinco populações, diferenças entre elas podem contribuir para a associação conjunta. A sobreposição de tamanhos não elimina essa possibilidade nem comprova independência; confira a dispersão por população e o delineamento antes de generalizar." else
        "Uma associação estatística, mesmo com R² elevado, não demonstra que alterar o preditor causará uma mudança na resposta. Considere fatores não incluídos no modelo, erros de medição e dependência entre observações. O intervalo ao redor da reta descreve a incerteza da resposta média; ele não representa a dispersão esperada de um peixe individual."),
    conclusao = c(
      "*Sugestão de redação: retome a pergunta da introdução e revise esta síntese depois de examinar os diagnósticos. Acrescente a implicação biológica que o delineamento permite sustentar.*", "",
      "`r texto_conclusao`", "",
      if (barbo) "Para o barbo, a interpretação se restringe às medidas de forma corrigidas pelo tamanho e à composição populacional da amostra analisada." else NULL)
  )
}

# Sugestões entram apenas nas seções que o pesquisador deixou vazias na
# Comunicação. Não inferimos local, período, unidade amostral nem causalidade.
exportacao_textos_anova <- function(item) {
  p <- item$parametros
  rotulo <- function(x, padrao) {
    x <- as.character(x %||% "")
    if (nzchar(trimws(x))) x else padrao
  }
  resposta <- rotulo(p$rotulo_y, as.character(p$resposta %||% "a resposta"))
  fator <- rotulo(p$rotulo_x, as.character(p$fator %||% "o fator"))
  ic <- format(100 * (p$nivel_confianca %||% .95), trim = TRUE, decimal.mark = ",")
  alfa <- format(1 - (p$nivel_confianca %||% .95), trim = TRUE, decimal.mark = ",")
  list(
    introducao = c(
      "*Sugestão de redação: adapte a pergunta e acrescente referências do seu tema antes de compartilhar o relatório.*", "",
      "Na pesca e na aquicultura, comparar grupos é uma das perguntas mais frequentes: rações, densidades, espécies, locais ou épocas. A análise de variância de um fator avalia se a média de uma resposta numérica difere entre os grupos definidos por um fator.", "",
      sprintf("Neste estudo, comparou-se %s entre os grupos de %s. O objetivo foi verificar se as médias diferem, identificar quais grupos se separam e estimar a magnitude dessa diferença.", resposta, fator)),
    metodos = c(
      "*Sugestão de redação: complete a origem dos dados, o período, o local, a unidade experimental, as unidades de medida e os critérios de seleção. Não declare independência sem conferir o delineamento.*", "",
      sprintf("A comparação de %s entre os grupos de %s usou análise de variância de um fator, com as funções de base do R [@rcore2025]. Foram utilizados os casos com resposta e grupo preenchidos. Os intervalos de confiança das médias e das comparações foram de %s%%, e adotou-se nível de significância de %s [@zar2010].", resposta, fator, ic, alfa), "",
      "A homogeneidade das variâncias foi avaliada pelo teste de Levene, do pacote `car` [@fox2019], e a normalidade dos resíduos pelo teste de Shapiro-Wilk, ambos acompanhados dos gráficos de resíduos. A ANOVA clássica usa Tukey; Welch usa Games-Howell. A escolha registrada em `R/analise.R` e sua justificativa aparecem no relatório. As letras resumem os p-valores ajustados no alfa adotado, preservando os nomes dos grupos. As figuras foram construídas com o `ggplot2` [@wickham2016]. Na clássica, o efeito é descrito por η² e ω²; no Welch, usa-se uma conversão aproximada do F em ω², com IC bilateral também aproximado [@effectsizeConversao]."),
    discussao = c(
      "*Sugestão para desenvolver a discussão: comente quais grupos se separam, o tamanho das diferenças e a leitura à luz do fenômeno investigado. Compare com estudos do mesmo organismo e inclua as referências consultadas.*", "",
      "O p-valor expressa a compatibilidade dos dados com a hipótese nula; o tamanho de efeito descreve a magnitude da associação. A importância prática depende do contexto do estudo. O teste descreve diferenças entre os grupos; a atribuição de causa depende do delineamento e de como os dados foram obtidos."),
    conclusao = c(
      "*Sugestão de redação: responda ao objetivo em poucas frases, considerando a magnitude das diferenças, a incerteza e os limites do delineamento. Não acrescente resultados que não tenham sido apresentados.*")
  )
}

exportacao_qmd_regressao <- function(item, raiz) {
  chunk <- function(nome, opcoes = "#| output: false", prefixo = "") {
    exportacao_casca_chunk(paste0(prefixo, raiz, "-", nome),
      fontes = paste0(raiz, "-", nome), opcoes = opcoes)
  }
  linhas <- c(paste0("## ", item$titulo), "",
    sprintf("Base utilizada: `%s`.", item$base_objeto), "",
    exportacao_casca_chunk(paste0(raiz, "-carregar-base"), opcoes = "#| output: false"),
    chunk("configurar"), chunk("preparar"), chunk("modelo"),
    chunk("pressupostos"), chunk("texto"), "")
  if ("pressupostos" %in% item$saidas_word) linhas <- c(linhas,
    ':::: {.content-visible when-format="html"}', "### Leitura dos pressupostos", "",
    "Um p-valor acima do nível de significância não comprova o pressuposto. Leia os testes junto aos gráficos e ao delineamento.", "",
    exportacao_casca_chunk(paste0(raiz, "-mostrar-pressupostos")), "::::", "")
  linhas <- c(linhas,
    ':::: {.content-visible when-format="html"}', "### Diagnóstico do modelo", "",
    "**Linearidade e variância.** Procure curvatura e formato de funil nos resíduos versus ajustados.", "",
    chunk("diagnostico-variancia", c(
      '#| fig-cap: "Resíduos versus valores ajustados. Curvatura sugere que a reta não descreve bem a média; formato de funil sugere variância não constante."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "",
    "**Normalidade.** No gráfico Q-Q, procure desvios sistemáticos da reta, sobretudo nas caudas.", "",
    chunk("diagnostico-normalidade", c(
      '#| fig-cap: "Gráfico Q-Q dos resíduos padronizados. Desvios sistemáticos da reta, sobretudo nas caudas, pedem investigação."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "",
    "**Independência.** Confira a unidade amostral, medidas repetidas e a ordem de coleta. O gráfico de ordem e Durbin-Watson só são executados quando essa ordem foi confirmada no roteiro.", "",
    chunk("diagnostico-ordem", c(
      '#| fig-cap: "Resíduos na ordem das linhas utilizadas. Só se lê como sequência de coleta quando essa ordem for real no delineamento."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "",
    "**Influência (complementar).** Cook destaca observações que merecem conferência. A linha 4/n não autoriza excluir dados automaticamente. Os números identificam linhas da base preparada, antes de retirar pares incompletos.", "",
    chunk("diagnostico-influencia", c(
      '#| fig-cap: "Distância de Cook por observação. A linha tracejada marca 4/n, uma referência de triagem e não um teste de hipótese."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "",
    "**Alavancagem e resíduos.** Um peixe com valor extremo do preditor pode ter grande alavancagem mesmo com resíduo pequeno. Leia este gráfico junto com Cook. As linhas de referência (2p/n, com p parâmetros incluindo o intercepto, e resíduos em ±2) servem apenas para triagem; os rótulos indicam linhas da base que merecem conferência [@nistdiagnosticos].", "",
    chunk("diagnostico-alavancagem", c(
      '#| fig-cap: "Resíduos padronizados versus alavancagem. Rótulos identificam linhas sinalizadas por alavancagem, resíduo ou Cook; não são uma decisão de exclusão."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "",
    "**Como decidir o próximo passo.** Curvatura pede revisar a forma da relação; um funil pede revisar a variância. Valores sinalizados pedem conferir digitação, medição e contexto, e justificar uma análise de sensibilidade quando necessária. Medidas repetidas ou peixes agrupados podem exigir um modelo que represente essa dependência. Não tente resolver esses problemas apenas acumulando testes [@zuur2010].", "",
    "Na reta simples com intercepto e um preditor, o teste F global e o teste t bilateral da inclinação avaliam a mesma hipótese (F = t²). Não é necessário acrescentar Pearson para confirmar o resultado, nem VIF, que se refere à colinearidade entre múltiplos preditores. Testes adicionais de falta de ajuste dependem do delineamento; não são uma exigência automática deste roteiro.", "::::", "")
  linhas <- c(linhas, "### Resultados finais", "")
  if ("narrativa" %in% item$saidas_word) linhas <- c(linhas,
    exportacao_nota("Sugestão para os Resultados: apresente a associação e sua incerteza após conferir os diagnósticos. Os números abaixo são recalculados no Render; revise a interpretação, sem copiá-los como valores fixos."),
    "`r texto_resultados`", "", "`r texto_pressupostos`", "", "`r alerta_pressupostos`", "")
  if ("tabela" %in% item$saidas_word) linhas <- c(linhas,
    chunk("tabela", '#| tbl-cap: "Coeficientes da regressão linear simples, erros padrão e intervalos de confiança."', "tbl-"),
    chunk("metricas", '#| tbl-cap: "Métricas de ajuste da regressão linear simples."', "tbl-"), "")
  if ("grafico" %in% item$saidas_word) linhas <- c(linhas,
    chunk("grafico", c('#| fig-cap: "Reta ajustada e intervalo de confiança da resposta média. O nível de confiança é definido no roteiro."',
      "#| fig-width: 6", "#| fig-height: 4"), "fig-"), "")

  linhas
}


exportacao_gerar_script <- function(manifesto, nome_projeto = "projeto",
                                    registro_bases = list(), pipeline = list(),
                                    base_externa = NULL, import_info = list(),
                                    templates_dir = "templates") {
  manifesto <- exportacao_sem_execucoes_repetidas(manifesto)
  if (exportacao_anova_simples(manifesto)) {
    return(exportacao_modelo_anova("analise.R", manifesto, import_info, templates_dir,
                                    pipeline, registro_bases, base_externa))
  }
  linhas <- c(
    exportacao_cabecalho_script(nome_projeto),
    exportacao_trecho_instalar(),
    "",
    exportacao_trecho_pacotes(),
    "",
    exportacao_trecho_importar(import_info),
    "",
    exportacao_preparo_sem_funcao_data(
      exportacao_trecho_tratar(pipeline, base_externa, import_info = import_info)),
    exportacao_trecho_carregar_base(),
    "",
    ""
  )
  incluidas <- manifesto$execucoes %||% list()
  raizes <- exportacao_raizes_chunk(manifesto$execucoes %||% list())
  for (item in incluidas) {
    raiz <- if (item$id %in% names(raizes)) unname(raizes[[item$id]]) else
      exportacao_slug_chunk(item$id, "analise")
    variavel <- exportacao_nome_resultado(raiz)
    if (identical(item$tipo, "anova_um_fator")) {
      linhas <- c(linhas, paste0("# ", item$titulo),
        if (!isTRUE(item$incluir_word)) "# Para estudo: execução não incluída no relatório.",
        if (identical(item$base_tipo, "derivada")) exportacao_trecho_base(item, raiz, registro_bases),
        exportacao_anova_trechos(item, raiz, import_info, templates_dir)$script)
      next
    }
    if (exportacao_regressao_simples(item)) {
      linhas <- c(linhas,
        "# ========================================================================",
        paste0("# REGRESSÃO LINEAR SIMPLES — ", item$titulo),
        "# ========================================================================",
        "# Percurso: conferir a base -> ajustar -> diagnosticar -> apresentar.",
        "# Cada tabela, gráfico e texto tem um nome para ser consultado no R.",
        "",
        if (!isTRUE(item$incluir_word)) "# Para estudo: execução não incluída no relatório.",
        exportacao_trecho_base(item, raiz, registro_bases),
        exportacao_trecho_carregar_base(item, raiz),
        exportacao_regressao_trechos(item, raiz, templates_dir), "",
        exportacao_marcador(paste0(raiz, "-mostrar-pressupostos")),
        "flextable_ocean(tabela_pressupostos)", "")
      next
    }
    linhas <- c(
      linhas,
      sprintf("# ============================================================================"),
      sprintf("# %s", item$titulo),
      if (!isTRUE(item$incluir_word)) "# Para estudo: esta execução não foi incluída no relatório.",
      sprintf("# ============================================================================"),
      "",
      exportacao_trecho_base(item, raiz, registro_bases),
      exportacao_trecho_carregar_base(item, raiz),
      "",
      exportacao_trecho_analise(item, raiz),
      "",
      exportacao_trecho_resultado(item, raiz, variavel),
      ""
    )
    componentes <- item$saidas_word
    if (identical(item$tipo, "teste_t_two_ind")) componentes <- unique(c(componentes,
      setdiff(names(exportacao_figuras_estudo_t), "grafico_influencia")))
    if (identical(item$tipo, "regressao_linear")) componentes <- unique(c(componentes,
      setdiff(names(exportacao_figuras_estudo_t), "grafico_caixa")))
    for (componente in componentes) {
      linhas <- c(
        linhas,
        exportacao_trecho_componente(variavel, item$id, componente,
                                     raiz_chunk = raiz, tipo = item$tipo, execucao = item),
        ""
      )
    }
  }
  c(
    linhas,
    exportacao_marcador("fim-do-codigo"),
    "# (nada além daqui entra no relatório)"
  )
}

# ---- O relatório: relatorios/relatorio.qmd ------------------------------------
# O texto e as cascas dos chunks. Os corpos são preenchidos a partir do script
# por atualizar_codigo(), em exportacao_criar_projeto(). Os comentários HTML
# (<!-- -->) não saem em nenhuma das duas saídas: são a camada didática sobre
# programação literária, para quem está lendo o fonte. O R se explica no
# script; aqui se explica a organização do documento.

exportacao_nota <- function(...) {
  texto <- c(...)
  c(paste0("<!-- ", texto[1]), if (length(texto) > 1) paste0("     ", texto[-1]), "-->")
}

exportacao_yaml_qmd <- function(titulo_projeto, globais = list()) {
  identificacao <- exportacao_identificacao_documento(
    globais, titulo_projeto, "Projeto R exportado pela Trilha"
  )
  c(
    "---",
    paste0("title: ", exportacao_yaml_texto(identificacao$titulo)),
    paste0("subtitle: ", exportacao_yaml_texto(identificacao$subtitulo)),
    identificacao$autores_yaml,
    "date: today",
    "date-format: \"D [de] MMMM [de] YYYY\"",
    "lang: pt-BR",
    "bibliography: referencias.bib",
    "csl: abnt.csl",
    "crossref:",
    "  # Usa “Tabela 1 – ...” em vez de “Tabela 1: ...”, conforme a ABNT.",
    "  title-delim: \" – \"",
    "format:",
    "  # 1. Word: relatório para o leitor, somente com texto, tabelas e figuras.",
    "  docx:",
    "    # Modelo de página com aparência de artigo, o mesmo da Trilha.",
    "    reference-doc: custom-reference.docx",
    "    toc: false",
    "    number-sections: true",
    "    fig-width: 4.9",
    "    fig-height: 3.0",
    "    fig-dpi: 300",
    "    fig-align: center",
    "  # 2. HTML: caderno com código recolhido, para quem quer ver como se fez.",
    "  html:",
    "    format-links: false",
    "    # Cores e fontes do ecossistema EAPA.",
    "    theme: [cosmo, ocean.scss]",
    "    title-block-banner: \"#0F3B5F\"",
    "    title-block-banner-color: \"white\"",
    "    toc: true",
    "    toc-location: left",
    "    toc-depth: 2",
    "    toc-title: \"Neste caderno\"",
    "    number-sections: true",
    "    # Um único arquivo HTML, fácil de compartilhar.",
    "    embed-resources: true",
    "    # Exibe o código, recolhido; o menu no canto mostra ou esconde tudo.",
    "    echo: true",
    "    code-fold: true",
    "    code-summary: \"Código\"",
    "    code-tools: true",
    "    code-copy: true",
    "    df-print: kable",
    "    fig-width: 5.2",
    "    fig-height: 3.2",
    "    fig-align: center",
    "    smooth-scroll: true",
    "execute:",
    "  # No Word, apresenta os resultados sem exibir o código.",
    "  echo: false",
    "  warning: false",
    "  message: false",
    "editor_options:",
    "  chunk_output_type: console",
    "---",
    ""
  )
}

exportacao_gerar_qmd <- function(manifesto, titulo_projeto = "Relatório de análise",
                                 registro_bases = list(), pipeline = list(),
                                 base_externa = NULL, import_info = list(),
                                 templates_dir = "templates") {
  manifesto <- exportacao_sem_execucoes_repetidas(manifesto)
  if (exportacao_anova_simples(manifesto)) {
    return(exportacao_modelo_anova("relatorio.qmd", manifesto, import_info, templates_dir,
                                    pipeline, registro_bases, base_externa))
  }
  globais <- manifesto$secoes_globais %||% list()
  planilha <- exportacao_nome_planilha(import_info)
  incluidas <- Filter(function(x) isTRUE(x$incluir_word), manifesto$execucoes %||% list())
  sugestoes <- if (length(incluidas) == 1L && exportacao_regressao_simples(incluidas[[1]]))
    exportacao_textos_regressao(incluidas[[1]], import_info) else list()
  texto_ou_lembrete <- function(texto, lembrete, secao) {
    if (nzchar(trimws(texto %||% ""))) texto else
      sugestoes[[secao]] %||% exportacao_nota(lembrete)
  }

  linhas <- c(
    exportacao_yaml_qmd(titulo_projeto, globais),
    exportacao_nota(
      "GUIA DE LEITURA DESTE ARQUIVO",
      "Este é um documento de programação literária: texto e código no mesmo",
      "arquivo, na ordem em que a análise é pensada. Na seta do Render, escolha",
      "Word, para o leitor, ou HTML, para o caderno do pesquisador. O HTML é para",
      "quem quer ver o código. Comentários como este não saem em nenhum dos dois.",
      "",
      "O código dos chunks é copiado de R/analise.R, onde mora com as",
      "explicações. Aqui ele aparece limpo, e a primeira linha de cada chunk",
      "(# fonte: ...) diz de quais trechos do script ele veio. Edita-se o",
      "código lá, nunca aqui; depois, roda-se o chunk `atualizar`.",
      "",
      "As opções #| no começo de cada chunk dizem ao Quarto o que fazer com ele:",
      "  include: false  roda, mas não mostra nem código nem resultado;",
      "  output: false   roda e esconde o resultado (o código aparece no HTML);",
      "  eval: false     não roda no Render, só fica para leitura;",
      "  results: asis   o resultado é markdown pronto (tabelas e narrativa)."
    ),
    "",
    "```{r}",
    "#| label: codigo-do-script",
    "#| include: false",
    "# Conferência, no Render: para se o código daqui estiver diferente do que",
    "# está em R/analise.R, para o relatório nunca sair desatualizado.",
    "source(here::here(\"R\", \"funcoes.R\"))",
    "conferir_codigo()",
    "```",
    "",
    "```{r}",
    "#| label: atualizar",
    "#| eval: false",
    "# Editou R/analise.R? Rode este chunk (Ctrl+Shift+Enter). Ele traz o código",
    "# novo, sem os comentários, para dentro dos chunks abaixo. Não roda no Render.",
    "source(here::here(\"R\", \"funcoes.R\"))",
    "atualizar_codigo()",
    "```",
    "",
    exportacao_nota(
      "Os dois chunks abaixo preparam o terreno e não aparecem em nenhuma saída",
      "(include: false). O `instalar` roda uma vez, em computador novo; o",
      "`pacotes` roda a cada Render."
    ),
    exportacao_casca_chunk("instalar", opcoes = c("#| include: false", "#| eval: false")),
    "",
    exportacao_casca_chunk("pacotes", opcoes = "#| include: false"),
    "",
    "# Introdução",
    "",
    texto_ou_lembrete(
      globais$introducao,
      "Escreva aqui a introdução: o contexto, a pergunta e por que ela importa.", "introducao"
    ),
    "",
    "# Material e métodos",
    "",
    "## Os dados",
    "",
    sprintf("A entrada original está em `dados/brutos/%s`. A receita de importação e preparo está em `R/analise.R`, para estudo e conferência; este relatório usa as bases preparadas em RDS.", planilha),
    "",
    exportacao_nota(
      "Um chunk de trabalho: roda no Render, mas o leitor do Word vê só o",
      "parágrafo acima (output: false). No caderno HTML o código aparece,",
      "recolhido. É o padrão de todo chunk que prepara sem apresentar."
    ),
    exportacao_casca_chunk("carregar-compartilhada", opcoes = "#| output: false"),
    "",
    "## Preparo dos dados",
    "",
    "As operações estruturais e a Trilha de Preparo foram conferidas na exportação. O script permite refazê-las e comparar os dados com a base compartilhada salva. Alterar a receita não altera os RDS automaticamente: confira e salve as bases antes de renderizar com o novo preparo.",
    "",
    "Cada análise lê sua base compartilhada ou derivada já preparada, sem repetir os tratamentos no relatório.",
    "",
    "## Análise dos dados",
    "",
    texto_ou_lembrete(
      globais$metodos,
      "Descreva aqui os métodos: o que cada análise testa e a que nível de significância.", "metodos"
    ),
    "",
    exportacao_metodos_por_analise(manifesto),
    "",
    "# Resultados",
    ""
  )

  incluidas <- Filter(function(x) isTRUE(x$incluir_word), manifesto$execucoes %||% list())
  if (!length(incluidas)) {
    linhas <- c(linhas, "*Nenhuma execução foi selecionada para o relatório.*", "")
  }
  raizes <- exportacao_raizes_chunk(manifesto$execucoes %||% list())
  primeira <- TRUE
  for (item in incluidas) {
    raiz <- if (item$id %in% names(raizes)) unname(raizes[[item$id]]) else
      exportacao_slug_chunk(item$id, "analise")
    # O objeto do resultado leva o nome da análise (`anova_profundidade_m`),
    # não o ID interno da execução.
    variavel <- exportacao_nome_resultado(raiz)
    vivo <- exportacao_codigo_vivo(item)
    if (identical(item$tipo, "anova_um_fator")) {
      linhas <- c(linhas, exportacao_qmd_anova_acompanhada(item, raiz, import_info, templates_dir))
      next
    }
    if (exportacao_regressao_simples(item)) {
      linhas <- c(linhas, exportacao_qmd_regressao(item, raiz))
      next
    }
    linhas <- c(
      linhas,
      paste0("## ", item$titulo),
      "",
      sprintf("**Pergunta:** %s  ", exportacao_pergunta(item)),
      sprintf("**Base utilizada:** `%s`  ", item$base_objeto),
      sprintf("**Execução registrada:** `%s`", item$id),
      "",
      if (primeira) exportacao_nota(
        "Cada análise segue o mesmo desenho. Um chunk de trabalho reúne três",
        "trechos do script, porque não há texto entre eles: a base da análise,",
        "a análise passo a passo e o resultado pela função da Trilha. Depois,",
        "um chunk por componente mostra o que você escolheu para o relatório,",
        "cada um sob o seu título."
      ) else NULL,
      if (vivo) {
        exportacao_casca_chunk(
          raiz,
          fontes = paste0(raiz, c("-carregar-base", "-analise", "-resultado")),
          opcoes = "#| output: false"
        )
      } else {
        c(
          exportacao_casca_chunk(
            raiz,
            fontes = paste0(raiz, c("-carregar-base", "-resultado")),
            opcoes = "#| output: false"
          ),
          "",
          exportacao_nota(
            "O passo a passo desta análise ainda não foi validado: o chunk fica",
            "só para leitura (eval: false) e o resultado vem do chunk acima."
          ),
          exportacao_casca_chunk(paste0(raiz, "-analise"), opcoes = "#| eval: false")
        )
      },
      ""
    )
    primeira <- FALSE
    # O caderno examina os pressupostos antes de apresentar os resultados.
    componentes_estudo <- intersect(item$saidas_word, c("pressupostos", "diagnosticos"))
    for (componente in componentes_estudo) {
      linhas <- c(linhas, exportacao_chunk_componente(item$id, componente,
        raiz_chunk = raiz, tipo = item$tipo, execucao = item))
    }
    if (item$tipo %in% c("teste_t_two_ind", "regressao_linear")) {
      linhas <- c(linhas, ':::: {.content-visible when-format="html"}', "",
        paste("### Exploração e pressupostos:", item$titulo), "",
        if (identical(item$tipo, "teste_t_two_ind")) "O boxplot permite conferir a distribuição e os pontos de cada grupo. Nos resíduos versus valores ajustados, compare a dispersão nas duas faixas e procure valores extremos. No Q-Q por grupo, desvios da reta podem indicar assimetria ou caudas diferentes da normal. A dispersão dos resíduos absolutos complementa a avaliação de variâncias pelo Levene; ela não escolhe automaticamente Student ou Welch. A independência depende do delineamento." else
        "Os diagnósticos correspondem aos modelos realmente ajustados, separados por categoria quando há retas por grupo. Procure curvatura e funil nos resíduos versus ajustados, desvios da reta no Q-Q e mudanças de dispersão no gráfico de homocedasticidade. Distâncias de Cook elevadas sinalizam observações para investigação, não remoção automática. A independência depende do delineamento.", "")
      figuras <- setdiff(names(exportacao_figuras_estudo_t),
        if (identical(item$tipo, "teste_t_two_ind")) "grafico_influencia" else "grafico_caixa")
      for (componente in figuras) {
        linhas <- c(linhas, exportacao_chunk_componente(item$id, componente, raiz_chunk = raiz, tipo = item$tipo, execucao = item))
      }
      linhas <- c(linhas, "::::", "")
    }
    linhas <- c(linhas, "### Resultados finais", "")
    for (componente in setdiff(item$saidas_word, componentes_estudo)) {
      linhas <- c(
        linhas,
        exportacao_chunk_componente(item$id, componente,
                                    raiz_chunk = raiz, tipo = item$tipo, execucao = item)
      )
    }

  }
  c(
    linhas,
    "# Discussão",
    "",
    texto_ou_lembrete(
      globais$discussao,
      "Escreva aqui a discussão: o que os resultados dizem, comparados ao que se esperava.", "discussao"
    ),
    "",
    "# Conclusão",
    "",
    texto_ou_lembrete(
      globais$conclusao,
      "Escreva aqui a conclusão, em poucas frases, respondendo à pergunta da introdução.", "conclusao"
    ),
    "",
    if (any(vapply(incluidas, exportacao_regressao_simples, logical(1))))
      c("# Referências {.unnumbered}", "", "::: {#refs}", ":::", ""),
    exportacao_nota(
      "Uma cerca de dois-pontos com a condição when-format=\"html\" faz um trecho",
      "existir só no caderno HTML; no Word o Quarto o remove antes de gerar."
    ),
    ":::: {.content-visible when-format=\"html\"}",
    "::: callout-note",
    "## Sobre este documento",
    "",
    "Este relatório lê as bases preparadas em RDS e refaz cada análise. A importação e o preparo completos estão em `R/analise.R`, para estudo e conferência. O mesmo `.qmd` gera o Word para o leitor e este caderno em HTML. Reinicie o R e escolha o formato na seta do Render. Para ver um passo intermediário, rode seu chunk no RStudio.",
    ":::",
    "::::",
    ""
  )
}

exportacao_tabela_bases <- function(registro_bases, cache_bases, registro_execucoes,
                                    revisao_origem) {
  usos <- function(id) sum(vapply(
    registro_execucoes,
    function(execucao) identical(execucao$base_id, id), logical(1)
  ))
  linhas <- list(data.frame(
    Base = "Base compartilhada", Objeto_R = "dados_analise",
    Tipo = "compartilhada", Estado = "Atualizada", Execucoes = usos("dados_analise"),
    check.names = FALSE
  ))
  for (base in registro_bases) {
    estado <- if (identical(base$estado, "pronta")) {
      bases_estado_cache(base, bases_cache_obter(cache_bases, base$id), revisao_origem)
    } else {
      "Em preparo"
    }
    linhas[[length(linhas) + 1L]] <- data.frame(
      Base = base$nome_amigavel, Objeto_R = base$nome_r,
      Tipo = "derivada", Estado = estado, Execucoes = usos(base$id),
      check.names = FALSE
    )
  }
  do.call(rbind, linhas)
}

exportacao_manifesto_markdown <- function(manifesto) {
  linhas <- c(
    "# Manifesto editorial",
    "",
    sprintf("- Execuções preservadas no Projeto R: %d", manifesto$total_execucoes),
    sprintf("- Execuções incluídas no relatório: %d", manifesto$total_word),
    ""
  )
  for (item in manifesto$execucoes) {
    linhas <- c(
      linhas,
      sprintf("## %s — %s", item$id, item$titulo),
      "",
      sprintf("- Base: `%s`", item$base_objeto),
      sprintf("- Incluída no relatório: %s", if (item$incluir_word) "sim" else "não"),
      sprintf("- Conteúdo do relatório: %s", if (length(item$saidas_word)) paste(item$saidas_word, collapse = ", ") else "nenhum"),
      sprintf("- Dependência: %s", item$estado_dependencia),
      ""
    )
  }
  linhas
}

exportacao_salvar_dataframe <- function(df, caminho_rds, caminho_csv = NULL) {
  saveRDS(as.data.frame(df), caminho_rds)
  if (!is.null(caminho_csv)) {
    utils::write.csv(as.data.frame(df), caminho_csv, row.names = FALSE, fileEncoding = "UTF-8")
  }
}

#' Grava a planilha de entrada do projeto exportado
#'
#' Uma falha interrompe a geração: o projeto precisa de sua planilha de entrada.
#'
#' @return `TRUE` se a planilha foi gravada (invisível).
exportacao_salvar_planilha <- function(df, caminho, aba = "dados") {
  if (!requireNamespace("writexl", quietly = TRUE)) stop("Instale writexl antes de exportar o projeto.", call. = FALSE)
  conteudo <- list(as.data.frame(df))
  names(conteudo) <- aba
  gravou <- tryCatch({
    writexl::write_xlsx(conteudo, path = caminho)
    TRUE
  }, error = function(e) stop(paste("Não foi possível gravar", basename(caminho), ":", conditionMessage(e)), call. = FALSE))
  invisible(isTRUE(gravou))
}

#' README do projeto exportado
#'
#' Explica o percurso dos dados em uma leitura: onde a base compartilhada nasce,
#' onde cada base derivada é construída e o que o relatório faz.
exportacao_leiame_projeto <- function(nome_projeto, import_info = list()) {
  planilha <- exportacao_nome_planilha(import_info)
  c(
    paste0("# ", nome_projeto), "",
    "Projeto de análise gerado pela Trilha. Ele tem a mesma estrutura do",
    "EAPACaderno, o projeto-modelo do ecossistema EAPA: uma planilha entra, um",
    "documento faz tudo, um relatório em Word sai. A diferença é que aqui a",
    "análise já foi feita: você a montou na Trilha, e o projeto a refaz em",
    "código, para você ler, rodar e adaptar. O Word não vem pronto de",
    "propósito: ele nasce aqui, no RStudio, quando você clica em Render, e é",
    "assim que se vê de onde cada tabela e cada frase saem.", "",
    sprintf("Origem: `%s`, aba `%s`. O Excel exportado contém somente os valores dessa aba, antes do preparo.",
      exportacao_arquivo_origem(import_info, planilha), exportacao_aba_planilha(import_info)), "",
    "Use R 4.3 ou posterior, RStudio e Quarto. A instalação inicial requer internet.", "",
    "## A estrutura", "",
    "```",
    paste0(nome_projeto, "/"),
    "│",
    "├── projeto_analise.Rproj     abra o projeto por aqui (define a raiz para o here)",
    "├── README.md                 este arquivo",
    "│",
    "├── dados/",
    sprintf("│   ├── brutos/%s", planilha),
    "│   │                         valores da aba utilizada, antes do preparo. SOMENTE LEITURA",
    "│   └── processados/",
    "│       ├── base_compartilhada.rds   base tratada usada pelo relatório",
    "│       ├── base_0001.rds           cada derivada utilizada, quando houver",
    "│       ├── base_compartilhada.xlsx  a mesma base, para abrir no Excel",
    "│       └── base_<nome>.xlsx         cada derivada utilizada, quando houver",
    "│",
    "├── R/",
    "│   ├── analise.R             O CÓDIGO, comentado passo a passo: é aqui que se edita",
    "│   └── funcoes.R             funções de apoio e ligação entre script e relatório",
    "│",
    "├── imagens/                  fotos, esquemas e mapas que NÃO vêm do código (começa vazia)",
    "│",
    "├── relatorios/",
    "│   ├── relatorio.qmd         O RELATÓRIO: o texto e o código (copiado de analise.R)",
    "│   ├── custom-reference.docx modelo de página do Word",
    "│   ├── ocean.scss            cores e fontes do caderno HTML",
    "│   ├── relatorio.docx        o relatório para o leitor (gerado pelo Render)",
    "│   └── relatorio.html        o caderno do pesquisador, com o código (gerado)",
    "│",
    "```", "",
    "A separação que importa é entre **o que entra** (`dados/brutos/`,",
    "`imagens/`), **o que a gente escreve** (`R/analise.R`,",
    "`relatorios/relatorio.qmd`) e **o que o código gera** (`relatorio.docx`,",
    "`relatorio.html`). Tudo da terceira categoria pode ser apagado e refeito",
    "escolhendo cada formato na seta do Render.", "",
    "## Onde o código mora: o script e o relatório", "",
    "O código aparece em dois lugares, mas só se **escreve** em um. Em",
    "`R/analise.R` ele vem com os comentários que explicam cada passo: o que o",
    "trecho recebe, o que produz, o que conferir. No `relatorio.qmd` ele vem",
    "limpo, só as linhas que fazem alguma coisa, para que o caderno HTML mostre",
    "o que se fez sem a aula no meio, e para que qualquer chunk possa ser rodado",
    "linha a linha no RStudio.", "",
    "A ligação entre os dois é a primeira linha de cada chunk:", "",
    "```r",
    "# fonte: importar",
    "```", "",
    "Ela diz de quais trechos do script (os marcados com `## ---- nome ----`) o",
    "chunk é feito. A regra que sustenta tudo: **o código se edita no script,",
    "nunca no relatório.** Depois de editar, rode o chunk `atualizar`, logo no",
    "começo do `.qmd`: ele copia o código novo para os chunks, sem os",
    "comentários, e diz quais mudaram. Se alguém esquecer, o Render para na",
    "primeira linha, dizendo qual chunk está diferente do script. Assim os dois",
    "nunca divergem em silêncio.", "",
    "Quem prefere estudar no script, estuda no script (o menu de seções do",
    "RStudio, Ctrl+Shift+O, lista os trechos). Quem prefere o caderno, lê o",
    "caderno e abre o script no trecho de mesmo nome quando quer saber o porquê.", "",
    "## Como rodar", "",
    "1. Abra `projeto_analise.Rproj` no RStudio. Isso define a raiz do projeto,",
    "   que é o que o `here()` usa para montar os caminhos.",
    "2. Em computador novo, rode o chunk `instalar` de `relatorios/relatorio.qmd`",
    "   uma vez (Ctrl+Shift+Enter com o cursor nele). Ele instala só o que",
    "   falta: `trilha` e `EAPADados` vêm do GitHub; `dplyr`, `tidyr`,",
    "   `ggplot2`, `stringr`, `purrr`, `lubridate`, `readxl` e os demais vêm do CRAN. Faça isso",
    "   antes do primeiro Render: o relatório usa o `here` logo na primeira linha.",
    "3. Reinicie o R (Ctrl+Shift+F10). Na seta do **Render**, escolha **Word**",
    "   para gerar `relatorios/relatorio.docx` e depois **HTML** para gerar",
    "   `relatorios/relatorio.html`. Cada escolha atualiza somente aquele formato.",
    "4. Para ver um passo isolado, rode o chunk correspondente no RStudio",
    "   (Ctrl+Shift+Enter) ou, no script, as linhas do trecho (Ctrl+Enter). Com o",
    "   cursor num chunk mais abaixo, Ctrl+Alt+P roda todos os anteriores.", "",
    "Se o relatório sai com a memória limpa, a análise é reprodutível.", "",
    "## O caminho dos dados", "",
    sprintf("1. A planilha bruta, em `dados/brutos/%s`.", planilha),
    "2. No script, os trechos `importar` e `tratar` reconstroem e conferem a base.",
    "3. No relatório, `carregar-compartilhada` lê o RDS já preparado.",
    "4. Em Resultados, cada análise lê a sua base e executa o código do script.",
    "   Na ANOVA, há chunks separados para modelo, pressupostos, Tukey e texto.",
    "   As tabelas e figuras usam esses objetos diretamente, como na ANOVA isolada.",
    "   As outras análises mantêm seu código e suas funções de apresentação.", "",
    "As bases derivadas nascem diretamente de `dados_analise`, em um único salto:",
    "não existem ramos de ramos. Cada derivada utilizada também tem uma cópia",
    "em Excel para consulta; a receita que a reconstrói permanece no código.", "",
    "## Os arquivos de `dados/processados/`", "",
    "- `base_compartilhada.rds` — base preparada, usada pelo relatório e pela conferência no script.",
    "- `base_0001.rds` (e outros IDs) — cada derivada utilizada, preservando os tipos do R.",
    "- `base_compartilhada.xlsx` — a base já tratada, para abrir no Excel ou",
    "  enviar a quem não usa R. É entrega, não fonte do relatório.",
    "- `base_<nome>.xlsx` — fotografia de cada base derivada utilizada, para consulta.",
    "- `base_resolvida.rds` — somente registros antigos sem sequência estrutural executável.", "",
    "O Render lê os RDS e refaz as análises. Para mudar o preparo, execute a",
    "receita no script, confira os dados e use as linhas comentadas de `saveRDS()`",
    "para adotar a mudança. Atualize a compartilhada e cada derivada afetada.",
    "`atualizar_codigo()` só copia código; ele não grava bases. Os Excel continuam",
    "representando a exportação original. Para apenas mudar a análise ou o gráfico,",
    "basta editar o script, salvar e rodar o chunk `atualizar`.", "",
    "## O relatório", "",
    "Abra `relatorios/relatorio.qmd`. É um documento de programação literária:",
    "o texto e o código na mesma ordem em que a análise é pensada, e um único",
    "arquivo que gera o Word (para o leitor) e o caderno HTML (para quem quer",
    "ver como se fez). Os comentários `<!-- -->` espalhados pelo fonte explicam",
    "a organização do documento e não saem em nenhuma das saídas; o R se",
    "explica no script.", "",
    "O que o leitor vê e o que o pesquisador vê: chunks de trabalho rodam com",
    "`output: false` e não entram no Word; no HTML o código deles aparece,",
    "recolhido. Só os chunks de componente (tabelas, gráficos, narrativa) e o",
    "texto aparecem nos dois. O projeto preserva todas as execuções",
    "registradas no script; o relatório mostra somente as execuções selecionadas.", "",
    "## Relação com o EAPACaderno", "",
    "Quem conhece o EAPACaderno (o projeto-modelo do ecossistema) reconhece tudo",
    "aqui: `here()`, o par script + relatório, dados brutos intocáveis, Word no",
    "mesmo modelo de página. As receitas e os parâmetros estão no script;",
    "as escolhas de apresentação estão no relatório. Não há pasta de metadados.", "",
    "## Funções de apoio", "",
    "A ANOVA usa `aov()`, `TukeyHSD()` e os ajudantes de `R/funcoes.R`, como",
    "`resumir_grupo()`, `fmt()` e `flextable_ocean()`. Outras análises também",
    "usam funções do pacote `trilha`, com ajuda em português:",
    "", "- `trilha_executar()` — reproduz uma execução registrada;",
    "- `trilha_conferir_base()` — compara a base reconstruída com a fotografia;",
    "- `trilha_completos()` — remove e conta casos incompletos;",
    "- `trilha_mostrar()` e `trilha_tabela_ocean()` — camada de apresentação."
  )
}

# A pasta de um projeto em ClaRa, com tudo o que não depende da análise: as
# subpastas, o modelo do Word, as referências, o _quarto.yml e o .Rproj.
exportacao_clara_pasta <- function(destino, nome_projeto, templates_dir = "templates") {
  projeto <- file.path(destino, nome_projeto)
  if (dir.exists(projeto))
    stop("O diretório temporário do projeto já existe; gere a exportação novamente.", call. = FALSE)
  for (pasta in c("dados", "R", "imagens", "relatorios"))
    dir.create(file.path(projeto, pasta), recursive = TRUE, showWarnings = FALSE)
  writeLines(c(
    "Esta pasta guarda fotos e esquemas do pesquisador (foto do local de",
    "coleta, esquema do delineamento, mapa). Ela não é usada pelo código:",
    "os arquivos entram nos relatórios com markdown, por exemplo:",
    "",
    "    ![](imagens/minha_foto.jpg)",
    "",
    "Nenhum arquivo daqui é alterado pela análise."
  ), file.path(projeto, "imagens", "LEIA-ME.txt"), useBytes = TRUE)
  comuns <- c("custom-reference.docx" = "relatorios/custom-reference.docx",
              "referencias.bib" = "relatorios/referencias.bib",
              "apa.csl" = "relatorios/apa.csl", "clara_quarto.yml" = "_quarto.yml")
  for (nome in names(comuns)) {
    origem <- file.path(templates_dir, nome)
    if (!file.exists(origem))
      stop(sprintf("O template '%s' do exportador não foi encontrado.", nome), call. = FALSE)
    file.copy(origem, file.path(projeto, comuns[[nome]]), overwrite = TRUE)
  }
  writeLines(c("Version: 1.0", "RestoreWorkspace: No", "SaveWorkspace: No",
               "AlwaysSaveHistory: No", "Encoding: UTF-8"),
             file.path(projeto, paste0(nome_projeto, ".Rproj")), useBytes = TRUE)
  projeto
}

exportacao_criar_projeto <- function(destino, nome_projeto, dados_brutos,
                                     base_resolvida, dados_analise, pipeline,
                                     base_externa, registro_bases, cache_bases,
                                     registro_execucoes, manifesto, revisao_origem,
                                     import_info = list(), templates_dir = "templates",
                                     ficha_planejamento = NULL) {
  manifesto <- exportacao_sem_execucoes_repetidas(manifesto)
  # Uma tabela digitada na tela (qui-quadrado, uma proporção e aderência) vira a planilha do projeto, no
  # lugar da base importada e do preparo dela.
  digitada <- exportacao_tabela_digitada(manifesto)
  if (!is.null(digitada)) {
    dados_brutos <- base_resolvida <- dados_analise <- digitada
    pipeline <- list()
    base_externa <- NULL
    import_info <- list(source = "local", file_name = "tabela_digitada.xlsx")
  }
  validacao <- exportacao_validar_manifesto(manifesto, exigir_word = FALSE)
  if (!validacao$ok) stop(paste(validacao$mensagens, collapse = " "), call. = FALSE)
  # A rota ClaRa parte da planilha e da receita, sem fotografia. Registros
  # antigos que só se reproduzem pela base salva saem pelo exportador geral.
  if (exportacao_anova_usa_base_resolvida(base_externa)) {
    manifesto$codigo_clara <- FALSE
  }
  # A árvore nova (R/analise.R como fonte da verdade, dois QMDs) é escolhida
  # pela entrada do registro do molde cujo seletor aceita este manifesto.
  # A rota da ANOVA depende do número de grupos (com dois, a ClaRa faz o teste
  # t). Ele é contado na base que a análise usa, e não lido do registro:
  # registros antigos não o guardam.
  manifesto$execucoes <- lapply(manifesto$execucoes %||% list(), function(item) {
    if (!identical(item$tipo, "anova_um_fator")) return(item)
    base <- if (identical(item$base_tipo, "derivada")) cache_bases[[item$base_id]]$df else dados_analise
    p <- item$parametros %||% list()
    if (is.null(base) || !all(is.element(c(p$resposta, p$fator), names(base)))) return(item)
    completos <- stats::complete.cases(base[c(p$resposta, p$fator)])
    item$resultado_resumo$grupos <- length(unique(as.character(base[[p$fator]][completos])))
    item
  })
  molde <- exportacao_molde_projeto_entrada(manifesto)
  # Várias análises (ou uma que não vai ao Word): as peças de cada rota ClaRa,
  # montadas num projeto só (exportacao_varias.R).
  varias <- (is.null(molde) || isTRUE(molde$so_montador)) && exportacao_tudo_em_clara(manifesto)
  if (varias) return(exportacao_varias_gravar(destino, nome_projeto, manifesto, import_info,
    contexto = list(dados_brutos = dados_brutos, dados_analise = dados_analise, pipeline = pipeline,
      base_externa = base_externa, registro_bases = registro_bases, cache_bases = cache_bases,
      import_info = import_info, templates_dir = templates_dir)))
  if (isTRUE(molde$clara)) {
    manifesto$clara <- exportacao_clara_receita(manifesto, import_info, pipeline,
      registro_bases, base_externa, dados_analise, cache_bases)
    # Sem R/funcoes.R no projeto, moda() e converter_datas(), quando a
    # receita as usa, ficam definidas no roteiro e no relatório.
    auxiliares <- exportacao_clara_auxiliares(
      readLines(file.path(templates_dir, "clara_auxiliares.R"), encoding = "UTF-8", warn = FALSE),
      exportacao_sanitizar_molde(manifesto$clara$script))
    if (length(auxiliares)) {
      manifesto$clara$script <- c(auxiliares, manifesto$clara$script)
      qmd <- manifesto$clara$qmd
      manifesto$clara$qmd <- c(qmd[1],
        auxiliares[nzchar(trimws(auxiliares)) & !grepl("^\\s*#", auxiliares)], qmd[-1])
    }
  }
  # A ANOVA com dois grupos sai pela rota ClaRa do teste t: também é molde novo.
  anova_nova <- !is.null(molde) && (identical(molde$tipo, "anova_um_fator") || isTRUE(molde$clara))

  if (exportacao_anova_simples(manifesto) && !anova_nova) {
    codigo <- exportacao_preparo_anova(manifesto, import_info, pipeline, registro_bases, base_externa)
    erro_preparo <- tryCatch({
      exportacao_conferir_preparo_anova(codigo, dados_brutos, dados_analise, manifesto, cache_bases, base_resolvida)
      NULL
    }, error = function(e) e)
    if (!is.null(erro_preparo)) {
      tem_estrutura <- nzchar(trimws(as.character(base_externa$codigo %||% "")))
      if (!tem_estrutura || !is.null(base_externa$codigo_sequencial) ||
          exportacao_anova_usa_base_resolvida(base_externa)) stop(erro_preparo)
      # Uma edição pode ter partido de uma configuração de importação anterior.
      # Nesse caso usamos a base salva, mantendo a conferência da trilha e do ramo.
      base_externa$usar_snapshot_anova <- TRUE
      codigo <- exportacao_preparo_anova(manifesto, import_info, pipeline, registro_bases, base_externa)
      exportacao_conferir_preparo_anova(codigo, dados_brutos, dados_analise, manifesto, cache_bases, base_resolvida)
    }
  } else {
    # Confere também o exportador geral antes de escrever os arquivos.
    # Cada ramo parte da compartilhada; nunca reutiliza o resultado do anterior.
    itens <- manifesto$execucoes
    if (!length(itens)) itens <- list(list(incluir_word = TRUE, base_tipo = "compartilhada"))
    for (item in itens) {
      item$incluir_word <- TRUE
      plano <- list(execucoes = list(item))
      codigo <- exportacao_preparo_anova(plano, import_info, pipeline, registro_bases, base_externa)
      exportacao_conferir_preparo_anova(codigo, dados_brutos, dados_analise, plano, cache_bases, base_resolvida)
    }
  }

  nome_projeto <- exportacao_nome_projeto(nome_projeto)
  projeto <- file.path(destino, nome_projeto)
  if (dir.exists(projeto)) {
    stop("O diretório temporário do projeto já existe; gere a exportação novamente.", call. = FALSE)
  }
  dir.create(projeto, recursive = TRUE, showWarnings = FALSE)
  # Imagens recebe fotos e esquemas do pesquisador, também no caminho ANOVA.
  # Na rota ClaRa, dados/ guarda só a planilha: a base nasce da receita e a
  # cópia dela para o Excel é gravada pelo script em saida/tabelas/.
  pastas <- if (isTRUE(molde$clara)) c("dados", "R", "imagens", "relatorios") else
    c(file.path("dados", "brutos"), file.path("dados", "processados"), "R", "imagens", "relatorios")
  # A pasta saida/ nasce na primeira execução do script (seção 2), que cria
  # dados/processados e saida/{tabelas,figuras,relatorios}. O projeto viaja sem
  # ela para o ZIP não carregar pastas vazias nem artefatos de build.
  dirs <- file.path(projeto, pastas)
  vapply(dirs, dir.create, logical(1), recursive = TRUE, showWarnings = FALSE)
  writeLines(
    c(
      "Esta pasta guarda fotos e esquemas do pesquisador (foto do local de",
      "coleta, esquema do delineamento, mapa). Ela não é usada pelo código:",
      "os arquivos entram nos relatórios com markdown, por exemplo:",
      "",
      "    ![](imagens/minha_foto.jpg)",
      "",
      "Nenhum arquivo daqui é alterado pela análise."
    ),
    file.path(projeto, "imagens", "LEIA-ME.txt"), useBytes = TRUE
  )

  # A pasta `dados/` é deliberadamente enxuta:
  #
  #   brutos/      a planilha bruta -> ponto de entrada do chunk importar;
  #   processados/ base_compartilhada.rds -> fotografia, usada apenas para conferência;
  #                base_compartilhada.xlsx -> entrega, para uso fora do R.
  #
  # Nada de cópias redundantes: o que o projeto sabe reconstruir, ele reconstrói.
  pasta_bruta <- if (isTRUE(molde$clara)) "dados" else file.path("dados", "brutos")
  caminho_bruto <- file.path(projeto, pasta_bruta, exportacao_nome_planilha(import_info))
  # Exporta somente os valores da aba importada, antes de qualquer preparo.
  # A pasta de trabalho original e suas outras abas ficam com o pesquisador.
  exportacao_salvar_planilha(dados_brutos, caminho_bruto, aba = exportacao_aba_planilha(import_info))
  # Fotografias e cópias da IDE em dados/processados/; a rota ClaRa não as leva.
  if (!isTRUE(molde$clara)) {
    exportacao_salvar_dataframe(
      dados_analise, file.path(projeto, "dados", "processados", "base_compartilhada.rds")
    )
    exportacao_salvar_planilha(
      dados_analise,
      file.path(projeto, "dados", "processados", "base_compartilhada.xlsx"),
      aba = "dados_analise"
    )
    # Uma cópia Excel de cada derivada usada pelas execuções do projeto.
    # São fotografias da IDE; o Render reconstrói as bases e não as sobrescreve.
    ids_usados <- unique(vapply(Filter(function(e) identical(e$base_tipo, "derivada"),
      registro_execucoes), function(e) e$base_id, character(1)))
    nomes_usados <- "base_compartilhada"
    for (id in ids_usados) {
      base <- bases_obter(registro_bases, id)
      df <- cache_bases[[id]]$df
      if (is.null(base) || is.null(df)) stop("Atualize a base derivada antes de exportar.", call. = FALSE)
      nome <- exportacao_nome_curto(base$nome_r, padrao = "base_derivada")
      if (nome %in% nomes_usados) nome <- paste0(nome, "_", exportacao_nome_curto(id))
      nomes_usados <- c(nomes_usados, nome)
      exportacao_salvar_planilha(df, file.path(projeto, "dados", "processados", paste0(nome, ".xlsx")))
      saveRDS(as.data.frame(df), file.path(projeto, "dados", "processados",
        exportacao_rds_base(list(base_tipo = "derivada", base_id = id))))
    }
  }
  # Somente registros legados precisam da fotografia pós-estrutural.
  if (exportacao_anova_usa_base_resolvida(base_externa)) {
    exportacao_salvar_dataframe(
      base_resolvida, file.path(projeto, "dados", "processados", "base_resolvida.rds")
    )
  }

  # As funções de análise não viajam como arquivo: vêm do pacote trilha,
  # documentadas e com ajuda em português (`?trilha_anova`). Viajam três
  # templates: o modelo de página do Word e o tema do HTML, ao lado do
  # relatório, e o funcoes.R com a ligação script <-> relatório.
  templates <- if (isTRUE(molde$clara)) c(
    # Rota ClaRa: só o Word; o tema do HTML (ocean.scss) não viaja.
    "custom-reference.docx" = file.path("relatorios", "custom-reference.docx"),
    "referencias.bib" = file.path("relatorios", "referencias.bib")
  ) else if (!is.null(molde)) c(
    "custom-reference.docx" = file.path("relatorios", "custom-reference.docx"),
    "ocean.scss" = file.path("relatorios", "ocean.scss"),
    "referencias.bib" = file.path("relatorios", "referencias.bib")
  ) else c(
    "custom-reference.docx" = file.path("relatorios", "custom-reference.docx"),
    "ocean.scss" = file.path("relatorios", "ocean.scss"),
    "abnt.csl" = file.path("relatorios", "abnt.csl"),
    "referencias.bib" = file.path("relatorios", "referencias.bib"),
    "funcoes.R" = file.path("R", "funcoes.R")
  )
  for (nome in names(templates)) {
    origem <- if (nome == "funcoes.R" && exportacao_anova_simples(manifesto))
      file.path(templates_dir, "anova_um_fator", "funcoes.R")
    else file.path(templates_dir, nome)
    if (!file.exists(origem)) {
      stop(sprintf("O template '%s' do exportador não foi encontrado.", nome), call. = FALSE)
    }
    file.copy(origem, file.path(projeto, templates[[nome]]), overwrite = TRUE)
  }
  if (!is.null(molde)) {
    # Os arquivos de apoio (funções de apresentação, estilo APA e _quarto.yml
    # que renderiza os dois QMDs) são os da pasta de apoio da entrada do
    # registro; as três análises migradas compartilham os da regressão. A
    # rota ClaRa não leva R/funcoes.R: as tabelas e os números vêm da ClaRa
    # (library(clara)).
    apoio <- file.path(templates_dir, molde$apoio %||% "regressao_linear")
    if (!isTRUE(molde$clara)) {
      file.copy(
        file.path(apoio, "funcoes.R"),
        file.path(projeto, "R", "funcoes.R"), overwrite = TRUE
      )
    }
    file.copy(
      file.path(apoio, "apa.csl"),
      file.path(projeto, "relatorios", "apa.csl"), overwrite = TRUE
    )
    # A rota ClaRa renderiza um só QMD, e todas as suas análises usam o mesmo
    # _quarto.yml (templates/clara_quarto.yml); as outras, o da pasta de apoio.
    quarto <- if (isTRUE(molde$clara)) file.path(templates_dir, "clara_quarto.yml")
      else file.path(apoio, "_quarto.yml")
    file.copy(quarto, file.path(projeto, "_quarto.yml"), overwrite = TRUE)
  }
  if (exportacao_anova_simples(manifesto) && !anova_nova) {
    # A ANOVA mantém seus ajudantes de apresentação e recebe a mesma ligação
    # script -> relatório do exportador geral, sem uma segunda implementação.
    comuns <- readLines(file.path(templates_dir, "funcoes.R"), encoding = "UTF-8", warn = FALSE)
    inicio <- grep("^# 5[.] Manutenção do relatório", comuns)
    if (length(inicio) != 1L) stop("Confira as funções de atualização do relatório.", call. = FALSE)
    cat(paste(c("", comuns[seq.int(inicio, length(comuns))], ""), collapse = "\n"),
        file = file.path(projeto, "R", "funcoes.R"), append = TRUE)
  }

  # O preparo (trechos importar e tratar) e cada análise moram em R/analise.R;
  # o relatório recebe o código limpo. As bases derivadas não têm fotografia
  # em disco: são um salto reproduzível a partir de `dados_analise`, com a
  # receita de `bases_codigo()` no trecho -base da própria análise.


  titulo <- paste("Relatório de análise —", nome_projeto)
  caminho_script <- file.path(projeto, "R", "analise.R")
  if (!is.null(molde)) {
    linhas_script <- exportacao_molde_projeto_script(
      molde, manifesto, nome_projeto, registro_bases, pipeline, base_externa,
      import_info, templates_dir
    )
    writeLines(linhas_script, caminho_script, useBytes = TRUE)
    # Cada entrada diz quais QMDs leva: de template para o projeto. O padrão
    # é o par HTML + Word; a rota ClaRa leva só o relatório Word.
    documentos <- molde$documentos %||% c(relatorio_completo.qmd = "relatorio_completo.qmd",
                                          relatorio_artigo.qmd = "relatorio_artigo.qmd")
    for (arquivo in names(documentos)) {
      writeLines(
        if (isTRUE(molde$clara)) exportacao_clara_capa(
          exportacao_molde_projeto_qmd(molde, arquivo, manifesto, titulo, import_info, templates_dir),
          manifesto$secoes_globais) else
          exportacao_molde_projeto_qmd(molde, arquivo, manifesto, titulo, import_info, templates_dir),
        file.path(projeto, "relatorios", documentos[[arquivo]]), useBytes = TRUE
      )
    }
    # A lista exata de pacotes do projeto (script + funções) alimenta o
    # install.packages() do README, para bater com o que o Render vai usar.
    # trilha, EAPADados e clara ficam de fora: são instalados do GitHub, nas
    # linhas seguintes do README, com remotes. Na rota ClaRa não há
    # R/funcoes.R, e os pacotes de que a ClaRa precisa vêm com ela.
    funcoes_molde <- if (isTRUE(molde$clara)) character() else
      readLines(file.path(templates_dir, molde$apoio %||% "regressao_linear", "funcoes.R"),
                encoding = "UTF-8", warn = FALSE)
    pacotes_projeto <- setdiff(
      exportacao_molde_pacotes(c(linhas_script, funcoes_molde)),
      c("trilha", "EAPADados", "clara", "remotes")
    )
    pacotes_projeto <- sort(c(pacotes_projeto, "remotes"))
  } else {
    writeLines(
      exportacao_gerar_script(
        manifesto, nome_projeto, registro_bases = registro_bases,
        pipeline = pipeline, base_externa = base_externa, import_info = import_info,
        templates_dir = templates_dir
      ), caminho_script, useBytes = TRUE
    )
    qmd_integrado <- exportacao_gerar_qmd(
      manifesto, titulo, registro_bases = registro_bases,
      pipeline = pipeline, base_externa = base_externa, import_info = import_info,
      templates_dir = templates_dir
    )
    ligacao <- new.env(parent = baseenv())
    sys.source(file.path(projeto, "R", "funcoes.R"), envir = ligacao)
    for (arquivo in c("relatorio_completo.qmd", "relatorio_artigo.qmd")) {
      caminho_qmd <- file.path(projeto, "relatorios", arquivo)
      writeLines(exportacao_qmd_integrado_formato(qmd_integrado, arquivo), caminho_qmd, useBytes = TRUE)
      suppressMessages(ligacao$atualizar_codigo(qmd = caminho_qmd, script = caminho_script))
      ligacao$conferir_codigo(qmd = caminho_qmd, script = caminho_script)
    }
    writeLines(c(
      "project:", "  type: default", "  output-dir: saida", "  execute-dir: project",
      "  render:", "    - relatorios/relatorio_completo.qmd", "    - relatorios/relatorio_artigo.qmd"
    ), file.path(projeto, "_quarto.yml"), useBytes = TRUE)
  }
  writeLines(
    c(
      "Version: 1.0", "RestoreWorkspace: No", "SaveWorkspace: No",
      "AlwaysSaveHistory: No", "Encoding: UTF-8"
    ),
    file.path(projeto, paste0(nome_projeto, ".Rproj")), useBytes = TRUE
  )
  leiame <- if (!is.null(molde)) {
    exportacao_molde_projeto_readme(molde, manifesto, nome_projeto, import_info,
                                    templates_dir, pacotes = pacotes_projeto)
  } else if (exportacao_anova_simples(manifesto)) {
    exportacao_modelo_anova("README.md", manifesto, import_info, templates_dir, pipeline, registro_bases, base_externa)
  } else {
    exportacao_leiame_projeto(nome_projeto, import_info)
  }
  if (is.null(molde)) {
    leiame <- gsub("relatorio.qmd", "relatorio_completo.qmd", leiame, fixed = TRUE)
    leiame <- sub("Na seta do **Render**, escolha **Word**", "Para Word, abra relatorios/relatorio_artigo.qmd e clique em **Render**", leiame, fixed = TRUE)
    leiame <- sub("o texto e o código na mesma ordem em que a análise é pensada, e um único", "O texto e o código seguem a ordem da análise; cada formato tem seu próprio", leiame, fixed = TRUE)
    leiame <- sub("arquivo que gera o Word (para o leitor) e o caderno HTML (para quem quer", "arquivo: relatorio_artigo.qmd gera Word; relatorio_completo.qmd gera HTML para", leiame, fixed = TRUE)
    leiame <- c(
      "# Projeto R integrado",
      "",
      "Abra o .Rproj. O código comentado fica em R/analise.R.",
      "Renderize relatorios/relatorio_completo.qmd para HTML e relatorios/relatorio_artigo.qmd para Word.",
      "Os documentos gerados ficam em saida/relatorios/. Cada Render reconstrói os resultados da seleção.",
      "Nesta rota, após editar o script, atualize os chunks dos dois QMDs com atualizar_codigo(qmd = ...).",
      "A rota integrada ainda usa funções do pacote trilha para reconstruir as análises.",
      "", leiame
    )
  }
  leiame <- gsub("projeto_analise.Rproj", paste0(nome_projeto, ".Rproj"), leiame, fixed = TRUE)
  leiame <- gsub("projeto.Rproj", paste0(nome_projeto, ".Rproj"), leiame, fixed = TRUE)
  leiame <- sub("^projeto/$", paste0(nome_projeto, "/"), leiame)
  # A ficha de planejamento viaja como objeto salvo em dados/ (contrato 1), sem pasta nova.
  # A ficha permanece na IDE; o Projeto R conserva apenas os arquivos do molde.
  writeLines(leiame, file.path(projeto, "README.md"), useBytes = TRUE)

  projeto
}

# A rota integrada conserva seus cálculos e publica dois documentos independentes.
# O nome explícito em cada ligação evita conferir acidentalmente o outro QMD.
exportacao_qmd_integrado_formato <- function(linhas, arquivo) {
  inicio_docx <- match("  docx:", linhas)
  inicio_html <- match("  html:", linhas)
  fim_formatos <- match("execute:", linhas)
  if (anyNA(c(inicio_docx, inicio_html, fim_formatos))) stop("Confira os formatos do relatório integrado.")
  remover <- if (identical(arquivo, "relatorio_completo.qmd")) inicio_docx else inicio_html
  limites <- sort(c(inicio_docx, inicio_html, fim_formatos))
  proximo <- limites[limites > remover][1]
  linhas <- linhas[-seq.int(remover, proximo - 1L)]
  linhas <- sub('conferir_codigo()', sprintf('conferir_codigo(qmd = here::here("relatorios", "%s"))', arquivo), linhas, fixed = TRUE)
  linhas <- sub('atualizar_codigo()', sprintf('atualizar_codigo(qmd = here::here("relatorios", "%s"))', arquivo), linhas, fixed = TRUE)
  linhas
}

exportacao_empacotar_projeto <- function(file, ...) {
  raiz <- tempfile("trilha_projeto_")
  dir.create(raiz, recursive = TRUE)
  on.exit(unlink(raiz, recursive = TRUE, force = TRUE), add = TRUE)
  projeto <- exportacao_criar_projeto(destino = raiz, ...)
  zip::zipr(
    zipfile = file, files = basename(projeto), root = dirname(projeto),
    include_directories = TRUE
  )
  invisible(file)
}



# Idioma e dimensões usados pelas tabelas de preparo; filtros são apenas visuais.
preparo_idioma_tabela <- function(colunas = NULL) {
  list(search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas", zeroRecords = "Nenhuma ocorrência encontrada",
    emptyTable = "Nenhum dado disponível", infoEmpty = "0 linhas",
    info = paste0("Mostrando _START_ a _END_ de _TOTAL_ linhas", if (!is.null(colunas)) paste0(" · ", colunas, " colunas")),
    infoFiltered = "(consulta sobre _MAX_ linhas)",
    paginate = list(first = "Primeira", previous = "Anterior", "next" = "Próxima", last = "Última"))
}

# Origem dos conjuntos de exemplo (tela de importação): "clara", "outros" (FSAdata e MASS,
# lidos pela ClaRa) ou "eapadados" (o pacote antigo). Sem origem informada, vale o EAPADados,
# que é o que os projetos e testes anteriores à ClaRa esperam.
pacote_origem_clara <- function(info) {
  isTRUE(info$package_origem %in% c("clara", "outros"))
}

# De onde veio o conjunto de exemplo, para o texto do relatório ("da ClaRa", "do EAPADados").
exportacao_pacote_dados <- function(info) {
  if (pacote_origem_clara(info)) "da ClaRa" else "do EAPADados"
}

preparo_leitura_entrada <- function(info) {
  q <- function(x) encodeString(as.character(x), quote = '"')
  arquivo <- info$file_name %||% "dados.xlsx"
  if (identical(info$source, "package")) {
    if (pacote_origem_clara(info)) {
      c("library(clara)",
        sprintf("dados_brutos <- as.data.frame(carregar_dados(%s))", q(info$package_dataset)))
    } else {
      c(sprintf("data(list = %s, package = \"EAPADados\")", q(info$package_dataset)),
        sprintf("dados_brutos <- as.data.frame(get(%s))", q(info$package_dataset)))
    }
  } else if (tolower(tools::file_ext(arquivo)) %in% c("csv", "txt", "tsv")) {
    preparo_leitura_csv(info, "dados_brutos")
  } else {
    sprintf("dados_brutos <- as.data.frame(readxl::read_excel(%s, sheet = %s))", q(arquivo), if (is.null(info$excel_sheet)) "1" else q(info$excel_sheet))
  }
}

# A aba de importação e a sequência completa usam a mesma leitura.
preparo_codigo_importacao <- function(info) {
  paste(c("# Importação — Trilha",
    "# Guarde o arquivo original junto ao script ou ajuste o caminho da leitura.",
    "", preparo_leitura_entrada(info), "", exportacao_preparo_importacao(info),
    "", "# Confira dimensões e tipos antes de preparar os dados.", "dim(dados)", "str(dados)"), collapse = "\n")
}

preparo_codigo_completo <- function(info, pipeline = list(), base_externa = NULL) {
  leitura <- preparo_leitura_entrada(info)
  manifesto <- list(execucoes = list(preparo = list(incluir_word = TRUE, base_tipo = "compartilhada")))
  codigo <- exportacao_preparo_anova(manifesto, info, pipeline, base_externa = base_externa)
  codigo <- exportacao_preparo_sem_funcao_data(codigo)
  paste(c("# Preparo completo — Trilha", "# Guarde o arquivo original junto ao script ou ajuste o caminho da leitura.",
    "library(dplyr)", "library(tidyr)", "", leitura, "", codigo, "", "dados_analise <- base_compartilhada"), collapse = "\n")
}
