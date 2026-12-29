# {{TITULO}}

Este Projeto R foi gerado pela Trilha para uma análise de componentes
principais (PCA), em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`explorar_semelhancas()` mostra que observações se parecem e que variáveis
as separam; `grafico_semelhancas()` desenha a figura principal; `escrever_resultados()`
escreve as frases do relatório. Por trás
de cada função roda R comum, no estilo do tidyverse. Para vê-lo, acrescente
`mostrar_codigo = TRUE` a qualquer chamada: a função imprime o código que
vai rodar, com os nomes das suas colunas, e o código mostrado é exatamente
o que rodou. Para entender uma função, digite `ajuda(explorar_semelhancas)`
no console.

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
  os objetos no console: a receita de preparo, a PCA, o que conferir antes de
  ler o mapa, as figuras e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (uma
  variável, o número de componentes, um rótulo, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... explorar_semelhancas(...)` | a variação de cada componente, as cargas e os escores | `saida/tabelas/variancia.csv`, `cargas.csv`, `escores.csv` |
| `resultado \|> grafico_semelhancas(...)` | a figura principal, o mapa com as setas | `saida/figuras/mapa.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$variancia` `` |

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
uma cópia da base, o script traz um **carimbo**: o número de linhas e a
média de cada variável que a Trilha mostrou na tela. Confira os números do R
com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- variáveis: **{{VARIAVEIS}}**;
- peso das variáveis: **{{PESO}}**;
- componentes lidas: **{{COMPONENTES}}**, {{RETENCAO}};
- cores dos pontos: **{{GRUPO}}**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## O que a PCA diz

Cada componente principal (CP) é uma soma ponderada das variáveis. A CP1 é a
que mais espalha as observações; a CP2, a que mais espalha o que sobrou, e
assim por diante. Quando as variáveis andam juntas, poucas componentes guardam
quase toda a variação, e um mapa com duas delas mostra bem as observações.

- **As cargas**, na tabela, são a correlação de cada variável com a componente:
  perto de 1 ou de -1, a variável cresce ou diminui junto com ela. A
  Representação diz quanto da variável as componentes da tabela guardam.
- **Quantas componentes ler** é uma escolha escrita em `componentes = `. A
  análise paralela conta as que passam do que o acaso daria. Uma componente
  pequena ainda pode interessar: em medidas do corpo, a primeira costuma ser o
  tamanho, e a forma aparece nas seguintes.
- **Padronizar** dá o mesmo peso a todas as variáveis. Sem isso, domina a que
  tem a maior variância, que muitas vezes é só a de unidade menor. O roteiro
  mostra as duas contas, em `resultado$caminhos`.
- **Uma observação sem alguma das variáveis fica de fora**, e o relatório diz
  quantas são. Nada é estimado no lugar do que falta.

A PCA descreve esta amostra e não testa diferenças. Para saber se os grupos
diferem, a análise é outra: a comparação de médias ou de medianas.

## Como ler a figura principal

Pontos próximos são observações com valores parecidos. Cada seta aponta para
onde a variável cresce; setas próximas indicam variáveis que andam juntas, e
setas opostas, variáveis em que uma sobe quando a outra desce. A seta curta é
de uma variável mal representada nesse plano. As cores, quando há, não
entraram na conta: grupos separados são uma pista, e não um teste.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a figura
principal e a tabela das cargas. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
