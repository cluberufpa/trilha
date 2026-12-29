# "Escolher colunas" numa base derivada: a base fica só com as colunas marcadas,
# pela etapa organizar. A Base Compartilhada não muda.
source("app.R", local = TRUE)
source(file.path("tests", "apoio_planilha_suja.R"), encoding = "UTF-8")

lida <- importacao_ler(list(source = "local", file_name = "Duas-tabelas.xlsx", excel_sheet = "dados",
  datapath = suja_arquivo("Duas-tabelas.xlsx"), vazios = TRUE, linha_cabecalho = 1L))$df
# A coluna vazia que separa as tabelas sai na importação; a tabela curta fica com linhas vazias.
stopifnot(identical(names(lida), c("tanque", "racao", "ganho_g", "feira", "tamanho", "preco_kg")),
  nrow(lida) == 24L, sum(is.na(lida$tanque)) == 6L)

registros <- reactiveVal(list()); caches <- reactiveVal(list())
testServer(mod_bases_derivadas_server, args = list(dados_analise_rv = reactive(lida),
  registro_bases_rv = registros, cache_bases_rv = caches, revisao_origem_rv = reactiveVal(1L)), {
  session$setInputs(nome_amigavel = "Tanques", finalidade = "geral", nome_r = "base_tanques", descricao = "", criar = 1)
  id <- registros()[[1]]$id
  session$setInputs(base_escolhida = id, grupo_acoes = "variaveis", ramo_tipo = "escolher_colunas")
  tela <- output$parametros_etapa$html
  # Todas as colunas nascem marcadas, e salvar assim não cria etapa.
  stopifnot(all(vapply(names(lida), function(x) grepl(sprintf('value="%s" checked', x), tela, fixed = TRUE), logical(1))))
  session$setInputs(ramo_esc_cols = names(lida), adicionar_etapa = 1)
  stopifnot(!length(registros()[[1]]$etapas))
  # Nenhuma coluna também não.
  session$setInputs(ramo_esc_cols = character(), adicionar_etapa = 2)
  stopifnot(!length(registros()[[1]]$etapas))
  # A ordem é a da planilha, e não a dos cliques.
  session$setInputs(ramo_esc_cols = c("ganho_g", "tanque", "racao"), adicionar_etapa = 3, recalcular = 1)
  etapa <- registros()[[1]]$etapas[[1]]
  base <- caches()[[id]]$df
  stopifnot(identical(etapa$tipo, "organizar"), identical(names(base), c("tanque", "racao", "ganho_g")),
    nrow(base) == 24L, identical(dados_raiz(), as.data.frame(lida)),
    grepl("Escolher colunas: tanque, racao, ganho_g", output$receita_ramo$html, fixed = TRUE))
  codigo <- tratamentos$organizar$codigo(etapa$params)
  stopifnot(sum(grepl("select(", codigo, fixed = TRUE)) == 1L, !any(grepl("factor(", codigo, fixed = TRUE)))
})

# Uma etapa posterior que usa a coluna retirada diz o que falta.
sem <- replay_pipeline(lida, list(
  list(tipo = "organizar", ativa = TRUE, params = list(selecionar = c("tanque", "ganho_g"))),
  list(tipo = "filtrar", ativa = TRUE, params = list(coluna = "racao", origem = "categorica", niveis = "Controle"))))
stopifnot(length(sem$erros) == 1L, grepl("racao", sem$erros[[1]]), identical(names(sem$df), c("tanque", "ganho_g")))
cat("OK: Escolher colunas deixa na base derivada só as colunas marcadas.\n")
