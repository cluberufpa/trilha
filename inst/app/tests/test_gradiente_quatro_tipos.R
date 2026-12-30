Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source('../../R/impacto_areas.R',encoding='UTF-8')
source('../../R/escalas_amostrais.R',encoding='UTF-8')
source('modules/ficha_planejamento.R',encoding='UTF-8')
source('modules/mod_planejamento_variaveis.R',encoding='UTF-8')
source('modules/registro_variantes.R',encoding='UTF-8')
source('modules/mod_planejamento_observacional.R',encoding='UTF-8')
stopifnot(identical(names(variantes_gradiente()),c('continuo','faixas','categoria','dois_eixos')))
ui <- mod_planejamento_observacional_ui('g','gradiente')
d <- xml2::read_html(htmltools::renderTags(ui)$html)
ids <- xml2::xml_attr(xml2::xml_find_all(d,'//*[@id]'),'id');stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
testServer(mod_planejamento_observacional_server,args=list(tipo='gradiente',ficha_destino_rv=NULL),{
 session$setInputs(tipo_gradiente='continuo',n_estacoes=8,estacao_inicio=50,estacao_fim=400,modo_estacoes='igual',n_vars_resposta=1,var_nome_1='biomassa')
 session$flushReact();stopifnot(nrow(tabela_coleta_dados())==8)
 for(v in c('faixas','categoria','dois_eixos','continuo')){
 session$setInputs(tipo_gradiente=v,faixas_nomes='Baixa, Média, Alta',uas_por_faixa='2, 3, 4',gradiente_grupos='A, B',gradiente_grupos_n='4, 6',valores_eixo2='2,5,10,4,8,3,9,6')
 session$flushReact();tab<-tabela_coleta_dados();f<-ficha();dic<-dicionario_dados();txt<-texto_metodologia_artigo_str();plot<-esquema_observacional();o<-orientacoes_gradiente()
 stopifnot(nrow(tab)==switch(v,faixas=9,categoria=10,8),f$n_planejado$total==nrow(tab),all(names(tab)[1:3] %in% dic$coluna))
 if(v=='faixas')stopifnot(identical(as.integer(table(tab$faixa)[c('Baixa','Média','Alta')]),c(2L,3L,4L)),f$eixos$gradiente$continua,f$analise_sugerida=='regressao_linear_simples')
 if(v=='categoria')stopifnot(identical(as.integer(table(tab$grupo)),c(4L,6L)),grepl('categoria',txt),is.null(f$analise_sugerida))
 if(v=='dois_eixos')stopifnot(identical(tab$profundidade,c(2,5,10,4,8,3,9,6)))
 cat('OK:',v,nrow(tab),'UAs; ficha, dicionário, texto, desenho e orientações\n')
 }
})

cat("VALIDACAO GRADIENTES CONCLUIDA\n")
