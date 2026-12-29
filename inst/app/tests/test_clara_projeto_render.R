# Execute de inst/app. Critério 5 do relatório satisfatório (plano Trilha +
# ClaRa, Fase 2): para cada análise com rota ClaRa no registro do molde, o
# projeto exportado roda do zero numa sessão limpa do R (Rscript --vanilla:
# sem .Rprofile, sem nada carregado) e o relatorio.qmd vira Word pelo Quarto,
# que também abre um R novo. Só os pacotes declarados: o do CRAN e a clara.
#
# Uma rota ClaRa nova no registro (entrada com clara = TRUE) pede casos
# aqui; sem eles, o teste para e diz qual falta.
grDevices::pdf(NULL)
for (arquivo in c("importacao_conferencia.R", "mod_arrumar.R", "mod_organizar_variaveis.R", "registro_tratamentos.R", "registro_bases.R", "registro_execucoes.R",
                  "registro_comunicacao.R", "exportacao_comunicacao.R", "exportacao_r_comum.R",
                  "exportacao_varias.R", "mod_agrupar_sumarizar.R", "clara_tela.R")) {
  source(file.path("modules", arquivo), encoding = "UTF-8")
}
# As telas da ANOVA (anova_clara_rodar), do teste t (teste_t_clara_rodar), da
# regressão (regressao_clara_rodar) e do Mann-Whitney (medianas_clara_rodar),
# para conferir que elas rodam a chamada que o projeto escreve.
suppressPackageStartupMessages({
  source(file.path("modules", "mod_anova.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_parametric.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_regression.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_nonparametric.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_anova_dois_fatores.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_ancova.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_logistica.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_qui_quadrado.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_proporcoes_referencia.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_proporcoes.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_correlacao.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_repetidas.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_anova_mista.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_parcelas.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_variancias.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_regressao_contagem.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_descritiva.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_curva.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_pca.R"), encoding = "UTF-8")
  source(file.path("modules", "escolhas_distancia.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_agrupamentos.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_escalonamentos.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_permanova.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_regressao_multipla.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_superficie.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_doses.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_tendencia.R"), encoding = "UTF-8")
  source(file.path("modules", "ficha_planejamento.R"), encoding = "UTF-8")
  source(file.path("modules", "mod_monitoramento.R"), encoding = "UTF-8")
  source(file.path("tests", "apoio_tendencia.R"), encoding = "UTF-8")
})

# O Quarto é a peça que gera o Word. Sem ele, a verificação não acontece, e
# isso é dito em voz alta, como manda a regra da suíte.
quarto_bin <- Sys.getenv("QUARTO_PATH", unname(Sys.which("quarto")))
if (!nzchar(quarto_bin) || !file.exists(quarto_bin)) {
  stop(paste0(
    "Quarto não encontrado: o Render do projeto da rota ClaRa NÃO foi verificado.\n",
    "  Solução: instale o Quarto (https://quarto.org/docs/get-started/) ou defina QUARTO_PATH."
  ), call. = FALSE)
}

bagres <- as.data.frame(clara::carregar_dados("bagre_racao_isoproteica"))
# Duas rações dos bagres, para o teste t.
dois <- bagres[is.element(as.character(bagres$racao), c("A", "B")), ]
dois$racao <- factor(as.character(dois$racao))

item_anova <- function(metodo, metodo_usado = NULL, dados = bagres) {
  list(id = "execucao_0001", tipo = "anova_um_fator", titulo = "Peso final de bagres por ração",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(resposta = "peso_g", fator = "racao", nivel_confianca = .95,
      metodo = metodo, metodo_usado = metodo_usado,
      rotulo_x = "Ração", rotulo_y = "Peso final (g)"),
    resultado_resumo = list(grupos = length(unique(as.character(dados$racao)))))
}
item_t <- function(variancias_iguais, alternativa) {
  list(id = "execucao_0001", tipo = "teste_t_two_ind", titulo = "Peso final de bagres por ração",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(tipo_teste = "two_ind", resposta = "peso_g", grupo = "racao",
      nivel_confianca = .95, variancias_iguais = variancias_iguais, alternativa = alternativa))
}
# Barbos: duas medidas do corpo, para a regressão linear simples.
barbos <- as.data.frame(clara::carregar_dados("morfometria_barbo"))
item_reta <- function(grupo = "none", por_grupo = FALSE, autocorrelacao = FALSE) {
  list(id = "execucao_0001", tipo = "regressao_linear",
    titulo = "Altura do corpo do barbo pela distância dorsal-pélvica",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(resposta = "altura_maxima_corpo", preditor = "distancia_dorsal_pelvica",
      grupo = grupo, tipo_modelo = "linear", regressao_por_grupo = por_grupo,
      nivel_confianca = .95, avaliar_autocorrelacao = autocorrelacao, mostrar_equacao = TRUE,
      titulo_personalizado = "", rotulo_preditor = "Distância dorsal-pélvica (mm)",
      rotulo_resposta = "Altura máxima do corpo (mm)"))
}
t_inclinacao <- function() {
  ajuste <- lm(altura_maxima_corpo ~ distancia_dorsal_pelvica, data = barbos)
  unname(summary(ajuste)$coefficients[2, "t value"])
}
# Artêmias: taxa de crescimento com duas rações, para o Mann-Whitney.
artemias <- as.data.frame(clara::carregar_dados("artemia_racao"))
item_mw <- function(alternativa) {
  list(id = "execucao_0001", tipo = "mann_whitney", titulo = "Mann-Whitney: crescimento por ração",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(resposta = "taxa_crescimento_mg_dia", grupo = "racao",
      alternativa = alternativa, nivel_confianca = .95))
}
# Kruskal-Wallis: as quatro rações dos bagres, com o ajuste do p do Dunn.
item_kw <- function(ajuste_p) {
  list(id = "execucao_0001", tipo = "kruskal_wallis", titulo = "Kruskal-Wallis: peso por ração",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(resposta = "peso_g", grupo = "racao", ajuste_p = ajuste_p,
      nivel_confianca = .95))
}
h_kruskal <- function() unname(kruskal.test(peso_g ~ racao, data = bagres)$statistic)
# O deslocamento de Hodges-Lehmann, com a aproximação normal que a ClaRa usa
# quando há empates.
deslocamento_mw <- function(alternativa) {
  unname(wilcox.test(taxa_crescimento_mg_dia ~ racao, data = artemias, exact = FALSE,
                     conf.int = TRUE, alternative = alternativa)$estimate)
}
f_anova <- function() summary(aov(peso_g ~ racao, data = bagres))[[1]]$`F value`[1]
# Experimentos com controle local: cinco rações em quatro tanques (DBC) e
# quatro rações num quadrado latino 4 x 4 (DQL), uma parcela por célula.
set.seed(11)
dbc <- expand.grid(racao = paste0("R", 1:5), tanque = paste0("B", 1:4), stringsAsFactors = FALSE)
dbc$ganho_g <- 50 + c(0, 3, 6, 6.5, 10)[match(dbc$racao, paste0("R", 1:5))] +
  c(-4, -1, 1, 4)[match(dbc$tanque, paste0("B", 1:4))] + stats::rnorm(20, 0, 1.5)
set.seed(2)
quadrado <- outer(0:3, 0:3, function(i, j) (i + j) %% 4) + 1
dql <- data.frame(linha = rep(paste0("L", 1:4), 4), coluna = rep(paste0("C", 1:4), each = 4),
                  stringsAsFactors = FALSE)
dql$racao <- paste0("T", quadrado[cbind(match(dql$linha, paste0("L", 1:4)),
                                         match(dql$coluna, paste0("C", 1:4)))])
dql$peso_g <- 100 + c(0, 5, 10, 12)[match(dql$racao, paste0("T", 1:4))] +
  2 * match(dql$linha, paste0("L", 1:4)) + stats::rnorm(16, 0, 2)
item_experimento <- function(parametros, titulo) {
  list(id = "execucao_0001", tipo = "anova_dois_fatores", titulo = titulo,
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = c(parametros, list(nivel_confianca = .95, rotulo_x = "Ração",
                                    rotulo_y = "", titulo_grafico = "")))
}
# O F dos tratamentos, direto do aov(), com o controle local antes deles.
# (test_anova_dois_fatores.R confere que o motor da tela dá o mesmo.)
f_experimento <- function(dados, parametros) {
  controle <- unlist(parametros[c("bloco", "linha", "coluna")], use.names = FALSE)
  formula <- stats::reformulate(c(controle, parametros$fator_a), parametros$resposta)
  summary(stats::aov(formula, data = dados))[[1]]$`F value`[length(controle) + 1L]
}
p_dbc <- list(delineamento = "dbc", resposta = "ganho_g", fator_a = "racao", bloco = "tanque")
p_dql <- list(delineamento = "dql", resposta = "peso_g", fator_a = "racao",
              linha = "linha", coluna = "coluna")
# Fatorial: três rações em duas temperaturas, com interação (quatro
# tanques por combinação), e o mesmo esquema em quatro blocos, sem ela.
fatorial <- data.frame(
  racao       = rep(c("R1", "R2", "R3"), each = 8),
  temperatura = rep(rep(c("26C", "30C"), each = 4), times = 3),
  ganho_g     = c(50.2, 52.1, 48.7, 51.5, 55.8, 57.3, 54.1, 56.0,
                  53.4, 55.9, 52.8, 54.6, 64.7, 62.5, 66.1, 63.9,
                  51.3, 49.8, 52.6, 53.0, 56.9, 54.7, 57.5, 58.4),
  stringsAsFactors = FALSE)
set.seed(4)
fatorial_blocos <- expand.grid(racao = c("R1", "R2", "R3"), temperatura = c("26C", "30C"),
                               bloco = paste0("K", 1:4), stringsAsFactors = FALSE)
fatorial_blocos$ganho_g <- 50 + 2 * match(fatorial_blocos$racao, c("R1", "R2", "R3")) +
  3 * (fatorial_blocos$temperatura == "30C") +
  match(fatorial_blocos$bloco, paste0("K", 1:4)) + stats::rnorm(24, 0, 0.8)
p_fat <- list(delineamento = "fatorial", resposta = "ganho_g", fator_a = "racao",
              fator_b = "temperatura")
p_fat_blocos <- list(delineamento = "fatorial_dbc", resposta = "ganho_g", fator_a = "racao",
                     fator_b = "temperatura", bloco = "bloco")
# O F da interação, direto do aov() (completo: Tipo II = sequencial).
f_interacao <- function(dados, parametros) {
  formula <- stats::reformulate(c(parametros$bloco, "racao * temperatura"), parametros$resposta)
  tabela <- summary(stats::aov(formula, data = dados))[[1]]
  tabela$`F value`[trimws(rownames(tabela)) == "racao:temperatura"]
}
# ANCOVA: o peso final de tilápias com três rações, com o peso inicial
# como covariável. O esperado é o F das rações, Tipo II, do car::Anova().
tilapias <- data.frame(
  racao        = rep(c("R1", "R2", "R3"), each = 6),
  peso_inicial = c(10.2, 11.5, 12.1, 9.8, 13.0, 11.1,
                   12.4, 10.9, 9.5, 13.3, 11.8, 10.4,
                   11.0, 12.7, 10.1, 9.9, 13.5, 12.2),
  peso_final   = c(41.3, 44.0, 45.9, 40.1, 47.2, 43.4,
                   49.8, 46.2, 43.7, 52.4, 48.9, 45.8,
                   42.9, 47.1, 41.0, 40.8, 49.0, 46.1),
  stringsAsFactors = FALSE)
item_ancova <- list(id = "execucao_0001", tipo = "ancova", titulo = "ANCOVA",
  incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
  base_id = "dados_analise", base_objeto = "dados_analise",
  parametros = list(resposta = "peso_final", fator = "racao", covariavel = "peso_inicial",
                    rotulo_resposta = "Peso final (g)", rotulo_grupos = "Ração",
                    rotulo_covariavel = "Peso inicial (g)", nivel_confianca = .95))
f_ancova <- function() {
  car::Anova(lm(peso_final ~ peso_inicial + racao, data = tilapias), type = 2)["racao", "F value"]
}
# Teste t de uma amostra (o peso final contra 45 g) e pareado (o peso no
# início e no fim, depois menos antes), com os mesmos peixes.
item_t_sem_grupos <- function(tipo, alternativa) {
  list(id = "execucao_0001", tipo = paste0("teste_t_", tipo),
    titulo = if (tipo == "paired") "Peso no início e no fim" else "Peso final contra a meta",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = c(list(tipo_teste = tipo, alternativa = alternativa, nivel_confianca = .95),
      if (tipo == "paired") list(variavel_1 = "peso_inicial", variavel_2 = "peso_final") else
        list(variavel = "peso_final", media_hipotetica = 45)))
}
t_sem_grupos <- function(tipo, alternativa) {
  unname(if (tipo == "paired") t.test(tilapias$peso_final, tilapias$peso_inicial, paired = TRUE,
                                      alternative = alternativa)$statistic else
    t.test(tilapias$peso_final, mu = 45, alternative = alternativa)$statistic)
}
# Wilcoxon pareado: o peso no início e no fim, sem supor normalidade. O
# esperado é o deslocamento do wilcox.test(), com o p exato só sem empates
# nem zeros, a mesma regra da ClaRa.
item_wilcoxon <- function(alternativa) {
  list(id = "execucao_0001", tipo = "wilcoxon_pareado", titulo = "Wilcoxon pareado: peso no início e no fim",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(variavel_1 = "peso_inicial", variavel_2 = "peso_final",
                      alternativa = alternativa, nivel_confianca = .95))
}
deslocamento_wilcoxon <- function(alternativa) {
  diferenca <- tilapias$peso_final - tilapias$peso_inicial
  exato <- length(diferenca) < 50 && all(diferenca != 0) &&
    length(unique(abs(diferenca))) == length(diferenca)
  unname(wilcox.test(tilapias$peso_final, tilapias$peso_inicial, paired = TRUE, exact = exato,
                     conf.int = TRUE, alternative = alternativa)$estimate)
}
# Regressão logística: o sexo dos pinguins-de-adélia pela massa, com a resposta
# em texto (macho, com M50 e M95) e com a resposta lógica (ser fêmea, curva
# decrescente). O esperado é o z do preditor, direto do glm().
adelias <- as.data.frame(clara::carregar_dados("pinguins"))
adelias <- adelias[grepl("^Ad", adelias$especie) & !is.na(adelias$sexo), ]
adelias$femea <- adelias$sexo == "fêmea"
item_logistica <- function(resposta, preditor, evento, evento_tipo, probabilidades,
                           nome_pontos, rotulo_evento = "", rotulo_preditor = "") {
  list(id = "execucao_0001", tipo = "regressao_logistica",
    titulo = "Regressão logística", incluir_word = TRUE, estado_dependencia = "Atualizada",
    base_tipo = "compartilhada", base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(resposta = resposta, preditor = preditor, evento = evento,
      evento_tipo = evento_tipo, rotulo_evento = rotulo_evento,
      rotulo_preditor = rotulo_preditor, probabilidades = probabilidades,
      nome_pontos = nome_pontos, titulo_grafico = "", grupo = "none",
      tipo_modelo = "logistico", nivel_confianca = .95))
}
z_logistica <- function(dados, resposta, preditor, evento) {
  dados$ocorreu <- as.integer(as.character(dados[[resposta]]) == as.character(evento))
  ajuste <- glm(stats::reformulate(preditor, "ocorreu"), data = dados, family = binomial)
  unname(summary(ajuste)$coefficients[2, "z value"])
}
t_dois <- function(variancias_iguais, alternativa) {
  unname(t.test(peso_g ~ racao, data = dois, var.equal = variancias_iguais,
                alternative = alternativa)$statistic)
}

# O que muda entre as rotas: a função que escreve a chamada, a estatística
# do resultado e o que a tabela do teste traz no Word.
# Proporções: uma linha por peixe, a mesma tabela já contada e uma tabela
# digitada na tela, com contagens pequenas.
pescados <- data.frame(
  local = rep(c("Feira", "Mercado", "Restaurante"), c(40, 50, 45)),
  situacao = c(rep(c("Correto", "Trocado"), c(33, 7)), rep(c("Correto", "Trocado"), c(44, 6)),
               rep(c("Correto", "Trocado"), c(24, 21))))
pescados_contados <- as.data.frame(table(local = pescados$local, situacao = pescados$situacao),
                                   responseName = "contagem", stringsAsFactors = FALSE)
