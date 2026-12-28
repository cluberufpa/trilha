# Testes de replay, QMD pedagógico e exportação da ANOVA — V16
# Executar a partir de inst/app.

source("app.R", local = TRUE)
# As funcoes de analise agora vivem no pacote. Este helper usa a versao
# instalada quando ela existe e, senao, carrega os arquivos de R/ direto do
# codigo-fonte - assim o teste roda antes e depois de instalar.
source(file.path("tests", "carregar_trilha.R"), chdir = FALSE)
source("tests/apoio_contas_r_comum.R", encoding = "UTF-8")

quase_igual <- function(x, y, tol = 1e-6) {
  isTRUE(is.finite(x) && is.finite(y) && abs(x - y) <= tol)
}

dados <- data.frame(
  id = seq_len(12),
  profundidade_m = c(10, 12, 11, 20, 22, 21, 30, 33, 31, 15, 16, 14),
  comprimento_cm = c(20, 22, 21, 25, 27, 26, 31, 33, 32, 18, 19, 17),
  peso_g = c(80, 95, 88, 150, 172, 161, 260, 305, 282, 110, 121, 102),
  especie = rep(c("bagre", "corvina", "pargo", "sardinha"), each = 3),
  stringsAsFactors = FALSE
)

parametros_anova <- list(
  resposta = "profundidade_m", fator = "especie",
  nivel_confianca = 0.95, ajuste_comparacoes = "tukey",
  tema = "classic", titulo_grafico = "",
  rotulo_x = "Espécie", rotulo_y = "Profundidade (m)"
)

# =============================================================================
# 1. trilha_executar() reconhece anova_um_fator
# =============================================================================
execucao_replay <- list(
  id = "execucao_0001", tipo = "anova_um_fator",
  titulo = "Profundidade de captura entre espécies",
  parametros = parametros_anova
)
replay <- trilha_executar(execucao_replay, dados)

stopifnot(
  inherits(replay, "resultado_trilha"),
  inherits(replay$objeto, "aov"),
  is.character(replay$narrativa), nzchar(replay$narrativa),
  is.data.frame(replay$descritivos), nrow(replay$descritivos) == 4L,
  is.data.frame(replay$tabela), nrow(replay$tabela) == 3L,
  is.data.frame(replay$comparacoes), nrow(replay$comparacoes) == choose(4L, 2L),
  inherits(replay$grafico, "ggplot"),
  is.data.frame(replay$pressupostos), nrow(replay$pressupostos) == 3L,
  is.data.frame(replay$diagnosticos),
  is.character(replay$console), length(replay$console) > 0L,
  !any(grepl(paste("H0", "aceita"), replay$narrativa, fixed = TRUE)),
  identical(replay$grafico$labels$title, "profundidade_m por especie"),
  identical(replay$grafico$labels$x, "Espécie"),
  identical(replay$grafico$labels$y, "Profundidade (m)"),
  inherits(replay$grafico$theme$panel.grid, "element_blank")
)

# Os nomes dos componentes coincidem com as saídas declaradas pelo módulo.
saidas_modulo <- c("narrativa", "descritivos", "tabela", "comparacoes",
                   "grafico", "pressupostos", "diagnosticos")
stopifnot(all(saidas_modulo %in% names(replay)))

# =============================================================================
# 2. O motor dá os números do aov() e a narrativa remete às tabelas
# =============================================================================
certo <- summary(stats::aov(profundidade_m ~ especie, data = dados))[[1]]
sq <- certo[["Sum Sq"]]; gl <- certo[["Df"]]; qm_erro <- certo[["Mean Sq"]][2]
f_replay <- suppressWarnings(as.numeric(replay$tabela[["F"]][1]))
p_replay <- suppressWarnings(as.numeric(replay$tabela[["p-valor"]][1]))
indicador <- function(tabela, padrao) {
  tabela$Valor[grepl(padrao, tabela$Indicador, fixed = TRUE)][1]
}
eta_replay <- indicador(replay$diagnosticos, "Eta quadrado")
omega_replay <- indicador(replay$diagnosticos, "mega quadrado")

stopifnot(
  grepl("resumo por grupo", replay$narrativa, fixed = TRUE),
  grepl("tabela de pressupostos", replay$narrativa, fixed = TRUE),
  grepl("convenção de Cohen", replay$narrativa, fixed = TRUE),
  !grepl("Shapiro", replay$narrativa, fixed = TRUE),
  grepl("Escolha explícita: ANOVA clássica com Tukey", replay$narrativa, fixed = TRUE),
  !grepl("média = ", replay$narrativa, fixed = TRUE),
  grepl(sprintf("F(%d; %d)", as.integer(gl[1]), as.integer(gl[2])), replay$narrativa, fixed = TRUE),
  quase_igual(f_replay, certo[["F value"]][1], 1e-8),
  quase_igual(p_replay, certo[["Pr(>F)"]][1], 1e-10),
  quase_igual(eta_replay, sq[1] / sum(sq), 1e-10),
  quase_igual(omega_replay, (sq[1] - gl[1] * qm_erro) / (sum(sq) + qm_erro), 1e-10),
  indicador(replay$diagnosticos, "n analisado") == nrow(dados),
  identical(as.character(replay$descritivos$Grupo), sort(unique(as.character(dados$especie))))
)

# O replay usa somente os parâmetros congelados: trocar a resposta muda o resultado.
execucao_outra <- execucao_replay
execucao_outra$parametros$resposta <- "comprimento_cm"
replay_outra <- trilha_executar(execucao_outra, dados)
stopifnot(!quase_igual(
  suppressWarnings(as.numeric(replay_outra$tabela[["F"]][1])), f_replay, 1e-8
))

# Casos incompletos são removidos e informados
dados_na <- dados
dados_na$profundidade_m[c(1, 5)] <- NA
replay_na <- trilha_executar(execucao_replay, dados_na)
stopifnot(
  indicador(replay_na$diagnosticos, "n analisado") == 10,
  indicador(replay_na$diagnosticos, "Casos exclu") == 2
)

# Validações do replay
stopifnot(
  inherits(tryCatch(trilha_executar(execucao_replay, dados[c("especie")]),
                    error = function(e) e), "error"),
  inherits(tryCatch(trilha_anova(dados, list(resposta = "especie", fator = "especie")),
                    error = function(e) e), "error")
)

cat("OK: ANOVA reproduzida por trilha_executar(), que os projetos já exportados usam.\n")
