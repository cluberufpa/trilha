# Plano longitudinal: cadastro permanente e calendário derivado, sem executar análises.
variantes_longitudinal <- function() list(
  um_fator = list(rotulo = "Um fator", descricao = "Grupos preexistentes, com várias UAs identificadas por grupo.", quando = "Use quando as mesmas UAs de cada grupo são reencontradas nas ocasiões de medição."),
  sitios_identificados = list(rotulo = "Sítios identificados", descricao = "Categoria → Sítio → UA → Medidas no tempo.", quando = "Use quando as UAs acompanhadas estão dentro de sítios com nome. Se a categoria caracteriza o sítio, a replicação da comparação depende dos sítios."),
  entrada_escalonada = list(rotulo = "Entrada escalonada", descricao = "UAs entram em datas diferentes e são acompanhadas desde sua entrada.", quando = "Use para entradas em épocas distintas. Guarde calendário e tempo decorrido; isto não é introdução escalonada de tratamentos."))

longitudinal_figura_ui <- function(variante, aplicado = FALSE, apresentacao = FALSE) {
  if (apresentacao && variante == "um_fator") return(shiny::tags$figure(class = "longitudinal-matriz",
    style = "width:min(100%,max(200px,calc(var(--obs-layout-altura,720px) - 110px)));margin:0 auto;",
    shiny::tags$img(src = "longitudinal-um-fator-matriz.webp", alt = "Três grupos, quatro UAs por grupo, acompanhadas nas mesmas quatro ocasiões; linhas ligam a mesma UA.", style = "display:block;width:100%!important;height:auto!important;max-width:100%!important;max-height:none!important;aspect-ratio:1;object-fit:contain;")))
  if (apresentacao && variante == "sitios_identificados") return(shiny::tags$figure(class = "longitudinal-sitios-referencia",
    shiny::tags$img(src = "longitudinal-sitios-identificados-referencia.webp",
      alt = "Categorias A e B, com dois sítios por categoria e três UAs por sítio, acompanhadas nas mesmas quatro ocasiões; ampliação de uma UA com três subamostras ilustrativas.")))

  arquivo <- paste0("longitudinal_", variante, if (!aplicado) "_generico" else "", ".svg")
  shiny::tags$img(src = arquivo, class = "longitudinal-figura", alt = paste("Esquema", variantes_longitudinal()[[variante]]$rotulo, if (aplicado) "aplicado" else "genérico"))
}

# As subabas são consulta visual; não aplicam valores ao planejamento.
longitudinal_tipo_figuras_ui <- function(ns, variante) {
  if (variante == "entrada_escalonada") return(shiny::div(
    class = "longitudinal-escalonada-abas", `data-obs-navegacao-local` = "true",
    bslib::navset_tab(id = ns("longitudinal_escalonada_figuras"), selected = "generico",
      bslib::nav_panel("Esquema genérico", value = "generico",
        shiny::tags$figure(class = "longitudinal-escalonada-referencia",
          shiny::tags$img(src = "longitudinal-escalonada-generico.webp",
            alt = "Grupos A e B com UAs que entram nas coortes C1, C2 e C3; calendário e tempo desde a entrada mostram as mesmas UAs, com subamostras opcionais."))),
      bslib::nav_panel("Exemplo aplicado", value = "aplicado",
        shiny::tags$figure(class = "longitudinal-escalonada-referencia",
          shiny::tags$img(src = "longitudinal-escalonada-peixes.webp",
            alt = "Lotes de peixes em viveiros escavados e tanques-rede, povoados em janeiro, março e maio; os mesmos lotes são acompanhados aos 0, 30, 60 e 90 dias desde o povoamento, com peixes como subamostras."))))))
  if (variante != "sitios_identificados") return(longitudinal_figura_ui(variante, apresentacao = TRUE))
  shiny::div(class = "longitudinal-sitios-abas", `data-obs-navegacao-local` = "true",
    bslib::navset_tab(id = ns("longitudinal_sitios_figuras"), selected = "generico",
      bslib::nav_panel("Esquema genérico", value = "generico",
        longitudinal_figura_ui("sitios_identificados", apresentacao = TRUE)),
      bslib::nav_panel("Exemplo aplicado", value = "aplicado",
        shiny::tags$figure(class = "longitudinal-sitios-referencia",
          shiny::tags$img(src = "longitudinal-sitios-lanternas.webp",
            alt = "Exemplo ilustrativo: lanternas de cultivo acompanhadas em quatro campanhas, agrupadas nos estuários Caeté, Quatipuru, Marapanim e Taperaçu; ostras são subamostras dentro das lanternas.")))))
}

# Valores ilustrativos de cada variante; campos personalizados continuam com o pesquisador.
longitudinal_exemplo_campos <- function(variante) {
  escalonada <- identical(variante, "entrada_escalonada")
  sitios <- identical(variante, "sitios_identificados")
  list(
    fator_nome = if (escalonada) "Sistema de cultivo" else if (sitios) "Influência do rio" else "estuario",
    fator_niveis = if (escalonada) "Viveiro escavado, Tanque-rede" else if (sitios) "Com influência do rio, Sem influência do rio" else "Caeté, Emboraí Velho, Quatipuru",
    pergunta = if (escalonada) "A evolução do peso dos peixes desde o povoamento difere entre viveiros escavados e tanques-rede, considerando as épocas de entrada?" else if (sitios) "A evolução da resposta difere entre estuários com e sem influência do rio?" else "O crescimento e a sobrevivência das ostras seguem trajetórias diferentes nos três estuários?",
    long_quantidades = if (escalonada) "3, 3" else "4, 4, 4",
    coluna_unidade = if (escalonada) "lote" else "ua",
    unidade_item = if (escalonada) "Lote de peixes" else "",
    momentos = if (escalonada) "0, 30, 60, 90" else "0, 60, 120, 180 dias",
    data_inicial = if (escalonada) "2027-01-01" else "2027-02-01",
    n_medidas = if (escalonada) 3 else 1,
    long_sub_descricao = if (escalonada) "Peixes do lote" else "",
    var_nome_1 = if (escalonada) "peso" else "altura",
    var_unidade_1 = if (escalonada) "g" else "mm")
}

longitudinal_ajustes_exemplo <- function(variante, valores) {
  perfis <- lapply(c("um_fator", "sitios_identificados", "entrada_escalonada"), longitudinal_exemplo_campos)
  destino <- longitudinal_exemplo_campos(variante)
  # Troca somente os valores reconhecidos dos exemplos, nunca texto personalizado.
  destino[vapply(names(destino), function(id) {
    atual <- valores[[id]]
    !is.null(atual) && any(vapply(perfis, function(p) identical(as.character(atual), as.character(p[[id]])), logical(1)))
  }, logical(1))]
}

longitudinal_cadastro_exemplo_cultivo <- function() {
  paste(vapply(seq_len(6), function(i) {
    grupo <- if (i <= 3) 1L else 2L; j <- (i - 1L) %% 3L + 1L
    paste(sprintf("G%02d-UA%04d", grupo, j), paste0("L", i),
      c("2027-01-01", "2027-03-01", "2027-05-01")[j], paste0("C", j), "0,30,60,90", "", sep = ";")
  }, character(1)), collapse = "\n")
}

# Subamostras de campo e repetições de laboratório são decisões separadas.
longitudinal_subamostras_tipos <- function() c(
  "Indivíduo (peixe, ostra…)" = "individuo", "Conjunto de indivíduos medidos separadamente" = "conjunto",
  "Volume ou massa (água, sedimento…)" = "material", "Tecido ou parte (músculo, raiz…)" = "tecido",
  "Área ou ponto de observação" = "area", "Outro — especificar" = "outro")

