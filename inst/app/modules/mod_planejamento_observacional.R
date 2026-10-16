# Módulo de Planejamento de Delineamentos Observacionais — Trilha
# Unificação: Transversal Comparativo com tratamento de Amostras Compostas (Pool).
# Abas: Tipo → Definições → Desenho → Ficha do delineamento →
# Metodologia para artigo → Modelo e cuidados → Resumo.
# Conteúdo de cada etapa adaptado ao delineamento.
# Estrutura anterior:
# 1. O delineamento e Variáveis de resposta (dividida em 3 colunas equilibradas)
# 2. Ficha do delineamento (coleta + saídas; no transversal, somente Excel e Word)
# 3. Metodologia para artigo (texto pré-formatado para Material e Métodos)
# 4. Modelo e cuidados (modelo estatístico recomendado e cuidados de coleta/análise)

catalogo_delineamentos_observacionais <- function() {
  list(
    transversal_comparativo = list(
      titulo = "Transversal comparativo",
      definicao = "Compara grupos preexistentes (espécies, sexos, locais, ambientes ou fases) em um mesmo recorte temporal, sem atribuí-los por sorteio. Cada unidade amostral (UA) pode ser um indivíduo, um ponto de coleta, um sítio ou uma amostra composta (pool).",
      quando = "Quando os grupos já existem e você só os observa: as categorias são níveis escolhidos de propósito, e o sorteio alcança as unidades elegíveis dentro de cada grupo. Se a medida exigir mistura de itens, a réplica é o pool independente (cada UA ocupa uma linha), e não cada item misturado.",
      eixo = "Grupos preexistentes em um só momento",
      alerta = "A UA (individual, sítio ou pool) é a unidade da resposta; repetições de bancada e medidas internas não aumentam o n. Pools de tamanhos diferentes podem alterar a variabilidade. Defina a análise considerando a resposta, a independência e os pressupostos, e registre possíveis fatores de confusão entre os grupos."
    ),
    gradiente = list(
      titulo = "Estudo de gradiente",
      definicao = "Estuda como uma resposta varia ao longo de um gradiente (distância de uma fonte, salinidade, contaminação, altura na maré). O gradiente pode ser medido de forma contínua, em várias estações, ou dividido em poucas faixas ordenadas (baixo, médio, alto).",
      quando = "Quando a pergunta é como a resposta muda ao longo de uma variação, como a abundância do caranguejo com a distância do manguezal, e não comparar grupos sem ordem.",
      eixo = "Valor contínuo medido em cada unidade, ou faixas ordenadas",
      alerta = "Subamostras da mesma estação ou UA não aumentam o n. Distribua as unidades por toda a faixa do gradiente, não apenas nos extremos."
    ),
    longitudinal = list(
      titulo = "Longitudinal Comparativo",
      definicao = "Acompanha as mesmas unidades em momentos sucessivos. O tempo é o eixo; cada unidade mantém seu identificador em todas as visitas.",
      quando = "Quando você quer saber como o crescimento de um peixe ou a condição de um tanque muda ao longo do tempo.",
      eixo = "Tempo, com as mesmas unidades repetidas",
      alerta = "Medições repetidas da mesma unidade não são réplicas independentes. A planilha deve ficar em formato longo: uma linha por unidade e momento."
    ),
    impacto = list(
      titulo = "Estudos de impacto (BA, CI, BACI)",
      definicao = "Planeja três comparações sobre uma mudança ambiental: CI compara impacto e referência após a mudança; BA acompanha sítios antes e depois; BACI compara a mudança no impacto com a mudança nas referências. Sítios, ambientes, campanhas e subamostras têm papéis diferentes no desenho.",
      quando = "Quando a pergunta é o efeito de uma intervenção sobre condições do ambiente — um efluente de aquicultura, uma dragagem, uma barragem a montante — medida em sítios impactados e de referência, antes e depois da mudança.",
      eixo = "Local, tempo ou o cruzamento local × tempo",
      alerta = "Vários sítios dentro de uma área impactada não representam impactos independentes. Subamostras e revisitas mantêm seus vínculos com sítios e áreas."
    )
  )
}

eixos_padrao_observacional <- function(tipo) {
  if (tipo %in% c("transversal", "comparativo", "transversal_comparativo")) return("grupos")
  switch(tipo,
    longitudinal = "tempo",
    gradiente = "gradiente",
    impacto = c("impacto", "tempo"),
    character()
  )
}

# Apresentação dentro da primeira aba, compartilhada pelos observacionais.
obs_apresentacao_ui <- function(tipo, definicao) {
  apresentacao <- shiny::tagList(
    shiny::h2(class = "h5", if (tipo == "impacto") "Estudos de impacto: BA, CI e BACI" else definicao$titulo),
    if (tipo == "impacto") shiny::tagList(
      shiny::p("Este módulo ajuda a planejar três tipos de comparação para investigar uma mudança ambiental:"),
      shiny::tags$ul(
        shiny::tags$li(shiny::strong("CI — Controle–Impacto: "), "compara sítios de impacto e de referência após a mudança. Sem dados anteriores, diferenças preexistentes podem limitar a interpretação."),
        shiny::tags$li(shiny::strong("BA — Antes–Depois: "), "compara o mesmo sítio ou conjunto de sítios antes e depois da mudança, sem um grupo de referência. Outras mudanças ao longo do tempo podem influenciar os resultados."),
        shiny::tags$li(shiny::strong("BACI — Antes–Depois, Controle–Impacto: "), "compara a mudança observada nos sítios de impacto com a mudança nos sítios de referência."))) else shiny::tagList(
      shiny::p(definicao$definicao),
      shiny::h3(class = "h6", "Quando usar"), shiny::p(definicao$quando)))
  orientacoes <- shiny::tagList(
    shiny::h3(class = "h6", "Como usar este módulo"),
    shiny::tags$ol(
      if (tipo == "impacto") shiny::tags$li("Escolha o tipo de estudo no seletor da aba Tipo."),
      if (tipo == "transversal_comparativo") shiny::tags$li("Escolha o tipo de estudo no seletor acima."),
      shiny::tags$li("Na aba ", shiny::strong("Definições"), ", ajuste as características do delineamento."),
      shiny::tags$li("Na aba ", shiny::strong("Desenho"), ", visualize o esboço gerado a partir dessas escolhas."),
      shiny::tags$li("Na aba ", shiny::strong(if (tipo %in% c("impacto", "transversal_comparativo", "longitudinal", "gradiente")) "Tabelas de coleta" else "Ficha do delineamento"), ", consulte a estrutura da planilha para registrar os dados das coletas.")),
    shiny::p(class = "obs-apresentacao-revisao", "Esses delineamentos servem como guias de planejamento e podem precisar de adaptações à sua pesquisa. Revise as escolhas com base na literatura específica antes da coleta."),
    if (tipo != "impacto") shiny::p(class = "small text-muted", definicao$alerta))
  if (tipo %in% c("transversal_comparativo", "longitudinal", "gradiente")) {
    obs_planejamento_colunas_ui(
      shiny::div(class = "obs-apresentacao", apresentacao,
        if (tipo == "transversal_comparativo") shiny::p("Os grupos ou condições são observados em um recorte temporal, sem atribuição experimental dos grupos.")),
      shiny::div(class = "obs-apresentacao", orientacoes))
  } else shiny::div(class = "obs-apresentacao", apresentacao, orientacoes)
}

planejamento_observacional_painel <- function(tipo) {
  if (tipo %in% c("transversal", "comparativo")) tipo <- "transversal_comparativo"
  definicao <- catalogo_delineamentos_observacionais()[[tipo]]
  if (is.null(definicao)) stop("Delineamento observacional desconhecido.", call. = FALSE)
  bslib::nav_panel(
    title = definicao$titulo,
    icon = shiny::icon("clipboard-list"),
    mod_planejamento_observacional_ui(
      paste0("obs_", tipo), tipo,
      variaveis_ui = NULL
    )
  )
}

# Saídas diretas do transversal: planilha para preencher e metodologia editável.
# Esclarecimentos compartilhados entre a tela e as orientações exportadas.
obs_instaladas <- "Padronizar origem, tamanho, densidade, alimentação e manejo reduz explicações alternativas. Transporte, confinamento e o próprio cultivo também influenciam a resposta; crescimento e sobrevivência não identificam sozinhos qual variável ambiental atuou."
obs_espacamento <- "Não existe distância universal que garanta independência. Fluxo da água, conectividade, eventos compartilhados e estudo piloto devem orientar o espaçamento. O desenho mostra a organização, não as distâncias reais de campo."
obs_ausencias <- "Zero observado, inclusive sobrevivência zero, é uma resposta válida. Deixe a célula vazia quando a medida não foi obtida. Preserve o código da UA e registre o motivo em observacoes; para ausências, use também motivo_ausencia quando disponível."
obs_medidas <- "Cada linha representa uma UA em um momento. Peixes do mesmo tanque, folhas da mesma árvore ou amostras do mesmo local podem ser medidas internas: registre o valor-resumo e, em n_medidas, quantas medidas o formaram. Elas não aumentam o número de UAs; a unidade da comparação depende da pergunta. Sobrevivência exige contagens e denominador próprios."
obs_termos <- "Hurlbert (1984) chama essa comparação de condições preexistentes de experimento mensurativo, sem atribuição por sorteio. Quando organismos padronizados são instalados como indicadores nos ambientes, também se usam os termos transplante ativo ou bioensaio in situ (Oikari, 2006)."

# Cuidados por variante (apoio: Delineamentos_em_Gradiente.pdf, Félix e Hackradt, 2006).
cuidados_gradiente_variante <- function(variante) {
  continuo <- list(
    coleta = c(
      "Meça o valor do gradiente em cada estação, na mesma campanha da coleta biológica; a distância à fonte é só um substituto.",
      "Cubra toda a faixa do gradiente, não só os extremos. Se a resposta cai rápido perto da fonte, use espaçamento crescente a partir dela.",
      "Mantenha uma distância mínima entre estações vizinhas (menor perto da fonte, maior longe) e justifique-a com um estudo piloto.",
      "Se o efeito se espalha para os dois lados da fonte, alterne as estações entre os lados.",
      "Inclua duas ou mais estações de referência fora do gradiente.",
      "Subamostras dentro da estação (arrastos, réplicas) ficam bem separadas e na mesma maré; não são réplicas da estação."),
    analise = c(
      "Seis estações é o mínimo para ajustar uma reta; 10 ou mais permite ver curvatura e dá mais segurança. O poder depende do número de estações, não de arrastos.",
      "Gradientes que andam juntos (salinidade, exposição) se confundem com o eixo: meça-os e use como covariáveis.",
      "Examine a forma da relação e a autocorrelação espacial dos resíduos (Moran, semivariograma).",
      "Com várias campanhas, use a estação como efeito aleatório. Associação com o gradiente não prova causa."))
  faixas <- list(
    coleta = c(
      "Defina as faixas por uma medida objetiva (concentração, altura de onda), não só pela impressão de campo.",
      "Use pelo menos 3 unidades (praias, sítios) por faixa, sorteadas entre as elegíveis.",
      "Intercale as unidades no espaço: se uma faixa ficar toda num trecho, faixa e região se confundem.",
      "Afaste as unidades da mesma faixa o bastante para não compartilharem os mesmos organismos (por exemplo, 2 a 5 km); confirme com um piloto.",
      "Deixe uma zona de transição, sem coleta, entre faixas vizinhas.",
      "Subamostras dentro da unidade ficam bem separadas e na mesma maré; são resumidas por unidade.",
      "Prefira poucas campanhas (estações do ano) a muitos meses numa mesma unidade."),
    analise = c(
      "A faixa é testada contra a variação entre unidades da mesma faixa, não contra os arrastos.",
      "Com várias campanhas ou subamostras, use modelo misto, com a unidade dentro da faixa.",
      "Faixas definidas por gestão perdem informação do gradiente; se possível, meça o valor do gradiente também."))
  if (identical(variante, "faixas")) return(faixas)
  if (identical(variante, "dois_eixos")) continuo$analise <- c(
    "Evite eixos muito correlacionados entre si; a interação só é estimável com combinações bem distribuídas.",
    continuo$analise[-1])
  continuo
}
cuidados_gradiente <- unlist(cuidados_gradiente_variante("continuo"), use.names = FALSE)

# Transversal comparativo (apoio: Distancias_Transversal_Comparativo.pdf, out/2026).
# A distância que importa é como os locais das condições se misturam no espaço.
cuidados_transversal_distancias <- c(
  "Réplica da condição: o local (ou o lote) é a UA e precisa ser replicado dentro de cada condição, no mínimo 3 por condição, de preferência 5 ou mais. Subamostras medem bem o local, mas não replicam a condição; o n do teste é o número de locais.",
  "Intercale, não afaste: espalhe os locais das condições pela mesma paisagem, para que a condição não ande junto com a região, a distância da cidade ou o tipo de sedimento. Teste prático: a distância média entre pares da mesma condição deve ser parecida com a de pares de condições diferentes; se não for, o desenho está agrupado.",
  "Se a intercalação rígida não for possível (por exemplo, praias poluídas perto das cidades), faça cada condição aparecer em contextos variados e meça salinidade, granulometria e matéria orgânica para usar como covariáveis; discuta a conclusão com cautela.",
  "Entre locais vizinhos, qualquer que seja a condição, use distância que garanta independência (para macrobentos, 300 m a 1 km); entre subamostras do mesmo local, distância suficiente para não medir a mesma mancha (10 a 25 m para macrobentos), com posições sorteadas. Confirme os valores com estudo-piloto e a literatura do grupo (tabela de escalas).",
  "Efeito de borda: quando as condições são manchas vizinhas, colete longe da borda (pelo menos 50 m para macrobentos e caranguejos; mais para organismos móveis).")
cuidados_transversal_janela <- c(
  "Janela de coleta: transversal é um retrato de um momento. Amostre todos os locais numa janela curta (1 a 2 semanas), na mesma condição de maré, com ordem sorteada e alternada entre as condições, para que data, maré e cansaço da equipe não andem junto com a condição. Com mais de um momento, repita a regra em cada um e use o momento como segundo fator.",
  "Quando a UA é indivíduo ou lote, a pergunta é de quantas origens independentes vêm: espalhe a obtenção por vários lances, barcos, dias ou fornecedores em cada condição, registre a origem (lote_origem) para usá-la como efeito aleatório e, se vários itens forem juntados numa amostra, use a coluna pool.")

# Valores indicativos por grupo de organismo, a confirmar com piloto e literatura.
escalas_transversal_organismo <- data.frame(
  Grupo = c("Água e sedimento (físico-química)", "Macrobentos", "Caranguejos de manguezal", "Epifauna séssil (ostras, cracas)", "Plâncton", "Peixes e camarões", "Muito móveis (aves, mamíferos)"),
  `Subamostra típica` = c("garrafa, draga", "core, draga", "parcela", "quadrado", "arrasto de rede", "lance de rede ou arrasto", "transecto ou ponto"),
  `Entre subamostras` = c("10 a 25 m", "10 a 25 m", "10 a 20 m", "2 a 10 m", "100 a 300 m", "≥ 200 m, sem sobrepor", "centenas de metros"),
  `Entre locais` = c("300 m a 1 km", "300 a 500 m", "200 a 500 m", "100 a 300 m", "1 a 3 km", "2 a 5 km", "vários km"),
  `Distância da borda` = c("≥ 50 m", "≥ 50 m", "≥ 50 a 100 m", "≥ 20 m", "≥ 500 m", "≥ 1 km ou outro estuário", "áreas distintas"),
  check.names = FALSE, stringsAsFactors = FALSE)

obs_pseudorreplicas <- paste(
  "Imagine oito estações ao longo de um canal e três arrastos em cada estação: são 24 medidas, oito estações e um canal.",
  "Os arrastos ajudam a conhecer cada estação. As estações ajudam a descrever a associação entre resposta e gradiente naquele canal, desde que a dependência espacial seja considerada.",
  "Elas não são oito canais nem oito fontes de impacto. Para generalizar a outros canais ou empreendimentos, é preciso replicar esses ambientes e registrar a hierarquia.",
  "Voltar às oito estações em outra campanha acrescenta informação temporal; não cria novas estações.",
  "A pseudorreplicação aparece quando a análise usa as medidas como réplicas independentes no nível errado para a pergunta. Coletar subamostras ou revisitar locais é válido; tratá-los como novos impactos é o problema.")

cuidados_impacto <- c(
  "Escreva o efeito esperado, a resposta, a área de influência e a data do impacto antes de escolher sítios.",
  "Registre o ambiente e a fonte de cada sítio. Quatro pontos num canal e quatro noutro são oito sítios em dois canais; não quatro ambientes independentes por condição.",
  "Escolha referências por habitat, profundidade e conectividade; confirme que ficam fora da influência do impacto. Um canal de referência limita a separação entre condição e ambiente.",
  "Um impacto específico pode ser acompanhado com vários ambientes de referência e várias campanhas antes/depois (desenho assimétrico). A conclusão continua ligada ao evento estudado.",
  "Campanhas devem cobrir a variação natural e manter controle e impacto em janelas comparáveis. Uma campanha por período limita a evidência temporal; isso não torna toda comparação automaticamente pseudorreplicada.",
  "Arrastos ou outras subamostras não replicam impactos. Registre esforço e medidas separadas; uma média é resumo, pool é mistura física.",
  "BACI compara mudanças: (Depois − Antes) no impacto menos (Depois − Antes) na referência. Também exige avaliar tendências prévias e outras mudanças específicas dos locais.",
  "Use monitoramento prévio e literatura para dimensionar o esforço. Mais linhas não corrigem confundimento; a contagem não calcula poder nem valida causalidade.",
  "Registre data, versão, critérios, covariáveis e desvios antes da coleta; mantenha identificadores permanentes e motivos de ausências.")

limite_impacto <- function(tipo) switch(tipo,
  ci = "CI compara impacto e referência após a mudança. Sem antes, diferenças que já existiam entre ambientes podem explicar o resultado.",
  ba = "BA compara os mesmos sítios antes e depois. Sem referência, a mudança pode acompanhar chuvas, sazonalidade ou uma tendência regional.",
  baci = "BACI compara a mudança antes/depois no impacto com a mudança nas referências. A comparação reduz explicações alternativas, mas não elimina confundimento nem prova causalidade por si só.")

inteiro_impacto <- function(valor, padrao) {
  if (is.null(valor)) valor <- padrao
  shiny::validate(shiny::need(length(valor) == 1L && is.finite(valor) && valor >= 1 && valor == floor(valor), "Informe quantidades inteiras positivas."))
  as.integer(valor)
}

# Cada linha representa um sítio, revisitado nas mesmas campanhas.
# As faixas destacam os períodos e os cartões distinguem as condições.
desenhar_plano_impacto <- function(sitios, campanhas, n_sub = NULL, tipo = "baci", calendario = NULL) {
  # A matriz mostra revisitas, separadas por área. Os pontos são visitas;
  # a quantidade de subamostras aparece junto ao identificador do sítio.
  if (!"area_id" %in% names(sitios)) sitios$area_id <- sitios$condicao
  if (!"area" %in% names(sitios)) sitios$area <- sitios$condicao
  if (!"n_subamostras" %in% names(sitios)) sitios$n_subamostras <- n_sub
  areas <- unique(sitios[c("area_id", "area", "condicao")])
  a <- data.frame(area_id = areas$area_id, nome = areas$area)
  if (is.null(calendario)) calendario <- impacto_calendario_areas(a, campanhas)
  registros <- impacto_registros_coleta(sitios, calendario)
  exibidos <- unlist(lapply(areas$area_id, function(id) utils::head(sitios$sitio[sitios$area_id == id], 6L)))
  cs <- if (nrow(campanhas) > 12L) unique(c(utils::head(campanhas$campanha, 6L), utils::tail(campanhas$campanha, 6L))) else campanhas$campanha
  pontos <- unique(registros[registros$sitio %in% exibidos & registros$campanha %in% cs,
    c("sitio", "area_id", "campanha", "periodo", "condicao")])
  rotulos <- vapply(areas$area_id, function(id) {
    z <- sitios[sitios$area_id == id, ]
    paste(paste(strwrap(z$area[1], 22), collapse = "\n"),
      sprintf("%s · %s", id, z$condicao[1]),
      sprintf("%d sítios; %d exibidos", nrow(z), min(6L, nrow(z))), sep = "\n")
  }, character(1))
  pontos$area <- factor(rotulos[match(pontos$area_id, areas$area_id)], levels = rotulos)
  nomes_sitios <- stats::setNames(paste0(sitios$sitio, " · ", sitios$n_subamostras, " sub."), sitios$sitio)
  pontos$sitio_rotulo <- factor(nomes_sitios[pontos$sitio], levels = rev(unname(nomes_sitios[exibidos])))
  pontos$campanha <- factor(pontos$campanha, levels = cs)
  legenda_campanha <- stats::setNames(paste0(cs, "\n", campanhas$periodo[match(cs, campanhas$campanha)]), cs)
  ggplot2::ggplot(pontos, ggplot2::aes(campanha, sitio_rotulo, group = sitio, colour = condicao)) +
    ggplot2::geom_line(linewidth = .6) + ggplot2::geom_point(size = 2.8) +
    ggplot2::facet_grid(area ~ ., scales = "free_y", space = "free_y", switch = "y") +
    ggplot2::scale_colour_manual(values = c(Impacto = "#E76F51", Referência = "#2E7D8F")) +
    ggplot2::scale_x_discrete(labels = legenda_campanha, drop = FALSE) +
    ggplot2::labs(title = paste("Delineamento", toupper(tipo), "— áreas e revisitas"),
      subtitle = sprintf("%d áreas · %d sítios · %d registros de subamostras no estudo", nrow(areas), nrow(sitios), nrow(registros)),
      x = "Campanhas previstas · um ponto representa uma visita", y = "Sítios e subamostras por visita",
      caption = paste0("Esquema ilustrativo, sem escala. Áreas contêm sítios; visitas e subamostras não são novos impactos.\n",
        "Exibidos até 6 sítios por área e ", length(cs), " de ", nrow(campanhas), " campanhas. As tabelas preservam todos os registros.")) +
    ggplot2::theme_minimal(base_size = 11) + ggplot2::theme(
      legend.position = "none", strip.placement = "outside",
      strip.text.y.left = ggplot2::element_text(angle = 0, colour = "#0F3B5F", face = "bold", size = 9),
      panel.border = ggplot2::element_rect(fill = NA, colour = "#CBDDE4"),
      panel.grid.minor = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(colour = "#0F3B5F", face = "bold"),
      plot.caption = ggplot2::element_text(hjust = 0, size = 9),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA))
}

obs_tipo_unidade_ui <- function(ns, transversal = FALSE) {
  shiny::tagList(
    shiny::selectInput(ns("tipo_unidade"), "Tipo de unidade (opcional):",
      choices = c("Não informado" = "na",
        if (transversal) c("Estação ou ponto de coleta" = "estacao"),
        "Unidades naturais (ostras de banco, peixes capturados, plâncton)" = "naturais",
        "Unidades instaladas pelo pesquisador (tanques-rede, gaiolas, mesas de cultivo)" = "instaladas"), selected = "na", width = "100%"),
    shiny::conditionalPanel(sprintf("input['%s'] === 'instaladas'", ns("tipo_unidade")),
      shiny::tags$details(class = "small mb-2",
        shiny::tags$summary("Saiba mais sobre padronização e indicadores"),
        shiny::p(class = "mt-1 mb-0", obs_instaladas))))
}

escrever_excel_transversal <- function(coleta, orientacoes, arquivo,
    tabelas = list(coleta = coleta, orientacoes = orientacoes)) {
  wb <- openxlsx::createWorkbook()
  cabecalho <- openxlsx::createStyle(fontName = "Calibri", fontColour = "#FFFFFF",
    fgFill = "#0F3B5F", textDecoration = "bold", wrapText = TRUE, halign = "center",
    border = c("top", "bottom", "left", "right"), borderColour = "#62B6B7")
  corpo <- openxlsx::createStyle(fontName = "Calibri", fontSize = 11, valign = "top", halign = "center")
  for (aba in names(tabelas)) {
    openxlsx::addWorksheet(wb, aba)
    tabela <- tabelas[[aba]]
    openxlsx::writeData(wb, aba, tabela, headerStyle = cabecalho, withFilter = FALSE,
      borders = "all", borderColour = "#CBDDE4")
    openxlsx::addStyle(wb, aba, corpo, rows = 2:(nrow(tabela) + 1),
      cols = seq_len(ncol(tabela)), gridExpand = TRUE, stack = TRUE)
    openxlsx::addStyle(wb, aba, openxlsx::createStyle(fgFill = "#EFF7F8"),
      rows = seq(2, nrow(tabela) + 1, by = 2), cols = seq_len(ncol(tabela)),
      gridExpand = TRUE, stack = TRUE)
    openxlsx::setRowHeights(wb, aba, rows = 1, heights = 30)
    if (aba == "coleta") openxlsx::setRowHeights(wb, aba, rows = 2:(nrow(tabela) + 1), heights = 22)
    openxlsx::freezePane(wb, aba, firstRow = TRUE)
    openxlsx::setColWidths(wb, aba, cols = seq_len(ncol(tabela)), widths = if (aba == "orientacoes") c(18, 25, 95) else 20)
    if (aba == "orientacoes") {
      openxlsx::addStyle(wb, aba, openxlsx::createStyle(wrapText = TRUE, valign = "top"),
        rows = 2:(nrow(tabela) + 1), cols = 3, gridExpand = TRUE, stack = TRUE)
      openxlsx::setRowHeights(wb, aba, rows = 2:(nrow(tabela) + 1), heights = 60)
    }
  }
  # Esta planilha não tem imagens. Algumas versões do openxlsx conservam
  # relações de desenho vazias, que impedem a leitura por outros programas.
  for (i in seq_along(wb$worksheets_rels)) {
    wb$worksheets_rels[[i]] <- wb$worksheets_rels[[i]][
      !grepl("relationships/(drawing|vmlDrawing)", wb$worksheets_rels[[i]])]
  }
  openxlsx::saveWorkbook(wb, arquivo, overwrite = TRUE)
}

# Esquema do plano: uma coleta, grupos e UAs com seus pools.
# O desenho usa o plano em memória, tanto na tela como no Word.
# As setas são a estrutura do delineamento: coleta -> grupo -> UA.
desenhar_plano_transversal <- function(resumo, fator = "Grupo", respostas = character(), item = "item a definir", variante = "um_fator", sitios = NULL) {
  item <- trimws(item)
  if (!nzchar(item)) item <- "item a definir"
  n_grupos <- nrow(resumo)
  centros <- rev(seq_len(n_grupos)) * 3.35
  origem <- mean(centros)
  topo <- max(centros) + 2.25
  pools <- resumo[["Itens por UA"]]
  cores <- rep(c("#2E7D8F", "#0F3B5F", "#62B6B7"), length.out = n_grupos)
  quebra <- function(x, largura = 26) paste(strwrap(x, width = largura), collapse = "\n")
  p <- ggplot2::ggplot()
  texto <- function(x, y, rotulo, tamanho = 3.3, negrito = FALSE, cor = "#0F3B5F") {
    p <<- p + ggplot2::annotate("text", x = x, y = y, label = rotulo,
      size = tamanho, colour = cor, fontface = if (negrito) "bold" else "plain", lineheight = 1.05)
  }
  caixa <- function(xmin, xmax, ymin, ymax, fundo, borda = NA) {
    p <<- p + ggplot2::annotate("rect", xmin = xmin, xmax = xmax, ymin = ymin,
      ymax = ymax, fill = fundo, colour = borda, linewidth = 0.4)
  }
  seta <- function(x, xend, y, yend = y, cor = "#62B6B7") {
    p <<- p + ggplot2::annotate("segment", x = x, xend = xend, y = y, yend = yend,
      colour = cor, linewidth = 0.6,
      arrow = grid::arrow(length = grid::unit(0.10, "inches"), type = "closed"))
  }

  # A linha do tempo só situa a coleta: o desenho detalha um único recorte.
  seta(0.45, 15.4, topo + 0.85, cor = "#2E7D8F")
  texto(14.9, topo + 0.42, "tempo", 2.8)
  caixa(0.45, 2.65, topo - 0.35, topo + 0.35, "#CBDCE9")
  texto(1.55, topo, if (variante == "tempo_fator") "NOVAS UAs EM\nCADA OCASIÃO" else "COLETA EM UMA\nÚNICA JANELA", 3.1, TRUE)
  texto(5.0, topo, "GRUPOS", 3.5, TRUE)
  texto(8.0, topo, "UAs", 3.3, TRUE)
  texto(12.25, topo, "COMPOSIÇÃO", 3.3, TRUE)

  # Um ponto de coleta se abre para grupos já existentes; não há tratamentos.
  p <- p + ggplot2::annotate("point", x = 1.65, y = origem, size = 6.5,
    shape = 21, fill = "#2E7D8F", colour = "white", stroke = 0.7)
  texto(1.65, origem - 0.62, if (variante == "tempo_fator") "ocasiões\nda coleta" else "recorte\nda coleta", 2.8, FALSE)
  for (i in seq_len(n_grupos)) {
    y <- centros[i]
    n <- resumo$UAs[i]
    k <- pools[i]

    # A primeira seta é a seleção dos grupos de comparação.
    seta(2.0, 3.15, origem, y, cor = cores[i])
    caixa(3.25, 6.35, y - 0.70, y + 0.70, if (i %% 2) "#F1F7F8" else "#E6F3F1")
    texto(4.8, y + 0.20, quebra(resumo$Grupo[i], 16), 3.35, TRUE)
    texto(4.8, y - 0.42, quebra(sprintf("%d %s · %d %s/UA", n,
      if (n == 1) "UA" else "UAs", k, if (k == 1) "item" else "itens"), 24), 2.55)

    # As setas seguintes são as unidades que pertencem a cada grupo.
    exibidas <- min(n, 5L)
    y_uas <- y + if (exibidas == 1) 0 else seq(0.82, -0.82, length.out = exibidas)
    for (j in seq_along(y_uas)) {
      seta(6.45, 7.65, y, y_uas[j], cor = cores[i])
      caixa(7.78, 8.12, y_uas[j] - 0.16, y_uas[j] + 0.16, cores[i])
      if (!is.null(sitios) && nzchar(sitios[[i]][j])) texto(8.65, y_uas[j], quebra(sitios[[i]][j], 9), 2.3)
    }
    texto(8.0, y - 1.18, if (n > exibidas)
      sprintf("%d UAs desenhadas; + %d na ficha", exibidas, n - exibidas) else
      sprintf("%d %s desenhada%s", exibidas, if (exibidas == 1) "UA" else "UAs",
        if (exibidas == 1) "" else "s"), 2.55)

    # Apenas um pequeno detalhe por grupo empresta a leitura do esquema novo:
    # bolinha única é item único; várias bolinhas são pool físico.
    caixa(9.25, 15.55, y - 0.82, y + 0.82, "#FAFCFC", "#D9E8E9")
    texto(12.45, y + 0.40, quebra(sprintf("%d %s (%s) → uma UA", k,
      if (k == 1) "item" else "itens", item), 30), 3.05, TRUE)
    itens_x <- seq(10.35, 10.35 + 0.28 * (min(k, 5L) - 1), length.out = min(k, 5L))
    p <- p + ggplot2::annotate("point", x = itens_x, y = y - 0.30,
      shape = 21, size = 2.55, fill = cores[i], colour = "white")
    seta(max(itens_x) + 0.16, 12.0, y - 0.30, cor = cores[i])
    caixa(12.15, 12.48, y - 0.46, y - 0.14, cores[i])
    if (k > 5) texto(11.0, y - 0.65, sprintf("+ %d", k - 5), 2.35)
  }
  nomes <- gsub("_", " ", utils::head(respostas, 3))
  rotulo_respostas <- if (length(nomes)) paste(nomes, collapse = ", ") else "a definir"
  if (length(respostas) > 3) rotulo_respostas <- paste0(rotulo_respostas, "; + ", length(respostas) - 3, " na ficha")
  total <- sum(resumo$UAs)
  itens <- sum(resumo$UAs * pools)
  caixa(0.45, 15.55, 0.45, 1.50, "#FBEAD1")
  texto(8, 1.18, sprintf("1 UA = 1 linha na coleta · respostas: %s", rotulo_respostas), 3.05, TRUE)
  texto(8, 0.75, sprintf("%d %s · %d %s = %d %s de coleta · %d %s",
    n_grupos, if (grepl("×", fator, fixed = TRUE)) "combinações de fatores" else if (n_grupos == 1) "grupo" else "grupos",
    total, if (total == 1) "UA" else "UAs", total, if (total == 1) "linha" else "linhas",
    itens, sprintf("unidades físicas previstas (%s)", item)), 2.65)
  p + ggplot2::coord_cartesian(xlim = c(0, 16), ylim = c(0, topo + 1.25), expand = FALSE, clip = "off") +
    ggplot2::labs(title = "Delineamento transversal comparativo",
      subtitle = paste(strwrap(paste0(if (variante == "tempo_fator") "Cortes transversais sucessivos: UAs diferentes em cada ocasião. " else if (variante == "sitios_categorias") "Sítios vinculados às categorias; cada sítio corresponde a uma UA. " else "Grupos preexistentes em um único recorte temporal. ",
        if (grepl("×", fator, fixed = TRUE)) "Fatores: " else "Fator: ", fator), width = 74), collapse = "\n"),
      caption = paste(strwrap(paste0("Cada seta que sai de um grupo representa uma unidade amostral (UA). Mostram-se até 5 UAs por grupo; a ficha preserva os totais. ",
        "Cada bolinha é a unidade física declarada acima; várias bolinhas indicam pool físico. O esquema não tem escala espacial e não comprova independência nem causalidade."), width = 74), collapse = "\n")) +
    ggplot2::theme_void(base_size = 12) + ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 15, hjust = 0),
      plot.subtitle = ggplot2::element_text(size = 10, margin = ggplot2::margin(b = 12)),
      plot.title.position = "plot",
      plot.caption = ggplot2::element_text(hjust = 0, size = 9.5, margin = ggplot2::margin(t = 10)),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.margin = ggplot2::margin(12, 16, 12, 16))
}

# Infográfico gerado do plano informado, como no longitudinal.
# Pontos em posições proporcionais aos valores do gradiente.
# Os cartões mantêm espaço para leitura e são ligados às posições das estações.
desenhar_plano_gradiente <- function(coleta, coluna, unidade) {
  n <- nrow(coleta)
  indices <- if (n <= 12L) seq_len(n) else unique(round(seq(1, n, length.out = 12)))
  tab <- coleta[indices, , drop = FALSE]
  topo <- 9.5
  eixo_y <- 6.8
  posicoes_cartoes <- seq(1.3, 14.7, length.out = nrow(tab))
  faixa <- range(coleta[[coluna]])
  posicoes <- if (diff(faixa) > 0) {
    1.3 + (tab[[coluna]] - faixa[1]) / diff(faixa) * 13.4
  } else rep(8, nrow(tab))
  p <- ggplot2::ggplot()
  texto <- function(x, y, rotulo, tamanho = 3.3, negrito = FALSE) {
    p <<- p + ggplot2::annotate("text", x = x, y = y, label = rotulo,
      size = tamanho, colour = "#0F3B5F", fontface = if (negrito) "bold" else "plain", lineheight = 1.1)
  }
  caixa <- function(xmin, xmax, ymin, ymax, fundo) {
    p <<- p + ggplot2::annotate("rect", xmin = xmin, xmax = xmax,
      ymin = ymin, ymax = ymax, fill = fundo, colour = NA)
  }
  quebra <- function(x, largura = 30) paste(strwrap(x, width = largura), collapse = "\n")
  texto(8, topo, quebra(paste(gsub("_", " ", coluna), paste0("(", unidade, ")")), 70), 4, TRUE)
  p <- p + ggplot2::annotate("segment", x = 0.5, xend = 15.5, y = eixo_y,
    yend = eixo_y, colour = "#2E7D8F", linewidth = 1,
    arrow = grid::arrow(length = grid::unit(0.12, "inches"), type = "closed"))
  texto(2, eixo_y - 0.35, sprintf("Início: %g %s", min(coleta[[coluna]]), unidade), 3.2)
  texto(14, eixo_y - 0.35, sprintf("Fim: %g %s", max(coleta[[coluna]]), unidade), 3.2)
  for (i in seq_len(nrow(tab))) {
    x <- posicoes_cartoes[i]
    # Alternar os cartões mantém uma única linha de pontos e evita sobreposição.
    acima <- i %% 2 == 0
    y <- eixo_y + if (acima) 1.35 else -1.35
    borda_y <- y + if (acima) -0.7 else 0.7
    p <- p + ggplot2::annotate("segment", x = posicoes[i], xend = x,
      y = eixo_y, yend = borda_y, colour = "#62B6B7", linewidth = 0.5)
    caixa(x - 1.15, x + 1.15, y - 0.7, y + 0.7, "#E6F3F1")
    texto(x, y + 0.43, tab$estacao[i], 3.7, TRUE)
    texto(x, y + 0.06, sprintf("%g %s", signif(tab[[coluna]][i], 4), unidade), 3.2)
    texto(x, y - 0.30, "1 estação = 1 UA", 3.1, TRUE)
    texto(x, y - 0.56, sprintf("Pool: %d item(ns)", tab$pool[i]), 2.8)
  }
  # Cada ponto é uma estação planejada; não representa uma resposta observada.
  p <- p + ggplot2::annotate("point", x = posicoes, y = eixo_y,
    shape = 21, size = 5, stroke = 0.8, fill = "#2E7D8F", colour = "white")
  texto(8, 4.35, "DA ESTAÇÃO AO REGISTRO DA COLETA", 3.7, TRUE)
  cores <- c("#CBDCE9", "#E6F3F1", "#FBEAD1")
  for (i in 1:3) caixa((i - 1) * 5.4, (i - 1) * 5.4 + 5.1, 1.65, 3.9, cores[i])
  texto(2.55, 3.48, "Identificar e medir o eixo", 3.6, TRUE)
  texto(2.55, 2.62, "Código e posição da estação\nConferir o valor real em campo\nRegistrar local, data e esforço", 3.1)
  texto(7.95, 3.48, "Medir a resposta", 3.6, TRUE)
  texto(7.95, 2.62, "Resumo de medidas ≠ pool\nPool é mistura física de itens\nMedidas internas não são novas UAs", 3.1)
  texto(13.35, 3.48, "1 linha por estação", 3.6, TRUE)
  respostas <- setdiff(names(coleta), c("estacao", coluna, "pool", "observacoes"))
  rotulo <- paste(gsub("_", " ", utils::head(respostas, 3)), collapse = ", ")
  if (length(respostas) > 3) rotulo <- paste0(rotulo, "; + ", length(respostas) - 3, " na ficha")
  texto(13.35, 2.65, quebra(paste("Respostas:", rotulo)), 3.1)
  texto(8, 1.1, sprintf("%d estações previstas = %d UAs = %d linhas por campanha", n, n, n), 3.5, TRUE)
  texto(8, 0.5, "Cobrir extremos e valores intermediários · Justificar o espaçamento e conferir fatores de confusão", 3.1)
  p + ggplot2::coord_cartesian(xlim = c(-0.1, 16.3), ylim = c(0, topo + 0.5), expand = FALSE, clip = "off") +
    ggplot2::labs(title = "Delineamento observacional de gradiente",
      subtitle = paste0("Como a resposta varia ao longo do eixo?\n",
        "Pontos proporcionais aos valores do gradiente; cartões ligados às estações, deslocados para facilitar a leitura."),
      caption = paste0(if (n > 12) sprintf("Exibidas %d de %d estações, incluindo os extremos; a ficha contém todas.\n", nrow(tab), n) else "",
        "A escala representa a variável informada; é espacial quando o eixo é distância. Não representa um mapa de coordenadas.\n",
        "Valores previstos: substitua pelos medidos na coleta e preserve a previsão na aba estacoes.\n",
        "O desenho não comprova independência nem causalidade. Revisitas não aumentam o número de estações.")) +
    ggplot2::theme_void(base_size = 12) + ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 15),
      plot.subtitle = ggplot2::element_text(size = 10, margin = ggplot2::margin(b = 12)),
      plot.caption = ggplot2::element_text(hjust = 0, size = 10, margin = ggplot2::margin(t = 12)),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.margin = ggplot2::margin(12, 12, 12, 12))
}

