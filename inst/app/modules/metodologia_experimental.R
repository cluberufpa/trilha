# Frases e quadros do método: apenas planejamento, sem ajuste de modelos.
metodo_texto <- function(x, padrao = "") {
  if (is.null(x) || !length(x) || is.na(x[1]) || !nzchar(trimws(x[1]))) return(padrao)
  trimws(as.character(x[1]))
}
metodo_numero <- function(n) {
  palavras <- c("zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez")
  if (length(n) == 1 && is.finite(n) && n >= 0 && n <= 10 && n == floor(n)) palavras[n + 1] else as.character(n)
}
metodo_lista <- function(x) {
  if (length(x) < 2) return(paste(x, collapse = ""))
  paste0(paste(head(x, -1), collapse = ", "), " e ", tail(x, 1))
}
# Quem decide é a primeira palavra: o ganho de massa, a massa final.
metodo_artigo <- function(nome) ifelse(grepl("(ade|ção|gem|ura|a)$", sub("[[:space:]].*$", "", tolower(trimws(nome)))), "a", "o")
metodo_artigo_unidade <- function(nome) {
  raiz <- strsplit(tolower(trimws(nome)), " ", fixed = TRUE)[[1]][1]
  if (is.element(raiz, c("rede", "árvore", "espécie", "estante"))) "a" else metodo_artigo(raiz)
}
metodo_plural <- function(nome) {
  mapa <- c(peixe = "peixes", tanque = "tanques", animal = "animais", indivíduo = "indivíduos", local = "locais", baia = "baias", grupo = "grupos", amostra = "amostras", "tanque-rede" = "tanques-rede")
  partes <- strsplit(tolower(nome), " ", fixed = TRUE)[[1]]
  raiz <- partes[1]
  partes[1] <- if (is.element(raiz, names(mapa))) unname(mapa[raiz]) else if (grepl("s$", raiz)) raiz else paste0(raiz, "s")
  paste(partes, collapse = " ")
}
metodo_niveis_numericos <- function(niveis) {
  numeros <- suppressWarnings(as.numeric(niveis))
  length(numeros) >= 2 && all(is.finite(numeros)) && !anyDuplicated(numeros)
}
# Delimita somente valores da configuração; o texto limpo nunca contém estas marcas.
metodo_marcar <- function(x) paste0("⟦", gsub("[⟦⟧]", "", x), "⟧")
metodo_limpar <- function(x) gsub("[⟦⟧]", "", x)

metodo_fatores <- function(plano) {
  p <- if (is.null(plano$config_metodo)) plano else utils::modifyList(plano, plano$config_metodo)
  tipo <- p$design_type
  if (identical(tipo, "split_plot")) return(list(list(nome = p$fator_main_name, niveis = p$fator_main_levels), list(nome = p$fator_sub_name, niveis = p$fator_sub_levels)))
  if (is.element(tipo, c("fatorial", "fatorial_dbc"))) return(list(list(nome = p$fator_a_name, niveis = p$fator_a_levels), list(nome = p$fator_b_name, niveis = p$fator_b_levels)))
  if (identical(tipo, "superficie")) return(list(list(nome = p$fator_a_name, niveis = p$fator_a_levels, unidade = p$fator_a_unidade), list(nome = p$fator_b_name, niveis = p$fator_b_levels, unidade = p$fator_b_unidade)))
  list(list(nome = metodo_texto(p$factor_name, "Tratamento"), niveis = p$levels_vec))
}

metodo_contexto <- function(plano, unidade = "tanque", unidade_livre = "", quantitativos = list()) {
  p <- if (is.null(plano$config_metodo)) plano else utils::modifyList(plano, plano$config_metodo)
  fatores <- metodo_fatores(plano)
  for (i in seq_along(fatores)) {
    fatores[[i]]$nome <- metodo_texto(fatores[[i]]$nome, paste("Fator", i))
    fatores[[i]]$n <- length(fatores[[i]]$niveis)
    q <- if (length(quantitativos) >= i) quantitativos[[i]] else list()
    fatores[[i]]$quantitativo <- isTRUE(q$quantitativo) && metodo_niveis_numericos(fatores[[i]]$niveis)
    if (identical(p$design_type, "superficie")) fatores[[i]]$quantitativo <- TRUE else fatores[[i]]$unidade <- metodo_texto(q$unidade)
  }
  tipo <- p$design_type
  fatorial <- length(fatores) == 2
  a <- fatores[[1]]$n; b <- if (fatorial) fatores[[2]]$n else 1L
  em_blocos <- is.element(tipo, c("DBC", "fatorial_dbc")) || (identical(tipo, "split_plot") && !identical(p$base_design, "DIC"))
  r <- if (em_blocos) p$blocks else p$reps
  if (identical(tipo, "DQL")) r <- a
  if (is.null(r) || !length(r) || !is.finite(r)) r <- 1L
  r <- max(1L, as.integer(r))
  t <- a * b; n <- if (identical(tipo, "DQL")) a^2 else t * r
  reversivel <- identical(tipo, "DQL") && identical(p$aplicacao, "reversivel")
  o <- p$observacoes
  if (is.null(o)) o <- list(k = 1L, t = 1L, unidade = "peixe", rotulos = "Avaliação 1")
  if (reversivel) o <- list(k = 1L, t = 1L, unidade = "peixe", rotulos = "Avaliação 1")
  nomes_ue <- c(tanque = "tanque", peixe = "peixe", individuo = "indivíduo", local = "local de coleta", baia = "baia", animal = "animal", grupo = "grupo de animais")
  ue <- if (reversivel) tolower(metodo_texto(p$nome_unidade, "animal")) else if (identical(unidade, "outro")) tolower(metodo_texto(unidade_livre, "unidade")) else metodo_texto(nomes_ue[unidade], "tanque")
  artigo_ue <- metodo_artigo_unidade(ue)
  list(plano = p, tipo = tipo, fatores = fatores, fatorial = fatorial, a = a, b = b,
    r = r, t = t, n = n, parcelas = a * r, em_blocos = em_blocos, reversivel = reversivel,
    ue = ue, ues = metodo_plural(ue), artigo_ue = artigo_ue,
    ue_indefinida = paste(if (artigo_ue == "a") "uma" else "um", ue), observacoes = o,
    semente = p$seed, estimavel = if (identical(tipo, "DQL")) a > 2 else r > 1, valido = a >= 2 && (!fatorial || b >= 2))
}

metodo_frase_disposicao <- function(c, verbo) {
  if (c$reversivel) return("")
  g <- c$plano$geometria; p <- g$parametros
  id <- metodo_texto(g$disposicao, "grade")
  if (length(p$nomes_grupos) == 1) p$nomes_grupos <- trimws(strsplit(p$nomes_grupos, ",", fixed = TRUE)[[1]])
  m <- metodo_marcar; numero <- function(n) m(if (n == 1) "uma" else if (n == 2) "duas" else metodo_numero(n))
  bloco <- function(tipo) if (c$em_blocos) paste0(", e cada ", tipo, " ", verbo("corresponderá", "correspondeu"), " a um bloco") else ""
  linhas <- if (is.null(g$linhas)) c$r else g$linhas
  colunas <- if (is.null(g$colunas)) c$t else g$colunas
  if (isTRUE(c$plano$metodo_pendente) && is.element(id, c("grade", "serpentina"))) {
    linhas <- if (identical(c$tipo, "DQL")) c$a else c$r
    colunas <- c$t
  }
  n_fisico <- if (c$em_blocos) c$r else metodo_valor(p$n_estruturas, 3)
  texto <- switch(id,
    grade = paste0("As unidades ", verbo("serão dispostas", "foram dispostas"), " em grade de ", numero(linhas), if (linhas == 1) " linha e " else " linhas e ", numero(colunas), if (colunas == 1) " coluna" else " colunas", bloco("linha")),
    serpentina = paste0("As unidades ", verbo("serão dispostas", "foram dispostas"), " em grade de ", numero(linhas), if (linhas == 1) " linha e " else " linhas e ", numero(colunas), if (colunas == 1) " coluna" else " colunas", bloco("linha"), " e ", verbo("serão numeradas", "foram numeradas"), " em zigue-zague, na ordem de coleta"),
    estante = paste0("As unidades ", verbo("serão dispostas", "foram dispostas"), " em estante com ", numero(n_fisico), if (n_fisico == 1) " prateleira" else " prateleiras", bloco("prateleira")),
    linear = paste0("As unidades ", verbo("serão dispostas", "foram dispostas"), " em uma única fila, ao longo do gradiente de ", m(tolower(metodo_texto(p$gradiente, "correnteza"))), bloco("trecho da fila")),
    agrupamentos = paste0("As unidades ", verbo("serão distribuídas", "foram distribuídas"), " em ", m(metodo_numero(n_fisico)), if (n_fisico == 1) " grupo" else " grupos", if (length(p$nomes_grupos) && any(nzchar(p$nomes_grupos))) paste0(" (", m(metodo_lista(p$nomes_grupos)), ")") else "", bloco("grupo")),
    radial = paste0("As unidades ", verbo("serão dispostas", "foram dispostas"), " em ", m(metodo_numero(n_fisico)), if (n_fisico == 1) " anel concêntrico em torno de " else " anéis concêntricos em torno de ", m(metodo_texto(p$fonte, "fonte")), bloco("anel")))
  if (identical(c$tipo, "DQL")) texto <- paste0(texto, ", e as linhas e colunas da grade ", verbo("corresponderão", "corresponderam"), " às linhas e colunas do quadrado latino")
  paste0(texto, ".")
}
metodo_valor <- function(x, padrao) if (is.null(x) || !length(x)) padrao else x

