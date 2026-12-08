Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
source('../../R/impacto_areas.R', encoding='UTF-8')
source('../../R/escalas_amostrais.R', encoding='UTF-8')
source('tests/test_gradiente_quatro_tipos.R', encoding='UTF-8')
shiny::testServer(mod_planejamento_observacional_server, args=list(tipo='gradiente', ficha_destino_rv=NULL), {
 session$setInputs(n_estacoes=8, estacao_inicio=0, estacao_fim=70, modo_estacoes='igual', n_vars_resposta=1, var_nome_1='biomassa',
  gradiente_acompanhar_tempo=TRUE, gradiente_n_campanhas=4, gradiente_data_inicio='2026-01-31', gradiente_intervalo=1, gradiente_intervalo_unidade='meses',
  gradiente_subamostras='Subamostras resumidas por estação', gradiente_n_sub=3)
 for(v in c('continuo','faixas','categoria','dois_eixos')) {
  session$setInputs(tipo_gradiente=v, faixas_nomes='Baixa, Média, Alta', uas_por_faixa='2,3,4', gradiente_grupos='A, B', gradiente_grupos_n='4,6', valores_eixo2='2,5,10,4,8,3,9,6')
  session$flushReact()
  n <- switch(v,faixas=9,categoria=10,8)
  tab <- tabela_coleta_dados(); f <- ficha(); d <- gradiente_hierarquia_tempo(); dic <- dicionario_dados()
  id <- if(v=='faixas') 'ua' else 'estacao'
  stopifnot(nrow(tab)==n*4, length(unique(tab[[id]]))==n, all(table(tab$campanha)==n), !anyDuplicated(tab[c(id,'campanha')]),
   identical(gradiente_calendario()$data_prevista,c('2026-01-31','2026-02-28','2026-03-31','2026-04-30')),
   all(tab[[gradiente_coluna()]]==''), all(tab$data_real==''), all(names(tab) %in% dic$coluna),
   nrow(d)==n*4, sum(d$Subamostras)==n*4*3, f$n_planejado$total==n, f$n_planejado$registros_previstos==n*4,
   isTRUE(f$hierarquia$repeticao_temporal), is.null(f$analise_sugerida), length(f$eixos$tempo$nomes)==4,
   nrow(estacoes_gradiente())==n, grepl('4 campanhas',gradiente_campanhas_texto()), !grepl('somente a campanha C1',paste(output$gradiente_desenho_tempo_resumo,collapse='')))
  if(v=='dois_eixos') stopifnot(all(tab[[gradiente2_coluna()]]==''))
  stopifnot(inherits(ggplot2::ggplot_build(esquema_observacional()),'ggplot_built'))
  # Spatial drawing and station registry must remain independent of visit count.
  space <- output$gradiente_desenho_espaco; cadastro <- estacoes_gradiente()
  session$setInputs(gradiente_n_campanhas=2);session$flushReact()
  stopifnot(identical(space,output$gradiente_desenho_espaco),identical(cadastro,estacoes_gradiente()),nrow(tabela_coleta_dados())==n*2)
  session$setInputs(gradiente_n_campanhas=4)
  cat('TEMPORAL_OK:',v,'\n')
 }
 session$setInputs(gradiente_intervalo_unidade='semanas',gradiente_intervalo=2,gradiente_n_campanhas=3)
 session$flushReact();stopifnot(identical(gradiente_calendario()$data_prevista,c('2026-01-31','2026-02-14','2026-02-28')))
 session$setInputs(gradiente_intervalo_unidade='dias',gradiente_intervalo=60,gradiente_n_campanhas=1)
 session$flushReact();stopifnot(nrow(tabela_coleta_dados())==8,!ficha()$hierarquia$repeticao_temporal)
 session$setInputs(gradiente_n_campanhas=0);session$flushReact();stopifnot(inherits(try(gradiente_calendario(),silent=TRUE),'try-error'))
 session$setInputs(gradiente_acompanhar_tempo=FALSE);session$flushReact()
 stopifnot(nrow(tabela_coleta_dados())==8,all(tabela_coleta_dados()$campanha=='C1'),!('data_prevista' %in% names(tabela_coleta_dados())),is.numeric(tabela_coleta_dados()[[gradiente_coluna()]]))
})
cat('GRADIENTE_TEMPORAL_CONCLUIDO\n')
