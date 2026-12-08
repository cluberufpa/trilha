# Execute na raiz: Rscript --vanilla inst/app/tests/test_croqui_grade_ampla.R
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
setwd("inst/app")
source("templates/funcoes_experimental_design.R",encoding="UTF-8")
source("modules/planejamento_experimental.R",encoding="UTF-8")
source("modules/disposicao_experimental.R",encoding="UTF-8")
source("modules/disposicao_unidades.R",encoding="UTF-8")
dir.create("../../outputs/croqui-amplo",recursive=TRUE,showWarnings=FALSE)
p <- gerar_delineamento_dbc("Tratamento",c("A","B","C","d"),4,4,4,43,"Produtividade");p$design_type <- "DBC"
for (tipo in c("grade","serpentina","estante")) {
 z <- dispor_unidades(experimental_unidades_disposicao(p),tipo,experimental_metadados_disposicao(p))
 antes <- serialize(z,NULL); ficha <- ficha_disposicao(z)
 v <- disposicao_grade_ampla(z,900,600)
 stopifnot(identical(antes,serialize(z,NULL)),identical(ficha,ficha_disposicao(z)),identical(v$dados$ue,z$dados$ue),identical(v$dados$tratamento,z$dados$tratamento),diff(range(v$dados$x))>2*diff(range(z$dados$x)),nrow(v$rotulos_laterais)==4L)
 if (tipo=="serpentina") stopifnot(identical(v$caminho$ue,sort(z$dados$ue)))
 ggplot2::ggsave(paste0("../../outputs/croqui-amplo/",tipo,"-900.png"),plotar_disposicao(z,largura=900,altura=600),width=900/96,height=600/96,dpi=96,bg="white")
}
# Os outros desenhos retangulares mantêm tratamentos, subparcelas e ordem de coleta.
planos <- list(
 DIC=gerar_delineamento_dic("Tratamento",c("A","B","C"),4,4,3,43,"Peso"),
 DQL=gerar_delineamento_dql("Tratamento",c("A","B","C","D"),43,"Peso"),
 fatorial=gerar_delineamento_fatorial("Ração",c("A1","A2"),"Temperatura",c("B1","B2"),3,4,3,43,"Peso"),
 fatorial_dbc=gerar_delineamento_fatorial_dbc("Ração",c("A1","A2"),"Temperatura",c("B1","B2"),4,43,"Peso"),
 split_plot=gerar_delineamento_split_plot("Manejo",c("A1","A2"),"Ração",c("B1","B2","B3"),4,4,6,43,"Peso"))
for (nome in names(planos)) for (tipo in c("grade","serpentina","estante")) {
 if (nome=="DQL" && tipo=="estante") next
 p <- planos[[nome]]; p$design_type <- nome
 z <- dispor_unidades(experimental_unidades_disposicao(p),tipo,experimental_metadados_disposicao(p))
 antes <- serialize(z,NULL);v <- disposicao_grade_ampla(z,900,600)
 stopifnot(identical(antes,serialize(z,NULL)),identical(v$dados$tratamento,z$dados$tratamento),identical(v$dados$ue,z$dados$ue))
 if (nome=="DQL") stopifnot(identical(v$dados$grupo,z$dados$grupo),identical(v$dados$coluna,z$dados$coluna),abs(v$passo_x-v$passo_y)<1e-10)
 if (tipo=="estante") stopifnot(length(unique(v$dados$y))==length(unique(z$dados$y)))
 if (nome=="split_plot") stopifnot(identical(v$dados$parcela,z$dados$parcela),identical(v$auxiliares$contornos$id,z$auxiliares$contornos$id))
 g <- plotar_disposicao(z,largura=900,altura=600)
 b <- ggplot2::ggplot_build(g)
 simbolos <- b$data[[which(vapply(g$layers,function(l) inherits(l$geom,"GeomPolygon"),logical(1)))]]
 for (ue in unique(simbolos$group)) {
  q <- simbolos[simbolos$group==ue,]
  if (tipo!="estante") stopifnot(abs(diff(range(q$x))-diff(range(q$y))) < 0.01)
 }
 ggplot2::ggsave(paste0("../../outputs/croqui-amplo/",nome,"-",tipo,".png"),g,width=900/96,height=600/96,dpi=96,bg="white")
}
# A primeira prateleira na base mantém a orientação e os identificadores.
p <- gerar_delineamento_dbc("Tratamento",c("A","B","C"),4,4,3,42,"Peso");p$design_type <- "DBC"
z <- dispor_unidades(experimental_unidades_disposicao(p),"estante",experimental_metadados_disposicao(p),list(prateleira_1="base"))
v <- disposicao_grade_ampla(z,900,600)
stopifnot(all(v$dados$y>0),identical(v$dados$ue,z$dados$ue),identical(v$dados$tratamento,z$dados$tratamento))
cat("OK: grade, serpentina e estantes amplas; matriz DQL e prateleiras preservadas; coleta e parcelas intactas.\n")
