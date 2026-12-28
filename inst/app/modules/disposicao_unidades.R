# Disposição física: recebe o sorteio pronto e nunca modifica a casualização.

# Reúne os nomes e os textos aprovados para os seis cartões.
disposicoes_catalogo <- function() {
  # Usa chaves estáveis, independentes dos rótulos apresentados.
  data.frame(id = c("grade", "serpentina", "estante", "linear", "agrupamentos", "radial"),
    nome = c("Grade", "Serpentina", "Estante", "Linear", "Agrupamentos", "Radial"),
    icone = c("table-cells", "route", "layer-group", "ellipsis", "circle-nodes", "bullseye"),
    texto = c(
      "As unidades formam um retângulo regular. É o arranjo clássico das parcelas no campo, de baias alinhadas e de viveiros lado a lado.",
      "O arranjo é uma grade, mas a numeração vai e volta em zigue-zague. Assim, quem coleta os dados percorre as unidades sem voltar ao começo de cada linha, e a ficha de campo segue a ordem do caminho.",
      "Aquários, gaiolas ou incubadoras ficam em prateleiras. A altura muda a luz, a temperatura e até a vibração que cada unidade recebe, um gradiente que muitas vezes passa despercebido.",
      "As unidades ficam numa única fila, como tanques-rede ao longo de um rio, estações num transecto ou linhas de plantio. O ambiente pode mudar ao longo dessa direção, como a correnteza ou a distância da costa.",
      "As unidades ficam em conjuntos separados, sem alinhamento entre si: galpões diferentes, viveiros de propriedades distintas, piquetes ou pontos de coleta afastados.",
      "As unidades ficam em anéis em volta de uma fonte, como a saída de um efluente, um aerador ou o centro de um pivô. O efeito da fonte diminui à medida que os anéis se afastam."))
}

# Exige números inteiros positivos antes de calcular coordenadas.
disposicao_inteiro <- function(valor, nome) {
  # Interrompe parâmetros inválidos com mensagem legível.
  if (length(valor) != 1L || !is.numeric(valor) || !is.finite(valor) || valor < 1 || valor != trunc(valor)) stop(nome, " deve ser um inteiro positivo.")
  # Entrega um escalar inteiro validado.
  as.integer(valor)
}

# Prepara índices internos sem alterar as colunas originais do sorteio.
disposicao_preparar <- function(unidades, meta, parametros) {
  # Confere a tabela mínima do contrato compartilhado.
  if (!is.data.frame(unidades) || !nrow(unidades) || !all(is.element(c("ordem_no_grupo", "tratamento", "cor"), names(unidades)))) stop("Informe uma tabela não vazia com ordem_no_grupo, tratamento e cor.")
  # Reserva nomes internos para evitar substituir dados do chamador.
  if (any(startsWith(names(unidades), ".disp_"))) stop("O prefixo .disp_ é reservado ao módulo de disposição.")
  # Mantém uma cópia com identidade de linha independente do número de coleta.
  d <- unidades
  # Guarda a linha de entrada para devolver os dados na mesma ordem.
  d$.disp_id <- seq_len(nrow(d))
  # Recusa valores ausentes nas chaves de desenho.
  if (anyNA(d[, c("ordem_no_grupo", "tratamento", "cor")]) || any(!nzchar(as.character(d$tratamento)))) stop("Ordem, tratamento e cor devem estar preenchidos.")
  # Confere se a ordem recebida é numérica e finita.
  if (!is.numeric(d$ordem_no_grupo) || any(!is.finite(d$ordem_no_grupo))) stop("ordem_no_grupo deve ser numérica e finita.")
  # Exige grupos completos quando os metadados declaram essa estrutura.
  if (isTRUE(meta$tem_grupos) && (!is.element("grupo", names(d)) || anyNA(d$grupo) || any(!nzchar(as.character(d$grupo))))) stop("O delineamento exige a coluna grupo preenchida.")
  # Identifica os grupos pela ordem em que aparecem no sorteio.
  d$.disp_grupo <- if (isTRUE(meta$tem_grupos)) match(d$grupo, unique(d$grupo)) else 1L
  # Não aceita duas unidades na mesma posição do sorteio.
  if (anyDuplicated(d[, c(".disp_grupo", "ordem_no_grupo")])) stop("A ordem deve ser única dentro de cada grupo.")
  # Ordena apenas a cópia usada para calcular posições.
  d <- d[order(d$.disp_grupo, d$ordem_no_grupo), , drop = FALSE]
  # Distribui estruturas físicas sem criar blocos estatísticos.
  if (!isTRUE(meta$tem_grupos)) {
    # Limita estruturas ao número de unidades, evitando estruturas vazias.
    k <- min(nrow(d), disposicao_inteiro(parametros$n_estruturas, "Número de estruturas"))
    # Deixa os últimos conjuntos com uma unidade a menos quando necessário.
    d$.disp_grupo <- rep(seq_len(k), times = nrow(d) %/% k + as.integer(seq_len(k) <= nrow(d) %% k))
  }
  # Numera as posições internas preservando a ordem recebida.
  d$.disp_j <- ave(d$.disp_id, d$.disp_grupo, FUN = seq_along)
  # Entrega os dados preparados, ainda sem coordenadas.
  d
}

# Define rótulos físicos sem substituir os identificadores estatísticos.
disposicao_nomes <- function(d, meta, parametros, prefixo) {
  # Enumera as estruturas físicas em ordem de coleta.
  g <- unique(d$.disp_grupo)
  # Recupera nomes opcionais separados por vírgula.
  nomes <- trimws(strsplit(parametros$nomes_grupos, ",", fixed = TRUE)[[1]])
  # Usa o rótulo estatístico quando há grupos e o físico nos demais casos.
  padrao <- if (isTRUE(meta$tem_grupos)) paste(meta$rotulo_grupo, unique(d$grupo)) else paste(prefixo, g)
  # Aplica somente os nomes explicitamente preenchidos.
  for (i in seq_along(g)) if (length(nomes) >= i && nzchar(nomes[i])) padrao[i] <- nomes[i]
  # Associa cada nome ao índice da estrutura.
  stats::setNames(padrao, g)
}

# Calcula a grade preservando a posição física dos tratamentos.
posicoes_grade <- function(d, meta, p) {
  # Usa uma linha por grupo; sem grupos, respeita as dimensões informadas.
  nr <- if (isTRUE(meta$tem_grupos)) max(d$.disp_grupo) else disposicao_inteiro(p$linhas, "Linhas")
  # Mantém as unidades de cada grupo lado a lado.
  nc <- if (isTRUE(meta$tem_grupos)) max(d$.disp_j) else disposicao_inteiro(p$colunas, "Colunas")
  # Recusa grades que esconderiam unidades experimentais.
  if (nr * nc < nrow(d)) stop("A grade é insuficiente para todas as unidades.")
  # Calcula a linha física sem depender do número de coleta.
  d$.disp_linha <- if (isTRUE(meta$tem_grupos)) d$.disp_grupo else (seq_len(nrow(d)) - 1L) %/% nc + 1L
  # Calcula a coluna física sem movimentar tratamentos na serpentina.
  d$.disp_coluna <- if (isTRUE(meta$tem_grupos)) d$.disp_j else (seq_len(nrow(d)) - 1L) %% nc + 1L
  # Separa os símbolos por duas unidades do desenho.
  d$x <- 2 * d$.disp_coluna
  # Apresenta a primeira linha no topo.
  passo_y <- dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 6, !is.null(meta$tipo) ~ 4.8, TRUE ~ 3.2)
  # Mantém espaço entre os identificadores de coleta e os rótulos de parcela.
  d$y <- -passo_y * d$.disp_linha
  # Numera a coleta da esquerda para a direita.
  d$ue <- seq_len(nrow(d))
  # Descreve a posição física para a ficha.
  d$posicao <- sprintf("Lin %d, Col %d", d$.disp_linha, d$.disp_coluna)
  # Devolve a geometria e seus limites de grade.
  list(dados = d, linhas = nr, colunas = nc, passo_y = passo_y)
}

