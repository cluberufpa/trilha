source(if (file.exists(file.path("modules", "mod_escolha_delineamento.R"))) file.path("modules", "mod_escolha_delineamento.R") else file.path("inst", "app", "modules", "mod_escolha_delineamento.R"), encoding = "UTF-8", local = TRUE)
source(if (file.exists(file.path("modules", "conceitos_planejamento.R"))) file.path("modules", "conceitos_planejamento.R") else file.path("inst", "app", "modules", "conceitos_planejamento.R"), encoding = "UTF-8", local = TRUE)
# ---- Fluxograma do caminho da pesquisa ---------------------------------------
# Mapa estático em HTML e CSS (sem imagem): oito etapas empilhadas, a volta do
# ciclo pela esquerda e o fio da ficha e do Projeto R pela margem.
# Os atalhos apenas navegam: não alteram dados ou o planejamento preenchido.

destinos_caminho_pesquisa <- function() c(
  importar = "Importar Dados", preparar = "Preparar Base Compartilhada",
  explorar = "Explorar Dataset", pressupostos = "Avaliar Pressupostos",
  comunicacao = "Projeto de Comunicação"
)

etapas_caminho_pesquisa <- function() {
  list(
    list(titulo = "Pergunta e lacuna", icone = "circle-question",
         resumo = "Defina o que você quer descobrir.",
         texto = "Use a literatura para identificar uma lacuna e transformar o problema em uma pergunta que possa ser investigada."),
    list(titulo = "Hipótese", icone = "lightbulb",
         resumo = "Quando couber, formule uma resposta provisória.",
         texto = "Explicite a diferença, relação ou tendência esperada e planeje como os dados poderão avaliá-la."),
    list(titulo = "Planejar a pesquisa", icone = "compass-drafting",
         resumo = "Decida como produzir evidências antes de medir.",
         texto = "Defina o delineamento, as unidades independentes, quantas observar e como selecioná-las ou sortear os tratamentos.",
         links = c(planejar = "Escolher o delineamento")),
    list(titulo = "Preparar os dados", icone = "table",
         resumo = "Deixe a base pronta e registre o que foi feito.",
         texto = "Importe a planilha, confira tipos e ausências e organize os ajustes em uma trilha que possa ser refeita.",
         links = c(importar = "Importar dados", preparar = "Preparar a base")),
    list(titulo = "Explorar e visualizar", icone = "chart-column",
         resumo = "Conheça os dados antes de interpretar os testes.",
         texto = "Use resumos e gráficos para examinar distribuições, diferenças, relações e possíveis problemas.",
         links = c(explorar = "Explorar os dados")),
    list(titulo = "Analisar", icone = "calculator",
         resumo = "Escolha uma análise coerente com a pergunta e o delineamento.",
         texto = "Considere o tipo de resposta, a independência das unidades e os pressupostos; interprete estimativas e incertezas.",
         links = c(pressupostos = "Conferir pressupostos")),
    list(titulo = "Comunicar", icone = "file-lines",
         resumo = "Conte o que foi feito e mostre de onde vêm os resultados.",
         texto = "Organize as análises e os textos no Projeto R, para que outra pessoa consiga compreender e reproduzir o percurso.",
         links = c(comunicacao = "Organizar a comunicação")),
    list(titulo = "Decisões", icone = "scale-balanced",
         resumo = "Conecte o resultado ao contexto e aos seus limites.",
         texto = "Discuta o que a evidência muda no manejo ou na produção e quais dúvidas abrem um novo ciclo de pesquisa.")
  )
}

