# Material de apoio específico; exemplos são didáticos e não alteram o formulário.
experimental_esquema_ui <- function(tipo) {
  # O exemplo fatorial em blocos contém o mesmo conjunto de combinações em cada bloco.
  if (identical(tipo, "fatorial_dbc")) return(shiny::div(class = "exp-esquema-blocos", lapply(seq_len(2), function(i) shiny::div(class = "exp-esquema-bloco", shiny::strong(paste("Bloco", i)), experimental_esquema_ui("fatorial")))))
  celula <- function(x) shiny::div(class = "exp-esquema-celula", x)
  if (tipo == "DBC") return(shiny::div(class = "exp-esquema-blocos", role = "img", `aria-label` = "Três blocos, cada um com os tratamentos A, B e C em ordens distintas",
    lapply(seq_len(3), function(i) shiny::div(class = "exp-esquema-bloco",
      shiny::strong(paste("Bloco", i)), shiny::div(class = "exp-esquema-linha", lapply(list(c("B", "A", "C"), c("C", "B", "A"), c("A", "C", "B"))[[i]], celula))))))
  if (tipo == "DQL") return(shiny::div(role = "img", `aria-label` = "Quadrado latino: cada tratamento ocorre uma vez em cada linha e coluna",
    shiny::tags$table(class = "dic-conceito-tabela",
      shiny::tags$thead(shiny::tags$tr(lapply(c("", "Coluna 1", "Coluna 2", "Coluna 3"), shiny::tags$th))),
      shiny::tags$tbody(lapply(seq_len(3), function(i) shiny::tags$tr(shiny::tags$th(paste("Linha", i)),
        lapply(list(c("A", "B", "C"), c("C", "A", "B"), c("B", "C", "A"))[[i]], shiny::tags$td)))))))
  if (tipo == "fatorial") return(shiny::div(role = "img", `aria-label` = "Todas as seis combinações de dois níveis de A e três níveis de B",
    shiny::tags$table(class = "dic-conceito-tabela",
      shiny::tags$thead(shiny::tags$tr(lapply(c("A × B", "B1", "B2", "B3"), shiny::tags$th))),
      shiny::tags$tbody(lapply(seq_len(2), function(i) shiny::tags$tr(shiny::tags$th(paste0("A", i)),
        lapply(seq_len(3), function(j) shiny::tags$td(paste0("A", i, " × B", j)))))))))
  shiny::div(class = "exp-esquema-blocos", role = "img", `aria-label` = "Dois blocos com duas parcelas; cada parcela contém três subparcelas",
    lapply(seq_len(2), function(i) shiny::div(class = "exp-esquema-bloco",
      shiny::strong(paste("Bloco", i)), shiny::div(class = "exp-esquema-parcelas",
        lapply(if (i == 1) c("A2", "A1") else c("A1", "A2"), function(a) shiny::div(class = "exp-esquema-parcela",
          shiny::strong(paste("Parcela", a)), shiny::div(class = "exp-esquema-linha", lapply(c("B2", "B1", "B3"), celula))))))))
}

# Ilustração temporal estática: linhas são períodos, colunas são os mesmos tanques.
experimental_esquema_crossover_ui <- function() {
  tratamentos <- list(c("A", "B", "C"), c("C", "A", "B"), c("B", "C", "A"))
  shiny::div(role = "img", `aria-label` = "Três tanques acompanhados por três períodos; cada tanque recebe as três dietas em sequência",
    shiny::tags$table(class = "dic-conceito-tabela",
      shiny::tags$thead(shiny::tags$tr(lapply(c("", "Tanque 1", "Tanque 2", "Tanque 3"), shiny::tags$th))),
      shiny::tags$tbody(lapply(seq_len(3), function(i) shiny::tags$tr(
        shiny::tags$th(paste("Período", i)), lapply(tratamentos[[i]], shiny::tags$td))))))
}

