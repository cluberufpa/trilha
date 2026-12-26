# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(relacionar_variaveis). Para ver o R por trás dela, acrescente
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

# 3. Preparar a base da regressão ------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta e o preditor são números; os grupos, fator (fct).
glimpse(base)

# 4. Ajustar uma reta por grupo --------------------------------------------
# As retas, a comparação entre elas, os pressupostos e a influência, numa
# função só. Os rótulos ficam no resultado: gráficos e textos os usam.
{{COMENTARIO_INDEPENDENCIA}}
{{CHAMADA_RELACIONAR}}

resultado                     # um pequeno relatório no console

# 4.1 As retas são iguais? Duas perguntas, nesta ordem:
#   Inclinações: a relação muda de um grupo para outro?
#   Alturas: só entra se as inclinações não diferem. As retas são paralelas,
#   uma acima da outra, ou uma reta só basta?
resultado$teste
resultado$conclusao           # "inclinacoes_diferentes", "paralelas" ou "uma_reta"

# Tamanho de efeito: o R² e o η² parcial, com intervalo e leitura.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$retas               # a reta de cada grupo; letras iguais não diferem
resultado$pares               # as inclinações duas a duas, pelo teste de Tukey
resultado$inclinacao_comum    # a inclinação, se as retas forem paralelas
resultado$reta_unica          # a reta de todos juntos, sem os grupos
resultado$ajuste              # R², R² ajustado e erro padrão dos resíduos
resultado$pressupostos        # os testes nos resíduos, com a leitura
resultado$influencia          # observações para conferir na planilha (linha_da_base)

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: cada reta só na faixa em
# que o grupo foi medido, com todas as escolhas escritas.
grafico_principal <- resultado |>
{{FIGURA_RETAS}}

grafico_principal

# 6.2 Resíduos contra ajustados, de todas as retas juntas: pontos em torno
# do zero, sem curva e sem funil, e com espalhamento parecido nos grupos.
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
  escrever_resultados(casas = 2)  # casas dos coeficientes: a precisão da medição

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$teste
textos$comparacoes

# Com as retas comparadas, o que fazer depois? Com retas paralelas, a ANCOVA
# (comparar_medias() com covariavel =); com uma reta só, a mesma
# relacionar_variaveis(), sem grupos =.
textos$proximo_passo

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (retas = resultado$retas grava
# retas.csv). As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base                = base,     # a base preparada pela receita
               retas               = resultado$retas,
               teste_das_retas     = resultado$teste,
               comparacoes         = resultado$pares,
               ajuste              = resultado$ajuste,
               testes_pressupostos = resultado$pressupostos,
               influencia          = resultado$influencia,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(retas     = grafico_principal,
               residuos  = grafico_ajustados,
               qq        = grafico_normal,
               pasta     = here("saida", "figuras"),
               largura   = 18,                  # em centímetros
               altura    = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