metodo_secoes <- function(c, especificacao, tempo = "futuro") {
  verbo <- function(futuro, passado) if (identical(tempo, "passado")) passado else futuro
  m <- metodo_marcar; numero <- function(n) m(metodo_numero(n))
  numero_f <- function(n) m(if (n == 1) "uma" else if (n == 2) "duas" else metodo_numero(n))
  f <- c$fatores; p <- c$plano; o <- c$observacoes
  local_observacao <- if (identical(c$tipo, "split_plot")) "subparcela" else "unidade experimental"
  observacao_feminina <- metodo_artigo_unidade(o$unidade) == "a"
  numero_observacoes <- if (observacao_feminina) numero_f else numero
  nome <- function(i) m(tolower(f[[i]]$nome))
  niveis <- function(i) m(paste0(metodo_lista(f[[i]]$niveis), if (f[[i]]$quantitativo && nzchar(f[[i]]$unidade)) paste0(" ", f[[i]]$unidade)))
  descricao <- if (tolower(f[[1]]$nome) == "tratamento") paste0(numero(c$a), " tratamentos (", niveis(1), ")") else if (f[[1]]$quantitativo) paste0(numero(c$a), " ", m(metodo_plural(f[[1]]$nome)), " (", niveis(1), ")") else paste0(numero(c$a), " níveis de ", nome(1), " (", niveis(1), ")")
  abertura <- paste0("O experimento ", verbo("será conduzido", "foi conduzido"), " em ")
  total <- paste0(", totalizando ", m(c$n), " unidades experimentais.")
  desenho <- switch(c$tipo,
    DIC = paste0(abertura, "delineamento inteiramente casualizado (DIC), com ", descricao, " e ", numero_f(c$r), if (c$r == 1) " repetição" else " repetições", total),
    DBC = paste0(abertura, "delineamento em blocos casualizados (DBC), com ", descricao, " e ", numero(c$r), if (c$r == 1) " bloco" else " blocos", total, " Os blocos ", verbo("serão usados", "foram usados"), " para controlar a variação entre grupos de unidades semelhantes, de modo que cada bloco ", verbo("receba", "recebesse"), " todos os tratamentos uma única vez."),
    DQL = if (c$reversivel) paste0(abertura, "delineamento reversível (crossover) organizado em quadrado latino ", m(paste(c$a, "×", c$a)), ", com ", descricao, " aplicados a ", numero(c$a), " ", m(c$ues), " em ", numero(c$a), " períodos", if (nzchar(metodo_texto(p$duracao_periodo))) paste0(", de ", m(p$duracao_periodo)), ". Cada ", m(c$ue), " ", verbo("receberá", "recebeu"), " todos os tratamentos, um em cada período, e cada tratamento ", verbo("aparecerá", "apareceu"), " uma única vez em cada período.") else paste0(abertura, "delineamento em quadrado latino (DQL) ", m(paste(c$a, "×", c$a)), ", com ", descricao, total, " As linhas e as colunas do quadrado ", verbo("serão usadas", "foram usadas"), " para controlar dois gradientes de variação ao mesmo tempo, de modo que cada tratamento ", verbo("apareça", "aparecesse"), " uma única vez em cada linha e em cada coluna."),
    fatorial = paste0(abertura, "delineamento inteiramente casualizado, em esquema fatorial ", m(paste(c$a, "×", c$b)), ", combinando ", numero(c$a), " níveis de ", nome(1), " (", niveis(1), ") e ", numero(c$b), " níveis de ", nome(2), " (", niveis(2), "), com ", numero_f(c$r), if (c$r == 1) " repetição" else " repetições", total),
    superficie = planejar_sup_desenho(c, verbo),
    fatorial_dbc = paste0(abertura, "delineamento em blocos casualizados, em esquema fatorial ", m(paste(c$a, "×", c$b)), ", combinando ", numero(c$a), " níveis de ", nome(1), " (", niveis(1), ") e ", numero(c$b), " níveis de ", nome(2), " (", niveis(2), "), com ", numero(c$r), if (c$r == 1) " bloco" else " blocos", total, " Cada bloco ", verbo("receberá", "recebeu"), " todas as combinações de níveis uma única vez."),
    split_plot = paste0(abertura, "delineamento ", if (c$em_blocos) "em blocos casualizados" else "inteiramente casualizado", ", em esquema de parcelas subdivididas, com ", numero(c$a), " níveis de ", nome(1), " (", niveis(1), ") nas parcelas e ", numero(c$b), " níveis de ", nome(2), " (", niveis(2), ") nas subparcelas, com ", if (c$em_blocos) numero(c$r) else numero_f(c$r), if (c$em_blocos) " blocos" else if (c$r == 1) " repetição" else " repetições", ", totalizando ", m(c$parcelas), " parcelas e ", m(c$n), " subparcelas."))
  unidade <- if (c$reversivel) paste0("A unidade experimental ", verbo("será", "foi"), " ", c$artigo_ue, " ", m(c$ue), " em cada período", if (nzchar(metodo_texto(p$adaptacao))) paste0(", e entre períodos consecutivos ", verbo("haverá", "houve"), " ", m(p$adaptacao), " de adaptação, para evitar que o efeito de um tratamento ", verbo("interfira", "interferisse"), " no período seguinte") else "", ".") else if (identical(c$tipo, "split_plot")) paste0("Cada parcela ", verbo("será constituída", "foi constituída"), " por ", m(c$ue_indefinida), ", ", if (c$artigo_ue == "a") "dividida" else "dividido", " em ", numero_f(c$b), " subparcelas. As parcelas ", verbo("constituirão", "constituíram"), " as repetições do fator principal.") else paste0("Cada unidade experimental ", verbo("será constituída", "foi constituída"), " por ", m(c$ue_indefinida), ", que ", verbo("receberá", "recebeu"), " um único tratamento e ", verbo("corresponderá", "correspondeu"), " a uma repetição independente.")
  unidade <- paste(unidade, metodo_frase_disposicao(c, verbo))
  if (isTRUE(p$metodo_agregar_subunidades) && o$k == 1) unidade <- paste(trimws(unidade), "As medições nas subunidades", verbo("serão resumidas", "foram resumidas"), "pela média de cada unidade experimental, preservando a UE como repetição independente.")
  if (o$k > 1) unidade <- paste0(trimws(unidade), " Em cada ", local_observacao, " ", verbo(if (observacao_feminina) "serão avaliadas" else "serão avaliados", if (observacao_feminina) "foram avaliadas" else "foram avaliados"), " ", numero_observacoes(o$k), " ", m(metodo_plural(o$unidade)), ", que ", verbo("constituirão", "constituíram"), " subamostras da unidade e não repetições.")
  sorteio <- if (identical(c$tipo, "DQL")) paste0("O quadrado latino ", verbo("será obtido", "foi obtido"), " por sorteio das linhas, das colunas e dos tratamentos") else if (identical(c$tipo, "split_plot")) paste0("Os níveis de ", nome(1), " ", verbo("serão sorteados", "foram sorteados"), " entre as parcelas", if (c$em_blocos) " de cada bloco", ", e os níveis de ", nome(2), ", entre as subparcelas de cada parcela") else paste0("A distribuição dos tratamentos entre as unidades experimentais", if (c$em_blocos) " dentro de cada bloco", " ", verbo("será definida", "foi definida"), " por sorteio")
  sorteio <- paste0(sorteio, ", realizado na IDE Trilha com a semente aleatória ", m(c$semente), ", o que permite reproduzir o croqui experimental.")
  variaveis <- vapply(seq_len(nrow(especificacao)), function(i) {
    nm <- tolower(metodo_texto(especificacao$nome_extenso[i], especificacao$nome_reduzido[i]))
    artigo <- if (is.element("artigo", names(especificacao))) especificacao$artigo[i] else metodo_artigo(nm)
    if (!is.element(artigo, c("a", "o"))) artigo <- metodo_artigo(nm)
    u <- metodo_texto(especificacao$unidade[i])
    paste(artigo, m(paste0(nm, if (nzchar(u)) paste0(" (", u, ")"))))
  }, character(1))
  feminino <- all(substr(variaveis, 1, 1) == "a")
  flexao <- if (length(variaveis) == 1) verbo(if (feminino) "será avaliada" else "será avaliado", if (feminino) "foi avaliada" else "foi avaliado") else verbo(if (feminino) "serão avaliadas" else "serão avaliados", if (feminino) "foram avaliadas" else "foram avaliados")
  avaliadas <- paste0("Em cada ", local_observacao, " ", flexao, " ", metodo_lista(variaveis), if (c$reversivel) ", ao final de cada período." else if (o$t > 1) paste0(", em ", numero_f(o$t), " avaliações (", m(metodo_lista(o$rotulos)), ").") else ", em uma única avaliação.")
  if (o$k > 1) avaliadas <- paste0(avaliadas, " As medidas ", verbo("serão tomadas", "foram tomadas"), " individualmente em cada ", m(o$unidade), ".")
  analise <- character()
  continuas <- especificacao$tipo == "Quantitativa contínua"
  if (o$k > 1 && any(continuas)) analise <- paste0("Os valores ", if (observacao_feminina) "das " else "dos ", numero_observacoes(o$k), " ", m(metodo_plural(o$unidade)), if (!all(continuas)) " nas variáveis contínuas" else "", " de cada ", local_observacao, " ", verbo("serão resumidos", "foram resumidos"), if (identical(c$tipo, "split_plot")) " pela média da subparcela, que " else " pela média da unidade, que ", verbo("constituirá", "constituiu"), " a observação utilizada na análise.")
  if (identical(c$tipo, "superficie") && any(continuas)) analise <- c(analise, planejar_sup_analise(c, verbo, all(continuas)))
  # As frases seguintes são da ANOVA; a superfície de resposta já tem as suas.
  de_anova <- !identical(c$tipo, "superficie")
  tipo_extenso <- switch(c$tipo, DIC = "delineamento inteiramente casualizado", DBC = "delineamento em blocos casualizados", DQL = if (c$reversivel) "delineamento reversível em quadrado latino" else "delineamento em quadrado latino", fatorial = "esquema fatorial em delineamento inteiramente casualizado", fatorial_dbc = "esquema fatorial em delineamento em blocos casualizados", split_plot = "esquema de parcelas subdivididas")
  continuas <- especificacao$tipo == "Quantitativa contínua"
  if (de_anova && any(continuas) && c$estimavel) analise <- c(analise, paste0(if (all(continuas)) "Os dados de cada variável" else "Os dados das variáveis quantitativas contínuas", " ", verbo("serão submetidos", "foram submetidos"), " à análise de variância (ANOVA) para o ", m(tipo_extenso), ", após a verificação da normalidade dos resíduos pelo teste de Shapiro-Wilk e da homogeneidade das variâncias pelo teste de Levene."))
  if (de_anova && any(continuas) && !c$estimavel) analise <- c(analise, paste0("Os dados ", verbo("não poderão ser submetidos", "não puderam ser submetidos"), " ao teste F usual, pois o planejamento ", verbo("não fornecerá", "não forneceu"), " graus de liberdade residuais positivos."))
  if (c$reversivel) analise <- c(analise, paste0("O modelo ", verbo("considerará", "considerou"), " os efeitos de ", m(c$ue), ", de período e de tratamento."))
  if (identical(c$tipo, "split_plot")) analise <- c(analise, paste0("O fator ", nome(1), " ", verbo("será testado", "foi testado"), " com o resíduo das parcelas, e o fator ", nome(2), " e a interação, com o resíduo das subparcelas."))
  if (de_anova && o$t > 1) analise <- c(analise, paste0("As avaliações ao longo do tempo ", verbo("serão analisadas", "foram analisadas"), " no esquema de parcelas subdivididas no tempo, considerando os efeitos do tempo e ", if (c$fatorial) "das interações entre os fatores e o tempo." else "da interação entre tratamento e tempo."))
  comparacao <- function(i) {
    if (f[[i]]$quantitativo) return(paste0("Quando o teste F ", verbo("for", "foi"), " significativo (α = 0,05), o efeito dos níveis de ", nome(i), " ", verbo("será descrito", "foi descrito"), " por regressão polinomial, adotando-se o modelo de maior grau significativo."))
    paste0("Quando o teste F ", verbo("for", "foi"), " significativo (α = 0,05), as médias ", if (c$fatorial) paste0("dos níveis de ", nome(i)) else "dos tratamentos", " ", verbo("serão comparadas", "foram comparadas"), " pelo teste de Tukey.")
  }
  if (de_anova && any(continuas) && c$estimavel) {
    if (c$fatorial) analise <- c(analise, paste0("Havendo interação significativa entre ", nome(1), " e ", nome(2), ", ", verbo("será realizado", "foi realizado"), " o desdobramento, estudando-se cada fator dentro dos níveis do outro; na ausência de interação, os efeitos principais ", verbo("serão analisados", "foram analisados"), " separadamente."))
    analise <- c(analise, vapply(seq_along(f), comparacao, character(1)))
  }
  for (i in which(!continuas)) analise <- c(analise, paste0("Para ", variaveis[i], ", ", verbo("será considerada", "foi considerada"), " a seguinte orientação: ", metodo_orientacao_tipo(especificacao$tipo[i]), ", preservando os níveis de casualização e a dependência entre registros."))
  secoes <- c(delineamento = desenho, unidades = trimws(unidade), casualizacao = sorteio, variaveis = avaliadas, analise = paste(analise, collapse = " "))
  list(marcadas = secoes, texto = metodo_limpar(secoes), titulos = c("Delineamento experimental", "Unidades experimentais e disposição", "Casualização", "Variáveis avaliadas", "Análise estatística"))
}

