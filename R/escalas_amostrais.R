# Escalas de amostragem do painel "Estudos de impacto (BA, CI, BACI)".
#
# A unidade amostral do impacto é o sítio; as subamostras ficam dentro dele e
# não são réplicas do impacto. Este arquivo guarda, num só lugar, as distâncias
# sugeridas por grupo de organismo e as funções que a interface, a ficha, a
# metodologia e a exportação usam. Os valores são indicativos.

# Uma linha por grupo de organismo ou variável.
escalas_amostrais <- tibble::tribble(
  ~grupo, ~subamostra, ~entre_subamostras, ~entre_sitios, ~separacao_controle,
  "Água e sedimento (físico-química)", "garrafa, draga", "10 a 25 m", "300 m a 1 km", "1 a 2 km",
  "Macrobentos", "core, draga", "10 a 25 m", "300 a 500 m", "1 a 2 km",
  "Caranguejos de manguezal", "parcela", "10 a 20 m", "200 a 500 m", "1 a 2 km",
  "Epifauna séssil (ostras, cracas)", "quadrado", "2 a 10 m", "100 a 300 m", "0,5 a 1 km",
  "Plâncton", "arrasto de rede", "100 a 300 m", "1 a 3 km", "5 a 10 km",
  "Peixes e camarões", "lance de rede/arrasto", "≥ 200 m, sem sobrepor", "2 a 5 km", "5 a 10 km ou outro estuário",
  "Muito móveis (aves, mamíferos)", "transecto/ponto", "centenas de m", "vários km", "áreas distintas",
  "Outro", "(livre)", "(livre)", "(livre)", "(livre)")

nota_escalas_amostrais <- "Exemplos contextuais, sem mínimos universais ou proporção obrigatória entre escalas. Justifique com mobilidade, agregação, hidrodinâmica, zona de influência, literatura ou piloto; distância isolada não demonstra independência."

# Linha da tabela para o grupo escolhido; "Outro" vem vazio para o usuário preencher.
escala_do_grupo <- function(grupo) {
  linha <- escalas_amostrais[escalas_amostrais$grupo == grupo, ]
  if (nrow(linha) == 0L) linha <- escalas_amostrais[escalas_amostrais$grupo == "Outro", ]
  dplyr::mutate(linha, dplyr::across(dplyr::everything(), ~ dplyr::if_else(.x == "(livre)", "", .x)))
}

# Plâncton, peixes, camarões e animais muito móveis seguem regras próprias de controle e esforço.
escala_grupo_movel <- function(grupo) {
  dplyr::case_when(
    grupo == "Plâncton" ~ TRUE,
    grupo == "Peixes e camarões" ~ TRUE,
    grupo == "Muito móveis (aves, mamíferos)" ~ TRUE,
    .default = FALSE)
}

# BA não tem área controle; CI e BACI usam o número de áreas escolhido na tela.
escala_n_controles <- function(tipo, n_escolhido) {
  n_escolhido <- if (is.null(n_escolhido) || length(n_escolhido) != 1L || is.na(n_escolhido)) 2L else min(4L, max(1L, as.integer(n_escolhido)))
  dplyr::case_when(
    tipo == "ba" ~ 0L,
    tipo == "ci" ~ n_escolhido,
    tipo == "baci" ~ n_escolhido,
    .default = n_escolhido)
}

# Aviso leve quando o BACI tem uma só área controle.
escala_aviso_controle <- function(tipo, n_controles) {
  if (identical(tipo, "baci") && identical(as.integer(n_controles), 1L))
    "No BACI, uma só área controle não separa a mudança do impacto das flutuações próprias daquele local. Prefira duas ou mais áreas controle (desenho Beyond BACI)."
  else NULL
}

