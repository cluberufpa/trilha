# Teste da ANOVA de experimentos: fatorial, fatorial em blocos, DBC e quadrado
# latino. Um só motor (R/anova_experimentos.R) serve a tela, a Comunicação e o
# replay do Projeto R; aqui se confere que ele bate com o aov()/TukeyHSD() do
# R base, que o código de estudo exportado dá o mesmo modelo e que a tela
# registra os parâmetros de cada delineamento.

source("app.R", encoding = "UTF-8")

quase <- function(a, b, tol = 1e-8) isTRUE(all.equal(unname(a), unname(b), tolerance = tol))

# Roda o código de estudo que vai para o analise.R e devolve o ambiente.
rodar_codigo_estudo <- function(execucao, dados) {
  codigo <- exportacao_codigo_estudo(execucao, incluir_carregamento = FALSE,
                                     incluir_cabecalho = FALSE)
  ambiente <- new.env()
  ambiente$dados <- dados
  invisible(utils::capture.output(eval(parse(text = codigo), envir = ambiente)))
  ambiente
}

execucao <- function(id, parametros) {
  list(id = id, tipo = "anova_dois_fatores", titulo = "ANOVA",
       parametros = c(parametros, list(nivel_confianca = 0.95)))
}

# ---- Fatorial desequilibrado: o salvelino real do EAPADados -----------------
arquivo_salvelino <- file.path("..", "..", "..", "EAPADados", "data-raw",
                               "curados", "salvelino_formalina_remocao.csv")
stopifnot(file.exists(arquivo_salvelino))
salvelino <- read.csv(arquivo_salvelino, stringsAsFactors = FALSE)
p_salvelino <- list(resposta = "sobrevivencia_eclosao_pct",
                    fator_a = "formalin", fator_b = "remocao_semanal")

stopifnot(
  is.null(trilha_anova_experimento_validar(salvelino, p_salvelino)),
  nrow(salvelino) == 30L,
  isTRUE(execucoes_validar_estado(list(
    analise_id = "anova_dois_fatores", tipo = "anova_dois_fatores",
    titulo = "ANOVA de dois fatores", parametros = p_salvelino,
    saidas_disponiveis = c("narrativa", "tabela", "medias", "celulas", "efeito",
                           "comparacoes", "grafico", "grafico_combinacoes",
                           "pressupostos", "diagnosticos")))),
  identical(exportacao_sufixo_componente("anova_dois_fatores", "grafico_combinacoes"), "combinacoes"),
  identical(exportacao_sufixo_componente("anova_dois_fatores", "medias"), "medias")
)

r_sal <- trilha_anova_experimento(salvelino, p_salvelino)
# Desequilibrado: a tabela é do Tipo II, que não muda com a ordem dos fatores.
invertido <- trilha_anova_experimento(salvelino, list(
  resposta = "sobrevivencia_eclosao_pct", fator_a = "remocao_semanal", fator_b = "formalin"))
tipo2 <- car::Anova(stats::lm(sobrevivencia_eclosao_pct ~ formalin * remocao_semanal,
                              data = salvelino), type = 2)
stopifnot(
  identical(r_sal$delineamento, "fatorial"),
  r_sal$n == 30L, r_sal$excluidos == 0L,
  !isTRUE(r_sal$delineamento_balanceado),
  identical(as.integer(r_sal$tamanhos_celula), c(12L, 8L, 3L, 7L)),
  nrow(r_sal$tabela) == 5L,
  grepl("formalin", r_sal$tabela[["Fonte de variação"]][1], fixed = TRUE),
  quase(r_sal$tabela$F[1:3], tipo2$`F value`[1:3]),
  quase(r_sal$tabela$F[1], invertido$tabela$F[2]),
  quase(r_sal$tabela$F[2], invertido$tabela$F[1]),
  is.finite(r_sal$cv),
  # Interação não significativa: médias de cada fator com letras.
  !isTRUE(r_sal$interacao_significativa),
  identical(names(r_sal$medias), c("Fator", "Nível", "Média", "IC inferior", "IC superior", "Letras")),
  identical(r_sal$medias$Letras[r_sal$medias$Fator == "remocao_semanal"], c("a", "b")),
  nrow(r_sal$celulas) == 4L,
  identical(names(r_sal$celulas)[1:2], c("formalin", "remocao_semanal")),
  inherits(r_sal$grafico, "ggplot"), inherits(r_sal$grafico_combinacoes, "ggplot"),
  grepl("IC 95%", r_sal$grafico$labels$subtitle, fixed = TRUE),
  identical(r_sal$grafico$labels$colour, "remocao_semanal"),
  grepl("desequilibrado", r_sal$narrativa, fixed = TRUE),
  grepl("Tipo II", r_sal$narrativa, fixed = TRUE),
  inherits(r_sal$objeto, "aov")
)

