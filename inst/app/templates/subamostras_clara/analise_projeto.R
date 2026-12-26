# ANOVA COM SUBAMOSTRAS: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(comparar_medias). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (rótulo, confiança,
# figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da comparação -----------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta deve ser número (dbl) e os grupos, fator (fct).
glimpse(base)

# 4. Comparar as médias ----------------------------------------------------
# Resumo, ANOVA das médias por unidade, modelo misto, pressupostos, pares e
# letras, numa função só. A réplica é a unidade: o n do resumo conta unidades.
# Os rótulos ficam no resultado: gráficos e textos os usam.
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

# Três contas para a mesma pergunta: as médias por unidade dão a conclusão, o
# modelo misto confere, e a última linha é o erro da pseudorreplicação.
resultado$caminhos

# Tamanho de efeito (η² e ω²) e correlação intraclasse, com intervalo e leitura.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$resumo              # n, média, DP, EP, IC e letras por grupo
resultado$anova               # a tabela da ANOVA das médias por unidade
resultado$unidades            # a média e o número de subamostras de cada unidade
resultado$variancias          # a variação entre unidades e entre subamostras
resultado$pares               # Tukey, par a par
resultado$pressupostos        # Shapiro-Wilk e Levene, com a leitura

# 6. Gráficos --------------------------------------------------------------
# 6.1 Exploração: uma caixa por unidade. As unidades do mesmo grupo se parecem?
grafico_caixas <- resultado |>
  grafico_boxplot()

grafico_caixas

# 6.2 Figura principal, a que vai para o artigo: todas as escolhas
# escritas, com as opções ao lado.
grafico_barras <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_barras

# 6.3 Resíduos contra ajustados: nuvem sem funil e sem curva em torno do zero.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.4 Q-Q: pontos perto da reta, resíduos compatíveis com a normal.
grafico_normal <- resultado |>
  grafico_qq()

grafico_normal

# 6.5 Diferenças entre pares: haste que cruza o zero, sem diferença.
grafico_diferencas <- resultado |>
  grafico_pares()

grafico_diferencas

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas    = 1,
                      destacar = "maior",  # "maior", "menor" ou o grupo controle
                      haste    = "ic")     # a mesma haste da figura: "ic", "ep" ou "dp"

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$efeito
textos$pressupostos
textos$correlacao             # quanto da variação está entre as unidades
textos$pseudorreplicacao      # o que mudaria se cada subamostra fosse réplica

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (anova = resultado$anova grava anova.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               resumo_grupos       = resultado$resumo,
               anova               = resultado$anova,
               caminhos            = resultado$caminhos,
               medias_unidades     = resultado$unidades,
               variancias          = resultado$variancias,
               pares               = resultado$pares,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(barras   = grafico_barras,
               boxplot  = grafico_caixas,
               pares    = grafico_diferencas,
               residuos = grafico_ajustados,
               qq       = grafico_normal,
               pasta    = here("saida", "figuras"),
               largura  = 18,                  # em centímetros
               altura   = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
