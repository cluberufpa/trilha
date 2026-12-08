# Execute na raiz: Rscript --vanilla inst/app/tests/test_metodologia_dinamica.R
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
setwd("inst/app")
library(shiny)
`%||%` <- function(x, y) if (is.null(x) || !length(x)) y else x
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
out <- "../../outputs/metodologia-dinamica"; dir.create(out, recursive = TRUE, showWarnings = FALSE)
espec <- data.frame(nome_extenso = c("Produtividade", "Peso", "Comprimento"), nome_reduzido = c("produtividade", "peso", "comprimento"), tipo = "Quantitativa contínua", papel = "Resposta", unidade = c("g/dia", "g", "cm"), faixa_ou_niveis = "", descricao = "", artigo = c("a", "o", "o"))
stopifnot(identical(metodo_artigo(c("produtividade", "peso", "comprimento", "sobrevivência", "ganho de peso")), c("a", "o", "o", "a", "o")))
planos <- list(
 DIC = gerar_delineamento_dic("Tratamento", c("A", "B", "C"), 4, 4, 3, 42, "Peso"),
 DBC = gerar_delineamento_dbc("Tratamento", c("A", "B", "C"), 4, 4, 3, 42, "Peso"),
 DQL = gerar_delineamento_dql("Tratamento", c("A", "B", "C", "D"), 42, "Peso"),
 fatorial = gerar_delineamento_fatorial("Ração", c("A1", "A2"), "Densidade", c("B1", "B2"), 4, 4, 4, 42, "Peso"),
 fatorial_dbc = gerar_delineamento_fatorial_dbc("Ração", c("A1", "A2"), "Densidade", c("B1", "B2"), 4, 42, "Peso"),
 split_plot = gerar_delineamento_split_plot("Ração", c("A1", "A2"), "Densidade", c("B1", "B2", "B3"), 4, 4, 6, 42, "Peso"))
