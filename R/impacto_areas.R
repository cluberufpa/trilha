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
      for (nm in setdiff(names(plano$sitios), names(novos))) novos[[nm]] <- ""
      plano$sitios <- rbind(plano$sitios, novos[names(plano$sitios)])
      plano$proximo_sitio <- plano$proximo_sitio + faltam
    }
  }
  plano
}

impacto_plano_novo <- function() {
  areas <- data.frame(area_id = sprintf("A%03d", 1:3),
    nome = c("Impactada", "Controle 1", "Controle 2"),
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
  if (!is.null(h$plano_areas_impacto)) return(h$plano_areas_impacto)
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

impacto_adicionar_area <- function(plano) {
  base <- plano$areas[which(plano$areas$condicao == "Impacto")[1], ]
  id <- sprintf("A%03d", plano$proxima_area)
  numero <- plano$proxima_area - 1L
  nomes <- plano$areas$nome
  while (paste("Controle", numero) %in% nomes) numero <- numero + 1L
  plano$areas <- rbind(plano$areas, data.frame(area_id = id, nome = paste("Controle", numero),
    condicao = "Referência", n_sitios = base$n_sitios, n_subamostras = base$n_subamostras))
  plano$proxima_area <- plano$proxima_area + 1L
  impacto_ajustar_sitios(plano)
}

impacto_remover_area <- function(plano, id) {
  i <- match(id, plano$areas$area_id)
  if (is.na(i) || plano$areas$condicao[i] != "Referência") return(plano)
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
    s$n_subamostras <- a$n_subamostras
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

impacto_resumo_areas <- function(areas, calendario) {
  areas$Campanhas <- vapply(areas$area_id, function(id) sum(calendario$area_id == id), integer(1))
  areas$Registros_por_campanha <- areas$n_sitios * areas$n_subamostras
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
