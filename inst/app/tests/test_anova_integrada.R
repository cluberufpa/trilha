# Testes do núcleo canônico e do estado Shiny da ANOVA — V16
# Executar a partir de inst/app.

source("app.R", encoding = "UTF-8")

quase_igual <- function(x, y, tol = 1e-3) {
  isTRUE(is.finite(x) && is.finite(y) && abs(x - y) <= tol)
}

# =============================================================================
# 1. Validação da configuração
# =============================================================================
dados_base <- data.frame(
  profundidade_m = c(10, 12, 11, 20, 22, 21, 30, 33, 31, 15, 16, 14),
  especie = rep(c("bagre", "corvina", "pargo", "sardinha"), each = 3),
  rotulo = rep(c("a", "b", "c", "d"), each = 3),
  stringsAsFactors = FALSE
)

stopifnot(is.null(anova_validar_entrada(dados_base, "profundidade_m", "especie")))

# Coluna inexistente
stopifnot(grepl("não contém", anova_validar_entrada(dados_base, "profundidade_m", "local"), fixed = TRUE))
# Resposta não numérica
stopifnot(grepl("precisa ser numérica", anova_validar_entrada(dados_base, "especie", "rotulo"), fixed = TRUE))
# Resposta e fator iguais
stopifnot(grepl("variáveis diferentes", anova_validar_entrada(dados_base, "especie", "especie"), fixed = TRUE))
# Fator com um único nível
dados_um_nivel <- dados_base[dados_base$especie == "bagre", ]
stopifnot(grepl("pelo menos dois grupos", anova_validar_entrada(dados_um_nivel, "profundidade_m", "especie"), fixed = TRUE))
# Grupo com uma só observação
dados_grupo_minimo <- rbind(
  dados_base[dados_base$especie %in% c("bagre", "corvina"), ],
  data.frame(profundidade_m = 40, especie = "pescada", rotulo = "e", stringsAsFactors = FALSE)
)
stopifnot(grepl("menos de duas observações",
                anova_validar_entrada(dados_grupo_minimo, "profundidade_m", "especie"), fixed = TRUE))

# =============================================================================
# 5. Benchmarks do dataset de homologação
# =============================================================================
arquivo_treino <- file.path("dados", "Treino-Transformacoes.xlsx")
if (file.exists(arquivo_treino) && requireNamespace("readxl", quietly = TRUE)) {
  bruto <- as.data.frame(readxl::read_excel(arquivo_treino, sheet = "biometria"))
  # Base Compartilhada: padronizar texto de especie/local e remover duplicatas.
  arrumar_texto <- function(x) tolower(gsub("\\s+", " ", trimws(as.character(x))))
  bruto$especie <- arrumar_texto(bruto$especie)
  bruto$local <- arrumar_texto(bruto$local)
  compartilhada <- bruto[!duplicated(bruto), , drop = FALSE]
  # Base Derivada A: remover linhas com NA em profundidade_m.
  base_anova <- compartilhada[!is.na(compartilhada$profundidade_m), , drop = FALSE]

  # Os números da tela, pela ClaRa, com o aov() do R ao lado.
  rb <- anova_clara_rodar(base_anova, list(resposta = "profundidade_m", fator = "especie",
                                           nivel_confianca = .95, metodo = "classica"))$resultado
  medias <- stats::setNames(rb$resumo$media, as.character(rb$resumo$especie))
  certo <- summary(stats::aov(profundidade_m ~ especie, base_anova))[[1]]
  stopifnot(
    nrow(compartilhada) == 68L, rb$amostra$usadas == 68L, length(medias) == 5L,
    quase_igual(rb$anova$f[1], 2.831, 0.01), quase_igual(rb$anova$f[1], certo[["F value"]][1], 1e-8),
    quase_igual(rb$anova$p[1], 0.0318, 0.001),
    quase_igual(medias[["corvina"]], 19.7, 0.1), quase_igual(medias[["pescada amarela"]], 29.9, 0.1),
    quase_igual(min(rb$pares$p_ajustado), 0.0300, 0.005)
  )

  # Base Derivada B — gráficos: corvina com comprimento e peso completos.
  base_graficos <- compartilhada[
    compartilhada$especie == "corvina" &
      !is.na(compartilhada$comprimento_cm) &
      !is.na(compartilhada$peso_g), , drop = FALSE
  ]
  stopifnot(
    nrow(base_graficos) == 19L,
    quase_igual(min(base_graficos$comprimento_cm), 13.4, 0.05),
    quase_igual(max(base_graficos$comprimento_cm), 33.1, 0.05),
    quase_igual(min(base_graficos$peso_g), 33, 0.5),
    quase_igual(max(base_graficos$peso_g), 340, 0.5)
  )
  cat("[OK] Benchmarks do Treino-Transformacoes.xlsx conferem.\n")
} else {
  cat("[AVISO] Treino-Transformacoes.xlsx indisponível: benchmarks não verificados.\n")
}

