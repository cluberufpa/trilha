Sys.setlocale('LC_ALL', 'Portuguese_Brazil.utf8')
source('../../R/impacto_areas.R', encoding='UTF-8')
source('../../R/escalas_amostrais.R', encoding='UTF-8')
source('tests/test_gradiente_quatro_tipos.R', encoding='UTF-8')
# As duas escalas são independentes, mas têm a mesma extensão na tela.
v1 <- c(0, 50, 100, 200); v2 <- c(20, 10, 40, 30)
s <- gradiente_dois_espaco_svg(paste0('E0',1:4), v1, v2, c(2,3,4,5),
 'salinidade', 'profundidade', 'PSU', 'm')
doc <- xml2::read_xml(s)
nos <- xml2::xml_find_all(doc, '//*[@class="gradiente-estacao"]')
stopifnot(length(nos)==4,
 max(abs(as.numeric(xml2::xml_attr(nos,'cx'))-(120+460*v1/200)))<0.0001,
 max(abs(as.numeric(xml2::xml_attr(nos,'cy'))-(590-460*(v2-10)/30)))<0.0001)
eixos <- xml2::xml_find_all(doc, '//*[@data-comprimento]')
stopifnot(length(eixos)==2, all(xml2::xml_attr(eixos,'data-comprimento')=='460'))
ligacao <- xml2::xml_find_all(doc, '//*[@class="gradiente-dois-ligacao"]')
stopifnot(length(ligacao)==1,xml2::xml_attr(ligacao,'data-estacao')=='E04',
 length(xml2::xml_find_all(doc,'//*[@class="gradiente-dois-subamostra"]'))==5)
# Constantes não geram coordenadas inválidas; textos são escapados e o limite é explícito.
const <- gradiente_dois_espaco_svg('E<&', 2, 5, 24, 'X<&', 'Z', '', 'm', TRUE)
stopifnot(!grepl('NaN|Inf', const), grepl('20 desenhadas', const),
 length(xml2::xml_find_all(xml2::read_xml(const),'//*[@class="gradiente-dois-subamostra"]'))==20)
sem <- gradiente_dois_espaco_svg('E01', 2, 5, 0, 'X', 'Z', '', '')
stopifnot(grepl('1 medida direta',sem),!grepl('class="gradiente-dois-subamostra"',sem,fixed=TRUE))
# O SVG lê os mesmos pares e quantidades da coleta e atualiza ao editar Definições.
shiny::testServer(mod_planejamento_observacional_server,args=list(tipo='gradiente',ficha_destino_rv=NULL),{
 session$setInputs(tipo_gradiente='dois_eixos',n_estacoes=4,estacao_inicio=0,estacao_fim=200,
 modo_estacoes='igual',valores_eixo2='20,10,40,30',n_vars_resposta=1,var_nome_1='biomassa',
 gradiente_subamostras='Subamostras resumidas por estação',gradiente_sub_por_estacao='2,3,4,5')
 session$flushReact()
 html <- output$gradiente_desenho_espaco$html
 doc <- xml2::read_html(html)
 uas <- xml2::xml_find_all(doc,'//*[@class="gradiente-dois-ua"]')
 stopifnot(length(uas)==4,
 identical(as.numeric(xml2::xml_attr(uas,'data-x2')),tabela_coleta_dados()$profundidade),
 identical(as.numeric(xml2::xml_attr(uas,'data-quantidade')),c(2,3,4,5)))
 session$setInputs(valores_eixo2='10,40,20,30',gradiente2_nome='temperatura',gradiente2_unidade='°C')
 session$flushReact(); novo <- output$gradiente_desenho_espaco$html
 stopifnot(!identical(novo,html),grepl('temperatura',novo),grepl('°C',novo),
 all(tabela_coleta_dados()$temperatura==c(10,40,20,30)))
 session$setInputs(gradiente_subamostras='Uma medida por estação')
 session$flushReact();stopifnot(grepl('Sem subamostras declaradas',output$gradiente_desenho_espaco$html))
 session$setInputs(valores_eixo2='1,2');session$flushReact()
 stopifnot(inherits(try(output$gradiente_desenho_espaco,silent=TRUE),'try-error'))
})
# Regressão: itens declarados não desaparecem com o seletor no valor inicial.
shiny::testServer(mod_planejamento_observacional_server,args=list(tipo='gradiente',ficha_destino_rv=NULL),{
 session$setInputs(tipo_gradiente='dois_eixos',n_estacoes=4,estacao_inicio=0,estacao_fim=200,
 modo_estacoes='igual',valores_eixo2='20,10,40,30',n_vars_resposta=1,var_nome_1='biomassa',
 gradiente_subamostras='Uma medida por estação',pool_faixas=3)
 session$flushReact()
 checar <- function(n) {
   stopifnot(all(gradiente_hierarquia_tempo()$Subamostras==n),
     all(gradiente_tempo_figura_dados()$Subamostras==n),
     all(unname(ficha()$hierarquia$subamostras_planejadas_por_estacao)==n))
   html <- output$gradiente_desenho_espaco$html
   uas <- xml2::xml_find_all(xml2::read_html(html),'//*[@class="gradiente-dois-ua"]')
   stopifnot(all(as.numeric(xml2::xml_attr(uas,'data-quantidade'))==n),
     length(xml2::xml_find_all(xml2::read_html(html),'//*[@class="gradiente-dois-subamostra"]'))==n,
     nzchar(output$gradiente_desenho_tempo$html))
 }
 checar(3)
 stopifnot(grepl('3 itens no pool',output$gradiente_desenho_espaco$html),
   all(gradiente_hierarquia_tempo()$Registro=='Amostra composta física (pool)'))
 session$setInputs(pool_faixas=5);session$flushReact();checar(5)
 # Subamostras separadas usam sua quantidade própria, sem herdar a do pool.
 session$setInputs(gradiente_subamostras='Subamostras resumidas por estação',gradiente_n_sub=3,
   gradiente_sub_por_estacao='');session$flushReact();checar(3)
 stopifnot(grepl('3 subamostras nesta UA',output$gradiente_desenho_espaco$html))
 session$setInputs(gradiente_subamostras='Uma medida por estação',pool_faixas=1)
 session$flushReact();checar(0)
})
dir.create('../../outputs/gradiente-dois-eixos',recursive=TRUE,showWarnings=FALSE)
writeLines(s,'../../outputs/gradiente-dois-eixos/desenho.svg')
if(requireNamespace('rsvg',quietly=TRUE)) rsvg::rsvg_png(charToRaw(s),file='../../outputs/gradiente-dois-eixos/desenho.png',width=1400)
cat('DOIS_GRADIENTES_DINAMICOS_OK\n')
