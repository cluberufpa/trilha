# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
{{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(modelar_doses). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (grau, rótulo, confiança,
# figura) precisa ser mudada lá também.
#
# As doses são quantidades numa mesma escala. A pergunta é a forma da resposta
# (sobe, desce, vira?), e não quais médias diferem: por isso, não há Tukey aqui.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base desta análise -----------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: a resposta e as doses devem ser números.
glimpse(base)

# 4. Analisar as doses -----------------------------------------------------
# A ANOVA, com o efeito das doses dividido em linear, quadrático e cúbico.
{{COMENTARIO_DESENHO}}
{{COMENTARIO_GRAU}}
{{CHAMADA_MODELAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: quanto da variação vem das doses, e de cada parte delas.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$anova               # a resposta difere entre as doses?

# O efeito das doses dividido. `parte` é a fração da variação entre as doses.
# O linear pode não ser significativo e haver efeito: a resposta que sobe e
# desce por igual não tem reta.
resultado$termos
resultado$sugestao            # o grau que os testes indicam

# O QUE CONFERIR: o que as médias têm além da curva escolhida. Se der
# significativo, falta um grau. NULL quando a curva passa por todas as médias:
# aí não sobra nada para testar, e o R² das doses de 1 não é mérito dela.
resultado$falta_de_ajuste
resultado$ajuste

# A dose de máxima ou de mínima só existe no grau 2, e só se relata quando a
# conclusão é "maximo" ou "minimo".
resultado$ponto
resultado$conclusao
resultado$extremos            # a menor e a maior resposta da curva na faixa testada

resultado$coeficientes        # os da curva, na unidade das doses
resultado$resumo              # a média observada e a estimada em cada dose
resultado$contrastes          # os coeficientes ortogonais destas doses

resultado$cv                  # coeficiente de variação do experimento, em %
resultado$pressupostos        # os testes, nos resíduos da ANOVA

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: as médias e a curva.
grafico_doses <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_doses

# 6.2 Resíduos: espalhados em torno do zero, sem leque. Um leque diz que a
# variação muda com a dose.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.3 Q-Q dos resíduos: pontos perto da reta, resíduos próximos da normal.
grafico_quantis <- resultado |>
  grafico_qq()

grafico_quantis

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$termos
textos$grau                   # a forma usada é a que os testes indicam?
textos$falta_de_ajuste
textos$ponto                  # a dose de máxima ou de mínima, ou por que não se relata
textos$equacao
textos$tukey                  # por que as médias não levam letras
textos$limites

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (anova = resultado$anova grava anova.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               anova               = resultado$anova,
               termos              = resultado$termos,
               medias_por_dose     = resultado$resumo,
               coeficientes        = resultado$coeficientes,
               contrastes          = resultado$contrastes,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(doses    = grafico_doses,
               residuos = grafico_ajustados,
               qq       = grafico_quantis,
               pasta    = here("saida", "figuras"),
               largura  = 16,        # em centímetros
               altura   = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
