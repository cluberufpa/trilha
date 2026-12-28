# Registro de variantes de delineamento — Trilha.
# Cada módulo de planejamento guarda o que todos os seus desenhos têm em comum;
# a variante (sub-delineamento) escolhida na aba Tipo decide quais campos
# aparecem, quais análises o desenho comporta e o que vai para a ficha.
# Crescer = acrescentar uma entrada numa função variantes_*(); nada mais muda.
# Plano e decisões: docs/PLANO_VARIANTES.md.
#
# Contrato de uma variante (uma lista com estes campos):
#   rotulo    texto do dropdown
#   guia      uma linha que aparece abaixo do dropdown
#   campos    nomes dos campos opcionais do formulário que a variante mostra
#   esquema   SVG do mini-desenho (texto)
#   analises  lista de análises possíveis: id, rotulo, principal (TRUE/FALSE)

# ---- Impacto ----------------------------------------------------------------

# Mini-desenho: linhas = impacto e referência, colunas = antes e depois.
# Quadro tracejado = o desenho não coleta ali.
esquema_impacto_svg <- function(antes, referencia) {
  quadro <- function(x, y, ativo, preenchimento, borda) {
    sprintf('<rect x="%d" y="%d" width="60" height="26" rx="4" fill="%s" stroke="%s"%s/>',
      x, y, if (ativo) preenchimento else "none", if (ativo) borda else "#9fb3bf",
      if (ativo) "" else ' stroke-dasharray="3 3"')
  }
  rotulo <- function(x, y, texto, cor) {
    sprintf('<text x="%d" y="%d" font-size="11" text-anchor="middle" fill="%s">%s</text>', x, y, cor, texto)
  }
  paste0(
    '<svg viewBox="0 0 150 90" width="150" height="90" role="img" aria-label="Esquema do desenho">',
    rotulo(30, 14, "antes", "#5f6b73"), rotulo(115, 14, "depois", "#5f6b73"),
    quadro(0, 20, antes, "#FCE5DE", "#E76F51"), quadro(85, 20, TRUE, "#FCE5DE", "#E76F51"),
    quadro(0, 52, antes && referencia, "#DDEFF0", "#2E7D8F"),
    quadro(85, 52, referencia, "#DDEFF0", "#2E7D8F"),
    if (antes) rotulo(30, 37, "impacto", "#8a3a24"), rotulo(115, 37, "impacto", "#8a3a24"),
    if (antes && referencia) rotulo(30, 69, "referência", "#0F3B5F"),
    if (referencia) rotulo(115, 69, "referência", "#0F3B5F"),
    "</svg>")
}

analise_prevista <- function(id, rotulo, principal = FALSE) {
  list(id = id, rotulo = rotulo, principal = principal)
}

variantes_impacto <- function() {
  criar <- function(rotulo, guia, pergunta, arquivo, exemplo, campos, analise, id) list(
    rotulo = rotulo, guia = guia, pergunta = pergunta, arquivo = arquivo, exemplo = exemplo,
    campos = campos, esquema = esquema_impacto_svg("antes" %in% campos, "referencia" %in% campos),
    analises = list(analise_prevista(id, analise)))
  list(
    baci = criar("BACI simétrico", "Igual número de locais controle e impactados, antes e depois.",
      "A mudança nos locais impactados difere da mudança observada nos controles?",
      "impacto_baci_generico.svg", "impacto_baci_exemplo_I3.svg", c("condicao", "referencia", "antes"),
      "Contraste Período × Grupo em modelo compatível com áreas, sítios e campanhas", "anova_dois_fatores"),
    baci_assimetrico = criar("BACI assimétrico", "Números diferentes de locais nas condições, antes e depois.",
      "A mudança nos impactos difere da variação temporal observada nos controles?",
      "impacto_baci_assimetrico_generico.svg", "impacto_baci_assimetrico_exemplo_I2.svg", c("condicao", "referencia", "antes"),
      "Contraste assimétrico do impacto com os controles; verificar estrutura e estimabilidade", "contraste_assimetrico"),
    ba = criar("Antes–depois (BA)", "Unidades acompanhadas antes e depois, sem controle contemporâneo.",
      "As unidades apresentaram mudança após o evento?",
      "impacto_ba_generico.svg", "impacto_ba_exemplo_I5.svg", "antes",
      "Medidas repetidas; t pareado apenas com um valor comparável por unidade e fase", "teste_t_pareado"),
    ci = criar("Controle–impacto (CI)", "Locais impactados e referências comparados sem dados anteriores.",
      "Locais impactados diferem dos locais de referência no período observado?",
      "impacto_ci_generico.svg", "impacto_ci_exemplo_I6.svg", c("condicao", "referencia"),
      "Comparação entre locais; covariáveis e distribuição conforme a resposta", "modelo_misto_sitio")
  )
}

# ---- Transversal comparativo --------------------------------------------------

# Esquemas didáticos da aba Tipo. As contagens são apenas ilustrativas.
# Nos sítios, a própria caixa é a UA; seus círculos são subamostras opcionais.
medidas_esquema_transversal_referencia <- function(estreito = FALSE) {
  if (estreito) c(largura = 520, altura = 684) else c(largura = 800, altura = 472)
}

