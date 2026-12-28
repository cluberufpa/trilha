# Planejar um experimento para superfície de resposta: o fatorial 3 × 3 com
# repetições, para dois fatores numéricos. É o único desenho que a Trilha sorteia
# para isso; o motivo está em docs/SUPERFICIE_DE_RESPOSTA.md.
# ---------------------------------------------------------------------------
# O sorteio é o do fatorial, gerar_delineamento_fatorial(). Aqui ficam só o que é
# próprio dele: os três níveis a partir do menor e do maior valor, os campos da
# tela e os textos do método.

# Número como o aluno escreve: vírgula decimal, sem zeros sobrando.
planejar_sup_numero <- function(x) {
  x <- vapply(signif(as.numeric(x), 12), function(v) format(v, digits = 12, scientific = FALSE, trim = TRUE), character(1))
  sub(".", ",", x, fixed = TRUE)
}

# O caminho de volta, dos níveis do sorteio para os números da planilha.
planejar_sup_valor <- function(texto) as.numeric(sub(",", ".", texto, fixed = TRUE))

# O menor valor, o do meio e o maior. O do meio sai sozinho.
planejar_sup_niveis <- function(menor, maior) planejar_sup_numero(c(menor, (menor + maior) / 2, maior))

# "22,5; 25 e 27,5": com vírgula decimal, a lista se separa por ponto e vírgula.
planejar_sup_lista <- function(niveis, unidade = "") {
  separador <- if (any(grepl(",", niveis, fixed = TRUE))) "; " else ", "
  texto <- paste0(paste(utils::head(niveis, -1), collapse = separador), " e ", utils::tail(niveis, 1))
  if (nzchar(unidade)) paste(texto, unidade) else texto
}

# "Temperatura (°C)", para as legendas e as frases.
planejar_sup_rotulo <- function(nome, unidade = "") if (nzchar(unidade)) paste0(nome, " (", unidade, ")") else nome

# Lê os campos da tela. Os nomes são os que o sorteio do fatorial espera.
planejar_sup_configuracao <- function(input) {
  texto <- function(id) { x <- input[[id]]; if (is.null(x) || !length(x) || is.na(x[1])) "" else trimws(as.character(x[1])) }
  numero <- function(id) { x <- suppressWarnings(as.numeric(input[[id]])); if (!length(x) || !is.finite(x[1])) NA_real_ else x[1] }
  niveis <- function(fator) {
    menor <- numero(paste0("sup_", fator, "_menor")); maior <- numero(paste0("sup_", fator, "_maior"))
    if (is.na(menor) || is.na(maior) || maior <= menor) character() else planejar_sup_niveis(menor, maior)
  }
  list(fator_a_name = texto("sup_a_nome"), fator_a_unidade = texto("sup_a_unidade"), fator_a_levels = niveis("a"),
    fator_b_name = texto("sup_b_nome"), fator_b_unidade = texto("sup_b_unidade"), fator_b_levels = niveis("b"),
    reps = numero("sup_reps"), seed = numero("seed"))
}

# O que impede o sorteio, em uma frase que diz o que fazer. NULL quando está tudo certo.
planejar_sup_problema <- function(cfg, respostas = character()) {
  for (f in c("a", "b")) {
    qual <- if (f == "a") "Primeiro fator" else "Segundo fator"
    if (!nzchar(cfg[[paste0("fator_", f, "_name")]])) return(paste0(qual, ": escreva o nome, como Temperatura."))
    niveis <- cfg[[paste0("fator_", f, "_levels")]]
    if (length(niveis) != 3L) return(paste0(cfg[[paste0("fator_", f, "_name")]], ": informe o menor e o maior valor, e o maior tem de passar do menor."))
    if (anyDuplicated(niveis)) return(paste0(cfg[[paste0("fator_", f, "_name")]], ": o menor e o maior valor estão próximos demais."))
  }
  nomes <- tolower(c(cfg$fator_a_name, cfg$fator_b_name))
  if (nomes[1] == nomes[2]) return("Os dois fatores têm o mesmo nome. Dê um nome a cada um.")
  if (any(nomes %in% tolower(respostas))) return("Um fator e uma resposta têm o mesmo nome. O fator é o que você define; a resposta é o que você mede.")
  NULL
}

