# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar uma ANOVA em
parcelas subdivididas, escrita em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português:
`comparar_fatores()`, com `parcela = `, faz o resumo, a ANOVA com dois erros, os
pressupostos e o Tukey (com o desdobramento, se houver interação);
`grafico_interacao()` desenha a figura principal; `escrever_resultados()` escreve
as frases do relatório. Por trás de cada função roda R comum, no estilo do
tidyverse. Para vê-lo, acrescente `mostrar_codigo = TRUE` a qualquer chamada:
a função imprime o código que vai rodar, com os nomes das suas colunas, e o
código mostrado é exatamente o que rodou. Para entender uma função, digite
`ajuda(comparar_fatores)` no console.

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
  Render não lê o script. Por isso, uma escolha mudada no script (um rótulo,
  a confiança, um detalhe da figura) precisa ser mudada também no relatório.

| No script e no relatório | O que guarda | Cópia salva pelo script |
|---|---|---|
| `resultado <- ... comparar_fatores(...)` | resumo, ANOVA, os dois erros, pressupostos e Tukey | `saida/tabelas/resumo_combinacoes.csv`, `anova.csv`, `erros.csv`, `caminhos.csv`, `tukey.csv` |
| `resultado \|> grafico_interacao(...)` | a figura principal | `saida/figuras/interacao.png` |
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
contagem e a média por nível do primeiro fator que a Trilha mostrou na
tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir a base fora do R, o
script grava uma cópia em `saida/tabelas/base.csv`, refeita a cada execução:
ela sempre bate com a receita.

A análise usa:

- resposta: **{{RESPOSTA}}**;
- fator da parcela: **{{FATOR}}**;
- fator da subparcela: **{{FATOR_B}}**;
- coluna da parcela: **{{PARCELA}}**;
- {{CONTROLE_README}};
- intervalo de confiança: **{{IC}}%**.

## Origem dos dados

Registre aqui a origem da planilha, a licença e o período de coleta. A
Trilha não conhece a proveniência dos seus dados e não a declara no lugar
do pesquisador. A planilha original fica em `dados/{{ARQUIVO_BRUTO}}` e
não é alterada.

## Método das parcelas subdivididas

Um fator foi aplicado à parcela inteira (a temperatura do tanque), e o outro, às
partes dela (a ração de cada gaiola do tanque). São dois tamanhos de unidade, e
cada um tem o seu erro. O fator da parcela se testa com o erro entre parcelas,
porque a réplica dele é a parcela; o da subparcela e a interação, com o erro
entre subparcelas. O fatorial comum usaria um erro só e contaria cada subparcela
como uma réplica do fator da parcela.

`resultado$caminhos` mostra as três contas lado a lado: a que dá a conclusão, o
modelo misto (`nlme::lme()`), que confere, e a do erro único, que é um engano. Se
as duas primeiras levarem a conclusões diferentes, o resultado está no limite:
relate as duas, sem escolher a de menor p.

A parcela que não tem todas as subparcelas sai inteira da ANOVA, e o modelo misto
a aproveita. A interação decide as comparações de Tukey: com ela, cada fator é
comparado dentro de cada nível do outro, e cada média leva duas letras; sem ela,
cada fator é comparado pela média sobre os níveis do outro. Cada comparação usa
o erro que lhe cabe. Os pressupostos são conferidos nos dois erros. A
esfericidade importa quando as subparcelas não foram sorteadas, como períodos,
profundidades e zonas do mesmo local: `resultado$esfericidade` traz o p corrigido.

## Como ler a figura principal

O primeiro fator fica no eixo x, e cada nível do segundo fator é uma linha.
Pontos mostram as observações e o losango marca a média de cada combinação;
as hastes mostram o IC da média no nível escolhido. Linhas paralelas indicam
que o efeito de um fator é o mesmo em todos os níveis do outro (sem
interação); linhas que se afastam ou se cruzam indicam interação. Com
interação significativa, cada média leva duas letras: a minúscula compara o
primeiro fator dentro de um nível do segundo; a maiúscula, o segundo dentro
de um nível do primeiro.

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Resultados,
Discussão e Conclusão, com os resultados esperados em um artigo: a tabela da
ANOVA, a tabela de médias e a figura principal. A exploração e os
diagnósticos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a
conclusão científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou. A ClaRa é um pacote instalado uma vez no
computador, como os do CRAN: todos os projetos usam a mesma versão, e uma
atualização vale para todos.
