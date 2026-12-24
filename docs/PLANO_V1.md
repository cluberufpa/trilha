# Plano da V1: Trilha e ClaRa

Aprovado pelo professor em 23/12/2026. É a fila de trabalho até a V1. Os planos anteriores (`PLANO_TRILHA_E_CLARA.md`,
`PLANO_PRIORIDADES_E_EXPANSOES.md`, `ROTEIRO_FOCUS_V1.md`) ficam como histórico
das decisões; a ordem do que fazer é a daqui.

## O que é a V1

A V1 está pronta quando estas cinco frases forem verdadeiras:

1. Toda análise do menu roda, dá o número certo e vai para o Projeto R.
2. Toda análise vai da tela ao Projeto R em ClaRa, com um só QMD, que gera o
   Word. Só séries temporais e mapas ficam de fora, por enquanto.
3. O menu só mostra o que funciona. Regressão múltipla, k-means e PERMANOVA, hoje
   só anunciados, entram funcionando.
4. A Trilha abre e responde pelo menos tão rápido quanto a versão atual.
5. O instalador dos alunos funciona num computador limpo.

## Onde estamos

| Situação | Análises |
|---|---|
| **Em ClaRa, da tela ao Word** | ANOVA de um fator, DBC, DQL, fatorial, fatorial em blocos, ANCOVA, teste t (três formas), Mann-Whitney, Kruskal-Wallis, Wilcoxon pareado, regressão linear simples, logística binária, qui-quadrado de independência |
| **Vai para o Projeto R pelo molde antigo** | Uma e duas proporções, aderência, McNemar, Friedman, medidas repetidas, ANOVA com subamostras, variâncias (qui-quadrado e F), Poisson, binomial negativa, PCA, agrupamentos, estatística descritiva, retas por grupo, potência e Von Bertalanffy (na tela da regressão) |
| **Não vai para o Projeto R** | Correlação, curvas do menu Regressão Não Linear, séries temporais, mapas |
| **Só anunciado no menu** | Linear múltipla, k-means, PERMANOVA, previsão, densidade, dependência espacial, ambiente nos pontos |

### O que falta levar para a ClaRa

Eram 21 itens em 23/12/2026; com o qui-quadrado pronto, são 20, e muitos se resolvem juntos:

- **Proporções (4):** uma proporção, aderência,
  duas proporções, McNemar.
- **Relação e curvas (8):** correlação, retas por grupo, potência, Von
  Bertalanffy, exponencial, polinomial, logarítmica, logística de crescimento.
- **Médias e postos (3):** Friedman, medidas repetidas, ANOVA com subamostras.
- **Descrição (1):** estatística descritiva, com a tabela de frequências.
- **Contagens (1):** Poisson e binomial negativa, na mesma tela.
- **Variâncias (1):** qui-quadrado para uma variância e F para duas.
- **Multivariada (2):** PCA e agrupamentos.

A esses 20 somam-se **3 análises a construir do zero** (cálculo, tela e Projeto R),
que o professor pôs na V1 em 24/12/2026: regressão linear múltipla, k-means e
PERMANOVA. São 23 ao todo.

## A fila

Uma linha é uma sessão, e cada sessão termina com algo que funciona.

### Etapa 1: levar tudo para a ClaRa e construir o que falta

| # | Sessão | Como entra na ClaRa |
|---|---|---|
| 1 | ~~Qui-quadrado de independência: tela e Projeto R~~ (feita) | `comparar_proporcoes()` |
| 2 | Uma proporção e aderência (razão sexual 1:1) | argumento novo em `comparar_proporcoes()` |
| 3 | Duas proporções e McNemar | a mesma `comparar_proporcoes()` |
| 4 | Correlação (Pearson e Spearman) | argumento novo em `relacionar_variaveis()` |
| 5 | Estatística descritiva e frequências | verbo novo, `descrever_variaveis()` |
| 6 | Curvas da pesca: potência e Von Bertalanffy | verbo novo, nome a decidir |
| 7 | As outras quatro curvas e a tela "Descobrindo o Modelo" | o mesmo verbo das curvas |
| 8 | Retas por grupo | argumento em `relacionar_variaveis()` |
| 9 | Friedman e medidas repetidas | argumento em `comparar_medianas()` e `comparar_medias()` |
| 10 | ANOVA com subamostras | argumento em `comparar_medias()` |
| 11 | Variâncias | a decidir na sessão |
| 12 | Poisson e binomial negativa | a decidir na sessão |
| 13 | PCA | a decidir na sessão |
| 14 | Agrupamentos | a decidir na sessão |
| 15 | k-means (análise nova) | junto com os agrupamentos, se couber |
| 16 | PERMANOVA (análise nova, pacote `vegan`) | a decidir na sessão |
| 17 | Regressão linear múltipla (análise nova) | argumento em `relacionar_variaveis()`, se couber |

### Etapa 2: revisão geral

| # | Sessão |
|---|---|
| 18 | Projeto R com várias análises juntas, e retirada dos moldes antigos |
| 19 | Importar, preparar e bases derivadas, com uma planilha suja |
| 20 | Planejamentos e Laboratório de Conceitos |
| 21 | Limpeza do menu, da ajuda e dos textos que ainda dizem CatalyseR |

