
# Executar de inst/app. Plano numérico e posições proporcionais do gradiente em faixas.
library(shiny)
compiler::enableJIT(0)
express <- parse('modules/mod_planejamento_observacional.R', encoding = 'UTF-8')
funcoes <- c('faixas_controle_id', 'planejar_posicoes_faixas',
  'gradiente_faixas_posicoes_svg', 'gradiente_hierarquia_espaco_svg')
for (e in express) if (is.call(e) && identical(e[[1]], as.name('<-')) &&
  as.character(e[[2]]) %in% funcoes) eval(e)
p <- planejar_posicoes_faixas(c('Superfície', 'Meia-água', 'Fundo'), c(4,4,4),
  rbind(c(0,2), c(5,7), c(10,12)), c(.3,.3,.3))
stopifnot(length(p$valores) == 12L, identical(as.numeric(p$lacunas), c(3,3)),
  max(abs(diff(p$valores[1:4]) - .3)) < 1e-9)
s <- gradiente_faixas_posicoes_svg(sprintf('UA%02d',1:12), p, rep(3,12), 'profundidade', 'm')
d <- xml2::read_xml(s)
ua <- xml2::xml_find_all(d,'//*[@class="gradiente-estacao"]')
xs <- as.numeric(xml2::xml_attr(ua,'cx'))
stopifnot(length(xs) == 12, max(abs(xs - (85 + 950 * p$valores / 12))) < 1e-4,
  length(xml2::xml_find_all(d,'//*[@class="gradiente-faixa"]')) == 3L)
# Intervalos desiguais, valores negativos, uma UA e quarta faixa.
p2 <- planejar_posicoes_faixas(c('A','B','C','D'), c(1,2,3,4),
  rbind(c(-10,-5), c(0,2), c(5,10), c(20,30)), c(0,1,2,3))
stopifnot(p2$valores[1] == -7.5, length(p2$valores) == 10,
  max(abs(p2$lacunas - c(5,3,10))) < 1e-9)
invisible(xml2::read_xml(gradiente_faixas_posicoes_svg(sprintf('UA%02d',1:10),
  p2, rep(3,10),'distancia','m')))
stopifnot(inherits(try(planejar_posicoes_faixas(c('A','B'),c(3,3),
  rbind(c(0,10),c(5,20)),c(2,2)),silent=TRUE),'try-error'),
  inherits(try(planejar_posicoes_faixas(c('A','B'),c(3,3),
  rbind(c(0,2),c(5,7)),c(3,3)),silent=TRUE),'try-error'))
stopifnot(faixas_controle_id('A B','passo') != faixas_controle_id('A_B','passo'))
dir.create('../../outputs/gradiente-faixas',recursive=TRUE,showWarnings=FALSE)
writeLines(s,'../../outputs/gradiente-faixas/desenho-sliders.svg')
cat('SLIDERS: PLANO, LIMITES, LACUNAS E POSICOES PROPORCIONAIS OK\n')

# Interface e estado reativo.
compiler::enableJIT(0)
library(shiny)
`%||%` <- function(a,b) if(is.null(a)||!length(a)) b else a
source('../../R/impacto_areas.R',encoding='UTF-8')
source('../../R/escalas_amostrais.R',encoding='UTF-8')
source('modules/ficha_planejamento.R',encoding='UTF-8')
source('modules/mod_planejamento_variaveis.R',encoding='UTF-8')
source('modules/registro_variantes.R',encoding='UTF-8')
source('modules/mod_planejamento_observacional.R',encoding='UTF-8')
ui <- htmltools::renderTags(mod_planejamento_observacional_ui('g','gradiente'))$html
stopifnot(grepl('g-faixas_eixo_min',ui,fixed=TRUE),grepl('g-faixas_editor',ui,fixed=TRUE))

dom <- xml2::read_html(ui)
minimo <- xml2::xml_find_first(dom, '//*[@id="g-faixas_eixo_min"]')
editor <- xml2::xml_find_first(dom, '//*[@id="g-faixas_editor"]')
stopifnot(length(xml2::xml_find_all(editor, 'ancestor::div[contains(@class,"obs-grad-col") and contains(@class,"obs-apertado")]'))==0L)
stopifnot(length(xml2::xml_find_all(minimo, 'ancestor::div[contains(@class,"obs-grad-col") and contains(@class,"obs-apertado")]'))==1L)
cat('UI DOS SLIDERS OK\n');flush.console()
testServer(mod_planejamento_observacional_server,args=list(tipo='gradiente',ficha_destino_rv=NULL),{
 session$setInputs(tipo_gradiente='faixas',faixas_nomes='Baixa, Média, Alta',uas_por_faixa='3, 3, 3',faixas_eixo_min=0,faixas_eixo_max=100,n_vars_resposta=1,var_nome_1='biomassa')
 session$flushReact()
 p <- faixas_plano();stopifnot(length(p$valores)==9)
 args <- list();args[[faixas_id('Baixa','intervalo')]] <- c(1,20);args[[faixas_id('Baixa','passo')]] <- 4
 do.call(session$setInputs,args);session$flushReact()
 stopifnot(max(abs(diff(faixas_plano()$valores[1:3])-4))<1e-8,faixas_plano()$intervalos[1,1]==1)
 stopifnot(nrow(tabela_coleta_dados())==9,all(tabela_coleta_dados()[[gradiente_coluna()]]==''))
 stopifnot(length(ficha()$hierarquia$faixas$valores_previstos)==9)
 # Recalcular automaticamente ao mudar o eixo ou o número de faixas.
 session$setInputs(faixas_eixo_max=1800)
 session$flushReact()
 p <- faixas_plano()
 stopifnot(max(abs(p$intervalos-rbind(c(0,600),c(600,1200),c(1200,1800))))<1e-8,
   max(abs(p$passos-c(60,60,60)))<1e-8,
   max(abs(p$valores-c(240,300,360,840,900,960,1440,1500,1560)))<1e-8)
 session$setInputs(faixas_nomes='Baixa, Média, Alta, Muito alta',uas_por_faixa='3, 3, 3, 3')
 session$flushReact()
 p <- faixas_plano()
 stopifnot(max(abs(p$intervalos-rbind(c(0,450),c(450,900),c(900,1350),c(1350,1800))))<1e-8,
   all(p$passos==45),all(p$lacunas==0))
 session$setInputs(faixas_eixo_min=-200,faixas_eixo_max=200)
 session$flushReact()
 p <- faixas_plano()
 stopifnot(all(p$passos==10),p$intervalos[1,1]==-200,p$intervalos[4,2]==200)
 cat('LIMITES AUTOMATICOS E ESPACAMENTO DE 10% OK\n');flush.console()
 cat('ESTADO REATIVO DOS SLIDERS OK\n');flush.console()
})
