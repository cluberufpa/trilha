# Protótipo da superfície de resposta em 3D (28/12/2026). Não é código da Trilha nem da ClaRa: serve
# de ponto de partida para grafico_superficie(). Decisões em docs/SUPERFICIE_DE_RESPOSTA.md.
# Rodar na pasta da ClaRa, dizendo onde gravar a figura:
#   Rscript ../TRILHA/docs/prototipos/superficie_3d.R pasta_de_saida
suppressMessages(devtools::load_all(".", quiet=TRUE)); suppressMessages(library(dplyr))
sup3d <- function(r, titulo, giro=-40, altura=25, n=45){
  p<-r$nomes$explicadoras; e<-r$escala; rot<-unlist(r$nomes$rotulos)
  x<-seq(e$minimo[1],e$maximo[1],length.out=n); y<-seq(e$minimo[2],e$maximo[2],length.out=n)
  g<-setNames(expand.grid(x,y),p); z<-predict(r$modelo,newdata=g)
  b<-r$regiao; bx<-(b[[1]]-e$minimo[1])/diff(range(x)); by<-(b[[2]]-e$minimo[2])/diff(range(y))
  ux<-(g[[1]]-min(x))/diff(range(x)); uy<-(g[[2]]-min(y))/diff(range(y))
  s<-sapply(seq_along(bx),function(i){j<-i%%length(bx)+1;(bx[j]-bx[i])*(uy-by[i])-(by[j]-by[i])*(ux-bx[i])})
  z[!(rowSums(s<=1e-9)==ncol(s)|rowSums(s>=-1e-9)==ncol(s))]<-NA
  z<-matrix(z,n)
  q<-pretty(r$extremos$resposta,8); tons<-colorRampPalette(c("#EAF4F2","#62B6B7","#2E7D8F","#0F3B5F"))(length(q)-1)
  zc<-(z[-1,-1]+z[-1,-n]+z[-n,-1]+z[-n,-n])/4
  obs<-r$dados[[r$nomes$resposta]]; zl<-range(q)
  par(mar=c(1,1.5,2,.5),family="sans")
  m<-persp(x,y,z,theta=giro,phi=altura,expand=.65,d=3,zlim=zl,col=tons[cut(zc,q,include.lowest=TRUE)],border=adjustcolor("white",.35),lwd=.4,
    ticktype="detailed",xlab=paste0("\n",rot[1]),ylab=paste0("\n",rot[2]),zlab=paste0("\n",r$nomes$rotulo_resposta),cex.axis=.65,cex.lab=.8,main=titulo,cex.main=.9)
}
cd<-carregar_dados
a<-modelar_superficie(cd("artemia_eclosao"),eclosao_pct,c(fotoperiodo_h,temperatura_c),rotulo_resposta="Eclosão (%)",rotulos=c(fotoperiodo_h="Luz (h/dia)",temperatura_c="Temperatura (°C)"),avaliar_falta_de_ajuste=FALSE)
s<-modelar_superficie(cd("solha_baltico_2008_t4"),log_cpue_g,c(temperatura_fundo_c,salinidade),rotulo_resposta="ln(CPUE)",rotulos=c(temperatura_fundo_c="Temperatura (°C)",salinidade="Salinidade"))
k<-modelar_superficie(cd("camarao_vannamei_biometria"),peso_g,c(comprimento_cm,cefalotorax_cm),rotulo_resposta="Peso (g)",rotulos=c(comprimento_cm="Comprimento (cm)",cefalotorax_cm="Cefalotórax (cm)"))
png(file.path(commandArgs(TRUE)[1],"tresd.png"),1800,1500,res=170); par(mfrow=c(2,2))
sup3d(a,"Artêmia: giro -40"); sup3d(a,"Artêmia: giro 140 (o mesmo ajuste)",140); sup3d(s,"Solha: sela"); sup3d(k,"Camarão: faixa estreita de dados")
dev.off()
