# Numeração curta por categoria; ua_id distingue UAs de categorias diferentes.
transversal_sitios_numerar <- function(coleta, fator) {
  stopifnot(is.data.frame(coleta), all(c(fator, "sitio", "ua") %in% names(coleta)))
  if (fator %in% c("ua", "ua_id", "sitio", "replica", "pool"))
    stop("Use um nome de grupo diferente de ua, ua_id, sitio, replica e pool.", call. = FALSE)
  grupo <- match(as.character(coleta[[fator]]), unique(as.character(coleta[[fator]])))
  numero <- integer(nrow(coleta))
  for (g in unique(grupo)) numero[grupo == g] <- seq_len(sum(grupo == g))
  coleta$ua <- numero
  coleta$ua_id <- paste0("G", grupo, "-UA", numero)
  frente <- c(fator, "sitio", "ua", "replica")
  coleta[c(intersect(frente, names(coleta)), setdiff(names(coleta), frente))]
}


# Duas vistas do mesmo plano; não alteram nem agregam a coleta.
transversal_sitios_prancheta <- function(coleta, fator) {
  stopifnot(is.data.frame(coleta), all(c("ua", fator, "sitio") %in% names(coleta)))
  coleta <- transversal_sitios_numerar(coleta, fator)
  d <- data.frame(categoria = as.character(coleta[[fator]]),
    sitio = as.character(coleta$sitio), ua = as.character(coleta$ua), ua_id = as.character(coleta$ua_id),
    stringsAsFactors = FALSE)
  d$sitio[is.na(d$sitio)] <- ""
  d$grupo <- match(d$categoria, unique(d$categoria))
  d$subamostras <- if ("subamostras_previstas" %in% names(coleta)) as.integer(coleta$subamostras_previstas) else 0L
  d$pool <- if ("pool" %in% names(coleta)) as.integer(coleta$pool) else 1L
  d
}

