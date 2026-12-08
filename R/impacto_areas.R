# Plano de impacto: áreas contêm sítios; cada visita contém subamostras.
# O registro de sítios é conservado ao reduzir quantidades ou remover uma área.
# Assim, códigos existentes não são atribuídos a outro local.

impacto_inteiro <- function(x) {
  if (length(x) != 1L || is.na(x) || !is.finite(x) || x < 1 || x != floor(x))
    stop("Informe quantidades inteiras positivas.", call. = FALSE)
  as.integer(x)
}

impacto_ajustar_sitios <- function(plano) {
  for (i in seq_len(nrow(plano$areas))) {
    a <- plano$areas[i, ]
    n <- impacto_inteiro(a$n_sitios)
    impacto_inteiro(a$n_subamostras)
    faltam <- n - sum(plano$sitios$area_id == a$area_id)
    if (faltam > 0L) {
      novos <- data.frame(sitio = sprintf("S%02d", seq.int(plano$proximo_sitio, length.out = faltam)),
        area_id = a$area_id, ambiente = "", fonte_impacto = "", habitat = "",
        latitude = "", longitude = "", criterio_selecao = "", observacoes = "")
      # Preserva também colunas adicionais de planos anteriormente registrados.
      for (nm in setdiff(names(plano$sitios), names(novos))) novos[[nm]] <- if (nm == "n_subamostras_sitio") NA_integer_ else ""
      plano$sitios <- rbind(plano$sitios, novos[names(plano$sitios)])
      plano$proximo_sitio <- plano$proximo_sitio + faltam
    }
  }
  plano
}

impacto_plano_novo <- function() {
  areas <- data.frame(area_id = sprintf("A%03d", 1:3),
    nome = c("Impacto 1", "Controle 1", "Controle 2"),
    condicao = c("Impacto", "Referência", "Referência"),
    n_sitios = 3L, n_subamostras = 3L)
  sitios <- data.frame(sitio = character(), area_id = character(), ambiente = character(),
    fonte_impacto = character(), habitat = character(), latitude = character(),
    longitude = character(), criterio_selecao = character(), observacoes = character())
  impacto_ajustar_sitios(list(versao = 2L, areas = areas, sitios = sitios,
    proxima_area = 4L, proximo_sitio = 1L, calendario_areas = NULL, origem = "novo"))
}

# Migração única: reproduz a distribuição dos DADOS antigos, que podia diferir
# do antigo SVG. O total de referências nunca vira quantidade por área.
impacto_plano_legado <- function(n_impacto = 3L, n_referencia = 3L, n_controles = 2L,
                                  n_subamostras = 3L, sitios = NULL) {
  n_impacto <- impacto_inteiro(n_impacto)
  n_subamostras <- impacto_inteiro(n_subamostras)
  if (is.null(sitios)) {
    n_referencia <- max(0L, as.integer(n_referencia))
    k <- min(max(1L, as.integer(n_controles)), n_referencia)
    refs <- if (k) sprintf("Referência %d", sort(rep(seq_len(k), length.out = n_referencia))) else character()
    sitios <- data.frame(sitio = sprintf("S%02d", seq_len(n_impacto + n_referencia)),
      condicao = c(rep("Impacto", n_impacto), rep("Referência", n_referencia)),
      area = c(rep("Impacto", n_impacto), refs))
  }
  stopifnot(!anyDuplicated(sitios$sitio), all(c("area", "condicao") %in% names(sitios)))
  chaves <- unique(sitios[c("area", "condicao")])
  chaves$area_id <- sprintf("A%03d", seq_len(nrow(chaves)))
  areas <- data.frame(area_id = chaves$area_id, nome = chaves$area, condicao = chaves$condicao,
    n_sitios = vapply(seq_len(nrow(chaves)), function(i)
      sum(sitios$area == chaves$area[i] & sitios$condicao == chaves$condicao[i]), integer(1)),
    n_subamostras = n_subamostras)
  sitios$area_id <- vapply(seq_len(nrow(sitios)), function(i)
    chaves$area_id[which(chaves$area == sitios$area[i] & chaves$condicao == sitios$condicao[i])[1]], character(1))
  sitios$area <- sitios$condicao <- NULL
  for (nm in c("ambiente", "fonte_impacto", "habitat", "latitude", "longitude", "criterio_selecao", "observacoes"))
    if (!nm %in% names(sitios)) sitios[[nm]] <- ""
  numero <- suppressWarnings(as.integer(sub("^S", "", sitios$sitio)))
  plano <- list(versao = 2L, areas = areas, sitios = sitios,
    proxima_area = nrow(areas) + 1L,
    proximo_sitio = max(c(0L, numero), na.rm = TRUE) + 1L,
    calendario_areas = NULL, origem = "legado")
  impacto_ajustar_sitios(plano)
}

impacto_plano_da_ficha <- function(ficha) {
  if (!identical(ficha$tipo, "impacto")) return(NULL)
  h <- ficha$hierarquia
  if (!is.null(h$plano_areas_impacto)) {
    plano <- h$plano_areas_impacto
    if(!is.null(h$campanhas_cadastro)) plano$campanhas_cadastro <- h$campanhas_cadastro
    else if(is.data.frame(h$campanhas_por_area) && all(c("campanha","periodo") %in% names(h$campanhas_por_area))) {
      antigas <- unique(h$campanhas_por_area[c("campanha","periodo")])
      antigas <- antigas[antigas$periodo %in% c("Antes","Depois"),,drop=FALSE]
      antigas$ordem <- ave(seq_len(nrow(antigas)),antigas$periodo,FUN=seq_along)
      plano$campanhas_cadastro <- antigas[c("periodo","ordem","campanha")]
    }
    return(plano)
  }
  if (is.data.frame(h$sitios_impacto) && all(c("area", "condicao", "sitio") %in% names(h$sitios_impacto)))
    return(impacto_plano_legado(n_subamostras = if (is.null(h$subamostras_por_sitio)) 1L else h$subamostras_por_sitio,
      sitios = h$sitios_impacto))
  # Fichas antigas podiam guardar apenas um total por condição. Não se
  # deduzem duas referências, nem se multiplica o total por áreas imaginadas.
  n <- h$sitios_por_nivel
  conhecido <- length(n) == 1L && !is.na(n)
  if (!conhecido) n <- 1L
  sub <- h$subamostras_por_sitio
  if (is.null(sub)) sub <- 1L
  plano <- impacto_plano_legado(n, if (identical(ficha$variante, "ba")) 0L else n, 1L, sub)
  plano$origem <- "legado_sem_areas"
  plano$legado_original <- ficha
  plano$aviso_migracao <- if (conhecido)
    "A ficha anterior guarda o total por condição, mas não a distribuição por área. O total foi preservado numa única linha de referência; confira a distribuição na planilha anterior antes de editar."
    else "A ficha anterior não informa as quantidades por área. Seus dados originais foram conservados na ficha; os valores 1 são provisórios e precisam ser conferidos na planilha anterior."
  plano
}

