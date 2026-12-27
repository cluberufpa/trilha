# =============================================================================
#  Trilha - Instalador oficial  (EAPADados + clara + trilha)
#  Estatistica Aplicada a Pesca e Aquicultura com R
# -----------------------------------------------------------------------------
#  COMO USAR (super simples):
#    1) Abra ESTE arquivo no RStudio (duplo clique nele).
#    2) Clique no botao "Source" (canto superior direito do editor)  [ou Ctrl+Shift+S].
#    3) Espere os "ok". No fim, o instalador mostra o comando para abrir a IDE.
#
#  So precisa de R >= 4.3 e internet. NAO precisa de git, conta no GitHub, nem
#  Rtools (os pacotes sao de R puro). Pode clicar em Source de novo quando quiser:
#  ele preserva os pacotes CRAN compatíveis e atualiza a IDE, sem abri-la.
# =============================================================================

instalar_trilha <- function(iniciar = FALSE) {

  # Reinstalar muda os arquivos, mas não substitui o namespace já em memória.
  ide_ja_carregada <- "trilha" %in% loadedNamespaces()

  options(repos = c(CRAN = "https://cloud.r-project.org"))
  # NUNCA compilar da fonte (sem Rtools, sem o prompt "compilar?"): so binarios prontos.
  options(install.packages.check.source = "no")
  # Wi-Fi de sala de aula e lento: 60 s (o padrao) nao bastam para os pacotes maiores.
  options(timeout = max(600, getOption("timeout")))
  .win_mac <- .Platform$OS.type == "windows" || identical(Sys.info()[["sysname"]], "Darwin")
  tipo_pkg <- if (.win_mac) "binary" else getOption("pkgType")

  # Simbolos bonitos onde o terminal suporta UTF-8; ASCII caso contrario.
  utf8  <- isTRUE(l10n_info()[["UTF-8"]])
  OK    <- if (utf8) "✓" else "[ok]"
  FALHA <- if (utf8) "✗" else "[!!]"
  SETA  <- if (utf8) "→" else "->"
  barra <- function() cat(strrep("=", 65), "\n", sep = "")
  secao <- function(t) { cat("\n"); barra(); cat("  ", t, "\n", sep = ""); barra() }

  cat("\n"); barra()
  cat("                T r i l h a   -   Instalador\n")
  cat("     Estatistica Aplicada a Pesca e Aquicultura com R\n")
  barra()

  # --- 1. Versao do R -------------------------------------------------------
  rv <- getRversion()
  cat(sprintf("\n%s Versao do R detectada: %s\n", SETA, rv))
  if (rv < "4.3.0") {
    cat(sprintf("\n%s O seu R e %s, mas a Trilha precisa de R >= 4.3.0.\n", FALHA, rv))
    cat("   Atualize o R em https://cran.r-project.org e rode este script de novo.\n\n")
    return(invisible(FALSE))
  }
  cat(sprintf("%s R compativel (>= 4.3.0).\n", OK))
  # O CRAN so publica pacotes novos para Windows nas duas versoes mais recentes do R.
  if (rv < "4.5.0") {
    cat(sprintf("%s Aviso: com R anterior a 4.5, o CRAN ja nao publica versoes novas dos pacotes.\n", SETA))
    cat("   Se a instalacao falhar, instale o R mais recente em https://cran.r-project.org\n")
  }

  # Num R instalado em "Arquivos de Programas", a pasta de pacotes do R nao aceita
  # gravacao e o install.packages() pergunta se pode usar uma pasta pessoal; quem
  # responde "nao" fica sem nada. A pasta pessoal e criada aqui, sem pergunta.
  if (file.access(.libPaths()[1], 2) != 0) {
    pessoal <- path.expand(strsplit(Sys.getenv("R_LIBS_USER"), .Platform$path.sep)[[1]][1])
    if (!is.na(pessoal) && nzchar(pessoal)) {
      dir.create(pessoal, recursive = TRUE, showWarnings = FALSE)
      .libPaths(c(pessoal, .libPaths()))
    }
  }
  cat(sprintf("%s Pacotes serao gravados em: %s\n", SETA, .libPaths()[1]))

  # Uma instalacao interrompida (internet caiu, RStudio fechado) deixa uma pasta
  # 00LOCK que trava as seguintes com "failed to lock directory". Limpa antes.
  travas <- Sys.glob(file.path(.libPaths()[1], "00LOCK*"))
  if (length(travas)) {
    unlink(travas, recursive = TRUE, force = TRUE)
    cat(sprintf("%s Limpas %d trava(s) de uma instalacao interrompida.\n", OK, length(travas)))
  }

  # No Windows, um pacote em uso nesta sessão não pode ser substituído: a
  # instalação falha e a versão antiga continua. Pede para reiniciar o R antes.
  em_uso <- intersect(c("trilha", "clara", "EAPADados"), loadedNamespaces())
  if (length(em_uso)) {
    cat(sprintf("\n%s Estes pacotes estao abertos nesta sessao do R: %s.\n", FALHA, paste(em_uso, collapse = ", ")))
    cat("   Feche a Trilha no navegador, reinicie o R (Session > Restart R, ou Ctrl+Shift+F10)\n")
    cat("   e rode este instalador de novo, antes de abrir a Trilha.\n\n")
    return(invisible(FALSE))
  }

  # helper: instala um pacote do GitHub sem passar pela API do GitHub.
  # A API aceita só 60 consultas por hora para cada endereço de internet, e
  # uma sala de aula inteira sai pelo mesmo endereço: o install_github()
  # para no meio com "API rate limit exceeded". Por isso o instalador lê o
  # DESCRIPTION do pacote, instala do CRAN as dependências que faltam e baixa
  # o pacote como arquivo .tar.gz, que não conta nesse limite.
  github_proprios <- c("EAPADados", "clara", "trilha")
  instalar_do_github <- function(repo, ramo = "main") {
    endereco_desc <- sprintf("https://raw.githubusercontent.com/%s/%s/DESCRIPTION", repo, ramo)
    desc <- read.dcf(url(endereco_desc), fields = c("Depends", "Imports"))
    campos <- paste(desc[!is.na(desc)], collapse = ",")
    itens <- trimws(strsplit(campos, ",")[[1]])
    itens <- itens[nzchar(itens)]
    nomes <- trimws(sub("\\(.*$", "", itens))
    minimas <- ifelse(grepl(">=", itens), trimws(sub(".*>=\\s*([^)]+)\\).*", "\\1", itens)), NA)
    base_r <- rownames(installed.packages(priority = "base"))
    manter <- !(nomes %in% c("R", base_r, github_proprios))
    for (i in which(manter)) {
      v <- tryCatch(utils::packageVersion(nomes[i]), error = function(e) NULL)
      precisa <- is.null(v) || (!is.na(minimas[i]) && v < base::package_version(minimas[i]))
      if (precisa) {
        cat(sprintf("       (dependência do CRAN: %s)\n", nomes[i]))
        install.packages(nomes[i], quiet = TRUE, type = tipo_pkg)
      }
    }
    # O install_url() só avisa quando a instalação falha; a versão antiga
    # continua lá e parece que deu certo. Por isso confere a versão gravada,
    # e tenta de novo até 3 vezes: com a turma toda na mesma rede, o
    # download do GitHub também cai no meio.
    alvo <- read.dcf(url(endereco_desc), fields = c("Package", "Version"))
    gravada <- function() {
      v <- tryCatch(utils::packageVersion(alvo[1, "Package"]), error = function(e) NULL)
      !is.null(v) && v >= base::package_version(alvo[1, "Version"])
    }
    for (tentativa in 1:3) {
      if (tentativa > 1) cat(sprintf("       (o download caiu; tentativa %d de 3)\n", tentativa))
      try(remotes::install_url(
        sprintf("https://github.com/%s/archive/refs/heads/%s.tar.gz", repo, ramo),
        dependencies = FALSE, upgrade = "never", build = FALSE, quiet = TRUE
      ), silent = TRUE)
      if (gravada()) break
    }
    instalada <- tryCatch(utils::packageVersion(alvo[1, "Package"]), error = function(e) NULL)
    if (!gravada()) {
      stop(sprintf("a versão %s não foi gravada (continua a %s). Feche o RStudio, abra de novo e rode este instalador.",
        alvo[1, "Version"], if (is.null(instalada)) "nenhuma" else as.character(instalada)))
    }
  }

  # helper: a versão mínima que a Trilha publicada exige de um pacote nosso
  # (EAPADados, clara), lida do DESCRIPTION dela. Assim o número não fica para
  # trás aqui quando a Trilha passa a pedir uma versão mais nova. Se a leitura
  # falhar, vale o número de reserva.
  exigida_pela_trilha <- function(pkg, reserva) {
    tryCatch({
      desc <- read.dcf(url("https://raw.githubusercontent.com/cluberufpa/trilha/main/DESCRIPTION"),
                       fields = c("Depends", "Imports"))
      itens <- trimws(strsplit(paste(desc[!is.na(desc)], collapse = ","), ",")[[1]])
      item <- itens[trimws(sub("\\(.*$", "", itens)) == pkg & grepl(">=", itens)]
      versao <- trimws(sub(".*>=\\s*([^)]+)\\).*", "\\1", item[1]))
      as.character(base::package_version(versao))
    }, error = function(e) reserva)
  }

  # helper: instala se faltar e, quando pedido, atualiza a partir do GitHub.
  # Usa packageVersion() para não carregar o namespace antes da reinstalação.
  garante <- function(pkg, github = NULL, versao_minima = NULL, atualizar = FALSE) {
    versao_instalada <- tryCatch(utils::packageVersion(pkg), error = function(e) NULL)
    atende_versao <- !is.null(versao_instalada) &&
      (is.null(versao_minima) || versao_instalada >= base::package_version(versao_minima))
    if (atende_versao && !isTRUE(atualizar)) {
      cat(sprintf("  %s %-14s ja instalado (%s)\n", OK, pkg, versao_instalada))
      return(TRUE)
    }
    acao <- if (is.null(versao_instalada)) "instalando" else "atualizando"
    cat(sprintf("  %s %-14s %s...\n", SETA, pkg, acao))
    res <- tryCatch({
      if (is.null(github)) install.packages(pkg, quiet = TRUE, type = tipo_pkg)
      else instalar_do_github(github)
      nova_versao <- utils::packageVersion(pkg)
      is.null(versao_minima) || nova_versao >= base::package_version(versao_minima)
    }, error = function(e) { cat("       ", conditionMessage(e), "\n", sep = ""); FALSE })
    cat(sprintf("  %s %-14s %s\n", if (isTRUE(res)) OK else FALHA, pkg,
                if (isTRUE(res)) "instalado" else "FALHOU"))
    isTRUE(res)
  }

  # --- 2. Ferramenta de instalacao (remotes) --------------------------------
  secao("1/4  Ferramenta de instalacao")
  tem_remotes <- garante("remotes")

  # --- 3. Pacotes essenciais (CRAN) -----------------------------------------
  secao("2/4  Pacotes essenciais (CRAN)")
  cran <- c("shiny","bslib","DT","ggplot2","readxl","readr","writexl","openxlsx","shinyWidgets","markdown","zip",
            "flextable","ggpubr","tibble","stringr","dplyr","tidyr","tidyselect",
            "scales","cowplot","ggrepel",
            "car","emmeans","effectsize","rstatix","rcompanion","vistributions")
  falhas_cran <- cran[!vapply(cran, garante, logical(1))]

  # --- 4. Dados e IDE (GitHub) ----------------------------------------------
  secao("3/4  Dados, ClaRa e IDE (GitHub)")
  ok_dados <- ok_clara <- ok_ide <- FALSE
  if (!tem_remotes) {
    cat(sprintf("  %s 'remotes' nao instalou -> nao da para baixar do GitHub.\n", FALHA))
  } else {
    ok_dados <- garante(
      "EAPADados", github = "astuciasnor/EAPADados",
      versao_minima = exigida_pela_trilha("EAPADados", reserva = "0.1.16")
    )
    # A ClaRa roda as análises da tela e dos projetos exportados
    # (library(clara)). Enquanto não estiver no CRAN, vem do GitHub.
    ok_clara <- garante(
      "clara", github = "cluberufpa/ClaRa",
      versao_minima = exigida_pela_trilha("clara", reserva = "0.40.0")
    )
    # A IDE é sempre atualizada: assim executar novamente este instalador
    # realmente traz o conteúdo mais recente da branch main.
    ok_ide <- garante(
      "trilha", github = "cluberufpa/trilha",
      versao_minima = "0.1.5", atualizar = TRUE
    )
  }

  # --- Conferencia: nenhuma dependencia pode ficar para tras ----------------
  # Com muitos alunos na mesma rede, um download pode cair no meio ("Failure
  # when receiving data from the peer"). O install.packages() so avisa, e o
  # pacote que dependia do que faltou fica instalado, mas nao abre. Aqui se
  # procuram as dependencias que faltam e se baixam de novo, ate 3 vezes.
  dependencias_faltando <- function() {
    ip <- utils::installed.packages()
    alvo <- intersect(c("trilha", "clara", "EAPADados", cran), rownames(ip))
    if (!length(alvo)) return(character(0))
    deps <- tools::package_dependencies(alvo, db = ip, which = c("Depends", "Imports"), recursive = TRUE)
    setdiff(unique(unlist(deps)), c(rownames(ip), "R"))
  }
  # EAPADados, clara e trilha nao estao no CRAN: se faltarem, ja contam como
  # falha no passo 3, e o aluno roda o instalador de novo.
  dependencias_faltando_cran <- function() setdiff(dependencias_faltando(), github_proprios)
  faltando <- dependencias_faltando_cran()
  rodada <- 0
  while (length(faltando) && rodada < 3) {
    rodada <- rodada + 1
    cat(sprintf("\n  %s Baixando de novo %d dependencia(s) que falharam: %s\n", SETA, length(faltando), paste(faltando, collapse = ", ")))
    try(install.packages(faltando, quiet = TRUE, type = tipo_pkg))
    faltando <- dependencias_faltando_cran()
  }
  if (length(faltando) == 0) cat(sprintf("\n  %s Todas as dependencias conferidas.\n", OK))

  # --- 5. Extras opcionais (so avisa) ---------------------------------------
  secao("4/4  Extras opcionais (Mapear e Analisar)")
  op <- c("sf","geobr","ggspatial","hexbin","PMCMRplus")
  faltando_op <- op[!vapply(op, requireNamespace, logical(1), quietly = TRUE)]
  if (length(faltando_op))
    cat(sprintf("  %s Ausentes (opcional): %s\n     Instale com install.packages(...) so se for usar Mapas ou o teste de Nemenyi.\n",
                SETA, paste(faltando_op, collapse = ", ")))
  else
    cat(sprintf("  %s Todos os extras presentes.\n", OK))
  if (nchar(Sys.which("quarto")) == 0)
    cat(sprintf("  %s Quarto CLI nao encontrado (opcional; so p/ exportar .docx): https://quarto.org\n", SETA))

  # --- Resumo ---------------------------------------------------------------
  secao("Resumo")
  falhou <- unique(c(falhas_cran, if (!ok_dados) "EAPADados", if (!ok_clara) "clara",
              if (!ok_ide) "trilha", faltando))
  if (length(falhou) == 0) {
    cat(sprintf("\n  %s Tudo pronto! Para abrir a Trilha, rode:\n\n", OK))
    cat("      trilha::run_app(launch.browser = TRUE)\n\n")
    cat("  Para iniciar sem abrir o navegador automaticamente:\n\n")
    cat("      trilha::run_app(launch.browser = FALSE)\n\n")
    if (ide_ja_carregada) {
      cat("  A Trilha estava carregada antes da atualização.\n")
      cat("  Reinicie o R: Session > Restart R (Ctrl+Shift+F10 no RStudio).\n")
      cat("  Depois execute trilha::run_app(launch.browser = TRUE).\n\n")
    } else if (isTRUE(iniciar)) {
      cat("  Abrindo a IDE no navegador padrao...\n\n")
      try(trilha::run_app(launch.browser = TRUE))
    }
    return(invisible(TRUE))
  }
  cat(sprintf("\n  %s Nao foi possivel instalar: %s\n\n", FALHA, paste(falhou, collapse = ", ")))
  cat("  Dicas:\n")
  cat("   - No Windows, instale dependencias CRAN em binario; a Trilha nao compila codigo nativo.\n")
  cat("   - Sem internet ou atras de proxy: verifique a conexao e tente de novo.\n")
  cat("   - Rode este script novamente: ele preserva as dependencias compativeis e atualiza a IDE.\n\n")
  invisible(FALSE)
}

# Ao clicar em Source: apenas instala; o usuário abre a IDE quando quiser.
instalar_trilha(iniciar = FALSE)
