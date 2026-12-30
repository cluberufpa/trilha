# Projetos com várias análises, para o test_clara_projeto_render.R (que carrega
# este arquivo depois de definir os itens de cada análise). Cada caso traz a
# planilha, a trilha, as bases derivadas e os itens; os números de cada análise são
# conferidos contra os do projeto de uma análise só.
varios_item <- function(item, id, titulo, base = NULL, incluir = TRUE) {
  item$id <- sprintf("execucao_%04d", id)
  item$titulo <- titulo
  item$incluir_word <- incluir
  if (!is.null(base)) {
    item$base_tipo <- "derivada"
    item$base_id <- base$id
    item$base_objeto <- base$nome_r
  }
  item
}
# Uma base derivada, com as etapas da tela.
varios_base <- function(dados, id, nome, objeto, ...) {
  bases <- bases_adicionar(bases_vazio(), bases_novo_registro(id, nome, objeto, finalidade = "geral"))
  for (etapa in list(...)) bases <- bases_adicionar_etapa(bases, id, etapa$tipo, etapa$params, dados)
  cache <- stats::setNames(list(bases_recalcular_cache(dados, bases[[1]], 1L)), id)
  list(id = id, nome_r = objeto, df = cache[[1]]$df, bases = bases_finalizar(bases, id, cache, 1L), cache = cache)
}
varios_etapa <- function(tipo, ...) list(tipo = tipo, ativa = TRUE, params = list(...))
varios_parametros <- function(tipo, p) list(id = "x", tipo = tipo, estado_dependencia = "Atualizada",
  base_tipo = "compartilhada", base_id = "dados_analise", base_objeto = "dados_analise", parametros = p)
varios_anova <- function(resposta, fator, rotulo_y, rotulo_x) varios_parametros("anova_um_fator",
  list(resposta = resposta, fator = fator, nivel_confianca = .95, metodo = "classica",
       rotulo_x = rotulo_x, rotulo_y = rotulo_y))
varios_t <- function(resposta, grupo) varios_parametros("teste_t_two_ind",
  list(tipo_teste = "two_ind", resposta = resposta, grupo = grupo, nivel_confianca = .95,
       variancias_iguais = FALSE, alternativa = "two.sided"))

varios_pinguins <- as.data.frame(clara::carregar_dados("pinguins"))
varios_barbos <- as.data.frame(clara::carregar_dados("morfometria_barbo"))
varios_camaroes <- as.data.frame(clara::carregar_dados("camarao_saponina"))

# Uma população dos barbos, para a correlação.
base_pop06 <- varios_base(varios_barbos, "base_0001", "Só a população 6", "base_pop06",
  varios_etapa("filtrar", coluna = "populacao", origem = "categorica", niveis = "POP06"))
# Os camarões com a lisozima em duas classes, para o qui-quadrado.
base_lisozima <- varios_base(varios_camaroes, "base_0001", "Lisozima alta ou baixa", "base_lisozima",
  varios_etapa("dicotomizar", coluna = "lisozima_u_ml", origem = "numerica", operador = ">=",
               limiar = 20, nome = "lisozima_alta"))
# A planilha com receita: moda no sexo que falta, um filtro e uma medida nova; e
# uma derivada, com a média de cada espécie em cada ilha e ano.
varios_trilha <- list(
  varios_etapa("tratar_na", coluna = "sexo", metodo = "moda", valor = NULL),
  varios_etapa("filtrar", coluna = "massa_g", origem = "numerica", operador = ">", valor = 0),
  varios_etapa("calcular", nome = "bico_proporcao", expr = "comprimento_bico_mm / profundidade_bico_mm"))
varios_preparada <- replay_pipeline(varios_pinguins, varios_trilha)$df
base_medias <- varios_base(varios_preparada, "base_0001", "Média por espécie, ilha e ano", "base_medias",
  varios_etapa("agrupar_sumarizar", grupos = c("especie", "ilha", "ano"), variaveis = "massa_g",
               funcoes = "media", ordenar = TRUE))