longitudinal_subamostras_config <- function(quantidade = 1, tipo = "individuo", descricao = "", acompanhamento = "novas", analises = 1) {
  validar <- function(ok, texto) shiny::validate(shiny::need(ok, texto))
  validar(length(quantidade) == 1 && is.finite(quantidade) && quantidade >= 0 && quantidade == floor(quantidade), "Subamostras: informe uma quantidade inteira, zero ou maior.")
  validar(length(analises) == 1 && is.finite(analises) && analises >= 1 && analises == floor(analises), "Informe pelo menos uma análise por amostra.")
  legado <- identical(acompanhamento, "analiticas")
  if (legado) { analises <- max(1, analises, quantidade); quantidade <- 0; acompanhamento <- "novas" }
  validar(tipo %in% unname(longitudinal_subamostras_tipos()), "Escolha o tipo de subamostra.")
  validar(acompanhamento %in% c("novas", "persistentes"), "Escolha se as subamostras são as mesmas identificadas ou novas a cada ocasião.")
  descricao <- trimws(descricao)
  list(quantidade = as.integer(quantidade), tipo = tipo,
    tipo_rotulo = names(longitudinal_subamostras_tipos())[match(tipo, longitudinal_subamostras_tipos())],
    descricao = descricao, acompanhamento = acompanhamento,
    acompanhamento_rotulo = if (acompanhamento == "persistentes") "Mesmas identificadas" else "Novas a cada ocasião",
    analises_por_amostra = as.integer(analises), legado_analiticas = legado)
}

longitudinal_subamostras_texto <- function(config) {
  campo <- if (config$quantidade == 0) "Sem subamostragem: a medição será realizada diretamente na UA." else
    sprintf("Subamostras medidas separadamente por UA e ocasião: %d. Tipo: %s%s. Acompanhamento: %s. Preserve as medidas individuais; um resumo por UA não é pool físico e não aumenta o número de UAs independentes.",
      config$quantidade, config$tipo_rotulo, if (nzchar(config$descricao)) paste0(" — ", config$descricao) else "", config$acompanhamento_rotulo)
  laboratorio <- sprintf("Total de análises por amostra: %d (%s). As repetições analíticas avaliam a medição; não representam novas UAs ou subamostras de campo.",
    config$analises_por_amostra, if (config$analises_por_amostra == 1) "análise única" else if (config$analises_por_amostra == 2) "duplicata" else if (config$analises_por_amostra == 3) "triplicata" else "análises repetidas")
  c(campo, laboratorio)
}

longitudinal_subamostras_ui <- function(ns) {
  shiny::div(class = "long-subamostras",
    shiny::tags$table(class = "table long-subamostras-tabela",
      shiny::tags$thead(shiny::tags$tr(shiny::tags$th("Nº por UA e ocasião"), shiny::tags$th("Tipo de subamostra"), shiny::tags$th("Acompanhamento"))),
      shiny::tags$tbody(shiny::tags$tr(
        shiny::tags$td(shiny::numericInput(ns("n_medidas"), "Nº de subamostras por UA e ocasião", 1, min = 0, step = 1, width = "100%")),
        shiny::tags$td(shiny::selectInput(ns("long_sub_natureza"), "Tipo de subamostra", longitudinal_subamostras_tipos(), selected = "individuo", selectize = FALSE, width = "100%"),
          shiny::textInput(ns("long_sub_descricao"), "Especifique a subamostra", placeholder = "Especifique: ostra, 100 mL de água…", width = "100%")),
        shiny::tags$td(shiny::selectInput(ns("long_sub_tipo"), "Acompanhamento das subamostras",
          c("Mesmas identificadas" = "persistentes", "Novas a cada ocasião" = "novas"), selected = "novas", selectize = FALSE, width = "100%"))))),
    shiny::p(class = "long-sub-nota", "0 = medição direta na UA. Subamostras são medidas separadamente; calcular uma média não forma pool físico."),
    shiny::uiOutput(ns("long_sub_orientacao")),
    shiny::div(class = "long-analises-amostra",
      shiny::div(shiny::strong("Repetições analíticas"), shiny::p(class = "long-sub-nota", "1 = análise única · 2 = duplicata · 3 = triplicata")),
      shiny::numericInput(ns("long_analises_amostra"), "Total de análises por amostra", 1, min = 1, step = 1, width = "100%")))
}

longitudinal_um_fator_guia_ui <- function() {
  bloco <- function(titulo, ...) shiny::tags$section(class = "longitudinal-tipo-bloco", shiny::h5(titulo), ...)
  item <- function(chave, texto) shiny::tags$li(shiny::strong(chave), texto)
  shiny::div(class = "longitudinal-um-fator-guia",
    bloco("O que caracteriza este delineamento",
      shiny::p("Grupos preexistentes são comparados acompanhando as mesmas unidades amostrais em diferentes ocasiões. As medidas de uma mesma UA são relacionadas.")),
    bloco("Pergunta principal",
      shiny::p(class = "longitudinal-pergunta", "A mudança da resposta ao longo do tempo difere entre os grupos?")),
    bloco("Como funciona", shiny::tags$ul(
      item("Grupo: ", "fator de comparação entre UAs, como origem, categoria ou condição."),
      item("UA: ", "unidade identificada e reencontrada nas ocasiões previstas."),
      item("Tempo: ", "ocasião ou tempo decorrido da medição, repetido dentro da UA."),
      item("Subamostras: ", "observações dentro da UA em cada ocasião; ajudam a caracterizá-la, sem aumentar o número de UAs independentes."))),
    bloco("Como planejar", shiny::tags$ul(
      shiny::tags$li("Defina os grupos e o número de UAs por grupo."),
      shiny::tags$li("Atribua um código único e permanente a cada UA."),
      shiny::tags$li("Planeje as ocasiões, os intervalos e as variáveis medidas."),
      shiny::tags$li("Padronize os procedimentos e registre as datas reais."),
      shiny::tags$li("Quando houver subamostras, registre seus códigos e a UA à qual pertencem."))),
    bloco("O que observar na análise",
      shiny::p("O foco é avaliar se a evolução da resposta difere entre os grupos: a interação ", shiny::strong("Grupo × Tempo"), ". A análise deve considerar a dependência das medidas da mesma UA e ser adequada ao tipo de resposta e ao protocolo.")),
    bloco("Cuidados de interpretação", shiny::tags$ul(
      item("Repetição não é independência: ", "quatro medidas de uma UA continuam sendo medidas da mesma unidade."),
      item("Preserve a identidade: ", "coletar novas UAs em cada ocasião caracteriza outra estrutura de estudo."),
      item("Registre perdas e ausências: ", "mantenha o código e o motivo; uma substituta não deve assumir a identidade da UA perdida."),
      item("Respeite a hierarquia: ", "se houver tanques, mesas, sítios ou outras unidades compartilhadas, considere essa organização."),
      item("Evite conclusões causais automáticas: ", "grupos preexistentes podem diferir em outras características."))))
}

longitudinal_sitios_guia_ui <- function() {
  bloco <- function(titulo, ...) shiny::tags$section(class = "longitudinal-tipo-bloco", shiny::h5(titulo), ...)
  item <- function(chave, texto) shiny::tags$li(shiny::strong(chave), texto)
  shiny::div(class = "longitudinal-sitios-guia",
    bloco("O que caracteriza este delineamento",
      shiny::p("Categorias preexistentes são comparadas por meio de vários sítios identificados. Dentro de cada sítio, as mesmas unidades amostrais são acompanhadas ao longo do tempo.")),
    bloco("Pergunta principal",
      shiny::p(class = "longitudinal-pergunta", "“A evolução da resposta ao longo do tempo difere entre as categorias, considerando a variação entre os sítios?”")),
    bloco("Como funciona", shiny::tags$ul(
      item("Categoria: ", "fator de comparação, como duas condições ambientais."),
      item("Sítio: ", "unidade espacial identificada, pertencente a uma categoria e contendo suas UAs."),
      item("UA: ", "unidade com código permanente, reencontrada nas ocasiões de medição."),
      item("Tempo: ", "ocasião ou tempo decorrido da medição, repetido dentro da UA."),
      item("Subamostras: ", "observações dentro da UA em cada ocasião; não aumentam o número de UAs independentes."))),
    bloco("Como delimitar os sítios",
      shiny::p("Defina os sítios antes da coleta, considerando a pergunta, a escala espacial, o habitat, a conectividade e os processos biológicos relevantes. A distância ajuda nessa definição, mas ", shiny::strong("não existe um afastamento mínimo universal"), " que garanta independência. Não é necessário demonstrar diferenças biológicas significativas para reconhecer sítios distintos.")),
    bloco("Como planejar", shiny::tags$ul(
      shiny::tags$li("Preveja ", shiny::strong("vários sítios por categoria"), " e várias UAs por sítio."),
      shiny::tags$li("Registre a localização e os critérios usados para delimitar cada sítio."),
      shiny::tags$li("Utilize códigos únicos, como ", shiny::strong("S1-UA1"), ", mantendo-os em todas as ocasiões."),
      shiny::tags$li("Planeje as ocasiões e registre as datas reais das medições."),
      shiny::tags$li("Padronize os procedimentos e a obtenção das subamostras."))),
    bloco("Cuidados de interpretação", shiny::tags$ul(
      item("Preserve a replicação entre sítios: ", "muitas UAs em um único sítio não substituem vários sítios por categoria."),
      item("Considere a dependência: ", "medidas da mesma UA são relacionadas, e UAs do mesmo sítio podem compartilhar condições."),
      item("Mantenha a identidade: ", "uma UA substituta deve receber outro código; registre perdas e ausências."),
      item("Respeite a hierarquia na análise: ", "categoria, sítio, UA e tempo devem ser considerados conforme o protocolo."),
      item("Evite atribuição causal automática: ", "categorias preexistentes podem diferir em outras características além do fator comparado."))))
}

