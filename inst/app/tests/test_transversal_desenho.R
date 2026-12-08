# Executar da raiz. Mede os textos renderizados, não apenas as coordenadas previstas.
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")
destino <- Sys.getenv("TRANSVERSAL_DESENHO_DESTINO", "outputs/transversal-desenho-revisao")
dir.create(destino, recursive = TRUE, showWarnings = FALSE)
tab <- function(grupos, uas, pools) data.frame(Grupo = grupos, UAs = uas,
  `Itens por UA` = pools, `Itens previstos` = uas * pools, check.names = FALSE)
casos <- list(
  individual = list(resumo = tab(paste("Grupo", LETTERS[1:3]), rep(5, 3), rep(1, 3)),
    respostas = c("colesterol", "lipideos_totais"), item = "peixe individual"),
  nomes_longos_pool = list(resumo = tab(c("Pescada-amarela de desembarques da costa oriental",
    "Pescada-corvina de desembarques da costa ocidental", "Tambaqui de áreas de várzea conservada",
    "Gurijuba de estuários com influência marinha"), c(1, 7, 28, 200), c(1, 2, 7, 12)),
    fator = "espécie e local de origem dos desembarques observados",
    respostas = c("concentracao_de_acidos_graxos_poli_insaturados", "colesterol_total_na_bexiga_natatoria",
      "proporcao_de_lipidios_estruturais", paste0("resposta_", 4:10)),
    item = "porção de tecido da bexiga natatória de um peixe"),
  sitios = list(resumo = tab(c("Manguezal conservado da margem oriental", "Manguezal degradado da margem ocidental"), c(3, 7), c(1, 3)),
    variante = "sitios_categorias", item = "amostra de água do sítio", respostas = "turbidez",
    sitios = list(c("CONSERVADO_MARGEM_ORIENTAL_001", "C002", "C003"), paste0("D", 1:7))),
  muitos_grupos = list(resumo = tab(paste("Habitat", 1:18), (1:18) * 7, rep(c(1, 3, 9), 6)),
    respostas = c("biomassa", "diversidade"), item = "amostra do habitat"),
  dois_fatores = list(resumo = tab(paste(rep(c("Banco natural", "Ostreicultura"), each = 3),
    rep(c("Oligohalina", "Mesohalina", "Polihalina"), 2), sep = " × "), rep(20, 6), rep(1, 6)),
    fator = "origem × salinidade", variante = "dois_fatores", item = "ostra individual"),
  tempo = list(resumo = tab(c("Tambaqui × Seca", "Tambaqui × Chuva", "Gurijuba × Seca", "Gurijuba × Chuva"), rep(4, 4), rep(1, 4)),
    fator = "espécie × tempo", variante = "tempo_fator", respostas = "massa", item = "peixe individual"))
intersecta <- function(a, b, folga = 0) a[1] < b[3] + folga && a[3] > b[1] - folga &&
  a[2] < b[4] + folga && a[4] > b[2] - folga
resultados <- list()
for (nome in names(casos)) {
  p <- do.call(desenhar_plano_transversal, casos[[nome]])
  layout <- attr(p, "transversal_layout")
  arquivo <- file.path(destino, paste0(nome, ".png"))
  grDevices::png(arquivo, width = layout$largura, height = layout$altura, res = 96)
  print(p)
  limites <- lapply(layout$areas, function(z) {
    grob <- grid::textGrob(z$rotulo, gp = grid::gpar(fontsize = z$fonte * 72.27 / 96,
      fontface = if (z$negrito) "bold" else "plain", lineheight = 1.15))
    w <- grid::convertWidth(grid::grobWidth(grob), "inches", valueOnly = TRUE) * 96
    h <- grid::convertHeight(grid::grobHeight(grob), "inches", valueOnly = TRUE) * 96
    if (w > z$largura + 1 || h > z$altura + 1) stop(nome, ": texto fora da área ", z$id, " (", w, " × ", h, ")")
    stopifnot(
      z$x >= 0, z$x + w <= layout$largura, z$topo >= 0, z$topo + z$altura <= layout$altura)
    c(z$x, z$topo + (z$altura - h) / 2, z$x + w, z$topo + (z$altura + h) / 2)
  })
  for (i in seq_along(limites)) for (j in seq_len(i - 1L))
    if (intersecta(limites[[i]], limites[[j]], 1)) stop(nome, ": sobreposição entre ", layout$areas[[i]]$id, " e ", layout$areas[[j]]$id)
  for (z in layout$linhas) {
    simbolos <- c(list(c(178, layout$origem_y - 10, 198, layout$origem_y + 10),
      c(816, z$grafico_y - 8, 1118, z$grafico_y + 8)),
      lapply(z$uas_y, function(y) c(592, y - 5, 618, y + 5)))
    for (a in seq_along(limites)) for (b in simbolos)
      if (intersecta(limites[[a]], b, 2)) stop(nome, ": texto sobre símbolo: ", layout$areas[[a]]$id)
  }
  grDevices::dev.off()
  stopifnot(layout$total_uas == sum(casos[[nome]]$resumo$UAs),
    layout$total_itens == sum(casos[[nome]]$resumo[["Itens previstos"]]),
    layout$grupos_exibidos == min(6L, nrow(casos[[nome]]$resumo)),
    layout$resumo_fim - layout$resumo_topo >= 75)
  if (nome == "dois_fatores") {
    stopifnot(length(layout$fator1_blocos) == 2L,
      identical(vapply(layout$fator1_blocos, function(g) length(g$ids), integer(1)), c(3L, 3L)),
      identical(layout$combinacoes$primeiro, rep(c("Banco natural", "Ostreicultura"), each = 3)),
      identical(layout$combinacoes$segundo, rep(c("Oligohalina", "Mesohalina", "Polihalina"), 2)))
  }
  resultados[[nome]] <- list(largura = layout$largura, altura = layout$altura,
    grupos_exibidos = layout$grupos_exibidos, grupos = layout$n_grupos,
    uas = layout$total_uas, itens = layout$total_itens)
  cat("OK: ", nome, ", textos medidos sem sobreposição, totais preservados.\n", sep = "")
}
jsonlite::write_json(resultados, file.path(destino, "medidas-gerador.json"), pretty = TRUE, auto_unbox = TRUE)
cat("OK: seis configurações do desenho conferidas.\n")
