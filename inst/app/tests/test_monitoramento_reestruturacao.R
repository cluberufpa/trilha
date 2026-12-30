library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source('modules/mod_monitoramento.R',encoding='UTF-8')
u<-htmltools::renderTags(mod_monitoramento_ui('m'))$html
ids<-xml2::xml_attr(xml2::xml_find_all(xml2::read_html(u),'//*[@id]'),'id')
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
stopifnot(length(calendario_monitoramento(as.Date('2026-01-01'),as.Date('2026-03-31'),'quinzenal'))==6)
d15<-calendario_monitoramento(as.Date('2026-01-01'),as.Date('2026-03-31'),'cada15')
stopifnot(all(diff(d15)==15),!identical(d15,calendario_monitoramento(as.Date('2026-01-01'),as.Date('2026-03-31'),'quinzenal')))
stopifnot(identical(format(calendario_monitoramento(as.Date('2028-01-01'),as.Date('2028-03-31'),'mensal',31)),c('2028-01-31','2028-02-29','2028-03-31')))
testServer(mod_monitoramento_server, {
 session$setInputs(inicio=as.Date('2026-01-01'),fim=as.Date('2026-03-01'),frequencia='mensal',dia_mensal=1,local_1='Rio A',local_2='Rio B',ponto_codigo_1='P01',ponto_codigo_2='P02',medida_nome_1='altura',medida_unidade_1='mm',observacoes=2,tipo_observacao='tecnica',descricao_observacao='leitura da mesma amostra')
 for(estrutura in c('unica','paralelas')) for(cov in c(FALSE,TRUE)) {
  session$setInputs(estrutura_espacial=estrutura,tem_covariaveis=cov,covariaveis='chuva | mm | estação | campanha | mensal regional | 1 mês, hipótese prévia\nsalinidade | PSU | sonda | ponto_campanha | mesmo ponto | sem defasagem\npeso | g | balança | observacao | mesma amostra | sem defasagem')
  c0<-cfg();tab<-tabela_plano_monitoramento(c0); p<-if(estrutura=='unica')1 else 2
  stopifnot(length(c0$locais)==p,nrow(tab)==p*3*2,all(tab$data_real==''),all(is.na(tab$altura_mm)),all(tab$status_coleta=='prevista'))
  stopifnot(!anyDuplicated(paste(tab$ponto_id,tab$campanha_id,tab$observacao_id)))
  v<-covariaveis_monitoramento(c0)
  if(cov)stopifnot(nrow(v$cov_1)==3,nrow(v$cov_2)==p*3,nrow(v$cov_3)==p*3*2) else stopifnot(is.null(v))
  stopifnot(grepl('registros previstos',as.character(esquema_monitoramento_svg(c0))))
 }
 session$setInputs(janela_dias=3,campanhas_individuais='P01 | C001 | 2026-01-02 | 4\nP02 | C002 | 2026-02-03 | 0')
 c0<-cfg();tab<-tabela_plano_monitoramento(c0)
 stopifnot(nrow(tab)==12,tab$data_prevista[1]=='2026-01-02',sum(campanhas_monitoramento(c0)$quantidade)==12,nrow(campanhas_monitoramento(c0))==6)
 session$setInputs(tipo_observacao='campo');stopifnot(cfg()$tipo_observacao=='campo')
 session$setInputs(irregular=TRUE,datas_irregulares='2026-01-01,2026-02-01,2026-03-01')
 stopifnot(length(cfg()$datas)==3,cfg()$frequencia_rotulo=='Irregular')
 session$setInputs(metodologia_editada='Minuta revisada pelo autor.')
 stopifnot(identical(conteudo_metodologia_monitoramento(cfg())$paragrafos,'Minuta revisada pelo autor.'))
 c0<-cfg();xlsx<-tempfile(fileext='.xlsx');word<-tempfile(fileext='.docx')
 escrever_excel(xlsx,tabela_plano_monitoramento(c0),montar_metadados(c0),c0$indices)
 # A covariável medida em cada observação fica na própria aba dados; as outras têm aba.
 stopifnot(setequal(openxlsx::getSheetNames(xlsx),c('dados','metadados','campanhas','cov_1','cov_2')),nrow(openxlsx::read.xlsx(xlsx,sheet='cov_1'))==3,
  'cov_peso_g'%in%names(tabela_plano_monitoramento(c0)))
 escrever_word_monitoramento(word,c0)
 stopifnot(any(grepl('Minuta revisada pelo autor',officer::docx_summary(officer::read_docx(word))$text)))
 # Zero observações planejadas preserva campanhas e tabelas vazias com chaves.
 vazio <- c0
 vazio$campanhas_individuais <- campanhas_monitoramento(c0)[c('ponto_id','campanha_id','data_prevista','quantidade')]
 vazio$campanhas_individuais$quantidade <- 0L
 stopifnot(nrow(tabela_plano_monitoramento(vazio))==0,nrow(covariaveis_monitoramento(vazio)$cov_3)==0)
 # Cadastro inválido nunca pode produzir uma exportação aparentemente válida.
 ruim <- c0;ruim$campanhas_individuais$ponto_id[1]<-'inexistente'
 stopifnot(inherits(try(campanhas_monitoramento(ruim),silent=TRUE),'try-error'))
 session$setInputs(campanhas_individuais='',irregular=FALSE,estrutura_espacial='unica')
 session$setInputs(estrutura_espacial='paralelas');stopifnot(identical(cfg()$locais,c('Rio A','Rio B')))
 # Excluir um ponto não renumera o código sobrevivente.
 session$setInputs(rem_local_1=1);stopifnot(identical(codigos_vals(),'P02'))
})
cat('OK: quatro combinações, calendário, escalas, exceções, IDs, minuta e exportações\n')
