# =============================================================================
# Suíte de testes automatizados da Trilha
# -----------------------------------------------------------------------------
# Comando oficial (a partir da raiz do pacote):
#
#   Rscript inst/app/tests/run_tests.R
#
# Opções: --diagnostico (só o diagnóstico de ambiente), --estrito (lacuna de
# ambiente vira falha) e --filas=N (quantos testes correm ao mesmo tempo; o
# padrão é metade dos núcleos, até 5). --so=TEXTO roda só os testes cujo nome
# casa com a expressão regular: --so="clara|estados". A suíte inteira leva uns 20 minutos;
# no meio de uma sessão, use o filtro, e a suíte inteira antes do commit. O script se localiza sozinho e pode ser chamado de
# qualquer pasta; cada arquivo de teste roda em um processo Rscript próprio
# (Rscript tests/<arquivo>), como o desenvolvedor rodaria na mão.
#
# Regra desta suíte: nada de pulo silencioso. Alguns testes dependem de coisas
# que podem faltar na máquina (o Quarto, o dataset de treino). Quando faltam, a
# verificação NÃO acontece — e isso é dito em voz alta duas vezes, no
# diagnóstico e no resumo final, sempre com a solução ao lado.
# =============================================================================

args <- commandArgs(trailingOnly = TRUE)
modo_estrito <- any(args %in% c("--estrito", "--exigir-ambiente"))
so_diagnostico <- any(args %in% c("--diagnostico", "--diagnostic"))

# ---- Localização --------------------------------------------------------------
# Inclui a pasta do próprio script, para que rodar da pasta errada não seja erro.
localizar_app <- function() {
  arquivo <- grep("^--file=", commandArgs(FALSE), value = TRUE)
  raiz_script <- if (length(arquivo)) {
    caminho <- normalizePath(sub("^--file=", "", arquivo[[1]]),
                             winslash = "/", mustWork = FALSE)
    dirname(dirname(caminho))   # .../inst/app/tests/run_tests.R -> .../inst/app
  } else NULL

  candidatos <- c(
    ".",
    file.path("inst", "app"),
    file.path("..", "inst", "app"),
    file.path("catalyser", "inst", "app"),
    raiz_script
  )
  candidatos <- candidatos[!is.na(candidatos) & nzchar(candidatos)]
  encontrados <- candidatos[file.exists(file.path(candidatos, "app.R"))]
  if (!length(encontrados)) {
    stop(paste0(
      "Não encontrei inst/app/app.R a partir de '", getwd(), "'.\n",
      "  Solução: rode a partir da raiz do pacote (a pasta com DESCRIPTION),\n",
      "  ou informe o caminho completo do run_tests.R."
    ), call. = FALSE)
  }
  normalizePath(encontrados[[1]], winslash = "/", mustWork = TRUE)
}

app_dir <- localizar_app()
setwd(app_dir)

# =============================================================================
# DIAGNÓSTICO DE AMBIENTE
# =============================================================================

linha <- function(char = "-") cat(strrep(char, 70), "\n", sep = "")
titulo <- function(txt) { cat("\n"); linha("="); cat(txt, "\n"); linha("=") }

# ---- 1. Metadados do pacote ---------------------------------------------------
preflight_descricao <- function() {
  candidatos <- file.path(c(".", "..", file.path("..", "..")), "DESCRIPTION")
  encontrado <- candidatos[file.exists(candidatos)]
  if (!length(encontrado)) return(NULL)
  tryCatch(read.dcf(encontrado[[1]]), error = function(e) NULL)
}

preflight_lista <- function(descricao, campo, limpar = TRUE) {
  if (is.null(descricao) || !campo %in% colnames(descricao)) return(character())
  bruto <- strsplit(descricao[1, campo], ",", fixed = TRUE)[[1]]
  saida <- if (limpar) trimws(gsub("\\(.*?\\)", "", bruto)) else trimws(bruto)
  saida[nzchar(saida)]
}

descricao <- preflight_descricao()

