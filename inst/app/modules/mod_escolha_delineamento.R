source(if (file.exists("modules/planejamento_analises.R")) "modules/planejamento_analises.R" else "inst/app/modules/planejamento_analises.R", encoding = "UTF-8", local = TRUE)
# Escolha orientada: perguntas e resultados compartilham um grafo explícito.
# O percurso apenas navega: não modifica fichas, variantes nem formulários.
opcao_escolha <- function(titulo, texto, destino) list(titulo = titulo, texto = texto, destino = destino)

# A marcação do material do autor só admite negrito; o restante é texto escapado.
pergunta1_texto_ui <- function(texto) {
  partes <- strsplit(texto, "**", fixed = TRUE)[[1]]
  shiny::tagList(lapply(seq_along(partes), function(i) {
    if (i %% 2L == 0L) shiny::tags$strong(.noWS = c("before", "after"), partes[[i]]) else partes[[i]]
  }))
}

pergunta1_exemplos <- local({
  dados <- NULL
  function() {
    if (is.null(dados)) {
      caminho <- "www/escolha-pergunta1/exemplos.json"
      if (!file.exists(caminho)) caminho <- file.path("inst/app", caminho)
      dados <<- jsonlite::fromJSON(caminho, simplifyVector = FALSE)
    }
    dados
  }
})

pergunta1_exemplo_ui <- function(exemplo) {
  shiny::div(class = "pergunta1-exemplo", `data-pergunta1-exemplo` = exemplo$numero,
    hidden = if (exemplo$numero != 1L) NA else NULL,
    style = paste0("--exemplo-cor:", exemplo$cor_forte, ";--exemplo-fundo:", exemplo$cor_clara),
    shiny::div(class = "pergunta1-descricao",
      shiny::h4(paste0(exemplo$numero, ". ", exemplo$titulo)),
      if (!is.null(exemplo$selo)) shiny::span(class = "pergunta1-selo", exemplo$selo),
      shiny::p(pergunta1_texto_ui(exemplo$texto)),
      shiny::tags$ul(class = "pergunta1-chave", lapply(exemplo$chave, function(item) {
        shiny::tags$li(shiny::tags$strong(.noWS = c("before", "after"), paste0(item$rotulo, ":")),
          " ", pergunta1_texto_ui(item$texto))
      }))),
    shiny::div(class = "pergunta1-figura", shiny::tags$img(
      src = paste0("escolha-pergunta1/", exemplo$svg), alt = exemplo$titulo)))
}

pergunta1_unidades_ui <- function() {
  shiny::div(class = "pergunta1-termos pergunta1-unidades",
    shiny::h4("Unidade experimental e unidade amostral"),
    shiny::tags$ul(class = "pergunta1-unidades-lista",
      shiny::tags$li(pergunta1_texto_ui("**Unidade experimental** é a menor unidade que pode receber um tratamento de forma independente. Se a ração é sorteada por tanque, **o tanque é a unidade experimental**.")),
      shiny::tags$li(pergunta1_texto_ui("**Unidade amostral** é a unidade selecionada pelo plano de amostragem para representar a população, como uma mesa de ostras selecionada em cada estuário. Uma unidade pode ser experimental e também amostral, conforme o plano."))),
    shiny::p(class = "pergunta1-repeticoes", pergunta1_texto_ui("**Atenção às repetições:** medir 10 peixes em um tanque não cria 10 repetições do tratamento. Nesse exemplo, os peixes são **subamostras do tanque**.")))
}

