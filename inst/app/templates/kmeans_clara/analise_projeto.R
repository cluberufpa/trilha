# {{TITULO_COMENTARIO}}: ROTEIRO DE ANÁLISE EM ClaRa
# x========================================================================x
# Pergunta: {{PERGUNTA_COMENTARIO}}
#
# Rode as seções em ordem (Ctrl+Enter; sumário: Ctrl+Shift+O).
# Cada função da ClaRa responde a uma pergunta da pesquisa. Para entender
# uma: ajuda(explorar_semelhancas). Para ver o R por trás dela, acrescente
# mostrar_codigo = TRUE à chamada.
# Este roteiro é o caderno de estudo: aqui se explora e se confere.
# O relatório (relatorios/relatorio.qmd) repete as chamadas principais e
# roda sozinho. Por isso, uma escolha mudada aqui (variáveis, número
# de grupos, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base do agrupamento ----------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: variáveis são números (dbl ou int); grupos, fatores (fct).
glimpse(base)

# 4. Formar os grupos ------------------------------------------------------
# O k-means põe cada observação no grupo do centro mais próximo, e o centro é
# a média do grupo. Ele sempre forma grupos, mesmo quando não há nenhum.
{{EXPLICACAO_ESCOLHAS}}
{{CHAMADA_HCA}}

resultado                     # um pequeno relatório no console

# 5. O que conferir antes de confiar nos grupos ----------------------------
# Quantos grupos? A silhueta de cada divisão (perto de 1, grupos separados) e o
# que ela sugere. limite_acaso é o que uma nuvem só, sem grupos, chegaria a dar.
# entre_grupos sempre sobe com mais grupos; o cotovelo é onde o ganho passa a
# ser pequeno. Ele ajuda a ler, e não decide.
resultado$avaliacao
resultado$sugestao

# O QUE CONFERIR: a leitura de cada linha. São sinais de problema um grupo de
# uma observação só, grupos compridos, que o k-means pode partir ao meio, e
# grupos que são apenas o tamanho (pequenos, médios e grandes).
resultado$verificacoes
{{TRECHO_COMECOS}}

# Os mesmos dados com o agrupamento hierárquico e com a outra escala. Concordância
# perto de 1: os grupos quase não mudam. Longe disso, não os trate como
# definitivos.
resultado$caminhos
{{TRECHO_CONHECIDO}}

# 6. Tabelas ---------------------------------------------------------------
resultado$grupos              # quantas observações em cada grupo
resultado$perfil              # as médias de cada variável em cada grupo
resultado$variaveis           # quanto cada variável separa os grupos
resultado$observacoes         # o grupo e a distância ao centro de cada linha
resultado$amostra             # as linhas da base e as que entraram

# Não compare os grupos por ANOVA nessas variáveis: eles foram feitos para
# diferir nelas, e o p sairia baixo mesmo sem grupo nenhum.

# 7. Gráfico ---------------------------------------------------------------
# A figura principal: o mapa. Pontos próximos têm valores parecidos; as cores
# são os grupos, e os números, os centros deles. O mapa mostra só duas
# direções: grupos que se cobrem aqui podem se separar em outra componente.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

# 8. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$quantos`.
textos <- resultado |>
  escrever_resultados()

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$perfil

# 9. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (perfil = resultado$perfil grava perfil.csv).
# As tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base        = base,             # a base preparada pela receita
               grupos      = resultado$grupos,
               perfil      = resultado$perfil,
               observacoes = resultado$observacoes,
               divisoes    = resultado$avaliacao,
               pasta       = here("saida", "tabelas"))

salvar_figuras(mapa    = grafico_principal,
               pasta   = here("saida", "figuras"),
               largura = 17,                 # em centímetros
               altura  = 14)

# 10. Registrar o ambiente -------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