impacto_editar_area <- function(plano, id, nome = NULL, n_sitios = NULL, n_subamostras = NULL) {
  i <- match(id, plano$areas$area_id)
  stopifnot(!is.na(i))
  if (!is.null(nome)) {
    if (!nzchar(trimws(nome))) stop("Informe o nome de cada área.", call. = FALSE)
    plano$areas$nome[i] <- trimws(nome)
  }
  if (!is.null(n_sitios)) plano$areas$n_sitios[i] <- impacto_inteiro(n_sitios)
  if (!is.null(n_subamostras)) plano$areas$n_subamostras[i] <- impacto_inteiro(n_subamostras)
  impacto_ajustar_sitios(plano)
}

impacto_adicionar_area <- function(plano, condicao = "Referência") {
  base <- plano$areas[which(plano$areas$condicao == "Impacto")[1], ]
  id <- sprintf("A%03d", plano$proxima_area)
  numero <- plano$proxima_area - 1L
  nomes <- plano$areas$nome
  while (paste("Controle", numero) %in% nomes) numero <- numero + 1L
  plano$areas <- rbind(plano$areas, data.frame(area_id = id, nome = paste(if (condicao == "Impacto") "Impacto" else "Controle", numero),
    condicao = condicao, n_sitios = base$n_sitios, n_subamostras = base$n_subamostras))
  plano$proxima_area <- plano$proxima_area + 1L
  impacto_ajustar_sitios(plano)
}

impacto_remover_area <- function(plano, id) {
  i <- match(id, plano$areas$area_id)
  if (is.na(i) || (plano$areas$condicao[i] == "Impacto" && sum(plano$areas$condicao == "Impacto") == 1L)) return(plano)
  plano$areas <- plano$areas[-i, , drop = FALSE]
  plano
}

impacto_areas_ativas <- function(plano, tipo) {
  plano$areas[if (tipo == "ba") plano$areas$condicao == "Impacto" else rep(TRUE, nrow(plano$areas)), , drop = FALSE]
}

impacto_sitios_ativos <- function(plano, tipo) {
  areas <- impacto_areas_ativas(plano, tipo)
  do.call(rbind, lapply(seq_len(nrow(areas)), function(i) {
    a <- areas[i, ]
    s <- utils::head(plano$sitios[plano$sitios$area_id == a$area_id, , drop = FALSE], a$n_sitios)
    s$area <- a$nome
    s$condicao <- a$condicao
    s$sitio_rotulo <- paste0("S", seq_len(nrow(s)))
    s$n_subamostras <- if ("n_subamostras_sitio" %in% names(s)) ifelse(is.na(s$n_subamostras_sitio), a$n_subamostras, s$n_subamostras_sitio) else a$n_subamostras
    s[c("sitio", "area_id", "area", "condicao", "n_subamostras", setdiff(names(s), c("sitio", "area_id", "area", "condicao", "n_subamostras")))]
  }))
}

# O calendário padrão é compartilhado. Uma vinculação explícita permite
# representar planos restaurados com campanhas diferentes por área.
impacto_calendario_areas <- function(areas, campanhas, vinculos = NULL) {
  if (is.null(vinculos)) vinculos <- expand.grid(area_id = areas$area_id,
    campanha = campanhas$campanha, stringsAsFactors = FALSE)
  vinculos <- unique(vinculos[c("area_id", "campanha")])
  vinculos <- vinculos[vinculos$area_id %in% areas$area_id & vinculos$campanha %in% campanhas$campanha, , drop = FALSE]
  vinculos$area <- areas$nome[match(vinculos$area_id, areas$area_id)]
  vinculos$periodo <- campanhas$periodo[match(vinculos$campanha, campanhas$campanha)]
  vinculos$data_prevista <- campanhas$data_prevista[match(vinculos$campanha, campanhas$campanha)]
  vinculos
}

impacto_registros_coleta <- function(sitios, calendario) {
  linhas <- lapply(seq_len(nrow(sitios)), function(i) {
    s <- sitios[i, ]
    c <- calendario[calendario$area_id == s$area_id, , drop = FALSE]
    if (!nrow(c)) return(NULL)
    idx <- rep(seq_len(nrow(c)), each = s$n_subamostras)
    data.frame(sitio = s$sitio, area_id = s$area_id, area = s$area, condicao = s$condicao,
      campanha = c$campanha[idx], periodo = c$periodo[idx], data_prevista = c$data_prevista[idx],
      subamostra = rep(seq_len(s$n_subamostras), nrow(c)))
  })
  resultado <- do.call(rbind, linhas)
  if (is.null(resultado)) return(data.frame(sitio = character(), area_id = character(), area = character(),
    condicao = character(), campanha = character(), periodo = character(), data_prevista = character(), subamostra = integer()))
  rownames(resultado) <- NULL
  resultado$subamostra_id <- paste(resultado$sitio, resultado$campanha,
    sprintf("SUB%03d", resultado$subamostra), sep = "_")
  resultado
}

