# Execute de inst/app. A tela da ANCOVA roda a ClaRa: a chamada que ela
# avalia é a que o Projeto R escreve (comparar_medias() com covariavel), os
# números batem com o car::Anova() Tipo II e com o emmeans, as abas se
# montam sem erro e a ANCOVA sai pela rota ClaRa do projeto.
source("app.R", encoding = "UTF-8")

tilapias <- data.frame(
  racao        = rep(c("R1", "R2", "R3"), each = 6),
  peso_inicial = c(10.2, 11.5, 12.1, 9.8, 13.0, 11.1,
                   12.4, 10.9, 9.5, 13.3, 11.8, 10.4,
                   11.0, 12.7, 10.1, 9.9, 13.5, 12.2),
  peso_final   = c(41.3, 44.0, 45.9, 40.1, 47.2, 43.4,
                   49.8, 46.2, 43.7, 52.4, 48.9, 45.8,
                   42.9, 47.1, 41.0, 40.8, 49.0, 46.1)
)
info_rv <- reactive(list(source = "upload", filename = "tilapias.xlsx"))

modelo <- lm(peso_final ~ peso_inicial + racao, data = tilapias)
tipo2 <- car::Anova(modelo, type = 2)
ajustadas <- as.data.frame(emmeans::emmeans(
  modelo, "racao", at = list(peso_inicial = mean(tilapias$peso_inicial))))

testServer(mod_ancova_server, args = list(data_rv = reactive(tilapias), import_info = info_rv), {
  session$setInputs(var_y = "peso_final", var_fator = "racao", var_cov = "peso_inicial",
                    rotulo_y = "Peso final (g)", rotulo_grupos = "Ração",
                    rotulo_cov = "Peso inicial (g)", retas_livres = FALSE)
  session$setInputs(executar_analise = 1)
  r <- resultado_rv()
  estado <- estado_execucao()
  item <- list(tipo = "ancova", parametros = estado$parametros)
  anova <- r$resultado$anova
  stopifnot(
    identical(exec_ctrl$estado(), "atualizada"),
    inherits(r$resultado, "clara_ancova"),
    # A chamada da tela é a que o estado registrado escreve no projeto.
    identical(r$chamada, exportacao_ancova_clara_chamada(item, "tela")),
    isTRUE(all.equal(anova$f[anova$fonte == "racao"], tipo2["racao", "F value"])),
    isTRUE(all.equal(anova$f[anova$fonte == "peso_inicial"], tipo2["peso_inicial", "F value"])),
    isTRUE(all.equal(unname(r$resultado$resumo$media_ajustada), ajustadas$emmean)),
    isTRUE(all.equal(estado$resultado_resumo$p_valor, tipo2["racao", "Pr(>F)"])),
    identical(estado$tipo, "ancova"),
    identical(estado$parametros$covariavel, "peso_inicial"),
    identical(estado$resultado_resumo$grupos, 3L)
  )
  html <- as.character(output$clara_ui$html)
  stopifnot(grepl("Médias observadas e ajustadas", html, fixed = TRUE),
            grepl("Paralelismo das retas", html, fixed = TRUE))
  invisible(output$grafico)
  session$setInputs(retas_livres = TRUE)
  invisible(output$grafico)
  invisible(output$residuos)
  invisible(output$qq)
  invisible(parse(text = codigo()))
})

# Covariável de texto: a tela explica antes de chamar a ClaRa.
com_texto <- transform(tilapias, peso_inicial = as.character(peso_inicial))
testServer(mod_ancova_server, args = list(data_rv = reactive(com_texto), import_info = info_rv), {
  session$setInputs(var_y = "peso_final", var_fator = "racao", var_cov = "peso_inicial")
  session$setInputs(executar_analise = 1)
  mensagem <- tryCatch({ resultado_rv(); "" }, error = function(e) conditionMessage(e))
  stopifnot(grepl("covariável precisa ser numérica", mensagem, fixed = TRUE))
})

# A ANCOVA sai pela rota ClaRa e passa na validação do manifesto; com a
# ClaRa desligada, não há rota para ela.
manifesto <- list(secoes_globais = list(), execucoes = list(e = list(
  tipo = "ancova", incluir_word = TRUE, estado_dependencia = "Atualizada",
  saidas_word = c("narrativa", "tabela"),
  parametros = list(resposta = "peso_final", fator = "racao", covariavel = "peso_inicial",
                    nivel_confianca = .95))))
stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, "ancova_clara"),
          exportacao_validar_manifesto(manifesto)$ok)
manifesto$codigo_clara <- FALSE
stopifnot(is.null(exportacao_molde_projeto_entrada(manifesto)))

cat("OK: tela da ANCOVA com a ClaRa (comparar_medias com covariavel) e rota do projeto.\n")