# A média de cada camarão em cada dose, para o gráfico de linhas.
base_dose_media <- varios_base(varios_camaroes, "base_0001", "Média por dose", "base_dose_media",
  varios_etapa("agrupar_sumarizar", grupos = c("saponina_g_kg", "camarao"), variaveis = "lisozima_u_ml",
               funcoes = "media", ordenar = TRUE))
varios_exploracao <- function(id, titulo, ...) varios_item(
  varios_parametros("descricao_exploratoria", list(...)), id, titulo)
varios_digitada <- data.frame(tanque = rep(c("Tanque A", "Tanque B"), each = 2),
  situacao = rep(c("Doente", "Sadio"), 2), contagem = c(12, 38, 4, 46), stringsAsFactors = FALSE)

varios_doses <- caso_doses(varios_camaroes, "sod_u_ml", "saponina_g_kg", "camarao_saponina.xlsx", "",
  unidade = "tanque", rotulo_resposta = "SOD (U/mL)", rotulo_doses = "Saponina (g/kg)", rotulo_unidade = "Tanque")
varios_pca <- caso_pca(varios_camaroes, c("ast_u_l", "alt_u_l", "sod_u_ml", "lisozima_u_ml"), 1L,
  "camarao_saponina.xlsx", "")

# A planilha suja da sessão 22, com todos os tratamentos da Base Compartilhada e
# duas derivadas: um filtro com sorteio, e a média por porto e espécie.
source(file.path("tests", "apoio_planilha_suja.R"), encoding = "UTF-8")
varios_suja <- suja_ler()
varios_suja_pronta <- replay_pipeline(varios_suja, suja_trilha())$df
base_sorteio <- varios_base(varios_suja_pronta, "base_0001", "Pescadas sorteadas", "base_sorteio",
  varios_etapa("filtrar", coluna = "especie", origem = "categorica", niveis = c("Pescada Amarela", "Pescada Gó")),
  varios_etapa("sortear_amostra", coluna = "especie", n = 12, semente = 42))
base_porto <- varios_base(varios_suja_pronta, "base_0002", "Média por porto e espécie", "base_porto",
  varios_etapa("agrupar_sumarizar", grupos = c("porto", "especie"), variaveis = c("peso_g", "comprimento_cm"),
               funcoes = c("n", "media"), ordenar = TRUE))

# Duas tabelas na mesma aba, com uma coluna vazia no meio (sessão 26A): uma base
# derivada para cada uma. O tamanho do peixe se ordena na Base Compartilhada; a
# ração, na derivada.
duas_info <- list(source = "local", file_name = "Duas-tabelas.xlsx", datapath = suja_arquivo("Duas-tabelas.xlsx"),
                  excel_sheet = "dados", vazios = TRUE, linha_cabecalho = 1L)
duas_ordens <- list(racao = c("Controle", "Média proteína", "Alta proteína"), tamanho = c("Pequeno", "Médio", "Grande"))
duas_lida <- importacao_ler(duas_info)
duas_trilha <- list(varios_etapa("organizar", ordens = duas_ordens["tamanho"]))
duas_pronta <- replay_pipeline(duas_lida$df, duas_trilha)$df
base_tanques <- varios_base(duas_pronta, "base_0001", "Ensaio nos tanques", "base_tanques",
  varios_etapa("organizar", selecionar = c("tanque", "racao", "ganho_g")),
  varios_etapa("tratar_na", coluna = "tanque", metodo = "remover", valor = NULL),
  varios_etapa("organizar", ordens = duas_ordens["racao"]))
base_feiras <- varios_base(duas_pronta, "base_0002", "Preço nas feiras", "base_feiras",
  varios_etapa("organizar", selecionar = c("feira", "tamanho", "preco_kg")))

