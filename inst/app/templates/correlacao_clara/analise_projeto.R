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
# roda sozinho. Por isso, uma escolha mudada aqui (método, rótulo,
# confiança, figura) precisa ser mudada lá também.

# 1. Preparar o ambiente ---------------------------------------------------
library(here)
here::i_am("R/analise.R")  # here() monta os caminhos a partir da raiz do projeto
{{BIBLIOTECAS_PREPARO}}
library(clara)  # as funções da ClaRa; instalação no README

# 2. Ler a planilha --------------------------------------------------------
# A planilha que viajou no projeto entra aqui, sem nenhuma alteração.
{{TRECHO_IMPORTAR}}

# 3. Preparar a base da correlação ------------------------------------------
{{TRECHO_PREPARO}}

# A base pronta: as duas variáveis devem ser números (dbl ou int).
glimpse(base)

# 4. Medir a correlação ----------------------------------------------------
# Duas variáveis que variam juntas, sem resposta nem preditor: trocá-las de
# lugar não muda o coeficiente.
{{EXPLICACAO_METODO}}
{{CHAMADA_RELACIONAR}}

resultado                     # um pequeno relatório no console

# Tamanho de efeito: o próprio coeficiente, com a leitura de Cohen.
efeito <- resultado |>
  medir_efeito()

efeito

# 5. Tabelas ---------------------------------------------------------------
{{TABELAS_SCRIPT}}

# 6. Gráficos --------------------------------------------------------------
# 6.1 Figura principal, a que vai para o artigo. Olhe-a antes de concluir:
# uma curva, dois grupos misturados ou um ponto extremo não aparecem no
# coeficiente.
grafico_principal <- resultado |>
{{FIGURA_PRINCIPAL}}

grafico_principal

{{TRECHO_QQ}}

# 7. Textos dinâmicos ------------------------------------------------------
# Frases que mudam junto com os dados. No Quarto: `r textos$teste`.
textos <- resultado |>
  escrever_resultados(casas = 2)  # casas do coeficiente

textos

# Cada frase também pode ser vista sozinha, pelo nome depois do $:
textos$alerta

# 8. Salvar cópias ---------------------------------------------------------
# Cópias para compartilhar: o relatório não lê estes arquivos. O nome antes
# do = vira o nome do arquivo (teste = resultado$teste grava teste.csv). As
# tabelas saem em CSV que o Excel em português abre.
salvar_tabelas(base                = base,     # a base preparada pela receita
               teste               = resultado$teste,
               coeficientes        = resultado$coeficientes,
               resumo_variaveis    = resultado$resumo,
               testes_pressupostos = resultado$pressupostos,
               tamanho_efeito      = efeito,
               pasta               = here("saida", "tabelas"))

{{SALVAR_FIGURAS}}
               pasta     = here("saida", "figuras"),
               largura   = 16,                  # em centímetros
               altura    = 11)

# 9. Registrar o ambiente --------------------------------------------------
# As versões da ClaRa, do R e dos pacotes usadas nesta execução.
registrar_ambiente(arquivo = here("saida", "sessionInfo.txt"))
