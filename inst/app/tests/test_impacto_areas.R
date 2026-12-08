# Executar em inst/app. Exercita hierarquia, migração, edição e contagens.
library(shiny)
if (!exists("%||%")) `%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a
source("../../R/escalas_amostrais.R", encoding = "UTF-8")
source("../../R/impacto_areas.R", encoding = "UTF-8")
source("modules/ficha_planejamento.R", encoding = "UTF-8")
source("modules/mod_planejamento_variaveis.R", encoding = "UTF-8")
source("modules/registro_variantes.R", encoding = "UTF-8")
source("modules/mod_planejamento_observacional.R", encoding = "UTF-8")

p <- impacto_plano_novo()
s <- impacto_sitios_ativos(p, "baci")
c <- data.frame(campanha = c("A01", "D01", "D02"), periodo = c("Antes", "Depois", "Depois"),
  data_prevista = c("2027-12-01", "2028-01-01", "2028-02-01"))
cal <- impacto_calendario_areas(p$areas, c)
stopifnot(nrow(s) == 9L, sum(p$areas$n_sitios * p$areas$n_subamostras) == 27L,
          nrow(impacto_registros_coleta(s, cal)) == 81L)
svg <- desenhar_areas_impacto_svg(p$areas, s)
stopifnot(lengths(regmatches(svg, gregexpr('class="impacto-area"', svg, fixed = TRUE))) == 3L,
          lengths(regmatches(svg, gregexpr('class="impacto-sitio"', svg, fixed = TRUE))) == 9L,
          lengths(regmatches(svg, gregexpr('class="impacto-subamostra"', svg, fixed = TRUE))) == 27L)

# Nomes e quantidades independentes; adicionar copia só os valores iniciais.
originais <- s[c("sitio", "area_id")]
p <- impacto_editar_area(p, "A002", nome = "Canal Norte", n_sitios = 2, n_subamostras = 4)
p <- impacto_editar_area(p, "A003", nome = "Canal Sul", n_sitios = 4, n_subamostras = 2)
stopifnot(sum(p$areas$n_sitios * p$areas$n_subamostras) == 25L)
p <- impacto_adicionar_area(p)
stopifnot(p$areas$n_sitios[4] == 3L, p$areas$n_subamostras[4] == 3L)
antes <- impacto_sitios_ativos(p, "baci")
p <- impacto_editar_area(p, "A002", nome = "Nome alterado")
depois <- impacto_sitios_ativos(p, "baci")
stopifnot(identical(antes[c("sitio", "area_id")], depois[c("sitio", "area_id")]))
p <- impacto_remover_area(p, "A003")
p <- impacto_adicionar_area(p)
stopifnot(identical(p$areas$area_id, c("A001", "A002", "A004", "A005")),
          !anyDuplicated(p$sitios$sitio), nrow(impacto_areas_ativas(p, "ba")) == 1L)
ids <- p$sitios$sitio[p$sitios$area_id == "A001"]
p <- impacto_editar_area(p, "A001", n_sitios = 1)
p <- impacto_editar_area(p, "A001", n_sitios = 3)
stopifnot(identical(ids, impacto_sitios_ativos(p, "ba")$sitio))
for (n in c(0, -1, 1.5, NA)) stopifnot(inherits(try(impacto_editar_area(p, "A001", n_sitios = n), silent = TRUE), "try-error"))

# Um calendário por área, inclusive quando as áreas têm campanhas diferentes.
p <- impacto_plano_novo()
s <- impacto_sitios_ativos(p, "baci")
vinculos <- data.frame(area_id = c("A001", "A001", "A002", "A003"),
  campanha = c("A01", "D01", "D01", "D02"))
cal <- impacto_calendario_areas(p$areas, c, vinculos)
r <- impacto_resumo_areas(p$areas, cal)
stopifnot(identical(r$Campanhas, c(2L, 1L, 1L)), sum(r$Linhas) == 36L,
          nrow(impacto_registros_coleta(s, cal)) == 36L)

# Migra a distribuição antiga: 3 referências totais, repartidas em 2 + 1.
antigo <- impacto_plano_legado(3, 3, 2, 3)
stopifnot(identical(antigo$areas$n_sitios, c(3L, 2L, 1L)),
          identical(antigo$sitios$sitio, sprintf("S%02d", 1:6)))
dados_antigos <- data.frame(sitio = c("p10", "p11", "p19"),
  area = c("Local alvo", "Rio B", "Rio B"), condicao = c("Impacto", "Referência", "Referência"),
  habitat = c("lodo", "areia", "areia"), observacoes = c("anotação", "", ""))
migrado <- impacto_plano_legado(1, sitios = dados_antigos)
stopifnot(identical(migrado$sitios$sitio, dados_antigos$sitio),
          identical(migrado$sitios$habitat, dados_antigos$habitat),
          identical(migrado$sitios$observacoes, dados_antigos$observacoes),
          identical(migrado$areas$n_sitios, c(1L, 2L)))
grande <- impacto_editar_area(impacto_plano_novo(), "A001", n_sitios = 30, n_subamostras = 20)
svg <- desenhar_areas_impacto_svg(grande$areas, impacto_sitios_ativos(grande, "baci"))
stopifnot(grepl("6 de 30 sítios representados", svg, fixed = TRUE), grepl("12 pontos + 8 subamostras", svg, fixed = TRUE))
ficha_antiga <- list(tipo = "impacto", variante = "baci", hierarquia = list(sitios_por_nivel = 3L, subamostras_por_sitio = 2L))
adaptado <- impacto_plano_da_ficha(ficha_antiga)
stopifnot(sum(adaptado$areas$n_sitios) == 6L, nrow(adaptado$areas) == 2L,
  identical(adaptado$origem, "legado_sem_areas"), identical(adaptado$legado_original, ficha_antiga))

# Uma ficha nova conserva a estrutura completa, inclusive metadados antigos.
restaurada <- reactiveVal(list(tipo = "impacto", hierarquia = list(plano_areas_impacto = migrado)))
testServer(mod_planejamento_observacional_server,
  args = list(tipo = "impacto", ficha_destino_rv = restaurada), {
    session$setInputs(tipo_impacto = "baci", impacto_antes = 1, impacto_depois = 1)
    stopifnot(identical(sitios_impacto()$sitio, dados_antigos$sitio),
      identical(sitios_impacto()$habitat, dados_antigos$habitat),
      identical(ficha()$hierarquia$plano_areas_impacto, migrado))
  })

testServer(mod_planejamento_observacional_server, args = list(tipo = "impacto", plano_impacto_inicial = impacto_plano_novo()), {
  session$setInputs(tipo_impacto = "baci", impacto_antes = 2, impacto_depois = 2,
    impacto_intervalo = 2, n_vars_resposta = 1, var_nome_1 = "oxigenio")
  stopifnot(nrow(tabela_coleta_dados()) == 108L,
    nrow(areas_impacto()) == 3L, sum(resumo_areas_impacto()$Registros_por_campanha) == 27L)
  session$setInputs(area_A002_nome = "Canal Norte", area_A002_sitios = 2, area_A002_subamostras = 4)
  stopifnot(nrow(tabela_coleta_dados()) == 104L)
  chaves <- sitios_impacto()[c("sitio", "area_id")]
  session$setInputs(area_A002_nome = "Canal renomeado")
  stopifnot(identical(chaves, sitios_impacto()[c("sitio", "area_id")]),
    grepl("Canal renomeado", texto_metodologia_artigo_str(), fixed = TRUE))
  session$setInputs(adicionar_area_referencia = 1)
  stopifnot(nrow(areas_impacto()) == 4L, nrow(tabela_coleta_dados()) == 140L)
  session$setInputs(remover_area = "A003")
  stopifnot(nrow(areas_impacto()) == 3L, nrow(tabela_coleta_dados()) == 104L)
  session$setInputs(tipo_impacto = "ba")
  stopifnot(nrow(areas_impacto()) == 1L, nrow(tabela_coleta_dados()) == 36L,
    all(tabela_coleta_dados()$condicao == "Impacto"))
  session$setInputs(tipo_impacto = "ci")
  stopifnot(nrow(tabela_coleta_dados()) == 52L)
  session$setInputs(tipo_impacto = "baci")
  stopifnot(nrow(tabela_coleta_dados()) == 104L,
    areas_impacto()$nome[2] == "Canal renomeado", is.null(ficha()$analise_sugerida),
    identical(ficha()$hierarquia$area_coluna, "area_id"),
    all(c("area", "area_id", "condicao", "sitio", "campanha", "periodo", "subamostra") %in% names(tabela_coleta_dados())),
    !anyDuplicated(tabela_coleta_dados()[c("sitio", "campanha", "subamostra")]))
  stopifnot(inherits(esquema_observacional(), "ggplot"))
  print(ggplot2::ggplot_build(esquema_observacional())$plot$labels$title)
  session$setInputs(area_A002_sitios = 1.5)
  stopifnot(inherits(tryCatch(areas_impacto(), error = identity), "shiny.silent.error"))
  session$setInputs(area_A002_sitios = 2)
  stopifnot(nrow(tabela_coleta_dados()) == 104L)
  session$setInputs(area_A002_sitios = NULL)
  stopifnot(nrow(tabela_coleta_dados()) == 104L) # Remontagem mantém o último valor válido.
  session$setInputs(area_A002_sitios = 2)
  stopifnot(nrow(tabela_coleta_dados()) == 104L)
})
cat("OK: áreas, sítios, subamostras, campanhas por área, migração e identificadores estáveis\n")

# A minuta usa campanhas efetivas e não transforma o registro opcional em obrigação.
plano_texto <- impacto_plano_novo()
plano_texto$calendario_areas <- expand.grid(area_id = plano_texto$areas$area_id,
  campanha = c("A01", "D01"), stringsAsFactors = FALSE)
testServer(mod_planejamento_observacional_server,
  args = list(tipo = "impacto", plano_impacto_inicial = plano_texto), {
    session$setInputs(tipo_impacto = "baci", impacto_antes = 2, impacto_depois = 2,
      impacto_intervalo = 1, pergunta = "A resposta mudou?", escala_tamanho_sitio = "50 m",
      escala_entre_sub = "10 m", escala_entre_sitios = "500 m", escala_controle = "2 km",
      impacto_criterios = "Habitat comparável", impacto_protocolo = "Coleta padronizada",
      impacto_covariaveis = "Maré", impacto_janela = "Mesma janela", impacto_registro = "")
    stopifnot(all(c("Evento ou intervenção", "Datas das campanhas a definir", "Variáveis de resposta", "Conferir o tipo conforme as quantidades de locais") %in% unname(pendencias_impacto())),
      !"Registro do plano" %in% names(metodologia_impacto_topicos()),
      grepl("1 campanha antes e 1 depois", metodologia_impacto_topicos()[["Calendário"]], fixed = TRUE),
      grepl("datas a definir", metodologia_impacto_topicos()[["Calendário"]], fixed = TRUE))
  })
cat("OK: minuta compacta, calendários efetivos e referências opcionais\n")