esquema_um_fator_referencia_svg <- function() {
  juntar <- function(x) paste0(x, collapse = "")
  desenhar <- function(estreito = FALSE) {
    medidas <- medidas_esquema_transversal_referencia(estreito)
    w <- medidas[["largura"]]
    recuo_superior <- if (estreito) 122 else 108
    h <- medidas[["altura"]]
    id <- if (estreito) "um-estreito" else "um-amplo"
    texto <- function(x, y, linhas, tamanho = 20, peso = 400, cor = "#092E4C", ancora = "start") paste0(
      sprintf('<text x="%g" y="%g" font-size="%g" font-weight="%g" fill="%s" text-anchor="%s">', x, y, tamanho, peso, cor, ancora),
      juntar(vapply(seq_along(linhas), function(i) sprintf('<tspan x="%g" dy="%g">%s</tspan>',
        x, if (i == 1) 0 else tamanho * 1.25, linhas[i]), character(1))), '</text>')
    caixa <- function(x, y, larg, alt, fundo, borda = "none", raio = 12) sprintf(
      '<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s" stroke="%s" stroke-width="1.5"/>',
      x, y, larg, alt, raio, fundo, borda)
    circulo <- function(x, y, r, fundo, borda, papel = "", sub = FALSE) sprintf(
      '<circle %s cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="%g" %s/>',
      if (nzchar(papel)) sprintf('data-papel="%s"', papel) else "", x, y, r, fundo, borda,
      if (sub) 2 else 1.6, if (sub) 'stroke-dasharray="1 5" stroke-linecap="round"' else "")
    gradiente <- function(nome, inicio, fim) sprintf(
      '<linearGradient id="%s-%s" x2="0" y2="1"><stop stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>', id, nome, inicio, fim)
    tinta <- function(nome) sprintf('url(#%s-%s)', id, nome)
    y_grupos <- if (estreito) 260 else 116
    larg <- if (estreito) 160 else 151
    passo <- if (estreito) 172 else 162
    x_ini <- if (estreito) 8 else 10
    y_ua <- y_grupos + c(if (estreito) 66 else 66, if (estreito) 110 else 112)
    grupos <- juntar(vapply(0:2, function(i) {
      x <- x_ini + i * passo
      cor <- c("#2C92CD", "#60B244", "#FA9C38")[i + 1]
      borda <- c("#08609A", "#28792B", "#AF510A")[i + 1]
      paste0('<g data-papel="grupo">',
        caixa(x, y_grupos, larg, if (estreito) 180 else 190, tinta(LETTERS[i + 1]), c("#489DD1", "#75B75D", "#F49C37")[i + 1]),
        texto(x + larg / 2, y_grupos + 29, paste("Grupo", LETTERS[i + 1]), 25, 700, c("#092E4C", "#164B23", "#80360B")[i + 1], "middle"),
        juntar(vapply(0:5, function(j) circulo(x + c(29, larg / 2, larg - 29)[j %% 3 + 1], y_ua[j %/% 3 + 1], 14, cor, borda, "ua"), character(1))),
        caixa(x + 7, y_grupos + (if (estreito) 150 else 144), larg - 14, 29, "#FFFFFF99", raio = 9),
        texto(x + larg / 2, y_grupos + (if (estreito) 169 else 164), "n = número de UAs", 17, 400, "#092E4C", "middle"), '</g>')
    }, character(1)))
    explicacao <- if (estreito) paste0(
      caixa(8, 130, 504, 118, "#EAF5F9"),
      texto(24, 157, "Um fator de comparação", 23, 700),
      texto(24, 185, "Ex.: espécie, sexo ou categoria de comercialização.", 20),
      texto(24, 211, "Defina o que representa uma", 20),
      texto(24, 237, "unidade amostral (UA) no estudo.", 20, 700)) else paste0(
      caixa(496, 116, 294, 190, "#EAF5F9"),
      texto(510, 145, "Um fator de comparação", 22, 700),
      texto(510, 178, c("Ex.: espécie, sexo ou categoria", "de comercialização.")),
      texto(510, 244, "Defina o que representa uma"),
      texto(510, 271, "unidade amostral (UA) no estudo.", 20, 700))
    cx <- if (estreito) 124 else 286
    cy <- if (estreito) 576 else 414
    raio <- if (estreito) 57 else 61
    ampliacao <- paste0('<g data-papel="ampliacao">',
      caixa(8, if (estreito) 460 else 328, w - 16, if (estreito) 214 else 164, "#FFF5E7", "#FFD094"),
      circulo(cx, cy, raio, tinta("ua"), "#B65313", "ua-ampliada"),
      juntar(vapply(0:2, function(i) circulo(cx + c(0, -24, 24)[i + 1], cy + c(-21, 26, 26)[i + 1], 16,
        "none", "#102C43", "subamostra", TRUE), character(1))),
      if (estreito) texto(cx, 655, "Uma UA ampliada", 22, 700, "#B54B0A", "middle") else texto(22, 420, "Uma UA ampliada", 22, 700, "#B54B0A"),
      texto(if (estreito) 240 else 405, if (estreito) 545 else 358, "Subamostras (opcionais)", if (estreito) 20 else 22, 700),
      sprintf('<path d="M %g %g L %g %g" fill="none" stroke="#102C43" stroke-width="1.6"/>',
        if (estreito) 235 else 399, if (estreito) 552 else 363, cx + 17, cy - 21),
      if (estreito) paste0(caixa(229, 569, 275, 90, "#FFF0DC", "#FAD9AE"),
        texto(242, 591, "Subamostras pertencem", 20, 700, "#B54B0A"),
        texto(242, 616, c("à mesma UA e não aumentam", "o n de UAs independentes."), 20)) else paste0(
        caixa(397, 380, 380, 92, "#FFF0DC", "#FAD9AE"),
        texto(411, 411, "Subamostras pertencem à mesma UA", 21, 700, "#B54B0A"),
        texto(411, 444, "e não aumentam o n de UAs independentes.", 20)), '</g>')
    # A curva parte de uma UA do Grupo C; não representa uma nova etapa de coleta.
    seta <- if (estreito) paste0(
      '<path d="M 381 384 C 362 397 358 418 347 438 S 209 491 169 530" fill="none" stroke="#E66219" stroke-width="2.8"/>',
      '<polygon points="164,536 167,521 178,531" fill="#E66219"/>') else paste0(
      '<path d="M 363 242 C 348 246 338 251 333 270 C 330 315 327 331 309 352" fill="none" stroke="#E66219" stroke-width="2.8"/>',
      '<polygon points="304,356 306,342 317,351" fill="#E66219"/>')
    ly <- if (estreito) 702 else 525
    legenda <- paste0('<g data-papel="legenda">',
      circulo(22, ly, 10, "#FA9C38", "#AF510A"), texto(40, ly + 6, "Unidade amostral (UA)", 18.5),
      circulo(if (estreito) 278 else 257, ly, 10, "none", "#102C43", sub = TRUE),
      texto(if (estreito) 296 else 275, ly + 6, "Subamostra opcional", 18.5),
      if (estreito) texto(w / 2, 746, c("Esquema ilustrativo. Planeje o número de UAs", "conforme o objetivo, a variabilidade", "e a precisão desejada."), 19, 400, "#526C7C", "middle") else paste0(
        '<line x1="451" y1="508" x2="451" y2="570" stroke="#8797A4"/>',
        texto(467, 522, c("Esquema ilustrativo. Planeje o número", "de UAs conforme o objetivo, a variabilidade", "e a precisão desejada."), 17.5, 400, "#526C7C")), '</g>')
    paste0(sprintf('<svg class="obs-esquema-%s" data-forma="um_fator" viewBox="0 0 %g %g" role="img" aria-label="Transversal comparativo: um fator. Três grupos preexistentes, com seis UAs ilustrativas em cada grupo. Uma UA do Grupo C é ampliada para mostrar três possíveis subamostras, que não aumentam o número de UAs independentes." xmlns="http://www.w3.org/2000/svg" font-family="Calibri, Arial, sans-serif">',
      if (estreito) "estreito" else "amplo", w, h),
      '<defs>', gradiente("A", "#D4EFFD", "#BFE1F6"),
      gradiente("B", "#DFF5C8", "#CEF0B5"), gradiente("C", "#FFE8C6", "#FFDBA8"), gradiente("ua", "#FFD39D", "#FFB56A"), '</defs>',
      sprintf('<g transform="translate(0 -%g)">', recuo_superior),
      grupos, explicacao, ampliacao, seta, legenda, '</g></svg>')
  }
  paste0('<figure class="obs-tipo-esquema obs-tipo-esquema-referencia obs-tipo-esquema-um">', desenhar(), desenhar(TRUE), '</figure>')
}

