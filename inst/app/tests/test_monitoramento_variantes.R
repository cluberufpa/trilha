Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source('modules/mod_monitoramento.R',encoding='UTF-8')
u <- htmltools::renderTags(mod_monitoramento_ui('mon'))$html
ids <- xml2::xml_attr(xml2::xml_find_all(xml2::read_html(u),'//*[@id]'),'id')
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]),length(variantes_monitoramento())==3)
testServer(mod_monitoramento_server,{
 session$setInputs(inicio=as.Date('2026-01-01'),fim=as.Date('2026-03-01'),frequencia='mensal',local_1='A',local_2='B',medida_nome_1='captura',medida_unidade_1='kg',observacoes=3)
 for(v in c('unica','paralelas','covariavel')){
 session$setInputs(tipo_monitoramento=v,covariaveis='chuva mm\ntemperatura C',fontes_covariaveis='Estação regional',procedimento='sonda',agregacao='sem agregação')
 c0<-cfg();tab<-tabela_plano_monitoramento(c0)
 stopifnot(nrow(tab)==contagem_monitoramento(c0)['registros'],length(c0$locais)==if(v=='unica')1 else 2,all(tab$status_coleta=='prevista'),all(is.na(tab$captura_kg)))
 stopifnot(sum(grepl('^cov_',names(tab)))==if(v=='covariavel')2 else 0)
 stopifnot(any(grepl('sonda',conteudo_metodologia_monitoramento(c0)$paragrafos)),any(montar_metadados(c0)$valor=='sonda'))
 }
 c0 <- cfg()
 excel <- tempfile(fileext='.xlsx');word <- tempfile(fileext='.docx')
 escrever_excel(excel,tabela_plano_monitoramento(c0),montar_metadados(c0),c0$indices)
 stopifnot(nrow(openxlsx::read.xlsx(excel,sheet='dados',skipEmptyRows=FALSE))==contagem_monitoramento(c0)['registros'])
 escrever_word_monitoramento(word,c0)
 texto <- officer::docx_summary(officer::read_docx(word))$text
 stopifnot(any(grepl('18 registros',texto)),any(grepl('chuva mm',texto)))
 unlink(c(excel,word))
 session$setInputs(irregular=TRUE,datas_irregulares='2026-01-03,2026-02-17,2026-02-18')
 stopifnot(length(cfg()$datas)==3,cfg()$frequencia_rotulo=='Irregular')
 session$setInputs(tipo_monitoramento='unica');session$setInputs(tipo_monitoramento='paralelas')
 stopifnot(identical(cfg()$locais,c('A','B')))
})
for(v in variantes_monitoramento())for(suf in c('generico',v$exemplo))stopifnot(file.exists(file.path('www',paste0(v$arquivo,'_',suf,'.svg'))))
cat('OK: variantes, IDs, contagem, dados originais, covariáveis, calendário irregular, estado e metadados\n')
