# Plano da V1: Trilha e ClaRa

Aprovado pelo professor em 23/12/2026. É a fila de trabalho até a V1. Os planos anteriores (`PLANO_TRILHA_E_CLARA.md`,
`PLANO_PRIORIDADES_E_EXPANSOES.md`, `ROTEIRO_FOCUS_V1.md`) ficam como histórico
das decisões; a ordem do que fazer é a daqui.

## O que é a Trilha

O caminho inteiro da pesquisa, bem feito: planejar, importar, preparar, explorar,
analisar e comunicar, até o código em R e o Word. Serve à formação básica em
engenharia de pesca, aquícola, agronômica, agrícola e de alimentos, e às
disciplinas de metodologia e redação científica. Técnica específica ganha projeto
próprio, na mesma filosofia (ver "Depois da V1").

## O que é a V1

A V1 está pronta quando estas cinco frases forem verdadeiras:

1. Toda análise do menu roda, dá o número certo e vai para o Projeto R.
2. Toda análise vai da tela ao Projeto R em ClaRa, com um só QMD, que gera o
   Word. Só os mapas ficam de fora, por enquanto; eles continuam no menu, pelo
   apoio à amostragem.
3. O menu só mostra o que funciona. A regressão múltipla, a PERMANOVA, o NMDS e as parcelas subdivididas já entraram.
4. A Trilha abre e responde pelo menos tão rápido quanto a versão atual.
5. O instalador dos alunos funciona num computador limpo.

## Onde estamos

| Situação | Análises |
|---|---|
| **Em ClaRa, da tela ao Word** | ANOVA de um fator, DBC, DQL, fatorial, fatorial em blocos, ANCOVA, teste t (três formas), Mann-Whitney, Kruskal-Wallis, Wilcoxon pareado, Friedman, medidas repetidas, ANOVA com subamostras, parcelas subdivididas, qui-quadrado para uma variância e F para duas, regressão linear simples, retas por grupo e regressão linear múltipla, logística binária, Poisson e binomial negativa, PCA, agrupamento hierárquico, k-means, PCoA, NMDS, PERMANOVA, qui-quadrado de independência, uma proporção, aderência, duas proporções, McNemar, correlação (Pearson e Spearman), estatística descritiva e frequências, as seis curvas (potência, Von Bertalanffy, logística, exponencial, logarítmica e polinomial) |
| **Vai para o Projeto R pelo molde antigo** | Nenhuma, desde a sessão 15 |
| **Não vai para o Projeto R** | "Descobrindo o Modelo", que é exploração: vai a curva escolhida; mapas |
| **Só anunciado no menu** | Densidade, dependência espacial, ambiente nos pontos |

### O que falta levar para a ClaRa

Eram 21 itens em 23/12/2026; com as sessões 1 a 18 prontas, não resta
nenhum.

Das análises construídas do zero, que o professor pôs na V1 em 24 e 26/12/2026, já estão
prontas as parcelas subdivididas, o k-means, a PCoA, o NMDS, a PERMANOVA e a
regressão linear múltipla. **Faltam duas:** o modelo de superfície de resposta e os polinômios ortogonais.

## A fila

Uma linha é uma sessão, e cada sessão termina com algo que funciona.

### Etapa 1: levar tudo para a ClaRa e construir o que falta

| # | Sessão | Como entra na ClaRa |
|---|---|---|
| 1 | ~~Qui-quadrado de independência: tela e Projeto R~~ (feita) | `comparar_proporcoes()` |
| 2 | ~~Uma proporção e aderência (razão sexual 1:1)~~ (feita) | `comparar_proporcoes(referencia = )` |
| 3 | ~~Duas proporções e McNemar~~ (feita) | a mesma `comparar_proporcoes()`, com o evento ou com `antes` e `depois` |
| 4 | ~~Correlação (Pearson e Spearman)~~ (feita) | `correlacionar()`, com a figura nova `grafico_dispersao()` |
| 5 | ~~Estatística descritiva e frequências~~ (feita) | verbo novo, `descrever_variaveis()` |
| 6 | ~~Curvas da pesca: potência e Von Bertalanffy~~ (feita) | verbo novo, `modelar_curva(curva = )` |
| 7 | ~~As outras quatro curvas e a tela "Descobrindo o Modelo"~~ (feita) | `modelar_curva()`, uma entrada por curva |
| 8 | ~~Retas por grupo~~ (feita) | `relacionar_variaveis(grupos = )` |
| 9 | ~~Friedman e medidas repetidas~~ (feita) | `comparar_medianas(individuo = )` e `comparar_medias(individuo = )` |
| 10 | ~~ANOVA com subamostras~~ (feita) | `comparar_medias(unidade = )` |
| 11 | ~~Parcelas subdivididas~~ (feita) | `comparar_fatores(parcela = )` |
| 12 | ~~Variâncias, uma e duas~~ (feita) | verbo novo, `comparar_variancias()` |
| 13 | ~~Poisson e binomial negativa~~ (feita) | `relacionar_variaveis(familia = )` |
| 14 | ~~PCA~~ (feita) | verbo novo, `explorar_semelhancas(metodo = )` |
| 15 | ~~Agrupamentos~~ (feita) | `formar_grupos(metodo = "hierarquico")`, com a figura nova `grafico_dendrograma()` |
| 16 | ~~k-means (análise nova)~~ (feita) | `formar_grupos(metodo = "kmeans")` |
| 17 | ~~PERMANOVA, PCoA (métrico) e NMDS (não métrico) (análises novas)~~ (feita) | `comparar_perfis()` e `explorar_semelhancas(metodo = "pcoa"` ou `"nmds")` |
| 18 | ~~Regressão linear múltipla (análise nova)~~ (feita) | verbo novo, `modelar_resposta()` |
| 19 | Superfície de resposta, só o modelo (termos quadráticos e interação) | dentro de `modelar_resposta()`, ou função própria se a chamada ficar mais clara |
| 20 | Fator com níveis numéricos (doses, densidades, temperaturas): polinômios ortogonais, com o efeito dividido em linear, quadrático e cúbico e o teste da falta de ajuste (análise nova). Junto, se couber, o F do desdobramento no fatorial | argumento em `comparar_medias()`, se couber |

