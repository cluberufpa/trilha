# Execute de inst/app. exportacao_sanitizar_molde(): na tela, a receita chama
# funções do pacote trilha; no projeto, moda() e converter_datas() vão definidas
# no próprio roteiro. As demais chamadas com pacote ficam como estão.
for (arquivo in c("registro_tratamentos.R", "registro_bases.R", "registro_execucoes.R",
                  "registro_comunicacao.R", "exportacao_comunicacao.R")) {
  source(file.path("modules", arquivo), encoding = "UTF-8")
}
saida <- exportacao_sanitizar_molde(c(
  "dados <- dados |> dplyr::mutate(data = trilha::converter_datas(data))",
  "dados <- dados |> dplyr::mutate(peso_log = trilha::trilha_moda(peso))",
  "dados <- dados |> dplyr::mutate(grupo = trat_moda(grupo))",
  "dados <- dados |> dplyr::mutate(quando = converter_data(quando))",
  "dados <- clara::carregar_dados(\"pinguins\")"))
stopifnot(identical(saida, c(
  "dados <- dados |> dplyr::mutate(data = converter_datas(data))",
  "dados <- dados |> dplyr::mutate(peso_log = moda(peso))",
  "dados <- dados |> dplyr::mutate(grupo = moda(grupo))",
  "dados <- dados |> dplyr::mutate(quando = converter_datas(quando))",
  "dados <- clara::carregar_dados(\"pinguins\")")))

cat("OK: exportacao_sanitizar_molde reescreve moda e converter_datas e preserva as demais chamadas.\n")