# ---- 2. Estado de cada pacote -------------------------------------------------
# Três estados possíveis, com soluções diferentes:
#   ok       -> instalado e carrega;
#   ausente  -> não está instalado;
#   quebrado -> está instalado mas falha ao carregar (instalação corrompida,
#               dependência de sistema faltando, versão incompatível).
preflight_pacote <- function(nome) {
  if (isTRUE(requireNamespace(nome, quietly = TRUE))) {
    return(list(nome = nome, estado = "ok", detalhe = as.character(utils::packageVersion(nome))))
  }
  instalado <- length(tryCatch(find.package(nome, quiet = TRUE),
                               error = function(e) character())) > 0L
  if (!instalado) return(list(nome = nome, estado = "ausente", detalhe = ""))
  motivo <- tryCatch({ loadNamespace(nome); "carregou na segunda tentativa" },
                     error = function(e) conditionMessage(e))
  list(nome = nome, estado = "quebrado", detalhe = motivo)
}

# ---- 3. Quarto ----------------------------------------------------------------
# A ordem segue a do pacote `quarto` do R: QUARTO_PATH e depois o PATH. Se as
# duas falharem, procuramos nos locais conhecidos de instalação — inclusive o
# Quarto embutido no RStudio, que o instalador NÃO coloca no PATH.
preflight_quarto <- function() {
  variavel <- Sys.getenv("QUARTO_PATH", "")
  if (nzchar(variavel) && file.exists(variavel)) {
    return(list(estado = "ok", caminho = variavel, origem = "variável QUARTO_PATH"))
  }
  no_path <- unname(Sys.which("quarto"))
  if (nzchar(no_path)) {
    return(list(estado = "ok", caminho = no_path, origem = "PATH"))
  }
  local_app <- Sys.getenv("LOCALAPPDATA", "")
  arquivos_prog <- Sys.getenv("ProgramFiles", "C:/Program Files")
  candidatos <- c(
    file.path(local_app, "Programs", "Quarto", "bin", "quarto.exe"),
    file.path(arquivos_prog, "Quarto", "bin", "quarto.exe"),
    file.path(arquivos_prog, "RStudio", "resources", "app", "bin", "quarto", "bin", "quarto.exe"),
    file.path(local_app, "Programs", "RStudio", "resources", "app", "bin", "quarto", "bin", "quarto.exe"),
    "/usr/local/bin/quarto", "/opt/quarto/bin/quarto"
  )
  candidatos <- candidatos[nzchar(candidatos)]
  achados <- candidatos[file.exists(candidatos)]
  if (length(achados)) {
    return(list(estado = "fora_do_path", caminho = achados[[1]], origem = "disco"))
  }
  list(estado = "ausente", caminho = "", origem = "")
}

preflight_versao_quarto <- function(caminho) {
  if (!nzchar(caminho)) return("")
  tryCatch(
    paste(system2(caminho, "--version", stdout = TRUE, stderr = TRUE), collapse = " "),
    error = function(e) "versão não obtida"
  )
}

# =============================================================================
# Execução do diagnóstico
# =============================================================================

titulo("CATALYSER — DIAGNÓSTICO DE AMBIENTE")
cat("Pasta do app : ", app_dir, "\n", sep = "")
cat("Rodado em    : ", format(Sys.time(), "%d/%m/%Y %H:%M:%S"), "\n", sep = "")

problemas <- character()   # impedem rodar
lacunas <- list()          # não impedem, mas deixam buracos na verificação

# ---- R ------------------------------------------------------------------------
r_minimo <- {
  bruto <- preflight_lista(descricao, "Depends", limpar = FALSE)
  alvo <- grep("^R\\s*\\(", bruto, value = TRUE)
  if (length(alvo)) gsub("[^0-9.]", "", alvo[[1]]) else ""
}
cat("\n[1] R\n")
cat("    Versão instalada : ", as.character(getRversion()), "\n", sep = "")
cat("    Versão exigida   : ", if (nzchar(r_minimo)) paste(">=", r_minimo) else "(não declarada)", "\n", sep = "")
cat("    Executável       : ", R.home("bin"), "\n", sep = "")
if (nzchar(r_minimo) && getRversion() < r_minimo) {
  cat("    ESTADO           : FALHA — versão abaixo da exigida\n")
  cat("    Solução          : instale um R >= ", r_minimo, " e rode de novo.\n", sep = "")
  problemas <- c(problemas, "versão do R")
} else {
  cat("    ESTADO           : OK\n")
}