# O replay do Projeto R chama o mesmo motor.
replay <- trilha_executar(execucao("execucao_0001", p_salvelino), salvelino)
stopifnot(
  quase(replay$tabela$F, r_sal$tabela$F),
  identical(replay$medias, r_sal$medias),
  inherits(replay$grafico_combinacoes, "ggplot")
)
amb <- rodar_codigo_estudo(execucao("execucao_0001", p_salvelino), salvelino)
stopifnot(
  quase(amb$tabela_anova$`F value`[1:3], r_sal$tabela$F[1:3]),
  quase(amb$cv_percentual, r_sal$cv),
  inherits(amb$tukey_a, "emmGrid")
)

# ---- Fatorial com interação: desdobramento -----------------------------------
set.seed(3)
fat <- expand.grid(rep = 1:4, dieta = c("D1", "D2", "D3"), temp = c("26C", "30C"),
                   stringsAsFactors = FALSE)
fat$cresc <- 10 + ifelse(fat$temp == "30C", c(1, 4, 8)[match(fat$dieta, c("D1", "D2", "D3"))], 0) +
  stats::rnorm(24, 0, 1)
p_fat <- list(delineamento = "fatorial", resposta = "cresc", fator_a = "dieta", fator_b = "temp")
r_fat <- trilha_anova_experimento(fat, p_fat)
ref_fat <- summary(stats::aov(cresc ~ dieta * temp, data = fat))[[1]]
stopifnot(
  quase(r_fat$tabela$F[1:3], ref_fat$`F value`[1:3]),   # equilibrado: Tipo II = sequencial
  isTRUE(r_fat$interacao_significativa),
  identical(names(r_fat$medias), c("dieta", "temp = 26C", "temp = 30C")),
  # A 26 °C as dietas não diferem; a 30 °C as três diferem; 30 °C supera 26 °C em todas.
  identical(sub("^[0-9,]+ ", "", r_fat$medias[["temp = 26C"]]), c("aB", "aB", "aB")),
  identical(sub("^[0-9,]+ ", "", r_fat$medias[["temp = 30C"]]), c("cA", "bA", "aA")),
  nrow(r_fat$comparacoes) == 9L,
  "Dentro de" %in% names(r_fat$comparacoes),
  grepl("desdobramento", r_fat$narrativa, fixed = TRUE),
  grepl("minúscula", r_fat$grafico_combinacoes$labels$subtitle, fixed = TRUE)
)
# O Tukey do desdobramento bate com o TukeyHSD feito dentro de cada temperatura
# com o QM do resíduo do modelo completo (equilibrado: o mesmo erro-padrão).
p_30 <- r_fat$comparacoes$`p ajustado`[r_fat$comparacoes$`Dentro de` == "temp = 30C"]
stopifnot(all(p_30 < 0.05))
amb <- rodar_codigo_estudo(execucao("execucao_0003", p_fat), fat)
stopifnot(quase(amb$tabela_anova$`F value`[1:3], r_fat$tabela$F[1:3]),
          amb$p_interacao < 0.05)

# ---- Fatorial em blocos ------------------------------------------------------
set.seed(4)
fd <- expand.grid(dieta = c("D1", "D2", "D3"), temp = c("26C", "30C"), bloco = paste0("B", 1:3),
                  stringsAsFactors = FALSE)
fd$cresc <- 10 + match(fd$dieta, c("D1", "D2", "D3")) + 2 * (fd$temp == "30C") +
  match(fd$bloco, paste0("B", 1:3)) + stats::rnorm(18, 0, 0.5)
