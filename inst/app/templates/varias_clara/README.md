# {{TITULO}}

Este Projeto R foi gerado pela Trilha para estudar e comunicar as análises
abaixo, escritas em **ClaRa**, o R escrito com clareza. Abra
**{{PROJETO_RPROJ}}** no RStudio. O projeto funciona com a base local,
pacotes do CRAN e o pacote `clara` (a ClaRa, versão {{VERSAO_CLARA}} na
exportação); não precisa da Trilha instalada.

## As análises

| Análise | Tipo | Objetos no roteiro |
|---|---|---|
{{ANALISES}}

Os objetos de cada análise levam o nome dela no fim: `resultado_{{SUFIXO}}`,
`textos_{{SUFIXO}}`, `casas_{{SUFIXO}}`. Assim as análises convivem na mesma sessão do
R, e uma não apaga a outra.

## As bases

| Base | De onde vem | Linhas |
|---|---|---|
{{BASES}}

Cada base nasce uma vez, na seção 3 do roteiro, e cada análise usa a que foi
escolhida na Trilha.

## Um convite a aprender programação

Na ClaRa, cada função responde a uma pergunta da pesquisa, em português. Por
trás de cada uma roda R comum, no estilo do tidyverse. Para vê-lo, acrescente
`mostrar_codigo = TRUE` a qualquer chamada: a função imprime o código que vai
rodar, com os nomes das suas colunas, e o código mostrado é exatamente o que
rodou. Para entender uma função, digite `ajuda()` com o nome dela dentro, no
console, como em `ajuda(escrever_resultados)`.

## O que você encontra

```text
{{PROJETO_RPROJ}}
├── _quarto.yml
├── dados/
{{PLANILHAS}}
├── R/
{{ARQUIVOS_R}}
│   └── analise.R                  o roteiro das análises, em ClaRa
├── imagens/                       fotos e esquemas fornecidos pelo pesquisador
├── relatorios/
│   ├── relatorio.qmd              o relatório, que vira Word
│   ├── referencias.bib
│   ├── apa.csl
│   └── custom-reference.docx
└── saida/                         nasce quando o script roda
    ├── tabelas/                   as bases e uma pasta por análise
    ├── figuras/                   uma pasta por análise
    ├── relatorios/                o Word gerado no Render
    └── sessionInfo.txt
```

Cada arquivo tem um papel só:

- **`R/analise.R` é o caderno de estudo.** As seções 1 a 3 (ambiente, planilha
  e bases) valem para todas as análises. Depois delas, cada análise tem a sua
  seção e roda sem as outras: o resultado, as tabelas, os gráficos, os
  diagnósticos e os textos dinâmicos.
- **`relatorios/relatorio.qmd` é o relatório.** Nele você escreve o artigo ou
  a tese; o Render gera o Word com os resultados principais. Ele **repete as
  chamadas principais da ClaRa**, de forma mais enxuta, e roda sozinho: o
  Render não lê o script. Por isso, uma escolha mudada no script (um rótulo,
  a confiança, um detalhe da figura) precisa ser mudada também no relatório.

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

A pasta `dados/` guarda só o que entrou na Trilha, sem alteração. A receita de
preparo está na seção 3 do roteiro, com pipe e dplyr: a base compartilhada sai
da planilha, e cada base derivada sai da compartilhada, num salto. No lugar de
uma cópia de cada base, o roteiro traz um **carimbo**: o número de linhas e, em
cada análise, as contagens e as médias que a Trilha mostrou na tela. Confira a
tabela do R com o carimbo; se a receita mudar o número de linhas, o
`stopifnot()` para o script e o Render. Para abrir as bases fora do R, o script
grava uma cópia de cada uma em `saida/tabelas/`, refeita a cada execução.

## Origem dos dados

Registre aqui a origem dos dados, a licença e o período de coleta. A Trilha não
conhece a proveniência dos seus dados e não a declara no lugar do pesquisador.

## Como ler as figuras e os métodos

{{LEITURAS}}

## Como escrever e adaptar

O relatório traz sugestões em Introdução, Material e métodos, Discussão e
Conclusão, e os resultados de cada análise num subtítulo, na ordem da Trilha.
Um artigo costuma responder a uma pergunta só: se as análises servem a
perguntas diferentes, apague as que não couberem. A exploração e os
diagnósticos ficam no roteiro, onde se conferem. As frases de
`escrever_resultados()` mudam junto com os dados, mas a discussão e a conclusão
científica precisam ser revistas pelo pesquisador.

## Ambiente computacional

Ambiente registrado automaticamente na exportação:

{{AMBIENTE_COMPUTACIONAL}}

Ao executar, o script registra o ambiente efetivo em `saida/sessionInfo.txt`,
com a versão da ClaRa que rodou.
