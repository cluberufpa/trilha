# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar
a tendência no tempo de um acompanhamento, em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`modelar_tendencia()` diz se a resposta aumenta ou diminui ao longo dos anos;
`grafico_dispersao()` desenha a figura principal;
`escrever_resultados()` escreve as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(modelar_tendencia)` no console.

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
  Render não lê o script. Por isso, uma escolha mudada no script (um
  rótulo, a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... modelar_tendencia(...)` | a mudança por ano, a série mensal e os meses do ano | `saida/tabelas/tendencia.csv` e outras |
| `resultado \|> grafico_dispersao(...)` | a figura principal | `saida/figuras/tendencia.png` |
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
uma cópia da base, o script traz um **carimbo**: o número de linhas, o
período e a média que a Trilha mostrou na tela. Confira a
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

O modelo é uma reta no tempo mais o efeito de cada mês do ano, com a autocorrelação
entre coletas vizinhas (mínimos quadrados generalizados, com `nlme::gls()`).

- **Por que descontar o mês.** Muitas respostas sobem e descem todos os anos. Uma
  série que começa na época ruim e termina na boa pareceria aumentar.
- **Por que a autocorrelação.** Um mês de muita captura costuma vir depois de outro de
  muita captura. Meses parecidos repetem parte da informação. A regressão comum conta
  cada mês como uma informação nova: numa série sem tendência nenhuma, ela "acha" uma
  bem mais vezes do que os 5% prometidos. `resultado$caminhos` mostra as duas contas.
- **A conta é por mês.** Várias medidas do mesmo mês viram uma média. Se o que
  interessa é o total do mês, some antes.
- **Mês sem dado** fica sem dado. O modelo sabe quantos meses há entre uma coleta e a
  seguinte. O que ele não sabe é por que o mês faltou: se foi por um motivo ligado à
  resposta, como um defeso, diga isso no texto.
- **Mais de um ponto.** A série é a média deles, descontado o nível próprio de cada um.
  Os pontos não contam como repetições: passam juntos pelos mesmos anos.
- **Em porcentagem ou na unidade.** A porcentagem usa o logaritmo da resposta e serve
  ao que varia mais quando é maior. Ela não aceita zeros.
- **Série curta.** São precisos dois anos. Com menos de cinco, trate a conclusão como
  provisória: o teste ainda erra mais do que promete.

**A reta resume; a figura conta.** Um degrau num ano só também aparece como tendência.
Se o primeiro pressuposto, o da mudança igual no período todo, for rejeitado, descreva a
série por partes.

**O que a análise não faz.** Ela não prevê os próximos meses e não diz a causa da mudança.
Uma troca de aparelho, de esforço ou de quem mede também produz tendência.

## Como ler a figura principal

A linha clara é o valor de cada mês, interrompida onde falta mês. Os pontos são o mesmo
valor, descontado o mês do ano. A linha escura é a tendência, com a faixa do intervalo de
confiança. Com a mudança em porcentagem, o eixo vertical fica em escala logarítmica.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a figura da
série, a tabela da tendência e a dos meses do ano. A comparação com a regressão
comum e os gráficos dos resíduos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
