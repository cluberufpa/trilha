
# Executar da raiz: Rscript inst/app/tests/test_transversal_sitios_planejamento.R
setwd("inst/app")
library(shiny)
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("../../R/escalas_amostrais.R", encoding="UTF-8")
source("../../R/impacto_areas.R", encoding="UTF-8")
source("modules/ficha_planejamento.R", encoding="UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding="UTF-8")
source("modules/registro_variantes.R", encoding="UTF-8")
source("modules/mod_planejamento_observacional.R", encoding="UTF-8")
stopifnot(identical(obs_transversal_expandir_sitios("S1:3, S2:2",5),c(rep("S1",3),rep("S2",2))),
  identical(obs_transversal_expandir_sitios("S1, S2, S3",3),c("S1","S2","S3")),
  identical(obs_transversal_expandir_sitios("",3),rep("",3)),
  identical(obs_transversal_expandir_sitios("S1,S1,S2",3),c("S1","S1","S2")))
for (txt in c("S1:0, S2:5","S1:2.5, S2:2.5","S1:2","S1:5,","S1:5:2","S1:"))
  stopifnot(inherits(tryCatch(obs_transversal_expandir_sitios(txt,5),error=function(e)e),"error"))
doc <- xml2::read_html(htmltools::renderTags(mod_planejamento_observacional_ui("teste",tipo="transversal_comparativo"))$html)
ids <- xml2::xml_attr(xml2::xml_find_all(doc,"//*[@id]"),"id")
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
testServer(mod_planejamento_observacional_server,args=list(tipo="transversal_comparativo"),{
  session$setInputs(tipo_transversal="sitios_categorias",fator_nome="habitat",
    fator_niveis="Natural, Artificial",unidade_item="transecto",tipo_unidade="transecto",
    uas_grupo_1=5,uas_grupo_2=6,sitios_categoria_1="S1:3, S2:2",sitios_categoria_2="S1:2, S2:4",
    n_vars_resposta=1,var_nome_1="riqueza",var_unidade_1="taxons",
    amostras_compostas=TRUE,composicao_ua="subamostras",pool_grupo_1=2,pool_grupo_2=3,
    item_interno="quadrado",protocolo_subamostras="Oito quadrados por transecto; definir resumo adequado.")
  session$flushReact()
  d<-tabela_coleta_dados()
  stopifnot(nrow(d)==11,!anyDuplicated(d$ua_id),length(unique(paste(d$habitat,d$sitio)))==4,
    identical(as.character(d$sitio),c(rep("S1",3),rep("S2",2),rep("S1",2),rep("S2",4))),
    all(d$pool==1),nrow(tabela_subamostras_planejadas())==28)
  stopifnot(grepl("2 sítios, 5 UAs",texto_metodologia_artigo_str(),fixed=TRUE),
    grepl("random = ~ 1 | sitio), com um código próprio",texto_metodologia_artigo_str(),fixed=TRUE),
    !grepl("cada sítio é uma UA",paste(dicionario_dados()$descricao,collapse=" "),fixed=TRUE))
  stopifnot(grepl("Modelo misto",output$card_modelo_estatistico$html,fixed=TRUE),
    grepl("Adequação à resposta",output$cuidados_transversal_ui$html,fixed=TRUE))
  arq <- tempfile(fileext=".xlsx")
  escrever_excel_transversal(d, orientacoes_transversal(), arq)
  lido <- openxlsx::read.xlsx(arq, sheet="coleta")
  stopifnot(identical(as.character(lido$sitio), as.character(d$sitio)))
  unlink(arq)
  session$setInputs(tipo_transversal="um_fator");session$flushReact()
  stopifnot(!"sitio" %in% names(tabela_coleta_dados()))
  session$setInputs(tipo_transversal="sitios_categorias");session$flushReact()
  stopifnot(identical(as.character(tabela_coleta_dados()$sitio),as.character(d$sitio)))
  session$setInputs(composicao_ua="pool");session$flushReact()
  stopifnot(all(tabela_coleta_dados()$pool==rep(c(2L,3L),c(5,6))),
    nrow(tabela_subamostras_planejadas())==0)
  session$setInputs(sitios_categoria_1="S1,S2,S3,S4,S5");session$flushReact()
  stopifnot(length(unique(sitios_transversal()[[1]]))==5)
  session$setInputs(sitios_categoria_1="");session$flushReact()
  stopifnot(all(sitios_transversal()[[1]]==""),
    grepl("sítios a definir",texto_metodologia_artigo_str(),fixed=TRUE))
  for (v in c("dois_fatores", "tempo_fator")) {
    session$setInputs(tipo_transversal=v, fator2_nome="sexo", fator2_niveis="F, M",
      unidades_tempo="novas", ocasioes_transversal="Seca, Chuva",
      uas_combinacao_1=2, uas_combinacao_2=2, uas_combinacao_3=2, uas_combinacao_4=2)
    session$flushReact()
    outro <- tabela_coleta_dados()
    stopifnot(nrow(outro)==8L, !"sitio" %in% names(outro))
  }
})
cat("OK: cadastro legado, quantidades desiguais, coleta, subamostras, pool, metodologia e troca de variante.\n")
