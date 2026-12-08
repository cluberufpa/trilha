# Executar da raiz de TRILHA. O texto livre acompanha o plano somente quando ativo.
library(shiny)
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/ficha_planejamento.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")

testServer(mod_planejamento_observacional_server,
  args = list(tipo = "transversal_comparativo", ficha_destino_rv = NULL), {
    descricao <- "Lagoas permanentes e temporárias na mesma bacia."
    session$setInputs(tipo_transversal = "um_fator", contexto_ambiental = TRUE,
      comparacao_ambiental = "outro", comparacao_ambiental_outro = descricao,
      fator_nome = "habitat", fator_niveis = "Permanente, Temporária", n_uas = 2,
      uas_grupo_1 = 2, uas_grupo_2 = 3, tipo_unidade = "agua", unidade_item = "amostra de água",
      n_vars_resposta = 1, var_nome_1 = "temperatura", var_unidade_1 = "°C")
    session$flushReact()
    stopifnot(identical(comparacao_ambiental_efetiva(), "outro"),
      grepl(descricao, alcance_comparacao(), fixed = TRUE),
      grepl(descricao, texto_metodologia_artigo_str(), fixed = TRUE),
      any(grepl(descricao, orientacoes_contexto()$orientacao, fixed = TRUE)),
      identical(ficha()$hierarquia$comparacao_ambiental$descricao, descricao))
    session$setInputs(comparacao_ambiental = "especificos")
    session$flushReact()
    stopifnot(!grepl(descricao, alcance_comparacao(), fixed = TRUE),
      is.null(ficha()$hierarquia$comparacao_ambiental$descricao))
    session$setInputs(comparacao_ambiental = "outro", contexto_ambiental = FALSE)
    session$flushReact()
    stopifnot(identical(comparacao_ambiental_efetiva(), "na"),
      !grepl(descricao, texto_metodologia_artigo_str(), fixed = TRUE),
      is.null(ficha()$hierarquia$comparacao_ambiental))
    session$setInputs(contexto_ambiental = TRUE)
    session$flushReact()
    stopifnot(grepl(descricao, alcance_comparacao(), fixed = TRUE))
    session$setInputs(comparacao_ambiental_outro = " ")
    session$flushReact()
    stopifnot(grepl("A definir.", alcance_comparacao(), fixed = TRUE))
  })
cat("OK: Outro preserva o texto, metodologia, orientações e ficha; texto oculto não vaza para as saídas.\n")