# =============================================================================
# 6. Estado Shiny: execução explícita e pendência
# =============================================================================
dados_shiny <- data.frame(
  profundidade_m = c(10, 12, 11, 20, 22, 21, 30, 33, 31, 15, 16, 14),
  cpue = c(1, 2, 1.5, 3, 3.4, 2.8, 5, 5.2, 4.8, 2, 2.2, 1.9),
  especie = rep(c("bagre", "corvina", "pargo", "sardinha"), each = 3),
  stringsAsFactors = FALSE
)
dados_rv <- reactive(dados_shiny)
info_rv <- reactive(list(
  source = "local", file_name = "teste.xlsx", excel_sheet = "biometria",
  csv_header = TRUE, csv_sep = ",", csv_dec = "."
))

testServer(mod_anova_server, args = list(data_rv = dados_rv, import_info = info_rv), {
  session$setInputs(
    var_y = "profundidade_m", var_x = "especie", conf_level = 95,
    graph_theme = "minimal", custom_title = "", custom_label_x = "",
    custom_label_y = ""
  )
  # Configurar não executa.
  stopifnot(identical(exec_ctrl$estado(), "aguardando"))

  session$setInputs(executar_analise = 1)
  stopifnot(identical(exec_ctrl$estado(), "atualizada"))

  estado <- estado_execucao()
  stopifnot(
    identical(estado$analise_id, "anova"),
    identical(estado$tipo, "anova_um_fator"),
    identical(estado$parametros$resposta, "profundidade_m"),
    identical(estado$parametros$fator, "especie"),
    identical(estado$parametros$ajuste_comparacoes, "tukey"),
    quase_igual(estado$parametros$nivel_confianca, 0.95),
    all(c("narrativa", "descritivos", "tabela", "comparacoes", "grafico",
          "pressupostos", "diagnosticos") %in% estado$saidas_disponiveis),
    !("console" %in% estado$saidas_disponiveis),
    estado$resultado_resumo$n == 12L,
    estado$resultado_resumo$grupos == 4L,
    estado$resultado_resumo$gl_1 == 3L,
    estado$resultado_resumo$gl_2 == 8L,
    is.finite(estado$resultado_resumo$f),
    is.finite(estado$resultado_resumo$p),
    is.finite(estado$resultado_resumo$eta2)
  )
  # Todas as saídas declaradas são aceitas pelo registro central.
  stopifnot(isTRUE(execucoes_validar_estado(estado)))

  # A tela rodou a chamada da ClaRa que o Projeto R vai escrever, a partir
  # do estado registrado; o método automático ficou escrito na chamada.
  stopifnot(
    identical(result_rv()$chamada,
              exportacao_anova_clara_chamada(list(parametros = estado$parametros), "tela")),
    is.element(estado$parametros$metodo_usado, c("classica", "welch")),
    inherits(result_rv()$resultado, "clara_medias")
  )
  # As quatro abas se montam sem erro.
  for (aba in c("principal_ui", "tukey_ui", "pressupostos_ui", "codigo_ui")) {
    stopifnot(nzchar(as.character(output[[aba]]$html)))
  }

  # Mudar Y deixa pendente.
  session$setInputs(var_y = "cpue")
  stopifnot(identical(exec_ctrl$estado(), "pendente"))
  session$setInputs(executar_analise = 2)
  stopifnot(
    identical(exec_ctrl$estado(), "atualizada"),
    identical(estado_execucao()$parametros$resposta, "cpue")
  )

  # Mudar X deixa pendente.
  session$setInputs(var_x = "profundidade_m")
  stopifnot(identical(exec_ctrl$estado(), "pendente"))
  session$setInputs(var_x = "especie")
  session$setInputs(executar_analise = 3)
  stopifnot(identical(exec_ctrl$estado(), "atualizada"))

  # Mudar o nível de confiança deixa pendente.
  session$setInputs(conf_level = 99)
  stopifnot(identical(exec_ctrl$estado(), "pendente"))
})