# Sorteia com o motor do fatorial e guarda as unidades de medida ao lado.
planejar_sup_sortear <- function(cfg, respostas = "Resposta") {
  plano <- gerar_delineamento_fatorial(cfg$fator_a_name, cfg$fator_a_levels, cfg$fator_b_name, cfg$fator_b_levels,
    cfg$reps, nrows = cfg$reps, ncols = 9, seed = cfg$seed, response_var = respostas)
  plano$fator_a_unidade <- cfg$fator_a_unidade
  plano$fator_b_unidade <- cfg$fator_b_unidade
  plano
}

# Do menor ao maior valor, a cor escurece: é uma escala, e não três categorias.
planejar_sup_cores <- function(niveis) stats::setNames(c("#DCEFF0", "#9BD0D3", "#4FA3AE"), niveis)

# Os nomes das colunas dos fatores na planilha, com a mesma proteção da coleta.
planejar_sup_colunas <- function(plano, colunas) {
  nomes <- c(plano$fator_a_name, plano$fator_b_name)
  if (all(nomes %in% colunas)) nomes else paste(c("Fator A", "Fator B"), nomes, sep = ": ")
}

# No Word, os níveis saem com a vírgula decimal, como no croqui.
planejar_sup_tabela_texto <- function(tabela, plano) {
  for (coluna in intersect(planejar_sup_colunas(plano, names(tabela)), names(tabela)))
    if (is.numeric(tabela[[coluna]])) tabela[[coluna]] <- planejar_sup_numero(tabela[[coluna]])
  tabela
}

# As linhas dos fatores no dicionário: na planilha, eles são números com unidade.
planejar_sup_dicionario <- function(plano, colunas) {
  data.frame(nome_extenso = c(plano$fator_a_name, plano$fator_b_name), nome_reduzido = planejar_sup_colunas(plano, colunas),
    tipo = "Quantitativa contínua", papel = "Fator do experimento", unidade = c(plano$fator_a_unidade, plano$fator_b_unidade),
    faixa_ou_niveis = c(planejar_sup_lista(plano$fator_a_levels), planejar_sup_lista(plano$fator_b_levels)),
    descricao = "Valor aplicado à unidade, definido pelo sorteio", guia_analise = "Preditor da Superfície de Resposta", stringsAsFactors = FALSE)
}

# ---- A tela -------------------------------------------------------------------
planejar_sup_campos_ui <- function(ns) {
  fator <- function(f, titulo, nome, unidade, menor, maior) shiny::div(class = "exp-sup-fator",
    shiny::div(class = "exp-sup-campos",
      shiny::textInput(ns(paste0("sup_", f, "_nome")), titulo, nome),
      shiny::textInput(ns(paste0("sup_", f, "_unidade")), "Unidade", unidade),
      shiny::numericInput(ns(paste0("sup_", f, "_menor")), "Menor valor", menor),
      shiny::numericInput(ns(paste0("sup_", f, "_maior")), "Maior valor", maior)),
    shiny::uiOutput(ns(paste0("sup_", f, "_niveis")), class = "exp-sup-niveis"))
  shiny::tagList(fator("a", "Primeiro fator", "Temperatura", "°C", 22, 32), fator("b", "Segundo fator", "Proteína na ração", "%", 28, 40))
}

# Os três valores que saem do menor e do maior, à medida que o aluno digita.
planejar_sup_niveis_ui <- function(cfg, f) {
  niveis <- cfg[[paste0("fator_", f, "_levels")]]
  if (length(niveis) != 3L) return(shiny::span(class = "exp-sup-falta", "O maior valor tem de passar do menor."))
  shiny::tagList("Três valores: ", shiny::strong(planejar_sup_lista(niveis, cfg[[paste0("fator_", f, "_unidade")]])))
}