pergunta1_ui <- function(id) {
  dados <- pergunta1_exemplos()
  abas <- c(condicao = "O que é condição?", experimental = "Exemplos experimentais", observacional = "Exemplos observacionais")
  introducoes <- c(
    experimental = "Você cria as condições e **sorteia** qual unidade recebe cada uma. É o sorteio que permite atribuir a diferença ao tratamento, no laboratório ou no meio do manguezal.",
    observacional = "Você escolhe onde e quando amostrar, mas **não cria a diferença** que quer estudar. As conclusões falam em associação, com cautela ao afirmar causa.")
  shiny::div(class = "pergunta1-estudo",
    shiny::h3(class = "escolha-foco", tabindex = "-1", "Quem define as condições que você vai comparar?"),
    shiny::p(class = "pergunta1-abertura", pergunta1_texto_ui("Se você **cria** as condições e **sorteia** quem recebe cada uma, sua pesquisa é um **experimento**. Se as condições **já existiam** e você apenas as registra, é **observacional**. Explore as abas antes de escolher.")),
    shiny::div(class = "pergunta1-abas", role = "tablist", `aria-label` = "Formas de investigar",
      lapply(names(abas), function(aba) shiny::tags$button(type = "button", role = "tab",
        id = paste0(id, "-aba-", aba), `data-pergunta1-aba` = aba,
        `aria-controls` = paste0(id, "-painel-", aba), `aria-selected` = if (aba == "condicao") "true" else "false",
        tabindex = if (aba == "condicao") "0" else "-1", abas[[aba]]))),
    shiny::div(class = "pergunta1-leitura",
     shiny::div(class = "pergunta1-painel pergunta1-condicao", role = "tabpanel", tabindex = "0",
      id = paste0(id, "-painel-condicao"), `aria-labelledby` = paste0(id, "-aba-condicao"),
      shiny::p(pergunta1_texto_ui("Condição é **cada situação diferente que você vai comparar**. Árvores com rede e sem rede são duas condições; três estuários são três condições. Toda comparação precisa de pelo menos duas.")),
      shiny::div(class = "pergunta1-conceitos",
        shiny::div(class = "pergunta1-bifurcacao", `aria-hidden` = "true",
          shiny::tags$svg(viewBox = "0 0 100 200", preserveAspectRatio = "none", focusable = "false",
            shiny::tags$defs(
              shiny::tags$marker(id = paste0(id, "-seta-exp"), viewBox = "0 0 10 10",
                refX = "10", refY = "5", markerWidth = "2.6", markerHeight = "2.6", orient = "auto",
                shiny::tags$polygon(class = "pergunta1-seta-exp", points = "0,0 10,5 0,10")),
              shiny::tags$marker(id = paste0(id, "-seta-obs"), viewBox = "0 0 10 10",
                refX = "10", refY = "5", markerWidth = "2.6", markerHeight = "2.6", orient = "auto",
                shiny::tags$polygon(class = "pergunta1-seta-obs", points = "0,0 10,5 0,10"))),
            shiny::tags$path(class = "pergunta1-ligacao-exp", d = "M14 100 L98 50", `vector-effect` = "non-scaling-stroke",
              `marker-end` = paste0("url(#", id, "-seta-exp)")),
            shiny::tags$path(class = "pergunta1-ligacao-obs", d = "M14 100 L98 150", `vector-effect` = "non-scaling-stroke",
              `marker-end` = paste0("url(#", id, "-seta-obs)"))),
          shiny::span(class = "pergunta1-origem")),
        shiny::div(class = "pergunta1-conceito pergunta1-conceito-exp",
          shiny::p(pergunta1_texto_ui("**No experimento**, você **aplica as condições** para testar seus efeitos. Cada condição aplicada é um **tratamento**.")),
          shiny::tags$em("ração A, B ou C · com ou sem isca · 5, 10 ou 15 % de sal"),
          shiny::div(class = "pergunta1-escolha-slot", `data-pergunta1-slot` = "experimental",
            shiny::tags$button(type = "button", class = "escolha-opcao", `data-escolha-no` = "inicio", `data-escolha-opcao` = "experimental",
              shiny::strong("Eu aplico as condições"), shiny::span("Experimental · sorteio quem recebe cada condição"), shiny::icon("arrow-right")))),
        shiny::div(class = "pergunta1-conceito pergunta1-conceito-obs",
          shiny::p(pergunta1_texto_ui("**No estudo observacional**, a condição **já existia**: é uma característica do lugar, do tempo ou do grupo.")),
          shiny::tags$em("estuário 1, 2 ou 3 · seca ou chuvosa · com ou sem garimpo"),
          shiny::div(class = "pergunta1-escolha-slot", `data-pergunta1-slot` = "observacional",
            shiny::tags$button(type = "button", class = "escolha-opcao", `data-escolha-no` = "inicio", `data-escolha-opcao` = "observacional",
              shiny::strong("Eu observo condições já existentes"), shiny::span("Observacional · comparo o que já é diferente"), shiny::icon("arrow-right"))))),
      shiny::div(class = "pergunta1-termos pergunta1-fator",
        shiny::h4("Fator, nível e tratamento"),
        shiny::tags$ul(class = "pergunta1-fator-lista",
          shiny::tags$li(pergunta1_texto_ui("**Fator** é a característica que você compara, como **tipo de ração**. **Níveis** são suas opções: A, B e C.")),
          shiny::tags$li(pergunta1_texto_ui("Com apenas esse fator no experimento, **3 níveis correspondem a 3 tratamentos**. Ao cruzar **3 rações × 2 densidades**, cada combinação é um tratamento: **6 tratamentos** ao todo. Uma condição de **controle** também conta como tratamento.")),
          shiny::tags$li(pergunta1_texto_ui("No estudo observacional, os grupos também podem ser **níveis de um fator**; são condições registradas, sem atribuir tratamentos às unidades."))))),
    lapply(names(introducoes), function(grupo) {
      shiny::div(class = "pergunta1-painel", role = "tabpanel", tabindex = "0", hidden = NA,
        id = paste0(id, "-painel-", grupo), `aria-labelledby` = paste0(id, "-aba-", grupo),
        `data-pergunta1-grupo` = grupo,
        shiny::p(pergunta1_texto_ui(introducoes[[grupo]])),
        shiny::div(class = "pergunta1-seletor", shiny::span("Clique em um exemplo:"),
          shiny::div(class = "pergunta1-numeros", lapply(dados[[grupo]], function(exemplo) {
            shiny::tags$button(type = "button", class = "pergunta1-numero", `data-pergunta1-numero` = exemplo$numero,
              `aria-pressed` = if (exemplo$numero == 1L) "true" else "false",
              `aria-label` = paste0("Exemplo ", exemplo$numero, ": ", exemplo$titulo),
              style = paste0("--exemplo-cor:", exemplo$cor_forte), exemplo$numero)
          }))),
        shiny::div(class = "pergunta1-exemplos", `aria-live` = "polite", `aria-atomic` = "true",
          lapply(dados[[grupo]], pergunta1_exemplo_ui)))
    })))
}

