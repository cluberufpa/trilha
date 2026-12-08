Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
source('inst/app/modules/longitudinal_plano.R', encoding='UTF-8')
p <- longitudinal_montar_plano(c('Viveiro escavado','Tanque-rede'), c(3,3), variante='entrada_escalonada', cadastro_texto=longitudinal_cadastro_exemplo_cultivo(), momentos=c('0','30','60','90'), subamostras=3)
coords <- function(s, tag, cls, attr) {
 d <- xml2::read_xml(s)
 as.numeric(xml2::xml_attr(xml2::xml_find_all(d, sprintf("//*[local-name()='%s' and @class='%s']",tag,cls)),attr))
}
cal <- longitudinal_hierarquia_svg(p,'espaco',TRUE)
rel <- longitudinal_hierarquia_svg(p,'tempo',TRUE,tempo_relativo=TRUE)
x <- coords(cal,'circle','long-visita','cx'); xr <- coords(rel,'circle','long-visita','cx')
stopifnot(x[1] < x[5], x[5] < x[9], length(unique(xr[c(1,5,9,13,17,21)]))==1,
 length(coords(cal,'path','long-entrada','stroke-width'))==6, nrow(p$coleta)==24,
 identical(p$unidades$coorte,c('C1','C2','C3','C1','C2','C3')))
# Alterar uma entrada desloca as datas, sem mudar duração, IDs ou demais UAs.
cad <- longitudinal_editar_entrada(p$unidades, longitudinal_cadastro_exemplo_cultivo(), 2, 2, '2027-03-15')
p2 <- longitudinal_montar_plano(c('Viveiro escavado','Tanque-rede'),c(3,3),variante='entrada_escalonada',cadastro_texto=cad,momentos=c('0','30','60','90'))
idx <- p$coleta$ua_id=='L2'
stopifnot(all(as.Date(p2$coleta$data_prevista[idx])-as.Date(p$coleta$data_prevista[idx])==14),
 identical(p2$coleta$dia_previsto,p$coleta$dia_previsto),identical(p2$unidades$ua_id,p$unidades$ua_id),
 identical(p2$coleta$data_prevista[!idx],p$coleta$data_prevista[!idx]))
stopifnot(inherits(tryCatch(longitudinal_editar_entrada(p$unidades,cad,2,2,'2027-02-30'),error=identity),'error'))
arch <- paste(cad,'G99-UA0001;Arquivada;2027-01-01;C0;0,30;',sep='\n')
stopifnot(grepl('Arquivada',longitudinal_editar_entrada(p2$unidades,arch,2,3,'Março')))
dir.create('outputs/longitudinal-escalonada',recursive=TRUE,showWarnings=FALSE)
writeLines(cal,'outputs/longitudinal-escalonada/calendario.svg',useBytes=TRUE)
writeLines(rel,'outputs/longitudinal-escalonada/relativo.svg',useBytes=TRUE)
cat('OK: entradas deslocadas no calendário, alinhamento relativo, edição e preservação do cadastro.\n')