# Numera o caminho em zigue-zague sem mover os tratamentos da grade.
posicoes_serpentina <- function(d, meta, p) {
  # Reutiliza exatamente as coordenadas da grade.
  z <- posicoes_grade(d, meta, p)
  # Recupera as unidades posicionadas.
  d <- z$dados
  # Define a primeira linha visitada pelo canto escolhido.
  visita <- if (identical(p$canto, "inferior")) z$linhas - d$.disp_linha else d$.disp_linha - 1L
  # Inverte o sentido a cada linha percorrida.
  ordem <- order(visita, ifelse(visita %% 2L == 0L, d$x, -d$x))
  # Renumera apenas a ordem de coleta, preservando a linha original.
  d$ue[ordem] <- seq_len(nrow(d))
  # Entrega as unidades com a numeração de percurso.
  z$dados <- d
  # Registra o caminho como tabela auxiliar independente.
  z$caminho <- d[ordem, c("x", "y", "ue")]
  # Devolve a grade e o caminho para o desenho.
  z
}

# Apoia os aquários sobre prateleiras com orientação configurável.
posicoes_estante <- function(d, meta, p) {
  # Distribui as unidades lado a lado em cada prateleira.
  d$x <- 2 * d$.disp_j
  # Coloca a prateleira 1 no topo ou na base.
  passo <- dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 6, !is.null(meta$tipo) ~ 4.8, TRUE ~ 2.8)
  # Reserva altura para rótulos de 12 px e o número de coleta.
  d$y <- if (identical(p$prateleira_1, "base")) passo * d$.disp_grupo else -passo * d$.disp_grupo
  # Numera por prateleira, da esquerda para a direita.
  d$ue <- seq_len(nrow(d))
  # Identifica o aquário na ficha de coleta.
  d$posicao <- sprintf("Prateleira %d, aquário %d", d$.disp_grupo, d$.disp_j)
  # Entrega as coordenadas calculadas.
  list(dados = d)
}

# Quebra fileiras extensas respeitando grupos e parcelas como unidades indivisíveis.
posicoes_linear <- function(d, meta, p) {
  # Define trechos indivisíveis para a quebra de linha.
  atomos <- if (isTRUE(meta$tem_grupos) || max(d$.disp_grupo) > 1L) as.character(d$.disp_grupo) else if (is.element("parcela", names(d))) as.character(d$parcela) else as.character(seq_len(nrow(d)))
  # Inicia a primeira fileira na margem esquerda.
  linha <- 1L; ocupadas <- 0L; x <- 0
  # Reserva os vetores de coordenadas.
  d$x <- d$y <- numeric(nrow(d))
  # Percorre os trechos sem separar suas unidades.
  for (a in unique(atomos)) {
    # Recupera as unidades do trecho atual.
    ids <- which(atomos == a)
    # Abre outra fileira quando o trecho não cabe no limite de 24 UEs.
    if (ocupadas > 0L && ocupadas + length(ids) > 24L) { linha <- linha + 1L; ocupadas <- 0L; x <- 0 }
    # Deixa um intervalo maior entre grupos consecutivos.
    if (ocupadas > 0L && (isTRUE(meta$tem_grupos) || max(d$.disp_grupo) > 1L)) x <- x + 1.4
    # Posiciona as unidades na ordem original do trecho.
    d$x[ids] <- x + 2 * seq_along(ids)
    # Reserva espaço vertical para identificação e gradiente.
    d$y[ids] <- -dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 8.2, !is.null(meta$tipo) ~ 7.5, TRUE ~ 4) * linha
    # Atualiza o fim da fileira corrente.
    x <- max(d$x[ids]); ocupadas <- ocupadas + length(ids)
  }
  # Numera sem inverter a ordem por causa do sentido ambiental.
  d$ue <- seq_len(nrow(d))
  # Distingue trechos estatísticos de uma fila sem grupos.
  d$posicao <- if (isTRUE(meta$tem_grupos) || max(d$.disp_grupo) > 1L) sprintf("Trecho %d, posição %d", d$.disp_grupo, d$.disp_j) else paste("Posição", seq_len(nrow(d)))
  # Entrega as coordenadas e deixa as setas a cargo da camada auxiliar.
  list(dados = d)
}

# Mantém as subparcelas lado a lado, com uma fileira por parcela em cada agrupamento.
posicoes_agrupamentos_parcelas <- function(d, meta, p) {
  # Dimensiona as áreas pela maior parcela e pelo maior número de parcelas por bloco.
  chaves <- interaction(d$.disp_grupo, d$parcela, drop = TRUE)
  # Calcula as dimensões comuns sem separar subparcelas.
  largura <- 2 * max(table(chaves)) + 3
  # Conta parcelas distintas em cada grupo estatístico.
  n_parcelas <- vapply(split(d$parcela, d$.disp_grupo), function(x) length(unique(x)), integer(1))
  # Reserva margem vertical para contornos e rótulos.
  altura <- 4.8 * max(n_parcelas) + 3
  # Organiza centros em uma grade frouxa reprodutível.
  g <- unique(d$.disp_grupo); nc <- ceiling(sqrt(length(g)))
  # Usa deslocamentos pequenos que não afetam o RNG do sorteio.
  cx <- ((g - 1) %% nc) * (largura + 2) + 0.2 * sin(p$semente + g)
  # Mantém áreas distintas sem sobreposição.
  cy <- -((g - 1) %/% nc) * (altura + 2) + 0.2 * cos(p$semente + g)
  # Posiciona cada parcela inteira numa fileira local.
  for (i in seq_along(g)) {
    # Percorre as parcelas na ordem em que foram sorteadas.
    parcelas <- unique(d$parcela[d$.disp_grupo == g[i]])
    # Mantém os compartimentos consecutivos na mesma fileira.
    for (j in seq_along(parcelas)) {
      # Recupera as subparcelas da parcela corrente.
      ids <- which(d$.disp_grupo == g[i] & d$parcela == parcelas[j])
      # Centraliza as subparcelas horizontalmente na área.
      d$x[ids] <- cx[i] + 2 * (seq_along(ids) - (length(ids) + 1) / 2)
      # Separa as parcelas por uma distância maior que os símbolos.
      d$y[ids] <- cy[i] - 4.8 * (j - 1)
    }
  }
  # Numera pela ordem original das parcelas e subparcelas.
  d$ue <- seq_len(nrow(d))
  # Registra os nomes dos agrupamentos físicos na ficha.
  d$posicao <- unname(disposicao_nomes(d, meta, p, "Agrupamento")[as.character(d$.disp_grupo)])
  # Devolve a geometria sem impor um círculo às subparcelas.
  list(dados = d)
}