# Destaques sem HTML nas perguntas: o texto continua sendo a fonte de leitura.
texto_escolha_destaque <- function(texto, termos) {
  posicoes <- gregexpr(paste(termos, collapse = "|"), texto, perl = TRUE)[[1]]
  if (posicoes[[1]] < 0L) return(texto)
  tamanhos <- attr(posicoes, "match.length")
  partes <- list()
  inicio <- 1L
  for (i in seq_along(posicoes)) {
    fim <- posicoes[[i]] + tamanhos[[i]] - 1L
    if (posicoes[[i]] > inicio) partes <- append(partes, list(substr(texto, inicio, posicoes[[i]] - 1L)))
    partes <- append(partes, list(shiny::tags$b(class = "escolha-destaque", .noWS = c("before", "after"), substr(texto, posicoes[[i]], fim))))
    inicio <- fim + 1L
  }
  if (inicio <= nchar(texto)) partes <- append(partes, list(substr(texto, inicio, nchar(texto))))
  shiny::tagList(partes)
}

arvore_escolha_delineamento <- function() {
  list(
    inicio = list(etapa = "Forma de investigar", titulo = "Quem define as condições comparadas?",
      ajuda = "Tratamento é uma condição aplicada pelo pesquisador para testar seu efeito, como ração, dose ou densidade de cultivo.",
      exemplo_titulo = "Mesas de ostras como indicadoras do ambiente",
      exemplo = c("Você coloca ostras de tamanho inicial semelhante em mesas de diferentes estuários e compara o crescimento.",
        "As ostras indicam a resposta às condições ambientais já existentes. Sem modificar essas condições, a comparação é observacional."),
      nota = "Instalar mesas não cria, por si só, um tratamento. Aplicar diferentes rações ou densidades para testar seus efeitos caracteriza um experimento.",
      opcoes = list(
        experimental = opcao_escolha("Eu aplico as condições", "Experimental · Defino quais unidades recebem cada ração, dose ou manejo e comparo as respostas.", "exp_escalas"),
        observacional = opcao_escolha("Eu observo condições já existentes", "Observacional · Seleciono ambientes ou grupos que já diferem, sem criar a diferença que quero estudar.", "obs_objetivo"))),
    obs_objetivo = list(etapa = "Objetivo observacional", titulo = "Qual é o foco principal da sua pergunta?",
      ajuda = "Pense no que você quer explicar: diferenças entre grupos, uma variação ambiental, uma mudança após um evento ou a evolução no tempo.",
      nota = "Tempo também pode aparecer em estudos de impacto e de gradiente; isso não muda automaticamente sua família.",
      opcoes = list(
        impacto = opcao_escolha("Avaliar o efeito de um evento ou intervenção", "Por exemplo, mudanças após uma dragagem, comparando antes e depois e/ou áreas de referência.", "impacto"),
        gradiente = opcao_escolha("Relacionar a resposta a um gradiente", "Gradiente é uma variação ordenada, como salinidade, profundidade ou distância de uma fonte.", "gradiente"),
        grupos = opcao_escolha("Comparar grupos ou ambientes", "Por exemplo, comparar o crescimento das ostras entre estuários ou medidas entre espécies.", "obs_unidades"),
        tempo = opcao_escolha("Entender a evolução ao longo do tempo", "Por exemplo, acompanhar o crescimento das mesmas mesas comparar estações do ano com novas coletas ou seguir a captura mensal de um porto.", "obs_tempo"))),
    obs_unidades = list(etapa = "Organização da comparação", titulo = "Você vai medir novamente as mesmas unidades?",
      ajuda = "Unidade é aquilo que você acompanha ou compara: uma mesa de ostras, um indivíduo ou um ponto de coleta, conforme a pergunta.",
      nota = "Ter várias datas não basta para ser longitudinal. É preciso preservar a identidade da unidade acompanhada.",
      opcoes = list(
        mesmas = opcao_escolha("Sim, as mesmas unidades identificadas", "Volto às mesmas mesas de ostras, por exemplo, e comparo sua evolução entre ambientes.", "longitudinal"),
        novas = opcao_escolha("Não, cada unidade será medida uma vez", "Comparo os grupos em uma ocasião ou uso novas unidades a cada data, sem seguir as anteriores.", "transversal"))),
    obs_tempo = list(etapa = "Papel do tempo", titulo = "O que você pretende acompanhar?",
      ajuda = "Trajetória é a sequência de medidas da mesma unidade. Série temporal é a sequência de um indicador num mesmo ponto, como a captura mensal de um porto. Sem voltar às mesmas unidades, cada data é uma nova amostra.",
      nota = "Conte as unidades e as ocasiões. Várias unidades em poucas ocasiões: longitudinal. Um ou poucos pontos em muitas ocasiões seguidas: monitoramento. Mais datas não são mais locais.",
      opcoes = list(
        trajetorias = opcao_escolha("Várias unidades, em poucas ocasiões", "Por exemplo, 12 mesas de ostras medidas 4 vezes. Comparo a trajetória das mesmas unidades, entre elas ou entre grupos.", "longitudinal"),
        serie = opcao_escolha("Um ou poucos pontos, em muitas ocasiões seguidas", "Por exemplo, a captura de um porto, mês a mês, por cinco anos. Quero saber se a série sobe, desce ou repete um ciclo.", "monitoramento"),
        novas = opcao_escolha("Grupos em datas distintas, com novas unidades", "Comparar ocasiões sem acompanhar as mesmas unidades.", "transversal"))),
    exp_escalas = list(etapa = "Aplicação dos tratamentos", titulo = "Os tratamentos serão aplicados em uma ou duas escalas?",
      ajuda = "Pense em onde cada condição é aplicada: ao tanque inteiro ou também a subdivisões dentro dele. Fator é a característica que você varia, como ração ou manejo.",
      nota = "Medir vários peixes no tanque não cria parcelas subdivididas. São necessárias duas etapas de atribuição dos tratamentos.",
      opcoes = list(
        duas = opcao_escolha("Em duas escalas: parcelas e subparcelas", "Sorteio um manejo para parcelas inteiras e outro fator para subdivisões dentro de cada parcela.", "split_plot"),
        uma = opcao_escolha("Em uma única escala de aplicação", "Cada tanque, mesa ou outra unidade recebe seu tratamento: um nível ou uma combinação de níveis dos fatores.", "exp_blocos"))),
    exp_blocos = list(etapa = "Variação entre unidades", titulo = "Há diferenças prévias que precisam ser controladas?",
      ajuda = "Antes de aplicar os tratamentos, as unidades podem diferir por posição, lote ou tamanho inicial. Blocar é reuni-las por semelhança para comparar os tratamentos dentro desses grupos.",
      nota = "Blocos reúnem unidades semelhantes e recebem sorteio interno. Não são os próprios tratamentos. Com duas fontes de diferença, o quadrado latino compara um fator só; para cruzar dois fatores, controle a fonte mais importante com blocos.",
      opcoes = list(
        nenhum = opcao_escolha("As unidades são suficientemente semelhantes", "Posso sortear os tratamentos entre todas elas, sem formar blocos.", "exp_fatores"),
        um = opcao_escolha("Quero controlar uma fonte de diferença", "Por exemplo, agrupo tanques por lote e sorteio todos os tratamentos dentro de cada bloco.", "exp_fatores_blocos"),
        dois = opcao_escolha("Quero controlar duas fontes de diferença", "Organizo linhas e colunas; cada tratamento aparece uma vez em cada linha e em cada coluna.", "dql"))),
    exp_fatores = list(etapa = "Fatores de interesse", titulo = "Quantos fatores você pretende combinar?",
      ajuda = "Fator é uma característica que você varia; níveis são suas opções. Ração pode ter três níveis: A, B e C. Ao cruzar ração e densidade, cada combinação forma um tratamento.",
      nota = "Fatorial descreve a combinação dos fatores. A Trilha planeja e analisa até dois; com três, estude os dois mais importantes e mantenha o outro igual em todas as unidades.",
      opcoes = list(
        um = opcao_escolha("Um fator", "Por exemplo, três rações sorteadas entre tanques independentes.", "dic"),
        dois = opcao_escolha("Dois fatores cruzados", "Por exemplo, ração × densidade, com todas as combinações.", "exp_objetivo"))),
    exp_objetivo = list(etapa = "Objetivo com os dois fatores", titulo = "Você quer comparar combinações ou procurar a melhor?",
      ajuda = "Rações e linhagens são opções: só dá para comparar as que você testou. Temperatura e proteína são números: a melhor combinação pode estar entre os valores testados, e uma superfície com curva ajuda a achá-la.",
      nota = "Dois fatores numéricos também podem ser só comparados. Procurar o ótimo pede três valores de cada fator e, pelo menos, 18 unidades.",
      opcoes = list(
        comparar = opcao_escolha("Comparar combinações", "Quero saber se os fatores têm efeito, se um depende do outro e quais combinações diferem. Vale para qualquer tipo de fator.", "fatorial"),
        melhor = opcao_escolha("Procurar a melhor combinação de dois valores numéricos", "Por exemplo, que temperatura e que teor de proteína, juntos, dão o maior ganho de massa.", "superficie"))),
    exp_fatores_blocos = list(etapa = "Fatores de interesse", titulo = "Quantos fatores você pretende combinar dentro dos blocos?",
      ajuda = "Fator é uma característica que você varia, como ração ou densidade. O bloco não conta como fator: ele só reúne unidades parecidas.",
      nota = "Cada bloco recebe todos os tratamentos. Com dois fatores, o bloco precisa ter uma unidade para cada combinação.",
      opcoes = list(
        um = opcao_escolha("Um fator", "Por exemplo, três rações sorteadas dentro de cada lote de tanques.", "dbc"),
        dois = opcao_escolha("Dois fatores cruzados", "Por exemplo, 2 rações × 3 densidades: seis tanques em cada bloco, um para cada combinação.", "fatorial_dbc")))
  )
}