planejar_sup_total_ui <- function(reps) {
  if (is.na(reps) || reps != floor(reps) || reps < 2) return(shiny::span(class = "exp-sup-falta", "Informe 2 repetições ou mais."))
  shiny::tagList("3 × 3 = 9 combinações × ", reps, " repetições = ", shiny::strong(paste(9 * reps, "unidades")))
}

planejar_sup_orientacao_ui <- function() shiny::div(class = "exp-sup-orientacao",
  shiny::tags$ul(
    shiny::tags$li(shiny::strong("A faixa: "), "deixe no meio o ponto em que você espera a melhor resposta. Se ele cair na borda, não há como mostrar que a resposta volta a cair, e o ótimo não se relata."),
    shiny::tags$li(shiny::strong("A repetição: "), "é outra unidade sorteada, como outro tanque. Medir de novo o mesmo tanque não conta como repetição."),
    shiny::tags$li(shiny::strong("O ótimo: "), "é uma estimativa do modelo. Confirme-o com um novo ensaio na combinação indicada.")))

# ---- O texto do método ----------------------------------------------------------
planejar_sup_desenho <- function(c, verbo) {
  m <- metodo_marcar; f <- c$fatores
  fator <- function(i) paste0(m(tolower(f[[i]]$nome)), " (", m(planejar_sup_lista(f[[i]]$niveis, f[[i]]$unidade)), ")")
  paste0("O experimento ", verbo("será conduzido", "foi conduzido"), " em delineamento inteiramente casualizado, em esquema fatorial ", m("3 × 3"),
    ", com três valores igualmente espaçados de ", fator(1), " e de ", fator(2), ". Cada uma das nove combinações ", verbo("terá ", "teve "),
    m(if (c$r == 2) "duas" else metodo_numero(c$r)), " repetições, totalizando ", m(c$n), " unidades experimentais. A faixa de cada fator ",
    verbo("foi escolhida", "foi escolhida"), " para conter, em seu interior, a combinação de melhor resposta esperada.")
}

planejar_sup_analise <- function(c, verbo, todas) {
  f <- lapply(c$fatores, function(x) metodo_marcar(tolower(x$nome)))
  c(paste0(if (todas) "Os dados de cada variável" else "Os dados das variáveis quantitativas contínuas", " ", verbo("serão ajustados", "foram ajustados"),
      " por um modelo de superfície de resposta de segunda ordem, com os termos lineares e quadráticos de ", f[[1]], " e de ", f[[2]], " e a interação entre eles."),
    paste0("A falta de ajuste ", verbo("será testada", "foi testada"), " contra a variação entre as repetições da mesma combinação, e os resíduos ",
      verbo("serão verificados", "foram verificados"), " quanto à normalidade (Shapiro-Wilk) e à variância constante (Breusch-Pagan)."),
    paste0("Os termos de segunda ordem ", verbo("serão testados", "foram testados"), " em conjunto, pelo teste F (α = 0,05). A combinação de melhor resposta só ",
      verbo("será relatada", "foi relatada"), " se houver evidência de curvatura e se o ponto e a sua região de confiança estiverem dentro da faixa estudada."),
    if (identical(verbo("f", "p"), "f")) "A combinação indicada pelo modelo será confirmada em um novo ensaio.",
    if (c$observacoes$t > 1) paste0("Cada avaliação no tempo ", verbo("será analisada", "foi analisada"), " em separado, porque as avaliações da mesma unidade não são repetições."))
}

# Os graus de liberdade: cinco do modelo, três de falta de ajuste e o resto das repetições.
planejar_sup_quadro <- function(c) {
  linha <- function(id, fonte, gl, tipo = "fonte") data.frame(id = id, Fonte = fonte, GL = as.integer(gl), SQ = "·", QM = "·", F = "·", tipo = tipo, fator = 0L, check.names = FALSE)
  tabela <- rbind(linha("lineares", "Termos lineares", 2), linha("quadraticos", "Termos quadráticos", 2), linha("ab", "Interação", 1),
    linha("falta", "Falta de ajuste", 3), linha("residuo", "Erro puro (entre repetições)", 9 * (c$r - 1)), linha("total", "Total", 9 * c$r - 1, "total"))
  stopifnot(sum(tabela$GL[tabela$tipo == "fonte"]) == tabela$GL[tabela$id == "total"])
  list(tabela = tabela, nota = "GL calculados a partir do planejamento, com um valor por unidade experimental. SQ, QM e F são preenchidos após a coleta.",
    decomposicao = sprintf("O resíduo do modelo soma a falta de ajuste e o erro puro: %d GL.", 9L * as.integer(c$r) - 6L), estimavel = c$r > 1)
}