# Distribui conjuntos em círculos com deslocamento reprodutível e sem tocar no RNG.
posicoes_agrupamentos <- function(d, meta, p) {
  # Mantém subparcelas lado a lado em conjuntos separados por parcela principal.
  if (isTRUE(meta$parcelas_lado_a_lado) && is.element("parcela", names(d))) return(posicoes_agrupamentos_parcelas(d, meta, p))
  # Dimensiona cada área pelo maior conjunto para impedir sobreposição.
  raio <- max(1.6, max(table(d$.disp_grupo)) * 0.38)
  # Usa uma grade frouxa de centros com margens para os rótulos.
  passo <- 2 * raio + if (!is.null(meta$tipo)) 5.6 else 4
  # Calcula quantas áreas cabem em cada fileira da grade de centros.
  nc <- ceiling(sqrt(max(d$.disp_grupo)))
  # Deriva deslocamentos pequenos diretamente da semente, sem sortear tratamentos.
  g <- seq_len(max(d$.disp_grupo))
  # Usa funções determinísticas que não leem nem alteram .Random.seed.
  cx <- ((g - 1L) %% nc) * passo + 0.35 * sin(p$semente + g * 12.9898)
  # Mantém o deslocamento vertical menor que a folga entre áreas.
  cy <- -((g - 1L) %/% nc) * passo + 0.35 * cos(p$semente + g * 78.233)
  # Começa no topo e segue em sentido horário.
  angulo <- pi / 2 - 2 * pi * (d$.disp_j - 1) / as.numeric(table(d$.disp_grupo)[as.character(d$.disp_grupo)])
  # Coloca cada unidade na circunferência de sua área.
  d$x <- cx[d$.disp_grupo] + raio * cos(angulo)
  # Calcula a altura correspondente ao mesmo ângulo.
  d$y <- cy[d$.disp_grupo] + raio * sin(angulo)
  # Numera conjunto por conjunto em sentido horário.
  d$ue <- seq_len(nrow(d))
  # Registra os nomes físicos sem sobrescrever a coluna grupo.
  d$posicao <- unname(disposicao_nomes(d, meta, p, "Agrupamento")[as.character(d$.disp_grupo)])
  # Entrega os centros e ângulos para contornos de parcelas em setores.
  list(dados = d, centros = data.frame(g = g, x = cx, y = cy, raio = raio), angulo = angulo)
}

# Distribui as unidades em anéis concêntricos separados pela margem dos símbolos.
posicoes_radial <- function(d, meta, p) {
  # Dimensiona o primeiro anel pela distância mínima entre unidades vizinhas.
  base <- max(2.3, max(table(d$.disp_grupo)) * 0.38)
  # Mantém folga entre os símbolos de anéis sucessivos.
  raio <- base + 2.5 * (d$.disp_grupo - 1L)
  # Alterna a abertura dos anéis em 35 graus, sem alterar a ordem dos dados.
  angulo <- pi / 2 - (d$.disp_grupo - 1L) * 35 * pi / 180 - 2 * pi * (d$.disp_j - 1L) / as.numeric(table(d$.disp_grupo)[as.character(d$.disp_grupo)])
  # Calcula as abscissas em torno da fonte.
  d$x <- raio * cos(angulo)
  # Calcula as ordenadas na mesma proporção.
  d$y <- raio * sin(angulo)
  # Numera do anel interno para o externo em sentido horário.
  d$ue <- seq_len(nrow(d))
  # Registra o anel físico na ficha.
  d$posicao <- paste("Anel", d$.disp_grupo)
  # Prepara a tabela auxiliar dos anéis.
  centros <- data.frame(g = unique(d$.disp_grupo), x = 0, y = 0, raio = unique(raio))
  # Entrega os centros e ângulos para desenhar setores de parcelas.
  list(dados = d, centros = centros, angulo = angulo)
}

# Desenha contornos arredondados em coordenadas do gráfico, sem nova biblioteca.
disposicao_retangulo <- function(xmin, xmax, ymin, ymax, raio = 0.3) {
  # Limita a curva ao tamanho disponível em cada contorno.
  r <- min(raio, (xmax - xmin) / 2, (ymax - ymin) / 2)
  # Define os quatro centros dos cantos arredondados.
  cx <- c(xmax - r, xmin + r, xmin + r, xmax - r)
  # Define as alturas dos centros dos cantos.
  cy <- c(ymax - r, ymax - r, ymin + r, ymin + r)
  # Gera os quatro arcos em sequência contínua.
  do.call(rbind, lapply(seq_len(4), function(i) {
    # Divide cada canto em oito pequenos segmentos.
    a <- seq((i - 1) * pi / 2, i * pi / 2, length.out = 8)
    # Devolve os pontos do canto atual.
    data.frame(x = cx[i] + r * cos(a), y = cy[i] + r * sin(a))
  }))
}