longitudinal_escalonada_guia_ui <- function() {
  bloco <- function(titulo, ...) shiny::tags$section(class = "longitudinal-tipo-bloco", shiny::h5(titulo), ...)
  item <- function(chave, texto) shiny::tags$li(shiny::strong(chave), texto)
  shiny::div(class = "longitudinal-escalonada-guia",
    bloco("O que caracteriza este delineamento",
      shiny::p("Unidades amostrais de grupos preexistentes entram no estudo em datas diferentes. Cada UA mantém sua identidade e é acompanhada pelo tempo decorrido desde a própria entrada.")),
    bloco("Pergunta principal",
      shiny::p(class = "longitudinal-pergunta", "A evolução da resposta desde a entrada difere entre os grupos, considerando as épocas de entrada?")),
    bloco("Como funciona", shiny::tags$ul(
      item("Grupo: ", "categoria de comparação entre UAs; no exemplo, sistema de cultivo."),
      item("Coorte: ", "conjunto de UAs que entram na mesma época; cada coorte pode conter UAs dos dois grupos."),
      item("UA: ", "unidade com código permanente; no exemplo, o lote de peixes acompanhado."),
      item("Calendário: ", "data em que cada medição acontece."),
      item("Tempo desde a entrada: ", "dias ou outra unidade decorridos desde o início do acompanhamento de cada UA."),
      item("Subamostras: ", "observações dentro da UA; no exemplo, peixes do lote, sem aumentar o número de UAs independentes."))),
    bloco("Como planejar", shiny::tags$ul(
      shiny::tags$li("Cadastre o grupo, o código, a coorte e a data de entrada de cada UA."),
      shiny::tags$li("Planeje as ocasiões desde a entrada e registre as datas reais das medições."),
      shiny::tags$li("Preveja UAs dos grupos em épocas comparáveis, com sobreposição entre as coortes."),
      shiny::tags$li("Padronize a coleta e defina se as subamostras serão as mesmas ou novas em cada ocasião."))),
    bloco("O que observar na análise",
      shiny::p("O foco é a interação ", shiny::strong("Grupo × Tempo desde a entrada"), ". Considere a dependência das medidas da mesma UA, a coorte e as condições de calendário conforme a pergunta e o protocolo.")),
    bloco("Cuidados de interpretação", shiny::tags$ul(
      item("Diferencie os dois relógios: ", "mesmo tempo de acompanhamento pode corresponder a meses e condições ambientais diferentes."),
      item("Evite confundir grupo e época: ", "se cada grupo entra em uma época exclusiva, o ajuste estatístico não separa esses efeitos automaticamente."),
      item("Preserve a identidade: ", "registre perdas e ausências; uma substituta recebe outro código."),
      item("Respeite a hierarquia: ", "peixes de um lote e lotes que compartilham instalações podem apresentar dependência."),
      item("Interprete o esquema: ", "as duas representações mostram as mesmas UAs. A fórmula da figura é ilustrativa e depende da resposta e do protocolo."))))
}

longitudinal_tipo_ui <- function(ns) obs_planejamento_colunas_ui(
  shiny::div(class = "obs-coluna-bloco longitudinal-tipo",
    shiny::selectInput(ns("tipo_longitudinal"), "Tipos de longitudinal comparativo:", choices = stats::setNames(names(variantes_longitudinal()), vapply(variantes_longitudinal(), `[[`, character(1), "rotulo")), selectize = FALSE),
    shiny::uiOutput(ns("longitudinal_figura"))),
  shiny::div(class = "obs-coluna-bloco",
    shiny::conditionalPanel(sprintf("input['%s'] == 'um_fator'", ns("tipo_longitudinal")), longitudinal_um_fator_guia_ui()),
    shiny::conditionalPanel(sprintf("input['%s'] == 'sitios_identificados'", ns("tipo_longitudinal")), longitudinal_sitios_guia_ui()),
    shiny::conditionalPanel(sprintf("input['%s'] == 'entrada_escalonada'", ns("tipo_longitudinal")), longitudinal_escalonada_guia_ui())))

# Campos delimitados preservam nomes com espaços e identificam grupos por posição.
longitudinal_linhas <- function(texto, ncolunas, contexto) {
  if (is.null(texto) || !nzchar(trimws(texto))) return(NULL)
  linhas <- strsplit(trimws(texto), "\n", fixed = TRUE)[[1]]
  campos <- strsplit(paste0(linhas, ";#"), ";", fixed = TRUE)
  campos <- lapply(campos, function(x) trimws(head(x, -1L)))
  shiny::validate(shiny::need(all(lengths(campos) == ncolunas), paste(contexto, ": confira o número de campos separados por ponto e vírgula.")))
  as.data.frame(do.call(rbind, campos), stringsAsFactors = FALSE)
}

# Amplia o calendário previsto pela última distância informada; nomes recebem novas ocasiões.
longitudinal_momentos_quantidade <- function(momentos, quantidade, modo = "dias") {
  shiny::validate(shiny::need(length(quantidade) == 1 && is.finite(quantidade) && quantidade >= 2 && quantidade == floor(quantidade), "Informe pelo menos duas ocasiões por sítio."))
  if (quantidade <= length(momentos)) return(head(momentos, quantidade))
  faltam <- quantidade - length(momentos)
  if (modo == "dias") {
    valores <- suppressWarnings(as.numeric(sub("\\s*dias?\\s*$", "", momentos)))
    shiny::validate(shiny::need(all(is.finite(valores)) && all(diff(valores) > 0), "Informe dias crescentes em Momentos e unidade."))
    passo <- tail(diff(valores), 1)
    return(c(momentos, as.character(tail(valores, 1) + passo * seq_len(faltam))))
  }
  if (modo == "datas") {
    datas <- suppressWarnings(as.Date(momentos))
    shiny::validate(shiny::need(!anyNA(datas) && all(diff(datas) > 0), "Informe datas crescentes em Momentos e unidade."))
    passo <- as.numeric(tail(diff(datas), 1))
    return(c(momentos, as.character(tail(datas, 1) + passo * seq_len(faltam))))
  }
  novos <- paste("Ocasião", seq_len(quantidade + length(momentos)))
  c(momentos, head(setdiff(novos, momentos), faltam))
}