conceitos_crossover <- function() {
  fontes <- c("Penn State · crossover" = "https://online.stat.psu.edu/stat502/Lesson12",
    "NIH · quando usar" = "https://researchmethodsresources.nih.gov/methods/additional",
    "Penn State · sequências e efeito residual" = "https://online.stat.psu.edu/stat509/lesson/15/15.3")
  list(
    crossover = list(menu = "Reversível (crossover)", icone = "arrows-rotate",
      titulo = "A mesma unidade recebe tratamentos em períodos diferentes",
      resumo = "No DQL reversível, ou crossover, cada unidade experimental recebe todos os tratamentos, um por período. Você compara as respostas da mesma unidade sob condições diferentes.",
      pontos = c("As linhas do quadrado representam períodos; as colunas, unidades. Cada tratamento aparece uma vez em cada período e uma vez em cada unidade.",
        "É uma opção quando a resposta pode ser medida repetidamente, as condições são relativamente estáveis e os efeitos podem se dissipar entre tratamentos.",
        "Cada unidade funciona como sua própria referência. Isso ajuda a controlar diferenças persistentes entre unidades, mas não dispensa a justificativa do tamanho do estudo."),
      figura = experimental_esquema_crossover_ui(),
      legenda = "Exemplo didático: três tanques, três dietas e três períodos. A, B e C identificam tratamentos, não resultados.",
      exemplo = "Para comparar a digestibilidade (quanto do alimento é aproveitado) de três dietas, os mesmos tanques de peixes recebem A, B e C, com adaptação prevista no protocolo. O tanque recebe a dieta; os peixes medidos nele são subamostras.",
      cuidado = "Crescimento acumulado, mortalidade e alterações permanentes não são respostas adequadas para essa troca simples: o efeito anterior não pode ser desfeito.",
      trilha = "Em Aplicação, escolha Reversível (crossover). Confira nome da unidade, duração dos períodos e adaptação.",
      fonte = fontes[1:2]),
    crossover_cuidados = list(menu = "Cuidados no crossover", icone = "clock-rotate-left",
      titulo = "Antes da troca, considere o que pode permanecer",
      resumo = "Efeito residual (carryover) é a influência de um tratamento que continua no período seguinte. A resposta pode, então, refletir o tratamento atual e o anterior.",
      pontos = c("Preveja, quando necessário, um intervalo para dissipar o efeito anterior (washout). A adaptação ao novo tratamento também exige justificativa biológica; não há prazo universal.",
        "Sorteie sequências válidas. O quadrado latino distribui tratamentos entre unidades e períodos, mas não equilibra automaticamente todos os pares de tratamentos consecutivos.",
        "Registre unidade, período e tratamento. Três tanques em três períodos geram nove registros; continuam sendo três tanques acompanhados, não nove unidades independentes."),
      figura = shiny::div(class = "dic-conceito-fluxo", lapply(c("Tratamento A", "Intervalo previsto", "Tratamento B"), function(x) shiny::div(shiny::strong(x)))),
      legenda = "Trecho ilustrativo de uma sequência. A duração do intervalo deve ser definida no protocolo.",
      exemplo = "Se a dieta A ainda influencia a digestão durante o período B, a resposta pode misturar os efeitos das duas dietas. O protocolo precisa permitir avaliar a resposta ao novo tratamento.",
      cuidado = "A análise deve considerar tratamento, período e diferenças entre unidades, além da dependência entre medidas da mesma unidade. O sorteio não demonstra ausência de efeito residual.",
      trilha = "Defina os intervalos e a análise antes da coleta. Guarde os códigos das unidades e registre perdas por período.",
      fonte = fontes[c(1, 3)])
  )
}