# Organiza todos os elementos de fundo como tabelas auxiliares.
disposicao_fundos <- function(z, meta, p, tipo) {
  # Recupera a geometria das unidades já calculada.
  d <- z$dados
  # Reserva espaço para os números e para os dois níveis das parcelas.
  margem_inferior <- dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 2.8, !is.null(meta$tipo) ~ 2.2, TRUE ~ 1)
  # Mantém o rótulo da parcela dentro do contorno do bloco.
  margem_superior <- dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 2.2, !is.null(meta$tipo) ~ 1.4, TRUE ~ 1)
  # Separa os nomes dos blocos dos nomes das parcelas principais.
  altura_rotulo <- dplyr::case_when(isTRUE(meta$parcelas_lado_a_lado) ~ 2.8, !is.null(meta$tipo) && identical(tipo, "agrupamentos") ~ 2.6, !is.null(meta$tipo) ~ 2, TRUE ~ 1.25)
  # Preserva as margens do contrato genérico quando não há parcelas subdivididas identificadas.
  margem_parcela_x <- dplyr::case_when(identical(tipo, "estante") ~ 0.98, isTRUE(meta$parcelas_lado_a_lado) ~ 0.95, TRUE ~ 0.68)
  # Mantém os números dentro das parcelas da aplicação integrada.
  margem_parcela_inferior <- if (isTRUE(meta$parcelas_lado_a_lado)) 2.5 else 0.75
  # Reserva o topo da parcela sem invadir o cabeçalho do bloco.
  margem_parcela_superior <- if (isTRUE(meta$parcelas_lado_a_lado)) 0.9 else 0.75
  # Prepara os três tipos de elementos de fundo.
  contornos <- list(); rotulos <- list(); segmentos <- list()
  # Escolhe os nomes das estruturas físicas.
  prefixo <- switch(tipo, estante = "Prateleira", radial = "Anel", linear = "Trecho", "Agrupamento")
  # Associa rótulos às estruturas sem modificar grupos estatísticos.
  nomes <- disposicao_nomes(d, meta, p, prefixo)
  # Percorre cada estrutura para gerar seus elementos visuais.
  for (g in unique(d$.disp_grupo)) {
    # Seleciona as unidades da estrutura atual.
    q <- d[d$.disp_grupo == g, , drop = FALSE]
    # Usa círculo com brecha no anel para reservar o espaço do rótulo.
    if (identical(tipo, "radial")) {
      # Consulta o raio do anel corrente.
      c <- z$centros[z$centros$g == g, ]
      # Reserva a brecha entre a primeira e a segunda unidade.
      abertura <- pi / 2 - (g - 1) * 35 * pi / 180 - pi / nrow(q)
      # Desenha o anel sem passar pelo seu rótulo.
      a <- seq(abertura + 0.12, abertura + 2 * pi - 0.12, length.out = 180)
      # Guarda a linha circular na tabela de contornos.
      contornos[[length(contornos) + 1L]] <- data.frame(x = c$raio * cos(a), y = c$raio * sin(a), id = paste0("g", g), tipo = if (isTRUE(meta$tem_grupos)) "grupo" else "fisico")
      # Posiciona o rótulo no centro da brecha reservada.
      rotulos[[length(rotulos) + 1L]] <- data.frame(x = c$raio * cos(abertura), y = c$raio * sin(abertura), texto = nomes[as.character(g)])
    } else if (isTRUE(meta$tem_grupos) || identical(tipo, "agrupamentos")) {
      # Reserva espaço para a UE, seu número e os contornos internos de parcela.
      borda <- disposicao_retangulo(min(q$x) - if (!is.null(meta$tipo)) 1.25 else 0.9, max(q$x) + if (!is.null(meta$tipo)) 1.25 else 0.9, min(q$y) - margem_inferior, max(q$y) + margem_superior, if (identical(tipo, "agrupamentos")) 0.8 else 0.3)
      # Reserva o círculo físico inteiro para acomodar também os setores de parcela.
      if (identical(tipo, "agrupamentos") && !isTRUE(meta$parcelas_lado_a_lado)) {
        # Recupera o centro e a extensão radial do agrupamento.
        centro <- z$centros[z$centros$g == g, ]
        # Mantém os contornos das parcelas dentro do contorno externo.
        borda <- disposicao_retangulo(centro$x - centro$raio - if (!is.null(meta$tipo)) 2.2 else 1, centro$x + centro$raio + if (!is.null(meta$tipo)) 2.2 else 1, centro$y - centro$raio - if (!is.null(meta$tipo)) 2.2 else 1, centro$y + centro$raio + if (!is.null(meta$tipo)) 2.2 else 1, 0.8)
      }
      # Diferencia contorno estatístico e área física apenas visual.
      contornos[[length(contornos) + 1L]] <- transform(borda, id = paste0("g", g), tipo = if (isTRUE(meta$tem_grupos)) "grupo" else "fisico")
      # Coloca a identificação acima, longe dos símbolos.
      if (!identical(meta$tipo, "DQL")) rotulos[[length(rotulos) + 1L]] <- data.frame(x = mean(range(q$x)), y = max(q$y) + altura_rotulo, texto = nomes[as.character(g)])
    }
    # Identifica trechos físicos sem inventar contornos de blocos no DIC.
    if (identical(tipo, "linear") && !isTRUE(meta$tem_grupos) && max(d$.disp_grupo) > 1L) rotulos[[length(rotulos) + 1L]] <- data.frame(x = mean(range(q$x)), y = max(q$y) + altura_rotulo, texto = paste("Trecho", g))
    # Acrescenta as prateleiras e seus rótulos físicos.
    if (identical(tipo, "estante")) {
      # Apoia os aquários sobre uma linha horizontal grossa.
      segmentos[[length(segmentos) + 1L]] <- data.frame(x = 0.7, y = q$y[1] - if (isTRUE(meta$parcelas_lado_a_lado)) 0.8 else 0.6, xend = max(d$x) + 1.3, yend = q$y[1] - 0.45, tipo = "prateleira")
      # Mostra o número físico da prateleira à esquerda.
      rotulos[[length(rotulos) + 1L]] <- data.frame(x = -0.7, y = q$y[1], texto = paste("Prateleira", g))
    }
  }
  # Mantém parcelas principais identificáveis em todas as disposições.
  if (is.element("parcela", names(d))) for (chave in unique(paste(d$.disp_grupo, d$parcela, sep = "::"))) {
    # Recupera as subparcelas pertencentes à mesma parcela principal.
    ids <- which(paste(d$.disp_grupo, d$parcela, sep = "::") == chave)
    # Usa setores para não envolver unidades de outros anéis ou agrupamentos.
    if (is.element(tipo, c("radial", "agrupamentos")) && !isTRUE(meta$parcelas_lado_a_lado)) {
      # Recupera o centro da estrutura atual.
      c <- z$centros[z$centros$g == d$.disp_grupo[ids[1]], ]
      # Localiza os limites angulares das subparcelas contíguas.
      margem_angular <- asin(min(0.95, 0.85 / c$raio))
      # Afasta as bordas radiais dos símbolos e de seus números.
      a <- seq(min(z$angulo[ids]) - margem_angular, max(z$angulo[ids]) + margem_angular, length.out = 50)
      # Expande o setor para acomodar símbolos e números.
      borda <- data.frame(x = c$x + c((c$raio + 0.85) * cos(a), (c$raio - 0.85) * cos(rev(a))), y = c$y + c((c$raio + 0.85) * sin(a), (c$raio - 0.85) * sin(rev(a))))
    } else {
      # Contorna a parcela com margem menor que a do grupo.
      borda <- disposicao_retangulo(min(d$x[ids]) - margem_parcela_x, max(d$x[ids]) + margem_parcela_x, min(d$y[ids]) - margem_parcela_inferior, max(d$y[ids]) + margem_parcela_superior)
    }
    # Identifica o nível aplicado à parcela principal junto de seu contorno.
    if (isTRUE(meta$parcelas_lado_a_lado) && is.element("fator_a", names(d))) rotulos[[length(rotulos) + 1L]] <- data.frame(x = mean(range(d$x[ids])), y = max(d$y[ids]) + 1.5, texto = paste("Parcela", d$fator_a[ids[1]]))
    # Fecha o caminho de cada contorno de parcela.
    borda <- rbind(borda, borda[1, ])
    # Registra o contorno contínuo da parcela principal.
    contornos[[length(contornos) + 1L]] <- transform(borda, id = chave, tipo = "parcela")
  }
  # Fecha os contornos retangulares, mantendo a brecha dos anéis.
  contornos <- lapply(contornos, function(b) if (!identical(tipo, "radial") || b$tipo[1] == "parcela") rbind(b, b[1, ]) else b)
  # Acrescenta montantes da estante à mesma tabela das prateleiras.
  if (identical(tipo, "estante")) segmentos[[length(segmentos) + 1L]] <- data.frame(x = c(0.7, max(d$x) + 1.3), y = min(d$y) - 0.8, xend = c(0.7, max(d$x) + 1.3), yend = max(d$y) + 0.9, tipo = "montante")
  # Reserva uma tabela para as setas ambientais e de continuação.
  setas <- data.frame(x = numeric(), y = numeric(), xend = numeric(), yend = numeric())
  # Gera as setas da fila antes de entrar na função de desenho.
  if (identical(tipo, "linear")) for (y in unique(d$y)) {
    # Calcula a extensão da fileira corrente.
    faixa <- range(d$x[d$y == y]) + c(-0.5, 0.5)
    # Inverte apenas a direção do gradiente ambiental.
    if (identical(p$sentido, "esquerda")) faixa <- rev(faixa)
    # Registra a seta abaixo das unidades.
    setas <- rbind(setas, data.frame(x = faixa[1], y = y - if (!is.null(meta$tipo)) 3 else 1.5, xend = faixa[2], yend = y - if (!is.null(meta$tipo)) 3 else 1.5))
    # Registra a descrição do gradiente abaixo da seta.
    rotulos[[length(rotulos) + 1L]] <- data.frame(x = mean(faixa), y = y - if (!is.null(meta$tipo)) 4 else 1.95, texto = paste("Gradiente:", p$gradiente))
    # Indica a continuação quando existe outra fileira.
    if (y != min(d$y)) setas <- rbind(setas, data.frame(x = max(faixa) + 0.2, y = y, xend = max(faixa) + 1, yend = y))
  }
  # Registra a marca de início como elemento auxiliar da serpentina.
  if (identical(tipo, "serpentina")) rotulos[[length(rotulos) + 1L]] <- data.frame(x = z$caminho$x[1] - 0.9, y = z$caminho$y[1], texto = "início")
  # Registra o nome da fonte sem misturá-lo às unidades experimentais.
  if (identical(tipo, "radial")) rotulos[[length(rotulos) + 1L]] <- data.frame(x = 0, y = -0.85, texto = p$fonte)
  # Retorna tabelas vazias com colunas estáveis quando não há elementos.
  list(setas = setas, fonte = if (identical(tipo, "radial")) data.frame(xmin = -0.3, xmax = 0.3, ymin = -0.3, ymax = 0.3) else data.frame(xmin = numeric(), xmax = numeric(), ymin = numeric(), ymax = numeric()), contornos = if (length(contornos)) do.call(rbind, contornos) else data.frame(x = numeric(), y = numeric(), id = character(), tipo = character()), rotulos = if (length(rotulos)) do.call(rbind, rotulos) else data.frame(x = numeric(), y = numeric(), texto = character()), segmentos = if (length(segmentos)) do.call(rbind, segmentos) else data.frame(x = numeric(), y = numeric(), xend = numeric(), yend = numeric(), tipo = character()))
}

