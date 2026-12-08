
# Executar de inst/app. Geometria e integração do desenho espacial em faixas.
library(shiny)
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source('../../R/impacto_areas.R', encoding = 'UTF-8')
source('../../R/escalas_amostrais.R', encoding = 'UTF-8')
source('modules/ficha_planejamento.R', encoding = 'UTF-8')
source('modules/mod_planejamento_variaveis.R', encoding = 'UTF-8')
source('modules/registro_variantes.R', encoding = 'UTF-8')
source('modules/mod_planejamento_observacional.R', encoding = 'UTF-8')

ids <- sprintf('UA%02d', 1:12)
faixas <- rep(c('Superfície', 'Meia-água', 'Fundo'), each = 4)
s <- gradiente_faixas_espaco_svg(ids, faixas, rep(3, 12), 'profundidade', 'm',
  c('0–2 m', '5–7 m', '10–12 m'))
doc <- xml2::read_xml(s)
stopifnot(length(xml2::xml_find_all(doc, '//*[@class="gradiente-faixas-eixo"]')) == 1L,
  length(unique(xml2::xml_attr(xml2::xml_find_all(doc, '//*[@class="gradiente-estacao"]'), "cy"))) == 1L)
achar <- function(doc, classe) xml2::xml_find_all(doc,
  sprintf('.//*[local-name()="g" and @class="%s"]', classe))
stopifnot(length(achar(doc, 'gradiente-faixa')) == 3L,
  length(achar(doc, 'gradiente-ua')) == 12L,
  length(xml2::xml_find_all(doc, '//*[@class="gradiente-subamostra"]')) == 36L)
for (i in 1:3) {
  g <- achar(doc, 'gradiente-faixa')[[i]]
  stopifnot(identical(xml2::xml_attr(achar(g, 'gradiente-ua'), 'data-estacao'),
    ids[((i - 1) * 4 + 1):(i * 4)]))
}
stopifnot(grepl('X: medir', s, fixed = TRUE))
# Faixas longas, caracteres reservados, contagens desiguais e mais de três faixas.
s2 <- gradiente_faixas_espaco_svg(sprintf('UA%02d', 1:21),
  rep(c('Baixa & rasa', 'Média < 5', 'Alta', 'Muito alta'), c(2, 3, 15, 1)),
  c(1:20, 24), 'X', 'm', pool = TRUE)
doc2 <- xml2::read_xml(s2)
stopifnot(length(achar(doc2, 'gradiente-ua')) == 21L,
  grepl('24 itens/pool', s2, fixed = TRUE), grepl('20 desenhadas', s2, fixed = TRUE))
bullets <- xml2::read_html(as.character(gradiente_faixas_leitura_ui(ids, faixas, rep(3, 12))))
stopifnot(length(xml2::xml_find_all(bullets, '//li')) == 5L,
  grepl('12 UAs = 12 linhas', xml2::xml_text(bullets), fixed = TRUE),
  grepl('36 medidas internas', xml2::xml_text(bullets), fixed = TRUE))
dir.create('../../outputs/gradiente-faixas', showWarnings = FALSE, recursive = TRUE)
writeLines(s, '../../outputs/gradiente-faixas/desenho-espaco.svg')
if (requireNamespace('rsvg', quietly = TRUE)) rsvg::rsvg_png(charToRaw(s),
  file = '../../outputs/gradiente-faixas/desenho-espaco.png', width = 1600)
cat('GEOMETRIA E BULLETS OK\n'); flush.console()
testServer(mod_planejamento_observacional_server,
  args = list(tipo = 'gradiente', ficha_destino_rv = NULL), {
  session$setInputs(tipo_gradiente = 'faixas', faixas_nomes = 'Baixa, Média, Alta',
    uas_por_faixa = '2, 3, 4', gradiente_subamostras = 'Subamostras resumidas por estação',
    gradiente_n_sub = 3, n_vars_resposta = 1, var_nome_1 = 'biomassa')
  session$flushReact()
  html <- output$gradiente_desenho_espaco$html
  # A tela mostra o desenho de posições (gradiente_faixas_posicoes_svg): um
  # círculo por estação dentro da sua faixa. As subamostras não são desenhadas
  # uma a uma; o total delas aparece na lista "Quantidades do plano".
  d <- xml2::read_html(html)
  stopifnot(length(xml2::xml_find_all(d, '//*[@class="gradiente-estacao"]')) == 9L,
    length(xml2::xml_find_all(d, '//*[@class="gradiente-faixa"]')) == 3L,
    grepl('9 UAs = 9 linhas por campanha. 27 medidas internas', html, fixed = TRUE),
    nrow(tabela_coleta_dados()) == 9L, all(tabela_coleta_dados()[[gradiente_coluna()]] == ''))
  session$setInputs(uas_por_faixa = '1, 2, 3', gradiente_n_sub = 5)
  session$flushReact()
  html <- output$gradiente_desenho_espaco$html
  d <- xml2::read_html(html)
  stopifnot(length(xml2::xml_find_all(d, '//*[@class="gradiente-estacao"]')) == 6L,
    grepl('6 UAs = 6 linhas por campanha. 30 medidas internas', html, fixed = TRUE))
  session$setInputs(tipo_gradiente = 'continuo', n_estacoes = 8,
    modo_estacoes = 'igual', estacao_inicio = 50, estacao_fim = 400)
  session$flushReact()
  stopifnot(!grepl('class="gradiente-faixa"', output$gradiente_desenho_espaco$html, fixed = TRUE))
})
cat('GRADIENTE EM FAIXAS: DESENHO VALIDADO\n'); flush.console()
