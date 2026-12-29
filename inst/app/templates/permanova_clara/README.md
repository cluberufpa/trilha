# {{TITULO}}

Este Projeto R foi gerado pela Trilha para uma
comparação de grupos por várias variáveis (PERMANOVA), em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`comparar_perfis()` compara os grupos, aqui por várias
variáveis juntas; `grafico_semelhancas()` desenha a figura principal; `escrever_resultados()`
escreve as frases do relatório. Por trás
de cada função roda R comum, no estilo do tidyverse. Para vê-lo, acrescente
`mostrar_codigo = TRUE` a qualquer chamada: a função imprime o código que
vai rodar, com os nomes das suas colunas, e o código mostrado é exatamente
o que rodou. Para entender uma função, digite `ajuda(comparar_perfis)`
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
  os objetos no console: a receita de preparo, os dois testes, o que
  conferir antes de concluir, as figuras e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (uma
  variável, a distância, um rótulo, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... comparar_perfis(...)` | a PERMANOVA, a dispersão, os pares e o resumo dos grupos | `saida/tabelas/permanova.csv`, `dispersao.csv`, `pares.csv`, `grupos.csv`, `variaveis.csv` |
| `resultado \|> grafico_semelhancas(...)` | a figura principal, o mapa das distâncias com os grupos em cores | `saida/figuras/mapa.png` |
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
uma cópia da base, o script traz um **carimbo**: o número de linhas e a
média de cada variável que a Trilha mostrou na tela. Confira os números do R
com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- variáveis: **{{VARIAVEIS}}**;
- grupos: **{{GRUPO}}**;
- unidade independente: **{{UNIDADE}}**;
- distância: **{{DISTANCIA}}**, com os valores {{ESCALA}};
- permutações: **{{PERMUTACOES}}**, com a semente {{SEMENTE}}.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## O que a PERMANOVA diz

Ela mede a distância entre cada par de observações e pergunta se as do mesmo
grupo estão mais perto umas das outras do que o acaso daria. É a ANOVA de um
fator com muitas respostas.

- **O p vem de sorteios.** Os grupos são sorteados de novo entre as unidades, e o p
  é a parte dos sorteios com um F tão grande quanto o dos dados. A semente repete o
  mesmo sorteio; outra mudaria um pouco o p.
- **Só se sorteia o que é independente.** Se várias linhas vêm do mesmo tanque,
  local ou indivíduo, elas são subamostras: escreva `unidade = `, e cada unidade
  entra com a sua média. Sem isso, o p sai baixo demais.
- **Posição ou espalhamento?** O teste também reage a grupos que se espalham de
  modo diferente. Por isso a dispersão é testada junto, e `textos$conclusao` lê as
  duas respostas.
- **Poucas observações, poucos sorteios.** Com 3 contra 3, há só 10 divisões, e o p
  de um par não desce de 0,1. A coluna `p_minimo` de `resultado$pares` diz até onde
  ele poderia ir, já corrigido.
- **Ela não diz qual variável muda.** `resultado$variaveis` traz a parte da variação
  de cada uma que está entre os grupos, sem teste.
- **Medidas repetidas, blocos e dois fatores** pedem outro sorteio e não cabem aqui.

## Como ler a figura principal

É o mapa das distâncias (PCoA): pontos próximos são parecidos. As cores são os
grupos, e o contorno é a volta dos pontos de cada um, não um intervalo de
confiança. O teste usou todas as distâncias, e o mapa mostra só dois eixos: grupos
que se cobrem nele podem se separar em outro.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela
dos testes, a figura principal e a tabela dos grupos. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
