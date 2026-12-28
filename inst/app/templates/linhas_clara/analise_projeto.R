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

# 4. Escolher os pontos ----------------------------------------------------
# Só entram as linhas com tudo o que o gráfico usa. As outras não teriam lugar
# nele, e aqui a exclusão fica escrita.
{{CHAMADA_PONTOS}}

resultado

# 5. Desenhar as linhas ----------------------------------------------------
# A ClaRa não tem uma função para este gráfico: ele é R comum, com o ggplot2.
# Cada linha depois do + acrescenta uma camada. O QUE CONFERIR: uma linha que
# sobe e desce num mesmo ponto do eixo horizontal indica várias observações ali;
# nesse caso, resuma-as antes, numa base derivada.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 6. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$amostra`.
{{TEXTOS}}

textos

# 7. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos.
salvar_tabelas(pontos = resultado,
               pasta  = here("saida", "tabelas"))

salvar_figuras(linhas  = grafico_principal,
               pasta   = here("saida", "figuras"),
               largura = 16,                    # em centímetros
               altura  = 10)

# 8. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
