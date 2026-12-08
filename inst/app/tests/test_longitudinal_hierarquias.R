Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
source('inst/app/modules/longitudinal_plano.R', encoding='UTF-8')
svg_doc <- function(plano, eixo='espaco', ...) xml2::read_xml(longitudinal_hierarquia_svg(plano, eixo, ...))
no <- function(doc, classe) xml2::xml_find_all(doc, sprintf("//*[local-name()='g' and @class='%s']", classe))
p <- longitudinal_montar_plano(c('Grupo A', 'Grupo B', 'Grupo C'), c(4,4,4), momentos=c('0','30','60','90'), subamostras=3)
original <- p
d <- svg_doc(p)
stopifnot(length(no(d,'long-ua')) == 12,
  length(xml2::xml_find_all(d, "//*[local-name()='circle' and @class='long-visita']")) == 48,
  grepl('12 UAs distintas', as.character(d)), grepl('144 subamostras', as.character(d)), identical(p, original))
# As linhas ficam próximas e as visitas mantêm o vínculo à mesma unidade.
linhas <- no(d,'long-ua')
cy <- function(g) as.numeric(xml2::xml_attr(xml2::xml_find_all(g,".//*[local-name()='circle']"),'cy'))
stopifnot(length(unique(cy(linhas[[1]])))==1, cy(linhas[[2]])[1]-cy(linhas[[1]])[1]==23)
# Calendário irregular: intervalo de 60 dias ocupa o dobro do de 30 dias.
p2 <- longitudinal_montar_plano(c('A & B','Outro'), c(2,3), momentos=c('0','30','90'))
t <- svg_doc(p2,'tempo')
primeira <- no(t,'long-ua')[[1]]
xx <- as.numeric(xml2::xml_attr(xml2::xml_find_all(primeira,".//*[local-name()='circle']"),'cx'))
stopifnot(abs(diff(xx)[2]/diff(xx)[1]-2)<.001, grepl('A &amp; B',as.character(t)))
# Ocasiões nominais não recebem datas inventadas.
p3 <- longitudinal_montar_plano(c('A','B'), c(1,2), momentos=c('Inicial','Final'), modo_tempo='ocasioes')
s3 <- longitudinal_hierarquia_svg(p3,'tempo')
stopifnot(grepl('sem inventar intervalos ou datas',s3), !grepl('01/02/2027',s3))
# Sítios, cronogramas individuais e entradas escalonadas preservam os códigos.
ps <- longitudinal_montar_plano(c('A','B'), c(1,1), variante='sitios_identificados', sitios_texto='1; Norte; 2\n2; Sul; 3')
stopifnot(length(no(svg_doc(ps),'long-ua'))==5, grepl('Norte',longitudinal_hierarquia_svg(ps)))
pe <- longitudinal_montar_plano(c('A','B'), c(1,1), variante='entrada_escalonada', cadastro_texto='G01-UA0001;Marcada;2027-01-01;C1;0,30;\nG02-UA0001;Outra;2027-02-01;C2;0,60,90;')
se <- svg_doc(pe,'tempo',escalonada=TRUE)
stopifnot(length(no(se,'long-ua'))==2, length(xml2::xml_find_all(se,"//*[local-name()='circle' and @class='long-visita']"))==5)
# Planos grandes identificam a síntese sem reduzir as tabelas.
p4 <- longitudinal_montar_plano(c('A','B'),c(25,25),momentos=as.character(seq(0,420,30)))
stopifnot(grepl('40 de 50 UAs',longitudinal_hierarquia_svg(p4)),nrow(p4$unidades)==50,nrow(p4$coleta)==750)
dir.create('outputs/longitudinal-hierarquias',recursive=TRUE,showWarnings=FALSE)
writeLines(longitudinal_hierarquia_svg(p),'outputs/longitudinal-hierarquias/espaco.svg',useBytes=TRUE)
writeLines(longitudinal_hierarquia_svg(p2,'tempo'),'outputs/longitudinal-hierarquias/tempo.svg',useBytes=TRUE)
cat('OK: matriz, vínculos, espaçamento compacto, quantidades, sítios, calendário irregular, entradas e síntese sem alterar o plano.\n')

# A seta amplia uma UA existente; os círculos internos não multiplicam as visitas.
contar <- function(doc, classe) length(xml2::xml_find_all(doc, sprintf("//*[@class='%s']",classe)))
stopifnot(contar(d,'long-seta-subamostras')==1,contar(d,'long-subamostra')==3,
 contar(d,'long-visita')==48)
p0 <- longitudinal_montar_plano(c('A','B'),c(2,2),subamostras=0)
s0 <- svg_doc(p0)
stopifnot(contar(s0,'long-subamostra')==3,grepl('nenhuma prevista',as.character(s0)),
 grepl('0 subamostras previstas',as.character(s0)),sum(p0$coleta$subamostras_previstas)==0)
p9 <- longitudinal_montar_plano(c('A','B'),c(2,2),subamostras=9)
s9 <- svg_doc(p9)
stopifnot(contar(s9,'long-subamostra')==6,grepl('6 de 9 desenhadas',as.character(s9)))
cat('OK: chamada única, círculos pontilhados, zero opcional e quantidades preservadas.\n')

stopifnot(grepl('Dentro de cada UA',as.character(d)),grepl('3 subamostras previstas por ocasião',as.character(d)),!grepl('Dentro da UA12',as.character(d)))
p1 <- longitudinal_montar_plano(c('A','B'),c(2,2),subamostras=1)
stopifnot(grepl('1 subamostra prevista por ocasião',longitudinal_hierarquia_svg(p1)))
cat('OK: chamada válida para cada UA e ocasião, com singular/plural dinâmico.\n')