# ---- Pacotes ------------------------------------------------------------------
pacotes <- setdiff(preflight_lista(descricao, "Imports"), "R")
cat("\n[2] PACOTES (Imports do DESCRIPTION)\n")
if (!length(pacotes)) {
  cat("    ESTADO           : não foi possível ler o DESCRIPTION\n")
} else {
  estados <- lapply(pacotes, preflight_pacote)
  ausentes <- Filter(function(x) identical(x$estado, "ausente"), estados)
  quebrados <- Filter(function(x) identical(x$estado, "quebrado"), estados)
  cat("    Exigidos         : ", length(pacotes), "\n", sep = "")
  cat("    Instalados e OK  : ", length(pacotes) - length(ausentes) - length(quebrados), "\n", sep = "")
  cat("    Ausentes         : ", length(ausentes), "\n", sep = "")
  cat("    Com falha ao carregar : ", length(quebrados), "\n", sep = "")

  if (length(ausentes)) {
    cat("\n    NÃO INSTALADOS:\n")
    for (p in ausentes) cat("      - ", p$nome, "\n", sep = "")
    do_cran <- setdiff(vapply(ausentes, `[[`, character(1), "nome"), c("EAPADados", "clara"))
    cat("\n    Solução — cole no Console do R:\n")
    if (length(do_cran)) {
      cat("      install.packages(c(", paste(sprintf('"%s"', do_cran), collapse = ", "), "))\n", sep = "")
    }
    if ("EAPADados" %in% vapply(ausentes, `[[`, character(1), "nome")) {
      cat("      # EAPADados não está no CRAN:\n")
      cat("      remotes::install_github(\"astuciasnor/EAPADados\")\n")
      cat("      # ou, a partir do .tar.gz que acompanha o projeto:\n")
      cat("      # install.packages(\"EAPADados_x.y.z.tar.gz\", repos = NULL, type = \"source\")\n")
    }
    if ("clara" %in% vapply(ausentes, `[[`, character(1), "nome")) {
      cat("      # A ClaRa ainda não está no CRAN:\n")
      cat("      remotes::install_github(\"cluberufpa/ClaRa\")\n")
    }
    problemas <- c(problemas, sprintf("%d pacote(s) ausente(s)", length(ausentes)))
  }

  if (length(quebrados)) {
    cat("\n    INSTALADOS MAS COM FALHA AO CARREGAR:\n")
    for (p in quebrados) {
      cat("      - ", p$nome, "\n", sep = "")
      cat("        motivo: ", p$detalhe, "\n", sep = "")
    }
    cat("\n    Solução — reinstale os pacotes acima:\n")
    cat("      install.packages(c(",
        paste(sprintf('"%s"', vapply(quebrados, `[[`, character(1), "nome")), collapse = ", "),
        "))\n", sep = "")
    cat("      Se o erro citar outro pacote, reinstale esse também.\n")
    cat("      Feche todas as sessões de R antes: no Windows, um pacote em uso\n")
    cat("      não pode ser sobrescrito.\n")
    problemas <- c(problemas, sprintf("%d pacote(s) quebrado(s)", length(quebrados)))
  }

  if (!length(ausentes) && !length(quebrados)) cat("    ESTADO           : OK\n")
}