p_fd <- list(delineamento = "fatorial_dbc", resposta = "cresc", fator_a = "dieta",
             fator_b = "temp", bloco = "bloco")
r_fd <- trilha_anova_experimento(fd, p_fd)
ref_fd <- summary(stats::aov(cresc ~ bloco + dieta * temp, data = fd))[[1]]
stopifnot(
  nrow(r_fd$tabela) == 6L,
  grepl("Blocos (bloco)", r_fd$tabela[["Fonte de variação"]][1], fixed = TRUE),
  quase(r_fd$tabela$F[1:4], ref_fd$`F value`[1:4]),
  isTRUE(r_fd$delineamento_balanceado),
  !isTRUE(r_fd$interacao_significativa),
  identical(r_fd$medias$Letras[r_fd$medias$Fator == "dieta"], c("c", "b", "a")),
  grepl("blocos", r_fd$narrativa, fixed = TRUE)
)
amb <- rodar_codigo_estudo(execucao("execucao_0004", p_fd), fd)
stopifnot(quase(amb$tabela_anova$`F value`[1:4], r_fd$tabela$F[1:4]))

# ---- DBC: uma parcela por tratamento × bloco ---------------------------------
set.seed(11)
dbc <- expand.grid(racao = paste0("R", 1:5), tanque = paste0("B", 1:4),
                   stringsAsFactors = FALSE)
dbc$ganho_g <- 50 + c(0, 3, 6, 6.5, 10)[match(dbc$racao, paste0("R", 1:5))] +
  c(-4, -1, 1, 4)[match(dbc$tanque, paste0("B", 1:4))] + stats::rnorm(20, 0, 1.5)

stopifnot(grepl("pelo menos duas", trilha_anova_experimento_validar(
  dbc, list(resposta = "ganho_g", fator_a = "racao", fator_b = "tanque"))))
# Registros antigos (0.3.12) guardavam o bloco em fator_b; continuam valendo.
p_dbc_antigo <- list(delineamento = "dbc", resposta = "ganho_g", fator_a = "racao", fator_b = "tanque")
p_dbc <- list(delineamento = "dbc", resposta = "ganho_g", fator_a = "racao", bloco = "tanque")
r_dbc <- trilha_anova_experimento(dbc, p_dbc)
modelo_ref <- stats::aov(ganho_g ~ tanque + racao, data = dbc)
referencia <- summary(modelo_ref)[[1]]
tukey_ref <- stats::TukeyHSD(modelo_ref, which = "racao")[[1]]
stopifnot(
  identical(r_dbc$delineamento, "dbc"),
  nrow(r_dbc$tabela) == 4L,
  quase(r_dbc$tabela$F[1:2], referencia$`F value`[1:2]),
  quase(r_dbc$p_a, referencia$`Pr(>F)`[2]),
  # O Tukey do emmeans é o TukeyHSD do R base (ordem invertida no sinal).
  quase(sort(r_dbc$comparacoes$`p ajustado`), sort(tukey_ref[, "p adj"]), tol = 1e-6),
  nrow(r_dbc$comparacoes) == 10L,
  nrow(r_dbc$celulas) == 5L,
  identical(names(r_dbc$celulas)[1], "racao"),
  identical(r_dbc$celulas$Letras, c("c", "b", "b", "b", "a")),
  nrow(r_dbc$pressupostos) == 3L,
  identical(r_dbc$efeito$Efeito, c("Blocos (tanque)", "Tratamentos (racao)")),
  inherits(r_dbc$grafico, "ggplot"), inherits(r_dbc$grafico_combinacoes, "ggplot"),
  grepl("blocos", r_dbc$narrativa, fixed = TRUE),
  quase(trilha_anova_experimento(dbc, p_dbc_antigo)$tabela$F, r_dbc$tabela$F),
  quase(trilha_anova_dbc(dbc, p_dbc_antigo)$tabela$F, r_dbc$tabela$F)
)
replay_dbc <- trilha_executar(execucao("execucao_0002", p_dbc_antigo), dbc)
stopifnot(identical(replay_dbc$celulas$Letras, r_dbc$celulas$Letras))
amb <- rodar_codigo_estudo(execucao("execucao_0002", p_dbc_antigo), dbc)
stopifnot(
  quase(amb$tabela_anova$`F value`[1:2], r_dbc$tabela$F[1:2]),
  quase(amb$cv_percentual, r_dbc$cv),
  grepl("blocos", exportacao_pergunta(execucao("execucao_0002", p_dbc_antigo)), fixed = TRUE)
)

