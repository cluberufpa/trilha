# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar uma comparação
de proporções, escrita em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`comparar_proporcoes()` monta a tabela de contingência, faz o teste e estima a
proporção de cada grupo com o seu intervalo; `grafico_proporcoes()` desenha a
figura principal; `escrever_resultados()` escreve as frases do relatório.
Por trás de cada função roda R comum, no estilo do tidyverse. Para vê-lo,
acrescente `mostrar_codigo = TRUE` a qualquer chamada: a função imprime o
código que vai rodar, com os nomes das suas colunas, e o código mostrado é
exatamente o que rodou. Para entender uma função, digite
`ajuda(comparar_proporcoes)` no console.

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
  os objetos no console: a receita de preparo, o teste, as proporções, os
  resíduos de cada célula, as frequências esperadas e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (o teste,
  a categoria em destaque, um rótulo, um detalhe da figura) precisa ser mudada
  também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... comparar_proporcoes(...)` | teste, proporções, células e pressupostos | `saida/tabelas/teste.csv`, `proporcoes.csv`, `celulas.csv` |
| `resultado \|> grafico_proporcoes(...)` | a figura principal | `saida/figuras/proporcoes.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$proporcoes` `` |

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
contagem de cada categoria por grupo que a Trilha mostrou na tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- resposta: **{{RESPOSTA}}**;
- grupos comparados: **{{GRUPOS}}**;
{{DETALHES}}
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## O teste e a regra de Cochran

O teste de independência pergunta se a proporção das categorias muda de um
grupo para outro. O p do qui-quadrado de Pearson é confiável quando as
frequências esperadas bastam: no máximo 20% das células abaixo de 5 e nenhuma
abaixo de 1 (regra de Cochran, em `resultado$pressupostos`). Quando não
bastam, usa-se o teste exato de Fisher ou, em tabelas grandes, o p por Monte
Carlo. A escolha fica escrita na chamada, em `teste =`. Cada observação entra
na tabela uma vez só: para pares (antes e depois), o teste é outro, o McNemar.

## Como ler a figura principal

Cada ponto é a proporção de uma categoria num grupo, e a barra é o intervalo
de confiança exato (Clopper-Pearson); ao lado, a porcentagem e a contagem. Com
uma categoria em destaque, a linha tracejada marca a proporção no conjunto.
Grupos pequenos têm intervalos largos: a falta de evidência de diferença não
mostra que as proporções sejam iguais.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela de
contingência, a tabela do teste e a figura principal. A exploração e as
conferências ficam no roteiro. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