# Infográfico dos dois gradientes cruzados: uma estação por combinação.
desenhar_plano_dois_eixos <- function(v1, v2, nome1, nome2, unidade1, unidade2) {
  d <- data.frame(x = v1, y = v2)
  ggplot2::ggplot(d, ggplot2::aes(x, y)) +
    ggplot2::geom_point(shape = 21, size = 5, stroke = 0.8, fill = "#2E7D8F", colour = "white") +
    ggplot2::scale_x_continuous(breaks = sort(unique(v1)), expand = ggplot2::expansion(mult = 0.08)) +
    ggplot2::scale_y_continuous(breaks = sort(unique(v2)), expand = ggplot2::expansion(mult = 0.12)) +
    ggplot2::labs(title = "Delineamento observacional de gradiente: dois eixos cruzados",
      subtitle = sprintf("%d estações = %d valores de %s × %d de %s; cada ponto é uma estação planejada, com uma linha na coleta",
        nrow(d), length(unique(v1)), gsub("_", " ", nome1), length(unique(v2)), gsub("_", " ", nome2)),
      x = paste0(gsub("_", " ", nome1), " (", unidade1, ")"), y = paste0(gsub("_", " ", nome2), " (", unidade2, ")"),
      caption = "Valores previstos: substitua pelos medidos em campo. O desenho não comprova independência nem causalidade.") +
    ggplot2::theme_minimal(base_size = 12) + ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 14),
      plot.subtitle = ggplot2::element_text(size = 10), plot.caption = ggplot2::element_text(hjust = 0, size = 9),
      panel.grid.minor = ggplot2::element_blank(), plot.background = ggplot2::element_rect(fill = "white", colour = NA))
}

# Infográfico das faixas do gradiente: blocos ordenados, cada um com suas UAs.
desenhar_plano_faixas <- function(coleta, coluna, unidade, faixas, limites = character()) {
  k <- length(faixas)
  n_por <- nrow(coleta) / k
  largura <- 15 / k
  topo <- 9
  p <- ggplot2::ggplot()
  texto <- function(x, y, rotulo, tamanho = 3.3, negrito = FALSE) {
    p <<- p + ggplot2::annotate("text", x = x, y = y, label = rotulo, size = tamanho,
      colour = "#0F3B5F", fontface = if (negrito) "bold" else "plain", lineheight = 1.1)
  }
  caixa <- function(xmin, xmax, ymin, ymax, fundo) {
    p <<- p + ggplot2::annotate("rect", xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fundo, colour = "#2E7D8F")
  }
  texto(8, topo, paste(gsub("_", " ", coluna), paste0("(", unidade, ")"), "em faixas"), 4, TRUE)
  p <- p + ggplot2::annotate("segment", x = 0.4, xend = 15.6, y = 6.2, yend = 6.2, colour = "#2E7D8F", linewidth = 1,
    arrow = grid::arrow(length = grid::unit(0.12, "inches"), type = "closed"))
  for (i in seq_len(k)) {
    x0 <- 0.5 + (i - 1) * largura
    caixa(x0 + 0.1, x0 + largura - 0.1, 6.5, 8.2, "#E6F3F1")
    texto(x0 + largura / 2, 7.65, faixas[i], 3.8, TRUE)
    if (i <= length(limites) && nzchar(limites[i])) texto(x0 + largura / 2, 7.0, limites[i], 3.1)
    xs <- x0 + largura * (seq_len(min(n_por, 8)) - 0.5) / min(n_por, 8)
    p <- p + ggplot2::annotate("point", x = xs, y = rep(6.2, length(xs)), shape = 21, size = 4, fill = "#2E7D8F", colour = "white")
    texto(x0 + largura / 2, 5.6, sprintf("%d UAs", n_por), 3.2)
  }
  texto(8, 4.3, "DA UA AO REGISTRO DA COLETA", 3.7, TRUE)
  cores <- c("#CBDCE9", "#E6F3F1", "#FBEAD1")
  for (i in 1:3) p <- p + ggplot2::annotate("rect", xmin = (i - 1) * 5.4, xmax = (i - 1) * 5.4 + 5.1, ymin = 1.65, ymax = 3.9, fill = cores[i], colour = NA)
  texto(2.55, 3.48, "Identificar a UA e a faixa", 3.6, TRUE)
  texto(2.55, 2.62, "Código e faixa previstos\nMedir o valor do gradiente\nRegistrar local, data e esforço", 3.1)
  texto(7.95, 3.48, "Medir a resposta", 3.6, TRUE)
  texto(7.95, 2.62, "Resumo de medidas ≠ pool\nPool é mistura física de itens\nMedidas internas não são novas UAs", 3.1)
  texto(13.35, 3.48, "1 linha por UA", 3.6, TRUE)
  respostas <- setdiff(names(coleta), c("ua", "faixa", coluna, "pool", "observacoes"))
  texto(13.35, 2.65, paste(strwrap(paste("Respostas:", paste(gsub("_", " ", utils::head(respostas, 3)), collapse = ", ")), 30), collapse = "\n"), 3.1)
  texto(8, 1.0, sprintf("%d faixas × %d UAs = %d linhas por campanha", k, n_por, nrow(coleta)), 3.5, TRUE)
  p + ggplot2::coord_cartesian(xlim = c(-0.1, 16.3), ylim = c(0, topo + 0.5), expand = FALSE, clip = "off") +
    ggplot2::labs(title = "Delineamento observacional de gradiente em faixas",
      subtitle = "A resposta muda de uma faixa para a outra, da menor para a maior?",
      caption = "A UA é a réplica; UAs da mesma faixa devem estar espalhadas. O desenho não comprova independência nem causalidade.") +
    ggplot2::theme_void(base_size = 12) + ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 15),
      plot.subtitle = ggplot2::element_text(size = 10, margin = ggplot2::margin(b = 12)),
      plot.caption = ggplot2::element_text(hjust = 0, size = 10, margin = ggplot2::margin(t = 12)),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.margin = ggplot2::margin(12, 12, 12, 12))
}

# Infográfico do planejamento: grupos, mesmas UAs nas visitas e registro.
# Os símbolos são unidades previstas, não resultados ou trajetórias simuladas.
desenhar_plano_longitudinal <- function(coleta, fator, unidade, momentos,
    medidas, meta_final, perda, janela, linha_base = TRUE, relogio = "comum") {
  grupos <- unique(coleta[[fator]])
  centros <- 4.6 + rev(seq_along(grupos) - 1) * 1.5
  topo <- max(centros) + 1.3
  xs <- seq(4.8, 14.6, length.out = length(momentos))
  largura <- min(2.35, 9.8 / length(momentos) * 0.85)
  cores <- rep(c("#2E7D8F", "#0F3B5F", "#62B6B7"), length.out = length(grupos))
  quebra <- function(x, largura = 28) paste(strwrap(x, width = largura), collapse = "\n")
  p <- ggplot2::ggplot()
  texto <- function(x, y, rotulo, tamanho = 3.5, cor = "#0F3B5F", negrito = FALSE) {
    p <<- p + ggplot2::annotate("text", x = x, y = y, label = rotulo,
      size = tamanho, colour = cor, fontface = if (negrito) "bold" else "plain", lineheight = 1.05)
  }
  caixa <- function(xmin, xmax, ymin, ymax, fundo, borda = NA) {
    p <<- p + ggplot2::annotate("rect", xmin = xmin, xmax = xmax,
      ymin = ymin, ymax = ymax, fill = fundo, colour = borda, linewidth = 0.4)
  }
  seta <- function(x, xend, y, cor = "#62B6B7") {
    p <<- p + ggplot2::annotate("segment", x = x, xend = xend, y = y, yend = y,
      colour = cor, linewidth = 0.6, arrow = grid::arrow(length = grid::unit(0.10, "inches"), type = "closed"))
  }
  texto(1.55, topo, paste0("GRUPOS\n", quebra(gsub("_", " ", fator), 22)), 3.5, negrito = TRUE)
  # A mesma coleção de códigos reaparece em cada visita de cada grupo.
  for (j in seq_along(momentos)) {
    caixa(xs[j] - largura / 2, xs[j] + largura / 2, topo - 0.35, topo + 0.35,
      if (j == 1 && linha_base) "#FBEAD1" else "#CBDCE9")
    texto(xs[j], topo + 0.08, if (grepl("dias?", momentos[j])) momentos[j] else paste(momentos[j], "dias"), 3.5, negrito = TRUE)
    texto(xs[j], topo - 0.18, if (j == 1 && linha_base) "linha de base" else paste("visita", j), 2.8)
  }
  for (i in seq_along(grupos)) {
    y <- centros[i]
    ids <- unique(coleta[[unidade]][coleta[[fator]] == grupos[i]])
    n <- length(ids)
    caixa(0, 16, y - 0.68, y + 0.68, if (i %% 2) "#F1F7F8" else "#FAFCFC")
    caixa(0, 0.07, y - 0.68, y + 0.68, cores[i])
    texto(1.55, y + 0.17, quebra(grupos[i], 20), 3.7, negrito = TRUE)
    texto(1.55, y - 0.35, quebra(sprintf("%d UAs (%s)", n, gsub("_", " ", unidade)), 26), 3.1)
    for (j in seq_along(momentos)) {
      texto(xs[j], y + 0.44, sprintf("%d mesmas UAs", n), 3.0, cores[i], TRUE)
      exibidas <- min(n, 5L)
      posicoes <- if (exibidas == 1) xs[j] else seq(xs[j] - largura * 0.39,
        xs[j] + largura * 0.39, length.out = exibidas)
      w <- min(0.34, largura / (exibidas + 1))
      for (k in seq_len(exibidas)) {
        # Símbolo genérico: o nome da UA pode mudar sem mudar seu significado.
        caixa(posicoes[k] - w / 2, posicoes[k] + w / 2, y - 0.04, y + 0.13, cores[i])
        texto(posicoes[k], y - 0.39, as.character(ids[k]), 2.7, cores[i])
      }
      if (n > exibidas) texto(xs[j], y - 0.60, sprintf("+ %d UAs não desenhadas", n - exibidas), 2.5)
      if (j < length(momentos)) seta(xs[j] + largura / 2 + 0.05,
        xs[j + 1] - largura / 2 - 0.05, y + 0.03)
    }
  }
  texto(8, 3.60, "O QUE ACONTECE DENTRO DE CADA UA, EM CADA VISITA?", 3.5, negrito = TRUE)
  caixa(0.2, 4.5, 1.45, 3.25, "#CBDCE9")
  caixa(5.4, 10.2, 1.45, 3.25, "#E6F3F1")
  caixa(11.1, 15.9, 1.45, 3.25, "#FBEAD1")
  texto(2.35, 2.91, quebra(paste0("1 ", gsub("_", " ", unidade), " = 1 UA"), 28), 3.6, negrito = TRUE)
  texto(2.35, 2.12, "Código permanente\nA mesma unidade volta a ser medida", 3.1)
  texto(7.8, 2.91, sprintf("%d medidas previstas", medidas), 3.8, negrito = TRUE)
  texto(7.8, 2.12, "Resumir conforme a resposta\nEx.: altura média; sobrevivência em %\nSubamostras não são novas UAs", 3.0)
  respostas <- names(coleta)[!names(coleta) %in% c(unidade, fator, "replica", "momento",
    "data_prevista", "ordem_grupo", "ordem_visita", "data_real", "n_medidas", "status_ua", "motivo_ausencia", "observacoes")]
  texto(13.5, 2.91, "1 registro por UA × visita", 3.7, negrito = TRUE)
    # Mostrar até três nomes mantém o cartão legível; todas as colunas seguem na ficha.
  nomes_resposta <- gsub("_", " ", utils::head(respostas, 3))
  resumo_respostas <- paste(nomes_resposta, collapse = ", ")
  if (length(respostas) > 3) resumo_respostas <- paste0(resumo_respostas,
    sprintf("; + %d na ficha", length(respostas) - 3))
  texto(13.5, 2.10, quebra(paste("Respostas:", resumo_respostas), 32), 3.0)
  seta(4.6, 5.25, 2.35)
  seta(10.3, 10.95, 2.35)
  n_uas <- length(unique(coleta[[unidade]]))
  texto(8, 0.96, sprintf("%d grupos × %d UAs por grupo = %d UAs distintas  |  %d UAs × %d visitas = %d linhas na coleta",
    length(grupos), n_uas / length(grupos), n_uas, n_uas, length(momentos), nrow(coleta)), 3.6, negrito = TRUE)
  texto(8, 0.43, sprintf("Meta: %d UAs finais/grupo · Perda prevista: %g%% · Início ampliado para %d UAs/grupo",
    meta_final, perda, n_uas / length(grupos)), 3.2)
  p + ggplot2::coord_cartesian(xlim = c(-0.1, 16.1), ylim = c(0, topo + 0.55), expand = FALSE, clip = "off") +
    ggplot2::labs(title = "Longitudinal comparativo: os grupos mudam de forma diferente com o tempo?",
      subtitle = "Grupos preexistentes, sem sorteio de tratamentos. Cada símbolo representa uma UA com o mesmo código nas visitas.",
      caption = paste0(sprintf("Em cada momento: todos os grupos na janela de %d dias; ordem de visita sorteada. ", janela),
        if (relogio == "individual") "Tempo contado desde o início de cada UA." else "Tempo contado desde um início comum.",
        "\nUA perdida mantém código e motivo registrado. Linhas e subamostras não aumentam o n.",
        "\nEsquema sem escala espacial: o desenho não comprova independência. UAs dentro de um ambiente não replicam ambientes.")) +
    ggplot2::theme_void(base_size = 12) + ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#0F3B5F", size = 15, hjust = 0),
      plot.subtitle = ggplot2::element_text(size = 10, margin = ggplot2::margin(b = 12)),
      plot.title.position = "plot", plot.caption = ggplot2::element_text(hjust = 0, size = 9.5, margin = ggplot2::margin(t = 10)),
      plot.margin = ggplot2::margin(12, 16, 12, 16), plot.background = ggplot2::element_rect(fill = "white", colour = NA))
}

escrever_word_transversal <- function(arquivo, pergunta, metodologia, resumo, dicionario, cuidados, coleta, esquema, longitudinal = FALSE, fonte = "Curadoria EAPA: Planejamento_03_TRANSVERSAL (setembro de 2026). Referências de apoio registradas na curadoria: Hurlbert (1984), Quinn e Keough (2002), Blainey, Krzywinski e Altman (2014) e Wickham (2014).", titulo_documento = NULL, impacto = FALSE, item = "itens") {
  # O Word é criado diretamente: este download não depende do Quarto instalado.
  doc <- officer::read_docx()
  doc <- officer::body_set_default_section(doc, officer::prop_section(
    page_size = officer::page_size(width = 8.27, height = 11.69),
    page_margins = officer::page_mar(top = 1.18, bottom = 0.79, left = 1.18, right = 0.79)))
  paragrafo <- function(texto) {
    doc <<- officer::body_add_fpar(doc, officer::fpar(
      officer::ftext(texto, officer::fp_text(font.family = "Calibri", font.size = 11)),
      fp_p = officer::fp_par(text.align = "justify", padding.bottom = 8)))
  }
  titulo <- function(texto) {
    doc <<- officer::body_add_par(doc, texto, style = "heading 1")
  }
  tabela <- function(dados) {
    ft <- flextable::flextable(dados)
    ft <- flextable::theme_booktabs(ft)
    ft <- flextable::font(ft, fontname = "Calibri", part = "all")
    ft <- flextable::fontsize(ft, size = 10, part = "all")
    ft <- flextable::bg(ft, bg = "#0F3B5F", part = "header")
    ft <- flextable::color(ft, color = "white", part = "header")
    ft <- flextable::set_table_properties(ft, layout = "autofit", width = 1)
    doc <<- flextable::body_add_flextable(doc, ft)
  }
  doc <- officer::body_add_fpar(doc, officer::fpar(officer::ftext(
    if (!is.null(titulo_documento)) titulo_documento else if (longitudinal) "Planejamento longitudinal comparativo" else "Planejamento — Transversal comparativo", officer::fp_text(
      font.family = "Cambria", font.size = 20, bold = TRUE, color = "#0F3B5F"))))
  paragrafo("Trilha · Minuta de metodologia para revisão antes da coleta")
  titulo("Pergunta do estudo")
  paragrafo(pergunta)
  titulo("Material e métodos previstos")
  for (p in strsplit(metodologia, "\n\n", fixed = TRUE)[[1]]) paragrafo(p)
  titulo("Distribuição prevista das unidades amostrais")
  tabela(resumo)
  if (impacto) paragrafo(sprintf("Total previsto: %d sítios e %d linhas de coleta (sítio × campanha × subamostra). Essas contagens não demonstram independência nem representam um cálculo de tamanho amostral.", sum(resumo$UAs_iniciais), sum(resumo$Linhas))) else if (longitudinal) paragrafo(sprintf("Total previsto: %d UAs iniciais e %d linhas de coleta (UA × momento).", sum(resumo$UAs_iniciais), sum(resumo$Linhas))) else paragrafo(sprintf("Total previsto: %d UAs e %d unidades físicas (%s). Essas quantidades descrevem o plano informado; não representam um cálculo de tamanho amostral nem um sorteio realizado.", sum(resumo$UAs), sum(resumo[["Itens previstos"]]), item))
  # Cada quebra encerra a seção anterior. O restante volta ao retrato padrão.
  secao <- function(horizontal = FALSE) officer::block_section(officer::prop_section(
    page_size = officer::page_size(width = 8.27, height = 11.69,
      orient = if (horizontal) "landscape" else "portrait"),
    page_margins = officer::page_mar(top = 0.79, bottom = 0.79, left = 0.79, right = 0.79),
    type = "nextPage"))
  doc <- officer::body_end_block_section(doc, secao())
  titulo("Esquema do delineamento")
  imagem <- tempfile(fileext = ".png")
  on.exit(unlink(imagem), add = TRUE)
  ggplot2::ggsave(imagem, esquema, width = 10, height = 6.1, dpi = 180, bg = "white")
  doc <- officer::body_add_img(doc, imagem, width = 9.7, height = 5.917, style = "centered")
  doc <- officer::body_end_block_section(doc, secao(TRUE))
  titulo("Planilha de coleta — primeiras linhas")
  paragrafo(sprintf(if (impacto) "Prévia das primeiras %d de %d linhas (sítio × campanha × subamostra). As respostas ficam vazias; o dicionário explica todas as colunas." else if (longitudinal) "Prévia das primeiras %d de %d linhas (UA × momento). As respostas ficam vazias; o dicionário explica todas as colunas." else "Prévia das primeiras %d de %d UAs. As células de resposta estão vazias para preenchimento após a coleta; todas as variáveis da planilha aparecem abaixo.", min(8L, nrow(coleta)), nrow(coleta)))
  previa <- flextable::flextable(utils::head(coleta, 8))
  previa <- flextable::theme_booktabs(previa)
  previa <- flextable::font(previa, fontname = "Calibri", part = "all")
  previa <- flextable::fontsize(previa, size = 8, part = "all")
  previa <- flextable::bg(previa, bg = "#0F3B5F", part = "header")
  previa <- flextable::color(previa, color = "white", part = "header")
  previa <- flextable::width(previa, width = 9.7 / ncol(coleta))
  previa <- flextable::set_table_properties(previa, layout = "fixed", width = 1)
  doc <- flextable::body_add_flextable(doc, previa)
  doc <- officer::body_end_block_section(doc, secao(TRUE))
  titulo("Variáveis e registro da coleta")
  tabela(dicionario[, c("coluna", "unidade", "descricao")])
  titulo("Cuidados e pontos a conferir")
  for (p in cuidados) paragrafo(p)
  titulo("Base de curadoria")
  paragrafo(fonte)
  print(doc, target = arquivo)
  invisible(arquivo)
}

# ---- INTERFACE DO MÓDULO -----------------------------------------------------

obs_planejamento_colunas_ui <- function(esquerda, direita) {
  shiny::div(class = "obs-planejamento-grade", esquerda, direita)
}

# Componentes de planejamento: conteúdo específico fica nos módulos.
obs_ajuda_ui <- function(titulo, ...) {
  shiny::tags$details(class = "obs-ajuda", shiny::tags$summary(titulo),
    shiny::div(class = "obs-ajuda-conteudo", ...))
}

obs_bloco_ui <- function(titulo, ..., orientacao = NULL) {
  shiny::tags$section(class = "obs-card-interno obs-bloco",
    shiny::h5(titulo),
    if (!is.null(orientacao)) shiny::p(class = "small text-muted", orientacao), ...)
}

obs_sintese_ui <- function(...) shiny::div(class = "obs-sintese small", ...)

obs_abas_ui <- function(..., id, principal = FALSE) {
  construtor <- if (principal) bslib::navset_card_tab else bslib::navset_tab
  htmltools::tagAppendAttributes(construtor(..., id = id),
    class = if (principal) "obs-abas-principais" else "obs-abas-secundarias")
}

obs_transversal_tipo_ui <- function(ns) {
  shiny::div(class = "obs-variante",
    shiny::div(class = "obs-variante-modulo", "Delineamento observacional · Transversal comparativo"),
    shiny::selectInput(ns("tipo_transversal"), "Qual é o seu desenho?",
      choices = stats::setNames(names(variantes_transversal()),
        vapply(variantes_transversal(), function(v) v$rotulo, character(1))),
      selected = "um_fator", selectize = FALSE, width = "100%"),
    shiny::div(class = "obs-transversal-intro",
      shiny::uiOutput(ns("variante_esquema")),
      shiny::div(shiny::p(shiny::strong("O que compara")),
        shiny::uiOutput(ns("transversal_compara")),
        shiny::p(shiny::strong("Exemplo")), shiny::uiOutput(ns("transversal_exemplo")),
        shiny::p(shiny::strong("Como começar")),
        shiny::p("Preencha Definições, confira o Desenho e gere as Tabelas de coleta."))),
    obs_ajuda_ui("Entenda a unidade amostral e o pool",
      shiny::p("Uma linha da planilha representa uma unidade amostral (UA). Uma amostra composta, ou pool, reúne fisicamente vários itens em uma única UA; uma média de medidas não é um pool."),
      shiny::p(class = "mb-0", "Exemplos de pool: tecidos de vários peixes reunidos para ter massa suficiente numa análise, ou volumes de água de várias garrafas misturados numa só amostra. A composição e as contribuições de massa ou volume precisam ser definidas no protocolo.")))
}

obs_impacto_tipo_ui <- function(ns) {
  variantes <- variantes_impacto()
  shiny::tagList(
    shiny::div(class = "obs-etapa-intro",
      shiny::h2(class = "h5", "Escolha a estrutura do estudo"),
      shiny::p("Um guia inicial para organizar a coleta e reconhecer decisões que precisam de revisão.")),
    shiny::div(class = "obs-impacto-alternativas",
      lapply(names(variantes), function(id) obs_bloco_ui(variantes[[id]]$rotulo,
        shiny::HTML(variantes[[id]]$esquema),
        shiny::p(variantes[[id]]$guia),
        shiny::p(class = "small text-muted mb-0", limite_impacto(id))))),
    obs_sintese_ui(
      shiny::selectInput(ns("tipo_impacto"), "Qual estrutura você vai planejar?",
        choices = stats::setNames(names(variantes), vapply(variantes, function(v) v$rotulo, character(1))),
        selected = "baci", selectize = FALSE, width = "100%"),
      shiny::p(class = "mb-0", "Registre as decisões em Definições; veja a organização em Desenho; confira a planilha em Tabelas de coleta e revise escolhas e pendências em Resumo.")),
    obs_ajuda_ui("Entenda as diferenças", obs_apresentacao_ui("impacto", catalogo_delineamentos_observacionais()$impacto)),
    shiny::p(class = "small text-muted mt-3 mb-0", "As análises previstas ficam em Definições → Modelo e cuidados. O preenchimento não valida cientificamente o plano."))
}

