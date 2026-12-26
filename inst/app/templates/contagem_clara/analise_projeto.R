# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
{{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(relacionar_variaveis). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (família, rótulo,
# confiança, figura) precisa ser mudada lá também.
#
# Uma contagem é um número inteiro (0, 3, 12). A CPUE e a densidade não são:
# use a contagem bruta e ponha as horas ou a área em esforco. Se há um total
# conhecido (ovos incubados, peixes examinados), a pergunta é sobre uma
# proporção: calcule-a em cada unidade e compare-a.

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

{{COMENTARIO_GLIMPSE}}
glimpse(base)

# 4. Ajustar o modelo ------------------------------------------------------
# familia = diz como as contagens variam. O Poisson supõe a variância igual à
# média; a binomial negativa aceita uma variância maior, a regra em parasitos,
# larvas e capturas. Ignorar essa variação dá um p pequeno demais.
{{COMENTARIO_FAMILIA}}
{{CHAMADA_RELACIONAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: a razão de taxas (2 é o dobro; 0,5, a metade; 1, nenhuma
# mudança) e o D², a fração do desvio que o modelo explica.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$teste               # a razão de verossimilhança de cada variável
resultado$coeficientes        # na escala do logaritmo (B), com a razão de taxas e o IC
resultado$resumo              {{COMENTARIO_RESUMO}}
{{TRECHO_PARES}}
resultado$caminhos            # o mesmo teste nas duas famílias: a conclusão muda?
resultado$familias            # a dispersão, o θ, o AIC e o teste entre as duas
resultado$pressupostos        # a variação e os zeros, contra o que o modelo espera
resultado$zeros               # zeros observados e esperados: muitos não são excesso
resultado$influencia          # observações para conferir na planilha (linha_da_base)

# 6. Gráficos --------------------------------------------------------------
{{COMENTARIO_FIGURA}}
grafico_contagem <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_contagem

# 6.2 Resíduos quantílicos: espalhados em torno do zero, quase todos entre -3 e
# 3, quando a família descreve bem as contagens.
grafico_ajustados <- resultado |>
  grafico_residuos()

grafico_ajustados

# 6.3 Q-Q dos resíduos: pontos perto da reta, família adequada. Troque a família
# na chamada e compare as duas figuras.
grafico_quantis <- resultado |>
  grafico_qq()

grafico_quantis

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$razao
textos$familia
textos$caminhos               # a outra família levaria à mesma conclusão?
{{TRECHO_ESFORCO}}

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (resumo = resultado$resumo grava resumo.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               coeficientes        = resultado$coeficientes,
               resumo              = resultado$resumo,
{{SALVAR_PARES}}
               duas_familias       = resultado$caminhos,
               testes_pressupostos = resultado$pressupostos,
               influencia          = resultado$influencia,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(contagem = grafico_contagem,
               residuos = grafico_ajustados,
               qq       = grafico_quantis,
               pasta    = here("saida", "figuras"),
               largura  = 18,                  # em centímetros
               altura   = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