# ---- Quarto -------------------------------------------------------------------
cat("\n[3] QUARTO (necessário para gerar o Word)\n")
q <- preflight_quarto()
if (identical(q$estado, "ok")) {
  cat("    Encontrado em    : ", q$caminho, "\n", sep = "")
  cat("    Descoberto por   : ", q$origem, "\n", sep = "")
  cat("    Versão           : ", preflight_versao_quarto(q$caminho), "\n", sep = "")
  cat("    ESTADO           : OK\n")
} else if (identical(q$estado, "fora_do_path")) {
  cat("    Encontrado em    : ", q$caminho, "\n", sep = "")
  cat("    ESTADO           : INSTALADO, MAS FORA DO PATH\n")
  # Bloco impresso de uma vez, em ASCII: menos chamadas e nenhum caractere
  # especial que o console do Windows possa engolir.
  # A causa provável depende de ONDE o executável foi encontrado: o embutido do
  # RStudio nunca entra no PATH; um Quarto autônomo fora do PATH indica sessão
  # aberta antes da instalação.
  embutido_rstudio <- grepl("RStudio", q$caminho, fixed = TRUE)
  writeLines(c(
    "    Causa provavel:",
    if (embutido_rstudio) {
      "      - e o Quarto EMBUTIDO no RStudio, que nunca entra no PATH."
    } else {
      "      - e um Quarto autonomo; o terminal foi aberto ANTES de instala-lo."
    },
    "",
    "    Solucao rapida (apontar a variavel para o executavel encontrado):",
    "      No PowerShell, permanente para o seu usuario:",
    paste0("        [Environment]::SetEnvironmentVariable('QUARTO_PATH', '",
           gsub("/", "\\\\", q$caminho), "', 'User')"),
    "      Depois FECHE e reabra o terminal.",
    "",
    "    Solucao limpa (recomendada):",
    "      Instale o Quarto CLI de https://quarto.org/docs/get-started/",
    "      O instalador do Windows adiciona ao PATH, mas isso so vale para",
    "      terminais abertos DEPOIS da instalacao."
  ))
  lacunas[[length(lacunas) + 1L]] <- list(
    o_que = "Render do relatório (Word/HTML) no RStudio",
    porque = "o Quarto existe no disco mas não está no PATH nem em QUARTO_PATH",
    onde = "test_clara_projeto_render.R falha: ele renderiza o Word do projeto da rota ClaRa",
    solucao = sprintf("defina QUARTO_PATH=%s e reabra o terminal", q$caminho)
  )
} else {
  cat("    ESTADO           : NÃO ENCONTRADO\n")
  cat("    Procurei em      : QUARTO_PATH, PATH e nos locais padrão de instalação\n")
  cat("    Solução          : instale de https://quarto.org/docs/get-started/\n")
  cat("                       e reabra o terminal depois de instalar.\n")
  lacunas[[length(lacunas) + 1L]] <- list(
    o_que = "Render do relatório (Word/HTML) no RStudio",
    porque = "o Quarto CLI não foi encontrado em lugar nenhum",
    onde = "test_clara_projeto_render.R falha: ele renderiza o Word do projeto da rota ClaRa",
    solucao = "instale o Quarto (https://quarto.org/docs/get-started/) e reabra o terminal"
  )
}

# ---- Dados de teste -----------------------------------------------------------
dataset_treino <- file.path("dados", "Treino-Transformacoes.xlsx")
cat("\n[4] DADOS DE TESTE\n")
cat("    Arquivo          : ", dataset_treino, "\n", sep = "")
if (file.exists(dataset_treino)) {
  cat("    ESTADO           : OK\n")
} else {
  cat("    ESTADO           : AUSENTE\n")
  cat("    Solução          : restaure o arquivo em inst/app/dados/ a partir do repositório.\n")
  lacunas[[length(lacunas) + 1L]] <- list(
    o_que = "Benchmarks estatísticos da ANOVA (n = 68, F = 2,831, p = 0,0318)",
    porque = sprintf("'%s' não foi encontrado", dataset_treino),
    onde = "test_anova_integrada.R pula a conferência contra o dataset real",
    solucao = "restaure inst/app/dados/Treino-Transformacoes.xlsx"
  )
}

# ---- Veredito do diagnóstico ---------------------------------------------------
titulo("VEREDITO DO AMBIENTE")
if (length(problemas)) {
  cat("IMPEDITIVO: ", paste(problemas, collapse = "; "), ".\n", sep = "")
  cat("Os testes não vão rodar. Resolva o que está acima e tente de novo.\n")
  linha("=")
  stop("Ambiente incompleto.", call. = FALSE)
}
if (length(lacunas)) {
  cat("UTILIZÁVEL, COM LACUNAS. Estas verificações NÃO serão feitas:\n")
  for (l in lacunas) cat("  - ", l$o_que, " (", l$porque, ")\n", sep = "")
  if (isTRUE(modo_estrito)) {
    cat("\nModo --estrito: lacuna de ambiente é falha.\n")
    for (l in lacunas) cat("  Solução: ", l$solucao, "\n", sep = "")
    linha("=")
    stop("Ambiente incompleto para homologação.", call. = FALSE)
  }
} else {
  cat("COMPLETO: nenhuma verificação será pulada.\n")
}
linha("=")

if (isTRUE(so_diagnostico)) {
  cat("\nModo --diagnostico: os testes não foram executados.\n")
  quit(status = 0L)
}

