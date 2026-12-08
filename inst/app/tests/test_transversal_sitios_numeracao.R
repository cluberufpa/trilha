# Executar da raiz: Rscript inst/app/tests/test_transversal_sitios_numeracao.R
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source("R/escalas_amostrais.R",encoding="UTF-8")
source("R/impacto_areas.R",encoding="UTF-8")
source("inst/app/modules/ficha_planejamento.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_variaveis.R",encoding="UTF-8")
source("inst/app/modules/registro_variantes.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R",encoding="UTF-8")
out<-"outputs/transversal-sitios-numeracao"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
testServer(mod_planejamento_observacional_server,args=list(tipo="transversal_comparativo"),{
  session$setInputs(tipo_transversal="sitios_categorias",fator_nome="habitat",
    fator_niveis="Categoria A, Categoria B, Categoria C",amostras_compostas=TRUE,
    composicao_ua="subamostras",pool_grupo_1=2,pool_grupo_2=2,pool_grupo_3=2,
    n_vars_resposta=1,var_nome_1="riqueza",var_unidade_1="taxons")
  session$flushReact()
  d<-tabela_coleta_dados()
  stopifnot(identical(names(d)[1:4],c("habitat","sitio","ua","replica")),
    identical(d$ua,rep(1:9,3)),!anyDuplicated(d$ua_id),
    identical(d$ua_id,paste0("G",rep(1:3,each=9),"-UA",rep(1:9,3))),
    identical(d$ua,d$replica),length(unique(d$ua))==9)
  for(v in c("hierarquia","quadro")) {
    svg<-transversal_sitios_svg(sitios_desenho_plano(),v,respostas="riqueza")
    doc<-xml2::read_xml(svg);xml2::xml_ns_strip(doc)
    nodes<-xml2::xml_find_all(doc,"//*[@data-papel='ua']")
    stopifnot(identical(xml2::xml_attr(nodes,"data-ua"),as.character(d$ua)),
      identical(xml2::xml_attr(nodes,"data-ua-id"),d$ua_id))
    writeLines(svg,paste0(out,"/",v,".svg"))
  }
  s<-tabela_subamostras_planejadas();idx<-match(s$ua_id,d$ua_id)
  stopifnot(nrow(s)==54,!anyDuplicated(s$subamostra_id),!anyNA(idx),
    identical(s$habitat,d$habitat[idx]),identical(s$sitio,d$sitio[idx]),
    identical(s$ua,d$ua[idx]),all(table(s$ua_id)==2L),
    identical(ficha()$unidade_coluna,"ua_id"),
    identical(ficha()$hierarquia$identificacao_ua$escopo,"categoria"),
    identical(dicionario_dados()$coluna,names(d)))
  # Quantidades desiguais: a sequência continua entre sítios do grupo.
  session$setInputs(fator_niveis="Categoria A, Categoria B",
    sitios_numero_1=2,sitios_numero_2=3,
    sitios_nome_1_1="S1",sitios_nome_1_2="S2",sitios_uas_1_1=2,sitios_uas_1_2=3,
    sitios_nome_2_1="S1",sitios_nome_2_2="S2",sitios_nome_2_3="S3",
    sitios_uas_2_1=1,sitios_uas_2_2=2,sitios_uas_2_3=3,pool_grupo_2=3)
  session$flushReact()
  d<-tabela_coleta_dados();s<-tabela_subamostras_planejadas()
  stopifnot(identical(d$ua,c(1:5,1:6)),identical(as.character(d$sitio),rep(c("S1","S2","S1","S2","S3"),c(2,3,1,2,3))),
    !anyDuplicated(d$ua_id),!anyDuplicated(s$subamostra_id),nrow(s)==28,
    identical(dicionario_dados()$coluna,names(d)))
  arquivo<-file.path(out,"coleta.xlsx")
  escrever_excel_transversal(d,orientacoes_transversal(),arquivo,
    tabelas=list(coleta=d,subamostras=s,orientacoes=orientacoes_transversal()))
  x<-openxlsx::read.xlsx(arquivo,sheet="coleta")
  xs<-openxlsx::read.xlsx(arquivo,sheet="subamostras")
  stopifnot(identical(names(x)[1:4],names(d)[1:4]),identical(as.integer(x$ua),d$ua),
    identical(x$ua_id,d$ua_id),!anyDuplicated(xs$subamostra_id),
    all(xs$ua_id %in% x$ua_id))
  escrever_word_transversal(file.path(out,"planejamento.docx"),"Comparar categorias",
    texto_metodologia_artigo_str(),resumo_transversal(),dicionario_dados(),
    cuidados_transversal_plano(),d,esquema_transversal(),item=item_composicao_transversal())
  conn<-unz(file.path(out,"planejamento.docx"),"word/document.xml",open="rb")
  xml<-xml2::read_xml(conn);close(conn)
  linhas<-xml2::xml_find_all(xml,"//*[local-name()='tr']")
  campos<-lapply(linhas,function(tr)vapply(xml2::xml_find_all(tr,"./*[local-name()='tc']"),
    function(tc)paste(xml2::xml_text(xml2::xml_find_all(tc,".//*[local-name()='t']")),collapse=""),character(1)))
  stopifnot(any(vapply(campos,function(v)length(v)>=4&&identical(v[1:4],names(d)[1:4]),logical(1))),
    any(grepl("G2-UA1",xml2::xml_text(xml),fixed=TRUE)))
  session$setInputs(tipo_transversal="um_fator",uas_grupo_1=5,uas_grupo_2=6);session$flushReact()
  stopifnot(!"ua_id" %in% names(tabela_coleta_dados()),!anyDuplicated(tabela_coleta_dados()$ua))
  session$setInputs(tipo_transversal="sitios_categorias");session$flushReact()
  stopifnot(identical(tabela_coleta_dados(),d))
})
cat("OK: numeração por categoria, sítios, chaves únicas, ficha, desenhos, Excel, Word e alternância.\n")
