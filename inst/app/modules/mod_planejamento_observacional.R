source(if (file.exists("modules/planejamento_analises.R")) "modules/planejamento_analises.R" else "inst/app/modules/planejamento_analises.R", encoding = "UTF-8", local = TRUE)
# Painéis sob demanda (nao_suspender); no app já vem carregado, nos testes do módulo isolado, não.
if (!exists("nao_suspender", mode = "function")) source(if (file.exists(file.path("modules", "paineis_sob_demanda.R"))) file.path("modules", "paineis_sob_demanda.R") else file.path("inst", "app", "modules", "paineis_sob_demanda.R"), encoding = "UTF-8")
source(if (file.exists(file.path("modules", "conceitos_planejamento.R"))) file.path("modules", "conceitos_planejamento.R") else file.path("inst", "app", "modules", "conceitos_planejamento.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "transversal_sitios_desenho.R"))) file.path("modules", "transversal_sitios_desenho.R") else file.path("inst", "app", "modules", "transversal_sitios_desenho.R"), encoding = "UTF-8", local = TRUE)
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

source(if (file.exists(file.path("modules", "longitudinal_plano.R"))) file.path("modules", "longitudinal_plano.R") else file.path("inst", "app", "modules", "longitudinal_plano.R"), encoding = "UTF-8", local = TRUE)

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
      titulo = "Estudos de impacto",
      definicao = "Planeja quatro estruturas sobre uma mudança ambiental: BACI assimétrico acompanha um impacto com vários controles; CI compara impacto e referência após a mudança; BA acompanha sítios antes e depois; BACI compara a mudança no impacto com a mudança nas referências. Sítios, ambientes, campanhas e subamostras têm papéis diferentes no desenho.",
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
    shiny::p(class = "obs-apresentacao-revisao", `data-obs-auxiliar` = "orientação geral sobre adaptação do guia à pesquisa", "Esses delineamentos servem como guias de planejamento e podem precisar de adaptações à sua pesquisa. Revise as escolhas com base na literatura específica antes da coleta."),
    if (tipo != "impacto") shiny::p(class = "small text-muted", definicao$alerta))
  if (tipo %in% c("transversal_comparativo", "longitudinal", "gradiente")) {
    obs_planejamento_colunas_ui(
      shiny::div(class = "obs-apresentacao", apresentacao,
        if (tipo == "transversal_comparativo") shiny::p("Os grupos ou condições são observados em um recorte temporal, sem atribuição experimental dos grupos.")),
      shiny::div(class = "obs-apresentacao", orientacoes))
  } else shiny::div(class = "obs-apresentacao", apresentacao, orientacoes)
}

planejamento_observacional_painel <- function(tipo, sob_demanda = FALSE) {
  if (tipo %in% c("transversal", "comparativo")) tipo <- "transversal_comparativo"
  definicao <- catalogo_delineamentos_observacionais()[[tipo]]
  if (is.null(definicao)) stop("Delineamento observacional desconhecido.", call. = FALSE)
  icone <- shiny::icon(switch(tipo,
    transversal_comparativo = "table-columns",
    longitudinal = "calendar-days",
    gradiente = "sliders",
    impacto = "scale-balanced",
    "clipboard-list"
  ))
  conteudo <- function() {
    mod_planejamento_observacional_ui(
      paste0("obs_", tipo), tipo,
      variaveis_ui = NULL
    )
  }
  # No app, o painel é montado quando o menu é aberto (modules/paineis_sob_demanda.R).
  if (isTRUE(sob_demanda)) {
    return(painel_sob_demanda(paste0("obs_", tipo), definicao$titulo, icone, conteudo))
  }
  bslib::nav_panel(title = definicao$titulo, icon = icone, conteudo())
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
  list(coleta = c("Meça o valor exato de X e a resposta em cada UA; valores previstos não substituem medidas de campo.",
    "Subamostras pertencem à mesma UA e não aumentam o n independente. Justifique o espaçamento pelo processo e por informações prévias ou piloto.",
    switch(variante, faixas = "Faixas organizam o campo. Registrar somente seus rótulos transforma a análise em comparação de categorias.",
      categoria = "Inícios e fins podem diferir entre grupos. Compare as curvas no trecho de X coberto pelos grupos; fora dele, a comparação depende de extrapolação. Identifique sítios compartilhados.",
      dois_eixos = "Cubra o plano, incluindo combinações pouco representadas. Use informações prévias ou piloto; não é preciso calcular correlação sem dados.",
      "Cubra a amplitude do gradiente, incluindo valores intermediários, sem grandes lacunas.")),
    analise = c(switch(variante,
      categoria = "Avalie diferenças de nível, inclinação e forma. A interação sozinha não testa toda a igualdade das curvas. Considere dependência por sítio somente se o desenho exigir.",
      dois_eixos = "Se X1 e X2 variam quase sempre juntos, fica difícil estimar separadamente suas associações com Y. Considere a interação entre eles e a curva de cada um.",
      "Use regressão com X contínuo: uma reta ou uma curva, conforme a resposta e a forma da relação."),
      "A identificação de curvatura depende da cobertura, amplitude, replicação e variabilidade; não há quantidade universal que a garanta.",
      "Associação não demonstra causalidade. A dependência espacial ou temporal deve corresponder à organização real das observações."))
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
  ba = "BA compara as mesmas unidades antes e depois. Sem referência, a mudança pode acompanhar chuvas, sazonalidade ou uma tendência regional.",
  baci_assimetrico = "Locais em números diferentes são acompanhados antes e depois, preservando a variação entre controles. Com um único impacto, a conclusão permanece vinculada ao evento estudado; sítios não o replicam.",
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

obs_tipos_unidade <- function(transversal = FALSE) {
  c("Não informado" = "na",
    if (transversal) c(
      "Indivíduo (peixe, ostra, caranguejo)" = "individuo",
      "Porção de tecido ou produto" = "porcao",
      "Amostra de água" = "agua",
      "Amostra de sedimento ou solo" = "sedimento",
      "Lote de pescado ou de produção" = "lote",
      "Lance ou operação de pesca" = "lance",
      "Embarcação ou unidade produtiva" = "unidade_produtiva",
      "Estação ou ponto de coleta" = "estacao",
      "Trecho ou transecto" = "transecto",
      "Parcela ou quadrante" = "parcela"),
    "Unidades naturais (categoria geral)" = "naturais",
    "Unidades instaladas (tanques, gaiolas, mesas)" = "instaladas",
    if (transversal) c("Outro tipo — descreva abaixo" = "outro"))
}

obs_tipo_unidade_ui <- function(ns, transversal = FALSE) {
  shiny::tagList(
    shiny::selectInput(ns("tipo_unidade"), "Tipo de unidade (opcional):",
      choices = if (transversal) obs_tipos_unidade(TRUE) else c("Não informado" = "na",
        "Unidades naturais (ostras de banco, peixes capturados, plâncton)" = "naturais",
        "Unidades instaladas pelo pesquisador (tanques-rede, gaiolas, mesas de cultivo)" = "instaladas"),
      selected = "na", width = "100%"),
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
    tabela <- planejamento_tipos_excel(tabelas[[aba]])
    openxlsx::writeData(wb, aba, tabela, headerStyle = cabecalho, withFilter = FALSE,
      borders = "all", borderColour = "#CBDDE4")
    if (nrow(tabela) > 0L) {
      openxlsx::addStyle(wb, aba, corpo, rows = seq_len(nrow(tabela)) + 1L,
        cols = seq_len(ncol(tabela)), gridExpand = TRUE, stack = TRUE)
      openxlsx::addStyle(wb, aba, openxlsx::createStyle(fgFill = "#EFF7F8"),
        rows = seq(2, nrow(tabela) + 1, by = 2), cols = seq_len(ncol(tabela)),
        gridExpand = TRUE, stack = TRUE)
    }
    openxlsx::setRowHeights(wb, aba, rows = 1, heights = 30)
    if (aba == "coleta" && nrow(tabela) > 0L) openxlsx::setRowHeights(wb, aba, rows = 2:(nrow(tabela) + 1), heights = 22)
    openxlsx::freezePane(wb, aba, firstRow = TRUE)
    openxlsx::setColWidths(wb, aba, cols = seq_len(ncol(tabela)), widths = if (aba == "orientacoes") c(18, 25, 95) else 20)
    if (aba == "orientacoes" && nrow(tabela) > 0L) {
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
# Coordenadas em pixels de uma prancheta de 1200 px; tela e Word respeitam
# essa proporção. Textos têm áreas próprias, independentes das setas e símbolos.
# Apresentação dinâmica de Um fator; as quantidades vêm do resumo canônico.
# Contagens internas não são intercambiáveis: pool é mistura; subamostras são medidas separadas.
obs_composicao_ua <- function(modo = "direta", quantidades = 1L) {
  stopifnot(length(modo) == 1L, modo %in% c("direta", "subamostras", "pool"),
    length(quantidades) > 0L, all(is.finite(quantidades) & quantidades >= 1 & quantidades == floor(quantidades)))
  q <- as.integer(quantidades); names(q) <- names(quantidades)
  if (modo == "direta") q[] <- 1L
  list(modo = modo, itens = q,
    pool = stats::setNames(if (modo == "pool") q else rep(1L, length(q)), names(q)),
    subamostras = stats::setNames(if (modo == "subamostras") q else rep(0L, length(q)), names(q)))
}
# Planilha de medidas originais: uma linha por subamostra, vinculada à UA.
obs_tabela_subamostras <- function(coleta) {
  if (!"subamostras_previstas" %in% names(coleta)) return(data.frame())
  n <- coleta$subamostras_previstas
  stopifnot(all(is.finite(n) & n >= 0 & n == floor(n)))
  idx <- rep(seq_len(nrow(coleta)), times = n)
  d <- coleta[idx, setdiff(names(coleta), c("pool", "subamostras_previstas", "n_medidas")), drop = FALSE]
  d$subamostra <- unlist(lapply(n, seq_len), use.names = FALSE)
  id <- if ("ua_id" %in% names(d)) d$ua_id else if ("ua" %in% names(d)) d$ua else d$estacao
  d$subamostra_id <- paste0(id, if ("campanha" %in% names(d)) paste0("-", d$campanha) else "", "-S", d$subamostra)
  rownames(d) <- NULL
  d
}

obs_modo_resumo <- function(resumo) {
  modo <- attr(resumo, "composicao_ua")
  if (is.null(modo)) "pool" else modo
}

desenhar_transversal_generico_svg <- function(resumo, fator = "Grupo", item = "item a definir") {
  stopifnot(nrow(resumo) > 0L, all(resumo$UAs >= 1L),
    all(resumo[["Itens por UA"]] >= 1L))
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  modo <- obs_modo_resumo(resumo)
  cores <- c("#2294ce", "#69ad39", "#f49a27", "#7959a5", "#237f86", "#ca6683")
  fundos <- c("#eef8ff", "#f4faec", "#fff7ec", "#f4f0fa", "#edf8f6", "#fff1f6")
  texto <- function(x, y, rotulo, fonte = 20, forte = FALSE, ancora = "start", cor = "#0f3b5f")
    sprintf('<text x="%g" y="%g" font-size="%g" text-anchor="%s" fill="%s"%s>%s</text>',
      x, y, fonte, ancora, cor, if (forte) ' font-weight="600"' else "", esc(rotulo))
  seta <- function(x, y, x2, y2 = y, cor = "#2294ce")
    sprintf('<path d="M %g %g L %g %g m -10 -6 l 10 6 -10 6" fill="none" stroke="%s" stroke-width="2.5"/>', x, y, x2, y2, cor)
  nomes <- lapply(as.character(resumo$Grupo), function(x) strwrap(x, width = 23))
  alturas <- vapply(nomes, function(x) max(175, 70 + 24 * length(x)), numeric(1))
  topos <- 155 + c(0, head(cumsum(alturas + 16), -1))
  altura <- tail(topos + alturas, 1) + 18
  origem_y <- mean(topos + alturas / 2)
  partes <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 %g" role="img" aria-label="Desenho dinâmico de um fator: grupos, UAs e detalhe de uma unidade" font-family="Calibri, Arial, sans-serif">', altura),
    sprintf('<rect width="1600" height="%g" rx="10" fill="white"/>', altura),
    texto(24, 34, "Transversal · um fator, comparação entre grupos", 25, TRUE))
  for (i in seq_along(strwrap(gsub("_", " ", fator, fixed = TRUE), width = 95)))
    partes <- c(partes, texto(24, 64 + (i - 1) * 21, strwrap(gsub("_", " ", fator, fixed = TRUE), width = 95)[i], 18))
  partes <- c(partes,
    '<rect x="24" y="91" width="1552" height="35" rx="9" fill="#f0f7fa"/>',
    texto(42, 115, "Uma ocasião ou janela de coleta · cada UA participa uma vez · sem acompanhamento longitudinal", 18),
    texto(165, 147, "GRUPOS", 18), texto(530, 147, "UNIDADES AMOSTRAIS", 18),
    texto(1015, 147, "UMA UA EM DETALHE", 18),
    sprintf('<circle cx="75" cy="%g" r="10" fill="#147f89"/>', origem_y),
    texto(75, origem_y + 28, "Recorte", 16, ancora = "middle"),
    texto(75, origem_y + 49, "da coleta", 16, ancora = "middle"))
  for (i in seq_len(nrow(resumo))) {
    y <- topos[i]; h <- alturas[i]; cy <- y + h / 2
    cor <- cores[(i - 1) %% length(cores) + 1L]; fundo <- fundos[(i - 1) %% length(fundos) + 1L]
    n <- as.integer(resumo$UAs[i]); k <- as.integer(resumo[["Itens por UA"]][i]); exibidas <- min(n, 12L)
    partes <- c(partes, sprintf('<g class="transversal-dinamico-grupo" data-grupo="%s" data-uas="%d" data-itens-por-ua="%d">', esc(resumo$Grupo[i]), n, k),
      seta(91, origem_y, 150, cy, cor),
      sprintf('<rect x="165" y="%g" width="285" height="%g" rx="12" fill="%s" stroke="%s" stroke-opacity=".35"/>', y, h, fundo, cor))
    for (j in seq_along(nomes[[i]])) partes <- c(partes, texto(186, y + 33 + (j - 1) * 24, nomes[[i]][j], 23, TRUE))
    partes <- c(partes, texto(186, y + 44 + length(nomes[[i]]) * 24, sprintf("%d %s", n, if (n == 1) "UA" else "UAs"), 22),
      texto(186, y + h - 19, "Categoria de um fator", 17, cor = "#597888"),
      seta(463, cy, 507, cy, cor))
    colunas <- min(4L, exibidas); linhas <- ceiling(exibidas / colunas)
    for (j in seq_len(exibidas)) {
      x <- 550 + ((j - 1) %% colunas) * 92
      py <- cy - 16 + (floor((j - 1) / colunas) - (linhas - 1) / 2) * 38
      partes <- c(partes, sprintf('<circle class="transversal-dinamico-ua" cx="%g" cy="%g" r="14" fill="%s"/>', x, py, cor))
    }
    partes <- c(partes, texto(690, y + h - 18, if (n > exibidas) sprintf("%d de %d UAs desenhadas", exibidas, n) else sprintf("n = %d UAs neste grupo", n), 18, ancora = "middle", cor = "#597888"),
      seta(910, cy, 987, cy, cor),
      sprintf('<rect x="1005" y="%g" width="570" height="%g" rx="12" fill="%s" stroke="%s" stroke-opacity=".35"/>', y, h, fundo, cor),
      sprintf('<circle class="transversal-dinamico-ua-detalhe" cx="1060" cy="%g" r="21" fill="%s"/>', cy - 28, cor),
      texto(1120, cy - 34, "Uma UA", 23, TRUE),
      texto(1120, cy - 5, if (modo == "subamostras") sprintf("%d subamostras medidas separadamente", k) else if (modo == "direta" || k == 1) "Medição direta na UA" else sprintf("Pool: %d itens misturados", k), 19),
      texto(1120, cy + 28, if (modo == "subamostras") "Resumo por UA conforme o protocolo" else if (modo == "pool" && k > 1) "Mistura física antes da medição" else "Sem subamostras declaradas", 18),
      texto(1120, cy + 55, if (k > 6 && modo != "direta") sprintf("6 de %d itens internos desenhados", k) else "Os itens internos não criam novas UAs", 16, cor = "#597888"))
    if (modo != "direta") for (dx in if (min(k, 6L) == 1L) 0 else seq(-34, 34, length.out = min(k, 6L))) partes <- c(partes,
      sprintf('<path d="M 1060 %g L %g %g" stroke="%s" stroke-width="1.5" fill="none"/><circle class="%s" data-papel="%s" cx="%g" cy="%g" r="6" fill="%s" stroke="%s" stroke-width="2"%s/>',
        cy - 7, 1060 + dx, cy + 43, cor,
        if (modo == "subamostras") "transversal-dinamico-subamostra" else "transversal-dinamico-item-pool",
        if (modo == "subamostras") "planejada" else "mistura-fisica",
        1060 + dx, cy + 43, if (modo == "subamostras") "white" else cor, cor,
        if (modo == "subamostras") ' stroke-dasharray="3 3"' else ""))
    partes <- c(partes, '</g>')
  }
  paste0(paste(partes, collapse = ""), "</svg>")
}

desenhar_plano_transversal <- function(resumo, fator = "Grupo", respostas = character(), item = "item a definir", variante = "um_fator", sitios = NULL, combinacoes = NULL) {
  dois_fatores <- identical(variante, "dois_fatores")
  # Os níveis vêm do cadastro, sem decompor nomes que podem conter separadores.
  if (dois_fatores && is.null(combinacoes)) {
    partes <- strsplit(as.character(resumo$Grupo), " · | × ")
    combinacoes <- data.frame(primeiro = vapply(partes, `[`, character(1), 1L),
      segundo = vapply(partes, function(x) paste(x[-1], collapse = " × "), character(1)))
  }
  if (dois_fatores) stopifnot(nrow(combinacoes) == nrow(resumo))
  largura <- 1200
  margem <- 24
  item <- trimws(item)
  if (!nzchar(item)) item <- "item a definir"
  n_grupos <- nrow(resumo)
  indices <- seq_len(min(n_grupos, 6L))
  pools <- resumo[["Itens por UA"]]
  modo <- obs_modo_resumo(resumo)
  cores <- rep(c("#2E7D8F", "#0F3B5F", "#62B6B7"), length.out = length(indices))
  # Mede a fonte sem abrir janela nem gravar arquivo. Ao retornar, restaura-se
  # o dispositivo anterior (inclusive quando a chamada parte de renderPlot).
  grDevices::pdf(file = NULL, family = "Helvetica", pointsize = 12)
  dispositivo_metricas <- grDevices::dev.cur()
  on.exit(grDevices::dev.off(dispositivo_metricas), add = TRUE)
  # A quebra usa a largura real do texto e da área, com folga para a fonte da tela.
  quebrar <- function(rotulo, largura, fonte, negrito = FALSE) {
    medir <- function(x) graphics::strwidth(x, units = "inches",
      cex = fonte * 72.27 / 96 / 12, font = if (negrito) 2 else 1) * 96
    limite <- largura * .96
    palavras <- strsplit(gsub("[[:space:]]+", " ", trimws(rotulo)), " ", fixed = TRUE)[[1]]
    palavras <- unlist(lapply(palavras, function(x) {
      if (medir(x) <= limite) return(x)
      partes <- character(); atual <- ""
      for (letra in strsplit(x, "", fixed = TRUE)[[1]]) {
        if (nzchar(atual) && medir(paste0(atual, letra)) > limite) {
          partes <- c(partes, atual); atual <- ""
        }
        atual <- paste0(atual, letra)
      }
      c(partes, atual)
    }), use.names = FALSE)
    linhas <- character(); atual <- ""
    for (palavra in palavras) {
      proposta <- if (nzchar(atual)) paste(atual, palavra) else palavra
      if (nzchar(atual) && medir(proposta) > limite) {
        linhas <- c(linhas, atual); atual <- palavra
      } else atual <- proposta
    }
    paste(c(linhas, atual), collapse = "\n")
  }
  areas <- list()
  bloco <- function(id, rotulo, x, topo, largura, fonte = 14, negrito = FALSE) {
    rotulo <- quebrar(rotulo, largura, fonte, negrito)
    altura <- max(1L, length(strsplit(rotulo, "\n", fixed = TRUE)[[1]])) * fonte * 1.3 + 4
    z <- list(id = id, rotulo = rotulo, x = x, topo = topo, largura = largura,
      altura = altura, fonte = fonte, negrito = negrito)
    areas[[length(areas) + 1L]] <<- z
    z
  }
  base_subtitulo <- if (variante == "tempo_fator") "Cortes transversais sucessivos: UAs diferentes em cada ocasião." else if (variante == "sitios_categorias") "Sítios vinculados às categorias; cada sítio corresponde a uma UA." else "Grupos preexistentes em um único recorte temporal."
  subtitulo <- paste(base_subtitulo, if (grepl("×", fator, fixed = TRUE)) "Fatores:" else "Fator:", fator)
  titulo <- bloco("titulo", "Delineamento transversal comparativo", margem, 18, 1152, 21, TRUE)
  sub <- bloco("subtitulo", subtitulo, margem, titulo$topo + titulo$altura + 4, 1152)
  eixo_y <- sub$topo + sub$altura + 32
  tempo <- bloco("tempo", "tempo", 1100, eixo_y - 25, 65, 12.5)
  janela_topo <- eixo_y + 16
  janela_rotulo <- if (variante == "tempo_fator") "Novas UAs em cada ocasião" else "Coleta em uma única janela"
  janela_largura <- graphics::strwidth(janela_rotulo, units = "inches", cex = 14 * 72.27 / 96 / 12, font = 2) * 96 / .96 + 32
  janela <- bloco("janela", janela_rotulo, 54, janela_topo + 5, janela_largura - 32, 14, TRUE)
  cabecalho_y <- janela_topo + janela$altura + 32
  if (dois_fatores) {
    bloco("cabecalho_fator1", "Fator 1", 224, cabecalho_y, 130, 14, TRUE)
    bloco("cabecalho_fator2", "Fator 2", 390, cabecalho_y, 142, 14, TRUE)
  } else bloco("cabecalho_grupos", "GRUPOS", 272, cabecalho_y, 260, 14, TRUE)
  bloco("cabecalho_uas", "UNIDADES AMOSTRAIS", 574, cabecalho_y, 200, 13, TRUE)
  bloco("cabecalho_composicao", "COMPOSIÇÃO", 800, cabecalho_y, 376, 14, TRUE)
  cursor <- cabecalho_y + 38
  linhas <- list()
  for (i in indices) {
    nome <- bloco(paste0("grupo_", i), if (dois_fatores) combinacoes$segundo[i] else resumo$Grupo[i],
      if (dois_fatores) 402 else 286, cursor + 14, if (dois_fatores) 118 else 232, 14, TRUE)
    estat <- bloco(paste0("quantidade_", i), sprintf("%d %s · %d %s/UA", resumo$UAs[i],
      if (resumo$UAs[i] == 1) "UA" else "UAs", pools[i], if (modo == "subamostras") "subamostras" else if (pools[i] == 1) "item" else "itens"),
      if (dois_fatores) 402 else 286, nome$topo + nome$altura + 6, if (dois_fatores) 118 else 232, 13)
    descricao <- bloco(paste0("composicao_", i), sprintf("%d %s (%s)", pools[i], if (modo == "subamostras") "subamostras" else if (pools[i] == 1) "item" else "itens", item),
      816, cursor + 14, 344, 14, TRUE)
    grafico_y <- descricao$topo + descricao$altura + 27
    saida <- bloco(paste0("uma_ua_", i), "1 UA", 1124, grafico_y - 10, 40, 13, TRUE)
    fim_composicao <- grafico_y + 14
    if (pools[i] > 5) {
      nota <- bloco(paste0("itens_ilustrados_", i), sprintf("5 de %d itens ilustrados", pools[i]), 816, grafico_y + 20, 344, 12.5)
      fim_composicao <- nota$topo + nota$altura
    }
    exibidas <- min(resumo$UAs[i], 5L)
    codigos <- if (is.null(sitios)) rep("", exibidas) else sitios[[i]][seq_len(exibidas)]
    codigos[is.na(codigos)] <- ""
    rotulos_sitios <- lapply(seq_len(exibidas), function(j) {
      if (!nzchar(codigos[j])) return(NULL)
      bloco(sprintf("sitio_%d_%d", i, j), codigos[j], 628, 0, 146, 12)
    })
    passo_ua <- max(18, vapply(rotulos_sitios, function(z) if (is.null(z)) 0 else z$altura + 4, numeric(1)))
    altura_uas <- (exibidas - 1) * passo_ua + 12
    altura <- max(112, estat$topo + estat$altura + 14 - cursor,
      fim_composicao + 14 - cursor, altura_uas + 58)
    centro <- cursor + altura / 2
    ys <- centro - 15 + if (exibidas == 1) 0 else seq(-altura_uas / 2 + 6, altura_uas / 2 - 6, length.out = exibidas)
    for (j in seq_len(exibidas)) if (!is.null(rotulos_sitios[[j]])) {
      id <- rotulos_sitios[[j]]$id
      pos <- which(vapply(areas, function(z) identical(z$id, id), logical(1)))
      areas[[pos]]$topo <- ys[j] - areas[[pos]]$altura / 2
    }
    bloco(paste0("contagem_uas_", i), if (resumo$UAs[i] > exibidas)
      sprintf("%d de %d UAs ilustradas", exibidas, resumo$UAs[i]) else
      sprintf("%d %s", exibidas, if (exibidas == 1) "UA" else "UAs"),
      574, cursor + altura - 32, 200, 12.5)
    linhas[[i]] <- list(topo = cursor, altura = altura, centro = centro,
      grafico_y = grafico_y, uas_y = ys, cor = cores[i], k = pools[i])
    cursor <- cursor + altura + 18
  }
  fator1_blocos <- list()
  if (dois_fatores) for (nivel in unique(combinacoes$primeiro[indices])) {
    ids <- indices[combinacoes$primeiro[indices] == nivel]
    topo <- linhas[[min(ids)]]$topo
    fim <- linhas[[max(ids)]]$topo + linhas[[max(ids)]]$altura
    centro <- (topo + fim) / 2
    nome <- bloco(paste0("fator1_", min(ids)), nivel, 236, topo + 14, 106, 14, TRUE)
    areas[[length(areas)]]$topo <- centro - nome$altura / 2
    fator1_blocos[[length(fator1_blocos) + 1L]] <- list(ids = ids, topo = topo, altura = fim - topo, centro = centro)
  }
  origem_y <- mean(vapply(linhas, function(z) z$centro, numeric(1)))
  origem <- bloco("origem", if (variante == "tempo_fator") "ocasiões da coleta" else "recorte da coleta", 24, 0, 140, 13.5)
  areas[[length(areas)]]$topo <- origem_y - origem$altura / 2
  cursor <- cursor + 4
  if (n_grupos > length(indices)) {
    restantes <- setdiff(seq_len(n_grupos), indices)
    outros <- bloco("demais_grupos", sprintf("Exibidos %d de %d grupos. Demais %d grupos: %d UAs e %d unidades físicas. A coleta contém todos os grupos e as contagens completas.",
      length(indices), n_grupos, length(restantes), sum(resumo$UAs[restantes]), sum(resumo$UAs[restantes] * pools[restantes])),
      38, cursor + 10, 1124, 13)
    cursor <- outros$topo + outros$altura + 20
  }
  resumo_topo <- cursor
  nomes <- gsub("_", " ", utils::head(respostas, 3), fixed = TRUE)
  rotulo_respostas <- if (length(nomes)) paste(nomes, collapse = ", ") else "a definir"
  if (length(respostas) > 3) rotulo_respostas <- paste0(rotulo_respostas, "; + ", length(respostas) - 3, " na coleta")
  resposta <- bloco("resumo_respostas", paste0("1 UA = 1 linha na coleta · Respostas: ", rotulo_respostas), 38, cursor + 14, 1124, 14, TRUE)
  totais <- bloco("resumo_totais", sprintf("%d %s · %d UAs = %d linhas de coleta · %d itens internos previstos (%s)",
    n_grupos, if (grepl("×", fator, fixed = TRUE)) "combinações de fatores" else if (n_grupos == 1) "grupo" else "grupos",
    sum(resumo$UAs), sum(resumo$UAs), sum(resumo$UAs * pools), item),
    38, resposta$topo + resposta$altura + 9, 1124, 13)
  resumo_fim <- totais$topo + totais$altura + 14
  legenda <- paste0("Cada seta entre um grupo e um retângulo representa uma UA; mostram-se até 5 por grupo. A coleta preserva todos os grupos e totais. ",
    if (modo == "subamostras") "Os círculos pontilhados representam subamostras medidas separadamente; o resumo por UA não é pool. " else "Os pontos da composição representam itens físicos; vários itens misturados formam pool. ",
    "O esquema não tem escala espacial e não demonstra independência nem causalidade.")
  rodape <- bloco("legenda", legenda, margem, resumo_fim + 18, 1152, 13)
  altura <- ceiling(rodape$topo + rodape$altura + 24)
  p <- ggplot2::ggplot()
  caixa <- function(x, y, w, h, fundo, borda = NA) {
    p <<- p + ggplot2::annotate("rect", xmin = x, xmax = x + w,
      ymin = altura - y - h, ymax = altura - y, fill = fundo, colour = borda, linewidth = .4)
  }
  seta <- function(x, y, xend, yend = y, cor = "#2E7D8F") {
    p <<- p + ggplot2::annotate("segment", x = x, y = altura - y, xend = xend, yend = altura - yend,
      colour = cor, linewidth = .55, arrow = grid::arrow(length = grid::unit(2.3, "mm"), type = "closed"))
  }
  seta(38, eixo_y, 1162)
  caixa(38, janela_topo, janela_largura, janela$altura + 10, "#CBDCE9")
  p <- p + ggplot2::annotate("point", x = 188, y = altura - origem_y,
    shape = 21, size = 5, fill = "#2E7D8F", colour = "white", stroke = .7)
  for (i in indices) {
    z <- linhas[[i]]
    if (dois_fatores) {
      grupo <- fator1_blocos[[which(vapply(fator1_blocos, function(g) i %in% g$ids, logical(1)))]]
      if (i == grupo$ids[1]) {
        seta(203, origem_y, 216, grupo$centro, z$cor)
        caixa(224, grupo$topo, 130, grupo$altura, "#E6F3F1")
      }
      seta(360, grupo$centro, 382, z$centro, z$cor)
      caixa(390, z$topo, 142, z$altura, "#F1F7F8")
    } else {
      seta(203, origem_y, 262, z$centro, z$cor)
      caixa(272, z$topo, 260, z$altura, if (i %% 2) "#F1F7F8" else "#E6F3F1")
    }
    for (y in z$uas_y) {
      seta(540, z$centro, 582, y, z$cor)
      caixa(592, y - 5, 26, 10, z$cor)
    }
    caixa(800, z$topo, 376, z$altura, "#FAFCFC", "#D9E8E9")
    pontos_x <- 826 + (seq_len(min(z$k, 5L)) - 1) * 14
    if (modo == "subamostras") {
      for (cx in pontos_x) {
        angulo <- seq(0, 2 * pi, length.out = 50)
        p <- p + ggplot2::annotate("path", x = cx + 4 * cos(angulo),
          y = altura - z$grafico_y + 4 * sin(angulo), colour = z$cor, linewidth = .5, linetype = "dotted")
      }
    } else p <- p + ggplot2::annotate("point", x = pontos_x, y = altura - z$grafico_y,
      shape = 21, size = 2.5, fill = z$cor, colour = "white")
    seta(max(pontos_x) + 18, z$grafico_y, 1080, cor = z$cor)
    caixa(1092, z$grafico_y - 6, 26, 12, z$cor)
  }
  caixa(margem, resumo_topo, 1152, resumo_fim - resumo_topo, "#FBEAD1")
  for (z in areas) p <- p + ggplot2::annotate("text", x = z$x, y = altura - z$topo - z$altura / 2,
    label = z$rotulo, hjust = 0, vjust = .5, size = z$fonte * 25.4 / 96,
    colour = "#0F3B5F", fontface = if (z$negrito) "bold" else "plain", lineheight = 1.15)
  p <- p + ggplot2::coord_fixed(xlim = c(0, largura), ylim = c(0, altura), expand = FALSE) +
    ggplot2::labs(title = "Delineamento transversal comparativo", subtitle = subtitulo, caption = legenda) +
    ggplot2::theme_void() + ggplot2::theme(plot.title = ggplot2::element_blank(),
      plot.subtitle = ggplot2::element_blank(), plot.caption = ggplot2::element_blank(),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA), plot.margin = ggplot2::margin(0, 0, 0, 0))
  attr(p, "transversal_layout") <- list(largura = largura, altura = altura, areas = areas,
    linhas = linhas, origem_y = origem_y, resumo_topo = resumo_topo, resumo_fim = resumo_fim,
    fator1_blocos = fator1_blocos, combinacoes = if (dois_fatores) combinacoes else NULL,
    grupos_exibidos = length(indices), n_grupos = n_grupos, total_uas = sum(resumo$UAs), total_itens = sum(resumo$UAs * pools))
  p
}

# Infográfico gerado do plano informado, como no longitudinal.
# Pontos em posições proporcionais aos valores do gradiente.
# Os cartões mantêm espaço para leitura e são ligados às posições das estações.
# Hierarquia do gradiente contínuo: nenhuma resposta ou campanha é simulada.
# Figura temporal: tabela vetorial centralizada, com largura natural por coluna.
gradiente_hierarquia_tempo_svg <- function(d) {
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  largura_col <- vapply(seq_along(d), function(j) {
    textos <- c(names(d)[j], as.character(d[[j]]))
    max(105, min(190, 24 + 8 * max(nchar(textos), na.rm = TRUE)))
  }, numeric(1))
  largura <- sum(largura_col)
  linhas <- if (nrow(d) <= 12L) seq_len(nrow(d)) else c(seq_len(10L), nrow(d) - 1L, nrow(d))
  altura <- 68 + length(linhas) * 38 + 38
  inicio <- c(0, head(cumsum(largura_col), -1))
  texto <- function(x, y, valor, cor = "#103b5f", forte = FALSE) sprintf(
    '<text x="%.1f" y="%.1f" text-anchor="middle" dominant-baseline="middle" font-family="sans-serif" font-size="14" fill="%s"%s>%s</text>',
    x, y, cor, if (forte) ' font-weight="bold"' else '', esc(valor))
  partes <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" role="img" aria-label="Tabela dinâmica da hierarquia no tempo" style="display:block;width:100%%;height:auto">', largura, altura),
    sprintf('<rect width="%d" height="68" rx="6" fill="#103b5f"/>', largura))
  for (j in seq_along(d)) {
    cab <- strwrap(names(d)[j], width = max(10, floor(largura_col[j] / 8)))
    if (!length(cab)) cab <- ""
    for (k in seq_along(cab)) partes <- c(partes, texto(inicio[j] + largura_col[j] / 2,
      34 + (k - (length(cab) + 1) / 2) * 18, cab[k], "white", TRUE))
  }
  for (r in seq_along(linhas)) {
    i <- linhas[r]; y <- 68 + (r - 1) * 38
    partes <- c(partes, sprintf('<g data-linha="%d"><rect x="0" y="%d" width="%d" height="38" fill="%s"/>', i, y, largura,
      if (r %% 2) "#edf6f8" else "#ffffff"))
    for (j in seq_along(d)) {
      v <- d[[j]][i]
      v <- if (is.na(v) || !nzchar(as.character(v))) "—" else if (is.numeric(v)) format(v, trim = TRUE, digits = 5, decimal.mark = ",") else as.character(v)
      partes <- c(partes, texto(inicio[j] + largura_col[j] / 2, y + 19, v))
    }
    partes <- c(partes, '</g>')
  }
  legenda <- if (nrow(d) > 12L) sprintf("Resumo: primeiras 10 e últimas 2 de %d registros. Todas as linhas em Tabelas de coleta.", nrow(d)) else
    sprintf("%d UAs · %d campanhas · %d registros", length(unique(d$Estação)), length(unique(d$Campanha)), nrow(d))
  partes <- c(partes, texto(largura / 2, altura - 16, legenda), '</svg>')
  sprintf('<div class="obs-gradiente-tempo-figura" style="width:%dpx;max-width:100%%;margin:12px auto">%s</div>', largura, paste(partes, collapse = ""))
}

# Síntese espacial usa as quantidades desenhadas, sem gerar resultados.
gradiente_sintese_espaco_ui <- function(ids, valores, quantidades, unidade, pool = FALSE) {
  fmt <- function(x) format(x, trim = TRUE, digits = 5, decimal.mark = ",")
  n <- length(ids)
  interno <- if (pool) "itens por pool" else "subamostras por estação"
  quantidade <- if (length(unique(quantidades)) == 1L)
    sprintf("%d estações × %s %s = %s itens previstos.", n, fmt(quantidades[1]), interno, fmt(sum(quantidades))) else
    sprintf("%d estações, com %s a %s %s: %s itens previstos ao todo.", n, fmt(min(quantidades)), fmt(max(quantidades)), interno, fmt(sum(quantidades)))
  posicoes <- sort(unique(valores))
  gaps <- diff(posicoes)
  intervalo <- if (!length(gaps)) "Uma posição de X; sem amplitude entre estações." else if (length(unique(signif(gaps, 8))) == 1L)
    sprintf("Intervalo de %s %s entre posições de X.", fmt(gaps[1]), unidade) else
    sprintf("Intervalos de %s a %s %s entre posições de X; confira os trechos menos cobertos.", fmt(min(gaps)), fmt(max(gaps)), unidade)
  shiny::div(class = "obs-gradiente-sintese-espaco", style = "margin:4px 0 0;padding:10px 14px;background:#f1f7f8;border:1px solid #d6e7eb;border-radius:8px;font-size:13px;line-height:1.4",
    shiny::h6(style = "margin:0 0 6px;font-size:14px", "Síntese do desenho"),
    shiny::tags$ul(style = "margin:0;padding-left:18px",
      shiny::tags$li(shiny::strong("Quantidades: "), quantidade),
      shiny::tags$li(shiny::strong("Registros: "), sprintf("%d linhas por campanha, uma por estação. Subamostras não são novas UAs; ", n),
        if (pool) "o pool fornece um valor por variável." else "as medidas internas devem ser resumidas conforme a resposta, preservando os dados originais."),
      shiny::tags$li(shiny::strong("Cobertura de X: "), sprintf("%s a %s %s; %d posições distintas. %s", fmt(min(valores)), fmt(max(valores)), unidade, length(posicoes), intervalo)),
      shiny::tags$li(shiny::strong("No campo: "), "meça X e a resposta na mesma estação e ocasião; registre localização, esforço e condições da coleta. A reta representa a escala de X; equivale a distância espacial apenas quando X é uma distância.")))
}


# Desenho esquemático: faixas ordenadas não atribuem X numérico às UAs.


# Contrato numérico do plano: limites de faixa e espaçamento em unidades de X.
gradiente_categoria_controle_id <- function(nome, campo) paste0("grad_cat_", paste(format(charToRaw(enc2utf8(nome))), collapse = ""), "_", campo)

faixas_controle_id <- function(nome, campo) paste0("faixa_", paste(format(charToRaw(enc2utf8(nome))), collapse = ""), "_", campo)

planejar_posicoes_faixas <- function(nomes, quantidades, intervalos, passos) {
  stopifnot(length(nomes) == length(quantidades), nrow(intervalos) == length(nomes),
    ncol(intervalos) == 2L, length(passos) == length(nomes))
  shiny::validate(shiny::need(all(is.finite(intervalos)) && all(intervalos[, 2] > intervalos[, 1]),
    "Cada faixa precisa de limite máximo maior que o mínimo."),
    shiny::need(all(is.finite(passos)) && all(passos >= 0),
      "Informe espaçamentos não negativos."))
  if (length(nomes) > 1L) shiny::validate(shiny::need(
    all(intervalos[-1, 1] >= intervalos[-length(nomes), 2]),
    "As faixas devem seguir a ordem de X, sem sobreposição. Ajuste os limites nos sliders."))
  capacidade <- intervalos[, 2] - intervalos[, 1]
  shiny::validate(shiny::need(all((quantidades - 1) * passos <= capacidade + 1e-7),
    "O espaçamento entre UAs excede a largura da faixa. Reduza o espaçamento ou amplie os limites."))
  valores <- unlist(lapply(seq_along(nomes), function(i) {
    centro <- mean(intervalos[i, ])
    centro + (seq_len(quantidades[i]) - (quantidades[i] + 1) / 2) * passos[i]
  }), use.names = FALSE)
  list(nomes = nomes, quantidades = quantidades, intervalos = intervalos,
    passos = passos, valores = valores,
    lacunas = if (length(nomes) > 1L) intervalos[-1, 1] - intervalos[-length(nomes), 2] else numeric())
}

# Reutiliza a geometria do contínuo: as UAs e os limites ocupam suas posições reais em X.
gradiente_faixas_posicoes_svg <- function(ids, plano, quantidades, eixo, unidade, pool = FALSE) {
  dominio <- if (is.null(plano$dominio)) range(plano$intervalos) else plano$dominio
  base <- gradiente_hierarquia_espaco_svg(ids, plano$valores, quantidades, eixo, unidade, pool,
    dominio = dominio, por_linha = 24L)
  h <- as.numeric(sub('.*viewBox="0 0 1120 ([0-9]+)".*', '\\1', base))
  corpo <- sub('^.*?<rect width="1120" height="100%" fill="white"/>', '', base)
  corpo <- sub('^<text[^>]*>.*?</text><text[^>]*>.*?</text>', '', corpo)
  corpo <- sub('</svg>$', '', corpo)
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  x <- function(v) 85 + 950 * (v - dominio[1]) / diff(dominio)
  fundos <- vapply(seq_along(plano$nomes), function(i) {
    esquerda <- x(plano$intervalos[i, 1]); direita <- x(plano$intervalos[i, 2])
    centro <- (esquerda + direita) / 2
    sprintf('<g class="gradiente-faixa" data-faixa="%s"><rect x="%.4f" y="65" width="%.4f" height="%d" rx="8" fill="#fff8e7" stroke="#efa02a" stroke-width="2" stroke-dasharray="8 5"/><text x="%.4f" y="87" text-anchor="middle" font-family="sans-serif" font-size="15" font-weight="bold" fill="#b95308">%s</text><text x="%.4f" y="108" text-anchor="middle" font-family="sans-serif" font-size="12" fill="#103b5f">%s – %s %s</text></g>',
      esc(plano$nomes[i]), esquerda, direita - esquerda, h - 30, centro, esc(plano$nomes[i]), centro,
      esc(format(plano$intervalos[i, 1], trim = TRUE, decimal.mark = ",")),
      esc(format(plano$intervalos[i, 2], trim = TRUE, decimal.mark = ",")), esc(unidade))
  }, character(1))
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 %d" role="img" aria-label="Faixas e UAs em suas posições planejadas no eixo X" style="display:block;width:100%%;height:auto">', h + 60),
    '<rect width="1120" height="100%" fill="white"/>',
    sprintf('<text x="35" y="25" font-family="sans-serif" font-size="18" font-weight="bold" fill="#103b5f">%s (%s) — faixas ordenadas</text>', esc(gsub("_", " ", eixo, fixed = TRUE)), esc(unidade)),
    '<text x="35" y="49" font-family="sans-serif" font-size="14" fill="#526873">Posições e intervalos proporcionais a X previsto. Confirme o valor exato na coleta.</text>',
    paste(fundos, collapse = ""), '<g transform="translate(0,60)">', corpo, '</g></svg>')
}

gradiente_faixas_espaco_svg <- function(ids, faixas, quantidades, eixo, unidade,
                                       limites = character(), pool = FALSE) {
  stopifnot(length(ids) > 0L, length(ids) == length(faixas),
    length(ids) == length(quantidades), all(is.finite(quantidades)), all(quantidades >= 1))
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  grupos <- unique(faixas)
  colunas <- min(3L, length(grupos)); largura <- 1080 / colunas
  cores <- grDevices::rgb(grDevices::colorRamp(c("#83d4ce", "#103b5f"))(
    seq(0, 1, length.out = max(2L, length(grupos)))), maxColorValue = 255)
  texto <- function(x, y, s, tamanho = 15, cor = "#103b5f", peso = "normal") {
    sprintf('<text x="%.2f" y="%.2f" text-anchor="middle" font-family="sans-serif" font-size="%s" font-weight="%s" fill="%s">%s</text>',
      x, y, tamanho, peso, cor, esc(s))
  }
  partes <- character(); fundos <- character(); eixos <- character(); topo <- 86
  for (inicio in seq.int(1L, length(grupos), by = colunas)) {
    indices <- seq.int(inicio, min(inicio + colunas - 1L, length(grupos)))
    planos <- lapply(indices, function(g) {
      idx <- which(faixas == grupos[g])
      por_linha <- max(1L, floor((largura - 30) / 80))
      linhas <- split(idx, ceiling(seq_along(idx) / por_linha))
      limite <- if (length(limites) >= g && nzchar(trimws(limites[g]))) limites[g] else "Limites a definir"
      legenda <- strwrap(limite, width = max(15L, floor((largura - 30) / 8)))
      alturas <- vapply(linhas, function(ii) 140 + 18 *
        (ceiling(min(20, max(quantidades[ii])) / 5) - 1), numeric(1))
      list(linhas = linhas, legenda = legenda, alturas = alturas,
        altura = 87 + 17 * max(0, length(legenda) - 1) + sum(alturas))
    })
    # Todas as faixas compartilham as mesmas retas e alturas de linha.
    n_linhas <- max(vapply(planos, function(z) length(z$linhas), integer(1)))
    extra_legenda <- 17 * max(vapply(planos, function(z) max(0, length(z$legenda) - 1), numeric(1)))
    alturas_linhas <- vapply(seq_len(n_linhas), function(r) max(vapply(planos,
      function(z) if (length(z$alturas) >= r) z$alturas[r] else 0, numeric(1))), numeric(1))
    ys <- topo + 102 + extra_legenda + c(0, head(cumsum(alturas_linhas), -1))
    altura <- 87 + extra_legenda + sum(alturas_linhas)
    for (y_eixo in ys) eixos <- c(eixos, sprintf('<path class="gradiente-faixas-eixo" d="M 15 %.2f H 1075 V %.2f L 1105 %.2f L 1075 %.2f V %.2f H 15 Z" fill="url(#gradiente-faixas-cor)"/>',
      y_eixo - 8, y_eixo - 21, y_eixo, y_eixo + 21, y_eixo + 8))
    for (j in seq_along(indices)) {
      g <- indices[j]; z <- planos[[j]]; x0 <- 20 + (j - 1) * largura
      fundos <- c(fundos, sprintf('<rect x="%.2f" y="%.2f" width="%.2f" height="%.2f" rx="12" fill="#fff8e7" stroke="#efa02a" stroke-width="2" stroke-dasharray="8 5"/>',
        x0 + 5, topo, largura - 10, altura))
      partes <- c(partes, sprintf('<g class="gradiente-faixa" data-faixa="%s">', esc(grupos[g])),
        texto(x0 + largura / 2, topo + 28, grupos[g], 18, "#b95308", "bold"))
      for (l in seq_along(z$legenda)) partes <- c(partes,
        texto(x0 + largura / 2, topo + 50 + (l - 1) * 17, z$legenda[l], 13))
      y <- topo + 102 + max(0, length(z$legenda) - 1) * 17
      for (r in seq_along(z$linhas)) {
        ii <- z$linhas[[r]]; y <- ys[r]
        xs <- if (length(ii) == 1L) x0 + largura / 2 else
          seq(x0 + 45, x0 + largura - 45, length.out = length(ii))

        for (a in seq_along(ii)) {
          i <- ii[a]; x <- xs[a]; n <- quantidades[i]; mostrados <- min(n, 20L)
          partes <- c(partes, sprintf('<g class="gradiente-ua" data-estacao="%s" data-quantidade="%s">', esc(ids[i]), n),
            texto(x, y - 30, "X: medir", 13),
            sprintf('<circle class="gradiente-estacao" cx="%.2f" cy="%.2f" r="23" fill="%s" stroke="#103b5f" stroke-width="2"/>', x, y, cores[g]),
            texto(x, y + 5, ids[i], 14, if (g > length(grupos) / 2) "white" else "#103b5f", "bold"))
          for (k in seq_len(mostrados)) {
            cx <- x + ((k - 1L) %% min(5L, mostrados) - (min(5L, mostrados) - 1) / 2) * 15
            cy <- y + 57 + floor((k - 1L) / 5) * 18
            partes <- c(partes, sprintf('<path d="M %.2f %.2f L %.2f %.2f" stroke="#55aeb3"/><circle class="gradiente-subamostra" cx="%.2f" cy="%.2f" r="5" fill="#34b7ba"/>', x, y + 23, cx, cy, cx, cy))
          }
          label_y <- y + 80 + 18 * (ceiling(mostrados / 5) - 1)
          rotulo <- if (pool) sprintf("%d itens/pool", n) else if (n == 1) "1 medida" else sprintf("%d subamostras", n)
          partes <- c(partes, texto(x, label_y, rotulo, 11),
            if (n > 20) texto(x, label_y + 15, "20 desenhadas", 11), '</g>')
        }
        y <- y + z$alturas[r]
      }
      partes <- c(partes, '</g>')
    }
    topo <- topo + altura + 34
  }
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 %d" role="img" aria-label="Hierarquia espacial do gradiente em faixas; posições esquemáticas" style="display:block;width:100%%;height:auto">', ceiling(topo)),
    '<rect width="1120" height="100%" fill="white"/>',
    texto(560, 25, paste0(gsub("_", " ", eixo, fixed = TRUE), " (", unidade, ") — faixas ordenadas"), 18, peso = "bold"),
    texto(560, 52, "Da menor para a maior faixa. Posições esquemáticas; meça o X exato de cada UA.", 14),
    '<defs><linearGradient id="gradiente-faixas-cor" gradientUnits="userSpaceOnUse" x1="15" y1="0" x2="1105" y2="0"><stop stop-color="#83d4ce"/><stop offset="1" stop-color="#103b5f"/></linearGradient></defs>',
    paste(fundos, collapse = ""), paste(eixos, collapse = ""), paste(partes, collapse = ""), '</svg>')
}

gradiente_faixas_leitura_ui <- function(ids, faixas, quantidades, pool = FALSE) {
  shiny::tags$ul(class = "obs-gradiente-faixas-leitura",
    shiny::tags$li(shiny::strong("Identificar a UA e a faixa: "),
      "preserve o código e a faixa previstos, meça o valor exato do gradiente e registre local, data e esforço."),
    shiny::tags$li(shiny::strong("Medir a resposta: "),
      "resumo de medidas não é pool; pool é mistura física de itens. Medidas internas não são novas UAs."),
    shiny::tags$li(shiny::strong("Registrar a coleta: "),
      "uma linha por UA em cada campanha, com o X medido e as respostas previstas (por exemplo, abundância ou biomassa)."),
    shiny::tags$li(shiny::strong("Quantidades do plano: "),
      sprintf("%d faixas; %s UAs por faixa, na ordem apresentada; %d UAs = %d linhas por campanha. %d %s ao todo por campanha.",
        length(unique(faixas)), paste(as.integer(table(factor(faixas, levels = unique(faixas)))), collapse = ", "),
        length(ids), length(ids), sum(quantidades), if (pool) "itens em pools" else "medidas internas")),
    shiny::tags$li(shiny::strong("Distribuição e independência: "),
      "espalhe as UAs de cada faixa. O desenho não comprova independência nem causalidade; faixas organizam a coleta e não substituem o X exato na análise."))
}

gradiente_hierarquia_espaco_svg <- function(ids, valores, quantidades, eixo, unidade, pool = FALSE, dominio = NULL, por_linha = 8L) {
  stopifnot(length(ids) > 0L, length(ids) == length(valores), length(ids) == length(quantidades), all(is.finite(valores)))
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  amplitude <- if (is.null(dominio)) range(valores) else dominio
  proporcao <- if (diff(amplitude) > 0) (valores - amplitude[1]) / diff(amplitude) else rep(0.5, length(valores))
  cores <- grDevices::rgb(grDevices::colorRamp(c("#83d4ce", "#103b5f"))(proporcao), maxColorValue = 255)
  ordem <- order(valores, seq_along(ids))
  layouts <- list(); topo <- 75
  for (r in seq_len(ceiling(length(ids) / por_linha))) {
    idx <- ordem[seq.int((r - 1L) * por_linha + 1L, min(r * por_linha, length(ids)))]
    # Escala linear global: nunca redistribuir os pontos para evitar colisões.
    xs <- 85 + 950 * proporcao[idx]
    faixas <- integer(length(idx)); ocupadas <- numeric()
    for (j in seq_along(idx)) {
      livre <- which(xs[j] - ocupadas >= 110)
      faixa <- if (length(livre)) livre[1] else length(ocupadas) + 1L
      ocupadas[faixa] <- xs[j]; faixas[j] <- faixa - 1L
    }
    raios <- vapply(seq_along(xs), function(j) {
      outros <- abs(xs[j] - xs[-j])
      if (!length(outros)) 25 else max(2, min(25, min(outros) * 0.43))
    }, numeric(1))
    y <- topo + 50 + max(faixas) * 22
    extra <- 18 * (pmax(1, ceiling(pmin(quantidades[idx], 20) / 5)) - 1)
    baixo <- y + max(85 + faixas * 82 + extra) + 25
    layouts[[r]] <- list(idx = idx, xs = xs, faixas = faixas, raios = raios, y = y)
    topo <- baixo + 15
  }
  altura <- ceiling(topo - 15)
  partes <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 %d" role="img" aria-label="Estações posicionadas proporcionalmente ao valor de X" style="display:block;width:100%%;height:auto">', altura),
    '<rect width="1120" height="100%" fill="white"/>',
    sprintf('<text x="35" y="30" font-family="sans-serif" font-size="17" font-weight="bold" fill="#103b5f">%s (%s)</text>',
      esc(if (eixo == "distancia_fonte") "Distância da fonte" else gsub("_", " ", eixo, fixed = TRUE)), esc(unidade)),
    '<text x="35" y="56" font-family="sans-serif" font-size="14" fill="#526873">Posições proporcionais a X. Cada bolinha menor representa uma subamostra ou item medido na estação.</text>')
  for (r in seq_along(layouts)) {
    z <- layouts[[r]]; idx <- z$idx; y <- z$y
    partes <- c(partes,
      sprintf('<defs><linearGradient id="gradiente-hierarquia-cor-%d" gradientUnits="userSpaceOnUse" x1="85" y1="0" x2="1035" y2="0"><stop stop-color="#83d4ce"/><stop offset="1" stop-color="#103b5f"/></linearGradient></defs>', r),
      sprintf('<path d="M 45 %d H 1075 V %d L 1105 %d L 1075 %d V %d H 45 Z" fill="url(#gradiente-hierarquia-cor-%d)"/>', y - 8, y - 21, y, y + 21, y + 8, r))
    for (j in seq_along(idx)) {
      i <- idx[j]; x <- z$xs[j]; raio <- z$raios[j]; faixa <- z$faixas[j]
      n <- quantidades[i]; mostrados <- min(n, 20L)
      partes <- c(partes, sprintf('<g data-estacao="%s" data-quantidade="%s" data-x="%.8f">', esc(ids[i]), n, valores[i]),
        sprintf('<text x="%.4f" y="%.1f" text-anchor="middle" font-family="sans-serif" font-size="15" fill="#103b5f">%s</text>', x, y - 37 - faixa * 22, esc(format(valores[i], trim = TRUE, digits = 5, decimal.mark = ","))),
        sprintf('<circle class="gradiente-estacao" cx="%.4f" cy="%.1f" r="%.2f" fill="%s" stroke="#103b5f" stroke-width="1.5"/>', x, y, raio, cores[i]))
      # Apenas os rótulos mudam de altura quando os pontos ficam próximos.
      texto_y <- if (raio >= 20) y + 5 else y + 43 + faixa * 82
      partes <- c(partes, sprintf('<text x="%.4f" y="%.1f" text-anchor="middle" font-family="sans-serif" font-size="15" font-weight="bold" fill="%s">%s</text>', x, texto_y,
        if (raio >= 20 && proporcao[i] > 0.5) "white" else "#103b5f", esc(ids[i])))
      if (mostrados > 0) for (k in seq_len(mostrados)) {
        colunas <- min(5L, mostrados)
        cx <- x + ((k - 1L) %% colunas - (colunas - 1) / 2) * 18
        cy <- y + 65 + faixa * 82 + floor((k - 1L) / colunas) * 18
        partes <- c(partes, sprintf('<path d="M %.4f %.1f L %.4f %.1f" stroke="#55aeb3" stroke-width="1"/><circle cx="%.4f" cy="%.1f" r="6" fill="#34b7ba"/>', x, y + raio, cx, cy, cx, cy))
      }
      rotulo <- if (n == 0) "1 medida direta" else sprintf("%s %s%s", n, if (pool) "itens/pool" else if (n == 1) "subamostra" else "subamostras", if (n > 20) " (20 desenhadas)" else "")
      label_y <- y + 85 + faixa * 82 + 18 * (max(1L, ceiling(mostrados / 5L)) - 1L)
      partes <- c(partes, sprintf('<text x="%.4f" y="%.1f" text-anchor="middle" font-family="sans-serif" font-size="13" fill="#103b5f">%s</text></g>', x, label_y, esc(rotulo)))
    }
  }
  paste0(paste(partes, collapse = ""), '</svg>')
}

# Dois gradientes: um par contínuo por UA; a ampliação pertence a um único ponto.
gradiente_dois_espaco_svg <- function(ids, v1, v2, quantidades, nome1, nome2, unidade1, unidade2, pool = FALSE) {
  stopifnot(length(ids) > 0L, length(ids) == length(v1), length(ids) == length(v2),
    length(ids) == length(quantidades), all(is.finite(v1)), all(is.finite(v2)),
    all(is.finite(quantidades) & quantidades >= 0))
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x)))
  fmt <- function(x) format(signif(x, 5), trim = TRUE, decimal.mark = ",")
  normalizar <- function(v) if (diff(range(v)) > 0) (v - min(v)) / diff(range(v)) else rep(0.5, length(v))
  # A mesma extensão em unidades SVG mantém os dois eixos iguais em qualquer tela.
  lado <- 460; origem_x <- 120; origem_y <- 590
  px <- origem_x + lado * normalizar(v1); py <- origem_y - lado * normalizar(v2)
  texto <- function(x, y, t, tamanho = 16, ancora = "start", extra = "")
    sprintf('<text x="%.4f" y="%.4f" text-anchor="%s" font-size="%s" %s>%s</text>', x, y, ancora, tamanho, extra, esc(t))
  eixo <- function(nome, un) paste0(gsub("_", " ", nome, fixed = TRUE), if (nzchar(un)) paste0(" (", un, ")") else "")
  partes <- c('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 720" role="img" aria-label="Dois gradientes: pares X1 e X2 por estação e uma UA ampliada" style="display:block;width:80%;height:auto;margin:0 auto" font-family="sans-serif" fill="#103b5f">',
    '<rect width="1120" height="720" fill="white"/>',
    '<defs><linearGradient id="gradiente-dois-cor-x"><stop stop-color="#b6e5df"/><stop offset="1" stop-color="#147d87"/></linearGradient><linearGradient id="gradiente-dois-cor-y" x1="0" y1="1" x2="0" y2="0"><stop stop-color="#d8d0ed"/><stop offset="1" stop-color="#695098"/></linearGradient><marker id="gradiente-dois-ampliacao" markerWidth="10" markerHeight="10" refX="8" refY="5" orient="auto"><path d="M 0 0 L 10 5 L 0 10 Z" fill="#d96b17"/></marker></defs>',
    texto(35, 30, "Hierarquia no espaço", 20, extra = 'font-weight="bold"'),
    texto(35, 58, "X1 e X2 são variáveis da mesma UA. Os pontos representam pares de valores, sem escala geográfica.", 16),
    '<rect x="120" y="130" width="460" height="460" rx="8" fill="#f4f9fb"/>')
  for (f in seq(0, 1, length.out = 5)) {
    x <- origem_x + lado * f; y <- origem_y - lado * f
    partes <- c(partes, sprintf('<path d="M %.4f 130 V 590 M 120 %.4f H 580" stroke="#dce8ed" stroke-width="1" fill="none"/>', x, y),
      texto(x, 622, fmt(min(v1) + diff(range(v1)) * f), 14, "middle"),
      texto(94, y + 5, fmt(min(v2) + diff(range(v2)) * f), 14, "end"))
  }
  partes <- c(partes,
    '<path class="gradiente-eixo-x" data-comprimento="460" d="M 120 583 H 558 V 574 L 580 590 L 558 606 V 597 H 120 Z" fill="url(#gradiente-dois-cor-x)"/>',
    '<path class="gradiente-eixo-y" data-comprimento="460" d="M 113 590 V 152 H 104 L 120 130 L 136 152 H 127 V 590 Z" fill="url(#gradiente-dois-cor-y)"/>',
    texto(350, 655, paste0("X1 · ", eixo(nome1, unidade1)), 17, "middle", 'font-weight="bold"'),
    texto(350, 678, "menor → maior", 14, "middle"),
    texto(26, 360, paste0("X2 · ", eixo(nome2, unidade2)), 17, "middle", 'font-weight="bold" transform="rotate(-90 26 360)"'))
  # Não deslocar pontos para acomodar códigos: as posições continuam proporcionais.
  for (i in seq_along(ids)) {
    partes <- c(partes, sprintf('<g class="gradiente-dois-ua" data-estacao="%s" data-x="%.8f" data-x2="%.8f" data-quantidade="%s"><title>%s</title><circle class="gradiente-estacao" cx="%.4f" cy="%.4f" r="9" fill="#398aa3" stroke="#103b5f" stroke-width="2"/>',
      esc(ids[i]), v1[i], v2[i], quantidades[i], esc(sprintf("%s: X1 = %s; X2 = %s", ids[i], fmt(v1[i]), fmt(v2[i]))), px[i], py[i]),
      if (length(ids) <= 24L) texto(px[i] + 13, py[i] - 13, ids[i], 13), '</g>')
  }
  # Uma única ligação, da UA escolhida à sua ampliação; não replica subamostras no plano.
  j <- which.max(normalizar(v1) + normalizar(v2))
  n <- quantidades[j]; mostrados <- min(n, 20L)
  partes <- c(partes,
    sprintf('<path class="gradiente-dois-ligacao" data-estacao="%s" d="M %.4f %.4f C 640 %.4f 640 245 765 245" fill="none" stroke="#d96b17" stroke-width="2.5" marker-end="url(#gradiente-dois-ampliacao)"/>', esc(ids[j]), px[j] + 10, py[j], py[j]),
    texto(865, 120, paste0("Uma UA ampliada · ", ids[j]), 20, "middle", 'font-weight="bold"'),
    '<circle class="gradiente-dois-ampliada" cx="865" cy="245" r="82" fill="#dcecf1" stroke="#d96b17" stroke-width="3"/>')
  if (mostrados > 0) for (k in seq_len(mostrados)) {
    cols <- min(5L, mostrados); rows <- ceiling(mostrados / cols)
    x <- 865 + ((k - 1L) %% cols - (cols - 1) / 2) * 25
    y <- 245 + (floor((k - 1L) / cols) - (rows - 1) / 2) * 25
    partes <- c(partes, sprintf('<circle class="gradiente-dois-subamostra" cx="%.4f" cy="%.4f" r="9" fill="white" stroke="#103b5f" stroke-width="1.5" stroke-dasharray="4 3"/>', x, y))
  } else partes <- c(partes, texto(865, 250, "1 medida direta", 16, "middle"))
  partes <- c(partes,
    texto(865, 350, sprintf("X1 · %s = %s %s", gsub("_", " ", nome1, fixed = TRUE), fmt(v1[j]), unidade1), 16, "middle", 'font-weight="bold"'),
    texto(865, 377, sprintf("X2 · %s = %s %s", gsub("_", " ", nome2, fixed = TRUE), fmt(v2[j]), unidade2), 16, "middle", 'font-weight="bold"'),
    texto(865, 410, if (n == 0) "Sem subamostras declaradas" else sprintf("%d %s%s", n, if (pool) "itens no pool" else "subamostras nesta UA", if (n > 20) " (20 desenhadas)" else ""), 16, "middle"),
    texto(700, 445, "As subamostras pertencem à mesma UA", 16),
    texto(700, 470, "e compartilham o mesmo par (X1, X2).", 16),
    texto(700, 495, "Não aumentam o número de UAs independentes.", 16),
    texto(700, 550, sprintf("%d estações = %d UAs no plano", length(ids), length(ids)), 18, extra = 'font-weight="bold"'),
    texto(700, 580, "Cubra combinações de valores dos dois eixos.", 16),
    texto(700, 605, "Confira a correlação entre X1 e X2.", 16),
    texto(35, 710, "Posições previstas, sem respostas simuladas. Escalas próprias por eixo; o desenho não comprova independência nem causalidade.", 14), '</svg>')
  paste(partes, collapse = "")
}

# Cada grupo mantém suas estações na mesma escala de X e em uma faixa própria.
gradiente_categoria_espaco_svg <- function(ids, valores, quantidades, grupos, eixo, unidade, pool = FALSE) {
  stopifnot(length(ids) > 0L, length(ids) == length(grupos), length(ids) == length(valores),
    length(ids) == length(quantidades), !anyNA(grupos))
  nomes <- unique(as.character(grupos))
  dominio <- range(valores)
  cores <- c("#147d87", "#d96b17", "#7656a5", "#347a4a")
  painéis <- character(); topo <- 0
  for (g in seq_along(nomes)) {
    idx <- which(grupos == nomes[g])
    cor <- cores[(g - 1L) %% length(cores) + 1L]
    svg <- gradiente_hierarquia_espaco_svg(ids[idx], valores[idx], quantidades[idx], eixo, unidade,
      pool, dominio = dominio, por_linha = length(idx))
    # Reutilizar a geometria anterior conserva posições, rótulos e quantidades.
    altura <- as.numeric(sub('.*viewBox="0 0 1120 ([0-9]+)".*', '\\1', svg))
    svg <- sub('<svg ', sprintf('<svg x="0" y="%d" width="1120" height="%d" ', topo + 34, altura), svg, fixed = TRUE)
    svg <- gsub('gradiente-hierarquia-cor-', paste0('gradiente-categoria-', g, '-'), svg, fixed = TRUE)
    svg <- gsub('(<circle class="gradiente-estacao"[^>]*fill=")[^"]+', paste0('\\1', cor), svg)
    svg <- gsub('#34b7ba', cor, svg, fixed = TRUE)
    svg <- gsub('#55aeb3', cor, svg, fixed = TRUE)
    svg <- gsub('#83d4ce', if (g %% 2L) '#83d4ce' else '#f4c394', svg, fixed = TRUE)
    svg <- gsub('#103b5f', if (g %% 2L) '#103b5f' else '#8c4212', svg, fixed = TRUE)
    nome <- as.character(htmltools::htmlEscape(nomes[g]))
    painéis <- c(painéis, sprintf('<g class="gradiente-grupo" data-grupo="%s"><text x="35" y="%d" font-family="sans-serif" font-size="20" font-weight="bold" fill="%s">%s · %d UAs</text>%s</g>',
      nome, topo + 25, cor, nome, length(idx), svg))
    topo <- topo + altura + 60
  }
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 %d" role="img" aria-label="Hierarquia no espaço: estações por grupo, na mesma escala do gradiente" style="display:block;width:81%%;height:auto;margin:0 auto">', topo - 15),
    paste(painéis, collapse = ""), '</svg>')
}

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

# Infográfico dos pares contínuos previstos, um ponto por UA.
desenhar_plano_dois_eixos <- function(v1, v2, nome1, nome2, unidade1, unidade2) {
  d <- data.frame(x = v1, y = v2)
  ggplot2::ggplot(d, ggplot2::aes(x, y)) +
    ggplot2::geom_point(shape = 21, size = 5, stroke = 0.8, fill = "#2E7D8F", colour = "white") +
    ggplot2::scale_x_continuous(breaks = sort(unique(v1)), expand = ggplot2::expansion(mult = 0.08)) +
    ggplot2::scale_y_continuous(breaks = sort(unique(v2)), expand = ggplot2::expansion(mult = 0.12)) +
    ggplot2::labs(title = "Delineamento observacional: dois gradientes",
      subtitle = sprintf("%d UAs no plano; %d valores de %s e %d de %s; uma linha por UA",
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
  if (impacto) paragrafo(sprintf("Total previsto: %d sítios e %d linhas de coleta (sítio × campanha × subamostra). Essas contagens não demonstram independência nem representam um cálculo de tamanho amostral.", sum(resumo$UAs_iniciais), sum(resumo$Linhas))) else if (longitudinal) paragrafo(sprintf("Total previsto: %d UAs iniciais e %d linhas de coleta (UA × momento).", sum(resumo$UAs_iniciais), sum(resumo$Linhas))) else paragrafo(sprintf("Total previsto: %d UAs e %d %s (%s). Essas quantidades descrevem o plano informado; não representam cálculo de tamanho amostral nem sorteio realizado.", sum(resumo$UAs), sum(resumo[["Itens previstos"]]), if (obs_modo_resumo(resumo) == "subamostras") "subamostras medidas separadamente" else "itens ou unidades físicas", item))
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
  desenho_layout <- attr(esquema, "transversal_layout")
  desenho_tamanho <- if (is.null(desenho_layout)) c(10, 6.1) else
    c(desenho_layout$largura, desenho_layout$altura) / 96
  ggplot2::ggsave(imagem, esquema, width = desenho_tamanho[1], height = desenho_tamanho[2], dpi = 180, bg = "white")
  escala <- min(9.7 / desenho_tamanho[1], 5.917 / desenho_tamanho[2])
  doc <- officer::body_add_img(doc, imagem, width = desenho_tamanho[1] * escala,
    height = desenho_tamanho[2] * escala, style = "centered")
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

obs_planejamento_colunas_ui <- function(esquerda, direita, classe = NULL) {
  shiny::div(class = paste(c("obs-planejamento-grade", classe), collapse = " "), esquerda, direita)
}

obs_area_ampla_ui <- function(...) {
  bslib::card_body(fillable = FALSE,
    shiny::div(`data-planejamento-layout` = "amplo", ...))
}

obs_tabela_opcoes <- function() list(
  scrollX = FALSE, pageLength = 10, lengthMenu = c(1, 3, 5, 10, 20),
  language = list(search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
    zeroRecords = "Nenhuma ocorrência encontrada", emptyTable = "Nenhum dado disponível",
    infoEmpty = "0 linhas", info = "Mostrando _START_ a _END_ de _TOTAL_ linhas",
    infoFiltered = "(consulta sobre _MAX_ linhas)",
    paginate = list(first = "Primeira", previous = "Anterior", "next" = "Próxima", last = "Última")))

# As duas partes usam o mesmo texto dos exportadores, sem copiar campos.
obs_metodologia_dupla_ui <- function(ns) {
  bslib::card_body(fillable = FALSE,
    shiny::p("Texto gerado das decisões do plano. Revise antes de usar na metodologia."),
    obs_planejamento_colunas_ui(
      obs_bloco_ui("Texto metodológico", shiny::div(class = "obs-texto-metodo",
        shiny::uiOutput(ns("texto_metodologia_parte1")))),
      obs_bloco_ui("Continuação da metodologia", shiny::div(class = "obs-texto-metodo",
        shiny::uiOutput(ns("texto_metodologia_parte2"))))))
}

obs_passo_titulo_ui <- function(numero, titulo) {
  shiny::tagList(shiny::span(class = "obs-numero-passo", numero), shiny::span(titulo))
}

# Definições e Metodologia conservam seus cartões e IDs. O componente global
# mede os painéis externos e declara limites sem recriar ou descartar inputs.
obs_transversal_painel_ui <- function(titulo, ..., classe = NULL) {
  shiny::tags$section(class = paste("obs-def-painel obs-painel-coluna", classe),
    shiny::h4(class = "obs-coluna-titulo", titulo),
    shiny::div(class = "obs-def-corpo", ...),
    shiny::tags$a(class = "obs-def-continuar", hidden = NA, href = "#", "Continuar nos campos complementares"))
}

obs_transversal_definicoes_ui <- function(guia, esquerda, direita, classe = NULL) {
  bslib::card_body(fillable = FALSE,
    shiny::div(class = "obs-def-zona",
      shiny::p(class = "obs-def-guia", guia),
      shiny::div(class = paste("obs-def-grade", classe), esquerda, direita),
      shiny::div(class = "obs-def-complementos")))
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

# Consulta estática: não recebe inputs nem modifica o plano do aluno.
obs_transversal_exemplos_ui <- function() {
  exemplos <- exemplos_transversal()[c("peixes", "ostras", "sitios", "ocasioes")]
  comparacoes <- c(
    "Compara comprimento e massa entre espécies no mesmo período.",
    "Compara glicogênio entre origens e classes de tamanho de ostras.",
    "Compara turbidez entre sítios de manguezal conservado e degradado.",
    "Compara a massa entre espécies na seca e na chuva, com novos peixes em cada ocasião.")
  analises <- c(
    "ANOVA de um fator ou Kruskal-Wallis, conforme os dados.",
    "ANOVA fatorial, com a interação; ANCOVA se houver uma medida que acompanhe a resposta.",
    "ANOVA com subamostras, com o sítio como unidade; com um só valor por sítio, teste t ou ANOVA de um fator.",
    "ANOVA fatorial de grupo × ocasião; ANCOVA se houver uma medida que acompanhe a resposta.")
  shiny::tags$ul(class = "obs-exemplos-orientacao",
    lapply(seq_along(exemplos), function(i) {
      e <- exemplos[[i]]
      shiny::tags$li(`data-variante` = e$variante,
        shiny::strong(sprintf("Exemplo %d — %s: ", i, e$titulo)), comparacoes[i],
        shiny::strong("Estrutura: "), paste0(variantes_transversal()[[e$variante]]$rotulo, "."),
        shiny::strong("Unidade amostral: "), paste0(e$campos$unidade_item, "."),
        shiny::strong("Análises possíveis: "), analises[i])
    }))
}

# Referências visuais do autor: trocar a figura não preenche o planejamento.
obs_transversal_um_fator_figuras_ui <- function(ns) {
  figura <- function(arquivo, alt, largura, altura, altura_esquema) {
    shiny::div(class = "obs-um-fator-figura",
      shiny::tags$svg(xmlns = "http://www.w3.org/2000/svg",
        # 78% × 1,35 = 105,3%: usa a coluna inteira e retira só as margens
        # brancas laterais para ampliar 35% sem ultrapassar o painel.
        viewBox = sprintf("%g 0 %g %d", (largura - largura / 1.053) / 2,
          largura / 1.053, altura_esquema),
        role = "img", `aria-label` = alt,
        shiny::tags$image(href = paste0(arquivo, ".webp"),
          x = 0, y = 0, width = largura, height = altura)))
  }
  shiny::div(class = "obs-um-fator-figuras", `data-obs-navegacao-local` = "true",
    bslib::navset_tab(id = ns("tipo_um_fator_figura"),
      bslib::nav_panel("Esquema genérico", value = "generico",
        figura("transversal-um-fator-generico",
          "Três grupos com oito UAs cada. Detalhes de uma UA e suas três subamostras opcionais. Legendas e contagens na coluna direita.",
          2048, 1472, 1010)),
      bslib::nav_panel("Peixes e pools", value = "peixes",
        figura("transversal-um-fator-peixes",
          "Três espécies com oito UAs cada: um peixe por UA, pools de dois peixes e pools de três peixes. Explicações na coluna direita.",
          2048, 1472, 1000)),
      bslib::nav_panel("Mesas de ostras", value = "ostras",
        figura("transversal-um-fator-ostras-quatro-seis",
          "Densidades de cultivo baixa, média e alta, com quatro mesas por densidade e seis ostras como subamostras de cada mesa. Legendas na coluna direita.",
          1479, 1064, 737))))
}

# Legendas e contagens acompanham a referência selecionada, sem alterar o plano.
obs_transversal_um_fator_leitura_ui <- function(ns) {
  shiny::div(class = "obs-um-fator-leitura",
    obs_bloco_ui("2. Como ler este delineamento",
      shiny::tags$ul(
        shiny::tags$li(shiny::strong("Um fator: "), "as categorias identificam grupos preexistentes, observados em uma ocasião ou janela de coleta."),
        shiny::tags$li(shiny::strong("Bolinhas cheias: "), "representam as unidades amostrais (UAs)."),
        shiny::tags$li(shiny::strong("Bolinhas pontilhadas: "), "representam subamostras vinculadas à mesma UA; não aumentam o número de UAs independentes.")),
      shiny::conditionalPanel(sprintf("input['%s'] == 'generico'", ns("tipo_um_fator_figura")),
        shiny::h6("O que pode representar uma UA?"),
        shiny::tags$ul(
          shiny::tags$li(shiny::strong("Indivíduo: "), "por exemplo, um peixe selecionado independentemente."),
          shiny::tags$li(shiny::strong("Amostra composta (pool): "), "material de vários indivíduos distintos, reunido em uma amostra."),
          shiny::tags$li(shiny::strong("Estrutura de cultivo: "), "por exemplo, uma mesa, lanterna ou tanque, conforme a pergunta e a seleção das unidades.")),
        shiny::p(class = "obs-um-fator-contagem", shiny::strong("Na figura: "), "3 grupos × 8 UAs = 24 UAs. As três subamostras por UA são opcionais.")),
      shiny::conditionalPanel(sprintf("input['%s'] == 'peixes'", ns("tipo_um_fator_figura")),
        shiny::h6("Indivíduos e pools de peixes"),
        shiny::tags$ul(
          shiny::tags$li(shiny::strong("Espécie A: "), "8 UAs com 1 peixe cada = 8 peixes."),
          shiny::tags$li(shiny::strong("Espécie B: "), "8 pools com 2 peixes distintos cada = 16 peixes."),
          shiny::tags$li(shiny::strong("Espécie C: "), "8 pools com 3 peixes distintos cada = 24 peixes.")),
        shiny::p(class = "obs-um-fator-contagem", shiny::strong("Total ilustrado: "), "48 peixes organizados em 24 UAs."),
        shiny::p("O número de indivíduos por pool não aumenta o n de UAs. Alíquotas do material misturado são repetições técnicas, sem criar novos indivíduos ou UAs."),
        shiny::p("Pools com números diferentes de indivíduos podem apresentar variabilidades diferentes. Planeje sua composição e considere essa diferença na comparação entre grupos.")),
      shiny::conditionalPanel(sprintf("input['%s'] == 'ostras'", ns("tipo_um_fator_figura")),
        shiny::h6("Mesas de cultivo de ostras"),
        shiny::tags$ul(
          shiny::tags$li(shiny::strong("Fator: "), "densidade de cultivo, com categorias preexistentes: baixa, média e alta."),
          shiny::tags$li(shiny::strong("UA: "), "uma mesa de cultivo; quatro mesas por densidade."),
          shiny::tags$li(shiny::strong("Subamostras: "), "seis ostras medidas em cada mesa.")),
        shiny::p(class = "obs-um-fator-contagem", shiny::strong("Na figura: "), "3 densidades × 4 mesas = 12 UAs; 6 ostras por mesa = 72 ostras medidas, vinculadas às 12 mesas."),
        shiny::p("As ostras medidas não aumentam o número de UAs. A comparação deve respeitar o vínculo de cada ostra à sua mesa.")),
      shiny::p(class = "obs-nota", "Números ilustrativos, sem recomendação de tamanho amostral. Verifique a independência pela origem e seleção das unidades; a análise depende da resposta e dos pressupostos.")),
    shiny::uiOutput(ns("diferenca_um_fator_sitios")))
}


# Texto orientativo do fatorial cruzado; não aplica exemplos ao cadastro.

# Referências 1:1 do autor, integrais e sem aplicar valores de exemplo.
obs_transversal_dois_fatores_figuras_ui <- function(ns) {
  figura <- function(arquivo, alt) shiny::tags$figure(class = "obs-dois-fatores-figura",
    shiny::tags$img(src = arquivo, alt = alt, width = 1254, height = 1254))
  shiny::div(class = "obs-dois-fatores-figuras", "data-obs-navegacao-local" = "true",
    bslib::navset_tab(id = ns("tipo_dois_fatores_figura"),
      bslib::nav_panel("Esquema genérico", value = "generico",
        figura("transversal-dois-fatores-generico.webp",
          "Dois fatores cruzados com dois níveis cada e quatro UAs por combinação, totalizando 16 UAs. Ampliação de uma UA com três subamostras previstas.")),
      bslib::nav_panel("Exemplo aplicado", value = "aplicado",
        figura("transversal-dois-fatores-aplicado.webp",
          "Espécie × sexo: quatro peixes por combinação, total de 16 UAs, três determinações analíticas resumidas em uma média por peixe.")),
      bslib::nav_panel("Sedimentos em estuários", value = "sedimentos",
        figura("transversal-dois-fatores-sedimentos.webp",
          "Estuário × ambiente: três estuários, dois sítios por estuário, dois ambientes nos mesmos sítios e três parcelas por ambiente. Uma amostra composta de três porções de sedimento por parcela; 36 parcelas no esquema de Bissoli e Bernardino (2018)."))))
}

obs_transversal_dois_fatores_leitura_ui <- function() {
  item <- function(titulo, texto) shiny::tags$li(shiny::strong(paste0(titulo, ": ")), texto)
  bloco <- function(titulo, ...) shiny::tags$section(shiny::h6(titulo), ...)
  shiny::div(class = "obs-dois-fatores-leitura",
    bloco("O que caracteriza este delineamento",
      shiny::p("Dois fatores de classificação são considerados simultaneamente. Cada nível do primeiro fator aparece com ",
        shiny::strong("todos os níveis do segundo"), ", formando as combinações comparadas."),
      shiny::p("As unidades amostrais são observadas ", shiny::strong("uma vez"),
        ", em uma mesma campanha ou janela de coleta. Os grupos são preexistentes, sem atribuição de tratamentos pelo pesquisador.")),
    bloco("Pergunta principal",
      shiny::p("“A resposta difere entre os níveis de cada fator? A diferença associada a um fator muda conforme o nível do outro?”")),
    bloco("Como funciona",
      shiny::tags$ul(
        item("Fator 1", "primeira característica de comparação, como espécie."),
        item("Fator 2", "segunda característica de comparação, como sexo."),
        item("Combinação", "encontro de um nível de cada fator, como espécie A × fêmea."),
        item("Unidade amostral (UA)", "unidade observada que pertence a uma combinação."),
        item("Replicação", "presença de várias UAs em cada combinação, considerando sua independência."),
        item("Subamostras", "observações ou porções obtidas dentro da mesma UA; não aumentam o número de UAs independentes."))),
    shiny::p(class = "obs-dois-fatores-destaque", shiny::strong("Dois fatores com dois níveis cada formam quatro combinações.")),
    bloco("Como planejar",
      shiny::tags$ul(
        shiny::tags$li("Defina os dois fatores e os níveis de cada um."),
        shiny::tags$li("Verifique se ", shiny::strong("todas as combinações"), " existem e podem ser amostradas."),
        shiny::tags$li("Planeje várias UAs por combinação, preferencialmente em quantidades semelhantes."),
        shiny::tags$li("Defina a UA e registre sua origem, incluindo lance, lote ou outro agrupamento relevante."),
        shiny::tags$li("Distribua a coleta das combinações na mesma janela temporal, evitando associar uma delas exclusivamente a uma data ou condição de coleta."),
        shiny::tags$li("Registre as subamostras e repetições de laboratório separadamente das UAs."))),
    bloco("Exemplo aplicado · espécie × sexo",
      shiny::p("Comparar o ", shiny::strong("teor de proteína no músculo"), " de duas espécies de peixes, incluindo machos e fêmeas de ambas."),
      shiny::tags$ul(
        item("Quatro combinações", "A × macho; A × fêmea; B × macho; B × fêmea."),
        item("UA", "um peixe."),
        item("Quantidade ilustrada", "quatro peixes por combinação, totalizando 16 UAs."),
        item("Laboratório", "três alíquotas do músculo de cada peixe são analisadas, com uma determinação por alíquota (triplicata analítica), e resumidas em uma média por peixe."))),
    shiny::p(class = "obs-dois-fatores-destaque", shiny::strong("16 peixes com três determinações por peixe continuam sendo 16 UAs; as determinações não são réplicas independentes.")),
    bloco("Cuidados de interpretação",
      shiny::tags$ul(
        item("Interação", "a diferença entre machos e fêmeas pode variar entre as espécies. Examine essa possibilidade antes de interpretar diferenças médias gerais."),
        item("Independência", "peixes do mesmo lance podem compartilhar condições. Registre essa origem e considere o agrupamento na análise."),
        item("Amostra composta", "reunir fisicamente material de vários indivíduos forma um pool. Medir os indivíduos separadamente e calcular uma média é outro procedimento. Identifique qual foi utilizado."),
        item("Alcance temporal", "uma campanha representa o recorte amostrado; não descreve, por si só, a variação ao longo do ano."),
        item("Estudo observacional", "diferenças entre grupos indicam associações e não demonstram, isoladamente, relações de causa e efeito."))))
}


# Referências visuais: subabas locais, sem preencher ou alterar o plano.
obs_transversal_sitios_figuras_ui <- function(ns) {
  figura <- function(arquivo, alt) shiny::tags$figure(class = "obs-sitios-tipo-figura",
    shiny::tags$img(src = arquivo, alt = alt, width = 1254, height = 1254))
  shiny::div(class = "obs-sitios-tipo-figuras", "data-obs-navegacao-local" = "true",
    bslib::navset_tab(id = ns("tipo_sitios_figura"),
      bslib::nav_panel("Esquema genérico", value = "generico",
        figura("transversal-sitios-generico.webp",
          "Duas categorias, três sítios por categoria e três UAs por sítio. Círculos cheios são UAs; círculos tracejados são subamostras opcionais.")),
      bslib::nav_panel("Fauna associada a algas", value = "laminaria",
        figura("transversal-sitios-laminaria.webp",
          "Teagle e colaboradores (2018): quatro regiões, três sítios por região e seis estruturas de fixação de Laminaria hyperborea por sítio, totalizando 72 amostras.")),
      bslib::nav_panel("Comunidades do entremarés", value = "entremare",
        figura("transversal-sitios-entremare.webp",
          "Pister (2009): quatro costões naturais e quatro enrocamentos artificiais, com transectos dentro dos sítios e quadrados dentro dos transectos."))))
}

# Orientação de planejamento: os sítios contêm UAs nestes exemplos.

# Cadastro compacto: "S1:3, S2:2" distribui cinco UAs em dois sítios.
# Listas antigas ("S1, S2, ...") continuam sendo uma entrada por UA.
obs_transversal_expandir_sitios <- function(texto, n, categoria = "") {
  texto <- trimws(if (is.null(texto)) "" else texto)
  if (!nzchar(texto)) return(rep("", n))
  partes <- trimws(strsplit(texto, ",", fixed = TRUE)[[1]])
  mensagem <- paste0(categoria, ": informe sítio:quantidade (ex.: S1:3, S2:2), somando ", n,
    " UAs, ou um código de sítio por UA. Deixe vazio se ainda não definiu os sítios.")
  shiny::validate(shiny::need(length(partes) > 0L && all(nzchar(partes)) &&
    !grepl(",[[:space:]]*$", texto), mensagem))
  campos <- strsplit(partes, ":", fixed = TRUE)
  nomes <- vapply(campos, function(x) trimws(x[1]), character(1))
  quantidades <- vapply(campos, function(x) if (length(x) == 1L) 1 else
    suppressWarnings(as.numeric(trimws(x[2]))), numeric(1))
  shiny::validate(shiny::need(all(lengths(campos) %in% 1:2) && all(nzchar(nomes)) &&
    !any(grepl(":[[:space:]]*$", partes)) && all(is.finite(quantidades)) &&
    all(quantidades >= 1 & quantidades == floor(quantidades) & quantidades <= n) &&
    sum(quantidades) == n, mensagem))
  rep(nomes, times = as.integer(quantidades))
}

obs_transversal_sitios_modelo <- function() c(
  "Estrutura da análise" = paste(
    "A categoria é o fator de comparação; os sítios estão aninhados nela e contêm as UAs.",
    "Observações do mesmo sítio compartilham condições. Várias UAs detalham a variação interna,",
    "mas não substituem sítios independentes por categoria."),
  "Modelo misto: quando faz sentido" = paste(
    "Para uma resposta contínua, pode-se considerar categoria como efeito fixo e",
    "um intercepto aleatório para cada sítio dentro da categoria, com variação residual entre UAs.",
    "Isso requer replicação suficiente entre sítios e dentro deles, além de resíduos compatíveis com o modelo."),
  "Exemplo de especificação" = paste(
    "Com uma resposta por UA: resposta ~ categoria + (1 | categoria:sitio).",
    "categoria representa a coluna do fator escolhido; categoria:sitio identifica cada sítio dentro de sua categoria,",
    "inclusive quando o código S1 se repete em categorias diferentes.",
    "A expressão orienta o planejamento; não executa nem seleciona automaticamente uma análise."),
  "Adequação à resposta" = paste(
    "Contagens e proporções podem exigir modelos generalizados e seus respectivos denominadores ou esforços.",
    "Composição de comunidades exige abordagem multivariada que respeite os níveis da amostragem;",
    "as espécies são componentes da resposta, não réplicas independentes."),
  "Limites e alternativas" = paste(
    "Com uma única UA por sítio, não se separam os componentes de variação entre sítios e entre UAs desse sítio.",
    "Uma síntese adequada por sítio pode ser uma alternativa, conforme a pergunta, o esforço e a resposta;",
    "não basta reunir todas as UAs em uma ANOVA simples.",
    "Com um sítio por categoria, categoria e lugar ficam confundidos. Examine também dependência espacial,",
    "heterogeneidade, quantidade de sítios e alcance da inferência."),
  "Subamostras e pools" = paste(
    "Se as subamostras forem medidas separadamente, defina um resumo por UA ou um nível adicional",
    "no modelo, preservando os valores e os vínculos. Mistura física forma um pool;",
    "seus itens não têm respostas individuais recuperáveis. Repetições de bancada não criam UAs.")
)

obs_transversal_sitios_leitura_ui <- function() {
  item <- function(titulo, texto) shiny::tags$li(shiny::strong(paste0(titulo, ": ")), texto)
  bloco <- function(titulo, ...) shiny::tags$section(shiny::h6(titulo), ...)
  shiny::div(class = "obs-sitios-tipo-leitura",
    bloco("O que caracteriza este delineamento",
      shiny::p("Comparamos categorias preexistentes, com ",
        shiny::strong("vários sítios próprios de cada categoria"),
        ". Dentro dos sítios, coletamos as unidades amostrais (UAs) em um mesmo recorte temporal.")),
    bloco("O que muda em relação aos outros transversais",
      shiny::tags$ul(
        item("Hierarquia espacial", "categoria → sítio → UA, com subamostras quando previstas."),
        item("Sítios aninhados", "cada sítio pertence a uma única categoria. Sítios chamados “1” em categorias diferentes são lugares distintos."),
        item("Condições compartilhadas", "observações do mesmo sítio compartilham condições locais; considere esse agrupamento na análise."),
        item("Não é um fatorial cruzado", "o mesmo sítio não aparece em todas as categorias."))),
    bloco("Como planejar bem",
      shiny::tags$ul(
        item("Categoria de comparação", "defina o fator, como tipo de habitat ou região."),
        item("Vários sítios por categoria", "distribua-os no espaço e estabeleça critérios de seleção coerentes com a pergunta."),
        item("UA dentro do sítio", "defina a observação coletada ou medida, como um transecto ou uma estrutura de fixação de alga."),
        item("Esforço e datas", "padronize a coleta e amostre as categorias em uma janela temporal comparável; registre as datas."))),
    bloco("Cuidados principais",
      shiny::tags$ul(
        item("Mais UAs ou subamostras não substituem mais sítios", "elas detalham a variação interna de cada sítio."),
        item("Um único sítio por categoria", "confunde categoria e lugar; a diferença pode ser particular daqueles sítios."),
        item("Proximidade e dependência", "considere a escala do ambiente e a mobilidade dos organismos ao distribuir sítios e UAs."),
        item("Categoria e época", "evite amostrar uma categoria na seca e outra na estação chuvosa."),
        item("Associação", "as categorias já existiam; diferenças observadas, por si só, não demonstram causa."))),
    bloco("Como ler os exemplos",
      shiny::p("No genérico, as ", shiny::strong("bolinhas cheias são UAs dentro dos sítios"),
        ". Nos aplicados, estruturas de fixação de algas e transectos ilustram essa organização."),
      shiny::p(shiny::strong("Nestes exemplos, o sítio contém UAs"),
        " e oferece replicação espacial entre categorias. Pode ser a UA em outro planejamento, conforme a pergunta.")),
    bloco("UA, subamostra e amostra composta",
      shiny::tags$ul(
        item("Subamostras medidas separadamente", "detalham a UA; calcular sua média não constitui mistura física."),
        item("Amostra composta (pool)", "reúne fisicamente material de vários itens em uma amostra."),
        item("Amostras de comunidade", "os organismos identificados são componentes da resposta; não são automaticamente subamostras."))))
}

obs_transversal_tipo_ui <- function(ns) {
  shiny::tagList(
    shiny::div(class = "obs-inicio-grade",
      obs_bloco_ui("1. Escolha o delineamento",
        shiny::selectInput(ns("tipo_transversal"), "Estrutura da comparação",
          choices = stats::setNames(names(variantes_transversal()),
            vapply(variantes_transversal(), function(v) v$rotulo, character(1))),
          selected = "um_fator", selectize = FALSE, width = "100%"),
        shiny::div(class = "obs-tipo-apresentacao",
          shiny::div(class = "obs-transversal-intro",
            shiny::conditionalPanel(sprintf("input['%s'] == 'um_fator'", ns("tipo_transversal")),
              obs_transversal_um_fator_figuras_ui(ns)),
            shiny::conditionalPanel(sprintf("input['%s'] == 'dois_fatores'", ns("tipo_transversal")),
              obs_transversal_dois_fatores_figuras_ui(ns)),
            shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
              obs_transversal_sitios_figuras_ui(ns)),
            shiny::conditionalPanel(sprintf("!['um_fator','dois_fatores','sitios_categorias'].includes(input['%s'])", ns("tipo_transversal")),
              shiny::uiOutput(ns("variante_esquema"))),
            shiny::uiOutput(ns("transversal_compara"))))),
      shiny::div(
        shiny::div(class = "obs-tipo-orientacao",
          shiny::h6("Qual comparação você quer fazer?"),
          shiny::p("Escolha a estrutura, preencha seu plano e confira a coleta antes de ir a campo.")),
        shiny::conditionalPanel(sprintf("input['%s'] == 'um_fator'", ns("tipo_transversal")),
          obs_transversal_um_fator_leitura_ui(ns)),
        shiny::conditionalPanel(condition = sprintf("input['%s'] == 'dois_fatores'", ns("tipo_transversal")),
          obs_transversal_dois_fatores_leitura_ui()),
        shiny::uiOutput(ns("tipo_explicacao")))))
}

# Esquemas ilustrativos do CI: não alteram o cadastro ou as contagens do plano.
obs_ci_hierarquia_ui <- function(tempo = FALSE) {
  if (tempo) return(shiny::tags$img(
    src = "impacto-ci-hierarquia-tempo.webp",
    alt = "Controle–Impacto: hierarquia no tempo e erros comuns",
    style = "display:block;width:88%;height:auto;object-fit:contain;margin-inline:auto;"))
  shiny::tags$svg(
    xmlns = "http://www.w3.org/2000/svg",
    viewBox = if (tempo) "1850 250 1270 1020" else "80 250 1720 1320",
    role = "img", `aria-label` = if (tempo) "A hierarquia no tempo do Controle–Impacto" else "A hierarquia no espaço do Controle–Impacto",
    style = if (tempo) "display:block;width:100%;height:auto;max-height:48vh;" else "display:block;width:100%;height:auto;max-height:65vh;",
    shiny::tags$image(href = "impacto-ci-referencia.webp", x = 0, y = 0, width = 3200, height = 3490))
}

# Figuras originais fornecidas pelo autor; preservadas integralmente.
obs_ba_hierarquia_ui <- function(tempo = FALSE) {
  shiny::tags$img(
    src = if (tempo) "impacto-ba-hierarquia-tempo-qualidade.webp" else "impacto-ba-hierarquia-espaco-qualidade.webp",
    alt = if (tempo) "BA: mesmos sítios antes e depois, com tabela ilustrativa de médias por campanha" else "BA: local impactado, sítios e subamostras",
    style = if (tempo) "display:block;width:81%;height:auto;object-fit:contain;margin-inline:auto;" else "display:block;width:90%;height:auto;object-fit:contain;margin-inline:auto;")
}

# Referências BACI do autor: apresentação apenas, sem alterar o plano.
obs_baci_hierarquia_ui <- function(tempo = FALSE, assimetrico = FALSE) {
  arquivo <- if (assimetrico) "impacto-baci-assimetrico-hierarquia-" else "impacto-baci-hierarquia-"
  # Retira somente a margem branca inferior da referência temporal simétrica.
  if (tempo && !assimetrico) return(shiny::tags$svg(
    class = "obs-baci-figura-tempo obs-baci-tempo-simetrico",
    xmlns = "http://www.w3.org/2000/svg", viewBox = "0 0 1199 1065",
    role = "img", `aria-label` = "BACI simétrico: hierarquia no tempo, antes e depois do evento",
    style = "overflow:hidden;",
    shiny::tags$image(href = "impacto-baci-hierarquia-tempo.webp", x = 0, y = 0, width = 1199, height = 1312)))
  shiny::tags$img(
    class = if (tempo) "obs-baci-figura-tempo" else "obs-baci-figura-espaco",
    src = paste0(arquivo, if (tempo) "tempo.webp" else "espaco.webp"),
    alt = if (tempo) "BACI: sítios de impacto e controle acompanhados antes e depois do evento" else "BACI: hierarquia espacial de local, sítios e subamostras de impacto e controle")
}

obs_impacto_tipo_ui <- function(ns) {
  v <- variantes_impacto()
  obs_planejamento_colunas_ui(
    shiny::div(class = "obs-coluna-bloco",
      shiny::tags$style(shiny::HTML('.obs-estudio-impacto .tab-pane:has(select[id$="-tipo_impacto"] option:is([value="ci"],[value="ba"],[value="baci"],[value="baci_assimetrico"]):checked) .obs-layout-aviso { display: none !important; }')),
      obs_bloco_ui("Avaliação de impacto",
        shiny::p("Estudos de impacto avaliam mudanças associadas a um evento ou intervenção. A força da interpretação depende da existência de observações anteriores, áreas de referência e replicação nas escalas adequadas."),
        shiny::selectInput(ns("tipo_impacto"), "Estrutura do estudo", stats::setNames(names(v), vapply(v, `[[`, character(1), "rotulo")), selected = "baci", selectize = FALSE),
        shiny::conditionalPanel(sprintf("input['%s'] == 'ci'", ns("tipo_impacto")),
          obs_ci_hierarquia_ui()),
        shiny::conditionalPanel(sprintf("input['%s'] == 'ba'", ns("tipo_impacto")),
          obs_ba_hierarquia_ui()),
        shiny::conditionalPanel(sprintf("input['%s'] == 'baci'", ns("tipo_impacto")),
          obs_baci_hierarquia_ui()),
        shiny::conditionalPanel(sprintf("input['%s'] == 'baci_assimetrico'", ns("tipo_impacto")),
          obs_baci_hierarquia_ui(assimetrico = TRUE)),
        NULL)),
    shiny::div(class = "obs-coluna-bloco",
      shiny::conditionalPanel(sprintf("input['%s'] == 'ci'", ns("tipo_impacto")),
        shiny::div(class = "obs-ci-apresentacao",
          obs_ci_hierarquia_ui(tempo = TRUE))),
      shiny::conditionalPanel(sprintf("input['%s'] == 'ba'", ns("tipo_impacto")),
        shiny::div(class = "obs-ba-apresentacao",
          obs_ba_hierarquia_ui(tempo = TRUE),
          shiny::p(class = "obs-ba-nota-figura", "Figura ilustrativa: quatro sítios e seis campanhas. Médias e valores exemplificam a organização; a coleta preserva as subamostras. Na opção de embarcações, a hierarquia é embarcação → viagem → peixe."),
          shiny::div(class = "obs-ba-erros",
            shiny::h5("Erros comuns no BA"),
            shiny::tags$ol(class = "small obs-ba-orientacoes",
              shiny::tags$li(shiny::strong("Subamostras como réplicas: "), "pseudorreplicação. Sítios e campanhas representam escalas distintas; subamostras não replicam o impacto."),
              shiny::tags$li(shiny::strong("Só uma campanha antes e uma depois: "), "a mudança natural entre duas datas pode se confundir com o impacto."),
              shiny::tags$li(shiny::strong("Concluir causa: "), "sem controle, o BA mostra mudança, mas não isola sua causa. Controles contemporâneos em um BACI fortalecem a interpretação."))))),
      shiny::conditionalPanel(sprintf("['baci','baci_assimetrico'].includes(input['%s'])", ns("tipo_impacto")),
        shiny::div(class = "obs-baci-apresentacao",
          shiny::conditionalPanel(sprintf("input['%s'] == 'baci'", ns("tipo_impacto")),
            obs_baci_hierarquia_ui(tempo = TRUE)),
          shiny::conditionalPanel(sprintf("input['%s'] == 'baci_assimetrico'", ns("tipo_impacto")),
            obs_baci_hierarquia_ui(tempo = TRUE, assimetrico = TRUE),
            shiny::p(class = "obs-baci-nota-figura", "Figura ilustrativa: um impacto, dois controles, nove sítios e seis campanhas. Preserve subamostras e controles identificados. Δ = Controle − Impacto, com sinal inverso ao contraste usual. Considere a variação entre controles; um modelo misto genérico não reproduz automaticamente o desenho de Underwood.")),
          shiny::conditionalPanel(sprintf("input['%s'] == 'baci'", ns("tipo_impacto")),
          shiny::div(class = "obs-ba-erros obs-baci-erros",
            shiny::h5("Cuidados no BACI"),
            shiny::tags$ol(
              shiny::tags$li(shiny::strong("Replicação: "), "sítios, subamostras e campanhas não criam novos locais independentes. O caso 1 × 1 não replica locais dentro de cada condição."),
              shiny::tags$li(shiny::strong("Comparabilidade: "), "acompanhe impacto e controles nas mesmas campanhas, antes e depois, com esforço e procedimentos comparáveis."),
              shiny::tags$li(shiny::strong("Interpretação: "), "avalie a mudança do contraste entre condições, sua incerteza e a dependência temporal. Vários controles não equivalem a vários impactos.")),
            shiny::p("Na figura, Δ = Controle − Impacto; por isso seu sinal é o inverso do contraste Impacto − Controle. No assimétrico, preserve a variação entre os controles; um modelo misto genérico não implementa automaticamente o desenho de Underwood."))),
          NULL))))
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
      value = "",
      placeholder = "Ex.: Como a composição lipídica varia entre espécies de peixes?",
      rows = 1, width = "100%"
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
      shiny::div(class = "obs-ambiente-linha",
      shiny::selectInput(ns("comparacao_ambiental"), "Comparação ambiental (opcional):",
        choices = c("Não se aplica" = "na",
          "Faixas de um mesmo sistema (ex.: estuário interno, externo e costa)" = "faixas",
          "Ambientes específicos escolhidos (ex.: três estuários)" = "especificos",
          "Outro" = "outro"),
        selected = "na", width = "100%"),
      shiny::conditionalPanel(condition = sprintf("input['%s'] === 'outro'", ns("comparacao_ambiental")),
        shiny::textAreaInput(ns("comparacao_ambiental_outro"), "Descreva a comparação ambiental:",
          placeholder = "Quais ambientes serão comparados e como eles se relacionam?", rows = 2, width = "100%")))) else shiny::selectInput(ns("comparacao_ambiental"), "Comparação ambiental (opcional):",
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
      if (tipo_resolvido == "transversal_comparativo") shiny::h5(obs_passo_titulo_ui(2, "Fatores e grupos")),
      shiny::textInput(
        ns("fator_nome"), if (tipo_resolvido == "transversal_comparativo") "Fator de comparação:" else "Nome do fator ou categoria:",
        value = if (tipo_resolvido == "longitudinal") "estuario" else "grupo",
        placeholder = "Ex.: especie, sexo, local, estagio",
        width = "100%"
      ),
      shiny::textInput(
        ns("fator_niveis"), if (tipo_resolvido == "transversal_comparativo") "Grupos ou categorias (separe por vírgula):" else "Níveis ou grupos (separados por vírgula):",
        value = if (tipo_resolvido == "transversal_comparativo") "Grupo A, Grupo B, Grupo C" else if (tipo_resolvido == "longitudinal") "Caeté, Emboraí Velho, Quatipuru" else "Tambaqui, Gurijuba, Pescada Amarela, Pargo, Camurupim",
        placeholder = if (tipo_resolvido == "transversal_comparativo") "Ex.: Tambaqui, Gurijuba, Pescada Amarela (espécies) ou Macho, Fêmea (sexos)" else "Ex.: Tambaqui, Gurijuba, Pescada Amarela",
        width = "100%"
      ),
      # O segundo fator aparece nas variantes "Dois fatores" e "Tempo como fator".
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'dois_fatores'", ns("tipo_transversal")),
        shiny::div(class = "obs-fator-linha",
          shiny::textInput(ns("fator2_nome"), "Segundo fator de comparação:", value = "fator2", placeholder = "Ex.: sexo, local, estagio", width = "100%"),
          shiny::textInput(ns("fator2_niveis"), "Grupos do segundo fator (separados por vírgula):", value = "Nível 1, Nível 2", placeholder = "Ex.: Fêmea, Macho", width = "100%"))),
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'tempo_fator'", ns("tipo_transversal")),
        shiny::textInput(ns("ocasioes_transversal"), "Ocasiões ou períodos (separados por vírgula):", value = "T1, T2", width = "100%"),
        shiny::selectInput(ns("unidades_tempo"), "Quais unidades serão coletadas em cada ocasião?",
          choices = c("A definir" = "na", "Unidades diferentes em cada ocasião" = "novas", "As mesmas unidades serão acompanhadas" = "repetidas"), width = "100%"),
        shiny::uiOutput(ns("aviso_tempo_transversal"))),
      if (tipo_resolvido == "transversal_comparativo") shiny::conditionalPanel(
        condition = sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
        shiny::p(class = "small text-muted", "Categoria → sítio → UA. Na coluna direita, defina quantos sítios terá cada categoria e quantas UAs haverá em cada sítio. O total é calculado automaticamente."))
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
                      shiny::p(class = "mb-0", "Repetições medem a precisão da bancada. Preserve os valores originais em tabela vinculada à subamostra_id, com replica_analitica_id; declare a regra de resumo quando houver. Elas não são observações independentes de campo.")))
                  else "Duplicatas ou triplicatas de bancada no mesmo extrato medem apenas a precisão instrumental e devem ser resumidas pela média antes de entrar nesta planilha. Elas não aumentam o número de UAs."
                )
              )
            )
          )

  definicoes_conteudo <- bslib::card_body(fillable = FALSE,
    # Impacto: pergunta e sítios à esquerda, variáveis à direita (1, 2, 3).
    if (tipo_resolvido == "impacto") obs_planejamento_colunas_ui(
      shiny::div(class = "obs-coluna-bloco", definicoes_colunas[[1]], definicoes_colunas[[2]]),
      shiny::div(class = "obs-coluna-bloco", obs_bloco_ui("Hierarquia do estudo", shiny::p("Evento → local → sítio → campanha → observação de campo → réplica analítica. As contagens descrevem níveis distintos; o total de registros não é o número de réplicas independentes.")))) else do.call(bslib::layout_columns,
        c(list(col_widths = c(4, 4, 4), gap = "20px"), definicoes_colunas)))

  if (tipo_resolvido == "transversal_comparativo") {
    pergunta_transversal <- obs_transversal_definicoes_ui(
      "Defina o estudo à esquerda e monte a amostra à direita.",
        obs_transversal_painel_ui("Defina o estudo",
          shiny::div(class = "obs-card-interno obs-pergunta-estudo",
            shiny::h5(obs_passo_titulo_ui(1, "Pergunta do estudo")), comparativo_pergunta_ui),
            shiny::div(class = "obs-card-interno", comparativo_grupos_ui),
            obs_bloco_ui(shiny::tagList(obs_passo_titulo_ui(3, "Unidade amostral"),
              shiny::span(class = "obs-ua-orientacao", "Uma linha da planilha representa uma UA.")),
              shiny::div(class = "obs-unidade-linha",
                shiny::div(obs_tipo_unidade_ui(ns, transversal = TRUE)),
                shiny::textInput(ns("unidade_item"), "O que representa uma UA?", value = "item individual",
                  placeholder = "Ex.: peixe; garrafa de água (1 L); trecho de canal", width = "100%")),
              shiny::conditionalPanel(condition = sprintf("input['%s'] != 'sitios_categorias'", ns("tipo_transversal")),
                shiny::checkboxInput(ns("contexto_ambiental"), "A comparação envolve ambientes ou locais", FALSE)),
              comparativo_ambiente_ui),
          shiny::div(class = "obs-composicao-sitios-destino"), classe = "obs-grupos-identificacao"),
        obs_transversal_painel_ui("Monte a amostra",
          shiny::div(class = "obs-card-interno obs-bloco obs-quantidades-card", `data-obs-fixo` = "true",
            shiny::h5(obs_passo_titulo_ui(4, "Quantidade e composição")),
            shiny::checkboxInput(ns("amostras_compostas"), "Há vários itens ou indivíduos dentro de cada UA", TRUE),
            shiny::div(class = "obs-composicao-ua-origem", shiny::div(class = "obs-composicao-ua-editor",
              shiny::conditionalPanel(sprintf("input['%s']", ns("amostras_compostas")),
              shiny::div(class = "obs-composicao-linha", shiny::selectInput(ns("composicao_ua"), "Como esses itens serão utilizados?",
                c("Medidos separadamente — subamostras" = "subamostras", "Misturados fisicamente — amostra composta (pool)" = "pool"),
                selected = "subamostras", selectize = FALSE, width = "100%"),
              shiny::textInput(ns("item_interno"), "O que é cada item ou subamostra?", placeholder = "Ex.: ostra; peixe; porção de tecido", width = "100%")),
              shiny::p(class = "obs-nota", "Subamostras: medir separadamente e resumir por UA, conforme a resposta. Pool: misturar o material antes da medição. Nenhum deles aumenta o número de UAs.")))),
            shiny::conditionalPanel(condition = sprintf("input['%s'] == 'dois_fatores'", ns("tipo_transversal")),
              shiny::p(class = "small text-muted", "Todos os grupos dos dois fatores serão cruzados. Informe as UAs de cada combinação abaixo.")),
            shiny::div(class = "obs-tabela-local obs-quantidades-tabela", role = "region", tabindex = "0", `aria-label` = "Quantidades por grupo",
              shiny::uiOutput(ns("ui_amostra_categorias"))),
            shiny::uiOutput(ns("alerta_pool_diagnostico")),
            shiny::div(class = "obs-composicao-sub-origem", shiny::div(class = "obs-composicao-sub-editor",
              shiny::conditionalPanel(sprintf("input['%s'] && input['%s'] == 'subamostras'", ns("amostras_compostas"), ns("composicao_ua")),
                shiny::textAreaInput(ns("protocolo_subamostras"), "Como medir e resumir as subamostras?", rows = 2, width = "100%", placeholder = "Ex.: medir peso e comprimento de seis ostras; calcular cada média por mesa, preservando as medidas individuais.")))),
            shiny::div(class = "obs-composicao-pool-origem", shiny::div(class = "obs-composicao-pool-editor",
              shiny::conditionalPanel(condition = sprintf("input['%s'] && input['%s'] == 'pool'", ns("amostras_compostas"), ns("composicao_ua")),
                obs_ajuda_ui("Descrever a formação do pool",
                  shiny::textAreaInput(ns("protocolo_pool"), "Como o pool será formado?", rows = 3, width = "100%",
                    placeholder = "Itens elegíveis, contribuição de massa ou volume e destino de cada item.")))))),
          shiny::conditionalPanel(condition = sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            obs_bloco_ui(obs_passo_titulo_ui(5, "Sítios e UAs por sítio"), shiny::p(class = "small text-muted", "Escolha uma categoria e defina as UAs de cada sítio. Os totais e o desenho são atualizados automaticamente."),
              shiny::selectInput(ns("sitios_categoria_editar"), "Categoria para distribuir as UAs:", choices = NULL, selectize = FALSE, width = "100%"),
              shiny::uiOutput(ns("sitios_transversal_campos")),
              shiny::uiOutput(ns("sitios_transversal_sintese")))), classe = "obs-quantidades-coluna"),
      classe = "obs-grupos-quantidades")
    localizacao_transversal_ui <- shiny::conditionalPanel(
      condition = sprintf("['estacao','transecto','parcela'].indexOf(input['%s']) >= 0 || input['%s'] == 'sitios_categorias'", ns("tipo_unidade"), ns("tipo_transversal")),
      obs_ajuda_ui("Espaçamento e localização",
        shiny::div(class = "obs-localizacao-transversal",
          shiny::p(class = "small text-muted", "O espaçamento depende do contexto e do piloto; o esquema não comprova independência."),
          shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            shiny::p(class = "obs-nota", "Distâncias entre sítios e entre UAs dentro do sítio são escalas distintas. Registre ambas e sua justificativa no campo abaixo; o valor numérico é a distância mínima entre UAs.")),
          shiny::textInput(ns("espacamento_minimo_m"), "Distância mínima entre unidades (m):",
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
          shiny::checkboxInput(ns("registrar_coordenadas"), "Incluir coordenadas previstas na ficha de coleta", FALSE),
          shiny::conditionalPanel(condition = sprintf("input['%s']", ns("registrar_coordenadas")),
            bslib::layout_columns(col_widths = c(7, 5), gap = "10px",
              shiny::selectInput(ns("referencia_coordenadas"), "Sistema de referência:",
                choices = c("WGS 84 — latitude / longitude decimal" = "WGS84"), width = "100%"),
              shiny::numericInput(ns("precisao_gps_m"), "Precisão horizontal máxima (m):", 5, min = 1, step = 1, width = "100%"))))))
    protocolo_transversal <- obs_transversal_definicoes_ui(
      "Defina o que medir à esquerda e como selecionar e coletar à direita.",
      obs_transversal_painel_ui("Defina as medidas",
        obs_bloco_ui(obs_passo_titulo_ui(1, "Variáveis de resposta"),
          shiny::p(class = "small text-muted", "Informe o que será medido em cada unidade amostral. Cada variável será uma coluna na tabela de coleta."),
          shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            shiny::p(class = "obs-nota", "Cada resposta pertence à UA, vinculada à categoria e ao sítio. Em comunidades, espécies ou táxons são componentes da resposta; não são automaticamente subamostras.")),
          shiny::div(style = "display:none", shiny::numericInput(ns("n_vars_resposta"), NULL, 2, min = 1, max = 10)),
          shiny::uiOutput(ns("ui_vars_resposta_campos")),
          shiny::div(class = "obs-transversal-acoes",
            shiny::actionButton(ns("adicionar_resposta"), "Adicionar variável", icon = shiny::icon("plus"), class = "btn-outline-primary btn-sm"),
            shiny::actionButton(ns("remover_resposta"), "Remover última", icon = shiny::icon("minus"), class = "btn-outline-secondary btn-sm")),
          shiny::p(class = "obs-nota obs-medida-unidade", "Medida: g, cm etc. A UA é definida em Grupos e Quantidades."),
          shiny::div(class = "obs-medidas-procedimentos",
            shiny::h5(obs_passo_titulo_ui(2, "Como as medidas serão obtidas")),
            shiny::div(class = "obs-campo-procedimentos",
              shiny::textAreaInput(ns("procedimentos_coleta"), shiny::span(class = "visually-hidden", "Procedimentos de conservação, preparo e medição"), rows = 2,
                placeholder = "Descreva como o material será conservado, preparado e medido, quando aplicável.", width = "100%")),
            shiny::checkboxInput(ns("repeticoes_bancada"), "Há repetições de bancada", FALSE),
            shiny::p(class = "obs-nota", "Repetições de bancada não aumentam o número de UAs."))),
        classe = "obs-plano-medidas"),
      obs_transversal_painel_ui("Planeje a coleta",
        obs_bloco_ui(obs_passo_titulo_ui(3, "Onde e quando coletar"),
          shiny::p(class = "small text-muted", "Informe onde e em qual período as unidades serão obtidas ou observadas."),
          shiny::div(class = "obs-plano-local-periodo",
            shiny::textInput(ns("local_periodo"), "Local previsto:", placeholder = "Local ou área da coleta", width = "100%"),
            shiny::textInput(ns("periodo_coleta"), "Período previsto:", placeholder = "Mês, intervalo ou janela de coleta", width = "100%")),
          localizacao_transversal_ui),
        obs_bloco_ui(obs_passo_titulo_ui(4, "Como escolher as unidades"),
          shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            shiny::p(class = "obs-nota", "Descreva primeiro como serão selecionados os sítios de cada categoria; depois, as UAs dentro deles. Defina esforço por UA, distribuição espacial e ordem das visitas, evitando confundir categoria com época.")),
          shiny::textAreaInput(ns("criterios_coleta"), "Critérios de inclusão e forma de seleção:", rows = 2,
            placeholder = "Quais unidades podem participar e como serão escolhidas em cada grupo?", width = "100%"),
          shiny::checkboxInput(ns("origem_lotes"), "Há unidades de uma mesma origem ou lote", FALSE),
          shiny::conditionalPanel(condition = sprintf("input['%s']", ns("origem_lotes")),
            shiny::textAreaInput(ns("origem_lotes_detalhes"), "Identificação e seleção por origem ou lote:", rows = 2,
              placeholder = "Informe os códigos a registrar e como a origem será considerada na seleção.", width = "100%")))),
      classe = "obs-protocolo-transversal")
    metodologia_transversal <- obs_transversal_definicoes_ui(
      "Minuta gerada a partir do planejamento. Revise os campos indicados como A definir.",
      obs_transversal_painel_ui("Estudo e amostra",
        shiny::div(class = "obs-card-interno obs-def-leitura",
          shiny::uiOutput(ns("metodologia_transversal_estudo")))),
      obs_transversal_painel_ui("Coleta e medição",
        shiny::div(class = "obs-card-interno obs-def-leitura",
          shiny::uiOutput(ns("metodologia_transversal_coleta")))),
      classe = "obs-metodologia-transversal")
    modelos_transversal <- obs_transversal_definicoes_ui(
      "Declare a análise prevista e confira os cuidados específicos deste plano.",
      obs_transversal_painel_ui("Planeje a análise",
        obs_bloco_ui("Pergunta e estrutura das unidades",
          shiny::uiOutput(ns("card_modelo_estatistico")),
          shiny::textAreaInput(ns("analise_planejada_transversal"), "Análise planejada (opcional):", rows = 3, width = "100%", placeholder = "Resposta, contraste de interesse, modelo e estrutura das unidades.")),
        obs_bloco_ui("Possibilidades para revisão",
          obs_ajuda_ui("Análises possíveis · orientações condicionais",
            shiny::p(class = "small", "Para respostas contínuas, comparações de médias podem ser pertinentes se a estrutura e os pressupostos forem adequados. A seleção abaixo registra possibilidades para revisão; o desenho e o pool não determinam o teste."),
            shiny::uiOutput(ns("variante_analises"))))),
      obs_transversal_painel_ui("Confira os cuidados",
        obs_bloco_ui("Cuidados deste plano", shiny::uiOutput(ns("cuidados_transversal_ui")))),
      classe = "obs-modelos-transversal")
  }

  # Gradiente: mesmas subabas dos outros observacionais. A aba Tipo escolhe
  # entre quatro estruturas de coleta, preservando os eixos contínuos.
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
          shiny::conditionalPanel(cond_faixas,
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("layer-group"), " 2. Faixas do gradiente"),
              shiny::textInput(ns("faixas_nomes"), "Faixas, da menor para a maior (vírgula):",
                value = "Baixa, Média, Alta", width = "100%"),
              bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
                shiny::numericInput(ns("faixas_eixo_min"), "Mínimo do eixo X:", value = 0),
                shiny::numericInput(ns("faixas_eixo_max"), "Máximo do eixo X:", value = 100)),
              shiny::textInput(ns("uas_por_faixa"), "UAs por faixa (uma quantidade por faixa, vírgula):", value = "3, 3, 3", width = "100%"),
              shiny::p(class = "small text-muted mb-0", "O intervalo de X é dividido igualmente entre as faixas. O espaçamento inicial entre UAs é 10% da largura de cada faixa."))),
          shiny::conditionalPanel(sprintf("input['%s'] == 'categoria'", ns("tipo_gradiente")),
            shiny::div(class = "obs-card-interno",
              shiny::textInput(ns("gradiente_categoria"), "Variável categórica:", value = "grupo"),
              shiny::textInput(ns("gradiente_grupos"), "Grupos preexistentes (vírgula):", value = "Grupo A, Grupo B"),
              shiny::textInput(ns("gradiente_grupos_n"), "UAs por grupo (vírgula):", value = "8, 8"),
              shiny::textInput(ns("gradiente_grupos_amplitudes"), "Notas sobre as amplitudes (opcional):", placeholder = "Justifique diferenças entre os grupos"),
              shiny::textInput(ns("gradiente_sitios"), "Estações ou sítios compartilhados (se houver):"))),
          shiny::conditionalPanel(cond_continuo,
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("signs-post"), " 2. Estações ao longo da faixa"),
              shiny::radioButtons(ns("modo_estacoes"), "Valores das estações:",
                choices = c("Equidistantes" = "igual", "Progressão geométrica" = "geometrico", "Digitar valores" = "livre"),
                selected = "igual", inline = TRUE),
              shiny::conditionalPanel(sprintf("input['%s'] != 'livre' && input['%s'] != 'categoria'", ns("modo_estacoes"), ns("tipo_gradiente")),
                bslib::layout_columns(col_widths = c(4, 4, 4), gap = "10px",
                  shiny::numericInput(ns("estacao_inicio"), "Início:", value = 50, step = 1, width = "100%"),
                  shiny::numericInput(ns("estacao_fim"), "Fim:", value = 400, step = 1, width = "100%"),
                  shiny::conditionalPanel(sprintf("input['%s'] != 'categoria'", ns("tipo_gradiente")), shiny::numericInput(ns("n_estacoes"), "Nº de estações:", value = 8, min = 2, step = 1, width = "100%")))),
              shiny::conditionalPanel(sprintf("input['%s'] == 'livre' && input['%s'] != 'categoria'", ns("modo_estacoes"), ns("tipo_gradiente")),
                shiny::textInput(ns("valores_livres"), "Valores (separados por vírgula):",
                  value = "50, 100, 150, 200, 250, 300, 350, 400", width = "100%")),
              shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
                shiny::p(class = "small text-muted", "Estes são os valores previstos de X1 por UA, associados aos valores de X2 abaixo.")),
              shiny::p(class = "small text-muted mb-0", "Cubra a faixa toda, não só os extremos. Cada estação é uma réplica."))),
          ),
        shiny::div(class = "obs-coluna-bloco",
          shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("arrows-up-down"), " 2b. Segundo gradiente"),
              bslib::layout_columns(col_widths = c(8, 4), gap = "10px",
                shiny::textInput(ns("gradiente2_nome"), "Variável do 2º eixo (coluna):", value = "profundidade", width = "100%"),
                shiny::textInput(ns("gradiente2_unidade"), "Unidade:", value = "m", width = "100%")),
              shiny::textInput(ns("valores_eixo2"), "X2 previsto por UA, na ordem de X1 (vírgula):", value = "2, 5, 10, 4, 8, 3, 9, 6", width = "100%"),
              shiny::p(class = "small text-muted mb-0", "Cada UA ocupa um ponto do plano. Informe um X2 para cada UA; não é obrigatório um cruzamento completo."))),
          shiny::conditionalPanel(sprintf("input['%s'] == 'categoria'", ns("tipo_gradiente")),
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("signs-post"), " Início e fim por grupo"),
              shiny::uiOutput(ns("gradiente_categoria_editor")),
              shiny::uiOutput(ns("gradiente_categoria_cobertura")))),
          shiny::conditionalPanel(cond_faixas,
            shiny::div(class = "obs-card-interno",
              shiny::h5(shiny::icon("sliders"), " Ajustar a distribuição nas faixas"),
              shiny::uiOutput(ns("faixas_editor")),
              shiny::uiOutput(ns("faixas_distancias_resumo")),
              obs_ajuda_ui("Notas dos limites (opcional)",
                shiny::textInput(ns("faixas_limites"), "Anotações complementares:", width = "100%")),
              shiny::p(class = "small text-muted mb-0", "A unidade (UA) é a réplica; arrastos dentro dela são subamostras. Intercale as unidades no espaço e registre o valor medido do gradiente em cada uma."))),
          shiny::h5("Seleção e distribuição das UAs"),
          shiny::textInput(ns("gradiente_ua"), "Identificação da UA:", placeholder = "Estação, parcela, organismo…"),
          shiny::uiOutput(ns("gradiente_n_planejado")),
          obs_ajuda_ui("Revisar cobertura e independência", shiny::uiOutput(ns("avaliacao_gradiente"))))))
    protocolo_gradiente <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-grad-col obs-grad-pool",
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("list-check"), " 3. Variáveis de resposta"),
            shiny::numericInput(ns("n_vars_resposta"), "Número de variáveis:", value = 2, min = 1, max = 10, step = 1, width = "150px"),
            shiny::uiOutput(ns("ui_vars_resposta_campos")),
            shiny::p(class = "small text-muted mt-2 mb-0", "Duplicatas de bancada: registre a média, não linhas novas.")),
          shiny::conditionalPanel(sprintf("input['%s'] != 'Subamostras resumidas por estação'", ns("gradiente_subamostras")),
          shiny::div(class = "obs-card-interno",
            shiny::h5(shiny::icon("flask"), " 4. Itens misturados no pool físico"),
            shiny::p(class = "small text-muted", "1 = um item por UA. Mais de 1 representa pool físico e aparece nos desenhos. Para medidas separadas, use Subamostras resumidas por estação."),
            shiny::uiOutput(ns("ui_pools_grupos")),
            shiny::div(class = "mt-2", shiny::uiOutput(ns("alerta_pool_diagnostico")))))),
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
              shiny::checkboxInput(ns("gradiente_acompanhar_tempo"), "Acompanhar as mesmas UAs no tempo", value = FALSE)),
            shiny::conditionalPanel(sprintf("input['%s']", ns("gradiente_acompanhar_tempo")),
              bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
                shiny::numericInput(ns("gradiente_n_campanhas"), "Número de campanhas:", value = 4, min = 1, step = 1, width = "100%"),
                shiny::dateInput(ns("gradiente_data_inicio"), "Primeira campanha:", value = Sys.Date(), language = "pt-BR", width = "100%")),
              bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
                shiny::numericInput(ns("gradiente_intervalo"), "Intervalo entre campanhas:", value = 30, min = 1, step = 1, width = "100%"),
                shiny::selectInput(ns("gradiente_intervalo_unidade"), "Unidade do intervalo:", c("Dias" = "dias", "Semanas" = "semanas", "Meses" = "meses"), width = "100%")),
              shiny::p(class = "small text-muted", "Mesmas UAs em todas as visitas. Registre X e Y de cada campanha; preencha a data realizada na coleta.")),
          shiny::uiOutput(ns("gradiente_registro_efetivo")),
          shiny::conditionalPanel(sprintf("input['%s'] == 'Subamostras resumidas por estação'", ns("gradiente_subamostras")),
            shiny::numericInput(ns("gradiente_n_sub"), "Subamostras por estação:", value = 3, min = 1, step = 1),
            shiny::textInput(ns("gradiente_sub_por_estacao"), "Quantidades diferentes por estação (opcional):",
              placeholder = "Na ordem das estações: 3, 2, 4, ...")),
          shiny::textAreaInput(ns("gradiente_estrategia"), "Estratégia de distribuição e seleção:", rows = 2),
          shiny::textAreaInput(ns("gradiente_lacunas"), "Combinações ou trechos pouco representados:", rows = 2),
            shiny::textAreaInput(ns("gradiente_protocolo"), "Procedimento e esforço:",
              placeholder = "Apetrecho, esforço, posição das subamostras, preservação.", rows = 2, width = "100%"),
            obs_ajuda_ui("Contexto complementar: período, covariáveis e referências",
            shiny::textAreaInput(ns("gradiente_covariaveis"), "Outras variáveis a medir:", rows = 2),
            shiny::textAreaInput(ns("gradiente_janela"), "Período, maré e ordem de visita:", rows = 2),
            obs_ajuda_ui("Referências e pendências", shiny::textAreaInput(ns("gradiente_literatura"), "Referências e pendências:", rows = 2)),
            shiny::textAreaInput(ns("gradiente_referencia"), "Referências espaciais (se couber):",
              placeholder = "Locais e justificativa.", rows = 2, width = "100%"))))))
    metodologia_gradiente <- obs_metodologia_dupla_ui(ns)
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
          obs_bloco_ui("1. Pergunta, fator e categorias", comparativo_pergunta_ui, comparativo_grupos_ui,
            shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_identificados'", ns("tipo_longitudinal")),
              shiny::p(class = "small", shiny::strong("Fator"), ": característica comparada (ex.: influência do rio). ", shiny::strong("Categorias"), ": com e sem influência. Os nomes dos estuários entram em Sítios, à direita."))),
          obs_bloco_ui("2. Unidade acompanhada",
            shiny::textInput(ns("coluna_unidade"), "Nome da coluna da UA:", "ua"),
            obs_tipo_unidade_ui(ns),
            shiny::textInput(ns("unidade_item"), "Tipo de UA (descrição):", placeholder = "Peixe inteiro, lanterna, lote…"))),
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("3. Quantidades e identificação",
            shiny::conditionalPanel(sprintf("input['%s'] != 'sitios_identificados'", ns("tipo_longitudinal")),
              shiny::textInput(ns("long_quantidades"), "UAs por grupo, na ordem dos níveis (vírgula):", "4, 4, 4")),
            shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_identificados'", ns("tipo_longitudinal")),
              shiny::div(style = "display:none", shiny::textAreaInput(ns("long_sitios"), "Cadastro legado de sítios", rows = 1)),
              shiny::p(class = "small", "Edite os valores da categoria e ajuste cada sítio nas linhas abaixo."),
              shiny::uiOutput(ns("long_sitios_categorias")),
              shiny::p(class = "small text-muted", "Categorias definidas à esquerda. Tempos e datas em Momentos e unidade. UAs recebem códigos automáticos.")),
            shiny::conditionalPanel(sprintf("input['%s'] != 'sitios_identificados'", ns("tipo_longitudinal")),
              shiny::uiOutput(ns("long_identificacao_compacta")),
              shiny::actionButton(ns("long_ua_previa"), "Ver prévia", class = "btn-outline-primary btn-sm"),
              shiny::uiOutput(ns("long_ua_previa_desenho")),
              shiny::uiOutput(ns("long_identificacao_erro"))),
            shiny::uiOutput(ns("long_totais"))))))
    momentos_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Ocasiões de acompanhamento",
            shiny::selectInput(ns("long_modo_tempo"), "Como informar as ocasiões:", c("Dias decorridos" = "dias", "Datas" = "datas", "Nomes das ocasiões" = "ocasioes")),
            shiny::textInput(ns("momentos"), "Ocasiões ou tempos (vírgula):", "0, 60, 120, 180 dias"),
            shiny::dateInput(ns("data_inicial"), "Data inicial / entrada padrão:", "2027-02-01"),
            shiny::textInput(ns("long_datas_comuns"), "Datas previstas por ocasião (opcional, AAAA-MM-DD):"),
            shiny::checkboxInput(ns("linha_base"), "Primeira ocasião é linha de base", TRUE))),
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Calendário e tempo desde a entrada",
            shiny::p(class = "small", "O calendário indica quando medir; o tempo decorrido conta desde a entrada da UA. Na entrada escalonada, ajuste cada entrada em Grupos e Quantidades, na linha de identificação da UA."),
            shiny::selectInput(ns("long_tempo_analise"), "Tempo na pergunta científica:", c("Ocasiões como categorias" = "categoria", "Tempo contínuo" = "continuo")),
            shiny::p(class = "small", "Grupo × Tempo avalia diferenças na evolução temporal; inclinações dependem da pergunta e do modelo."),
            shiny::conditionalPanel(sprintf("input['%s'] == 'entrada_escalonada'", ns("tipo_longitudinal")),
              shiny::p(class = "small", shiny::strong("Época do ano: "),
                "Planeje entradas dos grupos em épocas semelhantes. Temperatura e chuva podem influenciar a resposta; preveja seu registro quando forem relevantes. A entrada escalonada, por si só, não separa o efeito do grupo do efeito da época.")),
            shiny::p(class = "small text-muted", "O calendário completo pode ser consultado em Tabelas de coleta → Calendário previsto.")))))
    protocolo_longitudinal <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Medições",
            shiny::numericInput(ns("n_vars_resposta"), "Número de respostas:", 2, min = 1, max = 10),
            shiny::uiOutput(ns("ui_vars_resposta_campos")),
            shiny::textInput(ns("long_instrumento"), "Método ou instrumento:"),
            shiny::selectInput(ns("long_destrutiva"), "Efeito da medição sobre a UA:", c("Não destrutiva / mantém acompanhamento" = "nao", "Destrói ou inviabiliza reencontro da UA" = "sim")),
            shiny::uiOutput(ns("long_incompatibilidade"))),
          obs_bloco_ui("Subamostras", longitudinal_subamostras_ui(ns))),
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Coletas e acompanhamento",
            comparativo_local_ui, comparativo_criterios_ui,
            comparativo_procedimentos_ui,
            shiny::textInput(ns("long_reencontro"), "Identificação e reencontro das mesmas UAs:"),
            shiny::textInput(ns("long_perdas"), "Registro de perdas, ausências e desvios:"),
            shiny::p(class = "small", "Quantidades, sítios e entradas são editados em Grupos e Quantidades; o cronograma fica em Momentos e unidade. Subamostras não aumentam o número de UAs.")))))
    metodologia_longitudinal <- obs_metodologia_dupla_ui(ns)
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

  # Os mesmos IDs permanecem montados nas três subabas de definições.
  if (tipo_resolvido == "impacto") {
    # Controles originais, distribuídos em três duplas de painéis compactos.
    campo_impacto <- function(id, rotulo, dica = "") shiny::textAreaInput(
      ns(id), rotulo, placeholder = dica, rows = 2, height = "48px", width = "100%")
    data_impacto <- function(id,rotulo) {
      campo <- shiny::dateInput(ns(id),rotulo,value=NULL,language="pt-BR",width="100%")
      htmltools::tagQuery(campo)$find("input")$addAttrs(`data-initial-date`="",placeholder="A definir")$allTags()
    }
    linha_impacto <- function(...) shiny::div(class = "obs-impacto-linha", ...)
    painel_impacto <- function(titulo, ...) shiny::div(class = "obs-coluna-bloco obs-impacto-coluna", obs_bloco_ui(titulo, ...))
    dupla_impacto <- function(esquerda, direita) bslib::card_body(fillable = FALSE,
      shiny::div(class = "obs-impacto-definicoes", obs_planejamento_colunas_ui(esquerda, direita)))
    consulta_impacto <- function(titulo, ...) shiny::tagList(
      shiny::tags$button(type = "button", class = "btn btn-outline-primary btn-sm obs-impacto-consulta",
        onclick = "this.nextElementSibling.showModal()", titulo),
      shiny::tags$dialog(class = "obs-impacto-dialogo", `aria-label` = titulo,
        shiny::div(class = "obs-impacto-dialogo-topo", shiny::h5(titulo),
          shiny::tags$button(type = "button", class = "btn btn-outline-secondary btn-sm", onclick = "this.closest('dialog').close()", "Fechar")), ...))
    definicoes_conteudo <- dupla_impacto(
      painel_impacto("1. Pergunta e evento",
        campo_impacto("pergunta", "Pergunta do estudo", "Que mudança será avaliada e onde?"),
        shiny::uiOutput(ns("impacto_pergunta_pendente")),
        campo_impacto("impacto_evento", "Evento ou intervenção", "Identifique o evento e a área de influência."),
        shiny::uiOutput(ns("impacto_tipo_compacto")),
        shiny::conditionalPanel(sprintf("input['%s'] == 'baci'",ns("tipo_impacto")),
          shiny::actionButton(ns("impacto_2x2"),"2 × 2 locais",class="btn-sm"),
          shiny::actionButton(ns("impacto_3x3"),"3 × 3 locais",class="btn-sm")),
        shiny::uiOutput(ns("impacto_mudanca_variante")),
        shiny::p(class="small", "Condição é controle ou impacto; local é uma área dentro de uma condição.")),
      painel_impacto("2. Locais",
        shiny::uiOutput(ns("impacto_locais_config")),
        shiny::uiOutput(ns("impacto_locais_nomes")),
        shiny::uiOutput(ns("areas_impacto_erro")),
        consulta_impacto("Nomes das colunas · opcional",
          shiny::textInput(ns("coluna_unidade"), "Identificador do sítio / unidade", "sitio"),
          shiny::conditionalPanel(condition = variante_condicao_js(ns, "tipo_impacto", variantes_impacto(), "condicao"),
            shiny::textInput(ns("fator_nome"), "Coluna da condição", "situacao"),
            shiny::textInput(ns("fator_niveis"), "Condições: impacto, controle", "Impacto, Referência")))))
    escalas_impacto <- dupla_impacto(
      painel_impacto("1. Quantidades",
        shiny::conditionalPanel(sprintf("input['%s'] == 'ba'",ns("tipo_impacto")),
          shiny::radioButtons(ns("impacto_ba_estrutura"), "Estrutura acompanhada", c("Locais e sítios"="espacial", "Embarcações → viagens → peixes"="embarcacoes"), inline=TRUE)),
        linha_impacto(shiny::textInput(ns("impacto_unidade_tipo"), "Tipo de sítio", placeholder="Ex.: estação, parcela"),
          shiny::textInput(ns("impacto_sub_tipo"), "Tipo de subamostra", placeholder="Ex.: quadrado, garrafa")),
        shiny::uiOutput(ns("impacto_quantidades_config")),
        shiny::conditionalPanel(sprintf("!input['%s'] || !input['%s']",ns("impacto_sitios_iguais"),ns("impacto_sub_iguais")),
          consulta_impacto("Personalizar quantidades por local", shiny::uiOutput(ns("areas_impacto_editor")))),
        shiny::conditionalPanel(sprintf("!input['%s']",ns("impacto_sub_iguais")),
          consulta_impacto("Personalizar subamostras por sítio",shiny::uiOutput(ns("impacto_subsitios_editor")))),
        shiny::conditionalPanel(sprintf("input['%s'] == 'ba' && input['%s'] == 'embarcacoes'",ns("tipo_impacto"),ns("impacto_ba_estrutura")),
          consulta_impacto("Configurar embarcações e peixes",
            shiny::numericInput(ns("ba_n_embarcacoes"),"Embarcações",6,min=1,step=1),
            shiny::numericInput(ns("ba_peixes_comum"),"Peixes por viagem",3,min=1,step=1),
            shiny::checkboxInput(ns("ba_peixes_iguais"),"Quantidade comum",TRUE),
            shiny::uiOutput(ns("ba_embarcacoes_editor")),shiny::uiOutput(ns("ba_contagem"))))),
      painel_impacto("2. Seleção dos sítios",
        campo_impacto("impacto_criterios", "Seleção dos sítios", "Ex.: sorteio entre posições elegíveis."),
        linha_impacto(shiny::textInput(ns("escala_tamanho_sitio"),"Tamanho do sítio (opcional)"),
          shiny::textInput(ns("escala_entre_sitios"),"Entre sítios (opcional)")),
        shiny::textInput(ns("escala_entre_sub"),"Entre subamostras · opcional"),
        shiny::checkboxInput(ns("impacto_revisitar"),"Revisitar os mesmos sítios",TRUE),
        campo_impacto("impacto_revisita", "Reencontro (opcional)", "Como localizar as mesmas unidades?"),
        shiny::p(class="small", "Condição → Local → Sítio → Subamostra. Campanhas atravessam essa estrutura."),
        shiny::uiOutput(ns("totais_areas_impacto"))))
    protocolo_impacto <- dupla_impacto(
      painel_impacto("1. Medições",
        shiny::numericInput(ns("n_vars_resposta"),"Variáveis de resposta",2,min=1,max=10,step=1),
        shiny::uiOutput(ns("impacto_respostas_sintese")),
        consulta_impacto("Editar variáveis e unidades",shiny::uiOutput(ns("ui_vars_resposta_campos"))),
        campo_impacto("impacto_covariaveis", "Covariáveis · opcional", "Nomes separados por vírgula, ex.: salinidade, profundidade."),
        campo_impacto("impacto_agregacao", "Nível de registro", "Informe o nível de registro de cada medida."),
        campo_impacto("impacto_protocolo", "Protocolo e esforço", "Como coletar e medir?"),
        shiny::checkboxInput(ns("impacto_registrar_esforco"),"Registrar esforço por coleta",FALSE),
        consulta_impacto("Repetições de bancada · opcional",
          shiny::numericInput(ns("impacto_n_analiticas"),"Repetições de bancada",0,min=0,step=1),
          campo_impacto("impacto_bancada","Protocolo de bancada","Valores separados, vinculados à subamostra_id."))),
      painel_impacto("2. Campanhas",
        shiny::checkboxInput(ns("impacto_datas_definidas"),"Datas já definidas",FALSE),
        shiny::conditionalPanel(sprintf("input['%s']",ns("impacto_datas_definidas")),
          linha_impacto(
            shiny::conditionalPanel(sprintf("input['%s'] != 'ci'",ns("tipo_impacto")),data_impacto("impacto_inicio","Data do evento")),
            shiny::numericInput(ns("impacto_intervalo"),"Intervalo entre campanhas (meses)",2,min=1,step=1))),
        shiny::conditionalPanel(condition=variante_condicao_js(ns,"tipo_impacto",variantes_impacto(),"antes"),
          linha_impacto(shiny::numericInput(ns("impacto_antes"),"Campanhas antes",4,min=1,step=1),
            shiny::conditionalPanel(sprintf("input['%s']",ns("impacto_datas_definidas")),
              data_impacto("impacto_primeira_antes","Primeira antes")))),
        linha_impacto(shiny::numericInput(ns("impacto_depois"),"Campanhas depois",4,min=1,step=1),
          shiny::conditionalPanel(sprintf("input['%s']",ns("impacto_datas_definidas")),
            data_impacto("impacto_primeira_depois","Data inicial (primeira campanha)"))),
        shiny::conditionalPanel(sprintf("input['%s']",ns("impacto_datas_definidas")),
          shiny::conditionalPanel(sprintf("input['%s'] != 'ci'",ns("tipo_impacto")),
            shiny::actionButton(ns("impacto_gerar_datas"),"Gerar datas pelo evento",class="btn-sm"),
            shiny::p(class="small","Substitui as primeiras datas: antes termina um intervalo antes do evento; depois começa um intervalo após.")),
          shiny::uiOutput(ns("impacto_datas_aviso"))),
        shiny::conditionalPanel(sprintf("input['%s'] != 'ci' && input['%s']",ns("tipo_impacto"),ns("impacto_datas_definidas")),
          shiny::textInput(ns("impacto_durante"),"Datas durante (opcional)","",placeholder="AAAA-MM-DD, separadas por vírgula")),
        shiny::checkboxInput(ns("impacto_mesma_janela"),"Mesmas campanhas nos locais",TRUE),
        campo_impacto("impacto_janela","Janela de coleta (opcional)","Intervalo máximo entre locais quando as datas diferirem."),
        shiny::p(class="small","Datas a definir não impedem montar a coleta. Cada campanha conserva seu identificador."),
        consulta_impacto("Conferir calendário",shiny::tableOutput(ns("calendario_metodologia_impacto"))),
        consulta_impacto("Falhas de coleta · opcional",campo_impacto("impacto_falhas","Ausências e alterações de protocolo","Registre o motivo; ausência não é zero."))))
    metodologia_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco",
          obs_bloco_ui("Referências do plano",
            shiny::textAreaInput(ns("impacto_registro"), "Registro do plano · Opcional:",
              placeholder = "Ex.: fontes consultadas, versão e data do plano.", rows = 5, width = "100%"),
            orientacao = "Registro opcional das fontes consultadas e da versão do plano."),
          obs_bloco_ui("Texto metodológico",
            consulta_impacto("Editar minuta gerada",
              shiny::p("A versão editada é usada na tela, na cópia e no Word. Limpe o campo para voltar à geração automática."),
              shiny::actionButton(ns("impacto_carregar_minuta"),"Carregar planejamento atual"),
              shiny::textAreaInput(ns("impacto_texto_editado"),"Minuta editável · opcional",rows=14,width="100%")),
            shiny::uiOutput(ns("impacto_minuta_aviso")),
            shiny::div(class = "obs-texto-metodo", shiny::uiOutput(ns("texto_metodologia_parte1"))))),
        shiny::div(class = "obs-coluna-bloco",
        obs_bloco_ui("Revisão do plano", shiny::uiOutput(ns("pendencias_impacto"))),
        obs_bloco_ui("Texto metodológico (cont.)",
          shiny::tags$button(type = "button", class = "btn btn-outline-primary btn-sm mb-3",
            `data-obs-copiar` = ns("texto_metodologia_parte1"),
            `data-obs-copiar-tambem` = ns("texto_metodologia_parte2"),
            "Copiar texto"),
          shiny::div(class = "obs-texto-metodo", shiny::uiOutput(ns("texto_metodologia_parte2"))),
          orientacao = "Texto gerado a partir das escolhas atuais."))))
    modelos_impacto <- bslib::card_body(fillable = FALSE,
      obs_planejamento_colunas_ui(
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna",
          consulta_impacto("Escala, controles e justificativas",
            shiny::selectInput(ns("escala_grupo"),"Organismo ou variável",choices=escalas_amostrais$grupo),
            shiny::textInput(ns("escala_controle"),"Distância até o controle · opcional"),
            campo_impacto("impacto_justificativa","Justificativa metodológica","Justifique seleção dos controles e escala espacial e temporal."),
            shiny::uiOutput(ns("escala_aviso")),shiny::uiOutput(ns("escala_esquema")),
            shiny::uiOutput(ns("escala_tabela")),shiny::uiOutput(ns("escala_metodologia"))),
          shiny::uiOutput(ns("impacto_generalizacao")),
          shiny::div(class = "obs-card-interno obs-modelos-impacto",
            shiny::h5(shiny::icon("calculator"), " Modelo e análise"),
            shiny::uiOutput(ns("card_modelo_estatistico")),
            obs_ajuda_ui("Análises previstas · Opcional",
              shiny::p(class = "small", "Opções do catálogo para discutir e adaptar à hierarquia por área. Marcar uma opção não define um modelo válido nem envia uma sugestão automática às análises."),
              shiny::uiOutput(ns("variante_analises"))))),
        shiny::div(class = "obs-coluna-bloco obs-impacto-coluna",
          shiny::div(class = "obs-card-interno obs-cuidados-impacto",
            shiny::h5(shiny::icon("triangle-exclamation"), " Cuidados do estudo"),
            shiny::uiOutput(ns("limites_modelo_impacto")),
            shiny::p(class="small", "Sítios afastados podem reduzir a dependência entre observações, mas não transformam automaticamente um único local impactado em vários locais impactados independentes."),
            shiny::p(class="small", "Subamostras não são automaticamente réplicas da condição; campanhas repetidas não são novos locais. O tamanho amostral depende da pergunta e do nível de inferência. Um modelo misto não resolve, por si só, a ausência de replicação do impacto. Não existe distância universal que garanta independência."),
            shiny::p(class="small", "A igualdade de locais define BACI simétrico; quantidades de sítios, subamostras e campanhas podem ser desiguais. No assimétrico, preserve a identidade de cada controle e a variação entre controles."),
            shiny::p(class="small", "Os modelos das figuras são exemplos condicionais. BA avalia mudança temporal, CI compara locais sem linha de base e BACI compara mudanças entre condições; verifique autocorrelação, distribuição da resposta e estimabilidade antes de escolher o teste."),
            shiny::p(class="small", "Referências verificadas: ",
              shiny::tags$a(href="https://doi.org/10.2307/1942661",target="_blank","Hurlbert (1984)"), "; ",
              shiny::tags$a(href="https://doi.org/10.2307/1942110",target="_blank","Underwood (1994)")),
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

  shiny::div(class = paste("obs-layout-global", if (tipo_resolvido == "impacto") "obs-estudio obs-estudio-impacto" else if (tipo_resolvido == "transversal_comparativo") "obs-estudio obs-estudio-transversal obs-transversal" else if (tipo_resolvido %in% c("longitudinal", "gradiente")) "obs-estudio obs-estudio-transversal" else "obs-estudio"),
    `data-obs-delineamento` = tipo_resolvido,
    estilo,
    if (tipo_resolvido == "impacto") shiny::tags$link(rel = "stylesheet", href = "planejamento-impacto.css"),
    if (tipo_resolvido == "longitudinal") shiny::tags$link(rel = "stylesheet", href = "planejamento-longitudinal.css?v=20261024-definicoes-organizadas"),
    if (tipo_resolvido == "transversal_comparativo") shiny::tags$link(rel = "stylesheet", href = "planejamento-transversal.css?v=20261025-fatorial-texto1008"),
    shiny::tags$link(rel = "stylesheet", href = "planejamento-observacional.css"),
    shiny::tags$script(src = "planejamento-observacional.js?v=20261024-abas-locais", defer = NA),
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
            shiny::tags$link(rel = "stylesheet", href = "gradiente-dois-tipo.css"),
            shiny::tags$link(rel = "stylesheet", href = "gradiente-categoria-tipo.css"),
            shiny::tags$style(shiny::HTML(paste0(variante_css(), ".obs-gradiente-tipo .obs-variante-detalhe{grid-template-columns:1fr}.obs-gradiente-tipo svg{width:100%;height:auto;max-height:440px}
.obs-layout-global[data-obs-delineamento=gradiente] .tab-pane:has(select[id$=tipo_gradiente] option[value=continuo]:checked) .obs-layout-aviso{display:none!important}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-hierarquia{display:block;width:100%;height:auto;max-height:64.4vh;object-fit:contain}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-tipo-direita .obs-gradiente-hierarquia{width:90%;max-height:57.96vh;margin-left:auto;margin-right:auto}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-cuidados{margin-top:8px;padding:8px 10px;border:1px solid #efb36b;border-radius:8px;background:#fff0dc;font-size:9.6px;line-height:1.3}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-cuidados h6{font-size:13px;margin:0 0 4px}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-cuidados ul{padding-left:17px;margin:0}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-gradiente-cuidados li{margin-bottom:3px;font-size:11.52px}
.obs-layout-global[data-obs-delineamento=gradiente] .form-group{margin-bottom:6px!important}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-card-interno{padding:10px!important;margin-bottom:8px!important}
.obs-layout-global[data-obs-delineamento=gradiente] .obs-card-interno h5{margin-bottom:8px!important}
.obs-layout-global[data-obs-delineamento=gradiente] .shiny-input-container{width:100%!important}
"))),
            obs_planejamento_colunas_ui(
            shiny::div(class = "obs-gradiente-tipo",
              shiny::selectInput(ns("tipo_gradiente"), "Tipo de estudo de gradiente:",
                choices = stats::setNames(names(variantes_gradiente()), vapply(variantes_gradiente(), function(v) v$rotulo, character(1))), selected = "continuo", selectize = FALSE),
              shiny::conditionalPanel(sprintf("input['%s'] == 'continuo'", ns("tipo_gradiente")),
                shiny::a(href = "gradiente-continuo-hierarquia-espaco.webp", target = "_blank", rel = "noopener",
                  shiny::tags$img(class = "obs-gradiente-hierarquia", src = "gradiente-continuo-hierarquia-espaco.webp",
                    alt = "Hierarquia no espaço: estações distribuídas pelo gradiente de salinidade e subamostras dentro de cada estação."))),
              shiny::conditionalPanel(sprintf("input['%s'] == 'faixas'", ns("tipo_gradiente")),
                shiny::a(href = "gradiente-faixas-hierarquia-espaco.webp", target = "_blank", rel = "noopener",
                  shiny::tags$img(class = "obs-gradiente-hierarquia", src = "gradiente-faixas-hierarquia-espaco.webp",
                    alt = "Gradiente em faixas: doze gaiolas distribuídas entre superfície, meia-água e fundo, com profundidade exata por UA, três peixes como subamostras e análise por curva."))),
              shiny::conditionalPanel(sprintf("input['%s'] == 'categoria'", ns("tipo_gradiente")),
                class = "obs-categoria-esquerda",
                shiny::a(class = "obs-categoria-imagem", href = "gradiente-categoria-tipo-original.webp", target = "_blank", rel = "noopener",
                  shiny::tags$img(src = "gradiente-categoria-tipo.webp", width = 1448, height = 1086,
                    alt = "Mesmo gradiente contínuo amostrado em dois grupos, com comparação das curvas de resposta e ampliação de uma unidade amostral com três subamostras.")),
                shiny::div(class = "obs-categoria-exemplos",
                  shiny::h6("Exemplos de categorias"),
                  shiny::tags$ul(
                    shiny::tags$li(shiny::strong("Tipos de ambiente: "), "A = áreas com vegetação; B = áreas sem vegetação. X = salinidade; Y = abundância de peixes."),
                    shiny::tags$li(shiny::strong("Espécies: "), "A = ostras; B = mexilhões. X = profundidade; Y = crescimento.")),
                  shiny::p("As duas setas representam o mesmo X, medido nas UAs de cada grupo; compare as respostas no trecho compartilhado."))),
              shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
                class = "obs-dois-esquerda",
                shiny::div(class = "obs-dois-imagem",
                  shiny::tags$img(src = "gradiente-dois-unidades.webp", width = 1536, height = 1024,
                    alt = "Dois gradientes medidos nas mesmas unidades amostrais: X1, salinidade; X2, profundidade; Y, abundância; com ampliação de uma unidade e suas subamostras.")),
                shiny::div(class = "obs-dois-legenda", role = "list", `aria-label` = "Legenda da figura",
                  shiny::span(role = "listitem", shiny::span(class = "obs-dois-simbolo obs-dois-ua", `aria-hidden` = "true"), "Unidade amostral (UA)"),
                  shiny::span(role = "listitem", shiny::span(class = "obs-dois-simbolo obs-dois-sub", `aria-hidden` = "true"), "Subamostra"),
                  shiny::span(role = "listitem", shiny::span(class = "obs-dois-simbolo obs-dois-y", `aria-hidden` = "true"), "Variação ilustrativa da resposta Y")),
                shiny::div(class = "obs-dois-leitura",
                  shiny::strong("Como ler a figura"),
                  shiny::p("Cada ponto representa uma UA com um par de valores X1–X2 e uma resposta Y. Os dois painéis mostram as mesmas unidades; o painel da direita acrescenta uma superfície ilustrativa de resposta.")),
                shiny::p(class = "obs-dois-nota", "Exemplo ilustrativo: as cores não representam resultados observados."))),
            shiny::div(class = "obs-gradiente-tipo-direita",
            shiny::conditionalPanel(sprintf("input['%s'] == 'continuo'", ns("tipo_gradiente")),
              shiny::a(href = "gradiente-continuo-hierarquia-tempo.webp", target = "_blank", rel = "noopener",
                shiny::tags$img(class = "obs-gradiente-hierarquia", src = "gradiente-continuo-hierarquia-tempo.webp",
                  alt = "Hierarquia no tempo: uma única campanha, com um registro por estação; as demais campanhas não são realizadas."))),
            shiny::conditionalPanel(sprintf("input['%s'] == 'faixas'", ns("tipo_gradiente")),
              shiny::a(href = "gradiente-faixas-hierarquia-tempo.webp", target = "_blank", rel = "noopener",
                shiny::tags$img(class = "obs-gradiente-hierarquia", src = "gradiente-faixas-hierarquia-tempo.webp",
                  alt = "Hierarquia no tempo do gradiente em faixas: doze gaiolas em uma única campanha, com profundidade exata por UA e subamostras de peixes resumidas pela média."))),
            shiny::conditionalPanel(sprintf("input['%s'] == 'dois_eixos'", ns("tipo_gradiente")),
              class = "obs-dois-direita",
              shiny::div(class = "obs-dois-bloco obs-dois-funciona",
                shiny::h6("Como funciona"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Duas variáveis explicativas contínuas: "), "X1 e X2 são medidas em cada unidade amostral."),
                  shiny::tags$li(shiny::strong("Uma resposta de interesse: "), "Y pode ser abundância, biomassa ou outra variável medida nas mesmas unidades."),
                  shiny::tags$li(shiny::strong("Combinações de valores: "), "os eixos representam variáveis, não necessariamente posições geográficas. Locais diferentes podem apresentar valores semelhantes de X1 e X2."))),
              shiny::div(class = "obs-dois-bloco obs-dois-planejar",
                shiny::h6("Como planejar"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Cubra combinações variadas: "), "no exemplo, inclua águas rasas e profundas em diferentes salinidades, quando essas combinações existirem."),
                  shiny::tags$li(shiny::strong("Verifique a relação entre os gradientes: "), "use informações prévias ou dados piloto para avaliar se X1 e X2 variam juntos."),
                  shiny::tags$li(shiny::strong("Preserve a identificação: "), "registre a UA, suas subamostras e, quando houver, o local e a campanha."))),
              shiny::div(class = "obs-dois-bloco obs-dois-cuidados",
                shiny::h6("Cuidados na interpretação"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Gradientes que variam juntos: "), "uma forte correlação entre X1 e X2 pode dificultar a separação de suas associações com Y."),
                  shiny::tags$li(shiny::strong("Dependência entre observações: "), "subamostras não aumentam o número de UAs independentes; considere também a estrutura entre locais e visitas."),
                  shiny::tags$li(shiny::strong("Associação não demonstra causalidade: "), "interprete os resultados conforme o planejamento e as condições do estudo.")),
                shiny::p(class = "obs-dois-pergunta", shiny::strong("Pergunta central: "),
                  "como Y varia com X1 e X2? A associação com um gradiente muda conforme o outro?"))),
            shiny::conditionalPanel(sprintf("input['%s'] == 'categoria'", ns("tipo_gradiente")),
              class = "obs-categoria-direita",
              shiny::div(class = "obs-categoria-bloco obs-categoria-funciona",
                shiny::h6(shiny::icon("circle-info"), " Como funciona"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Um gradiente contínuo e um fator categórico: "), "X varia dentro de cada grupo; as categorias identificam grupos preexistentes, como espécies ou tipos de ambiente."),
                  shiny::tags$li(shiny::strong("Unidades próprias de cada grupo: "), "cada UA pertence a um grupo e possui seu valor medido de X e sua resposta Y."),
                  shiny::tags$li(shiny::strong("Comparação das relações: "), "investigue se os grupos apresentam diferenças no nível da resposta, na inclinação ou na forma da curva ao longo de X.")),
                shiny::p(class = "obs-categoria-destaque", "Aqui, as categorias identificam grupos; não são faixas criadas ao dividir X.")),
              shiny::div(class = "obs-categoria-bloco obs-categoria-planejar",
                shiny::h6(shiny::icon("compass-drafting"), " Como planejar"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Busque cobertura comparável: "), "distribua UAs ao longo do gradiente em cada grupo, procurando uma faixa de X compartilhada entre eles."),
                  shiny::tags$li(shiny::strong("Inícios e finais podem diferir: "), "os grupos não precisam ter exatamente os mesmos limites. Para comparação direta, priorize o trecho de X coberto pelos grupos."),
                  shiny::tags$li(shiny::strong("Registre valores reais: "), "meça X em cada UA e preserve a identificação de grupo, local, campanha e subamostras, quando existirem.")),
                shiny::p(class = "obs-categoria-destaque", "Se o número de UAs variar entre grupos, o total é a soma das UAs de todos os grupos.")),
              shiny::div(class = "obs-categoria-bloco obs-categoria-cuidados",
                shiny::h6(shiny::icon("triangle-exclamation"), " Cuidados na interpretação"),
                shiny::tags$ul(
                  shiny::tags$li(shiny::strong("Evite extrapolação: "), "fora do trecho compartilhado de X, diferenças entre curvas dependem de previsões do modelo sem cobertura equivalente dos grupos."),
                  shiny::tags$li(shiny::strong("Escolha um modelo coerente: "), "em um modelo linear com X × grupo, a interação avalia diferenças de inclinação. Se a relação faz curva, compare os grupos com cuidado: a interação das retas não basta."),
                  shiny::tags$li(shiny::strong("Preserve a independência: "), "subamostras da mesma UA não aumentam o número de UAs independentes. Considere dependência entre locais ou visitas quando o desenho exigir.")),
                shiny::p(class = "obs-categoria-pergunta", shiny::strong("Pergunta central: "),
                  "a relação entre X e Y muda entre os grupos? Associação não demonstra causalidade."))),
            shiny::conditionalPanel(sprintf("input['%s'] != 'dois_eixos' && input['%s'] != 'categoria'", ns("tipo_gradiente"), ns("tipo_gradiente")),
              shiny::div(class = "obs-gradiente-cuidados",
                shiny::h6("Cuidados"),
                shiny::uiOutput(ns("gradiente_tipo_cuidados")))))))

          else if (identical(tipo_resolvido, "longitudinal")) longitudinal_tipo_ui(ns)
          else obs_apresentacao_ui(tipo_resolvido, definicao),
          shiny::uiOutput(ns("planejamento_atual")))),

      # Definições: subabas próprias no impacto, transversal e gradiente.
      bslib::nav_panel("Definições", icon = shiny::icon("compass-drafting"),
        if (tipo_resolvido == "gradiente") bslib::navset_tab(id = ns("definicoes_gradiente"),
          bslib::nav_panel("Eixos e unidades amostrais", pergunta_gradiente),
          bslib::nav_panel("Plano de Coletas e Medições", protocolo_gradiente)) else if (tipo_resolvido == "impacto") obs_abas_ui(id = ns("definicoes_impacto"),
          bslib::nav_panel("Pergunta e locais", value = "Pergunta, sítios e respostas", definicoes_conteudo),
          bslib::nav_panel("Sítios e subamostras", value = "Escalas de amostragem", escalas_impacto),
          bslib::nav_panel("Campanhas e medições", value = "Protocolo e calendário", protocolo_impacto)) else if (tipo_resolvido == "transversal_comparativo") bslib::navset_tab(id = ns("definicoes_transversal"),
          bslib::nav_panel("Grupos e Quantidades", pergunta_transversal, value = "grupos_quantidades"),
          bslib::nav_panel("Plano de Coletas e Medições", protocolo_transversal, value = "Protocolo e amostragem")) else if (tipo_resolvido == "longitudinal") bslib::navset_tab(id = ns("definicoes_longitudinal"),
          bslib::nav_panel("Grupos e Quantidades", pergunta_longitudinal, value = "Pergunta, grupos e respostas"),
          bslib::nav_panel("Momentos e unidade", momentos_longitudinal),
          bslib::nav_panel("Plano de Coletas e Medições", protocolo_longitudinal, value = "Protocolo de coleta")) else definicoes_conteudo),

      if (tipo_resolvido == "transversal_comparativo") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        obs_area_ampla_ui(
          shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_categorias'", ns("tipo_transversal")),
            bslib::navset_tab(id = ns("desenho_sitios_abas"),
              bslib::nav_panel("Hierarquia das unidades", value = "hierarquia",
                shiny::div("data-planejamento-layout" = "amplo",
                  shiny::uiOutput(ns("desenho_sitios_hierarquia")))),
              bslib::nav_panel("Quadro ilustrado", value = "quadro",
                shiny::div("data-planejamento-layout" = "amplo",
                  shiny::uiOutput(ns("desenho_sitios_quadro")))))),
          shiny::conditionalPanel(sprintf("input['%s'] != 'sitios_categorias'", ns("tipo_transversal")),
            obs_planejamento_colunas_ui(
              obs_bloco_ui("Organização das unidades", shiny::uiOutput(ns("esquema_transversal_ui"))),
              obs_bloco_ui("Como ler o desenho",
                shiny::conditionalPanel(sprintf("input['%s'] == 'um_fator'", ns("tipo_transversal")),
                  shiny::uiOutput(ns("descricao_desenho_um_fator"))),
                shiny::conditionalPanel(sprintf("input['%s'] != 'um_fator'", ns("tipo_transversal")),
                  shiny::p("Confira como os grupos se dividem em UAs. A composição mostra um item ou uma mistura física; as contagens completas ficam na coleta.")),
                shiny::uiOutput(ns("resumo_desenho_layout")),
                shiny::conditionalPanel(sprintf("input['%s'] != 'um_fator'", ns("tipo_transversal")),
                  shiny::p("Cada seta que sai de um grupo representa uma unidade amostral. Mostram-se até 5 UAs por grupo; a ficha preserva os totais."),
                  shiny::p("O detalhe representa itens internos: pontilhados são subamostras medidas separadamente; itens misturados fisicamente formam pool. As contagens não demonstram independência nem causalidade."))))))),
      if (tipo_resolvido == "impacto") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        obs_area_ampla_ui(
          bslib::navset_tab(
            bslib::nav_panel("Hierarquia no espaço", value = "espaco",
              shiny::div(`data-planejamento-layout` = "amplo",
                shiny::uiOutput(ns("impacto_desenho_editavel")))),
            bslib::nav_panel("Hierarquia no tempo", value = "tempo",
              shiny::div(`data-planejamento-layout` = "amplo",
                shiny::uiOutput(ns("impacto_desenho_tempo")),
                shiny::conditionalPanel(sprintf("input['%s'] == 'ba' && input['%s'] == 'embarcacoes'", ns("tipo_impacto"), ns("impacto_ba_estrutura")),
                  shiny::uiOutput(ns("desenho_impacto_leitura")))))))),
      if (tipo_resolvido == "gradiente") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        obs_area_ampla_ui(
          bslib::navset_tab(id = ns("desenho_gradiente_abas"),
            bslib::nav_panel("Hierarquia no espaço", value = "espaco",
              shiny::div("data-planejamento-layout" = "amplo",
                shiny::uiOutput(ns("gradiente_desenho_espaco")))),
            bslib::nav_panel("Hierarquia no tempo", value = "tempo",
              shiny::div("data-planejamento-layout" = "amplo",
                shiny::uiOutput(ns("gradiente_desenho_tempo_resumo")),
                shiny::uiOutput(ns("gradiente_desenho_tempo"))))))),
      if (tipo_resolvido == "longitudinal") bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        obs_area_ampla_ui(
          bslib::navset_tab(id = ns("desenho_longitudinal_abas"),
            bslib::nav_panel("Hierarquia no espaço", value = "espaco",
              shiny::div(`data-planejamento-layout` = "amplo",
                shiny::uiOutput(ns("longitudinal_desenho_espaco")))),
            bslib::nav_panel("Hierarquia no tempo", value = "tempo",
              shiny::div(`data-planejamento-layout` = "amplo",
                shiny::h5("Hierarquia no tempo"),
                shiny::uiOutput(ns("longitudinal_desenho_tempo_resumo")),
                DT::DTOutput(ns("longitudinal_desenho_tempo"))))))),
      if (!tipo_resolvido %in% c("transversal_comparativo", "impacto", "gradiente", "longitudinal")) bslib::nav_panel(
        "Desenho", icon = shiny::icon("diagram-project"),
        obs_area_ampla_ui(
          obs_planejamento_colunas_ui(
          obs_bloco_ui("Organização das unidades",
            if (tipo_resolvido == "impacto") shiny::tagList(
              shiny::uiOutput(ns("impacto_desenho_editavel"))) else
              shiny::plotOutput(ns("desenho_observacional"), height = "430px")),
          obs_bloco_ui("Como ler o desenho",
          shiny::p(if (tipo_resolvido == "longitudinal") "Leia da esquerda para a direita: os grupos mantêm as mesmas UAs nas visitas. A parte inferior mostra como as medidas dentro da UA viram um registro na coleta." else if (tipo_resolvido == "gradiente") "Leia da menor para a maior posição do gradiente. A parte inferior mostra como medir o eixo e a resposta e registrar uma linha por unidade." else if (tipo_resolvido == "impacto") shiny::uiOutput(ns("desenho_impacto_leitura"), inline = TRUE) else definicao$eixo),
          if (tipo_resolvido != "longitudinal") shiny::p(class = "small text-muted", definicao$alerta),
          if (tipo_resolvido == "gradiente") shiny::conditionalPanel(sprintf("input['%s'] != 'faixas'", ns("tipo_gradiente")), shiny::p(class = "small text-muted",
            "Os pontos respeitam os intervalos dos valores planejados. Para distância, isso representa escala espacial; para salinidade ou concentração, representa a escala da variável. Os cartões são deslocados para continuar legíveis.")),
          shiny::uiOutput(ns("resumo_desenho_layout")),
          if (tipo_resolvido == "longitudinal") shiny::div(class = "alert alert-light border small mt-2",
            shiny::tags$b("Qual nível está sendo replicado? "),
            "Várias UAs de cultivo em um rio permitem estudar a variação dentro daquele rio; elas não são vários rios. Para comparar categorias ambientais, planeje vários ambientes por categoria. O espaçamento e a dependência entre UAs precisam ser justificados em campo."))))),
      # ABA 2: FICHA DO DELINEAMENTO (TABELA TIDY COMPLETA + BOTÕES DE EXPORTAÇÃO ABAIXO)
      # Sem botão de vínculo com as análises: os dados serão importados depois da
      # coleta e a estrutura da tabela pode mudar até lá.
      bslib::nav_panel(if (tipo_resolvido %in% c("impacto", "transversal_comparativo", "longitudinal", "gradiente")) "Tabelas de coleta" else "Ficha do delineamento",
        value = "Ficha do delineamento", icon = shiny::icon("table"),
        obs_area_ampla_ui(
          shiny::div(class = "d-flex justify-content-between align-items-center mb-2",
            shiny::h5(class = "fw-bold text-primary mb-0", shiny::icon("table"),
              if (tipo_resolvido == "longitudinal") " Planilhas do delineamento" else if (tipo_resolvido == "transversal_comparativo") " Planilha de coleta" else " Planilha Tidy Completa de Coleta"),
            shiny::uiOutput(ns("badge_total_uas"))
          ),
          if (tipo_resolvido == "impacto") {
            bslib::navset_tab(id = ns("planilhas_impacto"),
              bslib::nav_panel("Coleta", shiny::uiOutput(ns("impacto_coleta_leitura")), DT::DTOutput(ns("tabela_tidy_coleta"))),
              bslib::nav_panel("Sítio × campanha",shiny::p("Modelo para resumo após a coleta. Quantidades utilizadas e resultados ficam vazios; escolha o resumo adequado à resposta e preserve os dados brutos."),DT::DTOutput(ns("impacto_sitio_campanha"))),
              bslib::nav_panel("Cadastro", value="Sítios e ambientes", shiny::p("Local é o código I1/C1…; Nome do local conserva a identificação completa. Cada Site aparece uma vez, com suas características e a quantidade prevista de subamostras."),DT::DTOutput(ns("sitios_impacto"))),
              bslib::nav_panel("Campanhas",shiny::p("Uma linha por campanha quando o calendário é compartilhado. Local aparece apenas quando os vínculos ou datas diferem entre locais. Data prev. é a data planejada."), DT::DTOutput(ns("campanhas_impacto"))),
              bslib::nav_panel("Réplicas analíticas", shiny::p("Valores originais de bancada vinculados à observação de campo; não são novos locais nem registros independentes de campo."), DT::DTOutput(ns("replicas_analiticas_impacto"))),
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
                  "Cadastro das mesmas UAs: códigos, identificação, sítios, entrada, coorte e cronogramas individuais. Edite na linha de identificação em Grupos e Quantidades. Códigos de outras variantes permanecem guardados."),
                DT::DTOutput(ns("unidades_longitudinal"))),
              bslib::nav_panel("Calendário previsto",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "Calendário por UA e ocasião: data de entrada, dias previstos e datas previstas ou realizadas. O tempo efetivo resulta da data realizada menos a entrada da própria UA."),
                DT::DTOutput(ns("calendario_longitudinal"))),
              bslib::nav_panel("Orientações",
                shiny::p(class = "small text-muted mt-3 mb-2",
                  "As mesmas orientações da aba orientacoes do Excel: decisões do planejamento, descrição das colunas e cuidados no acompanhamento."),
                DT::DTOutput(ns("orientacoes_longitudinal"))))
          } else if (tipo_resolvido == "gradiente") {
            bslib::navset_tab(id = ns("planilhas_gradiente"),
              bslib::nav_panel("Coleta",
                shiny::p(class = "small text-muted mt-3", "Uma linha por unidade (estação ou UA) em uma campanha. Nas estações, substitua o valor previsto pelo medido e preserve a previsão na aba de unidades. Respostas não obtidas ficam vazias, com motivo em observacoes."),
                DT::DTOutput(ns("tabela_tidy_coleta"))),
              bslib::nav_panel("Subamostras",
                shiny::p("Medidas separadas vinculadas à UA e à campanha, quando previstas. Sem mistura física; a tabela Coleta recebe o resumo por UA."),
                shiny::conditionalPanel(sprintf("input['%s'] == 'Subamostras resumidas por estação'", ns("gradiente_subamostras")), DT::DTOutput(ns("tabela_subamostras_planejadas")))),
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
              DT::DTOutput(ns("tabela_tidy_coleta")),
              shiny::conditionalPanel(sprintf("input['%s'] && input['%s'] == 'subamostras'", ns("amostras_compostas"), ns("composicao_ua")),
                shiny::h5("Medidas individuais das subamostras"),
                shiny::p("Uma linha por subamostra, com a identificação da UA. Preserve os valores individuais; a tabela acima recebe o resumo adequado por UA."),
                DT::DTOutput(ns("tabela_subamostras_planejadas"))))
          }
        )
      ),

      if (tipo_resolvido == "longitudinal") bslib::nav_panel(
        "Metodologia", icon = shiny::icon("file-lines"),
        bslib::navset_tab(id = ns("metodologia_longitudinal"),
          bslib::nav_panel("Texto metodológico", metodologia_longitudinal, value = "Metodologia"),
          bslib::nav_panel("Modelos e cuidados", modelos_longitudinal, value = "Modelo e cuidados"))),
      if (tipo_resolvido == "gradiente") bslib::nav_panel(
        "Metodologia", icon = shiny::icon("file-lines"),
        bslib::navset_tab(id = ns("metodologia_gradiente"),
          bslib::nav_panel("Texto metodológico", metodologia_gradiente, value = "Metodologia"),
          bslib::nav_panel("Modelos e cuidados", modelos_gradiente, value = "Modelo e cuidados"))),
      if (tipo_resolvido == "impacto") bslib::nav_panel(
        "Metodologia", icon = shiny::icon("file-lines"),
        obs_abas_ui(id = ns("metodologia_impacto"),
          bslib::nav_panel("Texto metodológico", metodologia_impacto, value = "Metodologia"),
          bslib::nav_panel("Modelo e cuidados", modelos_impacto))),
      if (tipo_resolvido == "transversal_comparativo") bslib::nav_panel(
        "Metodologia", icon = shiny::icon("paragraph"),
        bslib::navset_tab(id = ns("metodologia_transversal"),
          bslib::nav_panel("Texto metodológico", metodologia_transversal, value = "texto_metodologico"),
          bslib::nav_panel("Modelo e cuidados", modelos_transversal))),

      # Metodologia das rotas legadas permanece separada.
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
          obs_planejamento_colunas_ui(
          shiny::div(shiny::h5("Resumo do planejamento"),
          shiny::uiOutput(ns("resumo_observacional_intro")),
          shiny::uiOutput(ns("resumo_impacto_indicadores")),
          shiny::uiOutput(ns("impacto_resumo_distribuicao")),
          shiny::div(class = "obs-impacto-tabela-scroll", tabindex = "0", role = "region",
            `aria-label` = "Distribuição da coleta",
            shiny::tableOutput(ns("resumo_observacional_tabela"))),
          shiny::uiOutput(ns("impacto_resumo_limite"))),
          shiny::div(
          obs_bloco_ui("Pendências para revisão", shiny::uiOutput(ns("pendencias_impacto_resumo"))),
          shiny::div(class = "obs-impacto-exportacoes",
            shiny::downloadButton(ns("baixar_planilha"), "Planilha Excel (.xlsx)", class = "btn-success"),
            shiny::downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)", class = "btn-primary")))))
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
          shiny::div(class = "obs-resumo-transversal-grade obs-duas-colunas",
            shiny::div(class = "obs-resumo-coluna obs-painel-coluna",
              shiny::h4(class = "obs-coluna-titulo", "Revise o planejamento"),
              obs_bloco_ui(obs_passo_titulo_ui(1, "Resumo do planejamento"),
                shiny::uiOutput(ns("resumo_transversal_intro"))),
              obs_bloco_ui(obs_passo_titulo_ui(2, "Pendências para revisão"),
                shiny::uiOutput(ns("pendencias_transversal_resumo")))),
            shiny::div(class = "obs-resumo-coluna obs-painel-coluna",
              shiny::h4(class = "obs-coluna-titulo", "Confira e salve"),
              obs_bloco_ui(obs_passo_titulo_ui(3, "Distribuição da amostra"),
                shiny::div(class = "obs-resumo-tabela", shiny::tableOutput(ns("resumo_transversal_tabela")))),
              obs_bloco_ui(obs_passo_titulo_ui(4, "Baixar arquivos"),
                shiny::div(class = "obs-resumo-downloads",
                  shiny::downloadButton(ns("baixar_planilha"), "Planilha Excel (.xlsx)", class = "btn-success"),
                  shiny::downloadButton(ns("baixar_relatorio"), "Relatório Word (.docx)", class = "btn-primary")),
                shiny::p(class = "obs-nota mb-0", "Excel: coleta e orientações. Word: metodologia, desenho e prévia da coleta."))))
        )),
      bslib::nav_panel("Conceitos de apoio", value = "conceitos_apoio", icon = shiny::icon("book-open"),
        bslib::card_body(fillable = FALSE, conceitos_planejamento_apoio_ui("observacional")))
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

    tipo_longitudinal <- shiny::reactive({
      v <- ou_vazio(input$tipo_longitudinal, "um_fator")
      if (!v %in% names(variantes_longitudinal())) "um_fator" else v
    })
    # Os exemplos acompanham a variante; valores editados não são substituídos.
    shiny::observeEvent(input$tipo_longitudinal, {
      if (tipo_resolvido != "longitudinal") return()
      v <- tipo_longitudinal(); sitios <- identical(v, "sitios_identificados")
      cultivo <- identical(v, "entrada_escalonada")
      shiny::updateTextInput(session, "fator_nome", label = if (sitios || cultivo) "Fator de comparação:" else "Nome do fator ou categoria:",
        placeholder = if (cultivo) "Ex.: Sistema de cultivo" else if (sitios) "Ex.: influência do rio" else "Ex.: espécie, sexo, local")
      shiny::updateTextInput(session, "fator_niveis", label = if (sitios || cultivo) "Categorias do fator (separe por vírgula):" else "Níveis ou grupos (separados por vírgula):",
        placeholder = if (cultivo) "Ex.: Viveiro escavado, Tanque-rede" else if (sitios) "Ex.: Com influência do rio, Sem influência do rio" else "Ex.: Grupo A, Grupo B")
      ajustes <- longitudinal_ajustes_exemplo(v, shiny::reactiveValuesToList(input))
      for (id in names(ajustes)) {
        if (id == "data_inicial") shiny::updateDateInput(session, id, value = ajustes[[id]])
        else if (id == "n_medidas") shiny::updateNumericInput(session, id, value = ajustes[[id]])
        else shiny::updateTextInput(session, id, value = ajustes[[id]])
      }
      # Cadastro do exemplo separado das outras variantes; não substitui um cadastro próprio.
      if (cultivo && !long_cultivo_exemplo_iniciado()) {
        if (!nzchar(long_cadastro_texto()) &&
            all(c("fator_nome", "fator_niveis", "long_quantidades", "momentos", "data_inicial") %in% names(ajustes)) &&
            !nzchar(long_reais_texto())) long_cadastro_texto(longitudinal_cadastro_exemplo_cultivo())
        long_cultivo_exemplo_iniciado(TRUE)
      }
      shiny::updateTextInput(session, "unidade_item", placeholder = if (cultivo) "Ex.: Lote de peixes" else "Peixe inteiro, lanterna, lote…")
      shiny::updateTextInput(session, "long_instrumento", placeholder = if (cultivo) "Ex.: balança para biometria dos peixes" else "Método ou instrumento de medição")
      shiny::updateTextAreaInput(session, "procedimentos_coleta", placeholder = if (cultivo)
        "Descreva a biometria dos peixes por lote aos 0, 30, 60 e 90 dias desde o povoamento e o manejo entre visitas." else
        "Descreva identificação permanente, biometria, horário, maré e protocolo entre visitas.")
    }, ignoreNULL = TRUE)
    long_sub_config <- shiny::reactive(longitudinal_subamostras_config(
      quantidade = ou_vazio(input$n_medidas, 1), tipo = ou_vazio(input$long_sub_natureza, "individuo"),
      descricao = ou_vazio(input$long_sub_descricao, ""), acompanhamento = ou_vazio(input$long_sub_tipo, "novas"),
      analises = ou_vazio(input$long_analises_amostra, 1)))
    # Compatibilidade: a antiga opção analítica não cria subamostras de campo fictícias.
    shiny::observeEvent(input$long_sub_tipo, {
      if (identical(input$long_sub_tipo, "analiticas")) {
        c <- long_sub_config()
        shiny::updateNumericInput(session, "long_analises_amostra", value = c$analises_por_amostra)
        shiny::updateNumericInput(session, "n_medidas", value = 0)
        shiny::updateSelectInput(session, "long_sub_tipo", selected = "novas")
      }
    }, ignoreNULL = TRUE)
    output$long_sub_orientacao <- shiny::renderUI({
      c <- long_sub_config()
      if (c$quantidade == 0) return(NULL)
      if (c$tipo == "outro" && !nzchar(c$descricao)) return(shiny::p(class = "long-sub-nota", "Especifique a subamostra no campo abaixo do tipo."))
      shiny::p(class = "long-sub-nota", if (c$acompanhamento == "persistentes")
        "Mantenha um código para cada subamostra e reencontre a mesma nas ocasiões seguintes." else
        "Selecione novas subamostras dentro da mesma UA em cada ocasião.")
    })
    long_cadastro_geral <- shiny::reactiveVal("")
    long_cadastro_cultivo <- shiny::reactiveVal("")
    long_cultivo_exemplo_iniciado <- shiny::reactiveVal(FALSE)
    long_cadastro_texto <- function(valor) {
      cadastro <- if (tipo_longitudinal() == "entrada_escalonada") long_cadastro_cultivo else long_cadastro_geral
      if (missing(valor)) cadastro() else cadastro(valor)
    }
    long_reais_texto <- shiny::reactiveVal("")
    # A tabela é a edição visível; o texto legado preserva a leitura de cadastros anteriores.
    long_sitios_origem <- shiny::reactive({
      longitudinal_montar_plano(grupos_lista(), rep(1L, length(grupos_lista())), ou_vazio(input$long_sitios, ""),
        long_cadastro_texto(), "sitios_identificados", momentos_lista(),
        as.character(ou_vazio(input$data_inicial, "2027-02-01")), ou_vazio(input$long_modo_tempo, "dias"),
        ou_vazio(input$long_datas_comuns, ""), subamostras = 0L)
    })
    long_valor <- function(id, padrao) ou_vazio(input[[id]], padrao)
    long_tabela_sitios <- shiny::reactive({
      p <- long_sitios_origem(); grupos <- grupos_lista()
      do.call(rbind, lapply(seq_along(grupos), function(i) {
        u <- p$unidades[p$unidades$grupo == grupos[i], , drop = FALSE]; sitios <- unique(u$sitio)
        n <- long_valor(paste0("long_tab_ns_", i), length(sitios))
        shiny::validate(shiny::need(is.finite(n) && n >= 1 && n <= 50 && n == floor(n), "Informe de 1 a 50 sítios por categoria."))
        uas_padrao <- long_valor(paste0("long_tab_uas_", i), sum(u$sitio == sitios[1]))
        oc_padrao <- long_valor(paste0("long_tab_oc_", i), length(strsplit(u$tempos[1], ",", fixed = TRUE)[[1]]))
        do.call(rbind, lapply(seq_len(n), function(j) {
          nome <- if (j <= length(sitios)) sitios[j] else paste0("S", i, "-", j)
          ua <- if (j <= length(sitios)) sum(u$sitio == nome) else uas_padrao
          no <- if (j <= length(sitios)) length(strsplit(u$tempos[match(nome,u$sitio)], ",", fixed = TRUE)[[1]]) else oc_padrao
          data.frame(categoria = i, sitio = trimws(long_valor(paste0("long_tab_nome_", i, "_", j), nome)),
            uas = long_valor(paste0("long_tab_uas_", i, "_", j), ua),
            ocasioes = long_valor(paste0("long_tab_oc_", i, "_", j), no), stringsAsFactors = FALSE)
        }))
      }))
    })
    long_padroes_anteriores <- shiny::reactiveVal(list())
    shiny::observe({
      if (tipo_longitudinal() != "sitios_identificados") return()
      grupos <- grupos_lista(); anteriores <- shiny::isolate(long_padroes_anteriores()); atuais <- list()
      for (i in seq_along(grupos)) for (campo in c("uas", "oc")) {
        id <- paste0("long_tab_", campo, "_", i); valor <- input[[id]]
        atuais[[id]] <- valor
        if (!is.null(valor) && !is.null(anteriores[[id]]) && !identical(valor, anteriores[[id]])) {
          n <- shiny::isolate(input[[paste0("long_tab_ns_", i)]])
          if (!is.null(n) && is.finite(n) && n >= 1 && n <= 50)
            for (j in seq_len(n)) shiny::updateNumericInput(session, paste0(id, "_", j), value = valor)
        }
      }
      long_padroes_anteriores(atuais)
    })
    long_plano_previsto <- shiny::reactive({
      grupos <- grupos_lista()
      qtxt <- input$long_quantidades
      q <- if (is.null(qtxt)) rep(n_longitudinal(), length(grupos)) else
        suppressWarnings(as.numeric(trimws(strsplit(qtxt, ",", fixed = TRUE)[[1]])))
      if (tipo_longitudinal() == "sitios_identificados") q <- rep(1L, length(grupos))
      tabela <- if (tipo_longitudinal() == "sitios_identificados" && !is.null(input$long_tab_ns_1)) long_tabela_sitios() else NULL
      sitios_texto <- if (is.null(tabela)) ou_vazio(input$long_sitios, "") else paste(tabela$categoria, tabela$sitio, tabela$uas, sep = ";", collapse = "\n")
      ocasioes <- if (is.null(tabela)) NULL else stats::setNames(tabela$ocasioes, tabela$sitio)
      longitudinal_montar_plano(grupos, q, sitios_texto,
        long_cadastro_texto(), tipo_longitudinal(), momentos_lista(),
        as.character(ou_vazio(input$data_inicial, "2027-02-01")),
        ou_vazio(input$long_modo_tempo, "dias"), ou_vazio(input$long_datas_comuns, ""),
        "", long_sub_config()$quantidade, ocasioes_por_sitio = ocasioes)
    })
    long_plano <- shiny::reactive(longitudinal_aplicar_datas_realizadas(long_plano_previsto(), long_reais_texto()))
    long_datas_tabela_dados <- shiny::reactive({
      p <- long_plano(); d <- p$coleta
      rotulos <- longitudinal_rotulos_desenho(p$unidades)
      idx <- match(d$ua_id, rotulos$ua_id)
      data.frame("UA" = paste(rotulos$grupo[idx], rotulos$unidade[idx], sep = "-"),
        "Ocasião" = d$momento, "Data prevista" = d$data_prevista, "Data realizada" = d$data_real,
        check.names = FALSE, stringsAsFactors = FALSE)
    })
    long_identificacao_erro <- shiny::reactiveVal(NULL)
    output$long_identificacao_erro <- shiny::renderUI({
      if (!is.null(long_identificacao_erro())) shiny::p(class = "small text-danger", long_identificacao_erro())
    })
    output$long_identificacao_compacta <- shiny::renderUI({
      u <- long_plano_previsto()$unidades
      r <- longitudinal_rotulos_desenho(u)
      atual <- shiny::isolate(input$long_ua_selecionada)
      if (is.null(atual) || !atual %in% u$codigo) atual <- u$codigo[1]
      shiny::tagList(
        shiny::selectInput(ns("long_ua_selecionada"), "Unidade a identificar:",
          stats::setNames(u$codigo, paste(r$grupo, r$unidade, u$grupo, sep = " · ")), selected = atual),
        shiny::uiOutput(ns("long_ua_linha")))
    })
    output$long_ua_linha <- shiny::renderUI({
      u <- long_plano_previsto()$unidades
      codigo <- ou_vazio(input$long_ua_selecionada, u$codigo[1])
      shiny::req(codigo %in% u$codigo)
      ua <- u[match(codigo, u$codigo), ]; escalonada <- tipo_longitudinal() == "entrada_escalonada"
      shiny::tagList(
        shiny::tags$table(class = "table table-sm long-identificacao-linha",
          `data-long-ua-codigo` = codigo, `data-long-ua-variante` = tipo_longitudinal(),
          `data-long-ua-prefixo` = ns(""),
          shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Identificação"),
            if (escalonada) shiny::tagList(shiny::tags$th("Entrada"), shiny::tags$th("Coorte")))),
          shiny::tags$tbody(shiny::tags$tr(
            shiny::tags$td(shiny::textInput(ns("long_ua_nome"), "Identificação da UA", ua$ua_id)),
            if (escalonada) shiny::tagList(
              shiny::tags$td(shiny::dateInput(ns("long_ua_entrada"), "Entrada da UA", ua$data_entrada, format = "dd/mm/yyyy", language = "pt-BR")),
              shiny::tags$td(shiny::textInput(ns("long_ua_coorte"), "Coorte da UA", ua$coorte)))))),
        shiny::tags$script(shiny::HTML("
(function(){
  if(window.trilhaLongUAEdicao) return;
  window.trilhaLongUAEdicao = true;
  $(document).on('shiny:inputchanged.longUA', function(e){
    if(!e.name) return;
    var el = document.getElementById(e.name);
    var row = el && el.closest('.long-identificacao-linha');
    if(!row) return;
    var prefix = row.dataset.longUaPrefixo;
    var campo = e.name.slice(prefix.length);
    if(['long_ua_nome','long_ua_entrada','long_ua_coorte'].indexOf(campo)<0) return;
    Shiny.setInputValue(prefix+'long_ua_edicao', {codigo:row.dataset.longUaCodigo, variante:row.dataset.longUaVariante, campo:campo, valor:e.value}, {priority:'event'});
  });
})();
")),
        shiny::p(class = "small text-muted", if (escalonada) "Uma UA por vez. Coorte reúne UAs que entram na mesma época; os códigos permanentes são preservados." else "Uma UA por vez. A identificação se repete nas visitas à mesma unidade."))
    })
    shiny::observeEvent(input$long_ua_edicao, {
      edicao <- input$long_ua_edicao
      shiny::req(identical(edicao$variante, tipo_longitudinal()))
      u <- long_plano_previsto()$unidades
      codigo <- edicao$codigo
      shiny::req(codigo %in% u$codigo)
      anterior <- long_cadastro_texto()
      erro <- tryCatch({
        ua <- u[match(codigo, u$codigo), ]
        coluna <- switch(edicao$campo, long_ua_nome = "ua_id", long_ua_entrada = "data_entrada", long_ua_coorte = "coorte")
        shiny::req(!is.null(coluna), !is.null(edicao$valor))
        if (coluna != "ua_id") shiny::req(tipo_longitudinal() == "entrada_escalonada")
        valor <- trimws(as.character(edicao$valor))
        if (identical(ua[[coluna]], valor)) return()
        ua[[coluna]] <- valor
        campos <- c("codigo", "ua_id", "data_entrada", "coorte", "tempos", "datas")
        valores <- as.character(ua[1, campos])
        shiny::validate(shiny::need(all(!grepl("[;\r\n]", valores)), "Use valores sem ponto e vírgula ou quebra de linha."))
        novo <- longitudinal_linhas(anterior, 6L, "Cadastro")
        if (!is.null(novo)) novo <- novo[novo[[1]] != codigo, , drop = FALSE]
        texto <- paste(c(if (!is.null(novo) && nrow(novo)) apply(novo, 1, paste, collapse = ";"), paste(valores, collapse = ";")), collapse = "\n")
        long_cadastro_texto(texto); long_plano()
        NULL
      }, error = function(e) conditionMessage(e))
      if (!is.null(erro)) long_cadastro_texto(anterior)
      long_identificacao_erro(erro)
    }, ignoreInit = TRUE)
    long_previa_visivel <- shiny::reactiveVal(FALSE)
    shiny::observeEvent(input$long_ua_previa, {
      long_previa_visivel(!long_previa_visivel())
      shiny::updateActionButton(session, "long_ua_previa", label = if (long_previa_visivel()) "Ocultar prévia" else "Ver prévia")
    }, ignoreInit = TRUE)
    output$long_ua_previa_desenho <- shiny::renderUI({
      if (!long_previa_visivel()) return(NULL)
      shiny::div(class = "long-previa-desenho", shiny::HTML(longitudinal_previa_svg(
        long_plano(), escalonada = tipo_longitudinal() == "entrada_escalonada")))
    })
    long_entradas_erro <- shiny::reactiveVal(NULL)
    output$long_entradas_erro <- shiny::renderUI({
      if (!is.null(long_entradas_erro())) shiny::p(class = "small text-danger", long_entradas_erro())
    })
    output$long_entradas_tabela <- DT::renderDT({
      shiny::req(tipo_longitudinal() == "entrada_escalonada")
      u <- long_plano_previsto()$unidades
      DT::datatable(data.frame(UA = u$ua_id, Grupo = u$grupo, Entrada = u$data_entrada, Coorte = u$coorte),
        rownames = FALSE, selection = "none", editable = list(target = "cell", disable = list(columns = c(0,1))),
        class = "compact stripe nowrap", options = list(pageLength = 6, lengthChange = FALSE, order = list(), scrollX = TRUE,
          language = list(search = "Buscar:", info = "_START_–_END_ de _TOTAL_ UAs", paginate = list(previous = "Anterior", "next" = "Próxima"))))
    })
    shiny::observeEvent(input$long_entradas_tabela_cell_edit, {
      shiny::req(tipo_longitudinal() == "entrada_escalonada")
      info <- input$long_entradas_tabela_cell_edit
      anterior <- long_cadastro_texto(); u <- long_plano_previsto()$unidades
      if (is.null(info$row) || !info$col %in% c(2,3) || info$row < 1 || info$row > nrow(u)) return()
      erro <- tryCatch({
        novo <- longitudinal_editar_entrada(u, anterior, info$row, info$col, info$value)
        long_cadastro_texto(novo)
        long_plano() # Valida também cronogramas próprios e datas já realizadas.
        NULL
      }, error = function(e) conditionMessage(e))
      if (!is.null(erro)) long_cadastro_texto(anterior)
      long_entradas_erro(erro)
    }, ignoreInit = TRUE)
    long_datas_erro <- shiny::reactiveVal(NULL)
    output$long_datas_erro <- shiny::renderUI({
      erro <- long_datas_erro()
      if (!is.null(erro)) shiny::p(class = "text-danger small", erro)
    })
    output$long_datas_tabela <- DT::renderDT({
      long_plano_previsto() # Editar uma data não remonta a tabela nem perde a página atual.
      dados <- shiny::isolate(long_datas_tabela_dados())
      DT::datatable(dados, rownames = FALSE, selection = "none",
        editable = list(target = "cell", disable = list(columns = c(0,1,2))),
        class = "compact stripe cell-border long-datas-tabela",
        options = list(pageLength = 6, lengthMenu = c(6,10,20), autoWidth = FALSE, order = list(),
          columnDefs = list(list(className = "long-data-editavel", targets = 3)),
          language = list(search = "Buscar UA:", lengthMenu = "Mostrar _MENU_ linhas", info = "_START_–_END_ de _TOTAL_ visitas", infoEmpty = "Sem visitas", emptyTable = "Defina as unidades e ocasiões", zeroRecords = "Nenhuma visita encontrada", paginate = list(previous = "Anterior", "next" = "Próxima"))))
    })
    shiny::observeEvent(input$long_datas_tabela_cell_edit, {
      info <- input$long_datas_tabela_cell_edit
      p <- long_plano_previsto(); d <- p$coleta
      if (is.null(info$row) || is.null(info$col) || info$col != 3 || info$row < 1 || info$row > nrow(d)) return()
      ua <- d$ua_id[info$row]; ocasiao <- d$momento[info$row]; valor <- trimws(as.character(info$value))
      anterior <- longitudinal_linhas(long_reais_texto(), 3L, "Medições realizadas")
      if (is.null(anterior)) anterior <- data.frame(V1=character(),V2=character(),V3=character())
      manter <- !(anterior[[1]] == ua & anterior[[2]] == ocasiao)
      novas <- anterior[manter, , drop = FALSE]
      if (nzchar(valor)) novas <- rbind(novas, stats::setNames(data.frame(ua,ocasiao,valor), names(novas)))
      texto <- if (!nrow(novas)) "" else paste(novas[[1]],novas[[2]],novas[[3]],sep=";",collapse="\n")
      erro <- tryCatch({ longitudinal_aplicar_datas_realizadas(p, texto); NULL }, error=function(e) conditionMessage(e))
      if (is.null(erro)) long_reais_texto(texto)
      long_datas_erro(erro)
      DT::replaceData(DT::dataTableProxy("long_datas_tabela", session=session), long_datas_tabela_dados(), resetPaging=FALSE, rownames=FALSE)
    }, ignoreInit = TRUE)
    long_coleta <- shiny::reactive({
      shiny::validate(shiny::need(!identical(input$long_destrutiva, "sim"),
        "Medição incompatível com o reencontro da UA. Revise a UA ou use transversal repetido; repetir o local não preserva a unidade."))
      d <- long_plano()$coleta
      names(d)[names(d) == "ua_id"] <- unidade_coluna_nome()
      names(d)[names(d) == "grupo"] <- fator_nome_limpo()
      shiny::validate(shiny::need(!anyDuplicated(names(d)), "Use nomes distintos para UA, fator e colunas do acompanhamento."))
      for (i in seq_len(max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2)))))) {
        nome <- gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)))
        shiny::validate(shiny::need(!nome %in% names(d), "Use nomes distintos para respostas e identificação."))
        d[[nome]] <- ""
      }
      d
    })
    long_resumo <- shiny::reactive({
      pl <- long_plano()
      q <- table(factor(pl$unidades$grupo, levels = grupos_lista()))
      data.frame(Item = c("Variante", paste("UAs distintas —", names(q)), "UAs distintas totais", "Sítios", "Ocasiões distintas", "Registros UA × ocasião previstos", "Subamostras previstas"),
        Quantidade = c(variantes_longitudinal()[[tipo_longitudinal()]]$rotulo, as.integer(q), nrow(pl$unidades),
          length(unique(pl$unidades$sitio[nzchar(pl$unidades$sitio)])), length(unique(pl$coleta$momento)), nrow(pl$coleta), sum(pl$coleta$subamostras_previstas)))
    })
    long_dicionario <- shiny::reactive({
      cols <- names(long_coleta())
      descr <- c(sitio = "Sítio identificado; UAs no mesmo sítio não replicam sítios.", coorte = "Período de entrada, quando pertinente; avaliar confusão com grupo e calendário.",
        momento = "Ocasião identificada; manter a identidade da mesma UA entre ocasiões.", ocasiao = "Ordem da ocasião dentro da UA.",
        data_entrada = "Entrada desta UA no estudo, AAAA-MM-DD.", data_prevista = "Data prevista no calendário, AAAA-MM-DD.",
        dia_previsto = "Dias desde a entrada até a data prevista, quando disponível; caso contrário, intervalo nominal.",
        data_real = "Data realizada, sem substituir a previsão.", tempo_decorrido_dias = "Data realizada menos data de entrada desta UA; nunca presumir igualdade pelo mês.",
        subamostras_previstas = "Observações internas previstas por UA e ocasião; não aumentam o n independente.",
        n_medidas = "Quantidade efetivamente medida; respostas resumidas adequadamente por UA e ocasião.",
        status_ua = "Presente, perdida ou ausente; conservar o código.", motivo_ausencia = "Motivo de perda ou ausência; não preencher resposta ausente com zero.", observacoes = "Desvios de protocolo e do cronograma.", replica = "Ordem da UA dentro do grupo ou sítio; não é contagem de réplicas do ambiente.")
      d <- data.frame(coluna = cols, tipo = "A registrar", papel = "Acompanhamento", unidade = "", descricao = unname(descr[cols]))
      d$descricao[cols == unidade_coluna_nome()] <- "Identificador único e permanente da mesma UA em todo o estudo."
      d$descricao[cols == fator_nome_limpo()] <- "Grupo preexistente de comparação, sem atribuição experimental."
      for (i in seq_len(max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2)))))) {
        nome <- gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)))
        d$descricao[cols == nome] <- "Resposta a medir; célula vazia indica ausência, zero é valor observado."
        d$unidade[cols == nome] <- ou_vazio(input[[paste0("var_unidade_", i)]], "")
        d$tipo[cols == nome] <- ou_vazio(input[[paste0("var_tipo_", i)]], "Tipo a definir")
        d$papel[cols == nome] <- "Resposta"
      }
      d$descricao[is.na(d$descricao)] <- "Campo do planejamento longitudinal."
      d
    })
    long_metodologia <- shiny::reactive({
      pl <- long_plano(); q <- table(factor(pl$unidades$grupo, levels = grupos_lista()))
      paste(c(sprintf("Será realizado um estudo observacional longitudinal comparativo — %s — com grupos preexistentes (%s), %d UAs distintas e %d momentos distintos. Quantidades por grupo: %s. Estão previstos %d registros UA × ocasião, somando o cronograma de cada UA; esses registros não representam tamanho amostral independente.",
        variantes_longitudinal()[[tipo_longitudinal()]]$rotulo, paste(grupos_lista(), collapse = ", "), nrow(pl$unidades), length(unique(pl$coleta$momento)), paste(names(q), q, sep = ": ", collapse = "; "), nrow(pl$coleta)),
        if (tipo_longitudinal() == "sitios_identificados") "A hierarquia será Categoria → Sítio → UA → Medidas no tempo. A comparação de categorias que caracterizam sítios depende da replicação de sítios; várias UAs em um sítio não a substituem.",
        if (tipo_longitudinal() == "entrada_escalonada") sprintf("Fator de comparação: %s. Unidade acompanhada: %s.", ou_vazio(input$fator_nome, "Sistema de cultivo"), ou_vazio(input$unidade_item, "Lote de peixes")),
        if (tipo_longitudinal() == "entrada_escalonada") "As entradas serão escalonadas entre UAs. Calendário e tempo desde a entrada serão mantidos separadamente; a data realizada menos a entrada define o tempo efetivo. Coorte, grupo e época podem estar confundidos, devendo-se avaliar sobreposição e comparabilidade.",
        paste("Local:", ou_vazio(input$local_periodo, "A definir.")),
        paste("Seleção:", ou_vazio(input$criterios_coleta, "A definir.")),
        paste("Identificação e reencontro:", ou_vazio(input$long_reencontro, "A definir; manter os mesmos códigos em todas as ocasiões.")),
        paste("Instrumento:", ou_vazio(input$long_instrumento, "A definir.")),
        paste("Protocolo:", ou_vazio(input$procedimentos_coleta, "A definir.")),
        paste("Respostas e unidades:", paste(vapply(seq_len(max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))), function(i) paste(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)), ou_vazio(input[[paste0("var_unidade_", i)]], "unidade a definir")), character(1)), collapse = "; ")),
        longitudinal_subamostras_texto(long_sub_config()),
        if (identical(input$long_destrutiva, "sim")) "INCOMPATIBILIDADE: a medição inviabiliza reencontrar a mesma UA. Revise a UA ou o delineamento antes da coleta." else "O protocolo deverá permitir acompanhar a mesma UA, mesmo quando a observação interna consumir uma subamostra.",
        paste("Perdas, ausências e desvios:", ou_vazio(input$long_perdas, "A definir; preservar IDs e motivos, distinguir zero observado de ausência.")),
        "A análise futura avaliará Grupo × Tempo como diferenças na evolução temporal. Um modelo linear misto é uma possibilidade para respostas contínuas adequadas; contagens, proporções e sobrevivência requerem modelos correspondentes à resposta. Tempo poderá ser categórico ou contínuo conforme a pergunta. Estruturas de correlação, variação entre UAs e sítios, perdas informativas e desbalanceamento exigem avaliação. Não será aplicada automaticamente uma fórmula universal nem um teste separado por ocasião."), collapse = "\n\n")
    })
    long_modelo_ui <- function() shiny::tagList(
      shiny::h6("Grupo × Tempo: evolução temporal dos grupos"),
      shiny::p("Considere a resposta, as medidas relacionadas da mesma UA, os sítios e as subamostras efetivamente observadas."),
      shiny::p(class = "small", "Para resposta contínua com resíduos adequados, um ponto de partida possível é Y ~ Grupo * factor(Tempo) + (1 | UA). IDs devem ser únicos. Não é modelo universal: inclinações aleatórias e correlação residual podem ser necessárias."),
      shiny::p(class = "small", "Sítios: representar a dependência dentro do sítio e da UA, conforme a pergunta. Subamostra persistente: incluir sua identidade quando analisada individualmente. Nova subamostra: vínculo UA × ocasião; não criar identidade fictícia."),
      shiny::p(class = "small", "Entrada escalonada: avaliar coorte e calendário; ajuste não resolve confusão completa. Contagens/proporções podem exigir GLMM ou GEE. Perdas informativas e dados desbalanceados precisam ser investigados."))
    # A tela usa o plano canônico; o gráfico das exportações continua disponível.
    output$longitudinal_desenho_espaco <- shiny::renderUI({
      long_coleta() # Valida se é possível reencontrar a mesma UA.
      shiny::tagList(
        shiny::HTML(longitudinal_hierarquia_svg(long_plano(), "espaco",
          tipo_longitudinal() == "entrada_escalonada", long_sub_config()$acompanhamento,
          fator = ou_vazio(input$fator_nome, "Fator de comparação"), dados_subamostras = long_sub_config())),
        if (tipo_longitudinal() == "entrada_escalonada") shiny::HTML(longitudinal_hierarquia_svg(
          long_plano(), "tempo", TRUE, long_sub_config()$acompanhamento, tempo_relativo = TRUE)))
    })
    long_tabela_hierarquia_tempo <- shiny::reactive({
      longitudinal_tabela_tempo(long_plano(), long_coleta(), fator_nome_limpo(), unidade_coluna_nome())
    })
    output$longitudinal_desenho_tempo_resumo <- shiny::renderUI({
      p <- long_plano()
      shiny::p(class = "small text-muted", sprintf("%d UAs distintas · %d registros UA × ocasião. Uma linha por UA e ocasião; as variáveis de resposta ficam vazias para a coleta.", nrow(p$unidades), nrow(p$coleta)))
    })
    output$longitudinal_desenho_tempo <- DT::renderDT({
      opcoes <- obs_tabela_opcoes()
      opcoes$scrollX <- TRUE
      opcoes$autoWidth <- TRUE
      opcoes$order <- list()
      DT::datatable(long_tabela_hierarquia_tempo(), rownames = FALSE,
        class = "compact stripe hover nowrap", options = opcoes)
    })
    output$longitudinal_figura <- shiny::renderUI(longitudinal_tipo_figuras_ui(ns, tipo_longitudinal()))
    output$longitudinal_guia <- shiny::renderUI({
      v <- variantes_longitudinal()[[tipo_longitudinal()]]
      shiny::tagList(shiny::h6(v$rotulo), shiny::p(v$descricao), shiny::p(shiny::strong("Quando usar: "), v$quando))
    })
    output$long_sitios_categorias <- shiny::renderUI({
      p <- long_sitios_origem(); grupos <- grupos_lista()
      linhas <- lapply(seq_along(grupos), function(i) {
        u <- p$unidades[p$unidades$grupo == grupos[i], , drop = FALSE]; sitios <- unique(u$sitio)
        n <- long_valor(paste0("long_tab_ns_", i), length(sitios))
        shiny::validate(shiny::need(is.finite(n) && n >= 1 && n <= 50 && n == floor(n), "Informe de 1 a 50 sítios por categoria."))
        shiny::isolate({
          uas <- long_valor(paste0("long_tab_uas_", i), sum(u$sitio == sitios[1]))
          oc <- long_valor(paste0("long_tab_oc_", i), length(strsplit(u$tempos[1], ",", fixed = TRUE)[[1]]))
          numero <- function(id, valor, minimo, rotulo) shiny::numericInput(ns(id), label = rotulo, value = valor, min = minimo, step = 1, width = "100%")
          cabecalho <- shiny::tags$tr(class = "long-categoria-edicao",
            shiny::tags$th(scope = "row", grupos[i]),
            shiny::tags$td(numero(paste0("long_tab_ns_", i), n, 1, paste("Número de sítios —", grupos[i]))),
            shiny::tags$td(numero(paste0("long_tab_uas_", i), uas, 1, paste("UAs por sítio —", grupos[i]))),
            shiny::tags$td(numero(paste0("long_tab_oc_", i), oc, 2, paste("Ocasiões por sítio —", grupos[i]))))
          filhos <- lapply(seq_len(n), function(j) {
            nome <- if (j <= length(sitios)) sitios[j] else paste0("S", i, "-", j)
            ua <- if (j <= length(sitios)) sum(u$sitio == nome) else uas
            no <- if (j <= length(sitios)) length(strsplit(u$tempos[match(nome,u$sitio)], ",", fixed = TRUE)[[1]]) else oc
            id <- paste0(i, "_", j)
            shiny::tags$tr(class = "long-sitio-edicao",
              shiny::tags$td(class = "text-muted", paste("Sítio", j)),
              shiny::tags$td(shiny::textInput(ns(paste0("long_tab_nome_", id)), label = paste("Nome do sítio", j, "—", grupos[i]), value = long_valor(paste0("long_tab_nome_", id), nome), width = "100%")),
              shiny::tags$td(numero(paste0("long_tab_uas_", id), long_valor(paste0("long_tab_uas_", id), ua), 1, paste("UAs —", nome))),
              shiny::tags$td(numero(paste0("long_tab_oc_", id), long_valor(paste0("long_tab_oc_", id), no), 2, paste("Ocasiões —", nome))))
          })
          shiny::tagList(cabecalho, filhos)
        })
      })
      shiny::tagList(shiny::p(class = "small", sprintf("%d categorias · quantidades e nomes editáveis", length(grupos))),
        shiny::tags$table(class = "table table-sm long-sitios-categorias long-tabela-editavel",
          shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Categoria"), shiny::tags$th("Sítios: nº / nome"), shiny::tags$th("UAs por sítio"), shiny::tags$th("Ocasiões"))),
          shiny::tags$tbody(linhas)))
    })
    output$long_totais <- shiny::renderUI({
      p <- long_plano()
      shiny::p(class = "small mt-2", sprintf("%d UAs distintas · %d registros UA × ocasião · %d subamostras previstas. Registros não são n independente.", nrow(p$unidades), nrow(p$coleta), sum(p$coleta$subamostras_previstas)))
    })
    output$long_incompatibilidade <- shiny::renderUI({
      if (identical(input$long_destrutiva, "sim")) shiny::div(class = "alert alert-warning small", "A medição inviabiliza reencontrar a mesma UA. Revise a unidade ou use transversal repetido. As saídas de coleta ficam suspensas até a revisão.")
    })
    long_abrir_figura <- function(aplicado) {
      nota <- switch(tipo_longitudinal(),
        um_fator = "Peixes sob práticas de abate e estocagem já existentes no contexto observado. Se as práticas foram atribuídas pelo pesquisador, use o delineamento experimental correspondente. Biópsias precisam permitir acompanhar o mesmo peixe e ter seus efeitos considerados.",
        sitios_identificados = "Lanternas acompanhadas em estuários identificados. A associação dos estuários às categorias é ilustrativa, não uma classificação geográfica validada. Ostras marcadas são subamostras persistentes quando seguidas individualmente.",
        entrada_escalonada = "Lotes em viveiros escavados e tanques-rede, povoados em épocas diferentes. Cada lote mantém sua entrada e coorte; não se escalonam tratamentos.")
      shiny::showModal(shiny::modalDialog(title = if (aplicado) "Exemplo aplicado — referência ilustrativa" else "Esquema genérico", size = "xl", easyClose = TRUE,
        longitudinal_figura_ui(tipo_longitudinal(), aplicado), shiny::p(nota),
        shiny::p(class = "small text-muted", "Fórmula da fonte substituída por orientação condicional. Originais preservados. Consultar exemplos não altera o preenchimento."), footer = shiny::modalButton("Voltar ao planejamento")))
    }
    shiny::observeEvent(input$longitudinal_exemplo, long_abrir_figura(TRUE), ignoreInit = TRUE)
    shiny::observeEvent(input$longitudinal_ampliar, long_abrir_figura(FALSE), ignoreInit = TRUE)
    shiny::observeEvent(input$long_cadastro, {
      p <- long_plano()$unidades
      shiny::showModal(shiny::modalDialog(title = "Cadastro permanente das UAs", size = "l", easyClose = TRUE,
        shiny::p("Uma linha por código: código; identificador próprio; entrada AAAA-MM-DD; coorte; tempos separados por vírgula; datas previstas separadas por vírgula. Campos vazios usam o padrão. Não mude códigos para representar outra UA. Ao reduzir ou mudar grupos, arquive linhas que saírem do plano antes de aplicar."),
        shiny::tags$details(shiny::tags$summary("Consultar códigos do plano atual"), shiny::tags$pre(paste(p$codigo, p$grupo, p$sitio, sep = " · ", collapse = "\n"))),
        shiny::textAreaInput(ns("long_cadastro_editor"), "Identificação, entradas e cronogramas:", long_cadastro_texto(), rows = 10, width = "100%"),
        shiny::uiOutput(ns("long_cadastro_erro")),
        footer = shiny::tagList(shiny::modalButton("Cancelar"), shiny::actionButton(ns("long_cadastro_aplicar"), "Aplicar cadastro"))))
    }, ignoreInit = TRUE)
    shiny::observeEvent(input$long_cadastro_aplicar, {
      anterior <- long_cadastro_texto(); long_cadastro_texto(ou_vazio(input$long_cadastro_editor, ""))
      erro <- tryCatch({ long_plano(); NULL }, error = function(e) conditionMessage(e))
      if (is.null(erro)) { output$long_cadastro_erro <- shiny::renderUI(NULL); shiny::removeModal() }
      else { long_cadastro_texto(anterior); output$long_cadastro_erro <- shiny::renderUI(shiny::div(class = "alert alert-warning", erro)) }
    }, ignoreInit = TRUE)
    shiny::observeEvent(input$long_reais_aplicar, {
      anterior <- long_reais_texto(); long_reais_texto(ou_vazio(input$long_reais_editor, ""))
      erro <- tryCatch({ long_plano(); NULL }, error = function(e) conditionMessage(e))
      if (is.null(erro)) { output$long_reais_erro <- shiny::renderUI(NULL); shiny::removeModal() }
      else { long_reais_texto(anterior); output$long_reais_erro <- shiny::renderUI(shiny::div(class = "alert alert-warning", erro)) }
    }, ignoreInit = TRUE)

    # local_periodo conserva integralmente o registro antigo. Não se inferem
    # datas ou locais a partir desse texto; o novo período só é unido nas saídas.
    local_periodo_transversal <- shiny::reactive({
      local <- ou_vazio(input$local_periodo, "")
      periodo <- ou_vazio(input$periodo_coleta, "")
      if (!nzchar(trimws(periodo))) return(local)
      paste(c(if (nzchar(trimws(local))) local, paste("Período previsto:", periodo)), collapse = " · ")
    })
    origem_lotes_transversal <- shiny::reactive({
      if (isTRUE(input$origem_lotes)) ou_vazio(input$origem_lotes_detalhes, "") else ""
    })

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
      variante_seletor_server(input, output, ns, variantes_impacto(), "tipo_impacto", "baci", selecionar_principais = FALSE)
    }
    tipo_impacto <- shiny::reactive({
      if (!identical(tipo_resolvido, "impacto")) return("baci")
      v <- seletor_impacto$escolhida()
      v
    })
    if (tipo_resolvido == "impacto") {
      figura_impacto <- shiny::reactive({
        arquivo <- if (!identical(input$impacto_figura_modo,"exemplo")) "impacto-quatro-referencia.webp" else
          switch(tipo_impacto(),ba="impacto-ba-referencia.webp",ci="impacto-ci-referencia.webp",
            baci="impacto-baci-referencia.webp",baci_assimetrico="impacto-assimetrico-referencia.webp")
        shiny::tags$img(src=arquivo,alt="Referência didática de delineamento de impacto",style="display:block;width:100%;height:auto;object-fit:contain;")
      })
      output$desenho_impacto_leitura <- shiny::renderUI(shiny::span(if(ba_embarcacoes()) "As mesmas embarcações, antes e depois; viagens e peixes são níveis internos. O desenho não cria locais ou sítios." else if (tipo_impacto() == "ci")
        "Locais impactados e referências no período observado, sem linha de base anterior. Observações dentro do sítio e campanhas não replicam os locais."
        else "Os mesmos códigos identificam os sítios ou unidades acompanhadas nas campanhas; observações dentro de cada visita não são novos impactos."))
      output$impacto_respostas_sintese <- shiny::renderUI({
        n <- inteiro_impacto(input$n_vars_resposta, 2)
        respostas <- vapply(seq_len(n), function(i) paste0(ou_vazio(input[[paste0("var_nome_", i)]], paste("Resposta", i)),
          " (", ou_vazio(input[[paste0("var_unidade_", i)]], "unidade a definir"), ")"), character(1))
        shiny::p(class = "small obs-impacto-respostas", paste(utils::head(respostas, 3), collapse = "; "), if (n > 3) sprintf("; +%d no editor completo", n - 3))
      })
      output$impacto_areas_sintese <- shiny::renderTable({
        a <- impacto_areas_ativas(plano_impacto(), tipo_impacto())
        r <- utils::head(a, 5)
        data.frame(Local = r$nome, Condição = r$condicao, Sítios = r$n_sitios,
          `Subamostras / sítio` = vapply(r$area_id, function(id) { z <- sitios_impacto()$n_subamostras[sitios_impacto()$area_id == id]; if(length(unique(z))==1) as.character(z[1]) else paste(range(z), collapse = "–") }, character(1)), check.names = FALSE)
      }, rownames = FALSE, striped = FALSE, bordered = FALSE, spacing = "xs")
      output$impacto_figura <- shiny::renderUI(figura_impacto())
      shiny::observeEvent(input$impacto_ampliar, shiny::showModal(shiny::modalDialog(
        figura_impacto(), size = "xl", easyClose = TRUE, footer = shiny::modalButton("Fechar"))))
      shiny::observeEvent(input$impacto_exemplo_catalogo,shiny::showModal(shiny::modalDialog(
        shiny::tags$img(src=variantes_impacto()[[tipo_impacto()]]$exemplo,alt="Exemplo aplicado do catálogo",style="width:100%;height:auto"),
        shiny::p("Dados simulados — exemplo conceitual. A consulta não preenche o planejamento; modelos dependem dos pressupostos descritos em Metodologia."),
        size="xl",easyClose=TRUE,footer=shiny::modalButton("Fechar"))))
      output$impacto_tipo_conteudo <- shiny::renderUI({
        v <- variantes_impacto()[[tipo_impacto()]]
        shiny::tagList(shiny::p(v$guia), shiny::p(shiny::strong(v$pergunta)),
          shiny::p(limite_impacto(tipo_impacto())),
          if (tipo_impacto() %in% c("baci", "baci_assimetrico")) shiny::p(class = "small",
            "Contraste: (Impacto depois − Impacto antes) − (Controle depois − Controle antes). A interação Período × Grupo representa esse contraste em modelos compatíveis: interprete estimativa e incerteza, comparabilidade e dependência temporal."),
          shiny::p(class = "small", switch(tipo_impacto(),
            baci = "BACI clássico (1 + 1) não tem replicação entre locais em cada condição. Trechos de uma obra não são automaticamente impactos independentes. Gradientes podem complementar o BACI; montante de barragem também pode ser afetado.",
            baci_assimetrico = "Os controles caracterizam a variabilidade espacial e temporal de referência. Um modelo misto genérico não implementa automaticamente o desenho de Underwood.",
            ba = "Mesmos meses melhoram a comparabilidade sazonal, sem eliminar diferenças entre anos. Preserve as mesmas unidades e as observações originais; várias campanhas podem exigir medidas repetidas.",
            ci = "Subamostras e sítios ficam vinculados aos locais. Covariáveis ajudam a avaliar comparabilidade, sem eliminar toda confusão ambiental. Campanhas posteriores não criam dados de antes.")))
      })
    }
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
    output$tipo_explicacao <- shiny::renderUI({
      if (identical(tipo_transversal(), "tempo_fator")) {
        itens <- c("Objetivo", "Fator de comparação", "População-alvo", "Unidade amostral", "Composição das amostras", "Replicação ilustrada", "Subamostras")
        explicacoes <- c("Comparar uma variável de resposta entre ocasiões de coleta.",
          "Ocasião de coleta: T1, T2 e T3 (níveis categóricos).",
          "A mesma população-alvo é amostrada nas diferentes ocasiões.",
          "Unidade selecionada independentemente em cada coleta; neste exemplo, um peixe.",
          "Novos peixes em cada ocasião, sem repetir indivíduos entre coletas.",
          "Seis unidades por ocasião: 18 unidades distintas no total; quantidade apenas ilustrativa.",
          "Medições dentro de uma unidade; não aumentam o número de unidades independentes.")
        return(obs_bloco_ui("2. Transversal repetido: tempo como fator",
          shiny::div(class = "obs-sitios-explicacao obs-tempo-explicacao",
            shiny::tags$table(class = "obs-sitios-tabela obs-tempo-tabela",
              shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Item"), shiny::tags$th("Explicação"))),
              shiny::tags$tbody(lapply(seq_along(itens), function(i)
                shiny::tags$tr(shiny::tags$th(scope = "row", itens[i]), shiny::tags$td(explicacoes[i]))))),
            shiny::p("Exemplo: comparar o comprimento de peixes da mesma população em três campanhas, selecionando novos indivíduos em cada campanha."),
            shiny::p(class = "obs-sitios-destaque", shiny::strong("O tempo é o fator de comparação; os indivíduos mudam entre as coletas.")),
            shiny::p(shiny::strong("Acompanhar as mesmas unidades ao longo do tempo caracteriza um estudo longitudinal.")),
            shiny::p("Dados: uma linha por unidade amostral, com identificação, ocasião e variável de resposta. Havendo subamostras, registre sua identificação e a UA à qual pertencem."),
            shiny::p("Observacional: sem tratamentos atribuídos ou medidas repetidas. Tempo categórico, sem regressão automática. Havendo grupos, registre grupo × ocasião em Definições."),
            shiny::p("Independência depende da amostragem. Novos peixes não eliminam agrupamento por tanque, sítio ou cardume: registre-o e considere-o na análise."),
            shiny::p(class = "mb-0", "Mantenha seleção, população-alvo e medição comparáveis. Diferenças entre campanhas não demonstram mudanças individuais nem causalidade."))))
      }
      if (!identical(tipo_transversal(), "sitios_categorias")) return(NULL)
      obs_transversal_sitios_leitura_ui()
    })
    output$transversal_compara <- shiny::renderUI({
      if (tipo_transversal() %in% c("um_fator", "sitios_categorias", "tempo_fator")) return(NULL)
      shiny::tagList(
      shiny::p(switch(tipo_transversal(),
        um_fator = "Compara grupos definidos pelos níveis de um fator, com UAs independentes em cada grupo.",
        dois_fatores = "Compara combinações de dois fatores. Cada combinação possui suas próprias UAs.",
        sitios_categorias = "Compara categorias com sítios próprios em cada uma. Os sítios são as UAs; medidas dentro do sítio podem ser subamostras.",
        tempo_fator = "Compara ocasiões com novas amostras independentes em cada coleta.")),
      if (identical(tipo_transversal(), "tempo_fator")) shiny::p(class = "obs-nota",
        "Se as mesmas UAs forem acompanhadas ao longo do tempo, o delineamento é longitudinal."))
    })
    output$diferenca_um_fator_sitios <- shiny::renderUI({
      if (!identical(tipo_transversal(), "um_fator")) return(NULL)
      shiny::div(class = "obs-tipo-distincao",
        shiny::strong("Ambas comparam um fator. O que muda aqui?"),
        shiny::p(shiny::strong("Opção geral: "), "ex.: espécies → peixes de cada espécie."),
        shiny::p(shiny::strong("Com cadastro de sítios: "), "ex.: habitats → trechos de canal com código próprio."),
        shiny::p(class = "obs-nota mb-0", "Sítios também cabem na opção geral. A opção guiada facilita registrar seus códigos e categorias; não acrescenta outro fator."))
    })
    estacao_transversal <- shiny::reactive({
      isTRUE(input$tipo_unidade %in% c("estacao", "transecto", "parcela")) || identical(tipo_transversal(), "sitios_categorias")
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

    # Soma meses de calendário, respeitando o último dia do mês de destino.
    deslocar_meses_impacto <- function(data,meses) {
      data <- as.Date(data)
      total <- as.integer(format(data,"%Y"))*12L+as.integer(format(data,"%m"))-1L+meses
      primeiro <- as.Date(sprintf("%04d-%02d-01",total %/% 12L,total %% 12L+1L))
      ultimo <- seq(primeiro,by="month",length.out=2L)[2]-1
      min(primeiro+as.integer(format(data,"%d"))-1L,ultimo)
    }
    proposta_datas_impacto <- shiny::reactive({
      valor <- input$impacto_inicio
      shiny::req(!is.null(valor),length(valor)==1L,!is.na(valor),nzchar(as.character(valor)))
      evento <- as.Date(valor)
      intervalo <- inteiro_impacto(input$impacto_intervalo,2)
      list(antes=if(tipo_impacto()=="ci") NULL else deslocar_meses_impacto(evento,-intervalo*inteiro_impacto(input$impacto_antes,4)),
        depois=deslocar_meses_impacto(evento,intervalo))
    })
    if(tipo_resolvido=="impacto") {
      shiny::observeEvent(input$impacto_gerar_datas,{
        p <- proposta_datas_impacto()
        if(!is.null(p$antes)) shiny::updateDateInput(session,"impacto_primeira_antes",value=p$antes)
        shiny::updateDateInput(session,"impacto_primeira_depois",value=p$depois)
      })
      output$impacto_datas_aviso <- shiny::renderUI({
        vazia <- function(x) is.null(x)||!length(x)||is.na(x)||!nzchar(as.character(x))
        faltam <- c(if(tipo_impacto()!="ci" && vazia(input$impacto_primeira_antes))"primeira antes",
          if(vazia(input$impacto_primeira_depois))"primeira depois")
        if(length(faltam)) return(shiny::p(class="small text-primary",
          if(tipo_impacto()=="ci") "Informe a data inicial. As demais datas serão calculadas pelo intervalo e pelo número de campanhas."
          else paste0("Data prev. a definir: informe ",paste(faltam,collapse=" e ")," ou use o botão acima. A data do evento não é uma data de coleta.")))
        cp <- campanhas_impacto()
        datas <- suppressWarnings(as.Date(cp$data_prevista))
        datas <- datas[!is.na(datas)]
        if(length(datas)) shiny::tagList(
          shiny::p(class="small",shiny::strong("Data final prevista: "),format(max(datas),"%d/%m/%Y")),
          shiny::p(class="small","Calendário calculado automaticamente a partir da data inicial, do intervalo e do número de campanhas. Registre a data efetiva em Data coleta na tabela."))
      })
    }
    # Cadastro permanente por período e posição; reduzir/ocultar não reutiliza IDs.
    campanhas_cadastro <- shiny::reactiveVal(NULL)
    campanhas_impacto <- shiny::reactive({
      ti <- tipo_impacto()
      n_antes <- if (ti == "ci") 0L else inteiro_impacto(input$impacto_antes, 4)
      n_depois <- inteiro_impacto(input$impacto_depois, 4)
      intervalo <- inteiro_impacto(input$impacto_intervalo, 2)
      data_informada <- function(id) {
        if(identical(input$impacto_datas_definidas,FALSE)) return(as.Date(NA))
        valor <- input[[id]]
        if(is.null(valor) || !length(valor) || is.na(valor) || !nzchar(as.character(valor))) return(as.Date(NA))
        suppressWarnings(as.Date(valor))
      }
      inicio <- if(ti=="ci") as.Date(NA) else data_informada("impacto_inicio")
      primeira_antes <- data_informada("impacto_primeira_antes")
      primeira_depois <- data_informada("impacto_primeira_depois")
      datas_antes <- if(n_antes) rep(as.Date(NA),n_antes) else as.Date(character())
      datas_depois <- rep(as.Date(NA),n_depois)
      if(n_antes && !is.na(primeira_antes)) datas_antes <- as.Date(vapply((seq_len(n_antes)-1L)*intervalo,function(m) as.character(deslocar_meses_impacto(primeira_antes,m)),character(1)))
      if(!is.na(primeira_depois)) datas_depois <- as.Date(vapply((seq_len(n_depois)-1L)*intervalo,function(m) as.character(deslocar_meses_impacto(primeira_depois,m)),character(1)))
      shiny::validate(shiny::need(is.na(inicio) ||
        (all(is.na(datas_antes) | datas_antes < inicio) && all(is.na(datas_depois) | datas_depois >= inicio)),
        "As campanhas antes devem preceder o evento; confira datas e intervalo."))
      legado <- plano_impacto()$origem != "novo" || any(grepl("^[AD][0-9]", plano_impacto()$calendario_areas$campanha))
      calendario <- data.frame(campanha = c(if (n_antes) sprintf("A%02d", seq_len(n_antes)) else character(), sprintf("D%02d", seq_len(n_depois))),
        periodo = c(rep("Antes", n_antes), rep("Depois", n_depois)),
        data_prevista = as.character(c(datas_antes, datas_depois)), mare_prevista = "", estacao_regional = "", observacoes = "")
      if (!legado) {
        cadastro <- shiny::isolate(campanhas_cadastro())
        if(is.null(cadastro)) cadastro <- plano_impacto()$campanhas_cadastro
        if(is.null(cadastro)) cadastro <- data.frame(periodo=character(),ordem=integer(),campanha=character())
        chave <- function(d) paste(d$periodo,d$ordem,sep="|")
        pedido <- data.frame(periodo=calendario$periodo,ordem=c(seq_len(n_antes),seq_len(n_depois)))
        for(i in seq_len(nrow(pedido))) if(!chave(pedido[i,]) %in% chave(cadastro)) {
          numero <- suppressWarnings(as.integer(sub("^T","",cadastro$campanha)))
          codigo <- sprintf("T%02d",max(c(0L,numero),na.rm=TRUE)+1L)
          cadastro <- rbind(cadastro,data.frame(pedido[i,],campanha=codigo))
        }
        calendario$campanha <- cadastro$campanha[match(chave(pedido),chave(cadastro))]
        if(!identical(cadastro,shiny::isolate(campanhas_cadastro()))) campanhas_cadastro(cadastro)
      }
      calendario$data_prevista[is.na(calendario$data_prevista)] <- ""
      durante <- trimws(strsplit(ou_vazio(input$impacto_durante, ""), ",", fixed = TRUE)[[1]])
      durante <- durante[nzchar(durante)]
      if (ti != "ci" && length(durante)) {
        datas <- suppressWarnings(as.Date(durante, format = "%Y-%m-%d"))
        shiny::validate(shiny::need(!anyNA(datas) && (is.na(inicio) || all(datas >= inicio)) && !anyDuplicated(datas), "Informe datas válidas e distintas durante a intervenção, a partir do início."))
        calendario <- rbind(calendario, data.frame(campanha = paste0("U_", datas), periodo = "Durante", data_prevista = as.character(datas), mare_prevista = "", estacao_regional = "", observacoes = ""))
      }
      calendario
    })
    ba_embarcacoes <- shiny::reactive(tipo_resolvido == "impacto" && tipo_impacto()=="ba" && identical(input$impacto_ba_estrutura,"embarcacoes"))
    ba_cadastro <- shiny::reactiveVal(impacto_ba_unidades(6))
    ba_unidades <- shiny::reactive({
      n <- impacto_inteiro(ou_vazio(input$ba_n_embarcacoes,6))
      pl <- ba_cadastro()
      if(n > nrow(pl)) {
        mais <- impacto_ba_unidades(n)[seq.int(nrow(pl)+1L,n),]
        pl <- rbind(pl,mais)
      }
      pl <- pl[seq_len(n),]
      if(isTRUE(input$ba_peixes_iguais)) pl$peixes_por_viagem <- impacto_inteiro(ou_vazio(input$ba_peixes_comum,3))
      pl
    })
    if(tipo_resolvido=="impacto") {
      output$ba_embarcacoes_editor <- shiny::renderUI({
        n<-ou_vazio(input$ba_n_embarcacoes,6); pl<-shiny::isolate(ba_unidades())
        shiny::tags$table(class="table table-sm",shiny::tags$tbody(lapply(seq_len(nrow(pl)),function(i)shiny::tags$tr(
          shiny::tags$td(pl$embarcacao_id[i]),shiny::tags$td(shiny::textInput(ns(paste0("ba_nome_",i)),"Embarcação",pl$embarcacao[i])),
          shiny::tags$td(shiny::numericInput(ns(paste0("ba_peixes_",i)),"Peixes por viagem",pl$peixes_por_viagem[i],min=1,step=1))))))
      })
      shiny::observe({
        n<-ou_vazio(input$ba_n_embarcacoes,6)
        nomes<-lapply(seq_len(n),function(i)input[[paste0("ba_nome_",i)]])
        nums<-lapply(seq_len(n),function(i)input[[paste0("ba_peixes_",i)]])
        pl<-shiny::isolate(ba_cadastro()); if(n>nrow(pl)) pl<-rbind(pl,impacto_ba_unidades(n)[seq.int(nrow(pl)+1L,n),])
        for(i in seq_len(n)) {
          if(!is.null(nomes[[i]])&&nzchar(trimws(nomes[[i]]))) pl$embarcacao[i]<-trimws(nomes[[i]])
          if(!is.null(nums[[i]])) pl$peixes_por_viagem[i]<-impacto_inteiro(nums[[i]])
        }
        if(!identical(pl,shiny::isolate(ba_cadastro())))ba_cadastro(pl)
      })
      output$ba_contagem <- shiny::renderUI({
        u<-ba_unidades(); c<-campanhas_impacto()
        obs_sintese_ui(sprintf("%d embarcações × %d campanhas/viagens por embarcação; %d coletas de peixes.",nrow(u),nrow(c),sum(u$peixes_por_viagem)*nrow(c)),
          shiny::p("Peixes e viagens não replicam embarcações. Outras mudanças entre fases podem explicar a diferença."))
      })
      output$impacto_resumo_distribuicao <- shiny::renderUI(shiny::h6(if(ba_embarcacoes()) "Distribuição por embarcação" else "Distribuição por local"))
      output$impacto_resumo_limite <- shiny::renderUI(shiny::p(class="obs-impacto-nota",if(ba_embarcacoes()) "Peixes e viagens permanecem vinculados à embarcação; não são novas embarcações independentes." else "Sítios, subamostras e revisitas não são novos locais nem eventos independentes."))
      output$impacto_coleta_leitura <- shiny::renderUI(shiny::p(if(ba_embarcacoes()) "Uma linha por peixe dentro da viagem de uma embarcação. Respostas vazias aguardam a coleta." else "Uma linha por subamostra de um site em uma campanha. Local identifica I1/C1…; campanhas seguem CAMP 1, CAMP 2…; Data prev. é planejada e Data coleta é realizada. Anote falhas e seus motivos em Observações; respostas ausentes ficam vazias."))
      output$impacto_hierarquia_ajuda <- shiny::renderUI(shiny::p(class="small",if(ba_embarcacoes())"Embarcação → viagens → peixes. O tempo acompanha as mesmas embarcações, sem locais ou sítios artificiais." else "Local contém sítios; cada visita reúne subamostras de campo. Revisitas e bancada não criam novos locais."))
    }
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
          } else {
            novo <- impacto_plano_novo()
            if(identical(input$tipo_impacto,"baci_assimetrico")) novo <- impacto_quantidade_locais(novo,"Referência",3L)
            if(is.null(input$tipo_impacto) || identical(input$tipo_impacto,"baci")) novo <- impacto_quantidade_locais(novo,"Referência",1L)
            novo
          }
        })
        plano_impacto_rv(plano)
      }
      plano
    })
    areas_impacto <- shiny::reactive({
      shiny::validate(shiny::need(is.null(erro_areas()), erro_areas()))
      a <- impacto_areas_ativas(plano_impacto(), tipo_impacto())

      a
    })
    sitios_impacto <- shiny::reactive({
      areas_impacto() # Propaga a validação dos números digitados.
      impacto_sitios_ativos(plano_impacto(), tipo_impacto())
    })
    calendario_areas_impacto <- shiny::reactive({
      impacto_calendario_areas(areas_impacto(), campanhas_impacto(), plano_impacto()$calendario_areas)
    })
    resumo_areas_impacto <- shiny::reactive(impacto_resumo_areas(areas_impacto(), calendario_areas_impacto(), sitios_impacto()))
    if (tipo_resolvido == "impacto") {
      variante_compativel <- shiny::reactive({
        if (!tipo_impacto() %in% c("baci","baci_assimetrico")) return(tipo_impacto())
        a <- plano_impacto()$areas
        if (sum(a$condicao=="Impacto")==sum(a$condicao=="Referência")) "baci" else "baci_assimetrico"
      })
      output$impacto_mudanca_variante <- shiny::renderUI({
        if (variante_compativel()!=tipo_impacto()) shiny::tagList(
          shiny::p(class="small",paste("As quantidades correspondem a",variantes_impacto()[[variante_compativel()]]$rotulo,". Os valores foram preservados.")),
          shiny::actionButton(ns("impacto_aceitar_tipo"),"Usar o tipo correspondente",class="btn-sm"))
      })
      shiny::observeEvent(input$impacto_aceitar_tipo,shiny::updateSelectInput(session,"tipo_impacto",selected=variante_compativel()))
      shiny::observeEvent(input$impacto_inicial,{
        pl <- plano_impacto()
        pl <- impacto_quantidade_locais(pl,"Impacto",1L)
        pl <- impacto_quantidade_locais(pl,"Referência",switch(tipo_impacto(),baci=1L,baci_assimetrico=3L,2L))
        plano_impacto_rv(pl)
      })
      for(k in 2:3) local({
        n <- k
        shiny::observeEvent(input[[paste0("impacto_",n,"x",n)]],{
          pl <- impacto_quantidade_locais(plano_impacto(),"Impacto",n)
          plano_impacto_rv(impacto_quantidade_locais(pl,"Referência",n))
        })
      })
      output$impacto_tipo_compacto <- shiny::renderUI(shiny::p(class="small",shiny::strong(variantes_impacto()[[tipo_impacto()]]$rotulo)," · escolha na aba Tipo"))
      output$impacto_pergunta_pendente <- shiny::renderUI({if(!nzchar(trimws(ou_vazio(input$pergunta,"")))) shiny::span(class="small text-muted","A definir: pergunta do estudo.")})
      output$impacto_locais_nomes <- shiny::renderUI({
        ids <- estrutura_areas(); pl <- shiny::isolate(plano_impacto())
        consulta <- shiny::tagList(lapply(ids,function(id) {
          a <- pl$areas[pl$areas$area_id==id,]
          shiny::textInput(ns(paste0("area_",id,"_nome")),paste(if(a$condicao=="Referência")"Controle" else "Impacto",id),a$nome)
        }))
        if(length(ids)<=4) consulta else shiny::tagList(
          shiny::p(class="small",sprintf("%d locais cadastrados; editar todos os nomes:",length(ids))),
          shiny::tags$button(type="button",class="btn btn-outline-primary btn-sm",onclick="this.nextElementSibling.showModal()","Identificar locais"),
          shiny::tags$dialog(class="obs-impacto-dialogo",shiny::tags$button(type="button",onclick="this.closest('dialog').close()","Fechar"),consulta))
      })
      output$impacto_locais_config <- shiny::renderUI({
        estrutura_areas()
        a <- shiny::isolate(plano_impacto()$areas)
        shiny::div(class = "obs-impacto-linha",
          shiny::conditionalPanel(condition = sprintf("input['%s'] != 'ba'", ns("tipo_impacto")),
            shiny::div(class = "impacto-condicao impacto-controle", shiny::numericInput(ns("impacto_n_controles"), "Controle · locais", sum(a$condicao == "Referência"), min = 1, step = 1))),
          shiny::div(class = "impacto-condicao impacto-impacto", shiny::numericInput(ns("impacto_n_locais"), "Impacto · locais", sum(a$condicao == "Impacto"), min = 1, step = 1)))
      })
      for (grupo in c("Referência", "Impacto")) local({
        condicao <- grupo; id <- if (grupo == "Impacto") "impacto_n_locais" else "impacto_n_controles"
        shiny::observeEvent(input[[id]], {
          n <- input[[id]]; shiny::req(!is.null(n))
          if(condicao == "Referência" && shiny::isolate(tipo_impacto()) == "ba") return(invisible(NULL))
          pl <- shiny::isolate(plano_impacto())
          if (n != sum(pl$areas$condicao == condicao)) {
            novo <- tryCatch(impacto_quantidade_locais(pl, condicao, n), error = identity)
            if (inherits(novo, "error")) erro_areas(conditionMessage(novo)) else { erro_areas(NULL); plano_impacto_rv(novo) }
          }
        })
      })
      output$impacto_quantidades_config <- shiny::renderUI({
        estrutura_areas()
        a <- shiny::isolate(impacto_areas_ativas(plano_impacto(), tipo_impacto()))
        shiny::tagList(
          shiny::checkboxInput(ns("impacto_sitios_iguais"), "Sítios iguais entre locais", shiny::isolate(ou_vazio(input$impacto_sitios_iguais, length(unique(a$n_sitios)) == 1L))),
          shiny::conditionalPanel(sprintf("input['%s']", ns("impacto_sitios_iguais")), shiny::numericInput(ns("impacto_sitios_comum"), "Sítios por local", a$n_sitios[1], min = 1, step = 1)),
          shiny::p(class = "small", "Desative para personalizar as quantidades por local."),
          shiny::checkboxInput(ns("impacto_sub_iguais"), "Subamostras iguais entre sítios", shiny::isolate(ou_vazio(input$impacto_sub_iguais, length(unique(impacto_sitios_ativos(plano_impacto(), tipo_impacto())$n_subamostras)) == 1L))),
          shiny::conditionalPanel(sprintf("input['%s']", ns("impacto_sub_iguais")), shiny::numericInput(ns("impacto_sub_comum"), "Subamostras / sítio / campanha", a$n_subamostras[1], min = 1, step = 1)),
          shiny::p(class = "small", "Desative para editar diferenças por local ou sítio. Os valores iniciais 3 são editáveis, não recomendações de suficiência."))
      })
      for (campo in c("sitios", "sub")) local({
        qual <- campo
        shiny::observeEvent(list(input[[paste0("impacto_", qual, "_iguais")]], input[[paste0("impacto_", qual, "_comum")]]), {
          shiny::req(isTRUE(input[[paste0("impacto_", qual, "_iguais")]]))
          n <- input[[paste0("impacto_", qual, "_comum")]]; shiny::req(!is.null(n))
          novo <- tryCatch({
            n <- impacto_inteiro(n); pl <- shiny::isolate(plano_impacto())
            ids <- impacto_areas_ativas(pl, shiny::isolate(tipo_impacto()))$area_id
            for (id in ids) {
              if (qual == "sitios") pl <- impacto_editar_area(pl, id, n_sitios = n) else pl <- impacto_editar_area(pl, id, n_subamostras = n)
              iid <- paste0("area_", id, if (qual == "sitios") "_sitios" else "_subamostras")
              shiny::freezeReactiveValue(input, iid); shiny::updateNumericInput(session, iid, value = n)
            }
            if (qual == "sub") {
              if("n_subamostras_sitio" %in% names(pl$sitios)) pl$sitios$n_subamostras_sitio[pl$sitios$area_id %in% ids] <- NA_integer_
              for(sid in pl$sitios$sitio[pl$sitios$area_id %in% ids]) {
                iid<-paste0("subsitio_",sid);shiny::freezeReactiveValue(input,iid);shiny::updateNumericInput(session,iid,value=n)
              }
            }
            pl
          }, error = identity)
          if (inherits(novo, "error")) erro_areas(conditionMessage(novo)) else { erro_areas(NULL); plano_impacto_rv(novo) }
        }, ignoreNULL = TRUE)
      })
      estrutura_subsitios <- shiny::reactiveVal(character())
      subsitios_vistos <- new.env(parent=emptyenv())
      nomes_subsitios <- shiny::reactiveVal(character())
      shiny::observe({
        ids <- sitios_impacto()$sitio
        if (!identical(ids, estrutura_subsitios())) estrutura_subsitios(ids)
        nomes<-sitios_impacto()$area
        if(!identical(nomes,nomes_subsitios())) nomes_subsitios(nomes)
      })
      output$impacto_subsitios_editor <- shiny::renderUI({
        ids <- estrutura_subsitios(); nomes_subsitios(); ss <- shiny::isolate(sitios_impacto())
        shiny::tagList(shiny::p("Desative a quantidade comum para usar estas diferenças. S1 é identificado sempre junto de seu local."),
          shiny::tags$table(class = "table table-sm", shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Local"),shiny::tags$th("Sítio"),shiny::tags$th("Subamostras / campanha"))),
            shiny::tags$tbody(lapply(seq_len(nrow(ss)), function(i) shiny::tags$tr(shiny::tags$td(ss$area[i]), shiny::tags$td(paste(ss$sitio_rotulo[i], ss$sitio[i])),
              shiny::tags$td(shiny::numericInput(ns(paste0("subsitio_",ss$sitio[i])),NULL,ss$n_subamostras[i],min=1,step=1,width="100%")))))))
      })
      shiny::observe({
        ids <- estrutura_subsitios()
        vals <- lapply(ids, function(id) input[[paste0("subsitio_", id)]])
        pl <- shiny::isolate(plano_impacto()); efetivos<-impacto_sitios_ativos(pl,shiny::isolate(tipo_impacto()))
        novo <- tryCatch({
          for(i in seq_along(ids)) if(!is.null(vals[[i]])) {
            antes<-if(exists(ids[i],envir=subsitios_vistos,inherits=FALSE))get(ids[i],envir=subsitios_vistos) else efetivos$n_subamostras[match(ids[i],efetivos$sitio)]
            if(!isTRUE(input$impacto_sub_iguais) && !identical(as.numeric(vals[[i]]),as.numeric(antes))) pl<-impacto_subamostras_sitio(pl,ids[i],vals[[i]])
            assign(ids[i],vals[[i]],envir=subsitios_vistos)
          }
          pl
        },error=identity)
        if(inherits(novo,"error")) erro_areas(conditionMessage(novo)) else if(!identical(novo,shiny::isolate(plano_impacto()))) plano_impacto_rv(novo)
      })
      shiny::observe({
        a <- if(ba_embarcacoes()) data.frame(area_id=ba_unidades()$embarcacao_id,nome=ba_unidades()$embarcacao) else areas_impacto(); atual <- shiny::isolate(input$impacto_local_ampliado)
        shiny::updateSelectInput(session,"impacto_local_ampliado",label=if(ba_embarcacoes())"Qual embarcação ampliar?" else "Qual local ampliar?",choices=stats::setNames(a$area_id,a$nome),selected=if(length(atual) == 1L && atual %in% a$area_id) atual else a$area_id[1])
      })
      output$impacto_desenho_editavel <- shiny::renderUI(shiny::HTML(if(ba_embarcacoes()) impacto_ba_svg(ba_unidades(),campanhas_impacto(),input$impacto_local_ampliado) else impacto_esquema_editavel_svg(
        areas_impacto(), sitios_impacto(), campanhas_impacto(), input$impacto_local_ampliado, calendario_areas_impacto(), tipo_impacto(), secao = "espaco")))
      output$impacto_desenho_tempo <- shiny::renderUI(shiny::HTML(if(ba_embarcacoes()) impacto_ba_svg(ba_unidades(),campanhas_impacto(),input$impacto_local_ampliado) else impacto_esquema_editavel_svg(
        areas_impacto(), sitios_impacto(), campanhas_impacto(), input$impacto_local_ampliado, calendario_areas_impacto(), tipo_impacto(), secao = "tempo")))
      output$impacto_generalizacao <- shiny::renderUI({
        a <- areas_impacto()
        shiny::tagList(shiny::p(class="small", "Subamostras representam a variação dentro de sítios; sítios, dentro de locais; campanhas, a variação temporal."),
          shiny::p(class="small", if(tipo_impacto()=="ba") "O BA acompanha as mesmas unidades sem controle contemporâneo; mudanças regionais ou sazonais também podem explicar a diferença." else if(sum(a$condicao=="Impacto")==1) "Este desenho avalia a mudança neste local em relação aos controles. Mais sítios e subamostras melhoram sua representação, mas não criam novos locais de impacto."
            else "Locais distintos sustentam comparações mais amplas quando seleção, representatividade, independência e população-alvo o permitem. Trechos da mesma perturbação não são eventos independentes."))
      })
      shiny::observe({
        ids <- impacto_areas_ativas(plano_impacto(), tipo_impacto())$area_id
        if (!identical(ids, estrutura_areas())) estrutura_areas(ids)
      })
      shiny::observeEvent(estrutura_areas(),{
        for(id in estrutura_areas()) local({
          codigo <- id
          output[[paste0("area_",codigo,"_rotulo")]] <- shiny::renderText({
            a <- plano_impacto()$areas
            a$nome[match(codigo,a$area_id)]
          })
        })
      })
      # A tabela só é remontada ao adicionar/remover/ocultar linhas. Digitar em
      # uma célula atualiza o plano sem deslocar o foco ou apagar outras células.
      output$areas_impacto_editor <- shiny::renderUI({
        ids <- estrutura_areas()
        shiny::req(length(ids))
        plano <- shiny::isolate(plano_impacto())
        shiny::tags$table(class = "obs-areas-tabela", role = "table",
          shiny::tags$thead(shiny::tags$tr(
            shiny::tags$th(scope = "col", "Local / condição"),
            shiny::tags$th(scope = "col", "Sítios"),
            shiny::tags$th(scope = "col", "Subamostras por sítio e campanha"))),
          shiny::tags$tbody(lapply(ids, function(id) {
            a <- plano$areas[plano$areas$area_id == id, ]
            nome <- shiny::textOutput(ns(paste0("area_",id,"_rotulo")),inline=TRUE)
            numero <- function(campo, rotulo, valor) {
              tag <- shiny::numericInput(ns(paste0("area_", id, "_", campo)), NULL, valor, min = 1, step = 1, width = "100%")
              q <- htmltools::tagQuery(tag)$find("input")$addAttrs(`aria-label` = paste(rotulo, id))
              if ((campo == "sitios" && isTRUE(input$impacto_sitios_iguais)) || (campo == "subamostras" && isTRUE(input$impacto_sub_iguais))) q <- q$addAttrs(disabled="disabled")
              q$allTags()
            }
            shiny::tags$tr(`data-area-id` = id,
              shiny::tags$td(nome, shiny::span(class = "obs-area-papel", a$condicao, " · ", id)),
              shiny::tags$td(numero("sitios", "Sítios no local", a$n_sitios)),
              shiny::tags$td(shiny::div(class = "obs-area-quantidade",
                numero("subamostras", "Subamostras por sítio e campanha no local", a$n_subamostras),
                if (a$condicao == "Referência" || sum(plano$areas$condicao == "Impacto") > 1L) shiny::tags$button(type = "button", class = "obs-area-remover",
                  `aria-label` = paste("Remover local", id), title = "Remover local",
                  onclick = sprintf("Shiny.setInputValue('%s', '%s', {priority:'event'})", ns("remover_area"), id), "×"))))
          })))
      })
      nao_suspender(output, "areas_impacto_editor")
      shiny::observe({
        plano <- shiny::isolate(plano_impacto())
        ids <- estrutura_areas()
        novo <- tryCatch({
          for (id in ids) {
            nome <- input[[paste0("area_", id, "_nome")]]
            n <- input[[paste0("area_", id, "_sitios")]]
            sub <- input[[paste0("area_", id, "_subamostras")]]
            if (!is.null(nome)) {
              if (is.null(n) || is.null(sub)) next # Controles em remontagem não apagam o último cadastro válido.
              sub_anterior<-plano$areas$n_subamostras[match(id,plano$areas$area_id)]
              plano <- impacto_editar_area(plano, id, nome, n, sub)
              if(sub != sub_anterior) {
                ss<-impacto_sitios_ativos(plano,shiny::isolate(tipo_impacto()));ss<-ss[ss$area_id==id,]
                for(j in seq_len(nrow(ss))) { iid<-paste0("subsitio_",ss$sitio[j]);shiny::freezeReactiveValue(input,iid);shiny::updateNumericInput(session,iid,value=ss$n_subamostras[j]) }
              }
            }
          }
          plano
        }, error = identity)
        if (inherits(novo, "error")) erro_areas(conditionMessage(novo)) else {
          erro_areas(NULL)
          if (!identical(novo, shiny::isolate(plano_impacto_rv()))) plano_impacto_rv(novo)
        }
      })
      shiny::observeEvent(input$adicionar_area_impacto, {
        shiny::req(is.null(erro_areas()))
        plano_impacto_rv(impacto_adicionar_area(plano_impacto(), "Impacto"))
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
        r <- resumo_areas_impacto(); ss <- sitios_impacto(); total <- sum(r$Linhas)
        uniforme <- length(unique(r$n_sitios)) == 1L && length(unique(ss$n_subamostras)) == 1L && length(unique(r$Campanhas)) == 1L
        obs_sintese_ui(shiny::strong(sprintf("%d locais de controle + %d de impacto · %d sítios · %d coletas de campo",sum(r$condicao=="Referência"),sum(r$condicao=="Impacto"),nrow(ss),total)),
          shiny::p(class="mb-0",if(uniforme) sprintf("%d locais × %d sítios × %d subamostras × %d campanhas = %d coletas.",nrow(r),r$n_sitios[1],ss$n_subamostras[1],r$Campanhas[1],total) else "Total calculado pela soma das configurações reais de sítios, subamostras e campanhas."),
          shiny::p(class="mb-0",sprintf("%d coletas não equivalem a %d réplicas independentes do impacto.",total,total)))
      }
      output$totais_areas_impacto <- shiny::renderUI(sintese_areas())
      output$sintese_subamostras_impacto <- shiny::renderUI(sintese_areas())
    }
    # Códigos curtos de apresentação; as chaves canônicas continuam intactas.
    apresentar_tabela_impacto <- function(d,rotular=TRUE) {
      if(!identical(tipo_resolvido,"impacto") || !is.data.frame(d)) return(d)
      a <- plano_impacto()$areas
      codigos <- character(nrow(a))
      for(grupo in c("Impacto","Referência")) {
        i <- which(a$condicao==grupo)
        codigos[i] <- paste0(if(grupo=="Impacto")"I" else "C",seq_along(i))
      }
      area_original <- if("area_id" %in% names(d)) d$area_id else if("local_id" %in% names(d)) d$local_id else NULL
      if(!"area" %in% names(d) && !is.null(area_original)) d$area <- a$nome[match(area_original,a$area_id)]
      if("area" %in% names(d) && !is.null(area_original)) {
        i <- match(area_original,a$area_id)
        d$area[!is.na(i)] <- codigos[i[!is.na(i)]]
      }
      site <- function(x) sub("^S0+([0-9]+)","S\\1",as.character(x))
      for(nm in intersect(c(unidade_coluna_nome(),"sitio","sitio_id","sitio_rotulo"),names(d))) d[[nm]] <- site(d[[nm]])
      for(nm in intersect(c("area_id","local_id"),names(d))) {
        valido <- grepl("^A[0-9]+$",d[[nm]])
        d[[nm]][valido] <- sprintf("A%02d",as.integer(sub("^A","",d[[nm]][valido])))
      }
      for(nm in intersect(c("condicao",fator_nome_limpo()),names(d))) if(is.character(d[[nm]])) {
        d[[nm]][!is.na(d[[nm]]) & d[[nm]]=="Referência"] <- "Ref"
      }
      if("periodo" %in% names(d)) {
        curtos <- c(Antes="Ant",Depois="Dep",Durante="Dur")[d$periodo]
        d$periodo[!is.na(curtos)] <- unname(curtos[!is.na(curtos)])
      }
      if(rotular && "data_prevista" %in% names(d)) d$data_prevista[!is.na(d$data_prevista) & !nzchar(d$data_prevista)] <- "A definir"
      if("subamostra_id" %in% names(d)) d$subamostra_id <- sub("_SUB0*([0-9]+)$","_SA\\1",site(d$subamostra_id))
      coleta <- any(c("subamostra","peixe") %in% names(d))
      agregado <- "n_sub_previstas" %in% names(d)
      cadastro <- "habitat" %in% names(d) && !coleta
      bancada <- "replica_analitica_id" %in% names(d)
      if(coleta) {
        if(!"observacoes" %in% names(d)) d$observacoes <- ""
        for(nm in intersect(c("status_coleta","motivo_ausencia"),names(d))) {
          valor <- as.character(d[[nm]]); preencher <- !is.na(valor)&nzchar(trimws(valor))
          d$observacoes[preencher] <- paste0(ifelse(nzchar(d$observacoes[preencher]),paste0(d$observacoes[preencher],"; "),""),
            if(nm=="status_coleta")"Situação: " else "Motivo: ",valor[preencher])
        }
        if(all(c("data","data_real") %in% names(d))) {
          usar <- !nzchar(d$data_real) & nzchar(d$data)
          d$data_real[usar] <- d$data[usar]
        }
        retirar <- c("area_id","local_id","sitio_id","campanha_id","sitio_rotulo","data","status_coleta","motivo_ausencia")
        fator <- fator_nome_limpo()
        if(fator!="condicao" && fator %in% names(d) && all(d[[fator]] %in% c("Impacto","Referência","Ref"))) retirar <- c(retirar,fator)
        if(!isTRUE(input$impacto_registrar_esforco) && "esforco_real" %in% names(d) && !any(nzchar(d$esforco_real))) retirar<-c(retirar,"esforco_real")
        if(ou_vazio(input$impacto_n_analiticas,0)==0) retirar<-c(retirar,"subamostra_id")
        d <- d[setdiff(names(d),retirar)]
      } else if(cadastro) {
        d$nome_local <- a$nome[match(area_original,a$area_id)]
        d <- d[setdiff(names(d),c("area_id","local_id","sitio_id","sitio_rotulo","n_subamostras_sitio"))]
      } else if(agregado) {
        d <- d[setdiff(names(d),c("local_id","area_id"))]
        names(d)[names(d)=="sitio_id"] <- "site"
        names(d)[names(d)=="campanha_id"] <- "campanha"
      } else if(all(c("area_id","campanha","data_prevista") %in% names(d))) {
        # Calendário compartilhado aparece uma vez por campanha.
        c <- d[intersect(c("campanha","periodo","data_prevista"),names(d))]
        if(nrow(unique(c))==length(unique(d$campanha)) && nrow(d)==length(unique(d$area_id))*length(unique(d$campanha))) d <- unique(c)
        else d <- d[setdiff(names(d),c("area_id","local_id"))]
      }
      if("area" %in% names(d)) names(d)[names(d)=="area"] <- "local"
      if(unidade_coluna_nome() %in% names(d)) names(d)[names(d)==unidade_coluna_nome()] <- "site"
      if(coleta || agregado) {
        if(tipo_impacto()=="ba") d$condicao <- NULL
        if(tipo_impacto()=="ci") d$periodo <- NULL
      }
      primeiro <- intersect(c("condicao","local","site","embarcacao_id","embarcacao","campanha","periodo","data_prevista","data_real","subamostra","peixe"),names(d))
      if(cadastro) primeiro <- intersect(c("local","nome_local","condicao","site"),names(d))
      d <- d[c(primeiro,setdiff(names(d),c(primeiro,"observacoes")),intersect("observacoes",names(d)))]
      if(!rotular) return(d)
      if("campanha" %in% names(d)) {
        ids <- campanhas_impacto()$campanha
        numero <- match(d$campanha, ids)
        d$campanha[!is.na(numero)] <- paste("CAMP", numero[!is.na(numero)])
      }
      rotulos <- c(site="Site",local="Local",nome_local="Nome do local",sitio="Site",sitio_id="Site ID",sitio_rotulo="Site local",area_id="Área ID",local_id="Local ID",area="Área",
        condicao="Condição",campanha="Campanha",campanha_id="Camp. ID",periodo="Período",data_prevista="Data prev.",data_real="Data coleta",
        subamostra="Subamostra",subamostra_id="Sub. ID",n_subamostras="N sub.",n_subamostras_sitio="N sub. site",
        n_sub_previstas="Sub. previstas",n_sub_utilizadas="Sub. usadas",esforco_real="Esforço",observacoes="Observações",status_coleta="Status",
        replica_analitica_id="Réplica ID",variavel="Variável",unidade="Unidade",valor_original="Valor",motivo_ausencia="Motivo",criterio_selecao="Seleção",fonte_impacto="Fonte",latitude="Lat.",longitude="Long.")
      if(unidade_coluna_nome() %in% names(d)) rotulos[unidade_coluna_nome()] <- "Site"
      novos <- unname(rotulos[names(d)])
      names(d)[!is.na(novos)] <- novos[!is.na(novos)]
      d
    }
    dicionario_coleta_impacto <- shiny::reactive({
      tab <- apresentar_tabela_impacto(tabela_coleta_dados(),rotular=FALSE)
      antigo <- dicionario_dados()
      origem <- names(tab);origem[origem=="site"]<-unidade_coluna_nome();origem[origem=="local"]<-"area"
      dic <- antigo[match(origem,antigo$coluna),,drop=FALSE]
      dic$coluna <- names(tab)
      textos <- c(local="Código do local: I1, I2… para impacto; C1, C2… para controle. O Cadastro conserva seu nome completo.",
        site="Código único do site no projeto; mantém o vínculo com o local e reaparece nas campanhas.",
        condicao="Impacto ou Ref (referência/controle).",periodo="Ant = antes, Dep = depois, Dur = durante o evento.",
        data_prevista="Data planejada da campanha; vazia enquanto estiver a definir.",data_real="Data efetiva da coleta; preencher somente quando realizada.",
        observacoes="Última coluna: motivos de não coleta, coleta parcial, desvios e outras observações. Ausência não é zero.",
        subamostra="Número da subamostra dentro do site e campanha.",subamostra_id="Chave da subamostra usada para vincular as repetições de bancada.")
      for(nm in intersect(names(textos),dic$coluna)) dic$descricao[dic$coluna==nm] <- textos[[nm]]
      rownames(dic)<-NULL;dic
    })
    tabela_sitio_campanha_impacto <- shiny::reactive({
      if(ba_embarcacoes()) return(data.frame(orientacao="Não aplicável: estrutura por embarcações."))
      d <- tabela_coleta_dados()
      grupos <- unique(d[c("condicao","local_id","sitio_id","campanha_id","periodo","data_prevista")])
      chave <- function(x) paste(x$sitio_id,x$campanha_id,sep="|")
      grupos$n_sub_previstas <- as.integer(table(chave(d))[chave(grupos)])
      grupos$n_sub_utilizadas <- ""
      respostas <- vapply(seq_len(inteiro_impacto(input$n_vars_resposta,2)),function(i) gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_",i)]],paste0("resposta_",i))),character(1))
      for(nm in respostas) grupos[[paste0(nm,"_resumo")]] <- ""
      grupos
    })
    output$impacto_sitio_campanha <- DT::renderDT(DT::datatable(apresentar_tabela_impacto(tabela_sitio_campanha_impacto()),rownames=FALSE,options=obs_tabela_opcoes()))
    replicas_analiticas_impacto <- shiny::reactive({
      n <- ou_vazio(input$impacto_n_analiticas, 0)
      shiny::validate(shiny::need(length(n) == 1 && is.finite(n) && n >= 0 && n == floor(n), "Informe um número inteiro não negativo de repetições de bancada."))
      ids <- rep(tabela_coleta_dados()$subamostra_id, each = n)
      data.frame(subamostra_id = ids, replica_analitica_id = if (length(ids)) paste0(ids, "_R", rep(seq_len(n), length.out = length(ids))) else character(), variavel = rep("", length(ids)), unidade = rep("", length(ids)), valor_original = rep("", length(ids)))
    })
    orientacoes_impacto <- shiny::reactive({
      dic <- dicionario_coleta_impacto()
      if(ba_embarcacoes()) return(rbind(data.frame(secao="Coleta",campo=dic$coluna,orientacao=dic$descricao),
        data.frame(secao="Hierarquia",campo=c("Unidades","Viagens","Peixes","Bancada"),orientacao=c("Mesmas embarcações nas duas fases","Uma viagem por embarcação em cada campanha","Peixes dentro da viagem; não replicam embarcações","Tabela separada vinculada à subamostra_id"))))
      ids <- c("impacto_evento", "impacto_revisita", "impacto_agregacao", "impacto_bancada", "impacto_justificativa", "impacto_falhas", "impacto_criterios", "impacto_protocolo", "impacto_covariaveis", "impacto_janela", "impacto_registro")
      nomes_plano <- c("Evento","Revisitas","Nível de registro","Bancada","Justificativa","Falhas de coleta","Seleção dos sites","Protocolo","Covariáveis","Janela de coleta","Referências")
      cad <- apresentar_tabela_impacto(sitios_impacto(),rotular=FALSE)
      descricoes <- c(local="Código I/C do local",nome_local="Nome completo definido no planejamento",site="Código único do site no projeto",
        condicao="Impacto ou Ref (controle)",n_subamostras="Subamostras previstas neste site por campanha",ambiente="Ambiente do site",habitat="Características do habitat",
        latitude="Latitude em graus decimais",longitude="Longitude em graus decimais",criterio_selecao="Critério de seleção definido antes da coleta",
        fonte_impacto="Evento ou fonte associado ao site",observacoes="Ocorrências e alterações no site")
      rbind(data.frame(secao = "Plano", campo = c("Pergunta", nomes_plano), orientacao = c(ou_vazio(input$pergunta, "A definir"), vapply(ids, function(id) ou_vazio(input[[id]], "A definir"), character(1)))),
        data.frame(secao = "Colunas de coleta", campo = dic$coluna, orientacao = dic$descricao),
        data.frame(secao = "Cadastro", campo = names(cad), orientacao = unname(descricoes[names(cad)])),
        data.frame(secao = "Campanhas", campo = c("campanha","periodo","data_prevista"), orientacao = c("Código compartilhado entre sites da mesma campanha", "Ant = antes; Dep = depois; Dur = durante", "Data planejada; a data efetiva é preenchida em Data coleta")),
        escalas_linhas_ficha(input$escala_grupo, input$escala_tamanho_sitio, input$escala_entre_sub, input$escala_entre_sitios, if (tipo_impacto() != "ba") input$escala_controle else "Não se aplica (BA)"),
        data.frame(secao = "Cuidados", campo = paste("Conferir", seq_along(cuidados_impacto)), orientacao = cuidados_impacto))
    })

    # A tabela é consulta contextual: trocar o grupo não sobrescreve decisões.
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
      if(ba_embarcacoes()) {
        campos <- c(pergunta="Pergunta do estudo",impacto_evento="Evento ou intervenção",impacto_protocolo="Procedimentos e esforço",impacto_janela="Padronização e janela")
        return(campos[vapply(names(campos),function(id)!nzchar(trimws(ou_vazio(input[[id]],""))),logical(1))])
      }
      campos <- c(pergunta="Pergunta do estudo",impacto_evento="Evento ou intervenção",
        impacto_criterios="Seleção dos sítios",impacto_protocolo="Procedimentos e esforço")
      faltam <- campos[vapply(names(campos), function(id) !nzchar(trimws(ou_vazio(input[[id]], ""))), logical(1))]
      if (tipo_impacto() != "ba" && !any(areas_impacto()$condicao == "Referência"))
        faltam <- c(faltam, "Área de referência para a comparação")
      if(any(!nzchar(campanhas_impacto()$data_prevista))) faltam <- c(faltam,"Datas das campanhas a definir")
      if(!nzchar(trimws(ou_vazio(input$var_nome_1,"")))) faltam <- c(faltam,"Variáveis de resposta")
      if(variante_compativel()!=tipo_impacto()) faltam <- c(faltam,"Conferir o tipo conforme as quantidades de locais")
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
      shiny::HTML(impacto_esquema_editavel_svg(areas_impacto(), sitios_impacto(), campanhas_impacto(), input$impacto_local_ampliado, calendario_areas_impacto(), tipo_impacto()))
    })
    output$escala_tabela <- shiny::renderUI({
      shiny::tagList(escalas_tabela_html(input$escala_grupo), shiny::p(class = "small text-muted mb-0", nota_escalas_amostrais))
    })
    output$escala_metodologia <- shiny::renderUI({
      movel <- escala_grupo_movel(input$escala_grupo)
      shiny::tagList(
        shiny::p(class = "small", shiny::strong("Regra geral: "), "delimite a zona de influência e justifique dimensões e distâncias pela mobilidade, agregação, hidrodinâmica e resposta. Maior distância não comprova independência; não há proporção obrigatória entre escalas."),
        shiny::tags$ul(class = "small ps-3",
          shiny::tags$li("Selecione referências fora da influência e ambientalmente comparáveis; registre coordenadas e revisite os mesmos sítios quando pertinente."),
          shiny::tags$li("Sorteie posições dentro dos sítios quando apropriado e registre a justificativa com literatura ou estudo piloto."),
          shiny::tags$li("Colete impacto e controle na mesma janela."),
          if (isTRUE(movel)) shiny::tags$li("Para grupos móveis, o controle pode ser outro estuário; padronize maré, lua e hora do dia e mantenha esforço idêntico (CPUE).")),
        shiny::p(class = "small mb-1", shiny::strong("Análise: "), "preserve a hierarquia área → sítio → visita → subamostra. A comparação e o modelo precisam ser adaptados ao tipo de estudo, à distribuição da resposta e às dependências entre áreas e sítios."),
        shiny::p(class = "small text-muted mb-0", nota_escalas_amostrais))
    })
    output$sitios_impacto <- DT::renderDT({ DT::datatable(if(ba_embarcacoes()) ba_unidades() else apresentar_tabela_impacto(sitios_impacto()), rownames = FALSE, options = obs_tabela_opcoes()) })
    output$campanhas_impacto <- DT::renderDT({ DT::datatable(if(ba_embarcacoes()) unique(tabela_coleta_dados()[c("embarcacao_id","viagem_id","campanha","periodo","data_prevista")]) else apresentar_tabela_impacto(calendario_areas_impacto()), rownames = FALSE, options = obs_tabela_opcoes()) })
    output$replicas_analiticas_impacto <- DT::renderDT({ DT::datatable(apresentar_tabela_impacto(replicas_analiticas_impacto()), rownames = FALSE, options = obs_tabela_opcoes()) })
    output$orientacoes_impacto <- DT::renderDT({ DT::datatable(orientacoes_impacto(), rownames = FALSE, options = obs_tabela_opcoes()) })
    output$avaliacao_impacto <- shiny::renderUI({
      if(ba_embarcacoes()) return(obs_sintese_ui(sprintf("%d embarcações; %d viagens; %d coletas de peixes.",nrow(ba_unidades()),nrow(ba_unidades())*nrow(campanhas_impacto()),nrow(tabela_coleta_dados()))))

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
        partes <- planejamento_niveis(txt)
        {
          shiny::validate(shiny::need(length(partes) == 2L && !anyDuplicated(partes), "Informe duas condições distintas: primeiro impacto, depois referência."))
          partes
        }
      } else {
        txt <- ou_vazio(input$fator_niveis, if (tipo_resolvido == "transversal_comparativo") "Grupo A, Grupo B, Grupo C" else if (tipo_resolvido == "longitudinal") longitudinal_exemplo_campos(tipo_longitudinal())$fator_niveis else "Tambaqui, Gurijuba, Pescada Amarela, Pargo, Camurupim")
        partes <- planejamento_niveis(txt)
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
      niveis <- unique(planejamento_niveis(txt))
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
      txt <- ou_vazio(input$fator_nome, if (identical(tipo_resolvido, "impacto")) "situacao" else if (tipo_resolvido == "longitudinal") longitudinal_exemplo_campos(tipo_longitudinal())$fator_nome else "grupo")
      gerar_nome_reduzido(txt)
    })

    # Variante do gradiente: eixo contínuo (estações, regressão) ou faixas
    # de coleta, mantendo X contínuo na análise.
    seletor_gradiente <- if (identical(tipo_resolvido, "gradiente")) {
      variante_seletor_server(input, output, ns, variantes_gradiente(), "tipo_gradiente", "continuo")
    }
    tipo_gradiente <- shiny::reactive({
      if (!identical(tipo_resolvido, "gradiente")) return("continuo")
      seletor_gradiente$escolhida()
    })
    gradiente_em_faixas <- shiny::reactive(identical(tipo_gradiente(), "faixas"))
    gradiente_categoria <- shiny::reactive(identical(tipo_gradiente(), "categoria"))
    gradiente_grupos <- shiny::reactive({
      v <- planejamento_niveis(ou_vazio(input$gradiente_grupos, "Grupo A, Grupo B"))
      shiny::validate(shiny::need(length(v) >= 2 && all(nzchar(v)) && !anyDuplicated(v), "Informe dois ou mais grupos distintos."))
      v
    })
    gradiente_grupos_n <- shiny::reactive({
      n <- suppressWarnings(as.numeric(trimws(strsplit(ou_vazio(input$gradiente_grupos_n, "8, 8"), ",")[[1]])))
      shiny::validate(shiny::need(length(n) == length(gradiente_grupos()) && all(is.finite(n) & n > 0 & n == floor(n)), "Informe uma quantidade inteira positiva por grupo."))
      n
    })
    # Controles por nome: reordenar, retirar ou recolocar grupos preserva as edições.
    gradiente_categoria_memoria <- new.env(parent = emptyenv())
    gradiente_categoria_campo <- function(nome, campo, padrao) {
      id <- gradiente_categoria_controle_id(nome, campo)
      v <- input[[id]]
      if (is.null(v)) v <- gradiente_categoria_memoria[[id]]
      if (is.null(v)) v <- padrao
      v
    }
    gradiente_categoria_extremos <- function(nome) c(
      as.numeric(gradiente_categoria_campo(nome, "inicio", ou_vazio(input$estacao_inicio, 50))),
      as.numeric(gradiente_categoria_campo(nome, "fim", ou_vazio(input$estacao_fim, 400))))
    gradiente_categoria_padrao_livre <- function(nome, n) {
      v <- suppressWarnings(as.numeric(trimws(strsplit(ou_vazio(input$valores_livres,
        "50, 100, 150, 200, 250, 300, 350, 400"), ",", fixed = TRUE)[[1]])))
      if (length(v) == n && all(is.finite(v))) return(v)
      limites <- gradiente_categoria_extremos(nome)
      if (!all(is.finite(limites))) return(rep(NA_real_, n))
      seq(limites[1], limites[2], length.out = n)
    }
    output$gradiente_categoria_editor <- shiny::renderUI({
      nomes <- gradiente_grupos(); quantidades <- gradiente_grupos_n()
      modo <- ou_vazio(input$modo_estacoes, "igual")
      shiny::tagList(
        shiny::p(class = "small text-muted mb-1", "Cada grupo pode ter início e fim próprios, na mesma unidade e referência de X."),
        lapply(seq_along(nomes), function(i) {
          nome <- nomes[i]
          limites <- shiny::isolate(gradiente_categoria_extremos(nome))
          livre <- shiny::isolate(gradiente_categoria_campo(nome, "valores",
            paste(gradiente_categoria_padrao_livre(nome, quantidades[i]), collapse = ", ")))
          shiny::div(class = "obs-gradiente-categoria-editor",
            shiny::h6(style = "margin:6px 0 4px;font-size:13px", sprintf("%s · %d UAs", nome, quantidades[i])),
            shiny::conditionalPanel(sprintf("input['%s'] != 'livre'", ns("modo_estacoes")),
              bslib::layout_columns(col_widths = c(6, 6), gap = "10px",
                shiny::numericInput(ns(gradiente_categoria_controle_id(nome, "inicio")), "Início de X:", value = limites[1], step = 1),
                shiny::numericInput(ns(gradiente_categoria_controle_id(nome, "fim")), "Fim de X:", value = limites[2], step = 1))),
            shiny::conditionalPanel(sprintf("input['%s'] == 'livre'", ns("modo_estacoes")),
              shiny::textInput(ns(gradiente_categoria_controle_id(nome, "valores")), "X por UA (vírgula):", value = livre)))
        }))
    })
    shiny::observe({
      if (!identical(tipo_resolvido, "gradiente") || !gradiente_categoria()) return()
      for (nome in gradiente_grupos()) for (campo in c("inicio", "fim", "valores")) {
        id <- gradiente_categoria_controle_id(nome, campo)
        v <- input[[id]]
        if (!is.null(v)) gradiente_categoria_memoria[[id]] <- v
      }
    })
    gradiente_categoria_valores <- shiny::reactive({
      nomes <- gradiente_grupos(); quantidades <- gradiente_grupos_n()
      modo <- ou_vazio(input$modo_estacoes, "igual")
      stats::setNames(lapply(seq_along(nomes), function(i) {
        nome <- nomes[i]; n <- quantidades[i]
        if (identical(modo, "livre")) {
          txt <- gradiente_categoria_campo(nome, "valores",
            paste(gradiente_categoria_padrao_livre(nome, n), collapse = ", "))
          v <- suppressWarnings(as.numeric(trimws(strsplit(txt, ",", fixed = TRUE)[[1]])))
          shiny::validate(shiny::need(length(v) == n && all(is.finite(v)),
            sprintf("%s: informe exatamente %d valores numéricos de X, um por UA.", nome, n)))
          return(v)
        }
        limites <- gradiente_categoria_extremos(nome)
        shiny::validate(shiny::need(length(limites) == 2L && all(is.finite(limites)) && limites[2] > limites[1],
          sprintf("%s: informe início e fim válidos, com fim maior que o início.", nome)))
        if (identical(modo, "geometrico")) {
          shiny::validate(shiny::need(limites[1] > 0,
            sprintf("%s: a progressão geométrica exige início positivo.", nome)))
          return(exp(seq(log(limites[1]), log(limites[2]), length.out = n)))
        }
        seq(limites[1], limites[2], length.out = n)
      }), nomes)
    })
    gradiente_categoria_limites <- shiny::reactive({
      v <- gradiente_categoria_valores()
      data.frame(grupo = names(v), inicio = vapply(v, min, numeric(1)), fim = vapply(v, max, numeric(1)),
        uas = lengths(v), modo = ou_vazio(input$modo_estacoes, "igual"), row.names = NULL)
    })
    gradiente_categoria_amplitudes_texto <- shiny::reactive({
      d <- gradiente_categoria_limites()
      paste(sprintf("%s: %g a %g %s", d$grupo, d$inicio, d$fim, gradiente_unidade()), collapse = "; ")
    })
    gradiente_categoria_cobertura_texto <- shiny::reactive({
      d <- gradiente_categoria_limites()
      inicio <- max(d$inicio); fim <- min(d$fim)
      if (fim <= inicio) return(if (fim == inicio)
        "As amplitudes se encontram apenas em um valor de X; não há trecho comum para comparar a forma das curvas sem extrapolação."
        else "Sem trecho de X comum a todos os grupos. Comparar todos no mesmo X exige extrapolação; comparações entre pares devem considerar o trecho comum de cada par.")
      sprintf("Trecho de X comum a todos os grupos: %g a %g %s. Confira a distribuição das UAs nesse trecho; fora dele, a comparação depende de extrapolação.",
        inicio, fim, gradiente_unidade())
    })
    output$gradiente_categoria_cobertura <- shiny::renderUI({
      shiny::p(class = "small text-muted mb-1", gradiente_categoria_cobertura_texto())
    })
    shiny::observeEvent(input$gradiente_ampliar, {
      shiny::showModal(shiny::modalDialog(title = variantes_gradiente()[[tipo_gradiente()]]$rotulo,
        shiny::tags$style(".modal-dialog:has(.obs-gradiente-ampliado){max-width:min(96vw,1536px)!important}.obs-gradiente-ampliado svg{width:100%;height:auto}"),
        shiny::div(class = "obs-gradiente-ampliado", shiny::HTML(variantes_gradiente()[[tipo_gradiente()]]$esquema)),
        size = "l", easyClose = TRUE, footer = shiny::modalButton("Fechar")))
    })
    output$gradiente_n_planejado <- shiny::renderUI(shiny::p(shiny::strong(sprintf("n planejado: %d UAs independentes (a justificar pelo desenho).", length(estacoes_valores())))))
    output$gradiente_tipo_cuidados <- shiny::renderUI({
      cd <- cuidados_gradiente_variante(tipo_gradiente())
      shiny::tags$ul(lapply(c(cd$coleta, cd$analise), shiny::tags$li))
    })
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
      v <- suppressWarnings(as.numeric(trimws(unlist(strsplit(ou_vazio(input$valores_eixo2, "2, 5, 10, 4, 8, 3, 9, 6"), ",")))))
      v <- v[is.finite(v)]
      v
    })
    faixas_nomes <- shiny::reactive({
      nomes <- planejamento_niveis(ou_vazio(input$faixas_nomes, "Baixa, Média, Alta"))
      nomes <- unique(nomes[nzchar(nomes)])
      shiny::validate(shiny::need(length(nomes) >= 2L, "Informe ao menos duas faixas."))
      nomes
    })
    faixas_quantidades <- shiny::reactive({
      n <- suppressWarnings(as.numeric(trimws(strsplit(as.character(ou_vazio(input$uas_por_faixa, "3, 3, 3")), ",")[[1]])))
      if (length(n) == 1L) n <- rep(n, length(faixas_nomes()))
      shiny::validate(shiny::need(length(n) == length(faixas_nomes()) && all(is.finite(n) & n > 0 & n == floor(n)), "Informe uma quantidade inteira positiva por faixa."))
      n
    })

    # O editor mostra uma faixa por vez e mantém os controles das demais montados.
    faixas_memoria <- new.env(parent = emptyenv())
    faixas_dominio <- shiny::reactive({
      v <- c(as.numeric(ou_vazio(input$faixas_eixo_min, 0)), as.numeric(ou_vazio(input$faixas_eixo_max, 100)))
      shiny::validate(shiny::need(all(is.finite(v)) && v[2] > v[1], "O máximo do eixo deve ser maior que o mínimo."))
      v
    })
    # IDs por configuração: mudar o domínio ou o número de faixas inicia
    # uma divisão nova, sem reutilizar os valores antigos enviados pelo navegador.
    faixas_id <- function(nome, campo) {
      chave <- paste(paste(faixas_nomes(), collapse = "|"),
        paste(faixas_dominio(), collapse = "|"), paste(faixas_quantidades(), collapse = "|"), sep = "::")
      faixas_controle_id(paste(nome, chave, sep = "::"), campo)
    }
    faixas_padrao <- function(i, k, dominio) {
      largura <- diff(dominio) / k
      c(dominio[1] + (i - 1) * largura,
        dominio[1] + i * largura)
    }
    output$faixas_editor <- shiny::renderUI({
      nomes <- faixas_nomes(); ns <- session$ns; n <- faixas_quantidades()
      dominio <- faixas_dominio(); unidade <- gradiente_unidade()
      ativo <- shiny::isolate(ou_vazio(input$faixa_editar, nomes[1]))
      shiny::tagList(
        shiny::selectInput(ns("faixa_editar"), "Ajustar faixa:", choices = nomes,
          selected = if (ativo %in% nomes) ativo else nomes[1], selectize = FALSE),
        lapply(seq_along(nomes), function(i) {
          nome <- nomes[i]; idr <- faixas_id(nome, "intervalo"); idp <- faixas_id(nome, "passo")
          salvo <- faixas_memoria[[idr]]
          intervalo <- shiny::isolate(input[[idr]])
          if (is.null(intervalo)) intervalo <- salvo$intervalo
          if (is.null(intervalo)) intervalo <- faixas_padrao(i, length(nomes), dominio)
          # Não descartar valores ao reduzir o domínio: o plano pede a correção.
          slider_min <- min(dominio[1], intervalo[1]); slider_max <- max(dominio[2], intervalo[2])
          passo <- shiny::isolate(input[[idp]])
          if (is.null(passo)) passo <- salvo$passo
          if (is.null(passo)) passo <- if (n[i] == 1) 0 else min(diff(intervalo) * .1, diff(intervalo) / max(1, n[i] - 1))
          max_passo <- diff(intervalo) / max(1, n[i] - 1)
          shiny::conditionalPanel(sprintf("input['%s'] == %s", ns("faixa_editar"), jsonlite::toJSON(nome, auto_unbox = TRUE)),
            shiny::div(class = "obs-faixa-editor",
              shiny::p(class = "small text-muted mb-1", sprintf("%s · %d UAs · valores em %s", nome, n[i], unidade)),
              shiny::sliderInput(ns(idr), "Limites da faixa (mínimo e máximo):",
                min = slider_min, max = slider_max, value = intervalo,
                step = signif(diff(dominio) / 1000, 2), ticks = FALSE, width = "100%"),
              if (n[i] > 1) shiny::sliderInput(ns(idp), "Espaçamento entre UAs:",
                min = 0, max = max(max_passo, passo, diff(dominio) / 1000), value = passo,
                step = signif(diff(dominio) / 1000, 2), ticks = FALSE, width = "100%")
              else shiny::p(class = "small", "Uma UA: posicionada no centro da faixa."),
              shiny::p(class = "small text-muted mb-0",
                "Divisão inicial em faixas iguais; UAs centralizadas com espaçamento de 10% da largura da faixa. Arraste para ajustar.")))
        }))
    })
    # Atualiza só o segundo slider, evitando reconstruir o editor durante o arraste.
    shiny::observe({
      if (!identical(tipo_resolvido, "gradiente") || !gradiente_em_faixas()) return()
      nomes <- faixas_nomes(); n <- faixas_quantidades()
      for (i in seq_along(nomes)) {
        idr <- faixas_id(nomes[i], "intervalo"); idp <- faixas_id(nomes[i], "passo")
        intervalo <- input[[idr]]; passo <- input[[idp]]
        if (!is.null(intervalo) && length(intervalo) == 2L && all(is.finite(intervalo))) {
          salvo <- faixas_memoria[[idr]]
          faixas_memoria[[idr]] <- list(intervalo = intervalo, passo = if (is.null(passo)) salvo$passo else passo)
          if (n[i] > 1 && diff(intervalo) > 0) {
            maximo <- diff(intervalo) / (n[i] - 1)
            if (!is.null(passo) && passo > maximo + 1e-7)
              shiny::updateSliderInput(session, idp, max = maximo, value = maximo)
            else shiny::updateSliderInput(session, idp, max = maximo)
          }
        }
      }
    })
    faixas_plano <- shiny::reactive({
      nomes <- faixas_nomes(); n <- faixas_quantidades(); dominio <- faixas_dominio()
      intervalos <- t(vapply(seq_along(nomes), function(i) {
        idr <- faixas_id(nomes[i], "intervalo")
        salvo <- faixas_memoria[[idr]]
        v <- input[[idr]]
        if (is.null(v)) v <- salvo$intervalo
        if (is.null(v)) v <- faixas_padrao(i, length(nomes), dominio)
        v
      }, numeric(2)))
      passos <- vapply(seq_along(nomes), function(i) {
        if (n[i] == 1) return(0)
        idr <- faixas_id(nomes[i], "intervalo")
        salvo <- faixas_memoria[[idr]]
        v <- input[[faixas_id(nomes[i], "passo")]]
        if (is.null(v)) v <- salvo$passo
        if (is.null(v)) v <- min(diff(intervalos[i, ]) * .1, diff(intervalos[i, ]) / max(1, n[i] - 1))
        v
      }, numeric(1))
      shiny::validate(shiny::need(all(intervalos >= dominio[1] & intervalos <= dominio[2]),
        "Há limites de faixa fora do eixo. Amplie o eixo ou ajuste os limites."))
      plano <- planejar_posicoes_faixas(nomes, n, intervalos, passos)
      plano$dominio <- dominio
      plano
    })
    faixas_limites_texto <- shiny::reactive({
      p <- faixas_plano()
      paste(apply(p$intervalos, 1, function(v) paste(format(signif(v, 6), trim = TRUE), collapse = "–")), collapse = ", ")
    })
    output$faixas_distancias_resumo <- shiny::renderUI({
      p <- faixas_plano(); unidade <- gradiente_unidade()
      fmt <- function(v) format(signif(v, 5), trim = TRUE, decimal.mark = ",")
      shiny::tags$ul(class = "small ps-3 mb-0",
        lapply(seq_along(p$nomes), function(i) shiny::tags$li(
          shiny::strong(paste0(p$nomes[i], ": ")),
          sprintf("%s a %s %s; %d UAs; intervalo entre UAs: %s %s.",
            fmt(p$intervalos[i, 1]), fmt(p$intervalos[i, 2]), unidade, p$quantidades[i], fmt(p$passos[i]), unidade))),
        if (length(p$lacunas)) shiny::tags$li(shiny::strong("Espaços entre faixas: "),
          paste(paste0(head(p$nomes, -1), " → ", tail(p$nomes, -1), ": ", fmt(p$lacunas), " ", unidade), collapse = "; ")),
        shiny::tags$li("Distâncias representam X; correspondem à distância física somente quando X mede distância."))
    })

    uas_por_faixa_n <- shiny::reactive(faixas_quantidades()[1])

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
      # Em faixas, cada UA recebe o X planejado pelos limites e espaçamentos.
      if (gradiente_em_faixas()) return(faixas_plano()$valores)
      modo <- ou_vazio(input$modo_estacoes, "igual")
      if (identical(modo, "livre")) {
        txt <- ou_vazio(input$valores_livres, "50, 100, 150, 200, 250, 300, 350, 400")
        partes <- trimws(unlist(strsplit(txt, ",")))
        valores <- suppressWarnings(as.numeric(partes))
        valores <- valores[is.finite(valores)]
        if (!length(valores)) valores <- c(50, 100, 150, 200, 250)
        return(valores)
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
    # Dois eixos: cada UA mantém seu par de valores previstos (X1, X2).
    estacoes_valores <- shiny::reactive({
      if (gradiente_categoria()) return(unlist(gradiente_categoria_valores(), use.names = FALSE))
      estacoes_valores_eixo1()
    })
    estacoes_valores2 <- shiny::reactive({
      v <- valores_eixo2()
      shiny::validate(shiny::need(length(v) == length(estacoes_valores_eixo1()), "Informe um X2 previsto para cada UA de X1."))
      v
    })

    # Estes lembretes ajudam a revisar escolhas, sem impor limiares universais.
    output$avaliacao_gradiente <- shiny::renderUI({
      shiny::req(identical(tipo_resolvido, "gradiente"))
      valores <- estacoes_valores()
      if (gradiente_em_faixas()) {
        avisos <- c(sprintf("%d faixas; quantidades %s; total %d UAs. O total não é um cálculo de tamanho amostral.",
          length(faixas_nomes()), paste(faixas_quantidades(), collapse = ", "), length(valores)),
          "Meça o valor do gradiente em cada UA e confira se as faixas não se sobrepõem.",
          "Mantenha as UAs de uma faixa espalhadas, não vizinhas; UAs próximas se parecem só pela proximidade.")
        avisos <- c(avisos, "As faixas organizam a coleta. A análise utiliza o X exato de cada UA; cobertura e variabilidade condicionam a identificação de curvatura.")
        return(shiny::tags$ul(class = "small", lapply(avisos, shiny::tags$li)))
      }
      avisos <- c(sprintf("%d estações planejadas; faixa de %g a %g %s. O total informado não é um cálculo de tamanho amostral.",
        length(valores), min(valores), max(valores), gradiente_unidade()),
        "Confira extremos, valores intermediários e distância física entre estações. O espaçamento escolhido não comprova independência.")
      if (gradiente_categoria()) avisos <- c(avisos, gradiente_categoria_cobertura_texto())
      if (gradiente_dois_eixos()) avisos <- c(avisos, "Confira se os dois eixos variam de forma independente (sem correlação forte entre eles); a interação só é estimável com combinações bem distribuídas.")
      if (length(valores) < 6L) avisos <- c(avisos, "Menos de 6 estações dificulta ajustar até uma reta; justifique o esforço com literatura e estudo piloto.")
      else if (length(valores) < 10L && !gradiente_dois_eixos()) avisos <- c(avisos, "A capacidade de identificar curvatura depende da distribuição de X, da amplitude, replicação e variabilidade.")
      if (anyDuplicated(valores)) avisos <- c(avisos, "Há valores repetidos no eixo: só conte como réplicas estações distintas cuja independência seja defensável.")
      if (identical(input$gradiente_fontes, "Uma fonte identificada")) avisos <- c(avisos,
        "Uma fonte limita o alcance da conclusão a esse sistema. Estações de referência ajudam a contextualizar, mas não demonstram causalidade.")
      if (identical(input$gradiente_fontes, "Várias fontes / sistemas")) avisos <- c(avisos,
        "Várias fontes exigem identificação do sistema e organização das estações dentro dele. Esta primeira ficha não gera automaticamente essa estrutura.")
      if (identical(input$gradiente_ambiente, "Rio / canal")) avisos <- c(avisos,
        "Confira afluentes, zonas de mistura e mudanças naturais do rio. Não adote uma distância universal de exclusão sem justificativa local.")
      if (gradiente_temporal()) avisos <- c(avisos,
        "Revisitas são medidas repetidas, não novas estações independentes. Cada linha representa uma UA em uma campanha; registre X e Y de cada visita.")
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
      if (tipo_resolvido == "longitudinal") return(long_plano()$coleta[c("ua_id", "grupo", "sitio", "coorte", "momento", "data_entrada", "dia_previsto", "data_prevista", "data_real", "tempo_decorrido_dias")])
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
      if (tipo_resolvido == "longitudinal") return(long_plano()$unidades)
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
        outro = paste0("Comparação ambiental descrita pelo pesquisador: ",
          if (nzchar(trimws(ou_vazio(input$comparacao_ambiental_outro, "")))) trimws(input$comparacao_ambiental_outro) else "A definir.",
          " As diferenças serão interpretadas como associações nos ambientes e no período estudados, sem estabelecer uma causa específica."),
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
          if (identical(input$tipo_unidade, "naturais")) "Unidades naturais." else if (identical(input$tipo_unidade, "estacao")) "Estação ou ponto de coleta: uma UA por linha; os itens físicos compõem a amostra dessa estação." else if (identical(tipo_resolvido, "transversal_comparativo") && isTRUE(input$tipo_unidade %in% unname(obs_tipos_unidade(TRUE))) && !identical(input$tipo_unidade, "na"))
            paste0(names(obs_tipos_unidade(TRUE))[match(input$tipo_unidade, obs_tipos_unidade(TRUE))], ": uma UA por linha. Descrição: ", ou_vazio(input$unidade_item, "a definir"), ".") else "Tipo de unidade não informado.",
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
      "Poucos tempos caracteriza estes exemplos, sem limite universal. Quantidades declaradas não calculam tamanho amostral nem poder."
    )
    orientacoes_longitudinal <- shiny::reactive({
      dic <- dicionario_dados()
      rbind(data.frame(secao = "Planejamento", campo = "Metodologia", orientacao = long_metodologia()),
        data.frame(secao = "Subamostras", campo = c("Coleta", "Análises por amostra"), orientacao = longitudinal_subamostras_texto(long_sub_config())),
        data.frame(secao = "Colunas", campo = dic$coluna, orientacao = dic$descricao),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_longitudinal)), orientacao = cuidados_longitudinal))
    })
    output$unidades_longitudinal <- DT::renderDT({
      tab <- unidades_longitudinal()
      opcoes <- obs_tabela_opcoes()
      if (tipo_resolvido == "longitudinal") {
        tab <- longitudinal_cadastro_exibicao(long_plano(), tab)
        opcoes$scrollX <- TRUE
      }
      DT::datatable(tab, rownames = FALSE, options = opcoes,
        class = if (tipo_resolvido == "longitudinal") "display compact cell-border stripe nowrap longitudinal-coleta" else "display")
    })
    output$orientacoes_longitudinal <- DT::renderDT({
      DT::datatable(orientacoes_longitudinal(), rownames = FALSE,
        colnames = c("Seção", "Campo", "Orientação"),
        class = "display compact cell-border stripe longitudinal-orientacoes",
        options = list(scrollX = FALSE, pageLength = 10, autoWidth = FALSE,
          columnDefs = list(list(width = "140px", targets = 0), list(width = "220px", targets = 1)),
          language = list(search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
            info = "Mostrando _START_ a _END_ de _TOTAL_ orientações", infoEmpty = "Nenhuma orientação",
            zeroRecords = "Nenhuma orientação encontrada", infoFiltered = "(de _MAX_ orientações)",
            paginate = list(previous = "Anterior", "next" = "Próxima"))))
    })
    output$calendario_longitudinal <- DT::renderDT({
      tab <- calendario_longitudinal()
      opcoes <- obs_tabela_opcoes()
      if (tipo_resolvido == "longitudinal") {
        tab <- longitudinal_cadastro_exibicao(long_plano(), tab)
        opcoes$scrollX <- TRUE
      }
      DT::datatable(tab, rownames = FALSE, options = opcoes,
        class = if (tipo_resolvido == "longitudinal") "display compact cell-border stripe nowrap longitudinal-coleta" else "display")
    })
    output$cuidados_longitudinal <- shiny::renderUI({ shiny::tags$ul(lapply(cuidados_longitudinal, shiny::tags$li)) })
    output$avisos_longitudinal <- shiny::renderUI({
      avisos <- character()
      dias <- dias_longitudinal()
      if (length(dias) > 6) avisos <- c(avisos, "Mais de seis momentos: confira se a pergunta é sobre uma série longa de poucos pontos. Nesse caso, use o Monitoramento.")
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
    # Sítios são definidos antes das UAs; a coleta lê este mesmo cadastro.
    # Os campos antigos continuam aceitos para planos e sessões legadas.
    sitios_memoria <- new.env(parent = emptyenv())
    config_sitios_categoria <- function(i) {
      legado <- input[[paste0("sitios_categoria_", i)]]
      numero <- input[[paste0("sitios_numero_", i)]]
      salvo <- sitios_memoria[[as.character(i)]]
      base <- if (!is.null(numero) && !is.null(salvo)) salvo else if (!is.null(legado)) {
        n_legado <- as.integer(ou_vazio(input[[id_amostra(i)]], ou_vazio(amostras_memoria[[chave_amostra(grupos_lista()[i])]], 5L)))
        ids <- obs_transversal_expandir_sitios(legado, n_legado, grupos_lista()[i])
        codigos <- unique(ids)
        data.frame(sitio = codigos, uas = vapply(codigos, function(s) sum(ids == s), integer(1)))
      } else data.frame(sitio = paste0("S", 1:3), uas = rep(3L, 3))
      if (is.null(numero)) return(if (!is.null(legado)) base else if (!is.null(salvo)) salvo else base)
      numero <- as.numeric(numero)
      shiny::validate(shiny::need(length(numero) == 1L && is.finite(numero) &&
        numero >= 0 && numero <= 50 && numero == floor(numero), "Informe de 0 a 50 sítios por categoria; 0 indica sítios a definir."))
      if (numero == 0L) return(data.frame(sitio = "", uas = sum(base$uas)))
      linhas <- lapply(seq_len(numero), function(j) {
        anterior <- if (!is.null(salvo) && nrow(salvo) >= j) salvo[j, ] else
          if (nrow(base) >= j && nzchar(base$sitio[j])) base[j, ] else data.frame(sitio = paste0("S", j), uas = 3L)
        codigo <- trimws(ou_vazio(input[[paste0("sitios_nome_", i, "_", j)]], anterior$sitio))
        n <- as.numeric(ou_vazio(input[[paste0("sitios_uas_", i, "_", j)]], anterior$uas))
        shiny::validate(shiny::need(nzchar(codigo), "Identifique cada sítio da categoria."),
          shiny::need(length(n) == 1L && is.finite(n) && n >= 1 && n == floor(n) && n <= 1000000,
            "Informe um número inteiro positivo de UAs em cada sítio (até 1.000.000)."))
        data.frame(sitio = codigo, uas = as.integer(n))
      })
      tab <- do.call(rbind, linhas)
      shiny::validate(shiny::need(!anyDuplicated(tab$sitio), "Use códigos de sítios distintos dentro da mesma categoria."))
      tab
    }
    sitios_config_transversal <- shiny::reactive({
      stats::setNames(lapply(seq_along(grupos_lista()), config_sitios_categoria), grupos_lista())
    })
    shiny::observe({
      if (!identical(tipo_resolvido, "transversal_comparativo") ||
          !identical(tipo_transversal(), "sitios_categorias")) return()
      for (i in seq_along(grupos_lista())) {
        tab <- tryCatch(config_sitios_categoria(i), error = function(e) NULL)
        if (is.null(tab)) next
        salvo <- sitios_memoria[[as.character(i)]]
        # Reduzir o número de sítios arquiva as linhas retiradas para restauração.
        if (!is.null(salvo) && nrow(salvo) > nrow(tab)) tab <- rbind(tab, salvo[seq.int(nrow(tab)+1L,nrow(salvo)), ])
        sitios_memoria[[as.character(i)]] <- tab
      }
    })
    uas_por_grupo <- shiny::reactive({
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
        return(vapply(sitios_config_transversal(), function(tab) as.integer(sum(tab$uas)), integer(1)))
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
        padrao <- 3L
        shiny::tags$tr(
          shiny::tags$td(categoria),
          if (segundo_fator()) shiny::tags$td(combinacoes$segundo[i]),
          if (identical(tipo_transversal(), "sitios_categorias")) {
            tab <- sitios_config_transversal()[[i]]
            shiny::tagList(
              shiny::tags$td(shiny::numericInput(ns(paste0("sitios_numero_", i)), NULL,
                value = if (all(!nzchar(tab$sitio))) 0L else nrow(tab), min = 0, max = 50, step = 1, width = "100%")),
              shiny::tags$td(shiny::span(class = "obs-sitios-total", sum(tab$uas))))
          } else shiny::tags$td(shiny::numericInput(ns(id_amostra(i)), NULL,
            value = shiny::isolate(ou_vazio(input[[id_amostra(i)]], ou_vazio(amostras_memoria[[chave_amostra(grupos[i])]], 5))), min = 1, step = 1, width = "100%")),
          shiny::tags$td(style = if (!isTRUE(input$amostras_compostas)) "display:none", shiny::numericInput(ns(id_amostra(i, TRUE)), NULL,
            value = shiny::isolate(ou_vazio(input[[id_amostra(i, TRUE)]], ou_vazio(amostras_memoria[[chave_amostra(grupos[i], TRUE)]], padrao))), min = 1, max = 50, step = 1, width = "100%"))
        )
      })
      composta <- isTRUE(input$amostras_compostas)
      tabela <- shiny::tags$table(class = "obs-amostra-tabela",
        shiny::tags$caption(class = "small text-muted", style = "caption-side: top; text-align: left;",
          sprintf("Cada UA é: %s. %s", ou_vazio(input$unidade_item, "item a definir"),
            if (composta) if (identical(composicao_transversal_modo(), "subamostras")) "Itens/UA indica subamostras medidas separadamente dentro de cada UA." else "Itens/UA indica itens misturados fisicamente no pool."
            else "Medição direta na UA; sem composição interna declarada.")),
        shiny::tags$thead(shiny::tags$tr(shiny::tags$th(ou_vazio(input$fator_nome, "Categoria")),
          if (segundo_fator()) shiny::tags$th(if (identical(tipo_transversal(), "tempo_fator")) "Ocasião" else ou_vazio(input$fator2_nome, "Segundo fator")),
          if (identical(tipo_transversal(), "sitios_categorias")) shiny::tags$th("Nº de sítios"),
          shiny::tags$th(if (identical(tipo_transversal(), "sitios_categorias")) "UAs (total)" else "UAs"), shiny::tags$th(style = if (!composta) "display:none", "Itens/UA"))),
        shiny::tags$tbody(linhas))
      tabela
    })

    # Campos de pool desigual por unidade (grupo ou estação)
    output$ui_pools_grupos <- shiny::renderUI({
      unidades <- unidades_pool()
      gradiente <- identical(tipo_resolvido, "gradiente")
      impacto <- identical(tipo_resolvido, "impacto")
      valores <- if (gradiente) estacoes_valores() else NULL
      if (gradiente) {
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
    itens_por_grupo <- shiny::reactive({
      if (tipo_resolvido == "longitudinal") return(stats::setNames(rep(1L, length(grupos_lista())), grupos_lista()))
      unidades <- unidades_pool()
      if (identical(tipo_resolvido, "gradiente") && !is.null(input$pool_faixas)) {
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
          padrao <- ou_vazio(amostras_memoria[[chave_amostra(unidades[i], TRUE)]],
            if (identical(input$composicao_ua, "subamostras")) 3L else 1L)
          if (identical(input$amostras_compostas, FALSE)) return(1L)
        }
        campo <- if (tipo_resolvido == "transversal_comparativo") id_amostra(i, TRUE) else paste0("pool_grupo_", i)
        valor <- as.numeric(ou_vazio(input[[campo]], padrao))
        shiny::validate(shiny::need(is.finite(valor) && valor >= 1 && valor == floor(valor), "Informe um número inteiro positivo de itens por UA."))
        as.integer(valor)
      }, integer(1))
      stats::setNames(vals, unidades)
    })

    composicao_transversal_modo <- shiny::reactive({
      # Sem o novo seletor, os valores legados continuam significando pool físico.
      if (identical(input$amostras_compostas, FALSE)) return("direta")
      modo <- ou_vazio(input$composicao_ua, "pool")
      shiny::validate(shiny::need(modo %in% c("subamostras", "pool"), "Escolha como os itens serão utilizados."))
      modo
    })
    item_composicao_transversal <- shiny::reactive({
      if (identical(composicao_transversal_modo(), "direta") || is.null(input$composicao_ua))
        return(ou_vazio(input$unidade_item, "item a definir"))
      ou_vazio(input$item_interno, "item a definir")
    })
    pools_por_grupo <- shiny::reactive({
      q <- itens_por_grupo()
      if (identical(tipo_resolvido, "transversal_comparativo"))
        return(obs_composicao_ua(composicao_transversal_modo(), q)$pool)
      if (identical(tipo_resolvido, "gradiente") &&
          identical(input$gradiente_subamostras, "Subamostras resumidas por estação")) q[] <- 1L
      q
    })
    subamostras_transversal <- shiny::reactive({
      obs_composicao_ua(composicao_transversal_modo(), itens_por_grupo())$subamostras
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
        return(shiny::p(class = "obs-nota", sprintf("Total: %d UAs · %d linhas · %d %s (%s).",
          sum(resumo$UAs), sum(resumo$UAs), sum(resumo[["Itens previstos"]]), if (identical(composicao_transversal_modo(), "subamostras")) "subamostras" else "itens", item_composicao_transversal())))
      }
      # No gradiente este espaço é o resumo do plano: estações, linhas e a
      # análise indicada (regressão), com aviso quando há poucas estações.
      if (identical(tipo_resolvido, "gradiente")) {
        n <- length(estacoes_valores())
        coluna <- gradiente_coluna()
        if (gradiente_em_faixas()) {
          return(shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
            shiny::tags$b(sprintf("✓ %d faixas; %d UAs = %d linhas. ", length(faixas_nomes()), n, n)),
            "Análise indicada: ", shiny::tags$b("Regressão com X contínuo"), "."))
        }
        if (gradiente_dois_eixos()) {
          return(shiny::div(class = "alert alert-success py-2 px-3 small mb-0",
            shiny::tags$b(sprintf("✓ %d pares previstos = %d UAs. ", n, n)),
            "Análise indicada: ", shiny::tags$b(sprintf("superfície de resposta, com %s e %s", coluna, gradiente2_coluna())), "."))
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
      shiny::h5(shiny::icon("layer-group"), num, " Subamostras e composição da UA")
    })
    output$titulo_variaveis_impacto <- shiny::renderUI({
      shiny::h5(shiny::icon("list-check"), " 3. Variáveis de resposta")
    })
    # Contagem ao vivo dos sítios, logo abaixo dos dois campos de quantidade.
    output$resumo_sitios_impacto <- shiny::renderUI({
      if(ba_embarcacoes()) return(shiny::p(class="small",sprintf("%d embarcações identificadas; o cadastro espacial permanece guardado separadamente.",nrow(ba_unidades()))))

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
      for (i in seq_len(n)) for (prefixo in c("var_nome_", "var_unidade_", "var_tipo_")) {
        campo <- paste0(prefixo, i)
        valor <- input[[campo]]
        if (!is.null(valor)) respostas_memoria[[campo]] <- valor
      }
    })
    output$ui_vars_resposta_campos <- shiny::renderUI({
      n_vars <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      # Exemplos orientam a montagem; no impacto os campos começam vazios
      # e a memória conserva inclusive valores apagados pelo usuário.
      if (identical(tipo_resolvido, "impacto")) {
        padroes_nome <- c("oxigenio_dissolvido", "turbidez", "condutividade", "amonia_total", "solidos_suspensos")
        padroes_unid <- c("mg/L", "NTU", "µS/cm", "mg/L", "mg/L")
      } else if (tipo_resolvido == "longitudinal") {
        padroes_nome <- c(if (tipo_longitudinal() == "entrada_escalonada") "peso" else "altura", "sobrevivencia")
        padroes_unid <- c(if (tipo_longitudinal() == "entrada_escalonada") "g" else "mm", "%")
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
            value = if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal", "impacto")) resposta_editada(paste0("var_nome_", i), if (tipo_resolvido == "longitudinal") nome_sug else "") else nome_sug, placeholder = "Nome da variável", width = "100%"),
          shiny::textInput(ns(paste0("var_unidade_", i)), NULL,
            value = if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal", "impacto")) resposta_editada(paste0("var_unidade_", i), if (tipo_resolvido == "longitudinal") unid_sug else "") else unid_sug,
            placeholder = if (tipo_resolvido == "transversal_comparativo") "Ex.: g ou cm" else "Unidade", width = "100%"),
          if (tipo_resolvido == "longitudinal") shiny::selectInput(ns(paste0("var_tipo_", i)), NULL,
            c("Contínua", "Contagem", "Proporção", "Binária", "Ordinal", "Nominal"),
            selected = resposta_editada(paste0("var_tipo_", i), if (nome_sug == "sobrevivencia") "Proporção" else "Contínua"), width = "100%")
        )
      })
      # Rótulos das colunas aparecem uma única vez, no topo da lista compacta.
      cabecalho <- shiny::div(class = "obs-var-cab",
        shiny::tags$span(class = "obs-var-rotulo", ""),
        shiny::tags$span(class = "small text-muted", style = "width: 100%;", "Nome da variável"),
        shiny::tags$span(class = "small text-muted", style = "width: 100%;", "Unidade de medida"),
        if (tipo_resolvido == "longitudinal") shiny::tags$span(class = "small text-muted", "Tipo")
      )
      campos <- do.call(shiny::tagList, c(list(cabecalho), itens))
      if (identical(tipo_resolvido, "transversal_comparativo") && n_vars > 2L)
        return(obs_ajuda_ui(sprintf("Editar as %d variáveis de resposta", n_vars), campos))
      campos
    })

    # Tabela Tidy Completa
    gradiente_temporal <- shiny::reactive(isTRUE(input$gradiente_acompanhar_tempo))
    gradiente_calendario <- shiny::reactive({
      n <- if (gradiente_temporal()) ou_vazio(input$gradiente_n_campanhas, 4) else 1
      passo <- ou_vazio(input$gradiente_intervalo, 30)
      shiny::validate(shiny::need(is.finite(n) && n >= 1 && n == floor(n), "Informe um número inteiro positivo de campanhas."),
        shiny::need(is.finite(passo) && passo >= 1 && passo == floor(passo), "Informe um intervalo inteiro positivo."))
      datas <- rep("", n)
      if (gradiente_temporal()) {
        inicio <- suppressWarnings(as.Date(ou_vazio(input$gradiente_data_inicio, as.character(Sys.Date()))))
        shiny::validate(shiny::need(length(inicio) == 1L && !is.na(inicio), "Informe a data da primeira campanha."))
        unidade <- ou_vazio(input$gradiente_intervalo_unidade, "dias")
        offset <- (seq_len(n) - 1L) * passo
        if (unidade == "meses") {
          meses <- seq(as.Date(format(inicio, "%Y-%m-01")), by = "month", length.out = max(offset) + 2L)
          datas <- as.character(meses[offset + 1L] + pmin(as.integer(format(inicio, "%d")), as.integer(meses[offset + 2L] - meses[offset + 1L])) - 1L)
        } else datas <- as.character(inicio + offset * if (unidade == "semanas") 7L else 1L)
      }
      data.frame(campanha = paste0("C", seq_len(n)), data_prevista = datas, stringsAsFactors = FALSE)
    })
    gradiente_campanhas_texto <- shiny::reactive({
      cal <- gradiente_calendario()
      if (!gradiente_temporal()) return("Uma campanha (C1).")
      sprintf("%d campanhas, de %s a %s, a cada %g %s; mesmas UAs em todas as visitas.", nrow(cal), cal$data_prevista[1], tail(cal$data_prevista, 1),
        ou_vazio(input$gradiente_intervalo, 30), ou_vazio(input$gradiente_intervalo_unidade, "dias"))
    })

    tabela_coleta_dados <- shiny::reactive({
      if (tipo_resolvido == "longitudinal") return(long_coleta())
      validar_tempo_transversal()
      # No gradiente há uma linha por estação, na ordem crescente dos valores,
      # com a coluna do gradiente preenchida e as respostas vazias.
      if (tipo_resolvido == "impacto") {
        if(ba_embarcacoes()) df <- impacto_ba_coleta(ba_unidades(),campanhas_impacto()) else {
        sitios <- sitios_impacto()
        campanhas <- campanhas_impacto()
        df <- impacto_registros_coleta(sitios, calendario_areas_impacto())
        names(df)[names(df) == "sitio"] <- unidade_coluna_nome()
        if (tipo_impacto() != "ba" && fator_nome_limpo() != "condicao") {
          shiny::validate(shiny::need(!fator_nome_limpo() %in% names(df),
            "Use um nome de condição diferente das colunas de área, sítio, campanha e subamostra."))
          df[[fator_nome_limpo()]] <- grupos_lista()[match(df$condicao, c("Impacto", "Referência"))]
        }
        df$local_id <- df$area_id
        df$sitio_id <- df[[unidade_coluna_nome()]]
        df$campanha_id <- df$campanha
        df$data <- ""
        df$status_coleta <- ""
        df$motivo_ausencia <- ""
        df$data_real <- ""
        df$esforco_real <- ""
        df$observacoes <- ""
        shiny::validate(shiny::need(!anyDuplicated(names(df)), "Use nomes distintos para sítio, condição e colunas de coleta."))

        }
      } else if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        codigos <- estacoes_codigos()
        pools <- pools_por_grupo()
        df <- data.frame(
          ua = codigos,
          faixa = rep(faixas_nomes(), times = faixas_quantidades()),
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
        if (gradiente_categoria()) {
          categoria_col <- gerar_nome_reduzido(ou_vazio(input$gradiente_categoria, "grupo"))
          shiny::validate(shiny::need(!categoria_col %in% c(names(df), "sitio_compartilhado"), "Use nomes distintos para categoria e eixos."))
          df[[categoria_col]] <- rep(gradiente_grupos(), gradiente_grupos_n())
          df$sitio_compartilhado <- ""
        }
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
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) {
        df$sitio <- unlist(sitios_transversal(), use.names = FALSE)
        df <- transversal_sitios_numerar(df, fator_col)
      }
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

      if (identical(tipo_resolvido, "gradiente")) {
        cal <- gradiente_calendario()
        shiny::validate(shiny::need(!any(c("campanha", "data_prevista", "data_real") %in% names(df)), "Use nomes de eixos e grupos diferentes de campanha, data_prevista e data_real."))
        df <- df[rep(seq_len(nrow(df)), each = nrow(cal)), , drop = FALSE]
        df$campanha <- rep(cal$campanha, times = length(estacoes_codigos()))
        if (gradiente_temporal()) {
          df$data_prevista <- rep(cal$data_prevista, times = length(estacoes_codigos()))
          df$data_real <- ""
          df[[gradiente_coluna()]] <- ""
          if (gradiente_dois_eixos()) df[[gradiente2_coluna()]] <- ""
        }
        rownames(df) <- NULL
        if (identical(gradiente_registro_interno(), "Subamostras resumidas por estação")) {
          df$subamostras_previstas <- rep(gradiente_subquantidades(), each = nrow(cal))
          df$n_medidas <- ""
        }
      }
      n_vars <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n_vars)) {
        col_nome <- gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)))
        if (tipo_resolvido %in% c("transversal_comparativo", "longitudinal", "impacto", "gradiente") &&
            col_nome %in% c(names(df), "lote_origem", "data_coleta", "observacoes", "subamostra", "subamostra_id")) {
          stop("Use nomes distintos para as respostas e para as colunas de identificação.", call. = FALSE)
        }
        df[[col_nome]] <- ""
      }
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        if (identical(composicao_transversal_modo(), "subamostras")) {
          df$subamostras_previstas <- rep(unname(subamostras_transversal()[grupos_lista()]), times = unname(uas_por_grupo()))
          df$n_medidas <- ""
        }
        df$lote_origem <- ""
        df$data_coleta <- ""
        df$observacoes <- ""
      }
      if(tipo_resolvido=="impacto") {
        covs <- trimws(strsplit(ou_vazio(input$impacto_covariaveis,""),",",fixed=TRUE)[[1]])
        covs <- covs[nzchar(covs)]
        cols <- vapply(covs,gerar_nome_reduzido,character(1))
        shiny::validate(shiny::need(!anyDuplicated(cols) && !any(cols %in% names(df)),"Use nomes distintos para covariáveis, respostas e identificadores."))
        for(nm in cols) df[[nm]] <- ""
      }
      if (anyDuplicated(names(df))) stop("Use nomes distintos para as respostas e para as colunas de identificação.", call. = FALSE)
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
        df <- df[c(setdiff(names(df), "ua_id"), "ua_id")]
      df
    })

    tabela_subamostras_planejadas <- shiny::reactive({ obs_tabela_subamostras(tabela_coleta_dados()) })
    output$tabela_subamostras_planejadas <- DT::renderDT({
      opcoes <- obs_tabela_opcoes(); opcoes$scrollX <- TRUE
      DT::datatable(tabela_subamostras_planejadas(), rownames = FALSE, options = opcoes)
    })

    # Dicionário de variáveis
    dicionario_dados <- shiny::reactive({
      if (tipo_resolvido == "longitudinal") return(long_dicionario())
      if (tipo_resolvido == "impacto") {
        if(ba_embarcacoes()) {
          tab<-tabela_coleta_dados()
          desc<-c(embarcacao_id="Código permanente da embarcação acompanhada",embarcacao="Nome editável da embarcação",campanha="Campanha/viagem: sequência única entre as fases",periodo="Antes ou depois",data_prevista="Data planejada",viagem_id="Embarcação × campanha; uma viagem nesta rodada",peixe="Peixe dentro da viagem",subamostra_id="Identificador da coleta do peixe, usado também pela bancada",data_real="Data realizada",esforco_real="Esforço efetivo",observacoes="Ausências e desvios")
          return(data.frame(coluna=names(tab),descricao=vapply(names(tab),function(nm) if(nm %in% names(desc))desc[[nm]] else "Resposta medida no peixe; preservar valor original e unidade declarada",character(1))))
        }
        nomes <- names(tabela_coleta_dados())
        respostas <- vapply(seq_len(max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))),
          function(i) gerar_nome_reduzido(ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i))), character(1))
        unidades <- vapply(seq_along(respostas), function(i) ou_vazio(input[[paste0("var_unidade_", i)]], "unidade"), character(1))
        descricao <- c("Sítio permanente; registre ambiente e fonte na aba sitios", "Campanha compartilhada por todos os sítios", "Antes, durante ou depois do início previsto do impacto", "Data indicativa no formato AAAA-MM-DD", "Medida interna ao sítio nesta campanha; não é réplica de impacto", "Data efetiva da coleta", "Esforço efetivamente realizado, com unidade definida no protocolo", "Desvios do protocolo e motivos de ausências")
        names(descricao) <- c(unidade_coluna_nome(), "campanha", "periodo", "data_prevista", "subamostra", "data_real", "esforco_real", "observacoes")
        descricao[c("area_id", "area", "condicao", "subamostra_id")] <- c("Identificador estável da área; liga sítios, visitas e subamostras",
          "Nome da área; renomeá-la não altera seus vínculos", "Condição interna: Impacto ou Referência",
          "Chave única de sítio, campanha e subamostra; independe do nome da área")
        descricao[c("local_id","sitio_id","campanha_id","data","status_coleta","motivo_ausencia")] <- c(
          "Identificador permanente do local (alias de area_id)","Identificador único do sítio no projeto", "Identificador temporal compartilhado; não confundir com controle",
          "Data realizada; preencher apenas após a coleta", "Situação da coleta: realizada, ausente ou parcial", "Motivo de ausência; não substituir por zero")
        covs <- trimws(strsplit(ou_vazio(input$impacto_covariaveis,""),",",fixed=TRUE)[[1]])
        covs <- covs[nzchar(covs)]
        if(length(covs)) descricao[vapply(covs,gerar_nome_reduzido,character(1))] <- paste("Covariável:",covs,"; unidade e nível de registro definidos no protocolo")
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
        if (gradiente_categoria()) df_dict <- rbind(df_dict, data.frame(
          coluna = c(gerar_nome_reduzido(ou_vazio(input$gradiente_categoria, "grupo")), "sitio_compartilhado"),
          tipo = c("Qualitativa nominal", "Identificador"), papel = c("Grupo preexistente", "Agrupamento quando houver"), unidade = "",
          descricao = c(paste(gradiente_grupos(), collapse = ", "), "Preencher somente quando as UAs compartilham sítio; não implica efeito aleatório automático.")))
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
        paste0("Quantidade de unidades físicas para compor a UA. Unidade declarada: ", item_pool, ". Pool = 1 indica ausência de mistura física; pool maior que 1 conta somente itens misturados. Subamostras medidas separadamente são registradas em subamostras_previstas e n_medidas, nunca nesta coluna.")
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
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) {
        df_dict$descricao[df_dict$coluna == unidade_col] <- "Número da UA dentro da categoria, reiniciado em 1 na próxima categoria. A sequência continua entre sítios do mesmo grupo. Use categoria + ua ou ua_id para identificar uma UA."
        df_dict <- rbind(df_dict, data.frame(coluna = "ua_id", tipo = "Identificador", papel = "Código único da UA no estudo", unidade = "",
          descricao = "Código formado por grupo e número local da UA: G1-UA1, G2-UA1. Liga coleta e medidas individuais sem confundir UAs de grupos diferentes.", stringsAsFactors = FALSE))
        df_dict$papel[df_dict$coluna == "replica"] <- "Ordem da UA na categoria"
        df_dict$descricao[df_dict$coluna == "replica"] <- "Número sequencial da UA dentro da categoria; não é o número de sítios nem comprova independência."
        df_dict <- rbind(df_dict, data.frame(coluna = "sitio", tipo = "Qualitativa nominal", papel = "Sítio dentro da categoria",
          unidade = "", descricao = "Sítio que contém a UA desta linha. O mesmo código pode repetir nas UAs do sítio e em categorias distintas; identifique o sítio pelo par categoria × sítio. Campo vazio indica definição pendente.", stringsAsFactors = FALSE))
      }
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
      if (identical(tipo_resolvido, "gradiente")) {
        df_dict <- rbind(df_dict, data.frame(coluna = "campanha", tipo = "Identificador temporal", papel = "Visita da mesma UA", unidade = "",
          descricao = "Código C1, C2, ...; revisitas não são novas UAs independentes."))
        if (gradiente_temporal()) {
          df_dict$descricao[df_dict$coluna %in% c(gradiente_coluna(), if (gradiente_dois_eixos()) gradiente2_coluna())] <- "Valor real de X medido nesta UA e nesta campanha; não copiar automaticamente a previsão espacial."
          df_dict <- rbind(df_dict, data.frame(coluna = c("data_prevista", "data_real"), tipo = "Data", papel = c("Planejamento", "Registro da visita"), unidade = "AAAA-MM-DD",
            descricao = c("Data calculada pelo início e intervalo declarados.", "Data efetiva da visita; preencher após a coleta.")))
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
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(composicao_transversal_modo(), "subamostras") ||
          identical(tipo_resolvido, "gradiente") && identical(gradiente_registro_interno(), "Subamostras resumidas por estação")) {
        df_dict <- rbind(df_dict, data.frame(
          coluna = c("subamostras_previstas", "n_medidas"), tipo = c("Contagem planejada", "Contagem observada"),
          papel = "Medidas internas à UA", unidade = "subamostras",
          descricao = c("Quantidade planejada de subamostras medidas separadamente. Não representa pool físico nem novas UAs.",
            "Quantidade efetivamente medida para formar o resumo desta UA; preencher após a coleta.")))
        respostas_dict <- df_dict$papel == "Resposta"
        df_dict$descricao[respostas_dict] <- paste(df_dict$descricao[respostas_dict], "Resumo por UA conforme o protocolo; preserve medidas individuais na tabela subamostras.")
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
      if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
        df_dict <- df_dict[match(names(tabela_coleta_dados()), df_dict$coluna), , drop = FALSE]
      df_dict
    })

    # Badge de contagem
    output$badge_total_uas <- shiny::renderUI({
      if(ba_embarcacoes()) return(shiny::span(class="badge bg-primary",sprintf("%d embarcações · %d viagens · %d peixes",nrow(ba_unidades()),nrow(ba_unidades())*nrow(campanhas_impacto()),nrow(tabela_coleta_dados()))))

      # No gradiente o total é o número de estações, que é o número de linhas.
      if (identical(tipo_resolvido, "gradiente")) {
        n <- length(estacoes_valores())
        if (gradiente_em_faixas()) return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d faixas; %d UAs = %d linhas", length(faixas_nomes()), n, n)))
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
        pl <- long_plano()
        return(shiny::tags$span(class = "badge bg-primary fs-6 px-3 py-2",
          sprintf("%d registros previstos · %d UAs distintas", nrow(pl$coleta), nrow(pl$unidades))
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
      if (tipo_resolvido == "longitudinal") {
        df <- longitudinal_coleta_exibicao(long_plano(), df, unidade_coluna_nome())
        opcoes <- obs_tabela_opcoes()
        opcoes$scrollX <- TRUE
        opcoes$autoWidth <- TRUE
        opcoes$dom <- "tip"
        opcoes$order <- list()
        opcoes$columnDefs <- list(list(width = "90px", targets = 0),
          list(width = "110px", targets = which(grepl("^data_|dias|dia_previsto", names(df))) - 1L))
        return(DT::datatable(df, rownames = FALSE, options = opcoes,
          class = "display compact cell-border stripe nowrap longitudinal-coleta"))
      }
      if(tipo_resolvido=="impacto") df <- apresentar_tabela_impacto(df)
      DT::datatable(
        df,
        options = list(
          pageLength = 10,
          scrollX = FALSE,
          dom = "tip",
          order = if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) list() else list(list(0, "asc")),
          # A tradução síncrona evita inicialização pendente quando o transversal
          # troca suas colunas (respostas, coordenadas ou segundo fator).
          language = list(
            search = "Buscar:", lengthMenu = "Mostrar _MENU_ linhas",
            zeroRecords = "Nenhuma ocorrência encontrada", emptyTable = "Nenhum dado disponível",
            infoEmpty = "0 linhas", info = "Mostrando _START_ a _END_ de _TOTAL_ linhas",
            infoFiltered = "(consulta sobre _MAX_ linhas)",
            paginate = list(first = "Primeira", previous = "Anterior", "next" = "Próxima", last = "Última")
          )
        ),
        rownames = FALSE,
        class = "display compact cell-border stripe"
      )
    })

    # Texto formatado da seção de metodologia para artigo
    metodologia_impacto_topicos <- shiny::reactive({
      if(ba_embarcacoes()) return(c(Delineamento="BA — mesmas embarcações antes e depois, sem controle contemporâneo",
        `Unidades e coletas`=sprintf("%d embarcações; %d viagens/campanhas por embarcação; %d peixes previstos. Embarcação → viagens → peixes.",nrow(ba_unidades()),nrow(campanhas_impacto()),nrow(tabela_coleta_dados())),
        Respostas=paste(vapply(seq_len(ou_vazio(input$n_vars_resposta,2)),function(i)paste0(ou_vazio(input[[paste0("var_nome_",i)]],paste0("resposta_",i))," (",ou_vazio(input[[paste0("var_unidade_",i)]],"unidade a definir"),")"),character(1)),collapse="; "),
        Evento=ou_vazio(input$impacto_evento,"A definir"),Procedimentos=ou_vazio(input$impacto_protocolo,"A definir"),
        Agregação=ou_vazio(input$impacto_agregacao,"Preservar observações originais; não impor médias"),
        Calendário=paste(paste(campanhas_impacto()$campanha,campanhas_impacto()$periodo,campanhas_impacto()$data_prevista),collapse="; "),
        Padronização=ou_vazio(input$impacto_janela,"A definir"),Falhas=ou_vazio(input$impacto_falhas,"A registrar"),
        Bancada=sprintf("%d réplicas analíticas por peixe; %s",ou_vazio(input$impacto_n_analiticas,0),ou_vazio(input$impacto_bancada,"sem protocolo declarado")),
        Limites="Viagens e peixes não são embarcações independentes; mesmos meses não eliminam diferenças entre anos."))

      r <- resumo_areas_impacto()
      calendario_areas <- calendario_areas_impacto()
      antes <- vapply(r$area_id, function(id) sum(calendario_areas$area_id == id & calendario_areas$periodo == "Antes"), integer(1))
      depois <- vapply(r$area_id, function(id) sum(calendario_areas$area_id == id & calendario_areas$periodo == "Depois"), integer(1))
      valor <- function(id) trimws(ou_vazio(input[[id]], ""))
      quantidade <- function(n, singular) paste(n, ifelse(n == 1L, singular, paste0(singular, "s")))
      campos <- function(ids) {
        if (tipo_impacto() == "ci") ids <- ids[names(ids) != "impacto_durante"]
        preenchidos <- vapply(names(ids), valor, character(1))
        if (!any(nzchar(preenchidos))) return("A definir")
        paste(paste0(unname(ids), ": ", ifelse(nzchar(preenchidos), preenchidos, "A definir")), collapse = "; ")
      }
      delineamento <- switch(tipo_impacto(),
        ci = "CI — Controle–Impacto: comparar impacto e referência após a mudança",
        ba = "BA — Antes–Depois: comparar os mesmos sítios antes e depois da mudança",
        baci_assimetrico = "BACI assimétrico: números diferentes de locais nas condições, antes e depois",
        baci = "BACI — Antes–Depois / Controle–Impacto: comparar a mudança no impacto com a mudança nas referências")
      espacial <- c(escala_tamanho_sitio = "Tamanho do sítio", escala_entre_sub = "Entre subamostras", escala_entre_sitios = "Entre sítios")
      if (tipo_impacto() != "ba") espacial <- c(espacial, escala_controle = "Até a referência")
      calendario <- if (length(unique(antes)) > 1L || length(unique(depois)) > 1L)
        sprintf("%d a %d campanhas por área, %s", min(r$Campanhas), max(r$Campanhas),
          if (tipo_impacto() == "ci") "após a mudança" else "antes e depois da mudança")
      else if (tipo_impacto() == "ci") paste(quantidade(depois[1], "campanha"), "após a mudança")
      else sprintf("%s antes e %d depois", quantidade(antes[1], "campanha"), depois[1])
      if (any(calendario_areas$periodo == "Durante")) calendario <- paste0(calendario, "; durante: ", length(unique(calendario_areas$campanha[calendario_areas$periodo == "Durante"])), " campanhas")
      topicos <- c(
        Delineamento = delineamento,
        `Data do evento` = if(!identical(input$impacto_datas_definidas,FALSE) && !is.null(input$impacto_inicio) && length(input$impacto_inicio) && !is.na(input$impacto_inicio) && nzchar(as.character(input$impacto_inicio))) as.character(input$impacto_inicio) else "A definir",
        `Unidades de coleta` = paste("Sítio:",ou_vazio(input$impacto_unidade_tipo,"a definir"),"; subamostra:",ou_vazio(input$impacto_sub_tipo,"a definir")),
        `Locais e amostragem` = paste(sprintf("%s (%s): %s, %s por sítio e campanha",
          r$nome, r$condicao, quantidade(r$n_sitios, "sítio"), paste(r$Subamostras_por_sitio, "subamostras")), collapse = "; "),
        `Bancada` = sprintf("%s repetições analíticas por observação, separadas dos registros de campo. Preserve os valores originais vinculados à subamostra_id.", ou_vazio(input$impacto_n_analiticas, 0)),
        `Plano operacional` = campos(c(impacto_durante = "Datas de campanhas durante", impacto_evento = "Evento ou intervenção e empreendimento", impacto_revisita = "Unidade acompanhada e regra de revisita (ex.: embarcação)", impacto_agregacao = "Observação de campo e regra de agregação, se houver", impacto_bancada = "Réplicas analíticas por observação e protocolo de bancada", impacto_justificativa = "Zona de influência, distâncias e justificativa", impacto_falhas = "Falhas de coleta e alterações de protocolo")),
        `Seleção e coleta` = campos(c(impacto_criterios = "Critérios", impacto_protocolo = "Procedimentos e esforço")),
        Calendário = if(all(!nzchar(campanhas_impacto()$data_prevista))) paste0(calendario,"; datas a definir. Identificadores em Campanhas e medições.") else
          sprintf("%s; intervalo de %d %s. Datas completas em Campanhas e medições.",calendario,
            inteiro_impacto(input$impacto_intervalo,2),if(inteiro_impacto(input$impacto_intervalo,2)==1L)"mês" else "meses"),
        `Revisitas e janela` = sprintf("Mesmas unidades: %s; mesma janela entre unidades: %s.",if(isTRUE(input$impacto_revisitar))"confirmado" else "a conferir",if(isTRUE(input$impacto_mesma_janela))"confirmado" else "a conferir"),
        Padronização = campos(c(impacto_janela = "Janela e ordem de visita", impacto_covariaveis = "Covariáveis e condições relevantes")),
        `Escalas espaciais` = campos(espacial))
      if (nzchar(valor("impacto_registro"))) topicos <- c(topicos, `Registro do plano` = valor("impacto_registro"))
      topicos
    })
    if(tipo_resolvido=="impacto") {
      shiny::observeEvent(input$impacto_carregar_minuta,{
        t <- metodologia_impacto_topicos()
        shiny::updateTextAreaInput(session,"impacto_texto_editado",value=paste(c(paste0(names(t),": ",t),limite_impacto(tipo_impacto())),collapse="\n\n"))
      })
      output$impacto_minuta_aviso <- shiny::renderUI({if(nzchar(trimws(ou_vazio(input$impacto_texto_editado,"")))) shiny::p(class="small text-primary","Minuta editada em uso. Após mudar o plano, atualize o texto ou limpe a edição para regenerar.")})
    }
    # Só rótulos e exemplos de preenchimento mudam; respostas digitadas são mantidas.
    shiny::observeEvent(input$tipo_transversal, {
      if (!identical(tipo_resolvido, "transversal_comparativo")) return()
      sitios <- identical(tipo_transversal(), "sitios_categorias")
      shiny::updateTextAreaInput(session, "pergunta", placeholder = if (sitios)
        "A resposta difere entre habitats, considerando os sítios de cada habitat?" else
        "Ex.: Como a composição lipídica varia entre espécies de peixes?")
      shiny::updateTextInput(session, "fator_nome", placeholder = if (sitios) "Ex.: habitat, região" else "Ex.: especie, sexo, local, estagio")
      shiny::updateTextInput(session, "fator_niveis", placeholder = if (sitios) "Ex.: Natural, Artificial; cada categoria terá seus próprios sítios" else
        "Ex.: Tambaqui, Gurijuba, Pescada Amarela (espécies) ou Macho, Fêmea (sexos)")
      shiny::updateTextInput(session, "unidade_item", placeholder = if (sitios)
        "Ex.: transecto; estrutura de fixação de alga; parcela dentro do sítio" else
        "Ex.: peixe; garrafa de água (1 L); trecho de canal")
      shiny::updateTextAreaInput(session, "criterios_coleta", label = if (sitios)
        "Seleção dos sítios e das UAs dentro deles:" else "Critérios de inclusão e forma de seleção:",
        placeholder = if (sitios) "Critérios para os sítios de cada categoria; seleção, espaçamento e esforço das UAs em cada sítio." else
          "Quais unidades podem participar e como serão escolhidas em cada grupo?")
      shiny::updateTextAreaInput(session, "procedimentos_coleta", placeholder = if (sitios)
        "Identificação categoria–sítio–UA, esforço por UA, medição, conservação e resumo das subamostras, quando houver." else
        "Descreva como o material será conservado, preparado e medido, quando aplicável.")
    }, ignoreNULL = FALSE)
    shiny::observeEvent(grupos_lista(), {
      grupos <- grupos_lista()
      atual <- shiny::isolate(input$sitios_categoria_editar)
      escolhas <- stats::setNames(as.character(seq_along(grupos)), grupos)
      shiny::updateSelectInput(session, "sitios_categoria_editar", choices = escolhas,
        selected = if (length(atual) == 1L && atual %in% unname(escolhas)) atual else "1")
    }, ignoreNULL = FALSE)
    output$sitios_transversal_campos <- shiny::renderUI({
      shiny::req(identical(tipo_transversal(), "sitios_categorias"))
      grupos <- grupos_lista()
      shiny::tagList(lapply(seq_along(grupos), function(i) {
        # Só a quantidade de sítios recria os campos; editar uma UA não tira o foco.
        numero <- input[[paste0("sitios_numero_", i)]]
        tab <- shiny::isolate(config_sitios_categoria(i))
        shiny::conditionalPanel(sprintf("input['%s'] == '%d'", ns("sitios_categoria_editar"), i),
          if (all(!nzchar(tab$sitio))) shiny::p(class = "obs-nota", "Informe o número de sítios na tabela acima para distribuir as UAs.") else
            shiny::tags$table(class = "obs-amostra-tabela obs-sitios-editor",
              shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Sítio"), shiny::tags$th("UAs neste sítio"))),
              shiny::tags$tbody(lapply(seq_len(nrow(tab)), function(j) shiny::tags$tr(
                shiny::tags$td(shiny::textInput(ns(paste0("sitios_nome_", i, "_", j)), NULL, tab$sitio[j], width = "100%")),
                shiny::tags$td(shiny::numericInput(ns(paste0("sitios_uas_", i, "_", j)), NULL, tab$uas[j], min = 1, step = 1, width = "100%")))))))
      }))
    })
    sitios_transversal <- shiny::reactive({
      if (!identical(tipo_transversal(), "sitios_categorias")) return(list())
      lapply(sitios_config_transversal(), function(tab) rep(tab$sitio, tab$uas))
    })
    output$sitios_transversal_sintese <- shiny::renderUI({
      shiny::req(identical(tipo_transversal(), "sitios_categorias"))
      sitios <- sitios_transversal()
      shiny::tags$ul(class = "obs-sitios-sintese small", lapply(names(sitios), function(g) {
        x <- sitios[[g]]; definidos <- x[nzchar(x)]; contagem <- table(factor(definidos, levels = unique(definidos)))
        shiny::tags$li(shiny::strong(paste0(g, ": ")),
          if (!length(definidos)) sprintf("%d UAs; sítios a definir.", length(x)) else
            paste0(length(contagem), " sítios · ", length(x), " UAs · ",
              paste(sprintf("%s: %d UAs", names(contagem), as.integer(contagem)), collapse = "; ")))
      }))
    })
    pendencias_transversal <- shiny::reactive({
      campos <- c(pergunta = "Pergunta do estudo", local_periodo = "Local previsto", periodo_coleta = "Período previsto",
        fator_nome = "Fator de comparação", fator_niveis = "Grupos do fator",
        criterios_coleta = "Critérios de inclusão e seleção", procedimentos_coleta = "Procedimentos de medição",
        unidade_item = "Item ou porção física", analise_planejada_transversal = "Análise planejada")
      faltam <- unname(campos[vapply(names(campos), function(id) !nzchar(trimws(ou_vazio(input[[id]], ""))), logical(1))])
      if (identical(input$tipo_unidade, "na") || is.null(input$tipo_unidade)) faltam <- c(faltam, "Tipo de unidade amostral")
      if (identical(tipo_transversal(), "dois_fatores")) for (id in c("fator2_nome", "fator2_niveis"))
        if (!nzchar(trimws(ou_vazio(input[[id]], "")))) faltam <- c(faltam, if (id == "fator2_nome") "Segundo fator" else "Grupos do segundo fator")
      if (identical(tipo_transversal(), "tempo_fator") && !nzchar(trimws(ou_vazio(input$ocasioes_transversal, "")))) faltam <- c(faltam, "Ocasiões ou períodos")
      if (identical(composicao_transversal_modo(), "pool") && any(pools_por_grupo() > 1) && !nzchar(trimws(ou_vazio(input$protocolo_pool, "")))) faltam <- c(faltam, "Formação do pool")
      if (identical(composicao_transversal_modo(), "subamostras") && !nzchar(trimws(ou_vazio(input$protocolo_subamostras, "")))) faltam <- c(faltam, "Medição e resumo das subamostras")
      if (identical(tipo_transversal(), "tempo_fator") && !identical(input$unidades_tempo, "novas")) faltam <- c(faltam, "Enquadramento das unidades no tempo")
      if (identical(tipo_transversal(), "sitios_categorias")) {
        for (i in seq_along(grupos_lista())) if (!any(nzchar(sitios_transversal()[[i]])))
          faltam <- c(faltam, paste("Identificar sítios de", grupos_lista()[i]))
      }
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n)) for (prefixo in c("var_nome_", "var_unidade_", "var_tipo_"))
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
      if (identical(composicao_transversal_modo(), "subamostras")) cuidados <- c(cuidados,
        "Subamostras: preserve as medidas individuais, seus códigos e a UA de origem. Resuma conforme a resposta e registre n_medidas; médias, medianas ou somas não são misturas físicas e não aumentam o n de UAs.")
      if (any(pools > 1)) cuidados <- c(cuidados,
        "Pool físico: defina os itens, as contribuições de massa ou volume e o consumo dos ensaios. Evite compartilhar itens entre UAs ou misturar grupos do estudo.")
      if (length(unique(pools)) > 1) cuidados <- c(cuidados,
        "Pools de tamanhos diferentes podem alterar a variabilidade. Considere a composição e as contribuições de cada item na análise; o pool não determina o teste.")
      if (isTRUE(input$repeticoes_bancada)) cuidados <- c(cuidados,
        "Repetições de bancada avaliam a precisão da medição, sem aumentar o n. Preserve as leituras e defina o tratamento conforme a resposta e o protocolo; a média não é obrigatória para todos os ensaios.")
      if (isTRUE(input$origem_lotes)) cuidados <- c(cuidados,
        "Origem por lote: registre lote_origem e avalie a dependência entre UAs de um mesmo lote. Vários indivíduos do lote não replicam sua origem.")
      if (nzchar(trimws(origem_lotes_transversal()))) cuidados <- c(cuidados,
        paste("Seleção por origem ou lote declarada:", origem_lotes_transversal()))
      if (identical(tipo_transversal(), "sitios_categorias")) cuidados <- c(cuidados,
        "Sítios aninhados: categoria → sítio → UA. Sítios fornecem replicação espacial entre categorias; UAs no mesmo sítio compartilham condições. Mais UAs ou subamostras não substituem mais sítios. Considere o agrupamento no modelo e evite confundir categoria com época de coleta.")
      if (identical(tipo_transversal(), "tempo_fator")) cuidados <- c(cuidados,
        if (identical(input$unidades_tempo, "repetidas")) "As mesmas UAs são acompanhadas: revise o plano no Longitudinal comparativo. Não as trate como grupos independentes."
        else "Ocasiões diferentes: use UAs novas em cada ocasião e registre as datas reais. Avalie sazonalidade e condições de coleta ao comparar grupo × tempo.")
      if (estacao_transversal()) cuidados <- c(cuidados,
        "Estações: hidrodinâmica, conectividade e estudo-piloto devem orientar o espaçamento. Não existe distância universal que garanta independência.",
        cuidados_transversal_distancias)
      cuidados <- c(cuidados, cuidados_transversal_janela)
      cuidados
    })
    output$cuidados_transversal_ui <- shiny::renderUI({
      cuidados <- cuidados_transversal_plano()
      if (identical(tipo_transversal(), "sitios_categorias")) {
        textos <- obs_transversal_sitios_modelo()
        return(shiny::div(class = "obs-modelo-sitios",
          lapply(4:6, function(i) shiny::tags$section(shiny::h6(names(textos)[i]), shiny::p(unname(textos[i])))),
          obs_ajuda_ui("Demais cuidados deste plano", shiny::tags$ul(lapply(cuidados, shiny::tags$li)))))
      }
      lista <- function(x) shiny::tags$ul(class = "obs-modelo-cuidados ps-3 mb-0", lapply(x, shiny::tags$li))
      if (length(cuidados) > 4L) shiny::tagList(lista(utils::head(cuidados, 2L)),
        obs_ajuda_ui(sprintf("Ler os %d cuidados deste plano", length(cuidados)), lista(cuidados)))
      else lista(cuidados)
    })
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
      if (nzchar(trimws(origem_lotes_transversal()))) selecao <- paste(selecao,
        "Origem ou lote:", origem_lotes_transversal())
      procedimentos <- ou_vazio(input$procedimentos_coleta, "A definir.")
      grupos <- paste(sprintf("%s: %d UAs", resumo$Grupo, resumo$UAs), collapse = "; ")
      composicao <- if (identical(composicao_transversal_modo(), "subamostras"))
        paste0("Subamostras medidas separadamente (", item_composicao_transversal(), "): ",
          paste(sprintf("%s = %d por UA", resumo$Grupo, resumo[["Itens por UA"]]), collapse = "; "),
          ". As medidas individuais serão preservadas e as respostas resumidas por UA conforme o protocolo: ",
          ou_vazio(input$protocolo_subamostras, "A definir."), " Não haverá mistura física; a média é um resumo, não um pool.")
        else if (all(resumo[["Itens por UA"]] == 1L)) "Não haverá amostra composta; cada UA terá um item físico."
        else paste0("Itens por UA: ", paste(sprintf("%s = %d", resumo$Grupo, resumo[["Itens por UA"]]), collapse = "; "),
          ". Itens misturados: ", item_composicao_transversal(), ". Formação do pool: ", ou_vazio(input$protocolo_pool, "A definir."))
      if (identical(tipo_transversal(), "sitios_categorias")) {
        sitios <- sitios_transversal()
        grupos <- paste(vapply(names(sitios), function(g) {
          x <- sitios[[g]]; tab <- table(factor(x[nzchar(x)], levels = unique(x[nzchar(x)])))
          if (!length(tab)) return(sprintf("%s: %d UAs; sítios a definir", g, length(x)))
          paste0(g, ": ", length(tab), " sítios, ", length(x), " UAs (",
            paste(sprintf("%s: %d UAs", names(tab), as.integer(tab)), collapse = "; "), ")")
        }, character(1)), collapse = "; ")
      }
      espacial <- character()
      if (estacao_transversal()) {
        if (nzchar(trimws(ou_vazio(input$espacamento_minimo_m, "")))) espacial <- c(espacial, paste("Espaçamento declarado:", input$espacamento_minimo_m, "m."))
        if (nzchar(trimws(ou_vazio(input$justificativa_espacamento, "")))) espacial <- c(espacial, paste("Justificativa espacial:", input$justificativa_espacamento))
        if (isTRUE(input$registrar_coordenadas)) espacial <- c(espacial, sprintf("Coordenadas previstas em WGS 84; precisão horizontal planejada de até %d m.", as.integer(ou_vazio(input$precisao_gps_m, 5))))
      }
      topicos <- c(`Delineamento e comparação` = paste("Será realizado um estudo observacional transversal comparativo de", comparacao,
        paste0("(", paste(resumo$Grupo, collapse = ", "), ")."), descricao),
        `Local e período` = ou_vazio(local_periodo_transversal(), "A definir."),
        `Grupos e unidades amostrais` = paste(sprintf("Estão previstas %d unidades amostrais, uma por linha da planilha.", sum(resumo$UAs)),
          paste0(grupos, ". UA declarada: ", ou_vazio(input$unidade_item, "A definir"), "."), composicao),
        `Seleção e coleta` = paste(selecao, paste(espacial, collapse = " ")),
        `Variáveis e medição` = paste(paste(respostas, collapse = "; "), "— Procedimentos:", procedimentos))
      if (tempo && identical(input$unidades_tempo, "repetidas")) {
        topicos["Delineamento e comparação"] <- paste("A comparação de", comparacao, "acompanhará as mesmas UAs.", descricao)
        topicos["Grupos e unidades amostrais"] <- "As quantidades transversais não representam unidades distintas neste acompanhamento. Defina as UAs e os registros por visita no módulo longitudinal."
      }
      if (nzchar(trimws(ou_vazio(input$analise_planejada_transversal, "")))) topicos <- c(topicos,
        `Análise planejada` = input$analise_planejada_transversal)
      if (identical(tipo_transversal(), "sitios_categorias")) topicos <- c(topicos,
        `Estrutura e análise a revisar` = paste(
          "A comparação entre categorias deverá considerar os sítios aninhados e as UAs dentro deles.",
          "Para resposta contínua, um modelo misto com categoria fixa e intercepto aleatório por sítio dentro da categoria é uma possibilidade a revisar:",
          "resposta ~ categoria + (1 | categoria:sitio). A adequação depende da resposta, replicação e diagnósticos.",
          "Contagens, proporções e composição de comunidades requerem especificações próprias; subamostras e repetições de bancada não aumentam a replicação espacial."))
      topicos
    })
    texto_metodologia_artigo_str <- shiny::reactive({
      if (tipo_resolvido == "longitudinal") return(long_metodologia())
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
        limites <- if (gradiente_em_faixas()) faixas_limites_texto() else trimws(ou_vazio(input$faixas_limites, ""))
        abertura <- if (gradiente_em_faixas()) sprintf("Prevê-se um estudo observacional com o gradiente de %s (%s) dividido em %d faixas ordenadas (%s)%s, com quantidades %s por faixa (%d no total). A UA é a réplica; medidas internas não são réplicas. O valor do gradiente será medido em cada UA, e a independência das UAs deverá ser justificada pelo contexto espacial.",
          nome_extenso, unidade, length(faixas_nomes()), paste(faixas_nomes(), collapse = ", "),
          if (nzchar(limites)) paste0(", com limites ", limites) else "", paste(faixas_quantidades(), collapse = ", "), n)
        else if (gradiente_categoria()) sprintf("Prevê-se um estudo de gradiente × categoria com %d UAs independentes; grupos: %s. Quantidades: %s. Amplitudes previstas por grupo: %s. Sítios compartilhados: %s.", n, paste(gradiente_grupos(), collapse = ", "), paste(gradiente_grupos_n(), collapse = ", "), paste0(gradiente_categoria_amplitudes_texto(), if (nzchar(ou_vazio(input$gradiente_grupos_amplitudes, ""))) paste0("; notas: ", input$gradiente_grupos_amplitudes) else ""), ou_vazio(input$gradiente_sitios, "Não informados"))
        else if (gradiente_dois_eixos()) sprintf("Prevê-se um estudo observacional com dois gradientes contínuos, %s (%g a %g %s) e %s (%g a %g %s), com %d estações, distribuídas nas combinações ambientalmente disponíveis. Cada estação será identificada como unidade de registro; sua independência deverá ser justificada pelo contexto espacial e pelo processo estudado.",
          nome_extenso, min(estacoes_valores_eixo1()), max(estacoes_valores_eixo1()), unidade,
          ou_vazio(input$gradiente2_nome, "profundidade"), min(valores_eixo2()), max(valores_eixo2()), gradiente2_unidade(), n)
        else sprintf("Prevê-se um estudo observacional com %d estações ao longo de %s (%g a %g %s), com distribuição %s. Cada estação será identificada como unidade de registro; sua independência deverá ser justificada pelo contexto espacial e pelo processo estudado.",
            n, nome_extenso, min(valores), max(valores), unidade, espacamento)
        analise_txt <- if (gradiente_em_faixas()) "A resposta será relacionada ao X exato medido em cada UA por regressão contínua, com termos não lineares quando pertinentes. As faixas organizam a coleta; somente seus rótulos permitem comparar categorias, não o gradiente planejado. Uma fonte isolada limita a generalização; revisitas não aumentam o número de UAs independentes."
          else if (gradiente_dois_eixos()) "A resposta será relacionada aos dois gradientes por regressão linear múltipla, com termo de interação quando cabível, avaliando a forma das relações, a correlação entre os eixos, a distribuição da resposta e possíveis dependências espaciais ou temporais. Revisitas não aumentam o número de estações independentes."
          else "A análise deverá relacionar a resposta ao gradiente medido, considerando a forma da relação, a distribuição da resposta e possíveis dependências espaciais ou temporais. Uma fonte isolada limita a generalização; revisitas não aumentam o número de estações independentes. O registro distingue UA e campanha; vários sistemas exigem identificação adicional."
        if (gradiente_categoria()) analise_txt <- "Avaliar X, grupo e interação X × grupo; uma reta por grupo quando as relações forem lineares; ANCOVA quando as retas forem paralelas. Distinguir nível, inclinação e forma: interação isolada não testa igualdade completa das curvas. Dependência por sítio somente conforme a organização real."
        paragrafos <- c(
          paste("UA:", ou_vazio(input$gradiente_ua, "A definir"), "— Seleção:", ou_vazio(input$gradiente_estrategia, "A definir"), "— Lacunas:", ou_vazio(input$gradiente_lacunas, "A avaliar")),
          "ORIENTAÇÃO INICIAL — Minuta de planejamento, sujeita à revisão na literatura específica. Não constitui um delineamento validado nem um relato de coleta realizada.",
          abertura,
          paste("Ambiente:", ou_vazio(input$gradiente_ambiente, "A definir"),
            "— Origem:", ou_vazio(input$gradiente_fontes, "Gradiente ambiental sem fonte pontual")),
          paste("Referências espaciais previstas:", ou_vazio(input$gradiente_referencia, "A definir e justificar quando cabíveis.")),
          paste("Registro dentro da estação:", gradiente_registro_interno(),
            "— Protocolo:", ou_vazio(input$gradiente_protocolo, "A definir antes da coleta.")),
          paste("Campanhas:", gradiente_campanhas_texto(),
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
        editado <- trimws(ou_vazio(input$impacto_texto_editado,""))
        if(nzchar(editado)) return(editado)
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

    for (parte in 1:2) local({
      coluna <- parte
      output[[paste0("texto_metodologia_parte", coluna)]] <- shiny::renderUI({
        paragrafos <- strsplit(texto_metodologia_artigo_str(), "\n\n", fixed = TRUE)[[1]]
        # Mantém parágrafos inteiros e sua ordem, sem interpretar os campos.
        corte <- which.min(abs(cumsum(nchar(paragrafos)) - sum(nchar(paragrafos)) / 2))
        indices <- if (coluna == 1L) seq_len(corte) else if (corte < length(paragrafos))
          seq.int(corte + 1L, length(paragrafos)) else integer()
        shiny::tagList(lapply(paragrafos[indices], shiny::p))
      })
    })

    # As duas colunas usam os mesmos tópicos da cópia e dos exportadores.
    for (parte in c("estudo", "coleta")) local({
      coluna <- parte
      output[[paste0("metodologia_transversal_", coluna)]] <- shiny::renderUI({
        shiny::req(identical(tipo_resolvido, "transversal_comparativo"))
        topicos <- metodologia_transversal_topicos()
        indices <- if (coluna == "estudo") seq_len(3L) else seq.int(4L, length(topicos))
        shiny::tagList(lapply(indices, function(i) shiny::tags$section(
          shiny::h5(names(topicos)[i]), shiny::p(unname(topicos[i])))),
          if (coluna == "coleta") shiny::p(class = "small text-muted", alcance_comparacao()))
      })
    })

    # Card do Modelo Estatístico
    cartao_modelo <- shiny::reactive({
      if (identical(tipo_resolvido, "transversal_comparativo")) {
        if (identical(tipo_transversal(), "sitios_categorias")) {
          textos <- obs_transversal_sitios_modelo()
          return(shiny::div(class = "obs-modelo-sitios",
            lapply(seq_len(3L), function(i) shiny::tags$section(
              shiny::h6(names(textos)[i]),
              if (i == 3L) shiny::tagList(shiny::p(shiny::tags$code("resposta ~ categoria + (1 | categoria:sitio)")),
                shiny::p(sub("Com uma resposta por UA: resposta ~ categoria + (1 | categoria:sitio). ", "", textos[i], fixed = TRUE))) else shiny::p(unname(textos[i])))),
            shiny::p(class = "small text-muted", "Referência da especificação: ", shiny::a("documentação lme4",
              href = "https://lme4.github.io/lme4/reference/lmer.html", target = "_blank", rel = "noopener noreferrer"))))
        }
        return(shiny::tagList(
          shiny::p("Defina a resposta, a comparação de interesse e a estrutura das unidades antes da coleta."),
          shiny::p(class = "small text-muted", switch(tipo_transversal(),
            um_fator = "Um fator: considere os grupos, a distribuição da resposta e a independência das UAs.",
            dois_fatores = "Dois fatores: avalie os efeitos e a interação conforme a pergunta; preserve as combinações no modelo.",
            sitios_categorias = "Sítios dentro das categorias: considere o agrupamento por sítio e as medidas internas.",
            tempo_fator = "Grupo × ocasião: confirme UAs novas a cada coleta e considere as condições temporais."))))
      }
      if (identical(tipo_resolvido, "gradiente")) return(shiny::div(
        shiny::h6(variantes_gradiente()[[tipo_gradiente()]]$rotulo),
        shiny::p(variantes_gradiente()[[tipo_gradiente()]]$analises[[1]]$rotulo),
        shiny::tags$ul(lapply(cuidados_gradiente_variante(tipo_gradiente())$analise, shiny::tags$li))))
      if (identical(tipo_resolvido, "longitudinal")) return(long_modelo_ui())
      if (FALSE) {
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
        if(ba_embarcacoes()) return(shiny::tagList(shiny::h6("BA de embarcações"),shiny::p("Representar as mesmas embarcações ao longo das viagens, com peixes dentro da viagem. Várias campanhas podem exigir medidas repetidas ou modelos hierárquicos. Teste t pareado só com um valor comparável por embarcação e fase, pareamento correto e condições apropriadas; não há agregação obrigatória.")))
        a <- areas_impacto()
        return(shiny::tagList(
          shiny::h6(paste(variantes_impacto()[[tipo_impacto()]]$rotulo, "— análise com estrutura por área")),
          shiny::p(sprintf("O plano reúne %d áreas (%d impactadas e %d de referência), com sítios dentro de cada área e subamostras em cada visita.",
            nrow(a), sum(a$condicao == "Impacto"), sum(a$condicao == "Referência"))),
          shiny::p(class = "small", limite_impacto(tipo_impacto())),
          shiny::p(class = "small", "Para contagens de captura, um offset do esforço pode ser adequado. Biomassa e CPUE contínua exigem distribuição compatível; binomial negativa não é automática. No BA, t pareado requer um valor comparável por unidade e fase, pareamento correto e condições apropriadas; várias campanhas podem exigir medidas repetidas."),
          obs_sintese_ui("É necessário adaptar a análise à estrutura cadastrada: áreas, sítios aninhados nas áreas, campanhas e distribuição da resposta. Um intercepto apenas por sítio não representa automaticamente todos esses níveis."),
          shiny::p(class = "small mt-2", "Uma única área impactada continua representando um evento/área de impacto, mesmo quando contém vários sítios. Revisitas e subamostras não aumentam esse número."),
          if (tipo_impacto() == "ba") obs_ajuda_ui("Análises do BA · condições de uso",
            shiny::h6("Teste t pareado"),
            shiny::p(class = "small", "Compara um valor antes e um depois por sítio, com pareamento correto e pressupostos apropriados. Resumir cada fase em uma média deixa de representar explicitamente a variação entre campanhas. No exemplo de quatro sítios, há quatro pares e três graus de liberdade; isso não replica o evento."),
            shiny::h6("Campanhas dentro de períodos"),
            shiny::p(class = "small", "Com várias campanhas antes e depois, represente Período, Campanha dentro de Período e os sítios revisitados. A comparação temporal depende da variação entre campanhas e da dependência das medidas; não aplique automaticamente uma ANOVA às subamostras nem um denominador F sem conferir o desenho."),
            shiny::h6("Modelo misto"),
            shiny::p(class = "small", "Um modelo com período e efeitos de sítio e campanha é um ponto de partida a adaptar à hierarquia e à autocorrelação. Para contagens, avalie Poisson ou binomial negativa conforme a dispersão; para dados desiguais ou faltantes, confira também o mecanismo de ausência. O modelo não corrige a falta de controle contemporâneo.")),
          obs_ajuda_ui("Identificadores no R",
            shiny::p(class = "small", "Prepare os identificadores na tabela adequada à análise. O tratamento das subamostras depende da resposta e do protocolo; esta preparação não ajusta um modelo."),
            shiny::tags$pre(shiny::tags$code(sprintf("dados$area_id <- factor(dados$area_id)\ndados$%s <- factor(dados$%s)\ndados$campanha <- factor(dados$campanha)", unidade_coluna_nome(), unidade_coluna_nome())))),
          obs_ajuda_ui("Comparar as perguntas CI, BA e BACI",
            shiny::tags$ul(lapply(c("baci", "baci_assimetrico", "ba", "ci"), function(t) shiny::tags$li(limite_impacto(t)))))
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
    # Antes do modelo, em palavras simples: que tela da Trilha vem depois da coleta.
    output$card_modelo_estatistico <- shiny::renderUI({
      plano <- if (identical(tipo_resolvido, "transversal_comparativo")) "transversal" else tipo_resolvido
      variante <- switch(plano, transversal = tipo_transversal(), gradiente = tipo_gradiente(), impacto = tipo_impacto(), NULL)
      shiny::tagList(planejamento_analises_ui(plano, variante), cartao_modelo())
    })

    output$limites_modelo_impacto <- shiny::renderUI({
      shiny::req(tipo_resolvido == "impacto")
      shiny::div(class = "alert alert-info small",
        shiny::h6(paste("Plano selecionado:", variantes_impacto()[[tipo_impacto()]]$rotulo)),
        shiny::p(switch(tipo_impacto(),
          ci = "Sem dados de antes, diferenças prévias entre ambientes podem explicar o resultado.",
          ba = "Sem referência, sazonalidade ou tendências regionais podem explicar a mudança.",
          baci_assimetrico = "Preserve a variação entre controles; com um único impacto, a conclusão fica vinculada ao evento estudado.",
          baci = "Compara mudanças entre condições; reduz explicações alternativas, mas não prova causalidade.")),
        shiny::p(class = "mb-0", "Modelos iniciais para resposta contínua. Contagens, proporções e outras hierarquias exigem adaptações; revisitas e subamostras não são independentes."))
    })

    # Ficha persistente do delineamento
    ficha <- shiny::reactive({
      if(ba_embarcacoes()) return(ficha_mesclar(NULL,list(origem="Planejamento observacional — BA de embarcações",tipo="impacto",variante="ba",pergunta=input$pergunta,
        unidade_coluna="embarcacao_id",resposta_coluna=gerar_nome_reduzido(ou_vazio(input$var_nome_1,"resposta_1")),eixos=list(tempo=list(coluna="campanha",nomes=campanhas_impacto()$campanha,niveis=nrow(campanhas_impacto()))),
        hierarquia=list(plano_ba=ba_unidades(),campanhas=campanhas_impacto(),estrutura=c("embarcacao","viagem","peixe"),repeticao_temporal=TRUE,replicas_analiticas_por_peixe=ou_vazio(input$impacto_n_analiticas,0)),
        n_planejado=NULL,analise_sugerida=NULL,analises_previstas=seletor_impacto$previstas())))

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

      col_unidade <- if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) "ua_id" else unidade_coluna_nome()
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
          eixos = list(gradiente = list(coluna = gradiente_coluna(), continua = TRUE, unidade = gradiente_unidade()),
            tempo = if (gradiente_temporal()) list(coluna = "campanha", nomes = gradiente_calendario()$campanha, niveis = nrow(gradiente_calendario()))),
          unidade_coluna = "ua",
          hierarquia = list(
            repeticao_temporal = gradiente_temporal() && nrow(gradiente_calendario()) > 1L,
            campanhas = gradiente_calendario(), momentos = gradiente_calendario()$campanha,
            niveis = length(faixas_nomes()),
            faixas = list(nomes = faixas_nomes(), limites = faixas_limites_texto(), quantidades = faixas_quantidades(),
              intervalos = faixas_plano()$intervalos, espacamentos = faixas_plano()$passos,
              lacunas = faixas_plano()$lacunas, valores_previstos = faixas_plano()$valores, notas = input$faixas_limites),
            plano_coletas_medicoes = list(ua = input$gradiente_ua, estrategia = input$gradiente_estrategia, lacunas = input$gradiente_lacunas, protocolo = input$gradiente_protocolo),
            registro_interno = gradiente_registro_interno(),
            subamostras_por_estacao = if (identical(gradiente_registro_interno(), "Subamostras resumidas por estação")) stats::setNames(gradiente_subquantidades(), codigos) else NULL,
            pool_por_estacao = stats::setNames(as.integer(pools[codigos]), codigos),
            subamostras_planejadas_por_estacao = stats::setNames(gradiente_subquantidades(), codigos),
            subamostra_coluna = "",
            subamostras_por_sitio = NULL
          ),
          n_planejado = list(
            valor = n_ua,
            total = n_ua,
            unidade = "UAs independentes ao longo do gradiente",
            metodo = "declarado no delineamento de gradiente em faixas",
            registros_previstos = length(estacoes_codigos()) * nrow(gradiente_calendario()),
            premissas = NULL
          ),
          sorteio = NULL,
          analise_sugerida = if (gradiente_temporal() && nrow(gradiente_calendario()) > 1L) NULL else "regressao_linear_simples",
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
            coluna = gradiente2_coluna(), continua = TRUE, unidade = gradiente2_unidade(), valores = estacoes_valores2()),
            tempo = if (gradiente_temporal()) list(coluna = "campanha", nomes = gradiente_calendario()$campanha, niveis = nrow(gradiente_calendario()))),
          unidade_coluna = "estacao",
          hierarquia = list(
            repeticao_temporal = gradiente_temporal() && nrow(gradiente_calendario()) > 1L,
            campanhas = gradiente_calendario(), momentos = gradiente_calendario()$campanha,
            categoria = if (gradiente_categoria()) list(coluna = ou_vazio(input$gradiente_categoria, "grupo"), grupos = gradiente_grupos(), quantidades = gradiente_grupos_n(), amplitudes = gradiente_categoria_amplitudes_texto(), limites = gradiente_categoria_limites(), notas_amplitudes = input$gradiente_grupos_amplitudes, sitios_compartilhados = input$gradiente_sitios),
            plano_coletas_medicoes = list(ua = input$gradiente_ua, estrategia = input$gradiente_estrategia, lacunas = input$gradiente_lacunas, protocolo = input$gradiente_protocolo),
            estacoes = n_est,
            registro_interno = gradiente_registro_interno(),
            subamostras_por_estacao = if (identical(gradiente_registro_interno(), "Subamostras resumidas por estação")) stats::setNames(gradiente_subquantidades(), codigos) else NULL,
            pool_por_estacao = stats::setNames(as.integer(pools[codigos]), codigos),
            subamostras_planejadas_por_estacao = stats::setNames(gradiente_subquantidades(), codigos),
            subamostra_coluna = "",
            subamostras_por_sitio = NULL
          ),
          n_planejado = list(
            valor = n_est,
            total = n_est,
            unidade = "estações ao longo do gradiente",
            metodo = "declarado no delineamento de gradiente (número de estações)",
            registros_previstos = length(estacoes_codigos()) * nrow(gradiente_calendario()),
            premissas = NULL
          ),
          sorteio = NULL,
          analise_sugerida = if ((gradiente_temporal() && nrow(gradiente_calendario()) > 1L) || gradiente_dois_eixos() || gradiente_categoria()) NULL else "regressao_linear_simples",
          variante = tipo_gradiente(),
          analises_previstas = seletor_gradiente$previstas()
        )))
      }

      if (identical(tipo_resolvido, "longitudinal")) {
        pl <- long_plano(); q <- table(factor(pl$unidades$grupo, levels = grupos_lista()))
        return(ficha_mesclar(NULL, list(origem = paste("Planejamento observacional —", definicao$titulo),
          tipo = tipo_resolvido, pergunta = input$pergunta, resposta_coluna = input$resposta,
          variante = tipo_longitudinal(), unidade_coluna = col_unidade,
          eixos = list(grupos = list(coluna = fator_col, niveis = length(grupos), nomes = grupos),
            tempo = list(coluna = "momento", niveis = length(unique(pl$coleta$momento)), nomes = unique(pl$coleta$momento), tratamento = input$long_tempo_analise)),
          hierarquia = list(repeticao_temporal = TRUE, momentos = unique(pl$coleta$momento),
            uas_por_grupo = q, cadastro_longitudinal = pl$unidades, sitios_identificados = pl$sitios,
            calendario_longitudinal = calendario_longitudinal(), subamostras_por_ua_ocasiao = long_sub_config()$quantidade,
            subamostras_tipo = long_sub_config()$acompanhamento,
            subamostras_natureza = long_sub_config()$tipo, subamostras_descricao = long_sub_config()$descricao,
            analises_por_amostra = long_sub_config()$analises_por_amostra,
            plano_coletas_medicoes = list(instrumento = input$long_instrumento, protocolo = input$procedimentos_coleta,
              selecao = input$criterios_coleta, reencontro = input$long_reencontro, perdas = input$long_perdas, destrutiva = input$long_destrutiva)),
          n_planejado = list(valor = nrow(pl$unidades), total = nrow(pl$unidades), unidade = "UAs distintas", metodo = "Quantidades declaradas; sem cálculo de poder", uas_por_grupo = q,
            total_uas = nrow(pl$unidades), total_sitios = length(unique(pl$unidades$sitio[nzchar(pl$unidades$sitio)])),
            registros_previstos = nrow(pl$coleta), subamostras_previstas = sum(pl$coleta$subamostras_previstas)),
          sorteio = NULL, analise_sugerida = NULL)))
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
            replicas_analiticas_por_observacao = ou_vazio(input$impacto_n_analiticas, 0),
            registrar_esforco = isTRUE(input$impacto_registrar_esforco),
            unidades_coleta = list(sitio=input$impacto_unidade_tipo,subamostra=input$impacto_sub_tipo),
            texto_metodologico_editado = input$impacto_texto_editado,
            datas_definidas = input$impacto_datas_definidas,
            data_evento = if(!identical(input$impacto_datas_definidas,FALSE)) input$impacto_inicio else NULL,
            plano_operacional = stats::setNames(lapply(c("impacto_evento", "impacto_revisita", "impacto_agregacao", "impacto_bancada", "impacto_justificativa", "impacto_falhas"), function(id) input[[id]]), c("impacto_evento", "impacto_revisita", "impacto_agregacao", "impacto_bancada", "impacto_justificativa", "impacto_falhas")),
            sitios_por_nivel = NULL,
            plano_areas_impacto = plano_impacto(),
            areas_impacto = areas_impacto(),
            sitios_impacto = sitios_impacto(),
            campanhas_por_area = calendario_areas_impacto(),
            campanhas_cadastro = campanhas_cadastro(),
            area_coluna = "area_id",
            niveis = length(grupos),
            subamostra_coluna = "subamostra",
            confirmacoes_campanhas = list(revisita = input$impacto_revisitar, mesma_janela = input$impacto_mesma_janela),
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
          plano_coletas_medicoes = if (identical(tipo_resolvido, "transversal_comparativo")) list(
            local_registro = ou_vazio(input$local_periodo, ""), periodo = ou_vazio(input$periodo_coleta, ""),
            criterios = ou_vazio(input$criterios_coleta, ""), procedimentos = ou_vazio(input$procedimentos_coleta, ""),
            repeticoes_bancada = isTRUE(input$repeticoes_bancada), origem_lotes = isTRUE(input$origem_lotes),
            detalhes_origem_lotes = origem_lotes_transversal()) else NULL,
          sitios_por_nivel = if (tipo_resolvido == "transversal_comparativo") {
            quantidades <- uas_por_grupo()
            if (length(unique(quantidades)) == 1L) unname(quantidades[1]) else NULL
          } else n_uas,
          uas_por_grupo = if (tipo_resolvido == "transversal_comparativo") uas_por_grupo() else NULL,
          item_por_ua = if (tipo_resolvido == "transversal_comparativo") ou_vazio(input$unidade_item, "item a definir") else NULL,
          composicao_ua = if (identical(tipo_resolvido, "transversal_comparativo")) list(
            modo = composicao_transversal_modo(), item = item_composicao_transversal(),
            tabela_medidas_individuais = if (identical(composicao_transversal_modo(), "subamostras")) "subamostras" else NULL,
            itens_por_grupo = itens_por_grupo(), pool_por_grupo = pools_por_grupo(),
            subamostras_por_grupo = subamostras_transversal(),
            protocolo = if (identical(composicao_transversal_modo(), "subamostras")) ou_vazio(input$protocolo_subamostras, "") else ou_vazio(input$protocolo_pool, "")) else NULL,
          comparacao_ambiental = if (identical(tipo_resolvido, "transversal_comparativo") &&
              !identical(comparacao_ambiental_efetiva(), "na")) list(
            tipo = comparacao_ambiental_efetiva(),
            descricao = if (identical(comparacao_ambiental_efetiva(), "outro")) trimws(ou_vazio(input$comparacao_ambiental_outro, "")) else NULL
          ) else NULL,
          sitios_por_categoria = if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias")) sitios_transversal() else NULL,
          identificacao_ua = if (identical(tipo_resolvido, "transversal_comparativo") && identical(tipo_transversal(), "sitios_categorias"))
            list(escopo = "categoria", coluna_numero = "ua", coluna_id = "ua_id", colunas_contexto = c(fator_col, "sitio")) else NULL,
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
      if (identical(tipo_resolvido, "transversal_comparativo")) pools <- unname(itens_por_grupo()[grupos])
      r <- data.frame(Grupo = grupos, UAs = n, `Itens por UA` = pools,
        `Itens previstos` = n * pools, check.names = FALSE)
      attr(r, "composicao_ua") <- composicao_transversal_modo()
      r
    })
    esquema_transversal <- shiny::reactive({
      validar_tempo_transversal()
      fator <- ou_vazio(input$fator_nome, "Grupo")
      if (segundo_fator()) fator <- paste(fator, "×", if (identical(tipo_transversal(), "tempo_fator")) "tempo" else ou_vazio(input$fator2_nome, "sexo"))
      n_respostas <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      respostas <- vapply(seq_len(n_respostas), function(i)
        ou_vazio(input[[paste0("var_nome_", i)]], paste0("resposta_", i)), character(1))
      desenhar_plano_transversal(resumo_transversal(), fator, respostas,
        item_composicao_transversal(), variante = tipo_transversal(),
        sitios = if (identical(tipo_transversal(), "sitios_categorias")) sitios_transversal() else NULL,
        combinacoes = if (identical(tipo_transversal(), "dois_fatores")) combinacoes_transversal() else NULL)
    })
    output$resumo_transversal_intro <- shiny::renderUI({
      if (identical(tipo_transversal(), "tempo_fator") && !identical(input$unidades_tempo, "novas"))
        return(obs_sintese_ui(if (identical(input$unidades_tempo, "repetidas")) "Foi declarado acompanhamento das mesmas UAs. Reenquadre o plano no Longitudinal comparativo antes de gerar a coleta; as quantidades transversais não representam UAs distintas." else "Defina quais unidades serão coletadas em cada ocasião antes de gerar a coleta."))
      resumo <- resumo_transversal()
      shiny::tagList(
        shiny::p(shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir")),
        shiny::p(shiny::strong("Local e período: "), ou_vazio(local_periodo_transversal(), "A definir")),
        shiny::p(sprintf("%d grupos · %d UAs · %d %s previstos (%s)", nrow(resumo),
          sum(resumo$UAs), sum(resumo[["Itens previstos"]]), if (identical(composicao_transversal_modo(), "subamostras")) "registros de subamostras" else "itens", item_composicao_transversal()))
      )
    })
    output$resumo_transversal_tabela <- shiny::renderTable({ validar_tempo_transversal(); resumo_transversal() },
      striped = TRUE, bordered = TRUE, spacing = "s", rownames = FALSE)

    sitios_desenho_plano <- shiny::reactive({
      shiny::req(identical(tipo_resolvido, "transversal_comparativo"),
        identical(tipo_transversal(), "sitios_categorias"))
      transversal_sitios_prancheta(tabela_coleta_dados(), fator_nome_limpo())
    })
    for (vista in c("hierarquia", "quadro")) local({
      atual <- vista
      output[[paste0("desenho_sitios_", atual)]] <- shiny::renderUI({
        plano <- sitios_desenho_plano()
        n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
        respostas <- vapply(seq_len(n), function(i)
          ou_vazio(input[[paste0("var_nome_",i)]], paste0("Resposta ",i)), character(1))
        shiny::div(class = "obs-desenho-viewport obs-sitios-desenho", "data-planejamento-escala" = "1.62",
          shiny::HTML(transversal_sitios_svg(plano, atual,
            ou_vazio(input$fator_nome,"Categoria"), ou_vazio(input$unidade_item,"UA"),
            respostas, item_composicao_transversal())))
      })
    })
    output$esquema_transversal_ui <- shiny::renderUI({
      shiny::req(identical(tipo_resolvido, "transversal_comparativo"))
      if (identical(tipo_transversal(), "um_fator")) return(shiny::div(
        class = "obs-transversal-dinamico-um",
        shiny::HTML(desenhar_transversal_generico_svg(resumo_transversal(),
          ou_vazio(input$fator_nome, "Grupo"), item_composicao_transversal()))))
      shiny::div(class = "obs-desenho-viewport", tabindex = "0", `data-planejamento-escala` = "1.62",
        `aria-label` = "Desenho do planejamento; use Ampliar desenho para consultar os rótulos",
        shiny::plotOutput(session$ns("esquema_transversal"), height = "auto"))
    })
    output$esquema_transversal <- shiny::renderPlot({
      shiny::req(tipo_resolvido == "transversal_comparativo")
      esquema_transversal()
    # Duas vezes a resolução da prancheta, sem alterar fontes ou proporções.
    }, width = 2400, height = function() 2 * attr(esquema_transversal(), "transversal_layout")$altura, res = 192)
    estacoes_gradiente <- shiny::reactive({
      if (gradiente_em_faixas()) return(data.frame(ua = estacoes_codigos(),
        faixa = rep(faixas_nomes(), times = faixas_quantidades()), valor_previsto = faixas_plano()$valores, unidade_gradiente = gradiente_unidade(),
        sistema = "", local = "", latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE))
      if (gradiente_dois_eixos()) return(data.frame(estacao = estacoes_codigos(), valor_previsto = estacoes_valores(),
        valor_previsto_2 = estacoes_valores2(), unidade_gradiente = paste(gradiente_unidade(), gradiente2_unidade(), sep = " / "),
        sistema = "", local = "", latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE))
      d <- data.frame(estacao = estacoes_codigos(), valor_previsto = estacoes_valores(),
        unidade_gradiente = gradiente_unidade(), sistema = "", local = "",
        latitude = "", longitude = "", observacoes = "", stringsAsFactors = FALSE)
      if (gradiente_categoria()) d <- cbind(
        data.frame(grupo = rep(gradiente_grupos(), gradiente_grupos_n())), d)
      d
    })
    # Mais de um item no campo de pool já declara composição física na coleta.
    # O seletor no valor inicial não pode apagar essa quantidade nos desenhos.
    gradiente_registro_interno <- shiny::reactive({
      modo <- ou_vazio(input$gradiente_subamostras, "Uma medida por estação")
      if (identical(modo, "Uma medida por estação") && any(pools_por_grupo() > 1L))
        return("Amostra composta física (pool)")
      modo
    })

    output$gradiente_registro_efetivo <- shiny::renderUI({
      shiny::p(class = "obs-nota", paste("Registro efetivo:", gradiente_registro_interno(),
        "— Pool é mistura física; subamostras são medidas separadamente. Uma média por UA não é pool."))
    })
    # As duas hierarquias leem os mesmos códigos e valores do plano de coleta.
    gradiente_subquantidades <- shiny::reactive({
      ids <- estacoes_codigos()
      modo <- gradiente_registro_interno()
      if (identical(modo, "Amostra composta física (pool)")) return(unname(pools_por_grupo()[ids]))
      if (!identical(modo, "Subamostras resumidas por estação")) return(rep(0L, length(ids)))
      txt <- trimws(ou_vazio(input$gradiente_sub_por_estacao, ""))
      n <- if (nzchar(txt)) suppressWarnings(as.numeric(trimws(strsplit(txt, ",", fixed = TRUE)[[1]]))) else
        rep(as.numeric(ou_vazio(input$gradiente_n_sub, 3)), length(ids))
      shiny::validate(shiny::need(length(n) == length(ids) && all(is.finite(n) & n >= 1 & n == floor(n)),
        "Informe uma quantidade inteira positiva para cada estação, na ordem do cadastro."))
      n
    })
    gradiente_hierarquia_tempo <- shiny::reactive({
      d <- tabela_coleta_dados()
      ids <- if ("estacao" %in% names(d)) d$estacao else d$ua
      out <- data.frame(Estação = ids, X_previsto = rep(estacoes_valores(), each = nrow(gradiente_calendario())),
        Campanha = d$campanha, Itens_internos = rep(gradiente_subquantidades(), each = nrow(gradiente_calendario())),
        Registro = gradiente_registro_interno(), check.names = FALSE)
      names(out)[names(out) == "Itens_internos"] <- if (identical(gradiente_registro_interno(), "Amostra composta física (pool)")) "Itens no pool" else "Subamostras"
      if (gradiente_categoria()) out <- cbind(
        data.frame(Grupo = d[[gerar_nome_reduzido(ou_vazio(input$gradiente_categoria, "grupo"))]], check.names = FALSE), out)
      if (gradiente_dois_eixos()) out$X2_previsto <- rep(estacoes_valores2(), each = nrow(gradiente_calendario()))
      if (gradiente_temporal()) out$Data_prevista <- d$data_prevista
      out
    })
    output$gradiente_desenho_espaco <- shiny::renderUI({
      shiny::req(tipo_resolvido == "gradiente")
      modo <- gradiente_registro_interno()
      quantidades <- if (identical(modo, "Uma medida por estação")) unname(pools_por_grupo()[estacoes_codigos()]) else gradiente_subquantidades()
      quantidades <- pmax(1L, quantidades)
      pool <- identical(modo, "Amostra composta física (pool)")
      if (gradiente_dois_eixos()) return(shiny::HTML(gradiente_dois_espaco_svg(
        estacoes_codigos(), estacoes_valores(), estacoes_valores2(),
        if (identical(modo, "Uma medida por estação")) rep(0L, length(estacoes_codigos())) else quantidades,
        gradiente_coluna(), gradiente2_coluna(), gradiente_unidade(), gradiente2_unidade(), pool)))
      if (gradiente_categoria()) return(shiny::tagList(
        shiny::HTML(gradiente_categoria_espaco_svg(estacoes_codigos(), estacoes_valores(), quantidades,
          rep(gradiente_grupos(), gradiente_grupos_n()), gradiente_coluna(), gradiente_unidade(), pool)),
        gradiente_sintese_espaco_ui(estacoes_codigos(), estacoes_valores(), quantidades, gradiente_unidade(), pool)))
      if (gradiente_em_faixas()) {
        faixas <- rep(faixas_nomes(), times = faixas_quantidades())
        limites <- trimws(strsplit(ou_vazio(input$faixas_limites, ""), ",", fixed = TRUE)[[1]])
        return(shiny::tagList(
          shiny::HTML(gradiente_faixas_posicoes_svg(estacoes_codigos(), faixas_plano(), quantidades,
            gradiente_coluna(), gradiente_unidade(), pool)),
          gradiente_faixas_leitura_ui(estacoes_codigos(), faixas, quantidades, pool)))
      }
      shiny::tagList(
        shiny::HTML(gradiente_hierarquia_espaco_svg(estacoes_codigos(), estacoes_valores(),
          quantidades, gradiente_coluna(), gradiente_unidade(), pool)),
        gradiente_sintese_espaco_ui(estacoes_codigos(), estacoes_valores(), quantidades, gradiente_unidade(), pool))
    })
    gradiente_tempo_figura_dados <- shiny::reactive({
      d <- gradiente_hierarquia_tempo()
      d$Registro <- NULL
      if (gradiente_temporal()) {
        d$X_previsto <- ""
        if ("X2_previsto" %in% names(d)) d$X2_previsto <- ""
        names(d)[names(d) == "Data_prevista"] <- "Data prevista"
      }
      names(d)[names(d) == "X_previsto"] <- paste0(gradiente_coluna(), " (", gradiente_unidade(), if (gradiente_temporal()) ") a medir" else ") previsto")
      if ("X2_previsto" %in% names(d)) names(d)[names(d) == "X2_previsto"] <- paste0(gradiente2_coluna(), " (", gradiente2_unidade(), if (gradiente_temporal()) ") a medir" else ") previsto")
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      for (i in seq_len(n)) {
        nome <- ou_vazio(input[[paste0("var_nome_", i)]], paste("Resposta", i))
        un <- ou_vazio(input[[paste0("var_unidade_", i)]], "")
        nome <- if (nzchar(un)) paste0(nome, " (", un, ")") else nome
        nome <- tail(make.unique(c(names(d), nome)), 1)
        d[[nome]] <- ""
      }
      d
    })
    output$gradiente_desenho_tempo <- shiny::renderUI({
      shiny::HTML(gradiente_hierarquia_tempo_svg(gradiente_tempo_figura_dados()))
    })
    output$gradiente_desenho_tempo_resumo <- shiny::renderUI({
      d <- gradiente_hierarquia_tempo()
      shiny::tagList(
        shiny::p(shiny::strong(sprintf("%d UAs × %d campanhas = %d registros.", length(estacoes_codigos()), nrow(gradiente_calendario()), nrow(d)))),
        shiny::p(sprintf("%d subamostras ou itens internos previstos no estudo. %s", sum(d$Subamostras),
          if (gradiente_temporal()) "Preencha X e Y de cada visita; revisitas não aumentam o número de UAs independentes." else "X é o valor planejado; respostas e valores reais serão registrados na coleta.")),
        if (gradiente_temporal()) shiny::p(gradiente_campanhas_texto()))
    })
    orientacoes_gradiente <- shiny::reactive({
      campos <- c("Ambiente", "Origem", "Referências espaciais", "Registro interno", "Campanhas",
        "Protocolo", "Covariáveis", "Janela e ordem", "Literatura e pendências")
      ids <- c("gradiente_ambiente", "gradiente_fontes", "gradiente_referencia", "gradiente_subamostras",
        "gradiente_campanhas", "gradiente_protocolo", "gradiente_covariaveis", "gradiente_janela", "gradiente_literatura")
      dic <- dicionario_dados()
      rbind(data.frame(secao = "Planejamento", campo = c("Pergunta", campos),
          orientacao = c(ou_vazio(input$pergunta, "A definir"),
            vapply(ids, function(id) if (id == "gradiente_campanhas") gradiente_campanhas_texto() else ou_vazio(input[[id]], "A definir"), character(1)))),
        data.frame(secao = "Coleta", campo = dic$coluna,
          orientacao = paste(dic$descricao, dic$unidade)),
        data.frame(secao = "Estações", campo = names(estacoes_gradiente()),
          orientacao = unname(c(grupo = "Grupo preexistente da estação; preserve o vínculo com a coleta.",
            ua = "Código da mesma unidade na coleta.", estacao = "Código da mesma unidade na coleta.",
            faixa = "Faixa prevista da UA.", valor_previsto = "Previsão do eixo: preserve para comparar com o valor real.",
            valor_previsto_2 = "Previsão do 2º eixo.", unidade_gradiente = "Unidade do eixo informado.",
            sistema = "Identifique a fonte ou o sistema estudado.", local = "Nome do local de coleta.",
            latitude = "Latitude em graus decimais; informe o referencial nas observações.",
            longitude = "Longitude em graus decimais.",
            observacoes = "Motivos de alterações, referencial das coordenadas e notas de campo.")[names(estacoes_gradiente())])),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_gradiente_atual())), orientacao = cuidados_gradiente_atual()))
    })
    output$estacoes_gradiente <- DT::renderDT({
      DT::datatable(estacoes_gradiente(), rownames = FALSE, options = obs_tabela_opcoes())
    })
    output$orientacoes_gradiente <- DT::renderDT({
      DT::datatable(orientacoes_gradiente(), rownames = FALSE, options = obs_tabela_opcoes())
    })
    # O desenho usa somente a identificação da coleta, nunca respostas fictícias.
    esquema_observacional <- shiny::reactive({
      if(ba_embarcacoes()) {
        tab<-unique(tabela_coleta_dados()[c("embarcacao_id","campanha","periodo")])
        tab$campanha<-factor(tab$campanha,levels=campanhas_impacto()$campanha)
        return(ggplot2::ggplot(tab,ggplot2::aes(campanha,embarcacao_id,group=embarcacao_id,colour=periodo))+ggplot2::geom_line(colour="#b4c9d7")+ggplot2::geom_point(size=3)+ggplot2::scale_colour_manual(values=c(Antes="#2e84cf",Depois="#ed7d16",Durante="#785ea0"))+ggplot2::labs(title="BA: embarcações, viagens e peixes",subtitle=sprintf("%d embarcações · %d peixes previstos",nrow(ba_unidades()),nrow(tabela_coleta_dados())),x="Campanha / viagem por embarcação",y="Embarcação")+ggplot2::theme_minimal())
      }

      tab <- tabela_coleta_dados()
      if (identical(tipo_resolvido, "gradiente")) {
        tab <- tab[tab$campanha == "C1", , drop = FALSE]
        if (!gradiente_em_faixas()) tab[[gradiente_coluna()]] <- estacoes_valores()
      }
      if (tipo_resolvido == "impacto") return(desenhar_plano_impacto(sitios_impacto(), campanhas_impacto(), tipo = tipo_impacto(), calendario = calendario_areas_impacto()))
      if (identical(tipo_resolvido, "gradiente") && gradiente_dois_eixos()) {
        return(desenhar_plano_dois_eixos(estacoes_valores(), estacoes_valores2(), gradiente_coluna(), gradiente2_coluna(),
          gradiente_unidade(), gradiente2_unidade()))
      }
      if (identical(tipo_resolvido, "gradiente") && gradiente_em_faixas()) {
        return(desenhar_plano_faixas(tab, gradiente_coluna(), gradiente_unidade(), faixas_nomes(),
          trimws(strsplit(faixas_limites_texto(), ",", fixed = TRUE)[[1]])))
      }
      if (identical(tipo_resolvido, "gradiente")) {
        if (gradiente_categoria()) return(ggplot2::ggplot(tab, ggplot2::aes(x = .data[[gradiente_coluna()]], y = .data[[gerar_nome_reduzido(ou_vazio(input$gradiente_categoria, "grupo"))]], colour = .data[[gerar_nome_reduzido(ou_vazio(input$gradiente_categoria, "grupo"))]])) +
          ggplot2::geom_point(size = 3) + ggplot2::labs(x = paste(gradiente_coluna(), gradiente_unidade()), y = "Grupo", colour = "Grupo", caption = "Posições previstas. Meça X no campo; subamostras não aumentam n.") + ggplot2::theme_minimal())
        return(desenhar_plano_gradiente(tab, gradiente_coluna(), gradiente_unidade()))
      }
      if (tipo_resolvido == "longitudinal") return(longitudinal_desenhar(tab, fator_nome_limpo(), unidade_coluna_nome(), tipo_longitudinal() == "entrada_escalonada"))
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
    # Prancheta estável: o tamanho da coluna não desloca textos do desenho.
    # A consulta ampliada usa esta mesma imagem, com resolução duplicada.
    output$desenho_observacional <- shiny::renderPlot({ esquema_observacional() },
      width = 2200, height = 1320, res = 220)
    output$descricao_desenho_um_fator <- shiny::renderUI({
      shiny::req(identical(tipo_resolvido, "transversal_comparativo"))
      r <- resumo_transversal(); modo <- composicao_transversal_modo()
      shiny::tags$ul(
        shiny::tags$li(shiny::strong("Plano atual: "), sprintf("%d grupos; %d UAs; %d %s (%s).", nrow(r), sum(r$UAs), sum(r[["Itens previstos"]]), if (modo == "subamostras") "subamostras previstas" else "itens previstos", item_composicao_transversal())),
        shiny::tags$li(shiny::strong("Bolinhas cheias: "), "as bolinhas centrais representam UAs. O detalhe à direita mostra o conteúdo de uma única UA."),
        shiny::tags$li(shiny::strong("Dentro da UA: "), switch(modo, subamostras = "Círculos pontilhados representam subamostras medidas separadamente. Preserve os valores individuais e resuma por UA conforme a resposta; uma média não é pool.", pool = "Os itens são misturados fisicamente antes da medição. A quantidade misturada não aumenta o número de UAs.", "Medição direta na UA, sem itens internos adicionais declarados.")),
        shiny::tags$li(shiny::strong("Representação: "), "até 12 UAs por grupo e até 6 itens internos no detalhe; os números completos permanecem no plano e nas tabelas. O desenho não comprova independência nem causalidade."))
    })
    output$resumo_desenho_layout <- shiny::renderUI({
      tab <- tabela_coleta_dados()
      n <- max(1L, min(10L, as.integer(ou_vazio(input$n_vars_resposta, 2))))
      nomes <- vapply(seq_len(n), function(i) ou_vazio(input[[paste0("var_nome_", i)]], "A definir"), character(1))
      shiny::tagList(
        shiny::p(shiny::strong("Registros previstos na coleta: "), nrow(tab), "."),
        shiny::p(shiny::strong("Variáveis de resposta: "), paste(nomes, collapse = ", "), "."),
        shiny::p(class = "small", if (identical(tipo_resolvido, "transversal_comparativo") && !identical(composicao_transversal_modo(), "pool"))
          "A UA é a unidade da comparação. Subamostras e repetições de bancada não aumentam o n. Preserve as medidas individuais e defina o resumo conforme a resposta; avalie a independência e possíveis fatores de confusão." else definicao$alerta))
    })
    output$resumo_observacional_intro <- shiny::renderUI({
      if (identical(tipo_resolvido, "impacto")) return(shiny::tagList(
        shiny::p(class = "mb-2", shiny::strong(switch(tipo_impacto(),
          ci = "CI — Controle–Impacto", ba = "BA — Antes–Depois", baci_assimetrico = "BACI assimétrico", baci = "BACI — Antes–Depois / Controle–Impacto"))),
        shiny::p(class = "mb-0", shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir"))))
      shiny::p(shiny::strong("Pergunta: "), ou_vazio(input$pergunta, "A definir"))
    })
    output$resumo_impacto_indicadores <- shiny::renderUI({
      if(ba_embarcacoes()) {
        c<-campanhas_impacto();v<-c(Embarcações=nrow(ba_unidades()),`Viagens antes / embarcação`=sum(c$periodo=="Antes"),`Viagens depois / embarcação`=sum(c$periodo=="Depois"),`Viagens totais`=nrow(ba_unidades())*nrow(c),`Coletas de peixes`=nrow(tabela_coleta_dados()),`Réplicas analíticas`=nrow(replicas_analiticas_impacto()))
        return(shiny::div(class="obs-impacto-indicadores",lapply(seq_along(v),function(i)shiny::div(class="obs-impacto-indicador",shiny::strong(unname(v[i])),shiny::span(names(v)[i])))))
      }

      r <- resumo_areas_impacto()
      valores <- c(`Locais de impacto` = sum(r$condicao == "Impacto"), `Locais de referência` = sum(r$condicao == "Referência"), Sítios = sum(r$n_sitios), Campanhas = nrow(campanhas_impacto()), `Observações por campanha` = sum(r$Registros_por_campanha), `Registros de campo` = sum(r$Linhas), `Réplicas analíticas previstas` = nrow(replicas_analiticas_impacto()))
      shiny::div(class = "obs-impacto-indicadores", lapply(seq_along(valores), function(i)
        shiny::div(class = "obs-impacto-indicador", shiny::strong(format(valores[i], big.mark = ".", decimal.mark = ",", scientific = FALSE, trim = TRUE)),
          shiny::span(names(valores)[i]))))
    })
    output$resumo_observacional_tabela <- shiny::renderTable({
      if(ba_embarcacoes()) return(data.frame(Embarcação=ba_unidades()$embarcacao,Viagens=nrow(campanhas_impacto()),`Peixes por viagem`=ba_unidades()$peixes_por_viagem,`Coletas de campo`=ba_unidades()$peixes_por_viagem*nrow(campanhas_impacto()),check.names=FALSE))

      if (tipo_resolvido == "impacto") {
        r <- resumo_areas_impacto()
        return(data.frame(Local = c(r$nome, "Total"), Condição = c(r$condicao, "—"), Sítios = c(r$n_sitios, sum(r$n_sitios)),
          `Subamostras por sítio` = c(r$Subamostras_por_sitio, "—"), Campanhas = c(as.character(r$Campanhas), "—"),
          `Registros por campanha` = c(r$Registros_por_campanha, sum(r$Registros_por_campanha)),
          `Registros no estudo` = c(r$Linhas, sum(r$Linhas)), check.names = FALSE))
      }
      tab <- tabela_coleta_dados()
      unidade <- if (identical(tipo_resolvido, "gradiente")) "estacao" else unidade_coluna_nome()
      if (tipo_resolvido == "gradiente" && gradiente_temporal()) return(data.frame(
        Item = c("UAs distintas", "Campanhas", "Registros por campanha", "Registros no estudo", "Primeira campanha", "Última campanha"),
        Quantidade = c(length(estacoes_codigos()), nrow(gradiente_calendario()), length(estacoes_codigos()), nrow(tab),
          gradiente_calendario()$data_prevista[1], tail(gradiente_calendario()$data_prevista, 1))))
      if (tipo_resolvido == "gradiente" && gradiente_dois_eixos()) return(data.frame(
        Item = c("1º eixo", "2º eixo", "Estações (combinações)", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(sprintf("%s: %g a %g %s", gradiente_coluna(), min(estacoes_valores()), max(estacoes_valores()), gradiente_unidade()),
          sprintf("%s: %g a %g %s", gradiente2_coluna(), min(valores_eixo2()), max(valores_eixo2()), gradiente2_unidade()),
          nrow(tab), nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "gradiente" && gradiente_em_faixas()) return(data.frame(
        Item = c("Variável do gradiente", "Faixas", "UAs por faixa", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(gradiente_coluna(), paste(faixas_nomes(), collapse = " · "), paste(faixas_quantidades(), collapse = ", "),
          nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "gradiente" && gradiente_categoria()) return(data.frame(
        Grupo = c(gradiente_grupos(), "Total"), UAs = c(gradiente_grupos_n(), sum(gradiente_grupos_n()))))
      if (tipo_resolvido == "gradiente") return(data.frame(
        Item = c("Variável do gradiente", "Faixa prevista", "Estações / UAs", "Linhas por campanha", "Variáveis de resposta", "Itens previstos nos pools"),
        Quantidade = c(gradiente_coluna(), sprintf("%g a %g %s", min(estacoes_valores()), max(estacoes_valores()), gradiente_unidade()),
          nrow(tab), nrow(tab), ou_vazio(input$n_vars_resposta, 2), sum(tab$pool))))
      if (tipo_resolvido == "longitudinal") return(long_resumo())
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
          orientacao = c(ou_vazio(input$pergunta, "A definir"), ou_vazio(local_periodo_transversal(), "A definir"),
            ou_vazio(input$criterios_coleta, "A definir"), ou_vazio(input$procedimentos_coleta, "A definir"),
            ou_vazio(input$unidade_item, "item a definir"),
            if (estacao_transversal()) ou_vazio(input$espacamento_minimo_m, "A definir após piloto e avaliação hidrodinâmica") else "Não se aplica à unidade atual",
            if (estacao_transversal()) ou_vazio(input$justificativa_espacamento, "A definir antes da coleta") else "Não se aplica à unidade atual",
            if (estacao_transversal() && isTRUE(ou_vazio(input$registrar_coordenadas, FALSE))) sprintf("Latitude e longitude WGS 84 por estação; precisão horizontal máxima: %d m.", as.integer(ou_vazio(input$precisao_gps_m, 5))) else "Não solicitadas nesta ficha")),
        data.frame(secao = "Preenchimento", campo = c("Como preencher", "Exemplo ilustrativo", "Ausências"),
          orientacao = c("Preserve identificadores e contagens previstas. Pool registra somente mistura física. Havendo subamostras, preserve as medidas individuais na aba subamostras e registre o resumo por UA e n_medidas na coleta. Preencha as datas e observações após a coleta.",
            "Exemplo fictício: lote_origem = barco_01; data_coleta = 2026-10-15. Para uma resposta em %, digite 12,5 (sem o símbolo). Este exemplo não é um dado coletado.",
            obs_ausencias)),
        data.frame(secao = "Colunas", campo = dic$coluna,
          orientacao = paste0(dic$descricao, ifelse(nzchar(dic$unidade), paste0(" [", dic$unidade, "]"), ""))),
        data.frame(secao = "Cuidados", campo = paste("Cuidado", seq_along(cuidados_transversal_plano())), orientacao = cuidados_transversal_plano()),
        data.frame(secao = "Medidas individuais", campo = c("subamostra", "subamostra_id"), orientacao = c("Número da subamostra dentro da UA; não representa nova UA.", "Código único da medida individual, vinculado à UA e, quando houver, à campanha.")),
        data.frame(secao = "Composição da UA", campo = c("Modo", "Item ou subamostra", "Medição e resumo"),
          orientacao = c(composicao_transversal_modo(), item_composicao_transversal(), if (identical(composicao_transversal_modo(), "subamostras")) ou_vazio(input$protocolo_subamostras, "A definir") else "Não se aplica a subamostras medidas separadamente")),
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
          tabelas <- list(coleta = coleta)
          if (identical(composicao_transversal_modo(), "subamostras")) tabelas$subamostras <- tabela_subamostras_planejadas()
          tabelas$orientacoes <- orientacoes_transversal()
          escrever_excel_transversal(coleta, orientacoes_transversal(), file, tabelas = tabelas)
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
          tabelas <- list(coleta = coleta, estacoes = estacoes_gradiente())
          if (identical(gradiente_registro_interno(), "Subamostras resumidas por estação")) tabelas$subamostras <- tabela_subamostras_planejadas()
          tabelas$orientacoes <- orientacoes
          escrever_excel_transversal(coleta, orientacoes, file, tabelas = tabelas)
          return(invisible(NULL))
        }
        if (tipo_resolvido == "impacto") {
          orientacoes <- orientacoes_impacto()
          if(ba_embarcacoes()) {
            escrever_excel_transversal(coleta,orientacoes,file,tabelas=list(coleta=apresentar_tabela_impacto(coleta,rotular=FALSE),dicionario=dicionario_coleta_impacto(),embarcacoes=ba_unidades(),viagens=unique(coleta[c("embarcacao_id","viagem_id","campanha","periodo","data_prevista")]),replicas_analiticas=replicas_analiticas_impacto(),orientacoes=orientacoes))
            return(invisible(NULL))
          }
          escrever_excel_transversal(coleta, orientacoes, file, tabelas = list(
            coleta = apresentar_tabela_impacto(coleta,rotular=FALSE), sitio_campanha = apresentar_tabela_impacto(tabela_sitio_campanha_impacto(),rotular=FALSE),
            locais = data.frame(local=apresentar_tabela_impacto(sitios_impacto(),rotular=FALSE)$local[match(areas_impacto()$area_id,sitios_impacto()$area_id)],nome=areas_impacto()$nome,condicao=areas_impacto()$condicao),
            sitios = apresentar_tabela_impacto(sitios_impacto(),rotular=FALSE), campanhas = apresentar_tabela_impacto(calendario_areas_impacto(),rotular=FALSE),
            replicas_analiticas = apresentar_tabela_impacto(replicas_analiticas_impacto(),rotular=FALSE), dicionario = dicionario_coleta_impacto(), orientacoes = orientacoes))
          return(invisible(NULL))
        }
        ficha_tbl <- ficha_tabela(ficha())
        writexl::write_xlsx(list(coleta = planejamento_tipos_excel(coleta), dicionario = dicionario, ficha_planejamento = ficha_tbl), file)
      }
    )

    # Downloads: Dicionário CSV
    output$baixar_dicionario <- shiny::downloadHandler(
      filename = function() paste0("dicionario_dados_", format(Sys.Date(), "%Y-%m-%d"), ".csv"),
      content = function(file) {
        utils::write.csv(if(tipo_resolvido=="impacto") dicionario_coleta_impacto() else dicionario_dados(), file, row.names = FALSE, fileEncoding = "UTF-8")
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
            item = item_composicao_transversal())
          return(invisible(NULL))
        }
        if (tipo_resolvido == "longitudinal") {
          tab <- tabela_coleta_dados()
          pl <- long_plano()
          resumo <- do.call(rbind, lapply(grupos_lista(), function(g) data.frame(Grupo = g,
            UAs_iniciais = sum(pl$unidades$grupo == g),
            Linhas = sum(pl$coleta$grupo == g))))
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
          if(ba_embarcacoes()) {
            impacto_escrever_word_ba(file,ou_vazio(input$pergunta,"Pergunta a definir"),texto_metodologia_artigo_str(),ba_unidades(),dicionario_dados())
            return(invisible(NULL))
          }
          r <- resumo_areas_impacto()
          resumo <- data.frame(Grupo = r$nome, Condicao = r$condicao, Area_ID = r$area_id,
            UAs_iniciais = r$n_sitios, Campanhas = r$Campanhas,
            Subamostras_por_visita = r$n_subamostras, Linhas = r$Linhas)
          escrever_word_transversal(file, ou_vazio(input$pergunta, "A definir"), texto_metodologia_artigo_str(),
            resumo, dicionario_coleta_impacto(), cuidados_impacto, apresentar_tabela_impacto(tabela_coleta_dados(),rotular=FALSE), esquema_observacional(),
            longitudinal = TRUE, impacto = TRUE, titulo_documento = paste("Planejamento de estudo de impacto", variantes_impacto()[[tipo_impacto()]]$rotulo),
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
        writexl::write_xlsx(list(coleta = planejamento_tipos_excel(coleta), dicionario = dicionario), file.path(proj_dir, "dados", "planilha_coleta.xlsx"))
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

    if (identical(tipo_resolvido, "impacto")) {
      nao_suspender(output, c("ba_embarcacoes_editor", "impacto_subsitios_editor", "ui_vars_resposta_campos", "escala_esquema", "escala_tabela", "escala_metodologia", "calendario_metodologia_impacto", "avaliacao_impacto"))
    }
    if (identical(tipo_resolvido, "longitudinal")) {
      nao_suspender(output, c("ui_vars_resposta_campos", "long_totais", "long_incompatibilidade", "card_modelo_estatistico"))
    }
    if (identical(tipo_resolvido, "transversal_comparativo")) {
      # As saídas devem refletir os campos iniciais mesmo antes da visita à subaba.
      nao_suspender(output, c("ui_vars_resposta_campos", "ui_amostra_categorias", "sitios_transversal_campos", "aviso_tempo_transversal", "texto_metodologia_artigo",
                   "metodologia_transversal_estudo", "metodologia_transversal_coleta", "pendencias_transversal_compacto", "card_modelo_estatistico", "cuidados_transversal_ui", "alerta_pool_diagnostico", "variante_analises"))
    }
    # Os recipientes dinâmicos existem antes da primeira visita à aba;
    # o gráfico permanece suspenso enquanto sua aba estiver escondida.
    nao_suspender(output, c("esquema_transversal_ui", "resumo_desenho_layout",
                 "texto_metodologia_parte1", "texto_metodologia_parte2"))
    invisible(list(
      pergunta = shiny::reactive(input$pergunta),
      fator_nome = fator_nome_limpo,
      grupos = grupos_lista,
      ficha = ficha
    ))
  })
}