# Escolhe uma das seis geometrias, preservando as colunas e a ordem da tabela recebida.
dispor_unidades <- function(unidades, disposicao = "grade", metadados = list(), parametros = list()) {
  # Completa somente os metadados genéricos da camada física.
  meta <- utils::modifyList(list(nome = "Experimento", tem_grupos = FALSE, rotulo_grupo = "Grupo", texto = ""), metadados)
  # Completa os parâmetros físicos sem inferir regras de delineamento.
  p <- utils::modifyList(list(linhas = ceiling(nrow(unidades) / 3), colunas = 3L, n_estruturas = 3L, canto = "superior", prateleira_1 = "topo", gradiente = "Correnteza", sentido = "direita", nomes_grupos = "", fonte = "Fonte", semente = if (is.null(meta$semente)) 42 else meta$semente), parametros)
  # Exige uma semente finita apenas para os deslocamentos físicos.
  if (length(p$semente) != 1L || !is.numeric(p$semente) || !is.finite(p$semente)) stop("Semente inválida.")
  # Valida as escolhas físicas antes de calcular as coordenadas.
  if (!is.element(p$canto, c("superior", "inferior")) || !is.element(p$prateleira_1, c("topo", "base")) || !is.element(p$sentido, c("direita", "esquerda"))) stop("Opção física inválida.")
  # Recusa uma disposição explicitamente bloqueada pelos metadados recebidos.
  if (!is.null(meta$estados[[disposicao]]) && identical(meta$estados[[disposicao]]$estado, "indisponivel")) stop(meta$estados[[disposicao]]$mensagem)
  # Confere a chave da disposição antes de despachar a função.
  if (!is.element(disposicao, disposicoes_catalogo()$id)) stop("Disposição desconhecida.")
  # Prepara índices sem alterar o sorteio original.
  d <- disposicao_preparar(unidades, meta, p)
  # Despacha a função específica, que não executa sorteios.
  calcular <- switch(disposicao, grade = posicoes_grade, serpentina = posicoes_serpentina, estante = posicoes_estante, linear = posicoes_linear, agrupamentos = posicoes_agrupamentos, radial = posicoes_radial)
  # Calcula a geometria preservando o vínculo com a linha de entrada.
  z <- calcular(d, meta, p)
  # Gera as tabelas auxiliares do desenho.
  z$auxiliares <- disposicao_fundos(z, meta, p, disposicao)
  # Informa uma distribuição física desigual sem inventar blocos.
  z$aviso <- if (!isTRUE(meta$tem_grupos) && is.element(disposicao, c("estante", "linear", "agrupamentos", "radial")) && length(unique(table(d$.disp_grupo))) > 1L) "Distribuição física desigual: os últimos conjuntos têm uma UE a menos. O sorteio não considera essas estruturas." else ""
  # Reordena a geometria pela identidade de entrada.
  z$dados <- z$dados[order(z$dados$.disp_id), , drop = FALSE]
  # Retira somente as colunas internas do módulo.
  z$dados <- z$dados[, !startsWith(names(z$dados), ".disp_"), drop = FALSE]
  # Mantém os metadados e parâmetros necessários à reprodução.
  z$metadados <- meta; z$parametros <- p; z$disposicao <- disposicao
  # Retorna dados e elementos de fundo, sem qualquer objeto de sorteio.
  z
}

# Gera polígonos das UEs em coordenadas do desenho para preservar proporções.
disposicao_simbolos <- function(d, estante = FALSE, compartimentos = FALSE, raio = 0.52, escala = 1) {
  # Desenha cada símbolo sem depender do tamanho físico de geom_point().
  do.call(rbind, lapply(seq_len(nrow(d)), function(i) {
    # Usa um aquário arredondado ou um círculo para a UE corrente.
    forma <- if (estante) disposicao_retangulo(d$x[i] - if (compartimentos) 0.97 else 0.65, d$x[i] + if (compartimentos) 0.97 else 0.65, d$y[i] - if (compartimentos) 0.8 else 0.6, d$y[i] + if (compartimentos) 0.8 else 0.6, if (compartimentos) 0 else 0.13) else data.frame(x = d$x[i] + raio * cos(seq(0, 2 * pi, length.out = 60)), y = d$y[i] + raio * sin(seq(0, 2 * pi, length.out = 60)))
    # Amplia o símbolo por igual nos dois eixos, mantendo a forma do aquário.
    forma$x <- d$x[i] + (forma$x - d$x[i]) * escala
    forma$y <- d$y[i] + (forma$y - d$y[i]) * escala
    # Associa o símbolo à UE e à chave de cor recebida.
    transform(forma, ue = d$ue[i], cor = as.character(d$cor[i]))
  }))
}

