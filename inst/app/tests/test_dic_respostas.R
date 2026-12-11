# Executar na raiz: Rscript -e "Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8'); source('inst/app/tests/test_dic_respostas.R', encoding='UTF-8')"
setwd("inst/app")
library(shiny)
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")

stopifnot(identical(planejamento_nomes_respostas(" Peso, , Comprimento, PESO, Produtividade, "),
  c("Peso", "Comprimento", "Produtividade")))

respostas <- reactiveVal("Peso, Comprimento, Produtividade")
resultado <- gerar_delineamento_dic("Ração", c("A", "B", "C"), 4, 4, 3, 2027,
  c("Peso", "Comprimento", "Produtividade"))
resultado$design_type <- "DIC"
plano <- reactiveVal(resultado)
testServer(mod_planejamento_variaveis_server,
  args = list(delineamento_rv = plano, em_colunas = TRUE, respostas_rv = respostas), {
    session$setInputs(n_variaveis = 3, unidade = "tanque", relacao_ue = "ue", medidas_repetidas = "nao", mostrar_detalhes = FALSE)
    session$flushReact()
    stopifnot(identical(especificacao()$nome_extenso, c("Peso", "Comprimento", "Produtividade")),
      identical(especificacao()$nome_reduzido, c("peso", "comprimento", "produtividade")),
      all(especificacao()$papel == "Resposta"), nrow(planilha()) == 12L,
      all(c("peso", "comprimento", "produtividade") %in% names(planilha())),
      !any(grepl("^variavel", names(planilha()))))
    metodo <- output$metodo_modelo_completo$html
    stopifnot(metodologia_conteudo()$quadro$tabela$GL[metodologia_conteudo()$quadro$tabela$id == "residuo"] == 9,
      grepl("Quadro da ANOVA", metodo, fixed = TRUE), grepl("Peso", output$metodo_seletor_variavel$html, fixed = TRUE),
      grepl("<table", metodo, fixed = TRUE), !grepl("0,05", metodo, fixed = TRUE))
    arquivo <- tempfile(fileext = ".xlsx")
    writexl::write_xlsx(abas_planilha(), arquivo)
    coleta_lida <- readxl::read_excel(arquivo, sheet = "coleta")
    dicionario_lido <- readxl::read_excel(arquivo, sheet = "dicionario")
    stopifnot(all(c("peso", "comprimento", "produtividade") %in% names(coleta_lida)),
      identical(dicionario_lido$nome_extenso, c("Peso", "Comprimento", "Produtividade")),
      all(dicionario_lido$papel == "Resposta"))
    unlink(arquivo)

    session$setInputs(unidade_1 = "g", reduzido_1 = "peso_final", faixa_1 = "0 a 500",
      descricao_1 = "Massa ao final", tipo_3 = "Quantitativa discreta, de contagem")
    session$flushReact()
    stopifnot(especificacao()$unidade[[1]] == "g", especificacao()$nome_reduzido[[1]] == "peso_final")
    relato <- output$metodologia_relato$html
    stopifnot(grepl("peso (g)", relato, fixed = TRUE), especificacao()$descricao[[1]] == "Massa ao final",
      grepl("Poisson", metodologia_conteudo()$secoes$texto[5], fixed = TRUE))
    session$setInputs(metodo_variavel = "3"); session$flushReact()
    stopifnot(grepl("Poisson", output$metodo_modelo_completo$html, fixed = TRUE), !grepl("met-anova", output$metodo_modelo_completo$html, fixed = TRUE))
    session$setInputs(metodo_variavel = "1"); session$flushReact()
    arquivo_word <- tempfile(fileext = ".docx")
    conteudo_word <- metodologia_conteudo()
    metodologia_dic_exportar_docx(conteudo_word, arquivo_word)
    texto_word <- officer::docx_summary(officer::read_docx(arquivo_word))$text
    stopifnot(all(is.element(unname(conteudo_word$secoes$texto), texto_word)),
      all(is.element(c("Metodologia", "Delineamento experimental", "Modelo e hipóteses"), texto_word)))
    unlink(arquivo_word)
    session$setInputs(medidas_repetidas = "sim", ocasioes = "0, 15, 30 dias"); session$flushReact()
    stopifnot(metodologia_conteudo()$contexto$observacoes$t == 3,
      grepl("0, 15 e 30 dias", output$metodologia_relato$html, fixed = TRUE),
      grepl("θ", output$metodo_modelo_completo$html, fixed = TRUE))
    session$setInputs(medidas_repetidas = "nao", relacao_ue = "subunidade", caminho_subunidade = "hierarquico", n_subunidades = 5); session$flushReact()
    stopifnot(metodologia_conteudo()$quadro$tabela$GL[metodologia_conteudo()$quadro$tabela$id == "amostragem"] == 48,
      grepl("pseudorrepetição", output$metodo_pressupostos$html, fixed = TRUE))
    session$setInputs(caminho_subunidade = "agregar"); session$flushReact()
    stopifnot(grepl("média de cada unidade experimental", output$metodologia_relato$html, fixed = TRUE),
      grepl("met-equacao", output$metodo_modelo_completo$html, fixed = TRUE))
    session$setInputs(relacao_ue = "ue")

    respostas("Produtividade, Peso, Comprimento, Sobrevivência")
    session$flushReact()
    session$setInputs(n_variaveis = 4)
    stopifnot(nrow(especificacao()) == 4L, especificacao()$nome_extenso[[2]] == "Peso",
      especificacao()$nome_reduzido[[2]] == "peso_final", especificacao()$unidade[[2]] == "g",
      especificacao()$faixa_ou_niveis[[2]] == "0 a 500", especificacao()$descricao[[2]] == "Massa ao final",
      especificacao()$tipo[[1]] == "Quantitativa discreta, de contagem")

    respostas("Comprimento, Produtividade")
    session$flushReact()
    session$setInputs(n_variaveis = 2)
    stopifnot(nrow(especificacao()) == 2L, !"peso_final" %in% names(planilha()))
    respostas("Peso, Comprimento, Produtividade")
    session$flushReact()
    session$setInputs(n_variaveis = 3)
    stopifnot(especificacao()$unidade[[1]] == "g", especificacao()$nome_reduzido[[1]] == "peso_final",
      all(dicionario_completo()$papel == "Resposta"))

    session$setInputs(n_variaveis = 4)
    session$flushReact()
    stopifnot(nrow(especificacao()) == 4L, all(especificacao()$papel == "Resposta"))

    # Renomear uma resposta sem mudar a quantidade: o navegador não reenvia o
    # número (já era 3), e pedir mais variáveis depois tem de funcionar.
    session$setInputs(n_variaveis = 3)
    respostas("Peso, Comprimento total, Produtividade")
    session$flushReact()
    session$setInputs(n_variaveis = 5)
    session$flushReact()
    stopifnot(nrow(especificacao()) == 5L, especificacao()$nome_extenso[[2]] == "Comprimento total")
  })