### Etapa 2: revisão geral

| # | Sessão |
|---|---|
| 21 | Projeto R com várias análises juntas, e retirada dos moldes antigos e do `EAPADados`. Fecha com o teste do professor: um projeto com duas ou mais análises e duas ou mais bases, antes de começar a 22 |
| 22 | Importar, preparar e bases derivadas, com uma planilha suja |
| 23 | Planejamentos e Laboratório de Conceitos |
| 24 | Limpeza do menu, da ajuda e dos textos que ainda dizem CatalyseR |
| 25 | Balanço geral: rever as funções da ClaRa e a integração com a Trilha, com o que se aprendeu em todas as sessões, e decidir com o professor como continuar (ver "O balanço geral") |

### Etapa 3: entrega

| # | Sessão |
|---|---|
| 26 | Instalação num R limpo, medida de velocidade e correções finais |
| 27 | Marcar a V1 (Trilha 1.0.0 e a versão da ClaRa que ela exige) e congelar |

Depois da V1 vem o livro. Nenhum capítulo cita a Trilha ou a ClaRa hoje: 14 dos
16 ainda falam da CatalyseR. Com a V1 congelada, cada capítulo casa com uma análise
que já não muda de nome nem de tela.

### Depois da V1

**Na Trilha 1.1:** PERMANOVA com dois fatores, blocos ou medidas repetidas, diversidade e análise de redundância, que o pessoal de Bragança
usa muito. Também esperam: Dunnett, Scott-Knott, curvas
logísticas por grupo, os mapas só anunciados (densidade, dependência espacial,
ambiente nos pontos) e o envio ao CRAN. Ideia nova entra aqui, não na fila.

**Projetos próprios, um de cada vez,** cada um menor que a Trilha e na mesma
filosofia. Nenhum começa antes de a V1 estar consolidada e avaliada pelos usuários
do Clube do Código:

1. **Trilha e ClaRa, com o livro.** É o primeiro, e é a V1.
2. **Quimiometria e planejamento de experimentos:** pré-tratamento de espectros,
   PLS, calibração e validação, planejamento completo de superfície de resposta e
   fatoriais fracionados.
3. **Avaliação de estoques, com séries temporais e modelos da pesca,** em
   colaboração com professores dessa área.

Cada um começa pelo planejamento que as suas análises pedem, como a Trilha. As
ideias e as telas que saíram daqui estão na pasta `PROJETOS_FUTUROS/` do
ecossistema.

Sem projeto definido: medidas repetidas complexas, modelos aditivos (GAM) e
sobrevivência.

## A rotina de uma sessão

**O nome da sessão começa pelo número da fila** (pedido do professor, 24/12/2026):
"Sessão 2: proporção e aderência", "Sessão 3: duas proporções e McNemar". Vale para
todas, sem exceção; assim a lista de sessões do Claude mostra em que ponto do
plano estamos. Se a fila mudar de ordem, vale o número novo.

Quem põe o nome é a própria sessão, antes de qualquer outra coisa, com a ferramenta
de renomear (`set_session_title`, com `session_id` `"self"`). Por isso, todo prompt de
sessão começa com estas duas linhas (pedido do professor, 26/12/2026):

```text
Sessão N: Título
Antes de tudo, renomeie esta sessão para exatamente "Sessão N: Título".
```

1. **Abrir limpo.** `git status` nos dois repositórios; se sobrou algo, resolver
   antes de começar.
2. **Uma análise só:** ClaRa, tela, Projeto R e teste, nesta ordem.
3. **Conferir** os números contra o R comum e ver a tela e o Word com os conjuntos
   da ClaRa, que a Trilha já carrega em "Conjuntos de exemplo" (candidatos por
   análise em `MATRIZ_TELAS_DADOS.md`). Pelo menos um caso do teste do Word usa um
   deles; dado inventado, só para o que nenhum conjunto cobre.
4. **Refatorar de leve,** só no que a sessão tocou: tirar repetição, apagar o
   molde que a análise deixou de usar. Nada de reescrever o que funciona.
5. **Velocidade.** Análise nova entra sob demanda, como as outras. Se a mudança
   tocar a abertura do app, medir antes e depois.
6. **Anotar para o balanço.** O que a sessão viu e pode melhorar em outra parte vai para
   "O balanço geral", em uma linha. Não se conserta na hora, a não ser que seja erro.