# A mesma prancheta do esquema de um fator mantém o encaixe ao trocar a seleção.
# Só a composição interna muda; os círculos continuam sendo UAs ilustrativas.
esquema_dois_fatores_referencia_svg <- function() {
  juntar <- function(x) paste0(x, collapse = "")
  desenhar <- function(estreito = FALSE) {
    medidas <- medidas_esquema_transversal_referencia(estreito)
    w <- medidas[["largura"]]
    h <- medidas[["altura"]]
    id <- if (estreito) "dois-estreito" else "dois-amplo"
    texto <- function(x, y, linhas, tamanho = 20, peso = 400, cor = "#092E4C", ancora = "start") paste0(
      sprintf('<text x="%g" y="%g" font-size="%g" font-weight="%g" fill="%s" text-anchor="%s">', x, y, tamanho, peso, cor, ancora),
      juntar(vapply(seq_along(linhas), function(i) sprintf('<tspan x="%g" dy="%g">%s</tspan>',
        x, if (i == 1) 0 else tamanho * 1.25, linhas[i]), character(1))), '</text>')
    caixa <- function(x, y, larg, alt, fundo, borda = "none", raio = 10) sprintf(
      '<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s" stroke="%s" stroke-width="1.5"/>',
      x, y, larg, alt, raio, fundo, borda)
    circulo <- function(x, y, r, fundo, borda, papel = "", sub = FALSE) sprintf(
      '<circle %s cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="%g" %s/>',
      if (nzchar(papel)) sprintf('data-papel="%s"', papel) else "", x, y, r, fundo, borda,
      if (sub) 2 else 1.6, if (sub) 'stroke-dasharray="1 5" stroke-linecap="round"' else "")
    fundos <- c("#C6E9FC", "#D4F3BA", "#FFF0A4", "#FFD7A6")
    bordas <- c("#489DD1", "#75B75D", "#D8AD28", "#F49C37")
    cores <- c("#2C92CD", "#60B244", "#F7C62C", "#FA9C38")
    contornos <- c("#08609A", "#28792B", "#A47B00", "#AF510A")
    x_matriz <- 130
    larg <- if (estreito) 187 else 170
    topo <- if (estreito) 136 else 109
    altura <- if (estreito) 98 else 85
    cab <- if (estreito) 80 else 55
    matriz <- paste0('<g data-papel="matriz">',
      caixa(x_matriz, cab, larg * 2, 27, "#C6E9FC", "#77C9F5", 7),
      texto(x_matriz + larg, cab + 21, "Fator 2", 23, 700, ancora = "middle"),
      juntar(vapply(0:1, function(i) paste0(
        caixa(x_matriz + i * larg, cab + 27, larg, 27, fundos[i + 1], bordas[i + 1], 7),
        texto(x_matriz + (i + .5) * larg, cab + 48, paste("Nível", c("X", "Y")[i + 1]), 21, 700, ancora = "middle")), character(1))),
      caixa(8, topo, 48, altura * 2, "#C6E9FC", "#77C9F5", 7),
      sprintf('<text transform="translate(38 %g) rotate(-90)" text-anchor="middle" font-size="21" font-weight="700" fill="#092E4C">Fator 1</text>', topo + altura),
      juntar(vapply(0:1, function(i) paste0(
        caixa(56, topo + i * altura, 74, altura, c("#C6E9FC", "#FFF0A4")[i + 1], c("#77C9F5", "#D8AD28")[i + 1], 0),
        texto(93, topo + (i + .5) * altura + 7, paste("Nível", LETTERS[i + 1]), 19, 700, ancora = "middle")), character(1))),
      juntar(vapply(0:3, function(i) {
        x <- x_matriz + (i %% 2) * larg
        y <- topo + (i %/% 2) * altura
        paste0('<g data-papel="combinacao">',
          caixa(x, y, larg, altura, fundos[i + 1], bordas[i + 1], 7),
          texto(x + larg / 2, y + (if (estreito) 25 else 23), paste(LETTERS[i %/% 2 + 1], "×", c("X", "Y")[i %% 2 + 1]), 23, 700, ancora = "middle"),
          juntar(vapply(0:4, function(j) circulo(
            x + larg / 2 + c(-46, 0, 46, -23, 23)[j + 1],
            y + (if (estreito) 46 else 43) + (if (j > 2) if (estreito) 27 else 26 else 0),
            if (estreito) 12 else 11, cores[i + 1], contornos[i + 1], "ua"), character(1))), '</g>')
      }, character(1))), '</g>')
    explicacao <- if (estreito) paste0(
      caixa(8, 348, 504, 123, "#EAF5F9", "#B6E2F5"),
      texto(20, 372, "Dois fatores de comparação", 23, 700),
      texto(20, 398, "Cada nível do Fator 1 aparece com todos os níveis do Fator 2.", 18),
      texto(20, 423, "UAs distintas e independentes em cada combinação.", 18, 700),
      texto(20, 448, "Exemplo: espécie × sexo.", 18),
      texto(20, 469, "n = número de UAs por combinação.", 18, 700)) else paste0(
      caixa(482, 55, 308, 224, "#EAF5F9", "#B6E2F5"),
      caixa(490, 63, 292, 32, "#C6E9FC"),
      texto(636, 86, "Dois fatores de comparação", 21, 700, ancora = "middle"),
      texto(495, 121, c("Cada nível do Fator 1 aparece", "com todos os níveis do Fator 2."), 20),
      texto(495, 183, "UAs distintas e independentes", 20, 700),
      texto(495, 208, "em cada combinação.", 20),
      texto(495, 241, "Exemplo: espécie × sexo.", 20),
      texto(495, 268, "n = número de UAs por combinação.", 18.5, 700))
    cx <- if (estreito) 116 else 278
    cy <- if (estreito) 538 else 362
    ampliacao <- paste0('<g data-papel="ampliacao">',
      caixa(8, if (estreito) 481 else 296, w - 16, 130, "#FFF5E7", "#FFD094"),
      circulo(cx, cy, if (estreito) 40 else 49, paste0('url(#', id, '-ua)'), "#B65313", "ua-ampliada"),
      juntar(vapply(0:2, function(i) circulo(cx + c(0, -20, 21)[i + 1], cy + c(-18, 19, 19)[i + 1],
        if (estreito) 11 else 13, "none", "#102C43", "subamostra", TRUE), character(1))),
      if (estreito) texto(cx, 601, "Uma UA ampliada", 20, 700, "#B54B0A", "middle") else texto(22, 369, "Uma UA ampliada", 22, 700, "#B54B0A"),
      texto(if (estreito) 225 else 405, if (estreito) 510 else 320, "Subamostras (opcionais)", if (estreito) 19 else 22, 700),
      sprintf('<path d="M %g %g L %g %g" fill="none" stroke="#102C43" stroke-width="1.6"/>',
        if (estreito) 220 else 398, if (estreito) 516 else 324, cx + 14, cy - 18),
      if (estreito) paste0(caixa(220, 532, 284, 74, "#FFF0DC", "#FAD9AE"),
        texto(230, 553, "Subamostras pertencem à mesma UA", 18, 700, "#B54B0A"),
        texto(230, 576, c("e não aumentam o n de UAs", "independentes."), 18)) else paste0(
        caixa(397, 342, 380, 70, "#FFF0DC", "#FAD9AE"),
        texto(411, 369, "Subamostras pertencem à mesma UA", 21, 700, "#B54B0A"),
        texto(411, 397, "e não aumentam o n de UAs independentes.", 20)), '</g>')
    # Na composição estreita, a curva contorna o quadro de explicação.
    seta <- if (estreito) paste0(
      '<path data-papel="seta-ampliacao" d="M 433.5 319 C 486 336 516 331 516 350 V 473 C 516 482 220 473 151 513" fill="none" stroke="#E66219" stroke-width="2.8"/>',
      '<polygon points="147,517 153,503 160,514" fill="#E66219"/>') else paste0(
      '<path data-papel="seta-ampliacao" d="M 408 274 C 406 291 351 283 330 300 S 313 318 308 325" fill="none" stroke="#E66219" stroke-width="2.8"/>',
      '<polygon points="304,329 308,315 318,325" fill="#E66219"/>')
    ly <- if (estreito) 626 else 448
    legenda <- paste0('<g data-papel="legenda">',
      circulo(22, ly, 10, "#FA9C38", "#AF510A"), texto(40, ly + 6, "Unidade amostral (UA)", 18.5),
      circulo(if (estreito) 278 else 257, ly, 10, "none", "#102C43", sub = TRUE),
      texto(if (estreito) 296 else 275, ly + 6, "Subamostra opcional", 18.5),
      if (estreito) texto(w / 2, 653, c("Esquema ilustrativo. Grupos preexistentes,", "sem atribuição de tratamentos."), 17.5, 400, "#526C7C", "middle") else paste0(
        '<line x1="451" y1="435" x2="451" y2="467" stroke="#8797A4"/>',
        texto(467, 444, c("Esquema ilustrativo. Grupos preexistentes,", "sem atribuição de tratamentos."), 17.5, 400, "#526C7C")), '</g>')
    paste0(sprintf('<svg class="obs-esquema-%s" data-forma="dois_fatores" viewBox="0 0 %g %g" role="img" aria-label="Dois fatores cruzados: matriz de Nível A e Nível B com Nível X e Nível Y, com cinco UAs ilustrativas distintas e independentes por combinação. Uma UA de B × Y é ampliada com três subamostras opcionais, que não aumentam o n de UAs independentes." xmlns="http://www.w3.org/2000/svg" font-family="Calibri, Arial, sans-serif">',
      if (estreito) "estreito" else "amplo", w, h),
      '<defs><linearGradient id="', id, '-ua" x2="0" y2="1"><stop stop-color="#FFD39D"/><stop offset="1" stop-color="#FFB56A"/></linearGradient></defs>',
      caixa(8, 8, w - 16, if (estreito) 60 else 36, "#C6E9FC"),
      texto(w / 2, if (estreito) 32 else 33, if (estreito) c("Todas as combinações dos dois fatores", "no mesmo recorte temporal") else "Todas as combinações dos dois fatores no mesmo recorte temporal", 21, 700, ancora = "middle"),
      matriz, explicacao, ampliacao, seta, legenda, '</svg>')
  }
  paste0('<figure class="obs-tipo-esquema obs-tipo-esquema-referencia obs-tipo-esquema-dois">', desenhar(), desenhar(TRUE), '</figure>')
}