longitudinal_montar_plano <- function(grupos, quantidades, sitios_texto = "", cadastro_texto = "", variante = "um_fator", momentos = c("0", "30", "60"), inicio = "2027-02-01", modo_tempo = "dias", datas_comuns = "", datas_reais = "", subamostras = 0L, ocasioes_por_sitio = NULL) {
  validar <- function(ok, msg) shiny::validate(shiny::need(ok, msg))
  validar(length(grupos) >= 2 && !anyDuplicated(grupos), "Informe ao menos dois grupos distintos.")
  validar(length(subamostras) == 1 && is.finite(subamostras) && subamostras >= 0 && subamostras == floor(subamostras), "Subamostras: informe uma quantidade inteira, zero ou maior.")
  quantidades <- suppressWarnings(as.numeric(quantidades))
  validar(length(quantidades) == length(grupos) && all(is.finite(quantidades) & quantidades >= 1 & quantidades == floor(quantidades)),
    sprintf("São %d grupos: informe %d quantidades inteiras, separadas por vírgula, uma para cada grupo.", length(grupos), length(grupos)))
  sitios <- NULL
  if (variante == "sitios_identificados") {
    sitios <- longitudinal_linhas(sitios_texto, 3L, "Sítios")
    if (is.null(sitios)) sitios <- data.frame(V1 = rep(seq_along(grupos), each = 2), V2 = paste0("Sítio ", seq_len(length(grupos) * 2)), V3 = 3)
    names(sitios) <- c("grupo_indice", "sitio", "uas")
    gi <- match(sitios$grupo_indice, grupos)
    numerica <- is.na(gi) & grepl("^[0-9]+$", sitios$grupo_indice)
    gi[numerica] <- suppressWarnings(as.integer(sitios$grupo_indice[numerica]))
    n <- suppressWarnings(as.numeric(sitios$uas))
    validar(all(!is.na(gi) & gi %in% seq_along(grupos)) && all(seq_along(grupos) %in% gi), "Cada categoria precisa de sítios; use o nome exato da categoria ou seu número na primeira coluna.")
    validar(all(is.finite(n) & n >= 1 & n == floor(n)) && all(nzchar(sitios$sitio)), "Sítios precisam de nome e quantidade inteira positiva de UAs.")
    validar(!anyDuplicated(sitios$sitio), "Use nomes únicos para os sítios.")
    sitios$grupo_indice <- gi # Mantém o índice canônico nas fichas e exportações.
    unidades <- do.call(rbind, lapply(seq_len(nrow(sitios)), function(i) data.frame(grupo = grupos[gi[i]], sitio = sitios$sitio[i], codigo = sprintf("G%02d-S%03d-UA%04d", gi[i], i, seq_len(n[i])), replica = seq_len(n[i]))))
  } else unidades <- do.call(rbind, lapply(seq_along(grupos), function(i) data.frame(grupo = grupos[i], sitio = "", codigo = sprintf("G%02d-UA%04d", i, seq_len(quantidades[i])), replica = seq_len(quantidades[i]))))
  validar(nrow(unidades) <= 10000, "Revise o plano: limite de 10.000 UAs por edição.")
  unidades$ua_id <- unidades$codigo
  unidades$data_entrada <- as.character(as.Date(inicio))
  unidades$coorte <- ""
  unidades$tempos <- paste(momentos, collapse = ",")
  unidades$datas <- ""
  cadastro <- longitudinal_linhas(cadastro_texto, 6L, "Cadastro")
  if (!is.null(cadastro)) {
    names(cadastro) <- c("codigo", "ua_id", "data_entrada", "coorte", "tempos", "datas")
    validar(!anyDuplicated(cadastro$codigo), "Cadastro: use uma linha por código, sem duplicatas.")
    # Linhas de outra variante ficam guardadas, sem entrar no plano ativo.
    cadastro <- cadastro[cadastro$codigo %in% unidades$codigo, , drop = FALSE]
    for (j in seq_len(nrow(cadastro))) {
      i <- match(cadastro$codigo[j], unidades$codigo)
      for (col in names(cadastro)[-1]) if (nzchar(cadastro[[col]][j])) unidades[[col]][i] <- cadastro[[col]][j]
    }
  }
  if (variante == "sitios_identificados" && !is.null(ocasioes_por_sitio)) {
    for (i in seq_len(nrow(unidades))) {
      n <- ocasioes_por_sitio[[unidades$sitio[i]]]
      validar(!is.null(n), "Cada sítio precisa de uma quantidade de ocasiões.")
      unidades$tempos[i] <- paste(longitudinal_momentos_quantidade(momentos, n, modo_tempo), collapse = ",")
      if (nzchar(datas_comuns)) unidades$datas[i] <- paste(longitudinal_momentos_quantidade(trimws(strsplit(datas_comuns, ",", fixed = TRUE)[[1]]), n, "datas"), collapse = ",")
    }
  }
  validar(all(nzchar(unidades$ua_id)) && !anyDuplicated(unidades$ua_id), "Identificadores de UAs devem ser únicos em todo o estudo.")
  parse_data <- function(x) suppressWarnings(as.Date(x, format = "%Y-%m-%d"))
  registros <- do.call(rbind, lapply(seq_len(nrow(unidades)), function(i) {
    u <- unidades[i, ]; t <- trimws(strsplit(u$tempos, ",", fixed = TRUE)[[1]])
    validar(length(t) >= 2 && !anyDuplicated(t) && all(nzchar(t)), "Cada UA precisa de pelo menos duas ocasiões distintas.")
    entrada <- parse_data(u$data_entrada)
    validar(!is.na(entrada), "Informe datas de entrada válidas (AAAA-MM-DD).")
    datas <- if (nzchar(u$datas)) u$datas else if (variante != "entrada_escalonada") datas_comuns else ""
    if (nzchar(datas)) {
      d <- parse_data(trimws(strsplit(datas, ",", fixed = TRUE)[[1]]))
      validar(length(d) == length(t) && !anyNA(d) && all(diff(d) > 0) && all(d >= entrada), "Datas de medição: uma por ocasião, em ordem e sem anteceder a entrada.")
      dias <- as.numeric(d - entrada)
    } else if (modo_tempo == "datas") {
      d <- parse_data(t); validar(!anyNA(d) && all(diff(d) > 0) && all(d >= entrada), "Ocasiões como datas: use AAAA-MM-DD, em ordem, após a entrada.")
      dias <- as.numeric(d - entrada)
    } else if (modo_tempo == "dias" || variante == "entrada_escalonada") {
      dias <- suppressWarnings(as.numeric(sub("\\s*dias?\\s*$", "", t)))
      validar(all(is.finite(dias) & dias >= 0) && all(diff(dias) > 0), "Tempos desde a entrada devem ser dias crescentes, começando em zero ou depois.")
      d <- entrada + dias
    } else { dias <- rep(NA_real_, length(t)); d <- as.Date(rep(NA_character_, length(t))) }
    data.frame(ua_id = u$ua_id, grupo = u$grupo, sitio = u$sitio, replica = u$replica,
      momento = t, ocasiao = seq_along(t), data_entrada = as.character(entrada), coorte = u$coorte,
      dia_previsto = dias, data_prevista = as.character(d), data_real = "", tempo_decorrido_dias = NA_real_,
      subamostras_previstas = subamostras, n_medidas = "", status_ua = "", motivo_ausencia = "", observacoes = "", stringsAsFactors = FALSE)
  }))
  reais <- longitudinal_linhas(datas_reais, 3L, "Medições realizadas")
  if (!is.null(reais)) {
    reais <- reais[reais[[1]] %in% registros$ua_id, , drop = FALSE]
    chave <- paste(registros$ua_id, registros$momento, sep = "\r")
    rchave <- paste(reais[[1]], reais[[2]], sep = "\r")
    validar(!anyDuplicated(rchave) && all(rchave %in% chave), "Data realizada: informe UA e ocasião existentes, sem duplicatas.")
    idx <- match(rchave, chave); d <- parse_data(reais[[3]])
    validar(!anyNA(d) && all(d >= parse_data(registros$data_entrada[idx])), "Data realizada inválida ou anterior à entrada da UA.")
    registros$data_real[idx] <- as.character(d)
    registros$tempo_decorrido_dias[idx] <- as.numeric(d - parse_data(registros$data_entrada[idx]))
  }
  rownames(registros) <- NULL
  list(unidades = unidades, sitios = sitios, coleta = registros)
}