impacto_resumo_areas <- function(areas, calendario, sitios = NULL) {
  areas$Campanhas <- vapply(areas$area_id, function(id) sum(calendario$area_id == id), integer(1))
  areas$Registros_por_campanha <- if (is.null(sitios)) areas$n_sitios * areas$n_subamostras else
    vapply(areas$area_id, function(id) sum(sitios$n_subamostras[sitios$area_id == id]), numeric(1))
  areas$Subamostras_por_sitio <- vapply(seq_len(nrow(areas)), function(i) {
    z <- if (is.null(sitios)) areas$n_subamostras[i] else sitios$n_subamostras[sitios$area_id == areas$area_id[i]]
    if (length(unique(z)) == 1L) as.character(z[1]) else paste(range(z), collapse = "–")
  }, character(1))
  areas$Linhas <- areas$Registros_por_campanha * areas$Campanhas
  areas
}

desenhar_areas_impacto_svg <- function(areas, sitios) {
  esc <- function(x) as.character(htmltools::htmlEscape(x, attribute = TRUE))
  partes <- character()
  y <- 12
  for (i in seq_len(nrow(areas))) {
    a <- areas[i, ]
    s <- sitios[sitios$area_id == a$area_id, , drop = FALSE]
    exibidos <- min(6L, nrow(s))
    altura <- 76 + ceiling(exibidos / 3) * 106 + if (nrow(s) > exibidos) 20 else 0
    cor <- if (a$condicao == "Impacto") "#E76F51" else "#2E7D8F"
    fundo <- if (a$condicao == "Impacto") "#fff6f2" else "#f0f7f8"
    partes <- c(partes, sprintf('<g class="impacto-area" data-area-id="%s"><title>%s: %d sítios; %d subamostras por sítio e campanha</title><rect x="8" y="%g" width="624" height="%g" rx="12" fill="%s" stroke="%s"/><text x="22" y="%g" font-size="18" font-weight="700">%s</text><text x="22" y="%g" font-size="14">%s · %s</text>',
      esc(a$area_id), esc(a$nome), a$n_sitios, a$n_subamostras, y, altura, fundo, cor,
      y + 23, esc(if (nchar(a$nome) > 65) paste0(substr(a$nome, 1, 62), "…") else a$nome),
      y + 43, esc(a$condicao), esc(a$area_id)))
    for (j in seq_len(exibidos)) {
      x <- 22 + ((j - 1) %% 3) * 202
      sy <- y + 54 + ((j - 1) %/% 3) * 106
      partes <- c(partes, sprintf('<g class="impacto-sitio" data-sitio-id="%s" data-area-id="%s" transform="translate(%g %g)"><title>%s: %d subamostras por campanha</title><text x="9" y="12" font-size="14" font-weight="600">%s</text><path class="impacto-parcela" d="M 24 22 Q 8 21 11 39 L 8 74 Q 6 89 24 87 L 155 91 Q 178 93 175 75 L 171 36 Q 172 18 153 20 Z" fill="white" stroke="%s" stroke-width="1.3"/>',
        esc(s$sitio[j]), esc(a$area_id), x, sy, esc(s$sitio[j]), a$n_subamostras, esc(s$sitio[j]), cor))
      # Posições apenas ilustrativas, sem coordenadas reais nem sorteio de campo.
      px <- c(46, 126, 85, 145, 32, 65, 112, 79, 146, 35, 114, 65)
      py <- c(42, 46, 74, 73, 73, 59, 64, 38, 58, 56, 81, 81)
      for (k in seq_len(min(12L, a$n_subamostras))) partes <- c(partes,
        sprintf('<circle class="impacto-subamostra" data-subamostra="%d" cx="%g" cy="%g" r="4" fill="%s"/>', k, px[k], py[k], cor))
      if (a$n_subamostras > 12L) partes <- c(partes, sprintf('<text x="9" y="103" font-size="11">12 pontos + %d subamostras</text>', a$n_subamostras - 12L))
      partes <- c(partes, '</g>')
    }
    if (nrow(s) > exibidos) partes <- c(partes, sprintf('<text x="22" y="%g" font-size="12">%d de %d sítios representados; + %d sítios com %d subamostras cada.</text>', y + altura - 33, exibidos, nrow(s), nrow(s) - exibidos, a$n_subamostras))
    partes <- c(partes, sprintf('<text class="impacto-total-area" x="22" y="%g" font-size="13">%d sítios × %d subamostras = %d registros por campanha</text>',
      y + altura - 12, a$n_sitios, a$n_subamostras, a$n_sitios * a$n_subamostras))
    partes <- c(partes, '</g>')
    y <- y + altura + 14
  }
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 %g" role="img" aria-label="Áreas, sítios e subamostras — esquema ilustrativo, sem escala" style="width:100%%;height:auto;font:14px Calibri,Arial,sans-serif;fill:#0F3B5F">', y), paste(partes, collapse = ""), '</svg>')
}

# Ajustar quantidades conserva locais retirados e os códigos permanentes.
impacto_quantidade_locais <- function(plano, condicao, n) {
  n <- impacto_inteiro(n)
  if (is.null(plano$locais_guardados)) plano$locais_guardados <- plano$areas[FALSE, ]
  ids <- which(plano$areas$condicao == condicao)
  if (length(ids) > n) {
    retirar <- ids[seq.int(n + 1L, length(ids))]
    plano$locais_guardados <- rbind(plano$locais_guardados, plano$areas[retirar, ])
    plano$areas <- plano$areas[-retirar, , drop = FALSE]
  }
  while (sum(plano$areas$condicao == condicao) < n) {
    guardado <- which(plano$locais_guardados$condicao == condicao)
    if (length(guardado)) {
      i <- guardado[1]
      plano$areas <- rbind(plano$areas, plano$locais_guardados[i, ])
      plano$locais_guardados <- plano$locais_guardados[-i, , drop = FALSE]
    } else {
      plano <- impacto_adicionar_area(plano, condicao)
      i <- nrow(plano$areas)
      prefixo <- if (condicao == "Impacto") "Impacto" else "Controle"
      numero <- 1L
      while (paste(prefixo, numero) %in% plano$areas$nome[-i]) numero <- numero + 1L
      plano$areas$nome[i] <- paste(prefixo, numero)
    }
  }
  impacto_ajustar_sitios(plano)
}

