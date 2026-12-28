# O planejamento para superfície de resposta: o sorteio 3 × 3, a planilha que volta
# pela importação e a análise que ela permite, com uma resposta simulada.
if (.Platform$OS.type == "windows") invisible(Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8"))
if (!file.exists("app.R")) setwd("inst/app")
source("app.R", encoding = "UTF-8")
source("modules/planejamento_superficie.R", encoding = "UTF-8")

# ---- Nenhuma função daqui tem o nome de outra: a tela de análise Superfície de Resposta usa superficie_*
definidas <- function(f) { x <- readLines(f, encoding = "UTF-8", warn = FALSE); sub(" *<- *function.*", "", grep("^[A-Za-z_.]+ *<- *function", x, value = TRUE)) }
arquivos <- list.files("modules", "[.]R$", full.names = TRUE)
outras <- unlist(lapply(setdiff(arquivos, "modules/planejamento_superficie.R"), definidas))
stopifnot(length(definidas("modules/planejamento_superficie.R")) > 20L, !any(definidas("modules/planejamento_superficie.R") %in% outras))

# ---- Os três níveis e as entradas que não servem -----------------------------
stopifnot(identical(planejar_sup_niveis(22, 32), c("22", "27", "32")), identical(planejar_sup_niveis(0.1, 0.2), c("0,1", "0,15", "0,2")),
  identical(planejar_sup_niveis(-2, 3), c("-2", "0,5", "3")), identical(planejar_sup_niveis(0, 200000), c("0", "100000", "200000")),
  identical(planejar_sup_valor(c("22,5", "-2")), c(22.5, -2)),
  identical(planejar_sup_lista(c("22", "24,5", "27"), "°C"), "22; 24,5 e 27 °C"))
entradas <- list(sup_a_nome = "Temperatura", sup_a_unidade = "°C", sup_a_menor = 22, sup_a_maior = 27,
  sup_b_nome = "Proteína na ração", sup_b_unidade = "%", sup_b_menor = 28, sup_b_maior = 40, sup_reps = 3, seed = 42)
problema <- function(...) planejar_sup_problema(planejar_sup_configuracao(utils::modifyList(entradas, list(...))), "Ganho de massa")
stopifnot(is.null(problema()), grepl("maior tem de passar", problema(sup_a_maior = 22)), grepl("maior tem de passar", problema(sup_b_menor = NA)),
  grepl("escreva o nome", problema(sup_a_nome = " ")), grepl("mesmo nome", problema(sup_b_nome = "temperatura")),
  grepl("resposta têm o mesmo nome", problema(sup_a_nome = "Ganho de Massa")),
  grepl("Repetições", experimental_problema_entrada("superficie", list(sup_reps = 1, seed = 1))),
  is.null(experimental_problema_entrada("superficie", list(sup_reps = 2, seed = 1))))

# ---- O sorteio: na tela e no código, a mesma semente dá o mesmo ---------------
planos <- list()
testServer(mod_experimental_design_server, {
  do.call(session$setInputs, c(entradas, list(design_type = "superficie", response_var = "Ganho de massa", observacoes_ue = 1, btn_generate = 1)))
  session$flushReact()
  planos$a <<- plano_apresentado()
  session$setInputs(seed = 7, btn_generate = 2); session$flushReact(); planos$b <<- plano_apresentado()
  session$setInputs(seed = 42, btn_generate = 3); session$flushReact(); planos$c <<- plano_apresentado()
  # Uma entrada inválida não apaga o sorteio que estava na tela.
  session$setInputs(sup_a_maior = 10, btn_generate = 4); session$flushReact()
  stopifnot(identical(plano_apresentado()$df, planos$c$df))
})
codigo <- gerar_delineamento_fatorial("Temperatura", c("22", "24,5", "27"), "Proteína na ração", c("28", "34", "40"), 3,
  nrows = 3, ncols = 9, seed = 42, response_var = "Ganho de massa")
stopifnot(identical(planos$a$df, planos$c$df), !identical(planos$a$df, planos$b$df), identical(planos$a$df, codigo$df))

# ---- A planilha: níveis numéricos e o mesmo número de unidades em cada combinação
coleta <- as.data.frame(planos$a$coleta_planejada, check.names = FALSE)
stopifnot(nrow(coleta) == 27L, is.numeric(coleta$Temperatura), is.numeric(coleta[["Proteína na ração"]]),
  identical(sort(unique(coleta$Temperatura)), c(22, 24.5, 27)), all(table(coleta$Temperatura, coleta[["Proteína na ração"]]) == 3L))

# ---- Resposta SIMULADA, com o ótimo conhecido em 25 °C e 35 % -------------------
simular <- function(quebra = 0) {
  set.seed(2026)
  x <- coleta$Temperatura; z <- coleta[["Proteína na ração"]]
  data.frame(temperatura = x, proteina = z,
    ganho = 60 - 2 * (x - 25)^2 - 0.4 * (z - 35)^2 + 0.1 * (x - 25) * (z - 35) + quebra * (x == 24.5 & z == 34) + rnorm(nrow(coleta), 0, 3))
}
ajustar <- function(d) clara::modelar_superficie(d, resposta = ganho, preditores = c(temperatura, proteina), avaliar_falta_de_ajuste = TRUE)
r <- ajustar(simular())
p <- r$ponto
stopifnot(identical(r$conclusao, "maximo"), p$dentro, p$precisa,
  abs(p$temperatura - 25) < 0.5, abs(p$proteina - 35) < 1, p$inf_1 < 25, p$sup_1 > 25, p$inf_2 < 35, p$sup_2 > 35,
  r$falta_de_ajuste$gl == 3L, r$falta_de_ajuste$gl_repeticoes == 18L, r$falta_de_ajuste$p > 0.05)
# Uma combinação que foge da superfície: a falta de ajuste a acusa.
stopifnot(ajustar(simular(quebra = 20))$falta_de_ajuste$p < 0.01)
cat("OK: sorteio 3 × 3, planilha numérica e o ótimo simulado (25 °C e 35 %) estimado em",
  planejar_sup_numero(round(p$temperatura, 1)), "°C e", planejar_sup_numero(round(p$proteina, 1)), "%.\n")