transversal_sitios_svg <- function(plano, vista = c("hierarquia", "quadro"),
    fator = "Categoria", unidade = "UA", respostas = character(), item = "item") {
  vista <- match.arg(vista)
  stopifnot(all(c("categoria","sitio","ua","grupo","subamostras","pool") %in% names(plano)))
  if (!"ua_id" %in% names(plano)) plano$ua_id <- paste0("G", plano$grupo, "-UA", plano$ua)
  esc <- function(x) as.character(htmltools::htmlEscape(as.character(x), attribute = TRUE))
  conteudo <- character()
  add <- function(x) conteudo <<- c(conteudo, x)
  # Quebra explícita: preserva rótulos completos, inclusive palavras extensas.
  quebra <- function(x, w, fonte) {
    n <- max(4L, floor(w / (fonte * .61)))
    palavras <- strsplit(gsub("[[:space:]]+", " ", x), " ", fixed = TRUE)[[1]]
    palavras <- unlist(lapply(palavras, function(p) {
      if (nchar(p) <= n) p else substring(p, seq(1,nchar(p),n), pmin(seq(1,nchar(p),n)+n-1,nchar(p)))
    }), use.names = FALSE)
    resultado <- character(); atual <- ""
    for (p in palavras) {
      novo <- if (nzchar(atual)) paste(atual,p) else p
      if (nzchar(atual) && nchar(novo) > n) { resultado <- c(resultado,atual); atual <- p } else atual <- novo
    }
    c(resultado,atual)
  }
  texto <- function(x,y,s,w=1000,fonte=16,cor="#173e54",bold=FALSE,alinhamento="start") {
    ls <- quebra(s,w,fonte)
    add(sprintf('<text x="%g" y="%g" font-size="%g" fill="%s" text-anchor="%s"%s>%s</text>',
      x,y,fonte,cor,alinhamento,if(bold)' font-weight="600"' else "",
      paste(vapply(seq_along(ls),function(i)sprintf('<tspan x="%g" dy="%g">%s</tspan>',x,if(i==1)0 else fonte*1.3,esc(ls[i])),character(1)),collapse="")))
    length(ls)*fonte*1.3
  }
  caixa <- function(x,y,w,h,fundo="#f5fafb",borda="#d7e5eb",raio=10,attrs="") add(sprintf(
    '<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s" stroke="%s" %s/>',x,y,w,h,raio,fundo,borda,attrs))
  linha <- function(x1,y1,x2,y2,cor="#94acb6") add(sprintf(
    '<path d="M %g %g H %g V %g H %g" fill="none" stroke="%s" stroke-width="1.6"/>',x1,y1,(x1+x2)/2,y2,x2,cor))
  ponto <- function(x,y,cor,r=11,tracejado=FALSE,attrs="") add(sprintf(
    '<circle cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="1.8"%s %s/>',
    x,y,r,if(tracejado)"white" else cor,cor,if(tracejado)' stroke-dasharray="3 3"' else "",attrs))
  cores <- c("#188c99","#e5854f","#538e64","#477fb6","#9372ab")
  grupos <- unique(plano$categoria)
  n_sitios <- nrow(unique(plano[nzchar(plano$sitio),c("categoria","sitio"),drop=FALSE]))
  pendentes <- sum(!nzchar(plano$sitio))
  titulo <- if(vista=="hierarquia") "Categorias e seus sítios" else "Do desenho às colunas da coleta"
  texto(26,34,titulo,1100,23,bold=TRUE)
  txt <- sprintf("%d categorias · %d sítios definidos · %d UAs",length(grupos),n_sitios,nrow(plano))
  if(pendentes>0)txt <- paste0(txt," · ",pendentes," UAs com sítio a definir")
  texto(26,64,txt,1140,15)
  sub <- paste0("Fator: ",fator," · UA: ",unidade," · Uma observação por UA, no recorte temporal planejado.")
  h <- texto(26,89,sub,1140,15)
  y <- 105+h
  # Uma única ampliação, comum a todas as UAs com a mesma composição declarada.

  composicao <- function(d,x,y,w) {
    if(d$subamostras[1]>0) {
      k<-d$subamostras[1]
      for(i in seq_len(min(k,3L)))ponto(x+5+(i-1)*12,y,"#557985",4,TRUE)
      rotulo<-sprintf("%d subamostras / UA",k);offset<-44
    } else if(d$pool[1]>1) {
      k<-d$pool[1]
      for(i in seq_len(min(k,3L)))ponto(x+5+(i-1)*12,y,"#adcdd1",3)
      rotulo<-paste0("Pool físico: ",k," ",item);offset<-44
    } else {rotulo<-"Medição direta na UA";offset<-0}
    linhas<-length(quebra(rotulo,w-offset,11))
    texto(x+offset,y+4-(linhas-1)*11*1.3/2,rotulo,w-offset,11)
  }
  respostas_visiveis <- head(respostas,3L)
  if (!length(respostas_visiveis)) respostas_visiveis <- "A definir"
  resposta_w <- 310/length(respostas_visiveis)
  total_exibido <- 0L
  for(g in seq_along(grupos)) {
    cat <- grupos[g]; dcat <- plano[plano$categoria==cat,,drop=FALSE]; cor<-cores[(g-1)%%length(cores)+1]
    sitios <- unique(dcat$sitio)


    if(vista=="hierarquia") {
      colunas <- min(length(sitios),3L)
      largura_sitio <- (922-(colunas-1)*12)/colunas
      # Três UAs por fileira, com a composição própria de cada unidade.
      nome_sitio <- function(s) if(!nzchar(s)) "Sítios a definir" else
        if(grepl("^sítio[[:space:]]",s,ignore.case=TRUE)) s else paste("Sítio",s)
      tem_composicao <- function(d) any(d$subamostras>0 | d$pool>1)
      altura_sitio <- function(s) {
        d<-dcat[dcat$sitio==s,,drop=FALSE];n<-min(nrow(d),12L)
        cab<-length(quebra(nome_sitio(s),largura_sitio-24,15))*19.5
        cab+16+ceiling(n/3)*(if(tem_composicao(d))82 else 57)
      }
      alturas <- vapply(sitios,altura_sitio,numeric(1))
      linhas_sitios <- ceiling(seq_along(sitios)/3)
      alturas_linha <- vapply(unique(linhas_sitios),function(i)max(alturas[linhas_sitios==i]),numeric(1))
      cat_h <- max(sum(alturas_linha)+8*(length(alturas_linha)-1),
        72+length(quebra(cat,154,16))*21)
      caixa(26,y,1148,cat_h+16,paste0(cor,"12"),cor,12)
      texto(48,y+25,paste0("G",g),154,11,cor,TRUE)
      texto(48,y+48,cat,154,16,"#173e54",TRUE)
      texto(48,y+cat_h-10,paste0(length(unique(dcat$sitio[nzchar(dcat$sitio)]))," sítios · ",nrow(dcat)," UAs"),154,12,cor)
      for(j in seq_along(sitios)) {
        s<-sitios[j];d<-dcat[dcat$sitio==s,,drop=FALSE]
        fila<-linhas_sitios[j];sx<-236+((j-1)%%3)*(largura_sitio+12)
        sy<-y+8+if(fila==1)0 else sum(alturas_linha[seq_len(fila-1)])+8*(fila-1)
        sh<-alturas_linha[fila]
        add(sprintf('<g data-papel="sitio-conteudo" data-grupo="%d" data-sitio="%s">',g,esc(s)))
        caixa(sx,sy,largura_sitio,sh,"#ffffff",cor,10,
          sprintf('data-papel="sitio" data-grupo="%d" data-sitio="%s" data-uas="%d"',g,esc(s),nrow(d)))
        nome_h<-texto(sx+largura_sitio/2,sy+21,nome_sitio(s),largura_sitio-24,15,"#173e54",TRUE,"middle")
        add(sprintf('<path d="M %g %g H %g" fill="none" stroke="%s" stroke-opacity=".3" stroke-width="1"/>',
          sx+14,sy+nome_h+8,sx+largura_sitio-14,cor))
        n<-min(nrow(d),12L);total_exibido<-total_exibido+n
        passo<-if(tem_composicao(d))82 else 57
        for(i in seq_len(n)) {
          # Centraliza também a última fileira incompleta.
          colunas_fila<-min(3L,n-floor((i-1)/3)*3L)
          cx<-sx+largura_sitio*(((i-1)%%3)+.5)/colunas_fila
          cy<-sy+nome_h+25+floor((i-1)/3)*passo
          add(sprintf('<g data-papel="ua-conteudo" data-ua="%s" data-ua-id="%s" data-subamostras="%d" data-pool="%d">',esc(d$ua[i]),esc(d$ua_id[i]),d$subamostras[i],d$pool[i]))
          ponto(cx,cy,cor,13,FALSE,sprintf('data-papel="ua" data-ua="%s" data-ua-id="%s"',esc(d$ua[i]),esc(d$ua_id[i])))
          add(sprintf('<text x="%g" y="%g" text-anchor="middle" dominant-baseline="central" font-size="%g" font-weight="600" font-variant-numeric="tabular-nums" fill="white">%s</text>',
            cx,cy,min(12,22/(max(1,nchar(d$ua[i]))*.62)),esc(d$ua[i])))
          k<-if(d$subamostras[i]>0)d$subamostras[i] else if(d$pool[i]>1)d$pool[i] else 0L
          if(k>0) {
            exibidos<-min(k,5L)
            for(a in seq_len(exibidos)) {
              ax<-cx+(a-(exibidos+1)/2)*12
              add(sprintf('<path d="M %g %g L %g %g" fill="none" stroke="%s" stroke-width="1.2" stroke-opacity=".55" stroke-linecap="round"/>',cx,cy+14,ax,cy+29,cor))
              ponto(ax,cy+34,cor,5,d$subamostras[i]>0,
                if(d$subamostras[i]>0)'data-papel="subamostra-ilustrada"' else 'data-papel="item-pool-ilustrado"')
            }
            rotulo<-if(d$subamostras[i]>0)paste(k,if(k==1)"subamostra" else "subamostras") else paste("Pool:",k,"itens")
            add(sprintf('<text x="%g" y="%g" text-anchor="middle" font-size="10.5" fill="#537182">%s%s</text>',
              cx,cy+53,esc(rotulo),if(k>exibidos)" *" else ""))
          } else add(sprintf('<text x="%g" y="%g" text-anchor="middle" font-size="10" fill="#173e54">UA%s · direta</text>',cx,cy+25,esc(d$ua[i])))
          add('</g>')
        }
        texto(sx+largura_sitio/2,sy+sh-7,paste0(nrow(d),if(nrow(d)==1)" UA" else " UAs",if(nrow(d)>n)paste0(" · ",n," ilustradas") else ""),largura_sitio-24,10.5,"#537182",FALSE,"middle")
        add('</g>')
      }
      y<-y+cat_h+28
    } else {
      # Prancheta vetorial: células e agrupamentos desenhados, sem widget DT.
      if(g==1L) {
      cab_h <- max(65,38+max(vapply(respostas_visiveis,function(x)length(quebra(x,resposta_w-10,13)),integer(1)))*17)
      caixa(26,y,1148,cab_h,"#e9f2f5")
      texto(40,y+24,"Categoria",160,16,bold=TRUE)
      texto(224,y+24,"Sítio da UA",180,16,bold=TRUE)
      texto(416,y+24,"UA",150,16,bold=TRUE)
      texto(590,y+24,"Dentro da UA",240,16,bold=TRUE)
      texto(846,y+24,"Resposta(s)",305,16,bold=TRUE)
      for(k in seq_along(respostas_visiveis)) texto(846+(k-1)*resposta_w,y+45,
        respostas_visiveis[k],resposta_w-10,13)
      y<-y+cab_h
      }
      inicio_cat<-y
      for(s in sitios) {
        d<-dcat[dcat$sitio==s,,drop=FALSE];n<-min(nrow(d),12L);total_exibido<-total_exibido+n
        rh<-max(21.12,6.8+length(quebra(if(d$pool[1]>1)paste0("Pool físico: ",d$pool[1]," ",item) else if(d$subamostras[1]>0)paste(d$subamostras[1],"subamostras / UA") else "Medição direta na UA",182,11))*14.3)
        sh<-max(n*rh+if(nrow(d)>n)30 else 0,
          8+length(quebra(if(nzchar(s))s else "A definir",160,13))*17+if(n>1)18 else 0,
          if(length(sitios)==1) 12+length(quebra(paste0("G",g," · ",cat),158,14))*18 else 0)
        caixa(212,y,192,sh,"#f0f7f8",cor,0,
          sprintf('data-papel="sitio" data-grupo="%d" data-sitio="%s" data-uas="%d"',g,esc(s),nrow(d)))
        texto(226,y+17,if(n==1)paste0(if(nzchar(s))s else "A definir"," · ",nrow(d)," UA") else if(nzchar(s))s else "A definir",160,13,bold=TRUE)
        if(n>1)texto(226,y+sh-8,paste(nrow(d),"UAs"),160,11)
        for(i in seq_len(n)) {
          uy<-y+(i-1)*rh
          caixa(404,uy,426,rh,"#ffffff","#d7e5eb",0)
          ponto(430,uy+rh/2,cor,6,FALSE,sprintf('data-papel="ua" data-ua="%s" data-ua-id="%s"',esc(d$ua[i]),esc(d$ua_id[i])))
          texto(448,uy+rh/2+4,paste0("UA",d$ua[i]),130,12)
          composicao(d[i,,drop=FALSE],592,uy+rh/2,226)
          caixa(830,uy,344,rh,"#f8fafc","#d7e5eb",0)
          for(k in seq_along(respostas_visiveis))
            caixa(846+(k-1)*resposta_w,uy+5,resposta_w-10,rh-10,"white","#aebfc8",5,
              sprintf('stroke-dasharray="5 4" data-papel="resposta-vazia" data-variavel="%s"',esc(respostas_visiveis[k])))
        }
        if(nrow(d)>n) {
          caixa(404,y+n*rh,770,30,"#fff4e4","#e8d4b7",0)
          texto(418,y+n*rh+20,paste(nrow(d)-n,"UAs adicionais neste sítio — consulte a coleta completa"),730,13)
          sh<-max(sh,n*rh+30)
        }
        y<-y+sh
      }
      caixa(26,inicio_cat,186,y-inicio_cat,cor,cor,0)
      texto(40,inicio_cat+20,paste0("G",g," · ",cat),158,14,"white",TRUE)
      y<-y+10
    }
  }
  if(vista=="hierarquia") {
    caixa(26,y,1148,100,"#edf6f7")
    texto(42,y+24,"Como ler: categoria → sítio → unidade amostral → composição interna.",1090,15,bold=TRUE)
    ponto(50,y+47,"#188c99",8)
    texto(68,y+52,"Círculos grandes = UAs; a numeração reinicia em cada categoria.",1070,14)
    legenda<-if(any(plano$subamostras>0))"Círculos pequenos pontilhados = subamostras; cheios = itens de pool físico. Até 5 por UA; * indica síntese." else
      if(any(plano$pool>1))"Círculos pequenos cheios = itens reunidos em pool físico. Até 5 por UA; * indica síntese." else
      "Medição direta na UA: não foram declaradas subamostras nem mistura física."
    texto(42,y+76,legenda,1090,13)
    y<-y+114
    texto(26,y+12,"Cada sítio pertence a uma categoria. UAs do mesmo sítio compartilham condições locais.",1140,14)
    y<-y+38
  } else {
    texto(26,y+12,"Campos de resposta vazios: o quadro representa a organização, sem resultados simulados.",1140,15)
    y<-y+40
  }
  texto(26,y+12,"UA1, UA2… reiniciam por categoria; ua_id (G1-UA1…) identifica cada UA sem repetição.",1140,14)
  y<-y+42
  if(vista=="quadro" && length(respostas)>3L) {
    texto(26,y+12,paste0("Respostas: primeiras 3 de ",length(respostas)," variáveis no quadro; a coleta conserva todas as colunas."),1140,14)
    y<-y+42
  }
  if(total_exibido<nrow(plano)) {
    texto(26,y+12,paste0("Síntese: ",total_exibido," de ",nrow(plano)," UAs desenhadas (até 12 por sítio). O plano e a coleta conservam todas."),1140,14)
    y<-y+42
  }
  titulo_alt <- paste(titulo,txt,"Hierarquia: categoria, sítio, UA e composição interna.")
  paste0('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 ',y+12,
    '" role="img" aria-label="',esc(titulo_alt),'" data-vista="',vista,
    '" data-total-uas="',nrow(plano),'" data-total-sitios="',n_sitios,
    '" data-uas-exibidas="',total_exibido,'" style="display:block;width:100%;height:auto;font-family:Arial,sans-serif">',
    '<title>',esc(titulo_alt),'</title><rect width="1200" height="',y+12,'" fill="white"/>',
    paste(conteudo,collapse=""),'</svg>')
}
