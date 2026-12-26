# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(comparar_variancias). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (rótulo, confiança,
# figura) precisa ser mudada lá também.
#
# Se o que você quer comparar são as médias, não comece por aqui: a variância
# é então um pressuposto, e comparar_medias() já a confere com o Levene. Este
# roteiro serve quando a pergunta é a própria variação.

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

# 4. Comparar a variação ---------------------------------------------------
{{COMENTARIO_COMPARAR}}
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

{{COMENTARIO_EFEITO}}
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$resumo              {{COMENTARIO_RESUMO}}
resultado$teste               # o teste que conclui, com o intervalo e o p
resultado$caminhos            # os dois caminhos: com e sem supor distribuição normal
resultado$pressupostos        # {{COMENTARIO_PRESSUPOSTO}}

# 6. Gráficos --------------------------------------------------------------
{{COMENTARIO_FIGURA}}
grafico_variacao <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_variacao

# 6.2 Q-Q: pontos perto da reta, dados compatíveis com a distribuição normal.
# É o que decide entre os dois caminhos de normalidade = .
grafico_normal <- resultado |>
  grafico_qq()

{{TRECHO_FIGURAS}}

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas = {{CASAS}})  # as casas do desvio padrão nas frases

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$efeito
textos$conferencia
textos$pressupostos

{{TRECHO_CV}}

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (resumo = resultado$resumo grava resumo.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               resumo              = resultado$resumo,
               teste_variancias    = resultado$teste,
               dois_caminhos       = resultado$caminhos,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

{{SALVAR_FIGURAS}}
               pasta    = here("saida", "figuras"),
               largura  = 18,                  # em centímetros
               altura   = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