digitada <- qui_tabela_digitada(
  matrix(c(9, 2, 1, 8), 2, dimnames = list(c("Tanque A", "Tanque B"), c("Sadio", "Doente"))),
  "Tanque de cultivo", "Condição")
# O teste vai já escolhido, como a tela o registra.
item_qui <- function(df, resposta, grupos, frequencia = "", evento = "", teste = "auto", ...) {
  p <- list(resposta = resposta, grupos = grupos, frequencia = frequencia, evento = evento,
            teste = teste, rotulo_resposta = "", rotulo_grupos = "", titulo_grafico = "",
            nivel_confianca = .95, ...)
  p$teste_usado <- qui_escolher_teste(qui_tabela(df, p), teste)
  manual <- !is.null(p$tabela_digitada)
  list(id = "execucao_0001", tipo = "qui_quadrado", titulo = "Qui-quadrado",
    incluir_word = TRUE, estado_dependencia = "Atualizada",
    base_tipo = if (manual) "entrada_manual" else "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise", parametros = p)
}
x2 <- function(tabela) unname(suppressWarnings(chisq.test(tabela, correct = FALSE))$statistic)
x2_pescados <- function() x2(table(pescados$local, pescados$situacao))
item_digitada <- item_qui(digitada, "condicao", "tanque_de_cultivo", "contagem", "Doente",
                          tabela_digitada = digitada)
stopifnot(identical(item_digitada$parametros$teste_usado, "exato"),
  identical(qui_escolher_teste(table(pescados$local, pescados$situacao), "auto"), "qui_quadrado"),
  identical(qui_escolher_teste(matrix(c(200, 1, 2, 100, 1, 1), 2), "auto"), "monte_carlo"))

# Uma proporção e aderência: a razão sexual das lagostas da ClaRa (663 fêmeas e
# 794 machos), a mesma tabela já contada e, inventadas, as digitadas e a
# segregação 9:3:3:1 com poucos peixes, que os conjuntos não cobrem.
lagostas <- as.data.frame(clara::carregar_dados("lagostas_kelp_sexo"))
lagostas_contadas <- as.data.frame(table(sexo = lagostas$sexo), responseName = "n", stringsAsFactors = FALSE)
cruzamento <- data.frame(cor = rep(c("A", "B", "C", "D"), c(9, 6, 2, 1)), stringsAsFactors = FALSE)
tanque_digitado <- referencia_tabela_digitada(c("Sobreviveu" = 9, "Morreu" = 0), "Situação")
item_referencia <- function(tipo, df, resposta, frequencia = "", ...) {
  p <- list(resposta = resposta, variavel = resposta, frequencia = frequencia, rotulo_resposta = "",
            titulo_grafico = "", nivel_confianca = .95, desenho = "independente", ...)
  if (tipo == "aderencia") p$teste_usado <- referencia_escolher_teste(
    referencia_contagens(df, p), p$razao, p$teste)
  list(id = "execucao_0001", tipo = referencia_tipo_execucao(tipo), titulo = "Contra a referência",
    incluir_word = TRUE, estado_dependencia = "Atualizada",
    base_tipo = if (is.null(p$tabela_digitada)) "compartilhada" else "entrada_manual",
    base_id = "dados_analise", base_objeto = "dados_analise", parametros = p)
}
item_uma_digitada <- item_referencia("uma", tanque_digitado, "situacao", "contagem", evento = "Morreu",
  referencia = 0.3, hipotese = "menor", tabela_digitada = tanque_digitado)
item_1_1 <- item_referencia("aderencia", lagostas_contadas, "sexo", "n",
                            razao = c("fêmea" = 1, "macho" = 1), teste = "auto")
item_9331 <- item_referencia("aderencia", cruzamento, "cor",
                             razao = c(A = 9, B = 3, C = 3, D = 1), teste = "auto")
item_exato <- item_referencia("aderencia", tanque_digitado, "situacao", "contagem",
  razao = c("Sobreviveu" = 9, "Morreu" = 1), teste = "auto", tabela_digitada = tanque_digitado)
stopifnot(identical(item_1_1$parametros$teste_usado, "qui_quadrado"),
          identical(item_9331$parametros$teste_usado, "monte_carlo"),
          identical(item_exato$parametros$teste_usado, "exato"))

# Duas proporções e McNemar, com os conjuntos da ClaRa: a prevalência de
# parasitos em lebistes fêmeas e machos (0 e 1 na planilha), a proporção de
# fêmeas de lagosta em dois sítios, já contada, e a histologia contra a PCR
# nas mesmas garoupas, uma réplica por vez. As digitadas são inventadas, para
# os testes exatos.
lebistes <- as.data.frame(clara::carregar_dados("lebistes_parasitos"))
lebistes <- droplevels(lebistes[lebistes$sexo != "juvenil", ])
sitios <- as.data.frame(table(sitio = lagostas$sitio, sexo = lagostas$sexo),
                        responseName = "lagostas", stringsAsFactors = FALSE)
garoupas <- as.data.frame(clara::carregar_dados("garoupa_pcr_histologia"))
garoupas_1 <- garoupas[garoupas$replica == "1", ]
garoupas_2 <- as.data.frame(table(histologia = garoupas$histologia[garoupas$replica == "2"],
                                  pcr = garoupas$pcr[garoupas$replica == "2"]),
                            responseName = "peixes", stringsAsFactors = FALSE)
duas_digitada <- qui_tabela_digitada(
  matrix(c(9, 2, 1, 8), 2, dimnames = list(c("Tanque A", "Tanque B"), c("Sadio", "Doente"))),
  "Tanque de cultivo", "Condição")
pares_digitados <- qui_tabela_digitada(
  matrix(c(6, 1, 9, 4), 2, dimnames = list(c("não", "sim"), c("não", "sim"))), "Antes", "Depois")
item_duas <- function(tipo, df, linhas, colunas, evento, frequencia = "", hipotese = "bilateral", ...) {
  p <- c(if (tipo == "mcnemar") list(antes = linhas, depois = colunas, variavel_1 = linhas, variavel_2 = colunas)
         else list(grupos = linhas, resposta = colunas, grupo = linhas, sucesso = evento, desenho = "independente"),
         list(evento = evento, frequencia = frequencia, teste = "auto", hipotese = hipotese,
              nivel_confianca = .95, confianca = .95, correcao = FALSE, ...))
  list(id = "execucao_0001", tipo = duas_tipo_execucao(tipo), titulo = "Duas proporções",
    incluir_word = TRUE, estado_dependencia = "Atualizada",
    base_tipo = if (is.null(p$tabela_digitada)) "compartilhada" else "entrada_manual",
    base_id = "dados_analise", base_objeto = "dados_analise", parametros = duas_completar(df, p, tipo))
}
itens_duas <- list(
  lebistes = item_duas("duas", lebistes, "sexo", "presenca_parasito", "1", rotulo_evento = "peixes parasitados"),
  sitios = item_duas("duas", sitios, "sitio", "sexo", "fêmea", "lagostas", hipotese = "maior"),
  digitada = item_duas("duas", duas_digitada, "tanque_de_cultivo", "condicao", "Doente", "contagem",
                       tabela_digitada = duas_digitada),
  garoupas = item_duas("mcnemar", garoupas_1, "histologia", "pcr", "positivo",
                       rotulo_antes = "Histologia", rotulo_depois = "PCR"),
  contada = item_duas("mcnemar", garoupas_2, "histologia", "pcr", "positivo", "peixes", hipotese = "maior"),
  pares_digitados = item_duas("mcnemar", pares_digitados, "antes", "depois", "sim", "contagem",
                              tabela_digitada = pares_digitados))
stopifnot(identical(vapply(itens_duas, function(i) i$parametros$teste_usado, ""),
  c(lebistes = "qui_quadrado", sitios = "qui_quadrado", digitada = "exato",
    garoupas = "qui_quadrado", contada = "qui_quadrado", pares_digitados = "exato")))
duas_digitada_rodar <- function(df, p) duas_clara_rodar(p$tabela_digitada, p)

# Correlação, com os conjuntos da ClaRa: as estações das solhas do Báltico e
# os recifes de ostras, um por linha (a base repete as medidas do recife em
# cada levantamento).
solhas <- as.data.frame(clara::carregar_dados("solha_baltico_2008_t4"))
recifes <- as.data.frame(clara::carregar_dados("recifes_ostras_heatmap"))
recifes <- unique(recifes[c("id_recife", "area_2d", "rugosidade")])
stopifnot(!anyDuplicated(recifes$id_recife))
item_correlacao <- function(x, y, metodo, hipotese = "bilateral", rotulo_1 = "", rotulo_2 = "",
                            confianca = .95) {
  list(id = "execucao_0001", tipo = "correlacao", titulo = "Correlação",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(variavel_1 = x, variavel_2 = y, metodo = metodo, hipotese = hipotese,
      rotulo_1 = rotulo_1, rotulo_2 = rotulo_2, titulo_grafico = "", nivel_confianca = confianca))
}

# Descrição e frequências, com os três conjuntos da ClaRa: os pinguins (com
# faltantes), os lebistes (contagem muito assimétrica) e as lagostas.
pinguins <- as.data.frame(clara::carregar_dados("pinguins"))
lebistes_todos <- as.data.frame(clara::carregar_dados("lebistes_parasitos"))
lagostas_todas <- as.data.frame(clara::carregar_dados("lagostas_kelp_sexo"))
item_descricao <- function(variaveis, grupos, medida, rotulos = list(), casas = 2L,
                           amplitude = NA_real_, acumulada = FALSE) {
  list(id = "execucao_0001", tipo = "estatistica_descritiva", titulo = "Descrição",
    incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
    base_id = "dados_analise", base_objeto = "dados_analise",
    parametros = list(variaveis = variaveis, grupos = grupos, medida = medida,
      amplitude_classe = amplitude, acumulada = acumulada, rotulos = rotulos, casas = casas,
      titulo_grafico = ""))
}

# Curvas da pesca, com os conjuntos da ClaRa. A potência só dos Alfaro
# cultratus sai de uma base derivada, com o filtro da espécie na receita.
ruffes <- as.data.frame(clara::carregar_dados("ruffe_biometria"))
cangulos <- as.data.frame(clara::carregar_dados("cangulo_crescimento"))
neotropicais <- as.data.frame(clara::carregar_dados("peixes_neotropicais_biometria"))
haemulons <- as.data.frame(clara::carregar_dados("haemulon_crescimento"))
pargos <- as.data.frame(clara::carregar_dados("snapper_hg"))
secagem <- as.data.frame(clara::carregar_dados("secagem_bagre"))
solhas_idade <- as.data.frame(clara::carregar_dados("platycephalus_crescimento"))
molinesias <- as.data.frame(clara::carregar_dados("molinesias_crescimento"))
item_curva <- function(resposta, preditor, curva, referencia = NA_real_, rotulo_resposta = "",
                       rotulo_preditor = "", confianca = .95, base = NULL, grau = NA_integer_) {
  list(id = "execucao_0001", tipo = "curva", titulo = "Curva",
    incluir_word = TRUE, estado_dependencia = "Atualizada",
    base_tipo = if (is.null(base)) "compartilhada" else "derivada",
    base_id = base$id %||% "dados_analise", base_objeto = base$nome_r %||% "dados_analise",
    parametros = list(resposta = resposta, preditor = preditor, curva = curva, referencia = referencia, grau = grau,
      rotulo_resposta = rotulo_resposta, rotulo_preditor = rotulo_preditor, titulo_grafico = "",
      nivel_confianca = confianca))
}
# Um ramo com um filtro só, como a tela de bases derivadas o registra.
ramo_filtrado <- function(dados, nome, objeto, filtro) {
  bases <- bases_adicionar(bases_vazio(), bases_novo_registro("base_0001", nome, objeto, finalidade = "geral"))
  bases <- bases_adicionar_etapa(bases, "base_0001", "filtrar", filtro, dados)
  cache <- list(base_0001 = bases_recalcular_cache(dados, bases[[1]], 1L))
  list(id = "base_0001", nome_r = objeto, bases = bases_finalizar(bases, "base_0001", cache, 1L), cache = cache)
}
ramo_alfaro <- ramo_filtrado(neotropicais, "Só Alfaro cultratus", "base_alfaro",
  list(coluna = "especie", origem = "categorica", niveis = "Alfaro cultratus"))
# As molinésias foram medidas várias vezes: um peixe só sai numa base derivada.
ramo_molinesia <- ramo_filtrado(molinesias, "Só a molinésia m1_19", "base_m1_19",
  list(coluna = "id_peixe", origem = "categorica", niveis = "m1_19"))
assintota_de <- function(dados) unname(coef(nls(
  comprimento_padrao_cm ~ SSlogis(idade_dias, A, m, escala), dados))[1])
# O Linf sem o nls(): com k fixo, a curva é uma reta em exp(-k * idade), e
# optimize() procura o k de menor soma dos quadrados.
linf_de <- function(dados, y) {
  reta <- function(k) lm(dados[[y]] ~ exp(-k * dados$idade_anos))
  unname(coef(reta(optimize(function(k) deviance(reta(k)), c(0.01, 2), tol = 1e-10)$minimum))[1])
}
b_potencia <- function(dados, y, x) unname(coef(lm(log(dados[[y]]) ~ log(dados[[x]])))[2])

# O mesmo indivíduo em várias condições: o aroma da tilápia (Friedman), as
# percas em quatro saturações, com três peixes incompletos, e os esgana-gatas em
# quatro níveis de ruído, em que a esfericidade falha.
sensorial <- as.data.frame(clara::carregar_dados("tilapia_sensorial"))
aroma <- data.frame(id_avaliador = rep(sensorial$id_avaliador, 3),
  tratamento = rep(c("controle", "lippia", "ocimum"), each = nrow(sensorial)),
  nota = c(sensorial$aroma_controle, sensorial$aroma_lippia, sensorial$aroma_ocimum))
percas <- as.data.frame(clara::carregar_dados("percas_hipoxia"))
percas <- droplevels(subset(percas, grupo == "Aquecimento agudo a 23 °C" &
                              is.element(saturacao_ar_pct, c(30, 50, 70, 90))))
esgana <- as.data.frame(clara::carregar_dados("esgana_gata_ruido"))
item_repetidas <- function(tipo, parametros) list(id = "execucao_0001", tipo = tipo,
  titulo = "Medidas no mesmo indivíduo", incluir_word = TRUE, estado_dependencia = "Atualizada",
  base_tipo = "compartilhada", base_id = "dados_analise", base_objeto = "dados_analise",
  parametros = c(parametros, list(nivel_confianca = .95)))

# Subamostras: os três conjuntos da sessão 10. O esperado é o F do aov() com
# uma média por unidade.
enobieta <- as.data.frame(clara::carregar_dados("enobieta_baci"))
whitefish <- as.data.frame(clara::carregar_dados("whitefish_salinidade"))
caso_subamostras <- function(dados, resposta, fator, unidade, rotulos, arquivo, no_word) {
  item <- item_repetidas("anova_mista_subamostras", list(resposta = resposta, fator = fator,
    unidade = unidade, rotulo_resposta = rotulos[1], rotulo_grupos = rotulos[2],
    rotulo_unidade = rotulos[3], titulo_grafico = ""))
  item$titulo <- "ANOVA com subamostras"
  list(dados = dados, item = item, tela = subamostras_clara_rodar,
       esperado = function() {
         medias <- stats::aggregate(dados[[resposta]], list(g = factor(dados[[fator]]), u = dados[[unidade]]),
                                    mean, na.rm = TRUE)
         summary(aov(x ~ g, data = medias))[[1]][["F value"]][1]
       },
       import_info = list(source = "local", file_name = arquivo), no_word = no_word)
}

# Parcelas subdivididas: os três conjuntos da sessão 11 e um caso com blocos,
# simulado (não há conjunto real). O esperado é o F da interação do aov() com
# Error(), só com as parcelas completas.
ostras <- as.data.frame(clara::carregar_dados("recifes_ostras_heatmap"))
barragem <- stats::aggregate(riqueza_taxons ~ local_id + condicao + periodo,
                             data = droplevels(subset(enobieta, baci_elegivel)), FUN = mean)
set.seed(7)
tanques <- expand.grid(densidade = c("baixa", "alta"), racao = c("A", "B", "C"), bloco = 1:4,
                       stringsAsFactors = FALSE)
