# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(explorar_semelhancas). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (variáveis, componentes,
# rótulos, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da PCA ------------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: variáveis são números (dbl ou int); o grupo, fator (fct).
glimpse(base)

# 4. Explorar as semelhanças -----------------------------------------------
# A PCA resume muitas variáveis em poucas componentes (CP). Ela descreve a
# amostra e não testa diferença nenhuma.
{{EXPLICACAO_ESCOLHAS}}
{{CHAMADA_PCA}}

resultado                     # um pequeno relatório no console

# 5. O que conferir antes de ler o mapa ------------------------------------
# O QUE CONFERIR: a leitura de cada linha. São sinais de problema variáveis
# isoladas, colunas quase iguais, soma fixa (porcentagens) e uma observação
# que decide sozinha uma componente.
resultado$verificacoes

# Quantas componentes cada regra manteria. A análise paralela embaralha os
# dados e mostra o que o acaso daria; a do autovalor costuma ficar com mais.
resultado$retencao

# A mesma PCA com e sem padronizar. Se a variável que mais pesa muda, a
# escolha em padronizar = importa e precisa estar escrita nos métodos.
resultado$caminhos

# As variáveis: média, dispersão e quantos valores faltam em cada uma.
resultado$variaveis

# 6. Tabelas ---------------------------------------------------------------
resultado$variancia           # quanto cada componente explica
resultado$cargas              # cada variável em cada componente
resultado$escores             # a posição de cada observação no mapa
resultado$amostra             # as linhas da base e as que entraram

# 7. Gráficos --------------------------------------------------------------
# 7.1 Figura principal: o mapa. Pontos próximos têm valores parecidos; cada
# seta aponta para onde a variável cresce.
{{NOTA_CORES}}
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 7.2 A variação explicada. As barras acima da linha tracejada passam do que
# o acaso daria.
grafico_variancia <- resultado |>
  grafico_proporcoes()

grafico_variancia

# 8. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$variancia`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$cargas

# 9. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (cargas = resultado$cargas grava cargas.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base      = base,             # a base preparada pela receita
               variancia = resultado$variancia,
               cargas    = resultado$cargas,
               escores   = resultado$escores,
               pasta     = here("saida", "tabelas"))

salvar_figuras(mapa               = grafico_principal,
               variacao_explicada = grafico_variancia,
               pasta              = here("saida", "figuras"),
               largura            = 17,      # em centímetros
               altura             = 13)

# 10. Registrar o ambiente -------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