# =============================================================================
# SINTAXE
# =============================================================================
titulo("SINTAXE DOS ARQUIVOS R")
arquivos_r <- list.files(".", pattern = "[.]R$", recursive = TRUE, full.names = TRUE)
erros_parse <- vapply(
  arquivos_r,
  function(arquivo) tryCatch({
    parse(arquivo)
    ""
  }, error = function(e) conditionMessage(e)),
  character(1)
)
# Arquivo com marcador {{...}} é template: só vira R válido depois de
# preenchido pelo gerador, e a sintaxe preenchida é conferida pelos testes de
# exportação. A falha de parse aí não é erro — mas é dita em voz alta, como
# manda a regra da suíte.
com_marcador <- vapply(arquivos_r[nzchar(erros_parse)], function(arquivo) {
  linhas <- readLines(arquivo, warn = FALSE, encoding = "UTF-8")
  any(grepl("{{", linhas, fixed = TRUE))
}, logical(1))
modelos <- arquivos_r[nzchar(erros_parse)][com_marcador]
if (length(modelos)) {
  cat(sprintf("[OK] %d template(s) com marcadores {{...}} — parse adiado para o gerador:\n",
    length(modelos)))
  for (m in modelos) cat("       ", m, "\n", sep = "")
}
erros_reais <- erros_parse[nzchar(erros_parse) & !(arquivos_r %in% modelos)]
if (length(erros_reais)) {
  print(erros_reais)
  stop("Há arquivos R com erro de sintaxe.", call. = FALSE)
}
cat("[OK] Sintaxe de ", length(arquivos_r) - length(modelos),
    " arquivos R executáveis.\n", sep = "")

# =============================================================================
# TESTES
# =============================================================================
testes <- c(
  "test_motor_app_instalado.R",
  "test_bases_derivadas.R",
  "test_sortear_amostra.R",
  "test_sortear_marco.R",
  "test_ficha_planejamento.R",
  "test_observacional_impacto.R",
  "test_impacto_areas.R",
  "test_descrevendo_dados.R",
  "test_descrevendo_interface.R",
  "test_descrevendo_exportacao.R",
  "test_menu_preparando_dados.R",
  "test_pivotar_organizar.R",
  "test_organizar_variaveis.R",
  "test_exportacao_preparo.R",
  "test_preparo_comunicacao_completo.R",
  "test_preparo_csv_datas.R",
  "test_feedback_preparo_5.R",
  "test_registro_execucoes.R",
  "test_execucao_explicita.R",
  "test_estados_execucao.R",
  "test_logisticas_separadas.R",
  "test_comunicacao_resultados.R",
  "test_contrato_tipos.R",
  "test_funcoes_analise.R",
  "test_exportacao_comunicacao.R",
  "test_caderno_completo_duas_analises.R",
  "test_exportacao_sanitizar_molde.R",
  "test_anova_integrada.R",
  "test_anova_mista.R",
  "test_parcelas.R",
  "test_variancias.R",
  "test_regressao_contagem.R",
  "test_anova_dois_fatores.R",
  "test_anova_exportacao.R",
  "test_t_degraus_molde.R",
  "test_anova_codigo_didatico.R",
  "test_regressao_roteiro.R",
  "test_regressao_interface.R",
  "test_anova_preparo_projeto.R",
  "test_anova_clara_projeto.R",
  "test_clara_projeto_render.R",
  "test_teste_t_clara_tela.R",
  "test_regressao_clara_tela.R",
  "test_medianas_clara_tela.R",
  "test_ancova_clara_tela.R",
  "test_exemplos_clara.R",
  "test_grafico_linhas_troca_y.R"
)

faltando <- testes[!file.exists(file.path("tests", testes))]
if (length(faltando)) {
  stop(sprintf("Testes ausentes: %s", paste(faltando, collapse = ", ")), call. = FALSE)
}

rscript <- file.path(R.home("bin"), "Rscript")
if (.Platform$OS.type == "windows") rscript <- paste0(rscript, ".exe")

# A lista acima dá a ordem; os outros test_*.R da pasta entram em seguida, para
# nenhum teste novo ficar esquecido. Fica de fora só o test_relatorio_rds.R,
# que pede a pasta de um projeto como argumento.
testes <- unique(c(testes, setdiff(list.files("tests", "^test_.*[.]R$"), "test_relatorio_rds.R")))

filtro <- sub("^--so=", "", grep("^--so=", args, value = TRUE))
if (length(filtro)) testes <- grep(filtro[[1]], testes, value = TRUE)
if (!length(testes)) stop("Nenhum teste tem esse nome.", call. = FALSE)