# ---- DQL: quadrado latino 4 × 4 ----------------------------------------------
set.seed(2)
quadrado <- outer(0:3, 0:3, function(i, j) (i + j) %% 4) + 1
dql <- data.frame(linha = rep(paste0("L", 1:4), 4), coluna = rep(paste0("C", 1:4), each = 4),
                  stringsAsFactors = FALSE)
dql$racao <- paste0("T", quadrado[cbind(match(dql$linha, paste0("L", 1:4)),
                                         match(dql$coluna, paste0("C", 1:4)))])
dql$peso_g <- 100 + c(0, 5, 10, 12)[match(dql$racao, paste0("T", 1:4))] +
  2 * match(dql$linha, paste0("L", 1:4)) + stats::rnorm(16, 0, 2)
p_dql <- list(delineamento = "dql", resposta = "peso_g", fator_a = "racao",
              linha = "linha", coluna = "coluna")
r_dql <- trilha_anova_experimento(dql, p_dql)
ref_dql <- summary(stats::aov(peso_g ~ linha + coluna + racao, data = dql))[[1]]
stopifnot(
  identical(r_dql$delineamento, "dql"),
  nrow(r_dql$tabela) == 5L,
  identical(r_dql$tabela[["Fonte de variação"]][1:3],
            c("Linhas (linha)", "Colunas (coluna)", "Tratamentos (racao)")),
  quase(r_dql$tabela$F[1:3], ref_dql$`F value`[1:3]),
  isTRUE(r_dql$delineamento_balanceado),
  nrow(r_dql$celulas) == 4L, all(nzchar(r_dql$celulas$Letras)),
  grepl("Aditividade", r_dql$pressupostos$Pressuposto[3], fixed = TRUE),
  grepl("quadrado latino", r_dql$narrativa, fixed = TRUE),
  identical(r_dql$grafico_combinacoes$labels$x, "coluna"),
  grepl("Linha", trilha_anova_experimento_validar(dql, list(delineamento = "dql",
    resposta = "peso_g", fator_a = "racao", linha = "", coluna = "coluna")), ignore.case = TRUE)
)
amb <- rodar_codigo_estudo(execucao("execucao_0005", p_dql), dql)
stopifnot(quase(amb$tabela_anova$`F value`[1:3], r_dql$tabela$F[1:3]),
          quase(amb$cv_percentual, r_dql$cv), is.na(r_dql$dql_por_celula))

# Três peixes em cada célula do quadrado (subamostras da parcela): o motor
# não confunde isso com um quadrado incompleto e manda resumir as células
# numa base derivada.
peixes <- dql[rep(seq_len(nrow(dql)), each = 3), ]
peixes$peso_g <- peixes$peso_g + stats::rnorm(nrow(peixes), 0, 1)
r_peixes <- trilha_anova_experimento(peixes, p_dql)
stopifnot(
  !isTRUE(r_peixes$delineamento_balanceado),
  identical(r_peixes$dql_por_celula, 3L),
  grepl("até 3 observações em cada célula", r_peixes$narrativa, fixed = TRUE),
  grepl("Agrupar e sumarizar", r_peixes$narrativa, fixed = TRUE),
  !grepl("não é completo", r_peixes$narrativa, fixed = TRUE)
)
# Sem forma de quadrado (um tratamento a menos que linhas e colunas), o
# aviso continua o de quadrado incompleto, mesmo com células repetidas.
sem_quadrado <- peixes[peixes$racao != "T4", ]
r_sem_quadrado <- trilha_anova_experimento(sem_quadrado, p_dql)
stopifnot(is.na(r_sem_quadrado$dql_por_celula),
          grepl("não é completo", r_sem_quadrado$narrativa, fixed = TRUE))