# Linhas de orientação para a Ficha do delineamento e para a aba orientacoes do Excel.
escalas_linhas_ficha <- function(grupo, tamanho_sitio, entre_sub, entre_sitios, controle) {
  vazio <- function(x) if (is.null(x) || length(x) == 0L || is.na(x) || !nzchar(trimws(x))) "A definir" else trimws(x)
  data.frame(
    secao = "Escalas de amostragem",
    campo = c("Grupo de organismo ou variável", "Tamanho do sítio", "Distância entre subamostras",
      "Distância entre sítios", "Distância até a área controle"),
    orientacao = c(vazio(grupo), vazio(tamanho_sitio), vazio(entre_sub), vazio(entre_sitios), vazio(controle)))
}

# Parágrafo que entra no texto de metodologia e no Word.
escalas_texto_metodo <- function(grupo, tamanho_sitio, entre_sub, entre_sitios, controle, tipo) {
  vazio <- function(x) if (is.null(x) || length(x) == 0L || is.na(x) || !nzchar(trimws(x))) "a definir" else trimws(x)
  paste0("Escalas de amostragem (", vazio(grupo), "): tamanho do sítio ", vazio(tamanho_sitio),
    "; distância entre subamostras ", vazio(entre_sub), "; distância entre sítios ", vazio(entre_sitios),
    if (identical(tipo, "ba")) "." else paste0("; distância até a área controle ", vazio(controle), "."),
    " Valores indicativos, a confirmar com estudo piloto e literatura do grupo.")
}

# Tabela de referência, com a linha escolhida em destaque.
escalas_tabela_html <- function(grupo_escolhido) {
  cabecalho <- c("Grupo", "Subamostra", "Entre subamostras", "Entre sítios", "Separação do controle")
  linhas <- lapply(seq_len(nrow(escalas_amostrais)), function(i) {
    escolhida <- identical(escalas_amostrais$grupo[i], grupo_escolhido)
    shiny::tags$tr(class = if (escolhida) "table-info fw-bold" else NULL,
      lapply(escalas_amostrais[i, ], function(valor) shiny::tags$td(valor)))
  })
  shiny::tags$div(class = "table-responsive",
    shiny::tags$table(class = "table table-sm table-bordered small mb-1",
      shiny::tags$thead(shiny::tags$tr(lapply(cabecalho, shiny::tags$th))),
      shiny::tags$tbody(linhas)))
}

