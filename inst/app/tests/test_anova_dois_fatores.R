# Teste do núcleo canônico da ANOVA de dois fatores com o conjunto real
# incorporado ao EAPADados.

source("app.R", encoding = "UTF-8")

arquivo_salvelino <- file.path("..", "..", "..", "EAPADados", "data-raw",
                               "curados", "salvelino_formalina_remocao.csv")
stopifnot(file.exists(arquivo_salvelino))
salvelino <- read.csv(arquivo_salvelino, stringsAsFactors = FALSE)

stopifnot(
  is.null(anova2_validar_entrada(salvelino, "sobrevivencia_eclosao_pct",
                                 "formalin", "remocao_semanal")),
  nrow(salvelino) == 30L,
  all(salvelino$ovos_eclodidos + salvelino$mortalidade_total ==
        salvelino$ovos_iniciais)
)

estado_registro <- list(
  analise_id = "anova_dois_fatores",
  tipo = "anova_dois_fatores",
  titulo = "ANOVA de dois fatores",
  parametros = list(
    resposta = "sobrevivencia_eclosao_pct",
    fator_a = "formalin",
    fator_b = "remocao_semanal"
  ),
  saidas_disponiveis = c("narrativa", "celulas", "tabela", "efeito",
                         "comparacoes", "grafico", "grafico_combinacoes",
                         "pressupostos", "diagnosticos")
)
stopifnot(
  isTRUE(execucoes_validar_estado(estado_registro)),
  identical(
    unname(execucoes_rotulos_saidas[["grafico_combinacoes"]]),
    "Gráfico das combinações"
  ),
  identical(
    exportacao_sufixo_componente("anova_dois_fatores", "grafico_combinacoes"),
    "combinacoes"
  )
)

resultado <- calcular_anova_dois_fatores(
  salvelino,
  dep_var = "sobrevivencia_eclosao_pct",
  fator_a = "formalin",
  fator_b = "remocao_semanal"
)

tabela <- arrumar_tabela_anova_dois_fatores(resultado)
celulas <- arrumar_celulas_anova_dois_fatores(resultado)
pressupostos <- arrumar_pressupostos_anova_dois_fatores(resultado)
grafico_interacao <- grafico_anova_dois_fatores(resultado)
grafico_combinacoes <- grafico_combinacoes_anova_dois_fatores(resultado)

stopifnot(
  resultado$n == 30L,
  resultado$excluidos == 0L,
  !isTRUE(resultado$delineamento_balanceado),
  identical(as.integer(resultado$tamanhos_celula), c(12L, 8L, 3L, 7L)),
  nrow(tabela) == 5L,
  grepl("formalin", tabela[["Fonte de variação"]][1], fixed = TRUE),
  grepl("remocao_semanal", tabela[["Fonte de variação"]][2], fixed = TRUE),
  nrow(celulas) == 4L,
  all(c("Pressuposto", "Estatística", "p-valor") %in% names(pressupostos)),
  inherits(grafico_interacao, "ggplot"),
  inherits(grafico_combinacoes, "ggplot"),
  grepl("IC 95%", grafico_interacao$labels$subtitle, fixed = TRUE),
  grepl("IC 95%", grafico_combinacoes$labels$subtitle, fixed = TRUE),
  is.null(grafico_interacao$scales$get_scales("y")$limits),
  is.null(grafico_combinacoes$scales$get_scales("y")$limits),
  identical(grafico_interacao$labels$colour, "remocao_semanal"),
  identical(grafico_interacao$labels$shape, "remocao_semanal"),
  grepl("desequilibrado", resultado$narrativa, fixed = TRUE),
  grepl("remocao_semanal", resultado$narrativa, fixed = TRUE),
  is.character(resultado$console),
  inherits(resultado$modelo, "aov")
)

# O mesmo conjunto precisa ser reproduzível pelo pacote que o Projeto R usa,
# e não apenas pelo módulo Shiny. Carregamos o código-fonte local para que este
# teste continue útil antes da instalação de uma nova versão do pacote.
source(file.path("..", "..", "R", "analises.R"), encoding = "UTF-8")
execucao_anova2 <- list(
  id = "execucao_0001",
  tipo = "anova_dois_fatores",
  titulo = "ANOVA de dois fatores — salvelino",
  parametros = list(
    resposta = "sobrevivencia_eclosao_pct",
    fator_a = "formalin",
    fator_b = "remocao_semanal",
    nivel_confianca = 0.95
  )
)
replay <- trilha_executar(execucao_anova2, salvelino)
stopifnot(
  is.data.frame(replay$celulas),
  nrow(replay$celulas) == 4L,
  is.data.frame(replay$efeito),
  nrow(replay$efeito) == 3L,
  is.data.frame(replay$tabela),
  nrow(replay$tabela) == 5L,
  inherits(replay$grafico, "ggplot"),
  inherits(replay$grafico_combinacoes, "ggplot"),
  grepl("IC 95%", replay$grafico$labels$subtitle, fixed = TRUE),
  grepl("IC 95%", replay$grafico_combinacoes$labels$subtitle, fixed = TRUE),
  inherits(replay$objeto, "aov")
)