resultados_escolha_delineamento <- function() {
  resultado <- function(titulo, alvo, motivo, exemplo, cuidado, ramo) {
    list(titulo = titulo, alvo = alvo, motivo = motivo, exemplo = exemplo, cuidado = cuidado, ramo = ramo)
  }
  list(
    transversal = resultado("Transversal comparativo", "Transversal comparativo",
      "Sua comparação envolve grupos preexistentes, sem acompanhar a trajetória das mesmas unidades.",
      "Comparar medidas de peixes de diferentes espécies em uma campanha.",
      "Se houver várias ocasiões com novas unidades, considere tempo como fator. Separe UAs independentes de subamostras.", "observacional"),
    longitudinal = resultado("Longitudinal comparativo", "Longitudinal Comparativo",
      "Você quer comparar a evolução de unidades identificadas, revisitadas ao longo do tempo.",
      "Acompanhar as mesmas mesas de ostras em estuários diferentes.",
      "Medições da mesma UA são relacionadas. Preserve seus códigos e planeje como registrar perdas e ausências.", "observacional"),
    gradiente = resultado("Estudo de gradiente", "Estudo de gradiente",
      "O eixo da sua pergunta é uma variação ordenada, medida de forma contínua ou organizada em faixas.",
      "Estudar a abundância ao longo de distâncias de uma fonte.",
      "Distribua UAs pela amplitude do gradiente e considere outras variáveis que acompanham essa variação.", "observacional"),
    impacto = resultado("Estudos de impacto", "Estudos de impacto",
      "Sua pergunta investiga uma intervenção ou mudança ambiental observada.",
      "Avaliar mudanças associadas à dragagem, com áreas de referência e campanhas.",
      "A disponibilidade de referências e de dados anteriores orientará o subtipo. Diferenças preexistentes limitam conclusões causais.", "observacional"),
    monitoramento = resultado("Monitoramento · séries temporais", "Monitoramento (Séries Temporais)",
      "Você volta a um ou poucos pontos em muitas ocasiões seguidas, e a pergunta é sobre a evolução da série.",
      "Acompanhar todo mês, por cinco anos, a captura por viagem num porto.",
      "A unidade é o ponto: 60 meses num porto não são 60 locais. Mantenha o método, o esforço e o calendário, porque uma mudança neles parece uma tendência.", "observacional"),
    dic = resultado("DIC · inteiramente casualizado", "DIC (Inteiramente Casualizado)",
      "Você aplica um fator a unidades comparáveis, com distribuição inteiramente ao acaso.",
      "Sortear três rações entre tanques independentes sob condições semelhantes.",
      "A repetição é a unidade que recebe o tratamento independentemente. Peixes no mesmo tanque não substituem tanques.", "experimental"),
    dbc = resultado("DBC · blocos casualizados", "DBC (Blocos Casualizados)",
      "Uma fonte conhecida de variação pode ser controlada formando blocos de unidades semelhantes.",
      "Sortear todas as rações dentro de cada bloco de tanques.",
      "Cada bloco completo precisa conter todos os tratamentos. Se o bloco não tem unidades para todos, reveja o número de tratamentos ou de blocos.", "experimental"),
    dql = resultado("DQL · quadrado latino", "DQL (Quadrado Latino)",
      "Você pretende controlar duas fontes de variação pela organização em linhas e colunas.",
      "Distribuir quatro tratamentos em um quadrado de quatro linhas por quatro colunas.",
      "O número de tratamentos, linhas e colunas deve coincidir. O modelo usual pressupõe ausência das interações com os bloqueios, e compara um fator só.", "experimental"),
    fatorial = resultado("Fatorial em DIC", "Fatorial (em DIC)",
      "Você pretende cruzar dois fatores, sorteando suas combinações entre unidades comparáveis.",
      "Combinar duas rações e três densidades em todas as seis condições.",
      "Planeje repetições independentes por combinação: sem elas, a interação não pode ser testada.", "experimental"),
    superficie = resultado("Superfície de resposta · fatorial 3 × 3", "Fatorial 3 × 3 (Superfície)",
      "Você procura a melhor combinação de dois valores numéricos, com três valores de cada fator.",
      "Cruzar três temperaturas e três teores de proteína, com três tanques para cada uma das nove combinações.",
      "Escolha a faixa com o ótimo esperado no meio. Cada repetição é outra unidade sorteada, e o ótimo encontrado se confirma com um novo ensaio.", "experimental"),
    fatorial_dbc = resultado("Fatorial em DBC", "Fatorial (em DBC)",
      "Você pretende cruzar dois fatores e controlar uma fonte conhecida de variação com blocos.",
      "Combinar duas rações e três densidades dentro de cada lote de tanques, com seis condições por bloco.",
      "Cada bloco completo precisa conter todas as combinações. Os blocos fazem o papel das repetições.", "experimental"),
    split_plot = resultado("Parcelas subdivididas", "Parcelas Subdivididas (Split-Plot)",
      "Os fatores são atribuídos em duas escalas: parcelas e subparcelas.",
      "Sortear um manejo nas parcelas e um segundo fator nas subparcelas de cada parcela.",
      "Há unidades experimentais e erros distintos nas duas escalas. Subamostras medidas dentro da parcela não criam esse delineamento.", "experimental")
  )
}