# Os desdobramentos repartem o GL do fator; não são fontes adicionais da soma.
metodo_quadro_anova <- function(c) {
  if (identical(c$tipo, "superficie")) return(planejar_sup_quadro(c))
  o <- c$observacoes
  if (identical(c$tipo, "split_plot") && o$t > 1) return(list(tabela = NULL, nota = "Este esquema (parcelas sub-subdivididas no tempo) exige um quadro mais complexo, que não é exibido aqui. Recomenda-se a análise por modelo misto com apoio de um estatístico."))
  linhas <- list()
  adicionar <- function(id, fonte, gl, tipo = "fonte", fator = 0L) {
    linhas[[length(linhas) + 1L]] <<- data.frame(id = id, Fonte = fonte, GL = as.integer(gl), SQ = "·", QM = "·", F = "·", tipo = tipo, fator = fator, check.names = FALSE)
  }
  fator_nome <- function(i) if (tolower(c$fatores[[i]]$nome) == "tratamento") "Tratamentos" else c$fatores[[i]]$nome
  if (c$em_blocos) adicionar("blocos", "Blocos", c$r - 1)
  if (identical(c$tipo, "DQL")) {
    adicionar("linha", if (c$reversivel) paste0(toupper(substr(c$ues, 1, 1)), substring(c$ues, 2)) else "Linhas", c$a - 1)
    adicionar("coluna", if (c$reversivel) "Períodos" else "Colunas", c$a - 1)
  }
  adicionar("a", fator_nome(1), c$a - 1, fator = 1L)
  if (identical(c$tipo, "split_plot")) adicionar("residuo_a", "Resíduo (a)", if (c$em_blocos) (c$a - 1) * (c$r - 1) else c$a * (c$r - 1))
  if (c$fatorial) {
    adicionar("b", fator_nome(2), c$b - 1, fator = 2L)
    adicionar("ab", paste(c$fatores[[1]]$nome, "×", c$fatores[[2]]$nome), (c$a - 1) * (c$b - 1))
  }
  gl_erro <- switch(c$tipo, DIC = c$t * (c$r - 1), DBC = (c$t - 1) * (c$r - 1), DQL = (c$a - 1) * (c$a - 2), fatorial = c$t * (c$r - 1), fatorial_dbc = (c$t - 1) * (c$r - 1), split_plot = c$a * (c$b - 1) * (c$r - 1))
  nome_erro <- if (identical(c$tipo, "split_plot")) "Resíduo (b)" else if (o$t > 1) "Resíduo (a)" else if (o$k > 1) "Resíduo (erro experimental)" else "Resíduo"
  adicionar("residuo", nome_erro, gl_erro)
  if (o$t > 1) {
    adicionar("tempo", "Tempo", o$t - 1)
    if (c$fatorial) {
      adicionar("at", paste(c$fatores[[1]]$nome, "× Tempo"), (c$a - 1) * (o$t - 1))
      adicionar("bt", paste(c$fatores[[2]]$nome, "× Tempo"), (c$b - 1) * (o$t - 1))
      adicionar("abt", paste(c$fatores[[1]]$nome, "×", c$fatores[[2]]$nome, "× Tempo"), (c$a - 1) * (c$b - 1) * (o$t - 1))
    } else adicionar("trat_tempo", "Tratamento × Tempo", (c$t - 1) * (o$t - 1))
    adicionar("residuo_tempo", "Resíduo (b)", (o$t - 1) * (c$n - c$t))
  }
  if (o$k > 1) adicionar("amostragem", "Erro de amostragem", c$n * o$t * (o$k - 1))
  adicionar("total", "Total", c$n * o$t * o$k - 1, "total")
  base <- do.call(rbind, linhas)
  quadro <- list()
  for (i in seq_len(nrow(base))) {
    quadro[[length(quadro) + 1L]] <- base[i, , drop = FALSE]
    fator <- base$fator[i]
    if (fator == 0L || !c$fatores[[fator]]$quantitativo) next
    gl <- base$GL[i]; linear <- 1L; quadratico <- as.integer(gl >= 2L)
    for (j in seq_along(c(linear, quadratico, gl - linear - quadratico))) {
      valor <- c(linear, quadratico, gl - linear - quadratico)[j]
      if (valor <= 0) next
      filho <- base[i, , drop = FALSE]
      filho$id <- paste0(base$id[i], "_", c("linear", "quadratico", "desvios")[j])
      filho$Fonte <- c("Efeito linear", "Efeito quadrático", "Desvios da regressão")[j]
      filho$GL <- valor; filho$tipo <- "desdobramento"
      quadro[[length(quadro) + 1L]] <- filho
    }
  }
  tabela <- do.call(rbind, quadro); rownames(tabela) <- NULL
  # Mantém a identidade dos GL em cada combinação de camadas, inclusive regressão.
  stopifnot(all(tabela$GL >= 0), sum(tabela$GL[tabela$tipo == "fonte"]) == tabela$GL[tabela$id == "total"])
  for (i in seq_along(c$fatores)) if (c$fatores[[i]]$quantitativo) stopifnot(sum(tabela$GL[tabela$fator == i & tabela$tipo == "desdobramento"]) == c$fatores[[i]]$n - 1)
  list(tabela = tabela, nota = "GL calculados a partir do planejamento. SQ, QM e F são preenchidos após a coleta.",
    decomposicao = if (any(tabela$tipo == "desdobramento")) "As linhas recuadas de regressão repartem o GL do fator e não são somadas novamente ao Total." else "",
    estimavel = gl_erro > 0)
}