# Usa a figura fornecida pelo autor sem redesenhar seus elementos.
# O enquadramento começa abaixo da faixa de título; o PNG original é preservado.
esquema_sitios_referencia_svg <- function() {
  paste0('<figure class="obs-tipo-esquema obs-tipo-esquema-referencia obs-tipo-esquema-sitios">',
    '<svg class="obs-esquema-amplo" data-forma="sitios" viewBox="0 100 1536 924" role="img" aria-label="Habitats natural e alterado, com três sítios independentes por categoria. O sítio é a unidade amostral; os círculos tracejados internos representam subamostras opcionais. Ampliação de um sítio e legendas da figura original." xmlns="http://www.w3.org/2000/svg">',
    '<image href="transversal-sitios-referencia.webp" x="0" y="0" width="1536" height="1024"/>',
    '</svg></figure>')
}

# Figura original fornecida pelo autor, integral e sem redesenho.
esquema_tempo_referencia_svg <- function() {
  paste0('<figure class="obs-tipo-esquema obs-tipo-esquema-referencia obs-tipo-esquema-tempo">',
    '<svg class="obs-esquema-amplo" data-forma="tempo" viewBox="0 0 1272 784" role="img" aria-label="Transversal repetido: novas unidades amostrais em cada ocasião de coleta. Três tempos com seis UAs distintas por ocasião e ampliação de uma UA com subamostras opcionais. O símbolo de desigualdade indica unidades distintas, não diferença estatística." xmlns="http://www.w3.org/2000/svg">',
    '<image href="transversal-tempo-referencia.webp" x="0" y="0" width="1272" height="784" preserveAspectRatio="xMidYMid meet"/>',
    '</svg></figure>')
}
esquema_transversal_svg <- function(forma = c("um_fator", "dois_fatores", "sitios", "tempo")) {
  forma <- match.arg(forma)
  if (identical(forma, "um_fator")) return(esquema_um_fator_referencia_svg())
  if (identical(forma, "dois_fatores")) return(esquema_dois_fatores_referencia_svg())
  if (identical(forma, "sitios")) return(esquema_sitios_referencia_svg())
  if (identical(forma, "tempo")) return(esquema_tempo_referencia_svg())
  juntar <- function(x) paste0(x, collapse = "")
  caixa <- function(x, y, l, a, cor = "#F1F7F8", borda = "#2E7D8F", papel = "grupo") sprintf(
    '<rect data-papel="%s" x="%g" y="%g" width="%g" height="%g" rx="9" fill="%s" stroke="%s" stroke-width="1.5"/>', papel, x, y, l, a, cor, borda)
  ponto <- function(x, y, cor = "#2E7D8F", sub = FALSE) sprintf(
    '<circle data-papel="%s" cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="2" %s/>',
    if (sub) "subamostra" else "ua", x, y, if (sub) 7 else 8,
    if (sub) "none" else cor, cor, if (sub) 'stroke-dasharray="1 4" stroke-linecap="round"' else "")
  texto <- function(x, y, t, tamanho = 16, peso = 400) sprintf(
    '<text x="%g" y="%g" font-size="%g" font-weight="%g" text-anchor="middle" fill="#0F3B5F">%s</text>', x, y, tamanho, peso, t)
  linha <- function(x1, y1, x2, y2) sprintf(
    '<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="#526C7C" stroke-width="1.5"/>', x1, y1, x2, y2)
  # Duas composições do mesmo conteúdo: a estreita redistribui áreas e rótulos.
  desenhar <- function(estreito = FALSE) {
    w <- if (estreito) 360 else 560
    h <- if (estreito) 320 else 270
    fonte <- if (estreito) 17 else 16
    detalhe <- function(x, y, contornar_rotulos = FALSE) paste0(
      sprintf('<circle data-papel="destaque" cx="%g" cy="%g" r="12" fill="none" stroke="#0F3B5F" stroke-width="1.5"/>', x, y),
      if (contornar_rotulos) sprintf(
        '<path d="M %g %g H %g V %g L %g %g" fill="none" stroke="#526C7C" stroke-width="1.5"/>',
        x - 12, y, x - 25, h - 81, w / 2, h - 67) else linha(x, y + 12, w / 2, h - 67),
      texto(w / 2, h - 44, "Subamostras, se houver", fonte),
      juntar(vapply(c(-25, 0, 25), function(dx) ponto(w / 2 + dx, h - 19, sub = TRUE), character(1))))
    cores <- c("#2E7D8F", "#0F3B5F", "#A26825")
    fundos <- c("#E7F2F3", "#EAF0F6", "#FCF1DF")
    corpo <- switch(forma,
      sitios = {
        juntar(c(vapply(0:1, function(i) {
          y <- 8 + i * (if (estreito) 138 else 106)
          inicio <- if (estreito) 12 else 164
          larg <- if (estreito) 104 else 122
          sy <- y + if (estreito) 37 else 10
          paste0(caixa(4, y, w - 8, if (estreito) 131 else 98, fundos[i + 1], cores[i + 1], "categoria"),
            texto(if (estreito) w / 2 else 82, y + if (estreito) 25 else 53, paste("Categoria", LETTERS[i + 1]), fonte, 600),
            juntar(vapply(0:2, function(j) {
              x <- inicio + j * (larg + 12)
              paste0(caixa(x, sy, larg, 78, "#FFFFFF", cores[i + 1], "ua"),
                texto(x + larg / 2, sy + 25, paste("Sítio", i * 3 + j + 1), fonte, 600),
                juntar(vapply(c(-24, 0, 24), function(dx) ponto(x + larg / 2 + dx, sy + 54, cores[i + 1], TRUE), character(1))))
            }, character(1))))
        }, character(1)), texto(w / 2, h - 12, "Sítio = UA", fonte, 600)))
      },
      tempo = {
        larg <- (w - 32) / 3
        juntar(c(linha(16, 24, w - 23, 24), sprintf('<polygon points="%g,20 %g,24 %g,28" fill="#526C7C"/>', w - 23, w - 15, w - 23),
          texto(w / 2, 17, "tempo", fonte),
          vapply(0:2, function(i) {
            x <- 8 + i * (larg + 8)
            paste0(caixa(x, 46, larg, if (estreito) 153 else 110),
              texto(x + larg / 2, 73, paste0("T", i + 1), fonte, 600),
              juntar(vapply(0:2, function(j) {
                px <- if (estreito) x + 25 else x + larg / 2 + (j - 1) * 47
                py <- if (estreito) 100 + j * 36 else 106
                paste0(ponto(px, py), texto(if (estreito) px + 42 else px, if (estreito) py + 6 else py + 30,
                  paste0("U", i * 3 + j + 1), fonte))
              }, character(1))))
          }, character(1)), detalhe(if (estreito) 33 else 8 + larg / 2 - 47,
            if (estreito) 172 else 106, contornar_rotulos = !estreito)))
      })
    descricao <- switch(forma,
      um_fator = "Três grupos com UAs próprias; detalhe de subamostras opcionais de uma UA.",
      dois_fatores = "Matriz de dois fatores: A e B cruzados com X e Y. Cada combinação tem UAs próprias.",
      sitios = "Duas categorias, cada uma com três sítios próprios. Cada caixa de sítio é uma UA; círculos pontilhados internos são subamostras opcionais.",
      tempo = "Três ocasiões com UAs diferentes: U1 a U3 em T1, U4 a U6 em T2 e U7 a U9 em T3. Não há acompanhamento das mesmas UAs.")
    sprintf('<svg class="obs-esquema-%s" data-forma="%s" viewBox="0 0 %g %g" role="img" aria-label="%s" xmlns="http://www.w3.org/2000/svg" font-family="Calibri, sans-serif">%s</svg>',
      if (estreito) "estreito" else "amplo", forma, w, h, descricao, corpo)
  }
  simbolo_ua <- if (forma == "sitios") '<rect x="3" y="3" width="14" height="14" rx="3" fill="#F1F7F8" stroke="#2E7D8F" stroke-width="1.5"/>' else '<circle cx="10" cy="10" r="7" fill="#2E7D8F"/>'
  paste0('<figure class="obs-tipo-esquema">', desenhar(), desenhar(TRUE),
    '<figcaption><span class="obs-esquema-legenda"><span><svg viewBox="0 0 20 20" aria-hidden="true">', simbolo_ua,
    '</svg>UA: unidade amostral</span><span aria-hidden="true"> · </span><span><svg viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="7" fill="none" stroke="#2E7D8F" stroke-width="2" stroke-dasharray="1 4" stroke-linecap="round"/></svg><span class="visually-hidden">○ </span>pontilhado: subamostra opcional</span></span>',
    '<span class="obs-esquema-aviso">Quantidades ilustrativas; não indicam o tamanho da amostra.</span></figcaption></figure>')
}