# Aplica datas realizadas sem reconstruir ou alterar o planejamento previsto.
longitudinal_aplicar_datas_realizadas <- function(plano, texto = "") {
  reais <- longitudinal_linhas(texto, 3L, "Medições realizadas")
  if (is.null(reais)) return(plano)
  registros <- plano$coleta
  chave <- paste(registros$ua_id, registros$momento, sep = "\r")
  # Registros fora do plano ativo ficam guardados para quando a UA/ocasião retornar.
  ativos <- paste(reais[[1]], reais[[2]], sep = "\r") %in% chave
  reais <- reais[ativos, , drop = FALSE]
  rchave <- paste(reais[[1]], reais[[2]], sep = "\r")
  shiny::validate(shiny::need(!anyDuplicated(rchave) && all(rchave %in% chave), "Data realizada: informe UA e ocasião existentes, sem duplicatas."))
  idx <- match(rchave, chave); datas <- suppressWarnings(as.Date(reais[[3]], format = "%Y-%m-%d"))
  entradas <- suppressWarnings(as.Date(registros$data_entrada[idx]))
  shiny::validate(shiny::need(!anyNA(datas) && all(datas >= entradas), "Data realizada inválida ou anterior à entrada da UA."))
  registros$data_real[idx] <- as.character(datas)
  registros$tempo_decorrido_dias[idx] <- as.numeric(datas - entradas)
  plano$coleta <- registros
  plano
}

longitudinal_desenhar <- function(coleta, fator, unidade, escalonada = FALSE) {
  d <- coleta
  d$.ua <- factor(d[[unidade]], levels = rev(unique(d[[unidade]])))
  d$.grupo <- d[[fator]]
  d$.eixo <- if (all(is.finite(d$dia_previsto))) d$dia_previsto else d$ocasiao
  if (any(nzchar(d$sitio))) d$.grupo <- paste(d$.grupo, d$sitio, sep = " / ")
  desenhar <- function(x, eixo) ggplot2::ggplot(x, ggplot2::aes(x = .data$.eixo, y = .data$.ua, group = .data$.ua, colour = .data$.grupo)) +
    ggplot2::geom_line(linewidth = .6) + ggplot2::geom_point(size = 2.5) +
    ggplot2::labs(x = eixo, y = "Mesma UA em cada linha", colour = "Grupo / sítio", caption = "Plano informado. Registros e subamostras não são réplicas independentes. Todas as UAs permanecem nas tabelas.") +
    ggplot2::theme_minimal(base_size = 12) + ggplot2::theme(legend.position = "bottom", plot.caption = ggplot2::element_text(hjust = 0))
  # Duas escalas mostram a diferença entre calendário e tempo relativo.
  if (escalonada) {
    rel <- d; rel$.escala <- "Tempo desde a entrada (dias)"
    cal <- d; cal$.escala <- "Calendário (dias desde a primeira entrada)"
    cal$.eixo <- as.numeric(as.Date(cal$data_prevista) - min(as.Date(cal$data_entrada)))
    return(desenhar(rbind(cal, rel), "Dias na escala indicada") + ggplot2::facet_wrap(~ .escala, ncol = 1, scales = "free_x"))
  }
  desenhar(d, if (all(is.finite(d$dia_previsto))) "Tempo desde a entrada (dias)" else "Ordem da ocasião")
}