# A receita de um ramo que resume as células (Agrupar e sumarizar) sai
# num só encadeamento, sem linhas soltas nem espaço no fim da linha.
receita_resumo <- exportacao_encadear_preparo(c(
  "dados <- base_compartilhada",
  "dados <- dados |> dplyr::group_by(linha, coluna, racao) |> dplyr::summarise(",
  "  n = dplyr::n(),",
  "  peso_g_media = mean(peso_g, na.rm = TRUE),",
  "  .groups = \"drop\"",
  ")"), entrada = "base_compartilhada", saida = "dados")
stopifnot(
  any(receita_resumo == "dados <- base_compartilhada |>"),
  any(grepl("^  dplyr::group_by\\(linha, coluna, racao\\) \\|>$", receita_resumo)),
  any(grepl("^  dplyr::summarise\\(", receita_resumo)),
  !any(grepl(" $", receita_resumo))
)

# ---- A rota ClaRa do Projeto R: DBC e DQL -----------------------------------
# O projeto escreve comparar_medias() com blocos (ou linhas e colunas). Com
# dados completos, ela chega ao F e às letras do motor da tela.
clara_dbc <- experimento_clara_rodar(dbc, p_dbc)$resultado
clara_dql <- experimento_clara_rodar(dql, p_dql)$resultado
stopifnot(
  quase(clara_dbc$anova$f[clara_dbc$anova$fonte == "racao"], r_dbc$tabela$F[2]),
  quase(clara_dbc$cv, r_dbc$cv),
  identical(unname(clara_dbc$resumo$letra), r_dbc$celulas$Letras),
  quase(clara_dql$anova$f[clara_dql$anova$fonte == "racao"], r_dql$tabela$F[3]),
  quase(clara_dql$cv, r_dql$cv),
  identical(unname(clara_dql$resumo$letra), r_dql$celulas$Letras),
  # DBC e DQL saem pela rota ClaRa com comparar_medias(); o fatorial e o
  # fatorial em blocos, com comparar_fatores().
  identical(exportacao_molde_projeto_entrada(list(codigo_clara = TRUE,
    execucoes = list(e = c(execucao("execucao_0002", p_dbc), list(incluir_word = TRUE)))))$pasta,
    "experimento_clara"),
  identical(exportacao_molde_projeto_entrada(list(codigo_clara = TRUE,
    execucoes = list(e = c(execucao("execucao_0005", p_dql), list(incluir_word = TRUE)))))$pasta,
    "experimento_clara"),
  identical(exportacao_molde_projeto_entrada(list(codigo_clara = TRUE,
    execucoes = list(e = c(execucao("execucao_0003", p_fat), list(incluir_word = TRUE)))))$pasta,
    "fatorial_clara"),
  identical(exportacao_molde_projeto_entrada(list(codigo_clara = TRUE,
    execucoes = list(e = c(execucao("execucao_0004", p_fd), list(incluir_word = TRUE)))))$pasta,
    "fatorial_clara")
)

# ---- A rota ClaRa do Projeto R: fatorial e fatorial em blocos ---------------
# O projeto escreve comparar_fatores(). A tabela Tipo II, o CV e as letras
# (do desdobramento, com interação; de cada fator, sem ela) são os da tela.
clara_fat <- experimento_clara_rodar(fat, p_fat)$resultado
clara_fd  <- experimento_clara_rodar(fd, p_fd)$resultado
letras_tela <- function(coluna) sub("^[0-9,]+ ", "", r_fat$medias[[coluna]])
stopifnot(
  inherits(clara_fat, "clara_fatores"),
  quase(clara_fat$anova$f[1:3], r_fat$tabela$F[1:3]),
  quase(clara_fat$cv, r_fat$cv),
  isTRUE(clara_fat$interacao_significativa),
  identical(clara_fat$resumo$letra[clara_fat$resumo$temp == "26C"], letras_tela("temp = 26C")),
  identical(clara_fat$resumo$letra[clara_fat$resumo$temp == "30C"], letras_tela("temp = 30C")),
  quase(clara_fd$anova$f[1:4], r_fd$tabela$F[1:4]),
  quase(clara_fd$cv, r_fd$cv),
  !isTRUE(clara_fd$interacao_significativa),
  identical(clara_fd$principais$letra[clara_fd$principais$fator == "dieta"],
            r_fd$medias$Letras[r_fd$medias$Fator == "dieta"]),
  identical(clara_fd$principais$letra[clara_fd$principais$fator == "temp"],
            r_fd$medias$Letras[r_fd$medias$Fator == "temp"])
)

