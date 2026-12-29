# Porta de entrada do menu Planejando sua pesquisa.
# Textos curtos, exemplos do domínio e esquemas antes de qualquer calculadora.

conceitos_coleta <- function() {
  list(
    # Ordem pedagógica: a pergunta, o tipo de estudo, a unidade, o desenho (tratamentos, padronização, blocos),
    # depois n e amostragem, e por fim a responsabilidade da coleta. Segue a ordem dos grupos do menu.
    pergunta = list(
      titulo = "Comece pela pergunta", chamada = "O que você precisa descobrir?",
      texto = "A pergunta define o que será medido e com que precisão você precisa responder. Comparar médias de rações pede um planejamento diferente de estimar a proporção de peixes maturos.",
      exemplo = "Você quer saber se duas rações mudam o ganho médio de massa da tilápia? Isso é comparação entre grupos. Quer estimar a proporção de peixes maturos num desembarque? Isso é estimação.",
      cuidado = "Escreva o efeito ou a margem de erro que teria importância prática antes de abrir uma calculadora de n.",
      esquema = c("Pergunta biológica", "Resposta a medir", "Cálculo de n"),
      proximo = "Para comparar médias, abra “Quanto amostrar”, grupo “Para comparar”, aba “Comparação de médias”. Para estimar uma média ou uma proporção, o mesmo item de menu, grupo “Para estimar”."
    ),
    tipo_estudo = list(
      titulo = "Escolha o tipo de estudo", chamada = "Você vai observar ou manipular?",
      texto = "Antes de tudo, decida se vai apenas observar a natureza como ela é, ou impor tratamentos e ver o que muda. Essa escolha define o delineamento e a análise que virão depois.",
      exemplo = "Comparar a composição química das bexigas de cinco espécies é um estudo observacional, porque você seleciona as espécies, não as cria. Testar três rações em tanques é experimental, porque você atribui a ração a cada tanque.",
      cuidado = "Decida observar ou manipular antes de coletar, porque isso muda o delineamento e o teste.",
      esquema = c("Pergunta", "Observar ou manipular", "Delineamento"),
      proximo = "Os dois caminhos estão em Delineamentos observacionais e Delineamentos experimentais."
    ),
    unidade = list(
      titulo = "Identifique a unidade experimental ou amostral", chamada = "É o peixe, o tanque ou o pool?",
      texto = "A unidade experimental é a menor unidade que recebe um tratamento de forma independente; em estudos observacionais, o equivalente é a unidade amostral, a menor unidade selecionada de forma independente. A unidade observacional é aquilo que você mede. Elas podem ser diferentes. Tratar subamostras como repetições independentes é a pseudorrepetição, um erro comum que infla o n.",
      exemplo = "Se a ração vai para o tanque inteiro, cinco peixes pesados dentro dele são subamostras de um tanque. Para comparar rações, o n de repetições independentes é o número de tanques, não o de peixes. Registre o identificador de cada tanque e peixe.",
      cuidado = "Se tecidos de vários animais forem reunidos antes da medição, cada pool gera uma observação composta: os peixes que o formam não viram repetições independentes. Registre quem entrou em cada pool e distinga animais coletados de observações analisadas.",
      esquema = c("Tratamento no tanque", "Peixes medidos", "n = tanques independentes"),
      proximo = "Depois de identificar a unidade independente, escolha o planejamento observacional ou experimental. O cálculo de n fica ao final deste menu."
    ),
    delineamento = list(
      titulo = "Organize os tratamentos antes de medir", chamada = "O desenho do experimento muda a análise.",
      texto = "O delineamento define como os tratamentos são distribuídos e quais diferenças devem ser controladas. O croqui torna essa decisão visível antes da coleta.",
      exemplo = "Num DIC, as unidades recebem tratamentos por sorteio. Num DBC, blocos ajudam a lidar com uma diferença conhecida entre locais ou lotes. Parcelas subdivididas exigem atenção a duas escalas de unidade experimental.",
      cuidado = "Cada delineamento tem a sua análise: DIC, DBC, quadrado latino, fatorial e parcelas subdivididas têm telas próprias em Testes paramétricos. O quadro “Depois da coleta”, em cada delineamento, diz qual é a sua. Analisar um desenho com o modelo de outro muda o erro do teste e pode mudar a conclusão.",
      esquema = c("Unidade + fatores", "Sorteio e croqui", "Análise compatível"),
      proximo = "Abra o delineamento do seu caso (DIC, DBC, DQL, Fatorial ou Parcelas subdivididas), no grupo “Delineamentos experimentais”, para criar o croqui e, na aba “Variáveis do experimento”, estruturar a coleta."
    ),
    padronizar = list(
      titulo = "Padronize antes de comparar", chamada = "O que mais poderia explicar a diferença?",
      texto = "Para uma comparação justa entre grupos, controle o que não interessa. Padronizar tamanho, idade ou classe comercial reduz explicações alternativas, mas não garante que a diferença restante tenha uma única causa.",
      exemplo = "Ao comparar bexigas entre espécies, use adultos numa faixa estreita de comprimento e peso, por exemplo mais ou menos dez por cento no comprimento. Assim o que difere é a espécie, não o tamanho do peixe.",
      cuidado = "Em organismos instalados, padronize origem, tamanho, densidade, alimentação e manejo. Transporte, confinamento e cultivo também influenciam a resposta; crescimento e sobrevivência não identificam sozinhos qual variável atuou.",
      esquema = c("Fator de interesse", "Critérios fixos", "Comparação justa"),
      proximo = "Registre esses critérios no delineamento; eles viajam para a ficha e para a metodologia."
    ),
    blocos = list(
      titulo = "Agrupe unidades parecidas em blocos", chamada = "O ambiente não é uniforme?",
      texto = "Quando as unidades diferem por algo que você não quer medir, o sorteio livre pode concentrar essa diferença num só tratamento. Formar blocos homogêneos e sortear os tratamentos dentro de cada bloco tira essa variação do caminho da comparação.",
      exemplo = "Oito tanques em duas fileiras com sombra diferente? Cada fileira vira um bloco e as rações são sorteadas dentro dela. Alevinos de dois lotes com peso inicial distinto? Cada lote vira um bloco, e os tratamentos são comparados em condições parecidas.",
      cuidado = "O bloco reúne unidades experimentais semelhantes: pode representar uma fileira de tanques ou um lote de origem, conforme o experimento. Antes da coleta, liste o que pode variar entre unidades (posição, luz, manejo, peso inicial) e escolha um fator para blocar.",
      esquema = c("O que varia", "Blocos homogêneos", "Sorteio dentro do bloco"),
      proximo = "Para montar o croqui em blocos, abra “DBC (blocos casualizados)”, no grupo “Delineamentos experimentais” deste mesmo menu. Na aba “Configurações do planejamento e croqui”, informe os níveis do fator e o número de blocos: cada linha do croqui é um bloco, e tratamento e bloco seguem identificáveis na planilha."
    ),
    tamanho = list(
      titulo = "Escolha n com uma premissa visível", chamada = "Quantas unidades independentes bastam?",
      texto = "O n depende da pergunta, da diferença que vale detectar, da variação esperada e da precisão desejada. Um número isolado, sem essas premissas, não justifica uma coleta.",
      exemplo = "Para comparar o crescimento com duas rações, você informa uma diferença mínima relevante, o desvio-padrão esperado e o poder desejado. O resultado é n por grupo — na unidade experimental escolhida.",
      cuidado = "Busque o desvio-padrão em estudo piloto ou literatura comparável. Explique de onde veio a escolha na ficha do delineamento.",
      esquema = c("Efeito + variação", "Poder e confiança", "n por grupo"),
      proximo = "As calculadoras do “Quanto amostrar” já estão disponíveis: estimar média e proporção no grupo “Para estimar”; comparar médias, proporções e relação entre variáveis no grupo “Para comparar”."
    ),
    amostragem = list(
      titulo = "Decida como as unidades entram", chamada = "Quem terá chance de ser escolhido?",
      texto = "Amostragem responde como selecionar unidades da população. Um cálculo de n pode estar correto e ainda assim produzir uma amostra enviesada se o sorteio não corresponder à pergunta.",
      exemplo = "Se desembarques vêm de portos de tamanhos diferentes, a estratificação ajuda a representar cada porto. Se todos os peixes elegíveis estão numa lista confiável, o sorteio simples pode bastar.",
      cuidado = "Defina a população elegível, a lista de unidades e o motivo de incluir cada estrato antes de sortear.",
      esquema = c("População definida", "AAS ou estratos", "Unidades selecionadas"),
      proximo = "Em “Como amostrar”, escolha entre aleatória simples, estratificada, sistemática e por conglomerados, e faça o sorteio depois de escolher n."
    ),
    responsabilidade = list(
      titulo = "Planeje uma coleta responsável", chamada = "O menor n que responde à pergunta.",
      texto = "Nos estudos com animais, os 3Rs lembram de substituir quando possível, reduzir sem perder validade e refinar procedimentos para diminuir sofrimento.",
      exemplo = "Se a unidade é o tanque, medir mais peixes no mesmo tanque pode melhorar a descrição daquele tanque, mas não substitui tanques independentes. Uma coleta bem planejada evita tanto desperdício quanto conclusões frágeis.",
      cuidado = "Revise perdas previstas, viabilidade, origem das premissas e a unidade que realmente entrará na análise.",
      esquema = c("Pergunta útil", "n válido", "Coleta responsável"),
      proximo = "Antes de coletar, confira se a planilha guarda tratamento, unidade experimental e identificação de cada observação."
    )
  )
}

