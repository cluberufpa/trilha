# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar uma
correlação de {{METODO}}, escrita em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`relacionar_variaveis()` mede quanto duas variáveis andam juntas;
`grafico_dispersao()` desenha a figura principal; `escrever_resultados()` escreve as frases do relatório. Por trás
de cada função roda R comum, no estilo do tidyverse. Para vê-lo, acrescente
`mostrar_codigo = TRUE` a qualquer chamada: a função imprime o código que
vai rodar, com os nomes das suas colunas, e o código mostrado é exatamente
o que rodou. Para entender uma função, digite `ajuda(relacionar_variaveis)`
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
  os objetos no console: a receita de preparo, a correlação, a figura, os
  pressupostos e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (o método,
  um rótulo, a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... relacionar_variaveis(...)` | o coeficiente, o intervalo, o p e os pressupostos | `saida/tabelas/teste.csv`, `coeficientes.csv` |
| `resultado \|> grafico_dispersao(...)` | a figura principal | {{ARQUIVO_FIGURAS}} |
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
uma cópia da base, o script traz um **carimbo**: o número de linhas e as
médias das duas variáveis que a Trilha mostrou na tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- variável X: **{{ROTULO_X}}**;
- variável Y: **{{ROTULO_Y}}**;
- método: **{{METODO}}**, hipótese **{{HIPOTESE}}**;
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## Método da correlação

{{METODO_README}}

O intervalo de confiança vem da transformação z de Fisher e tem sempre os dois
lados. O script mostra o r e o ρ lado a lado, em `resultado$coeficientes`:
quando se afastam, a relação é curva ou há pontos extremos. O método fica
escrito em `correlacao =`; qualquer troca vai no script e no relatório.

A correlação trata as duas variáveis do mesmo jeito. Para prever uma pela
outra, ou para dizer quanto uma muda a cada unidade da outra, a análise é a
regressão. Cada linha da planilha deve ser uma observação independente:
várias medidas do mesmo peixe ou do mesmo tanque tornam o p otimista.

## Como ler a figura principal

Os pontos são as observações. A linha tracejada só guia o olhar: ela não é o
resultado de uma regressão, e se tira com `mostrar_tendencia = FALSE`. No
canto estão o coeficiente, o intervalo de confiança, o p e o número de
observações. Procure o que o coeficiente esconde: uma relação curva, dois
grupos misturados ou um ponto longe dos outros. A correlação não demonstra
que uma variável cause a outra.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a figura
principal, a tabela da correlação e o resumo das variáveis. As conferências
dos pressupostos ficam no roteiro. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
