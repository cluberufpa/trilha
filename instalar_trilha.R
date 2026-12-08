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
    remotes::install_url(
      sprintf("https://github.com/%s/archive/refs/heads/%s.tar.gz", repo, ramo),
      dependencies = FALSE, upgrade = "never", build = FALSE, quiet = TRUE
    )
    # O install_url() só avisa quando a instalação falha; a versão antiga
    # continua lá e parece que deu certo. Por isso confere a versão gravada.
    alvo <- read.dcf(url(endereco_desc), fields = c("Package", "Version"))
    instalada <- tryCatch(utils::packageVersion(alvo[1, "Package"]), error = function(e) NULL)
    if (is.null(instalada) || instalada < base::package_version(alvo[1, "Version"])) {
      stop(sprintf("a versão %s não foi gravada (continua a %s). Feche o RStudio, abra de novo e rode este instalador.",
        alvo[1, "Version"], if (is.null(instalada)) "nenhuma" else as.character(instalada)))
    }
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
      versao_minima = "0.1.16"
    )
    # A ClaRa roda as análises da tela e dos projetos exportados
    # (library(clara)). Enquanto não estiver no CRAN, vem do GitHub.
    ok_clara <- garante(
      "clara", github = "cluberufpa/ClaRa",
      versao_minima = "0.16.1"
    )
    # A IDE é sempre atualizada: assim executar novamente este instalador
    # realmente traz o conteúdo mais recente da branch main.
    ok_ide <- garante(
      "trilha", github = "cluberufpa/trilha",
      versao_minima = "0.1.5", atualizar = TRUE
    )
  }

  # --- 5. Extras opcionais (so avisa) ---------------------------------------
  secao("4/4  Extras opcionais (Mapear e Analisar, Series Temporais)")
  op <- c("sf","geobr","ggspatial","hexbin","PMCMRplus","tsibble","feasts","fabletools")
  faltando_op <- op[!vapply(op, requireNamespace, logical(1), quietly = TRUE)]
  if (length(faltando_op))
    cat(sprintf("  %s Ausentes (opcional): %s\n     Instale com install.packages(...) so se for usar Mapas, Series ou o teste de Nemenyi.\n",
                SETA, paste(faltando_op, collapse = ", ")))
  else
    cat(sprintf("  %s Todos os extras presentes.\n", OK))
  if (nchar(Sys.which("quarto")) == 0)
    cat(sprintf("  %s Quarto CLI nao encontrado (opcional; so p/ exportar .docx): https://quarto.org\n", SETA))

  # --- Resumo ---------------------------------------------------------------
  secao("Resumo")
  falhou <- c(falhas_cran, if (!ok_dados) "EAPADados", if (!ok_clara) "clara",
              if (!ok_ide) "trilha")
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