planejar_sup_modelo <- function(c) {
  f <- lapply(c$fatores, function(x) planejar_sup_rotulo(tolower(x$nome), x$unidade))
  list(equacao = "y = β₀ + β₁x₁ + β₂x₂ + β₁₁x₁² + β₂₂x₂² + β₁₂x₁x₂ + ε",
    termos = c("y" = paste("resposta", if (c$artigo_ue == "a") "da" else "do", c$ue), "x₁" = f[[1]], "x₂" = f[[2]],
      "β₁ e β₂" = "termos lineares", "β₁₁ e β₂₂" = "termos quadráticos, que fazem a curva", "β₁₂" = "interação", "ε" = "erro experimental"),
    indices = sprintf("São %d unidades: nove combinações com %d repetições.", as.integer(c$n), as.integer(c$r)))
}

planejar_sup_hipoteses <- function(c, resposta) {
  f <- vapply(c$fatores, function(x) x$nome, character(1)); b <- tolower(f)
  h <- function(id, titulo, h0, h1, s0, s1) list(id = id, titulo = titulo, h0 = h0, h1 = h1, s0 = s0, s1 = s1)
  um_nao <- "pelo menos um deles ≠ 0"
  list(
    h("curva", "Curvatura", paste0("Um plano, sem curva nem interação, basta para descrever ", resposta, "."), "A superfície tem curva ou interação: o plano não basta.", "β₁₁ = β₂₂ = β₁₂ = 0", um_nao),
    h("ab", paste(f, collapse = " × "), paste0("O efeito de ", b[1], " sobre ", resposta, " é o mesmo em qualquer valor de ", b[2], "."), paste0("O efeito de ", b[1], " sobre ", resposta, " depende do valor de ", b[2], "."), "β₁₂ = 0", "β₁₂ ≠ 0"),
    h("f1", f[1], paste0("Mudar ", b[1], " não altera ", resposta, "."), paste0("Mudar ", b[1], " altera ", resposta, "."), "β₁ = β₁₁ = β₁₂ = 0", um_nao),
    h("f2", f[2], paste0("Mudar ", b[2], " não altera ", resposta, "."), paste0("Mudar ", b[2], " altera ", resposta, "."), "β₂ = β₂₂ = β₁₂ = 0", um_nao),
    h("falta", "Falta de ajuste", "A superfície acompanha as médias das nove combinações.", "As médias se afastam da superfície mais do que a variação entre repetições explica.", "variação da falta de ajuste = variação entre repetições", "variação da falta de ajuste > variação entre repetições"))
}

planejar_sup_pressupostos <- function(c) c(
  "Independência dos erros: cada repetição é outra unidade sorteada, e não outra medida da mesma.",
  "Forma do modelo: teste de falta de ajuste.",
  "Normalidade dos resíduos: teste de Shapiro-Wilk.",
  "Variância constante: teste de Breusch-Pagan.")

# ---- Conceitos de apoio ----------------------------------------------------------
planejar_sup_esquema_ui <- function() shiny::div(role = "img", `aria-label` = "As nove combinações de três temperaturas e três teores de proteína",
  shiny::tags$table(class = "dic-conceito-tabela",
    shiny::tags$thead(shiny::tags$tr(lapply(c("Temperatura × Proteína", "28 %", "34 %", "40 %"), shiny::tags$th))),
    shiny::tags$tbody(lapply(c("22", "27", "32"), function(a) shiny::tags$tr(shiny::tags$th(paste(a, "°C")),
      lapply(c("28", "34", "40"), function(b) shiny::tags$td(paste(a, "×", b))))))))