# Matriz de planejamento: sem respostas simuladas e sem alterar o cadastro.
longitudinal_hierarquia_svg <- function(plano, eixo = c("espaco", "tempo"), escalonada = FALSE, sub_tipo = "novas", fator = NULL, dados_subamostras = NULL, tempo_relativo = FALSE) {
  eixo <- match.arg(eixo)
  unidades <- plano$unidades; coleta <- plano$coleta
  stopifnot(nrow(unidades) > 0, nrow(coleta) > 0)
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x), attribute = TRUE))
  cores <- c("#2587c7", "#4da748", "#f29132", "#8263ad", "#199f9d", "#cd6483")
  grupos <- unique(unidades$grupo)
  cor <- function(g) cores[(match(g, grupos) - 1L) %% length(cores) + 1L]
  rotulos_desenho <- longitudinal_rotulos_desenho(unidades)
  ordem <- if (eixo == "espaco" && any(nzchar(unidades$sitio))) order(match(unidades$grupo, grupos)) else seq_len(nrow(unidades))
  u <- head(unidades[ordem, , drop = FALSE], 40L)
  d <- coleta[coleta$ua_id %in% u$ua_id, , drop = FALSE]
  d$.valor <- d$ocasiao; modo <- "ordem"
  if (eixo == "tempo" || escalonada) {
    datas <- suppressWarnings(as.Date(d$data_prevista))
    if (tempo_relativo && all(is.finite(d$dia_previsto))) { d$.valor <- d$dia_previsto; modo <- "dias" }
    else if (all(!is.na(datas))) { d$.valor <- as.numeric(datas); modo <- "datas" }
    else if (all(is.finite(d$dia_previsto))) { d$.valor <- d$dia_previsto; modo <- "dias" }
  }
  entradas <- if (escalonada && modo == "datas") as.numeric(as.Date(u$data_entrada)) else if (escalonada && modo == "dias") rep(0, nrow(u)) else numeric()
  valores <- sort(unique(c(d$.valor, entradas)))
  marcas <- if (length(valores) > 12L) valores[unique(round(seq(1, length(valores), length.out = 12L)))] else valores
  intervalo <- range(valores)
  # No espaço, mais área para Grupo / sítio e menos para UA e intervalos entre visitas.
  visita_inicio <- if (eixo == "espaco") 430 else 450
  visita_extensao <- if (eixo == "espaco") 660 else 770
  xpos <- function(v) if (diff(intervalo) == 0) rep(if (eixo == "espaco") visita_inicio + visita_extensao / 2 else 845, length(v)) else visita_inicio + (v - intervalo[1]) / diff(intervalo) * visita_extensao
  ua_x <- if (eixo == "espaco") 275 else 210
  grupo_caracteres <- if (eixo == "espaco") 31 else 23
  tem_sitios <- eixo == "espaco" && any(nzchar(u$sitio))
  chave <- paste(u$grupo, u$sitio, sep = " / ")
  blocos <- unique(chave); ys <- numeric(nrow(u)); limites <- list(); y <- 108
  for (b in blocos) {
    idx <- which(chave == b); ys[idx] <- y + (seq_along(idx) - 1) * 23
    limites[[b]] <- c(min(ys[idx]) - 13, max(ys[idx]) + 13)
    y <- max(ys[idx]) + 42
  }
  fim <- max(ys) + 25; altura <- fim + if (escalonada) 240 else if (is.null(dados_subamostras)) 164 else 205
  titulo <- if (escalonada && tempo_relativo) "Tempo decorrido desde a entrada (dias)" else if (escalonada) "Hierarquia no espaço · calendário de entradas" else if (eixo == "espaco") "Hierarquia no espaço" else "Hierarquia no tempo"
  partes <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 %d" role="img" aria-labelledby="long-%s-titulo" class="longitudinal-hierarquia-svg" style="display:block;width:100%%;height:auto;max-width:100%%;font-family:Arial,sans-serif">', altura, eixo),
    sprintf('<title id="long-%s-titulo">%s: grupos, unidades e ocasiões previstas</title>', eixo, titulo),
    '<rect width="1280" height="100%" fill="white"/>')
  texto <- function(x, y, txt, tamanho = 14, cor = "#153952", peso = "normal", ancora = "start") sprintf('<text x="%.2f" y="%.2f" font-size="%s" fill="%s" font-weight="%s" text-anchor="%s">%s</text>', x, y, tamanho, cor, peso, ancora, esc(txt))
  linha <- function(x1, y1, x2, y2, cor, extra = "") sprintf('<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" %s/>', x1, y1, x2, y2, cor, extra)
  subtitulo <- if (escalonada) if (tempo_relativo) "Dia 0 = entrada de cada UA · 30, 60, 90… = dias de acompanhamento, não datas iguais" else "Datas previstas de entrada e medição · as trajetórias começam em épocas diferentes" else if (eixo == "espaco") "Grupos → UAs identificadas → acompanhamento das mesmas unidades" else if (modo == "datas") "Calendário previsto · distâncias horizontais proporcionais aos intervalos entre datas" else if (modo == "dias") "Tempo previsto em dias desde a entrada de cada UA" else "Ordem das ocasiões · intervalos em dias não informados"
  if (tem_sitios) subtitulo <- paste0(if (!is.null(fator) && nzchar(fator)) paste0("Fator: ", fator, " · ") else "", "Categoria → Sítio identificado → UA → acompanhamento no tempo")
  partes <- c(partes, texto(22, 27, titulo, 19, peso = "bold"), texto(22, 50, subtitulo), texto(25, 81, if (tem_sitios) "Categoria" else "Grupo / sítio", 13, peso = "bold"), texto(ua_x, 81, if (escalonada) "UA" else "Unidade amostral", 13, peso = "bold"),
    if (escalonada) texto(350, 81, "Coorte", 13, peso = "bold"))
  rotulos_eixo <- marcas
  if (escalonada && modo == "datas") {
    rotulos_eixo <- marcas[1]
    for (v in marcas[-1]) if (xpos(v) - xpos(tail(rotulos_eixo, 1)) >= 100) rotulos_eixo <- c(rotulos_eixo, v)
  }
  for (v in rotulos_eixo) {
    rotulo <- if (modo == "datas") format(as.Date(v, origin = "1970-01-01"), "%d/%m/%Y") else if (modo == "dias") paste0(v, " d") else paste0("T", v)
    partes <- c(partes, linha(xpos(v), 90, xpos(v), fim, "#d8e3eb", 'stroke-dasharray="4 5"'), texto(xpos(v), 81, rotulo, if (length(marcas) > 8L) 11 else 13, peso = "bold", ancora = "middle"))
  }
  if (tem_sitios) {
    partes <- c(partes, texto(151, 81, "Sítio", 13, peso = "bold"))
    for (g in unique(u$grupo)) {
      idx <- which(u$grupo == g)
      topo <- min(ys[idx]) - 13; base <- max(ys[idx]) + 13
      partes <- c(partes, sprintf('<g class="long-categoria" data-categoria="%s">', esc(g)),
        sprintf('<rect x="20" y="%.2f" width="120" height="%.2f" rx="6" fill="%s" opacity=".1"/>', topo, base-topo, cor(g)))
      rotulo_categoria <- strwrap(g, width = 14)
      for (k in seq_along(rotulo_categoria)) partes <- c(partes, texto(30, (topo+base)/2 + (k-(length(rotulo_categoria)+1)/2)*15 + 4, rotulo_categoria[k], 13, cor(g), "bold"))
      partes <- c(partes, '</g>')
    }
  }
  for (b in blocos) {
    idx <- which(chave == b); i <- idx[1]; lim <- limites[[b]]; cc <- cor(u$grupo[i])
    partes <- c(partes, sprintf('<rect x="20" y="%.2f" width="6" height="%.2f" rx="3" fill="%s" opacity=".3"/>', lim[1], diff(lim), cc))
    rotulos <- if (tem_sitios) strwrap(u$sitio[i], width = 14) else strwrap(paste(rotulos_desenho$grupo[match(u$ua_id[i], rotulos_desenho$ua_id)], "·", u$grupo[i], if (nzchar(u$sitio[i])) paste0("/ ", u$sitio[i])), width = grupo_caracteres)
    for (k in seq_along(rotulos)) partes <- c(partes, texto(if (tem_sitios) 151 else 36, mean(lim) + (k - (length(rotulos)+1)/2)*15 + 4, rotulos[k], 14, cc, "bold"))
    partes <- c(partes, linha(if (tem_sitios) 151 else 20, lim[2] + 8, 1250, lim[2] + 8, "#e4ebf0"))
  }
  for (i in seq_len(nrow(u))) {
    registros <- d[d$ua_id == u$ua_id[i], , drop = FALSE]
    pontos <- registros[registros$.valor %in% marcas, , drop = FALSE]
    cc <- cor(u$grupo[i]); yy <- ys[i]; id <- u$ua_id[i]
    partes <- c(partes, sprintf('<g class="long-ua" data-ua="%s"><title>%s</title>', esc(id), esc(paste(u$grupo[i], u$sitio[i], id, sep = " · "))), texto(ua_x, yy + 4, rotulos_desenho$unidade[match(id, rotulos_desenho$ua_id)], 13), linha(xpos(min(registros$.valor)), yy, xpos(max(registros$.valor)), yy, cc, 'stroke-width="2" opacity=".65"'))
    for (j in seq_len(nrow(pontos))) partes <- c(partes, sprintf('<circle class="long-visita" cx="%.2f" cy="%.2f" r="6.5" fill="%s" stroke="%s" stroke-width="1.3"><title>%s</title></circle>', xpos(pontos$.valor[j]), yy, cc, cc, esc(paste(id, paste0("Ocasião ", pontos$momento[j]), pontos$data_prevista[j], sep = " · "))))
    if (escalonada && length(entradas)) {
      ex <- xpos(entradas[i])
      partes <- c(partes, sprintf('<path class="long-entrada" data-entrada="%s" d="M %.2f %.2f l 7 7 l -7 7 l -7 -7 Z" fill="white" stroke="%s" stroke-width="2"><title>%s</title></path>', esc(u$data_entrada[i]), ex, yy - 7, cc, esc(paste("Entrada:", u$data_entrada[i], "· Coorte:", u$coorte[i]))), texto(350, yy + 4, u$coorte[i], 12))
    }
    partes <- c(partes, '</g>')
  }
  if (escalonada) {
    partes <- c(partes,
      texto(24, fim + 26, sprintf("%d UAs distintas · %d registros UA × ocasião · %d subamostras previstas", nrow(unidades), nrow(coleta), sum(coleta$subamostras_previstas)), peso = "bold"),
      sprintf('<rect class="long-legenda-leitura" x="24" y="%.2f" width="916" height="164" rx="9" fill="#f5fafc" stroke="#d6e4eb"/>', fim + 42),
      texto(40, fim + 65, if (tempo_relativo) "Como ler o tempo decorrido" else "Como ler o calendário", 15, peso = "bold"))
    leitura <- if (tempo_relativo) c(
      "Cada UA tem seu próprio dia 0, contado a partir da data de entrada.",
      "Pontos alinhados comparam o mesmo tempo de acompanhamento; as datas podem ser diferentes.") else c(
      "Cada linha acompanha a mesma UA. O losango marca sua entrada; os círculos, as medições.",
      "Coorte reúne UAs que entram na mesma época, inclusive de grupos diferentes.")
    leitura <- c(leitura, "Subamostras ficam dentro da UA e não aumentam o número de UAs independentes.")
    for (k in seq_along(leitura)) partes <- c(partes, texto(40, fim + 89 + (k-1)*21, leitura[k], 13))
    if (!is.null(dados_subamostras)) {
      descricao <- if (dados_subamostras$quantidade == 0) "Medição direta na UA · sem subamostras" else paste0(
        dados_subamostras$tipo_rotulo, if (nzchar(dados_subamostras$descricao)) paste0(" · ", dados_subamostras$descricao) else "",
        " · ", dados_subamostras$acompanhamento_rotulo)
      linhas <- strwrap(descricao, width = 115)
      for (k in seq_along(head(linhas, 2))) partes <- c(partes, texto(40, fim + 156 + (k-1)*16, linhas[k], 12))
      partes <- c(partes, sprintf('<g class="long-analises-planejadas" data-analises="%d"><title>%s</title>', dados_subamostras$analises_por_amostra, esc(descricao)),
        texto(40, fim + 195, sprintf("%d %s por amostra · repetições analíticas não criam UAs.", dados_subamostras$analises_por_amostra, if (dados_subamostras$analises_por_amostra == 1) "análise" else "análises"), 12), '</g>')
    }
    if (eixo == "espaco") {
      selecionada <- tail(d[d$.valor %in% marcas, , drop = FALSE], 1L)
      indice <- match(selecionada$ua_id, u$ua_id); nsub <- selecionada$subamostras_previstas
      centro_x <- 1110; centro_y <- fim + 150; marcador <- paste0("long-", eixo, "-seta-sub")
      partes <- c(partes,
        sprintf('<rect x="974" y="%.2f" width="272" height="164" rx="9" fill="#f5fafc" stroke="#d6e4eb"/>', fim + 42),
        texto(centro_x, fim + 65, "Dentro de cada UA", 14, peso = "bold", ancora = "middle"),
        texto(centro_x, fim + 89, if (nsub == 1) "1 subamostra prevista por ocasião" else if (nsub > 1) sprintf("%d subamostras previstas por ocasião", nsub) else "Medição direta · sem subamostras", 12, ancora = "middle"))
      if (nsub > 0) {
        partes <- c(partes,
          sprintf('<defs><marker id="%s" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M 0 0 L 10 5 L 0 10 z" fill="#b88235"/></marker></defs>', marcador),
          sprintf('<circle class="long-ua-destaque" cx="%.2f" cy="%.2f" r="10" fill="none" stroke="#b88235" stroke-width="1.6"/>', xpos(selecionada$.valor), ys[indice]),
          sprintf('<path class="long-seta-subamostras" d="M %.2f %.2f H 1262 V %.2f H 1147" fill="none" stroke="#b88235" stroke-width="1.6" marker-end="url(#%s)"/>', xpos(selecionada$.valor) + 11, ys[indice], centro_y, marcador),
          sprintf('<circle class="long-ua-ampliada" cx="1110" cy="%.2f" r="29" fill="white" stroke="%s" stroke-width="1.8"/>', centro_y, cor(u$grupo[indice])))
        quantidade <- min(nsub, 6L)
        for (k in seq_len(quantidade)) {
          angulo <- (k-1)*2*pi/quantidade-pi/2
          partes <- c(partes, sprintf('<circle class="long-subamostra" cx="%.2f" cy="%.2f" r="5" fill="none" stroke="%s" stroke-width="1.5" stroke-dasharray="2.5 2"/>', centro_x+cos(angulo)*15, centro_y+sin(angulo)*15, cor(u$grupo[indice])))
        }
        partes <- c(partes, texto(centro_x, fim + 195, if (nsub > 6) sprintf("6 de %d subamostras desenhadas", nsub) else "Círculos pontilhados = subamostras", 12, ancora = "middle"))
      }
    }
  } else {
  yleg <- fim + 26
  nota <- if (escalonada) if (tempo_relativo) "Alinhar pelo dia 0 não significa entrada simultânea no calendário. Losango = entrada; círculo = medição." else "Losango = entrada da UA; círculo = medição. Coorte identifica a época de entrada, não o grupo." else if (eixo == "espaco") "Organização esquemática: os grupos não representam coordenadas ou distâncias no campo." else if (modo == "datas" && escalonada) "Entradas diferentes são mantidas no calendário; consulte também o tempo desde a entrada de cada UA." else if (modo == "ordem") "As ocasiões são ordenadas, sem inventar intervalos ou datas." else "Datas e intervalos são os previstos; registre as datas reais nas tabelas."
  partes <- c(partes, texto(24, yleg, sprintf("%d UAs distintas · %d registros UA × ocasião · %d subamostras previstas", nrow(unidades), nrow(coleta), sum(coleta$subamostras_previstas)), peso = "bold"), texto(24, yleg + 24, "Cada linha acompanha a mesma UA. A posição vertical não representa a resposta.", 13), texto(24, yleg + 45, nota, 13))
  nsub <- max(coleta$subamostras_previstas)
  if (eixo == "espaco" && (is.null(dados_subamostras) || nsub > 0)) {
    # A chamada parte de um ponto existente e amplia somente o interior dessa UA.
    candidatas <- d[d$.valor %in% marcas, , drop = FALSE]
    selecionada <- tail(candidatas, 1L)
    indice <- match(selecionada$ua_id, u$ua_id)
    nsub <- selecionada$subamostras_previstas
    centro_x <- 1110; centro_y <- fim + 112
    marcador <- paste0("long-", eixo, "-seta-sub")
    partes <- c(partes,
      sprintf('<defs><marker id="%s" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M 0 0 L 10 5 L 0 10 z" fill="#b88235"/></marker></defs>', marcador),
      sprintf('<rect x="974" y="%.2f" width="272" height="119" rx="10" fill="#f5fafc" stroke="#d6e4eb"/>', fim + 31),
      sprintf('<circle class="long-ua-destaque" cx="%.2f" cy="%.2f" r="10" fill="none" stroke="#b88235" stroke-width="1.6"/>', xpos(selecionada$.valor), ys[indice]),
      sprintf('<path class="long-seta-subamostras" d="M %.2f %.2f H 1262 V %.2f H %.2f" fill="none" stroke="#b88235" stroke-width="1.6" stroke-linejoin="round" marker-end="url(#%s)"/>', xpos(selecionada$.valor) + 11, ys[indice], centro_y, centro_x + 37, marcador),
      texto(centro_x, fim + 53, "Dentro de cada UA", 13, peso = "bold", ancora = "middle"),
      texto(centro_x, fim + 72, if (nsub == 1) "1 subamostra prevista por ocasião" else if (nsub > 1) sprintf("%d subamostras previstas por ocasião", nsub) else "Subamostras opcionais · nenhuma prevista", 12, ancora = "middle"),
      sprintf('<circle class="long-ua-ampliada" cx="%.2f" cy="%.2f" r="29" fill="white" stroke="%s" stroke-width="1.8"/>', centro_x, centro_y, cor(u$grupo[indice])))
    quantidade <- if (nsub > 0) min(nsub, 6L) else 3L
    for (k in seq_len(quantidade)) {
      a <- (k - 1)*2*pi/quantidade - pi/2
      partes <- c(partes, sprintf('<circle class="long-subamostra" cx="%.2f" cy="%.2f" r="5" fill="none" stroke="%s" stroke-width="1.5" stroke-dasharray="2.5 2"/>', centro_x + cos(a)*15, centro_y + sin(a)*15, cor(u$grupo[indice])))
    }
    explicacao <- if (nsub > 6) sprintf("Círculos pontilhados: subamostras dentro da UA (6 de %d desenhadas).", nsub) else if (nsub > 0) sprintf("Em cada UA e em cada ocasião: %d %s (círculos pontilhados).", nsub, if (nsub == 1) "subamostra prevista" else "subamostras previstas") else "Círculos pontilhados: possibilidade de subamostragem, ainda não prevista no plano."
    partes <- c(partes, texto(24, yleg + 79, explicacao, 13),
      texto(24, yleg + 99, "Subamostras caracterizam a UA; não aumentam o número de UAs independentes.", 13),
      texto(24, yleg + 119, switch(sub_tipo, persistentes = "As mesmas subamostras mantêm identificação própria entre ocasiões.", analiticas = "Repetições analíticas caracterizam a medição; não são novas unidades de campo.", "Novas subamostras são vinculadas à UA e à ocasião de coleta."), 13))
  } else if (nsub > 0) {
    partes <- c(partes, texto(24, yleg + 80, sprintf("Até %d subamostras por UA e ocasião; não aumentam o número de UAs.", nsub), 13))
  }
  if (!is.null(dados_subamostras)) {
    descricao <- if (dados_subamostras$quantidade == 0) "Medição direta na UA · sem subamostras" else paste0("Tipo: ", dados_subamostras$tipo_rotulo,
      if (nzchar(dados_subamostras$descricao)) paste0(" · ", dados_subamostras$descricao) else "", " · ", dados_subamostras$acompanhamento_rotulo)
    linhas_tipo <- strwrap(descricao, width = 135)
    # Descrições extensas continuam acessíveis no título e no plano de coleta.
    partes <- c(partes, texto(24, yleg + 139, linhas_tipo[1], 12),
      sprintf('<g class="long-analises-planejadas" data-analises="%d"><title>%s</title>', dados_subamostras$analises_por_amostra, esc(descricao)),
      texto(24, yleg + 159, sprintf("%d %s por amostra · análises repetidas não criam subamostras ou UAs.", dados_subamostras$analises_por_amostra, if (dados_subamostras$analises_por_amostra == 1) "análise" else "análises"), 12), '</g>')
  }
  }
  if (nrow(u) < nrow(unidades) || length(marcas) < length(valores)) partes <- c(partes, texto(24, altura - 10, sprintf("Síntese: %d de %d UAs e %d de %d posições temporais. O plano completo permanece nas tabelas.", nrow(u), nrow(unidades), length(marcas), length(valores)), 12))
  paste0(paste(partes, collapse = "\n"), "\n</svg>")
}