metodo_modelo <- function(c) {
  if (identical(c$tipo, "superficie")) return(planejar_sup_modelo(c))
  o <- c$observacoes
  equacao <- switch(c$tipo, DIC = "yᵢⱼ = μ + τᵢ + εᵢⱼ", DBC = "yᵢⱼ = μ + τᵢ + βⱼ + εᵢⱼ", DQL = if (c$reversivel) "yᵢⱼₖ = μ + αᵢ + πⱼ + τₖ + εᵢⱼₖ" else "yᵢⱼₖ = μ + λᵢ + γⱼ + τₖ + εᵢⱼₖ", fatorial = "yᵢⱼₖ = μ + αᵢ + βⱼ + (αβ)ᵢⱼ + εᵢⱼₖ", fatorial_dbc = "yᵢⱼₖ = μ + αᵢ + βⱼ + (αβ)ᵢⱼ + ρₖ + εᵢⱼₖ", split_plot = paste0("yᵢⱼₖ = μ + ", if (c$em_blocos) "ρₖ + " else "", "αᵢ + δᵢₖ + βⱼ + (αβ)ᵢⱼ + εᵢⱼₖ"))
  termos <- c("y" = if (identical(c$tipo, "split_plot")) "resposta da subparcela" else paste("resposta", if (c$artigo_ue == "a") "da" else "do", c$ue), "μ" = "média geral")
  if (c$fatorial) termos <- c(termos, "αᵢ" = paste("efeito de", c$fatores[[1]]$nome), "βⱼ" = paste("efeito de", c$fatores[[2]]$nome), "(αβ)ᵢⱼ" = "interação entre os dois fatores") else termos <- c(termos, "τ" = paste("efeito de", tolower(c$fatores[[1]]$nome)))
  if (c$em_blocos) termos <- c(termos, stats::setNames("efeito do bloco", if (c$fatorial) "ρₖ" else "β"))
  if (identical(c$tipo, "DQL")) termos <- c(termos, if (c$reversivel) c("αᵢ" = paste("efeito", if (c$artigo_ue == "a") "da" else "do", c$ue), "πⱼ" = "efeito do período") else c("λᵢ" = "efeito da linha", "γⱼ" = "efeito da coluna"))
  if (identical(c$tipo, "split_plot")) termos <- c(termos, "δᵢₖ" = "erro entre parcelas", "εᵢⱼₖ" = "erro entre subparcelas") else termos <- c(termos, "ε" = "erro experimental")
  indices <- if (c$fatorial) sprintf("i = 1, …, %d (%s); j = 1, …, %d (%s); k = 1, …, %d (%s).", c$a, c$fatores[[1]]$nome, c$b, c$fatores[[2]]$nome, c$r, if (c$em_blocos) "blocos" else "repetições") else if (identical(c$tipo, "DQL")) sprintf("i, j, k = 1, …, %d (%s).", c$a, if (c$reversivel) paste(c$ues, "períodos e tratamentos", sep = ", ") else "linhas, colunas e tratamentos") else sprintf("i = 1, …, %d (tratamentos); j = 1, …, %d (%s).", c$t, c$r, if (c$em_blocos) "blocos" else "repetições")
  if (o$t > 1) {
    # Distingue o erro entre UEs do erro das avaliações dentro da mesma UE.
    if (c$fatorial) equacao <- paste0("yᵢⱼₖₕ = μ + αᵢ + βⱼ + (αβ)ᵢⱼ + ", if (c$em_blocos) "ρₖ + " else "", if (identical(c$tipo, "split_plot")) "δᵢₖ + " else "", "uᵢⱼₖ + θₕ + (αθ)ᵢₕ + (βθ)ⱼₕ + (αβθ)ᵢⱼₕ + εᵢⱼₖₕ") else if (identical(c$tipo, "DQL")) equacao <- "yᵢⱼₖₕ = μ + λᵢ + γⱼ + τₖ + uᵢⱼ₍ₖ₎ + θₕ + (τθ)ₖₕ + εᵢⱼₖₕ" else equacao <- paste0("yᵢⱼₕ = μ + τᵢ + ", if (c$em_blocos) "βⱼ + " else "", "uᵢⱼ + θₕ + (τθ)ᵢₕ + εᵢⱼₕ")
    termos[is.element(names(termos), c("ε", "εᵢⱼₖ"))] <- "erro das avaliações na UE"
    termos <- c(termos, "u" = "variação entre UEs", "θₕ" = "efeito do tempo", if (c$fatorial) c("αθ, βθ, αβθ" = "interações dos fatores com o tempo") else c("τθ" = "interação entre tratamento e tempo"))
    indices <- paste(indices, sprintf("h = 1, …, %d (avaliações).", o$t))
  }
  if (o$k > 1) {
    partes <- strsplit(equacao, " = ", fixed = TRUE)[[1]]
    equacao <- paste0(partes[1], "ₗ = ", partes[2], if (o$t > 1) " + ηₗ₍UE,h₎" else " + ηₗ₍UE₎")
    termos <- c(termos, "ηₗ₍UE₎" = paste("erro de amostragem, entre", metodo_plural(o$unidade), if (identical(c$tipo, "split_plot") || c$artigo_ue == "a") "da mesma" else "do mesmo", if (identical(c$tipo, "split_plot")) "subparcela" else c$ue))
    indices <- paste(indices, sprintf("l = 1, …, %d (observações por UE).", o$k))
  }
  list(equacao = equacao, termos = termos, indices = indices)
}