# Uma resposta que sobe e desce: com o ótimo no meio e com o ótimo na borda.
planejar_sup_faixa_ui <- function() {
  quadro <- function(centro, largura, titulo) {
    curva <- function(x) 1 - ((x - centro) / largura)^2
    x <- seq(0, 1, length.out = 41); y <- curva(x)
    px <- function(v) 14 + v * 172; py <- function(v) 96 - v * 74
    pontos <- c(0, 0.5, 1)
    shiny::div(shiny::strong(titulo), shiny::tags$svg(viewBox = "0 0 200 116", width = "100%", role = "img", `aria-label` = titulo,
      shiny::tags$line(x1 = 8, y1 = 100, x2 = 192, y2 = 100, stroke = "#8da6b6", `stroke-width` = 1.5),
      shiny::tags$polyline(points = paste(sprintf("%.1f,%.1f", px(x), py(y)), collapse = " "), fill = "none", stroke = "#2E7D8F", `stroke-width` = 2.5),
      lapply(pontos, function(p) shiny::tags$circle(cx = px(p), cy = py(curva(p)), r = 4.5, fill = "#E89B3C")),
      lapply(seq_along(pontos), function(i) shiny::tags$text(x = px(pontos[i]), y = 113, `text-anchor` = c("start", "middle", "end")[i], `font-size` = 12, fill = "#35556b", c("menor", "meio", "maior")[i]))))
  }
  shiny::div(class = "exp-sup-faixa", quadro(0.5, 0.6, "Ótimo no meio: a curva se fecha"), quadro(1, 1.15, "Ótimo na borda: cai depois?"))
}

