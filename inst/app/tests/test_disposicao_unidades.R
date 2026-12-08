# Usa UTF-8 também nas instalações Windows sem locale herdado.
if (.Platform$OS.type == "windows") Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")
# Execute na raiz: Rscript --vanilla inst/app/tests/test_disposicao_unidades.R
source("inst/app/modules/mod_disposicao_unidades.R", encoding = "UTF-8")
source("inst/app/templates/funcoes_experimental_design.R", encoding = "UTF-8")
library(shiny)
dir.create("outputs/disposicoes-base", recursive = TRUE, showWarnings = FALSE)
# Usa o sorteio real atual do DBC como referência do contrato.
original <- gerar_delineamento_dbc("Tratamento", c("A", "B", "C"), 4, 4, 3, 42, "Peso")
u <- data.frame(grupo = original$df$Bloco, ordem_no_grupo = rep(1:3, 4), tratamento = original$df$Tratamento, cor = original$df$Tratamento)
meta <- list(nome = "DBC", tem_grupos = TRUE, rotulo_grupo = "Bloco", cores = original$level_colors, semente = 42, texto = "Tratamentos sorteados dentro dos blocos.")
stopifnot(identical(as.character(u$tratamento), c("A", "C", "B", "A", "B", "C", "B", "C", "A", "C", "B", "A")))
set.seed(876)
rng <- .Random.seed
for (tipo in disposicoes_catalogo()$id) {
  z <- dispor_unidades(u, tipo, meta)
  stopifnot(identical(z$dados[names(u)], u), identical(.Random.seed, rng), identical(sort(z$dados$ue), seq_len(12)))
  f <- ficha_disposicao(z, c("Peso", "Comprimento"))
  stopifnot(identical(f$coleta$Tratamento, z$dados$tratamento[order(z$dados$ue)]), all(is.na(f$coleta$Peso)), all(is.na(f$coleta$Comprimento)))
  arquivo <- paste0("outputs/disposicoes-base/", tipo, ".png")
  ggplot2::ggsave(arquivo, plotar_disposicao(z), width = 12, height = 8, dpi = 110, bg = "white")
  writexl::write_xlsx(f, paste0("outputs/disposicoes-base/", tipo, ".xlsx"))
  lida <- readxl::read_excel(paste0("outputs/disposicoes-base/", tipo, ".xlsx"), sheet = "coleta")
  stopifnot(identical(lida$Tratamento, f$coleta$Tratamento), identical(as.integer(lida$UE), f$coleta$UE))
}
# A serpentina renumera a coleta, preservando as coordenadas dos tratamentos.
grade <- dispor_unidades(u, "grade", meta)
superior <- dispor_unidades(u, "serpentina", meta)
inferior <- dispor_unidades(u, "serpentina", meta, list(canto = "inferior"))
stopifnot(identical(grade$dados[c("x", "y")], superior$dados[c("x", "y")]), identical(superior$dados$ue, c(1L,2L,3L,6L,5L,4L,7L,8L,9L,12L,11L,10L)), inferior$dados$ue[10] == 1L)
# A estante inverte alturas sem inverter tratamentos ou números.
topo <- dispor_unidades(u, "estante", meta)
base <- dispor_unidades(u, "estante", meta, list(prateleira_1 = "base"))
stopifnot(identical(topo$dados$x, base$dados$x), identical(topo$dados$y, -base$dados$y), identical(topo$dados$ue, base$dados$ue))
# Verifica todas as combinações exigidas de 2 a 10 grupos e 2 a 8 UEs.
for (ng in 2:10) for (nu in 2:8) {
  entrada <- data.frame(grupo = rep(seq_len(ng), each = nu), ordem_no_grupo = rep(seq_len(nu), ng), tratamento = rep(paste0("A", seq_len(nu), "b2"), ng), cor = rep(seq_len(nu), ng))
  for (tipo in disposicoes_catalogo()$id) {
    z <- dispor_unidades(entrada, tipo, meta)
    distancia <- as.matrix(stats::dist(z$dados[c("x", "y")]))
    stopifnot(all(distancia[upper.tri(distancia)] > 1.3), identical(z$dados[names(entrada)], entrada))
  }
}
# Estruturas físicas sem grupos repartem o restante nos primeiros conjuntos.
sem <- u[, setdiff(names(u), "grupo")]
sem$ordem_no_grupo <- seq_len(nrow(sem))
sem <- sem[1:11, ]
sem_meta <- list(nome = "DIC", tem_grupos = FALSE)
for (tipo in c("estante", "agrupamentos", "radial")) {
  z <- dispor_unidades(sem, tipo, sem_meta, list(n_estruturas = 3))
  stopifnot(nzchar(z$aviso), !is.element("Grupo", names(ficha_disposicao(z)$coleta)), identical(z$dados[names(sem)], sem))
}
# Agrupamentos são reprodutíveis mesmo quando muda o estado aleatório global.
a <- dispor_unidades(u, "agrupamentos", meta, list(semente = 42))
set.seed(19)
b <- dispor_unidades(u, "agrupamentos", meta, list(semente = 42))
c <- dispor_unidades(u, "agrupamentos", meta, list(semente = 43))
stopifnot(identical(a$dados, b$dados), !identical(a$dados$x, c$dados$x))
# A semente dos metadados é usada quando o parâmetro físico não a sobrescreve.
herdada <- meta; herdada$semente <- 2027
stopifnot(identical(dispor_unidades(u, "agrupamentos", herdada)$dados, dispor_unidades(u, "agrupamentos", meta, list(semente = 2027))$dados))
# A ordem de entrada e as colunas extras sobrevivem a todas as disposições.
embaralhada <- u[c(12:1), ]; embaralhada$identificador <- letters[1:12]
for (tipo in disposicoes_catalogo()$id) stopifnot(identical(dispor_unidades(embaralhada, tipo, meta)$dados[names(embaralhada)], embaralhada))
# A fila quebra entre grupos inteiros e conserva o sentido da coleta.
grande <- data.frame(grupo = rep(1:10, each = 8), ordem_no_grupo = rep(1:8, 10), tratamento = "A1b2", cor = "A")
linear <- dispor_unidades(grande, "linear", meta)
stopifnot(length(unique(linear$dados$y)) == 4, all(vapply(split(linear$dados$y, grande$grupo), function(y) length(unique(y)) == 1, logical(1))))
# Parcelas e coluna do DQL chegam à ficha sem perder seus identificadores.
parcelas <- u; parcelas$parcela <- paste0("B", u$grupo, "P", ceiling(u$ordem_no_grupo / 2)); parcelas$coluna <- u$ordem_no_grupo
for (tipo in disposicoes_catalogo()$id) {
  z <- dispor_unidades(parcelas, tipo, meta)
  stopifnot(any(z$auxiliares$contornos$tipo == "parcela"), identical(ficha_disposicao(z)$coleta$Parcela, parcelas$parcela[order(z$dados$ue)]), is.element("Coluna", names(ficha_disposicao(z)$coleta)))
  ggplot2::ggsave(paste0("outputs/disposicoes-base/parcelas-", tipo, ".png"), plotar_disposicao(z), width = 12, height = 8, dpi = 110, bg = "white")
}
# Parâmetros inválidos falham sem esconder unidades ou sobrescrever identificadores.
erro <- function(expr) inherits(tryCatch(force(expr), error = identity), "error")
stopifnot(erro(dispor_unidades(sem, "grade", sem_meta, list(linhas = 1, colunas = 1))), erro(dispor_unidades(u, "desconhecida", meta)), erro(dispor_unidades(u, "estante", meta, list(semente = NA_real_))), erro(ficha_disposicao(grade, "UE")))
# Testa seleção, alerta, bloqueio e retorno à Grade sem modificar a tabela reativa.
entrada_rv <- reactiveVal(u)
meta_rv <- reactiveVal(meta)
testServer(mod_disposicao_unidades_server, args = list(unidades = entrada_rv, metadados = meta_rv), {
  session$setInputs(linhas = 4, colunas = 3, canto = "superior", prateleira_1 = "topo", gradiente = "Correnteza", sentido = "direita", nomes_grupos = "", fonte = "Fonte")
  session$flushReact()
  stopifnot(selecionada() == "grade", nrow(geometria()$dados) == 12)
  session$setInputs(escolher_serpentina = 1)
  stopifnot(selecionada() == "serpentina", identical(entrada_rv(), u))
  meta_nova <- meta
  meta_nova$estados <- list(radial = list(estado = "indisponivel", mensagem = "Exemplo de bloqueio recebido."), linear = list(estado = "alerta", mensagem = "Exemplo de alerta recebido."))
  meta_rv(meta_nova); session$flushReact()
  session$setInputs(escolher_radial = 1)
  stopifnot(selecionada() == "serpentina", grepl("Exemplo de bloqueio", output$explicacao$html))
  session$setInputs(escolher_linear = 1)
  stopifnot(selecionada() == "linear", grepl("Exemplo de alerta", output$explicacao$html))
  meta_nova$estados$linear <- list(estado = "indisponivel", mensagem = "Mudança de delineamento.")
  meta_rv(meta_nova); session$flushReact()
  stopifnot(selecionada() == "grade", identical(entrada_rv(), u))
})
# Salva um caso máximo para inspeção visual de densidade.
for (tipo in disposicoes_catalogo()$id) {
  z <- dispor_unidades(grande, tipo, meta)
  ggplot2::ggsave(paste0("outputs/disposicoes-base/maximo-", tipo, ".png"), plotar_disposicao(z), width = 12, height = 10, dpi = 110, bg = "white")
}
cat("OK: seis geometrias, 378 cenários agrupados, RNG, serpentina, ficha/Excel, parcelas e estados Shiny.\n")