# Ajusta a apresentação da grade e da estante à área disponível, preservando a ficha.
disposicao_grade_ampla <- function(resultado, largura, altura) {
  meta <- resultado$metadados
  estante <- identical(resultado$disposicao, "estante")
  quadrado <- identical(meta$tipo, "DQL")
  if (!is.element(resultado$disposicao, c("grade", "serpentina", "estante")) || is.null(meta$tipo) || is.null(altura) || !is.finite(altura) || altura <= 0) return(resultado)
  d <- resultado$dados
  # Reconstitui índices apenas na cópia visual; a tabela pública não carrega campos internos.
  d$.disp_grupo <- if (isTRUE(meta$tem_grupos)) match(d$grupo, unique(d$grupo)) else 1L
  if (estante) {
    # Cada altura original identifica uma prateleira, inclusive nos planos sem blocos.
    alturas <- sort(unique(d$y), decreasing = !identical(resultado$parametros$prateleira_1, "base"))
    d$.disp_grupo <- match(d$y, alturas)
    d$.disp_linha <- d$.disp_grupo
    resultado$passo_y <- if (isTRUE(meta$parcelas_lado_a_lado)) 6 else 3.8
    sentido <- if (identical(resultado$parametros$prateleira_1, "base")) 1 else -1
    d$y <- sentido * resultado$passo_y * d$.disp_linha
  } else {
    d$.disp_linha <- as.integer(round(-d$y / resultado$passo_y))
    # O quadrado conserva o espaçamento vertical; parcelas mantêm seus dois níveis.
    if (!quadrado && !isTRUE(meta$parcelas_lado_a_lado)) {
      resultado$passo_y <- min(resultado$passo_y, 3.8)
      d$y <- -resultado$passo_y * d$.disp_linha
    }
  }
  # Distribui os centros sem esticar os símbolos. No DQL, a matriz fica quadrada.
  altura_desenho <- diff(range(d$y)) + if (isTRUE(meta$parcelas_lado_a_lado)) 8.6 else 6.2
  proporcao <- max(200, largura - 100) / max(180, altura - 115)
  reserva_lateral <- if (isTRUE(meta$tem_grupos)) 6.8 else 4
  intervalo <- diff(range(d$x))
  escala_x <- if (quadrado) resultado$passo_y / 2 else if (intervalo > 0) max(1, min(10, (proporcao * altura_desenho - reserva_lateral) / intervalo)) else 1
  d$x <- 2 + (d$x - 2) * escala_x
  resultado$dados <- d
  resultado$passo_x <- 2 * escala_x
  if (identical(resultado$disposicao, "serpentina")) resultado$caminho <- d[order(d$ue), c("x", "y", "ue")]
  # Recalcula contornos na cópia visual, preservando a identidade das parcelas.
  resultado$auxiliares <- disposicao_fundos(resultado, meta, resultado$parametros, resultado$disposicao)
  a <- resultado$auxiliares
  resultado$rotulos_laterais <- data.frame(x = numeric(), y = numeric(), texto = character())
  if (isTRUE(meta$tem_grupos) && !quadrado) {
    nomes <- disposicao_nomes(d, meta, resultado$parametros, "Bloco")
    a$rotulos <- a$rotulos[!is.element(a$rotulos$texto, unname(nomes)), , drop = FALSE]
    grupos <- unique(d$.disp_grupo)
    resultado$rotulos_laterais <- data.frame(x = max(d$x) + if (estante && isTRUE(meta$parcelas_lado_a_lado)) 4 else 3.1,
      y = vapply(grupos, function(g) mean(range(d$y[d$.disp_grupo == g])) - 0.2, numeric(1)), texto = unname(nomes[as.character(grupos)]))
  }
  if (estante) {
    prateleiras <- grepl("^Prateleira [0-9]+$", a$rotulos$texto)
    a$rotulos$x[prateleiras] <- min(d$x) - 3.5
  }
  if (identical(resultado$disposicao, "serpentina")) {
    inicio <- a$rotulos$texto == "início"
    a$rotulos$x[inicio] <- resultado$caminho$x[1]
    a$rotulos$y[inicio] <- resultado$caminho$y[1] + 1.7
  }
  resultado$auxiliares <- a
  resultado$grade_ampla <- TRUE
  resultado
}