estado_escolha_delineamento <- function(caminho = list()) {
  arvore <- arvore_escolha_delineamento()
  atual <- "inicio"
  passos <- list()
  for (resposta in caminho) {
    no <- arvore[[atual]]
    if (is.null(no) || !identical(resposta$no, atual) || !resposta$opcao %in% names(no$opcoes)) break
    opcao <- no$opcoes[[resposta$opcao]]
    passos[[length(passos) + 1L]] <- list(no = atual, opcao = resposta$opcao, pergunta = no$etapa, titulo = opcao$titulo)
    atual <- opcao$destino
  }
  list(atual = atual, passos = passos, pergunta = arvore[[atual]], resultado = resultados_escolha_delineamento()[[atual]])
}

# Candidatos calculados pelo mesmo grafo, sem uma segunda regra de classificação.
candidatos_escolha_delineamento <- function(no = "inicio") {
  arvore <- arvore_escolha_delineamento()
  if (is.null(arvore[[no]])) return(no)
  unique(unlist(lapply(arvore[[no]]$opcoes, function(op) candidatos_escolha_delineamento(op$destino)), use.names = FALSE))
}

# As contagens vêm dos mesmos catálogos usados pelos seletores da aba Tipo.
# NULL nos experimentais significa ausência de uma subdivisão no módulo.
catalogo_mapa_delineamentos <- function() {
  grupo <- function(rotulo, registro = NULL) {
    consultar <- if (is.null(registro)) NULL else get0(registro, mode = "function", inherits = TRUE)
    list(rotulo = rotulo, quantidade = if (is.null(registro)) NULL else if (is.null(consultar)) NA_integer_ else length(consultar()))
  }
  list(
    observacional = list(
      transversal = grupo("Transversal comparativo", "variantes_transversal"),
      longitudinal = grupo("Longitudinal comparativo", "variantes_longitudinal"),
      gradiente = grupo("Estudo de gradiente", "variantes_gradiente"),
      impacto = grupo("Estudos de impacto", "variantes_impacto"),
      monitoramento = grupo("Monitoramento", "variantes_monitoramento")),
    experimental = list(
      dic = grupo("DIC · inteiramente casualizado"), dbc = grupo("DBC · blocos casualizados"), dql = grupo("DQL · quadrado latino"),
      fatorial = grupo("Fatorial em DIC"), superficie = grupo("Superfície de resposta"), fatorial_dbc = grupo("Fatorial em DBC"), split_plot = grupo("Parcelas subdivididas")))
}

