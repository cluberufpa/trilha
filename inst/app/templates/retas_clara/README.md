# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comparar a relação
entre duas medidas em grupos diferentes, com uma reta por grupo, escrita em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`relacionar_variaveis()`, com `grupos =`, ajusta uma reta por grupo, testa se
elas diferem e confere os resíduos; `grafico_reta()` desenha a figura
principal; `escrever_resultados()` escreve as frases do relatório. Por trás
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
  os objetos no console: a receita de preparo, as retas, os diagnósticos dos
  resíduos, as observações influentes e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (um rótulo,
  a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... relacionar_variaveis(...)` | a reta de cada grupo, a comparação entre elas, os pressupostos e a influência | `saida/tabelas/retas.csv`, `teste_das_retas.csv` |
| `resultado \|> grafico_reta(...)` | a figura principal | `saida/figuras/retas.png` |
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
contagem e a média da resposta em cada grupo que a Trilha mostrou na tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- resposta: **{{RESPOSTA}}**;
- preditor: **{{PREDITOR}}**;
- grupos: **{{GRUPOS}}**;
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## Método: as retas são iguais?

Cada grupo ganha a sua reta, num modelo só, e duas perguntas são feitas em
ordem:

1. **As inclinações diferem?** O teste F compara o modelo com uma reta por
   grupo com o de retas paralelas. Se diferem, a relação muda de um grupo
   para outro, e a distância entre as retas depende do preditor.
2. **Se não diferem, as alturas diferem?** O teste F compara as retas
   paralelas com uma reta única. Se diferem, as retas são paralelas, uma
   acima da outra; se não, uma reta só descreve todos os grupos.

`resultado$conclusao` guarda a resposta, e `textos$proximo_passo` diz o que
fazer com ela. Um p alto não prova que as retas são iguais: o intervalo da
diferença entre as inclinações, em `resultado$pares`, mostra o quanto elas
ainda podem diferir.

**E a ANCOVA?** A análise de covariância faz outra pergunta: com o preditor
no mesmo valor, os grupos têm médias diferentes? Para isso, ela **supõe** que
as retas são paralelas. Esta análise testa a suposição e é, por isso, um bom
primeiro passo: com retas paralelas, siga para a ANCOVA
(`comparar_medias()` com `covariavel =`); com inclinações diferentes, a
ANCOVA não cabe.

Os resíduos são conferidos quanto à normalidade (Shapiro-Wilk), à variância
constante ao longo das retas (Breusch-Pagan) e igual entre os grupos
(Levene). A independência vem do delineamento; o teste de Durbin-Watson só
entra com `avaliar_autocorrelacao = TRUE`, quando a ordem das linhas é a da
coleta. Observações com resíduo extremo, alavancagem alta ou distância de
Cook alta aparecem em `resultado$influencia`: são sinais para conferir na
planilha, nunca ordens para apagar linhas. Qualquer troca vai no script e no
relatório.

## Como ler a figura principal

Os pontos são as observações, na cor do grupo; cada linha é a reta de um
grupo, desenhada só na faixa em que ele foi medido; a faixa sombreada é o
intervalo de confiança da reta. Retas que se afastam ou se cruzam sugerem
inclinações diferentes; retas lado a lado, só alturas diferentes. Onde os
grupos não têm valores do preditor em comum, compará-los é extrapolar.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela
das retas, a comparação entre elas e a figura principal. Os gráficos de
resíduos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