metodo_hipoteses <- function(c, especificacao, indice = 1L) {
  indice <- max(1L, min(nrow(especificacao), as.integer(indice)))
  nome <- tolower(metodo_texto(especificacao$nome_extenso[indice], especificacao$nome_reduzido[indice]))
  artigo <- if (is.element("artigo", names(especificacao))) especificacao$artigo[indice] else metodo_artigo(nome)
  if (!is.element(artigo, c("a", "o"))) artigo <- metodo_artigo(nome)
  resposta <- paste(artigo, nome)
  if (identical(c$tipo, "superficie")) return(planejar_sup_hipoteses(c, resposta))
  de_resposta <- paste(if (artigo == "a") "da" else "do", nome)
  sujeito <- paste0(toupper(substr(resposta, 1, 1)), substring(resposta, 2))
  media <- if (artigo == "a") "média" else "médio"
  pares <- list()
  adicionar <- function(id, titulo, h0, h1, s0, s1) pares[[length(pares) + 1L]] <<- list(id = id, titulo = titulo, h0 = h0, h1 = h1, s0 = s0, s1 = s1)
  for (i in seq_along(c$fatores)) {
    f <- c$fatores[[i]]; fator <- tolower(f$nome)
    if (f$quantitativo) {
      for (grau in seq_len(min(2L, f$n - 1L))) {
        adv <- c("linearmente", "de forma quadrática")[grau]; simbolo <- c("β₁", "β₂")[grau]
        adicionar(paste0("f", i, "g", grau), paste(f$nome, c("linear", "quadrático")[grau]), paste(sujeito, media, "não varia", adv, "com", metodo_artigo(fator), paste0(fator, ".")), paste(sujeito, media, "varia", adv, "com", metodo_artigo(fator), paste0(fator, ".")), paste(simbolo, "= 0"), paste(simbolo, "≠ 0"))
      }
    } else {
      grupo <- if (tolower(f$nome) == "tratamento") "tratamentos" else paste("níveis de", fator)
      simbolo <- if (length(c$fatores) == 1) "τ" else c("α", "β")[i]
      adicionar(paste0("f", i), if (tolower(f$nome) == "tratamento") "Tratamentos" else f$nome,
        paste(sujeito, media, "é igual em todos os", paste0(grupo, ".")),
        paste0(if (tolower(f$nome) == "tratamento") "Pelo menos um tratamento" else paste("Pelo menos um nível de", fator), " tem ", nome, " ", media, " diferente dos demais."),
        paste0(simbolo, "₁ = … = ", simbolo, if (c$fatorial) c("ₐ", "ᵦ")[i] else "ₜ", " = 0"), paste0("pelo menos um ", simbolo, "ᵢ ≠ 0"))
    }
  }
  if (c$fatorial) adicionar("ab", paste(c$fatores[[1]]$nome, "×", c$fatores[[2]]$nome), paste0("O efeito de ", tolower(c$fatores[[1]]$nome), " sobre ", resposta, " é o mesmo em todos os níveis de ", tolower(c$fatores[[2]]$nome), "."), paste0("O efeito de ", tolower(c$fatores[[1]]$nome), " sobre ", resposta, " depende do nível de ", tolower(c$fatores[[2]]$nome), "."), "(αβ)ᵢⱼ = 0 para todo i, j", "existe (αβ)ᵢⱼ ≠ 0")
  if (c$observacoes$t > 1) {
    adicionar("tempo", "Tempo", paste(sujeito, media, "é igual em todas as avaliações."), paste(sujeito, media, "muda entre as avaliações."), "θ₁ = … = θₘ = 0", "pelo menos um θₕ ≠ 0")
    if (!c$fatorial) adicionar("trat_tempo", "Tratamento × Tempo", paste0("A evolução ", de_resposta, " ao longo do tempo é a mesma em todos os tratamentos."), paste0("A evolução ", de_resposta, " ao longo do tempo depende do tratamento."), "(τθ)ᵢₕ = 0 para todo i, h", "existe (τθ)ᵢₕ ≠ 0") else {
      for (i in 1:2) adicionar(paste0("f", i, "tempo"), paste(c$fatores[[i]]$nome, "× Tempo"), paste0("O efeito de ", tolower(c$fatores[[i]]$nome), " sobre ", resposta, " é o mesmo em todas as avaliações."), paste0("O efeito de ", tolower(c$fatores[[i]]$nome), " sobre ", resposta, " depende da avaliação."), paste0("(", c("αθ", "βθ")[i], ") = 0"), paste0("existe (", c("αθ", "βθ")[i], ") ≠ 0"))
      adicionar("abtempo", "Interação × Tempo", paste0("A interação entre ", tolower(c$fatores[[1]]$nome), " e ", tolower(c$fatores[[2]]$nome), " sobre ", resposta, " é a mesma em todas as avaliações."), paste0("A interação entre os fatores sobre ", resposta, " depende da avaliação."), "(αβθ)ᵢⱼₕ = 0 para todo i, j, h", "existe (αβθ)ᵢⱼₕ ≠ 0")
    }
  }
  pares
}
metodo_pressupostos <- function(c) {
  if (identical(c$tipo, "superficie")) return(planejar_sup_pressupostos(c))
  itens <- c("Independência dos erros: casualização e conferência da condução do experimento.", "Normalidade dos resíduos: teste de Shapiro-Wilk.", "Homogeneidade das variâncias: teste de Levene.")
  if (c$em_blocos) itens <- c(itens, "Aditividade entre blocos e tratamentos: teste de Tukey para não aditividade.")
  if (c$reversivel) itens <- c(itens, paste0("Ausência de efeito residual entre períodos: ", if (nzchar(metodo_texto(c$plano$adaptacao))) paste0("adequação do intervalo de adaptação de ", c$plano$adaptacao, ".") else "definir e justificar o intervalo de adaptação."))
  if (c$observacoes$t > 1) itens <- c(itens, if (c$observacoes$t > 2) "Esfericidade: teste de Mauchly." else "Esfericidade: automaticamente satisfeita com duas avaliações.")
  itens
}

metodologia_experimental_conteudo <- function(especificacao, plano, unidade = "tanque", unidade_livre = "", quantitativos = list(), tempo = "futuro", ...) {
  c <- metodo_contexto(plano, unidade, unidade_livre, quantitativos)
  # Conserva os campos de leitura da API anterior; tela e Word usam as cinco seções.
  anterior <- metodologia_dic_conteudo(especificacao, plano, unidade = unidade, unidade_livre = unidade_livre, ...)
  anterior$contexto <- c; anterior$especificacao <- especificacao; anterior$tempo <- tempo
  anterior$secoes <- metodo_secoes(c, especificacao, tempo)
  if (!c$valido) { anterior$secoes <- NULL; anterior$invalido <- "Informe pelo menos dois níveis por fator e confirme os campos do planejamento."; return(anterior) }
  anterior$quadro <- metodo_quadro_anova(c); anterior$modelo <- metodo_modelo(c)
  anterior$pares <- metodo_hipoteses(c, especificacao); anterior$pressupostos_metodo <- metodo_pressupostos(c)
  anterior$nota_metodo <- "Os trechos destacados vêm da configuração. Revise o texto para que corresponda ao protocolo realmente executado."
  anterior
}

# Apresentação sem inserir HTML no texto que será copiado ou exportado.
metodo_destacar_ui <- function(texto) {
  partes <- strsplit(texto, "[⟦⟧]")[[1]]
  fragmentos <- vapply(seq_along(partes), function(i) {
    seguro <- htmltools::htmlEscape(partes[i])
    if (i %% 2 == 0) paste0("<mark>", seguro, "</mark>") else seguro
  }, character(1))
  shiny::HTML(paste0(fragmentos, collapse = ""))
}

metodo_secoes_ui <- function(conteudo, ns) {
  if (!is.null(conteudo$invalido)) return(shiny::p(conteudo$invalido))
  s <- conteudo$secoes
  secao <- function(i) shiny::tags$section(class = paste("met-secao", paste0("met-secao-", i)),
    shiny::div(class = "met-secao-cabecalho", shiny::tags$h6(s$titulos[i])),
    shiny::p(id = ns(paste0("metodo_texto_", i)), class = "met-secao-texto", `data-metodo-texto` = unname(s$texto[i]), metodo_destacar_ui(s$marcadas[i])))
  shiny::div(id = ns("metodo_secoes"), class = "met-secoes", shiny::div(class = "met-texto-coluna", lapply(1:3, secao)), shiny::div(class = "met-texto-coluna", lapply(4:5, secao)))
}