testServer(mod_experimental_design_server, {
  session$setInputs(design_type = "DIC", response_var = "Peso, Comprimento", dic_factor_name = "Ração",
    dic_levels = "A, B, C", dic_reps = 4, dic_nrows = 4, dic_ncols = 3, seed = 2027, btn_generate = 1)
  session$flushReact()
  alocacao <- delineamento_rv()$df[, c("UE", "Linha", "Coluna", "Tratamento", "Repeticao")]
  session$setInputs(response_var = "Peso, Comprimento, Produtividade")
  session$flushReact()
  stopifnot(identical(delineamento_rv()$response_var, c("Peso", "Comprimento", "Produtividade")),
    "Produtividade" %in% names(delineamento_rv()$df),
    identical(alocacao, delineamento_rv()$df[, names(alocacao)]),
    grepl("Produtividade", relatar_delineamento(delineamento_rv(), "DIC"), fixed = TRUE))
})
cat("OK: respostas herdadas, tipos e papéis, reordenação, remoção/restauração, metadados e atualização sem novo sorteio.\n")

# Sem replicação, a metodologia não promete o teste F usual; categorias não recebem ANOVA.
spec <- data.frame(nome_extenso = "Resposta <script>", nome_reduzido = "resposta",
  tipo = "Quantitativa contínua", unidade = "", faixa_ou_niveis = "", descricao = "", stringsAsFactors = FALSE)
sem_replicas <- resultado
sem_replicas$df <- resultado$df[!duplicated(resultado$df$Tratamento), ]
html <- as.character(metodologia_dic_ui(spec, sem_replicas))
relato_html <- as.character(metodologia_dic_relato_ui(metodologia_dic_conteudo(spec, sem_replicas)))
stopifnot(!grepl("dic-met-equacao", html, fixed = TRUE),
  grepl("não permite a comparação usual por ANOVA", html, fixed = TRUE),
  grepl("&lt;script&gt;", relato_html, fixed = TRUE), !grepl("<script>", relato_html, fixed = TRUE))
for (tipo in c("Binária, de dois níveis", "Qualitativa nominal", "Qualitativa ordinal", "Data ou tempo", "Identificador")) {
  spec$tipo <- tipo
  html <- as.character(metodologia_dic_ui(spec, resultado))
  stopifnot(!grepl("dic-met-equacao", html, fixed = TRUE), !grepl("prevê-se a análise de variância", html, fixed = TRUE))
}
cat("OK: metodologia reativa, unidade/protocolo, modelos condicionais, dependência temporal e entre subunidades, limites e texto escapado.\n")
