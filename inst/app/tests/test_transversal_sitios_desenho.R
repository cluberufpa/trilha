
# Executar da raiz: Rscript inst/app/tests/test_transversal_sitios_desenho.R
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source("R/escalas_amostrais.R",encoding="UTF-8")
source("R/impacto_areas.R",encoding="UTF-8")
source("inst/app/modules/ficha_planejamento.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_variaveis.R",encoding="UTF-8")
source("inst/app/modules/registro_variantes.R",encoding="UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R",encoding="UTF-8")
d<-data.frame(ua=1:27,habitat=rep(c("Natural","Artificial","Restaurado"),each=9),
  sitio=rep(rep(c("S1","S2","S3"),each=3),3),pool=1L,subamostras_previstas=2L)
plano<-transversal_sitios_prancheta(d,"habitat")
dir.create("outputs/transversal-sitios-desenho",recursive=TRUE,showWarnings=FALSE)
for(v in c("hierarquia","quadro")){
  svg<-transversal_sitios_svg(plano,v,"Habitat","transecto",c("Riqueza","Biomassa"))
  doc<-xml2::read_xml(svg);xml2::xml_ns_strip(doc)
  stopifnot(xml2::xml_attr(doc,"data-total-sitios")=="9",
    xml2::xml_attr(doc,"data-total-uas")=="27",
    length(xml2::xml_find_all(doc,"//*[@data-papel='ua']"))==27,
    length(xml2::xml_find_all(doc,"//*[@data-papel='sitio']"))==9,
    setequal(xml2::xml_attr(xml2::xml_find_all(doc,"//*[@data-papel='ua']"),"data-ua-id"),plano$ua_id))
  if(v=="quadro")stopifnot(length(xml2::xml_find_all(doc,"//*[@data-papel='resposta-vazia']"))==54)
  writeLines(svg,paste0("outputs/transversal-sitios-desenho/",v,".svg"))
}

# A hierarquia visual conserva o pertencimento e a composição de cada UA.
misto<-plano[1:3,];misto$subamostras<-c(0L,1L,7L)
arvore<-xml2::read_xml(transversal_sitios_svg(misto));xml2::xml_ns_strip(arvore)
uas<-xml2::xml_find_all(arvore,"//*[@data-papel='ua-conteudo']")
stopifnot(identical(vapply(uas,function(u)length(xml2::xml_find_all(u,".//*[@data-papel='subamostra-ilustrada']")),integer(1)),c(0L,1L,5L)),
  all(xml2::xml_attr(xml2::xml_find_all(arvore,"//*[@data-papel='ua']"),"r")=="13"))
for(s in xml2::xml_find_all(arvore,"//*[@data-papel='sitio-conteudo']")) {
  b<-xml2::xml_find_first(s,"./*[@data-papel='sitio']")
  bx<-as.numeric(xml2::xml_attr(b,"x"));by<-as.numeric(xml2::xml_attr(b,"y"))
  bw<-as.numeric(xml2::xml_attr(b,"width"));bh<-as.numeric(xml2::xml_attr(b,"height"))
  for(circ in xml2::xml_find_all(s,".//circle")) {
    cx<-as.numeric(xml2::xml_attr(circ,"cx"));cy<-as.numeric(xml2::xml_attr(circ,"cy"));r<-as.numeric(xml2::xml_attr(circ,"r"))
    stopifnot(cx-r>=bx,cx+r<=bx+bw,cy-r>=by,cy+r<=by+bh)
  }
}
mistopool<-misto;mistopool$subamostras<-0L;mistopool$pool<-c(1L,2L,8L)
arvorepool<-xml2::read_xml(transversal_sitios_svg(mistopool));xml2::xml_ns_strip(arvorepool)
stopifnot(length(xml2::xml_find_all(arvorepool,"//*[@data-papel='subamostra-ilustrada']"))==0,
  length(xml2::xml_find_all(arvorepool,"//*[@data-papel='item-pool-ilustrado']"))==7)

pendente<-plano;pendente$sitio<-""
stopifnot(grepl('data-total-sitios="0"',transversal_sitios_svg(pendente),fixed=TRUE))
grande<-plano[rep(1,40),];grande$ua<-1:40;grande$ua_id<-paste0("G1-UA",1:40)
stopifnot(grepl('data-uas-exibidas="12"',transversal_sitios_svg(grande),fixed=TRUE),
  grepl('40 UAs',transversal_sitios_svg(grande),fixed=TRUE))
especial<-plano[1,,drop=FALSE];especial$categoria<-"Categoria & <script> muito extensa com caracteres especiais";especial$sitio<-strrep("NomeLongo",12)
for(v in c("hierarquia","quadro"))stopifnot(!grepl("<script>",transversal_sitios_svg(especial,v),fixed=TRUE))
ui<-xml2::read_html(htmltools::renderTags(mod_planejamento_observacional_ui("teste",tipo="transversal_comparativo"))$html)
ids<-xml2::xml_attr(xml2::xml_find_all(ui,"//*[@id]"),"id")
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
testServer(mod_planejamento_observacional_server,args=list(tipo="transversal_comparativo"),{
  session$setInputs(tipo_transversal="sitios_categorias",fator_nome="habitat",fator_niveis="Natural, Artificial",
    unidade_item="transecto",uas_grupo_1=5,uas_grupo_2=6,sitios_categoria_1="S1:3, S2:2",sitios_categoria_2="S1:2, S2:4",
    n_vars_resposta=1,var_nome_1="riqueza",var_unidade_1="taxons",amostras_compostas=FALSE)
  session$flushReact()
  a<-sitios_desenho_plano()
  stopifnot(nrow(a)==11,nrow(unique(a[c("categoria","sitio")]))==4,
    grepl('data-total-uas="11"',output$desenho_sitios_hierarquia$html,fixed=TRUE),
    grepl('data-vista="quadro"',output$desenho_sitios_quadro$html,fixed=TRUE))
  session$setInputs(fator_niveis="Natural, Artificial, Restaurado",uas_grupo_3=3,sitios_categoria_3="S3:3",
    amostras_compostas=TRUE,composicao_ua="subamostras",pool_grupo_1=2,pool_grupo_2=2,pool_grupo_3=2)
  session$flushReact()
  stopifnot(nrow(sitios_desenho_plano())==14,all(sitios_desenho_plano()$subamostras==2),
    grepl('data-total-sitios="5"',output$desenho_sitios_hierarquia$html,fixed=TRUE))
  session$setInputs(composicao_ua="pool");session$flushReact()
  stopifnot(all(sitios_desenho_plano()$subamostras==0),all(sitios_desenho_plano()$pool==2),
    grepl("Pool físico",output$desenho_sitios_quadro$html,fixed=TRUE))
  session$setInputs(tipo_transversal="um_fator");session$flushReact()
  stopifnot(!"sitio" %in% names(tabela_coleta_dados()))
  session$setInputs(tipo_transversal="sitios_categorias");session$flushReact()
  stopifnot(nrow(sitios_desenho_plano())==14)
})
cat("OK: duas vistas, três categorias, vínculos categoria-sítio-UA, reatividade, limites e IDs únicos.\n")