# Desenha a geometria compartilhada usando o mesmo ggplot2 dos croquis atuais.
plotar_disposicao <- function(resultado, cores = NULL, largura = 900, altura = NULL, observacoes = NULL) {
  # Distribui os centros pela área medida, conservando os símbolos e a coleta.
  resultado <- disposicao_grade_ampla(resultado, largura, altura)
  # Recupera a tabela enriquecida e as tabelas auxiliares.
  d <- resultado$dados; a <- resultado$auxiliares; p <- resultado$parametros
  # Identifica a disposição escolhida pelo seu nome visível.
  tipo <- resultado$disposicao
  raio_unidade <- if (isTRUE(resultado$grade_ampla)) min(1.05, resultado$passo_x / 2 - 0.1) else if (!is.null(resultado$metadados$tipo)) 0.9 else 0.52
  if (identical(tipo, "serpentina")) {
    # Reserva folga entre o retorno lateral e os nomes dos blocos.
    if (!is.null(resultado$rotulos_laterais)) resultado$rotulos_laterais$x <- resultado$rotulos_laterais$x + 0.9
    inicio <- a$rotulos$texto == "início"
    if (any(inicio) && nrow(resultado$caminho)) {
      a$rotulos$x[inicio] <- resultado$caminho$x[1]
      a$rotulos$y[inicio] <- resultado$caminho$y[1] + 1.7
    }
  }
  # Reutiliza a paleta recebida pelo delineamento, inclusive chaves de fatores.
  if (is.null(cores)) cores <- resultado$metadados$cores
  # Usa a paleta já adotada na aplicação quando o chamador não a fornece.
  if (is.null(cores)) cores <- stats::setNames(rep(c("#FF6B6B", "#4D96FF", "#6BCB77", "#FFE66D", "#B983FF", "#FF9F29", "#35858B", "#FF8AAE", "#95CD41", "#8758FF", "#54BAB9", "#FF9F43"), length.out = length(unique(d$cor))), unique(d$cor))
  # Recusa cores ausentes em vez de esconder tratamentos na legenda.
  if (!all(is.element(as.character(d$cor), names(cores)))) stop("A paleta não contém todas as chaves de cor.")
  # Dimensiona os textos conforme a extensão física e a largura de apresentação.
  unidade_mm <- largura / 3.78 / (diff(range(c(d$x, a$contornos$x))) + 5)
  # Um ponto tipográfico equivale a 1/.pt mm nas camadas de texto do ggplot.
  mais_um_ponto <- 1 / ggplot2::.pt
  fonte_numero_base <- if (isTRUE(resultado$grade_ampla)) 3.9 else 3.6
  fonte_numero <- fonte_numero_base + mais_um_ponto
  # Mantém os rótulos completos com o incremento solicitado.
  fonte <- rep(if (isTRUE(resultado$grade_ampla) && !is.element("fator_a", names(d))) 3.6 else 3.2, nrow(d)) + mais_um_ponto
  subobservacoes <- !is.null(observacoes) && isTRUE(observacoes$k > 1)
  # Inicia o gráfico com camadas de fundo independentes.
  grafico <- ggplot2::ggplot()
  # Desenha primeiro áreas físicas e grupos, com estilos distintos.
  if (nrow(a$contornos)) grafico <- grafico + ggplot2::geom_path(data = a$contornos, ggplot2::aes(x = x, y = y, group = id), linetype = ifelse(a$contornos$tipo == "grupo", "dashed", "solid"), color = "#98A1AA", linewidth = 0.45)
  # Acrescenta as prateleiras atrás dos aquários.
  if (nrow(a$segmentos)) grafico <- grafico + ggplot2::geom_segment(data = a$segmentos, ggplot2::aes(x = x, y = y, xend = xend, yend = yend), color = "#ADB5BD", linewidth = 1.6)
  # Destaca o percurso, respeitando a ordem de coleta desde o canto escolhido.
  if (identical(tipo, "serpentina") && nrow(resultado$caminho) > 1L) {
    caminho <- resultado$caminho
    de <- head(caminho, -1); para <- tail(caminho, -1)
    trechos <- data.frame(x = de$x, y = de$y, xend = para$x, yend = para$y)
    muda_linha <- de$y != para$y
    cor_percurso <- "#2E7D8F"
    grafico <- grafico + ggplot2::geom_segment(data = trechos[!muda_linha, , drop = FALSE], ggplot2::aes(x = x, y = y, xend = xend, yend = yend), color = cor_percurso, linewidth = 0.9, lineend = "round")
    if (any(muda_linha)) {
      transicoes <- trechos[muda_linha, , drop = FALSE]
      lado <- ifelse(transicoes$x >= mean(range(d$x)), 1, -1)
      transicoes$lateral <- transicoes$x + lado * (raio_unidade + 0.6)
      # A ligação contorna a ponta da fileira para não atravessar o número da UE.
      curvas <- do.call(rbind, lapply(seq_len(nrow(transicoes)), function(i) {
        z <- transicoes[i, ]
        data.frame(x = c(z$x, z$lateral, z$lateral, z$xend), y = c(z$y, z$y, z$yend, z$yend), id = i)
      }))
      grafico <- grafico + ggplot2::geom_path(data = curvas, ggplot2::aes(x = x, y = y, group = id), color = cor_percurso, linewidth = 0.9, lineend = "round", linejoin = "round")
      # Setas no intervalo entre linhas deixam clara a mudança de bloco e o sentido.
      transicoes$inicio_seta <- transicoes$y + (transicoes$yend - transicoes$y) * 0.35
      transicoes$fim_seta <- transicoes$y + (transicoes$yend - transicoes$y) * 0.65
      grafico <- grafico + ggplot2::geom_segment(data = transicoes, ggplot2::aes(x = lateral, xend = lateral, y = inicio_seta, yend = fim_seta), color = cor_percurso, linewidth = 0.9, arrow = grid::arrow(type = "closed", length = grid::unit(2.4, "mm")))
    }
  }
  # Desenha as setas ambientais e de continuação preparadas na geometria.
  if (nrow(a$setas)) grafico <- grafico + ggplot2::geom_segment(data = a$setas, ggplot2::aes(x = x, y = y, xend = xend, yend = yend), arrow = grid::arrow(length = grid::unit(2, "mm")), color = "#79838B")
  # Identifica as estruturas e os elementos ambientais nas posições reservadas.
  if (nrow(a$rotulos)) grafico <- grafico + ggplot2::geom_text(data = a$rotulos, ggplot2::aes(x = x, y = y, label = texto), size = 3.2 + mais_um_ponto, color = "#52616B")
  if (!is.null(resultado$rotulos_laterais) && nrow(resultado$rotulos_laterais)) grafico <- grafico + ggplot2::geom_text(data = resultado$rotulos_laterais, ggplot2::aes(x = x, y = y, label = texto), hjust = 0.35, size = 3.8 + mais_um_ponto, fontface = "bold", color = "#0F3B5F")
  # Desenha a fonte ambiental a partir da tabela auxiliar.
  if (nrow(a$fonte)) grafico <- grafico + ggplot2::geom_rect(data = a$fonte, ggplot2::aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax), fill = "#E89B3C", color = NA)
  # Cria símbolos com rótulos completos e duas pistas visuais nos fatoriais.
  simbolos <- disposicao_simbolos(d, identical(tipo, "estante"), isTRUE(resultado$metadados$parcelas_lado_a_lado), raio = raio_unidade, escala = if (isTRUE(resultado$grade_ampla) && identical(tipo, "estante") && !isTRUE(resultado$metadados$parcelas_lado_a_lado)) 1.25 else 1)
  rotulos_fatores <- if (is.null(resultado$metadados$rotulos_fatores)) resultado$metadados$nomes_fatores else resultado$metadados$rotulos_fatores
  # Usa o contorno exclusivamente para o fator B, sem conflitar com contornos de grupos.
  if (is.element("contorno", names(d))) {
    # Associa cada contorno à mesma UE do polígono.
    simbolos$contorno <- d$contorno[match(simbolos$ue, d$ue)]
    # Usa até seis estilos de linha distinguíveis para os níveis de B.
    niveis_b <- if (is.null(resultado$metadados$niveis_fatores)) unique(d$contorno) else resultado$metadados$niveis_fatores[[2]]
    estilos <- stats::setNames(rep(c("solid", "dashed", "dotted", "dotdash", "longdash", "twodash"), length.out = length(niveis_b)), niveis_b)
    # Apresenta a pista de B em legenda própria.
    grafico <- grafico + ggplot2::geom_polygon(data = simbolos, ggplot2::aes(x = x, y = y, group = ue, fill = cor, linetype = contorno), color = "#233F50", linewidth = 0.7) + ggplot2::scale_linetype_manual(values = estilos, breaks = if (is.null(resultado$metadados$niveis_fatores)) ggplot2::waiver() else niveis_b, name = rotulos_fatores[2])
  } else grafico <- grafico + ggplot2::geom_polygon(data = simbolos, ggplot2::aes(x = x, y = y, group = ue, fill = cor), color = "#4F5963", linewidth = 0.4)
  # Mantém os dois níveis em linhas distintas quando a combinação precisa de espaço.
  d$rotulo <- if (is.element("fator_a", names(d))) paste(d$fator_a, d$fator_b, sep = "\n") else as.character(d$tratamento)
  # Usa fonte de pelo menos 12 px nas unidades e seus números.
  grafico <- grafico + ggplot2::geom_text(data = d, ggplot2::aes(x = x, y = y, label = rotulo), size = fonte, vjust = if (subobservacoes) -0.12 else 0.5, lineheight = 0.9, color = "#172B3A", fontface = "bold")
  # O número da ficha de campo fica logo abaixo do símbolo, em qualquer tamanho de tela.
  d$y_numero <- as.numeric(tapply(simbolos$y, simbolos$ue, min)[as.character(d$ue)])
  grafico <- grafico + ggplot2::geom_text(data = d, ggplot2::aes(x = x, y = y_numero, label = ue), vjust = 1.3, size = fonte_numero, fontface = "bold", color = "#52616B")
  if (subobservacoes) {
    k <- observacoes$k
    n <- if (k > 8) 3L else k
    pontos <- d[rep(seq_len(nrow(d)), each = n), , drop = FALSE]
    j <- rep(seq_len(n), times = nrow(d))
    # Reserva a metade inferior do símbolo; o texto do tratamento fica acima do centro.
    colunas <- min(n, 4L)
    pontos$x <- pontos$x + ((j - 1L) %% colunas - (colunas - 1) / 2) * 0.28
    pontos$y <- pontos$y - 0.28 - ((j - 1L) %/% colunas) * 0.28
    pontos$legenda_observacao <- paste("= 1", observacoes$unidade)
    grafico <- grafico + ggplot2::geom_point(data = pontos, ggplot2::aes(x = x, y = y, shape = legenda_observacao), size = 0.65, color = "#172B3A") + ggplot2::scale_shape_manual(values = 16, name = NULL)
    if (k > 8) grafico <- grafico + ggplot2::geom_text(data = d, ggplot2::aes(x = x + 0.4, y = y - 0.7), label = paste0("×", k), hjust = 0.5, vjust = 0.5, size = 3.2 + mais_um_ponto, color = "#172B3A")
  }
  # Aplica cores e título padronizado com legenda abaixo do desenho.
  grafico <- grafico + ggplot2::scale_fill_manual(values = cores, breaks = if (is.null(resultado$metadados$niveis_fatores)) ggplot2::waiver() else resultado$metadados$niveis_fatores[[1]], name = if (is.element("contorno", names(d))) rotulos_fatores[1] else NULL) + ggplot2::coord_fixed(clip = "off") + ggplot2::labs(title = paste0("Esquema de distribuição: ", resultado$metadados$nome, " em ", disposicoes_catalogo()$nome[match(tipo, disposicoes_catalogo()$id)]), subtitle = NULL, x = if (is.element(tipo, c("grade", "serpentina"))) "Colunas da Área" else NULL, y = NULL) + ggplot2::theme_minimal(base_size = 12) + ggplot2::theme(legend.position = "bottom", legend.box = "horizontal", legend.spacing.x = grid::unit(2, "mm"), legend.key.width = grid::unit(4, "mm"), panel.grid = ggplot2::element_blank(), plot.title = ggplot2::element_text(color = "#0F3B5F", face = "bold", size = 13), legend.text = ggplot2::element_text(size = 10), legend.title = ggplot2::element_text(size = 10), axis.text = ggplot2::element_text(size = 10), plot.subtitle = ggplot2::element_text(size = 10), plot.margin = ggplot2::margin(8, 12, 8, 12))
  # Mostra coordenadas somente nas duas disposições em grade.
  if (is.element(tipo, c("grade", "serpentina"))) grafico <- grafico + ggplot2::scale_x_continuous(breaks = 2 + (seq_len(resultado$colunas) - 1) * if (is.null(resultado$passo_x)) 2 else resultado$passo_x, labels = if (identical(resultado$metadados$tipo, "DQL")) paste("Col", seq_len(resultado$colunas)) else seq_len(resultado$colunas), expand = ggplot2::expansion(add = 1.8)) + ggplot2::scale_y_continuous(breaks = -resultado$passo_y * seq_len(resultado$linhas), labels = if (identical(resultado$metadados$tipo, "DQL")) paste("Linha", seq_len(resultado$linhas)) else seq_len(resultado$linhas), expand = ggplot2::expansion(add = 1.8)) else grafico <- grafico + ggplot2::theme(axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank())
  # O nome lateral já identifica o bloco; evita repetir um eixo com os mesmos números.
  if (isTRUE(resultado$grade_ampla) && isTRUE(resultado$metadados$tem_grupos) && !identical(resultado$metadados$tipo, "DQL")) grafico <- grafico + ggplot2::theme(axis.text.y = ggplot2::element_blank(), axis.ticks.y = ggplot2::element_blank())
  # Mantém cada pista visual em uma única linha da legenda.
  grafico <- grafico + ggplot2::guides(fill = ggplot2::guide_legend(nrow = 1, override.aes = list(linetype = "solid")), linetype = ggplot2::guide_legend(nrow = 1, override.aes = list(fill = "white", color = "#233F50", linewidth = 0.8)))
  if (isTRUE(observacoes$ativa)) grafico <- grafico + ggplot2::labs(title = NULL)
  if (subobservacoes) grafico <- grafico + ggplot2::guides(shape = ggplot2::guide_legend(nrow = 1, override.aes = list(size = 2)))
  # No DQL, torna explícitos os dois eixos cruzados e seus gradientes.
  if (identical(resultado$metadados$tipo, "DQL")) grafico <- grafico + ggplot2::annotate("segment", x = 0.7, xend = max(d$x), y = -0.35, yend = -0.35, color = "#708490", arrow = grid::arrow(length = grid::unit(1.7, "mm"))) + ggplot2::annotate("segment", x = max(d$x) + 2.7, xend = max(d$x) + 2.7, y = -resultado$passo_y, yend = -resultado$passo_y * resultado$linhas, color = "#708490", arrow = grid::arrow(length = grid::unit(1.7, "mm")))
  # Devolve um ggplot para a tela ou os exportadores existentes.
  grafico
}

