# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: que observações se parecem, pela distância escolhida?
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(explorar_semelhancas). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (variáveis, distância,
# dimensões, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base do mapa ------------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: variáveis são números (dbl ou int); grupos, fatores (fct).
glimpse(base)

# 4. Desenhar o mapa das distâncias ----------------------------------------
{{EXPLICACAO_ESCOLHAS}}
{{CHAMADA_MAPA}}

resultado                     # um pequeno relatório no console

# 5. O que conferir antes de ler o mapa ------------------------------------
{{EXPLICACAO_AJUSTE}}
resultado$verificacoes

# O mapa contra as distâncias: um ponto por par de observações. Perto da linha,
# o mapa conta a verdade; muito espalhados, ele resume demais.
resultado |>
  grafico_residuos()

# O outro método e outras dimensões. concordancia: 1, mapas iguais.
resultado$caminhos

# 6. Tabelas ---------------------------------------------------------------
{{TRECHO_VARIANCIA}}
resultado$cargas              # a correlação de cada variável com cada eixo
resultado$variaveis           # quanto do que ela varia aparece no mapa
resultado$escores             # a posição de cada observação
resultado$amostra             # as linhas da base e as que entraram

# 7. Gráfico ---------------------------------------------------------------
# A figura principal: pontos próximos são observações parecidas. As setas
# apontam para onde cada variável cresce.
{{NOTA_CORES}}
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 8. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$ajuste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$cargas

# 9. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (cargas = resultado$cargas grava cargas.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base       = base,             # a base preparada pela receita
               cargas     = resultado$cargas,
               posicoes   = resultado$escores,
               conferir   = resultado$verificacoes,
               caminhos   = resultado$caminhos,
               pasta      = here("saida", "tabelas"))

salvar_figuras(mapa    = grafico_principal,
               pasta   = here("saida", "figuras"),
               largura = 17,                 # em centímetros
               altura  = 14)

# 10. Registrar o ambiente -------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