mod_planejamento_observacional_ui <- function(id, tipo, variaveis_ui = NULL) {
  ns <- shiny::NS(id)
  tipo_resolvido <- if (tipo %in% c("transversal", "comparativo")) "transversal_comparativo" else tipo
  definicao <- catalogo_delineamentos_observacionais()[[tipo_resolvido]]
  if (is.null(definicao)) stop("Delineamento observacional desconhecido.", call. = FALSE)

  estilo <- shiny::tags$style(shiny::HTML("
    .obs-estudio .card, .obs-estudio .card-body, .obs-estudio .tab-content, .obs-estudio .tab-pane {
      overflow: visible !important; height: auto !important; min-height: 0; }
    .obs-estudio .card-body { display: block !important; padding: 16px 18px; }
    .obs-tipo-colunas {
      display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
      gap: 24px; align-items: start;
    }
    .obs-tipo-colunas > * { min-width: 0; }
    .obs-apresentacao { max-width: 75ch; line-height: 1.5; }
    .obs-apresentacao h2 { margin: 0 0 10px; color: #0F3B5F; }
    .obs-apresentacao h3 { margin: 16px 0 8px; font-weight: 700; }
    .obs-apresentacao li { margin-bottom: 8px; }
    .obs-apresentacao-revisao { color: #3d4b53; margin-bottom: 0; }
    @media (max-width: 991px) {
      .obs-tipo-colunas { grid-template-columns: minmax(0, 1fr); gap: 16px; }
    }
    .obs-coluna-bloco { display: flex; flex-direction: column; gap: 12px; }
    /* Impacto e transversal compartilham a grade, com altura natural. */
    .obs-planejamento-grade {
      display: grid; grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 16px; align-items: start;
    }
    .obs-planejamento-grade > * { min-width: 0; }
    .obs-estudio-impacto .obs-coluna-bloco { gap: 10px; }
    .obs-estudio-impacto .obs-card-interno { padding: 10px 12px; }
    .obs-estudio-impacto .obs-card-interno h5 { margin: 0 0 8px; }
    .obs-estudio-impacto .obs-card-interno p { margin-bottom: 8px; }
    .obs-estudio-transversal .obs-coluna-bloco { gap: 10px; }
    .obs-estudio-transversal .obs-card-interno { padding: 10px 12px; }
    .obs-estudio-transversal .obs-card-interno h5 {
      background: #cbdce9; padding: 8px 10px; border-radius: 4px; margin: 0 0 8px;
    }
    .obs-estudio-transversal .obs-card-interno p { margin-bottom: 8px; }
    .obs-estudio-transversal .obs-coluna-definicoes { align-self: start; width: 100%; }
    .obs-estudio-transversal .obs-coluna-definicoes > .obs-card-interno { flex: none; }
    .obs-estudio-transversal .obs-fator-niveis { margin-top: 0; }
    .obs-metodologia-duas-colunas {
      column-count: 2; column-gap: 24px; column-rule: 1px solid #d7e2e6;
    }
    .obs-metodologia-duas-colunas p { break-inside: avoid; }
    .obs-texto-metodo {
      font-family: Georgia, serif; line-height: 1.45; font-size: 0.95rem; color: #212529;
    }
    .obs-transversal-intro { display: grid; grid-template-columns: 150px minmax(0,1fr); gap: 24px; align-items: start; margin-top: 16px; }
    .obs-transversal-intro svg { max-width: 100%; }
    .obs-transversal-intro p { margin-bottom: 6px; }
    .obs-transversal-intro p:has(strong) { margin-top: 12px; color: #0F3B5F; }
    .obs-transversal-intro p:first-child { margin-top: 0; }
    .obs-transversal-metodo { max-width: 95ch; font-family: inherit; line-height: 1.55; }
    .obs-transversal-metodo p { margin: 14px 0; }
    .obs-transversal-metodo strong { display: block; color: #0F3B5F; margin-bottom: 3px; }
    .obs-transversal-acoes { display: flex; gap: 8px; flex-wrap: wrap; margin-top: 10px; }
    .obs-transversal .obs-amostra-tabela { table-layout: auto; }
    .obs-transversal .obs-amostra-tabela td { vertical-align: middle; }
    .obs-transversal .obs-amostra-tabela .shiny-input-container { margin-bottom: 0; }
    .obs-transversal .obs-var-linha { background: transparent !important; }
    .obs-transversal .obs-nota { color: #617586; font-size: .88rem; margin: 10px 0 0; }
    .obs-transversal .obs-metodo-topo { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
    .obs-transversal .obs-modelo-cuidados li { margin-bottom: 10px; }
    .obs-transversal .obs-tabela-local { max-width: 100%; overflow-x: auto; }
    .obs-transversal { container-type: inline-size; }
    @container (max-width: 760px) { .obs-transversal .obs-planejamento-grade { grid-template-columns: minmax(0,1fr); } }
    @media (max-width: 600px) { .obs-transversal-intro { grid-template-columns: 1fr; gap: 10px; } }
    @media (max-width: 767px) {
      .obs-planejamento-grade { grid-template-columns: minmax(0, 1fr); }
      .obs-metodologia-duas-colunas { column-count: 1; }
    }
    .obs-ajuda { border-top: 1px solid #e2e9ed; margin-top: 12px; padding-top: 10px; }
    .obs-ajuda summary { cursor: pointer; color: #0F3B5F; font-weight: 600; }
    .obs-ajuda summary:focus-visible { outline: 2px solid #2E7D8F; outline-offset: 4px; }
    .obs-ajuda-conteudo { padding-top: 10px; }
    .obs-sintese { background: #f3f7f9; border-left: 3px solid #2E7D8F; border-radius: 6px; padding: 12px 14px; }
    .obs-pendencias { margin: 8px 0; padding-left: 20px; }
    .obs-impacto-alternativas { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; margin-bottom: 16px; }
    .obs-impacto-alternativas svg { display: block; margin: 8px auto; max-width: 100%; }
    .obs-etapa-intro { margin-bottom: 16px; color: #0F3B5F; }
    .obs-abas-principais > .card-header > .nav > li > a { font-weight: 700; padding: 12px 18px; }
    .obs-abas-principais > .card-header > .nav > li > a.active { border-bottom: 3px solid #2E7D8F; }
    .obs-abas-secundarias > .nav { gap: 4px; padding: 4px 0 10px; border-bottom: 1px solid #e2e9ed; }
    .obs-abas-secundarias > .nav > li > a { border: 0; border-radius: 5px; color: #425b6a; font-size: .92rem; padding: 8px 12px; }
    .obs-abas-secundarias > .nav > li > a.active { background: #edf4f6; color: #0F3B5F; font-weight: 700; box-shadow: inset 0 -2px #2E7D8F; }
    .obs-estudio-impacto .obs-texto-metodo { font-family: inherit; font-size: .95rem; line-height: 1.55; }
    .obs-estudio-impacto { container-type: inline-size; }
    .obs-impacto-indicadores { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 10px; margin: 14px 0 18px; }
    .obs-impacto-indicador { background: #f3f7f9; border: 1px solid #dbe5e8; border-radius: 7px; padding: 10px 12px; }
    .obs-impacto-indicador strong { display: block; font-size: 1.45rem; line-height: 1.2; color: #0F3B5F; }
    .obs-impacto-indicador span { display: block; font-size: .82rem; margin-top: 4px; color: #4e6471; }
    .obs-impacto-tabela-scroll { width: 100%; overflow-x: auto; margin-bottom: 10px; }
    .obs-impacto-tabela-scroll table { width: 100% !important; min-width: 680px; table-layout: fixed; margin-bottom: 0; }
    .obs-impacto-tabela-scroll :is(th, td) { white-space: normal; overflow-wrap: anywhere; vertical-align: middle; padding: 9px 10px; }
    .obs-impacto-tabela-scroll th { font-weight: 600; font-size: .86rem; line-height: 1.35; }
    .obs-impacto-tabela-scroll th:first-child { width: 18%; }
    .obs-impacto-tabela-scroll tr:last-child { font-weight: 600; background: #edf3f6; }
    .obs-impacto-nota { font-size: .85rem; color: #4e6471; margin: 10px 0 18px; }
    .obs-impacto-pendencias-lista { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 4px 24px; padding-left: 20px; margin: 8px 0 12px; }
    .obs-impacto-opcional { border-top: 1px solid #e2e9ed; padding-top: 8px; margin: 8px 0 0; font-size: .85rem; color: #617582; }
    .obs-impacto-exportacoes { display: flex; gap: 12px; border-top: 1px solid #dbe5e8; margin-top: 18px; padding-top: 16px; }
    .obs-estudio-impacto .obs-impacto-exportacoes .btn { display: inline-flex; align-items: center; justify-content: center; gap: 6px; min-height: 42px; padding: 10px 16px; color: #fff !important; font-weight: 600; white-space: normal; text-align: center; border: 0; background-image: none; }
    .obs-estudio-impacto .obs-impacto-exportacoes .btn-success { background: #237744; }
    .obs-estudio-impacto .obs-impacto-exportacoes .btn-primary { background: #155d9a; }
    .obs-estudio-impacto .obs-impacto-exportacoes .btn-success:hover { background: #195b33; }
    .obs-estudio-impacto .obs-impacto-exportacoes .btn-primary:hover { background: #104b7d; }
    @container (max-width: 780px) {
      .obs-estudio-impacto .obs-planejamento-grade { grid-template-columns: minmax(0, 1fr); }
      .obs-impacto-indicadores { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .obs-impacto-pendencias-lista { grid-template-columns: minmax(0, 1fr); }
    }
    @container (max-width: 540px) { .obs-impacto-exportacoes { flex-direction: column; } }
    .obs-estudio-impacto .obs-impacto-coluna h5 { background: transparent; padding: 0 0 8px; border-bottom: 1px solid #e2e9ed; }
    .obs-estudio-impacto .obs-impacto-coluna > .obs-card-interno + .obs-card-interno { border-top: 1px solid #e2e9ed; border-radius: 0; }
    .obs-estudio-impacto .obs-variante-analises label { font-size: .92rem; }
    .obs-estudio-impacto .shiny-input-container { margin-bottom: 12px; }
    .obs-estudio-impacto textarea { min-height: 70px; }
    .obs-areas-tabela { width: 100%; table-layout: fixed; margin-bottom: 8px; }
    .obs-areas-tabela th { font-size: .82rem; font-weight: 600; vertical-align: bottom; padding: 6px; }
    .obs-areas-tabela td { padding: 6px; vertical-align: middle; border-top: 1px solid #e2e9ed; }
    .obs-areas-tabela th:first-child { width: 43%; }
    .obs-areas-tabela th:nth-child(2) { width: 20%; }
    .obs-areas-tabela th:last-child { width: 37%; }
    .obs-areas-tabela .shiny-input-container { width: 100% !important; margin: 0 !important; }
    .obs-areas-tabela input { padding: 5px 7px; min-width: 0; font-size: .9rem; }
    .obs-area-quantidade { display: flex; gap: 4px; align-items: center; }
    .obs-area-quantidade > .shiny-input-container { flex: 1; min-width: 0; }
    .obs-area-remover { color: #596d77; padding: 3px 5px; border: 0; background: transparent; font-size: 1.1rem; }
    .obs-area-remover:hover, .obs-area-remover:focus-visible { background: #fff0e9; color: #9a3d29; }
    .obs-area-papel { display: block; font-size: .75rem; color: #617582; margin-top: 3px; }
    .obs-estudio-impacto .obs-adicionar-area { background: transparent !important; color: #0F3B5F !important; border: 1px solid #b8cbd3; box-shadow: none; }
    .obs-estudio-impacto .obs-adicionar-area:hover { background: #edf4f6 !important; }
    .obs-areas-erro:empty { display: none; }
    .obs-estudio-impacto .obs-card-interno { box-shadow: none; }
    .obs-estudio-impacto .obs-etapa-intro h2, .obs-estudio-impacto h6 { color: #0F3B5F; }
    .obs-estudio-impacto .obs-cuidados-impacto .alert { background: #f3f7f9; border-color: #dbe5e8; }
    @media (max-width: 767px) { .obs-impacto-alternativas { grid-template-columns: 1fr; } }
    .obs-impacto-coluna {
      border: 1px solid #dbe5e8;
      border-radius: 10px;
      align-self: start;
      width: 100%;
      min-width: 0;
      flex: none;
    }
    .obs-impacto-coluna > .obs-card-interno { border: 0; box-shadow: none; }
    .obs-impacto-coluna .shiny-input-container { width: 100%; min-width: 0; }
    .obs-impacto-coluna h5 {
      background: #cbdce9; padding: 8px 10px; border-radius: 4px;
    }
    .obs-modelos-impacto pre {
      white-space: pre-wrap; overflow-wrap: anywhere;
      font-size: 0.9rem; line-height: 1.35; padding: 8px 10px; margin-bottom: 6px;
    }
    .obs-modelos-impacto pre code { padding: 0; font-size: inherit; line-height: inherit; }
    .obs-modelos-impacto .obs-modelo-caso {
      border-top: 1px solid #dbe5e8; padding-top: 6px; margin-top: 6px;
    }
    .obs-modelos-impacto h6 { color: #0F3B5F; font-weight: 700; }
    .obs-modelos-impacto p, .obs-cuidados-impacto p { margin-bottom: 6px; }
    .obs-cuidados-impacto li { margin-bottom: 6px; }
    .obs-cuidados-impacto .alert { padding: 10px 12px; margin-bottom: 12px; }
    .obs-gradiente-coluna {
      border: 2px solid #7895ad;
      border-radius: 10px;
      align-self: stretch;
    }
    .obs-gradiente-coluna > .obs-card-interno {
      border: 0;
      box-shadow: none;
    }
    .obs-card-interno {
      background: #ffffff;
      border: 1px solid #dbe5e8;
      border-radius: 10px;
      padding: 14px 16px;
      box-shadow: 0 1px 3px rgba(15, 59, 95, 0.03);
    }
    .obs-card-interno h5 {
      color: #0F3B5F;
      font-size: 0.95rem;
      font-weight: 700;
      margin-bottom: 8px;
    }
    .obs-coluna-definicoes {
      align-self: stretch;
      min-width: 0;
    }
    .obs-coluna-definicoes > .obs-card-interno {
      border: 2px solid #7895ad;
      flex: 1;
    }
    .obs-amostra-tabela { width: 100%; table-layout: fixed; }
    .obs-amostra-tabela th, .obs-amostra-tabela td {
      padding: 8px; border: 1px solid #dbe5e8; vertical-align: middle;
    }
    .obs-amostra-tabela th { background: #cbdce9; color: #0F3B5F; }
    .obs-amostra-tabela .shiny-input-container { margin-bottom: 0; }
    .obs-estacoes-tabela td { padding: 3px 8px; }
    .obs-estacoes-tabela .form-control {
      height: 28px; min-height: 28px; padding: 2px 8px;
    }
    .obs-fator-niveis {
      margin-top: 16px; padding: 0; background: transparent;
    }
    .obs-coluna-definicoes h5 {
      background: #cbdce9; padding: 8px 10px;
      border-radius: 4px; font-size: 0.9rem;
    }
    .obs-coluna-definicoes .alert,
    .obs-coluna-definicoes .obs-var-linha {
      background: #ffffff !important;
    }
    @media (max-width: 767px) {
      .obs-coluna-definicoes { min-height: 0; }
    }
    /* Variante compacta da coluna 1: rótulos e margens apertados para ganhar
       espaço vertical sem mudar o contrato dos inputs. */
    .obs-estudio .obs-apertado .shiny-input-container { margin-bottom: 6px; }
    .obs-estudio .obs-apertado .control-label { font-size: 0.83rem; margin-bottom: 2px; }
    .obs-estudio .obs-apertado .form-control { padding: 3px 8px; font-size: 0.87rem; height: auto; }
    .obs-estudio .obs-apertado .shiny-input-radiogroup .radio { margin: 1px 0; }
    .obs-estudio .obs-apertado .shiny-input-radiogroup .radio label { font-size: 0.86rem; }
    .obs-grad-col { display: block; min-width: 0; }
    .obs-grad-col .obs-card-interno, .obs-grad-col > .shiny-panel-conditional > .obs-card-interno { margin-bottom: 8px; padding: 8px 12px; }
    .obs-grad-col .shiny-input-container { margin-bottom: 4px; }
    .obs-grad-col .obs-card-interno h5 { margin-bottom: 6px; }
    .obs-grad-col .shiny-input-radiogroup { margin-bottom: 2px; }
    .obs-grad-col .obs-var-linha { margin-bottom: 2px; }
    .obs-grad-pool .obs-card-interno { margin-bottom: 0; }
    .obs-pool-grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(130px, 1fr));
      gap: 10px;
      margin-top: 8px;
    }
    .obs-botoes-exportacao .btn {
      font-weight: 600;
      font-size: 0.88rem;
      padding: 8px 12px;
    }
    .obs-resumo-downloads {
      display: flex; flex-direction: column; gap: 24px;
      width: 100%; max-width: 410px; margin: 8px auto 0;
    }
    .obs-resumo-downloads .btn {
      width: 100%; min-width: 0; white-space: normal;
      font-size: 0.82rem; font-weight: 600; padding: 5px 10px;
    }
    .obs-cuidados-longitudinal ul {
      column-count: 1; padding-left: 20px; margin-bottom: 0; font-size: .92rem;
    }
    .obs-cuidados-longitudinal li { break-inside: avoid; margin-bottom: 6px; line-height: 1.45; }
    .obs-modelo-longitudinal code { font-size: 0.9rem; white-space: pre-wrap; overflow-wrap: anywhere; }
    .obs-modelo-longitudinal .obs-parametros { line-height: 1.4; margin-top: 8px; }
    @media (max-width: 767px) { .obs-cuidados-longitudinal ul { column-count: 1; } }
    .obs-resumo-grade {
      display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
      gap: 32px; align-items: start;
    }
    @media (max-width: 700px) {
      .obs-resumo-grade { grid-template-columns: 1fr; }
    }
    /* Linhas compactas das variáveis de resposta: uma embaixo da outra, sem respiro extra */
    .obs-var-cab {
      display: flex; align-items: center; gap: 8px;
      padding: 0 8px; margin-bottom: 2px;
    }
    .obs-var-linha {
      display: flex; align-items: center; gap: 8px;
      padding: 3px 8px; margin-bottom: 4px;
    }
    .obs-var-linha .shiny-input-container { margin-bottom: 0 !important; width: 100%; }
    .obs-var-linha .form-control { padding: 2px 8px; font-size: 0.85rem; height: auto; }
    .obs-var-rotulo {
      min-width: 16px; text-align: right;
      font-weight: 700; font-size: 0.85rem; color: #0F3B5F;
    }
    /* Paginação e contador da tabela tidy encostados na tabela, sem respiro extra */
    .obs-estudio .dataTables_wrapper table.dataTable { margin-bottom: 0 !important; }
    .obs-estudio .dataTables_wrapper .dataTables_info { padding-top: 2px !important; }
    .obs-estudio .dataTables_wrapper .dataTables_paginate {
      margin-top: 0 !important; padding-top: 0 !important;
    }
    .obs-estudio .dataTables_wrapper > .row:last-child { margin-top: 0 !important; }
  "))

  if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal")) {
    comparativo_pergunta_ui <- if (tipo_resolvido == "transversal_comparativo") shiny::textAreaInput(
      ns("pergunta"), "Pergunta do estudo:",
      value = "A variável de resposta difere entre os grupos comparados?",
      placeholder = "Ex.: Como a composição lipídica varia entre espécies de peixes?",
      rows = 2, width = "100%"
    ) else shiny::textInput(
      ns("pergunta"), "Pergunta do estudo:",
      value = if (tipo_resolvido == "longitudinal") "O crescimento e a sobrevivência das ostras seguem trajetórias diferentes nos três estuários?" else "Qual a composição lipídica das bexigas natatórias entre espécies de peixes?",
      placeholder = "O que você deseja responder com este estudo?",
      width = "100%"
    )
    # No transversal, "categorias de ambientes" é uma variante própria (aba Tipo);
    # aqui ficam só as comparações em que a UA é medida dentro do próprio nível.
    comparativo_ambiente_ui <- if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
      condition = sprintf("input['%s'] && input['%s'] != 'sitios_categorias'", ns("contexto_ambiental"), ns("tipo_transversal")),
      shiny::selectInput(ns("comparacao_ambiental"), "Comparação ambiental (opcional):",
        choices = c("Não se aplica" = "na",
          "Faixas de um mesmo sistema (ex.: estuário interno, externo e costa)" = "faixas",
          "Ambientes específicos escolhidos (ex.: três estuários)" = "especificos"),
        selected = "na", width = "100%")) else shiny::selectInput(ns("comparacao_ambiental"), "Comparação ambiental (opcional):",
      choices = c("Não se aplica" = "na",
        "Faixas de um mesmo sistema (ex.: estuário interno, externo e costa)" = "faixas",
        "Ambientes específicos escolhidos (ex.: três estuários)" = "especificos",
        "Categorias de ambientes (ex.: reservatórios eutrofizados e pouco eutrofizados)" = "categorias"),
      selected = "na", width = "100%")
    comparativo_local_ui <- shiny::textInput(ns("local_periodo"), "Local e período previstos:", placeholder = "Onde e em qual recorte temporal ocorrerá a coleta?", width = "100%")
    comparativo_criterios_ui <- shiny::textAreaInput(ns("criterios_coleta"), "Critérios de seleção e composição das UAs:",
      placeholder = if (tipo_resolvido == "longitudinal") "Defina elegibilidade, origem e seleção das mesmas UAs que serão acompanhadas." else "Defina elegibilidade, janela biométrica, lotes e seleção dos indivíduos. Se houver pool, descreva sua formação.", rows = 3, width = "100%")
    comparativo_procedimentos_ui <- shiny::textAreaInput(ns("procedimentos_coleta"), "Procedimentos de coleta e medição:",
      placeholder = if (tipo_resolvido == "longitudinal") "Descreva identificação permanente, biometria, horário, maré e protocolo entre visitas." else "Descreva identificação, conservação, preparo, ensaios e unidades de medida.", rows = 3, width = "100%")
    comparativo_grupos_ui <- shiny::div(class = if (tipo_resolvido == "transversal_comparativo") "obs-fator-niveis" else NULL,
      if (tipo_resolvido == "transversal_comparativo") shiny::h5(shiny::icon("tags"), " 2. Fatores e grupos"),
      shiny::textInput(
        ns("fator_nome"), if (tipo_resolvido == "transversal_comparativo") "Fator de comparação:" else "Nome do fator ou categoria:",
        value = if (tipo_resolvido == "longitudinal") "estuario" else "grupo",
        placeholder = "Ex.: especie, sexo, local, estagio",
        width = "100%"
      ),
      shiny::textInput(
        ns("fator_niveis"), if (tipo_resolvido == "transversal_comparativo") "Categorias ou níveis (separados por vírgula):" else "Níveis ou grupos (separados por vírgula):",
        value = if (tipo_resolvido == "transversal_comparativo") "Grupo A, Grupo B, Grupo C" else if (tipo_resolvido == "longitudinal") "Caeté, Emboraí Velho, Quatipuru" else "Tambaqui, Gurijuba, Pescada Amarela, Pargo, Camurupim",
        placeholder = if (tipo_resolvido == "transversal_comparativo") "Ex.: Tambaqui, Gurijuba, Pescada-amarela (espécies) ou Macho, Fêmea (sexos)" else "Ex.: Tambaqui, Gurijuba, Pescada Amarela",
        width = "100%"
      ),
      # O segundo fator aparece nas variantes "Dois fatores" e "Tempo como fator".
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'dois_fatores'", ns("tipo_transversal")),
        shiny::textInput(ns("fator2_nome"), "Segundo fator de comparação:", value = "fator2", placeholder = "Ex.: sexo, local, estagio", width = "100%"),
        shiny::textInput(ns("fator2_niveis"), "Grupos do segundo fator (separados por vírgula):", value = "Nível 1, Nível 2", placeholder = "Ex.: Fêmea, Macho", width = "100%"),
        shiny::p(class = "small text-muted", "Serão cruzados todos os grupos dos dois fatores. Informe o número de UAs em cada combinação em Protocolo e amostragem.")),
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'tempo_fator'", ns("tipo_transversal")),
        shiny::textInput(ns("ocasioes_transversal"), "Ocasiões ou períodos (separados por vírgula):", value = "T1, T2", width = "100%"),
        shiny::selectInput(ns("unidades_tempo"), "Quais unidades serão coletadas em cada ocasião?",
          choices = c("A definir" = "na", "Unidades diferentes em cada ocasião" = "novas", "As mesmas unidades serão acompanhadas" = "repetidas"), width = "100%"),
        shiny::uiOutput(ns("aviso_tempo_transversal"))),
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
        shiny::p(class = "small text-muted", "Cada sítio será uma UA vinculada à sua categoria. Identifique os sítios e suas quantidades em Protocolo e amostragem."))
    )
  }

  definicoes_colunas <- list(

            # COLUNA 1: Delineamento
            shiny::div(class = if (tipo_resolvido == "impacto") "obs-coluna-bloco obs-impacto-coluna obs-apertado" else if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal")) "obs-coluna-bloco obs-coluna-definicoes" else if (tipo_resolvido == "gradiente") "obs-coluna-bloco obs-gradiente-coluna" else "obs-coluna-bloco",
              # No estudo de gradiente o eixo é contínuo: no lugar de fator e
              # níveis entram a variável do gradiente e as estações da faixa.
              if (identical(tipo_resolvido, "gradiente")) {
                shiny::tagList(
                  shiny::div(class = "obs-card-interno obs-apertado",
                    shiny::h5(shiny::icon("water"), " 1. Definição do gradiente"),
                    shiny::p(class = "small text-muted", "Orientação inicial: este painel organiza um plano indicativo. Confirme o delineamento, o esforço e os procedimentos na literatura do ambiente e da resposta estudados antes da coleta."),
                    # Pergunta do estudo, já com um exemplo de gradiente.
                    shiny::textInput(
                      ns("pergunta"), "Pergunta do estudo:",
                      value = "A abundância do caranguejo diminui com a distância do manguezal?",
                      placeholder = "O que você deseja responder com este estudo?",
                      width = "100%"
                    ),
                    # Variável e unidade dividem a mesma linha: a unidade é
                    # curta e não precisa de uma linha inteira.
                    bslib::layout_columns(
                      col_widths = c(8, 4), gap = "10px",
                      # Nome da variável contínua; vira o nome da coluna na planilha.
                      shiny::textInput(
                        ns("gradiente_nome"), "Variável do gradiente (nome da coluna):",
                        value = "distancia_fonte",
                        placeholder = "Ex.: distancia_fonte, salinidade, altura_mare",
                        width = "100%"
                      ),
                      # Unidade do gradiente; vai ao dicionário e aos textos.
                      shiny::textInput(
                        ns("gradiente_unidade"), "Unidade de medida:",
                        value = "m",
                        placeholder = "Ex.: m, ‰, mg/kg",
                        width = "100%"
                      )
                    )
                  ),
                  shiny::div(class = "obs-card-interno obs-apertado",
                    shiny::h5(shiny::icon("signs-post"), " 2. Estações ao longo da faixa"),
                    # Duas formas de definir as estações; gerar espaçadas é o padrão.
                    # Rótulos curtos para não quebrar linha na coluna estreita.
                    shiny::radioButtons(
                      ns("modo_estacoes"), "Como definir os valores das estações?",
                      choices = c(
                        "Equidistantes no eixo do gradiente" = "igual",
                        "Progressão geométrica (valores positivos)" = "geometrico",
                        "Digitar valores livremente" = "livre"
                      ),
                      selected = "igual",
                      inline = FALSE
                    ),
                    # No modo gerado, a Trilha distribui os valores com seq().
                    # Início, fim e número de estações dividem uma única linha.
                    shiny::conditionalPanel(
                      condition = sprintf("input['%s'] != 'livre'", ns("modo_estacoes")),
                      bslib::layout_columns(
                        col_widths = c(4, 4, 4), gap = "10px",
                        shiny::numericInput(
                          ns("estacao_inicio"), "Início da faixa:",
                          value = 50, step = 1, width = "100%"
                        ),
                        shiny::numericInput(
                          ns("estacao_fim"), "Fim da faixa:",
                          value = 400, step = 1, width = "100%"
                        ),
                        shiny::numericInput(
                          ns("n_estacoes"), "Nº de estações:",
                          value = 8, min = 2, step = 1, width = "100%"
                        )
                      )
                    ),
                    # No modo livre, a planilha usa os valores digitados em ordem crescente.
                    shiny::conditionalPanel(
                      condition = sprintf("input['%s'] == 'livre'", ns("modo_estacoes")),
                      shiny::textInput(
                        ns("valores_livres"), "Valores das estações (separados por vírgula):",
                        value = "50, 100, 150, 200, 250, 300, 350, 400",
                        placeholder = "Ex.: 50, 100, 150, 200, 250",
                        width = "100%"
                      )
                    ),
                    # Lembretes de desenho amostral em texto pequeno.
                    shiny::p(class = "small text-muted", "Equidistante significa intervalos iguais na variável informada; só representa distância física se o eixo for distância. A progressão geométrica concentra valores perto do início positivo e precisa de justificativa ecológica."),
                    shiny::p(class = "small text-muted mb-0",
                      "Distribua as estações por toda a faixa do gradiente, e não apenas nos extremos. Espace-as para que estações vizinhas não fiquem parecidas só pela proximidade."
                    )
                  )
                )
              } else {
                shiny::tagList(
              # Delineamentos de impacto: o formulário pede a condição dos
              # sítios (impactado × referência) e, conforme o tipo, os momentos
              # antes/depois — com exemplos de ambiente, não de bancada.
              if (identical(tipo_resolvido, "impacto")) {
                shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                  shiny::h5(shiny::icon("circle-question"), " 1. Pergunta do estudo"),
                  shiny::textAreaInput(
                    ns("pergunta"), "O que você quer saber? · Essencial",
                    value = "",
                    placeholder = "Ex.: A turbidez aumentou depois da dragagem, em relação a trechos sem dragagem?",
                    rows = 3,
                    width = "100%"
                  )
                )
              } else {
              shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                shiny::h5(shiny::icon("sliders"), if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal")) " 1. Apresentação do estudo e procedimentos de coleta e medição" else " 1. Definição do Fator e Amostragem"),
                comparativo_pergunta_ui,
                if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal")) shiny::tagList(
                  comparativo_ambiente_ui,
                  obs_tipo_unidade_ui(ns),
                  comparativo_local_ui,
                  comparativo_criterios_ui,
                  comparativo_procedimentos_ui
                ),

                comparativo_grupos_ui,
                if (tipo_resolvido != "transversal_comparativo") shiny::numericInput(
                  ns("n_uas"), if (tipo_resolvido == "longitudinal") "UAs desejadas ao final por grupo:" else "Unidades amostrais (UAs / réplicas) por grupo:",
                  value = if (tipo_resolvido == "longitudinal") 4 else 5, min = 1, step = 1, width = "100%"
                )
              )
              },
              # O longitudinal acompanha unidades repetidas. No impacto,
              # as campanhas ficam na sub-aba Protocolo e calendário.
              if (identical(tipo_resolvido, "longitudinal")) {
                shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                  shiny::h5(shiny::icon("clock"), " 2. Momentos e unidade repetida"),
                  shiny::p(class = "small text-muted mb-2",
                    "Liste os momentos em que cada unidade será medida de novo. Na planilha, cada unidade aparece uma vez por momento, sempre com o mesmo identificador."
                  ),
                  shiny::textInput(
                    ns("momentos"), "Momentos ou visitas (separados por vírgula):",
                    value = "0, 60, 120, 180 dias",
                    placeholder = "Ex.: 0, 15, 30, 45 dias",
                    width = "100%"
                  ),
                  shiny::textInput(
                    ns("coluna_unidade"), "Nome da coluna do identificador da unidade:",
                    value = "mesa",
                    placeholder = "Ex.: peixe, tanque, animal",
                    width = "100%"
                  ),
                  shiny::checkboxInput(ns("linha_base"), "Primeiro momento é linha de base", TRUE),
                  shiny::radioButtons(ns("relogio"), "Referência do tempo:",
                    c("Data inicial comum" = "comum", "Dias desde o início de cada UA" = "individual")),
                  shiny::dateInput(ns("data_inicial"), "Data inicial prevista:", value = "2027-02-01"),
                  shiny::numericInput(ns("janela_dias"), "Janela de visita por momento (dias):", 3, min = 1, step = 1),
                  shiny::numericInput(ns("semente_visitas"), "Semente da ordem de visita:", 2027, min = 1, step = 1),
                  shiny::uiOutput(ns("avisos_longitudinal"))
                )
              }
                )
              }
            ),

            # COLUNA 2: Composição da UA (Pool) e, no longitudinal, os momentos
            shiny::div(class = if (tipo_resolvido == "impacto") "obs-coluna-bloco obs-impacto-coluna obs-apertado" else if (tipo_resolvido %in% c("transversal_comparativo", "gradiente", "longitudinal")) "obs-coluna-bloco obs-coluna-definicoes" else "obs-coluna-bloco",
              if (identical(tipo_resolvido, "gradiente")) {
                shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                  shiny::h5(shiny::icon("layer-group"), " 3. Composição da estação (Pool)"),
                  # Mesma regra do Transversal, com a estação como unidade amostral.
                  shiny::p(class = "small text-muted mb-2",
                    shiny::tags$b("Regra da Trilha: "),
                    "cada estação ocupa exatamente uma linha na planilha. Quando indivíduos pequenos são misturados para gerar massa de análise, essa mistura é uma amostra composta e os itens viram um número na coluna pool."
                  ),
                  shiny::uiOutput(ns("ui_pools_grupos")),
                  # No gradiente este espaço mostra o resumo do plano, porque a
                  # homogeneidade do pool não muda a análise (sempre regressão).
                  shiny::div(class = "mt-2",
                    shiny::uiOutput(ns("alerta_pool_diagnostico"))
                  )
                )
              } else if (tipo_resolvido == "impacto") {
                shiny::div(class = "obs-card-interno",
                  shiny::h5(shiny::icon("location-dot"), " 2. Sítios de coleta"),
                  shiny::p(class = "small text-muted",
                    "Sítio é cada local que você vai visitar e revisitar. Vários pontos no mesmo canal contam como um só ambiente."),
                  # No BA (antes–depois) o próprio sítio é o seu controle, então
                  # não há referência: o campo some.
                  shiny::actionLink(ns("ir_escalas"), "Editar quantidades e distribuição →", class = "small"),
                  shiny::uiOutput(ns("resumo_sitios_impacto")),
                  # Nomes técnicos das colunas: os padrões servem; só mexa se a
                  # planilha precisar de outros nomes.
                  shiny::tags$details(class = "small mt-2",
                    shiny::tags$summary("Nomes das colunas na planilha (opcional)"),
                    shiny::div(class = "mt-2",
                      shiny::textInput(ns("coluna_unidade"), "Coluna que identifica o sítio:", "sitio", width = "100%"),
                      shiny::conditionalPanel(
                        condition = variante_condicao_js(ns, "tipo_impacto", variantes_impacto(), "condicao"),
                        shiny::textInput(
                          ns("fator_nome"), "Coluna da condição (impacto ou referência):",
                          value = "situacao",
                          placeholder = "Ex.: situacao, condicao, trecho",
                          width = "100%"
                        ),
                        shiny::textInput(
                          ns("fator_niveis"), "Rótulos das condições (impacto primeiro, depois referência):",
                          value = "Impacto, Referência",
                          placeholder = "Ex.: Impacto, Referência",
                          width = "100%"
                        ))))
                )
              } else if (tipo_resolvido == "transversal_comparativo") {
                shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                  shiny::h5(shiny::icon("layer-group"), " 3. UAs e pool por categoria"),
                  shiny::textInput(ns("unidade_item"), "O que é cada item ou porção física?",
                    value = "item individual", placeholder = "Ex.: peixe individual; garrafa de água (1 L); porção de 1 kg de sedimento"),
                  shiny::p(class = "small text-muted", "Descreva a unidade física que forma cada UA. Pool conta itens ou porções misturados numa amostra composta; 1 indica uma unidade física, e não necessariamente um indivíduo. Uma média de medidas individuais é um resumo, não um pool."),
                  shiny::uiOutput(ns("ui_amostra_categorias")),
                  shiny::div(class = "mt-2", shiny::uiOutput(ns("alerta_pool_diagnostico")))
                )
              } else if (tipo_resolvido == "longitudinal") {
                shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                  shiny::h5("3. Unidade, subamostras e perdas"),
                  shiny::p(class = "small", "A UA é o que volta a ser medido: mesa, viveiro ou indivíduo marcado. As medidas internas recebem um resumo adequado por visita; isso não é pool."),
                  bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
                    shiny::numericInput(ns("n_medidas"), "Medidas por UA e visita:", 60, min = 1, step = 1, width = "100%"),
                    shiny::numericInput(ns("perda_pct"), "Perda de UAs (%):", 20, min = 0, max = 99, step = 1, width = "100%")),
                  shiny::textInput(ns("caracteristicas_base"), "Características de partida (colunas, separadas por vírgula):", "area, densidade_inicial"),
                  shiny::textInput(ns("agrupamento"), "Local ou propriedade em comum (nome da coluna):", "local_origem"),
                  shiny::p(class = "small", "Unidades no mesmo local podem compartilhar fluxo, manejo e eventos, como hipóxia ou cheia. Registre o local de cada UA; se a UA for o indivíduo marcado, registre também o viveiro."),
                  shiny::actionButton(ns("conferir_locais"), "Conferir locais das UAs", icon = shiny::icon("table"), class = "btn-outline-primary btn-sm"))
              } else {
              shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                # No impacto o número do cartão depende do tipo (CI esconde o
                # cartão de momentos), então o título é montado no servidor.
                if (identical(tipo_resolvido, "impacto")) {
                  shiny::uiOutput(ns("titulo_pool_impacto"))
                } else {
                  shiny::h5(shiny::icon("layer-group"),
                    if (identical(tipo_resolvido, "longitudinal")) " 3. Composição da Unidade Amostral (Pool)" else " 2. Composição da Unidade Amostral (Pool)")
                },
                shiny::p(class = "small text-muted mb-2",
                  shiny::tags$b("Regra da Trilha: "),
                  "cada UA ocupa exatamente uma linha na planilha. Quando indivíduos pequenos são misturados para gerar massa de análise, essa mistura é uma amostra composta e os itens viram um número na coluna pool."
                ),
                shiny::radioButtons(
                  ns("tipo_pool"), "Como os itens compõem cada UA?",
                  choices = if (tipo_resolvido == "transversal_comparativo") c(
                    "Mesmo pool em todos os grupos" = "igual",
                    "Pool diferente por grupo" = "desigual"
                  ) else c(
                    "Todos os grupos têm o mesmo pool (padrão = 1 item por UA)" = "igual",
                    "O pool varia conforme o grupo (amostras compostas desiguais)" = "desigual"
                  ),
                  selected = "igual",
                  inline = FALSE
                ),
                shiny::conditionalPanel(
                  condition = sprintf("input['%s'] == 'igual'", ns("tipo_pool")),
                  shiny::numericInput(
                    ns("pool_unico"), "Número de itens em cada UA (para todos os grupos):",
                    value = 1, min = 1, step = 1, width = "100%"
                  )
                ),
                shiny::conditionalPanel(
                  condition = sprintf("input['%s'] == 'desigual'", ns("tipo_pool")),
                  shiny::p(class = "small text-muted mb-1", "Informe a quantidade de itens agrupados em cada UA por grupo:"),
                  shiny::uiOutput(ns("ui_pools_grupos"))
                ),
                shiny::div(class = "mt-2",
                  shiny::uiOutput(ns("alerta_pool_diagnostico"))
                )
              )
              }
            ),

            # COLUNA 3: Variáveis de Resposta
            shiny::div(class = if (tipo_resolvido == "impacto") "obs-coluna-bloco obs-impacto-coluna obs-apertado" else if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal")) "obs-coluna-bloco obs-coluna-definicoes" else if (tipo_resolvido == "gradiente") "obs-coluna-bloco obs-gradiente-coluna" else "obs-coluna-bloco",
              shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
                if (identical(tipo_resolvido, "impacto")) {
                  shiny::uiOutput(ns("titulo_variaveis_impacto"))
                } else {
                  shiny::h5(shiny::icon("list-check"),
                    if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal", "gradiente")) " 4. Variáveis de Resposta" else " 3. Variáveis de Resposta")
                },
                shiny::p(class = "small text-muted mb-2",
                  if (identical(tipo_resolvido, "impacto")) "Quais medidas você fará a cada visita? Revise os nomes e unidades sugeridos: cada nome vira uma coluna vazia na planilha."
                  else "Declare as variáveis que serão medidas em laboratório ou campo para cada UA. Cada nome vira uma coluna com células vazias na planilha de coleta."
                ),
                shiny::numericInput(
                  ns("n_vars_resposta"),
                  if (tipo_resolvido == "transversal_comparativo") "Número de variáveis:" else "Quantidade de variáveis a medir:",
                  value = 2, min = 1, max = 10, step = 1, width = "150px"
                ),
                shiny::uiOutput(ns("ui_vars_resposta_campos")),
                shiny::div(class = "alert alert-light border small mt-3 mb-0",
                  style = "border-left: 4px solid #2E7D8F !important;",
                  shiny::tags$b("Atenção às réplicas analíticas: "),
                  if (identical(tipo_resolvido, "impacto")) shiny::tagList(
                    "Repetições de bancada não criam novos sítios ou linhas de coleta.",
                    obs_ajuda_ui("Como registrar essas repetições",
                      shiny::p(class = "mb-0", "Duplicatas ou triplicatas na mesma amostra medem a precisão do instrumento: registre a média, não linhas novas. Subamostras de campo são definidas em Protocolo e calendário.")))
                  else "Duplicatas ou triplicatas de bancada no mesmo extrato medem apenas a precisão instrumental e devem ser resumidas pela média antes de entrar nesta planilha. Elas não aumentam o número de UAs."
                )
              )
            )
          )

  definicoes_conteudo <- bslib::card_body(fillable = FALSE,
    # Impacto: pergunta e sítios à esquerda, variáveis à direita (1, 2, 3).
    if (tipo_resolvido == "impacto") obs_planejamento_colunas_ui(
      shiny::div(class = "obs-coluna-bloco", definicoes_colunas[[1]], definicoes_colunas[[2]]),
      definicoes_colunas[[3]]) else do.call(bslib::layout_columns,
        c(list(col_widths = c(4, 4, 4), gap = "20px"), definicoes_colunas)))

  if (tipo_resolvido == "transversal_comparativo") {
    pergunta_transversal <- bslib::card_body(fillable = FALSE,
      shiny::p(class = "obs-nota", "Os valores iniciais são exemplos ilustrativos. Substitua-os pelas decisões do seu estudo."),
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("sliders"), " 1. Pergunta do estudo"),
            comparativo_pergunta_ui),
          shiny::div(class = "obs-card-interno", comparativo_grupos_ui)),
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("3. Unidade amostral",
            shiny::p(class = "small text-muted", "Cada linha da planilha representa uma unidade amostral (UA), individual ou composta por itens misturados em um pool."),
            obs_tipo_unidade_ui(ns, transversal = TRUE),
            shiny::textInput(ns("unidade_item"), "O que é uma UA? Item ou porção física que a compõe:", value = "item individual",
              placeholder = "Ex.: peixe individual; garrafa de água (1 L); porção de 1 kg de sedimento; ponto de coleta", width = "100%"),
            shiny::conditionalPanel(condition = sprintf("input['%s'] != 'sitios_categorias'", ns("tipo_transversal")),
              shiny::checkboxInput(ns("contexto_ambiental"), "A comparação envolve ambientes ou locais", FALSE)),
            comparativo_ambiente_ui),
          obs_bloco_ui("4. Variáveis de resposta",
            shiny::p(class = "small text-muted", "Cada variável vira uma coluna vazia na coleta."),
            shiny::div(style = "display:none", shiny::numericInput(ns("n_vars_resposta"), NULL, 2, min = 1, max = 10)),
            shiny::uiOutput(ns("ui_vars_resposta_campos")),
            shiny::div(class = "obs-transversal-acoes",
              shiny::actionButton(ns("adicionar_resposta"), "Adicionar variável", icon = shiny::icon("plus"), class = "btn-outline-primary btn-sm"),
              shiny::actionButton(ns("remover_resposta"), "Remover última", icon = shiny::icon("minus"), class = "btn-outline-secondary btn-sm")),
            shiny::p(class = "obs-nota", "Repetições de bancada não aumentam o número de UAs; registre-as conforme o protocolo.")))))
    protocolo_transversal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Onde e quando", comparativo_local_ui),
          obs_bloco_ui("Seleção das unidades",
            shiny::textAreaInput(ns("criterios_coleta"), "Critérios, origem e seleção:", rows = 2,
              placeholder = "Quem pode entrar no estudo e como as UAs serão selecionadas?", width = "100%"),
            shiny::checkboxInput(ns("origem_lotes"), "Há unidades de uma mesma origem ou lote", FALSE)),
          obs_bloco_ui("Coleta e medição",
            shiny::textAreaInput(ns("procedimentos_coleta"), "Procedimentos:", rows = 2,
              placeholder = "Conservação, preparo, métodos e registro das medições.", width = "100%"),
            shiny::checkboxInput(ns("repeticoes_bancada"), "O protocolo prevê repetições de bancada", FALSE)),
          shiny::conditionalPanel(condition = sprintf("input['%s'] == 'estacao' || input['%s'] == 'sitios_categorias'", ns("tipo_unidade"), ns("tipo_transversal")),
            shiny::div(class = "obs-card-interno",
            shiny::div(class = "obs-localizacao-transversal",
              shiny::h5(shiny::icon("location-dot"), " Espaçamento e localização"),
              shiny::p(class = "small text-muted", "O espaçamento depende do contexto e do piloto; o esquema não comprova independência."),
              shiny::textInput(ns("espacamento_minimo_m"), "Distância mínima planejada entre estações (m):",
                placeholder = "A definir após o piloto", width = "100%"),
              obs_ajuda_ui("Hidrodinâmica e justificativa do espaçamento",
              shiny::textAreaInput(ns("justificativa_espacamento"), "Hidrodinâmica, estudo-piloto e justificativa do espaçamento:",
                placeholder = "Circulação, maré, conectividade e decisão a partir do piloto.", rows = 2, width = "100%")),
              obs_ajuda_ui("Escalas por grupo de organismo (valores indicativos)",
                shiny::p(class = "small", "Intercale os locais das condições em vez de afastá-las; o n do teste é o número de locais, não de subamostras. Confirme com estudo-piloto e a literatura do grupo."),
                shiny::div(class = "obs-tabela-local", shiny::tags$table(class = "obs-amostra-tabela small",
                  shiny::tags$thead(shiny::tags$tr(lapply(names(escalas_transversal_organismo), shiny::tags$th))),
                  shiny::tags$tbody(lapply(seq_len(nrow(escalas_transversal_organismo)), function(i)
                    shiny::tags$tr(lapply(escalas_transversal_organismo[i, ], shiny::tags$td))))))),
              shiny::checkboxInput(ns("registrar_coordenadas"), "Incluir coordenadas previstas de cada estação na ficha de coleta", FALSE),
              shiny::conditionalPanel(condition = sprintf("input['%s']", ns("registrar_coordenadas")),
                bslib::layout_columns(col_widths = c(7, 5), gap = "10px",
                  shiny::selectInput(ns("referencia_coordenadas"), "Sistema de referência:",
                    choices = c("WGS 84 — latitude / longitude decimal" = "WGS84"), width = "100%"),
                  shiny::numericInput(ns("precisao_gps_m"), "Precisão horizontal máxima (m):", 5, min = 1, step = 1, width = "100%"))))))),
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Quantidade e composição",
            shiny::p(class = "small text-muted", "Informe as unidades amostrais (UAs) por grupo. Cada UA gera uma linha."),
            shiny::checkboxInput(ns("amostras_compostas"), "Há amostras compostas (pool físico)", FALSE),
            shiny::div(class = "obs-tabela-local", shiny::uiOutput(ns("ui_amostra_categorias"))),
            shiny::uiOutput(ns("alerta_pool_diagnostico")),
            shiny::conditionalPanel(condition = sprintf("input['%s']", ns("amostras_compostas")),
              shiny::textAreaInput(ns("protocolo_pool"), "Como o pool será formado?", rows = 2, width = "100%",
                placeholder = "Itens elegíveis, contribuição de massa ou volume e destino de cada item.")),
            obs_ajuda_ui("Entenda a composição", shiny::p("Itens/UA = 1 representa uma unidade física; valores maiores representam itens misturados em um pool. Uma média de medições individuais não é pool. Registre separadamente tamanhos diferentes entre grupos."))),
          shiny::conditionalPanel(condition = sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            obs_bloco_ui("Sítios por categoria", shiny::p(class = "small text-muted", "Identifique um sítio por UA, separados por vírgula. Os vínculos acompanham a coleta."),
              shiny::uiOutput(ns("sitios_transversal_campos")))))))
    metodologia_transversal <- bslib::card_body(fillable = FALSE,
      shiny::div(class = "obs-card-interno",
        shiny::div(class = "obs-metodo-topo", shiny::h5("Metodologia"),
          shiny::tags$button(type = "button", class = "btn btn-outline-primary btn-sm",
            onclick = sprintf("const b=this,t=document.getElementById('%s').innerText,a=document.createElement('textarea');a.value=t;a.style.position='fixed';a.style.opacity=0;document.body.appendChild(a);a.select();const ok=document.execCommand('copy');a.remove();b.textContent=ok?'Metodologia copiada':'Selecione o texto para copiar';", ns("texto_metodologia_artigo")), "Copiar metodologia")),
        shiny::p(class = "small text-muted", "Minuta gerada a partir do plano. Revise e complete antes de usar."),
        shiny::uiOutput(ns("pendencias_transversal_compacto")),
        shiny::div(class = "obs-transversal-metodo", shiny::uiOutput(ns("texto_metodologia_artigo")))))
    modelos_transversal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        obs_bloco_ui("Planejamento da análise",
          shiny::uiOutput(ns("card_modelo_estatistico")),
          shiny::textAreaInput(ns("analise_planejada_transversal"), "Análise planejada (opcional):", rows = 2, width = "100%", placeholder = "Resposta, contraste de interesse, modelo e estrutura das unidades."),
          obs_ajuda_ui("Análises possíveis · orientações condicionais",
            shiny::p(class = "small", "Para respostas contínuas, comparações de médias podem ser pertinentes se a estrutura e os pressupostos forem adequados. A seleção abaixo registra possibilidades para revisão; o desenho e o pool não determinam o teste."),
            shiny::uiOutput(ns("variante_analises")))),
        obs_bloco_ui("Cuidados deste plano", shiny::uiOutput(ns("cuidados_transversal_ui")))))
  }

  # Gradiente: mesmas subabas dos outros observacionais. A aba Tipo escolhe
  # entre eixo contínuo (estações, regressão) e faixas (ANOVA de tendência).
  if (tipo_resolvido == "gradiente") {
    cond_faixas <- sprintf("input['%s'] == 'faixas'", ns("tipo_gradiente"))
    cond_continuo <- sprintf("input['%s'] != 'faixas'", ns("tipo_gradiente"))
    pergunta_gradiente <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-grad-col obs-apertado",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("water"), " 1. Pergunta e variável do gradiente"),
            shiny::textInput(ns("pergunta"), "Pergunta do estudo:",
              value = "A abundância do caranguejo diminui com a distância do manguezal?", width = "100%"),
            bslib::layout_columns(col_widths = c(8, 4), gap = "10px",
              shiny::textInput(ns("gradiente_nome"), "Variável do gradiente (coluna):", value = "distancia_fonte",
                placeholder = "Ex.: distancia_fonte, salinidade", width = "100%"),
              shiny::textInput(ns("gradiente_unidade"), "Unidade:", value = "m", placeholder = "m, ‰", width = "100%"))),
          shiny::conditionalPanel(cond_continuo,
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("signs-post"), " 2. Estações ao longo da faixa"),
              shiny::radioButtons(ns("modo_estacoes"), "Valores das estações:",
                choices = c("Equidistantes" = "igual", "Progressão geométrica" = "geometrico", "Digitar valores" = "livre"),
                selected = "igual", inline = TRUE),
              shiny::conditionalPanel(sprintf("input['%s'] != 'livre'", ns("modo_estacoes")),
                bslib::layout_columns(col_widths = c(4, 4, 4), gap = "10px",
                  shiny::numericInput(ns("estacao_inicio"), "Início:", value = 50, step = 1, width = "100%"),
                  shiny::numericInput(ns("estacao_fim"), "Fim:", value = 400, step = 1, width = "100%"),
                  shiny::numericInput(ns("n_estacoes"), "Nº de estações:", value = 8, min = 2, step = 1, width = "100%"))),
              shiny::conditionalPanel(sprintf("input['%s'] == 'livre'", ns("modo_estacoes")),
                shiny::textInput(ns("valores_livres"), "Valores (separados por vírgula):",
                  value = "50, 100, 150, 200, 250, 300, 350, 400", width = "100%")),
              shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
                shiny::p(class = "small text-muted", "Estes são os valores do 1º eixo; cada um é cruzado com os valores do 2º eixo.")),
              shiny::p(class = "small text-muted mb-0", "Cubra a faixa toda, não só os extremos. Cada estação é uma réplica."))),
          shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("arrows-up-down"), " 2b. Segundo gradiente"),
              bslib::layout_columns(col_widths = c(8, 4), gap = "10px",
                shiny::textInput(ns("gradiente2_nome"), "Variável do 2º eixo (coluna):", value = "profundidade", width = "100%"),
                shiny::textInput(ns("gradiente2_unidade"), "Unidade:", value = "m", width = "100%")),
              shiny::textInput(ns("valores_eixo2"), "Valores do 2º eixo (vírgula):", value = "2, 5, 10", width = "100%"),
              shiny::p(class = "small text-muted mb-0", "Estações = valores do 1º eixo × valores do 2º. Cubra a faixa dos dois eixos."))),
          shiny::conditionalPanel(cond_faixas,
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("layer-group"), " 2. Faixas do gradiente"),
              shiny::textInput(ns("faixas_nomes"), "Faixas, da menor para a maior (vírgula):",
                value = "Baixa, Média, Alta", width = "100%"),
              shiny::textInput(ns("faixas_limites"), "Limites de cada faixa (opcional):",
                placeholder = "Ex.: 0–100, 100–300, 300–600", width = "100%"),
              shiny::numericInput(ns("uas_por_faixa"), "Unidades por faixa (praias, sítios): 3 ou mais", value = 3, min = 1, step = 1, width = "100%"),
              shiny::p(class = "small text-muted mb-0", "A unidade (UA) é a réplica; arrastos dentro dela são subamostras. Intercale as unidades no espaço e registre o valor medido do gradiente em cada uma."))),
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("list-check"), " 3. Variáveis de resposta"),
            shiny::numericInput(ns("n_vars_resposta"), "Número de variáveis:", value = 2, min = 1, max = 10, step = 1, width = "150px"),
            shiny::uiOutput(ns("ui_vars_resposta_campos")),
            shiny::p(class = "small text-muted mt-2 mb-0", "Duplicatas de bancada: registre a média, não linhas novas."))),
        shiny::div(class = "obs-grad-col obs-grad-pool",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("flask"), " 4. Itens por UA (pool)"),
            shiny::p(class = "small text-muted", "1 = um item por UA. Use mais só se itens forem misturados fisicamente."),
            shiny::uiOutput(ns("ui_pools_grupos")),
            shiny::div(class = "mt-2", shiny::uiOutput(ns("alerta_pool_diagnostico")))))))
    protocolo_gradiente <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clipboard-list"), " Contexto e coleta"),
            bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
              shiny::selectInput(ns("gradiente_ambiente"), "Ambiente:",
                c("A definir", "Rio / canal", "Praia / costa", "Estuário", "Outro"), width = "100%"),
              shiny::selectInput(ns("gradiente_fontes"), "Origem do gradiente:",
                c("Gradiente ambiental sem fonte pontual", "Uma fonte identificada", "Várias fontes / sistemas"), width = "100%")),
            bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
              shiny::selectInput(ns("gradiente_subamostras"), "Registro em cada unidade:",
                c("Uma medida por estação", "Subamostras resumidas por estação", "Amostra composta física (pool)"), width = "100%"),
              shiny::selectInput(ns("gradiente_campanhas"), "Campanhas:",
                c("Uma campanha", "Revisitas às mesmas estações"), width = "100%")),
            shiny::textAreaInput(ns("gradiente_protocolo"), "Procedimento e esforço:",
              placeholder = "Apetrecho, esforço, posição das subamostras, preservação.", rows = 3, width = "100%"),
            shiny::textAreaInput(ns("gradiente_referencia"), "Referências espaciais (se couber):",
              placeholder = "Locais e justificativa.", rows = 2, width = "100%"))),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clipboard-check"), " Antes de ir a campo"),
            shiny::textAreaInput(ns("gradiente_covariaveis"), "Outros fatores a medir:",
              placeholder = "Ex.: granulometria, salinidade.", rows = 2, width = "100%"),
            shiny::textAreaInput(ns("gradiente_janela"), "Período, maré e ordem de visita:",
              placeholder = "Janela comparável e ordem justificada.", rows = 2, width = "100%"),
            shiny::textAreaInput(ns("gradiente_literatura"), "Referências e pendências:",
              placeholder = "O que sustenta o esforço e o que falta confirmar?", rows = 2, width = "100%"),
            shiny::uiOutput(ns("avaliacao_gradiente"))))))
    metodologia_gradiente <- bslib::card_body(fillable = FALSE,
      shiny::div(class = "obs-card-interno",
        shiny::h5(shiny::icon("paragraph"), " Metodologia para artigo ou relatório"),
        shiny::p(class = "small text-muted", "Texto gerado das decisões acima, para copiar na seção de Material e Métodos. Revise antes de usar."),
        shiny::div(class = "obs-metodologia-duas-colunas obs-texto-metodo",
          shiny::uiOutput(ns("texto_metodologia_artigo")))))
    modelos_gradiente <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("calculator"), " Modelo estatístico recomendado"),
            shiny::uiOutput(ns("card_modelo_estatistico")))),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("triangle-exclamation"), " Cuidados"),
            shiny::uiOutput(ns("cuidados_gradiente_ui")),
            obs_ajuda_ui("Entender as pseudorréplicas", shiny::p(class = "small", obs_pseudorreplicas))))))
  }

  # Longitudinal: as mesmas subabas do transversal. Cada campo aparece uma só
  # vez; o que era a antiga aba de metodologia e a de modelo entra em Definições.
  if (tipo_resolvido == "longitudinal") {
    pergunta_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("sliders"), " 1. Pergunta e alcance do estudo"),
            comparativo_pergunta_ui, comparativo_ambiente_ui),
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("tags"), " 2. Grupos comparados"),
            comparativo_grupos_ui,
            shiny::numericInput(ns("n_uas"), "UAs desejadas ao final por grupo:", value = 4, min = 1, step = 1, width = "100%"))),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("list-check"), " 3. Variáveis de resposta"),
            shiny::p(class = "small text-muted mb-2", "O que será medido em cada UA e visita. Cada nome vira uma coluna vazia na planilha."),
            shiny::numericInput(ns("n_vars_resposta"), "Número de variáveis:", value = 2, min = 1, max = 10, step = 1, width = "150px"),
            shiny::uiOutput(ns("ui_vars_resposta_campos")),
            shiny::p(class = "small text-muted mt-2 mb-0",
              shiny::tags$b("Duplicatas de bancada "), "medem a precisão do instrumento: registre a média, não linhas novas.")))))
    momentos_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clock"), " Momentos das visitas"),
            shiny::p(class = "small text-muted", "Cada UA aparece uma vez por momento, sempre com o mesmo identificador."),
            shiny::textInput(ns("momentos"), "Momentos (separados por vírgula):", value = "0, 60, 120, 180 dias",
              placeholder = "Ex.: 0, 15, 30, 45 dias", width = "100%"),
            shiny::checkboxInput(ns("linha_base"), "Primeiro momento é linha de base", TRUE),
            shiny::radioButtons(ns("relogio"), "Referência do tempo:",
              c("Data inicial comum" = "comum", "Dias desde o início de cada UA" = "individual")),
            bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
              shiny::dateInput(ns("data_inicial"), "Data inicial prevista:", value = "2027-02-01", width = "100%"),
              shiny::numericInput(ns("janela_dias"), "Janela de visita (dias):", 3, min = 1, step = 1, width = "100%")),
            shiny::tags$details(class = "small mb-2",
              shiny::tags$summary("Ordem de visita (sorteio)"),
              shiny::numericInput(ns("semente_visitas"), "Semente do sorteio:", 2027, min = 1, step = 1, width = "100%")),
            shiny::uiOutput(ns("avisos_longitudinal")))),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("layer-group"), " Unidade repetida, medidas e perdas"),
            shiny::p(class = "small text-muted", "A UA é o que volta a ser medido: mesa, viveiro ou indivíduo marcado. As medidas internas viram um resumo por visita; isso não é pool."),
            shiny::textInput(ns("coluna_unidade"), "Coluna do identificador da UA:", value = "mesa",
              placeholder = "Ex.: peixe, tanque, animal", width = "100%"),
            obs_tipo_unidade_ui(ns),
            bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
              shiny::numericInput(ns("n_medidas"), "Medidas por UA e visita:", 60, min = 1, step = 1, width = "100%"),
              shiny::numericInput(ns("perda_pct"), "Perda de UAs (%):", 20, min = 0, max = 99, step = 1, width = "100%"))))))
    protocolo_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clipboard-list"), " Procedimentos de coleta e medição"),
            comparativo_local_ui, comparativo_criterios_ui, comparativo_procedimentos_ui)),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("location-dot"), " Características de partida e local"),
            shiny::p(class = "small text-muted", "UAs no mesmo local compartilham fluxo, manejo e eventos como hipóxia ou cheia. Registre o local de cada UA (e o viveiro, se a UA for o indivíduo marcado)."),
            shiny::textInput(ns("caracteristicas_base"), "Características de partida (colunas, separadas por vírgula):", "area, densidade_inicial", width = "100%"),
            shiny::textInput(ns("agrupamento"), "Coluna do local ou propriedade em comum:", "local_origem", width = "100%"),
            shiny::actionButton(ns("conferir_locais"), "Conferir locais das UAs", icon = shiny::icon("table"), class = "btn-outline-primary btn-sm")))))
    metodologia_longitudinal <- bslib::card_body(fillable = FALSE,
      shiny::div(class = "obs-card-interno",
        shiny::h5(shiny::icon("paragraph"), " Metodologia para artigo ou relatório"),
        shiny::p(class = "small text-muted", "Texto gerado das decisões acima, para copiar na seção de Material e Métodos. Revise antes de usar."),
        shiny::div(class = "obs-metodologia-duas-colunas obs-texto-metodo",
          shiny::uiOutput(ns("texto_metodologia_artigo")))))
    modelos_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno obs-modelo-longitudinal",
            shiny::h5(shiny::icon("calculator"), " Modelo estatístico recomendado"),
            shiny::uiOutput(ns("card_modelo_estatistico"))),
          shiny::uiOutput(ns("aviso_comparacao_ambiental"))),
        shiny::div(class = "obs-coluna-bloco",
          shiny::div(class = "obs-card-interno obs-cuidados-longitudinal",
            shiny::h5(shiny::icon("triangle-exclamation"), " Cuidados no acompanhamento"),
            shiny::uiOutput(ns("cuidados_longitudinal"))))))
  }

  # Os mesmos ids permanecem montados ao alternar entre as cinco subabas.
  if (tipo_resolvido == "impacto") {
    protocolo_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna obs-apertado",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clipboard-list"), " Coleta em cada sítio"),
            shiny::uiOutput(ns("sintese_subamostras_impacto")),
            shiny::actionLink(ns("editar_areas_protocolo"), "Editar áreas, sítios e subamostras →", class = "small"),
            shiny::p(class = "small text-muted", "Arrastos, quadrados ou réplicas de água dentro do sítio. Cada subamostra ganha uma linha na planilha, mas não é um novo impacto."),
            shiny::textAreaInput(ns("impacto_protocolo"), "Apetrecho, esforço e distribuição · Essencial:",
              placeholder = "Ex.: garrafa de Van Dorn a 0,5 m, três pontos por sítio, mesmo horário.", rows = 3, width = "100%"),
            shiny::textAreaInput(ns("impacto_criterios"), "Critérios de escolha dos sítios · Essencial:",
              placeholder = "Habitat, profundidade, conectividade e ausência da pluma.", rows = 3, width = "100%"),
            shiny::textAreaInput(ns("impacto_covariaveis"), "Covariáveis e outras mudanças previstas:",
              placeholder = "Maré, salinidade, chuvas, dragagem e mudanças no manejo.", rows = 3, width = "100%")),
          # Conferência ao vivo: quantas linhas a planilha terá e o que ainda fragiliza o plano.
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("clipboard-check"), " Registros previstos"),
            shiny::uiOutput(ns("avaliacao_impacto")))),
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna obs-apertado",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("calendar-days"), " Campanhas e calendário"),
            shiny::p(class = "small text-muted", "Campanha é cada rodada de visitas. Os mesmos sítios são revisitados; no CI só há campanhas depois, e no BACI a referência segue o mesmo calendário."),
            shiny::dateInput(ns("impacto_inicio"), "Início previsto do impacto:", "2028-01-01", width = "100%"),
            shiny::conditionalPanel(condition = variante_condicao_js(ns, "tipo_impacto", variantes_impacto(), "antes"),
              bslib::layout_columns(col_widths = c(5, 7), gap = "10px",
                shiny::numericInput(ns("impacto_antes"), "Campanhas antes:", 6, min = 1, step = 1, width = "100%"),
                shiny::dateInput(ns("impacto_primeira_antes"), "Primeira campanha antes:", "2027-01-15", width = "100%"))),
            bslib::layout_columns(col_widths = c(5, 7), gap = "10px",
              shiny::numericInput(ns("impacto_depois"), "Campanhas depois:", 6, min = 1, step = 1, width = "100%"),
              shiny::dateInput(ns("impacto_primeira_depois"), "Primeira campanha depois:", "2028-01-15", width = "100%")),
            shiny::numericInput(ns("impacto_intervalo"), "Intervalo entre campanhas (meses):", 2, min = 1, step = 1, width = "100%"),
            shiny::textAreaInput(ns("impacto_janela"), "Janela, maré e ordem de visita · Essencial:",
              placeholder = "Todos os sítios na mesma janela de cada campanha; maré comparável e ordem justificada.", rows = 3, width = "100%"),
            shiny::p(class = "small text-muted mb-0", "As datas são indicativas. A estação climática depende da região; confira condições sazonais comparáveis."),
            obs_ajuda_ui("Ver todas as datas previstas", shiny::tableOutput(ns("calendario_metodologia_impacto")))))))
    escalas_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna obs-apertado",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("ruler-combined"), " Suas escolhas de amostragem"),
            shiny::selectInput(ns("escala_grupo"), "Grupo de organismo ou variável:",
              choices = escalas_amostrais$grupo, selected = escalas_amostrais$grupo[1], width = "100%"),
            shiny::p(class = "small text-muted", "As distâncias iniciais são sugestões a revisar com o piloto e a literatura; não garantem independência."),
            shiny::h6("Áreas, sítios e subamostras"),
            shiny::p(class = "small", "Cada linha representa uma área. Dentro dela são definidos os sítios; em cada sítio, as subamostras coletadas por campanha."),
            shiny::uiOutput(ns("migracao_areas_impacto")),
            shiny::uiOutput(ns("areas_impacto_editor")),
            shiny::uiOutput(ns("areas_impacto_erro")),
            shiny::conditionalPanel(condition = variante_condicao_js(ns, "tipo_impacto", variantes_impacto(), "referencia"),
              shiny::actionButton(ns("adicionar_area_referencia"), "Adicionar área de referência",
                icon = shiny::icon("plus"), class = "btn-outline-primary btn-sm mb-2 obs-adicionar-area")),
            shiny::uiOutput(ns("totais_areas_impacto")),
            shiny::h6("Dimensões e distâncias · A revisar"),
            shiny::textInput(ns("escala_tamanho_sitio"), "Tamanho do sítio:", placeholder = "Ex.: 50 m de lado", width = "100%"),
            shiny::textInput(ns("escala_entre_sub"), "Distância entre subamostras:", width = "100%"),
            shiny::textInput(ns("escala_entre_sitios"), "Distância entre sítios:", width = "100%"),
            shiny::conditionalPanel(condition = variante_condicao_js(ns, "tipo_impacto", variantes_impacto(), "referencia"),
              shiny::textInput(ns("escala_controle"), "Distância até a área controle:", width = "100%")),
            shiny::uiOutput(ns("escala_aviso")))),
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna obs-apertado",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("arrows-left-right"), " Áreas e distribuição da coleta"),
            shiny::p(class = "small text-muted", "Esquema ilustrativo, sem escala; não representa distâncias reais"),
            shiny::uiOutput(ns("escala_esquema")),
            shiny::p(class = "small mt-2 mb-1", shiny::strong("Legenda: "), "área = painel; sítio = parcela; subamostra = ponto."),
            shiny::uiOutput(ns("escala_grupo_orientacao")),
            obs_ajuda_ui("Consultar outros grupos", shiny::uiOutput(ns("escala_tabela"))),
            obs_ajuda_ui("Orientações complementares de espaçamento", shiny::uiOutput(ns("escala_metodologia")))))))
    metodologia_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Referências e versão do plano",
            shiny::textAreaInput(ns("impacto_registro"), "Registro do plano · Opcional:",
              placeholder = "Ex.: fontes consultadas, versão e data do plano.", rows = 5, width = "100%"),
            orientacao = "Registro opcional das fontes consultadas e da versão do plano."),
          obs_bloco_ui("Revisão do plano", shiny::uiOutput(ns("pendencias_impacto")))),
        obs_bloco_ui("Prévia da metodologia",
          shiny::tags$button(type = "button", class = "btn btn-outline-primary btn-sm mb-3",
            onclick = sprintf("const b=this; const t=document.getElementById('%s').innerText; const a=document.createElement('textarea'); a.value=t; a.style.position='fixed'; a.style.opacity=0; document.body.appendChild(a); a.select(); const ok=document.execCommand('copy'); a.remove(); b.textContent=ok?'Texto copiado':'Selecione o texto para copiar';", ns("texto_metodologia_artigo")),
            "Copiar texto"),
          shiny::div(class = "obs-texto-metodo", shiny::uiOutput(ns("texto_metodologia_artigo"))),
          orientacao = "Texto gerado a partir das escolhas atuais.")))
    modelos_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna",
          shiny::div(class = "obs-card-interno obs-modelos-impacto",
            shiny::h5(shiny::icon("calculator"), " Modelo para o estudo selecionado"),
            shiny::uiOutput(ns("card_modelo_estatistico")),
            obs_ajuda_ui("Análises previstas · Opcional",
              shiny::p(class = "small", "Opções do catálogo para discutir e adaptar à hierarquia por área. Marcar uma opção não define um modelo válido nem envia uma sugestão automática às análises."),
              shiny::uiOutput(ns("variante_analises"))))),
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna",
          shiny::div(class = "obs-card-interno obs-cuidados-impacto",
            shiny::h5(shiny::icon("triangle-exclamation"), " Cuidados de interpretação e coleta"),
            shiny::uiOutput(ns("limites_modelo_impacto")),
            shiny::tags$ul(class = "ps-3 small",
              shiny::tags$li("Defina resposta, efeito esperado e área de influência antes da coleta."),
              shiny::tags$li("Escolha referências comparáveis, fora da influência do impacto; registre ambiente e fonte."),
              shiny::tags$li("Cubra a variação sazonal e visite impacto e referência em janelas comparáveis."),
              shiny::tags$li("Subamostras e revisitas não são novos impactos. Pontos no mesmo canal não replicam canais."),
              shiny::tags$li("Registre covariáveis, tendências prévias, desvios e motivos de ausências.")),
            shiny::p(class = "small", "Os vínculos área → sítio → visita → subamostra devem ser considerados junto à dependência espacial e temporal. O modelo depende da pergunta e da resposta."),
            shiny::tags$details(class = "small",
              shiny::tags$summary("Casos especiais e orientações completas"),
              shiny::p(class = "mt-2", "Testes simples com uma resposta por sítio não devem ser aplicados automaticamente a áreas compartilhadas. A análise de uma única área impactada e de áreas de referência requer delimitar o evento e a população aos quais a conclusão se aplica."),
              shiny::tags$ul(class = "ps-3", lapply(cuidados_impacto, shiny::tags$li)),
              shiny::h6("Quando a pergunta é sobre um gradiente"),
              shiny::p(class = "mb-0", obs_pseudorreplicas))))))
  }

  shiny::div(class = if (tipo_resolvido == "impacto") "obs-estudio obs-estudio-impacto" else if (tipo_resolvido == "transversal_comparativo") "obs-estudio obs-estudio-transversal obs-transversal" else if (tipo_resolvido %in% c("longitudinal", "gradiente")) "obs-estudio obs-estudio-transversal" else "obs-estudio",
    estilo,
    (if (tipo_resolvido == "impacto") function(...) obs_abas_ui(..., principal = TRUE) else bslib::navset_card_tab)(
      id = ns("etapas"),

      # A apresentação fica na primeira aba; o topo conserva só a navegação.
      bslib::nav_panel("Tipo", icon = shiny::icon("code-branch"),
        bslib::card_body(fillable = FALSE,
          if (identical(tipo_resolvido, "impacto")) shiny::tagList(
            shiny::tags$style(shiny::HTML(variante_css())),
            obs_impacto_tipo_ui(ns))
          else if (identical(tipo_resolvido, "transversal_comparativo")) shiny::tagList(
            shiny::tags$style(shiny::HTML(variante_css())),
            obs_transversal_tipo_ui(ns))
          else if (identical(tipo_resolvido, "gradiente")) shiny::tagList(
            shiny::tags$style(shiny::HTML(variante_css())),
            variante_seletor_ui(ns, "tipo_gradiente", "Delineamento observacional · Estudo de gradiente",
              variantes_gradiente(), selecionada = "continuo"),
            obs_ajuda_ui("Faixas ou estações? Como escolher", shiny::tags$table(class = "table table-sm small",
              shiny::tags$thead(shiny::tags$tr(shiny::tags$th(""), shiny::tags$th("Faixas"), shiny::tags$th("Estações (contínuo)"))),
              shiny::tags$tbody(
                shiny::tags$tr(shiny::tags$td("Pergunta"), shiny::tags$td("As categorias diferem?"), shiny::tags$td("Como a resposta muda ao longo de X?")),
                shiny::tags$tr(shiny::tags$td("Unidade"), shiny::tags$td("Praia ou sítio dentro da faixa"), shiny::tags$td("Estação, com seu valor de X")),
                shiny::tags$tr(shiny::tags$td("Mínimo"), shiny::tags$td("3 unidades por faixa"), shiny::tags$td("6 estações (10 ou mais é melhor)")),
                shiny::tags$tr(shiny::tags$td("Análise"), shiny::tags$td("ANOVA ou modelo misto"), shiny::tags$td("Regressão")),
                shiny::tags$tr(shiny::tags$td("Risco"), shiny::tags$td("Faixas agrupadas no espaço"), shiny::tags$td("Eixos correlacionados; estações só nos extremos"))))),
            obs_apresentacao_ui(tipo_resolvido, definicao))
          else obs_apresentacao_ui(tipo_resolvido, definicao),
          shiny::uiOutput(ns("planejamento_atual")))),

      # Definições: subabas próprias no impacto, transversal e gradiente.
      bslib::nav_panel("Definições", icon = shiny::icon("compass-drafting"),
        if (tipo_resolvido == "gradiente") bslib::navset_tab(id = ns("definicoes_gradiente"),
          bslib::nav_panel("Pergunta, eixo e respostas", pergunta_gradiente),
          bslib::nav_panel("Protocolo de coleta", protocolo_gradiente),
          bslib::nav_panel("Metodologia", metodologia_gradiente),
          bslib::nav_panel("Modelo e cuidados", modelos_gradiente)) else if (tipo_resolvido == "impacto") obs_abas_ui(id = ns("definicoes_impacto"),
          bslib::nav_panel("Pergunta, sítios e respostas", definicoes_conteudo),
          bslib::nav_panel("Escalas de amostragem", escalas_impacto),
          bslib::nav_panel("Protocolo e calendário", protocolo_impacto),
          bslib::nav_panel("Metodologia", metodologia_impacto),
          bslib::nav_panel("Modelo e cuidados", modelos_impacto)) else if (tipo_resolvido == "transversal_comparativo") bslib::navset_tab(id = ns("definicoes_transversal"),
          bslib::nav_panel("Pergunta, grupos e respostas", pergunta_transversal),
          bslib::nav_panel("Protocolo e amostragem", protocolo_transversal),
          bslib::nav_panel("Metodologia", metodologia_transversal),
          bslib::nav_panel("Modelo e cuidados", modelos_transversal)) else if (tipo_resolvido == "longitudinal") bslib::navset_tab(id = ns("definicoes_longitudinal"),
          bslib::nav_panel("Pergunta, grupos e respostas", pergunta_longitudinal),
          bslib::nav_panel("Momentos e unidade", momentos_longitudinal),
          bslib::nav_panel("Protocolo de coleta", protocolo_longitudinal),
          bslib::nav_panel("Metodologia", metodologia_longitudinal),
          bslib::nav_panel("Modelo e cuidados", modelos_longitudinal)) else definicoes_conteudo),
      if (tipo_resolvido == "transversal_comparativo") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        bslib::card_body(fillable = FALSE,
          shiny::p("Leia da esquerda para a direita: a coleta se abre para os grupos e as setas seguintes levam às UAs. À direita, as bolinhas mostram a unidade física declarada — por exemplo, peixe, garrafa de água ou porção de sedimento — e se cada UA é formada por uma unidade ou por um pool; o rodapé informa as respostas registradas."),
          shiny::uiOutput(ns("esquema_transversal_ui")))) ,
      if (tipo_resolvido != "transversal_comparativo") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        bslib::card_body(fillable = FALSE,
          shiny::p(if (tipo_resolvido == "longitudinal") "Leia da esquerda para a direita: os grupos mantêm as mesmas UAs nas visitas. A parte inferior mostra como as medidas dentro da UA viram um registro na coleta." else if (tipo_resolvido == "gradiente") "Leia da menor para a maior posição do gradiente. A parte inferior mostra como medir o eixo e a resposta e registrar uma linha por unidade." else if (tipo_resolvido == "impacto") "Cada linha mantém o mesmo sítio nas campanhas. A mudança começa na divisão antes/depois; as subamostras estão dentro de cada visita." else definicao$eixo),
          if (tipo_resolvido != "longitudinal") shiny::p(class = "small text-muted", definicao$alerta),
          if (tipo_resolvido == "gradiente") shiny::conditionalPanel(sprintf("input['%s'] != 'faixas'", ns("tipo_gradiente")), shiny::p(class = "small text-muted",
            "Os pontos respeitam os intervalos dos valores planejados. Para distância, isso representa escala espacial; para salinidade ou concentração, representa a escala da variável. Os cartões são deslocados para continuar legíveis.")),
          shiny::plotOutput(ns("desenho_observacional"), height = if (tipo_resolvido %in% c("longitudinal", "gradiente", "impacto")) "620px" else "520px"),
          if (tipo_resolvido == "longitudinal") shiny::div(class = "alert alert-light border small mt-2",
            shiny::tags$b("Qual nível está sendo replicado? "),
            "Várias UAs de cultivo em um rio permitem estudar a variação dentro daquele rio; elas não são vários rios. Para comparar categorias ambientais, planeje vários ambientes por categoria. O espaçamento e a dependência entre UAs precisam ser justificados em campo."))),
      # ABA 2: FICHA DO DELINEAMENTO (TABELA TIDY COMPLETA + BOTÕES DE EXPORTAÇÃO ABAIXO)
      # Sem botão de vínculo com as análises: os dados serão importados depois da
      # coleta e a estrutura da tabela pode mudar até lá.
      bslib::nav_panel(if (tipo_resolvido %in% c("impacto", "transversal_comparativo", "longitudinal", "gradiente")) "Tabelas de coleta" else "Ficha do delineamento",
        value = "Ficha do delineamento", icon = shiny::icon("table"),
        bslib::card_body(fillable = FALSE,
          shiny::div(class = "d-flex justify-content-between align-items-center mb-2",
            shiny::h5(class = "fw-bold text-primary mb-0", shiny::icon("table"),
              if (tipo_resolvido == "longitudinal") " Planilhas do delineamento" else if (tipo_resolvido == "transversal_comparativo") " Planilha de coleta" else " Planilha Tidy Completa de Coleta"),
            shiny::uiOutput(ns("badge_total_uas"))
          ),
          if (tipo_resolvido == "impacto") {
            bslib::navset_tab(id = ns("planilhas_impacto"),
              bslib::nav_panel("Coleta", shiny::p("Uma linha por subamostra de um sítio em uma campanha. Respostas vazias aguardam a coleta."), DT::DTOutput(ns("tabela_tidy_coleta"))),
              bslib::nav_panel("Sítios e ambientes", DT::DTOutput(ns("sitios_impacto"))),
              bslib::nav_panel("Campanhas", DT::DTOutput(ns("campanhas_impacto"))),
              bslib::nav_panel("Orientações", DT::DTOutput(ns("orientacoes_impacto"))))
          } else if (tipo_resolvido == "longitudinal") {
            # As quatro sub-abas correspondem às quatro planilhas do Excel.
            bslib::navset_tab(id = ns("planilhas_ficha"),
              bslib::nav_panel("Coleta",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "Uma linha por UA × momento. O mesmo código volta em cada visita; linhas não são novas UAs. Respostas ausentes ficam vazias, com o motivo anotado."),
                DT::DTOutput(ns("tabela_tidy_coleta"))),
              bslib::nav_panel("Unidades e características de partida",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "Preencha as características de partida e o local compartilhado na aba unidades do Excel: fluxo, manejo e eventos podem relacionar UAs do mesmo local. Em inícios individuais, registre data_inicio."),
                DT::DTOutput(ns("unidades_longitudinal"))),
              bslib::nav_panel("Calendário previsto",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "A ordem é sorteada dentro de cada momento. Com início individual, use dia_previsto e deslocamento_dias a partir de data_inicio; a data real será registrada na coleta."),
                shiny::tableOutput(ns("calendario_longitudinal"))),
              bslib::nav_panel("Orientações",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "As mesmas orientações da aba orientacoes do Excel: decisões do planejamento, descrição das colunas e cuidados no acompanhamento."),
                DT::DTOutput(ns("orientacoes_longitudinal"))))
          } else if (tipo_resolvido == "gradiente") {
            bslib::navset_tab(id = ns("planilhas_gradiente"),
              bslib::nav_panel("Coleta",
                shiny::p(class = "small text-muted mt-3", "Uma linha por unidade (estação ou UA) em uma campanha. Nas estações, substitua o valor previsto pelo medido e preserve a previsão na aba de unidades. Respostas não obtidas ficam vazias, com motivo em observacoes."),
                DT::DTOutput(ns("tabela_tidy_coleta"))),
              bslib::nav_panel("Unidades e localização",
                shiny::p(class = "small text-muted mt-3", "Guarde o valor planejado e preencha sistema, local e coordenadas no Excel. Esta tabela organiza a localização; não comprova independência."),
                DT::DTOutput(ns("estacoes_gradiente"))),
              bslib::nav_panel("Orientações",
                shiny::p(class = "small text-muted mt-3", "Decisões declaradas, descrição das colunas e cuidados também disponíveis na aba orientacoes do Excel."),
                DT::DTOutput(ns("orientacoes_gradiente"))))
          } else {
            shiny::tagList(
              shiny::p(class = "small text-muted mb-2",
                "Uma linha por Unidade Amostral (UA). As colunas de resposta estão com células vazias prontas para o registro dos dados."),
              DT::DTOutput(ns("tabela_tidy_coleta")))
          }
        )
      ),

      # ABA 3: METODOLOGIA PARA ARTIGO / RELATÓRIO
      if (!tipo_resolvido %in% c("impacto", "transversal_comparativo", "longitudinal", "gradiente")) bslib::nav_panel("Metodologia para artigo", icon = shiny::icon("paragraph"),
        bslib::card_body(fillable = FALSE,
          shiny::div(class = "obs-card-interno mb-3",
            shiny::h5(shiny::icon("paragraph"), " Seção de Metodologia para Artigo / Relatório"),
            shiny::p(class = "small text-muted mb-2",
              "Texto pré-formatado gerado dinamicamente com base nas decisões declaradas. Pronto para copiar diretamente para a seção de Material e Métodos da sua pesquisa:"
            ),
            shiny::div(
              class = "p-3 bg-light border rounded",
              # Texto em duas colunas fluidas (estilo artigo); abaixo de ~20rem
              # de largura disponível o CSS recolhe automaticamente para 1 coluna.
              style = paste(
                "font-family: Georgia, serif; line-height: 1.6; font-size: 0.95rem; color: #212529;",
                "column-width: 20rem; column-gap: 2.2rem; column-rule: 1px solid #d7e2e6;"
              ),
              shiny::uiOutput(ns("texto_metodologia_artigo"))
            )
          )
        )
      ),

      # ABA 4: MODELO ESTATÍSTICO E CUIDADOS
      if (!tipo_resolvido %in% c("impacto", "transversal_comparativo", "longitudinal", "gradiente")) bslib::nav_panel("Modelo e cuidados", icon = shiny::icon("calculator"),
        bslib::card_body(fillable = FALSE,
          # No gradiente a aba fica dividida em duas colunas: à esquerda o
          # modelo estatístico e quando usar; à direita os cuidados de coleta
          # e de análise. Nos demais delineamentos vale o empilhamento com o
          # modelo acima dos cuidados de pool.
          if (identical(tipo_resolvido, "longitudinal")) {
            shiny::div(class = "obs-coluna-bloco",
              shiny::uiOutput(ns("card_modelo_estatistico")),
              shiny::div(class = "obs-card-interno obs-cuidados-longitudinal",
                shiny::h5("Cuidados no acompanhamento"),
                shiny::uiOutput(ns("cuidados_longitudinal"))))
          } else if (identical(tipo_resolvido, "gradiente")) {
            bslib::navset_tab(id = ns("modelo_gradiente"),
              bslib::nav_panel("Modelo e interpretação",
                shiny::uiOutput(ns("card_modelo_estatistico")),
                shiny::p("A família do modelo depende da resposta: contagens, proporções e medidas contínuas podem exigir modelos diferentes. Confira forma da relação, resíduos e dependência espacial antes de interpretar a regressão.")),
              bslib::nav_panel("Cuidados na coleta",
                shiny::tags$ul(class = "mt-3", lapply(cuidados_gradiente[1:4], shiny::tags$li))),
              bslib::nav_panel("Cuidados na análise",
                shiny::tags$ul(class = "mt-3", lapply(cuidados_gradiente[5:7], shiny::tags$li))),
              bslib::nav_panel("Entender as pseudorréplicas", shiny::p(obs_pseudorreplicas)))
          } else {
          shiny::tagList(
            shiny::div(class = "obs-card-interno mb-3",
              shiny::h5(shiny::icon("calculator"), " Modelo Estatístico Recomendado"),
              shiny::uiOutput(ns("card_modelo_estatistico"))
            ),
          shiny::div(class = if (tipo_resolvido == "longitudinal") "obs-card-interno obs-apertado" else "obs-card-interno",
            shiny::h5(shiny::icon("triangle-exclamation"), " Cuidados Metodológicos para o Pesquisador"),
            shiny::tags$ul(class = "mb-0 ps-3",
              shiny::tags$li(class = "mb-2",
                shiny::tags$b("Massa ou volume equitativo: "),
                "Cada item deve contribuir com a mesma quantidade (massa ou volume) para a amostra composta, para que nenhum item domine a mistura."
              ),
              shiny::tags$li(class = "mb-2",
                shiny::tags$b("Indivíduo único: "),
                "Nenhum item pode participar de mais de uma unidade amostral (evita dependência física entre UAs)."
              ),
              shiny::tags$li(class = "mb-2",
                shiny::tags$b("Réplicas analíticas de bancada: "),
                "Réplicas analíticas medem apenas a precisão da bancada e não aumentam o número de unidades amostrais independentes."
              ),
              shiny::tags$li(class = "mb-2", obs_espacamento),
              shiny::tags$li(class = "mb-0",
                shiny::tags$b("Interpretação de variâncias sob pools desiguais: "),
                "As médias podem ser comparadas entre grupos, mas a variabilidade entre UAs não é diretamente comparável quando o pool difere, porque em alguns grupos ela reflete a variação entre itens individuais e em outros a variação entre misturas (Var = σ²/k)."
              )
            )
          )
          )
          },
          if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal"))
            shiny::uiOutput(ns("aviso_comparacao_ambiental"))
        )
      ),
      if (tipo_resolvido != "transversal_comparativo") bslib::nav_panel(
        "Resumo", icon = shiny::icon("clipboard-check"),
        if (tipo_resolvido == "impacto") bslib::card_body(fillable = FALSE,
          shiny::h5("Resumo do planejamento"),
          shiny::uiOutput(ns("resumo_observacional_intro")),
          shiny::uiOutput(ns("resumo_impacto_indicadores")),
          shiny::h6("Distribuição por área"),
          shiny::div(class = "obs-impacto-tabela-scroll", tabindex = "0", role = "region",
            `aria-label` = "Distribuição da coleta por área, com rolagem horizontal quando necessário",
            shiny::tableOutput(ns("resumo_observacional_tabela"))),
          shiny::p(class = "obs-impacto-nota", "Sítios de uma mesma área impactada não representam impactos independentes; subamostras e revisitas permanecem vinculadas aos sítios e às áreas"),
          obs_bloco_ui("Pendências para revisão", shiny::uiOutput(ns("pendencias_impacto_resumo"))),
          shiny::div(class = "obs-impacto-exportacoes",
            shiny::downloadButton(ns("baixar_planilha"), "Planilha Excel (.xlsx)", class = "btn-success"),
            shiny::downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)", class = "btn-primary")))
        else bslib::card_body(fillable = FALSE,
          shiny::h5("Resumo do planejamento"),
          shiny::p(definicao$titulo),
          shiny::uiOutput(ns("resumo_observacional_intro")),
          if (tipo_resolvido == "impacto") obs_bloco_ui("Pendências para revisão", shiny::uiOutput(ns("pendencias_impacto_resumo"))),
          shiny::div(class = "obs-resumo-grade",
            shiny::tableOutput(ns("resumo_observacional_tabela")),
            shiny::div(class = "obs-resumo-downloads",
              shiny::downloadButton(ns("baixar_planilha"), "Planilha Excel (.xlsx)",
                class = if (tipo_resolvido == "gradiente") "btn-success" else "btn-primary"),
              shiny::downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)",
                class = if (tipo_resolvido == "gradiente") "btn-primary" else "btn-success"),
              if (!tipo_resolvido %in% c("gradiente", "longitudinal", "impacto")) shiny::downloadButton(ns("baixar_projeto"), "Projeto R (.zip)", class = "btn-success"),
              if (!tipo_resolvido %in% c("gradiente", "longitudinal", "impacto")) shiny::downloadButton(ns("baixar_dicionario"), "Dicionário (.csv)", class = "btn-outline-primary"))),
          shiny::p(class = "small text-muted", definicao$alerta))),
      if (tipo_resolvido == "transversal_comparativo") bslib::nav_panel(
        "Resumo", icon = shiny::icon("clipboard-check"),
        bslib::card_body(fillable = FALSE,
          shiny::h5("Resumo do planejamento"),
          shiny::uiOutput(ns("resumo_transversal_intro")),
          obs_bloco_ui("Pendências para revisão", shiny::uiOutput(ns("pendencias_transversal_resumo"))),
          shiny::div(class = "obs-resumo-grade",
            shiny::tableOutput(ns("resumo_transversal_tabela")),
            shiny::div(class = "obs-resumo-downloads",
              shiny::downloadButton(ns("baixar_planilha"), "Planilha Excel (.xlsx)", class = "btn-primary"),
              shiny::downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)", class = "btn-success"))),
          shiny::p(class = "small text-muted", "O Excel reúne coleta e orientações. O Word reúne a metodologia, o desenho e a prévia da coleta.")
        ))
    )
  )
}