metodo_resumo_ui <- function(conteudo) {
  if (!is.null(conteudo$invalido)) return(NULL)
  c <- conteudo$contexto; p <- c$plano
  valores <- list(Delineamento = if (c$reversivel) "DQL reversível" else experimental_tipo_info(c$tipo)$sigla)
  for (i in seq_along(c$fatores)) valores[[if (c$fatorial) paste("Fator", c("A", "B")[i]) else "Tratamentos"]] <- paste0(if (c$fatorial) paste0(c$fatores[[i]]$nome, ": ") else "", c$fatores[[i]]$n, " (", if (identical(c$tipo, "superficie")) planejar_sup_lista(c$fatores[[i]]$niveis, c$fatores[[i]]$unidade) else metodo_lista(c$fatores[[i]]$niveis), ")")
  if (!identical(c$tipo, "DQL")) valores[[if (c$em_blocos) "Blocos" else "Repetições"]] <- c$r
  valores[["Unidades experimentais"]] <- paste(if (c$reversivel) c$a else if (identical(c$tipo, "split_plot")) c$parcelas else c$n, c$ues)
  if (!c$reversivel) valores$Disposição <- metodo_texto(p$disposicao, "Grade")
  if (!c$reversivel) valores[["Observações por UE"]] <- if (c$observacoes$k > 1) paste(c$observacoes$k, metodo_plural(c$observacoes$unidade)) else "1"
  valores$Avaliações <- if (c$reversivel) paste(c$a, "períodos") else c$observacoes$t
  valores$Semente <- c$semente
  if (isTRUE(p$metodo_pendente)) valores$Croqui <- "Por confirmar"
  shiny::div(class = "met-resumo", lapply(names(valores), function(nome) shiny::div(class = "met-resumo-item", title = paste(nome, valores[[nome]], sep = ": "), shiny::span(class = "met-resumo-rotulo", nome), shiny::strong(valores[[nome]]))))
}
metodo_quadro_ui <- function(quadro) {
  if (is.null(quadro$tabela)) return(shiny::p(class = "met-nota", quadro$nota))
  d <- quadro$tabela
  shiny::tagList(
    shiny::tags$table(class = paste("met-anova", if (nrow(d) > 12) "met-anova-densa"), shiny::tags$thead(shiny::tags$tr(lapply(c("Fonte de variação", "GL", "SQ", "QM", "F"), shiny::tags$th))),
      shiny::tags$tbody(lapply(seq_len(nrow(d)), function(i) shiny::tags$tr(class = paste0("met-anova-", d$tipo[i]), `data-fonte` = d$id[i],
        shiny::tags$td(d$Fonte[i]), shiny::tags$td(d$GL[i]), shiny::tags$td(class = "met-ponto", "·"), shiny::tags$td(class = "met-ponto", "·"), shiny::tags$td(class = "met-ponto", "·"))))),
    shiny::p(class = "met-quadro-nota", quadro$nota),
    if (nzchar(quadro$decomposicao)) shiny::p(class = "met-quadro-nota", quadro$decomposicao),
    if (!isTRUE(quadro$estimavel)) shiny::p(class = "met-nota", "Não há GL residuais positivos para calcular o teste F neste planejamento."))
}
metodo_modelo_ui <- function(conteudo) {
  if (!is.null(conteudo$invalido)) return(NULL)
  m <- conteudo$modelo; c <- conteudo$contexto
  shiny::tagList(shiny::div(class = "met-equacao", role = "math", m$equacao),
    shiny::p(class = "met-termos", lapply(seq_along(m$termos), function(i) shiny::tagList(shiny::strong(names(m$termos)[i], ": "), unname(m$termos[i]), if (i < length(m$termos)) "; " else "."))),
    shiny::p(class = "met-indices", m$indices))
}
metodo_hipoteses_ui <- function(pares, nota) {
  shiny::tagList(lapply(pares, function(h) shiny::tags$section(class = "met-hipotese", shiny::h6(h$titulo),
    shiny::p(shiny::strong("H₀: "), h$h0), shiny::p(class = "met-simbolos", paste("H₀:", h$s0)),
    shiny::p(shiny::strong("H₁: "), h$h1), shiny::p(class = "met-simbolos", paste("H₁:", h$s1)))), shiny::p(class = "met-nota-controle", nota))
}
metodo_nota_controle <- function(c) {
  if (identical(c$tipo, "superficie")) return("Leia nesta ordem. Sem evidência de curvatura, não há ponto ótimo a relatar.")
  if (c$em_blocos) return("O efeito de bloco entra no modelo para reduzir o resíduo, mas não é objeto de hipótese.")
  if (identical(c$tipo, "DQL")) return(if (c$reversivel) paste0("Os ", c$ues, " e os períodos entram no modelo para controlar a variação, mas não são objeto de hipótese.") else "Linhas e colunas entram no modelo para controlar a variação, mas não são objeto de hipótese.")
  "As hipóteses se referem aos fatores de interesse; as repetições permitem estimar o erro experimental."
}
metodo_texto_completo <- function(conteudo) paste(paste(conteudo$secoes$titulos, conteudo$secoes$texto, sep = "\n"), collapse = "\n\n")

# ---- Relatório Word do planejamento experimental ------------------------------
# O relatório reúne o que o pesquisador leva para o campo: o croqui com a
# disposição sorteada, a tabela dos tratamentos com as cores do croqui, as
# variáveis de resposta, a ficha de coleta e o texto do método.

# Clareia uma cor misturando-a com branco, para o fundo das linhas da ficha.
relatorio_exp_cor_clara <- function(cor, branco = 0.55) {
  m <- grDevices::col2rgb(cor) / 255
  m <- m * (1 - branco) + branco
  grDevices::rgb(m[1, ], m[2, ], m[3, ])
}

# Tabela no tema Ocean: cabeçalho NAVY, Calibri, largura da página.
relatorio_exp_tabela <- function(df, tamanho = 9) {
  ft <- flextable::flextable(df)
  ft <- flextable::font(ft, fontname = "Calibri", part = "all")
  ft <- flextable::fontsize(ft, size = tamanho, part = "all")
  ft <- flextable::bold(ft, part = "header")
  ft <- flextable::color(ft, color = "white", part = "header")
  ft <- flextable::bg(ft, bg = "#0F3B5F", part = "header")
  borda <- officer::fp_border(color = "#C9D3DC", width = 0.5)
  ft <- flextable::border_remove(ft)
  ft <- flextable::hline(ft, border = borda, part = "body")
  ft <- flextable::hline_bottom(ft, border = officer::fp_border(color = "#0F3B5F", width = 1), part = "body")
  ft <- flextable::align(ft, align = "center", part = "all")
  ft <- flextable::padding(ft, padding.top = 2, padding.bottom = 2, part = "all")
  flextable::set_table_properties(ft, layout = "autofit", width = 1)
}

# Coluna da tabela cujos valores dão a cor do croqui (tratamento, fator A ou subparcela).
relatorio_exp_coluna_cor <- function(df, cores) {
  if (is.null(cores) || !length(cores) || !nrow(df)) return(NULL)
  for (nome in names(df)) {
    v <- as.character(df[[nome]]); v <- v[!is.na(v)]
    if (length(v) && all(is.element(v, names(cores)))) return(nome)
  }
  NULL
}

# Pinta cada linha com a cor clara do tratamento e a célula da chave com a cor do croqui.
relatorio_exp_colorir <- function(ft, df, cores) {
  chave <- relatorio_exp_coluna_cor(df, cores)
  if (is.null(chave)) return(ft)
  valores <- as.character(df[[chave]])
  for (i in seq_len(nrow(df))) {
    cor <- cores[[valores[i]]]
    ft <- flextable::bg(ft, i = i, bg = relatorio_exp_cor_clara(cor), part = "body")
    ft <- flextable::bg(ft, i = i, j = chave, bg = cor, part = "body")
  }
  flextable::bold(ft, j = chave, part = "body")
}

# Desenha o croqui num PNG e devolve largura e altura (polegadas) para o Word.
relatorio_exp_croqui_png <- function(plano, arquivo) {
  reversivel <- identical(plano$design_type, "DQL") && identical(plano$aplicacao, "reversivel")
  # Até 4 linhas de unidades, 4,8 polegadas de altura; cada linha a mais ganha meia
  # polegada, para os números não encostarem nos círculos de baixo (máximo de 8).
  linhas <- if (reversivel || is.null(plano$geometria$dados$y)) 4L else length(unique(round(plano$geometria$dados$y, 3)))
  largura <- 6.3
  altura <- min(8, 4.8 + 0.5 * max(0, linhas - 4))
  # Desenha para essa área (96 pontos por polegada), como a tela faz com o painel:
  # na grade, serpentina e estante, as colunas se espalham pela largura.
  grafico <- if (reversivel) plotar_dql_reversivel(plano) else
    plotar_disposicao(plano$geometria, largura = largura * 96, altura = altura * 96, observacoes = plano$observacoes)
  # O título do Word e a legenda já dizem o que é.
  grafico <- grafico + ggplot2::labs(title = NULL, subtitle = NULL)
  # Nas disposições que não se espalham (linear, agrupamentos, anéis), a altura segue o desenho.
  proporcao <- tryCatch({
    painel <- ggplot2::ggplot_build(grafico)$layout$panel_params[[1]]
    diff(painel$y.range) / diff(painel$x.range)
  }, error = function(e) NA_real_)
  if (is.finite(proporcao) && proporcao > 0) {
    necessaria <- largura * proporcao * 0.92 + 1.3
    if (necessaria < altura) altura <- max(3.6, necessaria)
    if (necessaria > altura) largura <- max(3.8, (altura - 1.3) / (proporcao * 0.92))
  }
  ggplot2::ggsave(arquivo, grafico, width = largura, height = altura, dpi = 200, bg = "white")
  c(largura, altura)
}

