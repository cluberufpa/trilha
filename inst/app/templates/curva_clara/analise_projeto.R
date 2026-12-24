# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(modelar_curva). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (curva,
# referência, rótulo, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da curva ----------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta e o preditor devem ser números (dbl ou int).
glimpse(base)

# 4. Ajustar a curva -------------------------------------------------------
{{EXPLICACAO_CURVA}}
{{CHAMADA_CURVA}}

resultado                     # um pequeno relatório no console

# 5. Tabelas ---------------------------------------------------------------
{{TABELAS_SCRIPT}}
resultado$pressupostos        # Shapiro-Wilk e Breusch-Pagan nos resíduos, com a leitura
resultado$extremos            # observações para conferir na planilha (linha_da_base)
resultado$faixa               # a faixa medida: fora dela, a curva é extrapolação

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: todas as escolhas
# escritas, com as opções ao lado.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 6.2 Resíduos contra ajustados: pontos espalhados em torno do zero, sem
# curva e sem funil, indicam que a forma serve e a variância é constante.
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
  escrever_resultados(casas = 2)  # casas das medidas

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$equacao
textos$extremos

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (ajuste = resultado$ajuste grava ajuste.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base                = base,     # a base preparada pela receita
               coeficientes        = resultado$coeficientes,
{{SALVAR_TESTE}}
               ajuste              = resultado$ajuste,
               testes_pressupostos = resultado$pressupostos,
               extremos            = resultado$extremos,
               pasta               = here("saida", "tabelas"))

salvar_figuras(curva     = grafico_principal,
               residuos  = grafico_ajustados,
               qq        = grafico_normal,
               pasta     = here("saida", "figuras"),
               largura   = 16,                  # em centímetros
               altura    = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
