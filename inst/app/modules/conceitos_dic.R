# Material didático do DIC. Exemplos estáticos: não leem nem alteram o plano.
conceitos_dic <- function() {
  list(
    dic = list(menu = "O que é e quando usar", icone = "dice", titulo = "Uma comparação justa começa no planejamento",
      resumo = "No DIC, os tratamentos são distribuídos por sorteio entre unidades experimentais, sem formar blocos. Cada unidade recebe um tratamento, e as repetições permitem estimar a variação entre unidades que recebem o mesmo tratamento.",
      pontos = c("É uma boa opção quando as unidades e as condições do ambiente são relativamente homogêneas para a pergunta do estudo.",
        "Homogeneidade não significa que todas as unidades sejam idênticas: alguma variação continuará existindo.",
        "Nesta tela, o planejamento considera um fator. Um arranjo fatorial também pode usar casualização inteiramente ao acaso, mas tem planejamento próprio."),
      visual = "alocacao", legenda = "Exemplo didático: três rações, quatro tanques independentes por ração. As cores identificam tratamentos; não representam resultados.",
      exemplo = "Você quer comparar o ganho de massa de tilápias com as rações A, B e C. Os tanques têm condições semelhantes e recebem uma das rações por sorteio.",
      cuidado = "Se houver uma diferença importante e conhecida de luz, posição ou lote, avalie se o planejamento precisa de blocos antes de escolher o DIC.",
      trilha = "Defina o fator, os níveis e as repetições em Configurações do planejamento e croqui.",
      fonte = c("NIST · delineamento inteiramente casualizado" = "https://www.itl.nist.gov/div898/handbook/pri/section3/pri331.htm")),
    tratamentos = list(menu = "Fator, níveis e tratamentos", icone = "sliders", titulo = "O que muda entre os grupos?",
      resumo = "O fator é o que você quer estudar. Os níveis são as condições escolhidas para esse fator.",
      pontos = c("No exemplo, o fator é Tipo de ração e seus níveis são A, B e C.",
        "Com um único fator, cada nível corresponde a um tratamento. Os tanques são as unidades que recebem esses tratamentos.",
        "Um tratamento de referência ou controle deve fazer sentido para a pergunta; ele não é criado automaticamente pelo sorteio."),
      visual = "tratamentos", legenda = "Três níveis de um fator; o manejo que não está sendo testado deve seguir um protocolo comparável.",
      exemplo = "Compare uma ração de referência com duas alternativas. Defina antes o que conta como melhoria: maior ganho de massa, melhor conversão alimentar ou outra resposta relevante.",
      cuidado = "Trocar ao mesmo tempo a ração, a densidade e a rotina de manejo dificulta atribuir uma diferença observada ao fator planejado.",
      trilha = "Use nomes claros para o fator e para os níveis; eles precisam continuar reconhecíveis no croqui e na coleta.",
      fonte = c("JMP · conceitos de planejamento experimental" = "https://www.jmp.com/en/statistics-knowledge-portal/design-of-experiments/key-design-of-experiments-concepts")),
    unidade = list(menu = "Unidade experimental", icone = "water", titulo = "Quem recebe o tratamento de forma independente?",
      resumo = "A unidade experimental é a unidade à qual o tratamento é atribuído de forma independente.",
      pontos = c("Se a ração é aplicada ao tanque inteiro, o tanque é a unidade experimental. Os peixes medidos dentro dele são subamostras.",
        "O animal só é a unidade experimental quando pode receber o tratamento de forma independente, conforme a estrutura do estudo.",
        "Tanques que compartilham água, manejo ou outro componente importante podem apresentar dependência: a independência precisa ser avaliada no planejamento."),
      visual = "unidade", legenda = "Quando a ração é atribuída ao tanque: um tanque é uma UE; cinco peixes nele são cinco subamostras dessa UE.",
      exemplo = "Pesar cinco peixes em cada tanque ajuda a descrever o tanque. Isso não transforma quatro tanques de uma ração em vinte repetições independentes.",
      cuidado = "Contar subamostras como se fossem unidades experimentais independentes é pseudorrepetição e pode produzir uma precisão enganosa.",
      trilha = "Em Unidade amostral, identifique o que cada linha representa e sua relação com a unidade experimental.",
      fonte = c("ARRIVE · identificação da unidade experimental" = "https://arriveguidelines.org/arrive-guidelines/study-design/1b/explanation")),
    repeticoes = list(menu = "Repetições e tamanho amostral", icone = "layer-group", titulo = "Repetir é aplicar o tratamento a outras unidades",
      resumo = "As repetições independentes permitem estimar a variação entre unidades que recebem o mesmo tratamento.",
      pontos = c("No exemplo equilibrado, três tratamentos com quatro repetições exigem doze unidades experimentais.",
        "Esse total descreve o plano digitado; não demonstra que quatro repetições sejam suficientes para a sua pergunta.",
        "Justifique o n pela diferença biologicamente relevante, pela variação esperada, pelo método de análise e pela precisão ou poder desejados."),
      visual = "repeticoes", legenda = "Contagens do exemplo: doze tanques independentes; cinco peixes por tanque totalizam sessenta peixes medidos.",
      exemplo = "Para comparar rações aplicadas a tanques, o n por tratamento é o número de tanques. A quantidade de peixes por tanque responde a outra decisão: como medir cada unidade.",
      cuidado = "O croqui acomoda o número de repetições informado. A Trilha não transforma esse preenchimento em uma justificativa de tamanho amostral.",
      trilha = "Para justificar o n, consulte Quanto amostrar com premissas compatíveis com a unidade experimental.",
      fonte = c("NC3Rs EDA · grupos e tamanho amostral" = "https://eda.nc3rs.org.uk/experimental-design-group")),
    sorteio = list(menu = "Casualização e semente", icone = "shuffle", titulo = "Sorteie a distribuição; guarde como ela foi obtida",
      resumo = "A casualização reduz vieses na atribuição dos tratamentos às unidades elegíveis.",
      pontos = c("Com as quantidades de cada tratamento definidas, o sorteio determina quais unidades recebem A, B ou C.",
        "A semente permite reproduzir a mesma distribuição quando os parâmetros e o procedimento permanecem iguais.",
        "Selecionar unidades da população e distribuir tratamentos são etapas diferentes. O sorteio de tratamentos não torna a amostra automaticamente representativa."),
      visual = "sorteio", legenda = "A sequência ilustrada representa o procedimento de planejamento, sem executar um novo sorteio.",
      exemplo = "Identifique os doze tanques, confira sua elegibilidade e guarde a distribuição obtida com a semente escolhida, junto do protocolo.",
      cuidado = "Não procure repetidamente uma semente até conseguir uma distribuição visualmente conveniente. Se houver uma restrição necessária, ela precisa fazer parte do planejamento.",
      trilha = "Registre a semente e gere o croqui depois de conferir níveis, repetições e dimensões da grade.",
      fonte = c("Penn State · casualização e replicação" = "https://online.stat.psu.edu/stat502/Lesson07")),
    ambiente = list(menu = "Ambiente e padronização", icone = "sun", titulo = "Controle o que não é o fator de interesse",
      resumo = "Condições comparáveis ajudam a separar o efeito dos tratamentos de outras fontes de variação.",
      pontos = c("Para comparar rações, considere faixa de massa inicial, origem dos animais, densidade, qualidade da água e rotina de alimentação.",
        "Padronize procedimentos de medição e, quando viável, faça a avaliação sem que a pessoa saiba qual tratamento está sendo medido.",
        "Uma diferença ambiental forte e previsível pode justificar outro delineamento. O sorteio livre não substitui essa avaliação."),
      visual = "ambiente", legenda = "Exemplo com ração como fator: critérios comparáveis, procedimento de medição padronizado e condições ambientais acompanhadas.",
      exemplo = "Uma fileira de tanques recebe sombra e outra recebe sol intenso. Antes da coleta, avalie a relevância dessa diferença e se o uso de blocos seria mais adequado.",
      cuidado = "Ambiente relativamente homogêneo, no planejamento, e homogeneidade de variâncias, na análise, são ideias distintas.",
      trilha = "Documente as condições de cultivo e o protocolo. O croqui é parte do planejamento; não substitui esses registros.",
      fonte = c("NC3Rs · elementos de um experimento bem planejado" = "https://nc3rs.org.uk/3rs-resources/key-elements-well-designed-experiment")),
    croqui = list(menu = "Como interpretar o croqui", icone = "table-cells", titulo = "Posição na grade não é um bloco",
      resumo = "O croqui mostra onde ficam as unidades e quais tratamentos foram atribuídos a elas.",
      pontos = c("No DIC desta tela, linha e coluna descrevem a posição na grade. Não são blocos estatísticos.",
        "A capacidade da grade precisa comportar o total de unidades. Células extras não criam repetições adicionais.",
        "Uma disposição organizada em linhas não muda, sozinha, o delineamento. O que importa é como os tratamentos foram atribuídos."),
      visual = "croqui", legenda = "Grade didática de três linhas e quatro colunas: A, B e C aparecem quatro vezes cada, distribuídos entre as posições.",
      exemplo = "Você pode representar doze unidades numa grade 3 × 4 ou 4 × 3. Ao mudar a grade, confira se a representação ainda corresponde à disposição real do estudo.",
      cuidado = "O desenho não comprova independência, homogeneidade ambiental ou tamanho amostral adequado: essas decisões dependem do estudo.",
      trilha = "Mantenha os códigos das unidades no campo e na planilha. Não troque a identidade de uma unidade ao reorganizar a apresentação.",
      fonte = character()),
    coleta = list(menu = "Respostas e planilha de coleta", icone = "ruler", titulo = "Defina o que medir e como registrar",
      resumo = "A resposta é o que será medido para avaliar a pergunta do experimento.",
      pontos = c("Declare nome por extenso, nome reduzido, tipo de dado e unidade. Quando necessário, acrescente faixa esperada e descrição.",
        "Tratamento e identificador da UE descrevem a estrutura do estudo; a variável de resposta registra o que foi medido.",
        "Defina antes da coleta o momento de medição, a forma de cálculo e a resposta principal. Um nome de coluna não substitui um protocolo."),
      visual = "coleta", legenda = "Modelo de preenchimento, sem resultados fictícios: a coluna de resposta será completada somente na coleta.",
      exemplo = "Ganho de massa pode ser registrado em gramas por tanque, conforme a forma de resumo definida no protocolo. Sobrevivência exige registrar também como o total inicial e o total sobrevivente foram obtidos.",
      cuidado = "Não misture unidades de medida na mesma coluna. Um valor ausente não deve ser substituído por zero para facilitar o preenchimento.",
      trilha = "Declare as variáveis na aba 2. Consulte a planilha em Ficha de campo e o dicionário e guia de análise em Metodologia antes de baixar os arquivos.",
      fonte = c("ARRIVE · definição das medidas de resultado" = "https://arriveguidelines.org/arrive-guidelines/outcome-measures")),
    subamostras = list(menu = "Subamostras e medições no tempo", icone = "fish", titulo = "Mais medidas não significam mais unidades independentes",
      resumo = "Vários peixes no tanque e várias visitas ao mesmo tanque acrescentam medidas, mas não novas UEs.",
      pontos = c("Ao resumir subamostras por UE, defina previamente a medida que representará cada unidade, como uma média por tanque.",
        "Ao manter os valores individuais, preserve o identificador da UE e o da subamostra; a análise deve respeitar essa estrutura.",
        "Medir o mesmo tanque em vários dias introduz dependência temporal. Não trate cada tanque × dia como se fosse um novo tanque independente."),
      visual = "tempo", legenda = "A mesma UE acompanhada em três ocasiões: três registros, uma única unidade experimental.",
      exemplo = "Quatro tanques por ração, medidos aos 0, 15 e 30 dias, continuam sendo quatro UEs por ração. A pergunta sobre a evolução no tempo exige uma análise compatível com a repetição.",
      cuidado = "A ANOVA simples de um fator não resolve automaticamente uma estrutura hierárquica ou longitudinal.",
      trilha = "Informe a relação com a UE e as medições repetidas na aba de variáveis; conserve os identificadores na coleta.",
      fonte = c("ARRIVE · unidade experimental e subamostragem" = "https://arriveguidelines.org/arrive-guidelines/study-design/1b/explanation")),
    modelo = list(menu = "Modelo, ANOVA e pressupostos", icone = "square-root-variable", titulo = "A análise precisa corresponder ao que foi planejado",
      resumo = "Para uma resposta contínua, um fator e observações independentes por UE, a ANOVA de um fator pode ser um ponto de partida.",
      pontos = c("O modelo separa a resposta em uma média geral, um efeito de tratamento e uma variação não explicada.",
        "Na ANOVA clássica, pressupõem-se erros independentes, com variância constante e distribuição aproximadamente normal. Examine os resíduos; a independência também depende de como o estudo foi conduzido.",
        "Não se exige normalidade de todos os dados agrupados numa única distribuição. Contagens, proporções, subamostras e medições repetidas podem exigir outros modelos."),
      visual = "modelo", legenda = "Leitura do modelo clássico de um fator. A fórmula explica a estrutura; não executa uma análise.",
      exemplo = "Com ganho de massa resumido por tanque, compare as rações respeitando os tanques independentes. Interprete a magnitude das diferenças e a incerteza, além do teste global.",
      cuidado = "Um teste global não informa, sozinho, quais tratamentos diferem. Planeje as comparações e confira os pressupostos antes de interpretar os resultados.",
      trilha = "Depois da coleta e do preparo, escolha a análise adequada à resposta e à unidade experimental. Gerar o croqui não ajusta esse modelo.",
      fonte = c("NIST · modelo de ANOVA de um fator" = "https://www.itl.nist.gov/div898/handbook/ppc/section2/ppc231.htm",
        "NIST · verificação dos pressupostos" = "https://itl.nist.gov/div898/handbook/pri/section2/pri245.htm")),
    cuidados = list(menu = "Perdas e coleta responsável", icone = "clipboard-check", titulo = "Deixe as decisões importantes registradas antes da coleta",
      resumo = "Um DIC bem documentado combina clareza da pergunta, uso responsável de recursos e rastreabilidade.",
      pontos = c("Defina critérios de inclusão e exclusão antes de observar os resultados. Registre perdas, motivos e o n efetivamente analisado por tratamento.",
        "Preserve os códigos das UEs, a semente, o croqui utilizado e a versão do protocolo. Não apague a história de uma unidade perdida.",
        "Em estudos com animais, considere substituição quando possível, redução com validade científica e refinamento dos procedimentos."),
      visual = "cuidados", legenda = "Três registros que acompanham o experimento: distribuição dos tratamentos, protocolo e ocorrências da coleta.",
      exemplo = "Se um tanque deixar de produzir uma medida, registre o código, a ocasião e o motivo conhecido. A perda não deve desaparecer da documentação do estudo.",
      cuidado = "Reduzir o número de animais não significa escolher um n insuficiente. Planeje também o bem-estar e a viabilidade do estudo.",
      trilha = "Antes de iniciar, revise pergunta, tratamentos, UEs, repetições, protocolo, resposta principal e os arquivos da Ficha de campo.",
      fonte = c("NC3Rs EDA · inclusão, exclusão e perdas" = "https://eda.nc3rs.org.uk/experimental-design-inclusion-exclusion",
        "NC3Rs · os 3Rs" = "https://nc3rs.org.uk/who-we-are/3rs"))
  )
}