7. **Fechar limpo.** Testes passando, commit nos dois repositórios, uma linha
   nesta fila dizendo o que ficou pronto e qual é a próxima, e o prompt da próxima
   sessão, que começa com o nome dela.

**Quem confere o quê** (pedido do professor, 24/12/2026): a sessão vai até onde
puder sozinha e revisa o próprio trabalho antes de fechar. **Desde 26/12/2026,** o
professor não confere mais a cada duas sessões: as sessões seguem até o fim da fila, e
ele revisa todas as análises depois. Nessa hora, a sessão também diz se falta alguma
análise.

Se o tempo acabar no meio, faz-se o commit da parte que já passa nos testes, e a
fila diz onde continuar.

## Regras que seguram o tamanho

- **Funções fáceis de entender, sem um número fixo** (decisão do professor, 27/12/2026; antes
  havia um teto). O que manda é a chamada ser clara: poucos parâmetros, todos com sentido para
  aquela análise, e a mesma estrutura das outras.
  - *Vira função nova* a técnica com pergunta e parâmetros próprios, como a PERMANOVA.
  - *Continua argumento* a variação da mesma pergunta, quando as duas funções sairiam quase iguais
    (Welch, blocos, bilateral ou unilateral).
  - *Sinal de alerta:* argumentos que só valem para uma das análises da função.
  - Sem exagero: função muito parecida com outra não entra, e o nome segue a gramática da ClaRa.
  - *Referência de tamanho:* umas 50 funções ao fim, com folga para distribuir bem as análises. É
    uma referência, e não uma meta.
  Saldo em 27/12/2026: 39 funções exportadas (14 de análise, 13 gráficos e 12 de apoio).
  O que deve ser rearrumado se anota em "O balanço geral" e se decide na sessão 25. No fim do
  projeto, o professor revisa todas, uma por uma.
- **O papel da ClaRa.** Ela guarda as funções que apoiam a Trilha e o livro, e
  também os conjuntos de dados em que essas funções se aplicam.
- **Pacotes:** só CRAN, mais `clara`, `trilha` e, até a sessão 21, `EAPADados`.
- **Dois arquivos grandes,** `exportacao_comunicacao.R` (10.439 linhas em 27/12/2026) e
  `mod_planejamento_observacional.R` (7.554), só se dividem na revisão geral, um
  de cada vez, sem mudar o comportamento.

## Decisões do professor (23/12/2026)

1. Fila aprovada, com tudo indo da tela ao Projeto R em ClaRa.
2. k-means, PERMANOVA e regressão linear múltipla **entram** na V1, funcionando
   (sessões 16 a 18). Corrigido pelo professor em 24/12/2026; antes estava
   anotado, por engano, que sairiam do menu.
3. Toda análise do menu entra e gera relatório. Só os mapas ficam fora dessa
   exigência, por enquanto (24/12/2026).
4. A ClaRa pode ganhar até cinco funções novas até a V1, quando for preciso e a
   função não for complexa (24/12/2026; antes, a decisão era de só dois verbos).
5. Séries temporais saem da Trilha, inteiras: o menu de análise e o planejamento
   Monitoramento (24/12/2026, Trilha 0.3.28).
6. Parcelas subdivididas, NMDS e o modelo de superfície de resposta entram na V1;
   diversidade e redundância, na 1.1 (24/12/2026).
7. O `EAPADados` sai das dependências da Trilha na sessão 21 (24/12/2026). Antes
   disso, as curvas (sessões 6 e 7) e as retas por grupo (sessão 8) deixaram de
   usar as funções dele. Na sessão 21 saem o que restar nos moldes antigos e no projeto
   com várias análises, os dados dele nos testes, a linha do `DESCRIPTION` e o
   passo do instalador. O repositório continua no ar, porque o livro e projetos já
   exportados o usam.
8. Os polinômios ortogonais entram na V1, em sessão própria depois da 19
   (26/12/2026). É a aula 17 da bioestatística: com níveis numéricos, a pergunta é a
   forma da resposta, e não quais médias diferem, e o Tukey não a responde. Antes estavam
   na 1.1, como "doses por regressão". Começar por um fator, em DIC e DBC; o
   fatorial com doses se decide na sessão. Entrega a ANOVA com o efeito dividido, a falta
   de ajuste, a curva com as médias e a dose de máxima resposta, só quando ela cai na
   faixa testada. O exemplo da aula (conversão alimentar em 98 dias) parece ser de
   medidas repetidas: conferir, e usar como principal um com doses sorteadas. A revisão
   geral passou a começar na sessão 21, e a V1 fecha na 27 (era 26, antes do balanço).
9. O escalonamento multidimensional entra na V1 nos dois tipos, na sessão 17
   (26/12/2026): o métrico (PCoA), que procura manter as distâncias, e o não métrico
   (NMDS), que mantém só a ordem delas. O pesquisador escolhe o tipo e a distância, e os
   dois vão escritos na chamada. A PERMANOVA usa a mesma distância.

10. Depois de todas as análises e da revisão, uma sessão de balanço (a 25) revê as funções da
    ClaRa e a integração com a Trilha (27/12/2026). É uma revisão leve, e não uma reconstrução.
    Até lá, termina-se a fila.

## O balanço geral

Pedido do professor em 27/12/2026: terminar todas as sessões e só então olhar o conjunto, com o
aprendizado de todas elas. Fica antes da V1 porque trocar o nome de uma função ou de um
argumento depois dela quebraria os projetos que os alunos já exportaram.

