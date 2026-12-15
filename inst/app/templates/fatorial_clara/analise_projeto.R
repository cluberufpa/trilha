# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(comparar_fatores). Para ver o R por trás dela, acrescente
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

# 3. Preparar a base do experimento ----------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta deve ser número (dbl) e os dois fatores, fator
# (fct). {{COMENTARIO_CONTROLE_BASE}}
glimpse(base)

# 4. Comparar os tratamentos do fatorial ------------------------------------
{{COMENTARIO_COMPARAR}}
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: η² e ω² parciais de cada fator e da interação.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$anova               # a tabela da ANOVA (Tipo II), {{FONTES_COMENTARIO}}
resultado$cv                  # o coeficiente de variação do experimento (%)
resultado$interacao_significativa  # TRUE: desdobramento; FALSE: efeitos principais
resultado$resumo              # n, média, DP, EP e IC de cada combinação
resultado$principais          # sem interação: médias de cada fator, com letras
resultado$pares               # as comparações de Tukey, par a par
resultado$pressupostos        # Shapiro-Wilk e Levene, nos resíduos

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a média de cada combinação,
# uma linha por nível do segundo fator. Linhas paralelas: sem interação.
# Todas as escolhas escritas, com as opções ao lado.
grafico_principal <- resultado |>
  grafico_interacao(titulo         = {{TITULO_CLARA}},
                    explicacao     = TRUE,         # FALSE tira a explicação do topo
                    haste          = "ic",         # "ic", "ep" ou "dp"
                    mostrar_pontos = TRUE,
                    mostrar_letras = TRUE,         # letras do desdobramento
                    cores          = "ocean",      # "ocean", "cinza" ou um vetor
                    tamanho_texto  = 12,
                    fonte          = "sans")       # "sans" (Arial) ou "serif" (Times)

grafico_principal

# 6.2 Resíduos contra ajustados: faixas de alturas parecidas, variâncias parecidas.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.3 Q-Q: pontos perto da reta, resíduos compatíveis com a normal.
grafico_normal <- resultado |>
  grafico_qq()

grafico_normal

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas    = 1,
                      destacar = "maior",  # "maior" ou "menor": a combinação em destaque
                      haste    = "ic")     # a mesma haste da figura: "ic", "ep" ou "dp"

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$teste
textos$comparacoes
textos$nota_anova             # o CV, para a nota da tabela da ANOVA

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (anova = resultado$anova grava anova.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               resumo_combinacoes  = resultado$resumo,
               anova               = resultado$anova,
               tukey               = resultado$pares,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(interacao = grafico_principal,
               residuos  = grafico_ajustados,
               qq        = grafico_normal,
               pasta     = here("saida", "figuras"),
               largura   = 18,                 # em centímetros
               altura    = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