# ---- DBC: uma parcela por tratamento × bloco ------------------------------
# O fatorial recusa esses dados (não há repetição na célula); o modo DBC ajusta
# o modelo aditivo resposta ~ bloco + tratamento e precisa bater com o aov().
set.seed(11)
dbc <- expand.grid(racao = paste0("R", 1:5), tanque = paste0("B", 1:4),
                   stringsAsFactors = FALSE)
dbc$ganho_g <- 50 + c(0, 3, 6, 6.5, 10)[match(dbc$racao, paste0("R", 1:5))] +
  c(-4, -1, 1, 4)[match(dbc$tanque, paste0("B", 1:4))] + stats::rnorm(20, 0, 1.5)

stopifnot(grepl("pelo menos duas", anova2_validar_entrada(dbc, "ganho_g", "racao", "tanque")))
tela_dbc <- calcular_anova_dbc(dbc, "ganho_g", "racao", "tanque")
referencia <- summary(stats::aov(ganho_g ~ tanque + racao, data = dbc))[[1]]
stopifnot(
  identical(tela_dbc$delineamento, "dbc"),
  nrow(tela_dbc$tabela) == 4L,
  isTRUE(all.equal(tela_dbc$tabela$F[1:2], unname(referencia$`F value`[1:2]))),
  isTRUE(all.equal(tela_dbc$p_a, unname(referencia$`Pr(>F)`[2]))),
  nrow(arrumar_medias_dbc(tela_dbc)) == 5L,
  all(nzchar(arrumar_medias_dbc(tela_dbc)$Letras)),
  nrow(tela_dbc$pressupostos) == 3L,
  nrow(tela_dbc$comparacoes) == 10L,
  identical(names(arrumar_medias_dbc(tela_dbc))[1], "racao"),
  identical(tela_dbc$efeito$Efeito, c("Blocos (tanque)", "Tratamentos (racao)")),
  inherits(grafico_medias_dbc(tela_dbc), "ggplot"),
  inherits(grafico_blocos_dbc(tela_dbc), "ggplot"),
  grepl("blocos", tela_dbc$narrativa, fixed = TRUE)
)

execucao_dbc <- list(
  id = "execucao_0002", tipo = "anova_dois_fatores",
  titulo = "ANOVA em DBC",
  parametros = list(delineamento = "dbc", resposta = "ganho_g",
                    fator_a = "racao", fator_b = "tanque", nivel_confianca = 0.95)
)
replay_dbc <- trilha_executar(execucao_dbc, dbc)
stopifnot(
  identical(replay_dbc$delineamento, "dbc"),
  isTRUE(all.equal(replay_dbc$tabela$F[1:2], tela_dbc$tabela$F[1:2])),
  identical(replay_dbc$celulas$Letras, arrumar_medias_dbc(tela_dbc)$Letras),
  inherits(replay_dbc$grafico, "ggplot"),
  inherits(replay_dbc$grafico_combinacoes, "ggplot"),
  inherits(replay_dbc$objeto, "aov")
)

# O código de estudo que vai para o analise.R roda e dá o mesmo modelo.
codigo_dbc <- exportacao_codigo_estudo(execucao_dbc, incluir_carregamento = FALSE,
                                       incluir_cabecalho = FALSE)
ambiente <- new.env()
ambiente$dados <- dbc
invisible(utils::capture.output(eval(parse(text = codigo_dbc), envir = ambiente)))
stopifnot(
  isTRUE(all.equal(ambiente$tabela_dbc[[1]]$`F value`[1:2], tela_dbc$tabela$F[1:2])),
  isTRUE(all.equal(ambiente$cv_percentual, tela_dbc$cv)),
  grepl("blocos", exportacao_pergunta(execucao_dbc), fixed = TRUE)
)

# No Word, os títulos do DBC não falam de células nem de combinações.
rotulos_dbc <- comunicacao_rotulos_execucao(execucao_dbc)
titulo_medias <- exportacao_chunk_componente("execucao_0002", "celulas",
  raiz_chunk = "anova2-ganho-g", tipo = "anova_dois_fatores", execucao = execucao_dbc)[1]
stopifnot(
  identical(unname(rotulos_dbc[["celulas"]]), "Médias dos tratamentos (racao)"),
  identical(unname(rotulos_dbc[["grafico_combinacoes"]]), "Perfis dos blocos (tanque)"),
  identical(titulo_medias, "### Médias dos tratamentos (racao)"),
  identical(unname(comunicacao_rotulos_execucao(execucao_anova2)[["celulas"]]), "Médias por célula")
)

cat("OK: ANOVA a dois fatores calculada e documentada com o salvelino real\n")
cat("OK: ANOVA em DBC (bloco + tratamento) na tela, no pacote e no código exportado\n")