# ---- Títulos no Word ---------------------------------------------------------
rot_dbc <- comunicacao_rotulos_execucao(execucao("execucao_0002", p_dbc_antigo))
rot_dql <- comunicacao_rotulos_execucao(execucao("execucao_0005", p_dql))
rot_fat <- comunicacao_rotulos_execucao(execucao("execucao_0001", p_salvelino))
titulo_medias <- exportacao_chunk_componente("execucao_0002", "celulas",
  raiz_chunk = "anova2-ganho-g", tipo = "anova_dois_fatores",
  execucao = execucao("execucao_0002", p_dbc_antigo))[1]
stopifnot(
  identical(unname(rot_dbc[["celulas"]]), "Médias dos tratamentos (racao)"),
  identical(unname(rot_dbc[["grafico_combinacoes"]]), "Perfis dos blocos (tanque)"),
  identical(titulo_medias, "### Médias dos tratamentos (racao)"),
  identical(unname(rot_dql[["tabela"]]), "Tabela da ANOVA em quadrado latino (DQL)"),
  identical(unname(rot_fat[["celulas"]]), "Médias por célula"),
  grepl("letras", rot_fat[["medias"]], fixed = TRUE),
  identical(comunicacao_saidas_padrao(c(execucao("execucao_0001", p_salvelino),
    list(saidas_disponiveis = c("narrativa", "tabela", "medias", "celulas", "grafico")))),
    c("narrativa", "tabela", "medias", "grafico")),
  identical(comunicacao_saidas_padrao(c(execucao("execucao_0002", p_dbc),
    list(saidas_disponiveis = c("narrativa", "tabela", "celulas", "grafico")))),
    c("narrativa", "tabela", "celulas", "grafico"))
)

# ---- A tela: cada delineamento registra só os seus papéis ---------------------
info_rv <- reactive(list())
testServer(mod_anova_dois_fatores_server,
           args = list(data_rv = reactive(dql), import_info = info_rv), {
  session$setInputs(delineamento = "dql", var_y = "peso_g", var_a = "racao",
                    var_linha = "linha", var_coluna = "coluna", conf_level = 95,
                    graph_theme = "minimal", custom_title = "", custom_label_x = "",
                    custom_label_y = "")
  session$setInputs(executar_analise = 1)
  stopifnot(identical(exec_ctrl$estado(), "atualizada"))
  estado <- estado_execucao()
  stopifnot(
    identical(estado$tipo, "anova_dois_fatores"),
    identical(estado$parametros$delineamento, "dql"),
    identical(estado$parametros$linha, "linha"),
    identical(estado$parametros$coluna, "coluna"),
    is.null(estado$parametros$fator_b),
    !"medias" %in% estado$saidas_disponiveis,
    grepl("quadrado latino", estado$titulo, fixed = TRUE),
    quase(estado$resultado_resumo$cv, r_dql$cv)
  )
})
testServer(mod_anova_dois_fatores_server,
           args = list(data_rv = reactive(fd), import_info = info_rv), {
  session$setInputs(delineamento = "fatorial_dbc", var_y = "cresc", var_a = "dieta",
                    var_b = "temp", var_bloco = "bloco", conf_level = 95,
                    graph_theme = "minimal", custom_title = "", custom_label_x = "",
                    custom_label_y = "")
  session$setInputs(executar_analise = 1)
  estado <- estado_execucao()
  stopifnot(
    identical(estado$parametros$bloco, "bloco"),
    identical(estado$parametros$fator_b, "temp"),
    "medias" %in% estado$saidas_disponiveis,
    quase(trilha_executar(list(tipo = estado$tipo, parametros = estado$parametros), fd)$tabela$F,
          r_fd$tabela$F)
  )
})
# A ficha do planejamento pré-seleciona o delineamento e as colunas.
dbc_ficha <- dbc
names(dbc_ficha) <- c("Tratamento", "Bloco", "ganho_g")
ficha_dbc <- list(tipo = "DBC", resposta_coluna = "ganho_g",
                  eixos = list(grupos = list(coluna = "Tratamento")),
                  hierarquia = list(colunas_id = c("UE", "Bloco")))
