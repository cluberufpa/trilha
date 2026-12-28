# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
{{TRECHO_IMPORTAR}}

# 3. Preparar a base -------------------------------------------------------
{{TRECHO_PREPARO}}

# 4. Explorar os dados -----------------------------------------------------
# A exploração da Trilha viajou inteira, em R comum, no arquivo abaixo: a
# conferência, a tabela e a figura, com as escolhas da tela no começo.
source(here("R", "{{ARQUIVO_FUNCAO}}"), encoding = "UTF-8")
resultado <- base |>
  {{FUNCAO}}()

resultado$narrativa

# 5. Tabelas e saídas ------------------------------------------------------
{{TABELAS_SCRIPT}}

# 6. Gráfico ---------------------------------------------------------------
{{FIGURA_SCRIPT}}

# 7. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos.
{{SALVAR_SCRIPT}}

# 8. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