variantes_transversal <- function() {
  list(
    um_fator = list(
      rotulo = "Um fator · comparação entre grupos",
      guia = "Compara grupos de uma variável. A UA pode ser um indivíduo, lote, amostra ou sítio; a opção com cadastro de sítios explicita seus códigos e categorias.",
      campos = "ambiente",
      esquema = esquema_transversal_svg("um_fator"),
      analises = list(
        analise_prevista("anova_um_fator", "ANOVA de um fator, com comparações múltiplas", TRUE),
        analise_prevista("teste_t_independente", "teste t de duas amostras (só com dois grupos)"),
        analise_prevista("kruskal_wallis", "Kruskal-Wallis"))
    ),
    dois_fatores = list(
      rotulo = "Dois fatores — fatorial cruzado",
      guia = "Compara os níveis de dois fatores cruzados (por exemplo, espécie e sexo).",
      campos = c("ambiente", "fator2"),
      esquema = esquema_transversal_svg("dois_fatores"),
      analises = list(
        analise_prevista("anova_dois_fatores", "ANOVA fatorial, com a interação", TRUE),
        analise_prevista("ancova", "ANCOVA (com uma covariável medida)"))
    ),
    sitios_categorias = list(
      rotulo = "Um fator — categorias com sítios aninhados",
      guia = "Compara categorias com sítios próprios; várias UAs podem ser coletadas em cada sítio. O vínculo categoria → sítio → UA deve ser preservado na análise.",
      campos = character(),
      esquema = esquema_transversal_svg("sitios"),
      analises = list(
        analise_prevista("anova_um_fator", "Teste t ou ANOVA de um fator, com um valor por sítio"),
        analise_prevista("modelo_misto_sitio", "ANOVA com subamostras, com o sítio como unidade"))
    ),
    tempo_fator = list(
      rotulo = "Tempo como fator",
      guia = "Transversal repetido: novas unidades amostrais em cada ocasião. O tempo é um fator categórico; acompanhar as mesmas UAs caracteriza um estudo longitudinal.",
      campos = c("ambiente", "fator2"),
      esquema = esquema_transversal_svg("tempo"),
      analises = list(
        analise_prevista("anova_um_fator", "ANOVA de um fator (somente ocasião; UAs independentes)"),
        analise_prevista("kruskal_wallis", "Kruskal-Wallis (somente ocasião; conforme a resposta e os pressupostos)"),
        analise_prevista("anova_dois_fatores", "ANOVA fatorial (se houver grupo × ocasião)", TRUE),
        analise_prevista("ancova", "ANCOVA (com uma covariável medida)"))
    )
  )
}

# ---- Estudo de gradiente --------------------------------------------------------

# Mini-desenhos: contínuo = pontos ao longo de um eixo; faixas = blocos
# ordenados (baixo, médio, alto), cada um com várias UAs.
esquema_gradiente_svg <- function(forma = c("continuo", "faixas", "dois_eixos")) {
  forma <- match.arg(forma)
  azul <- c("#DDEFF0", "#2E7D8F")
  eixo <- sprintf('<line x1="4" y1="64" x2="146" y2="64" stroke="%s" stroke-width="2"/><polygon points="146,60 150,64 146,68" fill="%s"/>', azul[2], azul[2])
  corpo <- if (forma == "dois_eixos") paste0(
    '<line x1="14" y1="70" x2="146" y2="70" stroke="#2E7D8F" stroke-width="2"/><line x1="14" y1="70" x2="14" y2="6" stroke="#2E7D8F" stroke-width="2"/>',
    paste0(sprintf('<circle cx="%g" cy="%g" r="4" fill="#2E7D8F"/>', rep(c(40, 80, 120), 3), rep(c(58, 38, 18), each = 3)), collapse = ""),
    '<text x="80" y="86" font-size="11" text-anchor="middle" fill="#5f6b73">eixo 1 × eixo 2</text>')
  else if (forma == "continuo") paste0(
    eixo,
    paste0(vapply(seq(14, 134, length.out = 8), function(x) sprintf('<circle cx="%g" cy="%g" r="4" fill="%s"/>', x, 60 - (x - 14) / 120 * 36, azul[2]), character(1)), collapse = ""),
    '<text x="75" y="84" font-size="11" text-anchor="middle" fill="#5f6b73">estações no eixo</text>')
  else paste0(
    eixo,
    paste0(vapply(0:2, function(i) paste0(
      sprintf('<rect x="%g" y="%g" width="40" height="%g" rx="4" fill="%s" stroke="%s"/>', 6 + i * 46, 56 - (i + 1) * 12, (i + 1) * 12, azul[1], azul[2]),
      sprintf('<circle cx="%g" cy="%g" r="3" fill="%s"/>', 18 + i * 46, 52, azul[2]),
      sprintf('<circle cx="%g" cy="%g" r="3" fill="%s"/>', 32 + i * 46, 52, azul[2]),
      sprintf('<text x="%g" y="82" font-size="11" text-anchor="middle" fill="#5f6b73">%s</text>', 26 + i * 46, c("baixo", "médio", "alto")[i + 1])), character(1)), collapse = ""))
  paste0('<svg viewBox="0 0 150 90" width="150" height="90" role="img" aria-label="Esquema do desenho">', corpo, "</svg>")
}

