# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(prever_ocorrencia). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (evento, rótulo, pontos,
# confiança, figura) precisa ser mudada lá também.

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

# A base pronta: o preditor deve ser número (dbl ou int), e a resposta ter
# só as duas categorias do carimbo. Uma terceira (como "desconhecida") sai
# na receita, com um filtro.
glimpse(base)

# 4. Ajustar a curva -------------------------------------------------------
# Regressão logística: a probabilidade do evento muda com o preditor numa
# curva em S. O evento (a categoria que vale 1) vai escrito na chamada.
# Coeficientes, razão de chances, pontos da curva ({{PONTOS}}), pressupostos
# e influência, numa função só. Os rótulos ficam no resultado: gráficos e
# textos os usam.
{{CHAMADA_PREVER}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: a razão de chances e a área sob a curva ROC (AUC),
# com intervalo e leitura.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$coeficientes        # na escala do logito (B), com a razão de chances e o IC
resultado$ajuste              # n, eventos, razão de verossimilhança, R² e AUC
resultado$pontos              # {{PONTOS}}: valor, EP e IC pelo método delta
resultado$pressupostos        # Hosmer-Lemeshow, Box-Tidwell e eventos por preditor
resultado$calibracao          # o Hosmer-Lemeshow classe a classe: observados e previstos
resultado$influencia          # observações para conferir na planilha (linha_da_base)

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a curva com a faixa de
# confiança, as observações e a proporção observada por classe. Todas as
# escolhas escritas, com as opções ao lado.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 6.2 Resíduos agrupados: a média dos resíduos por classe de probabilidade
# prevista. Pontos espalhados em torno do zero, dentro das faixas, indicam
# que a curva acompanha os dados.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas = 1)  # casas dos pontos da curva: a precisão da medição

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$chances
textos$pontos
textos$pressupostos

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (pontos = resultado$pontos grava pontos.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               coeficientes        = resultado$coeficientes,
               ajuste              = resultado$ajuste,
               pontos              = resultado$pontos,
               testes_pressupostos = resultado$pressupostos,
               calibracao          = resultado$calibracao,
               influencia          = resultado$influencia,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(curva     = grafico_principal,
               residuos  = grafico_ajustados,
               pasta     = here("saida", "figuras"),
               largura   = 18,                  # em centímetros
               altura    = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