dic_tanque_conceito_ui <- function(codigo, tratamento = "A", peixes = FALSE) {
  cor <- c(A = "#2e7d8f", B = "#b77928", C = "#8663a6")[[tratamento]]
  shiny::tags$svg(class = "dic-conceito-tanque", viewBox = "0 0 112 80", role = "img",
    `aria-label` = paste("Tanque", codigo, "tratamento", tratamento, if (peixes) "com cinco peixes ilustrados"),
    shiny::tags$path(d = "M12 21 V56 C12 73 100 73 100 56 V21", fill = "#edf7fa", stroke = cor, `stroke-width` = 2),
    shiny::tags$ellipse(cx = 56, cy = 21, rx = 44, ry = 13, fill = "#d9eef2", stroke = cor, `stroke-width` = 2),
    if (peixes) lapply(seq_len(5), function(i) shiny::tags$path(d = sprintf("M%d 41 l7 -4 v8 z m7 0 a7 4 0 1 0 14 0 a7 4 0 1 0 -14 0", 15 + ((i - 1) %% 3) * 26),
      transform = if (i > 3) "translate(13 13)" else NULL, fill = cor)),
    shiny::tags$text(x = 56, y = if (peixes) 68 else 51, `text-anchor` = "middle", fill = "#0f3b5f", `font-size` = 12, `font-weight` = 700, codigo),
    shiny::tags$text(x = 56, y = 25, `text-anchor` = "middle", fill = cor, `font-size` = 12, `font-weight` = 700, tratamento)
  )
}

