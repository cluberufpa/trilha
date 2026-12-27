# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar
uma regressão linear múltipla, em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`modelar_resposta()` ajusta o modelo, testa cada preditor com os outros e
confere os pressupostos; `grafico_dispersao()` desenha a figura principal;
`escrever_resultados()` escreve as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(modelar_resposta)` no console.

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
| `resultado <- ... modelar_resposta(...)` | coeficientes, teste de cada preditor, colinearidade, caminhos e influência | `saida/tabelas/coeficientes.csv` e outras |
| `resultado \|> grafico_dispersao(...)` | a figura principal | `saida/figuras/regressao_multipla.png` |
| `textos <- resultado \|> escrever_resultados()` | as frases do relatório | no texto: `` `r textos$coeficientes` `` |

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
médias e contagens que a Trilha mostrou na tela. Confira a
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

A regressão linear múltipla considera todos os preditores ao mesmo tempo. Cada
**coeficiente (B)** é a mudança média da resposta a cada unidade daquele
preditor, entre observações com os mesmos valores dos outros. Uma categoria é
comparada com a de referência, também com os outros no mesmo valor.

- **O coeficiente depende de quem mais está no modelo.** `resultado$caminhos`
  mostra o de cada preditor sozinho e com os outros: ele pode até trocar de
  sinal, quando o preditor sozinho levava a culpa ou o crédito de outro.
- **Qual pesa mais?** Compare o R² parcial, e não o tamanho de B, que depende da
  unidade. O β, em desvios padrão, também compara, só entre os numéricos.
- **Colinearidade.** Preditores que repetem a mesma informação têm coeficientes
  incertos. O VIF abaixo de 5 não preocupa; de 5 a 10, os intervalos já saem
  mais largos; a partir de 10, não leia os coeficientes um a um. Mantenha só o
  preditor que a pergunta pede, ou junte-os numa medida (um índice, uma PCA).
- **Nenhum preditor é retirado pelo p.** Escolher e testar nos mesmos dados deixa
  os p e os intervalos otimistas. `resultado$comparacao` mostra o que o modelo
  perderia sem cada um; a escolha é sua, pela pergunta.
- **Pressupostos.** Relação em linha reta (Tukey), resíduos normais
  (Shapiro-Wilk) e de variância constante (Breusch-Pagan). Uma curva pede o
  logaritmo ou outro modelo; um leque nos resíduos pede o p robusto (HC3).
- **Uma linha que pesa.** Com distância de Cook acima de 1, o texto diz o que
  muda sem ela. Confira-a na planilha; se estiver certa, relate os dois
  resultados.

**Associação ou causa?** Sem sorteio num experimento, o modelo descreve o que
anda junto. Uma variável que não foi medida pode explicar parte da relação.

**Quando não é este o caso.** Para comparar tratamentos descontando uma medida
inicial, use a ANCOVA; para saber se a inclinação muda entre os grupos, uma reta
por grupo. O modelo não corrige a falta de independência: vários peixes do mesmo
tanque, estações vizinhas ou visitas repetidas dão um p pequeno demais.

## Como ler a figura principal

Há um painel por preditor numérico. Cada ponto é a observação sem o efeito dos
outros preditores, por isso não é o valor bruto da planilha; a linha é o efeito
daquele preditor, com os outros na média; a faixa, o intervalo de confiança. No
alto vão o coeficiente e o p. As categorias estão na tabela dos coeficientes. O
modelo vale só dentro da faixa medida: prolongar a linha é extrapolar.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela
dos coeficientes, a do que cada preditor acrescenta e a figura principal. A
comparação dos modelos e os gráficos dos resíduos ficam no roteiro, onde se
conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