# Mudar a base deixa a execução pendente.
base_shiny_rv <- reactiveVal(dados_shiny)
testServer(mod_anova_server, args = list(data_rv = base_shiny_rv, import_info = info_rv), {
  session$setInputs(
    var_y = "profundidade_m", var_x = "especie", conf_level = 95,
    graph_theme = "minimal", custom_title = "", custom_label_x = "",
    custom_label_y = ""
  )
  session$setInputs(executar_analise = 1)
  stopifnot(identical(exec_ctrl$estado(), "atualizada"))
  base_shiny_rv(dados_shiny[dados_shiny$especie != "sardinha", , drop = FALSE])
  session$flushReact()
  stopifnot(identical(exec_ctrl$estado(), "pendente"))
})

# Configuração inválida não produz estado registrável.
dados_invalidos <- data.frame(
  profundidade_m = c(10, 12, 11),
  especie = rep("bagre", 3),
  stringsAsFactors = FALSE
)
testServer(
  mod_anova_server,
  args = list(data_rv = reactive(dados_invalidos), import_info = info_rv),
  {
    session$setInputs(
      var_y = "profundidade_m", var_x = "especie", conf_level = 95,
      graph_theme = "minimal", custom_title = "", custom_label_x = "",
      custom_label_y = ""
    )
    session$setInputs(executar_analise = 1)
    stopifnot(!identical(exec_ctrl$estado(), "atualizada"))
    registravel <- tryCatch({ estado_execucao(); TRUE }, error = function(e) FALSE)
    stopifnot(!isTRUE(registravel))
  }
)

# =============================================================================
# 7. Registro central aceita a ANOVA e vincula a base derivada
# =============================================================================
estado_anova <- list(
  analise_id = "anova",
  tipo = "anova_um_fator",
  titulo = "Profundidade de captura entre espécies",
  parametros = list(
    resposta = "profundidade_m", fator = "especie",
    nivel_confianca = 0.95, ajuste_comparacoes = "tukey"
  ),
  saidas_disponiveis = c("narrativa", "descritivos", "tabela", "comparacoes",
                         "grafico", "pressupostos", "diagnosticos"),
  resultado_resumo = list(n = 68L, grupos = 5L, f = 2.831, gl_1 = 4L, gl_2 = 63L, p = 0.0318)
)
contexto_derivada <- list(
  base_id = "base_0001", base_objeto = "base_anova_profundidade_especie",
  nome_amigavel = "Profundidade de captura por espécie", base_tipo = "derivada",
  derivada = TRUE, finalidade = "anova", versao_receita = 2L
)
execucao <- execucoes_criar("execucao_0001", estado_anova, contexto_derivada, 7L)
stopifnot(
  identical(execucao$tipo, "anova_um_fator"),
  identical(execucao$base_objeto, "base_anova_profundidade_especie"),
  identical(execucao$base_tipo, "derivada"),
  identical(execucao$base_finalidade, "anova"),
  all(c("descritivos", "comparacoes") %in% execucao$saidas_disponiveis),
  "anova" %in% bases_finalidades,
  all(c("descritivos", "comparacoes") %in% names(comunicacao_rotulos_saidas))
)

estado_editorial <- comunicacao_sincronizar(comunicacao_estado_vazio(), list(execucao_0001 = execucao))
estado_editorial <- comunicacao_definir_item(
  estado_editorial, "execucao_0001",
  saidas_selecionadas = execucao$saidas_disponiveis,
  saidas_disponiveis = execucao$saidas_disponiveis
)
stopifnot(
  length(estado_editorial$itens$execucao_0001$saidas_selecionadas) == 7L,
  identical(unname(comunicacao_rotulos_saidas[["descritivos"]]), "Resumo por grupo"),
  identical(unname(comunicacao_rotulos_saidas[["comparacoes"]]), "Comparações múltiplas")
)

cat("OK: ANOVA integrada — núcleo, validações, benchmarks e estado Shiny\n")
