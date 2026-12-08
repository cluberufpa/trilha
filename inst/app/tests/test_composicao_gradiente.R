# Executar em inst/app.
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source("../../R/impacto_areas.R",encoding="UTF-8")
source("../../R/escalas_amostrais.R",encoding="UTF-8")
source("modules/ficha_planejamento.R",encoding="UTF-8")
source("modules/mod_planejamento_variaveis.R",encoding="UTF-8")
source("modules/registro_variantes.R",encoding="UTF-8")
source("modules/mod_planejamento_observacional.R",encoding="UTF-8")
testServer(mod_planejamento_observacional_server,args=list(tipo="gradiente"),{
 session$setInputs(tipo_gradiente="continuo",n_estacoes=3,estacao_inicio=0,estacao_fim=20,
   modo_estacoes="igual",pool_faixas=7,gradiente_subamostras="Subamostras resumidas por estação",
   gradiente_sub_por_estacao="2,3,5",n_vars_resposta=1,var_nome_1="biomassa")
 session$flushReact()
 d<-tabela_coleta_dados();r<-tabela_subamostras_planejadas()
 stopifnot(nrow(d)==3L,all(d$pool==1L),identical(d$subamostras_previstas,c(2,3,5)),
   nrow(r)==10L,!anyDuplicated(r$subamostra_id),all(r$biomassa==""),
   all(c("n_medidas","subamostras_previstas") %in% dicionario_dados()$coluna),
   identical(unname(ficha()$hierarquia$pool_por_estacao),rep(1L,3)))
 session$setInputs(gradiente_subamostras="Amostra composta física (pool)")
 session$flushReact()
 stopifnot(all(tabela_coleta_dados()$pool==7L),nrow(tabela_subamostras_planejadas())==0L,
   "Itens no pool" %in% names(gradiente_hierarquia_tempo()))
 cat("OK: Gradiente distingue 10 medidas separadas de pools com sete itens.\n")
})
writeLines("OK","../../outputs/composicao-ua/gradiente-subamostras.ok")
