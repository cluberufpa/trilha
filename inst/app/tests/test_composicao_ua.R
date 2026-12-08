# Executar em inst/app: Rscript tests/test_composicao_ua.R
library(shiny)
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("../../R/escalas_amostrais.R", encoding = "UTF-8")
source("../../R/impacto_areas.R", encoding = "UTF-8")
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("modules/registro_variantes.R", encoding = "UTF-8")
source("modules/mod_planejamento_observacional.R", encoding = "UTF-8")
q <- c(A = 6L, B = 10L)
stopifnot(identical(obs_composicao_ua("subamostras", q)$pool, c(A=1L,B=1L)),
  identical(obs_composicao_ua("pool", q)$subamostras, c(A=0L,B=0L)),
  identical(obs_composicao_ua("direta", q)$itens, c(A=1L,B=1L)))
destino <- "../../outputs/composicao-ua"
dir.create(destino, recursive=TRUE, showWarnings=FALSE)
testServer(mod_planejamento_observacional_server, args=list(tipo="transversal_comparativo"), {
  session$setInputs(tipo_transversal="um_fator", fator_nome="densidade",
    fator_niveis="Baixa, Média, Alta", unidade_item="mesa",
    amostras_compostas=TRUE, composicao_ua="subamostras", item_interno="ostra",
    uas_grupo_1=4, uas_grupo_2=4, uas_grupo_3=4,
    pool_grupo_1=6, pool_grupo_2=6, pool_grupo_3=6,
    n_vars_resposta=2, var_nome_1="peso", var_unidade_1="g",
    var_nome_2="comprimento", var_unidade_2="mm",
    protocolo_subamostras="Medir seis ostras separadamente; calcular a média por mesa.")
  session$flushReact()
  d <- tabela_coleta_dados(); s <- tabela_subamostras_planejadas()
  stopifnot(nrow(d)==12L, nrow(s)==72L, all(d$pool==1L),
    all(d$subamostras_previstas==6L), all(d$n_medidas==""),
    all(s$peso==""), all(s$comprimento==""), !anyDuplicated(s$subamostra_id),
    all(table(s$ua)==6L), sum(resumo_transversal()[["Itens previstos"]])==72L,
    ficha()$hierarquia$composicao_ua$modo=="subamostras",
    grepl("média é um resumo, não um pool",texto_metodologia_artigo_str(),fixed=TRUE),
    !grepl("Formação do pool:",texto_metodologia_artigo_str(),fixed=TRUE),
    all(c("subamostras_previstas","n_medidas") %in% dicionario_dados()$coluna))
  svg <- desenhar_transversal_generico_svg(resumo_transversal())
  stopifnot(grepl("6 subamostras medidas separadamente",svg,fixed=TRUE),
    !grepl("Pool: 6",svg,fixed=TRUE))
  escrever_excel_transversal(d, orientacoes_transversal(), file.path(destino,"ostras-subamostras.xlsx"),
    tabelas=list(coleta=d,subamostras=s,orientacoes=orientacoes_transversal()))
  stopifnot(nrow(openxlsx::read.xlsx(file.path(destino,"ostras-subamostras.xlsx"),sheet="subamostras"))==72L)
  cat("OK: subamostras e Excel\n");flush.console()
  escrever_word_transversal(file.path(destino,"ostras-subamostras.docx"),"Comparar densidades",
    texto_metodologia_artigo_str(),resumo_transversal(),dicionario_dados(),
    cuidados_transversal_plano(),d,esquema_transversal(),item=item_composicao_transversal())
  cat("OK: Word\n");flush.console()
  session$setInputs(composicao_ua="pool", item_interno="tecido de peixe",
    pool_grupo_1=2, pool_grupo_2=2, pool_grupo_3=2, protocolo_pool="Misturar contribuições de dois peixes distintos.")
  session$flushReact()
  d <- tabela_coleta_dados()
  stopifnot(nrow(d)==12L,all(d$pool==2L),!"subamostras_previstas" %in% names(d),
    nrow(tabela_subamostras_planejadas())==0L,
    grepl("Formação do pool:",texto_metodologia_artigo_str(),fixed=TRUE))
  session$setInputs(amostras_compostas=FALSE);session$flushReact()
  stopifnot(all(tabela_coleta_dados()$pool==1L),all(itens_por_grupo()==1L))
  session$setInputs(amostras_compostas=TRUE);session$flushReact()
  stopifnot(all(tabela_coleta_dados()$pool==2L))
  # A mesma distinção vale nas quatro estruturas, preservando as combinações.
  for(v in c("um_fator","sitios_categorias","dois_fatores","tempo_fator")){
    cat("Testando variante:",v,"\n");flush.console()
    session$setInputs(tipo_transversal=v, composicao_ua="subamostras",
      unidades_tempo="novas", ocasioes_transversal="Seca, Chuva",
      fator2_niveis="X, Y", pool_combinacao_1=3,pool_combinacao_2=3,
      pool_combinacao_3=3,pool_combinacao_4=3,pool_combinacao_5=3,pool_combinacao_6=3,
      uas_combinacao_1=2,uas_combinacao_2=2,uas_combinacao_3=2,
      uas_combinacao_4=2,uas_combinacao_5=2,uas_combinacao_6=2)
    session$flushReact()
    a<-tabela_coleta_dados();b<-tabela_subamostras_planejadas()
    stopifnot(all(a$pool==1L),nrow(b)==sum(a$subamostras_previstas),!anyDuplicated(b$subamostra_id))
  }
  cat("OK: quatro variantes, subamostras, pool, medição direta, Excel e Word.\n")
})
writeLines("OK", file.path(destino,"transversal.ok"))