metodologia_experimental_exportar_docx <- function(conteudo, arquivo, incluir_modelo = FALSE, plano = NULL, ficha = NULL) {
  if (is.null(conteudo$secoes)) stop("Complete a configuração antes de baixar o método.")
  doc <- officer::read_docx()
  doc <- officer::body_set_default_section(doc, officer::prop_section(
    page_size = officer::page_size(width = 8.27, height = 11.69),
    page_margins = officer::page_mar(top = 0.98, bottom = 0.79, left = 0.98, right = 0.79)))
  paragrafo <- function(texto, titulo = FALSE, preso = FALSE) {
    doc <<- officer::body_add_fpar(doc, officer::fpar(officer::ftext(texto, officer::fp_text(font.family = if (titulo) "Cambria" else "Calibri", font.size = if (titulo) 13 else 11, bold = titulo, color = if (titulo) "#0F3B5F" else "#222222")), fp_p = officer::fp_par(text.align = if (titulo) "left" else "justify", padding.top = if (titulo) 10 else 2, padding.bottom = if (titulo) 4 else 4, keep_with_next = preso || titulo || startsWith(texto, "H₀:"))))
  }
  # A legenda de tabela vem antes dela e fica presa a ela; a de figura vem depois e não se prende ao que segue.
  legenda <- function(texto, presa = TRUE) {
    doc <<- officer::body_add_fpar(doc, officer::fpar(officer::ftext(texto, officer::fp_text(font.family = "Calibri", font.size = 9.5, italic = TRUE, color = "#4A5560")), fp_p = officer::fp_par(text.align = "left", padding.top = 2, padding.bottom = 8, keep_with_next = presa)))
  }
  nota <- function(texto) {
    doc <<- officer::body_add_fpar(doc, officer::fpar(officer::ftext(texto, officer::fp_text(font.family = "Calibri", font.size = 9, color = "#4A5560")), fp_p = officer::fp_par(text.align = "justify", padding.top = 4, padding.bottom = 6)))
  }
  # Tabelas curtas não se partem entre páginas; a ficha, longa, pode seguir na próxima.
  tabela <- function(ft, junta = TRUE) {
    if (junta) ft <- flextable::paginate(ft, init = TRUE, hdr_ftr = TRUE)
    doc <<- flextable::body_add_flextable(doc, ft, align = "center")
  }
  relatorio <- incluir_modelo && !is.null(plano)
  if (relatorio) {
    info <- experimental_tipo_info(plano$design_type)
    doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext("Relatório do planejamento experimental",
      officer::fp_text(font.family = "Cambria", font.size = 20, bold = TRUE, color = "#0F3B5F"))))
    doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext(info$titulo,
      officer::fp_text(font.family = "Calibri", font.size = 13, color = "#2E7D8F")), fp_p = officer::fp_par(padding.bottom = 2)))
    doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext(paste("Gerado pela Trilha em", format(Sys.Date(), "%d/%m/%Y")),
      officer::fp_text(font.family = "Calibri", font.size = 9, color = "#4A5560")), fp_p = officer::fp_par(padding.bottom = 10)))

    # Resumo do planejamento em duas colunas.
    coleta <- plano$coleta_espacial
    respostas <- conteudo$especificacao
    nomes_resp <- ifelse(nzchar(trimws(respostas$nome_extenso)), respostas$nome_extenso, respostas$nome_reduzido)
    reversivel <- identical(plano$design_type, "DQL") && identical(plano$aplicacao, "reversivel")
    tratamentos <- unique(as.character(plano$df$Tratamento))
    # Na ordem em que os níveis foram digitados, não na ordem do sorteio.
    ordem <- if (!is.null(plano$levels_vec) && all(is.element(tratamentos, plano$levels_vec))) plano$levels_vec else if (identical(plano$design_type, "superficie")) names(plano$level_colors) else sort(tratamentos)
    tratamentos <- intersect(ordem, tratamentos)
    m <- plano$metadados_coleta
    itens <- c(
      "Delineamento" = info$titulo,
      "Tratamentos" = paste0(length(tratamentos), " (", paste(tratamentos, collapse = if (any(grepl(",", tratamentos, fixed = TRUE))) "; " else ", "), ")"),
      "Unidades experimentais (UEs)" = if (reversivel) "" else as.character(length(unique(plano$df$UE))),
      "Unidades acompanhadas" = if (reversivel) paste(length(plano$levels_vec), "(cada uma recebe todos os tratamentos, um por período)") else "",
      "Períodos" = if (reversivel) as.character(length(plano$levels_vec)) else "",
      "Disposição" = if (!is.null(m$Disposição)) m$Disposição else "",
      "Semente do sorteio" = as.character(plano$seed),
      "Variáveis de resposta" = paste(nomes_resp, collapse = ", "))
    if (isTRUE(plano$observacoes$ativa)) itens <- c(itens, "Registros por UE" = experimental_resumo_observacoes(plano))
    if (identical(plano$design_type, "DIC") && !is.null(plano$reps)) itens <- append(itens, c("Repetições por tratamento" = as.character(plano$reps)), after = 2)
    if (identical(plano$design_type, "superficie")) itens <- append(itens, stats::setNames(
      c(planejar_sup_lista(plano$fator_a_levels, plano$fator_a_unidade), planejar_sup_lista(plano$fator_b_levels, plano$fator_b_unidade), as.character(plano$reps)),
      c(plano$fator_a_name, plano$fator_b_name, "Repetições por combinação")), after = 2)
    # No DBC, o bloco faz o papel da repetição: cada bloco recebe todos os tratamentos uma vez.
    em_blocos <- is.element(plano$design_type, c("DBC", "fatorial_dbc")) && "Bloco" %in% names(plano$df)
    if (em_blocos) {
      n_blocos <- length(unique(plano$df$Bloco))
      itens <- append(itens, c("Blocos" = sprintf("%d (cada bloco recebe %s %d %s uma vez)", n_blocos,
        if (identical(plano$design_type, "DBC")) "os" else "as", length(tratamentos),
        if (identical(plano$design_type, "DBC")) "tratamentos" else "combinações")), after = 2)
    }
    itens <- itens[nzchar(itens)]
    resumo <- data.frame(Item = names(itens), Valor = unname(itens), check.names = FALSE)
    ft <- relatorio_exp_tabela(resumo, 10)
    ft <- flextable::delete_part(ft, part = "header")
    ft <- flextable::bold(ft, j = 1)
    ft <- flextable::color(ft, j = 1, color = "#0F3B5F")
    ft <- flextable::bg(ft, j = 1, bg = "#E8F1F3")
    ft <- flextable::align(ft, align = "left", part = "all")
    ft <- flextable::hline_top(ft, border = officer::fp_border(color = "#0F3B5F", width = 1), part = "body")
    paragrafo("Resumo do planejamento", TRUE)
    tabela(ft)

    # Croqui.
    cores <- plano$geometria$metadados$cores
    if (is.null(cores)) cores <- plano$level_colors
    imagem <- tempfile(fileext = ".png"); on.exit(unlink(imagem), add = TRUE)
    tamanho <- tryCatch(relatorio_exp_croqui_png(plano, imagem), error = function(e) NULL)
    if (!is.null(tamanho)) {
      paragrafo("Esquema de distribuição das unidades", TRUE)
      # A figura fica presa à legenda: se não couberem juntas, passam juntas para a página seguinte.
      doc <- officer::body_add_fpar(doc, officer::fpar(officer::external_img(imagem, width = tamanho[1], height = tamanho[2]),
        fp_p = officer::fp_par(text.align = "center", keep_with_next = TRUE)))
      texto_figura <- if (reversivel) sprintf("Figura 1. Sequência dos tratamentos no crossover (semente %s): cada unidade recebe um tratamento em cada período, e as cores identificam os tratamentos.", plano$seed) else
        sprintf("Figura 1. Croqui da área experimental, com as unidades dispostas em %s (semente %s). As cores identificam os tratamentos e os números indicam a ordem de coleta.",
          tolower(if (!is.null(m$Disposição)) m$Disposição else "grade"), plano$seed)
      # No DBC, o croqui desenha cada bloco dentro de um contorno tracejado.
      if (em_blocos && isTRUE(plano$geometria$metadados$tem_grupos))
        texto_figura <- paste(texto_figura, "Os contornos tracejados delimitam os blocos; cada bloco tem uma unidade de cada",
          if (identical(plano$design_type, "DBC")) "tratamento." else "combinação.")
      legenda(texto_figura, presa = FALSE)
    }

    # Tratamentos, com as cores do croqui.
    if (identical(plano$design_type, "superficie")) { coleta <- planejar_sup_tabela_texto(coleta, plano); if (!is.null(ficha)) ficha <- planejar_sup_tabela_texto(as.data.frame(ficha, check.names = FALSE), plano) }
    if (!is.null(coleta) && "Tratamento" %in% names(coleta)) {
      contagem <- table(factor(coleta$Tratamento, levels = intersect(c(tratamentos, sort(unique(coleta$Tratamento))), unique(coleta$Tratamento))))
      fatores <- setdiff(names(coleta), c("UE", "Bloco", "Linha", "Coluna", "Parcela", "Subparcela", "Posição", "Tratamento", "Coleta"))
      # Só entram as colunas que são atributo do tratamento (fatores de um fatorial), não bloco, período ou unidade.
      fatores <- fatores[vapply(fatores, function(f) all(!is.na(coleta[[f]])) && all(tapply(coleta[[f]], coleta$Tratamento, function(x) length(unique(x))) == 1L), logical(1))]
      trat <- unique(coleta[, c(fatores, "Tratamento"), drop = FALSE])
      trat <- trat[match(names(contagem), trat$Tratamento), , drop = FALSE]
      trat[[if (reversivel) "Avaliações (unidade × período)" else "Unidades experimentais"]] <- as.integer(contagem)
      rownames(trat) <- NULL
      paragrafo("Tratamentos", TRUE)
      legenda(if (reversivel) "Tabela 1. Tratamentos e número de avaliações de cada um. As cores são as mesmas do esquema." else "Tabela 1. Tratamentos e número de unidades experimentais. As cores são as mesmas do croqui.")
      tabela(relatorio_exp_colorir(relatorio_exp_tabela(trat, 10), trat, cores))
    }

    # Variáveis de resposta.
    variaveis <- data.frame(
      "Variável" = nomes_resp,
      "Coluna na planilha" = respostas$nome_reduzido,
      "Tipo" = respostas$tipo,
      "Unidade" = respostas$unidade,
      "Faixa ou níveis" = respostas$faixa_ou_niveis,
      "Descrição" = respostas$descricao, check.names = FALSE)
    variaveis[] <- lapply(variaveis, function(x) { x <- as.character(x); x[is.na(x)] <- ""; x })
    manter <- vapply(variaveis, function(x) any(nzchar(trimws(x))), logical(1)); manter[1:3] <- TRUE
    variaveis <- variaveis[, manter, drop = FALSE]
    paragrafo("Variáveis de resposta", TRUE)
    legenda("Tabela 2. Variáveis que serão medidas em cada unidade experimental.")
    ft <- relatorio_exp_tabela(variaveis, 10)
    ft <- flextable::align(ft, j = intersect(c("Variável", "Descrição"), names(variaveis)), align = "left", part = "all")
    tabela(ft)

    # Ficha de campo.
    if (!is.null(ficha) && nrow(ficha)) {
      ficha <- as.data.frame(ficha, check.names = FALSE)
      ficha[] <- lapply(ficha, function(x) { x <- as.character(x); x[is.na(x)] <- ""; x })
      limite <- 150L
      mostrar <- utils::head(ficha, limite)
      # No DBC, uma linha escura marca a passagem de um bloco para o outro.
      trocas <- integer()
      if (em_blocos && "Bloco" %in% names(mostrar) && nrow(mostrar) > 1) {
        bloco <- mostrar$Bloco
        trocas <- which(bloco[-1] != bloco[-length(bloco)])
      }
      paragrafo("Ficha de campo", TRUE)
      legenda(paste0(sprintf("Tabela 3. Ficha de coleta na ordem do croqui. As colunas de resposta (%s) ficam em branco para preencher no campo.",
        paste(intersect(respostas$nome_reduzido, names(ficha)), collapse = ", ")),
        if (length(trocas)) " Uma linha escura separa os blocos." else ""))
      ft <- relatorio_exp_tabela(mostrar, if (ncol(mostrar) > 8) 8 else 9)
      ft <- relatorio_exp_colorir(ft, mostrar, cores)
      if (length(trocas)) ft <- flextable::hline(ft, i = trocas, border = officer::fp_border(color = "#0F3B5F", width = 1.5), part = "body")
      tabela(ft, junta = FALSE)
      if (nrow(ficha) > limite) nota(sprintf("A ficha completa tem %d linhas; aqui aparecem as %d primeiras. A planilha de coleta (.xlsx) traz todas.", nrow(ficha), limite))
      else nota("A mesma ficha sai na planilha de coleta (.xlsx), pronta para digitar e importar na Trilha.")
    }
  } else {
    paragrafo(paste(if (incluir_modelo) "Relatório do planejamento experimental:" else "Método experimental:", conteudo$sigla), TRUE)
  }
  if (incluir_modelo) paragrafo("Metodologia", TRUE)
  for (i in seq_along(conteudo$secoes$texto)) {
    paragrafo(conteudo$secoes$titulos[i], TRUE)
    paragrafo(conteudo$secoes$texto[i])
  }
  if (incluir_modelo) {
    paragrafo("Modelo e hipóteses", TRUE)
    if (any(conteudo$especificacao$tipo == "Quantitativa contínua")) {
    paragrafo(if (identical(plano$design_type, "superficie")) "Superfície de resposta para as variáveis quantitativas contínuas." else "Referência de ANOVA para as variáveis quantitativas contínuas.")
    doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext(conteudo$modelo$equacao, officer::fp_text(font.family = "Cambria Math", font.size = 14)), fp_p = officer::fp_par(text.align = "center", padding.top = 4, padding.bottom = 4)))
    paragrafo(paste(paste(names(conteudo$modelo$termos), conteudo$modelo$termos, sep = ": "), collapse = "; "))
    paragrafo(conteudo$modelo$indices)
    if (!is.null(conteudo$quadro$tabela)) {
      quadro <- conteudo$quadro$tabela[, c("Fonte", "GL", "SQ", "QM", "F")]
      names(quadro)[1] <- "Fonte de variação"
      quadro[] <- lapply(quadro, as.character)
      if (relatorio) legenda("Quadro da ANOVA previsto: os graus de liberdade já são conhecidos; SQ, QM e F saem dos dados.")
      ft <- relatorio_exp_tabela(quadro, 10)
      ft <- flextable::align(ft, j = 1, align = "left", part = "all")
      if (!is.null(conteudo$quadro$tabela$tipo)) {
        totais <- which(conteudo$quadro$tabela$tipo %in% c("total"))
        if (length(totais)) ft <- flextable::bold(ft, i = totais, part = "body")
      }
      tabela(ft)
    }
    paragrafo(conteudo$quadro$nota)
    }
    for (i in seq_len(nrow(conteudo$especificacao))) {
      paragrafo(conteudo$especificacao$nome_extenso[i], TRUE)
      if (!identical(conteudo$especificacao$tipo[i], "Quantitativa contínua")) { paragrafo(metodo_orientacao_tipo(conteudo$especificacao$tipo[i])); next }
      for (h in metodo_hipoteses(conteudo$contexto, conteudo$especificacao, i)) {
        paragrafo(h$titulo, TRUE); paragrafo(paste("H₀:", h$h0)); paragrafo(paste("H₁:", h$h1))
      }
    }
    paragrafo("Pressupostos", TRUE)
    itens <- if (any(conteudo$especificacao$tipo == "Quantitativa contínua")) conteudo$pressupostos_metodo else c("Preservar a independência entre UEs e a dependência dos registros da mesma UE.", "Avaliar distribuição e dispersão conforme a família escolhida.")
    # A lista de pressupostos fica inteira na mesma página.
    for (i in seq_along(itens)) paragrafo(itens[i], preso = i < length(itens))
    if (relatorio) nota("Texto do planejamento, escrito antes da coleta: adapte-o ao protocolo efetivamente realizado.")
  }
  gerado <- tempfile(fileext = ".docx"); on.exit(unlink(gerado), add = TRUE)
  print(doc, target = gerado)
  if (!file.copy(gerado, arquivo, overwrite = TRUE)) stop("Não foi possível salvar o texto do método.")
  invisible(arquivo)
}

