Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
source('inst/app/modules/longitudinal_plano.R',encoding='UTF-8')
g <- c('Com influência do rio','Sem influência do rio')
a <- '1; Estuário A; 3\n1; Estuário B; 3\n2; Estuário C; 3\n2; Estuário D; 3'
b <- 'Com influência do rio; Estuário A; 3\nCom influência do rio; Estuário B; 3\nSem influência do rio; Estuário C; 3\nSem influência do rio; Estuário D; 3'
p <- longitudinal_montar_plano(g,c(1,1),a,variante='sitios_identificados',momentos=c('0','30','60','90'),subamostras=3)
p2 <- longitudinal_montar_plano(g,c(1,1),b,variante='sitios_identificados',momentos=c('0','30','60','90'),subamostras=3)
stopifnot(identical(p$unidades,p2$unidades),identical(p$coleta,p2$coleta),identical(p$sitios,p2$sitios),nrow(p$unidades)==12,nrow(p$coleta)==48)
d <- xml2::read_xml(longitudinal_hierarquia_svg(p,'espaco',fator='Influência do rio'))
stopifnot(length(xml2::xml_find_all(d,"//*[local-name()='g' and @class='long-categoria']"))==2L,length(xml2::xml_find_all(d,"//*[local-name()='g' and @class='long-ua']"))==12L,grepl('Fator: Influência do rio',as.character(d)),grepl('Estuário D',as.character(d)))
cat('OK: duas categorias, quatro sítios, 12 UAs, 48 registros; nomes e índices equivalentes.\n')
