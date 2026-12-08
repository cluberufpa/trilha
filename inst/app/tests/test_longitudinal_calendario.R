Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
source('modules/longitudinal_plano.R',encoding='UTF-8')
invalido <- function(...) inherits(tryCatch(longitudinal_montar_plano(...),error=identity),'error')
p <- longitudinal_montar_plano(c('A','B'),c(2,3),momentos=c('T1','T2','T3'),modo_tempo='ocasioes')
stopifnot(nrow(p$coleta)==15,all(is.na(p$coleta$dia_previsto)),all(is.na(p$coleta$data_prevista)))
p <- longitudinal_montar_plano(c('A','B'),c(1,1),momentos=c('T1','T2'),modo_tempo='ocasioes',datas_comuns='2027-02-02,2027-03-04')
stopifnot(identical(p$coleta$dia_previsto,c(1,31,1,31)))
stopifnot(invalido(c('A','B'),c(1,0)),invalido(c('A','A'),c(1,1)),
  invalido(c('A','B'),c(1,1),momentos=c('30','0')),
  invalido(c('A','B'),c(1,1),momentos=c('T1','T2'),datas_comuns='2027-02-02,errada'),
  invalido(c('A','B'),c(1,1),subamostras=-1),
  invalido(c('A','B'),c(1,1),cadastro_texto='G01-UA0001;igual;;;;\nG02-UA0001;igual;;;;'),
  invalido(c('A','B'),c(1,1),variante='sitios_identificados',sitios_texto='1;Norte;2\n2;Norte;2'))
cat('OK: ocasiões sem dias inventados, datas previstas, erros de calendário, duplicatas e contagens.\n')
