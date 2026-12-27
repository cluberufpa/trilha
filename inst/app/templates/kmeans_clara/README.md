# {{TITULO}}

Este Projeto R foi gerado pela Trilha para um agrupamento
por k-means, em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`explorar_semelhancas()` mostra que observações se parecem e forma os
grupos; `grafico_dispersao()` desenha a figura principal; `escrever_resultados()`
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
  os objetos no console: a receita de preparo, o agrupamento, o que conferir
  antes de confiar nos grupos, as figuras e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (uma
  variável, o número de grupos, um rótulo, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... explorar_semelhancas(...)` | os grupos, o perfil de cada um e o grupo de cada observação | `saida/tabelas/grupos.csv`, `perfil.csv`, `observacoes.csv`, `divisoes.csv` |
| `resultado \|> grafico_dispersao(...)` | a figura principal, o mapa com os grupos em cores e os centros | `saida/figuras/mapa.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$quantos` `` |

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
- distância: **{{DISTANCIA}}**;
- grupos: **{{GRUPOS}}**, {{CORTE}};
- grupo conhecido, só para comparar: **{{CONHECIDO}}**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## O que o agrupamento diz

O método sorteia tantas observações quantos são os grupos, para serem os
primeiros centros. Cada observação vai para o centro mais próximo, e cada
centro passa a ser a média das suas observações. Repete até nada mudar.

- **O sorteio pesa.** Uma tentativa só pode parar numa solução pior. Por isso
  são 50, sempre com a mesma semente, e fica a de menor variação dentro dos
  grupos. `resultado$comecos` mostra onde cada uma pararia.
- **O número de grupos** é uma escolha escrita em `numero_grupos = `; com 1, as
  observações não são divididas. A silhueta compara as divisões: perto de 1,
  cada observação está bem dentro do seu grupo; perto de 0, na fronteira.
- **O método sempre forma grupos**, mesmo quando não há nenhum. Por isso,
  `resultado$sugestao` compara a silhueta dos dados com a de nuvens sorteadas
  sem grupos, e pode sugerir não dividir.
- **Ele procura grupos arredondados**, de tamanho e espalhamento parecidos. Um
  grupo comprido pode sair partido ao meio: `resultado$verificacoes` avisa.
- **K-means ou hierárquico?** O k-means serve a muitas observações e a grupos
  sem hierarquia; o hierárquico, a poucas, ou para ver grupos dentro de grupos.
  `resultado$caminhos` compara os dois com os mesmos dados.
- **Uma observação sem alguma das variáveis fica de fora**, e o relatório diz
  quantas são. Nada é estimado no lugar do que falta.

**Não compare os grupos formados por ANOVA nas mesmas variáveis.** Eles foram
feitos para diferir nelas, e o p sairia baixo mesmo sem grupo nenhum. Um teste
pede uma variável que não entrou na conta.

## Como ler a figura principal

É um mapa das observações, feito com as duas primeiras componentes principais
das mesmas variáveis: pontos próximos têm valores parecidos. As cores são os
grupos, e os números, os centros deles; o grupo 1 é o mais à esquerda. As setas
apontam para onde cada variável cresce. O mapa mostra só duas direções, e a
divisão usou todas as variáveis: grupos que se cobrem nele podem se separar em
outra.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a figura
principal e a tabela do perfil dos grupos. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