dic_conceito_visual_ui <- function(tipo) {
  passos <- function(itens) shiny::div(class = "dic-conceito-fluxo", lapply(seq_along(itens), function(i)
    shiny::div(shiny::span(class = "dic-passo-numero", i), shiny::strong(itens[[i]]))))
  if (tipo == "alocacao") return(shiny::div(class = "dic-conceito-tanques",
    lapply(seq_along(trat <- c("B", "A", "C", "A", "C", "B", "C", "B", "A", "B", "A", "C")),
      function(i) dic_tanque_conceito_ui(sprintf("UE %02d", i), trat[[i]]))))
  if (tipo == "tratamentos") return(shiny::div(class = "dic-conceito-tratamentos", lapply(c("A", "B", "C"), function(x)
    shiny::div(`data-tratamento` = x, shiny::span("Fator: tipo de ração"), shiny::strong(paste("Ração", x)), shiny::tags$small("Um nível · um tratamento")))))
  if (tipo == "unidade") return(shiny::div(class = "dic-conceito-unidade", dic_tanque_conceito_ui("UE 01", "A", TRUE),
    shiny::div(shiny::strong("1 tanque = 1 UE"), shiny::p("5 peixes = 5 subamostras"), shiny::tags$small("Neste exemplo, a ração é atribuída ao tanque inteiro."))))
  if (tipo == "repeticoes") return(shiny::div(class = "dic-conceito-contagens",
    shiny::div(shiny::strong("3 × 4 = 12"), shiny::span("tratamentos × repetições = UEs")),
    shiny::div(shiny::strong("12 × 5 = 60"), shiny::span("tanques × peixes por tanque = peixes medidos"))))
  if (tipo == "sorteio") return(passos(c("Identificar as UEs", "Definir os tratamentos", "Sortear e registrar")))
  if (tipo == "ambiente") return(passos(c("Condições comparáveis", "Manejo padronizado", "Medição consistente")))
  if (tipo == "croqui") return(shiny::div(class = "dic-conceito-grade", role = "img", `aria-label` = "Grade didática 3 por 4 com quatro unidades de cada tratamento",
    lapply(seq_along(trat <- c("B", "A", "C", "A", "C", "B", "C", "B", "A", "B", "A", "C")), function(i)
      shiny::div(`data-tratamento` = trat[[i]], shiny::tags$small(sprintf("UE %02d", i)), shiny::strong(trat[[i]])))))
  if (tipo == "coleta") return(shiny::div(class = "dic-conceito-tabela-scroll", shiny::tags$table(class = "dic-conceito-tabela",
    shiny::tags$thead(shiny::tags$tr(lapply(c("UE", "Tratamento", "ganho_massa (g)"), shiny::tags$th))),
    shiny::tags$tbody(lapply(seq_len(3), function(i) shiny::tags$tr(shiny::tags$td(sprintf("UE %02d", i)),
      shiny::tags$td(c("B", "A", "C")[[i]]), shiny::tags$td(shiny::em("a medir"))))))))
  if (tipo == "tempo") return(shiny::div(class = "dic-conceito-tempo", shiny::strong("UE 01"),
    passos(c("Dia 0", "Dia 15", "Dia 30")), shiny::span("O identificador da UE permanece o mesmo.")))
  if (tipo == "modelo") return(shiny::div(class = "dic-conceito-modelo",
    shiny::div(class = "dic-conceito-equacao", role = "math", `aria-label` = "y i j igual a mi mais tau i mais epsilon i j",
      shiny::tags$var("y"), shiny::tags$sub("ij"), " = μ + τ", shiny::tags$sub("i"), " + ε", shiny::tags$sub("ij")),
    shiny::p(class = "dic-conceito-equacao-chave", "yᵢⱼ é a resposta da unidade j que recebe o tratamento i."),
    shiny::div(class = "dic-conceito-termos", shiny::span(shiny::strong("μ"), "Média geral"),
      shiny::span(shiny::strong("τᵢ"), "Efeito do tratamento"), shiny::span(shiny::strong("εᵢⱼ"), "Variação não explicada"))))
  passos(c("Croqui e semente", "Protocolo de medição", "Registro de perdas"))
}

