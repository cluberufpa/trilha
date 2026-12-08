# Executar da raiz: Rscript inst/app/tests/test_transversal_generico_dinamico.R
source("R/impacto_areas.R", encoding = "UTF-8")
source("R/escalas_amostrais.R", encoding = "UTF-8")
source("inst/app/modules/mod_planejamento_observacional.R", encoding = "UTF-8")
r <- data.frame(Grupo = c("Água & solo", "Grupo <B>", "Grupo C"),
  UAs = c(2L, 8L, 17L), check.names = FALSE)
r[["Itens por UA"]] <- c(1L, 2L, 4L)
r[["Itens previstos"]] <- r$UAs * r[["Itens por UA"]]
attr(r, "composicao_ua") <- "subamostras"
svg <- xml2::read_xml(desenhar_transversal_generico_svg(r, "categoria", "porção física"))
xml2::xml_ns_strip(svg)
grupos <- xml2::xml_find_all(svg, ".//g[@class='transversal-dinamico-grupo']")
stopifnot(length(grupos) == 3L,
  identical(xml2::xml_attr(grupos, "data-grupo"), r$Grupo),
  identical(as.integer(xml2::xml_attr(grupos, "data-uas")), r$UAs),
  identical(as.integer(xml2::xml_attr(grupos, "data-itens-por-ua")), r[["Itens por UA"]]),
  length(xml2::xml_find_all(svg, ".//circle[@class='transversal-dinamico-ua']")) == 22L,
  length(xml2::xml_find_all(svg, ".//circle[@data-papel='planejada']")) == 7L,
  grepl("12 de 17 UAs desenhadas", xml2::xml_text(svg), fixed = TRUE))
muitos <- r[rep(1:3, 3), ]
muitos$Grupo <- paste("Grupo", seq_len(nrow(muitos)))
s <- xml2::read_xml(desenhar_transversal_generico_svg(muitos))
xml2::xml_ns_strip(s)
stopifnot(length(xml2::xml_find_all(s, ".//g[@class='transversal-dinamico-grupo']")) == 9L,
  identical(r$UAs, c(2L, 8L, 17L)))
cat("OK: grupos e contagens preservados; limite explícito; subamostras opcionais; plano preservado.\n")