impacto_subamostras_sitio <- function(plano, sitio, n) {
  n <- impacto_inteiro(n)
  if (!"n_subamostras_sitio" %in% names(plano$sitios)) plano$sitios$n_subamostras_sitio <- NA_integer_
  i <- match(sitio, plano$sitios$sitio)
  if (is.na(i)) stop("Sítio não cadastrado.", call. = FALSE)
  plano$sitios$n_subamostras_sitio[i] <- n
  plano
}

# Esquema do plano editável: os períodos atravessam os mesmos locais e sítios.
# Rótulos visuais comuns aos desenhos; as chaves do cadastro são preservadas.
impacto_rotulos_sitios <- function(areas, sitios) {
  rotulos <- stats::setNames(as.character(sitios$sitio), sitios$sitio)
  ordem <- order(areas$condicao != "Impacto", seq_len(nrow(areas)))
  numero <- 0L
  for(i in ordem) {
    ids <- which(sitios$area_id == areas$area_id[i])
    rotulos[ids] <- paste0("S", numero + seq_along(ids))
    numero <- numero + length(ids)
  }
  rotulos
}

impacto_esquema_editavel_svg <- function(areas, sitios, campanhas, local = NULL, calendario = NULL, tipo = "baci", secao = "completo") {
  if (secao == "tempo") return(impacto_hierarquia_tempo_svg(areas, sitios, campanhas, calendario, tipo))
  rotulos <- impacto_rotulos_sitios(areas, sitios)
  esc <- function(x) as.character(htmltools::htmlEscape(x, attribute = TRUE))
  curto <- function(x, n = 25) ifelse(nchar(x) > n, paste0(substr(x, 1, n - 1), "…"), x)
  rect <- function(x,y,w,h,f,b="#cbd8e2",r=8) sprintf('<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s" stroke="%s"/>',x,y,w,h,r,f,b)
  txt <- function(x,y,t,size=16,cor="#10284a",peso=400) sprintf('<text x="%g" y="%g" font-size="%g" fill="%s" font-weight="%g">%s</text>',x,y,size,cor,peso,esc(t))
  circ <- function(x,y,r,cor,classe="",dash=FALSE) sprintf('<circle class="%s" cx="%g" cy="%g" r="%g" fill="white" stroke="%s" stroke-width="1.8"%s/>',classe,x,y,r,cor,if(dash)' stroke-dasharray="3 2"' else '')
  cor_grupo <- function(c) if (c=="Impacto") "#E76F51" else "#2E7D8F"
  periodos <- if(tipo=="ci") "Depois" else c("Antes","Depois")
  partes <- c(rect(10,10,1180,58,"#0e3f61","#0e3f61"), txt(28,47,paste(switch(tipo,baci="BACI",baci_assimetrico="BACI assimétrico",ba="Antes–depois",ci="Controle–impacto"),if (secao == "espaco") "— Desenho amostral" else "— meu desenho amostral"),if (secao == "espaco") 18.2 else 26,"white",700))
  centro <- function(x,y,t,size=16,cor="#0F3B5F",peso=400) sub('<text ', '<text text-anchor="middle" ',txt(x,y,t,size,cor,peso),fixed=TRUE)
  curva <- function(x1,y1,x2,y2,cor) sprintf('<path d="M %g %g C %g %g %g %g %g %g" fill="none" stroke="%s" stroke-width="2"/>',x1,y1,x1,y1+35,x2,y2-35,x2,y2,cor)
  partes <- c(partes,txt(28,102,"1 · A hierarquia no espaço",23,"#0F3B5F",700))
  # Impactos à esquerda; locais mantêm seus códigos mesmo com nomes editáveis.
  ordem <- order(areas$condicao != "Impacto",seq_len(nrow(areas)))
  exib <- utils::head(areas[ordem,,drop=FALSE],8)
  colunas <- min(4L,nrow(exib)); largura <- 1160/colunas
  linhas <- ceiling(nrow(exib)/colunas)
  for(linha in seq_len(linhas)) {
    indices <- seq.int((linha-1)*colunas+1,min(linha*colunas,nrow(exib)))
    topo <- 148+(linha-1)*300
    for(j in seq_along(indices)) {
      z <- exib[indices[j],]; cx <- 20+(j-.5)*largura; cor <- cor_grupo(z$condicao)
      ss <- sitios[sitios$area_id==z$area_id,,drop=FALSE]
      ns <- min(if(colunas<=2)5L else 3L,nrow(ss))
      partes <- c(partes,sprintf('<g class="impacto-local" data-local-id="%s"><title>%s</title>',esc(z$area_id),esc(z$nome)),
        centro(cx,topo-12,if(z$condicao=="Impacto")"IMPACTO" else "CONTROLE",14,cor,700),
        rect(cx-largura*.43,topo,largura*.86,54,cor,cor,12),
        centro(cx,topo+24,curto(z$nome,if(colunas<=2)45 else 27),17,"white",700),
        centro(cx,topo+43,z$area_id,12,"white"))
      for(k in seq_len(ns)) {
        sx <- cx-largura*.43+(k-.5)*(largura*.86/ns)
        sy <- topo+130; suby <- topo+199
        partes <- c(partes,curva(cx,topo+54,sx,sy-17,cor),
          sprintf('<g class="impacto-sitio" data-sitio-id="%s">',esc(ss$sitio[k])),
          rect(sx-28,sy-17,56,34,if(z$condicao=="Impacto")"#FCE7DF" else "#E3F1F2",cor,17),
          centro(sx,sy+5,rotulos[[ss$sitio[k]]],14,cor,700))
        nsub <- ss$n_subamostras[k]; nvis <- min(3L,nsub)
        for(m in seq_len(nvis)) {
          px <- sx+(m-(nvis+1)/2)*19
          partes <- c(partes,curva(sx,sy+17,px,suby-7,cor),
            sprintf('<circle class="impacto-subamostra" cx="%g" cy="%g" r="7" fill="#5CB7B8"/>',px,suby))
        }
        partes <- c(partes,sprintf('<path d="M %g %g q 0 9 9 9 h 13 l 6 7 l 6 -7 h 13 q 9 0 9 -9" fill="none" stroke="#607789" stroke-width="1.5"/>',sx-28,suby+13),
          centro(sx,suby+46,paste(nsub,"sub."),12),'</g>')
      }
      partes <- c(partes,centro(cx,topo+271,sprintf("%d sítios · %d representados",nrow(ss),ns),13),'</g>')
    }
  }
  y <- 148+linhas*300
  if(nrow(areas)>nrow(exib)) {
    partes <- c(partes,txt(28,y,sprintf("%d locais no plano; %d representados. O detalhe abaixo permite consultar cada local.",nrow(areas),nrow(exib)),15))
    y <- y+30
  }
  legenda <- c("Local: área de controle ou impacto; sítios e subamostras permanecem vinculados a ela.",
    "Sítio: unidade espacial dentro do local. Sítios não criam novos locais impactados.",
    "Subamostra: coleta dentro de um sítio em cada campanha; os números mostram as quantidades reais.",
    "Campanha: dimensão temporal que atravessa os locais e sítios; veja a estrutura temporal abaixo.")
  for(i in seq_along(legenda)) partes <- c(partes,rect(28,y+(i-1)*30-13,13,13,c("#0F3B5F","#2E7D8F","#5CB7B8","#ED9B32")[i],r=3),txt(52,y+(i-1)*30,legenda[i],15))
  y <- y+145
  if (secao == "espaco") return(paste0(
    sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 %g" role="img" aria-label="Hierarquia no espaço do plano de impacto" style="width:100%%;height:auto;font-family:Arial,sans-serif">', y),
    rect(8,8,1184,y-16,"white","#D2E1ED",12),paste0(partes,collapse=""),'</svg>'))
  partes <- c(partes,txt(28,y,"2 · A hierarquia no tempo",23,"#0F3B5F",700))
  y <- y+24
  if(tipo=="ci") { partes<-c(partes,txt(28,y,"Sem dados antes do evento",18,"#0F3B5F",700)); y<-y+28 }
  if(is.null(local)||!local %in% areas$area_id)local<-areas$area_id[1]
  a<-areas[match(local,areas$area_id),]; ss<-sitios[sitios$area_id==local,,drop=FALSE]
  partes<-c(partes,txt(20,y+22,paste("Detalhe:",curto(a$nome,50)),23,"#0e3f61",700))
  y<-y+38
  if(length(periodos)==2) partes<-c(partes,
    sprintf('<path d="M 600 %g V %g" stroke="#ED9B32" stroke-width="2" stroke-dasharray="7 5"/>',y,y+245),
    centro(600,y-12,"Evento",14,"#C67C20",700))
  for(k in seq_along(periodos)) {
    per<-periodos[k]; x0<-if(length(periodos)==1)20 else 20+(k-1)*590
    w<-if(length(periodos)==1)1160 else 570
    cp<-campanhas[campanhas$periodo==per,,drop=FALSE]
    # O vínculo por local decide quais visitas estão previstas.
    if(!is.null(calendario)) cp<-cp[cp$campanha %in% calendario$campanha[calendario$area_id==local],,drop=FALSE]
    cor<-if(per=="Antes")"#2e84cf" else "#ed7d16"
    partes<-c(partes,rect(x0,y,w,245,if(per=="Antes")"#e6f3fe" else "#fff0de",cor),txt(x0+12,y+26,sprintf("%s · %d campanhas; %d exibidas",per,nrow(cp),min(4,nrow(cp))),18,cor,700))
    for(j in seq_len(min(3,nrow(ss)))) {
      sy<-y+75+(j-1)*48
      partes<-c(partes,txt(x0+12,sy+5,rotulos[[ss$sitio[j]]],15),txt(x0+12,sy+22,sprintf("%d sub.",ss$n_subamostras[j]),12))
      for(l in seq_len(min(4,nrow(cp)))) {
        sx<-x0+100+(l-1)*110
        if(j==1)partes<-c(partes,txt(sx,y+51,cp$campanha[l],15,cor,700))
        partes<-c(partes,rect(sx-8,sy-15,96,36,"white",cor))
        for(m in seq_len(min(3,ss$n_subamostras[j])))partes<-c(partes,circ(sx+9+(m-1)*25,sy+3,7,"#5CB7B8","impacto-subamostra",TRUE))
        if(ss$n_subamostras[j]>3)partes<-c(partes,txt(sx+69,sy+7,"+",14))
      }
    }
    partes<-c(partes,txt(x0+12,y+231,sprintf("%d sítios; %d representados. Cada célula = sítio × campanha.",nrow(ss),min(3,nrow(ss))),14))
  }
  y<-y+272
  total<-if(is.null(calendario)) sum(sitios$n_subamostras)*nrow(campanhas) else sum(vapply(seq_len(nrow(sitios)),function(i) sitios$n_subamostras[i]*sum(calendario$area_id==sitios$area_id[i]),numeric(1)))
  partes<-c(partes,txt(20,y,sprintf("%d controles · %d impactos · %d sítios · %d campanhas · %d coletas de campo",sum(areas$condicao=="Referência"),sum(areas$condicao=="Impacto"),nrow(sitios),nrow(campanhas),total),18,"#0e3f61",700),txt(20,y+28,"Coletas de campo não equivalem a réplicas independentes do impacto. Símbolos sem escala espacial.",16),txt(20,y+55,"Tempo atravessa os mesmos locais e sítios; pontos verde-água são subamostras de campo.",16))
  if(any(campanhas$periodo=="Durante"))partes<-c(partes,txt(20,y+81,sprintf("Durante: %d campanhas adicionais incluídas no total; consulte o calendário.",sum(campanhas$periodo=="Durante")),16))
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 %g" role="img" aria-label="Plano editável de impacto" style="width:100%%;height:auto;font-family:Arial,sans-serif">',y+110),rect(8,8,1184,y+94,"white","#D2E1ED",12),paste0(partes,collapse=""),'</svg>')
}