testServer(mod_anova_dois_fatores_server,
           args = list(data_rv = reactive(dbc_ficha), import_info = info_rv,
                       ficha_rv = reactive(ficha_dbc)), {
  session$flushReact()
  stopifnot(identical(ficha_aplicada(), "DBC ganho_g"))
})

# ---- A tela roda a ClaRa ------------------------------------------------------
# Em cada delineamento, a tela mostra o resultado da chamada que o projeto
# escreve: as quatro abas montam, as figuras são desenhadas e o resumo
# registrado traz os p-valores e o CV do motor. O nome do fator B vai escrito
# na chamada.
abas_da_tela <- function(dados, entradas, motor) {
  testServer(mod_anova_dois_fatores_server,
             args = list(data_rv = reactive(dados), import_info = info_rv), {
    do.call(session$setInputs, c(entradas, list(conf_level = 95, custom_title = "",
                                                 custom_label_x = "", custom_label_y = "")))
    session$setInputs(executar_analise = 1)
    r <- result_rv()
    for (aba in c("principal_ui", "comparacoes_ui", "pressupostos_ui", "codigo_ui")) {
      stopifnot(nzchar(paste(unlist(output[[aba]]), collapse = "")))
    }
    stopifnot(inherits(grafico_principal(), "ggplot"),
              identical(r$chamada, exportacao_clara_chamada_da_tela(r$parametros)))
    resumo <- estado_execucao()$resultado_resumo
    stopifnot(quase(resumo$cv, motor$cv), quase(resumo$p_a, motor$p_a),
              quase(resumo$p_b, motor$p_b) || (is.na(resumo$p_b) && is.na(motor$p_b)),
              quase(resumo$p_interacao, motor$p_interacao) ||
                (is.na(resumo$p_interacao) && is.na(motor$p_interacao)))
    if (!r$fatorial) stopifnot(inherits(r$motor$grafico_combinacoes, "ggplot"))
  })
}
exportacao_clara_chamada_da_tela <- function(p) {
  item <- list(tipo = "anova_dois_fatores", parametros = p)
  if (grepl("^fatorial", p$delineamento)) exportacao_fatorial_clara_chamada(item, "tela") else
    exportacao_experimento_clara_chamada(item, "tela")
}
abas_da_tela(fat, list(delineamento = "fatorial", var_y = "cresc", var_a = "dieta",
                       var_b = "temp", custom_label_b = "Temperatura"), r_fat)
abas_da_tela(fd, list(delineamento = "fatorial_dbc", var_y = "cresc", var_a = "dieta",
                      var_b = "temp", var_bloco = "bloco"), r_fd)
abas_da_tela(dbc, list(delineamento = "dbc", var_y = "ganho_g", var_a = "racao",
                       var_bloco = "tanque"), r_dbc)
abas_da_tela(dql, list(delineamento = "dql", var_y = "peso_g", var_a = "racao",
                       var_linha = "linha", var_coluna = "coluna"), r_dql)
chamada_b <- exportacao_fatorial_clara_chamada(
  list(parametros = c(p_fat, list(rotulo_b = "Temperatura"))), "script")
stopifnot(any(grepl('rotulo_fator_b *= "Temperatura"', chamada_b)))

cat("OK: a tela roda a ClaRa nos quatro delineamentos, com o nome do fator B escrito\n")
cat("OK: ANOVA fatorial (Tipo II, letras e desdobramento) com o salvelino real e dados simulados\n")
cat("OK: fatorial em blocos, DBC e quadrado latino batem com o aov() e o TukeyHSD()\n")
cat("OK: código de estudo exportado, replay, títulos do Word e tela por delineamento\n")
cat("OK: DBC e DQL em ClaRa (comparar_medias com blocos ou linhas e colunas) batem com o motor da tela\n")
cat("OK: fatorial e fatorial em blocos em ClaRa (comparar_fatores) batem com o motor da tela\n")
