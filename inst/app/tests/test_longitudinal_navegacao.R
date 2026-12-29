Sys.setlocale('LC_ALL','Portuguese_Brazil.utf8')
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source('inst/app/modules/registro_variantes.R',encoding='UTF-8')
source('inst/app/modules/mod_planejamento_observacional.R',encoding='UTF-8')
doc <- xml2::read_html(htmltools::renderTags(mod_planejamento_observacional_ui('l','longitudinal'))$html)
abas <- xml2::xml_find_all(doc,'//a[@data-value]')
rotulos <- trimws(xml2::xml_text(abas))
valores <- xml2::xml_attr(abas,'data-value')
stopifnot(identical(valores[rotulos=='Grupos e Quantidades'],'Pergunta, grupos e respostas'),
  identical(valores[rotulos=='Plano de Coletas e Medições'],'Protocolo de coleta'))
ids <- xml2::xml_attr(xml2::xml_find_all(doc,'//*[@id]'),'id')
# As abas (tab-1234-1) levam um número sorteado pelo Shiny; quando dois coincidem,
# www/abas-sem-repetir.js renumera na página.
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
definicoes <- xml2::xml_attr(xml2::xml_find_all(doc, "//ul[@id='l-definicoes_longitudinal']/li/a"), 'data-value')
metodologia <- xml2::xml_find_all(doc, "//ul[@id='l-metodologia_longitudinal']/li/a")
stopifnot(identical(definicoes, c('Pergunta, grupos e respostas', 'Momentos e unidade', 'Protocolo de coleta')),
  identical(trimws(xml2::xml_text(metodologia)), c('Texto metodológico', 'Modelos e cuidados')),
  identical(xml2::xml_attr(metodologia, 'data-value'), c('Metodologia', 'Modelo e cuidados')),
  sum(rotulos == 'Metodologia') == 1L)
cat('OK: Metodologia principal, duas subabas movidas, valores legados e IDs únicos.\n')

subdesenho <- xml2::xml_find_all(doc, "//ul[@id='l-desenho_longitudinal_abas']/li/a")
stopifnot(identical(trimws(xml2::xml_text(subdesenho)), c('Hierarquia no espaço', 'Hierarquia no tempo')),
 identical(xml2::xml_attr(subdesenho, 'data-value'), c('espaco','tempo')))
for (id in c('l-longitudinal_desenho_espaco','l-longitudinal_desenho_tempo'))
 stopifnot(length(xml2::xml_find_all(doc,paste0("//*[@id='",id,"']/ancestor::*[@data-planejamento-layout='amplo']")))>0)
cat('OK: duas hierarquias em largura total.\n')

stopifnot(xml2::xml_attr(xml2::xml_find_first(doc,"//*[@id='l-n_medidas']"),'value')=='1')
cat('OK: uma subamostra por UA e ocasião como padrão inicial.\n')