# Códigos curtos são apenas rótulos de apresentação, compartilhados pelas hierarquias.
longitudinal_rotulos_desenho <- function(unidades) {
  data.frame(ua_id = unidades$ua_id,
    grupo = paste0("G", match(unidades$grupo, unique(unidades$grupo))),
    unidade = paste0("UA", ave(seq_len(nrow(unidades)), unidades$grupo, FUN = seq_along)), stringsAsFactors = FALSE)
}

longitudinal_tabela_tempo <- function(plano, coleta, fator, unidade) {
  rotulos <- longitudinal_rotulos_desenho(plano$unidades)
  idx <- match(coleta[[unidade]], rotulos$ua_id)
  stopifnot(!anyNA(idx), nrow(coleta) == nrow(plano$coleta))
  tab <- coleta
  nomes_grupos <- tab[[fator]]
  tab[[fator]] <- rotulos$grupo[idx]
  tab[[unidade]] <- paste(rotulos$grupo[idx], rotulos$unidade[idx], sep = "-")
  names(tab)[names(tab) == fator] <- "Grupo"
  names(tab)[names(tab) == unidade] <- "Unidade amostral"
  tab <- cbind(tab[c("Grupo", "Unidade amostral")],
    data.frame("Nome do grupo" = nomes_grupos, check.names = FALSE),
    tab[setdiff(names(tab), c("Grupo", "Unidade amostral"))])
  rotulos_colunas <- c(sitio = "Sítio", replica = "Número da UA no grupo / sítio", coorte = "Coorte",
    momento = "Momento", ocasiao = "Ocasião", data_entrada = "Data de entrada",
    dia_previsto = "Dia previsto", data_prevista = "Data prevista", data_real = "Data real",
    tempo_decorrido_dias = "Tempo decorrido (dias)", subamostras_previstas = "Subamostras previstas",
    n_medidas = "Medidas realizadas", status_ua = "Situação da UA", motivo_ausencia = "Motivo de ausência",
    observacoes = "Observações")
  alterar <- names(tab) %in% names(rotulos_colunas)
  names(tab)[alterar] <- unname(rotulos_colunas[names(tab)[alterar]])
  tab
}