mapa_delineamentos_ui <- function(candidatos) {
  catalogo <- catalogo_mapa_delineamentos()
  ramos <- Filter(length, lapply(catalogo, function(grupos) grupos[intersect(names(grupos), candidatos)]))
  shiny::div(class = paste("escolha-mapa", if (length(ramos) == 1L) "escolha-mapa-um-ramo"),
    role = "group", `aria-label` = "Árvore dos grupos de delineamento possíveis",
    shiny::div(class = "escolha-mapa-raiz", shiny::icon("code-branch"), " Delineamentos"),
    shiny::div(class = "escolha-mapa-ramos", lapply(names(ramos), function(ramo) {
      grupos <- ramos[[ramo]]
      shiny::div(class = paste("escolha-mapa-ramo", paste0("escolha-mapa-", ramo)),
        `data-mapa-ramo` = ramo,
        shiny::div(class = "escolha-mapa-categoria",
          shiny::strong(if (ramo == "observacional") "Observacionais" else "Experimentais"),
          shiny::span(paste(length(grupos), if (length(grupos) == 1L) "grupo" else "grupos"))),
        shiny::tags$ul(class = "escolha-mapa-folhas", lapply(names(grupos), function(id) {
          grupo <- grupos[[id]]
          quantidade <- grupo$quantidade
          legenda <- if (is.null(quantidade)) "Sem subdivisão em subdelineamentos neste módulo" else
            if (is.na(quantidade)) "Contagem indisponível" else paste(quantidade, "subdelineamentos disponíveis")
          shiny::tags$li(class = "escolha-mapa-folha",
            shiny::tags$button(type = "button", class = "escolha-mapa-no", `data-mapa-grupo` = id,
              `data-escolha-abrir-grupo` = id, `aria-label` = paste("Abrir", grupo$rotulo),
              title = paste("Abrir", grupo$rotulo, "—", legenda),
              shiny::span(class = "escolha-mapa-nome", grupo$rotulo),
              shiny::span(class = "escolha-mapa-numero", `aria-label` = legenda,
                if (is.null(quantidade) || is.na(quantidade)) "—" else quantidade)))
        })))
    })),
    shiny::p(class = "escolha-mapa-legenda", "Clique em um grupo para abrir. Número = subdelineamentos; — = sem subdivisão."))
}