# Todos os sítios e campanhas do plano; uma bolinha por subamostra prevista.
impacto_hierarquia_tempo_svg <- function(areas, sitios, campanhas, calendario = NULL, tipo = "baci") {
  esc <- function(x) as.character(htmltools::htmlEscape(x, attribute = TRUE))
  txt <- function(x,y,t,size=13,cor="#0F3B5F") sprintf('<text x="%g" y="%g" font-size="%g" fill="%s">%s</text>',x,y,size,cor,esc(t))
  rect <- function(x,y,w,h,fill="#FFFFFF") sprintf('<rect x="%g" y="%g" width="%g" height="%g" fill="%s" stroke="#CBD8E2"/>',x,y,w,h,fill)
  rotulos <- impacto_rotulos_sitios(areas, sitios)
  centro <- function(x,y,t,size=16) sub("<text ", '<text text-anchor="middle" ', txt(x,y,t,size), fixed=TRUE)
  partes <- c(txt(24,32,"A hierarquia no tempo",24))
  if(tipo=="ci") campanhas <- campanhas[campanhas$periodo=="Depois",,drop=FALSE]
  # Período sem observação recebe coluna vazia; nunca inventa uma campanha.
  colunas <- list()
  for(per in c("Antes","Durante","Depois")) {
    cp <- campanhas[campanhas$periodo==per,,drop=FALSE]
    if(!nrow(cp) && per=="Durante") next
    if(!nrow(cp)) colunas[[length(colunas)+1L]] <- list(periodo=per,campanha=NA_character_,rotulo="")
    else for(k in seq_len(nrow(cp))) colunas[[length(colunas)+1L]] <- list(periodo=per,campanha=cp$campanha[k],rotulo=paste("Campanha",match(cp$campanha[k],campanhas$campanha)))
  }
  ordem <- order(areas$condicao!="Impacto",seq_len(nrow(areas)))
  y <- 52; linhas <- 0L; registros <- 0L
  # Os totais contam sítio × campanha uma única vez, independentemente dos blocos visuais.
  for(i in seq_len(nrow(areas))) {
    ss <- sitios[sitios$area_id==areas$area_id[i],,drop=FALSE]; cp <- campanhas
    if(!is.null(calendario)) cp <- cp[cp$campanha %in% calendario$campanha[calendario$area_id==areas$area_id[i]],,drop=FALSE]
    linhas <- linhas+nrow(ss)*nrow(cp); registros <- registros+sum(ss$n_subamostras)*nrow(cp)
  }
  blocos <- split(seq_along(colunas),ceiling(seq_along(colunas)/8))
  for(indices in blocos) {
    cs <- colunas[indices]; w <- 720/length(cs)
    # Local e sítio: 40% de 115; campanhas: 80% da largura anterior.
    partes <- c(partes,rect(24,y,46,48,"#EAF2F7"),centro(47,y+29,"Local",14),
      rect(70,y,46,48,"#EAF2F7"),centro(93,y+29,"Sítio",14))
    periodos <- vapply(cs, function(z) z$periodo, character(1))
    for(per in unique(periodos)) {
      pos <- which(periodos==per); x <- 116+(min(pos)-1)*w
      cor <- if(per=="Antes") "#E6F3FE" else if(per=="Durante") "#F0EAF7" else "#FFF0DE"
      partes <- c(partes,rect(x,y,length(pos)*w,24,cor),centro(x+length(pos)*w/2,y+17,per,14))
    }
    for(l in seq_along(cs)) {
      x <- 116+(l-1)*w
      partes <- c(partes,rect(x,y+24,w,24,"#F5FAFC"),centro(x+w/2,y+41,cs[[l]]$rotulo,13))
    }
    y <- y+48
    for(i in ordem) {
      a <- areas[i,]; ss <- sitios[sitios$area_id==a$area_id,,drop=FALSE]
      cor <- if(a$condicao=="Impacto") "#B64B35" else "#2E7D8F"
      grupo <- if(a$condicao=="Impacto") "Impacto" else "Referência"
      codigo_local <- paste0(if(grupo=="Impacto") "I" else "C",match(i,which(areas$condicao==grupo)))
      for(j in seq_len(nrow(ss))) {
        nsub <- ss$n_subamostras[j]; h <- max(26,10+ceiling(nsub/5)*10)
        partes <- c(partes,sprintf('<g class="impacto-tempo-sitio" data-local-id="%s" data-sitio-id="%s">',esc(a$area_id),esc(ss$sitio[j])),
          rect(24,y,46,h),txt(36,y+h/2+5,codigo_local,14,cor),
          rect(70,y,46,h),txt(82,y+h/2+5,rotulos[[ss$sitio[j]]],14,cor))
        for(l in seq_along(cs)) {
          c <- cs[[l]]; x <- 116+(l-1)*w
          prevista <- !is.na(c$campanha) && (is.null(calendario) || any(calendario$area_id==a$area_id & calendario$campanha==c$campanha))
          partes <- c(partes,rect(x,y,w,h))
          if(prevista) {
            partes <- c(partes,sprintf('<g class="impacto-tempo-celula" data-campanha="%s" transform="translate(%g %g) scale(%g) translate(%g %g)">',esc(c$campanha),x+w/2,y+h/2,min(1,w/120),-x-w/2,-y-h/2),txt(x+w/2+36,y+h/2+6,"x̄",19),
              sprintf('<path class="impacto-media-seta" d="M %g %g H %g m -6 -4 l 6 4 l -6 4" fill="none" stroke="#0F3B5F" stroke-width="1.5"/>',x+w/2+8,y+h/2,x+w/2+29))
            for(m in seq_len(nsub)) partes <- c(partes,sprintf('<circle class="impacto-subamostra" cx="%g" cy="%g" r="3.5" fill="#5CB7B8"/>',x+w/2-28+(((m-1)%%5)-(min(5,nsub)-1)/2)*10,y+h/2+(floor((m-1)/5)-(ceiling(nsub/5)-1)/2)*10))
            partes <- c(partes,'</g>')
          }
        }
        partes <- c(partes,'</g>'); y <- y+h
      }
    }
    y <- y+18
  }
  partes <- c(partes,rect(24,y,812,64,"#EAF2F7"),
    txt(40,y+26,sprintf("%d locais · %d sítios · %d campanhas · %d linhas (sítio × campanha)",nrow(areas),nrow(sitios),nrow(campanhas),linhas),13),
    txt(40,y+48,sprintf("%d registros de subamostras · x̄ é um símbolo de resumo, sem valores calculados.",registros),13))
  partes <- c(partes,
    txt(40,y+88,"Uma linha por sítio; x̄ representa a média das subamostras no sítio em cada campanha."),
    txt(40,y+106,"Os sítios só são UAs independentes se não houver dependência relevante por processos biológicos,"),
    txt(40,y+124,"condições ambientais compartilhadas ou outros mecanismos, na escala da análise. Os mesmos códigos"),
    txt(40,y+142,"identificam os sítios ou unidades acompanhadas nas campanhas; observações dentro de cada visita"),
    txt(40,y+160,"não são novos impactos."),
    txt(40,y+178,"Subamostras e revisitas não criam novas UAs; sítios do mesmo local não replicam o impacto entre locais."))
  paste0(sprintf('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 %g" role="img" aria-label="Tabela da hierarquia no tempo: locais, sítios e campanhas" style="width:100%%;height:auto;font-family:Arial,sans-serif">',y+196),'<g transform="translate(164 0)">',paste0(partes,collapse=""),'</g></svg>')
}

