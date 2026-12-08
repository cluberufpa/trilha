# Verifica as duas novas metodologias pela mesma rota Word da aplicação.
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
setwd("inst/app")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/metodologia_dic.R", encoding = "UTF-8")
especificacao <- data.frame(nome_extenso = "Peso", nome_reduzido = "peso", tipo = "Quantitativa contínua", papel = "Resposta", unidade = "g", descricao = "Massa ao final do período", faixa_ou_niveis = "")
planos <- list(fatorial_dbc = gerar_delineamento_fatorial_dbc("Ração", c("A1", "A2"), "Densidade", c("B1", "B2", "B3"), 4, 42, "Peso"), reversivel = gerar_delineamento_dql("Ração", c("A", "B", "C"), 42, "Peso"))
planos$reversivel$design_type <- "DQL"
planos$reversivel$aplicacao <- "reversivel"
planos$reversivel$nome_unidade <- "Animal"
planos$reversivel$duracao_periodo <- "21 dias"
planos$reversivel$adaptacao <- "7 dias"
for (nome in names(planos)) {
  # Tela e Word recebem o mesmo conteúdo canônico.
  conteudo <- metodologia_dic_conteudo(especificacao, planos[[nome]])
  # Salva uma cópia para a conferência manual.
  arquivo <- paste0("../../outputs/disposicoes-integradas/", nome, "-metodologia.docx")
  metodologia_dic_exportar_docx(conteudo, arquivo)
  # Compara os parágrafos efetivamente gravados com os da tela.
  texto <- officer::docx_summary(officer::read_docx(arquivo))$text
  stopifnot(all(is.element(c(conteudo$relato, conteudo$coleta, conteudo$equacao, conteudo$analise, conteudo$pressupostos), texto)))
  # Confere a distinção entre blocos e avaliações da mesma unidade.
  if (nome == "reversivel") stopifnot(any(grepl("não são novas unidades independentes", texto)), any(grepl("21 dias", texto)), any(grepl("7 dias", texto)))
  # O novo fatorial deve manter o ajuste pelos blocos no relato e no modelo.
  if (nome == "fatorial_dbc") stopifnot(any(grepl("4 blocos", texto)), any(grepl("interação", texto)))
}
# Mostra a legenda de duas pistas após a verificação das metodologias.
p <- planos$fatorial_dbc
z <- dispor_unidades(experimental_unidades_disposicao(p), "grade", experimental_metadados_disposicao(p))
ggplot2::ggsave("../../outputs/disposicoes-integradas/fatorial-dbc-legendas.png", plotar_disposicao(z), width = 11, height = 6.5, dpi = 96, bg = "white")
cat("OK: novas metodologias Word preservam relato, coleta, modelo e os níveis de replicação.\n")
