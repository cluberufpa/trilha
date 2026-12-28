# A planilha suja da sessão 22, já sem a linha de total (o que se apaga no Excel),
# e a trilha que a arruma, com todos os tratamentos da Base Compartilhada. Usada
# por test_preparo_planilha_suja.R e por casos_varias_analises.R.
suja_arquivo <- function(nome) file.path("tests", "dados", nome)
suja_info <- function(nome = "Coleta-desarrumada.xlsx") {
  info <- list(source = "local", file_name = nome, datapath = suja_arquivo(nome), vazios = TRUE)
  if (importacao_e_csv(info)) info[c("csv_sep", "csv_dec")] <- importacao_csv_sugerido(info$datapath) else info$excel_sheet <- "coletas"
  info$linha_cabecalho <- importacao_linha_sugerida(info)
  info
}
suja_ler <- function(nome = "Coleta-desarrumada.xlsx") {
  df <- importacao_ler(suja_info(nome))$df
  df[!df[[1]] %in% "Total", , drop = FALSE]
}
suja_etapa <- function(tipo, ...) list(tipo = tipo, ativa = TRUE, params = list(...))
suja_trilha <- function() list(
  suja_etapa("organizar", renomear = c("Nº do peixe" = "peixe", "Data da coleta" = "data", "Porto" = "porto", "Espécie" = "especie",
      "Sexo" = "sexo", "Comprimento total (cm)" = "comprimento_cm", "Peso (g)...7" = "peso_g", "Peso (g)...8" = "eviscerado_g",
      "Idade - leitor 1" = "leitor_1", "Idade - leitor 2" = "leitor_2", "Idade - leitor 3" = "leitor_3"),
    recodes = list(data = c("31/02/2026" = "28/02/2026"), porto = c("BRAGANÇA" = "Bragança", "vigia" = "Vigia")),
    tipos = list(peixe = "inteiro", data = "data", comprimento_cm = "numero", peso_g = "numero"), selecionar = NULL),
  suja_etapa("remover_duplicatas", colunas = "peixe"),
  suja_etapa("padronizar_texto", coluna = "especie", metodo = "squish"),
  suja_etapa("padronizar_texto", coluna = "especie", metodo = "minusculas"),
  suja_etapa("padronizar_texto", coluna = "especie", metodo = "hifen"),
  suja_etapa("padronizar_texto", coluna = "especie", metodo = "titulo"),
  suja_etapa("marcar_ausente", coluna = "peso_g", valor = "0", numerica = TRUE),
  suja_etapa("tratar_na", coluna = "peso_g", metodo = "remover", valor = NULL),
  suja_etapa("tratar_na", coluna = "comprimento_cm", metodo = "mediana", valor = NULL),
  suja_etapa("calcular", nome = "condicao", expr = "100 * peso_g / comprimento_cm^3"),
  suja_etapa("reescalar", coluna = "peso_g", simbolo = "k", nome = "peso_kg"),
  suja_etapa("padronizar", coluna = "comprimento_cm", metodo = "zscore", nome = "comprimento_z"),
  suja_etapa("binning", coluna = "comprimento_cm", n = 3, metodo = "quantil", nome = "classe"),
  suja_etapa("dicotomizar", coluna = "sexo", origem = "categorica", niveis_1 = "Fêmea", nome = "femea"))
