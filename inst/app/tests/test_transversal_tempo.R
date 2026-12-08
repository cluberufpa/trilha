# Executar da raiz: Rscript --vanilla inst/app/tests/test_transversal_tempo.R
source("inst/app/modules/registro_variantes.R", encoding = "UTF-8")
svg <- xml2::read_xml(esquema_tempo_referencia_svg())
imagem <- xml2::xml_find_first(svg, './/*[local-name()="image"]')
stopifnot(xml2::xml_attr(imagem, "href") == "transversal-tempo-referencia.webp",
  xml2::xml_attr(imagem, "width") == "1272",
  xml2::xml_attr(imagem, "height") == "784")
stopifnot(file.exists("inst/app/www/transversal-tempo-referencia.webp"))
cat("Tempo: figura original integral, com proporcao preservada.\n")