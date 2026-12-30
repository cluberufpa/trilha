Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
library(shiny)
`%||%` <- function(a,b) if (is.null(a)||!length(a)) b else a
source('../../R/impacto_areas.R', encoding='UTF-8')
source('../../R/escalas_amostrais.R', encoding='UTF-8')
source('modules/ficha_planejamento.R', encoding='UTF-8')
source('modules/mod_planejamento_variaveis.R', encoding='UTF-8')
source('modules/registro_variantes.R', encoding='UTF-8')
source('modules/mod_planejamento_observacional.R', encoding='UTF-8')
stopifnot(identical(names(variantes_longitudinal()), c('um_fator','sitios_identificados','entrada_escalonada')))
ui <- mod_planejamento_observacional_ui('l','longitudinal')
d <- xml2::read_html(htmltools::renderTags(ui)$html)
ids <- xml2::xml_attr(xml2::xml_find_all(d,'//*[@id]'),'id')
stopifnot(!anyDuplicated(ids[!grepl("^tab-[0-9]+-", ids)]))
testServer(mod_planejamento_observacional_server, args=list(tipo='longitudinal',ficha_destino_rv=NULL), {
  session$setInputs(fator_nome='grupo',fator_niveis='A, B',long_quantidades='2, 3',
    momentos='0, 30, 60',n_medidas=2,n_vars_resposta=1,var_nome_1='peso',var_unidade_1='g',coluna_unidade='ua',
    tipo_longitudinal='um_fator',long_modo_tempo='dias',data_inicial='2027-02-01')
  session$flushReact()
  p <- long_plano();stopifnot(nrow(p$unidades)==5,nrow(tabela_coleta_dados())==15,
    !anyDuplicated(p$unidades$ua_id),sum(p$coleta$subamostras_previstas)==30)
  session$setInputs(tipo_longitudinal='sitios_identificados',long_sitios='1; Norte; 2\n1; Sul; 3\n2; Leste; 1\n2; Oeste; 2')
  session$flushReact();p<-long_plano()
  stopifnot(nrow(p$unidades)==8,nrow(p$sitios)==4,nrow(p$coleta)==24)
  session$setInputs(tipo_longitudinal='entrada_escalonada')
  long_cadastro_texto('G01-UA0001; Lote A; 2027-01-01; C1; 0,30;\nG02-UA0001; Lote B; 2027-02-01; C2; 0,30,60;')
  long_reais_texto('Lote A; 30; 2027-02-03\nLote B; 0; 2027-02-03')
  session$flushReact();p<-long_plano();tab<-tabela_coleta_dados()
  stopifnot(nrow(tab)==14,identical(tab$tempo_decorrido_dias[!is.na(tab$tempo_decorrido_dias)],c(33,2)),
    ficha()$n_planejado$total==5,ficha()$n_planejado$registros_previstos==14,
    is.null(ficha()$analise_sugerida),ficha()$variante=='entrada_escalonada',
    all(names(tab) %in% dicionario_dados()$coluna),grepl('confundidos',texto_metodologia_artigo_str()))
  stopifnot(inherits(esquema_observacional(), 'ggplot'))
  for(v in names(variantes_longitudinal())) {
    session$setInputs(tipo_longitudinal=v); session$flushReact()
    stopifnot(nrow(long_plano()$unidades)>0,grepl('Grupo',long_metodologia()),!is.null(esquema_observacional()))
  }
  session$setInputs(tipo_longitudinal='um_fator',long_destrutiva='sim');session$flushReact()
  stopifnot(inherits(tryCatch(tabela_coleta_dados(),error=identity),'error'))
  session$setInputs(long_destrutiva='nao');session$flushReact()
  long_cadastro_texto('G01-UA0001; igual;;;;\nG02-UA0001; igual;;;;')
  stopifnot(inherits(tryCatch(long_plano(),error=identity),'error'))
  long_cadastro_texto('');long_reais_texto('');session$flushReact()
  tab<-tabela_coleta_dados()
  escrever_excel_transversal(tab,orientacoes_longitudinal(), '../../outputs/longitudinal-tres-variantes/coleta.xlsx',
    tabelas=list(coleta=tab,unidades=unidades_longitudinal(),calendario=calendario_longitudinal(),orientacoes=orientacoes_longitudinal()))
  stopifnot(nrow(openxlsx::read.xlsx('../../outputs/longitudinal-tres-variantes/coleta.xlsx',sheet='coleta'))==nrow(tab))
  escrever_word_transversal('../../outputs/longitudinal-tres-variantes/plano.docx','Pergunta',long_metodologia(),
    data.frame(Grupo=c('A','B'),UAs_iniciais=c(2,3),Linhas=c(6,9)),dicionario_dados(),cuidados_longitudinal,tab,esquema_observacional(),longitudinal=TRUE)
  stopifnot(file.exists('../../outputs/longitudinal-tres-variantes/plano.docx'))
})
cat('OK: três variantes, IDs, hierarquia, cronogramas individuais, datas reais, preservação, bloqueio destrutivo e exportações.\n')
writeLines('OK','../../outputs/longitudinal-tres-variantes/testes-ok.txt')
