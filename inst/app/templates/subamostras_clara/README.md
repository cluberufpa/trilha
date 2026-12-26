# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar uma ANOVA
com subamostras, escrita em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`comparar_medias()` faz o resumo, a ANOVA, os pressupostos e os pares;
`grafico_medias()` desenha a figura principal; `escrever_resultados()` escreve
as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(comparar_medias)` no console.

## O que você encontra

```text
{{PROJETO_RPROJ}}
├── _quarto.yml
├── dados/
│   └── {{ARQUIVO_BRUTO_ARVORE}}a planilha, entrada preservada
├── R/
│   └── analise.R                  o roteiro da análise, em ClaRa
├── imagens/                       fotos e esquemas fornecidos pelo pesquisador
├── relatorios/
│   ├── relatorio.qmd              o relatório, que vira Word
│   ├── referencias.bib
│   ├── apa.csl
│   └── custom-reference.docx
└── saida/                         nasce quando o script roda
    ├── tabelas/
    ├── figuras/
    ├── relatorios/                o Word gerado no Render
    └── sessionInfo.txt
```

Cada arquivo tem um papel só:

- **`R/analise.R` é o caderno de estudo.** Rode as seções em ordem e examine
  os objetos no console: a receita de preparo, a exploração, a análise, os
  diagnósticos dos pressupostos e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (um rótulo,
  a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... comparar_medias(...)` | resumo, ANOVA, os três caminhos, variâncias, pressupostos e pares | `saida/tabelas/resumo_grupos.csv`, `anova.csv`, `caminhos.csv`, `pares.csv`, `medias_unidades.csv` |
| `resultado \|> grafico_medias(...)` | a figura principal | `saida/figuras/barras.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$teste` `` |

## Preparar o computador, uma vez

Instale R, RStudio e Quarto. No console do R, instale os pacotes do CRAN:

```r
install.packages(
{{PACOTES_INSTALAR}}
)
```

Depois, instale a ClaRa. Enquanto ela não estiver no CRAN, vem do GitHub
(os pacotes de que ela precisa vêm junto, todos do CRAN):

```r
remotes::install_github("cluberufpa/ClaRa")
```

Este projeto foi exportado com a ClaRa {{VERSAO_CLARA}}. Para conferir a sua,
rode `packageVersion("clara")`; se for mais antiga, repita a linha acima.
Quando a ClaRa entrar no CRAN, bastará `install.packages("clara")`.

Nenhum pacote é instalado automaticamente durante a análise.

## Gerar o relatório

1. Abra o `.Rproj` e reinicie o R para começar com uma sessão limpa.
2. Abra `relatorios/relatorio.qmd` e clique em **Render**: sai o Word, em
   `saida/relatorios/`.

Também é possível gerá-lo, na raiz do projeto, com:

```sh
quarto render
```

Os caminhos usam `here::i_am()` e `here::here()` para reconhecer este projeto.
Abra o `.Rproj` antes de executar.

## Dados e preparo

A entrada preservada é `dados/{{ARQUIVO_BRUTO}}`, a única coisa na pasta
`dados/`: com uma planilha só, não há subpastas. A Trilha exportou
a receita de preparo: a seção 3 do script a aplica à planilha, com pipe e
dplyr, e o script e o relatório partem da base que ela produz. No lugar de
uma cópia da base, o script traz um **carimbo**: o número de linhas, a
contagem e a média das linhas de cada grupo na Trilha. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- resposta: **{{RESPOSTA}}**;
- grupos comparados: **{{GRUPO}}**;
- unidade independente (a réplica): coluna **{{UNIDADE}}**;
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## Método da ANOVA com subamostras

Em cada unidade independente (um tanque, um rio, uma praia) foram medidas várias
subamostras. A réplica é a unidade: ela recebeu o tratamento, ou foi escolhida
no estudo. Medir mais peixes no mesmo tanque melhora a média daquele tanque, mas
não cria outro tanque.

`resultado$caminhos` põe três contas lado a lado:

1. **Médias por unidade**: a ANOVA de um fator com uma média por unidade. É dela
   que saem a conclusão, o teste de Tukey, as letras e o tamanho de efeito.
2. **Modelo misto**: usa todas as subamostras, com a unidade como efeito
   aleatório. Serve de conferência. Com o mesmo número de subamostras em cada
   unidade, dá o mesmo F, a não ser quando estima em zero a variância entre as
   unidades. Se ele levar à conclusão contrária, o resultado está no limite:
   relate os dois, sem escolher o de menor p.
3. **Cada subamostra como réplica**: está errada. É a pseudorreplicação, e
   aparece só para se ver o tamanho do erro. Não vai para o relatório.

A correlação intraclasse diz quanto da variação dentro dos grupos está entre as
unidades. Perto de 1, medir mais subamostras por unidade acrescenta pouco; perto
de 0, as unidades do mesmo grupo quase não diferem. Mesmo quando ela é zero, a
réplica continua a ser a unidade.

Não é um delineamento em blocos nem são medidas repetidas: lá, o bloco ou o
indivíduo passa por todos os tratamentos; aqui, cada unidade está num só.

## Como ler a figura principal

Cada coluna de pontos é uma unidade: os pontos pequenos são as subamostras, e o
grande, a média delas. A barra e o losango marcam a média das unidades do grupo.
O rótulo traz média ± DP das médias por unidade. As hastes mostram o IC da média
no nível escolhido, calculado com o número de unidades, e não com o de
subamostras. IC e DP respondem a perguntas diferentes; não se deve interpretar um
como se fosse o outro. Para saber quais grupos diferem, use as letras.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela da
ANOVA, o resumo por grupo e a figura principal. A exploração e os
diagnósticos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
