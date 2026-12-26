# PARCELAS SUBDIVIDIDAS: ROTEIRO DE ANÁLISE EM ClaRa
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
# (fct). A parcela e o bloco podem ser número ou texto: viram fator na ClaRa.
glimpse(base)

# 4. Comparar os dois fatores -----------------------------------------------
# São dois tamanhos de unidade, e por isso dois erros. O fator A foi aplicado
# à parcela inteira e se testa com o erro entre parcelas; o B muda dentro da
# parcela e, como a interação, se testa com o erro entre subparcelas.
# A interação decide as comparações: com ela, cada fator dentro de cada nível
# do outro (desdobramento); sem ela, cada fator pela média sobre o outro.
# Os rótulos ficam no resultado: gráficos e textos os usam.
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

# As parcelas que não tinham todas as subparcelas e ficaram de fora.
resultado$incompletas

# Três contas para a mesma pergunta: os dois erros dão a conclusão, o modelo
# misto confere (e aproveita as parcelas incompletas), e o fatorial comum, com
# um erro só, é o engano.
resultado$caminhos

# Tamanho de efeito: o η² parcial mede cada efeito sobre o seu próprio erro; o
# generalizado, sobre os dois juntos, e permite comparar os efeitos entre si.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$anova               # a tabela da ANOVA, com os dois erros
resultado$erros               # GL, quadrado médio e CV (%) de cada erro
resultado$interacao_significativa  # TRUE: desdobramento; FALSE: efeitos principais
resultado$resumo              # n, média, DP, EP e IC de cada combinação
resultado$principais          # sem interação: médias de cada fator, com letras
resultado$pares               # as comparações de Tukey, par a par
resultado$pressupostos        # Shapiro-Wilk, Levene e Mauchly, nos dois erros
resultado$esfericidade        # o p corrigido por Greenhouse-Geisser

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a média de cada combinação,
# uma linha por nível do segundo fator. Linhas paralelas: sem interação.
# Todas as escolhas escritas, com as opções ao lado.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 6.2 Resíduos contra ajustados, um painel para cada erro: cores com alturas
# parecidas, variâncias parecidas.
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
textos$misto                  # a conferência pelo modelo misto
textos$erro_unico             # o que mudaria com um erro só, como no fatorial comum
textos$nota_anova             # o que cada erro testa e o CV, para a tabela da ANOVA

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (anova = resultado$anova grava anova.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               resumo_combinacoes  = resultado$resumo,
               anova               = resultado$anova,
               caminhos            = resultado$caminhos,
               erros               = resultado$erros,
               medias_parcelas     = resultado$parcelas,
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