conceitos_experimentais <- function(tipo) {
  if (identical(tipo, "superficie")) return(planejar_sup_conceitos())
  # Reutiliza os oito tópicos do fatorial adaptando a casualização e o modelo aos blocos.
  if (identical(tipo, "fatorial_dbc")) {
    # Mantém a organização didática do fatorial já aprovado.
    temas <- conceitos_experimentais("fatorial")
    # Apresenta a justificativa específica dos blocos.
    temas$estrutura$resumo <- experimental_tipo_info(tipo)$contexto
    # Explica a mesma lista de combinações dentro de cada bloco.
    temas$estrutura$pontos[2] <- "Cada bloco contém todas as combinações de A e B, sorteadas entre suas UEs. O bloco controla uma fonte conhecida de variação."
    # Substitui o sorteio global pela casualização independente por bloco.
    temas$sorteio$pontos[2] <- "Sorteie todas as combinações uma vez em cada bloco, preservando Bloco, Fator A e Fator B."
    # Conta repetições pela quantidade de blocos completos.
    temas$repeticoes$resumo <- "N = níveis de A × níveis de B × blocos. Cada combinação ocorre uma vez em cada bloco."
    # Usa os graus de liberdade do fatorial em blocos.
    temas$repeticoes$pontos[1] <- "O modelo clássico balanceado precisa de mais de um bloco para estimar o erro residual."
    # Inclui o bloco junto dos fatores e da interação no modelo.
    temas$modelo$pontos[1] <- "O modelo inclui bloco, fator A, fator B e interação A × B; o ajuste conserva a organização do sorteio."
    # Mostra uma equação específica sem transformar o bloco em tratamento.
    temas$modelo$figura <- shiny::div(class = "dic-conceito-modelo", shiny::div(class = "dic-conceito-equacao", "Yᵢⱼₖ = μ + Bₖ + Aᵢ + Cⱼ + (AC)ᵢⱼ + εᵢⱼₖ"))
    # Usa exemplos em blocos em todos os tópicos estruturais.
    for (nome in c("estrutura", "sorteio", "repeticoes")) { temas[[nome]]$figura <- experimental_esquema_ui(tipo); temas[[nome]]$exemplo <- "Duas rações e três densidades formam seis combinações em cada bloco. Três blocos completos utilizam 18 tanques." }
    # Devolve os tópicos próprios da nova página.
    return(temas)
  }
  info <- experimental_tipo_info(tipo)
  d <- switch(tipo,
    DBC = list(
      titulo = "Compare tratamentos dentro de blocos semelhantes",
      pontos = c("Forme os blocos com uma característica conhecida antes da aplicação dos tratamentos, como lote, posição ou momento de condução.", "Cada bloco completo contém uma unidade de cada tratamento. O bloco controla variação; não é o tratamento que se deseja comparar.", "As unidades devem ser semelhantes dentro do bloco; diferenças entre blocos podem existir e entram no modelo."),
      exemplo = "Em três lotes de juvenis, compare as mesmas rações em tanques independentes de cada lote. O lote pode definir o bloco; o tanque que recebe a ração é a UE.",
      cuidado = "Uma simples numeração não cria blocos úteis. Registre qual característica justifica o agrupamento.",
      sorteio = c("Sorteie os tratamentos separadamente dentro de cada bloco.", "Mantenha um exemplar de cada tratamento por bloco completo; não faça um único sorteio global que destrua essa estrutura.", "A posição da grade pode ajudar na leitura, mas o identificador Bloco é que conserva o agrupamento na planilha."),
      contagem = "N = tratamentos × blocos. Três tratamentos em quatro blocos correspondem a 12 UEs, com quatro ocorrências de cada tratamento.",
      limite = "Com uma UE por tratamento em cada bloco, a interação tratamento × bloco não tem uma estimativa separada do erro.",
      equacao = "Yᵢⱼ = μ + τᵢ + βⱼ + εᵢⱼ",
      modelo = c("O efeito de tratamento é avaliado com ajuste para o bloco.", "A referência aditiva inclui tratamento e bloco; omitir blocos na análise perde a correspondência com o sorteio.", "Para uma resposta contínua, avalie os resíduos do modelo completo. Contagens e outras escalas podem exigir outra família, conservando o bloco.")),
    DQL = list(
      titulo = "Controle duas fontes de variação com um quadrado latino",
      pontos = c("Linhas e colunas representam duas fontes distintas de variação que se pretende controlar.", "Com k tratamentos, são necessárias k linhas e k colunas. Cada tratamento aparece uma vez em cada linha e coluna.", "O quadrado descreve o controle do experimento; uma disposição física quadrada, sozinha, não justifica o DQL."),
      exemplo = "Uma bancada de aquicultura apresenta variação em duas direções conhecidas. Três tratamentos podem ocupar nove unidades, com cada tratamento uma vez em cada linha e coluna.",
      cuidado = "O modelo usual pressupõe aditividade. Não adote o DQL para estimar livremente interações entre tratamento, linha e coluna.",
      sorteio = c("Parta de um quadrado válido e permute linhas, colunas e rótulos dos tratamentos.", "A casualização precisa preservar uma ocorrência de cada tratamento por linha e coluna; um embaralhamento global não preserva essa propriedade.", "Registre os dois controles e mantenha suas identificações depois da coleta."),
      contagem = "N = k². Quatro tratamentos exigem 16 UEs, quatro linhas e quatro colunas; cada tratamento ocorre quatro vezes.",
      limite = "Um quadrado 2 × 2 não deixa graus de liberdade residuais no modelo aditivo usual. Perdas podem comprometer o equilíbrio e exigem análise adequada.",
      equacao = "Yᵢⱼₖ = μ + Lᵢ + Cⱼ + τₖ + εᵢⱼₖ",
      modelo = c("O modelo aditivo separa tratamento, linha e coluna.", "Os graus de liberdade residuais são (k − 1)(k − 2) no quadrado completo. O índice de repetição da planilha não substitui os controles por linha e coluna.", "Interações com as fontes de controle não são estimadas separadamente nessa referência; examine a plausibilidade dessa restrição.")),
    fatorial = list(
      titulo = "Estude combinações e a interação entre dois fatores",
      pontos = c("Um arranjo fatorial combina todos os níveis de A com todos os níveis de B.", "Fatorial descreve os tratamentos; a forma de casualização é outra decisão. Nesta tela, as combinações são distribuídas em DIC.", "A interação indica que o efeito de um fator depende do nível do outro; isso muda como os resultados devem ser resumidos."),
      exemplo = "Duas rações e três densidades formam seis combinações. Com três tanques independentes por combinação, o experimento utiliza 18 tanques.",
      cuidado = "A melhor ração pode depender da densidade. Uma média geral por ração pode esconder esse comportamento.",
      sorteio = c("Liste todas as combinações antes de sortear as UEs.", "Sorteie as combinações inteiramente ao acaso, mantendo as repetições previstas por combinação.", "Conserve Fator_A e Fator_B em colunas separadas; o rótulo combinado ajuda na leitura, mas não deve ser a única informação dos fatores."),
      contagem = "N = níveis de A × níveis de B × repetições por combinação. A repetição vale para cada combinação, não para cada fator isoladamente.",
      limite = "Sem repetição por combinação, o modelo completo com interação não dispõe de erro residual para o teste F usual.",
      equacao = "Yᵢⱼₖ = μ + Aᵢ + Bⱼ + (AB)ᵢⱼ + εᵢⱼₖ",
      modelo = c("Inclua efeitos de A, B e interação A × B no modelo de referência.", "Examine a interação antes de interpretar efeitos principais isolados; comparações dentro de níveis podem responder melhor à pergunta.", "As UEs continuam sendo as réplicas independentes. Medir vários indivíduos na mesma UE não replica a combinação.")),
    split_plot = list(
      titulo = "Reconheça os dois níveis de aplicação dos tratamentos",
      pontos = c("O fator principal é aplicado à parcela; o fator subdividido é aplicado às subparcelas dentro dela.", "Há dois níveis de casualização: parcelas dentro do bloco e subparcelas dentro da parcela.", "A precisão e o erro apropriado podem diferir para os fatores. Subparcelas não acrescentam réplicas independentes do fator principal."),
      exemplo = "Uma condição de manejo aplicada à parcela inteira é combinada com variedades alocadas às subparcelas. Cada parcela mantém sua identidade, mesmo com várias medições internas.",
      cuidado = "Dois fatores não tornam um estudo automaticamente uma parcela subdividida. O que define o plano é como os tratamentos podem ser aplicados e sorteados.",
      sorteio = c("Dentro de cada bloco, sorteie os níveis do fator principal entre as parcelas.", "Dentro de cada parcela, faça o sorteio dos níveis do fator subdividido entre as subparcelas.", "Preserve Bloco, Parcela e Subparcela. A coluna UE identifica o registro da subparcela e não transforma cada linha em réplica independente do fator principal."),
      contagem = "Parcelas = blocos × níveis do fator principal. Subparcelas = parcelas × níveis do fator subdividido. Três blocos, dois níveis principais e três subdivididos geram seis parcelas e 18 subparcelas.",
      limite = "A comparação do fator principal depende da replicação entre parcelas. Um único bloco não fornece o erro entre parcelas do esquema clássico balanceado.",
      equacao = "Yᵢⱼₖ = μ + Bᵢ + Aⱼ + uᵢⱼ + Cₖ + (AC)ⱼₖ + εᵢⱼₖ",
      modelo = c("O modelo distingue o erro da parcela (u) do erro da subparcela (ε).", "O fator principal é comparado com o erro entre parcelas; o fator subdividido e a interação utilizam o erro entre subparcelas.", "Uma ANOVA fatorial com um único erro não representa o sorteio. Medições repetidas e subamostras podem exigir estrutura adicional.")))
  fonte <- setNames(info$fonte, paste(info$sigla, "· referência de planejamento"))
  tema <- function(menu, icone, titulo, resumo, pontos, exemplo = d$exemplo, cuidado = d$cuidado, figura = experimental_esquema_ui(tipo)) {
    list(menu = menu, icone = icone, titulo = titulo, resumo = resumo, pontos = pontos,
      figura = figura, legenda = "Esquema didático: ilustra a organização, sem alterar o planejamento preenchido.",
      exemplo = exemplo, cuidado = cuidado,
      trilha = "Configure o plano e gere o croqui; declare as respostas em Variáveis do experimento e confira os identificadores na Ficha de campo.", fonte = fonte)
  }
  comuns <- conceitos_dic()
  unidade <- comuns$unidade
  if (tipo == "split_plot") unidade <- tema("Parcela, subparcela e subamostra", "sitemap", "A unidade de comparação depende do fator", d$pontos[[1]], d$pontos,
    cuidado = "Um peixe medido dentro de uma subparcela é uma subamostra; não é uma nova parcela para comparar o fator principal.")
  coleta <- comuns$coleta
  coleta$trilha <- "Declare as respostas na aba de variáveis. A ficha e os arquivos Excel, CSV e Projeto R conservam os identificadores do planejamento."
  tempo <- comuns$subamostras
  tempo$cuidado <- "O modelo deve conservar os blocos, os fatores e os níveis de casualização, além de tratar eventual dependência temporal."
  cuidados <- comuns$cuidados
  cuidados$resumo <- "Um planejamento bem documentado combina uma pergunta clara, uso responsável de recursos e rastreabilidade."
  cuidados$trilha <- "Guarde o croqui, a ficha, o protocolo e os registros de ocorrências, com identificação das unidades."
  temas <- list(estrutura = tema("O que é e quando usar", "diagram-project", d$titulo, info$contexto, d$pontos),
    unidade = unidade,
    sorteio = tema("Casualização e croqui", "shuffle", "Sorteie sem perder a estrutura do delineamento", "A casualização respeita as restrições definidas antes da coleta.", d$sorteio),
    repeticoes = tema("Repetições e tamanho do plano", "hashtag", "Conte as unidades no nível correto", d$contagem, c(d$limite, "Aumentar o número de medições dentro da mesma unidade não substitui novas réplicas independentes.", "A quantidade planejada não é uma garantia de poder estatístico; justifique-a pela pergunta e pela variabilidade esperada.")),
    coleta = coleta, subamostras = tempo,
    modelo = tema("Modelo e estrutura de erro", "square-root-variable", "A análise acompanha o modo de casualização", "Referência para respostas contínuas; a escolha final depende da escala e da estrutura dos registros.", d$modelo,
      figura = shiny::div(class = "dic-conceito-modelo", shiny::div(class = "dic-conceito-equacao", role = "math", d$equacao))),
    cuidados = cuidados)
  if (identical(tipo, "DQL")) {
    # Os dois usos ficam acessíveis sem depender da geração de um croqui.
    temas$estrutura$pontos[3] <- "A forma quadrada, sozinha, não justifica o DQL. A aplicação reversível organiza tratamentos no tempo; veja os dois tópicos seguintes."
    temas$unidade$pontos[3] <- "No reversível, a mesma unidade recebe tratamentos diferentes ao longo dos períodos. Seus registros continuam ligados pelo mesmo identificador."
    temas$sorteio$pontos[3] <- "Na aplicação espacial, registre linha e coluna. No reversível, sorteie sequências válidas e conserve unidade e período na coleta."
    temas$repeticoes$resumo <- paste("Na aplicação espacial:", d$contagem)
    temas$repeticoes$pontos[2] <- "No reversível com k tratamentos, a tela acompanha k unidades por k períodos: k² registros. Mais medições na mesma unidade não criam unidades independentes."
    temas$modelo$resumo <- "A equação abaixo representa o DQL espacial com resposta contínua. A aplicação reversível também precisa considerar as medições da mesma unidade no tempo."
    temas$modelo$pontos[3] <- "No reversível, considere tratamento, período e unidade, além da correlação entre suas medidas. A fórmula espacial, sozinha, não define essa dependência."
    temas$modelo$legenda <- "Referência do DQL espacial: L representa linha; C, coluna; τ, tratamento. Não executa uma análise."
    temas <- c(temas["estrutura"], conceitos_crossover(), temas[setdiff(names(temas), "estrutura")])
  }
  temas
}

conceitos_experimentais_ui <- function(tipo) {
  temas <- conceitos_experimentais(tipo)
  rotulo <- experimental_tipo_info(tipo)$sigla
  paineis <- lapply(seq_along(temas), function(i) bslib::nav_panel(
    shiny::tagList(shiny::span(class = "dic-conceito-numero", sprintf("%02d", i)), shiny::span(temas[[i]]$menu)),
    value = names(temas)[[i]], painel_conceito_dic_ui(temas[[i]], names(temas)[[i]], i, rotulo)))
  shiny::tagList(shiny::tags$link(rel = "stylesheet", href = "conceitos-dic.css?v=6-fontes-colunas"),
    shiny::div(class = "planejamento-apoio dic-apoio exp-apoio", `data-apoio-experimental` = tipo,
      do.call(bslib::navset_pill_list, c(paineis, list(widths = c(3, 9), well = FALSE)))))
}