fluxograma_caminho_pesquisa <- function(raiz, planejar_id, atalhos_ids = list()) {
  etapas <- etapas_caminho_pesquisa()
  # A cor caminha do azul-marinho ao verde-água; a última etapa fica em âmbar.
  cores <- c(grDevices::colorRampPalette(c("#0F3B5F", "#205B72", "#2E7D8F"))(7), "#E89B3C")
  ids <- c(list(planejar = planejar_id), as.list(atalhos_ids))
  total <- length(etapas)
  # Cada linha da grade: coluna do ciclo, caixa, fio e texto.
  linha_passo <- function(i) {
    e <- etapas[[i]]
    posicao <- if (i == 1) "ciclo-inicio" else if (i == total) "ciclo-fim" else "ciclo-meio"
    shiny::tagList(
      shiny::div(class = paste("cp-ciclo cp-ciclo-etapa", posicao)),
      shiny::div(class = "cp-caixa", style = sprintf("background-color:%s;%s", cores[i], if (i == total) "color:#0F3B5F;" else ""),
        shiny::span(class = "cp-num", i), shiny::icon(e$icone), shiny::span(class = "cp-titulo", e$titulo)),
      shiny::div(class = "cp-fio"),
      shiny::div(class = "cp-texto", `data-cp-etapa` = i,
        shiny::div(class = "cp-explicacao",
          shiny::p(class = "cp-resumo", shiny::strong(e$resumo)),
          shiny::p(class = "cp-detalhe", e$texto)),
        if (length(e$links)) shiny::div(class = "cp-acoes", lapply(names(e$links), function(acao) {
          rotulo <- unname(e$links[[acao]])
          if (is.null(ids[[acao]])) return(shiny::span(class = "cp-menu cp-menu-informativo", rotulo))
          shiny::actionLink(ids[[acao]], label = shiny::tagList(rotulo, shiny::icon("arrow-right")),
            class = "cp-menu cp-menu-link", title = paste0("Abrir: ", rotulo))
        })))
    )
  }
  # Numa seta do meio, os rótulos do ciclo e do fio, escritos na vertical.
  linha_seta <- function(rotulos = FALSE) shiny::tagList(
    shiny::div(class = "cp-ciclo ciclo-meio",
      if (rotulos) shiny::span(class = "cp-rotulo cp-rotulo-ciclo", "novo ciclo, nova pergunta")),
    shiny::div(class = "cp-seta", shiny::icon("arrow-down")),
    shiny::div(class = "cp-fio",
      if (rotulos) shiny::span(class = "cp-rotulo cp-rotulo-fio", "a ficha e o Projeto R acompanham você")),
    shiny::div(class = "cp-seta-vazio")
  )
  # Entre planejar e preparar: a coleta de dados, mais apagada que as etapas.
  linha_campo <- shiny::tagList(
    shiny::div(class = "cp-ciclo cp-ciclo-etapa ciclo-meio"),
    shiny::div(class = "cp-campo", shiny::icon("clipboard-list"), " Coleta de dados"),
    shiny::div(class = "cp-fio"),
    shiny::div(class = "cp-texto cp-texto-campo",
      shiny::div(class = "cp-explicacao",
        shiny::p(class = "cp-resumo", shiny::strong("Siga o protocolo e registre as observações.")),
        shiny::p(class = "cp-detalhe", "Use a planilha de coleta para manter códigos, unidades e medidas coerentes no campo, laboratório ou cultivo.")),
      shiny::div(class = "cp-acoes", shiny::span(class = "cp-menu cp-menu-externo", "Fora da Trilha")))
  )
  linhas <- list()
  for (i in seq_len(total)) {
    linhas <- c(linhas, list(linha_passo(i)))
    if (i == 3) linhas <- c(linhas, list(linha_seta(), linha_campo))
    if (i < total) linhas <- c(linhas, list(linha_seta(rotulos = i == 5)))
  }
  estilo <- paste0(
    raiz, " .coleta-caminho-aba { container-type:inline-size; container-name:caminho; zoom:.95; } ",
    raiz, " .cp-cabecalho { margin:0 0 14px; } ",
    raiz, " .cp-sobretitulo { margin:0 0 5px; color:#2e7d8f; font:700 11px/1.3 'Inter',sans-serif; letter-spacing:.12em; text-transform:uppercase; } ",
    raiz, " .coleta-caminho-aba .coleta-bloco-titulo { font:750 clamp(24px,2vw,29px)/1.15 'Outfit',sans-serif; color:#0f3b5f; margin:0 0 7px; } ",
    raiz, " .coleta-bloco-intro { color:#4a5d6c; font-size:15px; line-height:1.45; margin:0; } ",
    raiz, " .cp-mapa { height:auto; overflow:visible; background:linear-gradient(135deg,#f8fbfc,#fff 45%); border:1px solid #c5d8df; border-radius:16px; padding:14px 14px 16px 6px; } ",
    # Tela baixa: rola o painel inteiro, nunca o diagrama isolado.
    ".tab-pane:has(> ", raiz, ") { overflow-y:auto; } ",
    raiz, " .cp-grade { position:relative; display:grid; grid-template-columns:36px minmax(230px,280px) 28px minmax(0,1fr); grid-auto-rows:auto; align-items:stretch; } ",
    raiz, " .cp-caixa { display:flex; align-items:center; gap:9px; min-height:66px; padding:10px 12px; border-radius:11px; background-image:linear-gradient(130deg,#ffffff0d,transparent); box-shadow:0 2px 5px #0f3b5f14; color:white; font-weight:700; font-size:15px; line-height:1.25; } ",
    raiz, " .cp-num { display:inline-flex; align-items:center; justify-content:center; width:28px; height:28px; border-radius:50%; background:#ffffff33; font-size:14px; flex:none; } ",
    raiz, " .cp-seta { height:12px; display:flex; align-items:center; justify-content:center; color:#8caab7; font-size:12px; line-height:12px; padding:0; } ",
    raiz, " .cp-seta svg { width:12px; height:12px; } ",
    raiz, " .cp-campo { min-height:66px; border:1.5px dashed #9bb7c2; border-radius:11px; color:#466371; background:#f1f7f9; font-size:15px; font-weight:650; padding:10px 12px; display:flex; align-items:center; justify-content:center; gap:6px; } ",
    raiz, " .cp-texto { display:grid; grid-template-columns:minmax(0,1fr) auto; align-items:center; gap:14px; min-width:0; min-height:66px; margin-left:5px; padding:8px 13px; border:1px solid #dfe9ed; border-radius:10px; background:#f5f9fb; color:#4a5d6c; line-height:1.4; } ",
    raiz, " .cp-explicacao { min-width:0; } ",
    raiz, " .cp-resumo { margin:0 0 3px; font-size:15px; line-height:1.35; } ",
    raiz, " .cp-resumo strong { color:#0f3b5f; font-weight:700; } ",
    raiz, " .cp-detalhe { margin:0; color:#4a5d6c; font-size:14px; line-height:1.4; } ",
    raiz, " .cp-acoes { display:flex; flex-wrap:wrap; justify-content:flex-end; align-items:center; gap:6px; max-width:310px; } ",
    raiz, " .cp-menu { display:inline-flex; align-items:center; gap:6px; min-height:30px; padding:5px 9px; border:1px solid #a9c8cf; border-radius:8px; background:white; color:#205e6e; font:700 12px/1.2 'Inter',sans-serif; } ",
    raiz, " .cp-menu-externo { color:#536c79; background:#edf3f5; border-color:#ccdce3; } ",
    raiz, " .cp-texto:focus-within { border-color:#86b7c4; background:#eff7f8; } ",
    # A volta do ciclo: linha à esquerda que sai da etapa 8 e entra na etapa 1.
    raiz, " .cp-ciclo { position:relative; } ",
    raiz, " .cp-ciclo::before { content:''; position:absolute; left:11px; border-color:#E89B3C; border-style:solid; border-width:0; } ",
    raiz, " .ciclo-meio::before { top:0; bottom:0; border-left-width:2px; } ",
    raiz, " .ciclo-inicio::before { top:50%; bottom:0; right:4px; border-left-width:2px; border-top-width:2px; border-top-left-radius:12px; } ",
    raiz, " .ciclo-inicio::after { content:''; position:absolute; right:0; top:calc(50% - 5px); border:6px solid transparent; border-left:7px solid #E89B3C; border-right:0; } ",
    raiz, " .ciclo-fim::before { top:0; height:50%; right:4px; border-left-width:2px; border-bottom-width:2px; border-bottom-left-radius:12px; } ",
    raiz, " .cp-rotulo { position:absolute; left:12px; top:50%; z-index:1; transform:translate(-50%,-50%) rotate(-90deg); white-space:nowrap; background:#f8fbfc; padding:0 6px; font-size:11px; } ",
    raiz, " .cp-rotulo-ciclo { color:#c07a25; font-weight:700; } ",
    # O fio da ficha e do Projeto R, fino e pontilhado, ao lado da espinha.
    raiz, " .cp-fio { position:relative; } ",
    raiz, " .cp-fio::before { content:''; position:absolute; left:14px; top:0; bottom:0; border-left:1.5px dotted #62B6B7; } ",
    raiz, " .cp-rotulo-fio { color:#2E7D8F; font-weight:600; } ",
    raiz, " .cp-titulo { min-width:0; white-space:normal; overflow-wrap:normal; } ",
    raiz, " .cp-caixa > .fa { flex:none; } ",
    raiz, " .cp-menu-link { text-decoration:none; transition:background-color .15s,border-color .15s; } ",
    raiz, " .cp-menu-link:hover { background:#e1f0f1; color:#0f3b5f; border-color:#2e7d8f; text-decoration:underline; text-underline-offset:3px; } ",
    raiz, " .cp-menu-link:focus-visible { outline:3px solid #e89b3c; outline-offset:3px; } ",
    "@container caminho (max-width:1050px){", raiz, " .cp-texto { grid-template-columns:1fr; gap:7px; } ", raiz, " .cp-acoes { justify-content:flex-start; max-width:none; } }",
    "@container caminho (max-width:650px){",
    raiz, " .cp-grade { grid-template-columns:26px minmax(0,1fr); } ",
    raiz, " .cp-ciclo { grid-column:1; } ", raiz, " .cp-ciclo-etapa { grid-row:span 2; } ",
    raiz, " .cp-caixa, ", raiz, " .cp-campo, ", raiz, " .cp-texto, ", raiz, " .cp-seta { grid-column:2; } ",
    raiz, " .cp-fio, ", raiz, " .cp-seta-vazio, ", raiz, " .cp-rotulo { display:none; } ",
    raiz, " .cp-texto { margin:5px 0 0; } ", raiz, " .cp-mapa { padding:10px 10px 12px 4px; } ",
    raiz, " .ciclo-inicio::before { top:33px; } ", raiz, " .ciclo-inicio::after { top:28px; } ", raiz, " .ciclo-fim::before { height:33px; } }"
  )
  shiny::div(class = "cp-mapa",
    shiny::tags$style(shiny::HTML(estilo)),
    shiny::div(class = "cp-grade", role = "group",
      `aria-label` = "Fluxograma em oito etapas: pergunta e lacuna, hipótese, planejar, preparar os dados, explorar e visualizar, analisar, comunicar e decisões, com retorno à pergunta.",
      linhas
    )
  )
}