# BA de embarcações: uma viagem por embarcação em cada campanha; peixes dentro da viagem.
impacto_ba_unidades <- function(n, nomes = NULL, peixes = 3L) {
  n <- impacto_inteiro(n)
  data.frame(embarcacao_id = sprintf("E%03d", seq_len(n)),
    embarcacao = if (is.null(nomes)) paste("Embarcação", seq_len(n)) else nomes,
    peixes_por_viagem = rep(impacto_inteiro(peixes), n))
}
impacto_ba_coleta <- function(unidades, campanhas) {
  do.call(rbind, lapply(seq_len(nrow(unidades)), function(i) {
    u <- unidades[i, ]; idx <- rep(seq_len(nrow(campanhas)), each = u$peixes_por_viagem)
    viagem <- paste(u$embarcacao_id, campanhas$campanha[idx], sep = "_")
    peixe <- rep(seq_len(u$peixes_por_viagem), nrow(campanhas))
    data.frame(embarcacao_id = u$embarcacao_id, embarcacao = u$embarcacao,
      campanha = campanhas$campanha[idx], periodo = campanhas$periodo[idx], data_prevista = campanhas$data_prevista[idx],
      viagem_id = viagem, peixe = peixe, subamostra_id = paste0(viagem, "_P", peixe), data_real = "", esforco_real = "", observacoes = "")
  }))
}
impacto_ba_svg <- function(unidades, campanhas, selecionada = NULL) {
  esc <- function(x) as.character(htmltools::htmlEscape(x, attribute = TRUE))
  n <- nrow(unidades); total <- sum(unidades$peixes_por_viagem)*nrow(campanhas)
  if(is.null(selecionada)||!selecionada %in% unidades$embarcacao_id)selecionada<-unidades$embarcacao_id[1]
  peixes <- unidades$peixes_por_viagem[match(selecionada,unidades$embarcacao_id)]
  p <- c('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 650" role="img" aria-label="Embarcações, viagens e peixes — antes e depois" style="width:100%;height:auto;font-family:Arial,sans-serif;fill:#10284a">',
    '<text x="20" y="35" font-size="26" font-weight="700">Antes–depois: as mesmas embarcações</text>')
  for(k in 1:2) {
    per<-c("Antes","Depois")[k];cor<-c("#2e84cf","#ed7d16")[k];x<-20+(k-1)*600
    cp<-campanhas[campanhas$periodo==per,]; nn<-min(6,n)
    p<-c(p,sprintf('<rect x="%d" y="60" width="560" height="290" rx="10" fill="%s" fill-opacity=".08" stroke="%s"/><text x="%d" y="90" font-size="22" fill="%s">%s · %d viagens por embarcação</text>',x,cor,cor,x+16,cor,per,nrow(cp)))
    for(j in seq_len(nn)) {
      sx<-x+20+((j-1)%%3)*180;sy<-120+((j-1)%/%3)*110
      p<-c(p,sprintf('<rect x="%d" y="%d" width="160" height="88" rx="8" fill="white" stroke="%s"/><text x="%d" y="%d" font-size="16">%s</text><text x="%d" y="%d" font-size="14">%d viagens × %d peixes</text>',sx,sy,cor,sx+8,sy+23,esc(substr(unidades$embarcacao[j],1,17)),sx+8,sy+48,nrow(cp),unidades$peixes_por_viagem[j]))
      p<-c(p,sprintf('<text x="%d" y="%d" font-size="13">%s</text>',sx+8,sy+71,esc(paste(utils::head(cp$campanha,4),collapse=" · "))))
    }
    p<-c(p,sprintf('<text x="%d" y="335" font-size="14">%d embarcações; %d representadas.</text>',x+16,n,nn))
  }
  p<-c(p,'<path d="M 600 65 V 350" stroke="#ED9B32" stroke-width="3" stroke-dasharray="8 6"/><text x="558" y="55" font-size="16" fill="#bf252b">Evento</text>',
    sprintf('<text x="20" y="392" font-size="22" font-weight="700">Detalhe: %s → viagens → peixes</text>',esc(unidades$embarcacao[match(selecionada,unidades$embarcacao_id)])))
  for(j in seq_len(min(6,nrow(campanhas)))) {
    x<-25+(j-1)*193;cor<-if(campanhas$periodo[j]=="Antes")"#2e84cf" else "#ed7d16"
    p<-c(p,sprintf('<rect x="%d" y="415" width="180" height="105" rx="8" fill="white" stroke="%s"/><text x="%d" y="442" font-size="16">Viagem %s</text>',x,cor,x+10,esc(campanhas$campanha[j])))
    for(l in seq_len(min(4,peixes)))p<-c(p,sprintf('<circle cx="%d" cy="468" r="9" fill="white" stroke="%s" stroke-dasharray="3 2"/>',x+20+(l-1)*35,cor))
    p<-c(p,sprintf('<text x="%d" y="503" font-size="14">%d peixes; %d desenhados</text>',x+10,peixes,min(4,peixes)))
  }
  p<-c(p,sprintf('<text x="20" y="554" font-size="18">%d embarcações · %d campanhas/viagens por embarcação · %d coletas de peixes</text>',n,nrow(campanhas),total),
    '<text x="20" y="586" font-size="16">Viagens e peixes não são novas embarcações. Sem controle contemporâneo, outras mudanças podem explicar a diferença.</text>',
    '<text x="20" y="618" font-size="16">Símbolos ilustrativos, sem escala; valores originais são preservados, sem agregação obrigatória.</text></svg>')
  paste0(p,collapse="")
}