painel_escolha_delineamento <- function(estado, id = "escolha-pergunta1") {
  no <- estado$pergunta
  resultado <- estado$resultado
  candidatos <- candidatos_escolha_delineamento(estado$atual)
  concluido <- !is.null(resultado)
  primeira <- identical(estado$atual, "inicio")
  apoio <- shiny::div(class = "escolha-apoio",
    if (primeira) shiny::h4(class = "pergunta1-pergunta-chave", "Uma pergunta para distinguir:"),
    shiny::tags$ul(class = "escolha-lembretes",
      if (primeira) shiny::tagList(
        shiny::tags$li(shiny::strong("Você aplica as condições e sorteia quem as recebe, ou apenas observa condições que já existiam?")),
        shiny::tags$li(class = "pergunta1-distinguir", "Instalar mesas ou armadilhas não cria tratamento; colocar isca em armadilhas sorteadas, sim.")) else
        shiny::tags$li(class = "escolha-orientacao", "A indicação organiza a escolha inicial. Revise a adequação à sua pergunta e às condições de coleta.")),
    if (primeira) pergunta1_unidades_ui())
  shiny::tagList(
    shiny::div(class = "escolha-cabecalho",
      shiny::div(shiny::p(class = "escolha-sobretitulo", "PLANEJAR ANTES DE COLETAR"),
        shiny::h2("Qual delineamento combina com sua pesquisa?")),
      shiny::tags$button(type = "button", class = "escolha-reiniciar", `data-escolha-acao` = "reiniciar", shiny::icon("rotate-left"), " Recomeçar")),
    shiny::div(class = "escolha-grade",
      shiny::tags$section(class = paste("escolha-pergunta", if (concluido) "escolha-concluida", if (primeira) "escolha-pergunta-inicial"),
        shiny::p(class = "escolha-etapa", if (concluido) "SEU CAMINHO APONTA PARA" else paste0("PERGUNTA ", length(estado$passos) + 1L, " · ", no$etapa)),
        if (primeira) pergunta1_ui(id) else shiny::tagList(
        shiny::h3(class = "escolha-foco", tabindex = "-1", if (concluido) resultado$titulo else no$titulo),
        shiny::p(class = "escolha-ajuda", texto_escolha_destaque(if (concluido) resultado$motivo else no$ajuda,
          c("Tratamento", "Unidade", "Trajetória", "Série temporal", "evolução da série", "Fator", "Blocar",
            "grupos preexistentes", "unidades identificadas", "variação ordenada", "mudança ambiental observada",
            "um fator", "dois fatores", "dois valores numéricos", "duas fontes de variação", "duas escalas"))),
        if (!concluido && !is.null(no$exemplo)) shiny::div(class = "escolha-conceito",
          shiny::div(class = "escolha-conceito-titulo", shiny::icon("water"), shiny::strong(no$exemplo_titulo)),
          lapply(no$exemplo, function(paragrafo) {
            shiny::p(texto_escolha_destaque(paragrafo,
              c("tamanho inicial semelhante", "condições ambientais já existentes", "observacional")))
          })),
        if (!concluido) shiny::div(class = "escolha-opcoes", lapply(names(no$opcoes), function(id) {
          op <- no$opcoes[[id]]
          shiny::tags$button(type = "button", class = "escolha-opcao", `data-escolha-no` = estado$atual, `data-escolha-opcao` = id,
            shiny::strong(op$titulo), shiny::span(texto_escolha_destaque(op$texto,
              c("Experimental", "Observacional", "Gradiente", "mesmas mesas", "novas unidades", "dentro de cada bloco", "todas as combinações", "poucas ocasiões", "muitas ocasiões"))),
            shiny::icon("arrow-right"))
        })) else shiny::tagList(
          shiny::div(class = "escolha-exemplo", shiny::strong("Por exemplo"),
            shiny::p(texto_escolha_destaque(resultado$exemplo,
              c("mesmas mesas de ostras", "áreas de referência", "tanques independentes", "dentro de cada bloco", "seis condições", "subparcelas")))),
          shiny::div(class = "escolha-cuidado", shiny::strong("Ao planejar"),
            shiny::p(texto_escolha_destaque(resultado$cuidado,
              c("UAs independentes", "mesma UA", "A unidade é o ponto", "amplitude do gradiente", "Diferenças preexistentes", "Dependência temporal",
                "unidade que recebe o tratamento independentemente", "Cada bloco completo", "deve coincidir",
                "a interação", "interações com os bloqueios", "erros distintos", "todas as combinações")))),
          planejamento_analises_ui(estado$atual),
          shiny::tags$button(type = "button", class = "btn btn-primary escolha-abrir", `data-escolha-acao` = "abrir", "Abrir este delineamento ", shiny::icon("arrow-right"))),
        if (!concluido) shiny::div(class = "escolha-nota", shiny::icon("lightbulb"),
          shiny::span(shiny::strong("Para distinguir: "), texto_escolha_destaque(no$nota,
            c("identidade da unidade", "objetivo da pesquisa", "duas etapas de atribuição", "sorteio interno", "combinação dos fatores")))),
        shiny::div(class = "escolha-rodape",
          if (length(estado$passos)) shiny::tags$button(type = "button", class = "escolha-voltar", `data-escolha-revisar` = length(estado$passos), "← Voltar uma pergunta"),
          shiny::span(if (concluido) "Os subtipos serão escolhidos no próprio módulo." else "Na dúvida, use a explicação de cada opção.")))),
      shiny::tags$aside(class = paste("escolha-caminho", if (primeira) "escolha-caminho-inicial"), `aria-label` = "Resumo das escolhas",
        if (!primeira) shiny::tagList(
          shiny::div(class = "escolha-caminho-topo", shiny::h3("Seu caminho"), shiny::span(class = "escolha-contagem", if (concluido) "Escolha orientada" else "Passo a passo")),
          shiny::p(class = "escolha-caminho-intro", "Clique em uma resposta para revisar a decisão.")),
        if (primeira) apoio,
        shiny::tags$ol(class = "escolha-passos",
          lapply(seq_along(estado$passos), function(i) {
            passo <- estado$passos[[i]]
            shiny::tags$li(shiny::tags$button(type = "button", `data-escolha-revisar` = i,
              shiny::span(class = "escolha-numero", i), shiny::span(shiny::tags$small(passo$pergunta), shiny::strong(passo$titulo)), shiny::icon("pen")))
          })),
        shiny::div(class = paste("escolha-destinos", if (primeira) "escolha-destinos-iniciais"),
          if (!primeira) shiny::h4(if (concluido) "Próximo passo" else paste0(length(candidatos), " caminhos possíveis")),
          if (concluido) shiny::p("Abra o módulo, conheça as opções e ajuste o planejamento à sua pesquisa.") else
            mapa_delineamentos_ui(candidatos)),
        if (!primeira) apoio))
  )
}