variantes_gradiente <- function() {
  criar <- function(rotulo, subtitulo, texto, pergunta, arquivo, analise) list(
    rotulo = rotulo, guia = paste(subtitulo, texto, pergunta, sep = " — "),
    campos = character(),
    esquema = sprintf('<svg viewBox="0 98 1536 926" width="100%%" role="img" aria-label="%s"><image href="%s" width="1536" height="1024"/></svg>', rotulo, arquivo),
    analises = list(analise_prevista(switch(arquivo, "gradiente-categoria-referencia.webp" = "ancova", "gradiente-dois-referencia.webp" = "superficie", "regressao_linear_simples"), analise, TRUE)))
  list(
    continuo = criar("Gradiente contínuo", "UAs distribuídas ao longo de X",
      "As unidades amostrais cobrem um eixo contínuo sem grandes lacunas. Em uma ocasião de coleta, cada UA recebe o X medido no campo e a resposta Y.",
      "Como Y varia ao longo de X?", "gradiente-continuo-referencia.webp", "Regressão com X contínuo: uma reta ou uma curva, conforme a relação"),
    faixas = criar("Gradiente em faixas", "UAs distribuídas em trechos do gradiente",
      "As faixas organizam a coleta. Mesmo dentro de cada faixa, meça o X exato de cada UA e utilize-o na análise.",
      "Como Y varia com o X medido nas UAs distribuídas entre as faixas?", "gradiente-faixas-referencia.png", "Regressão com X contínuo: uma reta ou uma curva, conforme a relação"),
    categoria = criar("Gradiente × categoria", "Comparação de curvas entre grupos",
      "O mesmo gradiente é amostrado em grupos preexistentes com amplitudes comparáveis de X.",
      "A relação entre X e Y muda entre os grupos?", "gradiente-categoria-referencia.webp", "Uma reta por grupo, com o teste da interação; ANCOVA se as retas forem paralelas"),
    dois_eixos = criar("Dois gradientes", "UAs distribuídas no plano X1 × X2",
      "Cada UA tem X1 e X2 medidos no campo. Cubra diferentes combinações ambientalmente disponíveis.",
      "O efeito de X1 sobre Y muda conforme X2?", "gradiente-dois-referencia.webp", "Superfície de resposta, com a interação e as curvas; regressão múltipla se os efeitos só se somam")
  )
}

# ---- Leitura do registro ----------------------------------------------------

# Ids das análises marcadas de saída (as principais) de uma variante.
variante_analises_principais <- function(variantes, escolhida) {
  analises <- variantes[[escolhida]]$analises
  vapply(Filter(function(a) isTRUE(a$principal), analises), function(a) a$id, character(1))
}

# Condição JavaScript para um conditionalPanel: o campo aparece quando a
# variante escolhida o declara em `campos`.
variante_condicao_js <- function(ns, id_input, variantes, campo) {
  mostram <- names(Filter(function(v) campo %in% v$campos, variantes))
  if (!length(mostram)) return("false")
  sprintf("[%s].indexOf(input['%s']) >= 0",
    paste0("'", mostram, "'", collapse = ", "), ns(id_input))
}

# ---- Componente de tela: o dropdown de destaque ------------------------------

# Cartão de seleção: "Qual é o seu desenho?", uma linha de texto, o
# esquema e as caixas das análises previstas. As saídas são montadas pelo
# servidor (variante_seletor_server), com ids fixos no namespace do módulo.
variante_seletor_ui <- function(ns, id_input, titulo_modulo, variantes, selecionada) {
  shiny::div(class = "obs-variante",
    shiny::div(class = "obs-variante-modulo", titulo_modulo),
    shiny::div(class = "obs-variante-linha",
      shiny::tags$label(class = "obs-variante-pergunta", `for` = ns(id_input), "Qual é o seu desenho?"),
      shiny::selectInput(ns(id_input), NULL,
        choices = stats::setNames(names(variantes), vapply(variantes, function(v) v$rotulo, character(1))),
        selected = selecionada, width = "100%", selectize = FALSE)),
    shiny::uiOutput(ns("variante_guia")),
    shiny::div(class = "obs-variante-detalhe",
      shiny::uiOutput(ns("variante_esquema")),
      shiny::div(
        shiny::div(class = "obs-variante-legenda", "Análises possíveis (marque as que pretende fazer)"),
        shiny::uiOutput(ns("variante_analises")))))
}

