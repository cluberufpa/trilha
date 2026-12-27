# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
{{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(modelar_resposta). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (preditor, rótulo,
# confiança, figura) precisa ser mudada lá também.
#
# Os preditores são escolhidos pela pergunta, antes de olhar os resultados.
# Tirar os de p alto e testar de novo, nos mesmos dados, deixa os p e os
# intervalos otimistas: por isso, aqui, nenhum sai do modelo.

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

# A base pronta: a resposta e as medidas devem ser números, e as categorias,
# fator (fct).
glimpse(base)

# 4. Ajustar o modelo ------------------------------------------------------
# Todos os preditores entram juntos. Cada coeficiente diz quanto a resposta
# muda, em média, a cada unidade daquele preditor, entre observações com os
# mesmos valores dos outros.
{{COMENTARIO_REFERENCIA}}
{{COMENTARIO_ORDEM}}
{{CHAMADA_MODELAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: o R² do modelo e o R² parcial de cada preditor, a parte do
# que os outros deixaram sem explicar que ele explica. Eles não se somam.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$coeficientes        # B, erro padrão, IC, t, p e o padronizado
resultado$preditores          # o teste de cada um com os outros, R² parcial e VIF

# Os preditores repetem a mesma informação? VIF abaixo de 5 não preocupa; a
# partir de 10, não leia os coeficientes deles um a um: junte-os numa medida
# só, ou fique com o que a pergunta pede.
resultado$correlacoes

# O QUE CONFERIR: o coeficiente muda muito de tamanho ou de sinal quando o
# preditor está sozinho? O p robusto (HC3) e o modelo sem a linha de maior
# distância de Cook levam à mesma conclusão?
resultado$caminhos

# O modelo inteiro e os que perdem um preditor. Serve para olhar, e não para
# escolher: diferença de AIC menor que 2 é empate.
resultado$comparacao

resultado$pressupostos        # linha reta, normalidade e variância constante
resultado$influencia          # observações para conferir na planilha (linha_da_base)
resultado$faixa               # o modelo só vale dentro da faixa medida

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo: um painel por preditor
# numérico. Cada ponto é a observação sem o efeito dos outros preditores; a
# linha é o efeito daquele, com os outros na média.
grafico_multipla <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_multipla

# 6.2 Resíduos: espalhados em torno do zero, sem curva e sem leque. Uma curva
# pede o logaritmo ou outra forma; um leque, o p robusto.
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
textos$coeficientes
textos$equacao
textos$colinearidade
textos$caminhos               # a conclusão muda com outro caminho?
textos$selecao                # por que nenhum preditor foi retirado
textos$limites

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (resumo = resultado$resumo grava resumo.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               coeficientes        = resultado$coeficientes,
               preditores          = resultado$preditores,
               caminhos            = resultado$caminhos,
               comparacao_modelos  = resultado$comparacao,
               correlacoes         = resultado$correlacoes,
               testes_pressupostos = resultado$pressupostos,
               influencia          = resultado$influencia,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(regressao_multipla = grafico_multipla,
               residuos           = grafico_ajustados,
               qq                 = grafico_quantis,
               pasta              = here("saida", "figuras"),
               largura            = 18,        # em centímetros
               altura             = {{ALTURA_FIGURA}})

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