tanques$tanque <- paste0("B", tanques$bloco, tanques$racao)
tanques$ganho <- 20 + 2 * tanques$bloco + rep(rnorm(12, sd = 2), each = 2) + 4 * (tanques$racao == "C") -
  3 * (tanques$densidade == "alta") + rnorm(24)
caso_parcelas <- function(dados, colunas, rotulos, arquivo, no_word, bloco = "") {
  item <- item_repetidas("parcelas_subdivididas", list(resposta = colunas[1], fator_a = colunas[2],
    fator_b = colunas[3], parcela = colunas[4], bloco = bloco, rotulo_resposta = rotulos[1],
    rotulo_fator_a = rotulos[2], rotulo_fator_b = rotulos[3], rotulo_parcela = rotulos[4],
    titulo_grafico = ""))
  item$titulo <- "Parcelas subdivididas"
  list(dados = dados, item = item, tela = parcelas_clara_rodar,
       esperado = function() {
         d <- data.frame(y = dados[[colunas[1]]], a = factor(dados[[colunas[2]]]),
                         b = factor(dados[[colunas[3]]]), p = factor(dados[[colunas[4]]]))
         d <- droplevels(d[stats::ave(rep(1, nrow(d)), d$p, FUN = sum) == nlevels(droplevels(d$b)), ])
         summary(aov(y ~ a * b + Error(p), d))[["Error: Within"]][[1]][["F value"]][2]
       },
       import_info = list(source = "local", file_name = arquivo), no_word = no_word)
}

# Variâncias: os conjuntos da sessão 12. O esperado é o F do var.test(), o do
# Levene (a ANOVA das distâncias até a mediana) ou o qui-quadrado à mão.
pescada <- as.data.frame(clara::carregar_dados("captura_pescada_amarela"))
camaroes <- as.data.frame(clara::carregar_dados("camarao_vannamei_biometria"))
artemia_racao <- as.data.frame(clara::carregar_dados("artemia_racao"))
adelie <- as.data.frame(clara::carregar_dados("pinguins"))
adelie <- subset(adelie, especie == "Adelie")
caso_variancias <- function(dados, parametros, esperado, arquivo, no_word, tipo = "duas", ...) {
  item <- item_repetidas(variancias_tipo_execucao(tipo), utils::modifyList(
    list(alternativa = "two.sided", normalidade = "auto", titulo_grafico = ""), parametros))
  item$titulo <- "Variâncias"
  c(list(dados = dados, item = item, tela = function(df, p) variancias_clara_rodar(df, p, tipo),
         esperado = esperado, import_info = list(source = "local", file_name = arquivo), no_word = no_word), list(...))
}

# Contagens: os conjuntos da sessão 13. O esperado é o qui-quadrado da razão de
# verossimilhança do preditor, por drop1() no glm() ou no glm.nb().
recifes_riqueza <- as.data.frame(clara::carregar_dados("recifes_ostras_heatmap"))
salvelino_ovos <- as.data.frame(clara::carregar_dados("salvelino_formalina_remocao"))
molinesias_parasitos <- as.data.frame(clara::carregar_dados("molinesias_parasitos"))
larvas_captura <- as.data.frame(clara::carregar_dados("larvas_peixes_captura"))
doses <- local({
  set.seed(5)
  data.frame(dose_mg_l = rep(1:20, 3), copepodes = stats::rpois(60, exp(3 - 0.08 * rep(1:20, 3))))
})
caso_contagem <- function(dados, parametros, formula, arquivo, no_word, ...) {
  familia <- parametros$familia_usada
  item <- item_repetidas(contagem_tipo_execucao(familia), utils::modifyList(
    list(familia = "auto", titulo_grafico = "", preditor_numerico = FALSE), parametros))
  item$titulo <- "Contagens"
  esperado <- function() {
    dados <- dados
    modelo <- if (identical(familia, "poisson")) stats::glm(formula, stats::poisson(), dados) else
      MASS::glm.nb(formula, data = dados)
    environment(modelo$terms) <- environment()
    utils::tail(stats::drop1(modelo, test = "LRT")$LRT, 1)
  }
  c(list(dados = dados, item = item, tela = contagem_clara_rodar, esperado = esperado, tolerancia = 1e-6,
         import_info = list(source = "local", file_name = arquivo), no_word = no_word), list(...))
}