planejar_sup_conceitos <- function() {
  temas <- conceitos_experimentais("fatorial")
  fonte <- c("NIST · fatoriais com três níveis" = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri339.htm",
    "NIST · superfície de resposta" = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri336.htm")
  exemplo <- "Três temperaturas (22, 27 e 32 °C) e três teores de proteína (28, 34 e 40 %) formam nove combinações. Com três tanques por combinação, são 27 tanques."
  temas$estrutura <- utils::modifyList(temas$estrutura, list(titulo = "Procure a melhor combinação de dois valores numéricos",
    resumo = experimental_tipo_info("superficie")$contexto,
    pontos = c("Os dois fatores são números que você define: temperatura, salinidade, dose, tempo. Com rações ou linhagens, use o Fatorial em DIC.",
      "Três valores por fator bastam para a curva: com dois, só dá para traçar uma reta.",
      "O modelo estima a resposta também entre os valores testados, e nunca fora da faixa."),
    exemplo = exemplo, cuidado = "Se a pergunta é só qual das combinações testadas foi melhor, o Fatorial em DIC responde de forma mais direta."))
  temas$sorteio$pontos <- c("As nove combinações se repetem o mesmo número de vezes e são sorteadas entre todas as unidades.",
    "Na planilha, cada fator tem a sua coluna, com números. É assim que a análise os lê.",
    "A mesma semente repete o mesmo sorteio.")
  temas$sorteio$exemplo <- exemplo
  temas$repeticoes <- utils::modifyList(temas$repeticoes, list(titulo = "Cada repetição é outra unidade sorteada",
    resumo = "N = 9 combinações × repetições. Duas repetições pedem 18 unidades; três, 27.",
    pontos = c("A repetição passa pelo experimento inteiro: outro tanque, com a sua água, o seu aquecedor e a sua ração.",
      "É a variação entre repetições que permite testar a falta de ajuste, isto é, se a superfície acompanha as médias medidas.",
      "Duas medidas do mesmo tanque variam pouco entre si. Contadas como repetição, elas acusariam falta de ajuste em qualquer modelo."),
    exemplo = exemplo, cuidado = "Mediu dez peixes em cada tanque? Calcule a média do tanque antes da análise: uma linha por tanque."))
  temas$modelo <- utils::modifyList(temas$modelo, list(titulo = "Uma superfície com curva, e não só médias",
    resumo = "A resposta é descrita pelos dois fatores, pelos seus quadrados e pela interação.",
    pontos = c("Os quadrados fazem a superfície curvar; sem evidência deles, não se fala em ponto ótimo.",
      "O ponto calculado pode ser um máximo, um mínimo ou uma sela, que sobe para um lado e desce para o outro.",
      "O ponto só se relata quando ele e a sua região de confiança estão dentro da faixa medida."),
    exemplo = "Se a melhor resposta estimada for a 27,8 °C e 35 % de proteína, com a região de confiança dentro da faixa, ela pode ser relatada e testada de novo.",
    cuidado = "Não leia os coeficientes um a um: o efeito de cada fator está em três termos.",
    trilha = "Depois da coleta, use a tela Superfície de Resposta, com a falta de ajuste marcada."))
  temas$modelo$figura <- shiny::div(class = "dic-conceito-modelo", shiny::div(class = "dic-conceito-equacao", role = "math", "y = β₀ + β₁x₁ + β₂x₂ + β₁₁x₁² + β₂₂x₂² + β₁₂x₁x₂ + ε"))
  for (nome in c("estrutura", "sorteio", "repeticoes")) temas[[nome]]$figura <- planejar_sup_esquema_ui()
  for (nome in c("estrutura", "sorteio", "repeticoes", "modelo")) temas[[nome]]$fonte <- fonte
  faixa <- utils::modifyList(temas$estrutura, list(menu = "Como escolher a faixa", icone = "arrows-left-right",
    titulo = "O ótimo esperado fica no meio da faixa",
    resumo = "O menor e o maior valor são a decisão mais importante deste planejamento. O do meio sai sozinho.",
    pontos = c("Procure em artigos, ou num ensaio-piloto, onde a resposta costuma ser melhor, e ponha esse valor no meio.",
      "Vá longe o bastante para a resposta cair dos dois lados. Numa faixa estreita, a curva se confunde com a variação entre tanques.",
      "Não vá a valores que matam os animais ou estragam o produto: a perda de unidades desequilibra o experimento."),
    legenda = "Exemplo inventado, com um fator só. Os pontos são os três valores testados.",
    exemplo = "Se a espécie cresce melhor perto de 27 °C, teste de 22 a 32 °C, e não de 27 a 37 °C.",
    cuidado = "Um ótimo na borda da faixa não é um ótimo: ele só diz que vale testar mais adiante."))
  faixa$figura <- planejar_sup_faixa_ui()
  confirmacao <- utils::modifyList(temas$estrutura, list(menu = "Confirmar o ótimo", icone = "circle-check",
    titulo = "O ótimo do modelo pede um novo ensaio",
    resumo = "A combinação indicada quase nunca foi testada: ela é uma previsão. Um ensaio menor, com unidades novas, mostra se ela se cumpre.",
    pontos = c("Repita a combinação indicada em unidades novas e compare a média delas com a resposta estimada pelo modelo.",
      "Inclua uma combinação de referência, como o manejo atual, para saber se a mudança compensa.",
      "Se o ponto saiu na borda ou não se relata, mude a faixa e refaça o experimento, em vez de forçar um ótimo."),
    legenda = "Do planejamento à recomendação.",
    exemplo = "O modelo aponta 27,8 °C e 35 % de proteína. Quatro tanques novos nessa combinação e quatro no manejo atual testam a previsão.",
    cuidado = "Reserve tempo e unidades para esse ensaio desde o projeto."))
  confirmacao$figura <- shiny::div(class = "dic-conceito-fluxo", lapply(c("Fatorial 3 × 3", "Superfície e ponto ótimo", "Novo ensaio"), function(x) shiny::div(shiny::strong(x))))
  c(temas["estrutura"], list(faixa = faixa), temas[c("unidade", "sorteio", "repeticoes", "coleta", "subamostras", "modelo")], list(confirmacao = confirmacao), temas["cuidados"])
}