variante_css <- function() "
  .obs-variante { background: #ffffff; border: 1px solid #dbe5e8; border-radius: 12px;
    padding: 12px 16px; margin-bottom: 12px; }
  .obs-variante-modulo { font-size: 0.8rem; color: #5f6b73; margin-bottom: 4px; }
  .obs-variante-linha { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
  .obs-variante-pergunta { font-size: 1.05rem; font-weight: 700; color: #0F3B5F; margin: 0; }
  .obs-variante-linha .shiny-input-container { flex: 1 1 240px; min-width: 0; margin: 0; width: 100%; }
  .obs-variante-linha select { font-size: 1rem; font-weight: 600; color: #0F3B5F;
    border: 2px solid #2E7D8F; border-radius: 8px; padding: 6px 10px; }
  .obs-variante-guia { margin: 8px 0 0; color: #3d4b53; font-size: 0.92rem; }
  .obs-variante-detalhe { display: grid; grid-template-columns: 150px minmax(0, 1fr); gap: 16px;
    margin-top: 10px; padding-top: 10px; border-top: 1px solid #dbe5e8; align-items: start; }
  .obs-variante-legenda { font-size: 0.8rem; color: #5f6b73; margin-bottom: 2px; }
  .obs-variante-detalhe > * { min-width: 0; }
  /* As análises acompanham a largura da coluna e preservam o texto completo. */
  .obs-variante-analises .shiny-input-container { margin-bottom: 0; width: 100%; max-width: none; }
  .obs-variante-analises .checkbox { margin: 2px 0; }
  .obs-variante-analises label { font-size: 0.82rem; color: #3d4b53; white-space: normal; overflow-wrap: anywhere; }
  .obs-variante-principal { font-size: 0.72rem; padding: 1px 7px; border-radius: 6px;
    background: #d9efe1; color: #1d5c37; margin-left: 4px; }
  @media (max-width: 600px) {
    .obs-variante-detalhe { grid-template-columns: 1fr; }
    .obs-variante-analises label { white-space: normal; }
  }
"

# Servidor do componente. Define as saídas do cartão e devolve duas funções
# reativas: a variante escolhida e as análises previstas (marcadas).
# Ao trocar de variante, as caixas voltam às análises principais.
variante_seletor_server <- function(input, output, ns, variantes, id_input, padrao, selecionar_principais = TRUE) {
  escolhida <- shiny::reactive({
    v <- input[[id_input]]
    if (is.null(v) || !length(v) || !v %in% names(variantes)) padrao else v
  })
  manual <- shiny::reactiveVal(NULL)
  shiny::observeEvent(input$analises_previstas, {
    manual(list(variante = shiny::isolate(escolhida()),
      valores = as.character(input$analises_previstas)))
  }, ignoreNULL = FALSE, ignoreInit = TRUE)
  previstas <- shiny::reactive({
    m <- manual()
    v <- escolhida()
    if (!is.null(m) && identical(m$variante, v)) m$valores else if (selecionar_principais) variante_analises_principais(variantes, v) else character()
  })

  output$variante_guia <- shiny::renderUI(shiny::p(class = "obs-variante-guia", variantes[[escolhida()]]$guia))
  output$variante_esquema <- shiny::renderUI(shiny::HTML(variantes[[escolhida()]]$esquema))
  output$variante_analises <- shiny::renderUI({
    v <- variantes[[escolhida()]]
    ids <- vapply(v$analises, function(a) a$id, character(1))
    nomes <- lapply(v$analises, function(a) shiny::tagList(a$rotulo,
      if (selecionar_principais && isTRUE(a$principal)) shiny::span(class = "obs-variante-principal", "principal")))
    shiny::div(class = "obs-variante-analises",
      shiny::checkboxGroupInput(ns("analises_previstas"), NULL,
        choiceNames = nomes, choiceValues = ids,
        selected = if (selecionar_principais) variante_analises_principais(variantes, escolhida()) else character()))
  })
  list(escolhida = escolhida, previstas = previstas)
}

# Catálogo ilustrativo de referência. A aba Tipo apresenta uma seleção estática;
# estes campos não preenchem o plano. Quantidades não dimensionam a amostra e
# nenhuma resposta é simulada.
exemplos_transversal <- function() {
  list(
    peixes = list(variante = "um_fator", titulo = "Biometria entre espécies de peixes",
      descricao = "Compare espécies em uma mesma janela de desembarque, com um peixe por UA.",
      campos = list(pergunta = "O comprimento e a massa diferem entre as espécies desembarcadas?",
        fator_nome = "especie", fator_niveis = "Tambaqui, Gurijuba, Pescada-amarela",
        tipo_unidade = "naturais", unidade_item = "peixe individual",
        criterios_coleta = "Definir faixa de tamanho e selecionar peixes de origens registradas, evitando confundir espécie com um único lote.",
        procedimentos_coleta = "Identificar cada peixe e medir comprimento e massa com o mesmo protocolo.", origem_lotes = TRUE),
      respostas = c(comprimento = "cm", massa = "g"), uas = c(5L, 5L, 5L), pools = c(1L, 1L, 1L)),
    agua = list(variante = "um_fator", titulo = "Água entre habitats · amostra composta",
      descricao = "Compare dois habitats; cada UA reúne volumes iguais de três garrafas. Ajuste o plano ao seu sistema.",
      campos = list(pergunta = "A salinidade e a turbidez diferem entre os habitats estudados?",
        fator_nome = "habitat", fator_niveis = "Manguezal, Praia", tipo_unidade = "estacao",
        unidade_item = "amostra de água da estação", contexto_ambiental = TRUE, comparacao_ambiental = "especificos",
        criterios_coleta = "Definir estações elegíveis, janela de maré e justificativa do espaçamento no sistema estudado.",
        procedimentos_coleta = "Registrar a estação e a maré; conservar e medir as amostras sob o mesmo protocolo.",
        amostras_compostas = TRUE, protocolo_pool = "Misturar volumes iguais de três garrafas da mesma estação; cada garrafa participa de uma única UA."),
      respostas = c(salinidade = "PSU", turbidez = "NTU"), uas = c(5L, 5L), pools = c(3L, 3L)),
    ostras = list(variante = "dois_fatores", titulo = "Ostras por origem e classe de tamanho",
      descricao = "Cruze dois bancos de origem com duas classes de tamanho. Cada combinação tem suas próprias ostras.",
      campos = list(pergunta = "O teor de glicogênio varia com a origem e a classe de tamanho das ostras?",
        fator_nome = "origem", fator_niveis = "Banco Norte, Banco Sul", fator2_nome = "classe_tamanho",
        fator2_niveis = "Pequena, Grande", tipo_unidade = "naturais", unidade_item = "ostra individual",
        criterios_coleta = "Definir limites das classes e selecionar ostras elegíveis em cada combinação; registrar a origem.",
        procedimentos_coleta = "Identificar cada ostra e padronizar conservação, preparo e ensaio.", origem_lotes = TRUE),
      respostas = c(glicogenio = "mg/g"), uas = rep(5L, 4), pools = rep(1L, 4)),
    sitios = list(variante = "sitios_categorias", titulo = "Sítios em duas condições de manguezal",
      descricao = "Cada sítio é uma UA vinculada à categoria. As medidas internas não são novos sítios.",
      campos = list(pergunta = "A turbidez difere entre sítios de manguezal conservado e degradado?",
        fator_nome = "condicao", fator_niveis = "Conservado, Degradado", tipo_unidade = "estacao",
        unidade_item = "sítio de coleta de água", contexto_ambiental = TRUE, comparacao_ambiental = "categorias",
        criterios_coleta = "Selecionar sítios distintos em cada categoria e justificar a independência no nível da pergunta.",
        procedimentos_coleta = "Registrar o sítio, habitat e condições de maré; definir como a resposta por sítio será obtida."),
      respostas = c(turbidez = "NTU"), uas = c(4L, 4L), pools = c(1L, 1L),
      sitios = c("C01, C02, C03, C04", "D01, D02, D03, D04")),
    pdf_e1 = list(variante = "um_fator", codigo_pdf = "E1", titulo = "E1 · Tambaqui de três origens produtivas/extrativas",
      descricao = "Um fator com três grupos: várzea, viveiro escavado e tanque-rede. Cada UA vem de um peixe.",
      nota = "Compare as origens estudadas; registre viveiro, barco ou fornecedor. Muitos peixes de uma mesma origem não replicam sistemas produtivos independentes.",
      campos = list(pergunta = "Como a composição lipídica difere entre tambaquis das três origens estudadas?",
        fator_nome = "origem", fator_niveis = "Várzea, Viveiro escavado, Tanque-rede",
        tipo_unidade = "naturais", unidade_item = "porção de filé de um peixe", origem_lotes = TRUE,
        criterios_coleta = "Definir a janela de coleta e a faixa comercial; registrar a unidade de origem de cada peixe e os limites da comparação.",
        procedimentos_coleta = "Retirar a porção dorsal padronizada, identificar o peixe e conservar conforme o protocolo dos ensaios."),
      respostas = c(lipidios_totais = "%", razao_omega3_omega6 = "razão"), uas = rep(25L, 3), pools = rep(1L, 3)),
    pdf_e2 = list(variante = "um_fator", codigo_pdf = "E2", titulo = "E2 · Caranguejo-uçá em três áreas de manejo",
      descricao = "Um fator com três áreas: livre acesso, reserva extrativista e estação ecológica; 40 indivíduos por área no exemplo.",
      nota = "Uma área por regime permite comparar estas áreas. Os indivíduos de cada área não replicam regimes de manejo; generalizar exige várias áreas por regime.",
      campos = list(pergunta = "A largura da carapaça e a massa dos caranguejos diferem entre as três áreas estudadas?",
        fator_nome = "area", fator_niveis = "Livre acesso, Reserva extrativista, Estação ecológica",
        tipo_unidade = "naturais", unidade_item = "caranguejo individual", contexto_ambiental = TRUE, comparacao_ambiental = "especificos", origem_lotes = TRUE,
        criterios_coleta = "Definir elegibilidade e janela de coleta; identificar área e origem. Uma área por regime limita a conclusão aos locais estudados.",
        procedimentos_coleta = "Identificar cada caranguejo, medir largura da carapaça e massa e registrar sexo e condição reprodutiva conforme o protocolo."),
      respostas = c(largura_carapaca = "mm", massa = "g"), uas = rep(40L, 3), pools = rep(1L, 3)),
    pdf_e3 = list(variante = "um_fator", codigo_pdf = "E3", titulo = "E3 · Pescada-amarela nos quatro elos da cadeia fria",
      descricao = "Um fator com quatro níveis: bordo, desembarque, feira e varejo. Novos peixes ou lotes são amostrados em cada elo.",
      nota = "Quatro níveis não significam quatro fatores. A ordem dos elos pode orientar a pergunta, mas o exemplo não acompanha o mesmo peixe ao longo da cadeia.",
      campos = list(pergunta = "Como os indicadores de deterioração da pescada-amarela diferem entre os quatro elos estudados?",
        fator_nome = "elo", fator_niveis = "Bordo, Desembarque, Feira, Varejo",
        tipo_unidade = "naturais", unidade_item = "peixe individual", origem_lotes = TRUE,
        criterios_coleta = "Selecionar peixes ou lotes distintos em cada elo no mesmo recorte temporal; registrar fornecedor, lote e condições de conservação.",
        procedimentos_coleta = "Padronizar a porção analisada, conservação e ensaios; definir os indicadores de deterioração e suas unidades."),
      respostas = c(valor_k = "%", nbvt = "mg N/100 g", tbars = "mg MDA/kg"), uas = rep(20L, 4), pools = rep(1L, 4)),
    pdf_e4 = list(variante = "dois_fatores", codigo_pdf = "E4", titulo = "E4 · Ostras: salinidade × origem do banco (3 × 2)",
      descricao = "Dois fatores cruzados: três classes de salinidade e duas origens, banco natural e ostreicultura; seis combinações.",
      nota = "O foco é a matriz 3 × 2. Defina a resposta fisiológica, o tecido analisado e a unidade ao adaptar o exemplo.",
      campos = list(pergunta = "Como a resposta fisiológica das ostras se associa à salinidade e à origem do banco?",
        fator_nome = "salinidade", fator_niveis = "Oligohalina, Mesohalina, Polihalina",
        fator2_nome = "origem_banco", fator2_niveis = "Banco natural, Ostreicultura",
        tipo_unidade = "naturais", unidade_item = "ostra individual", origem_lotes = TRUE,
        criterios_coleta = "Definir critérios comparáveis e registrar o banco de origem em cada combinação. Este exemplo observa grupos preexistentes, sem atribuir tratamentos.",
        procedimentos_coleta = "Definir a resposta fisiológica, sua unidade, o tecido e o protocolo do ensaio antes da coleta."),
      respostas = c(resposta_fisiologica = "a definir"), uas = rep(20L, 6), pools = rep(1L, 6)),
    pdf_e5 = list(variante = "sitios_categorias", codigo_pdf = "E5", titulo = "E5 · Trechos de igarapé em quatro tipos de habitat",
      descricao = "Um fator com quatro habitats; cada trecho de canal de 50 m é uma UA identificada. O exemplo tem seis trechos por habitat.",
      nota = "O trecho, e não cada peixe capturado nele, replica a comparação entre habitats. As passagens de pesca são esforço dentro do trecho; registrar microbacia e possíveis dependências.",
      campos = list(pergunta = "Como a biomassa e a diversidade funcional dos peixes diferem entre os quatro habitats estudados?",
        fator_nome = "habitat", fator_niveis = "Manguezal, Macrófitas, Planície lamosa, Confluência",
        tipo_unidade = "estacao", unidade_item = "trecho de canal de 50 m", contexto_ambiental = TRUE, comparacao_ambiental = "categorias",
        criterios_coleta = "Selecionar trechos elegíveis por habitat, registrar a microbacia e justificar sua distribuição e dependência espacial.",
        procedimentos_coleta = "Delimitar o trecho e padronizar bloqueio e esforço de captura. As passagens e os indivíduos não são novas UAs."),
      respostas = c(biomassa_por_area = "g/m²", diversidade_funcional = "índice"), uas = rep(6L, 4), pools = rep(1L, 4),
      sitios = vapply(1:4, function(i) paste(sprintf("H%d_T%02d", i, 1:6), collapse = ", "), character(1))),
    pdf_e6 = list(variante = "sitios_categorias", codigo_pdf = "E6", titulo = "E6 · Poças naturais demarcadas em três zonas de maré",
      descricao = "Um fator com três zonas; cada poça natural demarcada é uma UA com código próprio. Marcar a poça não atribui um tratamento.",
      nota = "O material informa 30 poças. A distribuição de dez por zona é uma adaptação editável; confirme as zonas, as quantidades e o protocolo do seu estudo.",
      campos = list(pergunta = "Como a temperatura da água e o glicogênio dos organismos diferem entre as zonas estudadas?",
        fator_nome = "zona", fator_niveis = "Supralitoral, Médio mesolitoral, Infralitoral",
        tipo_unidade = "estacao", unidade_item = "poça natural demarcada", contexto_ambiental = TRUE, comparacao_ambiental = "categorias",
        criterios_coleta = "Mapear e identificar as poças por zona; definir cotas, volume, profundidade e critérios de comparabilidade.",
        procedimentos_coleta = "Registrar água e organismos por poça. Definir como obter a resposta dos organismos sem contá-los como novas poças independentes."),
      respostas = c(temperatura_agua = "°C", glicogenio = "mg/g"), uas = rep(10L, 3), pools = rep(1L, 3),
      sitios = vapply(0:2, function(i) paste(sprintf("P%02d", i * 10L + 1:10), collapse = ", "), character(1))),
    ocasioes = list(variante = "tempo_fator", titulo = "Espécies na seca e na chuva · novos peixes",
      descricao = "Novos peixes de cada espécie em cada ocasião; as mesmas unidades não são acompanhadas.",
      campos = list(pergunta = "A massa das espécies difere entre a seca e a chuva?",
        fator_nome = "especie", fator_niveis = "Tambaqui, Gurijuba", ocasioes_transversal = "Seca, Chuva",
        unidades_tempo = "novas", tipo_unidade = "naturais", unidade_item = "peixe individual",
        criterios_coleta = "Selecionar novos peixes em cada ocasião, com critérios comparáveis e origem registrada.",
        procedimentos_coleta = "Identificar espécie, ocasião e origem; medir a massa com o mesmo protocolo.", origem_lotes = TRUE),
      respostas = c(massa = "g"), uas = rep(4L, 4), pools = rep(1L, 4))
  )
}