metodo_alerta_subamostras_ui <- function(c) {
  if (c$observacoes$k <= 1) return(NULL)
  if (identical(c$tipo, "superficie")) return(shiny::p(class = "met-pseudorrepeticao", "A superfície é ajustada com a média de cada unidade. ", paste0(toupper(substr(metodo_plural(c$observacoes$unidade), 1, 1)), substring(metodo_plural(c$observacoes$unidade), 2)), " ", if (c$artigo_ue == "a") "da mesma " else "do mesmo ", c$ue, " não são repetições: usá-los assim seria pseudorrepetição."))
  if (identical(c$tipo, "split_plot")) return(shiny::p(class = "met-pseudorrepeticao", "O fator ", c$fatores[[1]]$nome, " usa o erro entre parcelas; ", c$fatores[[2]]$nome, " e a interação usam o erro entre subparcelas. O erro de amostragem, entre ", metodo_plural(c$observacoes$unidade), " da mesma subparcela, não é o denominador desses testes. Usá-lo seria pseudorrepetição. O texto do método prevê a média por subparcela."))
  shiny::p(class = "met-pseudorrepeticao", "O F de tratamentos é calculado com o erro experimental (entre ", c$ues, "), e não com o erro de amostragem (entre ", metodo_plural(c$observacoes$unidade), "). Usar o erro de amostragem seria pseudorrepetição. O quadro representa os registros individuais; o texto do método prevê a média por UE.")
}

metodo_orientacao_tipo <- function(tipo) switch(tipo,
 "Quantitativa discreta, de contagem" = "modelos de contagem, como Poisson, com avaliação da dispersão e da exposição",
 "Binária, de dois níveis" = "modelo binomial, com registro de sucessos e tentativas quando necessário",
 "Qualitativa nominal" = "comparação de frequências com procedimento compatível com o agrupamento dos registros",
 "Qualitativa ordinal" = "modelo que preserve a ordem das categorias",
 "Data ou tempo" = "definição da resposta como data, duração ou tempo até um evento antes de escolher a análise",
 "Identificador" = "uso somente para vincular os registros, sem tratar códigos como respostas numéricas",
 "modelo compatível com a escala da resposta")
