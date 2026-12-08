Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
source('inst/app/modules/longitudinal_plano.R',encoding='UTF-8')
p <- longitudinal_montar_plano(c('Caeté','Emboraí Velho','Quatipuru'),c(4,4,4),momentos=c('0','60','120','180'))
original <- p
coleta <- p$coleta
names(coleta)[names(coleta)=='ua_id'] <- 'mesa'
names(coleta)[names(coleta)=='grupo'] <- 'estuario'
coleta$altura <- ''; coleta$sobrevivencia <- ''
t <- longitudinal_tabela_tempo(p,coleta,'estuario','mesa')
stopifnot(identical(names(t)[1:3],c('Grupo','Unidade amostral','Nome do grupo')),nrow(t)==48,ncol(t)==ncol(coleta)+1,
 identical(unique(t$Grupo),c('G1','G2','G3')),identical(unique(t[['Unidade amostral']]),paste(rep(c('G1','G2','G3'),each=4),rep(paste0('UA',1:4),3),sep='-')),
 all(table(t[['Unidade amostral']])==4),all(t$altura==''),all(t$sobrevivencia==''),identical(p,original),
 identical(t[['Data prevista']],coleta$data_prevista),identical(t[['Nome do grupo']],coleta$estuario))
svg <- xml2::read_xml(longitudinal_hierarquia_svg(p))
visiveis <- xml2::xml_text(xml2::xml_find_all(svg,"//*[local-name()='text']"))
stopifnot(all(paste0('UA',1:4) %in% visiveis), !any(paste0('UA',5:12) %in% visiveis),!any(grepl('G0[1-3]-UA',visiveis)))
# UAs diferentes dentro de um mesmo sítio ou em sítios distintos não recebem o mesmo rótulo.
ps <- longitudinal_montar_plano(c('A','B'),c(1,1),variante='sitios_identificados',sitios_texto='1;Norte;2\n1;Sul;3\n2;Centro;1')
r <- longitudinal_rotulos_desenho(ps$unidades)
stopifnot(!anyDuplicated(paste(r$grupo,r$unidade)), identical(r$unidade,c(paste0('UA',1:5),'UA1')),identical(r$grupo,c(rep('G1',5),'G2')))
# Identificador próprio permanece canônico; a abreviação não altera o cadastro.
pc <- longitudinal_montar_plano(c('A','B'),c(1,1),cadastro_texto='G01-UA0001;Mesa marcada;;;;')
rc <- longitudinal_rotulos_desenho(pc$unidades)
stopifnot(rc$ua_id[1]=='Mesa marcada',rc$unidade[1]=='UA1')
cat('OK: tabela completa, grupos G1… e UAs UA1…, vínculos entre ocasiões, respostas vazias e cadastro preservado.\n')

# A primeira tabela de coleta abrevia a UA sem alterar dados, nomes ou datas.
curta <- longitudinal_coleta_exibicao(p,coleta,'mesa')
stopifnot(curta$mesa[1]=='G1-UA1',curta$mesa[17]=='G2-UA1',
 identical(names(curta),names(coleta)), identical(curta[setdiff(names(curta),'mesa')],coleta[setdiff(names(coleta),'mesa')]),
 !anyDuplicated(unique(curta$mesa)),identical(p,original),coleta$mesa[1]=='G01-UA0001')
cat('OK: coleta com códigos G1-UA1 e dados canônicos preservados.\n')

# Todas as tabelas de identificação compartilham o mesmo código por UA.
cad <- longitudinal_cadastro_exibicao(p,p$unidades)
cal <- longitudinal_cadastro_exibicao(p,p$coleta[c('ua_id','grupo','momento','data_prevista')])
stopifnot(identical(cad$ua_id,cad$codigo),identical(cad$ua_id,unique(curta$mesa)),
 identical(cal$ua_id,curta$mesa),identical(t[['Unidade amostral']],curta$mesa),
 identical(cal$data_prevista,p$coleta$data_prevista),identical(p,original))
custom <- longitudinal_cadastro_exibicao(pc,pc$unidades)
stopifnot(custom$codigo[1]=='G1-UA1',custom$ua_id[1]=='G1-UA1',pc$unidades$ua_id[1]=='Mesa marcada')
cat('OK: unidades, calendário, coleta e tabela temporal com a mesma identificação G1-UA1.\n')