# Esquema adaptativo: área impactada com os sítios informados, zona de transição
# sem coleta e 0, 1 ou 2 áreas controle. As distâncias vêm dos campos da tela.
desenhar_escalas_impacto <- function(tipo, n_controles, n_impacto, n_referencia, tamanho_sitio, entre_sub, entre_sitios, controle) {
  esc <- function(x) {
    x <- if (is.null(x) || length(x) == 0L || is.na(x) || !nzchar(trimws(x))) "?" else trimws(x)
    gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
  }
  navy <- "#0F3B5F"; teal <- "#2E7D8F"; coral <- "#E76F51"
  txt <- function(x, y, rotulo, tam = 12, negrito = FALSE, cor = navy) {
    sprintf('<text x="%g" y="%g" font-size="%g" fill="%s" text-anchor="middle" font-weight="%s">%s</text>',
      x, y, tam, cor, if (negrito) "700" else "400", rotulo)
  }
  seta <- function(x1, x2, y, cor = navy) {
    sprintf('<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="%s" stroke-width="1.4" marker-start="url(#pt)" marker-end="url(#pt)"/>', x1, y, x2, y, cor)
  }
  # Um sítio: quadrado com três subamostras em fila.
  sitio <- function(cx, cy, cor, f = 1) {
    paste0(
      sprintf('<rect x="%g" y="%g" width="%g" height="%g" rx="6" fill="white" stroke="%s" stroke-width="1.6"/>', cx - 28 * f, cy - 20 * f, 56 * f, 40 * f, cor),
      paste(sprintf('<circle cx="%g" cy="%g" r="%g" fill="%s"/>', cx + c(-15, 0, 15) * f, cy, 4 * f, cor), collapse = ""))
  }
  # Posições dos sítios numa faixa: no máximo cinco desenhados.
  posicoes <- function(n, de, ate) {
    n <- max(1L, min(as.integer(n), 5L))
    if (n == 1L) mean(c(de, ate)) else seq(de, ate, length.out = n)
  }
  centros <- posicoes(n_impacto, 50, 330)
  partes <- c(
    '<rect x="10" y="40" width="360" height="190" rx="10" fill="#FCE5DE" stroke="#E76F51" stroke-width="1.6"/>',
    txt(190, 30, sprintf("ÁREA IMPACTADA (%d %s)", n_impacto, if (n_impacto == 1L) "sítio" else "sítios"), 13, TRUE, coral))
  for (cx in centros) partes <- c(partes, sitio(cx, 135, coral))
  partes <- c(partes,
    seta(centros[1] - 15, centros[1] + 15, 175, coral),
    txt(centros[1] + 40, 197, paste0("entre subamostras: ", esc(entre_sub)), 10.5, FALSE, coral),
    txt(190, 222, paste0("tamanho do sítio: ", esc(tamanho_sitio)), 10.5, FALSE, navy))
  if (length(centros) > 1L) partes <- c(partes,
    seta(centros[1] + 28, centros[2] - 28, 100, navy),
    txt(mean(centros[1:2]), 90, paste0("entre sítios: ", esc(entre_sitios)), 10.5, TRUE))
  if (n_controles > 0L) {
    # Zona de transição tracejada, sem coleta.
    partes <- c(partes,
      '<rect x="385" y="40" width="75" height="190" fill="none" stroke="#0F3B5F" stroke-width="1.2" stroke-dasharray="6 4"/>',
      txt(422.5, 125, "zona de", 11), txt(422.5, 140, "transição", 11), txt(422.5, 156, "sem coleta", 11, TRUE),
      seta(370, 475, 242, navy),
      txt(422.5, 258, paste0("até o controle: ", esc(controle)), 10.5, TRUE))
    # Os sítios de referência se dividem entre as áreas controle.
    por_area <- ceiling(n_referencia / n_controles)
    altura <- (190 - 7 * (n_controles - 1L)) / n_controles
    f <- if (n_controles > 2L) 0.5 else 1
    for (k in seq_len(n_controles)) {
      topo <- 40 + (k - 1) * (altura + 7)
      n_area <- if (k < n_controles) por_area else max(1L, n_referencia - por_area * (n_controles - 1L))
      partes <- c(partes,
        sprintf('<rect x="475" y="%g" width="275" height="%g" rx="10" fill="#DDEFF0" stroke="#2E7D8F" stroke-width="1.6"/>', topo, altura),
        txt(612, topo + if (n_controles > 2L) 13 else 18, sprintf("%s (%d %s)", if (n_controles == 1L) "ÁREA CONTROLE" else sprintf("ÁREA CONTROLE %d", k), n_area, if (n_area == 1L) "sítio" else "sítios"), if (n_controles > 2L) 11 else 12, TRUE, teal))
      for (cx in posicoes(n_area, 525, 700)) partes <- c(partes, sitio(cx, if (n_controles == 1L) 135 else if (n_controles == 2L) topo + 62 else topo + altura - 14, teal, f))
    }
  }
  paste0(
    '<svg viewBox="0 0 760 270" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Esquema de distâncias entre subamostras, sítios e área controle" style="width:100%;max-width:760px;height:auto;font-family:Calibri,Arial,sans-serif;background:#FAFCFC;border:1px solid #CBDDE4;border-radius:10px;">',
    '<defs><marker id="pt" markerWidth="7" markerHeight="7" refX="3.5" refY="3.5" orient="auto-start-reverse"><path d="M0,0 L7,3.5 L0,7 z" fill="#0F3B5F"/></marker></defs>',
    paste(partes, collapse = ""), '</svg>')
}
