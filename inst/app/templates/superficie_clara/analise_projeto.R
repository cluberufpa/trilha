# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
{{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(modelar_superficie). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (preditor, rótulo,
# confiança, figura) precisa ser mudada lá também.
#
# O cálculo sempre devolve um ponto estacionário, até quando não há ótimo. Por
# isso, a ordem das perguntas é: a curva é necessária? O ponto é um máximo ou um
# mínimo? Ele fica onde há dados? Os dados dizem onde ele está com segurança?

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

# A base pronta: a resposta e os dois preditores devem ser números.
glimpse(base)

# 4. Ajustar a superfície --------------------------------------------------
# A resposta em função dos dois preditores, dos seus quadrados e da interação.
{{COMENTARIO_FALTA}}
{{COMENTARIO_ORDEM}}
{{CHAMADA_MODELAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: o R² da superfície e o R² parcial de cada parte dela.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
# Leia os testes nesta ordem: o modelo; a segunda ordem (a curva é necessária?);
# a interação; e cada preditor, com os seus três termos.
resultado$testes

# O ponto estacionário, na unidade dos preditores. `dentro` diz se ele cai onde
# há dados; `precisa`, se a região de confiança dele também cai.
resultado$ponto
resultado$conclusao           # "maximo" e "minimo" se relatam; os outros, não
resultado$extremos            # a menor e a maior resposta estimadas onde há dados

# Os coeficientes, nas duas escalas. Não se leem um a um: o efeito de cada
# preditor está em três termos.
resultado$coeficientes

# O QUE CONFERIR: o p robusto (HC3) e o modelo sem a linha de maior distância de
# Cook levam à mesma conclusão? O ponto fica no mesmo lugar?
resultado$caminhos

resultado$repeticoes          # quantas combinações, e quantas linhas repetidas
resultado$pressupostos        # forma, normalidade e variância constante
resultado$influencia          # observações para conferir na planilha (linha_da_base)
resultado$cobertura           # a parte do quadro, de 0 a 1, em que há dados

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: a superfície vista de cima. Os
# pontos são as combinações medidas; em branco, onde não há dados.
grafico_mapa <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_mapa

# 6.2 A mesma superfície em 3D, para ver a forma: um morro, uma sela, uma rampa? Mude
# giro e altura para olhar de outro lado. Para ler valores, fique com a de cima.
grafico_3d <- resultado |>
{{FIGURA_3D}}

grafico_3d

# 6.3 Resíduos: espalhados em torno do zero, sem curva e sem leque. Uma curva
# diz que sobrou uma forma que a superfície não acompanha.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.4 Q-Q dos resíduos: pontos perto da reta, resíduos próximos da normal.
grafico_quantis <- resultado |>
  grafico_qq()

grafico_quantis

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$curva
textos$ponto                  # o máximo ou o mínimo, ou por que não se relata
textos$extremos
textos$falta_de_ajuste
textos$caminhos               # a conclusão muda com outro caminho?
textos$equacao
textos$limites

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (testes = resultado$testes grava testes.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               testes              = resultado$testes,
               ponto_estacionario  = resultado$ponto,
               extremos            = resultado$extremos,
               coeficientes        = resultado$coeficientes,
               caminhos            = resultado$caminhos,
               testes_pressupostos = resultado$pressupostos,
               influencia          = resultado$influencia,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(superficie    = grafico_mapa,
               superficie_3d = grafico_3d,
               residuos      = grafico_ajustados,
               qq            = grafico_quantis,
               pasta         = here("saida", "figuras"),
               largura       = 16,        # em centímetros
               altura        = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
