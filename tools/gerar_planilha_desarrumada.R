# Gera a planilha desarrumada da sessão 22 (importar e preparar), em Excel e em CSV.
#   Rscript tools/gerar_planilha_desarrumada.R
# Dados fictícios: 48 peixes medidos em três portos, com a idade lida por três
# leitores. A sujeira é de propósito, e cada tipo dela está na aba "anotacoes".
library(openxlsx)
destino <- "../ATIVIDADES/material_de_aula/planilha-desarrumada-exercicio"  # o material de aula, na pasta-mãe

# ---- Os números limpos -------------------------------------------------------
set.seed(2026)
n <- 48L
especie <- rep(c("Pescada-amarela", "Pescada-gó", "Corvina"), each = 16)
media <- c("Pescada-amarela" = 52, "Pescada-gó" = 31, "Corvina" = 38)[especie]
comprimento <- round(rnorm(n, media, 3.5), 1)
peso <- round(0.0085 * comprimento^3.02 * exp(rnorm(n, 0, 0.06)), 1)
eviscerado <- round(peso * runif(n, 0.86, 0.92), 1)
porto <- rep(c("Bragança", "Vigia", "Salinópolis", "Bragança"), 12)
sexo <- sample(rep(c("Fêmea", "Macho"), n / 2))
data <- as.Date("2026-03-02") + sort(sample(0:75, n, replace = TRUE))
idade <- pmax(1, round(comprimento / 9 + rnorm(n, 0, 0.4)))
leitor <- sapply(c(0, 0.3, -0.2), function(vies) pmax(1, round(idade + rnorm(n, vies, 0.5))))
ordem <- sample(n)

virgula <- function(x) sub(".", ",", format(x, trim = TRUE, nsmall = 1), fixed = TRUE)
tab <- data.frame(numero = as.character(seq_len(n)), data = format(data, "%d/%m/%Y"), porto, especie, sexo,
  comprimento = virgula(comprimento), peso = virgula(peso), eviscerado = virgula(eviscerado),
  l1 = as.character(leitor[, 1]), l2 = as.character(leitor[, 2]), l3 = as.character(leitor[, 3]),
  stringsAsFactors = FALSE)[ordem, ]
tab$numero <- as.character(seq_len(n))

# ---- A sujeira ---------------------------------------------------------------
tab$data[c(5, 17, 29, 41)] <- format(as.Date(tab$data[c(5, 17, 29, 41)], "%d/%m/%Y"), "%Y-%m-%d")
tab$data[23] <- "31/02/2026"
tab$especie[c(4, 19)] <- toupper(tab$especie[c(4, 19)])
tab$especie[c(8, 30)] <- tolower(tab$especie[c(8, 30)])
tab$especie[c(12, 35)] <- paste0(tab$especie[c(12, 35)], "  ")
tab$porto[c(3, 21)] <- c("BRAGANÇA", "vigia")[match(tolower(tab$porto[c(3, 21)]) == "vigia", c(FALSE, TRUE))]
tab$sexo[c(9, 26)] <- "NA"
tab$sexo[40] <- "-"
tab$peso[c(7, 33)] <- c("-", "NA")
tab$peso[15] <- "0"
tab$comprimento[28] <- "-"
tab$l3[c(11, 38)] <- "-"
tab <- rbind(tab, tab[c(6, 18, 44), ])          # três peixes digitados duas vezes
soma <- function(x) sum(suppressWarnings(as.numeric(sub(",", ".", x, fixed = TRUE))), na.rm = TRUE)
total <- c("Total", "", "", "", "", "", virgula(soma(tab$peso)), virgula(soma(tab$eviscerado)), "", "", "")
nomes <- c("Nº do peixe", "Data da coleta", "Porto", "Espécie", "Sexo", "Comprimento total (cm)",
           "Peso (g)", "Peso (g)", "Idade - leitor 1", "Idade - leitor 2", "Idade - leitor 3")
titulo <- "Biometria e idade de peixes nos portos do nordeste do Pará, 2026 (dados fictícios)"

# ---- Excel: parte dos números é número, parte é texto ------------------------
wb <- createWorkbook()
addWorksheet(wb, "coletas")
writeData(wb, 1, titulo, startRow = 1)
writeData(wb, 1, "Equipe da disciplina, medidas em ictiômetro e balança", startRow = 2)
writeData(wb, 1, as.data.frame(t(nomes)), startRow = 5, colNames = FALSE)
for (j in seq_along(tab)) for (i in seq_len(nrow(tab))) {
  v <- tab[i, j]
  # O comprimento inteiro ficou como texto; no peso, uma em cada oito células.
  numero <- j %in% c(1, 7:11) && !(j == 7 && i %% 8 == 3) && grepl("^[0-9]+(,[0-9]+)?$", v)
  writeData(wb, 1, if (numero) as.numeric(sub(",", ".", v, fixed = TRUE)) else v, startRow = 5 + i, startCol = j)
}
fim <- 6 + nrow(tab)
writeData(wb, 1, "Total", startRow = fim, startCol = 1)
writeData(wb, 1, soma(tab$peso), startRow = fim, startCol = 7)
writeData(wb, 1, soma(tab$eviscerado), startRow = fim, startCol = 8)
# A coluna vazia do fim: um espaço esquecido numa célula sem cabeçalho.
writeData(wb, 1, " ", startRow = 9, startCol = 12)
addWorksheet(wb, "anotacoes")
writeData(wb, 2, data.frame(anotacao = c(
  "Aba de anotações, que não é tabela de dados.",
  "Coletas: título nas linhas 1 e 2, cabeçalho na linha 5.",
  "O primeiro Peso (g) é o do peixe inteiro; o segundo, o do peixe eviscerado.",
  "Traço e NA querem dizer que não foi medido. O peixe com peso 0 ficou sem balança.",
  "A data 31/02/2026 não existe; no caderno de campo está 28/02/2026.")))
saveWorkbook(wb, file.path(destino, "Coleta-desarrumada.xlsx"), overwrite = TRUE)

# ---- CSV do Excel brasileiro: ponto e vírgula, vírgula decimal, Windows-1252 --
linhas <- c(paste0(titulo, strrep(";", 11)),
  paste0("Equipe da disciplina, medidas em ictiômetro e balança", strrep(";", 10)),
  strrep(";", 11), strrep(";", 11), paste0(paste(nomes, collapse = ";"), ";"),
  paste0(apply(tab, 1, paste, collapse = ";"), ";"), paste0(paste(total, collapse = ";"), ";"))
con <- file(file.path(destino, "Coleta-desarrumada.csv"), "wb")
writeBin(charToRaw(iconv(paste0(paste(linhas, collapse = "\r\n"), "\r\n"), "UTF-8", "windows-1252")), con)
close(con)
# A cópia que os testes usam.
stopifnot(file.copy(file.path(destino, c("Coleta-desarrumada.xlsx", "Coleta-desarrumada.csv")), "inst/app/tests/dados", overwrite = TRUE))
cat("Gravadas em", destino, "e em inst/app/tests/dados\n")
