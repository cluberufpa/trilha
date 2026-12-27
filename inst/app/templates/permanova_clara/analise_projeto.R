# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: os grupos diferem quando se olham todas as variáveis juntas?
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(comparar_perfis). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (variáveis, distância,
# permutações, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da análise ---------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: variáveis são números (dbl ou int); grupos, fatores (fct).
glimpse(base)

# 4. Comparar os grupos ----------------------------------------------------
# A PERMANOVA reparte as distâncias como a ANOVA: entre os grupos e dentro
# deles. O p vem de sortear os grupos de novo, muitas vezes.
{{EXPLICACAO_ESCOLHAS}}
{{CHAMADA_PERMANOVA}}

resultado                     # um pequeno relatório no console

# 5. O que conferir antes de concluir --------------------------------------
# A PERMANOVA reage à posição dos grupos e também ao espalhamento deles. Por
# isso os dois testes se leem juntos.
resultado$permanova           # a posição
resultado$dispersao           # o espalhamento em torno do centro de cada grupo
resultado$conclusao           # as duas respostas juntas

# O QUE CONFERIR: grupos de tamanhos muito diferentes com espalhamentos
# diferentes, e pares em que há poucas observações para tantos sorteios.
resultado$verificacoes

# O espalhamento, num gráfico: quanto mais alta a caixa, mais espalhado o grupo.
resultado |>
  grafico_boxplot()

# A conclusão muda com outra escala, transformação ou distância?
resultado$caminhos
{{TRECHO_PSEUDO}}

# 6. Tabelas ---------------------------------------------------------------
# p_minimo é o menor p corrigido que o par poderia ter: se passa de 0,05, não
# achar diferença nele não quer dizer nada.
resultado$pares               # uma PERMANOVA para cada par, com o p corrigido
resultado$resumo              # n, espalhamento e letra de cada grupo
resultado$variaveis           # quanto de cada variável está entre os grupos
resultado$amostra             # as linhas da base e as que entraram

resultado |>
  medir_efeito()

# 7. Gráfico ---------------------------------------------------------------
# A figura principal: o mapa das distâncias (PCoA). Pontos próximos são
# parecidos; os contornos cercam os pontos de cada grupo, e não são intervalos
# de confiança.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 8. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$conclusao

# 9. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (pares = resultado$pares grava pares.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base      = base,              # a base preparada pela receita
               permanova = resultado$permanova,
               dispersao = resultado$dispersao,
               pares     = resultado$pares,
               grupos    = resultado$resumo,
               variaveis = resultado$variaveis,
               pasta     = here("saida", "tabelas"))

salvar_figuras(mapa    = grafico_principal,
               pasta   = here("saida", "figuras"),
               largura = 17,                 # em centímetros
               altura  = 14)

# 10. Registrar o ambiente -------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
