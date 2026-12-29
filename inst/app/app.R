# IDE_R - Aplicativo Principal Shiny
library(shiny)
library(bslib)
library(ggplot2)
library(DT)
library(readxl)

# Aumenta limite de upload para 50 MB
options(shiny.maxRequestSize = 50 * 1024^2)

# ---- Motor compartilhado (carregar ANTES dos modulos) ----------------------
# Alguns modulos (ex.: mod_exploracao_visual.R) chamam funcoes do motor, como
# cores_ocean(), ja no momento em que sao lidos por source(). Por isso o motor
# precisa estar disponivel aqui, antes do primeiro source() de modulo; caso
# contrario o app falha com "nao foi possivel encontrar a funcao cores_ocean".
if (file.exists(file.path("..", "..", "R", "descrevendo_dados.R"))) {
  # Modo desenvolvimento: runApp("inst/app") a partir da raiz do pacote.
  source(file.path("..", "..", "R", "descrevendo_dados.R"), encoding = "UTF-8")
  source(file.path("..", "..", "R", "escalas_amostrais.R"), encoding = "UTF-8")
  source(file.path("..", "..", "R", "impacto_areas.R"), encoding = "UTF-8")
} else {
  # Modo pacote instalado: traz as funcoes internas direto do namespace trilha.
  funcoes_motor <- c(
    "descricao_catalogo", "descricao_tipo", "exploracao_tipo_variavel",
    "trilha_codigo_descricao", "trilha_descricao", "cores_ocean", "tema_ocean",
    "aplicar_faceta_ocean", "desenhar_distribuicao", "desenhar_barras_ocean",
    "desenhar_caixa_ocean", "desenhar_dispersao_ocean", "resumir_continuas",
    "tabela_frequencia_exploratoria", "exploracao_tipos", "exploracao_base_visual",
    "exploracao_cores", "exploracao_grupo", "exploracao_retratos", "exploracao_mapa_ausentes", "exploracao_saude", "exploracao_normalidade_grupos",
    "escalas_amostrais", "nota_escalas_amostrais", "escala_do_grupo", "escala_grupo_movel",
    "escala_n_controles", "escala_aviso_controle", "escalas_linhas_ficha", "escalas_texto_metodo",
    "escalas_tabela_html", "desenhar_escalas_impacto",
    "impacto_inteiro", "impacto_ajustar_sitios", "impacto_plano_novo", "impacto_plano_legado", "impacto_plano_da_ficha",
    "impacto_editar_area", "impacto_adicionar_area", "impacto_remover_area", "impacto_areas_ativas",
    "impacto_sitios_ativos", "impacto_calendario_areas", "impacto_registros_coleta", "impacto_resumo_areas",
    "desenhar_areas_impacto_svg",
    "impacto_ba_coleta", "impacto_ba_svg", "impacto_ba_unidades", "impacto_escrever_word_ba",
    "impacto_esquema_editavel_svg", "impacto_quantidade_locais", "impacto_subamostras_sitio"
  )
  ns_trilha <- asNamespace("trilha")
  ausentes_motor <- funcoes_motor[!vapply(
    funcoes_motor, exists, logical(1), envir = ns_trilha, inherits = FALSE
  )]
  if (length(ausentes_motor)) {
    stop(
      "O aplicativo e o pacote trilha carregado nesta sessão estão incompatíveis. ",
      "Após atualizar o pacote, reinicie o R (no RStudio: Session > Restart R ou Ctrl+Shift+F10) ",
      "e execute trilha::run_app(launch.browser = TRUE) novamente. ",
      "Se o erro persistir numa sessão nova, reinstale o pacote. ",
      "Funções ausentes: ", paste(ausentes_motor, collapse = ", "),
      call. = FALSE
    )
  }
  for (nome in funcoes_motor) {
    assign(nome, getFromNamespace(nome, "trilha"), envir = globalenv())
  }
}