casos_varios <- list(
  duas_tabelas = list(dados = duas_lida$df, trilha = duas_trilha, preparada = duas_pronta, ordens = duas_ordens,
    arquivo = "Duas-tabelas.xlsx", info = duas_lida$info, bases = list(base_tanques, base_feiras),
    nomes = c("ganho", "preco"), itens = list(
      varios_item(varios_anova("ganho_g", "racao", "Ganho de massa (g)", "Ração"), 1, "Ganho de massa por ração", base_tanques),
      varios_item(varios_anova("preco_kg", "tamanho", "Preço (R$/kg)", "Tamanho"), 2, "Preço por tamanho do peixe", base_feiras))),
  suja = list(dados = varios_suja, trilha = suja_trilha(), preparada = varios_suja_pronta,
    arquivo = "Coleta-desarrumada.xlsx", info = importacao_ler(suja_info())$info, bases = list(base_sorteio, base_porto),
    nomes = c("condicao", "eviscerado", "correlacao"), itens = list(
      varios_item(varios_anova("condicao", "especie", "Fator de condição", "Espécie"), 1, "Condição por espécie"),
      varios_item(varios_t("eviscerado_g", "especie"), 2, "Peso eviscerado das duas pescadas", base_sorteio),
      varios_item(item_correlacao("comprimento_cm_media", "peso_g_media", "spearman",
        rotulo_1 = "Comprimento médio (cm)", rotulo_2 = "Peso médio (g)"), 3, "Comprimento e peso médios nos portos", base_porto))),
  # Duas análises, uma base; a mesma resposta nas duas.
  pinguins = list(dados = varios_pinguins, arquivo = "pinguins.xlsx", nomes = c("massa_anova", "massa_t"),
    itens = list(
      varios_item(varios_anova("massa_g", "especie", "Massa (g)", "Espécie"), 1, "Massa dos pinguins por espécie"),
      varios_item(varios_t("massa_g", "sexo"), 2, "Massa dos pinguins por sexo"))),
  # Duas análises, duas bases.
  barbos = list(dados = varios_barbos, arquivo = "barbos.xlsx", nomes = c("altura_maxima", "correlacao"),
    bases = list(base_pop06), itens = list(
      varios_item(item_reta(), 1, "Altura do corpo pela distância dorsal-pélvica"),
      varios_item(item_correlacao("comprimento_cabeca", "distancia_pre_dorsal", "pearson",
        rotulo_1 = "Comprimento da cabeça (mm)", rotulo_2 = "Distância pré-dorsal (mm)"), 2,
        "Cabeça e distância pré-dorsal na população 6", base_pop06))),
  # Quatro análises de famílias diferentes, duas bases.
  camaroes = list(dados = varios_camaroes, arquivo = "camarao_saponina.xlsx",
    nomes = c("descricao", "lisozima_alta", "sod", "pca"), bases = list(base_lisozima), itens = list(
      varios_item(item_descricao(c("ast_u_l", "alt_u_l"), "saponina_g_kg", "media",
        list(ast_u_l = "AST (U/L)", alt_u_l = "ALT (U/L)", saponina_g_kg = "Saponina (g/kg)")), 1,
        "Enzimas do fígado em cada dose"),
      varios_item(item_qui(base_lisozima$df, "lisozima_alta", "saponina_g_kg", evento = "1"), 2,
        "Lisozima alta em cada dose", base_lisozima),
      varios_item(varios_doses$item, 3, "SOD do camarão e doses de saponina"),
      varios_item(varios_pca$item, 4, "As quatro enzimas juntas"))),
  # A superfície de resposta, com a figura em 3D no roteiro, ao lado de uma correlação.
  artemia = list(dados = artemia_eclosao, arquivo = "artemia.xlsx", nomes = c("eclosao", "correlacao"),
    itens = list(
      varios_item(caso_superficie(artemia_eclosao, "eclosao_pct", c("fotoperiodo_h", "temperatura_c"),
        "artemia.xlsx", "")$item, 1, "Eclosão por luz e temperatura"),
      varios_item(item_correlacao("salinidade_ppt", "eclosao_pct", "pearson",
        rotulo_1 = "Salinidade (ppt)", rotulo_2 = "Eclosão (%)"), 2, "Eclosão e salinidade"))),
  # A mesma análise duas vezes, com respostas diferentes.
  duas_anovas = list(dados = varios_pinguins, arquivo = "pinguins.xlsx", nomes = c("massa", "comprimento_bico"),
    itens = list(
      varios_item(varios_anova("massa_g", "especie", "Massa (g)", "Espécie"), 1, "Massa por espécie"),
      varios_item(varios_anova("comprimento_bico_mm", "especie", "Bico (mm)", "Espécie"), 2, "Bico por espécie"))),
  # Uma base com receita e uma derivada por agrupar e sumarizar; e os textos da
  # Comunicação: título, autores e métodos.
  receita = list(dados = varios_pinguins, trilha = varios_trilha, preparada = varios_preparada,
    arquivo = "pinguins.xlsx", nomes = c("bico_proporcao", "massa_media"), bases = list(base_medias),
    secoes = list(titulo = "Os pinguins do arquipélago Palmer", subtitulo = "Forma e tamanho",
      autores = "Ana Souza\nBruno Lima", metodos = "Os pinguins foram medidos em três ilhas."),
    itens = list(
      varios_item(varios_anova("bico_proporcao", "especie", "Bico (comprimento/profundidade)", "Espécie"), 1,
                  "Forma do bico por espécie"),
      varios_item(varios_anova("massa_g_media", "especie", "Massa média (g)", "Espécie"), 2,
                  "Massa média por espécie", base_medias))),
  # Uma tabela digitada na tela, com a sua planilha, e uma análise que fica só no
  # roteiro. As duas da planilha usam o sexo: uma como grupo, outra como cor.
  digitada = list(dados = varios_pinguins, arquivo = "pinguins.xlsx",
    nomes = c("situacao", "massa", "comprimento_nadadeira"), itens = list(
      varios_item(item_qui(varios_digitada, "situacao", "tanque", "contagem", "Doente",
                           tabela_digitada = varios_digitada), 1, "Doença nos dois tanques"),
      varios_item(varios_t("massa_g", "sexo"), 2, "Massa por sexo"),
      varios_item(varios_anova("comprimento_nadadeira_mm", "ilha", "Nadadeira (mm)", "Ilha"), 3,
                  "Nadadeira por ilha", incluir = FALSE))),
  # O gráfico de linhas e duas explorações, em R comum.
  r_comum = list(dados = varios_camaroes, arquivo = "camarao_saponina.xlsx",
    nomes = c("lisozima_media", "panorama", "ast"), bases = list(base_dose_media), itens = list(
      varios_item(varios_parametros("grafico_linhas", list(x = "saponina_g_kg", y = "lisozima_u_ml_media",
        grupo = "camarao", mostrar_pontos = TRUE, espessura_linha = 1, tema = "classic", posicao_legenda = "bottom",
        titulo_grafico = "Lisozima e saponina", rotulo_x = "Saponina (g/kg)", rotulo_y = "")), 1,
        "Lisozima ao longo das doses", base_dose_media),
      varios_exploracao(2, "Que dados eu tenho na mão?", analise = "panorama"),
      varios_exploracao(3, "Enzimas do fígado", analise = "relacao", variavel = "ast_u_l", outra = "alt_u_l")))
)

# O projeto de um caso, com todas as análises ou só com uma delas.
varios_projeto <- function(caso, destino, nome, quais = seq_along(caso$itens)) {
  itens <- caso$itens[quais]
  if (length(quais) == 1L) itens[[1]]$incluir_word <- TRUE
  names(itens) <- vapply(itens, `[[`, character(1), "id")
  preparada <- if (is.null(caso$preparada)) caso$dados else caso$preparada
  exportacao_criar_projeto(destino = destino, nome_projeto = nome, dados_brutos = caso$dados,
    base_resolvida = caso$dados, dados_analise = preparada, pipeline = if (is.null(caso$trilha)) list() else caso$trilha,
    base_externa = NULL, registro_bases = do.call(c, lapply(caso$bases, `[[`, "bases")),
    cache_bases = do.call(c, lapply(caso$bases, `[[`, "cache")), registro_execucoes = itens,
    manifesto = list(execucoes = itens, 
                     secoes_globais = if (is.null(caso$secoes)) list() else caso$secoes),
    revisao_origem = 1L, import_info = if (is.null(caso$info)) list(source = "local", file_name = caso$arquivo) else caso$info, templates_dir = "templates")
}
