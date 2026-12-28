# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar
a resposta às doses de um experimento, em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`modelar_doses()` faz a ANOVA, divide o efeito das doses e ajusta a curva;
`grafico_dispersao()` desenha a figura principal;
`escrever_resultados()` escreve as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(modelar_doses)` no console.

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
  Render não lê o script. Por isso, uma escolha mudada no script (o grau,
  um rótulo, a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... modelar_doses(...)` | a ANOVA, o efeito dividido, a curva e as médias | `saida/tabelas/anova.csv` e outras |
| `resultado \|> grafico_dispersao(...)` | a figura principal | `saida/figuras/doses.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$ponto` `` |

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
uma cópia da base, o script traz um **carimbo**: o número de linhas e as
médias que a Trilha mostrou na tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

{{VARIAVEIS_README}}
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## O método

A pergunta é: {{PERGUNTA_README}}

As doses são quantidades numa mesma escala: 0, 4, 8 e 12 g/kg, por exemplo. A
análise é a ANOVA, com o efeito das doses dividido em linear, quadrático e cúbico,
os **polinômios ortogonais**. Todas as partes são testadas com o mesmo erro, o das
repetições.

- **Por que não o Tukey.** Ele pergunta quais médias diferem, como se as doses
  fossem nomes. A curva usa a ordem e o espaço entre elas, e responde também pelas
  doses que ficaram entre as testadas.
- **O linear pode não ser significativo e haver efeito.** Uma resposta que sobe e
  desce por igual não tem reta. Leia o F das doses e todos os termos.
- **O grau vai escrito na chamada.** 0 é a média geral; 1, a reta; 2, a parábola; 3,
  a cúbica. `resultado$sugestao` diz o que os testes indicam: há efeito quando o F
  das doses ou o termo linear é significativo; então, vale o maior termo
  significativo, até o cúbico. O grau previsto no planejamento vale mais.
- **A falta de ajuste** testa o que as médias têm além da curva. Se for
  significativa, falta um grau. Com o grau igual ao número de doses menos um, a curva
  passa por todas as médias, e não sobra nada para testar: com três doses, isso já
  acontece na parábola.
- **A dose de máxima ou de mínima** só se relata quando o termo quadrático é
  significativo e o intervalo de confiança dela (Fieller) cabe na faixa testada.
  `textos$ponto` traz a dose, ou explica por que ela não se relata.
- **Espaços ou repetições desiguais** entre as doses não impedem a análise. Os
  coeficientes são calculados para as doses do experimento.
- **Pressupostos.** Resíduos normais (Shapiro-Wilk) e variâncias parecidas entre as
  doses (Levene); com blocos, também a aditividade (Tukey).

**A repetição é a unidade que recebeu a dose.** Se a ração foi sorteada entre
tanques, a repetição é o tanque. Com vários peixes por tanque, `unidade = ` faz a
média de cada um antes da análise.

**Quando não é este o caso.** Medir os mesmos animais em vários dias não sorteia os
dias: são medidas repetidas. Tratamentos sem quantidade, como tipos de ração, pedem a
ANOVA de um fator. Duas medidas de campo pedem uma regressão.

## Como ler a figura principal

Os pontos claros são as observações; os escuros, a média de cada dose. A linha é a
curva escolhida, com a faixa do intervalo de confiança da média. O losango só aparece
quando há uma dose de máxima ou de mínima a relatar. A curva vale só na faixa testada.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela
da ANOVA, a das médias e a figura principal. Os coeficientes ortogonais e os
gráficos dos resíduos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