# Carrega os módulos de análise
source("modules/paineis_sob_demanda.R", encoding = "UTF-8")
source("modules/utils_export.R", encoding = "UTF-8")
source("modules/mod_regression.R", encoding = "UTF-8")
source("modules/mod_regressao_contagem.R", encoding = "UTF-8")
source("modules/mod_model_discovery.R", encoding = "UTF-8")
source("modules/mod_curva.R", encoding = "UTF-8")
source("modules/mod_parametric.R", encoding = "UTF-8")
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_sampling.R", encoding = "UTF-8")
source("modules/mod_anova.R", encoding = "UTF-8")
source("modules/mod_anova_mista.R", encoding = "UTF-8")
source("modules/mod_parcelas.R", encoding = "UTF-8")
source("modules/mod_anova_dois_fatores.R", encoding = "UTF-8")
source("modules/mod_pca.R", encoding = "UTF-8")
source("modules/escolhas_distancia.R", encoding = "UTF-8")
source("modules/mod_agrupamentos.R", encoding = "UTF-8")
source("modules/mod_escalonamentos.R", encoding = "UTF-8")
source("modules/mod_permanova.R", encoding = "UTF-8")
source("modules/mod_regressao_multipla.R", encoding = "UTF-8")
source("modules/mod_superficie.R", encoding = "UTF-8")
source("modules/mod_doses.R", encoding = "UTF-8")
source("modules/mod_tendencia.R", encoding = "UTF-8")
source("modules/mod_experimental_design.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
# Este R local falha ao converter alguns arquivos UTF-8 quando o argumento
# encoding é forçado. A limpeza global de codificação permanece separada.
source("modules/registro_variantes.R", encoding = "UTF-8")
source("modules/mod_planejamento_observacional.R")
source("modules/mod_n_poder.R", encoding = "UTF-8")
source("modules/mod_monitoramento.R", encoding = "UTF-8")
source("modules/mod_conceitos_coleta.R", encoding = "UTF-8")
source("modules/mod_nonparametric.R", encoding = "UTF-8")
source("modules/mod_qui_quadrado.R", encoding = "UTF-8")
source("modules/mod_viz_extra.R", encoding = "UTF-8")
source("modules/mod_exploracao_visual.R", encoding = "UTF-8")
source("modules/mod_mapa.R", encoding = "UTF-8")
source("modules/mod_mapa_pontos.R", encoding = "UTF-8")
source("modules/importacao_conferencia.R", encoding = "UTF-8")
source("modules/mod_arrumar.R", encoding = "UTF-8")
source("modules/mod_organizar_variaveis.R", encoding = "UTF-8")
source("modules/mod_calcular.R", encoding = "UTF-8")
source("modules/mod_agrupar_sumarizar.R", encoding = "UTF-8")
source("modules/registro_tratamentos.R", encoding = "UTF-8")
source("modules/registro_bases.R", encoding = "UTF-8")
source("modules/mod_seletor_base_analise.R", encoding = "UTF-8")
source("modules/registro_execucoes.R", encoding = "UTF-8")
source("modules/registro_comunicacao.R", encoding = "UTF-8")
source("modules/exportacao_comunicacao.R", encoding = "UTF-8")
source("modules/exportacao_r_comum.R", encoding = "UTF-8")
source("modules/exportacao_varias.R", encoding = "UTF-8")
source("modules/clara_tela.R", encoding = "UTF-8")
source("modules/mod_registrar_execucao.R", encoding = "UTF-8")
source("modules/mod_execucao_explicita.R", encoding = "UTF-8")
source("modules/mod_tratar.R", encoding = "UTF-8")
source("modules/mod_preparar_compartilhada.R", encoding = "UTF-8")
source("modules/mod_bases_derivadas.R", encoding = "UTF-8")
source("modules/mod_comunicacao.R", encoding = "UTF-8")
source("modules/mod_correlacao.R", encoding = "UTF-8")
source("modules/mod_descritiva.R", encoding = "UTF-8")
source("modules/mod_laboratorio.R", encoding = "UTF-8")
source("modules/mod_lab_tlc.R", encoding = "UTF-8")
source("modules/mod_lab_anova.R", encoding = "UTF-8")
source("modules/mod_lab_teste_t.R", encoding = "UTF-8")
source("modules/mod_lab_modelo_linear.R", encoding = "UTF-8")
source("modules/mod_ancova.R", encoding = "UTF-8")
source("modules/mod_logistica.R", encoding = "UTF-8")
source("modules/mod_descrevendo_dados.R", encoding = "UTF-8")
source("modules/mod_proporcoes.R", encoding = "UTF-8")
source("modules/mod_proporcoes_referencia.R", encoding = "UTF-8")
source("modules/mod_variancias.R", encoding = "UTF-8")
source("modules/mod_repetidas.R", encoding = "UTF-8")
source("modules/mod_ajuda.R", encoding = "UTF-8")
# Parqueados para a v2 (fora do escopo v1 do menu Mapas — ver mapas.md / BACKLOG):
# source("modules/mod_mapa_densidade.R") # densidade/heatmap de ocorrências
# source("modules/mod_mapa_raster.R")    # raster ambiental isolado

# Funções auxiliares para tipagem de colunas
detect_col_type <- function(col) {
  if (is.factor(col)) return("factor")
  if (is.logical(col)) return("logical")
  if (inherits(col, "Date") || inherits(col, "POSIXt")) return("Date")
  if (is.integer(col)) return("integer")
  if (is.numeric(col)) return("numeric")
  return("character")
}

# ---- Resumo dos Dados (aba do Carregamento) ---------------------------------
# Em vez do summary() cru, a aba mostra uma linha por variável, como o glimpse()
# do R: classe, tipo estatístico, ausentes, valores distintos e os primeiros
# valores. Clicar numa linha abre a distribuição daquela variável.

# Número curto em português (vírgula decimal, ponto de milhar).
resumo_num <- function(x, digitos = 4, milhar = TRUE) {
  if (length(x) == 0 || is.na(x)) return("—")
  # Ponto de milhar só a partir de 10 mil: assim um ano (2007) não vira "2.007".
  format(signif(x, digitos), big.mark = if (milhar && abs(x) >= 1e4) "." else "", decimal.mark = ",",
         scientific = FALSE, trim = TRUE)
}

# Abreviação da classe, igual à que o glimpse() imprime.
resumo_classe <- function(x) {
  if (is.ordered(x)) return("<ord>")
  if (is.factor(x)) return("<fct>")
  if (is.logical(x)) return("<lgl>")
  if (inherits(x, "POSIXt")) return("<dttm>")
  if (inherits(x, "Date")) return("<date>")
  if (is.integer(x)) return("<int>")
  if (is.numeric(x)) return("<dbl>")
  if (is.character(x)) return("<chr>")
  paste0("<", class(x)[1], ">")
}

# Tabela "glimpse" do conjunto: uma linha por variável.
resumo_glimpse <- function(df) {
  n <- nrow(df)
  linhas <- lapply(names(df), function(nome) {
    x <- df[[nome]]
    na <- sum(is.na(x))
    validos <- x[!is.na(x)]
    tipo <- exploracao_tipo_variavel(x, nome)
    # Nas categóricas mostramos os rótulos distintos, incluindo anos quando
    # sua leitura é ordinal; nas demais, os seis primeiros valores válidos.
    categorica <- startsWith(tipo, "Categórica")
    primeiros <- if (categorica) unique(validos) else utils::head(validos, 6)
    primeiros <- if (is.numeric(primeiros)) {
      vapply(primeiros, resumo_num, character(1), milhar = FALSE)
    } else as.character(primeiros)
    # Ponto e vírgula entre valores: a vírgula já é o separador decimal.
    amostra <- paste(primeiros, collapse = "; ")
    if (nchar(amostra) > 60) amostra <- paste0(substr(amostra, 1, 57), "...")
    data.frame(
      `Variável` = nome,
      Classe = resumo_classe(x),
      `Tipo estatístico` = tipo,
      `Válidos` = n - na,
      Ausentes = if (na == 0) "0" else sprintf("%d (%s%%)", na, resumo_num(round(100 * na / n, 1))),
      Distintos = length(unique(validos)),
      `Valores iniciais` = amostra,
      check.names = FALSE, stringsAsFactors = FALSE
    )
  })
  do.call(rbind, linhas)
}

# Conjuntos de exemplo da ClaRa. O catálogo diz de onde vem cada um: da própria ClaRa ou de um
# pacote de fora (FSAdata, MASS), que a ClaRa lê na hora. O seletor tem dois passos: a origem
# (ClaRa ou Outros pacotes) e, dentro dela, o conjunto.
clara_catalogo <- tryCatch({
  e <- new.env(parent = emptyenv())
  utils::data("catalogo_dados", package = "clara", envir = e)
  cg <- e$catalogo_dados
  for (v in c("nome", "rotulo", "titulo", "fonte_dados")) cg[[v]] <- enc2utf8(as.character(cg[[v]]))
  cg
}, error = function(err) NULL)

# Nomes dos conjuntos de uma origem ("clara" ou "outros"), com o rótulo à frente do nome.
clara_conjuntos <- function(origem) {
  if (is.null(clara_catalogo)) return(character(0))
  cg <- clara_catalogo
  if (identical(origem, "clara")) {
    cg <- cg[cg$fonte_dados == "clara", , drop = FALSE]
    rotulos <- paste0(cg$nome, " \u2014 ", cg$rotulo)
  } else if (identical(origem, "outros")) {
    cg <- cg[cg$fonte_dados != "clara", , drop = FALSE]
    rotulos <- paste0(cg$nome, " (", cg$fonte_dados, ")")
  } else {
    return(character(0))
  }
  ordem <- order(cg$nome)
  stats::setNames(cg$nome[ordem], rotulos[ordem])
}
clara_titulos <- if (is.null(clara_catalogo)) character(0) else
  stats::setNames(clara_catalogo$titulo, clara_catalogo$nome)
# Conjuntos oferecidos em cada origem.
exemplos_escolhas <- function(origem) clara_conjuntos(origem)
exemplos_origem_inicial <- "clara"

# Cartão simples para itens do menu Mapear e analisar que ainda estão em preparação.
# Ele guarda o lugar do item no menu e explica ao aluno a pergunta que o item responde.
mapas_em_preparacao <- function(titulo, pergunta, texto) {
  # Um único cartão centralizado, com largura confortável de leitura.
  div(
    style = "max-width: 760px; margin: 30px auto;",
    card(
      # Cabeçalho com o nome do item.
      card_header(titulo),
      card_body(
        # A pergunta de pesquisa que o item vai responder, em destaque.
        tags$p(tags$b("Pergunta: "), pergunta),
        # O que o item fará quando estiver pronto.
        tags$p(texto),
        # Aviso de que o item ainda não está disponível.
        div(class = "alert alert-info py-2 mb-0", icon("screwdriver-wrench"), " Em preparação.")
      )
    )
  )
}

# Itens fora do menu até a 1.1 (decisão do professor, 28/12/2026): o menu só mostra o
# que funciona. Quando um ficar pronto, ele volta ao menu Mapear e analisar.
mapas_itens_guardados <- function() list(
  nav_panel(
    title = "Densidade de ocorrências",
    icon = icon("fire"),
    mapas_em_preparacao(
      "Densidade de ocorrências",
      "Onde se concentram os registros de ocorrência ou de captura?",
      "Mostra as áreas com mais registros quando há muitos pontos. A concentração também reflete onde houve mais esforço de coleta, então a leitura deve considerar o esforço. O módulo já existe (mod_mapa_densidade.R) e será ligado aqui."
    )
  ),
  nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Analisando o espaço")),
  nav_panel(
    title = "Dependência espacial",
    icon = icon("circle-nodes"),
    mapas_em_preparacao(
      "Dependência espacial",
      "Pontos vizinhos se parecem? Posso tratar as observações como independentes?",
      "Calcula o índice de Moran, com teste por permutação, e mostra o variograma empírico. Se os vizinhos se parecem, tratar os pontos como independentes subestima a variação, o que é uma forma de pseudorreplicação."
    )
  ),
  nav_panel(
    title = "Ambiente nos pontos",
    icon = icon("temperature-half"),
    mapas_em_preparacao(
      "Ambiente nos pontos",
      "O ambiente (temperatura, clorofila, profundidade) ajuda a explicar a variação?",
      "Coloca a camada ambiental como contexto dos pontos de coleta e extrai o valor em cada estação, criando uma coluna nova para uma análise seguinte (regressão ou ANOVA). Aproveitará o módulo mod_mapa_raster.R."
    )
  )
)

# O mesmo cartão serve a qualquer item de menu ainda em preparação.
em_preparacao <- mapas_em_preparacao

# A Font Awesome Free 6.5.2 não tem dispersão com reta nem curva sem alças.
# Dois glifos sólidos complementam a família, com o mesmo espaço e peso visual.
# O invólucro <i> mantém o contrato da navbar e da cópia de ícones do flyout.
icone_regressao_menu <- function(curva = FALSE) {
  tags$i(class = paste("trilha-icone-grafico", if (curva) "cor-menu-naolineares" else "cor-menu-lineares"),
    `aria-hidden` = "true",
    tags$svg(viewBox = "0 0 24 24", xmlns = "http://www.w3.org/2000/svg", focusable = "false",
      fill = "currentColor",
      tags$path(d = "M2 3h2v17h18v2H2z"),
      if (curva) tags$path(d = "M5 17.9C11 17.9 11.5 6.9 21 6.1L20.8 3.9C9.5 4.9 9 15.7 5 15.7Z")
      else tagList(
        tags$path(d = "M5.3 15.1 18.3 5.1 19.7 6.9 6.7 16.9Z"),
        tags$circle(cx = 6, cy = 16, r = 1.8),
        tags$circle(cx = 10.3, cy = 12.7, r = 1.8),
        tags$circle(cx = 14.7, cy = 9.3, r = 1.8),
        tags$circle(cx = 19, cy = 6, r = 1.8))))
}

# Interface do Usuário (UI)
ui <- page_navbar(
  id = "main_navbar",
  window_title = "Trilha",
  title = div(
    class = "trilha-marca",
    # Enquadra só as margens transparentes; os pixels da marca são preservados.
    tags$svg(
      class = "trilha-marca-logo", viewBox = "175 128 1726 670",
      role = "img", `aria-label` = "Trilha — Da pesquisa ao relatório, uma só trilha em R.",
      xmlns = "http://www.w3.org/2000/svg",
      tags$image(href = "logo_trilha_sidebar_transparente.webp", width = "2078", height = "757"),
      tags$defs(tags$path(
        id = "trilha-slogan-caminho",
        d = "M 255 714 C 400 664 475 650 560 657 C 760 668 915 747 1120 748 C 1370 750 1530 673 1770 652 C 1815 648 1850 649 1900 652"
      )),
      tags$text(class = "trilha-marca-slogan", `aria-hidden` = "true",
        tags$textPath(href = "#trilha-slogan-caminho", startOffset = "25", `text-anchor` = "start",
                      "Da pesquisa ao relatório, uma só trilha em R."))
    ),
    tags$hr(class = "trilha-marca-divisor", `aria-hidden` = "true")
  ),
  theme = bs_theme(
    version = 5,
    bootswatch = "cerulean", # Tema científico limpo
    primary = "#0d6efd",
    secondary = "#6c757d"
  ),
  header = tagList(
    tags$button(
      id = "trilha-toggle-sidebar", type = "button", class = "trilha-toggle",
      `aria-controls` = "main_navbar", `aria-expanded` = "true",
      `aria-label` = "Recolher barra lateral", icon("bars")
    ),
    tags$head(
    tags$link(rel = "stylesheet", href = "layout-sidebar.css?v=23"),
    tags$script(src = "layout-sidebar.js?v=12", defer = NA),
    tags$script(src = "paineis-sob-demanda.js?v=2", defer = NA),
    tags$script(src = "abas-sem-repetir.js?v=2", defer = NA),
    tags$script(src = "ordem-categorias.js?v=1", defer = NA),
    # Ao cancelar a troca de conjunto, o campo do arquivo volta ao nome anterior.
    # Esvaziar o campo permite escolher de novo o mesmo arquivo depois.
    tags$script(HTML("$(document).on('shiny:connected', function() {
      Shiny.addCustomMessageHandler('trilha-restaurar-arquivo', function(m) {
        var campo = document.getElementById('file_upload');
        if (campo) {
          campo.value = '';
          $(campo).closest('.input-group').find('input[type=text]').val(m.nome);
          $('#file_upload_progress').css('visibility', 'hidden');
        }
        setTimeout(function() { Shiny.setInputValue('troca_restaurada', m.vez); }, 1500);
      });
    });")),
    tags$link(rel = "stylesheet", href = "https://fonts.googleapis.com/css2?family=Outfit:wght@400;600;700;800&family=Inter:wght@400;500;600&display=swap"),
    tags$style(HTML("
      /* O Shiny escreve 'Upload complete', em inglês: fica só a barra. */
      .shiny-file-input-progress .progress-bar { font-size: 0; }
      /* Nas janelas, os botões secundários ficam claros: cinza-escuro não deixa ler. */
      .modal-footer .btn-default:not(.btn-primary):not(.btn-danger):not(.btn-success) { background: #fff; background-image: none; border-color: #9abec8; color: #0F3B5F; }
      .modal-footer .btn-default.btn-outline-danger { border-color: #c0392b !important; color: #b02a1c !important; }
      .modal-footer .btn-default:not(.btn-primary):not(.btn-danger):not(.btn-success):hover { background: #edf5f7; }
      /* Botões de contorno nas telas: letra escura em fundo branco. */
      .btn-default.btn-outline-primary { background: #fff none; border: 1px solid #2E7D8F; color: #0F3B5F; }
      .btn-default.btn-outline-primary:hover, .btn-default.btn-outline-primary:focus { background: #edf5f7 none; color: #0F3B5F; }
      body {
        font-family: 'Inter', sans-serif !important;
        background-color: #f8f9fa;
      }
      .card {
        border-radius: 12px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.03);
        border: 1px solid rgba(0,0,0,0.05);
      }
      .card-header {
        font-family: 'Outfit', sans-serif !important;
        font-weight: 700;
        letter-spacing: -0.2px;
      }
      .btn {
        border-radius: 8px;
        font-weight: 500;
        transition: all 0.2s ease;
      }
      .btn:hover {
        transform: translateY(-1px);
        box-shadow: 0 4px 8px rgba(0,0,0,0.1);
      }
      /* Botões utilitários/secundários no tema Ocean:
         troca o cinza de baixo contraste por um verde-água suave e legível.
         Fundo seafoam claro + texto NAVY; hover em TEAL sólido com texto branco. */
      .btn-outline-secondary {
        background-color: #E6F2F1 !important;
        color: #0F3B5F !important;
        border-color: #A9D2D4 !important;
        font-weight: 600 !important;
      }
      .btn-outline-secondary:hover,
      .btn-outline-secondary:focus,
      .btn-outline-secondary:active {
        background-color: #2E7D8F !important;
        color: #ffffff !important;
        border-color: #2E7D8F !important;
      }
      .btn-outline-secondary:hover .fa,
      .btn-outline-secondary:hover svg { color: #ffffff !important; }

      /* REFINAMENTO DE DENSIDADE E COMPACTAÇÃO VISUAL */
      /* 1. Compactação de Cards (Painel Lateral e Central) */
      .card-body {
        padding: 10px 12px !important;
      }
      .card-header {
        padding: 8px 12px !important;
      }
      /* Painéis de resultado (navset_card_tab com título): o título abre a
         primeira linha do cabeçalho e as abas ocupam a segunda linha inteiras,
         em vez de dividirem a linha com o título e se espremerem em coluna.
         row-gap de 4px = metade dos 8px de padding-top que ficavam acima
         das abas (medido no navegador antes da mudança). */
      .bslib-card .card-header.bslib-navs-card-title {
        flex-direction: column;
        align-items: stretch;
        justify-content: flex-start;
        row-gap: 4px;
      }
      /* Linha companheira da regra acima: o bslib empurra as abas para a
         direita com margin-left:auto; sem zerá-lo, a barra de abas da 2ª
         linha fica com a largura do conteúdo, em vez de inteira. */
      .bslib-card .card-header.bslib-navs-card-title > .nav {
        margin-left: 0;
      }
      
      /* 2. Compactação de Form Groups, Inputs e Controles */
      .form-group, .shiny-input-container {
        margin-bottom: 8px !important;
      }
      .control-label {
        margin-bottom: 3px !important;
        font-size: 0.83rem !important;
        font-weight: 600;
        color: #495057;
      }
      .form-check {
        margin-bottom: 4px !important;
        font-size: 0.83rem !important;
      }
      .form-control, .form-select, .selectize-input {
        padding: 4px 8px !important;
        font-size: 0.83rem !important;
        height: auto !important;
        min-height: 0 !important;
      }
      .selectize-control {
        margin-bottom: 6px !important;
      }
      /* Garante área de digitação utilizável na busca do selectize */
      .selectize-input {
        min-height: 1.7rem !important;
      }
      .selectize-input input {
        font-size: 0.83rem !important;
      }
      /* O seletor de Base utilizada precisa escapar do cartão e acomodar
         nomes amigáveis/objetos R longos sem esconder as opções. */
      .trilha-seletor-base,
      .trilha-seletor-base > .card-body,
      .trilha-seletor-base .row {
        overflow: visible !important;
      }
      .trilha-seletor-base {
        position: relative !important;
        z-index: 30 !important;
      }
      .trilha-seletor-base .selectize-control {
        position: relative !important;
        z-index: 31 !important;
      }
      .trilha-seletor-base .selectize-dropdown {
        width: max-content !important;
        min-width: 100% !important;
        max-width: min(92vw, 64rem) !important;
        z-index: 2000 !important;
      }
      .trilha-seletor-base .selectize-dropdown .option {
        white-space: normal !important;
        overflow-wrap: anywhere;
        line-height: 1.25;
        padding-top: 7px !important;
        padding-bottom: 7px !important;
      }
      .trilha-seletor-base .alert {
        margin-top: 0 !important;
      }
      /* Em Explorando os Dados, a base cabe numa faixa curta acima da pergunta. */
      .trilha-seletor-base-compact {
        display: flex;
        align-items: center;
        gap: 8px;
        margin: 0 0 4px;
        padding: 0 2px;
      }
      .trilha-seletor-base-compact > label {
        flex: 0 0 auto;
        margin: 0;
        font-size: 0.78rem;
        font-weight: 600;
        color: #495057;
      }
      .trilha-seletor-base-compact-input {
        width: min(30rem, 62vw);
      }
      .trilha-seletor-base-compact-input .shiny-input-container,
      .trilha-seletor-base-compact-input .selectize-control {
        margin: 0 !important;
      }
      .trilha-seletor-base-compact-input .selectize-input {
        min-height: 1.55rem !important;
        padding: 2px 7px !important;
      }
      /* Em telas estreitas, o seletor continua legível sem criar rolagem lateral. */
      @media (max-width: 640px) {
        .trilha-seletor-base-compact {
          align-items: stretch;
          flex-direction: column;
          gap: 2px;
        }
        .trilha-seletor-base-compact-input {
          width: 100%;
        }
      }
      /* Nos testes complementares (Teste F, qui-quadrado de variância, ANOVA de
         medidas repetidas), os vãos padrão de 16px dos painéis do bslib empurram
         o resultado para fora da primeira dobra; 6px mantém as linhas juntas. */
      .trilha-complementar .tab-pane.bslib-gap-spacing {
        gap: 6px;
      }
      /* Os gráficos exploratórios não precisam ocupar toda a largura do painel. */
      .descricao-grafico-compacto {
        width: min(52%, 780px);
        min-width: 34rem;
        margin: 6px auto 12px;
      }
      /* Em telas menores, a largura total preserva rótulos e escalas legíveis. */
      @media (max-width: 900px) {
        .descricao-grafico-compacto {
          width: 100%;
          min-width: 0;
        }
      }

      /* 3. Compactação das Abas Superiores do Painel Central */
      .nav-tabs .nav-link {
        padding: 6px 12px !important;
        font-size: 0.85rem !important;
      }
      
      /* 4. Compactação do Espaço Vertical antes dos Gráficos e Tabelas */
      .card-body > .shiny-plot-output, 
      .card-body > .plotly, 
      .card-body > .shiny-html-output {
        margin-top: 2px !important;
        margin-bottom: 2px !important;
      }
      .card-body hr {
        margin: 8px 0 !important;
      }
      
      /* 5. Padronização e Ajuste Fino de Tabelas de Dados (DT) */
      .dataTables_wrapper .dataTables_filter, 
      .dataTables_wrapper .dataTables_length {
        margin-bottom: 6px !important;
        font-size: 0.83rem !important;
      }
      .dataTables_wrapper .dataTables_info, 
      .dataTables_wrapper .dataTables_paginate {
        margin-top: 6px !important;
        font-size: 0.8rem !important;
      }
      table.dataTable thead th, table.dataTable thead td {
        padding: 6px 8px !important;
        font-size: 0.83rem !important;
        font-family: 'Outfit', sans-serif !important;
        font-weight: 700;
      }
      table.dataTable tbody th, table.dataTable tbody td {
        padding: 5px 8px !important;
        font-size: 0.83rem !important;
      }
    "))
  )),
  
  # Grupos visuais da navegação lateral; os menus e módulos seguem os mesmos.
  nav_item(tags$div(class = "trilha-menu-section trilha-menu-section-first", role = "heading", `aria-level` = "2", "Pesquisa")),

  # 1. Planejando sua pesquisa
  nav_menu(
    title = HTML("Planejando<br>sua pesquisa"),
    icon = icon("compass-drafting", class = "cor-menu-planejar"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Antes de contar")),
    nav_panel(
      title = "Conceitos antes da coleta",
      icon = icon("book-open"),
      mod_conceitos_coleta_ui("conceitos_coleta")
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Delineamentos observacionais")),
    planejamento_observacional_painel("transversal_comparativo", sob_demanda = TRUE),
    planejamento_observacional_painel("longitudinal", sob_demanda = TRUE),
    planejamento_observacional_painel("gradiente", sob_demanda = TRUE),
    planejamento_observacional_painel("impacto", sob_demanda = TRUE),
    painel_sob_demanda("monitoramento",
      title = "Monitoramento (muitas datas)", icon = icon("chart-line"),
      conteudo = function() mod_monitoramento_ui("monitoramento")
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Delineamentos experimentais")),
    painel_sob_demanda("experimental_dic",
      title = "DIC (inteiramente casualizado)",
      icon = icon("dice"),
      conteudo = function() div(class = "planejamento-dic-modulo",
        planejamento_contexto_ui(experimental_tipo_info("DIC")$titulo),
        mod_experimental_design_ui(
          "experimental_dic",
          variaveis_ui = mod_planejamento_variaveis_ui("variables_exp_dic", experimental = TRUE,
            em_colunas = TRUE, incluir_downloads = FALSE),
          tipo_fixo = "DIC",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_dic"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_dic"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_dic")
        )
      )
    ),
    painel_sob_demanda("experimental_dbc",
      title = "DBC (blocos casualizados)", icon = icon("layer-group"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("DBC")$titulo),
        mod_experimental_design_ui("experimental_dbc", mod_planejamento_variaveis_ui("variables_exp_dbc", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "DBC",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_dbc"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_dbc"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_dbc")))
    ),
    painel_sob_demanda("experimental_dql",
      title = "DQL (quadrado latino)", icon = icon("table-cells"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("DQL")$titulo),
        mod_experimental_design_ui("experimental_dql", mod_planejamento_variaveis_ui("variables_exp_dql", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "DQL",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_dql"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_dql"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_dql")))
    ),
    painel_sob_demanda("experimental_fatorial",
      title = "Fatorial (em DIC)", icon = icon("diagram-project"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("fatorial")$titulo),
        mod_experimental_design_ui("experimental_fatorial", mod_planejamento_variaveis_ui("variables_exp_fatorial", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "fatorial",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_fatorial"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_fatorial"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_fatorial")))
    ),
    painel_sob_demanda("experimental_fatorial_dbc",
      title = "Fatorial (em DBC)", icon = icon("diagram-project"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("fatorial_dbc")$titulo),
        mod_experimental_design_ui("experimental_fatorial_dbc", mod_planejamento_variaveis_ui("variables_exp_fatorial_dbc", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "fatorial_dbc",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_fatorial_dbc"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_fatorial_dbc"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_fatorial_dbc")))
    ),
    painel_sob_demanda("experimental_split_plot",
      title = "Parcelas subdivididas (split-plot)", icon = icon("object-group"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("split_plot")$titulo),
        mod_experimental_design_ui("experimental_split_plot", mod_planejamento_variaveis_ui("variables_exp_split_plot", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "split_plot",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_split_plot"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_split_plot"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_split_plot")))
    ),
    painel_sob_demanda("experimental_superficie",
      title = "Fatorial 3 × 3 (superfície)", icon = icon("mountain-sun"),
      conteudo = function() div(class = "planejamento-experimental-modulo",
        planejamento_contexto_ui(experimental_tipo_info("superficie")$titulo),
        mod_experimental_design_ui("experimental_superficie", mod_planejamento_variaveis_ui("variables_exp_superficie", experimental = TRUE, em_colunas = TRUE, incluir_downloads = FALSE), tipo_fixo = "superficie",
          ficha_downloads_ui = mod_planejamento_variaveis_downloads_ui("variables_exp_superficie"),
          ficha_conteudo_ui = mod_planejamento_variaveis_ficha_ui("variables_exp_superficie"),
          metodologia_ui = mod_planejamento_variaveis_metodologia_ui("variables_exp_superficie")))
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Montagem da amostra")),
    painel_sob_demanda("quantos_coletar",
      title = "Quanto amostrar",
      icon = icon("calculator"),
      conteudo = function() mod_quantos_coletar_ui("quantos_coletar")
    ),
    # Fica montado desde o início: o servidor avisa, na abertura, quais abas
    # estão liberadas, e o aviso se perderia num painel montado depois.
    nav_panel(
      title = "Como amostrar",
      icon = icon("shuffle"),
      mod_sortear_amostra_ui("sortear_amostra")
    ),
    # Onde amostrar: localização das unidades no território (antigo "Pontos / Estações"
    # do menu de mapas). Por ora abre o mapa de estações; as abas "Sortear locais" e
    # "Conferir a distribuição" virão depois (ver APOIO/mapas.md, na pasta-mãe do ecossistema).
    nav_panel(
      title = "Onde amostrar",
      icon = icon("location-crosshairs"),
      mod_mapa_pontos_ui("mapa_pontos", "pontos")
    )
  ),

  nav_item(tags$div(class = "trilha-menu-section", role = "heading", `aria-level` = "2", "Preparação e exploração")),

  # 2. Preparando Dados
  nav_menu(
    title = HTML("Preparar<br>dados"),
    icon = icon("database", class = "cor-menu-preparar"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Importação de dados")),
    nav_panel(
      title = "Importar dados",
      # PENDENCIA-V2: atalho opcional "Carregar Pacote de Dados" que abre este item com a origem Pacote marcada.
      icon = icon("file-import"),
      colunas_analise(
        
        # COLUNA 1: CARREGAMENTO DE DADOS (CONFIGURAÇÃO)
        div(class = "importacao-lateral",
          card(
            card_header("Carregamento de Dados"),
            card_body(
              style = "padding: 12px 15px;",
              radioButtons("data_source", "Origem dos Dados:",
                           choices = c("Arquivo Local (CSV/Excel)" = "local",
                                       "Conjuntos de exemplo" = "package")),
              conditionalPanel(
                condition = "input.data_source == 'local'",
                fileInput("file_upload", "Escolha o arquivo (.csv, .xlsx, .xls):",
                          accept = c(".csv", ".xlsx", ".xls"),
                          buttonLabel = "Procurar...", placeholder = "Nenhum arquivo escolhido"),
                uiOutput("opcoes_leitura"),
                uiOutput("opcao_linha")
              ),
              conditionalPanel(
                condition = "input.data_source == 'package'",
                radioButtons("package_origem", "Conjuntos de exemplo de:",
                  choices = c("ClaRa" = "clara",
                              "Outros pacotes (FSAdata, MASS)" = "outros"),
                  selected = exemplos_origem_inicial),
                selectizeInput("package_dataset", "Conjunto de dados:",
                  choices = c("Escolha um conjunto" = "", exemplos_escolhas(exemplos_origem_inicial)),
                  selected = "",
                  options = list(
                    placeholder = "Digite ou escolha um conjunto de dados...",
                    openOnFocus = TRUE,
                    dropdownParent = "body",
                    onDropdownOpen = I("function($dropdown) { $dropdown.addClass('origem-lista-ampla'); }"),
                    maxOptions = 100
                  ))
              ),
              div(
                class = "alert alert-light border mt-2 mb-0",
                style = "font-size:0.8rem; padding:8px 10px;",
                icon("arrow-right"),
                " Depois de carregar, use ",
                strong("Preparar base compartilhada"),
                " para selecionar, renomear, tipar ou recodificar."
              )
            )
          ),
          card(class = "importacao-status",
            card_header("Situação dos dados"),
            card_body(fill = FALSE, fillable = FALSE,
              style = "padding: 12px 15px;",
              uiOutput("dataset_status_indicator")))
        ),
        
        # COLUNA 2: ABAS DE EXIBIÇÃO (PRINCIPAL)
        navset_card_tab(
          nav_panel(
            title = "Visualização dos Dados",
            icon = icon("table"),
            card_body(
              style = "padding: 10px 15px;",
              uiOutput("conferencia_importacao"),
              DTOutput("data_preview_table", fill = FALSE)
            )
          ),
          nav_panel(
            title = "Resumo dos Dados",
            icon = icon("chart-bar"),
            # fill = FALSE: a tabela e o detalhe empilham sem se sobrepor.
            card_body(fill = FALSE, fillable = FALSE,
              style = "padding: 10px 15px;",
              p(class = "small text-muted mb-2",
                "Uma linha por variável, como o ", code("glimpse()"), " do R. ",
                "Confira se cada coluna chegou com o tipo certo e clique numa linha para ver a distribuição dela."),
              DTOutput("resumo_variaveis_tabela", fill = FALSE),
              hr(style = "margin: 14px 0 10px;"),
              uiOutput("resumo_variavel_detalhe")
            )
          ),
          nav_panel(
            title = "Código R",
            icon = icon("code"),
            card_body(fill = FALSE, fillable = FALSE,
              p(class = "small text-muted", "Esta leitura acompanha o arquivo, a aba e os separadores escolhidos. Guarde o arquivo original junto ao script ou ajuste o caminho. Os tratamentos posteriores aparecem no código da base preparada."),
              verbatimTextOutput("codigo_importacao"),
              div(downloadButton("baixar_codigo_importacao", "Baixar importação (.R)", class = "btn-outline-primary"))
            )
          )
        ),
        
        # COLUNA 3: CONFERÊNCIA DA ENTRADA
        div(
          card(class = "importacao-panorama",
            card_body(
              style = "padding: 12px 15px;",
              uiOutput("dataset_panorama"),
              hr(style = "margin: 10px 0;"),
              h6("Formatos Suportados", style = "color: #0d6efd; font-weight: 700; margin-bottom: 8px;"),
              tags$ul(style = "padding-left: 15px; margin-bottom: 0; font-size: 0.85rem; line-height: 1.4;",
                tags$li("CSV (.csv)"),
                tags$li("Excel (.xlsx, .xls)"),
                tags$li("Conjuntos de exemplo (ClaRa, FSAdata, MASS)")
              )
            )
          )
        )
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Reestruturação de planilhas")),
    nav_panel(
      title = "Empilhar colunas",
      icon = icon("layer-group"),
      div(class = "mb-0",
        h4("Empilhar colunas", class = "mb-1"),
        p(class = "small text-muted mb-2", "Empilhe várias colunas em duas: uma com o nome da coluna e outra com o valor. Confira a prévia antes de adicionar a mudança à Base Compartilhada.")),
      mod_arrumar_ui("arrumar_emp", modo_fixo = "empilhar")
    ),
    nav_panel(
      title = "Alargar planilha",
      icon = icon("table-columns"),
      div(class = "mb-0",
        h4("Alargar planilha", class = "mb-1"),
        p(class = "small text-muted mb-2", "Espalhe os valores de uma coluna em várias colunas novas. Confira a prévia antes de adicionar a mudança à Base Compartilhada.")),
      mod_arrumar_ui("arrumar_wider", modo_fixo = "alargar")
    ),
    nav_panel(
      title = "Separar colunas",
      icon = icon("scissors"),
      div(class = "mb-0",
        h4("Separar colunas", class = "mb-1"),
        p(class = "small text-muted mb-2", "Separe o conteúdo de uma coluna em duas ou mais. Confira a prévia antes de adicionar a mudança à Base Compartilhada.")),
      mod_arrumar_ui("arrumar_sep", modo_fixo = "separar")
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Preparação de bases de dados")),
    nav_panel(
      title = "Preparar base compartilhada",
      icon = icon("list-check"),
      mod_preparar_compartilhada_ui("preparar_compartilhada")
    ),
    nav_panel(
      title = "Preparar bases derivadas",
      icon = icon("diagram-project"),
      mod_bases_derivadas_ui("bases_derivadas")
    )
  ),

  # Explorar e visualizar Dados: um só menu, com dois grupos.
  # O primeiro convida o aluno a investigar os dados antes de escolher um teste;
  # o segundo é o ateliê de gráficos, onde ele escolhe variáveis e estética.
  # Rosca e Duplo eixo Y saíram do menu; os módulos seguem no código (PENDENCIA-V2: limpar).
  nav_menu(
    title = HTML("Explorar e<br>visualizar"),
    icon = icon("chart-bar", class = "cor-menu-explorar"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Explorando os dados")),
    nav_panel(
      title = "Explorar os dados",
      icon = icon("table-list"),
      mod_descrevendo_dados_ui("descricao_explorar", "explorar")
    ),
    nav_panel(
      title = "Conhecer as variáveis",
      icon = icon("layer-group"),
      mod_descrevendo_dados_ui("descricao_descrever", "descrever")
    ),
    nav_panel(
      title = "Encontrar relações",
      icon = icon("chart-simple"),
      mod_descrevendo_dados_ui("descricao_relacoes", "relacoes")
    ),
    nav_panel(
      title = "Avaliar pressupostos",
      icon = icon("square-poll-vertical"),
      mod_descrevendo_dados_ui("descricao_pressupostos", "pressupostos")
    ),
    nav_panel(
      title = "Transformar variáveis",
      icon = icon("arrows-rotate"),
      mod_descrevendo_dados_ui("descricao_transformar", "transformar")
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Descrevendo para o relatório")),
    painel_sob_demanda("descritiva",
      title = "Descritiva e frequências", icon = icon("table-cells-large"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_descritiva",
        tagList(mod_seletor_base_analise_ui("base_descritiva"), mod_descritiva_ui("descritiva")),
        mod_registrar_execucao_ui("registrar_descritiva")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Visualizando os dados")),
    nav_panel(title = "Histograma e densidade", icon = icon("chart-area"), mod_exploracao_visual_ui("visual_histograma", "histograma")),
    nav_panel(title = "Barras", icon = icon("chart-bar"), mod_exploracao_visual_ui("visual_barras", "barras")),
    nav_panel(title = "Comparar grupos", icon = icon("chart-column"), mod_exploracao_visual_ui("visual_caixa", "caixa_violino")),
    nav_panel(title = "Dispersão e tendência", icon = icon("chart-line"), mod_exploracao_visual_ui("visual_dispersao", "dispersao")),
    nav_panel(
      title = "Linhas para eixo ordenado", icon = icon("timeline"),
      mod_analise_registravel_ui(
        "fluxo_lines", tagList(mod_seletor_base_analise_ui("base_lines"), mod_lines_ui("lines")), mod_registrar_execucao_ui("registrar_lines")
      )
    ),
    nav_panel(title = "Matriz de dispersão", icon = icon("table-cells"), mod_exploracao_visual_ui("visual_matriz", "matriz")),
    nav_panel(title = "Mapa de calor de correlação", icon = icon("table-cells-large"), mod_exploracao_visual_ui("visual_calor", "calor"))
  ),

  nav_item(tags$div(class = "trilha-menu-section", role = "heading", `aria-level` = "2", "Análises")),

  # 4. Frequências e proporções — respostas categóricas de unidades independentes.
  nav_menu(
    title = HTML("Frequências<br>e proporções"),
    icon = icon("chart-pie", class = "cor-menu-frequencias"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Proporções")),
    painel_sob_demanda("proporcao_uma",
      title = "Uma proporção", icon = icon("percent"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_proporcao_uma",
        tagList(mod_seletor_base_analise_ui("base_proporcao_uma"), mod_referencia_ui("proporcao_uma", "uma")),
        mod_registrar_execucao_ui("registrar_proporcao_uma")
      )
    ),
    painel_sob_demanda("proporcao_duas",
      title = "Duas proporções", icon = icon("scale-balanced"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_proporcao_duas",
        tagList(mod_seletor_base_analise_ui("base_proporcao_duas"), mod_proporcoes_ui("proporcao_duas", "duas")),
        mod_registrar_execucao_ui("registrar_proporcao_duas")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Tabelas de frequência")),
    painel_sob_demanda("qui_aderencia",
      title = "Qui-quadrado de aderência", icon = icon("bullseye"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_qui_aderencia",
        tagList(mod_seletor_base_analise_ui("base_qui_aderencia"), mod_referencia_ui("qui_aderencia", "aderencia")),
        mod_registrar_execucao_ui("registrar_qui_aderencia")
      )
    ),
    painel_sob_demanda("fluxo_np_qui",
      title = "Qui-quadrado de independência", icon = icon("table-cells"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_np_qui",
        tagList(
          mod_seletor_base_analise_ui("base_np_qui"),
          div(
            class = "alert alert-light border py-2 small",
            "A base pode ter uma linha por observação ou já vir contada, com uma coluna de contagens. ",
            "Se a base derivada não aparecer em Base utilizada, volte a Preparar bases derivadas, ",
            "clique em Recalcular esta base e depois em Finalizar preparo."
          ),
          mod_qui_quadrado_ui("np_qui")
        ),
        mod_registrar_execucao_ui("registrar_np_qui")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Dados pareados")),
    painel_sob_demanda("mcnemar",
      title = "McNemar (pares binários)", icon = icon("right-left"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_mcnemar",
        tagList(mod_seletor_base_analise_ui("base_mcnemar"), mod_proporcoes_ui("mcnemar", "mcnemar")),
        mod_registrar_execucao_ui("registrar_mcnemar")
      )
    )
  ),

  # 5. Testes paramétricos
  nav_menu(
    title = HTML("Testes<br>paramétricos"),
    icon = icon("chart-column", class = "cor-menu-parametricos"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Comparação de médias")),
    painel_sob_demanda("fluxo_parametric",
      title = "Teste t de Student", icon = icon("arrows-left-right"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_parametric",
        tagList(
          mod_seletor_base_analise_ui("base_parametric"),
          mod_parametric_ui("parametric")
        ),
        mod_registrar_execucao_ui("registrar_parametric")
      )
    ),
    painel_sob_demanda("fluxo_anova",
      title = "ANOVA de um fator", icon = icon("sliders"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_anova",
        tagList(
          mod_seletor_base_analise_ui("base_anova"),
          mod_anova_ui("anova")
        ),
        mod_registrar_execucao_ui("registrar_anova")
      )
    ),
    painel_sob_demanda("fluxo_doses",
      title = "Doses (polinômios ortogonais)", icon = icon("arrow-trend-up"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_doses",
        tagList(mod_seletor_base_analise_ui("base_doses"), mod_doses_ui("doses")),
        mod_registrar_execucao_ui("registrar_doses")
      )
    ),
    painel_sob_demanda("fluxo_anova_mista",
      title = "ANOVA com subamostras", icon = icon("layer-group"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_anova_mista",
        tagList(
          mod_seletor_base_analise_ui("base_anova_mista"),
          mod_anova_mista_ui("anova_mista")
        ),
        mod_registrar_execucao_ui("registrar_anova_mista")
      )
    ),
    painel_sob_demanda("fluxo_repetidas",
      title = "ANOVA de medidas repetidas", icon = icon("arrows-rotate"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_repetidas",
        tagList(
          mod_seletor_base_analise_ui("base_repetidas"),
          mod_repetidas_ui("repetidas", "anova_medidas_repetidas")
        ),
        mod_registrar_execucao_ui("registrar_repetidas")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Modelos com mais de um fator")),
    painel_sob_demanda("fluxo_anova2",
      title = "ANOVA fatorial, DBC e DQL", icon = icon("table-cells-large"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_anova2",
        tagList(
          mod_seletor_base_analise_ui("base_anova2"),
          mod_anova_dois_fatores_ui("anova2")
        ),
        mod_registrar_execucao_ui("registrar_anova2")
      )
    ),
    painel_sob_demanda("fluxo_parcelas",
      title = "Parcelas subdivididas", icon = icon("object-group"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_parcelas",
        tagList(
          mod_seletor_base_analise_ui("base_parcelas"),
          mod_parcelas_ui("parcelas")
        ),
        mod_registrar_execucao_ui("registrar_parcelas")
      )
    ),
    painel_sob_demanda("fluxo_ancova",
      title = "ANCOVA (análise de covariância)", icon = icon("chart-line"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_ancova",
        tagList(
          mod_seletor_base_analise_ui("base_ancova"),
          mod_ancova_ui("ancova")
        ),
        mod_registrar_execucao_ui("registrar_ancova")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Comparação de variâncias")),
    painel_sob_demanda("qui_variancia",
      title = "Uma variância", icon = icon("square-root-variable"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_qui_variancia",
        tagList(mod_seletor_base_analise_ui("base_qui_variancia"), mod_variancias_ui("qui_variancia", "uma")),
        mod_registrar_execucao_ui("registrar_qui_variancia")
      )
    ),
    painel_sob_demanda("teste_f_variancias",
      title = "Comparar duas variâncias", icon = icon("scale-balanced"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_teste_f_variancias",
        tagList(mod_seletor_base_analise_ui("base_teste_f_variancias"), mod_variancias_ui("teste_f_variancias", "duas")),
        mod_registrar_execucao_ui("registrar_teste_f_variancias")
      )
    )
  ),

  # 6. Testes não paramétricos
  nav_menu(
    title = HTML("Testes não<br>paramétricos"),
    icon = icon("arrow-down-1-9", class = "cor-menu-naoparametricos"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Duas amostras")),
    painel_sob_demanda("fluxo_np_mw",
      title = "Mann-Whitney (2 grupos)", icon = icon("arrows-left-right"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_np_mw",
        tagList(
          mod_seletor_base_analise_ui("base_np_mw"),
          mod_nonparametric_ui("np_mw", "mannwhitney")
        ),
        mod_registrar_execucao_ui("registrar_np_mw")
      )
    ),
    painel_sob_demanda("fluxo_np_wil",
      title = "Wilcoxon (pareado)", icon = icon("shuffle"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_np_wil",
        tagList(
          mod_seletor_base_analise_ui("base_np_wil"),
          mod_nonparametric_ui("np_wil", "wilcoxon")
        ),
        mod_registrar_execucao_ui("registrar_np_wil")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Três ou mais amostras")),
    painel_sob_demanda("fluxo_np_kw",
      title = "Kruskal-Wallis (k grupos)", icon = icon("arrows-up-down"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_np_kw",
        tagList(
          mod_seletor_base_analise_ui("base_np_kw"),
          mod_nonparametric_ui("np_kw", "kruskal")
        ),
        mod_registrar_execucao_ui("registrar_np_kw")
      )
    ),
    painel_sob_demanda("fluxo_friedman",
      title = "Friedman (k grupos pareados)", icon = icon("arrows-rotate"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_friedman",
        tagList(
          mod_seletor_base_analise_ui("base_friedman"),
          mod_repetidas_ui("friedman", "friedman")
        ),
        mod_registrar_execucao_ui("registrar_friedman")
      )
    )
  ),

  # 7. Modelos de Regressão
  nav_menu(
    title = HTML("Correlação<br>e regressões"),
    icon = icone_regressao_menu(),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Associação")),
    painel_sob_demanda("correlacao",
      title = "Correlação", icon = icon("braille"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_correlacao",
        tagList(mod_seletor_base_analise_ui("base_correlacao"), mod_correlacao_ui("correlacao")),
        mod_registrar_execucao_ui("registrar_correlacao")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Resposta numérica")),
    painel_sob_demanda("fluxo_regression",
      title = "Linear simples", icon = icon("chart-line"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_regression",
        tagList(
          mod_seletor_base_analise_ui("base_regression"),
          mod_regression_ui("regression")
        ),
        mod_registrar_execucao_ui("registrar_regression")
      )
    ),
    painel_sob_demanda("fluxo_regressao_multipla",
      title = "Linear múltipla", icon = icon("table-cells"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_regressao_multipla",
        tagList(mod_seletor_base_analise_ui("base_regressao_multipla"), mod_regressao_multipla_ui("regressao_multipla")),
        mod_registrar_execucao_ui("registrar_regressao_multipla")
      )
    ),
    painel_sob_demanda("fluxo_superficie",
      title = "Superfície de resposta", icon = icon("mountain"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_superficie",
        tagList(mod_seletor_base_analise_ui("base_superficie"), mod_superficie_ui("superficie")),
        mod_registrar_execucao_ui("registrar_superficie")
      )
    ),
    painel_sob_demanda("fluxo_tendencia",
      title = "Tendência no tempo", icon = icon("clock"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_tendencia",
        tagList(mod_seletor_base_analise_ui("base_tendencia"), mod_tendencia_ui("tendencia")),
        mod_registrar_execucao_ui("registrar_tendencia")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Resposta binária")),
    painel_sob_demanda("fluxo_logistic_regression",
      title = "Logística binária", icon = icon("chart-line"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_logistic_regression",
        tagList(
          mod_seletor_base_analise_ui("base_logistic"),
          mod_logistica_ui("logistic_regression")
        ),
        mod_registrar_execucao_ui("registrar_logistic")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Resposta de contagem")),
    painel_sob_demanda("regressao_contagem",
      title = "Poisson e binomial negativa", icon = icon("hashtag"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_regressao_contagem",
        tagList(mod_seletor_base_analise_ui("base_regressao_contagem"), mod_regressao_contagem_ui("regressao_contagem")),
        mod_registrar_execucao_ui("registrar_regressao_contagem")
      )
    )
  ),

  # 7.1. Regressão não linear
  nav_menu(
    title = HTML("Regressão<br>não linear"),
    icon = icone_regressao_menu(curva = TRUE),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Escolher a curva")),
    painel_sob_demanda("discovery",
      title = "Comparar curvas", icon = icon("magnifying-glass-chart"),
      conteudo = function() div(
        mod_seletor_base_analise_ui("base_discovery"),
        mod_model_discovery_ui("discovery")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Ajustar a curva")),
    curva_painel("potencia", "potencia",
      title = "Potência (peso e comprimento)", icon = icon("circle-nodes")),
    curva_painel("von_bertalanffy", "von_bertalanffy",
      title = "Von Bertalanffy (crescimento)", icon = icon("fish")),
    curva_painel("logistico", "logistica",
      title = "Logística (crescimento em S)", icon = icon("chart-line")),
    curva_painel("exponencial", "exponencial",
      title = "Exponencial (porcentagem constante)", icon = icon("arrow-trend-up")),
    curva_painel("logaritmica", "logaritmica",
      title = "Logarítmica (ganho cada vez menor)", icon = icon("chart-simple")),
    curva_painel("polinomial", "polinomial",
      title = "Polinomial (máximo ou mínimo)", icon = icon("chart-area"))
  ),

  # 9. Estatística multivariada
  nav_menu(
    title = HTML("Estatística<br>multivariada"),
    icon = icon("diagram-project", class = "cor-menu-multivariada"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Reduzir dimensão")),
    painel_sob_demanda("fluxo_pca",
      title = "PCA (componentes principais)", icon = icon("diagram-project"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_pca",
        tagList(
          mod_seletor_base_analise_ui("base_pca"),
          mod_pca_ui("pca")
        ),
        mod_registrar_execucao_ui("registrar_pca")
      )
    ),
    painel_sob_demanda("fluxo_escalonamentos",
      title = "PCoA e NMDS (mapa das distâncias)", icon = icon("map-location"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_escalonamentos",
        tagList(
          mod_seletor_base_analise_ui("base_escalonamentos"),
          mod_escalonamentos_ui("escalonamentos")
        ),
        mod_registrar_execucao_ui("registrar_escalonamentos")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Agrupar")),
    painel_sob_demanda("fluxo_hca",
      title = "Agrupamento hierárquico (dendrograma)", icon = icon("sitemap"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_hca",
        tagList(
          mod_seletor_base_analise_ui("base_hca"),
          mod_agrupamentos_ui("hca", "hierarquico")
        ),
        mod_registrar_execucao_ui("registrar_hca")
      )
    ),
    painel_sob_demanda("fluxo_kmeans",
      title = "Agrupamento por k-means", icon = icon("bullseye"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_kmeans",
        tagList(
          mod_seletor_base_analise_ui("base_kmeans"),
          mod_agrupamentos_ui("kmeans", "kmeans")
        ),
        mod_registrar_execucao_ui("registrar_kmeans")
      )
    ),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Comparar grupos")),
    painel_sob_demanda("fluxo_permanova",
      title = "PERMANOVA (várias respostas)", icon = icon("people-group"),
      conteudo = function() mod_analise_registravel_ui(
        "fluxo_permanova",
        tagList(
          mod_seletor_base_analise_ui("base_permanova"),
          mod_permanova_ui("permanova")
        ),
        mod_registrar_execucao_ui("registrar_permanova")
      )
    )
  ),

  # 11. Mapear e analisar (antigo "Mapas"): mesma posição na barra.
  # O mapa de estações foi para Planejando a Pesquisa > Onde amostrar.
  # Os três itens que ainda virão estão guardados em mapas_itens_guardados().
  nav_menu(
    title = HTML("Mapear e<br>analisar"),
    icon = icon("map", class = "cor-menu-mapas"),
    nav_item(div(class = "dropdown-header fw-bold text-uppercase small", "Mapeando valores")),
    painel_sob_demanda("mapa",
      title = "Coroplético (Brasil por estado)", icon = icon("map-location-dot"),
      conteudo = function() mod_mapa_ui("mapa")
    ),
    painel_sob_demanda("mapa_bolhas",
      title = "Bolhas proporcionais", icon = icon("circle-dot"),
      conteudo = function() mod_mapa_pontos_ui("mapa_bolhas", "bolhas")
    )
  ),

  nav_item(tags$div(class = "trilha-menu-section", role = "heading", `aria-level` = "2", "Comunicar")),

  nav_menu(
    title = HTML("Comunicação<br>de resultados"),
    icon = icon("file-export", class = "cor-menu-comunicacao"),
    nav_panel(
      title = "Montar o Projeto R",
      icon = icon("file-export"),
      mod_comunicacao_ui("comunicacao")
    )
  ),

  nav_item(tags$div(class = "trilha-menu-section", role = "heading", `aria-level` = "2", "Aprender")),

  # O laboratório e os links de apoio compartilham o grupo de aprendizagem.
  do.call(nav_menu, c(
    list(title = HTML("Laboratório<br>de conceitos"), icon = icon("flask", class = "cor-menu-laboratorio")),
    laboratorio_paineis()
  )),

  # Ajuda e Sobre seguem como links diretos na barra lateral.
  nav_spacer(),
  
  # 13. Ajuda de Uso
  nav_panel(
    title = "Ajuda",
    icon = icon("circle-question", class = "cor-menu-ajuda"),
    mod_ajuda_ui("ajuda", "Assuntos da Ajuda")
  ),
  
  # 14. Sobre a IDE
  nav_panel(
    title = "Sobre",
    icon = icon("circle-info", class = "cor-menu-sobre"),
    mod_ajuda_ui("sobre", "Sobre a Trilha")
  ),
  nav_item(
    tags$footer(
      class = "trilha-creditos", `aria-label` = "Tecnologias utilizadas",
      tags$div(class = "trilha-creditos-tecnologias",
        tags$span(class = "trilha-creditos-titulo", "Desenvolvido com:"),
        tags$div(
        class = "trilha-creditos-logos",
        tags$span(
          class = "trilha-credito", tabindex = "0", role = "img",
          `aria-label` = "R", `aria-describedby` = "trilha-credito-r",
          tags$img(src = "logo_r_credito_transparente.png", alt = "", `aria-hidden` = "true", class = "trilha-credito-r"),
          tags$span(id = "trilha-credito-r", class = "trilha-credito-dica", role = "tooltip",
                    "R — linguagem utilizada nas análises e no processamento dos dados.")
        ),
        tags$span(
          class = "trilha-credito", tabindex = "0", role = "img",
          `aria-label` = "Shiny", `aria-describedby` = "trilha-credito-shiny",
          tags$img(src = "shiny_logo.png", alt = "", `aria-hidden` = "true", class = "trilha-credito-shiny"),
          tags$span(id = "trilha-credito-shiny", class = "trilha-credito-dica", role = "tooltip",
                    "Shiny — pacote R utilizado para construir a aplicação web interativa.")
        )
        )
      )
    )
  )
)
# Servidor (Server)
server <- function(input, output, session) {
  # Menus de planejamento montados só quando abertos (modules/paineis_sob_demanda.R).
  paineis_sob_demanda_server(output)

  # Reinicializa o selectize do dataset ao mostrar o painel do pacote — sem isto,
  # o selectize nasce dentro de um conditionalPanel oculto e a BUSCA (digitar
  # parte do nome) não funciona. Ao reabrir visível, a busca passa a valer.
  observeEvent(list(input$data_source, input$package_origem), {
    if (identical(input$data_source, "package")) {
      origem <- input$package_origem %||% exemplos_origem_inicial
      escolhas <- exemplos_escolhas(origem)
      # Nada se abre antes de o aluno escolher o conjunto.
      em_uso <- fonte_rv()$chave
      sel <- if (identical(em_uso$package_origem, origem)) em_uso$package_dataset else ""
      updateSelectizeInput(session, "package_dataset",
        choices = c("Escolha um conjunto" = "", escolhas), selected = sel,
        options = list(placeholder = "Digite ou escolha um conjunto de dados...",
                       openOnFocus = TRUE, maxOptions = 100, dropdownParent = "body",
                       onDropdownOpen = I("function($dropdown) { $dropdown.addClass('origem-lista-ampla'); }")),
        server = FALSE)
    }
  }, ignoreInit = TRUE)


  # Ajuda e Sobre: os textos vivem em modules/mod_ajuda.R.
  mod_ajuda_server("ajuda", ajuda_topicos())
  mod_ajuda_server("sobre", sobre_topicos())

  # Valores Reativos para carregar e converter o dataset
  raw_data <- reactiveVal(NULL)
  # De onde vieram os dados em uso (rótulo, leitura, conferência). As entradas da
  # tela dizem o que se pede; só depois de lido e confirmado o pedido chega aqui.
  fonte_rv <- reactiveVal(NULL)
  arquivo_rv <- reactiveVal(NULL)        # último arquivo enviado
  contador_arquivos <- 0L
  troca_pendente_rv <- reactiveVal(NULL) # conjunto lido, à espera da confirmação
  restaurando_rv <- reactiveVal(FALSE)   # as entradas estão voltando ao conjunto em uso
  projeto_novo_rv <- reactiveVal(0L)     # muda a cada troca de conjunto
  col_types_rv <- reactiveVal(list())

  # Os dados importados, com o tipo reconhecido em cada coluna. Escolher, renomear,
  # recodificar e filtrar são etapas de Preparar base compartilhada, não daqui.
  current_data <- reactive({
    req(raw_data(), length(col_types_rv()) > 0)
    dados_com_tipos(raw_data(), col_types_rv())
  })
  dados_com_tipos <- function(df, types) {
    for (col_name in intersect(names(df), names(types))) {
      df[[col_name]] <- tryCatch(switch(types[[col_name]],
        numeric = as.numeric(gsub(",", ".", as.character(df[[col_name]]))),
        integer = as.integer(gsub(",", ".", as.character(df[[col_name]]))),
        character = as.character(df[[col_name]]),
        factor = as.factor(df[[col_name]]),
        logical = as.logical(df[[col_name]]),
        Date = preparo_converter_data(df[[col_name]]),
        df[[col_name]]
      ), error = function(e) {
        if (identical(types[[col_name]], "Date")) validate(need(FALSE, paste(col_name, "—", conditionMessage(e))))
        df[[col_name]]
      })
    }
    df
  }

  # Indicador do status do dataset
  output$dataset_status_indicator <- renderUI({
    df <- current_data()
    if (is.null(df)) {
      div(
        class = "alert alert-warning",
        style = "padding: 10px; border-radius: 8px; font-size: 0.9rem; margin-bottom: 0;",
        icon("triangle-exclamation"), " Nenhum conjunto de dados carregado."
      )
    } else {
      div(
        div(
          class = "alert alert-success",
          style = "padding: 10px; border-radius: 8px; font-size: 0.9rem; margin-bottom: 12px; font-weight: 500;",
          icon("circle-check"), " Arquivo carregado — confira a prévia."
        ),
        tags$table(class = "table table-sm table-borderless", style = "margin-bottom: 0; font-size: 0.85rem;",
          tags$tbody(
            tags$tr(
              tags$td(tags$b("Linhas:")),
              tags$td(nrow(df))
            ),
            tags$tr(
              tags$td(tags$b("Colunas:")),
              tags$td(ncol(df))
            ),
            tags$tr(
              tags$td(tags$b("Origem:")),
              tags$td(fonte_rv()$rotulo)
            )
          )
        ),
        # Linha do DATASET ATIVO das análises (reage à promoção do Arrumar)
        uiOutput("dataset_ativo_linha")
      )
    }
  })

  # Mostra qual tabela as análises estão usando (importados x resultado do Arrumar)
  output$dataset_ativo_linha <- renderUI({
    da <- dataset_ativo_rv()
    if (is.null(da)) {
      div(style = "margin-top: 8px; font-size: 0.82rem; color: #2E7D8F;",
          icon("circle-info"), " Análises usando: dados importados.")
    } else {
      div(style = "margin-top: 8px;",
        div(class = "alert alert-info",
            style = "padding: 8px 10px; border-radius: 8px; font-size: 0.82rem; margin-bottom: 6px;",
            icon("wand-magic-sparkles"),
            sprintf(" Análises usando: %s (%d x %d).", da$fonte, nrow(da$df), ncol(da$df))),
        actionButton("voltar_importados", "Voltar aos dados importados",
                     icon = icon("rotate-left"),
                     class = "btn btn-sm btn-outline-secondary w-100"))
    }
  })
  
  # --- IMPORTAÇÃO DE DADOS LOCAL E DE PACOTE ---
  
  # As opções de leitura do arquivo enviado. Os nomes das entradas levam o número
  # do arquivo (e da aba): o que foi escolhido para um não vale para o seguinte.
  # A Trilha já chega com o que reconheceu no arquivo; o pesquisador pode mudar.
  output$opcoes_leitura <- renderUI({
    arq <- arquivo_rv(); req(arq)
    antes <- isolate(fonte_rv()$chave)
    if (!identical(antes$n, arq$n)) antes <- list()
    id <- function(nome) paste0(nome, "_", arq$n)
    tagList(
      if (length(arq$abas)) selectizeInput(id("leitura_aba"), "Selecione a Aba (Sheet):",
        choices = setNames(arq$abas, paste0(seq_along(arq$abas), " - ", arq$abas)),
        # Um arquivo enviado começa pela primeira aba; o pesquisador pode trocá-la.
        selected = antes$excel_sheet %||% arq$abas[1],
        options = list(placeholder = "Digite ou escolha a aba...", openOnFocus = TRUE, dropdownParent = "body",
          onDropdownOpen = I("function($dropdown) { $dropdown.addClass('origem-lista-ampla'); }"))),
      if (identical(arq$tipo, "csv")) tagList(
        radioButtons(id("leitura_sep"), "Separador de Coluna:",
          choices = c("Vírgula (,)" = ",", "Ponto e Vírgula (;)" = ";", "Tabulação (Tab)" = "\t"),
          selected = antes$csv_sep %||% arq$csv$sep),
        radioButtons(id("leitura_dec"), "Separador de Decimal:",
          choices = c("Ponto (.)" = ".", "Vírgula (,)" = ","), selected = antes$csv_dec %||% arq$csv$dec),
        checkboxInput(id("leitura_cabecalho"), "A tabela tem uma linha com os nomes das colunas", antes$csv_header %||% TRUE),
        helpText("Confira a prévia: se tudo ficar em uma coluna, troque o separador de coluna. Para valores como 12,5, escolha decimal Vírgula.")),
      if (arq$tipo %in% c("csv", "excel"))
        checkboxInput(id("leitura_vazios"), "Ler traço (-), NA e n/d como vazio", antes$vazios %||% TRUE)
    )
  })

  # A aba em uso, só quando ela já é a do arquivo atual.
  aba_leitura <- reactive({
    arq <- arquivo_rv(); req(arq)
    if (!length(arq$abas)) return(NULL)
    aba <- input[[paste0("leitura_aba_", arq$n)]]
    req(aba, aba %in% arq$abas)
    aba
  })
  id_linha <- function(arq, aba) paste0("leitura_linha_", arq$n, "_", if (is.null(aba)) 1L else match(aba, arq$abas))
  output$opcao_linha <- renderUI({
    arq <- arquivo_rv(); req(arq, arq$tipo %in% c("csv", "excel"))
    aba <- aba_leitura()
    antes <- isolate(fonte_rv()$chave)
    linha <- if (identical(antes$n, arq$n) && identical(antes$excel_sheet, aba)) antes$linha_cabecalho else NULL
    if (is.null(linha)) linha <- importacao_linha_sugerida(list(datapath = arq$datapath, file_name = arq$name,
      excel_sheet = aba, csv_sep = arq$csv$sep))
    tagList(
      numericInput(id_linha(arq, aba), "Linha dos nomes das colunas:", value = linha, min = 1, step = 1),
      helpText("O número da linha na planilha. O que estiver acima dela (título, data, responsável) fica de fora."))
  })
  # Dentro do conditionalPanel estes dois campos medem 0 × 0 (display: contents), e
  # o Shiny os dá por escondidos quando se volta a esta tela: sem isto, o segundo
  # arquivo não mostrava as suas opções e não era lido.
  outputOptions(output, "opcoes_leitura", suspendWhenHidden = FALSE)
  outputOptions(output, "opcao_linha", suspendWhenHidden = FALSE)

  # Um arquivo novo: guarda uma cópia, porque o Shiny apaga a anterior, e quem
  # cancela a troca precisa dela.
  observeEvent(input$file_upload, {
    arq <- input$file_upload
    contador_arquivos <<- contador_arquivos + 1L
    ext <- tolower(tools::file_ext(arq$name))
    pasta <- file.path(tempfile("importacao_")); dir.create(pasta)
    copia <- file.path(pasta, paste0("arquivo.", ext)); file.copy(arq$datapath, copia)
    novo <- list(n = contador_arquivos, name = arq$name, datapath = copia,
      tipo = if (ext == "csv") "csv" else if (ext %in% c("xlsx", "xls")) "excel" else "outro")
    if (novo$tipo == "excel") novo$abas <- tryCatch(excel_sheets(copia), error = function(e) character())
    if (novo$tipo == "csv") novo$csv <- importacao_csv_sugerido(copia)
    arquivo_rv(novo)
  })

  # O que as entradas da tela pedem agora. NULL: nada (ou ainda chegando).
  fonte_desejada <- reactive({
    if (identical(input$data_source, "package")) {
      origem <- input$package_origem %||% exemplos_origem_inicial
      req(input$package_dataset, input$package_dataset %in% exemplos_escolhas(origem))   # só um conjunto válido
      return(list(source = "package", package_dataset = input$package_dataset, package_origem = origem))
    }
    arq <- arquivo_rv(); req(arq)
    if (identical(arq$tipo, "outro") || (identical(arq$tipo, "excel") && !length(arq$abas)))
      return(list(source = "local", n = arq$n))
    id <- function(nome) input[[paste0(nome, "_", arq$n)]]
    aba <- aba_leitura()
    linha <- input[[id_linha(arq, aba)]]
    req(linha, linha >= 1, !is.null(id("leitura_vazios")))
    csv <- identical(arq$tipo, "csv")
    if (csv) req(id("leitura_sep"), id("leitura_dec"), !is.null(id("leitura_cabecalho")))
    c(list(source = "local", n = arq$n, linha_cabecalho = as.integer(linha), vazios = isTRUE(id("leitura_vazios"))),
      if (!csv) list(excel_sheet = aba),
      if (csv) list(csv_sep = id("leitura_sep"), csv_dec = id("leitura_dec"), csv_header = isTRUE(id("leitura_cabecalho"))))
  })

  # Lê o que foi pedido, sem mudar nada no trabalho atual.
  abrir_fonte <- function(chave) {
    if (identical(chave$source, "package")) {
      df <- as.data.frame(clara::carregar_dados(chave$package_dataset))
      info <- chave[c("source", "package_dataset", "package_origem")]
      return(list(df = df, info = info, chave = chave, conferencia = importacao_conferir(df, info = info),
        rotulo = paste0(if (identical(chave$package_origem, "outros")) "Outros pacotes" else "ClaRa", ": ", chave$package_dataset)))
    }
    arq <- arquivo_rv()
    if (identical(arq$tipo, "outro")) stop("A Trilha lê planilhas .xlsx e .xls e arquivos .csv. Abra o seu no Excel, use Salvar como, escolha Pasta de Trabalho do Excel (.xlsx) e importe de novo.", call. = FALSE)
    if (identical(arq$tipo, "excel") && !length(arq$abas)) stop("O arquivo não abriu como planilha do Excel: pode estar com senha, incompleto ou ter outro formato por dentro. Abra-o no Excel, salve como .xlsx, sem senha, e importe de novo.", call. = FALSE)
    lido <- tryCatch(importacao_ler(c(list(file_name = arq$name, datapath = arq$datapath), chave[setdiff(names(chave), "n")])),
      error = function(e) stop(if (identical(arq$tipo, "csv"))
        "As linhas do CSV não formam uma tabela com essas opções. Confira, à esquerda, o Separador de Coluna e a Linha dos nomes das colunas."
        else "A aba não pôde ser lida com essas opções. Confira, à esquerda, a aba e a Linha dos nomes das colunas.",
        " (Mensagem do R: ", conditionMessage(e), ")", call. = FALSE))
    list(df = lido$df, info = lido$info, chave = chave, arquivo = arq,
      conferencia = importacao_conferir(lido$df, lido$relato, lido$info),
      rotulo = paste0(arq$name, if (length(arq$abas) > 1L) sprintf(" (aba %s)", chave$excel_sheet)))
  }

  # O único lugar que muda o conjunto de dados. Tudo muda junto: não há um
  # instante em que a tela tem a planilha nova com as colunas da antiga.
  trocar_conjunto <- function(novo) {
    df <- novo$df
    col_types_rv(if (is.null(df)) list() else lapply(df, detect_col_type))
    dataset_ativo_rv(NULL); base_externa_rv(NULL); pipeline_rv(list())
    registro_bases_rv(bases_vazio()); cache_bases_rv(bases_cache_vazio())
    registro_execucoes_rv(execucoes_vazio()); contador_execucoes_rv(0L)
    revisao_dados_analise_rv(1L)
    novo$df <- NULL
    novo["arquivo"] <- list(arquivo_rv())
    fonte_rv(novo)
    raw_data(df)
    if (!identical(novo$chave$source, "package")) updateSelectizeInput(session, "package_dataset", selected = "")
    # A Comunicação recomeça os textos mesmo que a planilha nova seja igual à antiga.
    projeto_novo_rv(projeto_novo_rv() + 1L)
  }

  # A planilha corrigida, com as mesmas colunas: entram os dados, e o preparo, as
  # bases, as análises e os textos ficam. A mudança dos dados já marca as bases
  # derivadas e as análises como desatualizadas.
  mesmas_colunas <- function(novo) !is.null(raw_data()) && setequal(names(novo$df), names(raw_data())) &&
    (is.null(dataset_ativo_rv()) || !is.null(novo$organizada))
  corrigir_conjunto <- function(novo) {
    df <- novo$df
    if (!is.null(novo$organizada)) dataset_ativo_rv(list(df = novo$organizada, fonte = dataset_ativo_rv()$fonte))
    col_types_rv(lapply(df, detect_col_type))
    novo$df <- NULL; novo$organizada <- NULL
    novo["arquivo"] <- list(arquivo_rv())
    fonte_rv(novo)
    raw_data(df)
  }

  # O que se perde se outro conjunto entrar agora.
  perdas_da_troca <- function() importacao_perdas(
    reestruturacao = dataset_ativo_rv()$fonte, pipeline = pipeline_rv(),
    bases = registro_bases_rv(), execucoes = registro_execucoes_rv(),
    textos = any(vapply(c("autores_documento", "introducao", "metodos", "discussao", "conclusao"), function(campo)
      nzchar(trimws(input[[paste0("comunicacao-", campo)]] %||% "")), logical(1))))

  observe({
    chave <- fonte_desejada()
    isolate({
      if (identical(chave, fonte_rv()$chave)) {
        # A tela voltou ao que está em uso (é o que faz o Cancelar).
        restaurando_rv(FALSE); troca_pendente_rv(NULL); removeNotification("erro_leitura")
        return()
      }
      if (restaurando_rv()) return()
      perdas <- perdas_da_troca()
      novo <- tryCatch(abrir_fonte(chave), error = function(e) e)
      if (inherits(novo, "error")) {
        # Com trabalho feito, os dados atuais ficam. Sem ele, a tela esvazia, para
        # não mostrar o arquivo anterior como se fosse o novo.
        ficam <- length(perdas) > 0
        showNotification(paste("Não foi possível ler este arquivo.", conditionMessage(novo),
          if (ficam) paste0("Os dados que já estavam abertos continuam em uso: ", fonte_rv()$rotulo, ".")),
          type = "error", duration = NULL, id = "erro_leitura")
        if (!ficam) trocar_conjunto(list(df = NULL))
        return()
      }
      removeNotification("erro_leitura")
      if (!length(perdas)) { trocar_conjunto(novo); return() }
      if (!is.null(dataset_ativo_rv()) && !is.null(base_externa_rv()) && setequal(names(novo$df), names(raw_data())))
        novo$organizada <- importacao_refazer_organizacao(base_externa_rv(), dataset_ativo_rv()$df, current_data(),
          dados_com_tipos(novo$df, lapply(novo$df, detect_col_type)))
      troca_pendente_rv(novo)
      showModal(importacao_modal_troca(perdas,
        if (!is.null(chave$n) && identical(chave$n, fonte_rv()$chave$n)) paste(novo$rotulo, "com outra leitura") else novo$rotulo,
        tem_analises = length(registro_execucoes_rv()) > 0, manter = mesmas_colunas(novo)))
    })
  })

  # Cancelar: as entradas voltam ao conjunto em uso; o trabalho não é tocado.
  desfazer_troca <- function() {
    fonte <- fonte_rv(); chave <- fonte$chave
    troca_pendente_rv(NULL); restaurando_rv(TRUE); removeModal()
    updateRadioButtons(session, "data_source", selected = if (identical(chave$source, "package")) "package" else "local")
    if (identical(chave$source, "package")) {
      updateRadioButtons(session, "package_origem", selected = chave$package_origem)
    } else updateSelectizeInput(session, "package_dataset", selected = "")
    if (identical(chave$source, "package")) {
      updateSelectizeInput(session, "package_dataset", choices = exemplos_escolhas(chave$package_origem),
        selected = chave$package_dataset)
    }
    arq <- fonte$arquivo
    arquivo_rv(arq)
    if (identical(chave$source, "local") && !is.null(arq)) {
      id <- function(nome) paste0(nome, "_", arq$n)
      if (length(arq$abas)) updateSelectizeInput(session, id("leitura_aba"), selected = chave$excel_sheet)
      updateNumericInput(session, id_linha(arq, chave$excel_sheet), value = chave$linha_cabecalho)
      updateCheckboxInput(session, id("leitura_vazios"), value = chave$vazios)
      if (identical(arq$tipo, "csv")) {
        updateRadioButtons(session, id("leitura_sep"), selected = chave$csv_sep)
        updateRadioButtons(session, id("leitura_dec"), selected = chave$csv_dec)
        updateCheckboxInput(session, id("leitura_cabecalho"), value = chave$csv_header)
      }
    }
    # O navegador repõe o nome do arquivo no campo e avisa quando terminou.
    session$sendCustomMessage("trilha-restaurar-arquivo", list(nome = arq$name %||% "", vez = as.numeric(Sys.time())))
  }
  observeEvent(input$troca_restaurada, restaurando_rv(FALSE))
  observeEvent(input$troca_cancelar, {
    desfazer_troca()
    showNotification("Nada mudou: os dados e o trabalho continuam os mesmos.", type = "message", duration = 5)
  })
  observeEvent(input$troca_projeto, {
    desfazer_troca()
    bslib::nav_select("main_navbar", "Montar o Projeto R", session = session)
  })
  observeEvent(input$troca_manter, {
    novo <- troca_pendente_rv(); req(novo)
    troca_pendente_rv(NULL); removeModal()
    corrigir_conjunto(novo)
  })
  observeEvent(input$troca_confirmar, {
    novo <- troca_pendente_rv(); req(novo)
    troca_pendente_rv(NULL); removeModal()
    trocar_conjunto(novo)
  })

  # Sem nenhum arquivo, abre a planilha de exemplo que vem com a Trilha.
  observe({
    padrao <- "dados/datasets-projetos.xlsx"
    if (is.null(raw_data()) && is.null(arquivo_rv()) && !identical(input$data_source, "package") && file.exists(padrao)) {
      tryCatch({
        abas <- excel_sheets(padrao)
        info <- list(source = "local", file_name = basename(padrao), datapath = padrao,
          excel_sheet = if (length(abas) >= 3) abas[3] else abas[1])
        trocar_conjunto(list(df = as.data.frame(read_excel(padrao, sheet = info$excel_sheet)), info = info,
          chave = list(source = "padrao"), rotulo = "Arquivo Padrão", conferencia = list()))
      }, error = function(e) NULL)
    }
  })

  output$conferencia_importacao <- renderUI(importacao_conferencia_ui(fonte_rv()$conferencia %||% list()))

  # Exibe a tabela de dados
  output$data_preview_table <- renderDT({
    df <- current_data()
    req(df)
    datatable(df, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE,
      language = preparo_idioma_tabela(ncol(df))))
  })
  
  # ---- Resumo dos Dados: tabela "glimpse" + detalhe da variável -------------
  resumo_glimpse_df <- reactive({
    df <- current_data()
    req(df, ncol(df) > 0)
    resumo_glimpse(df)
  })

  output$resumo_variaveis_tabela <- renderDT({
    tab <- resumo_glimpse_df()
    datatable(tab, rownames = FALSE, fillContainer = FALSE, class = "compact nowrap",
      selection = list(mode = "single", selected = 1, target = "row"),
      options = list(paging = FALSE, dom = "ti", scrollX = TRUE,
        scrollY = "220px", scrollCollapse = TRUE, ordering = FALSE,
        columnDefs = list(list(targets = 2, width = "170px")),
        language = preparo_idioma_tabela(ncol(tab)))) |>
      formatStyle("Classe", fontFamily = "monospace", color = "#2E7D8F", fontWeight = "bold") |>
      formatStyle("Ausentes", color = styleEqual("0", "#6C757D", default = "#E76F51"))
  })

  # Variável escolhida: a linha clicada (ou a primeira, ao abrir).
  resumo_variavel_escolhida <- reactive({
    df <- current_data(); req(df, ncol(df) > 0)
    i <- input$resumo_variaveis_tabela_rows_selected
    if (length(i) == 0 || i > ncol(df)) i <- 1
    names(df)[i]
  })

  output$resumo_variavel_detalhe <- renderUI({
    df <- current_data(); req(df)
    nome <- resumo_variavel_escolhida()
    x <- df[[nome]]
    n <- length(x); na <- sum(is.na(x)); v <- x[!is.na(x)]
    linha <- function(rotulo, valor) tags$tr(tags$td(tags$b(rotulo)), tags$td(valor))

    if (is.numeric(x)) {
      v <- v[is.finite(v)]
      q <- if (length(v)) stats::quantile(v, c(.25, .5, .75), names = FALSE) else rep(NA, 3)
      m <- if (length(v)) mean(v) else NA
      dp <- if (length(v) > 1) stats::sd(v) else NA
      assim <- if (length(v) > 2 && isTRUE(dp > 0)) mean((v - m)^3) / dp^3 else NA
      leitura_assim <- if (is.na(assim)) "" else if (abs(assim) < 0.5) " (quase simétrica)"
        else if (assim > 0) " (cauda à direita)" else " (cauda à esquerda)"
      linhas <- list(
        linha("Mínimo", resumo_num(if (length(v)) min(v) else NA)),
        linha("1º quartil", resumo_num(q[1])),
        linha("Mediana", resumo_num(q[2])),
        linha("Média", resumo_num(m)),
        linha("3º quartil", resumo_num(q[3])),
        linha("Máximo", resumo_num(if (length(v)) max(v) else NA)),
        linha("Desvio padrão", resumo_num(dp)),
        linha("CV", if (isTRUE(m != 0) && !is.na(dp)) paste0(resumo_num(100 * dp / abs(m), 3), "%") else "—"),
        linha("Assimetria", paste0(resumo_num(assim, 2), leitura_assim)),
        linha("Zeros", sum(v == 0))
      )
    } else if (inherits(x, c("Date", "POSIXt"))) {
      linhas <- list(
        linha("Primeira data", if (length(v)) format(min(v)) else "—"),
        linha("Última data", if (length(v)) format(max(v)) else "—"),
        linha("Datas distintas", length(unique(v)))
      )
    } else {
      freq <- sort(table(as.character(v)), decreasing = TRUE)
      linhas <- c(
        list(linha("Categorias", length(freq)),
             linha("Mais frequente", if (length(freq)) sprintf("%s (%d)", names(freq)[1], freq[[1]]) else "—")),
        lapply(utils::head(seq_along(freq), 8), function(k)
          linha(paste0("  ", names(freq)[k]),
                sprintf("%d (%s%%)", freq[[k]], resumo_num(100 * freq[[k]] / length(v), 3)))),
        if (length(freq) > 8) list(linha("…", sprintf("mais %d categorias", length(freq) - 8)))
      )
    }

    layout_columns(
      col_widths = c(5, 7),
      div(
        h6(style = "color:#0F3B5F; font-weight:700; margin-bottom:4px;",
           icon("magnifying-glass-chart"), " ", nome),
        p(class = "small text-muted mb-2",
          code(resumo_classe(x)), " · ", exploracao_tipo_variavel(x, nome),
          sprintf(" · %d válidos, %d ausentes", n - na, na)),
        tags$table(class = "table table-sm table-striped", style = "font-size:0.85rem;",
                   tags$tbody(linhas))
      ),
      plotOutput("resumo_variavel_grafico", height = "280px")
    )
  })

  output$resumo_variavel_grafico <- renderPlot({
    df <- current_data(); req(df)
    nome <- resumo_variavel_escolhida()
    x <- df[[nome]]
    validate(need(any(!is.na(x)), "Esta variável só tem valores ausentes."))
    oc <- cores_ocean()
    if (is.numeric(x)) {
      desenhar_distribuicao(df, nome, tipo = "densidade") +
        ggplot2::geom_rug(color = oc[["NAVY"]], alpha = .35, na.rm = TRUE) +
        ggplot2::labs(title = paste("Distribuição de", nome), subtitle = NULL)
    } else if (inherits(x, c("Date", "POSIXt"))) {
      ggplot(data.frame(x = x[!is.na(x)]), aes(x = x)) +
        geom_histogram(bins = 20, fill = oc[["SEAFOAM"]], color = "white") +
        tema_ocean() + labs(title = paste("Datas de", nome), x = nome, y = "Frequência")
    } else {
      # Categorias: as 15 mais frequentes, em barras horizontais, ou a ordem escolhida no preparo.
      ordenada <- is.factor(x) && is.unsorted(levels(x))
      freq <- table(if (ordenada) droplevels(x) else as.character(x))
      if (!ordenada) freq <- sort(freq, decreasing = TRUE)
      freq <- utils::head(freq, 15)
      tab <- data.frame(cat = factor(names(freq), levels = rev(names(freq))), n = as.integer(freq))
      ggplot(tab, aes(x = n, y = cat)) +
        geom_col(fill = oc[["TEAL"]]) +
        geom_text(aes(label = n), hjust = -0.2, size = 3.5, color = oc[["NAVY"]]) +
        scale_x_continuous(expand = expansion(mult = c(0, .12))) +
        tema_ocean() + labs(title = paste("Frequência de", nome), x = "Contagem", y = NULL)
    }
  })

  # ---- Panorama do conjunto (coluna da direita) ------------------------------
  output$dataset_panorama <- renderUI({
    df <- current_data(); req(df)
    n <- nrow(df); p <- ncol(df)
    tipos <- vapply(names(df), function(nm) exploracao_tipo_variavel(df[[nm]], nm), character(1))
    n_num <- sum(grepl("^Numérica", tipos)); n_cat <- sum(grepl("^Categórica", tipos))
    n_outros <- p - n_num - n_cat
    na_total <- sum(is.na(df))
    completas <- sum(stats::complete.cases(df))
    duplicadas <- sum(duplicated(df))
    na_col <- colSums(is.na(df)); na_col <- sort(na_col[na_col > 0], decreasing = TRUE)
    constantes <- names(df)[vapply(df, function(x) length(unique(x[!is.na(x)])) <= 1, logical(1))]
    pct <- function(a, b) if (b == 0) "0%" else paste0(resumo_num(100 * a / b, 3), "%")
    linha <- function(rotulo, valor) tags$tr(tags$td(tags$b(rotulo)), tags$td(valor))

    conjunto <- fonte_rv()$info$package_dataset
    titulo <- if (isTRUE(conjunto %in% names(clara_titulos))) clara_titulos[[conjunto]]

    avisos <- list(
      if (duplicadas > 0) tags$li(sprintf("%d linha(s) repetida(s): em Preparar base compartilhada, use Limpeza > Remover duplicatas.", duplicadas)),
      if (length(na_col)) tags$li(sprintf("Ausentes em: %s.",
        paste(sprintf("%s (%d)", utils::head(names(na_col), 4), utils::head(na_col, 4)), collapse = ", "))),
      if (length(constantes)) tags$li(sprintf("Coluna(s) com um só valor: %s.", paste(constantes, collapse = ", "))),
      if (n_outros > 0) tags$li("Há colunas de data ou de tipo incomum: confira em Preparar base compartilhada.")
    )
    avisos <- Filter(Negate(is.null), avisos)

    tagList(
      h6("Panorama do conjunto", style = "color: #0d6efd; font-weight: 700; margin-bottom: 8px;"),
      if (!is.null(titulo)) p(style = "font-size:0.85rem; margin-bottom:6px;",
        icon("book"), " ", em(titulo), br(),
        span(class = "text-muted small", "Documentação: ",
             code(paste0("?clara::", conjunto)))),
      tags$table(class = "table table-sm table-borderless", style = "margin-bottom: 6px; font-size: 0.85rem;",
        tags$tbody(
          linha("Numéricas:", n_num),
          linha("Categóricas:", n_cat),
          if (n_outros > 0) linha("Datas/outras:", n_outros),
          linha("Células ausentes:", sprintf("%d (%s)", na_total, pct(na_total, n * p))),
          linha("Linhas completas:", sprintf("%d (%s)", completas, pct(completas, n))),
          linha("Linhas repetidas:", duplicadas),
          linha("Memória:", format(utils::object.size(df), units = "auto"))
        )),
      if (length(avisos)) div(class = "alert alert-warning",
        style = "padding: 8px 10px; font-size: 0.8rem; margin-bottom: 0;",
        icon("triangle-exclamation"), " Para conferir:",
        tags$ul(style = "padding-left: 16px; margin: 4px 0 0;", avisos))
      else div(class = "small", style = "color:#2E7D8F;",
        icon("circle-check"), " Sem ausentes, repetições ou colunas constantes.")
    )
  })
  # Informações de importação reativas para exportação de código
  import_info <- reactive({
    c(fonte_rv()$info %||% list(source = "local"), list(
      preparo_importacao = list(
        colunas = names(raw_data()), tipos = col_types_rv(),
        colunas_originais = names(raw_data()),
        classes_originais = lapply(raw_data(), function(x) class(x)[[1]])
      )
    ))
  })

  codigo_importacao <- reactive({
    req(raw_data())
    preparo_codigo_importacao(import_info())
  })
  output$codigo_importacao <- renderText(codigo_importacao())
  output$baixar_codigo_importacao <- downloadHandler(
    filename = function() "importar_dados.R",
    content = function(file) writeLines(codigo_importacao(), file, useBytes = TRUE)
  )

  # ============================================================================
  # DATASET ATIVO PARA AS ANÁLISES  (Fase 2)
  # Preparar base compartilhada é a camada MAIS EXTERNA do dataset ativo. Resolução:
  #   importados (current_data)
  #     -> Pivotar/Separar/Criar e Editar promovem via dataset_ativo_rv -> base_resolvida
  #     -> replay(base_resolvida, pipeline_rv)                     -> dados_analise
  # REGRA anti-dupla-aplicação: os módulos estruturais e a Trilha leem
  # base_resolvida (pré-trilha), NUNCA dados_analise. A Trilha é a última camada.
  # ============================================================================
  dataset_ativo_rv <- reactiveVal(NULL)   # NULL = usar dados importados
  pipeline_rv      <- reactiveVal(list()) # trilha de preparo (lista de etapas)
  base_externa_rv  <- reactiveVal(NULL)   # provenance da base promovida (Arrumar): list(fonte, codigo)
  registro_bases_rv <- reactiveVal(bases_vazio()) # Fase 3A: ramos diretos de dados_analise
  cache_bases_rv <- reactiveVal(bases_cache_vazio()) # Fase 3A.1: resultados somente em memória
  revisao_dados_analise_rv <- reactiveVal(1L)
  registro_execucoes_rv <- reactiveVal(execucoes_vazio()) # Fase 3C: cliques explícitos
  contador_execucoes_rv <- reactiveVal(0L) # IDs monotônicos durante a sessão/dataset
  # Ficha de planejamento (contrato 1, modules/ficha_planejamento.R). O
  # delineamento, Quantos coletar e Como sortear preenchem suas partes; a
  # planilha de coleta, as análises e o Projeto R leem este mesmo objeto.
  ficha_delineamento_rv <- reactiveVal(NULL)

  # Base sobre a qual a trilha atua (importados ou resultado promovido).
  base_resolvida <- reactive({
    da <- dataset_ativo_rv()
    if (is.null(da)) current_data() else da$df
  })

  # Replay da trilha (uma vez só): devolve df + erros por etapa.
  replay_res <- reactive({ replay_pipeline(base_resolvida(), pipeline_rv()) })

  # Dataset que TODAS as análises leem (base_resolvida + trilha).
  dados_analise <- reactive({ replay_res()$df })

  # A revisão acompanha as FONTES de dados_analise, não sua mera leitura. Assim,
  # abrir uma prévia ou recalcular um ramo nunca o torna obsoleto imediatamente.
  # Na Fase 3C, análises registradas usarão o mesmo número para pedir atualização.
  observeEvent(list(current_data(), dataset_ativo_rv(), pipeline_rv()), {
    revisao_dados_analise_rv(revisao_dados_analise_rv() + 1L)
    aviso <- importacao_aviso_mudanca(registro_bases_rv(), registro_execucoes_rv())
    if (length(aviso)) showNotification(aviso, type = "warning", duration = 10, id = "compartilhada_mudou")
  }, ignoreInit = TRUE)

  # Callback usado pelos módulos estruturais ao confirmar a mudança compartilhada.
  promover_dataset <- function(df, fonte, codigo = NULL, acumular_codigo = FALSE) {
    anterior <- base_externa_rv()
    codigo_final <- codigo
    if (isTRUE(acumular_codigo) &&
        !is.null(anterior$codigo) && nzchar(anterior$codigo) &&
        !is.null(codigo) && nzchar(codigo)) {
      codigo_final <- paste(
        anterior$codigo,
        "",
        sprintf("# Etapa seguinte: %s", fonte),
        codigo,
        sep = "\n"
      )
    }
    dataset_ativo_rv(list(df = df, fonte = fonte))
    base_externa_rv(
      if (!is.null(codigo_final) && nzchar(codigo_final)) {
        list(fonte = fonte, codigo = codigo_final,
          codigo_sequencial = if (!is.null(attr(codigo, "etapas")))
            c(if (isTRUE(acumular_codigo)) anterior$codigo_sequencial, attr(codigo, "etapas")) else NULL)
      } else {
        NULL
      }
    )
    showNotification(sprintf("Base Compartilhada atualizada por: %s (%d linhas x %d colunas).",
                             fonte, nrow(df), ncol(df)), type = "message", duration = 6)
  }

  # Empilhar, alargar, separar, criar e organizar variáveis são mudanças
  # estruturais encadeáveis. Todas passam por este único ponto para preservar
  # a ordem e o código na trilha da Base Compartilhada.
  adicionar_mudanca_compartilhada <- function(df, fonte, codigo = NULL) {
    promover_dataset(
      df, fonte, codigo,
      acumular_codigo = TRUE
    )
  }

  # Voltar aos dados importados
  observeEvent(input$voltar_importados, {
    dataset_ativo_rv(NULL); base_externa_rv(NULL)
    showNotification("Análises voltaram aos dados importados.", type = "message", duration = 4)
  })

  # --- CHAMADA DO MÓDULO DE REGRESSÃO ---
  # Fase 3B.3: um resolvedor leve por análise. Ele só oferece a base
  # compartilhada e ramos cujo preparo já foi finalizado e recalculado. Não há
  # replay aqui: o módulo recebe o data.frame pronto do cache da Fase 3A.1.
  seletor_lines <- mod_seletor_base_analise_server(
    "base_lines", dados_analise, registro_bases_rv, cache_bases_rv,
    revisao_dados_analise_rv, finalidade_preferida = "graficos",
    nome_analise = "O Gráfico de Linhas"
  )

  
  # --- CHAMADA DOS MÓDULOS DE REGRESSÃO NÃO LINEAR ---
  # Um painel por curva, todos com o mesmo servidor (curva_painel_server); o id
  # do painel da logística difere do nome da curva, para não se confundir com o
  # da regressão logística.
  curvas_dos_paineis <- c(potencia = "potencia", von_bertalanffy = "von_bertalanffy", logistico = "logistica",
                          exponencial = "exponencial", logaritmica = "logaritmica", polinomial = "polinomial")
  lapply(names(curvas_dos_paineis), function(id) iniciar_sob_demanda(id, function() {
    curva_painel_server(id, curvas_dos_paineis[[id]], dados_analise, import_info, registro_bases_rv, cache_bases_rv,
                        revisao_dados_analise_rv, registro_execucoes_rv, contador_execucoes_rv)
  }))
  iniciar_sob_demanda("fluxo_regressao_multipla", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_regressao_multipla", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A regressão múltipla"
    )
    analise <- mod_regressao_multipla_server("regressao_multipla", seletor$dados)
    mod_registrar_execucao_server(
      "registrar_regressao_multipla", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "regressao_multipla", "A regressão múltipla"
    )
  })
  iniciar_sob_demanda("fluxo_doses", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_doses", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A análise das doses"
    )
    analise <- mod_doses_server("doses", seletor$dados)
    mod_registrar_execucao_server(
      "registrar_doses", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "doses", "A análise das doses"
    )
  })
  iniciar_sob_demanda("fluxo_tendencia", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_tendencia", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A tendência no tempo"
    )
    analise <- mod_tendencia_server("tendencia", seletor$dados)
    mod_registrar_execucao_server(
      "registrar_tendencia", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "tendencia", "A tendência no tempo"
    )
  })
  iniciar_sob_demanda("fluxo_superficie", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_superficie", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A superfície de resposta"
    )
    analise <- mod_superficie_server("superficie", seletor$dados)
    mod_registrar_execucao_server(
      "registrar_superficie", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "superficie", "A superfície de resposta"
    )
  })
  iniciar_sob_demanda("regressao_contagem", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_regressao_contagem", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A regressão de contagem"
    )
    analise <- mod_regressao_contagem_server("regressao_contagem", seletor$dados)
    mod_registrar_execucao_server(
      "registrar_regressao_contagem", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "regressao_contagem", "A regressão de contagem"
    )
  })
  iniciar_sob_demanda("discovery", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_discovery", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "Comparar curvas"
    )
    mod_model_discovery_server("discovery", seletor$dados)
  })

  # --- CHAMADAS DOS MÓDULOS DE DESCRIÇÃO DE DADOS ---
  ficha_exploracao_rv <- reactiveVal(list())
  descricao_areas <- lapply(names(descricao_catalogo()), function(area) {
    mod_descrevendo_dados_server(
      paste0("descricao_", area), area, dados_analise, registro_bases_rv,
      cache_bases_rv, revisao_dados_analise_rv, registro_execucoes_rv,
      contador_execucoes_rv, ficha_rv = ficha_exploracao_rv
    )
  })
  iniciar_sob_demanda("proporcao_uma", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_proporcao_uma", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "Uma proporção"
    )
    proporcao_uma <- mod_referencia_server("proporcao_uma", "uma", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_proporcao_uma", proporcao_uma$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "proporcao_uma", "Uma proporção"
    )
  })
  iniciar_sob_demanda("proporcao_duas", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_proporcao_duas", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "Duas proporções"
    )
    proporcao_duas <- mod_proporcoes_server("proporcao_duas", "duas", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_proporcao_duas", proporcao_duas$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "proporcao_duas", "Duas proporções"
    )
  })
  iniciar_sob_demanda("qui_aderencia", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_qui_aderencia", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A Aderência"
    )
    qui_aderencia <- mod_referencia_server("qui_aderencia", "aderencia", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_qui_aderencia", qui_aderencia$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "qui_quadrado_aderencia", "A Aderência"
    )
  })
  iniciar_sob_demanda("mcnemar", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_mcnemar", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "O McNemar"
    )
    mcnemar <- mod_proporcoes_server("mcnemar", "mcnemar", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_mcnemar", mcnemar$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "mcnemar", "O McNemar"
    )
  })
  grafico_linhas <- mod_lines_server("lines", seletor_lines$dados, import_info)
  mod_exploracao_visual_server("visual_histograma", dados_analise, "histograma", ficha_rv = ficha_exploracao_rv)
  mod_exploracao_visual_server("visual_caixa", dados_analise, "caixa_violino", ficha_rv = ficha_exploracao_rv)
  mod_exploracao_visual_server("visual_dispersao", dados_analise, "dispersao", ficha_rv = ficha_exploracao_rv)
  mod_exploracao_visual_server("visual_barras", dados_analise, "barras", ficha_rv = ficha_exploracao_rv)
  mod_exploracao_visual_server("visual_matriz", dados_analise, "matriz", ficha_rv = ficha_exploracao_rv)
  mod_exploracao_visual_server("visual_calor", dados_analise, "calor", ficha_rv = ficha_exploracao_rv)
  iniciar_sob_demanda("mapa", function() {
    mod_mapa_server("mapa", dados_analise, import_info)
  })
  mod_mapa_pontos_server("mapa_pontos", dados_analise, import_info, "pontos")
  iniciar_sob_demanda("mapa_bolhas", function() {
    mod_mapa_pontos_server("mapa_bolhas", dados_analise, import_info, "bolhas")
  })
  iniciar_sob_demanda("descritiva", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_descritiva", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A descrição"
    )
    descritiva <- mod_descritiva_server("descritiva", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_descritiva", descritiva$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "estatistica_descritiva", "A descrição"
    )
  })
  iniciar_sob_demanda("correlacao", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_correlacao", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A correlação"
    )
    correlacao <- mod_correlacao_server("correlacao", seletor$dados, import_info)
    mod_registrar_execucao_server(
      "registrar_correlacao", correlacao$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "correlacao", "A correlação"
    )
  })
  comunicacao_resultados <- mod_comunicacao_server(
    "comunicacao", dados_analise, import_info,
    registro_execucoes_rv, registro_bases_rv, cache_bases_rv,
    revisao_dados_analise_rv, projeto_rv = projeto_novo_rv,
    dados_brutos_rv = raw_data,
    base_resolvida_rv = base_resolvida,
    pipeline_rv = pipeline_rv,
    base_externa_rv = base_externa_rv,
    ficha_rv = ficha_delineamento_rv
  )
  mod_laboratorio_server("laboratorio")
  mod_lab_tlc_server("lab_tlc")
  mod_lab_anova_server("lab_anova")
  mod_lab_teste_t_server("lab_teste_t")
  mod_lab_ml_dois_server("lab_ml_dois")
  mod_lab_ml_saltos_server("lab_ml_saltos")

  # --- CHAMADA DO MÓDULO PARAMÉTRICO ---
  iniciar_sob_demanda("fluxo_repetidas", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_repetidas", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "A ANOVA de medidas repetidas"
    )
    analise <- mod_repetidas_server("repetidas", seletor$dados, import_info, "anova_medidas_repetidas")
    mod_registrar_execucao_server(
      "registrar_repetidas", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "anova_medidas_repetidas", "A ANOVA de medidas repetidas"
    )
  })
  iniciar_sob_demanda("qui_variancia", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_qui_variancia", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "O teste de uma variância"
    )
    analise <- mod_variancias_server("qui_variancia", seletor$dados, "uma")
    mod_registrar_execucao_server(
      "registrar_qui_variancia", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "qui_quadrado_variancia", "O teste de uma variância"
    )
  })
  iniciar_sob_demanda("teste_f_variancias", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_teste_f_variancias", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral", nome_analise = "A comparação de duas variâncias"
    )
    analise <- mod_variancias_server("teste_f_variancias", seletor$dados, "duas")
    mod_registrar_execucao_server(
      "registrar_teste_f_variancias", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "teste_f_variancias", "A comparação de duas variâncias"
    )
  })

  # --- CHAMADAS DOS NOVOS MÓDULOS ---
  # Como sortear a amostra: sorteio sobre o marco amostral, antes da coleta.
  # O mesmo resultado alimenta a ficha de coleta dos delineamentos observacionais.
  sorteio_planejado <- mod_sortear_amostra_server("sortear_amostra", ficha_destino_rv = ficha_delineamento_rv)
  # Menus de planejamento sob demanda: o servidor só começa quando o menu é
  # aberto (iniciar_sob_demanda, em modules/paineis_sob_demanda.R).
  iniciar_sob_demanda("quantos_coletar", function() {
    mod_quantos_coletar_server("quantos_coletar", ficha_rv = ficha_delineamento_rv)
    mod_n_poder_server("quantos_coletar-poder", ficha_destino_rv = ficha_delineamento_rv)
    # As quatro abas novas do Quanto amostrar, todas gravando na mesma ficha.
    mod_n_media_server("quantos_coletar-media", ficha_destino_rv = ficha_delineamento_rv)
    mod_n_proporcao_server("quantos_coletar-proporcao", ficha_destino_rv = ficha_delineamento_rv)
    mod_n_duas_prop_server("quantos_coletar-duas_prop", ficha_destino_rv = ficha_delineamento_rv)
    mod_n_correlacao_server("quantos_coletar-correlacao", ficha_destino_rv = ficha_delineamento_rv)
  })
  mod_conceitos_coleta_server("conceitos_coleta", on_abrir = function(alvo) {
    bslib::nav_select("main_navbar", selected = alvo, session = session)
  })
  # As três operações estruturais leem a Base Compartilhada resolvida. Assim,
  # podem ser encadeadas sem retornar silenciosamente aos dados importados.
  mod_arrumar_server(
    "arrumar_emp", base_resolvida, import_info,
    modo_fixo = "empilhar", on_usar = adicionar_mudanca_compartilhada, base_externa_rv = base_externa_rv
  )
  mod_arrumar_server(
    "arrumar_wider", base_resolvida, import_info,
    modo_fixo = "alargar", on_usar = adicionar_mudanca_compartilhada, base_externa_rv = base_externa_rv
  )
  mod_arrumar_server(
    "arrumar_sep", base_resolvida, import_info,
    modo_fixo = "separar", on_usar = adicionar_mudanca_compartilhada, base_externa_rv = base_externa_rv
  )
  # Selecionar, renomear, tipar e recodificar ficam centralizados neste módulo.
  # Ele lê o resultado do preparo para permitir renomear também variáveis calculadas.
  organizacao_compartilhada <- mod_organizar_variaveis_server(
    "organizar_variaveis", dados_analise,
    on_etapa = function(etapa) {
      if (length(replay_res()$erros)) {
        showNotification("Corrija as etapas com erro antes de adicionar ajustes.", type = "error")
        return(invisible(FALSE))
      }
      pipeline_rv(c(pipeline_rv(), list(etapa)))
      showNotification("Etapa de variáveis adicionada à Base Compartilhada.", type = "message")
    }
  )
  preparo_compartilhado <- mod_preparar_compartilhada_server(
    "preparar_compartilhada", dados_analise, replay_res, pipeline_rv,
    base_externa_rv, organizacao_compartilhada, import_info = import_info
  )
  mod_tratar_server("tratar", base_resolvida, replay_res, pipeline_rv, import_info,
                   base_externa_rv, grupo_rv = preparo_compartilhado$grupo)
  # Fases 3A/3B: cadastro, receita e replay lazy de ramos em estrela. Na 3B.3,
  # os módulos prioritários consomem os caches por meio dos seletores acima.
  bases_derivadas <- mod_bases_derivadas_server(
    "bases_derivadas", dados_analise, registro_bases_rv, cache_bases_rv,
    revisao_dados_analise_rv, codigo_compartilhada_rv = preparo_compartilhado$codigo
  )
  iniciar_sob_demanda("fluxo_ancova", function() {
    seletor_ancova <- mod_seletor_base_analise_server(
      "base_ancova", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "A ANCOVA"
    )
    ancova <- mod_ancova_server("ancova", seletor_ancova$dados, import_info)
    registro_ancova <- mod_registrar_execucao_server(
      "registrar_ancova", ancova$estado_execucao, seletor_ancova$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "ancova", "A ANCOVA"
    )
  })

  # --- MÓDULOS DE TESTES NÃO PARAMÉTRICOS (um por item de menu; qui-quadrado usa a tabela preparada) ---
  iniciar_sob_demanda("fluxo_friedman", function() {
    seletor <- mod_seletor_base_analise_server(
      "base_friedman", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "O teste de Friedman"
    )
    analise <- mod_repetidas_server("friedman", seletor$dados, import_info, "friedman")
    mod_registrar_execucao_server(
      "registrar_friedman", analise$estado_execucao, seletor$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "friedman", "O teste de Friedman"
    )
  })

  # Fase 3C: o registro só acontece por clique. Cada módulo fornece um estado
  # leve; o registrador acrescenta o vínculo com a base e congela os parâmetros.
  iniciar_sob_demanda("fluxo_regression", function() {
    seletor_regression <- mod_seletor_base_analise_server(
      "base_regression", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral",
      nome_analise = "A Regressão Linear"
    )
    regressao_linear <- mod_regression_server(
      "regression", seletor_regression$dados, import_info,
      base_contexto_externo = seletor_regression$contexto
    )
    registro_regression <- mod_registrar_execucao_server(
      "registrar_regression", regressao_linear$estado_execucao, seletor_regression$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "regression", "A Regressão Linear"
    )
  })
  iniciar_sob_demanda("fluxo_logistic_regression", function() {
    seletor_logistic <- mod_seletor_base_analise_server(
      "base_logistic", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "reg_logistica",
      nome_analise = "A Regressão Logística binária"
    )
    regressao_logistica <- mod_logistica_server("logistic_regression", seletor_logistic$dados, import_info)
    registro_logistic <- mod_registrar_execucao_server(
      "registrar_logistic", regressao_logistica$estado_execucao, seletor_logistic$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "logistic_regression", "A Regressão Logística binária"
    )
  })
  iniciar_sob_demanda("fluxo_parametric", function() {
    seletor_parametric <- mod_seletor_base_analise_server(
      "base_parametric", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "geral",
      nome_analise = "O Teste t"
    )
    teste_t <- mod_parametric_server("parametric", seletor_parametric$dados, import_info)
    registro_parametric <- mod_registrar_execucao_server(
      "registrar_parametric", teste_t$estado_execucao, seletor_parametric$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "parametric", "O Teste t"
    )
  })
  registro_lines <- mod_registrar_execucao_server(
    "registrar_lines", grafico_linhas$estado_execucao, seletor_lines$contexto,
    registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
    registro_bases_rv, cache_bases_rv, "lines", "O Gráfico de Linhas"
  )
  iniciar_sob_demanda("fluxo_np_qui", function() {
    seletor_np_qui <- mod_seletor_base_analise_server(
      "base_np_qui", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "qui_quadrado",
      nome_analise = "O Qui-quadrado"
    )
    qui_quadrado <- mod_qui_quadrado_server("np_qui", seletor_np_qui$dados, import_info)
    registro_np_qui <- mod_registrar_execucao_server(
      "registrar_np_qui", qui_quadrado$estado_execucao, seletor_np_qui$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "np_qui_quadrado", "O Qui-quadrado"
    )
  })
  iniciar_sob_demanda("fluxo_np_mw", function() {
    seletor_np_mw <- mod_seletor_base_analise_server(
      "base_np_mw", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "O Mann-Whitney"
    )
    mann_whitney <- mod_nonparametric_server("np_mw", seletor_np_mw$dados, import_info, "mannwhitney")
    registro_np_mw <- mod_registrar_execucao_server(
      "registrar_np_mw", mann_whitney$estado_execucao, seletor_np_mw$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "np_mann_whitney", "O Mann-Whitney"
    )
  })
  iniciar_sob_demanda("fluxo_np_wil", function() {
    seletor_np_wil <- mod_seletor_base_analise_server(
      "base_np_wil", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "O Wilcoxon pareado"
    )
    wilcoxon_pareado <- mod_nonparametric_server("np_wil", seletor_np_wil$dados, import_info, "wilcoxon")
    registro_np_wil <- mod_registrar_execucao_server(
      "registrar_np_wil", wilcoxon_pareado$estado_execucao, seletor_np_wil$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "np_wilcoxon_pareado", "O Wilcoxon pareado"
    )
  })
  iniciar_sob_demanda("fluxo_np_kw", function() {
    seletor_np_kw <- mod_seletor_base_analise_server(
      "base_np_kw", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, nome_analise = "O Kruskal-Wallis"
    )
    kruskal_wallis <- mod_nonparametric_server("np_kw", seletor_np_kw$dados, import_info, "kruskal")
    registro_np_kw <- mod_registrar_execucao_server(
      "registrar_np_kw", kruskal_wallis$estado_execucao, seletor_np_kw$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "np_kruskal_wallis", "O Kruskal-Wallis"
    )
  })
  iniciar_sob_demanda("fluxo_anova", function() {
    seletor_anova <- mod_seletor_base_analise_server(
      "base_anova", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "anova",
      nome_analise = "A ANOVA"
    )
    anova_resultado <- mod_anova_server("anova", seletor_anova$dados, import_info, ficha_rv = ficha_delineamento_rv)
    registro_anova <- mod_registrar_execucao_server(
      "registrar_anova", anova_resultado$estado_execucao, seletor_anova$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "anova", "A ANOVA"
    )
  })
  iniciar_sob_demanda("fluxo_anova_mista", function() {
    seletor_anova_mista <- mod_seletor_base_analise_server(
      "base_anova_mista", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "anova",
      nome_analise = "A ANOVA com subamostras"
    )
    anova_mista_resultado <- mod_anova_mista_server(
      "anova_mista", seletor_anova_mista$dados, ficha_delineamento_rv
    )
    registro_anova_mista <- mod_registrar_execucao_server(
      "registrar_anova_mista", anova_mista_resultado$estado_execucao,
      seletor_anova_mista$contexto, registro_execucoes_rv, contador_execucoes_rv,
      revisao_dados_analise_rv, registro_bases_rv, cache_bases_rv,
      "anova_mista", "A ANOVA com subamostras"
    )
  })
  iniciar_sob_demanda("fluxo_anova2", function() {
    seletor_anova2 <- mod_seletor_base_analise_server(
      "base_anova2", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "anova",
      nome_analise = "A ANOVA"
    )
    anova2_resultado <- mod_anova_dois_fatores_server("anova2", seletor_anova2$dados, import_info,
                                                      ficha_rv = ficha_delineamento_rv)
    registro_anova2 <- mod_registrar_execucao_server(
      "registrar_anova2", anova2_resultado$estado_execucao, seletor_anova2$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "anova_dois_fatores", "A ANOVA"
    )
  })
  iniciar_sob_demanda("fluxo_parcelas", function() {
    seletor_parcelas <- mod_seletor_base_analise_server(
      "base_parcelas", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "anova",
      nome_analise = "A análise em parcelas subdivididas"
    )
    parcelas_resultado <- mod_parcelas_server("parcelas", seletor_parcelas$dados, ficha_delineamento_rv)
    registro_parcelas <- mod_registrar_execucao_server(
      "registrar_parcelas", parcelas_resultado$estado_execucao,
      seletor_parcelas$contexto, registro_execucoes_rv, contador_execucoes_rv,
      revisao_dados_analise_rv, registro_bases_rv, cache_bases_rv,
      "parcelas_subdivididas", "A análise em parcelas subdivididas"
    )
  })
  iniciar_sob_demanda("fluxo_pca", function() {
    seletor_pca <- mod_seletor_base_analise_server(
      "base_pca", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "multivariada",
      nome_analise = "A PCA"
    )
    pca_resultado <- mod_pca_server("pca", seletor_pca$dados, import_info)
    registro_pca <- mod_registrar_execucao_server(
      "registrar_pca", pca_resultado$estado_execucao, seletor_pca$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "pca", "A PCA"
    )
  })
  iniciar_sob_demanda("fluxo_hca", function() {
    seletor_hca <- mod_seletor_base_analise_server(
      "base_hca", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "multivariada",
      nome_analise = "A análise de agrupamento"
    )
    hca_resultado <- mod_agrupamentos_server("hca", seletor_hca$dados, import_info, "hierarquico")
    registro_hca <- mod_registrar_execucao_server(
      "registrar_hca", hca_resultado$estado_execucao, seletor_hca$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "hca", "A análise de agrupamento"
    )
  })
  iniciar_sob_demanda("fluxo_kmeans", function() {
    seletor_kmeans <- mod_seletor_base_analise_server(
      "base_kmeans", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "multivariada",
      nome_analise = "A análise por k-means"
    )
    kmeans_resultado <- mod_agrupamentos_server("kmeans", seletor_kmeans$dados, import_info, "kmeans")
    registro_kmeans <- mod_registrar_execucao_server(
      "registrar_kmeans", kmeans_resultado$estado_execucao, seletor_kmeans$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "kmeans", "A análise por k-means"
    )
  })
  iniciar_sob_demanda("fluxo_escalonamentos", function() {
    seletor_escalonamentos <- mod_seletor_base_analise_server(
      "base_escalonamentos", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "multivariada",
      nome_analise = "O mapa das distâncias"
    )
    escalonamentos_resultado <- mod_escalonamentos_server("escalonamentos", seletor_escalonamentos$dados, import_info)
    registro_escalonamentos <- mod_registrar_execucao_server(
      "registrar_escalonamentos", escalonamentos_resultado$estado_execucao, seletor_escalonamentos$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "escalonamento", "O mapa das distâncias"
    )
  })
  iniciar_sob_demanda("fluxo_permanova", function() {
    seletor_permanova <- mod_seletor_base_analise_server(
      "base_permanova", dados_analise, registro_bases_rv, cache_bases_rv,
      revisao_dados_analise_rv, finalidade_preferida = "multivariada",
      nome_analise = "A PERMANOVA"
    )
    permanova_resultado <- mod_permanova_server("permanova", seletor_permanova$dados, import_info)
    registro_permanova <- mod_registrar_execucao_server(
      "registrar_permanova", permanova_resultado$estado_execucao, seletor_permanova$contexto,
      registro_execucoes_rv, contador_execucoes_rv, revisao_dados_analise_rv,
      registro_bases_rv, cache_bases_rv, "permanova", "A PERMANOVA"
    )
  })
  # Cada delineamento experimental e cada estudo observacional mora num menu
  # sob demanda com a sua ficha de variáveis; os dois servidores começam juntos
  # quando o menu é aberto.
  for (tipo in c("dic", "dbc", "dql", "fatorial", "superficie", "fatorial_dbc", "split_plot")) local({
    chave <- tipo
    iniciar_sob_demanda(paste0("experimental_", chave), function() {
      delineamento <- mod_experimental_design_server(paste0("experimental_", chave))
      id_resposta <- paste0("experimental_", chave, "-response_var")
      mod_planejamento_variaveis_server(
        paste0("variables_exp_", chave), delineamento,
        ficha_destino_rv = ficha_delineamento_rv, em_colunas = TRUE,
        respostas_rv = reactive(input[[id_resposta]])
      )
    })
  })
  iniciar_sob_demanda("monitoramento", function() mod_monitoramento_server("monitoramento"))
  for (tipo in names(catalogo_delineamentos_observacionais())) local({
    chave <- tipo
    iniciar_sob_demanda(paste0("obs_", chave), function() {
      mod_planejamento_observacional_server(
        paste0("obs_", chave), chave, ficha_destino_rv = ficha_delineamento_rv
      )
      mod_planejamento_variaveis_server(
        paste0("variables_obs_", chave),
        estrutura_rv = sorteio_planejado,
        ficha_destino_rv = ficha_delineamento_rv
      )
    })
  })
  
}

# Página pronta, feita uma vez só.
# O Shiny transforma a interface inteira (75 menus) em HTML a cada vez que
# alguém abre ou recarrega a página, e isso leva uns 10 segundos. A interface
# é a mesma para todos, então o HTML é montado na primeira visita e guardado;
# as seguintes (F5, nova aba, reconexão) saem na hora. As imagens ganham
# loading="lazy": o navegador só as baixa quando o menu delas é aberto.
# Se o jeito interno do Shiny mudar numa versão futura, volta-se ao normal.
pagina_pronta <- NULL
ui_rapida <- function(req) {
  if (is.null(pagina_pronta)) {
    html <- tryCatch(
      shiny:::renderPage(ui, showcase = 0,
        testMode = getShinyOption("testmode", default = FALSE)),
      error = function(e) NULL
    )
    if (is.null(html)) return(ui)
    html <- gsub("<img (?![^>]*\\bloading=)", "<img loading=\"lazy\" ", html, perl = TRUE)
    pagina_pronta <<- html
  }
  shiny::httpResponse(200, content = pagina_pronta)
}

# Inicializa o app
shinyApp(ui_rapida, server)