# PCA, com cinco conjuntos da ClaRa: tamanho e forma, medidas do barbo, água em
# unidades diferentes, com e sem padronizar, e ácidos graxos (mais variáveis
# que aquários). O esperado é a proporção da CP1, direto do prcomp().
caso_pca <- function(dados, variaveis, componentes, arquivo, no_word, ..., padronizar = TRUE, no_script = NULL) {
  p <- modifyList(list(variaveis = variaveis, padronizar = padronizar, retencao = "automatica",
    componentes_usadas = componentes, grupo = "", eixos = c(1L, 2L), setas = 10L, rotulos = list(),
    titulo_grafico = ""), list(...))
  list(dados = dados, tela = pca_clara_rodar,
    item = list(id = "execucao_0001", tipo = "pca", titulo = "PCA", incluir_word = TRUE,
      estado_dependencia = "Atualizada", base_tipo = "compartilhada", base_id = "dados_analise",
      base_objeto = "dados_analise", parametros = p),
    esperado = function() {
      d <- prcomp(na.omit(dados[variaveis]), scale. = padronizar)$sdev^2
      100 * d[1] / sum(d)
    },
    casas = 1, import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}

# Agrupamentos, com quatro conjuntos: presas e as médias por espécie, com nomes
# nas pontas; caranguejos, que o automático não corta; e barbos com faltantes.
# O esperado é a correlação cofenética, direto do dist(), hclust() e cophenetic().
caso_hca <- function(dados, variaveis, quantos, arquivo, no_word, ..., padronizar = TRUE,
                     ligacao = "ward", distancia = "euclidiana", no_script = NULL) {
  p <- modifyList(list(variaveis = variaveis, padronizar = padronizar, distancia = distancia,
    ligacao = ligacao, corte = "automatico", numero_grupos_usado = quantos, grupo = "", nomes = "",
    rotulos = list(), titulo_grafico = ""), list(...))
  list(dados = dados, tela = agrupamento_clara_rodar,
    item = list(id = "execucao_0001", tipo = "hca", titulo = "Agrupamento", incluir_word = TRUE,
      estado_dependencia = "Atualizada", base_tipo = "compartilhada", base_id = "dados_analise",
      base_objeto = "dados_analise", parametros = p),
    esperado = function() {
      x <- as.matrix(na.omit(dados[variaveis]))
      d <- distancias_de(x, p)
      cor(d, cophenetic(hclust(d, c(ward = "ward.D2", media = "average", completa = "complete")[[ligacao]])))
    },
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}
# K-means, com quatro conjuntos: os três peixes, os caranguejos sem o tamanho,
# as trutas e os barbos, que o automático não divide. O esperado é a parte da
# variação entre os grupos, direto do kmeans().
caso_kmeans <- function(dados, variaveis, quantos, arquivo, no_word, ..., padronizar = TRUE, no_script = NULL) {
  p <- modifyList(list(variaveis = variaveis, padronizar = padronizar, setas = 5L, corte = "automatico",
    numero_grupos_usado = quantos, grupo = "", rotulos = list(), titulo_grafico = ""), list(...))
  list(dados = dados, tela = function(df, p) agrupamento_clara_rodar(df, p, "kmeans"),
    item = list(id = "execucao_0001", tipo = "kmeans", titulo = "K-means", incluir_word = TRUE,
      estado_dependencia = "Atualizada", base_tipo = "compartilhada", base_id = "dados_analise",
      base_objeto = "dados_analise", parametros = p),
    esperado = function() {
      x <- as.matrix(na.omit(dados[variaveis]))
      if (padronizar) x <- scale(x)
      set.seed(1)
      k <- kmeans(x, quantos, nstart = 50, iter.max = 100)
      100 * k$betweenss / k$totss
    },
    casas = NA,
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}
presas <- as.data.frame(clara::carregar_dados("qfasa_presas"))
acidos <- c("c14.0", "c16.0", "c16.1w7", "c18.0", "c18.1w9", "c18.1w7", "c20.1w9", "c20.5w3",
            "c22.1w11", "c22.6w3")
especies_presas <- aggregate(presas[acidos], list(especie = presas$Species), mean)
caranguejos <- as.data.frame(clara::carregar_dados("crabs_morfometria"))
formas <- caranguejos
formas[5:9] <- log(caranguejos[5:9]) - rowMeans(log(caranguejos[5:9]))
formas$forma_sexo <- paste(caranguejos$forma_cor, caranguejos$sexo, sep = ", ")
peixes <- as.data.frame(clara::carregar_dados("peixes_morfometria_multivariada"))
barbos <- as.data.frame(clara::carregar_dados("morfometria_barbo"))
barbos_com_falta <- barbos
barbos_com_falta$comprimento_cabeca[c(4, 60)] <- NA
lago <- as.data.frame(clara::carregar_dados("lago_vitoria"))
trutas <- as.data.frame(clara::carregar_dados("truta_acidos_graxos"))
agua <- c("temperatura_c", "nitrogenio_total_ugl", "fosforo_total_ugl", "nitrato_ugl", "nitrito_ugl",
          "fosforo_reativo_ugl", "silica_ugl", "amonio_ugl", "clorofila_a", "alcalinidade_mgl", "dureza_mgl",
          "oxigenio_dissolvido_mgl", "condutividade_uscm")

# PCoA, NMDS e PERMANOVA, com os macroinvertebrados dos rios (uma coluna por
# espécie), os pinguins, as trutas, os barbos e os caranguejos. O esperado vem
# direto do cmdscale(), do metaMDS() e do adonis2().
rios <- as.data.frame(clara::carregar_dados("enobieta_baci"))
taxons <- grep("^n_", names(rios), value = TRUE)
rios_campanha <- aggregate(rios[taxons], rios[c("local_id", "campanha", "condicao")], mean)
medidas_pinguim <- c("comprimento_bico_mm", "profundidade_bico_mm", "comprimento_nadadeira_mm", "massa_g")
distancias_de <- function(x, p) switch(p$distancia,
  bray_curtis = vegan::vegdist(if (identical(p$transformar, "raiz")) sqrt(x) else x, "bray"),
  jaccard = vegan::vegdist(x, "jaccard", binary = TRUE),
  dist(if (isTRUE(p$padronizar)) scale(x) else x, c(euclidiana = "euclidean", manhattan = "manhattan")[[p$distancia]]))
item_distancias <- function(tipo, p) list(id = "execucao_0001", tipo = tipo, titulo = tipo, incluir_word = TRUE,
  estado_dependencia = "Atualizada", base_tipo = "compartilhada", base_id = "dados_analise",
  base_objeto = "dados_analise", parametros = p)
caso_mapa <- function(dados, variaveis, metodo, arquivo, no_word, ..., no_script = NULL) {
  p <- modifyList(list(variaveis = variaveis, prefixo = "", metodo = metodo, distancia = "euclidiana",
    dimensoes = 2L, eixos = c(1L, 2L), grupo = "", contorno = TRUE, setas = 8L, rotulos = list(),
    titulo_grafico = ""), list(...))
  nmds <- metodo == "nmds"
  list(dados = dados, tela = escalonamento_clara_rodar, item = item_distancias("escalonamento", p),
    estatistica = if (nmds) "resultado$verificacoes$valor[1]" else "100 * resultado$variancia$proporcao[1]",
    esperado = function() {
      d <- distancias_de(na.omit(dados[variaveis]), p)
      if (nmds) {
        set.seed(1)
        return(suppressWarnings(vegan::metaMDS(d, k = p$dimensoes, trymax = 50, trace = 0))$stress)
      }
      autovalores <- cmdscale(d, eig = TRUE)$eig
      100 * autovalores[1] / sum(autovalores[autovalores > 0])
    },
    casas = if (nmds) 3 else 1, tolerancia = 1e-6,
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}
caso_permanova <- function(dados, variaveis, grupo, arquivo, no_word, ..., no_script = NULL) {
  p <- modifyList(list(variaveis = variaveis, prefixo = "", grupo = grupo, unidade = "", distancia = "euclidiana",
    permutacoes = 999L, semente = 1L, ajuste_p = "holm", setas = 8L, rotulos = list(), titulo_grafico = ""), list(...))
  list(dados = dados, tela = permanova_clara_rodar, item = item_distancias("permanova", p),
    esperado = function() {
      usadas <- na.omit(dados[unique(c(variaveis, grupo, p$unidade[nzchar(p$unidade)]))])
      if (nzchar(p$unidade)) usadas <- aggregate(usadas[variaveis], usadas[c(p$unidade, grupo)], mean)
      d <- distancias_de(usadas[variaveis], p)
      vegan::adonis2(d ~ usadas[[grupo]], permutations = 9)$F[1]
    },
    tolerancia = 1e-6,
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}

# Regressão múltipla, com os cinco conjuntos da sessão 18: com categoria, com a
# ordem da coleta, com colinearidade e com uma linha que muda a conclusão. O
# esperado é o F do modelo, direto do lm().
abalone_adultos <- as.data.frame(clara::carregar_dados("abalone_adultos"))
solha_2008 <- as.data.frame(clara::carregar_dados("solha_baltico_2008_t4"))
camarao_biometria <- as.data.frame(clara::carregar_dados("camarao_vannamei_biometria"))
caso_multipla <- function(dados, resposta, preditores, arquivo, no_word, ..., referencia = list(), no_script = NULL) {
  p <- modifyList(list(resposta = resposta, preditores = preditores, referencia = referencia, cor = "",
    rotulos = list(), titulo_grafico = "", autocorrelacao = FALSE, nivel_confianca = .95), list(...))
  list(dados = dados, tela = multipla_clara_rodar, item = item_distancias("regressao_multipla", p),
    esperado = function() unname(summary(lm(reformulate(preditores, resposta), dados))$fstatistic[1]),
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}

# Superfície de resposta: o experimento com o máximo impreciso (artêmia), a sela, o ponto fora dos dados, a curva desnecessária,
# a falta de ajuste e o máximo que se relata. O último usa dados SIMULADOS, só
# para o teste: nenhum conjunto da ClaRa tem um máximo a relatar. O esperado é o
# F da segunda ordem, direto do anova().
artemia_eclosao <- as.data.frame(clara::carregar_dados("artemia_eclosao"))
trutas_crescimento <- as.data.frame(clara::carregar_dados("truta_riacho_crescimento"))
set.seed(19)
tanques_simulados <- expand.grid(temperatura = c(20, 23, 26, 29, 32), salinidade = c(10, 15, 20, 25, 30), tanque = 1:3)
tanques_simulados$sobrevivencia <- round(88 - .55 * (tanques_simulados$temperatura - 26.5)^2 -
  .13 * (tanques_simulados$salinidade - 19)^2 + rnorm(75, 0, 4), 1)
caso_doses <- function(dados, resposta, doses, arquivo, no_word, ..., no_script = NULL) {
  p <- modifyList(list(resposta = resposta, doses = doses, blocos = "", unidade = "", grau = "auto", titulo_grafico = "",
    rotulo_resposta = "", rotulo_doses = "", rotulo_unidade = "", nivel_confianca = .95), list(...))
  # O grau automático vai escrito, como a tela o registra.
  p <- doses_clara_rodar(dados, p)$parametros
  list(dados = dados, tela = doses_clara_rodar, item = item_distancias("doses", p),
    esperado = function() {
      d <- na.omit(dados[c(resposta, doses, if (nzchar(p$blocos)) p$blocos, if (nzchar(p$unidade)) p$unidade)])
      names(d) <- c("y", "x", if (nzchar(p$blocos)) "b", if (nzchar(p$unidade)) "u")
      if (nzchar(p$unidade)) d <- aggregate(y ~ x + u, d, mean)
      anova(if (nzchar(p$blocos)) lm(y ~ b + factor(x), d) else lm(y ~ factor(x), d))["factor(x)", "F value"]
    },
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}
camarao_saponina <- as.data.frame(clara::carregar_dados("camarao_saponina"))
# Doses: quatro doses com subamostras (o principal), o máximo que se relata, o mínimo fora da faixa, a reta escolhida na tela, as
# subamostras no tanque e os blocos. O último usa dados SIMULADOS, só para o teste.
tilapias_nanno <- as.data.frame(clara::carregar_dados("tilapia_microalgas"))
tilapias_tetra <- tilapias_nanno[tilapias_nanno$tipo_microalga != "nannochloropsis", ]
tilapias_nanno <- tilapias_nanno[tilapias_nanno$tipo_microalga != "tetraselmis", ]
whitefish_tanques <- as.data.frame(clara::carregar_dados("whitefish_salinidade"))
whitefish_tanques$tanque <- paste(whitefish_tanques$id_tanque, whitefish_tanques$grupo_temperatura)
set.seed(20)
doses_simuladas <- expand.grid(bloco = paste0("B", 1:4), dose = c(0, 5, 10, 20, 40))
doses_simuladas$peso <- round(20 + .9 * doses_simuladas$dose - .018 * doses_simuladas$dose^2 +
  c(-2, 0, 1, 3)[as.integer(doses_simuladas$bloco)] + rnorm(20), 2)
# Tendência no tempo: vários pontos com meses faltando, em porcentagem; a série em que
# ignorar a autocorrelação mudaria a conclusão; um ponto só; e a planilha do Monitoramento.
caso_tendencia <- function(dados, resposta, data, arquivo, no_word, ..., no_script = NULL) {
  p <- modifyList(list(resposta = resposta, data = data, pontos = "", mudanca = "unidade", titulo_grafico = "",
    rotulo_resposta = "", rotulo_pontos = "", nivel_confianca = .95), list(...))
  list(dados = dados, tela = tendencia_clara_rodar, item = item_distancias("tendencia", p), tolerancia = 1e-4,
    esperado = function() tendencia_esperada(dados, p),
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}
caso_superficie <- function(dados, resposta, preditores, arquivo, no_word, ..., no_script = NULL) {
  p <- modifyList(list(resposta = resposta, preditores = preditores, rotulos = list(), titulo_grafico = "",
    falta_de_ajuste = FALSE, autocorrelacao = FALSE, nivel_confianca = .95), list(...))
  list(dados = dados, tela = superficie_clara_rodar, item = item_distancias("superficie", p),
    esperado = function() {
      d <- na.omit(dados[c(resposta, preditores)]); names(d) <- c("y", "a", "b")
      anova(lm(y ~ a + b, d), lm(y ~ a + b + I(a^2) + I(b^2) + a:b, d))$F[2]
    },
    import_info = list(source = "local", file_name = arquivo), no_word = no_word, no_script = no_script)
}

rotas_info <- list(
  tendencia_clara = list(chamada = exportacao_tendencia_clara_chamada, figura = exportacao_tendencia_clara_figura,
    estatistica = "resultado$tendencia$t", tabela = "Autocorrelação", resumo = "Anos"),
  doses_clara = list(chamada = exportacao_doses_clara_chamada, figura = exportacao_doses_clara_figura,
    estatistica = "resultado$anova$f[nrow(resultado$anova) - 1]", tabela = "quadrático", resumo = "Pela curva"),
  superficie_clara = list(chamada = exportacao_superficie_clara_chamada,
    figura = exportacao_superficie_clara_figura,
    estatistica = "resultado$testes$f[2]", tabela = "Segunda ordem", resumo = "B de -1 a 1"),
  multipla_clara = list(chamada = exportacao_multipla_clara_chamada,
    figura = exportacao_multipla_clara_figura,
    estatistica = "resultado$ajuste$f", tabela = "IC 95%", resumo = "R² parcial"),
  escalonamentos_clara = list(chamada = exportacao_escalonamento_clara_chamada,
    figura = exportacao_escalonamento_clara_figura,
    estatistica = "100 * resultado$variancia$proporcao[1]", tabela = "Representação (%)", resumo = "vegan"),
  permanova_clara = list(chamada = exportacao_permanova_clara_chamada,
    figura = exportacao_permanova_clara_figura,
    estatistica = "resultado$permanova$f[1]", tabela = "Dispersão", resumo = "Mais perto do seu (%)"),
  pca_clara = list(chamada = exportacao_pca_clara_chamada,
    figura = exportacao_pca_clara_figura,
    estatistica = "100 * resultado$variancia$proporcao[1]", tabela = "Representação (%)",
    resumo = "Variação acumulada (%)"),
  agrupamentos_clara = list(chamada = exportacao_hca_clara_chamada,
    figura = exportacao_hca_clara_figura,
    estatistica = "with(resultado$verificacoes, valor[verificacao == 'correlação cofenética'])",
    tabela = "Separação (%)", resumo = "Rousseeuw"),
  kmeans_clara = list(chamada = exportacao_hca_clara_chamada,
    figura = exportacao_hca_clara_figura,
    estatistica = "100 * resultado$modelo$betweenss / resultado$modelo$totss",
    tabela = "Separação (%)", resumo = "Hartigan"),
  contagem_clara = list(chamada = exportacao_contagem_clara_chamada,
    figura = exportacao_contagem_clara_figura,
    estatistica = "tail(resultado$teste$qui2, 1)", tabela = "RT", resumo = "Zeros"),
  variancias_clara = list(chamada = exportacao_variancias_clara_chamada,
    figura = exportacao_variancias_clara_figura,
    estatistica = "resultado$teste$f", tabela = "Razão", resumo = "CV (%)"),
  parcelas_clara = list(chamada = exportacao_parcelas_clara_chamada,
    figura = exportacao_parcelas_clara_figura,
    estatistica = "resultado$caminhos$f[3]", tabela = "Erro entre subparcelas", resumo = "IC"),
  subamostras_clara = list(chamada = exportacao_subamostras_clara_chamada,
    figura = exportacao_subamostras_clara_figura,
    estatistica = "resultado$anova$f[1]", tabela = "Entre unidades (resíduo)", resumo = "Subamostras"),
  curva_clara = list(chamada = exportacao_curva_clara_chamada,
    figura = exportacao_curva_clara_figura,
    estatistica = "resultado$coeficientes$estimativa[2]", tabela = "IC 95%", resumo = "R²"),
  descricao_clara = list(chamada = exportacao_descricao_clara_chamada,
    figura = exportacao_descricao_clara_figura,
    estatistica = "resultado$resumo$media[1]", tabela = "n", resumo = "Mínimo"),
  correlacao_clara = list(chamada = exportacao_correlacao_clara_chamada,
    figura = exportacao_correlacao_clara_figura,
    estatistica = "resultado$teste$coeficiente", tabela = "IC 95%", resumo = "Mínimo a máximo"),
  duas_proporcoes_clara = list(chamada = exportacao_duas_clara_chamada,
    figura = exportacao_duas_clara_figura,
    estatistica = "resultado$teste$estatistica", tabela = "p.p.", resumo = "Total"),
  proporcoes_referencia_clara = list(chamada = exportacao_referencia_clara_chamada,
    figura = exportacao_referencia_clara_figura,
    estatistica = "resultado$teste$p", tabela = "Referência", resumo = "IC"),
  proporcoes_clara = list(chamada = exportacao_proporcoes_clara_chamada,
    figura = exportacao_proporcoes_clara_figura,
    estatistica = "resultado$teste$estatistica", tabela = "GL", resumo = "Total"),
  anova_clara = list(chamada = exportacao_anova_clara_chamada,
    figura = function(item, forma) exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, forma),
    estatistica = "resultado$anova$f[1]", tabela = "Resíduo"),
  teste_t_clara = list(chamada = exportacao_teste_t_clara_chamada,
    figura = function(item, forma) exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, forma),
    estatistica = "resultado$teste$t[1]", tabela = "Diferença"),
  teste_t_sem_grupos_clara = list(chamada = exportacao_t_sem_grupos_clara_chamada,
    figura = function(item, forma) exportacao_grafico_medias_chamada(NULL, forma, grupos = FALSE),
    estatistica = "resultado$teste$t[1]", tabela = "Referência"),
  logistica_clara = list(chamada = exportacao_logistica_clara_chamada,
    figura = exportacao_logistica_clara_figura,
    estatistica = "resultado$coeficientes$z[2]", tabela = "RC, IC",
    resumo = "Probabilidade"),
  regressao_clara = list(chamada = exportacao_regressao_clara_chamada,
    figura = exportacao_regressao_clara_figura,
    estatistica = "resultado$coeficientes$t[2]", tabela = "Intercepto",
    resumo = "R² ajustado"),
  # As retas por grupo: a mesma função, com grupos. Confere o F das inclinações.
  retas_clara = list(chamada = exportacao_regressao_clara_chamada,
    figura = exportacao_regressao_clara_figura,
    estatistica = "resultado$teste$f[1]", tabela = "Inclinações das retas",
    resumo = "Inclinação"),
  medianas_clara = list(chamada = exportacao_medianas_clara_chamada,
    figura = exportacao_medianas_clara_figura,
    estatistica = "resultado$teste$deslocamento", tabela = "Deslocamento",
    resumo = "Q1 a Q3"),
  friedman_clara = list(chamada = exportacao_repetidas_clara_chamada,
    figura = exportacao_repetidas_clara_figura,
    estatistica = "resultado$teste$x2", tabela = "GL", resumo = "Posto médio"),
  repetidas_clara = list(chamada = exportacao_repetidas_clara_chamada,
    figura = exportacao_repetidas_clara_figura,
    estatistica = "resultado$teste$f", tabela = "Resíduo"),
  medianas_pareadas_clara = list(chamada = exportacao_wilcoxon_clara_chamada,
    figura = exportacao_wilcoxon_clara_figura,
    estatistica = "resultado$teste$deslocamento", tabela = "Deslocamento",
    resumo = "Q1 a Q3"),
  experimento_clara = list(chamada = exportacao_experimento_clara_chamada,
    figura = function(item, forma) exportacao_grafico_medias_chamada(item$parametros$titulo_grafico, forma),
    estatistica = "resultado$anova$f[resultado$anova$fonte == \"racao\"]", tabela = "CV"),
  ancova_clara = list(chamada = exportacao_ancova_clara_chamada,
    figura = exportacao_ancova_clara_figura,
    estatistica = "resultado$anova$f[resultado$anova$fonte == \"racao\"]",
    tabela = "Peso inicial (g)", resumo = "Média ajustada"),
  fatorial_clara = list(chamada = exportacao_fatorial_clara_chamada,
    figura = exportacao_fatorial_clara_figura,
    estatistica = "resultado$anova$f[resultado$anova$fonte == \"racao:temperatura\"]",
    tabela = "CV", resumo = "Média")
)

# Os casos de cada rota: os dados, as escolhas da tela, a tela que roda e o
# esperado, calculado direto com o R, sem a ClaRa.
casos <- list(
  # PCA: explorar_semelhancas().
  pca_clara = list(
    caranguejos = caso_pca(caranguejos, names(caranguejos)[5:9], 3L, "caranguejos.xlsx", "eixo geral",
      retencao = "numero", grupo = "sexo", eixos = c(2L, 3L), titulo_grafico = "Tamanho e forma",
      rotulos = list(largura_lobo_frontal_mm = "Lobo frontal", largura_posterior_mm = "Largura posterior",
                     comprimento_carapaca_mm = "Comprimento", largura_carapaca_mm = "Largura",
                     profundidade_corpo_mm = "Profundidade", sexo = "Sexo"),
      no_script = c("colorir_por   = sexo", "eixos         = c(2, 3)", "colMeans(na.rm = TRUE)",
                    'sexo = factor(sexo, levels = c("fêmea", "macho"))')),
    barbos = caso_pca(barbos_com_falta, names(barbos)[vapply(barbos, is.numeric, NA)], 2L, "barbos.xlsx",
      "2 ficaram de fora", grupo = "populacao"),
    lago = caso_pca(lago, agua, 4L, "lago.xlsx", "análise paralela", grupo = "estacao"),
    lago_sem_padronizar = caso_pca(lago, agua, 2L, "lago.xlsx", "domina a CP1", padronizar = FALSE,
      retencao = "numero", setas = 0L, no_script = "padronizar  = FALSE"),
    trutas = caso_pca(trutas, grep("_pct$", names(trutas), value = TRUE), 2L, "trutas.xlsx",
      "total fixo", grupo = "dieta", setas = 8L)
  ),
  # Agrupamento: formar_grupos(metodo = "hierarquico").
  agrupamentos_clara = list(
    presas = caso_hca(presas, acidos, 8L, "presas.xlsx", "o número de cada grupo", grupo = "Species", corte = "numero",
      rotulos = list(Species = "a espécie", c14.0 = "14:0"), titulo_grafico = "Presas marinhas",
      no_script = c('ligacao          = "ward"', "grupo_conhecido  = Species", "resultado$concordancia",
                    "colMeans(na.rm = TRUE)")),
    especies_com_nomes = caso_hca(especies_presas, acidos, 3L, "especies.xlsx", "por escolha do estudo",
      padronizar = FALSE, ligacao = "media", corte = "numero", nomes = "especie",
      no_script = "nomes_por     = especie"),
    caranguejos_sem_corte = c(tabela = "Todas (n = 200)", resumo = "Todas", caso_hca(caranguejos, names(caranguejos)[5:9], 1L, "caranguejos.xlsx",
      "não foi cortada", grupo = "sexo", no_script = "numero_grupos    = 1")),
    rios_bray = caso_hca(rios_campanha, taxons, 2L, "rios.xlsx", "Bray-Curtis", prefixo = "n_", corte = "numero",
      distancia = "bray_curtis", transformar = "raiz", ligacao = "media", grupo = "condicao",
      no_script = c('starts_with("n_")', 'transformar      = "raiz"')),
    barbos = caso_hca(barbos_com_falta, names(barbos)[vapply(barbos, is.numeric, NA)], 3L, "barbos.xlsx",
      "2 ficaram de fora", grupo = "populacao", corte = "numero", distancia = "manhattan",
      ligacao = "completa")
  ),
  # PCoA e NMDS: explorar_semelhancas(metodo = "pcoa" ou "nmds").
  escalonamentos_clara = list(
    rios_pcoa = caso_mapa(rios_campanha, taxons, "pcoa", "rios.xlsx", "raiz quadrada", prefixo = "n_",
      distancia = "bray_curtis", transformar = "raiz", grupo = "condicao", rotulos = list(condicao = "Condição"),
      no_script = c('starts_with("n_")', 'transformar = "raiz"', "contorno      = TRUE", "das 10 primeiras variáveis, de 78")),
    rios_nmds = caso_mapa(rios_campanha, taxons, "nmds", "rios.xlsx", "stress", prefixo = "n_",
      distancia = "bray_curtis", transformar = "raiz", grupo = "condicao", titulo_grafico = "Rios",
      no_script = 'metodo      = "nmds"'),
    rios_jaccard = caso_mapa(rios_campanha, taxons, "pcoa", "rios.xlsx", "presença", prefixo = "n_",
      distancia = "jaccard", grupo = "condicao", contorno = FALSE, setas = 0L, no_script = "contorno      = FALSE"),
    pinguins_tres_eixos = caso_mapa(pinguins, medidas_pinguim, "pcoa", "pinguins.xlsx", "PCoA3", padronizar = TRUE,
      dimensoes = 3L, eixos = c(1L, 3L), grupo = "especie",
      rotulos = list(massa_g = "Massa (g)", especie = "Espécie"), no_script = "eixos         = c(1, 3)"),
    barbos_nmds = caso_mapa(barbos_com_falta, names(barbos)[vapply(barbos, is.numeric, NA)], "nmds", "barbos.xlsx",
      "2 ficaram de fora", distancia = "manhattan", padronizar = FALSE)
  ),
  # PERMANOVA: comparar_perfis().
  # Superfície de resposta: modelar_superficie().
  tendencia_clara = list(
    tubaroes = caso_tendencia(as.data.frame(clara::carregar_dados("cpue_tubarao")), "cpue", "data", "cpue_tubarao.xlsx",
      "diminuiu ao longo do tempo", pontos = "embarcacao", mudanca = "porcentagem", rotulo_resposta = "CPUE",
      rotulo_pontos = "Embarcação", titulo_grafico = "CPUE de tubarões em três embarcações",
      no_script = c("De 09/01/1995 a 20/12/2007", "resultado$por_ponto", "resultado$caminhos")),
    pescada = caso_tendencia(as.data.frame(clara::carregar_dados("captura_pescada_amarela")), "peso_balanca", "mes_ano",
      "pescada.xlsx", "não houve evidência", pontos = "embarcacao", rotulo_resposta = "Captura (kg)", rotulo_pontos = "Embarcação"),
    anchova = caso_tendencia(as.data.frame(clara::carregar_dados("anchova_norte_california")), "desembarque_lb", "data",
      "anchova.xlsx", "não foi a mesma no período todo", mudanca = "porcentagem", nivel_confianca = .9,
      rotulo_resposta = "Desembarque (lb)", no_script = "Um ponto só"),
    monitoramento = caso_tendencia(tendencia_planilha_monitoramento(), "captura_kg", "data_prevista", "monitoramento.xlsx",
      "diminuiu ao longo do tempo", pontos = "local", rotulo_resposta = "Captura (kg)", rotulo_pontos = "Porto",
      no_script = "Nenhum tratamento foi registrado")
  ),
  doses_clara = list(
    saponina = caso_doses(camarao_saponina, "sod_u_ml", "saponina_g_kg", "camarao_saponina.xlsx",
      "máxima em Saponina (g/kg) = 6,35", unidade = "tanque", rotulo_unidade = "tanque",
      rotulo_resposta = "SOD (U/mL)", rotulo_doses = "Saponina (g/kg)",
      no_script = c("unidade         = tanque", "grau            = 2", "a Trilha escolheu pelos testes")),
    maximo = caso_doses(tilapias_nanno, "sobrevivencia_pct", "nivel_substituicao_pct", "tilapia.xlsx",
      "máxima em Microalga na ração (%) = 35,8", titulo_grafico = "Microalga na ração da tilápia",
      rotulo_resposta = "Sobrevivência (%)", rotulo_doses = "Microalga na ração (%)",
      no_script = c("grau            = 2", "a Trilha escolheu pelos testes")),
    fora = caso_doses(tilapias_nanno, "peso_final_medio_g", "nivel_substituicao_pct", "tilapia.xlsx", "fora"),
    reta = caso_doses(tilapias_tetra, "triglicerideos_mg_dl", "nivel_substituicao_pct", "tilapia.xlsx", "falta de ajuste",
      grau = "1", rotulo_resposta = "Triglicerídeos (mg/dL)", rotulo_doses = "Microalga na ração (%)",
      no_script = "você escolheu na tela"),
    tanques = caso_doses(whitefish_tanques, "lactato_mmol_l", "salinidade_ppt", "whitefish.xlsx", "média das suas subamostras",
      unidade = "tanque", rotulo_unidade = "tanque", rotulo_resposta = "Lactato (mmol/L)", rotulo_doses = "Salinidade (ppt)",
      no_script = c("unidade         = tanque", "grau            = 0")),
    blocos = caso_doses(doses_simuladas, "peso", "dose", "simulados.xlsx", "blocos casualizados", blocos = "bloco",
      titulo_grafico = "Dados simulados", nivel_confianca = .99, rotulo_resposta = "Peso (g)", rotulo_doses = "Dose (g/kg)",
      no_script = "blocos          = bloco")
  ),
  superficie_clara = list(
    artemia = caso_superficie(artemia_eclosao, "eclosao_pct", c("fotoperiodo_h", "temperatura_c"), "artemia.xlsx",
      "confiança", titulo_grafico = "Eclosão da artêmia por luz e temperatura",
      rotulos = list(eclosao_pct = "Eclosão (%)", fotoperiodo_h = "Luz (horas por dia)", temperatura_c = "Temperatura (°C)"),
      no_script = "avaliar_falta_de_ajuste = FALSE"),
    sela = caso_superficie(solha_2008, "log_cpue_g", c("temperatura_fundo_c", "salinidade"), "solha.xlsx", "é uma sela",
      rotulos = list(log_cpue_g = "ln(CPUE)", temperatura_fundo_c = "Temperatura do fundo (°C)", salinidade = "Salinidade"),
      no_script = c("avaliar_falta_de_ajuste = FALSE", "grafico_contornos(")),
    fora = caso_superficie(solha_2008, "log_cpue_g", c("oxigenio_dissolvido_mg_l", "profundidade_m"), "solha.xlsx",
      "fica fora da região medida", autocorrelacao = TRUE, no_script = "avaliar_autocorrelacao"),
    camaroes = caso_superficie(camarao_biometria, "peso_g", c("comprimento_cm", "cefalotorax_cm"), "camaroes.xlsx",
      "falta de ajuste", falta_de_ajuste = TRUE, no_script = "avaliar_falta_de_ajuste = TRUE"),
    trutas = caso_superficie(trutas_crescimento, "crescimento_especifico_pct_dia", c("racao_g", "massa_inicial_g"),
      "trutas.xlsx", "o acaso da amostra", nivel_confianca = .99),
    simulados = caso_superficie(tanques_simulados, "sobrevivencia", c("temperatura", "salinidade"), "simulados.xlsx",
      "O ponto de máximo da superfície fica em Temperatura (°C) = 26,", falta_de_ajuste = TRUE,
      titulo_grafico = "Dados simulados",
      rotulos = list(sobrevivencia = "Sobrevivência (%)", temperatura = "Temperatura (°C)", salinidade = "Salinidade"))
  ),
  # Regressão múltipla: modelar_resposta().
  multipla_clara = list(
    pinguins = caso_multipla(pinguins, "massa_g", c("comprimento_nadadeira_mm", "comprimento_bico_mm",
        "profundidade_bico_mm", "especie"), "pinguins.xlsx", "2 foram excluídas", referencia = list(especie = "Gentoo"),
      cor = "especie", rotulos = list(massa_g = "Massa (g)", comprimento_nadadeira_mm = "Nadadeira (mm)",
        comprimento_bico_mm = "Bico, comprimento (mm)", profundidade_bico_mm = "Bico, profundidade (mm)",
        especie = "Espécie"),
      no_script = c('referencia      = c(especie = "Gentoo")', "# Contagens de especie:", "colorir_por         = especie")),
    solha = caso_multipla(solha_2008, "log_cpue_g", c("temperatura_fundo_c", "salinidade", "oxigenio_dissolvido_mg_l", "profundidade_m"), "solha.xlsx",
      "Durbin-Watson", autocorrelacao = TRUE, titulo_grafico = "Solha no Báltico",
      no_script = "avaliar_autocorrelacao = TRUE"),
    abalone = c(tabela = "IC 99%", caso_multipla(abalone_adultos, "peso_carne_g", c("comprimento_mm", "diametro_mm", "altura_mm"),
      "abalone.xlsx", "colinearidade alta", nivel_confianca = .99)),
    camaroes = caso_multipla(camarao_biometria, "peso_g", c("comprimento_cm", "cefalotorax_cm"), "camaroes.xlsx",
      "depende da linha 65"),
    barbos = caso_multipla(barbos_com_falta, "altura_maxima_corpo", c("distancia_dorsal_pelvica", "comprimento_cabeca",
        "diametro_horizontal_olho", "comprimento_pre_anal"), "barbos.xlsx", "altura_maxima_corpo",
      rotulos = list(comprimento_cabeca = "Cabeça (mm)"))
  ),
  permanova_clara = list(
    rios_com_unidade = caso_permanova(rios, taxons, "condicao", "rios.xlsx", "11 unidades", prefixo = "n_",
      unidade = "local_id", distancia = "bray_curtis", transformar = "raiz",
      rotulos = list(condicao = "Condição", local_id = "Local"),
      no_script = c("unidade        = local_id", 'rotulo_unidade = "Local"', "pseudorreplicação")),
    pinguins = caso_permanova(pinguins, medidas_pinguim, "especie", "pinguins.xlsx", "2 ficaram de fora", padronizar = TRUE,
      rotulos = list(massa_g = "Massa (g)", especie = "Espécie"), titulo_grafico = "Pinguins"),
    trutas = caso_permanova(trutas, grep("_pct$", names(trutas), value = TRUE), "dieta", "trutas.xlsx", "tão poucas",
      distancia = "bray_curtis", transformar = "nenhuma", ajuste_p = "bh"),
    barbos = caso_permanova(barbos, names(barbos)[vapply(barbos, is.numeric, NA)], "populacao", "barbos.xlsx",
      "Os dois testes foram significativos", padronizar = TRUE, ajuste_p = "bonferroni"),
    dois_grupos = caso_permanova(caranguejos, names(caranguejos)[5:9], "sexo", "caranguejos.xlsx", "Manhattan",
      distancia = "manhattan", padronizar = FALSE, setas = 0L)
  ),
  # K-means: formar_grupos(metodo = "kmeans").
  kmeans_clara = list(
    peixes = caso_kmeans(peixes, names(peixes)[vapply(peixes, is.numeric, NA)], 3L, "peixes.xlsx",
      "Com um começo só", grupo = "especie", titulo_grafico = "Três peixes", rotulos = list(especie = "a espécie"),
      no_script = c('metodo           = "kmeans"', "grupo_conhecido  = especie", "resultado$comecos",
                    "grafico_semelhancas(", "setas         = 5")),
    formas = caso_kmeans(formas, names(formas)[5:9], 4L, "formas.xlsx", "hierárquico de Ward",
      grupo = "forma_sexo", corte = "numero",
      rotulos = list(largura_lobo_frontal_mm = "Lobo frontal", largura_posterior_mm = "Largura posterior",
                     comprimento_carapaca_mm = "Comprimento", largura_carapaca_mm = "Largura",
                     profundidade_corpo_mm = "Profundidade", forma_sexo = "a forma e o sexo")),
    trutas = caso_kmeans(trutas, grep("_pct$", names(trutas), value = TRUE), 2L, "trutas.xlsx",
      "pesa mais a que varia mais", padronizar = FALSE, corte = "numero", setas = 0L,
      no_script = "setas         = 0"),
    barbos_sem_divisao = c(tabela = "Todas (n = 98)", resumo = "Todas", caso_kmeans(barbos_com_falta,
      names(barbos)[vapply(barbos, is.numeric, NA)], 1L, "barbos.xlsx", "não foram divididas",
      grupo = "populacao", no_script = "numero_grupos    = 1"))
  ),
  # Descrição: descrever_variaveis(). O esperado é a média, a mediana ou a
  # contagem, direto do R.
  descricao_clara = list(
    pinguins = list(dados = pinguins,
      item = item_descricao(c("massa_g", "comprimento_bico_mm"), c("especie", "sexo"), "media",
        list(massa_g = "Massa (g)", comprimento_bico_mm = "Bico (mm)", especie = "Espécie", sexo = "Sexo"), 1L),
      tela = descricao_clara_rodar, casas = 1,
      esperado = function() with(pinguins, mean(massa_g[which(especie == "Adelie" & sexo == "fêmea")])),
      import_info = list(source = "local", file_name = "pinguins.xlsx"),
      no_word = "11 linhas da base ficaram de fora"),
    lebistes_mediana = list(dados = lebistes_todos,
      item = item_descricao("contagem_parasitos", "trecho_rio", "mediana",
        list(contagem_parasitos = "Parasitos por peixe", trecho_rio = "Trecho do rio"), 0L),
      tela = descricao_clara_rodar, tabela = "Q1 a Q3", casas = 0,
      estatistica = "resultado$resumo$maximo[1]",
      esperado = function() max(split(lebistes_todos$contagem_parasitos, lebistes_todos$trecho_rio)[[1]]),
      import_info = list(source = "local", file_name = "lebistes.xlsx"), no_word = "Trecho do rio"),
    lebistes_frequencias = list(dados = lebistes_todos, resumo = "%",
      item = item_descricao(c("sexo", "trecho_rio"), character(), "frequencias"),
      tela = descricao_clara_rodar, casas = 0,
      estatistica = "resultado$frequencias$n[1]",
      esperado = function() as.vector(table(lebistes_todos$sexo))[1],
      import_info = list(source = "local", file_name = "lebistes.xlsx"), no_word = "trecho_rio"),
    lagostas_mes = list(dados = lagostas_todas, resumo = "%",
      item = item_descricao("mes_nome", "sexo", "frequencias", list(mes_nome = "Mês", sexo = "Sexo")),
      tela = descricao_clara_rodar, casas = 0,
      estatistica = "resultado$frequencias$n[1]",
      esperado = function() sum(lagostas_todas$mes_nome == "setembro" & lagostas_todas$sexo == "fêmea"),
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "setembro"),
    lagostas_classes = list(dados = lagostas_todas, resumo = "%",
      item = item_descricao("comprimento_cefalotorax_mm", character(), "frequencias",
        list(comprimento_cefalotorax_mm = "Comprimento (mm)"), amplitude = 5, acumulada = TRUE),
      tela = descricao_clara_rodar, casas = 0,
      estatistica = "max(resultado$frequencias$n)",
      esperado = function() max(table(floor(lagostas_todas$comprimento_cefalotorax_mm / 5))),
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "45 a 50"),
    lagostas_medidas = list(dados = lagostas_todas,
      item = item_descricao("comprimento_cefalotorax_mm", c("sitio", "sexo"), "media",
        list(comprimento_cefalotorax_mm = "Comprimento (mm)", sitio = "Sítio", sexo = "Sexo")),
      tela = descricao_clara_rodar,
      esperado = function() with(lagostas_todas, mean(comprimento_cefalotorax_mm[
        sitio == levels(as.factor(sitio))[1] & sexo == levels(as.factor(sexo))[1]])),
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "Sítio")
  ),
  # Curvas: modelar_curva(). O esperado é o b do lm() nos logaritmos e o Linf
  # de linf_de(), que não usa o nls().
  curva_clara = list(
    ruffe = list(dados = ruffes, tela = curva_clara_rodar,
      item = item_curva("peso_g", "comprimento_total_mm", "potencia", 3, "Peso (g)", "Comprimento total (mm)"),
      esperado = function() b_potencia(ruffes, "peso_g", "comprimento_total_mm"),
      import_info = list(source = "local", file_name = "ruffe.xlsx"), no_word = "Referência"),
    cangulo_so_estima = list(dados = cangulos, tela = curva_clara_rodar, tabela = "IC 90%", casas = 3,
      item = item_curva("peso_medio_g", "comprimento_cm", "potencia", confianca = .90),
      esperado = function() b_potencia(cangulos, "peso_medio_g", "comprimento_cm"),
      import_info = list(source = "local", file_name = "cangulo.xlsx"), no_word = "peso_medio_g"),
    alfaro_derivada = list(dados = neotropicais, ramo = ramo_alfaro, tela = curva_clara_rodar,
      item = item_curva("peso_g", "comprimento_padrao_mm", "potencia", 3, "Peso (g)",
                        "Comprimento padrão (mm)", base = ramo_alfaro),
      esperado = function() b_potencia(neotropicais[which(neotropicais$especie == "Alfaro cultratus"), ],
                                       "peso_g", "comprimento_padrao_mm"),
      no_script = c("filter(", "Alfaro cultratus", "stopifnot(nrow(base) == 101L)"),
      import_info = list(source = "local", file_name = "neotropicais.xlsx"), no_word = "alométrico positivo"),
    haemulon = list(dados = haemulons, tela = curva_clara_rodar,
      item = item_curva("comprimento_total_mm", "idade_anos", "von_bertalanffy",
                        rotulo_resposta = "Comprimento total (mm)", rotulo_preditor = "Idade (anos)"),
      # O nls() para com uma tolerância própria.
      estatistica = "resultado$coeficientes$estimativa[1]", tolerancia = 1e-5,
      esperado = function() linf_de(haemulons, "comprimento_total_mm"),
      import_info = list(source = "local", file_name = "haemulon.xlsx"), no_word = "pseudo-R²"),
    pargo = list(dados = pargos, tela = curva_clara_rodar,
      item = item_curva("comprimento_cm", "idade_anos", "von_bertalanffy"),
      # O nls() para com uma tolerância própria.
      estatistica = "resultado$coeficientes$estimativa[1]", tolerancia = 1e-5,
      esperado = function() linf_de(pargos, "comprimento_cm"),
      import_info = list(source = "local", file_name = "pargo.xlsx"), no_word = "Linf"),
    secagem = list(dados = secagem, tela = curva_clara_rodar,
      item = item_curva("energia_mj", "tempo_min", "exponencial",
                        rotulo_resposta = "Energia (MJ)", rotulo_preditor = "Tempo (min)"),
      esperado = function() unname(coef(lm(log(energia_mj) ~ tempo_min, secagem))[2]),
      import_info = list(source = "local", file_name = "secagem.xlsx"), casas = NA, no_word = "0,003935"),
    solha = list(dados = solhas_idade, tela = curva_clara_rodar,
      item = item_curva("comprimento_cm", "idade_decimal", "logaritmica",
                        rotulo_resposta = "Comprimento (cm)", rotulo_preditor = "Idade (anos)"),
      esperado = function() unname(coef(lm(comprimento_cm ~ log(idade_decimal), solhas_idade))[2]),
      import_info = list(source = "local", file_name = "solha.xlsx"), no_word = "dobra"),
    cangulo_parabola = list(dados = cangulos, tela = curva_clara_rodar,
      item = item_curva("peso_medio_g", "comprimento_cm", "polinomial", grau = 2L,
                        rotulo_resposta = "Peso (g)", rotulo_preditor = "Comprimento (cm)"),
      esperado = function() unname(coef(lm(peso_medio_g ~ comprimento_cm + I(comprimento_cm^2), cangulos))[2]),
      no_script = c("grau            = 2", "resultado$vertice", "vertice             = resultado$vertice"),
      import_info = list(source = "local", file_name = "cangulo.xlsx"), no_word = "polinomial de grau 2"),
    cangulo_cubica = list(dados = cangulos, tela = curva_clara_rodar, casas = 3,
      item = item_curva("peso_medio_g", "comprimento_cm", "polinomial", grau = 3L),
      esperado = function() unname(coef(lm(peso_medio_g ~ poly(comprimento_cm, 3, raw = TRUE), cangulos))[2]),
      import_info = list(source = "local", file_name = "cangulo.xlsx"), no_word = "polinomial de grau 3"),
    molinesia = list(dados = molinesias, tela = curva_clara_rodar,
      item = item_curva("comprimento_padrao_cm", "idade_dias", "logistica",
                        rotulo_resposta = "Comprimento padrão (cm)", rotulo_preditor = "Idade (dias)"),
      estatistica = "resultado$coeficientes$estimativa[1]", tolerancia = 1e-5,
      esperado = function() assintota_de(molinesias),
      import_info = list(source = "local", file_name = "molinesias.xlsx"), no_word = "não são independentes"),
    molinesia_derivada = list(dados = molinesias, ramo = ramo_molinesia, tela = curva_clara_rodar,
      item = item_curva("comprimento_padrao_cm", "idade_dias", "logistica",
                        rotulo_resposta = "Comprimento padrão (cm)", rotulo_preditor = "Idade (dias)",
                        base = ramo_molinesia),
      estatistica = "resultado$coeficientes$estimativa[1]", tolerancia = 1e-5,
      esperado = function() assintota_de(molinesias[molinesias$id_peixe == "m1_19", ]),
      no_script = c("filter(", "m1_19", "stopifnot(nrow(base) == 38L)"),
      import_info = list(source = "local", file_name = "molinesias.xlsx"), no_word = "Ponto médio")
  ),
  # Correlação: correlacionar(). O esperado é o coeficiente
  # do cor(), direto do R.
  correlacao_clara = list(
    pearson = list(dados = solhas,
      item = item_correlacao("profundidade_m", "temperatura_fundo_c", "pearson",
                             rotulo_1 = "Profundidade (m)", rotulo_2 = "Temperatura do fundo (°C)"),
      tela = correlacao_clara_rodar,
      esperado = function() cor(solhas$profundidade_m, solhas$temperatura_fundo_c),
      import_info = list(source = "local", file_name = "solhas.xlsx"), no_word = "Shapiro-Wilk"),
    spearman = list(dados = solhas,
      item = item_correlacao("oxigenio_dissolvido_mg_l", "cpue_g", "spearman",
                             rotulo_1 = "Oxigênio dissolvido (mg/L)", rotulo_2 = "CPUE de solha (g)"),
      tela = correlacao_clara_rodar,
      esperado = function() cor(solhas$oxigenio_dissolvido_mg_l, solhas$cpue_g, method = "spearman"),
      import_info = list(source = "local", file_name = "solhas.xlsx"), no_word = "ρ de Spearman"),
    spearman_menor = list(dados = recifes, tabela = "IC 90%",
      item = item_correlacao("area_2d", "rugosidade", "spearman", "menor", confianca = .90),
      tela = correlacao_clara_rodar,
      esperado = function() cor(recifes$area_2d, recifes$rugosidade, method = "spearman"),
      import_info = list(source = "local", file_name = "recifes.xlsx"), no_word = "Teste unilateral")
  ),
  # Duas proporções e McNemar: comparar_proporcoes() com o evento. O esperado é
  # o qui-quadrado do prop.test() ou do mcnemar.test(), sem correção, ou o p.
  duas_proporcoes_clara = list(
    lebistes = list(dados = lebistes, item = itens_duas$lebistes, tela = duas_clara_rodar,
      esperado = function() unname(prop.test(c(722, 501), c(1951, 1520), correct = FALSE)$statistic),
      import_info = list(source = "local", file_name = "lebistes.xlsx"), no_word = "peixes parasitados"),
    sitios = list(dados = sitios, item = itens_duas$sitios, tela = duas_clara_rodar,
      esperado = function() x2(table(lagostas$sitio, lagostas$sexo)),
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "SWB"),
    digitada = list(dados = bagres, item = itens_duas$digitada, tela = duas_digitada_rodar,
      esperado = function() x2(matrix(c(9, 2, 1, 8), 2)), no_word = "Tanque B"),
    garoupas = list(dados = garoupas_1, item = itens_duas$garoupas, tela = duas_clara_rodar,
      esperado = function() 48^2 / 52,
      import_info = list(source = "local", file_name = "garoupas.xlsx"), no_word = "Histologia"),
    mcnemar_contado = list(dados = garoupas_2, item = itens_duas$contada, tela = duas_clara_rodar,
      esperado = function() 25^2 / 31,
      import_info = list(source = "local", file_name = "garoupas.xlsx"), no_word = "discordantes"),
    pares_digitados = list(dados = bagres, item = itens_duas$pares_digitados, tela = duas_digitada_rodar,
      estatistica = "resultado$teste$p", casas = 3,
      esperado = function() binom.test(9, 10)$p.value, no_word = "exato")
  ),
  # Uma proporção e aderência: comparar_proporcoes(referencia = ). O esperado
  # é o p do binom.test() ou o qui-quadrado do chisq.test().
  proporcoes_referencia_clara = list(
    uma = list(dados = lagostas, item = item_referencia("uma", lagostas, "sexo", evento = "fêmea",
        referencia = 0.5, hipotese = "bilateral"),
      tela = referencia_clara_rodar, estatistica = "resultado$teste$proporcao", casas = NA,
      esperado = function() 663 / 1457,
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "45,5%"),
    uma_digitada = list(dados = bagres, item = item_uma_digitada,
      tela = function(df, p) referencia_clara_rodar(p$tabela_digitada, p), casas = 3,
      esperado = function() binom.test(0, 9, 0.3, alternative = "less")$p.value, no_word = "Morreu"),
    razao_1_1 = list(dados = lagostas_contadas, item = item_1_1, tela = referencia_clara_rodar,
      estatistica = "resultado$teste$estatistica", tabela = "GL",
      esperado = function() unname(chisq.test(c(663, 794))$statistic),
      import_info = list(source = "local", file_name = "lagostas.xlsx"), no_word = "fêmea"),
    monte_carlo = list(dados = cruzamento, item = item_9331, tela = referencia_clara_rodar,
      estatistica = "resultado$teste$estatistica", tabela = "GL",
      esperado = function() unname(suppressWarnings(chisq.test(c(9, 6, 2, 1), p = c(9, 3, 3, 1) / 16))$statistic),
      import_info = list(source = "local", file_name = "cruzamento.xlsx"), no_word = "Monte Carlo"),
    exato = list(dados = bagres, item = item_exato,
      tela = function(df, p) referencia_clara_rodar(p$tabela_digitada, p),
      tabela = "Sobreviveu", casas = 3,
      esperado = function() binom.test(9, 9, 0.9)$p.value, no_word = "exato")
  ),
  # Qui-quadrado: comparar_proporcoes(). O esperado é o qui-quadrado de
  # Pearson sem correção, que a tabela traz também com o p exato. Na tabela
  # digitada, os dados do projeto são os da tela, e não os importados.
  proporcoes_clara = list(
    observacoes = list(dados = pescados, item = item_qui(pescados, "situacao", "local", evento = "Trocado"),
      tela = proporcoes_clara_rodar, esperado = x2_pescados,
      import_info = list(source = "local", file_name = "pescados.xlsx"), no_word = "Trocado"),
    contada = list(dados = pescados_contados,
      item = item_qui(pescados_contados, "situacao", "local", "contagem"),
      tela = proporcoes_clara_rodar, esperado = x2_pescados,
      import_info = list(source = "local", file_name = "pescados.xlsx"), no_word = "Restaurante"),
    monte_carlo = list(dados = pescados,
      item = item_qui(pescados, "situacao", "local", teste = "monte_carlo"),
      tela = proporcoes_clara_rodar, esperado = x2_pescados,
      import_info = list(source = "local", file_name = "pescados.xlsx"), no_word = "Monte Carlo"),
    digitada = list(dados = bagres, item = item_digitada,
      tela = function(df, p) proporcoes_clara_rodar(p$tabela_digitada, p),
      esperado = function() x2(matrix(c(9, 2, 1, 8), 2)), no_word = "Tanque B")
  ),
  anova_clara = list(
    classica = list(dados = bagres, item = item_anova("classica"), tela = anova_clara_rodar,
      esperado = f_anova),
    welch = list(dados = bagres, item = item_anova("welch"), tela = anova_clara_rodar,
      esperado = function() unname(oneway.test(peso_g ~ racao, data = bagres)$statistic)),
    automatico = list(dados = bagres, item = item_anova("auto", "classica"), tela = anova_clara_rodar,
      esperado = f_anova)
  ),
  teste_t_clara = list(
    welch_bilateral = list(dados = dois, item = item_t(FALSE, "two.sided"),
      tela = teste_t_clara_rodar, esperado = function() t_dois(FALSE, "two.sided")),
    student_maior = list(dados = dois, item = item_t(TRUE, "greater"),
      tela = teste_t_clara_rodar, esperado = function() t_dois(TRUE, "greater")),
    # A ANOVA com dois grupos sai pela rota do teste t.
    anova_dois_grupos = list(dados = dois, item = item_anova("classica", dados = dois),
      tela = anova_clara_rodar, esperado = function() t_dois(TRUE, "two.sided"))
  ),
  # Uma amostra e pareado: comparar_medias() com referencia, ou com antes
  # e depois. No Word, a tabela do teste traz a referência ou a comparação.
  teste_t_sem_grupos_clara = list(
    uma_amostra = list(dados = tilapias, item = item_t_sem_grupos("one_val", "two.sided"),
      tela = function(df, p) teste_t_sem_grupos_clara_rodar(df, "one_val", p),
      esperado = function() t_sem_grupos("one_val", "two.sided"),
      import_info = list(source = "local", file_name = "tilapias.xlsx"), no_word = "45"),
    pareado_maior = list(dados = tilapias, item = item_t_sem_grupos("paired", "greater"),
      tela = function(df, p) teste_t_sem_grupos_clara_rodar(df, "paired", p),
      esperado = function() t_sem_grupos("paired", "greater"), tabela = "Comparação",
      import_info = list(source = "local", file_name = "tilapias.xlsx"),
      no_word = "Diferença (peso_final − peso_inicial)")
  ),
  regressao_clara = list(
    reta = list(dados = barbos, item = item_reta(), tela = regressao_clara_rodar,
      esperado = t_inclinacao,
      import_info = list(source = "package", package_dataset = "morfometria_barbo")),
    # A cor por população não muda a reta; o Durbin-Watson entra no roteiro.
    cor_e_ordem = list(dados = barbos, item = item_reta("populacao", FALSE, TRUE),
      tela = regressao_clara_rodar, esperado = t_inclinacao,
      import_info = list(source = "package", package_dataset = "morfometria_barbo"))
  ),
  # Uma reta por grupo, nas três conclusões: inclinações diferentes
  # (caranguejos, pinguins pela nadadeira), paralelas e uma reta só.
  retas_clara = lapply(list(
    caranguejos = list("crabs_morfometria", "largura_posterior_mm", "comprimento_carapaca_mm", "sexo",
      c("Largura posterior (mm)", "Comprimento da carapaça (mm)", "Sexo"), "inclinações das retas diferiram"),
    pinguins_bico = list("pinguins", "comprimento_bico_mm", "massa_g", "especie",
      c("Comprimento do bico (mm)", "Massa (g)", "Espécie"), "Alturas das retas"),
    abalones = list("abalone_adultos", "diametro_mm", "comprimento_mm", "sexo",
      c("Diâmetro (mm)", "Comprimento (mm)", "Sexo"), "uma reta só descreve os grupos"),
    pinguins_nadadeira = list("pinguins", "massa_g", "comprimento_nadadeira_mm", "especie",
      c("", "", ""), "Adelie e Gentoo")), function(k) {
    dados <- as.data.frame(clara::carregar_dados(k[[1]]))
    list(dados = dados, tela = regressao_clara_rodar, no_word = k[[6]],
      item = list(id = "execucao_0001", tipo = "regressao_linear", titulo = "Retas por grupo",
        incluir_word = TRUE, estado_dependencia = "Atualizada", base_tipo = "compartilhada",
        base_id = "dados_analise", base_objeto = "dados_analise",
        parametros = list(resposta = k[[2]], preditor = k[[3]], grupo = k[[4]],
          tipo_modelo = "linear", regressao_por_grupo = TRUE, nivel_confianca = .95,
          avaliar_autocorrelacao = FALSE, mostrar_equacao = TRUE, titulo_personalizado = "",
          rotulo_resposta = k[[5]][1], rotulo_preditor = k[[5]][2], rotulo_grupo = k[[5]][3]),
        saidas_word = c("narrativa", "tabela", "grafico")),
      esperado = function() anova(lm(reformulate(k[[3]], k[[2]]), dados) |>
                                    update(as.formula(paste("~ . +", k[[4]]))),
                                  lm(reformulate(paste(k[[3]], k[[4]], sep = "*"), k[[2]]), dados))$F[2],
      import_info = list(source = "package", package_origem = "clara", package_dataset = k[[1]]))
  }),
  # Regressão logística: prever_ocorrencia(). No Word, os pontos da curva
  # pelo nome (L50, L95, T50).
  logistica_clara = list(
    texto = list(dados = adelias,
      item = item_logistica("sexo", "massa_g", "macho", "texto",
                            c(0.5, 0.95), "M", "ser macho", "Massa (g)"),
      tela = logistica_clara_rodar,
      esperado = function() z_logistica(adelias, "sexo", "massa_g", "macho"),
      import_info = list(source = "local", file_name = "adelias.xlsx"), no_word = "M95"),
    logica = list(dados = adelias,
      item = item_logistica("femea", "massa_g", "TRUE", "logico", 0.5, "M"),
      tela = logistica_clara_rodar,
      esperado = function() z_logistica(adelias, "femea", "massa_g", TRUE),
      import_info = list(source = "local", file_name = "adelias.xlsx"), no_word = "M50")
  ),
  medianas_clara = list(
    mw_bilateral = list(dados = artemias, item = item_mw("two.sided"), tela = medianas_clara_rodar,
      esperado = function() deslocamento_mw("two.sided"),
      import_info = list(source = "package", package_dataset = "artemia_racao")),
    mw_maior = list(dados = artemias, item = item_mw("greater"), tela = medianas_clara_rodar,
      esperado = function() deslocamento_mw("greater"),
      import_info = list(source = "package", package_dataset = "artemia_racao")),
    # O Kruskal-Wallis sai pela mesma rota; a estatística conferida é o H, e
    # o Word diz o ajuste do Dunn.
    kw_holm = list(dados = bagres, item = item_kw("holm"),
      tela = function(df, p) medianas_clara_rodar(df, p, "kruskal_wallis"), tabela = "GL",
      esperado = h_kruskal, estatistica = "resultado$teste$h", no_word = "Holm"),
    kw_bonferroni = list(dados = bagres, item = item_kw("bonferroni"),
      tela = function(df, p) medianas_clara_rodar(df, p, "kruskal_wallis"), tabela = "GL",
      esperado = h_kruskal, estatistica = "resultado$teste$h", no_word = "Bonferroni")
  ),
  # Wilcoxon pareado: comparar_medianas() com antes e depois. No Word, o
  # resumo traz a linha da diferença.
  medianas_pareadas_clara = list(
    bilateral = list(dados = tilapias, item = item_wilcoxon("two.sided"),
      tela = function(df, p) medianas_clara_rodar(df, p, "wilcoxon_pareado"),
      esperado = function() deslocamento_wilcoxon("two.sided"),
      import_info = list(source = "local", file_name = "tilapias.xlsx"),
      no_word = "Diferença (peso_final − peso_inicial)"),
    maior = list(dados = tilapias, item = item_wilcoxon("greater"),
      tela = function(df, p) medianas_clara_rodar(df, p, "wilcoxon_pareado"),
      esperado = function() deslocamento_wilcoxon("greater"),
      import_info = list(source = "local", file_name = "tilapias.xlsx"),
      no_word = "Wilcoxon pareado unilateral")
  ),
  # Friedman: comparar_medianas() com o indivíduo.
  friedman_clara = list(
    aroma = list(dados = aroma, item = item_repetidas("friedman", list(resposta = "nota",
        condicao = "tratamento", bloco = "id_avaliador", ajuste_p = "holm",
        rotulo_resposta = "Nota do aroma", rotulo_grupos = "Tratamento do filé")),
      tela = function(df, p) repetidas_clara_rodar(df, p, "friedman"),
      esperado = function() unname(friedman.test(nota ~ tratamento | id_avaliador, aroma)$statistic),
      import_info = list(source = "local", file_name = "sensorial.xlsx"), no_word = "Kendall")
  ),
  # Medidas repetidas: comparar_medidas_repetidas(). As percas sem
  # correção, com três peixes fora; os esgana-gatas, corrigidos.
  repetidas_clara = list(
    percas_sem_correcao = list(dados = percas, item = item_repetidas("anova_medidas_repetidas",
        list(resposta = "consumo_o2_mg_kg_h", momento = "saturacao_ar_pct", sujeito = "id_peixe",
             correcao = "auto", esfericidade_usada = TRUE, titulo_grafico = "",
             rotulo_resposta = "Consumo de O2 (mg/kg/h)", rotulo_grupos = "Saturação do ar (%)")),
      tela = repetidas_clara_rodar,
      esperado = function() {
        medidas <- table(percas$id_peixe[!is.na(percas$consumo_o2_mg_kg_h)])
        completos <- names(which(medidas == 4))
        d <- percas[is.element(percas$id_peixe, completos), ]
        summary(aov(consumo_o2_mg_kg_h ~ factor(saturacao_ar_pct) + Error(factor(id_peixe)), d))[[
          "Error: Within"]][[1]][["F value"]][1]
      },
      import_info = list(source = "local", file_name = "percas.xlsx"),
      no_script = "esfericidade    = TRUE", no_word = "Mauchly"),
    esgana_corrigida = list(dados = esgana, item = item_repetidas("anova_medidas_repetidas",
        list(resposta = "velocidade_mm_s", momento = "ruido_visual", sujeito = "id_peixe",
             correcao = "auto", esfericidade_usada = FALSE, titulo_grafico = "",
             rotulo_resposta = "Velocidade (mm/s)", rotulo_grupos = "Ruído visual")),
      tela = repetidas_clara_rodar,
      esperado = function() summary(aov(velocidade_mm_s ~ ruido_visual + Error(factor(id_peixe)),
        esgana))[["Error: Within"]][[1]][["F value"]][1],
      import_info = list(source = "local", file_name = "esgana.xlsx"), no_word = "Greenhouse")
  ),
  # Subamostras: comparar_medias() com a unidade. Equilibrado, com a variância
  # entre unidades em zero e com números diferentes de subamostras.
  subamostras_clara = list(
    riqueza = caso_subamostras(subset(enobieta, campanha == "2017-11"), "riqueza_taxons", "condicao",
      "local_id", c("Riqueza de táxons", "Condição", "Local"), "enobieta.xlsx", "deu o mesmo resultado"),
    shannon = caso_subamostras(subset(enobieta, campanha == "2020-11"), "shannon", "condicao",
      "local_id", c("Diversidade de Shannon", "Condição", "Local"), "enobieta.xlsx", "estimada em zero"),
    osmolaridade = caso_subamostras(subset(whitefish, dia == 252), "osmolaridade_total_mosm",
      "salinidade_ppt", "id_tanque", c("Osmolaridade (mOsm)", "Salinidade", "Tanque"),
      "whitefish.xlsx", "de 2 a 3 por unidade")
  ),
  # Contagens: modelar_contagem(), com o Poisson, a binomial
  # negativa, o esforço, o ajuste, três categorias e um preditor numérico.
  contagem_clara = list(
    recifes = caso_contagem(recifes_riqueza, list(resposta = "riqueza_especies_zona", preditor = "estacao",
        familia_usada = "poisson", rotulo_resposta = "Riqueza de espécies", rotulo_preditor = "Estação"),
      riqueza_especies_zona ~ estacao, "recifes.xlsx", "28,3% menor", no_script = 'familia         = "poisson"'),
    salvelino = caso_contagem(salvelino_ovos, list(resposta = "ovos_eclodidos", preditor = "remocao_semanal",
        ajuste = "formalina", esforco = "ovos_iniciais", familia_usada = "binomial_negativa",
        rotulo_resposta = "Ovos eclodidos", rotulo_preditor = "Remoção semanal",
        rotulo_esforco = "ovo incubado", rotulo_ajuste = "Formalina"),
      ovos_eclodidos ~ formalina + remocao_semanal + offset(log(ovos_iniciais)), "salvelino.xlsx", "8,88 vezes",
      no_script = c("esforco         = ovos_iniciais", "# semanal, descontado o efeito de Formalina?",
                    'formalina = factor(formalina, levels = c("sem", "com"))')),
    molinesias = caso_contagem(molinesias_parasitos, list(resposta = "parasitos_total_n", preditor = "especie",
        ajuste = "local", familia_usada = "binomial_negativa", rotulo_resposta = "Parasitos por peixe"),
      parasitos_total_n ~ local + especie, "molinesias.xlsx", "não há excesso de zeros"),
    larvas = caso_contagem(larvas_captura, list(resposta = "numero_larvas", preditor = "local", ajuste = "estacao",
        esforco = "esforco_h", familia_usada = "binomial_negativa", rotulo_resposta = "Larvas",
        rotulo_preditor = "Local", rotulo_esforco = "hora", rotulo_ajuste = "Estação"),
      numero_larvas ~ estacao + local + offset(log(esforco_h)), "larvas.xlsx", "ajuste de Tukey"),
    doses = caso_contagem(doses, list(resposta = "copepodes", preditor = "dose_mg_l", preditor_numerico = TRUE,
        familia_usada = "poisson", rotulo_resposta = "Copépodes", rotulo_preditor = "Dose (mg/L)"),
      copepodes ~ dose_mg_l, "doses.xlsx", "A cada unidade", resumo = "mediana")
  ),
  # Variâncias: comparar_variancias(), pelo F, pelo Levene, unilateral e contra
  # uma referência, pelos dois caminhos.
  variancias_clara = list(
    pescada = caso_variancias(pescada, list(resposta = "peso_balanca", grupo = "periodo_sazonal",
        normalidade_usada = TRUE, rotulo_resposta = "Captura por viagem (kg)", rotulo_grupos = "Período"),
      function() unname(var.test(peso_balanca ~ periodo_sazonal, pescada)$statistic),
      "pescada.xlsx", "levou à mesma conclusão", no_script = "normalidade     = TRUE"),
    camaroes = caso_variancias(camaroes, list(resposta = "peso_g", grupo = "origem",
        normalidade_usada = FALSE, rotulo_resposta = "Peso (g)", rotulo_grupos = "Origem"),
      function() {
        distancias <- abs(camaroes$peso_g - ave(camaroes$peso_g, camaroes$origem, FUN = median))
        anova(lm(distancias ~ camaroes$origem))[["F value"]][1]
      }, "camaroes.xlsx", "coeficiente de variação foi de", no_script = "normalidade     = FALSE"),
    artemia_maior = caso_variancias(artemia_racao, list(resposta = "taxa_crescimento_mg_dia", grupo = "racao",
        normalidade_usada = TRUE, alternativa = "greater", casas = 2L),
      function() unname(var.test(taxa_crescimento_mg_dia ~ racao, artemia_racao)$statistic),
      "artemia.xlsx", "unilateral"),
    femeas = caso_variancias(subset(adelie, sexo == "fêmea"), list(variavel = "massa_g", desvio_hipotetico = 300,
        normalidade_usada = TRUE, rotulo_resposta = "Massa (g)"),
      function() with(subset(adelie, sexo == "fêmea"), 72 * var(massa_g) / 300^2),
      "pinguins.xlsx", "qui-quadrado", tipo = "uma", estatistica = "resultado$teste$estatistica",
      tabela = "Referência", no_script = "dp_referencia   = 300"),
    machos_bonett = caso_variancias(subset(adelie, sexo == "macho"), list(variavel = "massa_g",
        desvio_hipotetico = 300, normalidade_usada = FALSE, rotulo_resposta = "Massa (g)"),
      function() with(subset(adelie, sexo == "macho"), sd(massa_g)),
      "pinguins.xlsx", "Bonett", tipo = "uma", estatistica = "resultado$teste$dp", tabela = "Referência", casas = 1)
  ),
  # Parcelas subdivididas: comparar_fatores() com a parcela. Com interação e
  # recifes incompletos, sem interação, com o erro trocado, e em blocos.
  parcelas_clara = list(
    verao = c(caso_parcelas(subset(ostras, estacao == "verão" & ano == 2021),
      c("riqueza_especies_zona", "sitio", "zona_recife", "id_recife"),
      c("Riqueza de espécies", "Sítio", "Zona", "Recife"), "recifes.xlsx", "não tinham todas as subparcelas"),
      resumo = "Zona centro", no_script = 'levels = c("centro", "borda", "fora")'),
    inverno = caso_parcelas(droplevels(subset(ostras, estacao == "inverno" & ano == 2020 & sitio != "OP-CR")),
      c("riqueza_especies_zona", "sitio", "zona_recife", "id_recife"),
      c("Riqueza de espécies", "Sítio", "Zona", "Recife"), "recifes.xlsx", "não indicou interação"),
    barragem = caso_parcelas(barragem, c("riqueza_taxons", "condicao", "periodo", "local_id"),
      c("Riqueza de táxons", "Condição", "Período", "Local"), "enobieta.xlsx", "deu o mesmo resultado"),
    blocos = caso_parcelas(tanques, c("ganho", "racao", "densidade", "tanque"),
      c("Ganho de peso (g)", "Ração", "Densidade", "Tanque"), "tanques.xlsx", "Blocos", bloco = "bloco")
  ),
  # DBC e DQL: comparar_medias() com blocos, ou com linhas e colunas. O
  # esperado é o F dos tratamentos do aov(); no Word, as linhas do controle
  # local na tabela da ANOVA.
  experimento_clara = list(
    dbc = list(dados = dbc, item = item_experimento(p_dbc, "Ganho de peso por ração em blocos"),
      tela = experimento_clara_rodar, esperado = function() f_experimento(dbc, p_dbc),
      import_info = list(source = "local", file_name = "dbc.xlsx"), no_word = "Blocos"),
    dql = list(dados = dql, item = item_experimento(p_dql, "Peso por ração em quadrado latino"),
      tela = experimento_clara_rodar, esperado = function() f_experimento(dql, p_dql),
      import_info = list(source = "local", file_name = "dql.xlsx"), no_word = "Colunas")
  ),
  # ANCOVA: comparar_medias_ajustadas(); no Word, a tabela de médias
  # traz a observada e a ajustada.
  ancova_clara = list(
    tilapias = list(dados = tilapias, item = item_ancova, tela = ancova_clara_rodar,
      esperado = f_ancova, import_info = list(source = "local", file_name = "tilapias.xlsx"),
      no_word = "Média observada")
  ),
  # Fatorial: comparar_fatores(). Com interação, a tabela de médias é de
  # dupla entrada, com as letras do desdobramento; em blocos e sem
  # interação, as médias de cada fator. O esperado é o F da interação.
  fatorial_clara = list(
    com_interacao = list(dados = fatorial, item = item_experimento(p_fat, "Ganho por ração e temperatura"),
      tela = experimento_clara_rodar, esperado = function() f_interacao(fatorial, p_fat),
      import_info = list(source = "local", file_name = "fatorial.xlsx"), no_word = "aA"),
    em_blocos = list(dados = fatorial_blocos,
      item = item_experimento(p_fat_blocos, "Ganho por ração e temperatura em blocos"),
      tela = experimento_clara_rodar, esperado = function() f_interacao(fatorial_blocos, p_fat_blocos),
      import_info = list(source = "local", file_name = "fatorial_blocos.xlsx"), no_word = "Blocos")
  )
)

rotas <- molde_projeto_registro
# As que só saem pelo montador (R comum) são conferidas nos projetos com várias análises.
source(file.path("..", "..", "R", "descrevendo_dados.R"), encoding = "UTF-8")  # o código da exploração
source(file.path("tests", "casos_varias_analises.R"), encoding = "UTF-8")
so_montador <- vapply(rotas, function(entrada) isTRUE(entrada$so_montador), logical(1))
tipos_varios <- unlist(lapply(casos_varios, function(caso) vapply(caso$itens, `[[`, character(1), "tipo")))
stopifnot(all(is.element(vapply(rotas[so_montador], `[[`, character(1), "tipo"), tipos_varios)))
rotas <- rotas[!so_montador]
stopifnot(length(rotas) >= 2L)
# Uma descrição registrada antes da ClaRa (metricas, sem medida) não tem molde.
antiga <- item_descricao("massa_g", character(), "media")
antiga$parametros <- list(variaveis = "massa_g", grupo = "none", metricas = list(media = TRUE))
stopifnot(!exportacao_descricao_clara_aceita(list(execucoes = list(execucao_0001 = antiga))))
sem_caso <- setdiff(vapply(rotas, `[[`, character(1), "pasta"), intersect(names(casos), names(rotas_info)))
if (length(sem_caso)) {
  stop("Rota ClaRa sem caso neste teste: ", paste(sem_caso, collapse = ", "), call. = FALSE)
}

rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
# Para olhar os Words depois, CLARA_RENDER_PASTA diz onde guardar os projetos.
destino <- if (nzchar(Sys.getenv("CLARA_RENDER_PASTA")))
  file.path(Sys.getenv("CLARA_RENDER_PASTA"), basename(tempfile("clara_render_"))) else tempfile("clara_render_")
dir.create(destino, recursive = TRUE)
literal <- function(x) encodeString(normalizePath(x, winslash = "/", mustWork = FALSE), quote = '"')
expressao <- function(linhas) parse(text = linhas, encoding = "UTF-8", keep.source = FALSE)[[1]]
contem <- function(texto, bloco) {
  inicio <- which(texto == bloco[1])
  any(vapply(inicio, function(i) identical(texto[i:(i + length(bloco) - 1L)], bloco), logical(1)))
}
verificados <- character()

# "1/4" na linha de comando roda só a primeira de quatro partes; sem
# argumento, todos os casos. O run_tests.R usa as partes, em paralelo.
# CLARA_ROTAS, uma expressão regular, deixa só as rotas de mesma pasta.
parte <- as.integer(strsplit(c(commandArgs(trailingOnly = TRUE), "1/1")[[1]], "/", fixed = TRUE)[[1]])
stopifnot(length(parte) == 2L, !anyNA(parte), parte[1] >= 1L, parte[1] <= parte[2])
ordem_caso <- 0L

if (nzchar(Sys.getenv("CLARA_ROTAS")))
  rotas <- Filter(function(entrada) grepl(Sys.getenv("CLARA_ROTAS"), entrada$pasta), rotas)
for (entrada in rotas) for (nome_caso in names(casos[[entrada$pasta]])) {
  ordem_caso <- ordem_caso + 1L
  if (ordem_caso %% parte[2] != parte[1] %% parte[2]) next
  caso <- casos[[entrada$pasta]][[nome_caso]]
  info <- rotas_info[[entrada$pasta]]
  # Um caso pode conferir outra estatística ou outra coluna da tabela que a
  # da rota (o Kruskal-Wallis, que sai pela rota das medianas, confere o H).
  info$estatistica <- caso$estatistica %||% info$estatistica
  info$tabela <- caso$tabela %||% info$tabela
  info$resumo <- caso$resumo %||% info$resumo
  rotulo <- paste(entrada$pasta, nome_caso)
  manifesto <- list(execucoes = list(execucao_0001 = caso$item), secoes_globais = list())
  stopifnot(identical(exportacao_molde_projeto_entrada(manifesto)$pasta, entrada$pasta))
  # A base da análise: a compartilhada ou o ramo do caso.
  base_caso <- if (is.null(caso$ramo)) caso$dados else caso$ramo$cache[[1]]$df
  projeto <- exportacao_criar_projeto(destino = destino,
    nome_projeto = paste0(entrada$pasta, "_", nome_caso),
    dados_brutos = caso$dados, base_resolvida = caso$dados, dados_analise = caso$dados,
    pipeline = list(), base_externa = NULL, registro_bases = caso$ramo$bases %||% list(),
    cache_bases = caso$ramo$cache %||% list(),
    registro_execucoes = manifesto$execucoes, manifesto = manifesto, revisao_origem = 1L,
    import_info = caso$import_info %||% list(source = "package", package_dataset = "bagre_racao_isoproteica"),
    templates_dir = "templates")

  # 0. A chamada que a tela roda é a que o projeto escreve: as três formas
  #    (tela, script e relatório) dão a mesma expressão, e o script e o
  #    relatório trazem o bloco gerado, linha a linha.
  chamada_tela <- info$chamada(caso$item, "tela")
  script <- readLines(file.path(projeto, "R", "analise.R"), encoding = "UTF-8")
  relatorio <- readLines(file.path(projeto, "relatorios", "relatorio.qmd"), encoding = "UTF-8")
  stopifnot(identical(expressao(info$chamada(caso$item, "script")), expressao(chamada_tela)),
    identical(expressao(info$chamada(caso$item, "relatorio")), expressao(chamada_tela)),
    contem(script, info$chamada(caso$item, "script")),
    contem(relatorio, info$chamada(caso$item, "relatorio")),
    !any(grepl("{{", c(script, relatorio, readLines(file.path(projeto, "README.md"), encoding = "UTF-8")),
               fixed = TRUE)),
    all(vapply(caso$no_script, function(x) any(grepl(x, script, fixed = TRUE)), logical(1))),
    !file.exists(file.path(projeto, "R", "funcoes.R")),
    # Toda rota ClaRa leva o mesmo _quarto.yml, o de um só QMD.
    identical(readLines(file.path(projeto, "_quarto.yml")),
              readLines(file.path("templates", "clara_quarto.yml"))))
  # E a tela, com essa chamada, chega à estatística esperada.
  tela <- caso$tela(base_caso, caso$item$parametros)
  ambiente <- new.env()
  ambiente$resultado <- tela$resultado
  stopifnot(identical(tela$chamada, chamada_tela),
            isTRUE(all.equal(unname(eval(parse(text = info$estatistica), envir = ambiente)),
                             caso$esperado(), tolerance = caso$tolerancia %||% 1.5e-8)))
  # A figura principal também: o roteiro e o relatório trazem a que a função
  # da figura escreve, e a forma da tela desenha um ggplot.
  stopifnot(contem(script, info$figura(caso$item, "script")),
            contem(relatorio, info$figura(caso$item, "relatorio")),
            inherits(clara_tela_figura(info$figura(caso$item, "tela"), tela$resultado), "ggplot"))

  # 1. O roteiro, do começo ao fim, numa sessão limpa, de dentro do projeto,
  #    como o aluno faria. A estatística volta num .rds para conferência.
  saida_rds <- file.path(destino, paste0(nome_caso, ".rds"))
  roteiro <- file.path(destino, paste0("rodar_", nome_caso, ".R"))
  writeLines(c(
    "grDevices::pdf(NULL)",
    "source('R/analise.R', encoding = 'UTF-8')",
    "stopifnot(isTRUE(\"package:clara\" %in% search()))",
    sprintf("saveRDS(unname(%s), %s)", info$estatistica, literal(saida_rds))
  ), roteiro, useBytes = TRUE)
  log <- file.path(destino, paste0("rodar_", nome_caso, ".log"))
  antigo <- setwd(projeto)
  status <- system2(rscript, c("--vanilla", shQuote(roteiro)), stdout = log, stderr = log)
  setwd(antigo)
  if (status != 0L) {
    stop(rotulo, ": o analise.R falhou na sessão limpa.\n",
         paste(readLines(log, warn = FALSE), collapse = "\n"), call. = FALSE)
  }
  stopifnot(isTRUE(all.equal(readRDS(saida_rds), caso$esperado(), tolerance = caso$tolerancia %||% 1.5e-8)))

  # 2. O Render, como o botão do RStudio: quarto render na raiz do projeto.
  #    O Quarto abre o seu próprio R; o relatório não lê nada do roteiro.
  unlink(file.path(projeto, "saida", "relatorios"), recursive = TRUE)
  log_render <- file.path(destino, paste0("render_", nome_caso, ".log"))
  antigo <- setwd(projeto)
  status <- system2(quarto_bin, "render", stdout = log_render, stderr = log_render)
  setwd(antigo)
  if (status != 0L) {
    stop(rotulo, ": o Render do relatorio.qmd falhou.\n",
         paste(readLines(log_render, warn = FALSE), collapse = "\n"), call. = FALSE)
  }
  docx <- file.path(projeto, "saida", "relatorios", "relatorio.docx")
  stopifnot(file.exists(docx),
    # O README só lista o que o projeto usa.
    !any(grepl("EAPADados", readLines(file.path(projeto, "README.md"), encoding = "UTF-8"))))

  # 3. O Word traz as duas tabelas da ClaRa (exibir_teste e exibir_resumo),
  #    com a estatística do teste escrita com vírgula, e nenhum erro de chunk.
  pasta_docx <- file.path(destino, paste0("docx_", nome_caso))
  utils::unzip(docx, files = "word/document.xml", exdir = pasta_docx)
  xml <- paste(readLines(file.path(pasta_docx, "word", "document.xml"),
                         encoding = "UTF-8", warn = FALSE), collapse = "")
  # casas = NA: o valor não vai ao Word com duas casas (uma porcentagem, por
  # exemplo); o caso o confere em no_word.
  valor_texto <- formatC(caso$esperado(), format = "f", digits = if (is.numeric(caso$casas)) caso$casas else 2,
                         decimal.mark = ",")
  stopifnot(grepl(info$tabela, xml, fixed = TRUE),
    grepl(info$resumo %||% "Média ± DP", xml, fixed = TRUE),
    is.element(NA, caso$casas) || grepl(valor_texto, xml, fixed = TRUE),
    !grepl("Error in|Erro em", xml),
    # O itálico do Markdown não vale dentro das tabelas: *p* sairia com asteriscos.
    !grepl("\\*[[:alpha:]][[:alnum:]]{0,2}\\*", xml))
  # Um texto que o caso exige no Word (o ajuste do p do Dunn, por exemplo).
  if (!is.null(caso$no_word)) stopifnot(grepl(caso$no_word, xml, fixed = TRUE))
  # No unilateral, o Word diz que o intervalo é aberto.
  if (identical(caso$item$parametros$alternativa, "greater")) {
    stopifnot(grepl("unilateral", xml, fixed = TRUE), grepl("+∞", xml, fixed = TRUE))
  }
  verificados <- c(verificados, rotulo)
  cat(sprintf("[ok] %s: analise.R em sessão limpa e Word renderizado (estatística = %s).\n",
              rotulo, valor_texto))
}

# Os projetos com várias análises (casos_varias_analises.R): o roteiro roda numa sessão
# limpa, o Word sai, e cada análise dá os mesmos números do projeto só dela.
rodar <- function(linhas, nome, pasta) {
  roteiro <- file.path(destino, paste0("rodar_", nome, ".R"))
  log <- file.path(destino, paste0("rodar_", nome, ".log"))
  writeLines(c("grDevices::pdf(NULL)", linhas), roteiro, useBytes = TRUE)
  antigo <- setwd(pasta)
  on.exit(setwd(antigo))
  if (system2(rscript, c("--vanilla", shQuote(roteiro)), stdout = log, stderr = log) != 0L)
    stop(nome, ": o roteiro falhou na sessão limpa.\n", paste(readLines(log, warn = FALSE), collapse = "\n"), call. = FALSE)
}
# Todas as tabelas de um resultado, sem a base e sem as chamadas.
tabelas_de <- function(x) {
  if (is.data.frame(x)) return(list(as.data.frame(x)))
  if (!is.list(x) || inherits(x, c("lm", "aov", "ggplot", "htest"))) return(NULL)
  unlist(lapply(unclass(x)[setdiff(names(x), c("base", "dados", "modelo"))], tabelas_de), recursive = FALSE)
}
if (nzchar(Sys.getenv("CLARA_ROTAS")) && !grepl(Sys.getenv("CLARA_ROTAS"), "varias_clara")) casos_varios <- list()
# CLARA_CASO, uma expressão regular, deixa só alguns dos projetos com várias análises.
if (nzchar(Sys.getenv("CLARA_CASO"))) casos_varios <- casos_varios[grepl(Sys.getenv("CLARA_CASO"), names(casos_varios))]
for (nome_caso in names(casos_varios)) {
  ordem_caso <- ordem_caso + 1L
  if (ordem_caso %% parte[2] != parte[1] %% parte[2]) next
  caso <- casos_varios[[nome_caso]]
  rotulo <- paste("varias_clara", nome_caso)
  projeto <- varios_projeto(caso, destino, paste0("varias_", nome_caso))
  script <- readLines(file.path(projeto, "R", "analise.R"), encoding = "UTF-8")
  relatorio <- readLines(file.path(projeto, "relatorios", "relatorio.qmd"), encoding = "UTF-8")
  leiame <- readLines(file.path(projeto, "README.md"), encoding = "UTF-8")
  objetos <- paste0("resultado_", caso$nomes)
  chunks <- sub("^#\\| label: ", "", grep("^#\\| label: ", relatorio, value = TRUE))
  no_word <- vapply(caso$itens, `[[`, logical(1), "incluir_word")
  bases <- c(if (any(vapply(caso$itens, function(x) !identical(x$base_tipo, "entrada_manual"), logical(1)))) "base_compartilhada",
             vapply(caso$bases, `[[`, character(1), "nome_r"))
  stopifnot(
    all(vapply(objetos, function(x) sum(startsWith(script, paste(x, "<- "))) == 1L, logical(1))),
    # Fora dos nomes de cada análise, nenhum objeto solto que uma apague da outra.
    !any(grepl("^(resultado|textos|casas|efeito|base|grafico_[a-z]+) <- ", c(script, relatorio))),
    !anyDuplicated(chunks), !any(grepl("{{", c(script, relatorio, leiame), fixed = TRUE)),
    !any(grepl("@@", c(script, relatorio, leiame), fixed = TRUE)),
    # A planilha, as bibliotecas e cada base entram uma vez só, com o carimbo.
    sum(startsWith(script, "dados_brutos <- ")) == 1L, !anyDuplicated(grep("^library\\(", script, value = TRUE)),
    all(vapply(bases, function(x) sum(startsWith(script, paste(x, "<- "))) == 1L &&
                 sum(startsWith(script, sprintf("stopifnot(nrow(%s) == ", x))) == 1L, logical(1))),
    sum(relatorio == "# Resultados") == 1L, sum(relatorio == "# Referências") == 1L,
    # O R e o ggplot2 se dizem uma vez só nos métodos.
    sum(grepl("As análises foram feitas no R", relatorio, fixed = TRUE)) <= 1L,
    sum(grepl("@wickham2016", relatorio, fixed = TRUE)) <= 1L,
    # Na conclusão, cada síntese diz de que análise fala.
    sum(no_word) < 2L || all(startsWith(grep("$sintese`", relatorio, fixed = TRUE, value = TRUE), "*")),
    # Só as marcadas vão ao relatório; todas ficam no roteiro.
    identical(unname(vapply(objetos, function(x) any(grepl(x, relatorio, fixed = TRUE)), logical(1))), no_word),
    !any(grepl("EAPADados|trilha::", c(script, relatorio, leiame))),
    identical(readLines(file.path(projeto, "_quarto.yml")), readLines(file.path("templates", "clara_quarto.yml"))))

  juntos <- file.path(destino, paste0("varias_", nome_caso, ".rds"))
  rodar(c("source('R/analise.R', encoding = 'UTF-8')",
          sprintf("saveRDS(mget(c(%s)), %s)", paste0("'", objetos, "'", collapse = ", "), literal(juntos))),
        paste0("varias_", nome_caso), projeto)
  juntos <- readRDS(juntos)
  # Cada análise sozinha, no projeto dela, cada um no seu ambiente.
  sozinhos <- vapply(seq_along(caso$itens), function(i)
    varios_projeto(caso, destino, paste0("so_", nome_caso, "_", i), i), character(1))
  saida <- file.path(destino, paste0("so_", nome_caso, ".rds"))
  rodar(c(sprintf("projetos <- c(%s)", paste(vapply(sozinhos, literal, ""), collapse = ", ")),
    "saveRDS(lapply(projetos, function(p) {", "  setwd(p)", "  e <- new.env()",
    "  source('R/analise.R', local = e, encoding = 'UTF-8')",
    "  get(grep('^resultado', ls(e), value = TRUE)[1], envir = e)",
    sprintf("}), %s)", literal(saida))), paste0("so_", nome_caso), destino)
  sozinhos <- readRDS(saida)
  for (i in seq_along(objetos)) {
    a <- tabelas_de(juntos[[i]])
    b <- tabelas_de(sozinhos[[i]])
    if (is.data.frame(juntos[[i]])) { a <- list(as.data.frame(juntos[[i]])); b <- list(as.data.frame(sozinhos[[i]])) }
    iguais <- all.equal(a, b)
    if (!length(a) || !isTRUE(iguais)) stop(rotulo, ": ", objetos[i], " não repete o projeto de uma análise.\n",
                                            paste(iguais, collapse = "\n"), call. = FALSE)
  }

  log_render <- file.path(destino, paste0("render_varias_", nome_caso, ".log"))
  antigo <- setwd(projeto)
  status <- system2(quarto_bin, "render", stdout = log_render, stderr = log_render)
  setwd(antigo)
  if (status != 0L) stop(rotulo, ": o Render falhou.\n", paste(readLines(log_render, warn = FALSE), collapse = "\n"), call. = FALSE)
  # As tabelas e as figuras em sequência, sem citação perdida.
  pasta_docx <- file.path(destino, paste0("docx_varias_", nome_caso))
  utils::unzip(file.path(projeto, "saida", "relatorios", "relatorio.docx"), files = "word/document.xml", exdir = pasta_docx)
  xml <- paste(readLines(file.path(pasta_docx, "word", "document.xml"), encoding = "UTF-8", warn = FALSE), collapse = "")
  texto <- gsub("<[^>]+>", "", xml)
  numerados <- function(tipo) length(grep(paste0("^", tipo, "-"), chunks))
  stopifnot(!grepl("Error in|Erro em|\\?@(tbl|fig)", texto), !grepl("@(tbl|fig)-", texto),
    all(vapply(seq_len(numerados("tbl")), function(k) grepl(paste0("Tabela\u00a0", k, "."), texto, fixed = TRUE), logical(1))),
    all(vapply(seq_len(numerados("fig")), function(k) grepl(paste0("Figura\u00a0", k, "."), texto, fixed = TRUE), logical(1))))
  # A ordem escolhida em Ordenar categorias: uma linha no roteiro, e as células
  # das tabelas do Word nessa ordem.
  celulas <- trimws(gsub("<[^>]+>", "", regmatches(xml, gregexpr("<w:tc>.*?</w:tc>", xml, perl = TRUE))[[1]]))
  for (coluna in names(caso$ordens)) stopifnot(
    sum(grepl(paste0(coluna, " = factor("), script, fixed = TRUE)) == 1L,
    identical(unique(celulas[celulas %in% caso$ordens[[coluna]]]), caso$ordens[[coluna]]))
  verificados <- c(verificados, rotulo)
  cat(sprintf("[ok] %s: %d análises num projeto, com os números do projeto de uma só, e Word renderizado.\n",
              rotulo, length(objetos)))
}

# Num conjunto de exemplo, a origem é o conjunto, e não a planilha padrão.
stopifnot(
  identical(exportacao_arquivo_origem(list(source = "package", package_dataset = "ruffe_biometria",
    file_name = "datasets-projetos.xlsx"), "ruffe_biometria.xlsx"), "ruffe_biometria"),
  identical(exportacao_arquivo_origem(list(source = "file", file_name = "coleta.xlsx"), "x.xlsx"), "coleta.xlsx"))

cat("OK: projeto da rota ClaRa gerado, rodado em sessão limpa e renderizado em Word:",
    paste(verificados, collapse = "; "), "\n")