# As tarefas: um processo Rscript para cada arquivo. O Render dos projetos em
# ClaRa, o mais demorado, vai em quatro partes independentes.
partes <- function(teste) if (identical(teste, "test_clara_projeto_render.R")) paste0(1:4, "/4") else ""
tarefas <- do.call(rbind, lapply(testes, function(teste)
  data.frame(teste = teste, parte = partes(teste))))
tarefas <- tarefas[order(tarefas$parte == ""), ]  # os mais demorados primeiro

# Os testes escritos para a raiz do pacote citam os caminhos com inst/app/.
raiz_app <- normalizePath(".", winslash = "/")
raiz_pacote <- normalizePath(file.path("..", ".."), winslash = "/")
pede_raiz <- function(teste) any(grepl("[\"']inst/app|[\"']inst[\"'], *[\"']app",
  readLines(file.path("tests", teste), encoding = "UTF-8", warn = FALSE)))
da_raiz <- vapply(tarefas$teste, pede_raiz, logical(1))

rodar <- function(i, tarefas, da_raiz, rscript, raiz_app, raiz_pacote) {
  setwd(if (da_raiz[[i]]) raiz_pacote else raiz_app)
  registro <- tempfile("teste_", fileext = ".log")
  inicio <- Sys.time()
  status <- system2(rscript, c(shQuote(file.path(raiz_app, "tests", tarefas$teste[[i]])),
                               tarefas$parte[[i]]), stdout = registro, stderr = registro)
  segundos <- as.numeric(difftime(Sys.time(), inicio, units = "secs"))
  nome <- trimws(paste(tarefas$teste[[i]], tarefas$parte[[i]]))
  passou <- identical(as.integer(status), 0L)
  saida <- readLines(registro, warn = FALSE)
  # Uma escrita só, para as filas não se misturarem na tela.
  cat(paste(c(sprintf("%s %s (%.0f s)", if (passou) "[OK]" else "[FALHA]", nome, segundos),
              if (!passou) paste0("    ", utils::tail(saida, 25)), ""), collapse = "\n"))
  passou
}

pedido <- sub("^--filas=", "", grep("^--filas=", args, value = TRUE))
nucleos <- parallel::detectCores()
filas <- if (length(pedido)) as.integer(pedido[[1]]) else
  max(1L, min(5L, (if (is.na(nucleos)) 2L else nucleos) %/% 2L))

# Cada teste aparece quando termina. Uma falha não interrompe os demais: a
# saída dela vem junto, e o resumo final lista os que falharam.
titulo(sprintf("EXECUTANDO %d ARQUIVOS DE TESTE, EM %d FILAS", length(testes), filas))
grupo <- parallel::makePSOCKcluster(filas, outfile = "")
resultados <- tryCatch(
  parallel::clusterApplyLB(grupo, seq_len(nrow(tarefas)), rodar, tarefas = tarefas,
    da_raiz = da_raiz, rscript = rscript, raiz_app = raiz_app, raiz_pacote = raiz_pacote),
  finally = parallel::stopCluster(grupo))
falhas <- unique(tarefas$teste[!unlist(resultados)])

# =============================================================================
# RESUMO FINAL
# =============================================================================
titulo("RESUMO")
if (!length(falhas)) {
  cat("Todos os ", length(testes), " arquivos de teste passaram.\n", sep = "")
} else {
  cat(sprintf("%d de %d arquivos passaram; %d falharam:\n",
    length(testes) - length(falhas), length(testes), length(falhas)))
  for (t in falhas) cat("  [FALHA] ", t, "\n", sep = "")
}

if (length(lacunas)) {
  linha("-")
  cat("MAS ATENÇÃO: a suíte passou COM LACUNAS. Isto NÃO foi verificado:\n")
  linha("-")
  for (l in lacunas) {
    cat("\n  * ", l$o_que, "\n", sep = "")
    cat("    Motivo  : ", l$porque, "\n", sep = "")
    cat("    Efeito  : ", l$onde, "\n", sep = "")
    cat("    Solução : ", l$solucao, "\n", sep = "")
  }
  cat("\n  Um \"passou\" com lacuna não homologa uma instalação.\n")
  cat("  Para exigir o ambiente completo, rode com --estrito.\n")
} else {
  cat("Ambiente completo: nenhuma verificação foi pulada.\n")
}
linha("=")

if (length(falhas)) {
  stop(sprintf("%d teste(s) falharam. Veja a lista acima.", length(falhas)),
       call. = FALSE)
}