# Monta a ficha pela ordem de coleta, com cabeçalho em aba própria de metadados.
ficha_disposicao <- function(resultado, respostas = "Resposta") {
  # Ordena uma cópia pelo número físico de coleta.
  d <- resultado$dados[order(resultado$dados$ue), , drop = FALSE]
  # Inicia a ficha com a identificação da unidade.
  ficha <- data.frame(UE = d$ue, check.names = FALSE)
  # Usa o rótulo específico do delineamento quando houver grupos.
  if (isTRUE(resultado$metadados$tem_grupos)) ficha[[resultado$metadados$rotulo_grupo]] <- d$grupo
  # Mantém a identidade da parcela principal sem interpretar subparcelas como réplicas.
  if (is.element("parcela", names(d))) ficha$Parcela <- d$parcela
  # Conserva a coluna do quadrado latino recebida pelo contrato.
  if (is.element("coluna", names(d))) ficha$Coluna <- d$coluna
  # Acrescenta a descrição física de cada unidade.
  ficha$Posição <- d$posicao
  # Associa o mesmo tratamento da linha original do sorteio.
  ficha$Tratamento <- d$tratamento
  # Evita que nomes de respostas sobrescrevam identificadores de coleta.
  if (any(is.element(respostas, names(ficha))) || any(!nzchar(trimws(respostas))) || anyDuplicated(tolower(respostas))) stop("As respostas precisam de nomes únicos, diferentes das colunas de identificação.")
  # Reserva colunas vazias para cada variável declarada.
  for (nome in respostas) ficha[[nome]] <- NA_real_
  # Retorna coleta e cabeçalho para usar as mesmas informações na tela e no Excel.
  list(coleta = ficha, metadados = data.frame(Delineamento = resultado$metadados$nome, Disposição = disposicoes_catalogo()$nome[match(resultado$disposicao, disposicoes_catalogo()$id)], Semente = resultado$parametros$semente, check.names = FALSE))
}
