# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar
uma superfície de resposta, em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`modelar_superficie()` ajusta o modelo, testa se a curva é necessária e procura o
ponto de máximo ou de mínimo; `grafico_contornos()` desenha a figura principal;
`escrever_resultados()` escreve as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(modelar_superficie)` no console.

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
  Render não lê o script. Por isso, uma escolha mudada no script (um preditor,
  um rótulo, a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... modelar_superficie(...)` | testes, ponto estacionário, coeficientes, caminhos e influência | `saida/tabelas/testes.csv` e outras |
| `resultado \|> grafico_contornos(...)` | a figura principal | `saida/figuras/superficie.png` |
| `resultado \|> grafico_superficie(...)`, só no script | a mesma superfície em 3D | `saida/figuras/superficie_3d.png` |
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

A superfície de resposta descreve a resposta com os dois preditores, os seus
quadrados e a interação. Os quadrados deixam a resposta subir e depois descer; a
interação deixa o efeito de um depender do valor do outro.

- **A curva é necessária?** Os dois quadrados e a interação são testados juntos,
  contra um plano. Sem evidência deles, um plano basta, e não se fala em ponto
  ótimo.
- **O ponto estacionário.** O cálculo sempre devolve um, até quando não há ótimo.
  Ele pode ser um máximo, um mínimo ou uma sela, que sobe numa direção e desce na
  outra. `resultado$conclusao` só diz `"maximo"` ou `"minimo"` quando há curva, o
  ponto cai onde há dados e a sua região de confiança também. Nos outros casos,
  `textos$ponto` explica por que ele não se relata.
- **Os coeficientes não se leem um a um.** O efeito de um preditor está em três
  termos. Leia os testes e a figura.
- **A escala.** O ajuste usa cada preditor de -1 (o menor valor medido) a 1 (o
  maior), o que deixa os coeficientes comparáveis. A tabela traz as duas escalas, e
  o ponto sai na unidade original.
- **A falta de ajuste** compara a superfície com as médias das combinações
  repetidas. Só vale se as repetições são unidades separadas: tanques, lotes,
  frascos. Medidas da mesma unidade variam pouco entre si, e o teste acusaria
  qualquer modelo.
- **Pressupostos.** Forma da superfície (Tukey), resíduos normais (Shapiro-Wilk) e
  de variância constante (Breusch-Pagan). `resultado$caminhos` refaz as respostas
  com o p robusto (HC3) e sem a linha de maior distância de Cook.

**Experimento ou campo?** Com os valores sorteados num experimento, a superfície
ajuda a escolher uma combinação, que ainda se confirma com um novo ensaio. Com
dados de campo, ela descreve onde a resposta foi maior ou menor, e não o que
aconteceria se alguém mudasse os preditores.

**Quando não é este o caso.** Com um preditor só, use a curva polinomial. Com mais
de dois, a regressão múltipla, sem curvas. O modelo não corrige a falta de
independência: peixes do mesmo tanque ou estações vizinhas dão um p pequeno demais.

## Como ler a figura principal

É a superfície vista de cima, como um mapa de relevo: cada eixo é um preditor, e a
cor diz a resposta estimada. Os pontos são as combinações medidas, maiores onde há
mais observações. A figura fica **em branco onde não há dados**: ali o modelo não
tem em que se apoiar. O losango, com a região de confiança tracejada, só aparece
quando há um máximo ou um mínimo a relatar.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela
dos testes, a dos coeficientes e a figura principal. Os outros caminhos e os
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