impacto_escrever_word_ba <- function(arquivo, pergunta, metodologia, unidades, dicionario) {
  doc <- officer::read_docx()
  doc <- officer::body_add_par(doc, "Planejamento BA de embarcações", style = "heading 1")
  doc <- officer::body_add_par(doc, pergunta)
  for (t in metodologia) doc <- officer::body_add_par(doc, t)
  doc <- officer::body_add_table(doc, unidades)
  doc <- officer::body_add_par(doc, "Embarcação → viagens → peixes. Respostas originais são conservadas na planilha; bancada tem tabela separada.")
  doc <- officer::body_add_table(doc, dicionario)
  print(doc, target = arquivo)
  invisible(arquivo)
}

# Visão curta para a coluna da aba Tipo; o desenho completo mantém a largura total.
impacto_visao_geral_svg <- function(areas, sitios, campanhas, tipo = "baci") {
  esc <- function(x) as.character(htmltools::htmlEscape(x,attribute=TRUE))
  curto <- function(x) if(nchar(x)>12) paste0(substr(x,1,11),"…") else x
  periodos <- if(tipo=="ci")"Depois" else c("Antes","Depois")
  p<-c('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 560" role="img" aria-label="Visão geral do plano editável" style="width:100%;height:auto;font-family:Arial,sans-serif;fill:#10284a">',
    '<text x="15" y="30" font-size="22" font-weight="700">Meu plano de impacto</text>')
  for(k in seq_along(periodos)) {
    per<-periodos[k];x<-if(length(periodos)==1)155 else 10+(k-1)*300
    cor<-if(per=="Antes")"#2e84cf" else "#ed7d16"
    p<-c(p,sprintf('<rect x="%d" y="52" width="280" height="386" rx="10" fill="white" stroke="%s"/><text x="%d" y="83" font-size="18" fill="%s" font-weight="700">%s · %d campanhas</text>',x,cor,x+12,cor,per,sum(campanhas$periodo==per)))
    for(g in 1:2) {
      grupo<-c("Referência","Impacto")[g]; a<-areas[areas$condicao==grupo,,drop=FALSE]; sy<-110+(g-1)*160
      cg<-if(grupo=="Impacto")"#E76F51" else "#2E7D8F"
      p<-c(p,sprintf('<text x="%d" y="%d" font-size="16" fill="%s" font-weight="700">%s · %d locais</text>',x+12,sy,cg,if(g==1)"Controle" else "Impacto",nrow(a)))
      for(j in seq_len(min(2,nrow(a)))) {
        sx<-x+12+(j-1)*131;ss<-sitios[sitios$area_id==a$area_id[j],,drop=FALSE]
        p<-c(p,sprintf('<g class="impacto-local" data-local-id="%s" data-periodo="%s"><title>%s</title><rect x="%d" y="%d" width="124" height="104" rx="8" fill="%s"/><text x="%d" y="%d" font-size="16" fill="white" font-weight="700">%s</text>',esc(a$area_id[j]),per,esc(a$nome[j]),sx,sy+14,cg,sx+6,sy+36,esc(curto(a$nome[j]))))
        for(l in seq_len(min(3,nrow(ss)))) p<-c(p,sprintf('<circle cx="%d" cy="%d" r="13" fill="white"/><text x="%d" y="%d" font-size="16">S%d</text>',sx+24+(l-1)*38,sy+64,sx+15+(l-1)*38,sy+69,l))
        p<-c(p,sprintf('<text x="%d" y="%d" font-size="16" fill="white">%d sítios</text><text x="%d" y="%d" font-size="16" fill="white">%d vistos</text></g>',sx+6,sy+94,nrow(ss),sx+6,sy+112,min(3,nrow(ss))))
      }
      if(nrow(a)>2)p<-c(p,sprintf('<text x="%d" y="%d" font-size="16">%d locais; 2 representados</text>',x+12,sy+140,nrow(a)))
    }
  }
  if(length(periodos)==2)p<-c(p,'<path d="M 300 52 V 438" stroke="#ED9B32" stroke-width="2" stroke-dasharray="6 4"/><text x="264" y="465" font-size="16" fill="#bf252b">Evento</text>')
  p<-c(p,sprintf('<text x="15" y="493" font-size="16">%d locais · %d sítios · %d campanhas no plano</text>',nrow(areas),nrow(sitios),nrow(campanhas)),
    '<text x="15" y="522" font-size="16">Em Desenho, escolha um local e consulte subamostras e visitas.</text>',
    sprintf('<text x="15" y="548" font-size="16">%s</text></svg>',if(tipo=="ci")"Sem dados anteriores: comparação no período observado." else "Os mesmos locais e sítios reaparecem nos dois períodos."))
  paste0(p,collapse="")
}