**Perguntas do balanço:**

1. Há funções demais ou de menos? Alguma se divide, se junta ou muda de nome?
2. As chamadas seguem a mesma ordem e usam os mesmos nomes para a mesma coisa?
3. Todas as telas se comportam igual: base, Executar, abas, Adicionar ao Projeto R?
4. O que se repete entre telas, exportador e moldes e pode ficar num lugar só?
5. Falta alguma análise que o curso usa?
6. O que entra antes da V1, o que vai para a 1.1 e o que se deixa como está?

**Como fazer:** a sessão traz uma lista curta, com o ganho, o risco e o tamanho de cada mudança; o
professor escolhe; só entra o que for pequeno e passar em todos os testes. Os números das análises
não podem mudar.

**O que já está anotado** (cada sessão acrescenta o seu):

- `comparar_medias()` tem 23 argumentos e atende a sete situações: um fator, DBC, DQL, ANCOVA, teste t
  (duas amostras, uma amostra e pareado), medidas repetidas e subamostras. Ver o que ficaria mais
  claro em função própria. É a primeira candidata.
- `comparar_proporcoes()` tem 17 argumentos e `relacionar_variaveis()`, 15: ver se as contagens e o
  McNemar pedem função própria, como a correlação e a PERMANOVA já ganharam.
- `grafico_dispersao()` e `grafico_medias()` têm 18 argumentos cada: ver quais só valem para uma análise.
- A ClaRa recusa grupos com hífen no nome, e um conjunto de exemplo tem sítios assim (OP-CR).
- A prévia da importação mostrou um alerta de coluna ausente numa troca de conjunto.
- `exportacao_comunicacao.R` passou de 10 mil linhas: dividir por família de análise, sem mudar o
  comportamento.
- Faltam os exercícios de revisão do professor das sessões 11 em diante.

## Andamento

- 23/12/2026: ClaRa 0.23.0 (qui-quadrado) em commit. Próxima: sessão 1, a tela e
  o Projeto R do qui-quadrado.
- 24/12/2026, **sessão 1 feita** (Trilha 0.3.27, ClaRa 0.23.1): o qui-quadrado
  roda a ClaRa na tela e no Projeto R, com três fontes (uma linha por
  observação, tabela contada, tabela digitada). **Próxima: sessão 2,** uma
  proporção e aderência.
- 24/12/2026, **novo recorte** (Trilha 0.3.28): saíram as séries temporais e o
  planejamento Monitoramento. A próxima continua sendo a sessão 2.
- 24/12/2026, **sessão 2 feita** (Trilha 0.3.29, ClaRa 0.24.0): uma proporção
  (binomial exato) e aderência (qui-quadrado, exato ou Monte Carlo) rodam a
  ClaRa na tela e no Projeto R, com as mesmas três fontes de dados. **Próxima:
  sessão 3,** duas proporções e McNemar.
- 24/12/2026, **sessão 3 feita** (Trilha 0.3.30, ClaRa 0.25.0): duas proporções
  (qui-quadrado ou exato de Fisher, diferença com IC de Newcombe) e McNemar
  (qui-quadrado ou exato, diferença com IC de Bonett-Price) rodam a ClaRa na tela
  e no Projeto R, com as três fontes de dados. O McNemar agora sai sem a correção
  de continuidade, que a tela antiga usava. **Próxima: sessão 4,** correlação.
- 24/12/2026, **sessão 4 feita** (Trilha 0.3.31, ClaRa 0.26.0): a correlação de
  Pearson e a de Spearman rodam a ClaRa na tela e, pela primeira vez, vão para o
  Projeto R. O pesquisador escolhe o método, e a tela mostra o r e o ρ lado a
  lado. O Kendall, que a tela antiga oferecia, saiu. A tela da logística passou a
  limpar o rótulo do evento quando se troca a categoria. **Próxima: sessão 5,**
  estatística descritiva e frequências.
- 24/12/2026, **sessão 5 feita** (Trilha 0.3.32, ClaRa 0.27.0): tela nova,
  "Descritiva e frequências", no menu Explorar e Visualizar, com média, mediana ou
  frequências, uma ou mais variáveis e até dois grupos, da tela ao Projeto R. As
  figuras são as que a ClaRa já tinha. "Conhecer as Variáveis" continua como está.
  De passagem, as tabelas de todas as análises deixaram de escrever 1,457 no lugar
  de 1457. O `mod_description.R`, fora do menu, ficou para a limpeza da sessão 24.
  **Próxima: sessão 6,** potência e Von Bertalanffy. Conjuntos conferidos:
  `cangulo_crescimento` (b = 2,86) e `ruffe_biometria` (736 peixes, b = 2,92) na
  potência; `haemulon_crescimento` (Linf = 313 mm, k = 0,49) e `snapper_hg`
  (Linf = 61,7 cm, k = 0,087) no Von Bertalanffy.
- 24/12/2026, **sessão 6 feita** (Trilha 0.3.34, ClaRa 0.28.0): `modelar_curva()`,
  com a potência e o Von Bertalanffy, da tela ao Projeto R. As duas curvas ficam
  só no menu Regressão Não Linear, cada uma na sua tela, e saíram da regressão
  linear. A potência se ajusta pela reta dos logaritmos, a prática da área: o peso
  varia mais nos peixes grandes. O Von Bertalanffy usa `nls()`, com o ponto de
  partida achado sozinho; quando não se ajusta, a tela diz o que falta nos dados.
