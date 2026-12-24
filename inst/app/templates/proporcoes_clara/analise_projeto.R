# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(comparar_proporcoes). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (teste, categoria em
# destaque, rótulo, figura) precisa ser mudada lá também.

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

# A base pronta: a resposta e os grupos devem ser fatores (fct). Uma mesma
# categoria escrita de dois jeitos ("Fêmea" e "femea") aparece como duas.
glimpse(base)

# 4. Comparar as proporções ------------------------------------------------
# A tabela de contingência, o teste, as proporções com intervalo, os resíduos
# de cada célula e a conferência das frequências esperadas, numa função só.
{{EXPLICACAO_TESTE}}
# O teste vai escrito na chamada: a ClaRa não o escolhe sozinha.
{{CHAMADA_COMPARAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: a força da associação, com intervalo e leitura.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
resultado$tabela              # as contagens observadas
resultado$teste               # qui-quadrado, graus de liberdade e p
resultado$proporcoes          # a proporção em cada grupo, com o IC exato
resultado$geral               # a proporção no conjunto
resultado$celulas             # observadas, esperadas e resíduo ajustado
resultado$pressupostos        # a regra de Cochran para as esperadas

# 6. Figura principal ------------------------------------------------------
# A que vai para o artigo: a proporção de cada grupo, com o intervalo de
# confiança. Todas as escolhas escritas, com as opções ao lado.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$proporcoes
textos$residuos
textos$pressupostos

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (celulas = resultado$celulas grava celulas.csv).
# As tabelas saem em CSV que o Excel em português abre direto.
salvar_tabelas(base                = base,     # a base preparada pela receita
               teste               = resultado$teste,
               proporcoes          = resultado$proporcoes,
               celulas             = resultado$celulas,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

salvar_figuras(proporcoes = grafico_principal,
               pasta      = here("saida", "figuras"),
               largura    = 18,                 # em centímetros
               altura     = 12)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