### Etapa 3: entrega

| # | Sessão |
|---|---|
| 22 | Instalação num R limpo, medida de velocidade e correções finais |
| 23 | Marcar a V1 (Trilha 1.0.0 e a versão da ClaRa que ela exige) e congelar |

Depois da V1 vem o livro. Nenhum capítulo cita a Trilha ou a ClaRa hoje: 14 dos
16 ainda falam da CatalyseR. Com a V1 congelada, cada capítulo casa com uma análise
que já não muda de nome nem de tela.

### Fica para depois da V1

Parcelas subdivididas, doses por regressão, Dunnett, Scott-Knott, curvas
logísticas por grupo e o envio ao CRAN. Previsão, densidade, dependência espacial
e ambiente nos pontos esperam a decisão sobre séries temporais e mapas. Ideia nova
entra nesta lista, não na fila.

### Ideia guardada: compêndio de técnicas avançadas (24/12/2026)

O professor pensa em reunir à parte as técnicas que fogem da formação básica nos
cursos de ciências agrárias: séries temporais, mapas, delineamento de experimentos
avançado e outras. Nada decidido: por enquanto, séries temporais e mapas ficam no
menu como estão.

Se for adiante, as técnicas específicas podem até sair da Trilha. O critério seria
o que os alunos precisam fazer e o que os artigos recentes da área mais usam, a
levantar em muitas referências. A força da Trilha é fazer o caminho todo, e bem
feito.

## A rotina de uma sessão

1. **Abrir limpo.** `git status` nos dois repositórios; se sobrou algo, resolver
   antes de começar.
2. **Uma análise só:** ClaRa, tela, Projeto R e teste, nesta ordem.
3. **Conferir** os números contra o R comum e ver a tela e o Word com dados reais.
4. **Refatorar de leve,** só no que a sessão tocou: tirar repetição, apagar o
   molde que a análise deixou de usar. Nada de reescrever o que funciona.
5. **Velocidade.** Análise nova entra sob demanda, como as outras. Se a mudança
   tocar a abertura do app, medir antes e depois.
6. **Fechar limpo.** Testes passando, commit nos dois repositórios, uma linha
   nesta fila dizendo o que ficou pronto e qual é a próxima.

Se o tempo acabar no meio, faz-se o commit da parte que já passa nos testes, e a
fila diz onde continuar.

## Regras que seguram o tamanho

- **ClaRa com poucas funções.** São cinco verbos para médias, fatores, medianas,
  proporções e regressões, mais um para a logística. A V1 acrescenta
  dois: descrever e curvas. Variação da mesma pergunta vira argumento. As sessões
  11 a 16 fazem perguntas que nenhum verbo atual responde; o professor decide, ao
  chegar nelas, entre um verbo a mais e deixar a análise no molde antigo.
- **Pacotes:** só CRAN, mais `clara`, `trilha` e `EAPADados`.
- **Dois arquivos grandes,** `exportacao_comunicacao.R` (6.285 linhas) e
  `mod_planejamento_observacional.R` (7.554), só se dividem na revisão geral, um
  de cada vez, sem mudar o comportamento.

## Decisões do professor (23/12/2026)

1. Fila aprovada, com tudo indo da tela ao Projeto R em ClaRa.
2. k-means, PERMANOVA e regressão linear múltipla **entram** na V1, funcionando
   (sessões 15 a 17). Corrigido pelo professor em 24/12/2026; antes estava
   anotado, por engano, que sairiam do menu.
3. Toda análise do menu entra e gera relatório (24/12/2026). Ficam de fora, por
   enquanto, só séries temporais e mapas, com os itens anunciados dessas áreas.
4. A ClaRa ganha só dois verbos novos, se der.

## Andamento

- 23/12/2026: ClaRa 0.23.0 (qui-quadrado) em commit. Próxima: sessão 1, a tela e
  o Projeto R do qui-quadrado.
- 24/12/2026, **sessão 1 feita** (Trilha 0.3.27, ClaRa 0.23.1): o qui-quadrado
  roda a ClaRa na tela e no Projeto R, com três fontes (uma linha por
  observação, tabela contada, tabela digitada). **Próxima: sessão 2,** uma
  proporção e aderência.
- Testes: `Rscript inst/app/tests/run_tests.R` agora roda todos os `test_*.R` (112
  arquivos, em filas paralelas, uns 20 minutos; todos passam). No meio da sessão,
  `--so="clara|estados"` roda só os que interessam. Fica de fora o
  `test_relatorio_rds.R`, que pede a pasta de um projeto.
- Velocidade: `node tools/medir_velocidade.mjs <antes> <depois>`, com as duas
  cópias no mesmo disco. Medianas de 6 medidas, antes e depois da sessão 1:
  servidor no ar 14,4 e 14,9 s; página pronta 2,2 e 2,1 s; primeiro clique, até
  o app parar de calcular, 11,8 e 11,2 s. Os números são da pasta de
  desenvolvimento e servem para comparar versões, não como a espera do aluno.