- 24/12/2026, **revisão geral depois da sessão 6:** cinco projetos com uma análise
  só (correlação, descritiva, frequências, Von Bertalanffy e potência com base
  derivada) foram montados pela tela, rodados em sessão limpa e lidos no Word.
  Corrigidos: asteriscos na nota da tabela da potência; a legenda, que podia ficar
  numa página e a tabela na outra (em todas as análises); a origem da planilha, que
  nos conjuntos de exemplo saía com o arquivo errado; e o EAPADados no README.
  **Fica para depois:** o projeto com várias análises e várias bases não foi
  testado. Esse teste, com duas ou mais análises e duas ou mais bases, fecha a
  sessão 21 e é do professor, antes de começar a 22.
- 25/12/2026, **sessão 7 feita** (Trilha 0.3.35, ClaRa 0.29.0): exponencial,
  logarítmica, polinomial (grau 2 ou 3, escrito na chamada) e logística em
  `modelar_curva()`, da tela ao Projeto R, sem função nova na ClaRa. As telas
  antigas (`mod_nonlinear.R`) saíram, e as curvas não usam mais o EAPADados.
  Decisões da sessão:
  - a exponencial se ajusta pela reta do logaritmo da resposta, como a potência;
  - a polinomial testa se o termo de maior grau melhora a curva; no grau 2, o ponto
    de máximo ou de mínimo só vai ao texto quando o seu intervalo cabe na faixa
    medida;
  - "Descobrindo o Modelo" ordena a reta e as curvas pelo AICc, com o das curvas em
    logaritmo levado à unidade da resposta (soma de 2 × Σ ln y). O R² e o erro típico
    também estão nessa unidade. Quando a curva que passa mais perto dos pontos é
    outra, a tela diz por quê. Ela tem o seletor de base, e não vai para o Projeto R.
- 25/12/2026, teste do professor na sessão 6 (Trilha 0.3.36): seis dos sete testes
  passaram. Quando a análise não sai, o motivo agora fica no quadro central, e não
  só na notificação do canto; vale para todas as telas com Executar análise. Os
  campos da potência dizem que ela serve a outras medidas, além de peso e
  comprimento.
- 25/12/2026, **sessão 8 feita** (Trilha 0.3.37, ClaRa 0.30.0): retas por grupo com
  `relacionar_variaveis(grupos = )`, da tela ao Projeto R, sem função nova na ClaRa.
  O molde antigo `regressao_linear` saiu, menos o roteiro usado no projeto com várias
  análises (sessão 21) e os arquivos de apoio que outros moldes copiam. Decisões:
  - duas perguntas, nesta ordem: as inclinações diferem (teste F da interação)? Se
    não, as alturas diferem (retas paralelas contra uma reta só)? A resposta fica em
    `resultado$conclusao`: `"inclinacoes_diferentes"`, `"paralelas"` ou `"uma_reta"`;
  - as inclinações se comparam duas a duas por Tukey, com letras;
  - a tela diz o próximo passo: com retas paralelas, a ANCOVA compara os grupos com X
    no mesmo valor; com inclinações diferentes, a ANCOVA não cabe; quando uma reta
    basta, fica a regressão simples. Um p alto não prova que as inclinações são iguais;
  - o grupo com a caixa desmarcada só colore os pontos, como antes.
  De passagem: grupos com nome de número (5, 10, 20) saíam em ordem alfabética no
  projeto, em todas as análises com grupos; agora seguem a ordem da tela.
- 26/12/2026, **sessão 9 feita** (Trilha 0.3.38, ClaRa 0.31.0): Friedman em
  `comparar_medianas(individuo = )` e medidas repetidas em
  `comparar_medias(individuo = , esfericidade = )`, da tela ao Projeto R, sem função
  nova na ClaRa. As duas telas são uma só, `modules/mod_repetidas.R`; o
  `mod_friedman.R` saiu, e o `mod_parametricos_complementares.R` ficou só com as
  variâncias (sessão 12). Decisões:
  - quem não tem todas as medidas sai inteiro, contado e com o nome no texto e na
    tela, porque a comparação é dele com ele mesmo. O modelo misto, que aproveitaria
    as medidas que sobram, fica fora da V1;
  - no Friedman, os pares se comparam pelos postos médios do próprio teste (Dunn para
    medidas repetidas, com Holm, Bonferroni ou Benjamini-Hochberg), e não por
    Wilcoxon par a par, que refaz os postos e pode contradizer o teste global. A letra
    vai no posto médio, porque as medianas podem empatar. O efeito é o W de Kendall;
  - nas medidas repetidas, `esfericidade = FALSE` corrige os graus de liberdade por
    Greenhouse-Geisser, e `TRUE` não corrige. A ClaRa não escolhe: na tela, o
    automático segue o teste de Mauchly, como o Levene na ANOVA, e a escolha vai
    escrita no projeto (`esfericidade_usada`);
  - os pares das medidas repetidas são testes t pareados com Bonferroni, no p e no
    intervalo: cada par usa as suas diferenças e não depende da esfericidade, de que o
    Tukey dependeria. O efeito é o η² parcial e o generalizado;
  - a diferença para o DBC: a conta do F é a mesma. No DBC, o bloco reúne parcelas
    diferentes, e um sorteio diz qual recebe cada tratamento; aqui, as medidas são do
    mesmo indivíduo, e por isso entram a esfericidade e a ordem das medidas.
  De passagem: `trilha_friedman()` e `trilha_anova_medidas_repetidas()`, do projeto
  com várias análises, agora usam a ClaRa e dão os números da tela.
