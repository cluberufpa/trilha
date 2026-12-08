Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
library(shiny)
source('R/impacto_areas.R', encoding = 'UTF-8')
source('R/escalas_amostrais.R', encoding = 'UTF-8')
source('inst/app/modules/ficha_planejamento.R', encoding = 'UTF-8')
source('inst/app/modules/mod_planejamento_variaveis.R', encoding = 'UTF-8')
source('inst/app/modules/registro_variantes.R', encoding = 'UTF-8')
source('inst/app/modules/mod_planejamento_observacional.R', encoding = 'UTF-8')
shiny::testServer(mod_planejamento_observacional_server, args = list(tipo = 'gradiente', ficha_destino_rv = NULL), {
  set_grupo <- function(nome, inicio, fim, valores = NULL) {
    dados <- stats::setNames(list(inicio, fim), vapply(c('inicio', 'fim'), function(campo)
      gradiente_categoria_controle_id(nome, campo), character(1)))
    if (!is.null(valores)) dados[[gradiente_categoria_controle_id(nome, 'valores')]] <- valores
    do.call(session$setInputs, dados)
    session$flushReact()
  }
  session$setInputs(tipo_gradiente = 'categoria', gradiente_categoria = 'grupo',
    gradiente_grupos = 'Grupo A, Grupo B', gradiente_grupos_n = '3, 4',
    estacao_inicio = 50, estacao_fim = 400, modo_estacoes = 'igual',
    n_vars_resposta = 1, var_nome_1 = 'biomassa', gradiente_subamostras = 'Uma medida por estação')
  session$flushReact()
  stopifnot(identical(estacoes_valores(), c(seq(50,400,length.out=3),seq(50,400,length.out=4))))
  set_grupo('Grupo A', 0, 600)
  set_grupo('Grupo B', 200, 800)
  esperado <- c(0, 300, 600, 200, 400, 600, 800)
  stopifnot(identical(estacoes_valores(), esperado))
  stopifnot(identical(tabela_coleta_dados()$distancia_fonte, esperado))
  stopifnot(identical(estacoes_gradiente()$valor_previsto, esperado),
    identical(estacoes_gradiente()$grupo, rep(c('Grupo A', 'Grupo B'), c(3,4))))
  stopifnot(identical(gradiente_tempo_figura_dados()$X_previsto, NULL))
  stopifnot(identical(gradiente_hierarquia_tempo()$X_previsto, esperado))
  stopifnot(grepl('200 a 600', gradiente_categoria_cobertura_texto(), fixed=TRUE))
  stopifnot(grepl('Grupo A: 0 a 600', texto_metodologia_artigo_str(), fixed=TRUE))
  stopifnot(identical(ficha()$hierarquia$categoria$limites$inicio, c(0,200)),
    identical(ficha()$hierarquia$categoria$limites$fim, c(600,800)))
  # O mesmo domínio gráfico é usado por todos os grupos, apesar de inícios distintos.
  desenho <- xml2::read_html(output$gradiente_desenho_espaco$html)
  pontos <- xml2::xml_find_all(desenho,'//*[@class="gradiente-estacao"]')
  xs <- as.numeric(xml2::xml_attr(pontos, 'cx'))
  stopifnot(length(xs)==7, max(abs(xs-(85+950*esperado/800)))<0.001)
  orientacoes <- orientacoes_gradiente()
  stopifnot(!anyNA(orientacoes$orientacao), 'grupo' %in% orientacoes$campo)
  arquivo <- tempfile(fileext='.xlsx')
  escrever_excel_transversal(tabela_coleta_dados(),orientacoes,arquivo,
    tabelas=list(coleta=tabela_coleta_dados(),estacoes=estacoes_gradiente(),orientacoes=orientacoes))
  if(requireNamespace('readxl',quietly=TRUE)) {
    exp <- readxl::read_xlsx(arquivo,sheet='estacoes')
    stopifnot(identical(exp$valor_previsto,esperado),identical(exp$grupo,estacoes_gradiente()$grupo))
  }
  unlink(arquivo)
  # Terceiro grupo, sua própria região e preservação ao reordenar.
  session$setInputs(gradiente_grupos='Grupo A, Grupo B, Grupo C',gradiente_grupos_n='3, 4, 2')
  session$flushReact(); set_grupo('Grupo C',100,500)
  stopifnot(grepl('200 a 500',gradiente_categoria_cobertura_texto(),fixed=TRUE))
  editor <- output$gradiente_categoria_editor$html
  for (nome in c('Grupo A','Grupo B','Grupo C')) stopifnot(grepl(gradiente_categoria_controle_id(nome,'inicio'),editor,fixed=TRUE))
  session$setInputs(gradiente_grupos='Grupo C, Grupo A, Grupo B',gradiente_grupos_n='2, 3, 4')
  session$flushReact(); stopifnot(identical(estacoes_valores(),c(100,500,esperado)))
  session$setInputs(tipo_gradiente='continuo',n_estacoes=5)
  session$flushReact(); stopifnot(identical(estacoes_valores(),seq(50,400,length.out=5)))
  session$setInputs(tipo_gradiente='categoria');session$flushReact()
  stopifnot(identical(estacoes_valores(),c(100,500,esperado)))
  # Não bloquear amplitudes separadas: avisar sobre extrapolação.
  set_grupo('Grupo C',900,1000)
  stopifnot(grepl('Sem trecho',gradiente_categoria_cobertura_texto(),fixed=TRUE),nrow(tabela_coleta_dados())==9)
  # Progressão geométrica por grupo, sem aceitar início zero.
  session$setInputs(modo_estacoes='geometrico');session$flushReact()
  stopifnot(inherits(try(estacoes_valores(),silent=TRUE),'try-error'))
  set_grupo('Grupo A',10,1000);set_grupo('Grupo B',20,160)
  stopifnot(max(abs(gradiente_categoria_valores()[['Grupo A']]-c(10,100,1000)))<1e-7)
  # Valores livres preservam as posições digitadas e validam a contagem por grupo.
  set_grupo('Grupo A',10,1000,'1, 4, 128')
  set_grupo('Grupo B',20,160,'2, 3, 8, 100')
  set_grupo('Grupo C',900,1000,'50, 80')
  session$setInputs(modo_estacoes='livre');session$flushReact()
  stopifnot(identical(estacoes_valores(),c(50,80,1,4,128,2,3,8,100)))
  set_grupo('Grupo C',900,1000,'50')
  stopifnot(inherits(try(estacoes_valores(),silent=TRUE),'try-error'))
  # Voltar ao modo automático conserva os limites editados.
  session$setInputs(modo_estacoes='igual');session$flushReact()
  stopifnot(identical(gradiente_categoria_valores()[['Grupo C']],c(900,1000)))
  set_grupo('Grupo A',600,100)
  stopifnot(inherits(try(estacoes_valores(),silent=TRUE),'try-error'))
})
cat('LIMITES_CATEGORIA_OK\n')
