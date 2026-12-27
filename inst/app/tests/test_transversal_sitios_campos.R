# Executar da raiz: Rscript inst/app/tests/test_transversal_sitios_campos.R
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source("R/escalas_amostrais.R",encoding="UTF-8")
source("R/impacto_areas.R",encoding="UTF-8")
source("inst/app/modules/ficha_planejamento.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_variaveis.R",encoding="UTF-8")
source("inst/app/modules/registro_variantes.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R",encoding="UTF-8")
doc <- xml2::read_html(htmltools::renderTags(mod_planejamento_observacional_ui("teste",tipo="transversal_comparativo"))$html)
ids <- xml2::xml_attr(xml2::xml_find_all(doc,"//*[@id]"),"id")
# O Shiny sorteia o número das abas (tab-1234-1), e dois podem coincidir por
# acaso: aqui contam só os identificadores escritos pela Trilha.
ids <- ids[!grepl("^tab-[0-9]+-", ids)]
stopifnot(length(ids) > 0, !anyDuplicated(ids))
testServer(mod_planejamento_observacional_server,args=list(tipo="transversal_comparativo"),{
  session$setInputs(tipo_transversal="sitios_categorias",fator_nome="habitat",
    fator_niveis="Categoria A, Categoria B, Categoria C",amostras_compostas=FALSE)
  session$flushReact()
  stopifnot(identical(unname(uas_por_grupo()),rep(9L,3)),nrow(tabela_coleta_dados())==27,
    nrow(unique(sitios_desenho_plano()[c("categoria","sitio")]))==9,
    grepl("sitios_numero_1",output$ui_amostra_categorias$html,fixed=TRUE),
    !grepl('-uas_grupo_1"',output$ui_amostra_categorias$html,fixed=TRUE))
  session$setInputs(fator_niveis="Categoria A, Categoria B",
    sitios_numero_1=2,sitios_numero_2=3,
    sitios_nome_1_1="A1",sitios_nome_1_2="A2",sitios_uas_1_1=2,sitios_uas_1_2=4,
    sitios_nome_2_1="B1",sitios_nome_2_2="B2",sitios_nome_2_3="B3",
    sitios_uas_2_1=1,sitios_uas_2_2=3,sitios_uas_2_3=5,
    amostras_compostas=TRUE,composicao_ua="subamostras",pool_grupo_1=2,pool_grupo_2=3)
  session$flushReact()
  d<-tabela_coleta_dados()
  stopifnot(identical(unname(uas_por_grupo()),c(6L,9L)),nrow(d)==15,
    identical(as.character(d$sitio),rep(c("A1","A2","B1","B2","B3"),c(2,4,1,3,5))),
    nrow(tabela_subamostras_planejadas())==39,
    grepl('data-total-sitios="5"',output$desenho_sitios_hierarquia$html,fixed=TRUE),
    grepl('data-total-uas="15"',output$desenho_sitios_quadro$html,fixed=TRUE))
  # Trocar a categoria editada não modifica a distribuição nem os códigos.
  session$setInputs(sitios_categoria_editar="2");session$flushReact()
  stopifnot(identical(tabela_coleta_dados(),d))
  session$setInputs(sitios_numero_2=1);session$flushReact()
  stopifnot(nrow(tabela_coleta_dados())==7)
  session$setInputs(sitios_numero_2=3);session$flushReact()
  stopifnot(identical(tabela_coleta_dados(),d))
  session$setInputs(tipo_transversal="um_fator",uas_grupo_1=5,uas_grupo_2=7);session$flushReact()
  stopifnot(nrow(tabela_coleta_dados())==12,!"sitio" %in% names(tabela_coleta_dados()))
  session$setInputs(tipo_transversal="sitios_categorias");session$flushReact()
  stopifnot(identical(tabela_coleta_dados(),d))
  for(v in c(0,2.5,NA_real_)) {
    session$setInputs(sitios_uas_1_1=v);session$flushReact()
    stopifnot(inherits(tryCatch(uas_por_grupo(),error=function(e)e),"error"))
  }
  session$setInputs(sitios_uas_1_1=2,sitios_nome_1_2="A1");session$flushReact()
  stopifnot(inherits(tryCatch(sitios_transversal(),error=function(e)e),"error"))
  session$setInputs(sitios_nome_1_2="A2");session$flushReact()
  stopifnot(nrow(tabela_coleta_dados())==15)
})

# Ao migrar um plano antigo, o total digitado deixa de ser a fonte após
# os controles explícitos serem vinculados à interface.
testServer(mod_planejamento_observacional_server,args=list(tipo="transversal_comparativo"),{
  session$setInputs(tipo_transversal="sitios_categorias",fator_niveis="A, B",
    uas_grupo_1=5,uas_grupo_2=6,sitios_categoria_1="S1:3,S2:2",sitios_categoria_2="S1:2,S2:4")
  session$flushReact()
  session$setInputs(sitios_numero_1=2,sitios_numero_2=2);session$flushReact()
  session$setInputs(uas_grupo_1=NULL,uas_grupo_2=NULL);session$flushReact()
  stopifnot(identical(unname(uas_por_grupo()),c(5L,6L)))
  session$setInputs(tipo_transversal="um_fator",uas_grupo_1=8,uas_grupo_2=8);session$flushReact()
  stopifnot(nrow(tabela_coleta_dados())==16)
  session$setInputs(tipo_transversal="sitios_categorias");session$flushReact()
  stopifnot(identical(unname(uas_por_grupo()),c(5L,6L)),nrow(tabela_coleta_dados())==11)
})

cat("OK: campos explícitos, 3x3x3, totais derivados, quantidades desiguais, subamostras, restauração e validação.\n")
