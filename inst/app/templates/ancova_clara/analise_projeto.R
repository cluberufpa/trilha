# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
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

# 3. Preparar a base da análise --------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta e a covariável devem ser número (dbl), e os
# grupos, fator (fct) ou texto (chr).
glimpse(base)

# 4. Comparar os grupos com a covariável ------------------------------------
# ANCOVA: uma reta para cada grupo, todas com a mesma inclinação. Os grupos
# são comparados com a covariável no mesmo valor para todos (a média geral
# dela): as médias ajustadas.
# Resumo, ANCOVA, pressupostos (com o paralelismo das retas), Tukey e
# letras, numa função só. Os rótulos ficam no resultado: gráficos e textos
# os usam.
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito dos grupos: η² e ω² parciais (a covariável sai da conta).
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$anova               # a tabela da ANCOVA (Tipo II): covariável, grupos e resíduo
resultado$inclinacao          # a inclinação comum das retas, com o IC
resultado$covariavel_media    # o valor da covariável em que as médias foram ajustadas
resultado$resumo              # média observada ± DP, média ajustada, IC e letra
resultado$pares               # as comparações de Tukey entre as médias ajustadas
resultado$pressupostos        # Shapiro-Wilk, Levene e o paralelismo das retas

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a resposta contra a
# covariável, com a reta de cada grupo e a média ajustada (losango).
# Todas as escolhas escritas, com as opções ao lado.
grafico_principal <- resultado |>
  grafico_retas_paralelas(titulo               = {{TITULO_CLARA}},
                          explicacao           = TRUE,     # FALSE tira a explicação do topo
                          mostrar_letras       = TRUE,
                          mostrar_retas_livres = FALSE,    # TRUE: a reta de cada grupo, com inclinação própria
                          cores                = "ocean",  # "ocean", "cinza" ou um vetor
                          tamanho_texto        = 12,
                          fonte                = "sans")   # "sans" (Arial) ou "serif" (Times)

grafico_principal

# 6.2 O paralelismo no gráfico: a reta de cada grupo com a sua própria
# inclinação (pontilhada). Retas pontilhadas quase sobre as do modelo:
# paralelismo razoável.
grafico_paralelismo <- resultado |>
  grafico_retas_paralelas(mostrar_retas_livres = TRUE)

grafico_paralelismo

# 6.3 Resíduos contra ajustados: nuvens sem curva nem funil.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.4 Q-Q: pontos perto da reta, resíduos compatíveis com a normal.
grafico_normal <- resultado |>
  grafico_qq()

grafico_normal

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas    = 1,
                      destacar = "maior")  # "maior", "menor" ou o nome de um grupo

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$teste
textos$comparacoes
textos$alerta                 # o paralelismo vem primeiro

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (anova = resultado$anova grava anova.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               resumo_grupos       = resultado$resumo,
               ancova              = resultado$anova,
               tukey               = resultado$pares,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(retas       = grafico_principal,
               paralelismo = grafico_paralelismo,
               residuos    = grafico_ajustados,
               qq          = grafico_normal,
               pasta       = here("saida", "figuras"),
               largura     = 18,                 # em centímetros
               altura      = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
