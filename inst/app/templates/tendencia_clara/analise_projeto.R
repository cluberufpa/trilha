# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
{{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(modelar_tendencia). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (rótulo, confiança, figura)
# precisa ser mudada lá também.
#
# Meses vizinhos se parecem, e o ano tem épocas. O modelo desconta as duas
# coisas antes de dizer se a resposta aumenta ou diminui.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base desta análise -----------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta deve ser número, e a data, data (dttm ou date).
glimpse(base)

# 4. Analisar a tendência --------------------------------------------------
# Uma reta no tempo, com o efeito de cada mês do ano e a autocorrelação.
{{COMENTARIO_PONTOS}}
{{COMENTARIO_MUDANCA}}
{{CHAMADA_MODELAR}}

resultado                     # um pequeno relatório no console

# Tamanho da mudança: por ano, no período, e em desvios padrão dos meses.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$amostra             # meses com dado, previstos e faltando
resultado$tendencia           # a resposta aumenta ou diminui, e quanto por ano?
resultado$periodo             # o começo e o fim da reta, e a mudança acumulada
resultado$mes                 # a resposta muda com o mês do ano?
resultado$resumo              # cada mês do ano, no meio do período
{{COMENTARIO_POR_PONTO}}

# O QUE CONFERIR: quanto os meses vizinhos se parecem (phi), e o que isso faz.
# A segunda linha de caminhos trata cada mês como uma informação nova: é a
# regressão comum. Ela está aqui para comparar; relate a primeira.
resultado$autocorrelacao
resultado$caminhos

# O primeiro pressuposto é o mais importante: se a mudança não foi a mesma no
# período todo, o número por ano é só uma média. Volte à figura.
resultado$pressupostos

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a série e a tendência.
# O QUE CONFERIR: a mudança é gradual, ou houve um degrau, uma virada, uma parada?
grafico_tendencia <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_tendencia

# 6.2 Resíduos ao longo do tempo: em torno do zero, sem ondas longas.
grafico_no_tempo <- resultado |>
  grafico_residuos()

grafico_no_tempo

# 6.3 Q-Q dos resíduos: pontos perto da reta, resíduos próximos da normal.
grafico_quantis <- resultado |>
  grafico_qq()

grafico_quantis

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$amostra
textos$autocorrelacao
textos$caminhos               # o que mudaria sem a autocorrelação; não vai ao artigo
textos$alerta
textos$limites

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (tendencia = resultado$tendencia grava
# tendencia.csv). As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               serie_mensal        = resultado$dados,
               tendencia           = resultado$tendencia,
               periodo             = resultado$periodo,
               meses_do_ano        = resultado$resumo,
{{SALVAR_POR_PONTO}}
               caminhos            = resultado$caminhos,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(tendencia = grafico_tendencia,
               residuos  = grafico_no_tempo,
               qq        = grafico_quantis,
               pasta     = here("saida", "figuras"),
               largura   = 16,        # em centímetros
               altura    = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