- 26/12/2026, **sessão 10 feita** (Trilha 0.3.39, ClaRa 0.32.0): ANOVA com subamostras em
  `comparar_medias(unidade = )`, da tela ao Projeto R, sem função nova na ClaRa. As
  decisões e a conferência estão em `ANOVA_MISTA_SUBAMOSTRAS.md`. Em resumo:
  - a conclusão vem da ANOVA das médias por unidade, e o modelo misto confere. Se os dois
    levarem a conclusões opostas, relatam-se os dois, sem escolher o de menor p;
  - os pares são de Tukey sobre as médias por unidade; o efeito é o η² e o ω² dessas
    médias, com a correlação intraclasse ao lado;
  - a conta que trata cada subamostra como réplica aparece na tela (aba "Quem é a
    réplica?") e no roteiro, marcada como erro, e não vai para o Word;
  - variância entre unidades estimada em zero não torna as subamostras independentes.
  De passagem: `trilha_anova_mista()`, do projeto com várias análises, agora usa a ClaRa.
- 26/12/2026, **sessão 11 feita** (Trilha 0.3.40, ClaRa 0.33.0): parcelas subdivididas em
  `comparar_fatores(parcela = )`, da tela ao Projeto R, sem função nova na ClaRa. As
  decisões e a conferência estão em `PARCELAS_SUBDIVIDIDAS.md`. Em resumo:
  - a conclusão vem do `aov()` com `Error()`, e o modelo misto confere;
  - a parcela sem alguma subparcela sai inteira e é nomeada; o misto a aproveita;
  - Tukey com o erro de cada comparação; A dentro de B usa os dois, com Satterthwaite;
  - o fatorial de erro único aparece na tela e no roteiro, marcado como erro;
  - tela própria, `modules/mod_parcelas.R`.
  Falta um conjunto real com subparcelas sorteadas e blocos; os testes usam simulados.
- 26/12/2026, **sessão 12 feita** (Trilha 0.3.41, ClaRa 0.34.0): qui-quadrado para uma variância
  e F para duas em `comparar_variancias()`, da tela ao Projeto R. É a quarta das cinco funções
  novas: nenhum verbo perguntava pela variação. As decisões e a conferência estão em
  `VARIANCIAS.md`. Em resumo:
  - a referência é um desvio padrão, na unidade da medida;
  - `normalidade = TRUE` conclui pelo F ou pelo qui-quadrado; `FALSE`, pelo Levene e pelo método
    de Bonett. Os dois caminhos aparecem sempre, e na tela o automático segue o Shapiro-Wilk;
  - com médias muito diferentes, o texto compara os CV; o efeito é a razão dos DP;
  - quem quer comparar médias é avisado de que não começa por aqui.
  Tela nova, `modules/mod_variancias.R`; o `mod_parametricos_complementares.R` saiu. De passagem:
  `trilha_variancia_uma()` e `trilha_variancias_duas()` agora usam a ClaRa.
- 26/12/2026, **exercícios para a revisão do professor:** prontos os das sessões 8, 9 e 10
  (`caranguejos_biometria`, `esgana_gata_ruido`, `enobieta_baci` antes do impacto); faltam os
  das sessões 11 em diante. Para a revisão geral: a ClaRa recusa grupos com hífen no nome, e
  `recifes_ostras_heatmap`, um conjunto de exemplo, tem sítios assim (OP-CR); e a prévia da
  importação mostrou um alerta de coluna ausente numa troca de conjunto.
- 26/12/2026, **sessão 13 feita** (Trilha 0.3.42, ClaRa 0.35.0): Poisson e binomial negativa em
  `relacionar_variaveis(familia = )`, da tela ao Projeto R, sem função nova na ClaRa. As decisões
  e a conferência estão em `CONTAGENS.md`. Em resumo:
  - a família vai escrita; na tela, o automático segue o teste da razão de verossimilhança entre
    as duas, e o mesmo teste do efeito aparece sempre nas duas famílias;
  - o esforço entra com o valor medido (`esforco = `), e o texto fala em taxas por hora;
  - um preditor, de categorias ou numérico, e no máximo uma variável para descontar;
  - o efeito é a razão de taxas; a dispersão e os zeros são comparados com simulações do modelo;
  - CPUE, 0/1 e medidas são recusadas, com a indicação do que usar.
  Uma tela só no menu, "Poisson e Binomial Negativa", no lugar das duas.
- 26/12/2026, **sessão 14 feita** (Trilha 0.3.43, ClaRa 0.36.0): PCA em
  `explorar_semelhancas(metodo = "pca")`, da tela ao Projeto R. É a quinta e última função nova:
  nenhum verbo perguntava que observações se parecem. As decisões e a conferência estão em
  `PCA.md`. Em resumo:
  - `metodo`, `padronizar` e `componentes` vão sempre escritos; na tela, o automático segue a
    análise paralela, e a regra do autovalor só aparece para comparar;
  - a figura principal é o mapa, `grafico_dispersao()`; a variação explicada sai de
    `grafico_proporcoes()`; as cargas, em tabela;
  - o grupo só dá cor; linhas incompletas saem, e o texto conta quantas;
  - composição, componente de tamanho e mais variáveis que linhas têm avisos próprios.
  De oito abas ficaram cinco. FactoMineR, factoextra, missMDA e ggcorrplot saíram das dependências.
- 26/12/2026, **sessão 15 feita** (Trilha 0.3.44, ClaRa 0.37.0): agrupamento hierárquico em
  `explorar_semelhancas(metodo = "hierarquico")`, da tela ao Projeto R. As decisões e a conferência
  estão em `AGRUPAMENTOS.md`. Em resumo:
  - `padronizar`, `distancia`, `ligacao` e `numero_grupos` vão sempre escritos. Ficaram a
    euclidiana e a de Manhattan; Ward, média e completa. A simples e a Jaccard saíram;
  - o automático só corta a árvore se a maior silhueta passar da de nuvens sem grupos e de 0,25;
  - a figura é `grafico_dendrograma()`, a sexta função nova, aprovada pelo professor na sessão;
  - o grupo conhecido é comparado pelo índice de Rand ajustado, sem teste.
  Com ela, toda análise que estava no menu com cálculo já vai ao Projeto R em ClaRa. Começam agora
  as análises construídas do zero. De passagem: recarregar a página no meio da abertura pode
  prender um arquivo do Shiny no Windows, e aí os menus montados sob demanda dão erro até reiniciar
  a Trilha; ver na sessão 26.
- 27/12/2026, **sessão 16 feita** (Trilha 0.3.45, ClaRa 0.38.0): k-means em
  `explorar_semelhancas(metodo = "kmeans")`, da tela ao Projeto R, sem função nova. As decisões e a
  conferência estão em `AGRUPAMENTOS.md`. Em resumo:
  - só `padronizar` e `numero_grupos` na chamada; `distancia` e `ligacao` são recusadas e explicadas;
  - 50 começos com semente fixa, e `resultado$comecos` mostra o que um começo só daria;
  - a regra do número de grupos é a da sessão 15; o cotovelo ajuda a ler, mas não decide. Sem grupos
    claros, ninguém é dividido, e o mapa sai sem cores;
  - a figura é o mapa da PCA com os centros; as duas telas usam o mesmo `mod_agrupamentos.R`.
- 27/12/2026, **sessão 17 feita** (Trilha 0.3.46, ClaRa 0.39.0): PCoA, NMDS e PERMANOVA, da tela ao
  Projeto R, sem função nova. As decisões e a conferência estão em `ESCALONAMENTOS.md` e
  `PERMANOVA.md`. Em resumo:
  - PCoA e NMDS são `metodo` de `explorar_semelhancas()`; a PERMANOVA é `comparar_medias(variaveis = )`;
  - Bray-Curtis (com raiz ou não) e Jaccard entram, também no hierárquico, sem a Ward;
  - a dispersão é testada junto da PERMANOVA, e a conclusão lê as duas;
  - a tela pergunta quem é independente: a unidade entra pela média, e só ela é sorteada;
  - um fator só; dois fatores, blocos e medidas repetidas ficam para a 1.1;
  - duas telas, com a lista de variáveis e a distância num bloco comum (`escolhas_distancia.R`), que
    os agrupamentos também usam.
- 27/12/2026, **três funções separadas** (Trilha 0.3.47, ClaRa 0.40.0), por decisão do professor
  depois da sessão 17: a PERMANOVA virou `comparar_perfis()`; os agrupamentos, `formar_grupos()`; a
  correlação, `correlacionar()`. Só mudaram as chamadas: as contas e os textos são os mesmos. Os
  projetos exportados antes com essas análises pedem a troca do nome da função.
- 27/12/2026, **sessão 18 feita** (Trilha 0.3.48, ClaRa 0.41.0): regressão linear múltipla, da tela ao
  Projeto R, com a função nova `modelar_resposta()`. As decisões e a conferência estão em
  `REGRESSAO_MULTIPLA.md`. Em resumo:
  - preditores numéricos e de categorias, com a categoria de referência sempre escrita;
  - nada de *stepwise*: a comparação de modelos é só para ler, e a tela não marca nenhum preditor;
  - a importância se lê pelo R² parcial, e a colinearidade, pelo VIF;
  - a figura é `grafico_dispersao()`, com um painel por preditor e os outros na média;
  - o resultado é refeito com erro robusto e sem a linha que mais pesa, e o texto avisa se a conclusão muda.
  No Word de todas as análises, a figura e a sua legenda agora ficam na mesma página.
- **Próxima: sessão 19,** superfície de resposta, só o modelo. Prompt da sessão:

```text
Sessão 19: Superfície de resposta
Antes de tudo, renomeie esta sessão para exatamente "Sessão 19: Superfície de resposta".

Leia TRILHA/docs/PLANO_V1.md e TRILHA/docs/REGRESSAO_MULTIPLA.md e siga a rotina de uma sessão.
Construa a superfície de resposta, só o modelo (dois preditores numéricos, com os termos quadráticos e
a interação), da tela ao Projeto R em ClaRa, nesta ordem: ClaRa, tela, Projeto R e testes. É análise
nova. O planejamento completo (composto central, Box-Behnken) fica para o projeto de quimiometria.

Decida e explique:
1. onde entra na ClaRa: um argumento de modelar_resposta() ou uma função própria? Vale a chamada mais
   fácil de entender;
2. quantos preditores: só dois, ou três com o terceiro parado num valor; o que recusar (menos de três
   valores diferentes num preditor, categorias, poucas linhas para seis coeficientes);
3. a escala: centrar ou codificar de -1 a 1 para ajustar e devolver os coeficientes e o ótimo na
   unidade do aluno;
4. os testes, em ordem: o modelo; os termos de segunda ordem juntos (a curva é necessária?); a
   interação; e a falta de ajuste, só quando há combinações repetidas;
5. o ponto estacionário: máximo, mínimo ou sela, pelos autovalores; quando relatar e quando não
   (fora da faixa medida, sela, curva sem evidência); se cabe um intervalo de confiança;
6. a figura principal: contornos com os pontos medidos por cima, para se ver onde não há dado. Uma
   função de figura nova só se nenhuma das que existem servir; nada de gráfico 3D como principal;
7. os pressupostos e o ponto influente, reaproveitando a regressão múltipla;
8. a leitura: não ler um coeficiente sozinho; previsão só onde há pontos; dados de campo descrevem, e
   não otimizam;
9. o que se reaproveita da tela, do motor e do molde da múltipla sem copiar, e onde a tela da múltipla
   e a da polinomial devem apontar para esta.

Falta um conjunto. Nenhum dos 48 da ClaRa tem dois fatores numéricos cruzados, com três ou mais níveis
cada, que é o caso clássico. Procure primeiro um experimento real de pesca, aquicultura ou tecnologia do
pescado com os dados abertos (licença que permita redistribuir) e traga a ficha para eu aprovar antes de
pôr na ClaRa. Se não houver, use os quatro abaixo e diga o que ficou sem exemplo. Não invente dados sem
dizer que são simulados.

Conjuntos conferidos no R comum (lm com a, b, a:b, a² e b², só linhas completas; F dos três termos de
segunda ordem contra o modelo de retas):
- solha_baltico_2008_t4 (179): log_cpue_g por temperatura_fundo_c e salinidade. R² de 0,426 para 0,590;
  F(3, 173) 22,96, p < 0,001; interação p < 0,001. O ponto estacionário (12,95 °C; 10,18) cai dentro da
  faixa, mas é uma SELA (autovalores 0,255 e -0,159): é o caso para não relatar um ótimo.
- solha_baltico_2008_t4 (179): log_cpue_g por oxigenio_dissolvido_mg_l e profundidade_m. R² de 0,602
  para 0,637; F(3, 173) 5,41, p 0,001. É máximo, mas em 10,73 mg/l, e a faixa vai até 8,12: é o caso do
  ótimo fora dos dados. Nenhum dos três termos conta sozinho (p de 0,16 a 0,76), só juntos.
- camarao_vannamei_biometria (148): peso_g por comprimento_cm e cefalotorax_cm. R² de 0,934 para 0,954;
  F(3, 142) 21,07, p < 0,001; falta de ajuste F(121, 21) 0,84, p 0,729 (há 21 linhas repetidas). É sela
  fora da faixa. Confira se a linha 65 ainda pesa muito com a curva no modelo.
- truta_riacho_crescimento (69): crescimento_especifico_pct_dia por racao_g e massa_inicial_g. R² de
  0,507 para 0,535; F(3, 63) 1,30, p 0,28; falta de ajuste F(57, 6) 0,42, p 0,958; resíduos bons. É o caso em
  que a curva não é necessária. A ração tem 7 valores, mas a temperatura muda junto com ela (15 e 22 °C),
  e os peixes vivem em tanques: as linhas não são independentes.
A falta de ajuste na solha dá F enorme com só 4 a 7 graus de liberdade de repetição: são arrastos quase
iguais, e não repetições de verdade. Decida como não enganar o aluno nesse caso.

Faça o máximo sem me esperar. Antes de fechar, revise os números contra o R comum, a tela no
navegador e o Word página por página. Tudo em português do Brasil.

Para fechar: testes passando, commits na ClaRa e na Trilha, plano atualizado e o prompt da sessão
20 (fator com níveis numéricos: polinômios ortogonais), com conjuntos conferidos, começando por
"Sessão 20: Polinômios ortogonais" e pela ordem de renomear. Pergunte antes de enviar ao GitHub.
```
- Testes: `Rscript inst/app/tests/run_tests.R` agora roda todos os `test_*.R` (112
  arquivos, em filas paralelas, uns 20 minutos; todos passam). No meio da sessão,
  `--so="clara|estados"` roda só os que interessam. Fica de fora o
  `test_relatorio_rds.R`, que pede a pasta de um projeto.
- Velocidade: `node tools/medir_velocidade.mjs <antes> <depois>`, com as duas
  cópias no mesmo disco. Medianas de 6 medidas, antes e depois da sessão 1:
  servidor no ar 14,4 e 14,9 s; página pronta 2,2 e 2,1 s; primeiro clique, até
  o app parar de calcular, 11,8 e 11,2 s. Os números são da pasta de
  desenvolvimento e servem para comparar versões, não como a espera do aluno.
