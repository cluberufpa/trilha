# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(descrever_variaveis). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (medida, grupos, rótulos,
# figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da descrição ------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: medidas são números (dbl ou int); grupos, fatores (fct).
glimpse(base)

# 4. Descrever as variáveis ------------------------------------------------
# A descrição resume a amostra. Ela não testa diferença nenhuma.
{{EXPLICACAO_METODO}}
{{CHAMADA_DESCREVER}}

resultado                     # um pequeno relatório no console

# 5. Tabelas ---------------------------------------------------------------
{{TABELAS_SCRIPT}}

# 6. Gráficos --------------------------------------------------------------
{{FIGURA_COMENTARIO}}
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

{{DICA_FIGURA}}

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$descricao`.
textos <- resultado |>
  escrever_resultados(casas = {{CASAS}})  # casas decimais das medidas

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$descricao

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (resumo = resultado$resumo grava resumo.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base        = base,             # a base preparada pela receita
{{TABELAS_SALVAR}}
               pasta       = here("saida", "tabelas"))

salvar_figuras(descricao = grafico_principal,
               pasta     = here("saida", "figuras"),
               largura   = 16,                  # em centímetros
               altura    = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