painel_conceito_coleta <- function(tema) {
  passos <- lapply(seq_along(tema$esquema), function(i) {
    if (i == 1L) return(shiny::span(tema$esquema[[i]]))
    shiny::tagList(shiny::icon("arrow-right"), shiny::span(tema$esquema[[i]]))
  })
  shiny::div(class = "coleta-conteudo",
    shiny::div(class = "coleta-tema", "Conceito de planejamento"),
    shiny::h2(tema$titulo),
    shiny::p(class = "coleta-chamada", tema$chamada),
    shiny::p(tema$texto),
    shiny::div(class = "coleta-esquema", passos),
    # Na coluna de 60%, exemplo e cuidado lado a lado só em telas bem largas.
    bslib::layout_columns(col_widths = bslib::breakpoints(sm = c(12, 12), xxl = c(6, 6)),
      bslib::card(bslib::card_header("Exemplo em pesca e aquicultura"), bslib::card_body(tema$exemplo)),
      bslib::card(bslib::card_header("Antes de seguir"), bslib::card_body(tema$cuidado))
    ),
    shiny::div(class = "coleta-proximo", shiny::tags$b("Na Trilha: "), tema$proximo)
  )
}


# Conteúdo preservado e consultado no próprio delineamento.
conceitos_planejamento_apoio_ui <- function(contexto = "observacional") {
  temas <- conceitos_coleta()
  ids <- if (contexto == "experimental") names(temas) else setdiff(names(temas), c("delineamento", "blocos"))
  shiny::tagList(
    shiny::tags$link(rel = "stylesheet", href = "escolha-delineamento.css"),
    shiny::div(class = "planejamento-apoio",
      do.call(bslib::navset_pill_list, c(
        lapply(ids, function(id) bslib::nav_panel(temas[[id]]$titulo, painel_conceito_coleta(temas[[id]]))),
        list(widths = c(4, 8), well = FALSE)))))
}