mod_conceitos_coleta_ui <- function(id) {
  ns <- shiny::NS(id)
  raiz <- paste0("#", ns("raiz"))
  acoes <- names(destinos_caminho_pesquisa())
  ids_caminho <- stats::setNames(lapply(acoes, function(acao) ns(paste0("abrir_", acao))), acoes)

  shiny::tagList(
    shiny::div(id = ns("raiz"),
      bslib::navset_tab(id = ns("abas_inicio"), selected = "apresentacao",
        bslib::nav_panel("Apresentação", value = "apresentacao",
          shiny::div(class = "coleta-apresentacao",
            shiny::div(class = "coleta-apresentacao-imagem",
              shiny::div(class = "inicio-percurso-cabecalho",
                shiny::tags$svg(class = "inicio-logo-trilha", viewBox = "175 128 1726 670",
                  role = "img", `aria-label` = "Trilha — Da pesquisa ao relatório, uma só trilha em R.",
                  xmlns = "http://www.w3.org/2000/svg",
                  shiny::tags$image(href = "logo_trilha_sidebar_transparente.webp", width = "2078", height = "757"),
                  shiny::tags$defs(shiny::tags$path(id = ns("inicio-slogan-caminho"),
                    d = "M 255 714 C 400 664 475 650 560 657 C 760 668 915 747 1120 748 C 1370 750 1530 673 1770 652 C 1815 648 1850 649 1900 652")),
                  shiny::tags$text(fill = "#e2eff7", `font-size` = "77", `font-weight` = "500", `font-family` = "Inter, sans-serif", `aria-hidden` = "true",
                    shiny::tags$textPath(href = paste0("#", ns("inicio-slogan-caminho")), startOffset = "25",
                      "Da pesquisa ao relatório, uma só trilha em R."))),
                shiny::span(class = "inicio-etapas-selo", "8 etapas conectadas")),
              shiny::p(class = "inicio-percurso-intro", style = "font-weight:700;",
                "Do planejamento à comunicação, cada etapa prepara a próxima."),
              shiny::tags$figure(class = "inicio-percurso",
                shiny::tags$img(src = "percurso-pesquisa-sem-marca.svg", alt = "Percurso da Trilha: planejamento da pesquisa, coleta, importação, preparação, exploração, análises estatísticas, projeto R e relatório."),
                shiny::tags$figcaption("A coleta acontece no campo ou no laboratório. Na Trilha, você conecta o planejamento aos dados e aos resultados."))
            ),
            shiny::div(class = "coleta-boas-vindas",
              shiny::div(class = "inicio-mensagem",
              shiny::p(class = "inicio-sobretitulo", "BEM-VINDO À TRILHA"),
              shiny::h1("Da pergunta ao relatório,", shiny::tags$br(), "uma só trilha ", shiny::span("em R.")),
              shiny::p(class = "inicio-intro", "Planeje a coleta, entenda os dados e desenvolva suas análises em um só ambiente, com o apoio da ", shiny::strong("linguagem R."))),
              shiny::tags$ul(class = "inicio-pilares",
                shiny::tags$li(
                  shiny::span(class = "inicio-pilar-icone", `aria-hidden` = "true", shiny::icon("compass-drafting")),
                  shiny::div(shiny::h2("Planeje com clareza"),
                    shiny::p("Conecte a ", shiny::strong("pergunta da pesquisa"), " ao delineamento, às unidades amostrais e às medidas que serão coletadas."))),
                shiny::tags$li(
                  shiny::span(class = "inicio-pilar-icone", `aria-hidden` = "true", shiny::icon("chart-column")),
                  shiny::div(shiny::h2("Trabalhe com os dados"),
                    shiny::p(shiny::strong("Prepare, visualize e analise"), " os dados, compreendendo o propósito de cada escolha e o que os resultados revelam."))),
                shiny::tags$li(
                  shiny::span(class = "inicio-pilar-icone", `aria-hidden` = "true", shiny::icon("file-lines")),
                  shiny::div(shiny::h2("Organize e comunique"),
                    shiny::p("Reúna ", shiny::strong("dados, scripts e resultados"), " em um projeto R e continue no RStudio para concluir seu relatório.")))),
              shiny::div(class = "inicio-proximos-passos",
                shiny::div(class = "inicio-acoes",
                  shiny::actionLink(ns("iniciar_planejamento"), class = "inicio-acao inicio-acao-principal",
                    label = shiny::tagList("Começar a planejar", shiny::icon("arrow-right"))),
                  shiny::actionLink(ns("conhecer_caminho"), class = "inicio-acao inicio-acao-secundaria",
                    label = shiny::tagList("Conhecer o caminho", shiny::icon("route")))),
                shiny::p(class = "inicio-origem", "Nascida do ensino de estatística aplicada à pesca e à aquicultura, a Trilha integra o ", shiny::strong("ecossistema EAPA"), " e aproxima conceitos, dados e prática da pesquisa."))
            )
          )
        ),
        bslib::nav_panel("Caminho da Pesquisa", value = "caminho_pesquisa",
          shiny::div(class = "coleta-caminho-aba",
            shiny::div(class = "coleta-bloco",
              shiny::div(class = "cp-cabecalho",
                shiny::p(class = "cp-sobretitulo", "Caminho da Pesquisa"),
                shiny::h2(class = "coleta-bloco-titulo", "Da pergunta às decisões"),
                shiny::p(class = "coleta-bloco-intro", "Planeje antes de coletar, cuide dos dados e conecte os resultados à sua pergunta. Os atalhos levam às ferramentas usadas em cada etapa.")),
              fluxograma_caminho_pesquisa(raiz, ns("abrir_planejamento"), ids_caminho)
            )
          )
        ),
        bslib::nav_panel("Escolha do delineamento", value = "conceitos",
          mod_escolha_delineamento_ui(ns("escolha")))
      ),
      shiny::tags$style(shiny::HTML(paste0(
        raiz, " .coleta-apresentacao { container-type:inline-size; container-name:apresentacao; display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:clamp(24px,2.4vw,40px); align-items:stretch; margin-top:16px; padding:24px; background:#fff; border:1px solid #cbdfe6; border-radius:18px; box-shadow:0 4px 18px #0f3b5f06; } ",
        raiz, " .coleta-apresentacao-imagem { display:flex; flex-direction:column; min-width:0; padding:22px; border:1px solid #d4e6e9; border-radius:14px; background:linear-gradient(145deg,#f0f8f8,#fafcfd 65%); } ",
        raiz, " .inicio-percurso-cabecalho { display:flex; align-items:center; justify-content:space-between; gap:12px; margin-bottom:10px; font-size:24px; } ",
        raiz, " .inicio-etapas-selo { padding:5px 11px; border:1px solid #c9e1e3; border-radius:20px; color:#286e7c; background:#fff; font-size:12px; font-weight:600; white-space:nowrap; } ",
        raiz, " .inicio-percurso-intro { color:#506876; font-size:15px; line-height:1.5; margin:0 0 16px; text-align:left; } ",
        raiz, " .inicio-percurso { flex:1; display:flex; flex-direction:column; justify-content:center; gap:16px; margin:0; min-width:0; } ",
        raiz, " .inicio-percurso img { display:block; width:100%; max-width:820px; height:auto; max-height:min(650px,calc(100vh - 300px)); margin:auto; object-fit:contain; } ",
        raiz, " .inicio-percurso figcaption { border-top:1px solid #d4e6e9; padding-top:12px; color:#526c79; font-size:13px; line-height:1.5; margin-top:auto; } ",
        raiz, " .coleta-boas-vindas { min-width:0; container-type:inline-size; display:flex; flex-direction:column; justify-content:center; gap:24px; padding:22px; border:1px solid #b8d9ce; border-radius:14px; background:#edf7f3; } ",
        raiz, " .coleta-apresentacao h1 { font-family:'Outfit',sans-serif; font-size:clamp(28px,4.6cqi,38px); line-height:1.16; font-weight:750; letter-spacing:-.025em; margin:0 0 14px; color:#0F3B5F; } ",
        raiz, " .coleta-apresentacao h1 span { color:#2E7D8F; } ",
        raiz, " .coleta-apresentacao .inicio-sobretitulo { color:#2E7D8F; font-size:12px; letter-spacing:.14em; font-weight:700; margin:0 0 10px; } ",
        raiz, " .inicio-intro { font-size:18px; line-height:1.55; color:#4d6574; margin:0; } ",
        raiz, " .inicio-pilares { display:flex; flex-direction:column; gap:12px; list-style:none; padding:0; margin:0; } ",
        raiz, " .inicio-pilares li { display:flex; align-items:flex-start; gap:14px; padding:14px; margin:0; border:1px solid #dbe8ed; border-radius:12px; background:#f8fbfc; } ",
        raiz, " .inicio-pilar-icone { display:flex; align-items:center; justify-content:center; flex:0 0 42px; height:42px; border:1px solid #cce4e5; border-radius:12px; background:#ecf6f6; color:#2E7D8F; font-size:19px; } ",
        raiz, " .inicio-pilares li:last-child .inicio-pilar-icone { color:#99651d; background:#fff6e8; border-color:#f1ddbb; } ",
        raiz, " .inicio-pilares h2 { font-family:'Outfit',sans-serif; font-size:21px; font-weight:700; color:#0F3B5F; margin:0 0 4px; line-height:1.25; } ",
        raiz, " .inicio-pilares p { color:#4d6574; font-size:16px; line-height:1.5; margin:0; } ",
        raiz, " .coleta-apresentacao strong { font-weight:650; color:#0F3B5F; } ",
        raiz, " .inicio-acoes { display:flex; flex-wrap:wrap; gap:12px; margin-bottom:18px; } ",
        raiz, " .inicio-acao { display:inline-flex; align-items:center; justify-content:center; gap:12px; padding:12px 18px; min-height:46px; border:1px solid #bed7df; border-radius:10px; color:#0F3B5F; background:#fff; font-size:15px; font-weight:600; text-decoration:none; transition:background .15s,border-color .15s; } ",
        raiz, " .inicio-acao-principal { background:#0F3B5F; border-color:#0F3B5F; color:#fff; box-shadow:0 3px 8px #0f3b5f18; } ",
        raiz, " .inicio-acao:hover { background:#eef6f8; color:#0F3B5F; border-color:#2E7D8F; text-decoration:none; } ",
        raiz, " .inicio-acao-principal:hover { background:#20576f; border-color:#20576f; color:#fff; } ",
        raiz, " .inicio-acao:focus-visible { outline:3px solid #e5a23b; outline-offset:3px; } ",
        raiz, " .inicio-origem { font-size:13px; line-height:1.55; color:#607582; border-top:1px solid #d9e6eb; padding-top:14px; margin:0; } ",
        raiz, " .inicio-logo-trilha { display:block; flex:0 0 auto; width:120px; max-width:100%; height:auto; aspect-ratio:1726 / 670; box-sizing:content-box; padding:8px 10px; border-radius:8px; background:#0F3B5F; } ",
        raiz, " .coleta-conceitos-aba, ", raiz, " .coleta-caminho-aba { padding-top:16px; } ",
        "@container apresentacao (max-width:1050px){", raiz, " .coleta-apresentacao-imagem { grid-column:1/-1; grid-row:2; } ", raiz, " .coleta-boas-vindas { grid-column:1/-1; grid-row:1; } ", raiz, " .inicio-percurso img { max-height:600px; } }",
        "@media(max-width:600px){", raiz, " .coleta-apresentacao { padding:16px; gap:24px; border-radius:12px; } ", raiz, " .coleta-apresentacao-imagem { padding:16px; } ", raiz, " .inicio-acoes { flex-direction:column; } ", raiz, " .inicio-percurso-cabecalho { flex-wrap:wrap; } }"
      )))
    )
  )
}

mod_conceitos_coleta_server <- function(id, on_abrir = NULL) {
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observeEvent(input$iniciar_planejamento, {
      bslib::nav_select("abas_inicio", selected = "conceitos", session = session)
    })
    shiny::observeEvent(input$conhecer_caminho, {
      bslib::nav_select("abas_inicio", selected = "caminho_pesquisa", session = session)
    })
    shiny::observeEvent(input$abrir_planejamento, {
      bslib::nav_select("abas_inicio", selected = "conceitos", session = session)
    })
    destinos <- destinos_caminho_pesquisa()
    for (acao in names(destinos)) local({
      entrada <- paste0("abrir_", acao)
      alvo <- unname(destinos[[acao]])
      shiny::observeEvent(input[[entrada]], {
        if (is.function(on_abrir)) on_abrir(alvo)
      }, ignoreInit = TRUE)
    })
    mod_escolha_delineamento_server("escolha", on_abrir = on_abrir)
  })
}
