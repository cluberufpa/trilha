# O que os testes da tendência no tempo têm em comum: a conta em R comum, para
# conferir a ClaRa, e uma planilha do Monitoramento preenchida e importada de volta.
# Usado por test_tendencia.R e test_clara_projeto_render.R.

# O t da tendência, com gls(), sem passar pela ClaRa.
tendencia_esperada <- function(dados, p) {
  pontos <- nzchar(p$pontos)
  d <- stats::na.omit(as.data.frame(dados)[c(p$resposta, p$data, if (pontos) p$pontos)])
  names(d) <- c("y", "data", if (pontos) "ponto")
  d$k <- 12 * as.integer(format(as.Date(d$data), "%Y")) + as.integer(format(as.Date(d$data), "%m")) - 1
  d <- aggregate(if (pontos) y ~ k + ponto else y ~ k, d, mean)
  if (identical(p$mudanca, "porcentagem")) d$y <- log(d$y)
  if (pontos) {
    m <- lm(y ~ factor(ponto) + factor(k), d)
    todos <- expand.grid(ponto = unique(d$ponto), k = sort(unique(d$k)))
    todos$y <- predict(m, todos)
    d <- aggregate(y ~ k, todos, mean)
  }
  d$anos <- d$k / 12
  d$mes <- factor(d$k %% 12)
  d$i <- as.integer(d$k - min(d$k)) + 1L
  m <- nlme::gls(y ~ anos + mes, d, correlation = nlme::corAR1(form = ~ i))
  summary(m)$tTable["anos", "t-value"]
}

# Dois portos por cinco anos, na planilha que a tela Monitoramento baixa: preenche como
# um aluno, com dois meses sem coleta, e lê como a importação lê. Os números são
# SIMULADOS, com queda de 2 kg por ano, e só servem ao teste.
tendencia_planilha_monitoramento <- function() {
  cfg <- montar_config(inicio = as.Date("2021-01-01"), fim = as.Date("2025-12-31"), frequencia = "mensal",
    horario = "", hora_real = FALSE, locais_raw = c("Vila dos Pescadores", "Porto do Treme"),
    tem_esforco = TRUE, unidade_esforco = "viagens",
    medidas_raw = data.frame(nome = "captura", unidade = "kg", stringsAsFactors = FALSE), indices_marcados = TRUE)
  tab <- as.data.frame(tabela_plano_monitoramento(cfg))
  k <- match(tab$campanha_id, unique(tab$campanha_id))
  set.seed(23)
  e <- as.numeric(arima.sim(list(ar = .5), max(k), sd = 1.5))
  tab$captura_kg <- round(40 - 2 * k / 12 + 5 * sin(k * pi / 6) + e[k] + ifelse(tab$local == tab$local[1], 0, 8) +
                            rnorm(nrow(tab), 0, 1), 1)
  tab$captura_kg[k == 9 | (k == 30 & tab$local == tab$local[1])] <- NA
  tab$esforco_viagens <- 10L + k %% 3L
  tab$data_real <- as.Date(tab$data_prevista) + 2L
  tab$data_prevista <- as.Date(tab$data_prevista)
  arquivo <- tempfile(fileext = ".xlsx")
  writexl::write_xlsx(list(dados = tab), arquivo)
  info <- list(source = "local", file_name = "monitoramento.xlsx", datapath = arquivo, excel_sheet = "dados", vazios = TRUE)
  info$linha_cabecalho <- importacao_linha_sugerida(info)
  as.data.frame(importacao_ler(info)$df)
}