painel_conceito_dic_ui <- function(tema, id, numero, rotulo = "DIC") {
  shiny::tags$article(class = "dic-conceito", `data-dic-conceito` = id,
    shiny::tags$header(class = "dic-conceito-cabecalho",
      shiny::div(class = "dic-conceito-selo", shiny::icon(tema$icone)),
      shiny::div(shiny::div(class = "dic-conceito-sobretitulo", sprintf("%s · CONCEITO %02d", rotulo, numero)), shiny::h3(tema$titulo))),
    shiny::p(class = "dic-conceito-resumo", tema$resumo),
    shiny::tags$ul(class = "dic-conceito-pontos", lapply(tema$pontos, shiny::tags$li)),
    shiny::tags$figure(class = "dic-conceito-figura", if (!is.null(tema$figura)) tema$figura else dic_conceito_visual_ui(tema$visual), shiny::tags$figcaption(tema$legenda)),
    shiny::div(class = "dic-conceito-aplicacao",
      shiny::h4(shiny::icon("fish"), " Exemplo em pesca e aquicultura"), shiny::p(tema$exemplo)),
    shiny::div(class = "dic-conceito-cuidado", shiny::h4(shiny::icon("lightbulb"), " Ponto de atenção"), shiny::p(tema$cuidado)),
    shiny::div(class = "dic-conceito-trilha", shiny::strong("No seu planejamento: "), tema$trilha),
    if (length(tema$fonte)) shiny::tags$footer(class = "dic-conceito-fontes", shiny::span("Para aprofundar: "),
      lapply(seq_along(tema$fonte), function(i) shiny::tags$a(href = unname(tema$fonte[[i]]), target = "_blank", rel = "noopener noreferrer", names(tema$fonte)[[i]])))
  )
}

conceitos_dic_ui <- function() {
  temas <- conceitos_dic()
  paineis <- lapply(seq_along(temas), function(i) bslib::nav_panel(
    shiny::tagList(shiny::span(class = "dic-conceito-numero", sprintf("%02d", i)), shiny::span(temas[[i]]$menu)),
    value = names(temas)[[i]], painel_conceito_dic_ui(temas[[i]], names(temas)[[i]], i)))
  shiny::tagList(
    shiny::tags$link(rel = "stylesheet", href = "conceitos-dic.css?v=6-fontes-colunas"),
    shiny::div(class = "planejamento-apoio dic-apoio",
      do.call(bslib::navset_pill_list, c(paineis, list(widths = c(3, 9), well = FALSE))))
  )
}