# ---- SERVIDOR DO MÓDULO ------------------------------------------------------

mod_planejamento_observacional_server <- function(id, tipo, ficha_destino_rv = NULL, plano_impacto_inicial = NULL) {
  shiny::moduleServer(id, function(input, output, session) {
    ns <- session$ns
    tipo_resolvido <- if (tipo %in% c("transversal", "comparativo")) "transversal_comparativo" else tipo
    definicao <- catalogo_delineamentos_observacionais()[[tipo_resolvido]]
    if (is.null(definicao)) stop("Delineamento observacional desconhecido.", call. = FALSE)

    ou_vazio <- function(valor, padrao) {
      if (is.null(valor) || !length(valor) || (is.character(valor) && !nzchar(valor))) padrao else valor
    }

    n_longitudinal <- shiny::reactive({
      n <- as.numeric(ou_vazio(input$n_uas, 4))
      perda <- as.numeric(ou_vazio(input$perda_pct, 20)) / 100
      shiny::validate(shiny::need(is.finite(n) && n >= 1 && n == floor(n) &&
        is.finite(perda) && perda >= 0 && perda < 1, "Informe UAs inteiras positivas e perda entre 0 e 99%."))
      as.integer(ceiling(n / (1 - perda)))
    })

    # O tipo de pergunta de impacto (CI, BA ou BACI) só existe neste módulo;
    # fora dele vale o BACI, que é o desenho mais completo.
    # A variante vem do dropdown de topo (registro_variantes.R), que também
    # monta o esquema e as caixas das análises previstas.
    seletor_impacto <- if (identical(tipo_resolvido, "impacto")) {
      variante_seletor_server(input, output, ns, variantes_impacto(), "tipo_impacto", "baci")
    }
    tipo_impacto <- shiny::reactive({
      if (!identical(tipo_resolvido, "impacto")) return("baci")
      seletor_impacto$escolhida()
    })
    # Variante do transversal comparativo: um fator, dois fatores, sítios dentro
    # de categorias ou tempo como fator. Decide o segundo fator, a comparação
    # ambiental e as análises previstas na ficha.
    seletor_transversal <- if (identical(tipo_resolvido, "transversal_comparativo")) {
      variante_seletor_server(input, output, ns, variantes_transversal(), "tipo_transversal", "um_fator", selecionar_principais = FALSE)
    }
    tipo_transversal <- shiny::reactive({
      if (!identical(tipo_resolvido, "transversal_comparativo")) return("um_fator")
      seletor_transversal$escolhida()
    })
    output$transversal_compara <- shiny::renderUI(shiny::p(switch(tipo_transversal(),
      um_fator = "Compara grupos preexistentes de um fator, em um recorte de coleta. Cada UA é medida uma vez.",
      dois_fatores = "Compara as combinações de dois fatores cruzados, com UAs próprias em cada combinação.",
      sitios_categorias = "Compara categorias com vários sítios em cada uma. O sítio é a UA; medidas internas não criam novos sítios.",
      tempo_fator = "Compara grupos entre ocasiões, coletando UAs diferentes em cada ocasião. Acompanhar as mesmas UAs exige um delineamento longitudinal.")))
    output$transversal_exemplo <- shiny::renderUI(shiny::p(switch(tipo_transversal(),
      um_fator = "Sugestões: comparar o comprimento de peixes entre espécies, ou a turbidez da água entre pontos de coleta.",
      dois_fatores = "Sugestões: comparar a composição de peixes por espécie e sexo, ou o teor de matéria orgânica por local e profundidade.",
      sitios_categorias = "Sugestões: comparar a qualidade da água em sítios de duas categorias de habitat.",
      tempo_fator = "Sugestões: comparar espécies na seca e na chuva, com novos peixes em cada ocasião, ou locais antes e depois do defeso, com novas amostras em cada ocasião.")))
    estacao_transversal <- shiny::reactive({
      identical(input$tipo_unidade, "estacao") || identical(tipo_transversal(), "sitios_categorias")
    })
    validar_tempo_transversal <- function() {
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "tempo_fator"))
        shiny::validate(shiny::need(identical(input$unidades_tempo, "novas"),
          if (identical(input$unidades_tempo, "repetidas")) "Mesmas UAs ao longo do tempo: use Longitudinal comparativo e revise o plano. A coleta independente não será gerada para este caso." else "Defina se serão coletadas unidades diferentes em cada ocasião."))
    }
    output$aviso_tempo_transversal <- shiny::renderUI({
      if (identical(input$unidades_tempo, "repetidas"))
        obs_sintese_ui("Este acompanhamento exige Longitudinal comparativo. Revise o enquadramento antes de gerar desenho e coleta.")
      else shiny::p(class = "small text-muted", "UAs novas em cada ocasião são cortes transversais sucessivos. As ocasiões não são réplicas das mesmas UAs.")
    })
    # O tempo tem campos próprios: alternar variantes não sobrescreve o segundo fator.
    if (identical(tipo_resolvido, "transversal_comparativo")) {
      shiny::observeEvent(input$adicionar_resposta, {
        shiny::updateNumericInput(session, "n_vars_resposta", value = min(10L, ou_vazio(input$n_vars_resposta, 2L) + 1L))
      })
      shiny::observeEvent(input$remover_resposta, {
        shiny::updateNumericInput(session, "n_vars_resposta", value = max(1L, ou_vazio(input$n_vars_resposta, 2L) - 1L))
      })
    }
    # Comparação ambiental efetiva: "categorias" vem da variante, não do seletor.
    comparacao_ambiental_efetiva <- shiny::reactive({
      if (identical(tipo_transversal(), "sitios_categorias") && identical(tipo_resolvido, "transversal_comparativo")) return("categorias")
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(input$contexto_ambiental, FALSE)) return("na")
      v <- ou_vazio(input$comparacao_ambiental, "na")
      if (identical(tipo_resolvido, "transversal_comparativo") && !"ambiente" %in% variantes_transversal()[[tipo_transversal()]]$campos) "na" else v
    })
    # BA e BACI repetem cada sítio nos momentos; o CI (só depois) não tem eixo de tempo.
    impacto_com_momentos <- shiny::reactive({
      identical(tipo_resolvido, "impacto") && !identical(tipo_impacto(), "ci")
    })

    # Cabeçalho da ficha se houver conexão. Sem ficha enviada, não mostra o
    # aviso "Ainda não há um planejamento atual": a linha some para ganhar espaço.
    output$planejamento_atual <- shiny::renderUI({
      if (is.function(ficha_destino_rv)) {
        ficha <- ficha_destino_rv()
        if (!is.null(ficha) && !is.null(ficha_nome_delineamento(ficha$tipo))) {
          ficha_cabecalho_ui(ficha)
        }
      }
    })

    campanhas_impacto <- shiny::reactive({
      ti <- tipo_impacto()
      n_antes <- if (ti == "ci") 0L else inteiro_impacto(input$impacto_antes, 6)
      n_depois <- inteiro_impacto(input$impacto_depois, 6)
      intervalo <- inteiro_impacto(input$impacto_intervalo, 2)
      inicio <- as.Date(ou_vazio(input$impacto_inicio, "2028-01-01"))
      datas_antes <- if (n_antes) seq(as.Date(ou_vazio(input$impacto_primeira_antes, "2027-01-15")), by = paste(intervalo, "months"), length.out = n_antes) else as.Date(character())
      datas_depois <- seq(as.Date(ou_vazio(input$impacto_primeira_depois, "2028-01-15")), by = paste(intervalo, "months"), length.out = n_depois)
      shiny::validate(shiny::need(all(datas_antes < inicio) && all(datas_depois >= inicio), "As campanhas antes devem preceder o início do impacto; as depois devem começar nessa data ou depois. Ajuste as datas ou o intervalo."))
      data.frame(campanha = c(if (n_antes) sprintf("A%02d", seq_len(n_antes)) else character(), sprintf("D%02d", seq_len(n_depois))),
        periodo = c(rep("Antes", n_antes), rep("Depois", n_depois)),
        data_prevista = as.character(c(datas_antes, datas_depois)), mare_prevista = "", estacao_regional = "", observacoes = "")
    })
    plano_impacto_rv <- shiny::reactiveVal(NULL)
    estrutura_areas <- shiny::reactiveVal(character())
    erro_areas <- shiny::reactiveVal(NULL)
    plano_impacto <- shiny::reactive({
      plano <- plano_impacto_rv()
      if (is.null(plano)) {
        plano <- shiny::isolate({
          anterior <- plano_impacto_inicial
          if (is.null(anterior) && is.function(ficha_destino_rv)) {
            f <- ficha_destino_rv()
            if (identical(f$tipo, "impacto")) anterior <- impacto_plano_da_ficha(f)
          }
          if (!is.null(anterior) && identical(anterior$versao, 2L)) anterior
          else if (!is.null(anterior)) do.call(impacto_plano_legado, anterior)
          else if (any(vapply(c("n_uas", "n_referencia", "escala_n_controles", "impacto_subamostras"),
            function(id) !is.null(input[[id]]), logical(1)))) {
            impacto_plano_legado(ou_vazio(input$n_uas, 3), ou_vazio(input$n_referencia, 3),
              ou_vazio(input$escala_n_controles, 2), ou_vazio(input$impacto_subamostras, 3))
          } else impacto_plano_novo()
        })
        plano_impacto_rv(plano)
      }
      plano
    })
    areas_impacto <- shiny::reactive({
      shiny::validate(shiny::need(is.null(erro_areas()), erro_areas()))
      impacto_areas_ativas(plano_impacto(), tipo_impacto())
    })
    sitios_impacto <- shiny::reactive({
      areas_impacto() # Propaga a validação dos números digitados.
      impacto_sitios_ativos(plano_impacto(), tipo_impacto())
    })
    calendario_areas_impacto <- shiny::reactive({
      impacto_calendario_areas(areas_impacto(), campanhas_impacto(), plano_impacto()$calendario_areas)
    })
    resumo_areas_impacto <- shiny::reactive(impacto_resumo_areas(areas_impacto(), calendario_areas_impacto()))
    if (tipo_resolvido == "impacto") {
      shiny::observe({
        ids <- impacto_areas_ativas(plano_impacto(), tipo_impacto())$area_id
        if (!identical(ids, estrutura_areas())) estrutura_areas(ids)
      })
      # A tabela só é remontada ao adicionar/remover/ocultar linhas. Digitar em
      # uma célula atualiza o plano sem deslocar o foco ou apagar outras células.
      output$areas_impacto_editor <- shiny::renderUI({
        ids <- estrutura_areas()
        shiny::req(length(ids))
        plano <- shiny::isolate(plano_impacto())
        shiny::tags$table(class = "obs-areas-tabela", role = "table",
          shiny::tags$thead(shiny::tags$tr(
            shiny::tags$th(scope = "col", "Área / situação"),
            shiny::tags$th(scope = "col", "Nº de sítios"),
            shiny::tags$th(scope = "col", "Subamostras por sítio e campanha"))),
          shiny::tags$tbody(lapply(ids, function(id) {
            a <- plano$areas[plano$areas$area_id == id, ]
            nome <- shiny::textInput(ns(paste0("area_", id, "_nome")), NULL, a$nome, width = "100%")
            nome <- htmltools::tagQuery(nome)$find("input")$addAttrs(`aria-label` = paste("Nome da área", id))$allTags()
            numero <- function(campo, rotulo, valor) {
              tag <- shiny::numericInput(ns(paste0("area_", id, "_", campo)), NULL, valor, min = 1, step = 1, width = "100%")
              htmltools::tagQuery(tag)$find("input")$addAttrs(`aria-label` = paste(rotulo, id))$allTags()
            }
            shiny::tags$tr(`data-area-id` = id,
              shiny::tags$td(nome, shiny::span(class = "obs-area-papel", a$condicao, " · ", id)),
              shiny::tags$td(numero("sitios", "Sítios na área", a$n_sitios)),
              shiny::tags$td(shiny::div(class = "obs-area-quantidade",
                numero("subamostras", "Subamostras por sítio e campanha na área", a$n_subamostras),
                if (a$condicao == "Referência") shiny::tags$button(type = "button", class = "obs-area-remover",
                  `aria-label` = paste("Remover área", id), title = "Remover área de referência",
                  onclick = sprintf("Shiny.setInputValue('%s', '%s', {priority:'event'})", ns("remover_area"), id), "×"))))
          })))
      })
      shiny::outputOptions(output, "areas_impacto_editor", suspendWhenHidden = FALSE)
      shiny::observe({
        plano <- plano_impacto()
        ids <- estrutura_areas()
        novo <- tryCatch({
          for (id in ids) {
            nome <- input[[paste0("area_", id, "_nome")]]
            n <- input[[paste0("area_", id, "_sitios")]]
            sub <- input[[paste0("area_", id, "_subamostras")]]
            if (!is.null(nome)) {
              if (is.null(n) || is.null(sub)) stop("Informe quantidades inteiras positivas.", call. = FALSE)
              plano <- impacto_editar_area(plano, id, nome, n, sub)
            }
          }
          plano
        }, error = identity)
        if (inherits(novo, "error")) erro_areas(conditionMessage(novo)) else {
          erro_areas(NULL)
          if (!identical(novo, shiny::isolate(plano_impacto_rv()))) plano_impacto_rv(novo)
        }
      })
      shiny::observeEvent(input$adicionar_area_referencia, {
        shiny::req(tipo_impacto() != "ba", is.null(erro_areas()))
        plano_impacto_rv(impacto_adicionar_area(plano_impacto()))
      })
      shiny::observeEvent(input$remover_area, {
        plano_impacto_rv(impacto_remover_area(plano_impacto(), input$remover_area))
        erro_areas(NULL)
      })
      shiny::observeEvent(input$editar_areas_protocolo, {
        bslib::nav_select("definicoes_impacto", "Escalas de amostragem", session = session)
      })
      output$areas_impacto_erro <- shiny::renderUI({
        if (!is.null(erro_areas())) shiny::p(class = "text-danger small", role = "alert", erro_areas())
      })
      output$migracao_areas_impacto <- shiny::renderUI({
        if (identical(plano_impacto()$origem, "legado_sem_areas"))
          return(obs_sintese_ui(plano_impacto()$aviso_migracao))
        if (identical(plano_impacto()$origem, "legado"))
          obs_sintese_ui("Plano anterior adaptado: foram preservados os sítios, seus códigos e a distribuição entre áreas. O antigo total de referências não foi aplicado a cada área.")
      })
      sintese_areas <- function() {
        r <- resumo_areas_impacto()
        obs_sintese_ui(shiny::strong(sprintf("%d áreas · %d sítios · %d subamostras por campanha",
          nrow(r), sum(r$n_sitios), sum(r$Registros_por_campanha))),
          shiny::p(class = "mb-0", sprintf("%d registros no estudo, conforme as campanhas previstas para cada área. Quantidades iguais são apenas uma conveniência inicial.", sum(r$Linhas))))
      }
      output$totais_areas_impacto <- shiny::renderUI(sintese_areas())
      output$sintese_subamostras_impacto <- shiny::renderUI(sintese_areas())
    }
    orientacoes_impacto <- shiny::reactive({
      dic <- dicionario_dados()
      ids <- c("impacto_criterios", "impacto_protocolo", "impacto_covariaveis", "impacto_janela", "impacto_registro")
      rbind(data.frame(secao = "Plano", campo = c("Pergunta", ids), orientacao = c(ou_vazio(input$pergunta, "A definir"), vapply(ids, function(id) ou_vazio(input[[id]], "A definir"), character(1)))),
        data.frame(secao = "Colunas de coleta", campo = dic$coluna, orientacao = dic$descricao),
        data.frame(secao = "Sítios", campo = names(sitios_impacto()), orientacao = unname(c(
          sitio = "Código permanente usado na coleta", area_id = "Identificador estável da área, independente do nome",
          area = "Nome editável da área", condicao = "Papel interno: Impacto ou Referência",
          n_subamostras = "Medidas internas por sítio e campanha; não são novos impactos",
          ambiente = "Ambiente compartilhado", fonte_impacto = "Empreendimento ou fonte; sítios não são novas fontes",
          habitat = "Características para comparar com referências", latitude = "Graus decimais",
          longitude = "Graus decimais", criterio_selecao = "Critério escrito antes da coleta", observacoes = "Mudanças e ocorrências")[names(sitios_impacto())])),
        data.frame(secao = "Campanhas", campo = names(campanhas_impacto()), orientacao = c("Código compartilhado entre sítios na mesma campanha", "Antes ou depois do início do impacto", "Data indicativa AAAA-MM-DD", "Fase de maré planejada", "Defina conforme a região; confira comparabilidade sazonal", "Janela, ordem e desvios")),
        escalas_linhas_ficha(input$escala_grupo, input$escala_tamanho_sitio, input$escala_entre_sub, input$escala_entre_sitios, if (tipo_impacto() != "ba") input$escala_controle else "Não se aplica (BA)"),
        data.frame(secao = "Cuidados", campo = paste("Conferir", seq_along(cuidados_impacto)), orientacao = cuidados_impacto))
    })

    # Escalas de amostragem: ao trocar o grupo, os campos recebem a sugestão da tabela.
    shiny::observeEvent(input$escala_grupo, {
      linha <- escala_do_grupo(input$escala_grupo)
      shiny::updateTextInput(session, "escala_entre_sub", value = linha$entre_subamostras)
      shiny::updateTextInput(session, "escala_entre_sitios", value = linha$entre_sitios)
      shiny::updateTextInput(session, "escala_controle", value = linha$separacao_controle)
    })
    shiny::observeEvent(input$ir_escalas, {
      bslib::nav_select("definicoes_impacto", "Escalas de amostragem", session = session)
    })
    output$escala_grupo_orientacao <- shiny::renderUI({
      linha <- escala_do_grupo(ou_vazio(input$escala_grupo, escalas_amostrais$grupo[1]))
      obs_sintese_ui(shiny::strong(linha$grupo),
        shiny::p(class = "mb-1", paste("Subamostra sugerida:", if (nzchar(linha$subamostra)) linha$subamostra else "a definir")),
        shiny::p(class = "mb-0", nota_escalas_amostrais))
    })
    pendencias_impacto <- shiny::reactive({
      campos <- c(pergunta = "Pergunta do estudo", escala_tamanho_sitio = "Tamanho do sítio",
        escala_entre_sub = "Distância entre subamostras", escala_entre_sitios = "Distância entre sítios",
        impacto_criterios = "Critérios de seleção", impacto_protocolo = "Procedimentos e esforço",
        impacto_covariaveis = "Covariáveis e outras mudanças", impacto_janela = "Janela e ordem de visita")
      if (tipo_impacto() != "ba") campos <- c(campos, escala_controle = "Distância até a referência")
      faltam <- campos[vapply(names(campos), function(id) !nzchar(trimws(ou_vazio(input[[id]], ""))), logical(1))]
      if (tipo_impacto() != "ba" && !any(areas_impacto()$condicao == "Referência"))
        faltam <- c(faltam, "Área de referência para a comparação")
      faltam
    })
    output$pendencias_impacto <- shiny::renderUI({
      n <- length(pendencias_impacto())
      shiny::p(class = "small mb-0", if (n) sprintf("%d %s a completar. Consulte a lista no Resumo.",
        n, if (n == 1L) "item essencial" else "itens essenciais")
        else "Campos essenciais preenchidos; confira a revisão no Resumo.")
    })
    output$pendencias_impacto_resumo <- shiny::renderUI({
      faltam <- pendencias_impacto()
      shiny::tagList(
        shiny::strong("Essenciais"),
        if (length(faltam)) shiny::tags$ul(class = "obs-impacto-pendencias-lista", lapply(unname(faltam), shiny::tags$li))
        else shiny::p(class = "small", "Campos preenchidos; revise o conteúdo e as sugestões iniciais antes da coleta."),
        shiny::p(class = "obs-impacto-opcional", shiny::strong("Opcional: "),
          if (nzchar(trimws(ou_vazio(input$impacto_registro, "")))) "Referências e versão do plano registradas."
          else "Se desejar, acrescente referências e versão do plano."))
    })
    output$calendario_metodologia_impacto <- shiny::renderTable(campanhas_impacto()[c("campanha", "periodo", "data_prevista")], rownames = FALSE)
    n_controles_impacto <- shiny::reactive(sum(areas_impacto()$condicao == "Referência"))
    output$escala_aviso <- shiny::renderUI({
      if (tipo_impacto() != "ba" && n_controles_impacto() == 0L)
        obs_sintese_ui("Inclua áreas de referência para representar a comparação CI/BACI.")
    })
    output$escala_esquema <- shiny::renderUI({
      shiny::HTML(desenhar_areas_impacto_svg(areas_impacto(), sitios_impacto()))
    })
    output$escala_tabela <- shiny::renderUI({
      shiny::tagList(escalas_tabela_html(input$escala_grupo), shiny::p(class = "small text-muted mb-0", nota_escalas_amostrais))
    })
    output$escala_metodologia <- shiny::renderUI({
      movel <- escala_grupo_movel(input$escala_grupo)
      shiny::tagList(
        shiny::p(class = "small", shiny::strong("Regra geral: "), "a distância entre sítios deve ser bem maior que a distância entre subamostras (uma ordem de grandeza), com os sítios dentro da pegada do impacto e com habitat similar."),
        shiny::tags$ul(class = "small ps-3",
          shiny::tags$li("Sorteie os sítios respeitando uma distância mínima e revisite os mesmos sítios."),
          shiny::tags$li("Sorteie as subamostras de novo a cada campanha, usando a distância entre subamostras como mínimo."),
          shiny::tags$li("Colete impacto e controle na mesma janela."),
          if (movel) shiny::tags$li("Para grupos móveis, o controle pode ser outro estuário; padronize maré, lua e hora do dia e mantenha esforço idêntico (CPUE).")),
        shiny::p(class = "small mb-1", shiny::strong("Análise: "), "preserve a hierarquia área → sítio → visita → subamostra. A comparação e o modelo precisam ser adaptados ao tipo de estudo, à distribuição da resposta e às dependências entre áreas e sítios."),
        shiny::p(class = "small text-muted mb-0", nota_escalas_amostrais))
    })
    output$sitios_impacto <- DT::renderDT({ DT::datatable(sitios_impacto(), rownames = FALSE, options = list(scrollX = TRUE)) })
    output$campanhas_impacto <- DT::renderDT({ DT::datatable(calendario_areas_impacto(), rownames = FALSE, options = list(scrollX = TRUE)) })
    output$orientacoes_impacto <- DT::renderDT({ DT::datatable(orientacoes_impacto(), rownames = FALSE, options = list(scrollX = TRUE)) })
    output$avaliacao_impacto <- shiny::renderUI({
      r <- resumo_areas_impacto()
      obs_sintese_ui(shiny::strong(sprintf("%d sítios · %d registros por campanha · %d registros no estudo.",
        sum(r$n_sitios), sum(r$Registros_por_campanha), sum(r$Linhas))),
        shiny::p(class = "mb-0", "Subamostras e revisitas não são novos impactos. Sítios dentro da mesma área compartilham contexto; estas contagens não demonstram independência."))
    })

    # Vetor de grupos/níveis limpos
    niveis_primeiro_fator <- shiny::reactive({
      # No impacto as "condições" são os sítios impactados e de referência; no
      # BA (antes–depois) não há controle, então só resta a condição de interesse.
      if (identical(tipo_resolvido, "impacto")) {
        if (identical(tipo_impacto(), "ba")) return("Impacto")
        txt <- ou_vazio(input$fator_niveis, "Impacto, Referência")
        partes <- trimws(unlist(strsplit(txt, ",")))
        partes <- partes[nzchar(partes)]
        {
          shiny::validate(shiny::need(length(partes) == 2L && !anyDuplicated(partes), "Informe duas condições distintas: primeiro impacto, depois referência."))
          partes
        }
      } else {
        txt <- ou_vazio(input$fator_niveis, if (tipo_resolvido == "transversal_comparativo") "Grupo A, Grupo B, Grupo C" else if (tipo_resolvido == "longitudinal") "Caeté, Emboraí Velho, Quatipuru" else "Tambaqui, Gurijuba, Pescada Amarela, Pargo, Camurupim")
        partes <- trimws(unlist(strsplit(txt, ",")))
        partes <- partes[nzchar(partes)]
        if (!length(partes)) c("Grupo 1", "Grupo 2", "Grupo 3") else partes
      }
    })

    segundo_fator <- shiny::reactive({
      tipo_resolvido == "transversal_comparativo" &&
        tipo_transversal() %in% c("dois_fatores", "tempo_fator")
    })
    fator2_coluna <- shiny::reactive({
      nome <- if (identical(tipo_transversal(), "tempo_fator")) "tempo" else gerar_nome_reduzido(ou_vazio(input$fator2_nome, "fator2"))
      shiny::validate(shiny::need(nzchar(nome) && !nome %in% c(fator_nome_limpo(), "ua", "replica", "pool", "lote_origem", "data_coleta", "observacoes"), "Use um nome distinto para o segundo fator."))
      nome
    })
    combinacoes_transversal <- shiny::reactive({
      primeiro <- unique(niveis_primeiro_fator())
      if (!segundo_fator()) return(data.frame(primeiro = primeiro, segundo = "", rotulo = primeiro))
      fator2_coluna()
      txt <- if (identical(tipo_transversal(), "tempo_fator")) ou_vazio(input$ocasioes_transversal, ou_vazio(input$fator2_niveis, "T1, T2")) else ou_vazio(input$fator2_niveis, "Nível 1, Nível 2")
      niveis <- unique(trimws(strsplit(txt, ",")[[1]]))
      niveis <- niveis[nzchar(niveis)]
      shiny::validate(shiny::need(length(niveis) >= 2, "Informe pelo menos dois níveis para o segundo fator."))
      cruzamento <- expand.grid(segundo = niveis, primeiro = primeiro, stringsAsFactors = FALSE)
      cruzamento$rotulo <- paste(cruzamento$primeiro, cruzamento$segundo, sep = " · ")
      cruzamento
    })
    grupos_lista <- shiny::reactive({
      if (tipo_resolvido == "transversal_comparativo") combinacoes_transversal()$rotulo else niveis_primeiro_fator()
    })
    id_amostra <- function(i, pool = FALSE) {
      paste0(if (pool) "pool_" else "uas_", if (segundo_fator()) "combinacao_" else "grupo_", i)
    }

    fator_nome_limpo <- shiny::reactive({
      txt <- ou_vazio(input$fator_nome, if (identical(tipo_resolvido, "impacto")) "situacao" else if (tipo_resolvido == "longitudinal") "estuario" else "grupo")
      gerar_nome_reduzido(txt)
    })

    # Variante do gradiente: eixo contínuo (estações, regressão) ou faixas
    # ordenadas (baixo, médio, alto; ANOVA com contraste de tendência).
    seletor_gradiente <- if (identical(tipo_resolvido, "gradiente")) {
      variante_seletor_server(input, output, ns, variantes_gradiente(), "tipo_gradiente", "continuo")
    }
    tipo_gradiente <- shiny::reactive({
      if (!identical(tipo_resolvido, "gradiente")) return("continuo")
      seletor_gradiente$escolhida()
    })
    gradiente_em_faixas <- shiny::reactive(identical(tipo_gradiente(), "faixas"))
    gradiente_dois_eixos <- shiny::reactive(identical(tipo_gradiente(), "dois_eixos"))
    cuidados_gradiente_atual <- shiny::reactive(unlist(cuidados_gradiente_variante(tipo_gradiente()), use.names = FALSE))
    output$cuidados_gradiente_ui <- shiny::renderUI({
      cd <- cuidados_gradiente_variante(tipo_gradiente())
      shiny::tagList(
        shiny::h6("Na coleta"), shiny::tags$ul(class = "ps-3 small", lapply(cd$coleta, shiny::tags$li)),
        shiny::h6("Na análise"), shiny::tags$ul(class = "ps-3 small", lapply(cd$analise, shiny::tags$li)))
    })
    gradiente2_coluna <- shiny::reactive(gerar_nome_reduzido(ou_vazio(input$gradiente2_nome, "profundidade")))
    gradiente2_unidade <- shiny::reactive(ou_vazio(input$gradiente2_unidade, "m"))
    valores_eixo2 <- shiny::reactive({
      v <- suppressWarnings(as.numeric(trimws(unlist(strsplit(ou_vazio(input$valores_eixo2, "2, 5, 10"), ",")))))
      v <- sort(unique(v[is.finite(v)]))
      if (length(v) < 2L) c(2, 5, 10) else v
    })
    faixas_nomes <- shiny::reactive({
      nomes <- trimws(unlist(strsplit(ou_vazio(input$faixas_nomes, "Baixa, Média, Alta"), ",")))
      nomes <- unique(nomes[nzchar(nomes)])
      if (length(nomes) < 2L) c("Baixa", "Média", "Alta") else nomes
    })
    uas_por_faixa_n <- shiny::reactive({
      n <- suppressWarnings(as.integer(ou_vazio(input$uas_por_faixa, 5)))
      if (!is.finite(n) || n < 1L) 5L else n
    })

    # No gradiente o eixo é uma variável contínua: nome da coluna e unidade.
    gradiente_coluna <- shiny::reactive({
      gerar_nome_reduzido(ou_vazio(input$gradiente_nome, "distancia_fonte"))
    })
    gradiente_unidade <- shiny::reactive({
      ou_vazio(input$gradiente_unidade, "m")
    })

    # Valores das estações ao longo da faixa: seq() igualmente espaçada (modo
    # padrão) ou lista digitada; a planilha segue a ordem crescente dos valores.
    estacoes_valores_eixo1 <- shiny::reactive({
      if (!identical(tipo_resolvido, "gradiente")) return(numeric())
      # Em faixas, cada UA recebe a ordem da sua faixa (1, 2, 3...).
      if (gradiente_em_faixas()) return(rep(seq_along(faixas_nomes()), each = uas_por_faixa_n()))
      modo <- ou_vazio(input$modo_estacoes, "igual")
      if (identical(modo, "livre")) {
        txt <- ou_vazio(input$valores_livres, "50, 100, 150, 200, 250, 300, 350, 400")
        partes <- trimws(unlist(strsplit(txt, ",")))
        valores <- suppressWarnings(as.numeric(partes))
        valores <- valores[is.finite(valores)]
        if (!length(valores)) valores <- c(50, 100, 150, 200, 250)
        return(sort(valores))
      }
      inicio <- as.numeric(ou_vazio(input$estacao_inicio, 50))
      fim <- as.numeric(ou_vazio(input$estacao_fim, 400))
      n <- suppressWarnings(as.integer(ou_vazio(input$n_estacoes, 8)))
      if (identical(modo, "geometrico")) {
        shiny::validate(shiny::need(is.finite(inicio) && is.finite(fim) && inicio > 0 && fim > inicio,
          "Progressão geométrica: informe início positivo e fim maior que o início."))
      }
      if (!is.finite(inicio)) inicio <- 50
      if (!is.finite(fim) || fim <= inicio) fim <- inicio + 350
      if (!is.finite(n) || n < 2L) n <- 8L
      if (identical(modo, "geometrico")) {
        shiny::validate(shiny::need(inicio > 0 && fim > inicio,
          "Progressão geométrica: informe início positivo e fim maior que o início."))
        return(exp(seq(log(inicio), log(fim), length.out = n)))
      }
      seq(inicio, fim, length.out = n)
    })
    # Dois eixos: cada valor do 1º eixo é cruzado com os do 2º (uma estação por combinação).
    estacoes_valores <- shiny::reactive({
      v <- estacoes_valores_eixo1()
      if (gradiente_dois_eixos()) rep(v, each = length(valores_eixo2())) else v
    })
    estacoes_valores2 <- shiny::reactive(rep(valores_eixo2(), times = length(estacoes_valores_eixo1())))

    # Estes lembretes ajudam a revisar escolhas, sem impor limiares universais.
    output$avaliacao_gradiente <- shiny::renderUI({
      shiny::req(identical(tipo_resolvido, "gradiente"))
      valores <- estacoes_valores()
      if (gradiente_em_faixas()) {
        avisos <- c(sprintf("%d faixas × %d UAs = %d UAs. O total não é um cálculo de tamanho amostral.",
          length(faixas_nomes()), uas_por_faixa_n(), length(valores)),
          "Meça o valor do gradiente em cada UA e confira se as faixas não se sobrepõem.",
          "Mantenha as UAs de uma faixa espalhadas, não vizinhas; UAs próximas se parecem só pela proximidade.")
        if (length(faixas_nomes()) > 4L) avisos <- c(avisos, "Mais de quatro faixas: considere tratar o gradiente como contínuo.")
        if (uas_por_faixa_n() < 3L) avisos <- c(avisos, "Com menos de 3 unidades por faixa, faixa e unidade se confundem (pseudorreplicação simples).")
        return(shiny::tags$ul(class = "small", lapply(avisos, shiny::tags$li)))
      }
      avisos <- c(sprintf("%d estações planejadas; faixa de %g a %g %s. O total informado não é um cálculo de tamanho amostral.",
        length(valores), min(valores), max(valores), gradiente_unidade()),
        "Confira extremos, valores intermediários e distância física entre estações. O espaçamento escolhido não comprova independência.")
      if (gradiente_dois_eixos()) avisos <- c(avisos, "Confira se os dois eixos variam de forma independente (sem correlação forte entre eles); a interação só é estimável com combinações bem distribuídas.")
      if (length(valores) < 6L) avisos <- c(avisos, "Menos de 6 estações dificulta ajustar até uma reta; justifique o esforço com literatura e estudo piloto.")
      else if (length(valores) < 10L && !gradiente_dois_eixos()) avisos <- c(avisos, "6 estações permitem uma reta; 10 ou mais permite ver curvatura e dá mais segurança.")
      if (anyDuplicated(valores)) avisos <- c(avisos, "Há valores repetidos no eixo: só conte como réplicas estações distintas cuja independência seja defensável.")
      if (identical(input$gradiente_fontes, "Uma fonte identificada")) avisos <- c(avisos,
        "Uma fonte limita o alcance da conclusão a esse sistema. Estações de referência ajudam a contextualizar, mas não demonstram causalidade.")
      if (identical(input$gradiente_fontes, "Várias fontes / sistemas")) avisos <- c(avisos,
        "Várias fontes exigem identificação do sistema e organização das estações dentro dele. Esta primeira ficha não gera automaticamente essa estrutura.")
      if (identical(input$gradiente_ambiente, "Rio / canal")) avisos <- c(avisos,
        "Confira afluentes, zonas de mistura e mudanças naturais do rio. Não adote uma distância universal de exclusão sem justificativa local.")
      if (identical(input$gradiente_campanhas, "Revisitas às mesmas estações")) avisos <- c(avisos,
        "Revisitas são medidas repetidas, não novas estações independentes. A ficha atual representa uma campanha; o registro temporal precisa ser adaptado.")
      avisos <- c(avisos, "Meça o gradiente em campo e confira se covariáveis variam junto com ele. Subamostras e réplicas de bancada não aumentam o número de estações.",
        "Orientação inicial: confirme as decisões e a análise na literatura específica antes da coleta.")
      shiny::tags$ul(class = "small", lapply(avisos, shiny::tags$li))
    })

    # Códigos sequenciais das estações (E01, E02, ...), na ordem do gradiente.
    estacoes_codigos <- shiny::reactive({
      sprintf(if (gradiente_em_faixas()) "UA%02d" else "E%02d", seq_along(estacoes_valores()))
    })

    # Unidades que recebem pool: os grupos nos delineamentos por comparação;
    # as estações no estudo de gradiente.
    unidades_pool <- shiny::reactive({
      if (identical(tipo_resolvido, "gradiente")) estacoes_codigos() else grupos_lista()
    })

    # Marca do aviso de poucas estações: com menos de 5 pontos fica difícil
    # enxergar a forma da relação ao longo do gradiente (aviso não bloqueia).
    poucas_estacoes <- shiny::reactive({
      identical(tipo_resolvido, "gradiente") && !gradiente_em_faixas() && length(estacoes_valores()) < 6L
    })

    # Vetor de momentos limpos (longitudinal e impacto BA/BACI; vem do campo de texto).
    momentos_lista <- shiny::reactive({
      if (tipo_resolvido == "impacto") return(campanhas_impacto()$campanha)
      padrao <- if (identical(tipo_resolvido, "impacto")) "antes, depois" else "0, 60, 120, 180 dias"
      txt <- ou_vazio(input$momentos, padrao)
      partes <- trimws(unlist(strsplit(txt, ",")))
      partes <- partes[nzchar(partes)]
      if (!length(partes)) {
        if (identical(tipo_resolvido, "impacto")) c("antes", "depois") else c("início", "fim")
      } else {
        if (tipo_resolvido == "longitudinal") shiny::validate(shiny::need(
          length(partes) >= 2 && !anyDuplicated(partes), "Informe pelo menos dois momentos distintos."))
        partes
      }
    })

    dias_longitudinal <- shiny::reactive({
      dias <- suppressWarnings(as.numeric(sub("\\s*dias?\\s*$", "", momentos_lista())))
      shiny::validate(shiny::need(all(is.finite(dias)) && all(dias >= 0) &&
        all(diff(dias) > 0), "Informe momentos em dias crescentes, por exemplo: 0, 60, 120, 180 dias."))
      dias
    })
    # Sorteios locais preservam a semente global e ficam estáveis entre downloads.
    sortear_visitas <- function(n, deslocamento = 0L) {
      tinha <- exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
      if (tinha) anterior <- get(".Random.seed", envir = .GlobalEnv)
      on.exit(if (tinha) assign(".Random.seed", anterior, envir = .GlobalEnv)
        else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) rm(".Random.seed", envir = .GlobalEnv))
      semente <- as.numeric(ou_vazio(input$semente_visitas, 2027))
      shiny::validate(shiny::need(is.finite(semente) && semente >= 1 &&
        semente == floor(semente) && semente < .Machine$integer.max - 100000,
        "Informe uma semente inteira positiva dentro do limite do R."))
      set.seed(as.integer(semente) + deslocamento)
      sample.int(n)
    }
    calendario_longitudinal <- shiny::reactive({
      grupos <- grupos_lista()
      shiny::validate(shiny::need(length(grupos) >= 2 && !anyDuplicated(grupos),
        "Informe pelo menos dois grupos distintos para a comparação longitudinal."))
      dias <- dias_longitudinal()
      janela <- as.integer(ou_vazio(input$janela_dias, 3))
      shiny::validate(shiny::need(is.finite(janela) && janela >= 1,
        "Informe uma janela de visita positiva."))
      inicio <- as.Date(ou_vazio(input$data_inicial, "2027-02-01"))
      shiny::validate(shiny::need(!is.na(inicio), "Informe a data inicial."))
      do.call(rbind, lapply(seq_along(dias), function(j) {
        ordem <- sortear_visitas(length(grupos), j)
        deslocamento <- floor((ordem - 1) * janela / length(grupos))
        data.frame(grupo = grupos, momento = momentos_lista()[j],
          dia_previsto = dias[j], ordem_grupo = ordem,
          deslocamento_dias = deslocamento,
          data_prevista = if (identical(input$relogio, "individual")) "" else
            as.character(inicio + dias[j] + deslocamento), stringsAsFactors = FALSE)
      }))
    })
    ordem_longitudinal <- function(df, chave) {
      ordem <- integer(nrow(df))
      for (i in seq_along(unique(chave))) {
        idx <- which(chave == unique(chave)[i])
        ordem[idx] <- sortear_visitas(length(idx), 1000L + i)
      }
      ordem
    }
    unidades_longitudinal <- shiny::reactive({
      coleta <- tabela_coleta_dados()
      colunas <- c(unidade_coluna_nome(), fator_nome_limpo(), "replica")
      unidades <- unique(coleta[colunas])
      unidades$data_inicio <- if (identical(input$relogio, "individual")) "" else
        as.character(as.Date(ou_vazio(input$data_inicial, "2027-02-01")))
      extras <- trimws(strsplit(ou_vazio(input$caracteristicas_base, "area, densidade_inicial"), ",")[[1]])
      extras <- c(ou_vazio(input$agrupamento, "local_origem"), extras[nzchar(extras)])
      extras <- vapply(extras[nzchar(extras)], gerar_nome_reduzido, character(1))
      shiny::validate(shiny::need(!anyDuplicated(c(names(unidades), extras)),
        "Use nomes distintos para características de partida e identificação."))
      for (nome in extras) unidades[[nome]] <- ""
      unidades
    })
    shiny::observeEvent(input$conferir_locais, {
      shiny::updateTabsetPanel(session, "etapas", selected = "Ficha do delineamento")
      shiny::updateTabsetPanel(session, "planilhas_ficha", selected = "Unidades e características de partida")
    }, ignoreInit = TRUE)
    alcance_comparacao <- shiny::reactive({
      switch(comparacao_ambiental_efetiva(),
        faixas = "As diferenças serão interpretadas como associadas às faixas deste sistema estudado, no período informado. As estações descrevem a variação dentro do sistema; não são réplicas de outros estuários ou costas.",
        especificos = "As diferenças serão interpretadas como associadas aos ambientes estudados, nos locais e no período de coleta informados; não identificarão qual variável ambiental as produziu.",
        categorias = "A associação entre categoria e resposta dependerá de ambientes distintos em cada categoria. O número e a seleção desses ambientes deverão ser descritos no projeto; UAs de cultivo não serão usadas como sua contagem. Outras características que acompanham a categoria poderão contribuir para as diferenças, na região e no período estudados.",
        "As diferenças serão interpretadas como associadas aos grupos estudados, considerando os locais, o período e os critérios de seleção informados, sem estabelecer uma causa específica.")
    })
    output$aviso_comparacao_ambiental <- shiny::renderUI({
      if (identical(comparacao_ambiental_efetiva(), "categorias"))
        shiny::div(class = "alert alert-warning small mt-2 mb-0",
          "Para comparar categorias, a réplica é o ambiente. Vários tanques no mesmo reservatório descrevem aquele reservatório, mas não substituem outros reservatórios da mesma categoria.")
    })
    orientacoes_contexto <- shiny::reactive({
      data.frame(secao = "Planejamento", campo = c("Tipo de unidade", "Alcance da comparação", "Terminologia"),
        orientacao = c(if (identical(input$tipo_unidade, "instaladas")) obs_instaladas else
          if (identical(input$tipo_unidade, "naturais")) "Unidades naturais." else if (identical(input$tipo_unidade, "estacao")) "Estação ou ponto de coleta: uma UA por linha; os itens físicos compõem a amostra dessa estação." else "Tipo de unidade não informado.",
          alcance_comparacao(), obs_termos))
    })
    cuidados_longitudinal <- c(
      "Mesmo código em todas as visitas = mesma UA. Unidades novas a cada momento são cortes transversais sucessivos.",
      "Várias medidas da mesma UA (peixes do tanque, por exemplo) viram um valor-resumo por visita, com n_medidas; não aumentam o número de UAs.",
      "UAs próximas compartilham fluxo, manejo e eventos. Registre o local de cada UA e justifique o espaçamento com o piloto.",
      "Visite todos os grupos na mesma janela curta, com ordem sorteada e protocolo, horário e maré comparáveis.",
      "Anote as características de partida: desequilíbrios pedem recrutamento mais equilibrado ou covariáveis.",
      "Zero observado é resposta válida; célula vazia é medida não obtida. Mantenha o código da UA e registre o motivo em observacoes.",
      "Perdas podem depender do resultado (despesca antecipada dos viveiros que mais cresceram). Registre-as.",
      "Com inícios diferentes, conte os dias desde o início de cada UA e guarde a data real em data_inicio.",
      "Analise grupo × tempo respeitando a dependência dentro da UA. Linhas não são UAs, e não se testa cada momento em separado.",
      "Mais de seis momentos pede revisão com o Monitoramento. A previsão de perdas não calcula tamanho amostral nem poder."
    )
    orientacoes_longitudinal <- shiny::reactive({
      dic <- dicionario_dados()
      rbind(orientacoes_contexto(), data.frame(secao = "Planejamento", campo = c("Pergunta", "Medidas previstas por visita", "Linha de base", "Características de partida", "Referência temporal", "Semente"),
        orientacao = c(ou_vazio(input$pergunta, "A definir"), as.character(ou_vazio(input$n_medidas, 60)),
          as.character(ou_vazio(input$linha_base, TRUE)), ou_vazio(input$caracteristicas_base, "A definir"),
          ou_vazio(input$relogio, "comum"), as.character(ou_vazio(input$semente_visitas, 2027)))),
        data.frame(secao = "Colunas", campo = dic$coluna, orientacao = dic$descricao),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_longitudinal)), orientacao = cuidados_longitudinal))
    })
    output$unidades_longitudinal <- DT::renderDT({
      DT::datatable(unidades_longitudinal(), rownames = FALSE, options = list(scrollX = TRUE, pageLength = 10))
    })
    output$orientacoes_longitudinal <- DT::renderDT({
      DT::datatable(orientacoes_longitudinal(), rownames = FALSE,
        colnames = c("Seção", "Campo", "Orientação"),
        class = "display compact cell-border stripe",
        options = list(scrollX = TRUE, pageLength = 10,
          language = list(search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
            info = "Mostrando _START_ a _END_ de _TOTAL_ orientações", infoEmpty = "Nenhuma orientação",
            zeroRecords = "Nenhuma orientação encontrada", infoFiltered = "(de _MAX_ orientações)",
            paginate = list(previous = "Anterior", "next" = "Próxima"))))
    })
    output$calendario_longitudinal <- shiny::renderTable({ calendario_longitudinal() }, rownames = FALSE)
    output$cuidados_longitudinal <- shiny::renderUI({ shiny::tags$ul(lapply(cuidados_longitudinal, shiny::tags$li)) })
    output$avisos_longitudinal <- shiny::renderUI({
      avisos <- character()
      dias <- dias_longitudinal()
      if (length(dias) > 6) avisos <- c(avisos, "Mais de seis momentos: confira se a pergunta pertence ao Monitoramento.")
      if (isTRUE(ou_vazio(input$linha_base, TRUE)) && dias[1] != 0) avisos <- c(avisos, "Linha de base marcada: considere incluir o momento 0 ou justifique o primeiro momento.")
      if (length(dias) > 2 && length(unique(diff(dias))) > 1) avisos <- c(avisos, "Intervalos desiguais: justifique e considere o tempo real na análise.")
      if (ou_vazio(input$janela_dias, 3) > 3) avisos <- c(avisos, "Janela maior que três dias: confira se os grupos permanecem comparáveis.")
      if (ou_vazio(input$janela_dias, 3) > min(diff(dias))) avisos <- c(avisos, "As janelas dos momentos podem se sobrepor. Revise o calendário.")
      shiny::tagList(shiny::p(class = "small", sprintf("Iniciar com %d UAs por grupo; %d no total. A previsão de perdas é uma suposição do planejamento.", n_longitudinal(), n_longitudinal() * length(grupos_lista()))),
        shiny::tags$ul(class = "small text-warning", lapply(avisos, shiny::tags$li)))
    })

    # Coluna do identificador da unidade: no longitudinal é o campo próprio; no
    # impacto é o sítio (repetido nos momentos) ou, no CI, a UA de sempre.
    unidade_coluna_nome <- shiny::reactive({
      if (identical(tipo_resolvido, "longitudinal")) {
        gerar_nome_reduzido(ou_vazio(input$coluna_unidade, "mesa"))
      } else if (identical(tipo_resolvido, "impacto")) {
        gerar_nome_reduzido(ou_vazio(input$coluna_unidade, "sitio"))
      } else {
        "ua"
      }
    })

    amostras_memoria <- new.env(parent = emptyenv())
    chave_amostra <- function(grupo, pool = FALSE) paste(if (segundo_fator()) "combinacao" else "grupo", grupo, if (pool) "pool" else "uas", sep = "::")
    shiny::observe({
      if (!identical(tipo_resolvido, "transversal_comparativo")) return()
      grupos <- grupos_lista()
      for (i in seq_along(grupos)) for (pool in c(FALSE, TRUE)) {
        valor <- input[[id_amostra(i, pool)]]
        if (!is.null(valor)) amostras_memoria[[chave_amostra(grupos[i], pool)]] <- valor
      }
    })
    uas_por_grupo <- shiny::reactive({
      grupos <- grupos_lista()
      valores <- vapply(seq_along(grupos), function(i) {
        valor <- if (tipo_resolvido == "transversal_comparativo") input[[id_amostra(i)]] else input$n_uas
        padrao <- if (identical(tipo_resolvido, "transversal_comparativo")) ou_vazio(amostras_memoria[[chave_amostra(grupos[i])]], 5) else 5
        valor <- as.numeric(ou_vazio(valor, padrao))
        shiny::validate(shiny::need(is.finite(valor) && valor >= 1 && valor == floor(valor), "Informe um número inteiro positivo de UAs por categoria."))
        as.integer(valor)
      }, integer(1))
      stats::setNames(valores, grupos)
    })

    output$ui_amostra_categorias <- shiny::renderUI({
      grupos <- grupos_lista()
      combinacoes <- combinacoes_transversal()
      linhas <- lapply(seq_along(grupos), function(i) {
        categoria <- combinacoes$primeiro[i]
        padrao <- 1L
        shiny::tags$tr(
          shiny::tags$td(categoria),
          if (segundo_fator()) shiny::tags$td(combinacoes$segundo[i]),
          shiny::tags$td(shiny::numericInput(ns(id_amostra(i)), NULL,
            value = shiny::isolate(ou_vazio(input[[id_amostra(i)]], ou_vazio(amostras_memoria[[chave_amostra(grupos[i])]], 5))), min = 1, step = 1, width = "100%")),
          shiny::tags$td(style = if (!isTRUE(input$amostras_compostas)) "display:none", shiny::numericInput(ns(id_amostra(i, TRUE)), NULL,
            value = shiny::isolate(ou_vazio(input[[id_amostra(i, TRUE)]], ou_vazio(amostras_memoria[[chave_amostra(grupos[i], TRUE)]], padrao))), min = 1, max = 50, step = 1, width = "100%"))
        )
      })
      composta <- isTRUE(input$amostras_compostas)
      shiny::tags$table(class = "obs-amostra-tabela",
        shiny::tags$caption(class = "small text-muted", style = "caption-side: top; text-align: left;",
          sprintf("Cada UA é: %s. %s", ou_vazio(input$unidade_item, "item a definir"),
            if (composta) "Itens/UA indica quantos itens são misturados numa mesma UA (pool)."
            else "Sem pool: cada UA é uma unidade física só.")),
        shiny::tags$thead(shiny::tags$tr(shiny::tags$th(ou_vazio(input$fator_nome, "Categoria")),
          if (segundo_fator()) shiny::tags$th(if (identical(tipo_transversal(), "tempo_fator")) "Ocasião" else ou_vazio(input$fator2_nome, "Segundo fator")),
          shiny::tags$th("UAs"), shiny::tags$th(style = if (!composta) "display:none", "Itens/UA (pool)"))),
        shiny::tags$tbody(linhas))
    })

    # Campos de pool desigual por unidade (grupo ou estação)
    output$ui_pools_grupos <- shiny::renderUI({
      unidades <- unidades_pool()
      gradiente <- identical(tipo_resolvido, "gradiente")
      impacto <- identical(tipo_resolvido, "impacto")
      valores <- if (gradiente) estacoes_valores() else NULL
      if (gradiente && (gradiente_em_faixas() || gradiente_dois_eixos())) {
        return(shiny::numericInput(ns("pool_faixas"), "Itens em cada UA:",
          value = shiny::isolate(ou_vazio(input$pool_faixas, 1)), min = 1, max = 50, step = 1, width = "180px"))
      }
      if (gradiente) {
        # Uma estação por linha, como as categorias do transversal. Arredondar
        # aqui melhora a leitura sem alterar os valores usados na planilha.
        linhas <- lapply(seq_along(unidades), function(i) {
          campo <- paste0("pool_grupo_", i)
          shiny::tags$tr(
            shiny::tags$td(style = "color: #0F3B5F; font-weight: 600;", unidades[i]),
            shiny::tags$td(format(round(valores[i], 2), trim = TRUE, decimal.mark = ",", nsmall = 0)),
            shiny::tags$td(shiny::numericInput(ns(campo), NULL,
              value = shiny::isolate(ou_vazio(input[[campo]], 1)),
              min = 1, max = 50, step = 1, width = "100%")))
        })
        return(shiny::tags$table(class = "obs-amostra-tabela obs-estacoes-tabela",
          shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Estação / local"),
            shiny::tags$th(paste0("Valor (", gradiente_unidade(), ")")),
            shiny::tags$th("Itens por estação (pool)"))),
          shiny::tags$tbody(linhas)))
      }
      padroes_bexiga <- if (tipo_resolvido == "transversal_comparativo") {
        c()
      } else c(Tambaqui = 1, Gurijuba = 3, `Pescada Amarela` = 2, Pargo = 1, Camurupim = 1)

      campos <- lapply(seq_along(unidades), function(i) {
        u <- unidades[i]
        # No gradiente e no impacto o pool padrão de cada unidade é 1; nos
        # grupos comparativos valem os padrões das espécies de bexiga natatória.
        val_default <- if (gradiente || impacto || tipo_resolvido == "transversal_comparativo") 1 else if (u %in% names(padroes_bexiga)) padroes_bexiga[[u]] else if (i == 2) 3 else 1
        shiny::div(class = "border rounded p-2 bg-light text-center",
          shiny::tags$b(class = "d-block text-truncate small mb-1", title = u, u),
          # Sob o código da estação aparece o valor dela no gradiente.
          if (gradiente) shiny::tags$span(class = "d-block small text-muted mb-1", paste(valores[i], gradiente_unidade())),
          shiny::numericInput(
            ns(paste0("pool_grupo_", i)), NULL,
            value = val_default, min = 1, max = 50, step = 1, width = "100%"
          )
        )
      })
      shiny::div(class = "obs-pool-grid", campos)
    })

    # Vetor numérico de pools por unidade (grupo ou estação)
    pools_por_grupo <- shiny::reactive({
      if (tipo_resolvido == "longitudinal") return(stats::setNames(rep(1L, length(grupos_lista())), grupos_lista()))
      unidades <- unidades_pool()
      if (identical(tipo_resolvido, "gradiente") && (gradiente_em_faixas() || gradiente_dois_eixos())) {
        val <- as.numeric(ou_vazio(input$pool_faixas, 1))
        shiny::validate(shiny::need(is.finite(val) && val >= 1 && val == floor(val), "Informe um número inteiro positivo de itens por UA."))
        return(stats::setNames(rep(as.integer(val), length(unidades)), unidades))
      }
      if (!tipo_resolvido %in% c("transversal_comparativo", "gradiente") && (is.null(input$tipo_pool) || identical(input$tipo_pool, "igual"))) {
        val <- as.integer(ou_vazio(input$pool_unico, 1))
        return(stats::setNames(rep(val, length(unidades)), unidades))
      }
      gradiente <- identical(tipo_resolvido, "gradiente")
      impacto <- identical(tipo_resolvido, "impacto")
      vals <- vapply(seq_along(unidades), function(i) {
        padrao <- if (!gradiente && !impacto && i == 2) 3 else 1
        if (tipo_resolvido == "transversal_comparativo") {
          padrao <- ou_vazio(amostras_memoria[[chave_amostra(unidades[i], TRUE)]], 1L)
          if (identical(input$amostras_compostas, FALSE)) return(1L)
        }
        campo <- if (tipo_resolvido == "transversal_comparativo") id_amostra(i, TRUE) else paste0("pool_grupo_", i)
        valor <- as.numeric(ou_vazio(input[[campo]], padrao))
        shiny::validate(shiny::need(is.finite(valor) && valor >= 1 && valor == floor(valor), "Informe um número inteiro positivo de itens por UA."))
        as.integer(valor)
      }, integer(1))
      stats::setNames(vals, unidades)
    })

    # Verificação de homogeneidade do pool
    pools_iguais <- shiny::reactive({
      pools <- pools_por_grupo()
      length(unique(pools)) <= 1
    })

    # Alerta visual de diagnóstico
    output$alerta_pool_diagnostico <- shiny::renderUI({
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        resumo <- resumo_transversal()
        return(shiny::p(class = "obs-nota", sprintf("Total: %d UAs · %d linhas · %d unidades físicas (%s).",
          sum(resumo$UAs), sum(resumo$UAs), sum(resumo[["Itens previstos"]]), ou_vazio(input$unidade_item, "item a definir"))))
      }
      # No gradiente este espaço é o resumo do plano: estações, linhas e a
      # análise indicada (regressão), com aviso quando há poucas estações.
      if (identical(tipo_resolvido, "gradiente")) {
        n <- length(estacoes_valores())
        coluna <- gradiente_coluna()
        if (gradiente_em_faixas()) {
          return(shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
            shiny::tags$b(sprintf("✓ %d faixas × %d UAs = %d linhas. ", length(faixas_nomes()), uas_por_faixa_n(), n)),
            "Análise indicada: ", shiny::tags$b("ANOVA de um fator com contraste de tendência"), "."))
        }
        if (gradiente_dois_eixos()) {
          return(shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
            shiny::tags$b(sprintf("✓ %d × %d valores = %d estações. ", length(estacoes_valores_eixo1()), length(valores_eixo2()), n)),
            "Análise indicada: ", shiny::tags$b(sprintf("regressão múltipla da resposta contra %s e %s", coluna, gradiente2_coluna())), "."))
        }
        if (poucas_estacoes()) {
          return(shiny::div(class = "alert alert-warning py-2 px-3 small mb-0",
            style = "border-left: 4px solid #E89B3C !important;",
            shiny::tags$b(sprintf("⚠ Resumo do plano: %d estações = %d linhas. ", n, n)),
            "Poucos pontos dificultam enxergar a forma da relação ao longo do gradiente. ",
            "Análise indicada: ", shiny::tags$b(sprintf("regressão da resposta contra %s", coluna)), "."
          ))
        }
        return(shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
          shiny::tags$b(sprintf("✓ Resumo do plano: %d estações = %d linhas. ", n, n)),
          "Análise indicada: ", shiny::tags$b(sprintf("regressão da resposta contra %s", coluna)), "."
        ))
      }
      # No impacto a análise indicada depende do tipo de pergunta (CI, BA ou
      # BACI), então o diagnóstico do pool aponta para o modelo da aba 4 em vez
      # de cravar uma ANOVA específica.
      if (identical(tipo_resolvido, "impacto")) {
        return(obs_sintese_ui("A análise precisa considerar áreas, sítios dentro de cada área, subamostras e revisitas. Consulte Modelo e cuidados; não há indicação automática de teste para essa hierarquia."))
      }

      pools <- pools_por_grupo()
      iguais <- pools_iguais()

      if (iguais) {
        k <- pools[1]
        shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
          shiny::tags$b("✓ Pools homogêneos (k = ", k, " itens por UA em todos os grupos). "),
          "A variabilidade intra-grupo não foi distorcida pelo tamanho amostral da mistura. ",
          "Análise indicada: ", shiny::tags$b("ANOVA de um fator clássica"), "."
        )
      } else {
        shiny::div(class = "alert alert-warning py-2 px-3 small mb-0",
          style = "border-left: 4px solid #E89B3C !important;",
          shiny::tags$b("⚠ Atenção: unidades amostrais com pools diferentes. "),
          "A média de uma amostra composta varia menos quanto mais itens ela reúne (Var = σ²/k), gerando heterocedasticidade estrutural. ",
          shiny::tags$br(),
          "Análise recomendada: ", shiny::tags$b("ANOVA de Welch com pós-teste de Games-Howell"), ", que não exige variâncias iguais."
        )
      }
    })

    # Títulos numerados dos cartões do impacto: o CI esconde o cartão de
    # momentos, então o número do pool e das variáveis muda conforme o tipo.
    output$titulo_pool_impacto <- shiny::renderUI({
      num <- if (identical(tipo_impacto(), "ci")) " 2." else " 3."
      shiny::h5(shiny::icon("layer-group"), num, " Composição da Unidade Amostral (Pool)")
    })
    output$titulo_variaveis_impacto <- shiny::renderUI({
      shiny::h5(shiny::icon("list-check"), " 3. Variáveis de resposta")
    })
    # Contagem ao vivo dos sítios, logo abaixo dos dois campos de quantidade.
    output$resumo_sitios_impacto <- shiny::renderUI({
      a <- areas_impacto()
      shiny::p(class = "small mb-0", shiny::strong(sprintf("Total: %d sítios em %d áreas", sum(a$n_sitios), nrow(a))))
    })

    # Campos de variáveis de resposta
    respostas_memoria <- new.env(parent = emptyenv())
    resposta_editada <- function(campo, padrao) {
      valor <- shiny::isolate(input[[campo]])
      if (is.null(valor)) valor <- respostas_memoria[[campo]]
      # Campo apagado é uma edição: só NULL admite o valor inicial de exemplo.
      if (is.null(valor)) padrao else valor
    }
    shiny::observe({
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n)) for (prefixo in c("var_nome_", "var_unidade_")) {
        campo <- paste0(prefixo, i)
        valor <- input[[campo]]
        if (!is.null(valor)) respostas_memoria[[campo]] <- valor
      }
    })
    output$ui_vars_resposta_campos <- shiny::renderUI({
      n_vars <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      # No delineamento de impacto a resposta é uma condição do ambiente medida
      # nos sítios, então as sugestões acompanham o tipo de plano: variáveis
      # clássicas de qualidade de água, e não as de bancada dos comparativos.
      if (identical(tipo_resolvido, "impacto")) {
        padroes_nome <- c("oxigenio_dissolvido", "turbidez", "condutividade", "amonia_total", "solidos_suspensos")
        padroes_unid <- c("mg/L", "NTU", "µS/cm", "mg/L", "mg/L")
      } else if (tipo_resolvido == "longitudinal") {
        padroes_nome <- c("altura", "sobrevivencia")
        padroes_unid <- c("mm", "%")
      } else if (tipo_resolvido == "gradiente") {
        padroes_nome <- c("abundancia", "biomassa")
        padroes_unid <- c("ind/unidade de esforço", "g/unidade de esforço")
      } else {
        padroes_nome <- c("colesterol", "lipideos_totais", "umidade", "proteina_bruta", "cinzas")
        padroes_unid <- c("mg/100g", "g", "%", "%", "%")
      }

      itens <- lapply(seq_len(n_vars), function(i) {
        nome_sug <- if (i <= length(padroes_nome)) padroes_nome[i] else paste0("resposta_", i)
        unid_sug <- if (i <= length(padroes_unid)) padroes_unid[i] else "unidade"

        shiny::div(class = "obs-var-linha border rounded bg-light",
          shiny::tags$span(class = "obs-var-rotulo", i),
          shiny::textInput(ns(paste0("var_nome_", i)), NULL,
            value = if (tipo_resolvido == "transversal_comparativo") resposta_editada(paste0("var_nome_", i), nome_sug) else nome_sug, placeholder = "Nome da variável", width = "100%"),
          shiny::textInput(ns(paste0("var_unidade_", i)), NULL,
            value = if (tipo_resolvido == "transversal_comparativo") resposta_editada(paste0("var_unidade_", i), unid_sug) else unid_sug, placeholder = "Unidade", width = "100%")
        )
      })
      # Rótulos das colunas aparecem uma única vez, no topo da lista compacta.
      cabecalho <- shiny::div(class = "obs-var-cab",
        shiny::tags$span(class = "obs-var-rotulo", ""),
        shiny::tags$span(class = "small text-muted", style = "width: 100%;", "Nome da variável"),
        shiny::tags$span(class = "small text-muted", style = "width: 100%;", "Unidade de medida")
      )
      do.call(shiny::tagList, c(list(cabecalho), itens))
    })

    # Tabela Tidy Completa
    tabela_coleta_dados <- shiny::reactive({
      validar_tempo_transversal()
      # No gradiente há uma linha por estação, na ordem crescente dos valores,
      # com a coluna do gradiente preenchida e as respostas vazias.
      if (tipo_resolvido == "impacto") {
        sitios <- sitios_impacto()
        campanhas <- campanhas_impacto()
        df <- impacto_registros_coleta(sitios, calendario_areas_impacto())
        names(df)[names(df) == "sitio"] <- unidade_coluna_nome()
        if (tipo_impacto() != "ba" && fator_nome_limpo() != "condicao") {
          shiny::validate(shiny::need(!fator_nome_limpo() %in% names(df),
            "Use um nome de condição diferente das colunas de área, sítio, campanha e subamostra."))
          df[[fator_nome_limpo()]] <- grupos_lista()[match(df$condicao, c("Impacto", "Referência"))]
        }
        df$data_real <- ""
        df$esforco_real <- ""
        df$observacoes <- ""
        shiny::validate(shiny::need(!anyDuplicated(names(df)), "Use nomes distintos para sítio, condição e colunas de coleta."))
      } else if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        codigos <- estacoes_codigos()
        pools <- pools_por_grupo()
        df <- data.frame(
          ua = codigos,
          faixa = rep(faixas_nomes(), each = uas_por_faixa_n()),
          valor_gradiente = "",
          pool = unname(pools[codigos]),
          stringsAsFactors = FALSE
        )
        names(df)[names(df) == "valor_gradiente"] <- gradiente_coluna()
      } else if (identical(tipo_resolvido, "gradiente")) {
        valores <- estacoes_valores()
        codigos <- estacoes_codigos()
        pools <- pools_por_grupo()
        df <- data.frame(
          estacao = codigos,
          valor_gradiente = valores,
          pool = unname(pools[codigos]),
          stringsAsFactors = FALSE
        )
        names(df)[names(df) == "valor_gradiente"] <- gradiente_coluna()
        if (gradiente_dois_eixos()) {
          shiny::validate(shiny::need(gradiente2_coluna() != gradiente_coluna(), "Use nomes diferentes para os dois eixos."))
          df <- cbind(df[1:2], stats::setNames(data.frame(estacoes_valores2()), gradiente2_coluna()), df["pool"])
        }
      } else if (identical(tipo_resolvido, "impacto") && identical(tipo_impacto(), "ba")) {
        # Antes–Depois (BA): só os sítios impactados, repetidos nos momentos.
        # Não há coluna de condição — o próprio sítio é o seu controle.
        n_sitios <- max(1L, as.integer(ou_vazio(input$n_uas, 3)))
        pools <- pools_por_grupo()
        unidade_col <- unidade_coluna_nome()
        df <- data.frame(
          ua = seq_len(n_sitios),
          pool = rep(unname(pools[1]), n_sitios),
          stringsAsFactors = FALSE
        )
        momentos <- momentos_lista()
        df <- df[rep(seq_len(nrow(df)), each = length(momentos)), , drop = FALSE]
        df$momento <- rep(momentos, times = n_sitios)
        rownames(df) <- NULL
        names(df)[names(df) == "ua"] <- unidade_col
      } else {
      grupos <- grupos_lista()
      n_uas <- max(1L, as.integer(ou_vazio(input$n_uas, if (identical(tipo_resolvido, "impacto")) 3 else 5)))
      if (tipo_resolvido == "longitudinal") n_uas <- n_longitudinal()
      fator_col <- fator_nome_limpo()
      pools <- pools_por_grupo()

      quantidades <- if (tipo_resolvido == "transversal_comparativo") unname(uas_por_grupo()[grupos]) else rep(n_uas, length(grupos))
      total_linhas <- sum(quantidades)
      df <- data.frame(
        ua = seq_len(total_linhas),
        fator = rep(grupos, times = quantidades),
        replica = unlist(lapply(quantidades, seq_len), use.names = FALSE),
        pool = rep(unname(pools[grupos]), times = quantidades),
        stringsAsFactors = FALSE
      )
      names(df)[names(df) == "fator"] <- fator_col
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
        df$sitio <- unlist(sitios_transversal(), use.names = FALSE)
      # Quando o plano pede localização, cada UA recebe as coordenadas previstas
      # e a precisão exigida. Os valores ficam em branco até a definição em mapa
      # ou em campo; não são coordenadas inventadas pela Trilha.
      if (identical(tipo_resolvido, "transversal_comparativo") &&
          estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) {
        df$latitude_wgs84 <- ""
        df$longitude_wgs84 <- ""
        df$precisao_gps_m <- as.integer(ou_vazio(input$precisao_gps_m, 5))
      }
      if (segundo_fator()) {
        combinacoes <- combinacoes_transversal()
        df[[fator_col]] <- rep(combinacoes$primeiro, times = quantidades)
        df[[fator2_coluna()]] <- rep(combinacoes$segundo, times = quantidades)
        colunas <- c("ua", fator_col, fator2_coluna(), "replica", "pool")
        if (estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) {
          colunas <- c(colunas, "latitude_wgs84", "longitude_wgs84", "precisao_gps_m")
        }
        df <- df[colunas]
      }

      # No longitudinal e no impacto (BA ou BACI) a planilha fica longa: cada
      # unidade repete a mesma linha de identificação em todos os momentos, com
      # o mesmo id. No impacto CI (só depois) a planilha fica como o transversal.
      repetir_momentos <- identical(tipo_resolvido, "longitudinal") ||
        (identical(tipo_resolvido, "impacto") && impacto_com_momentos())
      if (repetir_momentos) {
        momentos <- momentos_lista()
        df <- df[rep(seq_len(nrow(df)), each = length(momentos)), , drop = FALSE]
        df$momento <- rep(momentos, times = total_linhas)
        rownames(df) <- NULL
        names(df)[names(df) == "ua"] <- unidade_coluna_nome()
      } else if (identical(tipo_resolvido, "impacto")) {
        # CI: o identificador da UA é o sítio, sem eixo de tempo.
        names(df)[names(df) == "ua"] <- unidade_coluna_nome()
      }
      }

      if (tipo_resolvido == "longitudinal") {
        shiny::validate(shiny::need(!anyDuplicated(c(unidade_coluna_nome(), fator_col,
          "replica", "momento", "data_prevista", "ordem_grupo", "ordem_visita", "data_real", "n_medidas", "status_ua", "motivo_ausencia", "observacoes")),
          "Use nomes distintos para o identificador, fator e colunas de acompanhamento."))
        df$pool <- NULL
        calendario <- calendario_longitudinal()
        chave <- paste(df[[fator_col]], df$momento)
        idx <- match(chave, paste(calendario$grupo, calendario$momento))
        df$data_prevista <- calendario$data_prevista[idx]
        df$ordem_grupo <- calendario$ordem_grupo[idx]
        df$ordem_visita <- ordem_longitudinal(df, chave)
        df$data_real <- ""
        df$n_medidas <- ""
        df$status_ua <- ""
        df$motivo_ausencia <- ""
        df$observacoes <- ""
      }

      n_vars <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n_vars)) {
        col_nome <- gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)))
        if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal", "impacto") &&
            col_nome %in% c(names(df), "lote_origem", "data_coleta", "observacoes")) {
          stop("Use nomes distintos para as respostas e para as colunas de identificação.", call. = FALSE)
        }
        df[[col_nome]] <- ""
      }
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        df$lote_origem <- ""
        df$data_coleta <- ""
        df$observacoes <- ""
      }
      if (anyDuplicated(names(df))) stop("Use nomes distintos para as respostas e para as colunas de identificação.", call. = FALSE)
      df
    })

    # Dicionário de variáveis
    dicionario_dados <- shiny::reactive({
      if (tipo_resolvido == "impacto") {
        nomes <- names(tabela_coleta_dados())
        respostas <- vapply(seq_len(max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))),
          function(i) gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i))), character(1))
        unidades <- vapply(seq_along(respostas), function(i) ou_vazio(input[[paste0("var_unidade_", i)]], "unidade"), character(1))
        descricao <- c("Sítio permanente; registre ambiente e fonte na aba sitios", "Campanha compartilhada por todos os sítios", "Antes ou depois do início previsto do impacto", "Data indicativa no formato AAAA-MM-DD", "Medida interna ao sítio nesta campanha; não é réplica de impacto", "Data efetiva da coleta", "Esforço efetivamente realizado, com unidade definida no protocolo", "Desvios do protocolo e motivos de ausências")
        names(descricao) <- c(unidade_coluna_nome(), "campanha", "periodo", "data_prevista", "subamostra", "data_real", "esforco_real", "observacoes")
        descricao[c("area_id", "area", "condicao", "subamostra_id")] <- c("Identificador estável da área; liga sítios, visitas e subamostras",
          "Nome da área; renomeá-la não altera seus vínculos", "Condição interna: Impacto ou Referência",
          "Chave única de sítio, campanha e subamostra; independe do nome da área")
        if (tipo_impacto() != "ba") descricao[fator_nome_limpo()] <- "Condição: primeiro impacto, depois referência"
        descricao[respostas] <- paste("Resposta medida em", unidades)
        return(data.frame(coluna = nomes, tipo = ifelse(nomes %in% respostas, "Resposta a medir", "Identificação / campo"), papel = ifelse(nomes %in% respostas, "Resposta", "Delineamento e protocolo"), unidade = ifelse(nomes %in% respostas, unidades[match(nomes, respostas)], ""), descricao = unname(descricao[nomes])))
      }
      # No gradiente o eixo é quantitativo contínuo e a unidade é a estação.
      if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        df_dict <- data.frame(
          coluna = c("ua", "faixa", gradiente_coluna(), "pool"),
          tipo = c("Identificador", "Qualitativa ordinal", "Quantitativa contínua", "Contagem (itens por UA)"),
          papel = c("Identificador da UA", "Faixa do gradiente (fator ordenado)", "Valor medido do gradiente na UA", "Amostra composta (pool)"),
          unidade = c("", "", gradiente_unidade(), "indivíduos/porções"),
          descricao = c(
            "Código da unidade amostral",
            paste("Faixa a que a UA pertence, da menor para a maior:", paste(faixas_nomes(), collapse = ", ")),
            "Valor do gradiente medido em campo; preencha para conferir se a UA caiu na faixa prevista",
            "Itens misturados fisicamente numa amostra composta (pool = 1 indica item único)"),
          stringsAsFactors = FALSE)
      } else if (identical(tipo_resolvido, "gradiente")) {
        valores <- estacoes_valores()
        df_dict <- data.frame(
          coluna = c("estacao", gradiente_coluna(), "pool"),
          tipo = c("Identificador", "Quantitativa contínua", "Contagem (itens por estação)"),
          papel = c("Identificador da estação", "Eixo do gradiente (explanatória contínua)", "Amostra composta (pool)"),
          unidade = c("", gradiente_unidade(), "indivíduos/porções"),
          descricao = c(
            "Código da estação amostral ao longo do gradiente",
            sprintf("Posição da estação no gradiente (faixa de %g a %g %s)", min(valores), max(valores), gradiente_unidade()),
            "Itens misturados fisicamente numa amostra composta (pool = 1 indica item único); médias de medidas individuais não são pool. Registre a contagem das medidas internas no protocolo."
          ),
          stringsAsFactors = FALSE
        )
        if (gradiente_dois_eixos()) df_dict <- rbind(df_dict[1:2, ], data.frame(
          coluna = gradiente2_coluna(), tipo = "Quantitativa contínua", papel = "2º eixo do gradiente (explanatória contínua)",
          unidade = gradiente2_unidade(), descricao = sprintf("Posição da estação no 2º gradiente (%g a %g %s)",
            min(valores_eixo2()), max(valores_eixo2()), gradiente2_unidade()), stringsAsFactors = FALSE), df_dict[3, ])
      } else if (identical(tipo_resolvido, "impacto") && identical(tipo_impacto(), "ba")) {
        # Antes–Depois: sem coluna de condição, só sítio, pool e momento.
        unidade_col <- unidade_coluna_nome()
        df_dict <- data.frame(
          coluna = c(unidade_col, "pool", "momento"),
          tipo = c("Identificador", "Contagem (itens por UA)", "Qualitativa ordinal"),
          papel = c("Identificador do sítio", "Amostra composta (pool)", "Momento da medição (antes/depois)"),
          unidade = c("", "indivíduos/porções", ""),
          descricao = c(
            "Identificador único do sítio amostral",
            "Quantidade de itens misturados para compor a UA (pool = 1 indica item único)",
            paste("Momentos:", paste(momentos_lista(), collapse = ", "))
          ),
          stringsAsFactors = FALSE
        )
      } else {
      fator_col <- fator_nome_limpo()
      unidade_col <- unidade_coluna_nome()
      impacto <- identical(tipo_resolvido, "impacto")
      item_pool <- if (identical(tipo_resolvido, "transversal_comparativo")) ou_vazio(input$unidade_item, "item a definir") else "indivíduos/porções"
      descricao_pool <- if (identical(tipo_resolvido, "transversal_comparativo")) {
        paste0("Quantidade de unidades físicas para compor a UA. Unidade declarada: ", item_pool, ". Pool = 1 indica uma unidade; pool maior que 1 indica mistura física.")
      } else {
        "Quantidade de itens misturados para compor a UA (pool = 1 indica item único)"
      }
      df_dict <- data.frame(
        coluna = c(unidade_col, fator_col, "replica", "pool"),
        tipo = c("Identificador", "Qualitativa nominal", "Contagem / Ordem", "Contagem (itens por UA)"),
        papel = c(
          if (impacto) "Identificador do sítio" else "Identificador da UA",
          if (impacto) "Condição do sítio (impacto ou referência)" else "Fator / Categoria",
          if (tipo_resolvido == "longitudinal") "Ordem da UA dentro do grupo" else "Réplica do grupo",
          "Amostra composta (pool)"
        ),
        unidade = c("", "", "", item_pool),
        descricao = c(
          if (impacto) "Identificador único do sítio amostral" else if (tipo_resolvido == "longitudinal") "Código permanente da UA acompanhada; a independência precisa ser justificada pelo desenho e pela origem" else "Identificador único da unidade amostral independente",
          paste(if (impacto) "Condições do sítio:" else "Níveis do fator:", paste(niveis_primeiro_fator(), collapse = ", ")),
          if (tipo_resolvido == "longitudinal") "Número da UA dentro do grupo; não representa uma réplica do ambiente" else "Número da réplica independente dentro de cada grupo",
          descricao_pool
        ),
        stringsAsFactors = FALSE
      )
      if (segundo_fator()) df_dict <- rbind(df_dict, data.frame(
        coluna = fator2_coluna(), tipo = "Qualitativa nominal", papel = "Segundo fator observado",
        unidade = "", descricao = paste("Níveis:", paste(unique(combinacoes_transversal()$segundo), collapse = ", ")),
        stringsAsFactors = FALSE))
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
        df_dict <- rbind(df_dict, data.frame(coluna = "sitio", tipo = "Qualitativa nominal", papel = "Sítio dentro da categoria",
          unidade = "", descricao = "Identificador declarado do sítio vinculado à categoria; cada sítio é uma UA. Campo vazio indica identificação pendente.", stringsAsFactors = FALSE))
      if (identical(tipo_resolvido, "transversal_comparativo") &&
          estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) {
        precisao <- as.integer(ou_vazio(input$precisao_gps_m, 5))
        df_dict <- rbind(df_dict, data.frame(
          coluna = c("latitude_wgs84", "longitude_wgs84", "precisao_gps_m"),
          tipo = c("Quantitativa contínua", "Quantitativa contínua", "Quantitativa contínua"),
          papel = c("Localização prevista da UA", "Localização prevista da UA", "Qualidade do posicionamento"),
          unidade = c("graus decimais", "graus decimais", "m"),
          descricao = c(
            "Latitude prevista da estação no sistema WGS 84; preencher após mapear ou localizar a UA.",
            "Longitude prevista da estação no sistema WGS 84; preencher após mapear ou localizar a UA.",
            sprintf("Precisão horizontal máxima planejada para o GPS: %d m. Não demonstra independência entre estações.", precisao)
          ), stringsAsFactors = FALSE))
      }
      # No longitudinal e no impacto BACI o dicionário ganha o momento.
      if (identical(tipo_resolvido, "longitudinal") ||
          (impacto && impacto_com_momentos())) {
        df_dict <- rbind(df_dict, data.frame(
          coluna = "momento",
          tipo = "Qualitativa ordinal",
          papel = "Momento da medição (repetição da mesma UA)",
          unidade = "",
          descricao = paste("Momentos:", paste(momentos_lista(), collapse = ", ")),
          stringsAsFactors = FALSE
        ))
      }
      }
      n_vars <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n_vars)) {
        col_nome <- gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)))
        unid <- ou_vazio(input[[paste0("var_unidade_", i)]], "unidade")
        df_dict <- rbind(df_dict, data.frame(
          coluna = col_nome,
          tipo = "Quantitativa contínua",
          papel = "Resposta",
          unidade = unid,
          descricao = paste("Medição de resposta:", col_nome, "em", unid),
          stringsAsFactors = FALSE
        ))
      }
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        df_dict <- rbind(df_dict, data.frame(
          coluna = c("lote_origem", "data_coleta", "observacoes"), tipo = "Texto",
          papel = "Registro da coleta", unidade = "",
          descricao = c("Lote e origem da UA (barco, viveiro, banca ou outra fonte); detalhe a procedência nos registros de campo",
            "Data da coleta no formato AAAA-MM-DD", "Ocorrências, desvios do protocolo e motivos de medidas ausentes")))
      }
      if (tipo_resolvido == "longitudinal") {
        df_dict <- df_dict[df_dict$coluna != "pool", , drop = FALSE]
        nomes <- c("data_prevista", "ordem_grupo", "ordem_visita", "data_real", "n_medidas", "status_ua", "motivo_ausencia", "observacoes")
        descricoes <- c("Data indicativa da visita; vazia quando o início varia por UA",
          "Ordem sorteada dos grupos em cada momento", "Ordem sorteada das UAs dentro do grupo e momento",
          "Data efetiva da visita", "Quantidade efetivamente medida; medidas internas resumidas conforme a resposta, não misturadas fisicamente",
          "Situação da UA na visita: presente, perdida ou outra ocorrência", "Motivo da falta de medida ou saída da UA",
          "Registro do protocolo, maré, horário e ocorrências")
        df_dict <- rbind(df_dict, data.frame(coluna = nomes, tipo = "Registro de campo", papel = "Acompanhamento", unidade = "", descricao = descricoes))
      }
      df_dict
    })

    # Badge de contagem
    output$badge_total_uas <- shiny::renderUI({
      # No gradiente o total é o número de estações, que é o número de linhas.
      if (identical(tipo_resolvido, "gradiente")) {
        n <- length(estacoes_valores())
        if (gradiente_em_faixas()) return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d faixas × %d UAs = %d linhas", length(faixas_nomes()), uas_por_faixa_n(), n)))
        return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d estações = %d linhas", n, n)
        ))
      }
      # No impacto a unidade é o sítio; o total depende do tipo de pergunta.
      if (identical(tipo_resolvido, "impacto")) {
        tab <- tabela_coleta_dados()
        return(shiny::tags$span(class = "badge bg-primary", sprintf("%d áreas · %d sítios · %d campanhas · %d linhas", nrow(areas_impacto()), nrow(sitios_impacto()), nrow(campanhas_impacto()), nrow(tab))))
      }

      grupos <- grupos_lista()
      n_uas <- max(1L, as.integer(ou_vazio(input$n_uas, 5)))
      if (tipo_resolvido == "longitudinal") n_uas <- n_longitudinal()
      total <- length(grupos) * n_uas
      if (identical(tipo_resolvido, "longitudinal")) {
        n_momentos <- length(momentos_lista())
        return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d linhas (%d UAs × %d momentos)", total * n_momentos, total, n_momentos)
        ))
      }
      if (tipo_resolvido == "transversal_comparativo") {
        if (identical(tipo_transversal(), "tempo_fator") && !identical(input$unidades_tempo, "novas"))
          return(shiny::tags$span(class = "badge bg-secondary", "Revisar unidades no tempo"))
        return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d UAs no total (%d %s)", sum(uas_por_grupo()), length(grupos), if (segundo_fator()) "combinações" else "grupos")))
      }
      shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
        sprintf("%d UAs no total (%d grupos × %d réplicas)", total, length(grupos), n_uas)
      )
    })

    # Tabela Tidy DT
    output$tabela_tidy_coleta <- DT::renderDT({
      df <- tabela_coleta_dados()
      DT::datatable(
        df,
        options = list(
          pageLength = 10,
          scrollX = TRUE,
          dom = "tip",
          # A tradução síncrona evita inicialização pendente quando o transversal
          # troca suas colunas (respostas, coordenadas ou segundo fator).
          language = if (tipo_resolvido == "transversal_comparativo") list(
            search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
            zeroRecords = "Nenhuma ocorrência encontrada", emptyTable = "Nenhum dado disponível",
            infoEmpty = "0 linhas", info = "Mostrando _START_ a _END_ de _TOTAL_ linhas",
            infoFiltered = "(consulta sobre _MAX_ linhas)",
            paginate = list(first = "Primeira", previous = "Anterior", "next" = "Próxima", last = "Última")
          ) else list(url = "//cdn.datatables.net/plug-ins/1.10.11/i18n/Portuguese-Brasil.json")
        ),
        rownames = FALSE,
        class = "display compact cell-border stripe"
      )
    })

    # Texto formatado da seção de metodologia para artigo
    metodologia_impacto_topicos <- shiny::reactive({
      r <- resumo_areas_impacto()
      calendario_areas <- calendario_areas_impacto()
      antes <- vapply(r$area_id, function(id) sum(calendario_areas$area_id == id & calendario_areas$periodo == "Antes"), integer(1))
      depois <- vapply(r$area_id, function(id) sum(calendario_areas$area_id == id & calendario_areas$periodo == "Depois"), integer(1))
      valor <- function(id) trimws(ou_vazio(input[[id]], ""))
      quantidade <- function(n, singular) paste(n, ifelse(n == 1L, singular, paste0(singular, "s")))
      campos <- function(ids) {
        preenchidos <- vapply(names(ids), valor, character(1))
        if (!any(nzchar(preenchidos))) return("A definir")
        paste(paste0(unname(ids), ": ", ifelse(nzchar(preenchidos), preenchidos, "A definir")), collapse = "; ")
      }
      delineamento <- switch(tipo_impacto(),
        ci = "CI — Controle–Impacto: comparar impacto e referência após a mudança",
        ba = "BA — Antes–Depois: comparar os mesmos sítios antes e depois da mudança",
        baci = "BACI — Antes–Depois / Controle–Impacto: comparar a mudança no impacto com a mudança nas referências")
      espacial <- c(escala_tamanho_sitio = "Tamanho do sítio", escala_entre_sub = "Entre subamostras", escala_entre_sitios = "Entre sítios")
      if (tipo_impacto() != "ba") espacial <- c(espacial, escala_controle = "Até a referência")
      calendario <- if (length(unique(antes)) > 1L || length(unique(depois)) > 1L)
        sprintf("%d a %d campanhas por área, %s", min(r$Campanhas), max(r$Campanhas),
          if (tipo_impacto() == "ci") "após a mudança" else "antes e depois da mudança")
      else if (tipo_impacto() == "ci") paste(quantidade(depois[1], "campanha"), "após a mudança")
      else sprintf("%s antes e %d depois", quantidade(antes[1], "campanha"), depois[1])
      topicos <- c(
        Delineamento = delineamento,
        `Áreas e amostragem` = paste(sprintf("%s (%s): %s, %s por sítio e campanha",
          r$nome, r$condicao, quantidade(r$n_sitios, "sítio"), quantidade(r$n_subamostras, "subamostra")), collapse = "; "),
        `Seleção e coleta` = campos(c(impacto_criterios = "Critérios", impacto_protocolo = "Procedimentos e esforço")),
        Calendário = sprintf("%s; intervalo de %d %s. Datas completas em Protocolo e calendário.", calendario,
          inteiro_impacto(input$impacto_intervalo, 2), if (inteiro_impacto(input$impacto_intervalo, 2) == 1L) "mês" else "meses"),
        Padronização = campos(c(impacto_janela = "Janela e ordem de visita", impacto_covariaveis = "Covariáveis e condições relevantes")),
        `Escalas espaciais` = campos(espacial))
      if (nzchar(valor("impacto_registro"))) topicos <- c(topicos, `Registro do plano` = valor("impacto_registro"))
      topicos
    })
    output$sitios_transversal_campos <- shiny::renderUI({
      grupos <- grupos_lista()
      shiny::tagList(lapply(seq_along(grupos), function(i) shiny::textInput(ns(paste0("sitios_categoria_", i)),
        grupos[i], value = shiny::isolate(ou_vazio(input[[paste0("sitios_categoria_", i)]], "")),
        placeholder = "Ex.: S01, S02, S03", width = "100%")))
    })
    sitios_transversal <- shiny::reactive({
      grupos <- grupos_lista()
      n <- uas_por_grupo()
      valores <- lapply(seq_along(grupos), function(i) {
        texto <- trimws(ou_vazio(input[[paste0("sitios_categoria_", i)]], ""))
        if (!nzchar(texto)) return(rep("", n[i]))
        nomes <- trimws(strsplit(texto, ",", fixed = TRUE)[[1]])
        shiny::validate(shiny::need(length(nomes) == n[i] && all(nzchar(nomes)),
          paste("Informe", n[i], "sítios para", grupos[i], "ou deixe o campo vazio para completar depois.")))
        nomes
      })
      informados <- unlist(valores, use.names = FALSE)
      shiny::validate(shiny::need(!anyDuplicated(informados[nzchar(informados)]), "Use identificadores de sítio distintos entre todas as categorias."))
      stats::setNames(valores, grupos)
    })
    pendencias_transversal <- shiny::reactive({
      campos <- c(pergunta = "Pergunta do estudo", local_periodo = "Local e período",
        fator_nome = "Fator de comparação", fator_niveis = "Grupos do fator",
        criterios_coleta = "Seleção das unidades", procedimentos_coleta = "Coleta e medição",
        unidade_item = "Item ou porção física", analise_planejada_transversal = "Análise planejada")
      faltam <- unname(campos[vapply(names(campos), function(id) !nzchar(trimws(ou_vazio(input[[id]], ""))), logical(1))])
      if (identical(input$tipo_unidade, "na") || is.null(input$tipo_unidade)) faltam <- c(faltam, "Tipo de unidade amostral")
      if (identical(tipo_transversal(), "dois_fatores")) for (id in c("fator2_nome", "fator2_niveis"))
        if (!nzchar(trimws(ou_vazio(input[[id]], "")))) faltam <- c(faltam, if (id == "fator2_nome") "Segundo fator" else "Grupos do segundo fator")
      if (identical(tipo_transversal(), "tempo_fator") && !nzchar(trimws(ou_vazio(input$ocasioes_transversal, "")))) faltam <- c(faltam, "Ocasiões ou períodos")
      if (any(pools_por_grupo() > 1) && !nzchar(trimws(ou_vazio(input$protocolo_pool, "")))) faltam <- c(faltam, "Formação do pool")
      if (identical(tipo_transversal(), "tempo_fator") && !identical(input$unidades_tempo, "novas")) faltam <- c(faltam, "Enquadramento das unidades no tempo")
      if (identical(tipo_transversal(), "sitios_categorias")) {
        for (i in seq_along(grupos_lista())) if (!nzchar(trimws(ou_vazio(input[[paste0("sitios_categoria_", i)]], ""))))
          faltam <- c(faltam, paste("Identificar sítios de", grupos_lista()[i]))
      }
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n)) for (prefixo in c("var_nome_", "var_unidade_"))
        if (!nzchar(trimws(ou_vazio(input[[paste0(prefixo, i)]], ""))))
          faltam <- c(faltam, paste(if (prefixo == "var_nome_") "Nome da resposta" else "Unidade da resposta", i))
      if (estacao_transversal()) for (id in c("espacamento_minimo_m", "justificativa_espacamento"))
        if (!nzchar(trimws(ou_vazio(input[[id]], "")))) faltam <- c(faltam, if (id == "espacamento_minimo_m") "Espaçamento das estações" else "Justificativa espacial")
      faltam
    })
    output$pendencias_transversal_compacto <- shiny::renderUI({
      n <- length(pendencias_transversal())
      shiny::p(class = "small text-muted", sprintf("%d %s a completar. Confira a lista no Resumo.", n, if (n == 1L) "campo" else "campos"))
    })
    output$pendencias_transversal_resumo <- shiny::renderUI({
      faltam <- pendencias_transversal()
      if (!length(faltam)) return(shiny::p("Campos preenchidos. Revise a coerência científica do plano antes da coleta."))
      shiny::tags$ul(class = "obs-pendencias", lapply(faltam, shiny::tags$li))
    })
    cuidados_transversal_plano <- shiny::reactive({
      cuidados <- c("Seleção e independência: a contagem de UAs não comprova independência. Considere a origem e os possíveis fatores de confusão.")
      pools <- pools_por_grupo()
      if (any(pools > 1)) cuidados <- c(cuidados,
        "Pool físico: defina os itens, as contribuições de massa ou volume e o consumo dos ensaios. Evite compartilhar itens entre UAs ou misturar grupos do estudo.")
      if (length(unique(pools)) > 1) cuidados <- c(cuidados,
        "Pools de tamanhos diferentes podem alterar a variabilidade. Considere a composição e as contribuições de cada item na análise; o pool não determina o teste.")
      if (isTRUE(input$repeticoes_bancada)) cuidados <- c(cuidados,
        "Repetições de bancada avaliam a precisão da medição, sem aumentar o n. Preserve as leituras e defina o tratamento conforme a resposta e o protocolo; a média não é obrigatória para todos os ensaios.")
      if (isTRUE(input$origem_lotes)) cuidados <- c(cuidados,
        "Origem por lote: registre lote_origem e avalie a dependência entre UAs de um mesmo lote. Vários indivíduos do lote não replicam sua origem.")
      if (identical(tipo_transversal(), "sitios_categorias")) cuidados <- c(cuidados,
        "Sítios agrupados: o sítio é a réplica da categoria. Pontos ou medidas no mesmo sítio não aumentam o número de sítios; a análise deve representar esse agrupamento.")
      if (identical(tipo_transversal(), "tempo_fator")) cuidados <- c(cuidados,
        if (identical(input$unidades_tempo, "repetidas")) "As mesmas UAs são acompanhadas: revise o plano no Longitudinal comparativo. Não as trate como grupos independentes."
        else "Ocasiões diferentes: use UAs novas em cada ocasião e registre as datas reais. Avalie sazonalidade e condições de coleta ao comparar grupo × tempo.")
      if (estacao_transversal()) cuidados <- c(cuidados,
        "Estações: hidrodinâmica, conectividade e estudo-piloto devem orientar o espaçamento. Não existe distância universal que garanta independência.",
        cuidados_transversal_distancias)
      cuidados <- c(cuidados, cuidados_transversal_janela)
      cuidados
    })
    output$cuidados_transversal_ui <- shiny::renderUI(shiny::tags$ul(class = "obs-modelo-cuidados ps-3 mb-0",
      lapply(cuidados_transversal_plano(), shiny::tags$li)))
    metodologia_transversal_topicos <- shiny::reactive({
      resumo <- resumo_transversal()
      tempo <- identical(tipo_transversal(), "tempo_fator")
      comparacao <- paste(ou_vazio(input$fator_nome, "fator a definir"),
        if (segundo_fator()) paste("e", if (tempo) "tempo" else ou_vazio(input$fator2_nome, "segundo fator a definir")))
      descricao <- if (tempo) switch(ou_vazio(input$unidades_tempo, "na"),
        novas = "Serão coletadas unidades diferentes em cada ocasião.",
        repetidas = "Foi informado acompanhamento das mesmas UAs. O plano exige reenquadramento como longitudinal antes da geração de coleta independente.",
        "A definição das unidades em cada ocasião está pendente.") else "Cada UA será registrada uma vez no recorte de coleta."
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      respostas <- vapply(seq_len(n), function(i) paste0(ou_vazio(input[[paste0("var_nome_", i)]], "Resposta a definir"),
        " (", ou_vazio(input[[paste0("var_unidade_", i)]], "unidade a definir"), ")"), character(1))
      selecao <- ou_vazio(input$criterios_coleta, "A definir.")
      procedimentos <- ou_vazio(input$procedimentos_coleta, "A definir.")
      grupos <- paste(sprintf("%s: %d UAs", resumo$Grupo, resumo$UAs), collapse = "; ")
      composicao <- if (all(resumo[["Itens por UA"]] == 1L)) "Não haverá amostra composta; cada UA terá um item físico."
        else paste0("Itens por UA: ", paste(sprintf("%s = %d", resumo$Grupo, resumo[["Itens por UA"]]), collapse = "; "),
          ". Formação do pool: ", ou_vazio(input$protocolo_pool, "A definir."))
      if (identical(tipo_transversal(), "sitios_categorias")) {
        sitios <- sitios_transversal()
        grupos <- paste(grupos, paste(vapply(names(sitios), function(g) paste0(g, " — sítios: ",
          if (all(nzchar(sitios[[g]]))) paste(sitios[[g]], collapse = ", ") else "A definir"), character(1)), collapse = "; "), sep = ". ")
      }
      espacial <- character()
      if (estacao_transversal()) {
        if (nzchar(trimws(ou_vazio(input$espacamento_minimo_m, "")))) espacial <- c(espacial, paste("Espaçamento declarado:", input$espacamento_minimo_m, "m."))
        if (nzchar(trimws(ou_vazio(input$justificativa_espacamento, "")))) espacial <- c(espacial, paste("Justificativa espacial:", input$justificativa_espacamento))
        if (isTRUE(input$registrar_coordenadas)) espacial <- c(espacial, sprintf("Coordenadas previstas em WGS 84; precisão horizontal planejada de até %d m.", as.integer(ou_vazio(input$precisao_gps_m, 5))))
      }
      topicos <- c(`Delineamento e comparação` = paste("Será realizado um estudo observacional transversal comparativo de", comparacao,
        paste0("(", paste(resumo$Grupo, collapse = ", "), ")."), descricao),
        `Local e período` = ou_vazio(input$local_periodo, "A definir."),
        `Grupos e unidades amostrais` = paste(sprintf("Estão previstas %d unidades amostrais, uma por linha da planilha.", sum(resumo$UAs)),
          paste0(grupos, ". Item físico: ", ou_vazio(input$unidade_item, "A definir"), "."), composicao),
        `Seleção e coleta` = paste(selecao, paste(espacial, collapse = " ")),
        `Variáveis e medição` = paste(paste(respostas, collapse = "; "), "— Procedimentos:", procedimentos))
      if (tempo && identical(input$unidades_tempo, "repetidas")) {
        topicos["Delineamento e comparação"] <- paste("A comparação de", comparacao, "acompanhará as mesmas UAs.", descricao)
        topicos["Grupos e unidades amostrais"] <- "As quantidades transversais não representam unidades distintas neste acompanhamento. Defina as UAs e os registros por visita no módulo longitudinal."
      }
      if (nzchar(trimws(ou_vazio(input$analise_planejada_transversal, "")))) topicos <- c(topicos,
        `Análise planejada` = input$analise_planejada_transversal)
      topicos
    })
    texto_metodologia_artigo_str <- shiny::reactive({
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        topicos <- metodologia_transversal_topicos()
        return(paste(c(paste0(names(topicos), ": ", unname(topicos)), alcance_comparacao()), collapse = "\n\n"))
      }
      # No gradiente o texto descreve as estações ao longo da faixa, o pool por
      # estação e a análise por regressão.
      if (identical(tipo_resolvido, "gradiente")) {
        valores <- estacoes_valores()
        n <- length(valores)
        nome_extenso <- ou_vazio(input$gradiente_nome, "distancia_fonte")
        unidade <- gradiente_unidade()
        pools <- pools_por_grupo()
        iguais <- pools_iguais()
        modo <- ou_vazio(input$modo_estacoes, "igual")
        espacamento <- switch(modo, igual = "equidistante no eixo informado",
          geometrico = "em progressão geométrica", livre = "com valores definidos pelo pesquisador")
        limites <- trimws(ou_vazio(input$faixas_limites, ""))
        abertura <- if (gradiente_em_faixas()) sprintf("Prevê-se um estudo observacional com o gradiente de %s (%s) dividido em %d faixas ordenadas (%s)%s, com %d UAs por faixa (%d no total). A UA é a réplica; medidas internas não são réplicas. O valor do gradiente será medido em cada UA, e a independência das UAs deverá ser justificada pelo contexto espacial.",
          nome_extenso, unidade, length(faixas_nomes()), paste(faixas_nomes(), collapse = ", "),
          if (nzchar(limites)) paste0(", com limites ", limites) else "", uas_por_faixa_n(), n)
        else if (gradiente_dois_eixos()) sprintf("Prevê-se um estudo observacional com dois gradientes cruzados, %s (%g a %g %s) e %s (%g a %g %s), com %d estações, uma para cada combinação de valores. Cada estação será identificada como unidade de registro; sua independência deverá ser justificada pelo contexto espacial e pelo processo estudado.",
          nome_extenso, min(estacoes_valores_eixo1()), max(estacoes_valores_eixo1()), unidade,
          ou_vazio(input$gradiente2_nome, "profundidade"), min(valores_eixo2()), max(valores_eixo2()), gradiente2_unidade(), n)
        else sprintf("Prevê-se um estudo observacional com %d estações ao longo de %s (%g a %g %s), com distribuição %s. Cada estação será identificada como unidade de registro; sua independência deverá ser justificada pelo contexto espacial e pelo processo estudado.",
            n, nome_extenso, min(valores), max(valores), unidade, espacamento)
        analise_txt <- if (gradiente_em_faixas()) "A resposta será comparada entre as faixas, que são ordenadas, com ANOVA de um fator e contraste de tendência (ou Kruskal-Wallis, se os pressupostos não forem atendidos), considerando a distribuição da resposta e possíveis dependências espaciais ou temporais. Uma fonte isolada limita a generalização; revisitas não aumentam o número de UAs independentes."
          else if (gradiente_dois_eixos()) "A resposta será relacionada aos dois gradientes por regressão linear múltipla, com termo de interação quando cabível, avaliando a forma das relações, a correlação entre os eixos, a distribuição da resposta e possíveis dependências espaciais ou temporais. Revisitas não aumentam o número de estações independentes."
          else "A análise deverá relacionar a resposta ao gradiente medido, considerando a forma da relação, a distribuição da resposta e possíveis dependências espaciais ou temporais. Uma fonte isolada limita a generalização; revisitas não aumentam o número de estações independentes. A ficha atual representa uma campanha e um sistema; vários sistemas ou revisitas exigem adaptação da estrutura de registro."
        paragrafos <- c(
          "ORIENTAÇÃO INICIAL — Minuta de planejamento, sujeita à revisão na literatura específica. Não constitui um delineamento validado nem um relato de coleta realizada.",
          abertura,
          paste("Ambiente:", ou_vazio(input$gradiente_ambiente, "A definir"),
            "— Origem:", ou_vazio(input$gradiente_fontes, "Gradiente ambiental sem fonte pontual")),
          paste("Referências espaciais previstas:", ou_vazio(input$gradiente_referencia, "A definir e justificar quando cabíveis.")),
          paste("Registro dentro da estação:", ou_vazio(input$gradiente_subamostras, "Uma medida por estação"),
            "— Protocolo:", ou_vazio(input$gradiente_protocolo, "A definir antes da coleta.")),
          paste("Campanhas:", ou_vazio(input$gradiente_campanhas, "Uma campanha"),
            "— Janela e ordem de visita:", ou_vazio(input$gradiente_janela, "A definir.")),
          paste("Covariáveis e segundo gradiente:", ou_vazio(input$gradiente_covariaveis, "A avaliar conforme a pergunta.")),
          "As subamostras deverão ser distinguidas de estações independentes. Mistura física e resumo de medidas não são equivalentes. O campo pool da ficha deverá ser usado apenas quando houver amostra composta física; o protocolo deverá explicitar o tratamento das demais subamostras.",
          analise_txt,
          "A resposta será interpretada como associada ao gradiente medido, nos ambientes, na região e no período definidos no protocolo; a associação não identifica sozinha um mecanismo causal.",
          paste("Literatura e pendências:", ou_vazio(input$gradiente_literatura, "Buscar referências específicas para esforço, espaçamento, protocolo e análise.")))
        return(paste(paragrafos, collapse = "\n\n"))
      }
      # No impacto o texto depende do tipo de pergunta: CI compara sítios num
      # só momento, BA compara o mesmo sítio antes e depois, BACI combina os dois.
      if (identical(tipo_resolvido, "impacto")) {
        topicos <- metodologia_impacto_topicos()
        return(paste(c(paste0(names(topicos), ": ", topicos),
          limite_impacto(tipo_impacto()), "Minuta de planejamento para revisão antes da coleta."), collapse = "\n\n"))
      }

      grupos <- grupos_lista()
      n_uas <- max(1L, as.integer(ou_vazio(input$n_uas, 5)))
      if (tipo_resolvido == "longitudinal") n_uas <- n_longitudinal()
      total <- length(grupos) * n_uas
      fator_extenso <- ou_vazio(input$fator_nome, "espécie")
      pools <- pools_por_grupo()
      iguais <- pools_iguais()
      longitudinal <- identical(tipo_resolvido, "longitudinal")

      if (longitudinal) {
        return(paste(c(
          sprintf("Será realizado um estudo observacional longitudinal comparativo entre %s (%s), com %d UAs iniciais por grupo, totalizando %d UAs, acompanhadas em %d momentos (%s).", fator_extenso, paste(grupos, collapse = ", "), n_longitudinal(), length(grupos) * n_longitudinal(), length(momentos_lista()), paste(momentos_lista(), collapse = ", ")),
          sprintf("A meta é terminar com %d UAs por grupo. A previsão de perda de %g%% foi usada apenas para ampliar o número inicial, por arredondamento para cima de n/(1-taxa); não representa cálculo de poder amostral.", ou_vazio(input$n_uas, 4), ou_vazio(input$perda_pct, 20)),
          paste("Local e período:", ou_vazio(input$local_periodo, "A definir.")),
          paste("Seleção das UAs:", ou_vazio(input$criterios_coleta, "A definir, assegurando várias unidades por grupo e registrando locais compartilhados.")),
          paste("Procedimentos:", ou_vazio(input$procedimentos_coleta, "A definir; manter protocolo, equipamento, horário e fase da maré comparáveis em todas as visitas.")),
          sprintf("Cada UA manterá seu código em todas as visitas. Estão previstas %d medidas internas por UA e visita. Cada resposta será resumida de forma adequada à sua natureza, por exemplo, altura média e proporção de sobreviventes; a quantidade efetivamente medida será registrada em n_medidas. Subamostras não são pool e não aumentam o número de UAs.", ou_vazio(input$n_medidas, 60)),
          if (isTRUE(ou_vazio(input$linha_base, TRUE))) "O primeiro momento será a linha de base, com registro das características de partida para avaliar diferenças preexistentes entre grupos." else "O primeiro momento não foi declarado como linha de base; justificar essa escolha.",
          sprintf("Todos os grupos serão visitados em cada momento numa janela de %d dias, com ordem de grupos e UAs sorteada. A data real será registrada. %s", ou_vazio(input$janela_dias, 3), if (identical(input$relogio, "individual")) "O tempo será contado desde o início de cada UA, cuja data inicial será registrada na aba unidades." else "O calendário partirá de uma data inicial comum."),
          "Medidas não obtidas permanecerão vazias, com motivo registrado; sobrevivência zero observada será registrada como zero. Códigos nunca serão reaproveitados. Despesca antecipada e outras perdas relacionadas à resposta precisarão ser consideradas na interpretação.",
          "A independência entre UAs será avaliada considerando posicionamento, circulação da água, origem e manejo compartilhados. UAs de cultivo em um mesmo ambiente não serão contadas como réplicas desse ambiente. A comparação entre locais escolhidos será distinguida da generalização para categorias ambientais, que exige replicação de ambientes em cada categoria.",
          "A análise futura poderá usar modelo linear misto com grupo, tempo e interação grupo × tempo como efeitos fixos e UA como efeito aleatório, considerando agrupamentos de origem e dependência temporal. A interação permite investigar trajetórias diferentes. Medidas-resumo por UA são alternativa a avaliar; não será feito um teste separado por momento. Grupos preexistentes permitem interpretar associações, considerando confundidores.",
          alcance_comparacao()
        ), collapse = "\n\n"))
      }

      paragrafos <- c()
      if (longitudinal) {
        momentos <- momentos_lista()
        paragrafos <- c(paragrafos, sprintf(
          "Trata-se de um delineamento observacional longitudinal comparativo. Foram acompanhadas %d unidades amostrais por %s (%s), totalizando %d unidades amostrais independentes, cada uma medida nos mesmos %d momentos (%s).",
          n_uas, fator_extenso, paste(grupos, collapse = ", "), total,
          length(momentos), paste(momentos, collapse = ", ")
        ))
      } else {
        paragrafos <- c(paragrafos, sprintf(
          "Trata-se de um delineamento observacional transversal comparativo. Foram analisadas %d unidades amostrais por %s (%s), totalizando %d unidades amostrais independentes.",
          n_uas, fator_extenso, paste(grupos, collapse = ", "), total
        ))
      }

      if (iguais) {
        k <- pools[1]
        if (k > 1) {
          paragrafos <- c(paragrafos, sprintf(
            "Cada unidade amostral foi constituída por uma amostra composta de %d indivíduos, formada com contribuições equitativas de massa de cada indivíduo. Cada espécime integrou uma única unidade amostral. As réplicas analíticas foram resumidas pela média antes da análise estatística.",
            k
          ))
        } else {
          paragrafos <- c(paragrafos, "Cada unidade amostral foi constituída por um único espécime individual.")
        }
      } else {
        faixa_pool <- paste(range(pools), collapse = " a ")
        paragrafos <- c(paragrafos, sprintf(
          "Cada unidade amostral foi constituída por uma amostra composta de %s indivíduos, conforme a %s (registrado na coluna pool), formada com contribuições equitativas de massa de cada espécime. Cada indivíduo integrou uma única unidade amostral. As réplicas analíticas de laboratório foram resumidas pela média dentro de cada unidade, não sendo consideradas repetições na análise estatística.",
          faixa_pool, fator_extenso
        ))
      }

      if (longitudinal) {
        paragrafos <- c(paragrafos, sprintf(
          "Como as medições repetidas da mesma unidade amostral não são independentes, a comparação entre as categorias de %s ao longo do tempo foi conduzida por um modelo linear misto, com o momento, a %s e sua interação como efeitos fixos e a unidade amostral como efeito aleatório.",
          fator_extenso, fator_extenso
        ))
      } else if (iguais) {
        paragrafos <- c(paragrafos, sprintf(
          "Para a comparação das médias entre as diferentes categorias de %s, foi aplicada Análise de Variância (ANOVA) de um fator, seguida de teste post-hoc adequado se verificada significância estatística.",
          fator_extenso
        ))
      } else {
        paragrafos <- c(paragrafos, sprintf(
          "Em razão dos diferentes tamanhos de pool entre as categorias de %s, que induzem heterocedasticidade estrutural (a variância amostral da média é inversamente proporcional ao pool, Var = σ²/k), a comparação entre os grupos foi conduzida por meio da ANOVA de Welch, associada ao teste post-hoc de Games-Howell para comparações múltiplas com variâncias desiguais.",
          fator_extenso
        ))
      }

      paste(paragrafos, collapse = "\n\n")
    })

    output$texto_metodologia_artigo <- shiny::renderUI({
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        topicos <- metodologia_transversal_topicos()
        return(shiny::tagList(lapply(seq_along(topicos), function(i)
          shiny::p(shiny::strong(names(topicos)[i]), unname(topicos[i]))),
          shiny::p(class = "small text-muted", alcance_comparacao())))
      }
      if (identical(tipo_resolvido, "impacto")) {
        topicos <- metodologia_impacto_topicos()
        return(shiny::tagList(lapply(seq_along(topicos), function(i)
          shiny::p(class = "mb-2", shiny::strong(paste0(names(topicos)[i], ": ")), unname(topicos[i]))),
          shiny::p(class = "small text-muted mt-3", limite_impacto(tipo_impacto())),
          shiny::p(class = "small text-muted mb-0", "Minuta de planejamento para revisão antes da coleta.")))
      }
      texto <- texto_metodologia_artigo_str()
      paragrafos <- unlist(strsplit(texto, "\n\n"))
      shiny::tagList(lapply(paragrafos, function(p) shiny::p(class = "mb-2", p)))
    })

    # Card do Modelo Estatístico
    output$card_modelo_estatistico <- shiny::renderUI({
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        return(shiny::tagList(
          shiny::p("Defina a resposta, a comparação de interesse e a estrutura das unidades antes da coleta."),
          shiny::p(class = "small text-muted", switch(tipo_transversal(),
            um_fator = "Um fator: considere os grupos, a distribuição da resposta e a independência das UAs.",
            dois_fatores = "Dois fatores: avalie os efeitos e a interação conforme a pergunta; preserve as combinações no modelo.",
            sitios_categorias = "Sítios dentro das categorias: considere o agrupamento por sítio e as medidas internas.",
            tempo_fator = "Grupo × ocasião: confirme UAs novas a cada coleta e considere as condições temporais."))))
      }
      if (identical(tipo_resolvido, "gradiente") && gradiente_dois_eixos()) {
        return(shiny::div(class = "alert alert-info border mb-0",
          style = "border-left: 4px solid #2E7D8F !important;",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("chart-line"), " Regressão linear múltipla"),
          shiny::p(class = "small mb-1", "A resposta é relacionada aos dois gradientes ao mesmo tempo; a interação mostra se o efeito de um eixo depende do outro."),
          shiny::tags$ul(class = "small ps-3",
            shiny::tags$li("Cada estação é uma réplica; subamostras não contam."),
            shiny::tags$li("Evite eixos muito correlacionados entre si."),
            shiny::tags$li("Se os dois eixos virarem faixas, use ANOVA de dois fatores.")),
          shiny::p(class = "small mb-0", shiny::tags$b("Exemplo no R: "),
            shiny::tags$code(sprintf("lm(resposta ~ %s * %s, data = dados)", gradiente_coluna(), gradiente2_coluna())))))
      }
      # Em faixas, a análise é uma ANOVA de um fator com contraste de tendência.
      if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        return(shiny::div(class = "alert alert-info border mb-0",
          style = "border-left: 4px solid #2E7D8F !important;",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("chart-simple"), " ANOVA de um fator com contraste de tendência"),
          shiny::p(class = "small mb-1", "Compara a resposta entre as faixas e testa se ela sobe ou desce de forma ordenada, da menor para a maior faixa."),
          shiny::tags$ul(class = "small ps-3",
            shiny::tags$li("A faixa é um fator ordenado; a UA é a réplica."),
            shiny::tags$li("Com várias campanhas ou subamostras, use modelo misto: faixa fixa e unidade dentro da faixa aleatória."),
            shiny::tags$li("Com resposta não normal, use Kruskal-Wallis."),
            shiny::tags$li("Se o valor medido do gradiente variar dentro da faixa, a regressão com esse valor usa melhor a informação.")),
          shiny::p(class = "small mb-0", shiny::tags$b("Exemplo no R: "),
            shiny::tags$code(sprintf("dados$faixa <- factor(dados$faixa, levels = c(%s), ordered = TRUE)\nsummary(aov(resposta ~ faixa, data = dados))\nsummary(lm(resposta ~ faixa, data = dados))  # .L = tendência linear\n# várias campanhas: lme4::lmer(resposta ~ faixa + (1 | ua), data = dados)",
              paste0('"', faixas_nomes(), '"', collapse = ", "))))))
      }
      # No gradiente a análise é uma regressão da resposta contra o eixo contínuo.
      if (identical(tipo_resolvido, "gradiente")) {
        return(shiny::div(class = "alert alert-info border mb-0",
          style = "border-left: 4px solid #2E7D8F !important;",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("chart-line"), " Regressão da resposta contra o gradiente"),
          shiny::p(class = "small mb-1",
            "Não há grupos a comparar: cada estação é um ponto ao longo da faixa contínua. A regressão descreve como a resposta muda com a variável do gradiente e permite interpolar valores não amostrados."
          ),
          shiny::p(class = "small mb-1",
            "Para uma resposta contínua, a reta pode ser um ponto de partida. Confira a forma da relação e os pressupostos; contagens e proporções podem exigir outra família de modelo."
          ),
          shiny::p(class = "small mb-0",
            shiny::tags$b("Exemplo para resposta contínua: "),
            shiny::tags$code(sprintf("lm(resposta ~ %s, data = dados)", gradiente_coluna()))
          )
        ))
      }
      if (identical(tipo_resolvido, "longitudinal")) {
        unidade_col <- unidade_coluna_nome()
        fator_col <- fator_nome_limpo()
        return(shiny::div(class = "alert alert-info border mb-0 obs-modelo-longitudinal",
          style = "border-left: 4px solid #2E7D8F !important;",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("arrows-rotate"), " Modelo misto para medidas repetidas"),
          shiny::p(class = "small mb-2",
            "A interação grupo × tempo investiga trajetórias diferentes. As visitas da mesma UA são relacionadas. Este exemplo é para uma resposta contínua; a adequação do modelo e a dependência temporal precisam ser avaliadas."),
          shiny::p(class = "small mb-0",
            shiny::tags$b("Função no R: "),
            shiny::tags$code(sprintf("nlme::lme(resposta ~ %s * factor(momento), random = ~ 1 | %s, data = dados)",
                                     fator_col, unidade_col))),
          shiny::tags$details(class = "small mt-2",
            shiny::tags$summary("Limite deste exemplo"),
            shiny::p(class = "mt-1 mb-0", "Este exemplo considera a repetição da mesma UA no tempo. Outros níveis, como categoria, ambiente e local, não são incluídos automaticamente; o modelo precisa representá-los conforme a pergunta do estudo.")),
          shiny::div(class = "small obs-parametros",
            shiny::p(class = "mb-1",
              shiny::tags$code("nlme::lme"), " ajusta o modelo linear misto; ",
              shiny::tags$code("resposta"), " é a variável medida; ",
              shiny::tags$code(sprintf("%s * factor(momento)", fator_col)),
              " inclui grupo, visita e interação. ", shiny::tags$code("factor(momento)"), " trata as visitas como categorias."),
            shiny::p(class = "mb-0",
              shiny::tags$code(sprintf("random = ~ 1 | %s", unidade_col)),
              " permite um nível médio próprio para cada UA, compartilhado por suas visitas; ",
              shiny::tags$code("data = dados"), " indica a tabela usada."))
        ))
      }
      # O modelo selecionado vem primeiro; os demais ficam recolhidos. São
      # exemplos para resposta contínua resumida por sítio e campanha, não
      # uma análise automática das linhas de subamostras da planilha.
      if (identical(tipo_resolvido, "impacto")) {
        a <- areas_impacto()
        return(shiny::tagList(
          shiny::h6(paste(toupper(tipo_impacto()), "— análise com estrutura por área")),
          shiny::p(sprintf("O plano reúne %d áreas (%d impactadas e %d de referência), com sítios dentro de cada área e subamostras em cada visita.",
            nrow(a), sum(a$condicao == "Impacto"), sum(a$condicao == "Referência"))),
          shiny::p(class = "small", limite_impacto(tipo_impacto())),
          obs_sintese_ui("É necessário adaptar a análise à estrutura cadastrada: áreas, sítios aninhados nas áreas, campanhas e distribuição da resposta. Um intercepto apenas por sítio não representa automaticamente todos esses níveis."),
          shiny::p(class = "small mt-2", "Uma única área impactada continua representando um evento/área de impacto, mesmo quando contém vários sítios. Revisitas e subamostras não aumentam esse número."),
          obs_ajuda_ui("Identificadores no R",
            shiny::p(class = "small", "Prepare os identificadores na tabela adequada à análise. O tratamento das subamostras depende da resposta e do protocolo; esta preparação não ajusta um modelo."),
            shiny::tags$pre(shiny::tags$code(sprintf("dados$area_id <- factor(dados$area_id)\ndados$%s <- factor(dados$%s)\ndados$campanha <- factor(dados$campanha)", unidade_coluna_nome(), unidade_coluna_nome())))),
          obs_ajuda_ui("Comparar as perguntas CI, BA e BACI",
            shiny::tags$ul(lapply(c("ci", "ba", "baci"), function(t) shiny::tags$li(limite_impacto(t)))))
        ))
      }

      iguais <- pools_iguais()
      if (iguais) {
        k <- pools_por_grupo()[1]
        shiny::div(class = "alert alert-success border mb-0",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("check"), " ANOVA de 1 Fator Clássica"),
          shiny::p(class = "small mb-1", if (k == 1) "Não há amostra composta: cada UA contém um único item, como uma amostra de água em uma estação. A independência continua dependendo da seleção espacial e do contexto hidrodinâmico." else "Com tamanhos de pool homogêneos entre os grupos, a premissa de homogeneidade de variâncias decorrente do delineamento não é estruturalmente violada."),
          shiny::p(class = "small mb-0", shiny::tags$b("Fórmula no R: "), shiny::tags$code(sprintf("lm(resposta ~ %s, data = dados)", fator_nome_limpo())), " ou ", shiny::tags$code("aov()"), " + TukeyHSD.")
        )
      } else {
        shiny::div(class = "alert alert-warning border mb-0",
          style = "border-left: 4px solid #E89B3C !important;",
          shiny::h6(class = "alert-heading fw-bold mb-1", shiny::icon("triangle-exclamation"), " ANOVA de Welch + Pós-teste de Games-Howell"),
          shiny::p(class = "small mb-1",
            "Pools desiguais geram variâncias populacionais estruturalmente distintas entre os grupos (Var = σ²/k). A ANOVA clássica subestima ou superestima erros padrão. A correção de Welch ajusta os graus de liberdade sem exigir homocedasticidade."
          ),
          shiny::p(class = "small mb-0",
            shiny::tags$b("Função no R: "), shiny::tags$code(sprintf("rstatix::welch_anova_test(resposta ~ %s, data = dados)", fator_nome_limpo())), " e ", shiny::tags$code("rstatix::games_howell_test()")
          )
        )
      }
    })

    output$limites_modelo_impacto <- shiny::renderUI({
      shiny::req(tipo_resolvido == "impacto")
      shiny::div(class = "alert alert-info small",
        shiny::h6(paste("Plano selecionado:", toupper(tipo_impacto()))),
        shiny::p(switch(tipo_impacto(),
          ci = "Sem dados de antes, diferenças prévias entre ambientes podem explicar o resultado.",
          ba = "Sem referência, sazonalidade ou tendências regionais podem explicar a mudança.",
          baci = "Compara mudanças entre condições; reduz explicações alternativas, mas não prova causalidade.")),
        shiny::p(class = "mb-0", "Modelos iniciais para resposta contínua. Contagens, proporções e outras hierarquias exigem adaptações; revisitas e subamostras não são independentes."))
    })

    # Ficha persistente do delineamento
    ficha <- shiny::reactive({
      grupos <- if (!is.null(input$n_niveis) && is.null(input$fator_niveis)) {
        paste("Grupo", seq_len(as.integer(input$n_niveis)))
      } else {
        grupos_lista()
      }
      n_uas <- max(1L, as.integer(ou_vazio(input$n_uas, input$sitios_por_nivel %||% 5)))
      if (tipo_resolvido == "longitudinal") n_uas <- n_longitudinal()
      fator_col <- fator_nome_limpo()
      fator_extenso <- ou_vazio(input$fator_nome, "grupo")
      pools <- pools_por_grupo()
      iguais <- pools_iguais()

      subamostras <- as.integer(input$subamostras_por_sitio %||% 1)
      tem_subamostras <- is.finite(subamostras) && subamostras > 1
      analise <- if (tem_subamostras) {
        "anova_mista_subamostras"
      } else if (!iguais && is.null(input$n_niveis)) {
        "welch_games_howell"
      } else {
        "anova_um_fator"
      }

      col_unidade <- unidade_coluna_nome()
      col_subamostra <- if (tem_subamostras) ou_vazio(input$coluna_subamostra, "subamostra") else ""

      # O gradiente grava o eixo contínuo com os valores das estações e já
      # declara o n planejado (número de estações) e a regressão sugerida.
      if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        codigos <- estacoes_codigos()
        n_ua <- length(codigos)
        pools <- pools_por_grupo()
        return(ficha_mesclar(NULL, list(
          origem = paste("Planejamento observacional —", definicao$titulo),
          tipo = tipo_resolvido,
          pergunta = input$pergunta,
          resposta_coluna = NULL,
          eixos = list(grupos = list(coluna = "faixa", niveis = length(faixas_nomes()), nomes = faixas_nomes())),
          unidade_coluna = "ua",
          hierarquia = list(
            niveis = length(faixas_nomes()),
            pool_por_estacao = stats::setNames(as.integer(pools[codigos]), codigos),
            subamostra_coluna = "",
            subamostras_por_sitio = NULL
          ),
          n_planejado = list(
            valor = uas_por_faixa_n(),
            total = n_ua,
            unidade = "UAs por faixa do gradiente",
            metodo = "declarado no delineamento de gradiente em faixas",
            premissas = NULL
          ),
          sorteio = NULL,
          analise_sugerida = "anova_um_fator",
          variante = tipo_gradiente(),
          analises_previstas = seletor_gradiente$previstas()
        )))
      }
      if (identical(tipo_resolvido, "gradiente")) {
        valores <- estacoes_valores()
        codigos <- estacoes_codigos()
        n_est <- length(valores)
        pools <- pools_por_grupo()
        return(ficha_mesclar(NULL, list(
          origem = paste("Planejamento observacional —", definicao$titulo),
          tipo = tipo_resolvido,
          pergunta = input$pergunta,
          resposta_coluna = NULL,
          # Eixo contínuo: sem níveis nem nomes de fator; niveis guarda o nº de
          # estações só para leitura (cabeçalho), e valores guarda a faixa.
          eixos = list(gradiente = list(
            coluna = gradiente_coluna(),
            continua = TRUE,
            unidade = gradiente_unidade(),
            niveis = n_est,
            valores = valores
          ), gradiente2 = if (gradiente_dois_eixos()) list(
            coluna = gradiente2_coluna(), continua = TRUE, unidade = gradiente2_unidade(), valores = estacoes_valores2())),
          unidade_coluna = "estacao",
          hierarquia = list(
            estacoes = n_est,
            pool_por_estacao = stats::setNames(as.integer(pools[codigos]), codigos),
            subamostra_coluna = "",
            subamostras_por_sitio = NULL
          ),
          n_planejado = list(
            valor = n_est,
            total = n_est,
            unidade = "estações ao longo do gradiente",
            metodo = "declarado no delineamento de gradiente (número de estações)",
            premissas = NULL
          ),
          sorteio = NULL,
          analise_sugerida = if (gradiente_dois_eixos()) NULL else "regressao_linear_simples",
          variante = tipo_gradiente(),
          analises_previstas = seletor_gradiente$previstas()
        )))
      }

      # O longitudinal grava o eixo do tempo com os momentos declarados; a
      # análise de medidas repetidas ainda não tem passagem validada (costura).
      if (identical(tipo_resolvido, "longitudinal")) {
        momentos <- momentos_lista()
        return(ficha_mesclar(NULL, list(
          origem = paste("Planejamento observacional —", definicao$titulo),
          tipo = tipo_resolvido,
          pergunta = input$pergunta,
          resposta_coluna = input$resposta,
          eixos = list(
            grupos = list(coluna = fator_col, niveis = length(grupos), nomes = grupos),
            tempo = list(coluna = "momento", niveis = length(momentos), nomes = momentos)
          ),
          unidade_coluna = col_unidade,
          hierarquia = list(
            sitios_por_nivel = n_longitudinal(),
            niveis = length(grupos),
            subamostra_coluna = col_subamostra,
            subamostras_por_sitio = if (tem_subamostras) subamostras else NULL,
            momentos = momentos,
            repeticao_temporal = TRUE
          ),
          n_planejado = list(valor = n_longitudinal(), total = length(grupos) * n_longitudinal(),
            unidade = "UAs iniciais por grupo", metodo = "Meta declarada ampliada pela previsão de perdas; sem cálculo de poder",
            uas_por_grupo = n_longitudinal(),
            total_uas = length(grupos) * n_longitudinal(),
            uas_desejadas = ou_vazio(input$n_uas, 4), perda_pct = ou_vazio(input$perda_pct, 20),
            medidas_por_visita = ou_vazio(input$n_medidas, 60),
            linha_base = ou_vazio(input$linha_base, TRUE),
            caracteristicas_base = input$caracteristicas_base, agrupamento = input$agrupamento,
            relogio = ou_vazio(input$relogio, "comum"), data_inicial = input$data_inicial,
            janela_dias = ou_vazio(input$janela_dias, 3), semente = ou_vazio(input$semente_visitas, 2027)),
          sorteio = NULL,
          analise_sugerida = NULL
        )))
      }

      # O impacto grava o eixo do local (condição dos sítios) e, no BA/BACI,
      # também o eixo do tempo (antes/depois); a análise segue NULL até haver
      # passagem validada para cada tipo (costura).
      if (identical(tipo_resolvido, "impacto")) {
        grupos <- grupos_lista()
        n_uas <- max(1L, as.integer(ou_vazio(input$n_uas, 3)))
        fator_col <- fator_nome_limpo()
        unidade_col <- unidade_coluna_nome()
        momentos <- if (impacto_com_momentos()) momentos_lista() else NULL

        eixos <- list()
        if (identical(tipo_impacto(), "ba")) {
          # Sem controle, o eixo da comparação é o tempo (antes × depois).
          eixos$tempo <- list(coluna = "campanha", niveis = length(momentos), nomes = momentos)
        } else {
          eixos$impacto <- list(coluna = fator_col, niveis = length(grupos), nomes = grupos)
          if (impacto_com_momentos()) {
            eixos$tempo <- list(coluna = "campanha", niveis = length(momentos), nomes = momentos)
          }
        }
        return(ficha_mesclar(NULL, list(
          origem = paste("Planejamento observacional —", definicao$titulo),
          tipo = tipo_resolvido,
          pergunta = input$pergunta,
          resposta_coluna = input$resposta,
          eixos = eixos,
          unidade_coluna = unidade_col,
          hierarquia = list(
            sitios_por_nivel = NULL,
            plano_areas_impacto = plano_impacto(),
            areas_impacto = areas_impacto(),
            sitios_impacto = sitios_impacto(),
            campanhas_por_area = calendario_areas_impacto(),
            area_coluna = "area_id",
            niveis = length(grupos),
            subamostra_coluna = "subamostra",
            subamostras_por_sitio = if (length(unique(areas_impacto()$n_subamostras)) == 1L) areas_impacto()$n_subamostras[1] else NULL,
            momentos = momentos,
            repeticao_temporal = impacto_com_momentos()
          ),
          n_planejado = NULL,
          sorteio = NULL,
          # Preserva as opções do catálogo para discussão. Elas não validam
          # uma passagem automática de análise para a hierarquia por área.
          analise_sugerida = NULL, # A hierarquia por área exige adaptação antes de recomendar um modelo.
          variante = tipo_impacto(),
          analises_previstas = seletor_impacto$previstas()
        )))
      }

      ficha_mesclar(NULL, list(
        origem = paste("Planejamento observacional —", definicao$titulo),
        tipo = tipo_resolvido,
        pergunta = input$pergunta,
        resposta_coluna = input$resposta,
        eixos = list(grupos = list(coluna = fator_col, niveis = length(niveis_primeiro_fator()), nomes = niveis_primeiro_fator()),
          segundo_fator = if (segundo_fator()) list(coluna = fator2_coluna(), nomes = unique(combinacoes_transversal()$segundo)) else NULL),
        unidade_coluna = col_unidade,
        hierarquia = list(
          sitios_por_nivel = if (tipo_resolvido == "transversal_comparativo") {
            quantidades <- uas_por_grupo()
            if (length(unique(quantidades)) == 1L) unname(quantidades[1]) else NULL
          } else n_uas,
          uas_por_grupo = if (tipo_resolvido == "transversal_comparativo") uas_por_grupo() else NULL,
          item_por_ua = if (tipo_resolvido == "transversal_comparativo") ou_vazio(input$unidade_item, "item a definir") else NULL,
          sitios_por_categoria = if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) sitios_transversal() else NULL,
          unidades_por_ocasiao = if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "tempo_fator")) ou_vazio(input$unidades_tempo, "na") else NULL,
          niveis = length(grupos),
          subamostra_coluna = col_subamostra,
          subamostras_por_sitio = if (tem_subamostras) subamostras else NULL,
          localizacao_planejada = if (identical(tipo_resolvido, "transversal_comparativo") &&
              estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) list(
            sistema_referencia = ou_vazio(input$referencia_coordenadas, "WGS84"),
            precisao_horizontal_m = as.integer(ou_vazio(input$precisao_gps_m, 5)),
            espacamento_minimo_m = ou_vazio(input$espacamento_minimo_m, NULL),
            justificativa_espacamento = ou_vazio(input$justificativa_espacamento, NULL)
          ) else NULL
        ),
        n_planejado = NULL,
        sorteio = NULL,
        analise_sugerida = if (identical(tipo_resolvido, "transversal_comparativo")) {
          # As possibilidades marcadas são orientações; não validam uma passagem
          # automática que ignore pool, sítios, origem ou ocasiões.
          previstas <- seletor_transversal$previstas()
          NULL
        } else if (segundo_fator()) NULL else analise,
        variante = if (identical(tipo_resolvido, "transversal_comparativo")) tipo_transversal(),
        analises_previstas = if (identical(tipo_resolvido, "transversal_comparativo")) seletor_transversal$previstas()
      ))
    })

    # Downloads: Planilha Excel (.xlsx)
    # O transversal entrega só a coleta e suas orientações, sem um Projeto R.
    resumo_transversal <- shiny::reactive({
      grupos <- grupos_lista()
      n <- unname(uas_por_grupo()[grupos])
      pools <- unname(pools_por_grupo()[grupos])
      data.frame(Grupo = grupos, UAs = n, `Itens por UA` = pools,
        `Itens previstos` = n * pools, check.names = FALSE)
    })
    esquema_transversal <- shiny::reactive({
      validar_tempo_transversal()
      fator <- ou_vazio(input$fator_nome, "Grupo")
      if (segundo_fator()) fator <- paste(fator, "×", if (identical(tipo_transversal(), "tempo_fator")) "tempo" else ou_vazio(input$fator2_nome, "sexo"))
      n_respostas <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      respostas <- vapply(seq_len(n_respostas), function(i)
        ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)), character(1))
      desenhar_plano_transversal(resumo_transversal(), fator, respostas,
        ou_vazio(input$unidade_item, "item a definir"), variante = tipo_transversal(),
        sitios = if (identical(tipo_transversal(), "sitios_categorias")) sitios_transversal() else NULL)
    })
    output$resumo_transversal_intro <- shiny::renderUI({
      if (identical(tipo_transversal(), "tempo_fator") && !identical(input$unidades_tempo, "novas"))
        return(obs_sintese_ui(if (identical(input$unidades_tempo, "repetidas")) "Foi declarado acompanhamento das mesmas UAs. Reenquadre o plano no Longitudinal comparativo antes de gerar a coleta; as quantidades transversais não representam UAs distintas." else "Defina quais unidades serão coletadas em cada ocasião antes de gerar a coleta."))
      resumo <- resumo_transversal()
      shiny::tagList(
        shiny::p(shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir")),
        shiny::p(shiny::strong("Local e período: "), ou_vazio(input$local_periodo, "A definir")),
        shiny::p(sprintf("%d grupos · %d UAs · %d unidades físicas previstas (%s)", nrow(resumo),
          sum(resumo$UAs), sum(resumo[["Itens previstos"]]), ou_vazio(input$unidade_item, "item a definir")))
      )
    })
    output$resumo_transversal_tabela <- shiny::renderTable({ validar_tempo_transversal(); resumo_transversal() },
      striped = TRUE, bordered = TRUE, spacing = "s", rownames = FALSE)
    output$esquema_transversal_ui <- shiny::renderUI({
      shiny::plotOutput(session$ns("esquema_transversal"),
        height = paste0(max(650, 250 + nrow(resumo_transversal()) * 155), "px"))
    })
    output$esquema_transversal <- shiny::renderPlot({
      shiny::req(tipo_resolvido == "transversal_comparativo")
      esquema_transversal()
    }, res = 110)
    estacoes_gradiente <- shiny::reactive({
      if (gradiente_em_faixas()) return(data.frame(ua = estacoes_codigos(),
        faixa = rep(faixas_nomes(), each = uas_por_faixa_n()), unidade_gradiente = gradiente_unidade(),
        sistema = "", local = "", latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE))
      if (gradiente_dois_eixos()) return(data.frame(estacao = estacoes_codigos(), valor_previsto = estacoes_valores(),
        valor_previsto_2 = estacoes_valores2(), unidade_gradiente = paste(gradiente_unidade(), gradiente2_unidade(), sep = " / "),
        sistema = "", local = "", latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE))
      data.frame(estacao = estacoes_codigos(), valor_previsto = estacoes_valores(),
        unidade_gradiente = gradiente_unidade(), sistema = "", local = "",
        latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE)
    })
    orientacoes_gradiente <- shiny::reactive({
      campos <- c("Ambiente", "Origem", "Referências espaciais", "Registro interno", "Campanhas",
        "Protocolo", "Covariáveis", "Janela e ordem", "Literatura e pendências")
      ids <- c("gradiente_ambiente", "gradiente_fontes", "gradiente_referencia", "gradiente_subamostras",
        "gradiente_campanhas", "gradiente_protocolo", "gradiente_covariaveis", "gradiente_janela", "gradiente_literatura")
      dic <- dicionario_dados()
      rbind(data.frame(secao = "Planejamento", campo = c("Pergunta", campos),
          orientacao = c(ou_vazio(input$pergunta, "A definir"),
            vapply(ids, function(id) ou_vazio(input[[id]], "A definir"), character(1)))),
        data.frame(secao = "Coleta", campo = dic$coluna,
          orientacao = paste(dic$descricao, dic$unidade)),
        data.frame(secao = "Estações", campo = names(estacoes_gradiente()),
          orientacao = c("Código da mesma unidade na coleta.", if (gradiente_em_faixas()) "Faixa prevista da UA." else "Previsão do eixo: preserve para comparar com o valor real.", if (gradiente_dois_eixos()) "Previsão do 2º eixo.",
            "Unidade do eixo informado.", "Identifique a fonte ou o sistema estudado.", "Nome do local de coleta.",
            "Latitude em graus decimais; informe o referencial nas observações.", "Longitude em graus decimais.", "Motivos de alterações, referencial das coordenadas e notas de campo.")),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_gradiente_atual())), orientacao = cuidados_gradiente_atual()))
    })
    output$estacoes_gradiente <- DT::renderDT({
      DT::datatable(estacoes_gradiente(), rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })
    output$orientacoes_gradiente <- DT::renderDT({
      DT::datatable(orientacoes_gradiente(), rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
    })
    # O desenho usa somente a identificação da coleta, nunca respostas fictícias.
    esquema_observacional <- shiny::reactive({
      tab <- tabela_coleta_dados()
      if (tipo_resolvido == "impacto") return(desenhar_plano_impacto(sitios_impacto(), campanhas_impacto(), tipo = tipo_impacto(), calendario = calendario_areas_impacto()))
      if (identical(tipo_resolvido, "gradiente") && gradiente_dois_eixos()) {
        return(desenhar_plano_dois_eixos(estacoes_valores(), estacoes_valores2(), gradiente_coluna(), gradiente2_coluna(),
          gradiente_unidade(), gradiente2_unidade()))
      }
      if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        return(desenhar_plano_faixas(tab, gradiente_coluna(), gradiente_unidade(), faixas_nomes(),
          trimws(strsplit(ou_vazio(input$faixas_limites, ""), ",")[[1]])))
      }
      if (identical(tipo_resolvido, "gradiente")) {
        return(desenhar_plano_gradiente(tab, gradiente_coluna(), gradiente_unidade()))
      }
      if (tipo_resolvido == "longitudinal") return(desenhar_plano_longitudinal(
        tab, fator_nome_limpo(), unidade_coluna_nome(), momentos_lista(),
        ou_vazio(input$n_medidas, 60), ou_vazio(input$n_uas, 4), ou_vazio(input$perda_pct, 20),
        ou_vazio(input$janela_dias, 3), ou_vazio(input$linha_base, TRUE), ou_vazio(input$relogio, "comum")))
      unidade <- unidade_coluna_nome()
      tab$.unidade <- factor(tab[[unidade]], levels = unique(tab[[unidade]]))
      tab$.momento <- if ("momento" %in% names(tab))
        factor(tab$momento, levels = momentos_lista()) else factor(rep("Depois", nrow(tab)))
      tab$.grupo <- if (fator_nome_limpo() %in% names(tab)) tab[[fator_nome_limpo()]] else "Impacto"
      ggplot2::ggplot(tab, ggplot2::aes(x = .momento, y = .unidade, group = .unidade)) +
        {if ("momento" %in% names(tab) && length(unique(tab$momento)) > 1)
          ggplot2::geom_line(color = "#62B6B7")} +
        ggplot2::geom_point(color = "#2E7D8F", size = 3) +
        {if (tipo_resolvido == "longitudinal") ggplot2::facet_grid(.grupo ~ ., scales = "free_y", space = "free_y") else ggplot2::facet_wrap(~ .grupo, scales = "free_y")} +
        ggplot2::labs(x = "Momento", y = "Identificador da unidade",
          title = "Unidades e momentos previstos",
          subtitle = if ("momento" %in% names(tab)) "Pontos ligados representam medições da mesma unidade" else "Cada ponto representa um sítio no recorte após a mudança") + ggplot2::theme_minimal()
    })
    output$desenho_observacional <- shiny::renderPlot({ esquema_observacional() }, res = 110)
    output$resumo_observacional_intro <- shiny::renderUI({
      if (identical(tipo_resolvido, "impacto")) return(shiny::tagList(
        shiny::p(class = "mb-2", shiny::strong(switch(tipo_impacto(),
          ci = "CI — Controle–Impacto", ba = "BA — Antes–Depois", baci = "BACI — Antes–Depois / Controle–Impacto"))),
        shiny::p(class = "mb-0", shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir"))))
      shiny::p(shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir"))
    })
    output$resumo_impacto_indicadores <- shiny::renderUI({
      r <- resumo_areas_impacto()
      valores <- c(Áreas = nrow(r), Sítios = sum(r$n_sitios), `Subamostras por campanha` = sum(r$Registros_por_campanha),
        `Registros no estudo` = sum(r$Linhas))
      shiny::div(class = "obs-impacto-indicadores", lapply(seq_along(valores), function(i)
        shiny::div(class = "obs-impacto-indicador", shiny::strong(format(valores[i], big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)),
          shiny::span(names(valores)[i]))))
    })
    output$resumo_observacional_tabela <- shiny::renderTable({
      if (tipo_resolvido == "impacto") {
        r <- resumo_areas_impacto()
        return(data.frame(Área = c(r$nome, "Total"), Condição = c(r$condicao, "—"), Sítios = c(r$n_sitios, sum(r$n_sitios)),
          `Subamostras por sítio` = c(as.character(r$n_subamostras), "—"), Campanhas = c(as.character(r$Campanhas), "—"),
          `Registros por campanha` = c(r$Registros_por_campanha, sum(r$Registros_por_campanha)),
          `Registros no estudo` = c(r$Linhas, sum(r$Linhas)), check.names = FALSE))
      }
      tab <- tabela_coleta_dados()
      unidade <- if (identical(tipo_resolvido, "gradiente")) "estacao" else unidade_coluna_nome()
      if (tipo_resolvido == "gradiente" && gradiente_dois_eixos()) return(data.frame(
        Item = c("1º eixo", "2º eixo", "Estações (combinações)", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(sprintf("%s: %g a %g %s", gradiente_coluna(), min(estacoes_valores()), max(estacoes_valores()), gradiente_unidade()),
          sprintf("%s: %g a %g %s", gradiente2_coluna(), min(valores_eixo2()), max(valores_eixo2()), gradiente2_unidade()),
          nrow(tab), nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "gradiente" && gradiente_em_faixas()) return(data.frame(
        Item = c("Variável do gradiente", "Faixas", "UAs por faixa", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(gradiente_coluna(), paste(faixas_nomes(), collapse = " · "), uas_por_faixa_n(),
          nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "gradiente") return(data.frame(
        Item = c("Variável do gradiente", "Faixa prevista", "Estações / UAs", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(gradiente_coluna(), sprintf("%g a %g %s", min(estacoes_valores()), max(estacoes_valores()), gradiente_unidade()),
          nrow(tab), nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "longitudinal") return(data.frame(
        Item = c("Grupos", "Meta de UAs por grupo ao final", "Perda esperada (%)", "UAs iniciais por grupo", "UAs distintas iniciais", "Momentos por UA", "Linhas da coleta", "Medidas previstas por UA e visita"),
        Quantidade = c(length(grupos_lista()), ou_vazio(input$n_uas, 4), ou_vazio(input$perda_pct, 20), n_longitudinal(),
          length(unique(tab[[unidade]])), length(momentos_lista()), nrow(tab), ou_vazio(input$n_medidas, 60))))
      data.frame(Item = c("Unidades distintas", "Momentos por unidade", "Linhas da coleta", "Variáveis de resposta"),
        Quantidade = c(length(unique(tab[[unidade]])),
          if ("momento" %in% names(tab)) length(unique(tab$momento)) else 1,
          nrow(tab), ou_vazio(input$n_vars_resposta, 2)))
    }, striped = TRUE, bordered = TRUE, spacing = "s", rownames = FALSE)
    cuidados_transversal <- c(
      "Uma linha representa uma UA; a contagem não comprova independência.",
      "Defina a seleção, a composição e a medição no protocolo antes da coleta."
    )
    orientacoes_transversal <- shiny::reactive({
      dic <- dicionario_dados()
      rbind(
        orientacoes_contexto(),
        data.frame(secao = "Planejamento", campo = c("Pergunta", "Local e período", "Seleção", "Procedimentos", "Item ou porção física", "Distância mínima entre estações (m)", "Hidrodinâmica e estudo-piloto", "Coordenadas previstas"),
          orientacao = c(ou_vazio(input$pergunta, "A definir"), ou_vazio(input$local_periodo, "A definir"),
            ou_vazio(input$criterios_coleta, "A definir"), ou_vazio(input$procedimentos_coleta, "A definir"),
            ou_vazio(input$unidade_item, "item a definir"),
            if (estacao_transversal()) ou_vazio(input$espacamento_minimo_m, "A definir após piloto e avaliação hidrodinâmica") else "Não se aplica à unidade atual",
            if (estacao_transversal()) ou_vazio(input$justificativa_espacamento, "A definir antes da coleta") else "Não se aplica à unidade atual",
            if (estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) sprintf("Latitude e longitude WGS 84 por estação; precisão horizontal máxima: %d m.", as.integer(ou_vazio(input$precisao_gps_m, 5))) else "Não solicitadas nesta ficha")),
        data.frame(secao = "Preenchimento", campo = c("Como preencher", "Exemplo ilustrativo", "Ausências"),
          orientacao = c("Preserve ua, grupo, replica e pool previstos. Preencha as respostas, lote_origem, data_coleta e observacoes. O cabeçalho está na primeira linha; não acrescente títulos acima dele.",
            "Exemplo fictício: lote_origem = barco_01; data_coleta = 2026-10-15. Para uma resposta em %, digite 12,5 (sem o símbolo). Este exemplo não é um dado coletado.",
            obs_ausencias)),
        data.frame(secao = "Colunas", campo = dic$coluna,
          orientacao = paste0(dic$descricao, ifelse(nzchar(dic$unidade), paste0(" [", dic$unidade, "]"), ""))),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_transversal_plano())), orientacao = cuidados_transversal_plano()),
        data.frame(secao = "Planejamento", campo = c("Variante", "Formação do pool", "Análise planejada"),
          orientacao = c(variantes_transversal()[[tipo_transversal()]]$rotulo,
            if (any(pools_por_grupo() > 1)) ou_vazio(input$protocolo_pool, "A definir") else "Sem pool físico",
            ou_vazio(input$analise_planejada_transversal, "A definir")))
      )
    })
    output$baixar_planilha <- shiny::downloadHandler(
      # O nome do arquivo acompanha o delineamento.
      filename = function() {
        prefixo <- if (identical(tipo_resolvido, "gradiente")) "planilha_coleta_gradiente_" else if (tipo_resolvido == "longitudinal") "planilha_coleta_longitudinal_" else if (tipo_resolvido == "impacto") "planilha_coleta_impacto_" else "planilha_coleta_transversal_"
        paste0(prefixo, format(Sys.Date(), "%Y-%m-%d"), ".xlsx")
      },
      content = function(file) {
        coleta <- tabela_coleta_dados()
        dicionario <- dicionario_dados()
        if (identical(tipo_resolvido, "transversal_comparativo")) {
          escrever_excel_transversal(coleta, orientacoes_transversal(), file)
          return(invisible(NULL))
        }
        if (tipo_resolvido == "longitudinal") {
          orientacoes <- orientacoes_longitudinal()
          escrever_excel_transversal(coleta, orientacoes, file, tabelas = list(
            coleta = coleta, unidades = unidades_longitudinal(),
            calendario = calendario_longitudinal(), orientacoes = orientacoes))
          return(invisible(NULL))
        }
        if (tipo_resolvido == "gradiente") {
          orientacoes <- orientacoes_gradiente()
          escrever_excel_transversal(coleta, orientacoes, file, tabelas = list(
            coleta = coleta, estacoes = estacoes_gradiente(), orientacoes = orientacoes))
          return(invisible(NULL))
        }
        if (tipo_resolvido == "impacto") {
          orientacoes <- orientacoes_impacto()
          escrever_excel_transversal(coleta, orientacoes, file, tabelas = list(
            coleta = coleta, areas = resumo_areas_impacto(), sitios = sitios_impacto(), campanhas = calendario_areas_impacto(), orientacoes = orientacoes))
          return(invisible(NULL))
        }
        ficha_tbl <- ficha_tabela(ficha())
        writexl::write_xlsx(list(coleta = coleta, dicionario = dicionario, ficha_planejamento = ficha_tbl), file)
      }
    )

    # Downloads: Dicionário CSV
    output$baixar_dicionario <- shiny::downloadHandler(
      filename = function() paste0("dicionario_dados_", format(Sys.Date(), "%Y-%m-%d"), ".csv"),
      content = function(file) {
        utils::write.csv(dicionario_dados(), file, row.names = FALSE, fileEncoding = "UTF-8")
      }
    )

    # Downloads: Relatório Word (.docx)
    output$baixar_relatorio <- shiny::downloadHandler(
      filename = function() paste0("relatorio_planejamento_observacional_", format(Sys.Date(), "%Y-%m-%d"), ".docx"),
      content = function(file) {
        if (identical(tipo_resolvido, "transversal_comparativo")) {
          escrever_word_transversal(file, ou_vazio(input$pergunta, "A definir"),
            texto_metodologia_artigo_str(), resumo_transversal(), dicionario_dados(),
            cuidados_transversal_plano(), tabela_coleta_dados(), esquema_transversal(),
            item = ou_vazio(input$unidade_item, "item a definir"))
          return(invisible(NULL))
        }
        if (tipo_resolvido == "longitudinal") {
          tab <- tabela_coleta_dados()
          resumo <- data.frame(Grupo = grupos_lista(), UAs_iniciais = n_longitudinal(),
            UAs_desejadas = ou_vazio(input$n_uas, 4), Momentos = length(momentos_lista()),
            Linhas = n_longitudinal() * length(momentos_lista()))
          escrever_word_transversal(file, ou_vazio(input$pergunta, "A definir"),
            texto_metodologia_artigo_str(), resumo, dicionario_dados(),
            cuidados_longitudinal, tab, esquema_observacional(), longitudinal = TRUE,
            fonte = "Curadoria EAPA: Planejamento_05_LONGITUDINAL (outubro de 2026). Exemplos didáticos de mesas de ostras e viveiros de tambaqui. Apoio: Hurlbert (1984), Matthews et al. (1990), Laird e Ware (1982), Diggle et al. (2002), Zuur et al. (2009), Fitzmaurice, Laird e Ware (2011) e Wickham (2014).")
          return(invisible(NULL))
        }
        if (tipo_resolvido == "gradiente") {
          tab <- tabela_coleta_dados()
          resumo <- if (gradiente_em_faixas()) data.frame(UA = tab$ua, Faixa = tab$faixa, UAs = 1L, check.names = FALSE)
          else data.frame(Estação = tab$estacao, Valor_previsto = tab[[gradiente_coluna()]],
            UAs = 1L, check.names = FALSE)
          resumo[["Itens previstos"]] <- tab$pool
          escrever_word_transversal(file, ou_vazio(input$pergunta, "A definir"),
            texto_metodologia_artigo_str(), resumo, dicionario_dados(), cuidados_gradiente_atual(),
            tab, esquema_observacional(),
            titulo_documento = "Planejamento — Delineamento observacional de gradiente",
            fonte = paste("Planejamento observacional EAPA: estudo de gradiente.",
              "As referências específicas e decisões pendentes são as declaradas pelo pesquisador na metodologia."))
          return(invisible(NULL))
        }
        if (tipo_resolvido == "impacto") {
          r <- resumo_areas_impacto()
          resumo <- data.frame(Grupo = r$nome, Condicao = r$condicao, Area_ID = r$area_id,
            UAs_iniciais = r$n_sitios, Campanhas = r$Campanhas,
            Subamostras_por_visita = r$n_subamostras, Linhas = r$Linhas)
          escrever_word_transversal(file, ou_vazio(input$pergunta, "A definir"), texto_metodologia_artigo_str(),
            resumo, dicionario_dados(), cuidados_impacto, tabela_coleta_dados(), esquema_observacional(),
            longitudinal = TRUE, impacto = TRUE, titulo_documento = paste("Planejamento de estudo de impacto", toupper(tipo_impacto())),
            fonte = "Curadoria EAPA Planejamento_01_IMPACTO, revisada em outubro de 2026. Apoio: Hurlbert (1984), Stewart-Oaten et al. (1986), Underwood (1994), Downes et al. (2002) e Smokorowski e Randall (2017). As contagens descrevem o plano; não validam independência nem causalidade.")
          return(invisible(NULL))
        }
        pasta <- tempfile("relatorio_obs_")
        dir.create(pasta)
        antigo <- getwd()
        on.exit(setwd(antigo), add = TRUE)
        on.exit(unlink(pasta, recursive = TRUE), add = TRUE)

        texto_metodo <- texto_metodologia_artigo_str()
        coleta <- tabela_coleta_dados()
        dicionario <- dicionario_dados()

        utils::write.csv(coleta, file.path(pasta, "planilha_coleta.csv"), row.names = FALSE, fileEncoding = "UTF-8")
        utils::write.csv(dicionario, file.path(pasta, "dicionario.csv"), row.names = FALSE, fileEncoding = "UTF-8")

        # O Word recebe título e cuidados conforme o delineamento.
        titulo_doc <- if (identical(tipo_resolvido, "gradiente")) {
          "Ficha de Planejamento — Estudo de Gradiente"
        } else {
          "Ficha de Planejamento — Transversal Comparativo"
        }
        cuidados_doc <- if (identical(tipo_resolvido, "gradiente")) {
          c(
            "- **Unidade amostral:** cada estação ocupa uma linha; medidas internas são resumidas conforme a resposta. Pool conta somente os itens de uma mistura física.",
            "- **Cobertura da faixa:** distribuir as estações por toda a faixa do gradiente, incluindo os valores intermediários.",
            "- **Autocorrelação espacial:** estações muito próximas tendem a valores parecidos só pela proximidade; aumentar o espaçamento.",
            "- **Pseudorréplica:** subamostras da mesma estação não são repetições independentes; a repetição vem das várias estações."
          )
        } else {
          c(
            "- **Massa ou volume equitativo:** Cada item deve contribuir com a mesma quantidade de biomassa para o pool.",
            "- **Indivíduo único:** Nenhum item participa de mais de uma UA.",
            "- **Réplicas analíticas:** Duplicatas de bancada medem precisão de pipetagem e devem ser resumidas pela média.",
            "- **Interpretação de variâncias sob pools desiguais:** As médias são comparáveis, mas variâncias de grupos com pools diferentes refletem misturas distintas (Var = σ²/k)."
          )
        }
        qmd_lines <- c(
          "---",
          sprintf("title: \"%s\"", titulo_doc),
          "author: \"Trilha — Estatística Aplicada à Pesca e Aquicultura\"",
          sprintf("date: \"%s\"", format(Sys.Date(), "%d/%m/%Y")),
          "format:",
          "  docx: default",
          "---",
          "",
          "# Pergunta do Estudo",
          ou_vazio(input$pergunta, "Não declarada"),
          "",
          "# Material e Métodos (Texto para Artigo)",
          texto_metodo,
          "",
          "# Cuidados Metodológicos de Bancada e Coleta",
          cuidados_doc,
          "",
          "# Dicionário de Dados da Coleta",
          "```{r, echo=FALSE}",
          "dicionario <- read.csv('dicionario.csv', check.names=FALSE)",
          "knitr::kable(dicionario)",
          "```",
          "",
          "# Planilha de Coleta (Primeiras Linhas)",
          "```{r, echo=FALSE}",
          "planilha <- read.csv('planilha_coleta.csv', check.names=FALSE)",
          "knitr::kable(head(planilha, 25))",
          "```"
        )
        writeLines(qmd_lines, file.path(pasta, "relatorio.qmd"), useBytes = TRUE)
        setwd(pasta)
        system2("quarto", c("render", "relatorio.qmd", "--to", "docx"))
        resultado <- file.path(pasta, "relatorio.docx")
        if (!file.exists(resultado)) stop("Não foi possível gerar o Word.", call. = FALSE)
        file.copy(resultado, file, overwrite = TRUE)
      }
    )

    # Downloads: Projeto R (.zip)
    output$baixar_projeto <- shiny::downloadHandler(
      filename = function() paste0("projeto_planejamento_observacional_", format(Sys.Date(), "%Y-%m-%d"), ".zip"),
      content = function(file) {
        pasta_temp <- tempfile("proj_obs_")
        dir.create(pasta_temp)
        antigo_wd <- getwd()
        on.exit(setwd(antigo_wd), add = TRUE)
        on.exit(unlink(pasta_temp, recursive = TRUE), add = TRUE)

        proj_dir <- file.path(pasta_temp, "projeto_planejamento_observacional")
        dir.create(proj_dir)
        dir.create(file.path(proj_dir, "dados"))
        dir.create(file.path(proj_dir, "R"))

        # Dados da coleta
        coleta <- tabela_coleta_dados()
        dicionario <- dicionario_dados()
        writexl::write_xlsx(list(coleta = coleta, dicionario = dicionario), file.path(proj_dir, "dados", "planilha_coleta.xlsx"))
        utils::write.csv(coleta, file.path(proj_dir, "dados", "planilha_coleta.csv"), row.names = FALSE, fileEncoding = "UTF-8")

        # Script modelo R
        r_script <- c(
          "# Planejamento de Delineamento Observacional — Trilha",
          "# Importação e Análise Preliminar",
          "",
          "library(readxl)",
          "dados <- read_excel('dados/planilha_coleta.xlsx', sheet = 'coleta')",
          "",
          "# Visualização rápida da estrutura",
          "head(dados)",
          "summary(dados)"
        )
        writeLines(r_script, file.path(proj_dir, "R", "01_importar_coleta.R"))

        # Rproj
        rproj <- c("Version: 1.0", "RestoreWorkspace: Default", "SaveWorkspace: Default")
        writeLines(rproj, file.path(proj_dir, "projeto.Rproj"))

        setwd(pasta_temp)
        utils::zip(file, files = "projeto_planejamento_observacional")
      }
    )

    if (identical(tipo_resolvido, "transversal_comparativo")) {
      # As saídas devem refletir os campos iniciais mesmo antes da visita à subaba.
      for (id in c("ui_vars_resposta_campos", "ui_amostra_categorias", "sitios_transversal_campos", "aviso_tempo_transversal"))
        shiny::outputOptions(output, id, suspendWhenHidden = FALSE)
    }
    invisible(list(
      pergunta = shiny::reactive(input$pergunta),
      fator_nome = fator_nome_limpo,
      grupos = grupos_lista,
      ficha = ficha
    ))
  })
}