mod_escolha_delineamento_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::tags$link(rel = "stylesheet", href = "escolha-delineamento.css"),
    shiny::tags$script(src = "escolha-delineamento.js", defer = NA),
    shiny::div(class = "escolha-guia", `data-escolha-id` = id,
      shiny::div(id = ns("painel"), class = "shiny-html-output escolha-painel", painel_escolha_delineamento(estado_escolha_delineamento(), ns("pergunta1")))))
}

mod_escolha_delineamento_server <- function(id, on_abrir = NULL) {
  shiny::moduleServer(id, function(input, output, session) {
    caminho <- shiny::reactiveVal(list())
    estado <- shiny::reactive(estado_escolha_delineamento(caminho()))
    shiny::observeEvent(input$responder, {
      resposta <- input$responder
      atual <- estado()
      # Eventos de uma pergunta já substituída não podem alterar o novo ramo.
      if (!identical(resposta$no, atual$atual) || is.null(atual$pergunta) ||
          !is.character(resposta$opcao) || length(resposta$opcao) != 1L ||
          !resposta$opcao %in% names(atual$pergunta$opcoes)) return()
      caminho(append(caminho(), list(list(no = resposta$no, opcao = resposta$opcao))))
    })
    shiny::observeEvent(input$revisar, {
      i <- suppressWarnings(as.integer(input$revisar))
      if (length(i) == 1L && !is.na(i) && i >= 1L && i <= length(caminho())) caminho(head(caminho(), i - 1L))
    })
    shiny::observeEvent(input$abrir_grupo, {
      grupo <- input$abrir_grupo
      if (!is.character(grupo) || length(grupo) != 1L || is.na(grupo) ||
          !grupo %in% candidatos_escolha_delineamento(estado()$atual)) return()
      resultado <- resultados_escolha_delineamento()[[grupo]]
      if (!is.null(resultado) && is.function(on_abrir)) on_abrir(resultado$alvo)
    })
    shiny::observeEvent(input$acao, {
      if (identical(input$acao, "reiniciar")) caminho(list())
      if (identical(input$acao, "abrir") && !is.null(estado()$resultado) && is.function(on_abrir)) on_abrir(estado()$resultado$alvo)
    })
    output$painel <- shiny::renderUI(painel_escolha_delineamento(estado(), session$ns("pergunta1")))
    estado
  })
}