for (tipo in names(planos)) {
 p <- planos[[tipo]]; p$design_type <- tipo; p$observacoes <- experimental_observacoes()
 p$geometria <- dispor_unidades(experimental_unidades_disposicao(p), "grade", experimental_metadados_disposicao(p), list(linhas = p$nrows, colunas = p$ncols))
 p$disposicao <- "Grade"; planos[[tipo]] <- p
}
quadro <- function(p) metodo_quadro_anova(metodo_contexto(p))$tabela
stopifnot(identical(quadro(planos$DBC)$GL, c(3L,2L,6L,11L)), identical(quadro(planos$fatorial_dbc)$GL, c(3L,1L,1L,1L,9L,15L)), identical(quadro(planos$DQL)$GL, c(3L,3L,3L,6L,15L)), identical(quadro(planos$split_plot)$GL, c(3L,1L,3L,2L,2L,12L,23L)))
p <- planos$DQL; p$aplicacao <- "reversivel"; p$nome_unidade <- "Animal"; p$adaptacao <- "7 dias"; p$duracao_periodo <- "21 dias"
stopifnot(identical(quadro(p)$Fonte[1:2], c("Animais", "Períodos")))
planos$reversivel <- p
p <- planos$split_plot; p$base_design <- "DIC"; p$reps <- 4
stopifnot(identical(quadro(p)$GL, c(1L,6L,2L,2L,12L,23L)))
p$observacoes <- experimental_observacoes(5, 3)
stopifnot(is.null(metodo_quadro_anova(metodo_contexto(p))$tabela))
p <- planos$DBC; p$observacoes <- experimental_observacoes(5, 1)
stopifnot(tail(quadro(p)$GL, 2)[1] == 48, tail(quadro(p)$GL, 1) == 59)
planos$DBC_subamostras <- p
p <- planos$DBC; p$observacoes <- experimental_observacoes(1, 3, rotulos = "Dia 0, Dia 30, Dia 60")
stopifnot(identical(quadro(p)$GL, c(3L,2L,6L,2L,4L,18L,35L)))
planos$DBC_tempo <- p
# Soma dos GL sem contar duas vezes os desdobramentos quantitativos.
verificados <- 0L
for (tipo in c("DIC", "DBC", "DQL", "fatorial", "fatorial_dbc", "split_plot")) for (r in 2:5) for (a in 2:5) for (b in 2:4) for (k in c(1,5)) for (m in c(1,3)) {
 p <- planos[[tipo]]; p$reps <- r; p$blocks <- r
 p$levels_vec <- as.character(seq_len(a)); p$fator_a_levels <- as.character(seq_len(a)); p$fator_b_levels <- as.character(seq_len(b)); p$fator_main_levels <- as.character(seq_len(a)); p$fator_sub_levels <- as.character(seq_len(b)); p$observacoes <- experimental_observacoes(k,m)
 ctx <- metodo_contexto(p, quantitativos = list(list(quantitativo = TRUE),list(quantitativo = TRUE)))
 z <- metodo_quadro_anova(ctx)
 if (!is.null(z$tabela)) stopifnot(sum(z$tabela$GL[z$tabela$tipo == "fonte"]) == tail(z$tabela$GL,1))
 verificados <- verificados + 1L
}
p <- planos$split_plot; p$observacoes <- experimental_observacoes(5,1)
conteudo_sub <- metodologia_experimental_conteudo(espec,p)
stopifnot(grepl("Em cada subparcela",conteudo_sub$secoes$texto[4]),grepl("média da subparcela",conteudo_sub$secoes$texto[5]),grepl("erro entre parcelas",as.character(metodo_alerta_subamostras_ui(conteudo_sub$contexto)),fixed=TRUE))
# Textos solicitados: critérios 1, 4 e 6 em futuro e passado.
nomes <- c(criterio_1 = "DBC", criterio_4 = "DBC_subamostras", criterio_6 = "fatorial_dbc")
exemplos <- character()
for (caso in names(nomes)) for (tempo in c("futuro", "passado")) {
 p <- planos[[nomes[[caso]]]]
 c <- metodologia_experimental_conteudo(espec, p, tempo = tempo)
 limpo <- metodo_texto_completo(c)
 stopifnot(length(c$secoes$texto) == 5L, !grepl("[⟦⟧]|<mark|[“”]", limpo), grepl("a produtividade (g/dia), o peso (g) e o comprimento (cm)", limpo, fixed = TRUE), grepl("semente aleatória 42", limpo, fixed = TRUE))
 if (tempo == "passado") stopifnot(!grepl("será|serão|receberá|corresponderá|constituirá|for significativo|receba|apareça", limpo))
 if (tempo == "futuro") stopifnot(!grepl("foi conduzido|foram avaliados|foram submetidos", limpo))
 if (caso == "criterio_4") stopifnot(all(grepl("cinco|peixe|peixes", c$secoes$texto[c(2,4,5)])))
 arquivo <- file.path(out,paste0(caso,"-",tempo,".docx")); metodologia_experimental_exportar_docx(c,arquivo)
 texto_word <- officer::docx_summary(officer::read_docx(arquivo))$text
 stopifnot(all(is.element(unname(c$secoes$texto), texto_word)), !any(grepl("[⟦⟧]", texto_word)))
 exemplos <- c(exemplos,paste0("## ",caso," · ",tempo),"",unlist(Map(function(t,x)c(paste0("### ",t),"",x,""),c$secoes$titulos,c$secoes$texto)))
}
writeLines(c("# Textos de método gerados", "", exemplos),file.path(out,"casos-1-4-6.md"),useBytes = TRUE)
p <- planos$DBC; p$factor_name <- "Densidade de estocagem"; p$levels_vec <- c("10","20","30","40")
c <- metodologia_experimental_conteudo(espec,p,quantitativos=list(list(quantitativo=TRUE,unidade="peixes/m³")))
stopifnot(grepl("regressão polinomial",c$secoes$texto[5]), !grepl("teste de Tukey",c$secoes$texto[5]), length(c$pares)==2, all(is.element(c("Efeito linear","Efeito quadrático","Desvios da regressão"),c$quadro$tabela$Fonte)))
stopifnot(grepl("A produtividade média",metodo_hipoteses(c$contexto,espec,1)[[1]]$h0),grepl("O peso médio",metodo_hipoteses(c$contexto,espec,2)[[1]]$h0))
p <- planos$DIC; p$reps <- 1
sem_erro <- metodologia_experimental_conteudo(espec,p)
stopifnot(grepl("não poderão ser submetidos",sem_erro$secoes$texto[5]), !grepl("teste de Tukey",sem_erro$secoes$texto[5]))
p <- planos$DBC; p$observacoes <- experimental_observacoes(2,1,"amostra")
amostras <- metodologia_experimental_conteudo(espec,p)
stopifnot(grepl("duas amostras",amostras$secoes$texto[2]),grepl("serão avaliadas",amostras$secoes$texto[2]),grepl("valores das duas amostras",amostras$secoes$texto[5]))
for (disp in disposicoes_catalogo()$id) {
 p <- planos$DIC; p$geometria <- dispor_unidades(experimental_unidades_disposicao(p), disp, experimental_metadados_disposicao(p), list(linhas=4,colunas=3,n_estruturas=1,nomes_grupos="Leste",gradiente="correnteza",fonte="luz"))
 for (tempo in c("futuro","passado")) { z <- metodologia_experimental_conteudo(espec,p,tempo=tempo); stopifnot(nzchar(z$secoes$texto[2])) }
}
# O cadastro mantém o artigo manual ao editar e reordenar respostas.
rv <- reactiveVal(planos$DBC); respostas <- reactiveVal("Produtividade, Peso, Comprimento")
testServer(mod_planejamento_variaveis_server,args=list(delineamento_rv=rv,respostas_rv=respostas,em_colunas=TRUE),{
 session$setInputs(n_variaveis=3,unidade="tanque",relacao_ue="ue",medidas_repetidas="nao");session$flushReact()
 stopifnot(identical(especificacao()$artigo,c("a","o","o")))
 session$setInputs(nome_2="Largura");session$flushReact();stopifnot(especificacao()$artigo[2]=="a")
 session$setInputs(artigo_2="o");session$flushReact();session$setInputs(nome_2="Altura");session$flushReact();stopifnot(especificacao()$artigo[2]=="o")
 respostas("Peso, Produtividade, Comprimento");session$flushReact();stopifnot(especificacao()$artigo[1]=="o",especificacao()$nome_extenso[1]=="Altura")
 session$setInputs(fator_quantitativo_1=TRUE);session$flushReact();stopifnot(!metodologia_conteudo()$contexto$fatores[[1]]$quantitativo,length(avisos_quantitativos())>0)
 numerico <- planos$DBC;numerico$levels_vec<-c("10","20","30");rv(numerico);session$setInputs(fator_quantitativo_1=TRUE,fator_unidade_1="peixes/m³");session$flushReact();stopifnot(metodologia_conteudo()$contexto$fatores[[1]]$quantitativo)
 stopifnot(identical(metodologia_conteudo()$tempo,"futuro"),grepl("será conduzido",metodologia_conteudo()$secoes$texto[1]))
})
# Dois fatores numéricos preservam suas marcações ao atualizar o projeto.
p <- planos$fatorial_dbc; p$fator_a_levels <- c("10","20","30","40"); p$fator_b_levels <- c("20","25","30","35")
rv <- reactiveVal(p)
testServer(mod_planejamento_variaveis_server,args=list(delineamento_rv=rv,em_colunas=TRUE),{
 session$setInputs(n_variaveis=3,unidade="tanque",relacao_ue="ue",medidas_repetidas="nao");session$flushReact()
 session$setInputs(fator_quantitativo_1=TRUE,fator_quantitativo_2=TRUE,fator_unidade_1="peixes/m³",fator_unidade_2="°C");session$flushReact()
 atualizado <- p; atualizado$observacoes <- experimental_observacoes(5,3);rv(atualizado);session$flushReact()
 stopifnot(all(vapply(metodologia_conteudo()$contexto$fatores,function(f) f$quantitativo,logical(1))))
 stopifnot(sum(metodologia_conteudo()$quadro$tabela$tipo == "desdobramento") == 6L)
})
# Editar o projeto atualiza o método, preservando o resultado confirmado.
testServer(mod_experimental_design_server,{
 session$setInputs(design_type="DBC",dbc_factor_name="Tratamento",dbc_levels="A, B, C",dbc_blocks=4,seed=42,response_var="Peso",btn_generate=1);session$flushReact();antes<-delineamento_rv()$df
 session$setInputs(dbc_factor_name="Ração",dbc_blocks=5,seed=99);session$flushReact()
 stopifnot(identical(antes,delineamento_rv()$df),plano_apresentado()$metodo_pendente,plano_apresentado()$config_metodo$seed==99,metodo_contexto(plano_apresentado())$n==15)
})
cat("OK:",verificados,"combinações de GL; critérios 1/4/6 nos dois tempos; Word limpo, artigos, quantitativos e sorteio preservado.\n")