# Abrevia somente a coluna de identificação na cópia exibida da coleta.
longitudinal_coleta_exibicao <- function(plano, coleta, unidade) {
  rotulos <- longitudinal_rotulos_desenho(plano$unidades)
  idx <- match(coleta[[unidade]], rotulos$ua_id)
  stopifnot(!anyNA(idx))
  coleta[[unidade]] <- paste(rotulos$grupo[idx], rotulos$unidade[idx], sep = "-")
  coleta
}

# Unidades e calendário usam os mesmos rótulos da tabela de coleta.
longitudinal_cadastro_exibicao <- function(plano, tabela) {
  rotulos <- longitudinal_rotulos_desenho(plano$unidades)
  for (coluna in intersect(c("ua_id", "codigo"), names(tabela))) {
    chaves <- if (coluna == "codigo") plano$unidades$codigo else rotulos$ua_id
    idx <- match(tabela[[coluna]], chaves)
    stopifnot(!anyNA(idx))
    tabela[[coluna]] <- paste(rotulos$grupo[idx], rotulos$unidade[idx], sep = "-")
  }
  tabela
}

# Edita só entrada/coorte, preservando IDs, cronogramas e linhas arquivadas.
longitudinal_editar_entrada <- function(unidades, cadastro_texto, linha, coluna, valor) {
  valor <- trimws(as.character(valor))
  stopifnot(linha %in% seq_len(nrow(unidades)), coluna %in% c(2,3))
  if (grepl("[;\r\n]", valor)) stop("Use um valor sem ponto e vírgula ou quebra de linha.")
  if (coluna == 2 && (!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", valor) ||
      is.na(suppressWarnings(as.Date(valor, format = "%Y-%m-%d"))) ||
      as.character(as.Date(valor, format = "%Y-%m-%d")) != valor)) stop("Informe uma data válida em AAAA-MM-DD.")
  cadastro <- longitudinal_linhas(cadastro_texto, 6L, "Cadastro")
  u <- unidades[linha, ]; campos <- c("codigo", "ua_id", "data_entrada", "coorte", "tempos", "datas")
  registro <- as.character(u[1, campos])
  registro[if (coluna == 2) 3 else 4] <- valor
  if (!is.null(cadastro)) cadastro <- cadastro[cadastro[[1]] != u$codigo, , drop = FALSE]
  paste(c(if (!is.null(cadastro) && nrow(cadastro)) apply(cadastro, 1, paste, collapse = ";"), paste(registro, collapse = ";")), collapse = "\n")
}

# Prévia curta do plano atual; as tabelas e o desenho principal conservam todas as UAs.
longitudinal_previa_svg <- function(plano, escalonada = FALSE) {
  u <- head(plano$unidades, 8L); d <- plano$coleta[plano$coleta$ua_id %in% u$ua_id, , drop = FALSE]
  r <- longitudinal_rotulos_desenho(plano$unidades)
  datas <- suppressWarnings(as.Date(d$data_prevista)); calendario <- escalonada && all(!is.na(datas))
  d$.x <- if (calendario) as.numeric(datas) else if (all(is.finite(d$dia_previsto))) d$dia_previsto else d$ocasiao
  entrada <- if (calendario) as.numeric(as.Date(u$data_entrada)) else if (escalonada) rep(0, nrow(u)) else numeric()
  limites <- range(c(d$.x, entrada)); x <- function(v) if (diff(limites)==0) rep(360,length(v)) else 190+(v-limites[1])/diff(limites)*370
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x), attribute=TRUE))
  texto <- function(x,y,t,tam=12,peso="normal") sprintf('<text x="%.2f" y="%.2f" font-size="%d" font-weight="%s" fill="#153952">%s</text>',x,y,tam,peso,esc(t))
  h <- 116+24*nrow(u)
  partes <- c(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 %d" role="img" aria-label="Prévia do planejamento atual" style="display:block;width:100%%;height:auto;font-family:Arial,sans-serif">',h),
    '<rect x="1" y="1" width="598" height="99%" rx="8" fill="#f5fafc" stroke="#d6e4eb"/>',
    texto(16,25,if(calendario) "Prévia · calendário de entradas" else "Prévia · acompanhamento das UAs",15,"bold"))
  marcas <- unique(round(seq(limites[1],limites[2],length.out=4)))
  for (v in marcas) partes <- c(partes,texto(x(v)-22,48,if(calendario) format(as.Date(v,origin="1970-01-01"),"%d/%m/%y") else paste0(v,if(all(is.finite(d$dia_previsto))) " d" else "ª"),10))
  cores <- c("#2587c7","#4da748","#f29132","#8263ad")
  for (i in seq_len(nrow(u))) {
    reg <- d[d$ua_id==u$ua_id[i],,drop=FALSE]; yy <- 70+24*(i-1); k <- match(u$ua_id[i],r$ua_id)
    cor <- cores[(match(u$grupo[i],unique(plano$unidades$grupo))-1)%%length(cores)+1]
    partes <- c(partes,texto(16,yy+4,paste(r$grupo[k],r$unidade[k],sep="-")),
      texto(105,yy+4,if(escalonada) substr(u$coorte[i],1,10) else "",11),
      sprintf('<line x1="%.2f" x2="%.2f" y1="%d" y2="%d" stroke="%s" stroke-width="2"/>',x(min(reg$.x)),x(max(reg$.x)),yy,yy,cor))
    pontos <- if(nrow(reg)>12) reg[unique(round(seq(1,nrow(reg),length.out=12))),,drop=FALSE] else reg
    for (v in pontos$.x) partes <- c(partes,sprintf('<circle class="long-previa-visita" cx="%.2f" cy="%d" r="4" fill="%s"/>',x(v),yy,cor))
    if(length(entrada)) partes <- c(partes,sprintf('<path class="long-previa-entrada" d="M %.2f %d l 6 6 l -6 6 l -6 -6 Z" fill="white" stroke="%s" stroke-width="1.5"/>',x(entrada[i]),yy-6,cor))
  }
  partes <- c(partes,texto(16,h-32,if(escalonada) "Losango = entrada · círculo = medição da mesma UA" else "Cada linha acompanha a mesma UA nas medições previstas.",11),
    texto(16,h-14,sprintf("%d de %d UAs · plano completo na aba Desenho",nrow(u),nrow(plano$unidades)),11),'</svg>')
  paste(partes,collapse="\n")
}
