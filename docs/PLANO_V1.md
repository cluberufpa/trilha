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

### As cinco frases, conferidas com a versão final (sessão 27, 29/12/2026)

**A V1 está marcada: Trilha 1.0.0 e ClaRa 0.46.0.**

| Frase | Situação |
|---|---|
| 1. Toda análise roda, dá o número certo e vai ao Projeto R | **Verdadeira.** Os 125 arquivos de teste da Trilha passam, sem nada pulado; a ClaRa, com 3.388 verificações |
| 2. Um só QMD em ClaRa, que gera o Word | **Verdadeira.** `test_clara_projeto_render.R` gera o Word de cada análise. Na versão publicada, uma ANOVA foi da planilha ao Word, pela tela |
| 3. O menu só mostra o que funciona | **Verdadeira.** Os 82 menus abrem na versão publicada, sem erro. Os 36 testes de navegador passam |
| 4. Tão rápida quanto antes | **Verdadeira.** Medianas de 6 pares, 0.3.58 e 1.0.0: servidor no ar 8,0 e 8,1 s; página pronta 2,0 e 2,0 s; primeiro clique 10,2 e 8,8 s |
| 5. O instalador funciona num computador limpo | **Verdadeira** num R 4.6.2 limpo desta máquina, em 2 min 5 s, e por cima da 0.3.15. Falta ver em outro computador |

**Congelado durante a V1:** nomes de funções, de argumentos e de telas. Conserto de erro sai como 1.0.1, 1.0.2; coisa nova, na 1.1.

**Reformulação até o fim de março de 2027** (professor, 29/12/2026): nenhum aluno usa a Trilha agora, e a liberação para eles fica para essa época. Até lá, o congelamento não impede o que o professor decidir mudar. O livro está em pausa, no Cap. 03.

## Onde estamos

| Situação | Análises |
|---|---|
| **Em ClaRa, da tela ao Word** | ANOVA de um fator, DBC, DQL, fatorial, fatorial em blocos, ANCOVA, teste t (três formas), Mann-Whitney, Kruskal-Wallis, Wilcoxon pareado, Friedman, medidas repetidas, ANOVA com subamostras, parcelas subdivididas, qui-quadrado para uma variância e F para duas, regressão linear simples, retas por grupo, regressão linear múltipla e superfície de resposta, doses (polinômios ortogonais), tendência no tempo, logística binária, Poisson e binomial negativa, PCA, agrupamento hierárquico, k-means, PCoA, NMDS, PERMANOVA, qui-quadrado de independência, uma proporção, aderência, duas proporções, McNemar, correlação (Pearson e Spearman), estatística descritiva e frequências, as seis curvas (potência, Von Bertalanffy, logística, exponencial, logarítmica e polinomial) |
| **Várias análises num projeto só** | Sai em ClaRa desde a sessão 21, com um roteiro e um relatório. Os moldes antigos não existem mais |
| **Não vai para o Projeto R** | "Descobrindo o Modelo", que é exploração: vai a curva escolhida; mapas |
| **Guardado para a 1.1, fora do menu** | Densidade, dependência espacial, ambiente nos pontos |

### O que falta levar para a ClaRa

Eram 21 itens em 23/12/2026; com as sessões 1 a 20 prontas, não resta
nenhum.

As análises construídas do zero, que o professor pôs na V1 em 24 e 26/12/2026, também estão todas
prontas: parcelas subdivididas, k-means, PCoA, NMDS, PERMANOVA, regressão linear múltipla,
superfície de resposta e polinômios ortogonais. **A etapa 1 terminou.**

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
| 9 | ~~Friedman e medidas repetidas~~ (feita) | `comparar_medianas(individuo = )` e `comparar_medidas_repetidas()` |
| 10 | ~~ANOVA com subamostras~~ (feita) | `comparar_medias(unidade = )` |
| 11 | ~~Parcelas subdivididas~~ (feita) | `comparar_fatores(parcela = )` |
| 12 | ~~Variâncias, uma e duas~~ (feita) | verbo novo, `comparar_variancias()` |
| 13 | ~~Poisson e binomial negativa~~ (feita) | `modelar_contagem()` |
| 14 | ~~PCA~~ (feita) | verbo novo, `explorar_semelhancas(metodo = )` |
| 15 | ~~Agrupamentos~~ (feita) | `formar_grupos(metodo = "hierarquico")`, com a figura nova `grafico_dendrograma()` |
| 16 | ~~k-means (análise nova)~~ (feita) | `formar_grupos(metodo = "kmeans")` |
| 17 | ~~PERMANOVA, PCoA (métrico) e NMDS (não métrico) (análises novas)~~ (feita) | `comparar_perfis()` e `explorar_semelhancas(metodo = "pcoa"` ou `"nmds")` |
| 18 | ~~Regressão linear múltipla (análise nova)~~ (feita) | verbo novo, `modelar_resposta()` |
| 19 | ~~Superfície de resposta, só o modelo (termos quadráticos e interação)~~ (feita) | verbo novo, `modelar_superficie()`, com a figura nova `grafico_contornos()` |
| 20 | ~~Fator com níveis numéricos (doses, densidades, temperaturas): polinômios ortogonais (análise nova)~~ (feita) | verbo novo, `modelar_doses()` |

### Etapa 2: revisão geral

| # | Sessão |
|---|---|
| 21 | ~~Projeto R com várias análises juntas, e retirada dos moldes antigos e do `EAPADados`~~ (feita). O teste do professor, com duas ou mais análises e bases, fica para o fim da fila |
| 22 | ~~Importar, preparar e bases derivadas, com uma planilha suja~~ (feita) |
| 23 | ~~Planejamentos e Laboratório de Conceitos~~ (feita) |
| 23A | ~~Planejar um experimento para superfície de resposta: o fatorial 3 × 3 com repetições, e só ele (decisão 11)~~ (feita). A figura em 3D espera o script do professor |
| 23B | ~~Trazer de volta o planejamento de Monitoramento (acompanhamento no tempo), guardado em `PROJETOS_FUTUROS/` (decisão de 28/12/2026)~~ (feita) |
| 23C | ~~"Tendência no tempo", uma análise simples em Regressões Lineares e MLG, da tela ao Projeto R (decisão de 28/12/2026)~~ (feita): `modelar_tendencia()` |
| 24 | ~~Limpeza do menu, da ajuda e dos textos que ainda dizem CatalyseR~~ (feita). As mudanças de nome e de lugar no menu estão propostas em "O balanço geral" |
| 25 | ~~Balanço geral, com o professor~~ (feita): ver "O que se decidiu no balanço" |

### Etapa 3: entrega

| # | Sessão |
|---|---|
| 26 | ~~Instalação num R limpo, medida de velocidade e correções finais~~ (feita): ver "As cinco frases, conferidas" |
| 26A | ~~Escolher colunas na base derivada e ordenar as categorias de um fator~~ (feita): ver o andamento de 29/12/2026 |
| 27 | ~~Marcar a V1 (Trilha 1.0.0 e a versão da ClaRa que ela exige) e congelar~~ (feita): Trilha 1.0.0, ClaRa 0.46.0 |
| 27A | ~~As respostas do professor: unidade da CPUE dos tubarões, script da figura em 3D e livro da "sec. 6.5.2.1"~~ (feita em 29/12/2026): Trilha 1.1.0, ClaRa 0.47.0 |

Depois da V1 vem o livro. Nenhum capítulo cita a Trilha ou a ClaRa hoje: 14 dos
16 ainda falam da CatalyseR. Com a V1 congelada, cada capítulo casa com uma análise
que já não muda de nome nem de tela.

**O livro começou em 29/12/2026 (sessão 28).** A fila dele, com um capítulo por sessão, está em
`eapa/PLANO_LIVRO.md`, e o prompt da próxima sessão também.

### Depois da V1

**A arrumação das pastas** (pedido do professor, 28/12/2026). Com a Trilha e a ClaRa prontas e funcionando, limpar e
arrumar a pasta-mãe inteira. O professor decide o que fica para as aulas, o que fica para o livro e o que sai.

- Primeiro uma lista do que há em cada pasta, com uma sugestão; nada se apaga antes de o professor aprovar.
- Não se perde: `ATIVIDADES/material_de_aula/`, que faz parte das aulas.
- A ver: as pastas `aulas-*`, `CATALYSER/`, `catalyser-main-publicacao/`, `tmp/` e os `clara_*.tar.gz` soltos.

**Na Trilha 1.1, do balanço (sessão 25):**

- o "ρ" do exemplo de `correlacionar()`, que quebra o `R CMD check`: resolver antes de enviar ao CRAN (9);
- os retratos da exploração no Projeto R, com as funções da ClaRa (23);
- dividir `exportacao_comunicacao.R` por família de análise, sem mudar o comportamento (24);
- juntar planilhas diferentes num projeto (34);
- na tendência, testar se a resposta acompanha a covariável (35);
- um molde novo para o projeto dos mapas;
- a figura em 3D da superfície de resposta, se o script do professor não chegar antes da V1 (32);
- `grafico_proporcoes()` com nove ou mais categorias na resposta: já funciona, mas os rótulos e a legenda ficam apertados;
- o instalador avisa "Quarto CLI nao encontrado" mesmo a quem tem o RStudio, que já traz o Quarto: mudar a frase.

**Na Trilha 1.1:** fatorial com doses e o F do desdobramento, PERMANOVA com dois fatores, blocos ou medidas repetidas, diversidade e análise de redundância, que o pessoal de Bragança
usa muito. Também esperam: Dunnett, Scott-Knott, curvas
logísticas por grupo, os mapas só anunciados (densidade, dependência espacial,
ambiente nos pontos) e o envio ao CRAN. Ideia nova entra aqui, não na fila.

**Projetos próprios, um de cada vez,** cada um menor que a Trilha e na mesma
filosofia. Nenhum começa antes de a V1 estar consolidada e avaliada pelos usuários
do Clube do Código:

1. **Trilha e ClaRa, com o livro.** É o primeiro, e é a V1.
2. **Quimiometria e planejamento de experimentos:** pré-tratamento de espectros,
   PLS, calibração e validação, planejamento completo de superfície de resposta (na V1 entra só um desenho simples) e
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
6. **Anotar para a 1.1.** O que a sessão viu e pode melhorar em outra parte vai para "Na Trilha 1.1", em
   uma linha. Não se conserta na hora, a não ser que seja erro.
   **Um Word de cada vez:** não gerar projeto nem Word enquanto a suíte roda; dois ao mesmo tempo podem apagar a
   pasta temporária um do outro.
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
  Saldo depois do balanço (28/12/2026): 47 funções exportadas (20 de análise, 15 gráficos e 12 de apoio). No fim do
  projeto, o professor revisa todas, uma por uma.
- **O papel da ClaRa.** Ela guarda as funções que apoiam a Trilha e o livro, e
  também os conjuntos de dados em que essas funções se aplicam.
- **Pacotes:** só CRAN, mais `clara` e `trilha`. O `EAPADados` saiu na sessão 21.
- **Dois arquivos grandes,** `exportacao_comunicacao.R` (uns 7824 linhas depois da sessão 21; eram 10.877) e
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
   Monitoramento (24/12/2026, Trilha 0.3.28). **Revista em 28/12/2026:** o planejamento volta (23B), para o aluno
   aprender a montar um acompanhamento, e entra uma análise simples de tendência (23C), sem menu próprio. Previsão,
   ARIMA e modelos de estoque continuam no projeto futuro.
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
11. O planejamento de um experimento para superfície de resposta entra na V1, em sessão própria, a 23A
    (28/12/2026): quem vai analisar a superfície precisa saber que experimento montar. É **um desenho só,
    simples: o fatorial 3 × 3 com repetições**, com dois fatores numéricos. Compostos centrais, Box-Behnken, fracionados e três ou
    mais fatores continuam no projeto de quimiometria e planejamento de experimentos. O que a sessão faz está
    em `SUPERFICIE_DE_RESPOSTA.md`.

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

**O que já está anotado,** reunido na sessão 24. Entre parênteses, o que eu faria.

*A. Mudam número ou conclusão: decidir primeiro*

1. `modelar_superficie()` procura a região do ponto ótimo numa grade de 0,025 (1/80 da faixa de cada preditor). Com erro
   muito pequeno, os limites saem estreitos demais: numa simulação de 200 ensaios 3 × 3 com 3 repetições, o intervalo de
   um dos fatores cobriu o ótimo em menos de 10% das vezes; com erro cinco vezes maior, em 94% e 98%. A estimativa do
   ponto não muda. (Corrigir, com uma grade mais fina em volta do ponto.)
2. `medir_efeito()`: em casos raros, `F_to_eta2()`, do `effectsize`, devolve um intervalo errado. Com F(5, 12) = 79,42, o
   limite superior saiu 0,962, abaixo do próprio valor, 0,971. Em 1.500 sorteios, 2 divergiram. (Fazer a conta na ClaRa.)
3. Tendência no tempo: com autocorrelação de 0,5, séries de três anos acusam tendência em 10% das vezes. (Subir o mínimo
   de dois para três anos, ou deixar o aviso que já existe.)

*B. Nomes e funções da ClaRa: só antes da V1*

4. `comparar_medias()` tem 23 argumentos e atende a sete situações: um fator, DBC, DQL, ANCOVA, teste t (três formas),
   medidas repetidas e subamostras. (É a primeira candidata a se dividir.)
5. `comparar_proporcoes()` tem 17 argumentos e `relacionar_variaveis()`, 15: ver se o McNemar e as contagens pedem
   função própria.
6. `grafico_dispersao()` e `grafico_medias()` têm 18 argumentos cada: ver quais só valem para uma análise.
7. A ClaRa recusa grupos com hífen no nome (OP-CR). A tela já avisa e diz como trocar; ver se a ClaRa pode aceitar.
8. Se o aluno chama o resultado de um nome que a receita usa por dentro, o R comum de `mostrar_codigo = TRUE` pode se
   atrapalhar. Foi evitado em `modelar_doses()`; ver as outras.
9. O exemplo de `correlacionar()` com Spearman quebra o `R CMD check`: o "ρ" não existe na fonte do `pdf()`. Na tela e no
   Word sai certo. Resolver antes do CRAN e conferir os exemplos que vêm depois dele.

*C. Menu: propostas da sessão 24, nenhuma feita*

10. **Trocar nomes.** "Explorar Dataset" por "Explorar os dados"; "Descobrindo o Modelo" por "Comparar curvas"; "Projeto de
    Comunicação" por "Montar o Projeto R"; "Teste F para duas variâncias" por "Comparar duas variâncias"; "Qui-quadrado para
    variância" por "Uma variância"; "Monitoramento (Séries Temporais)" por "Monitoramento (muitas datas)".
11. **Uma regra de maiúsculas:** só a primeira letra ("Superfície de resposta", "Linear simples"), menos nas siglas e nomes
    de pessoas. Hoje as duas formas se misturam.
12. **Ordem:** o "Fatorial 3 × 3 (Superfície)" está entre os dois fatoriais; levá-lo para o fim dos experimentais.
13. **Lugar:** a Correlação está em Regressões, e não é uma regressão. Pode ir para Explorar e Visualizar ou ficar e o menu
    se chamar "Correlação e Regressões".
14. **Repetições a decidir:** "Conhecer as Variáveis" e "Descritiva e frequências" descrevem as mesmas colunas, uma para
    explorar e outra para o relatório; "Mapa de calor de correlação" e "Correlação"; as curvas têm uma tela cada, e
    "Descobrindo o Modelo" compara todas. (Manter; os textos já dizem a diferença.)

*D. Telas*

15. **Reenviar a planilha corrigida apaga a trilha** (com aviso). Se as colunas são as mesmas, daria para manter as etapas e
    só recalcular. É o caso mais comum: o aluno conserta uma célula no Excel e volta. (Candidata forte.)
16. "Conjuntos de exemplo" já pede a troca ao ser marcado, antes de o aluno escolher o conjunto.
17. Um campo dentro de `conditionalPanel` pode deixar de ser atualizado quando se volta à tela. Corrigido na importação;
    ver os painéis "Ver detalhes" da exploração.
18. **Projeto dos mapas:** ainda usa um molde antigo, com `dados_limpos`, e o código traz a paleta viridis mesmo quando a tela
    usa a Ocean. O mapa do aluno sai com outras cores.
19. As figuras prontas do gradiente e do impacto citam seções de um livro ("sec. 6.5.2.1") sem dizer qual.
20. O planejamento transversal ainda cita o `rstatix`, e outros textos, o `lme4`: ver se cabem.
21. A tela do teste t e a da distribuição mostram números com ponto decimal na tabela e com vírgula na frase.

*E. Projeto R*

22. O README do projeto diz que o rótulo da figura traz a média "com duas casas decimais", mas as casas vêm da chamada. E o
    nome sugerido ao registrar usa o nome da coluna ("massa_g por sexo"), mesmo quando há rótulo.
23. Os retratos da exploração vão em R comum. Ver se `descrever_variaveis()` e as figuras da ClaRa já dão conta deles.

*F. Casa em ordem, sem efeito para o aluno*

24. `exportacao_comunicacao.R` tem umas 7.800 linhas: dividir por família de análise, sem mudar o comportamento.
25. `inst/app/www` tem umas 30 imagens que nenhuma tela usa, vários MB, que todo aluno baixa ao instalar. Entre elas,
    `catalyser_logo.png`, `logo_catalyser.png`, `percurso_catalyser.png` e versões "-original". (Levar para `docs/`, depois
    de o professor olhar a lista.)
26. Pacotes pedidos na instalação que nenhum arquivo do app cita: `ggpubr`, `rcompanion`, `readr` e `vistributions`. Citados
    sem chamada direta, a conferir: `broom`, `effectsize`, `markdown`, `performance` e `shinyWidgets`. Cada um a menos
    encurta a instalação do aluno.
27. Guardados de propósito, fora do menu, para a 1.1: `mod_mapa_densidade.R` e `mod_mapa_raster.R`.
28. `test_longitudinal_navegacao.R` e `test_observacionais_layout_global.R` falham de vez em quando (`!anyDuplicated(ids)`)
    e passam na rodada seguinte: o Shiny sorteia o número das abas. Dar um `id` próprio a elas.
29. O atalho `APOIO/scripts/rodar-testes-catalyser.bat`, da pasta-mãe, ainda roda os testes da CatalyseR, já encerrada.
30. Dois Render ao mesmo tempo podem apagar a pasta temporária um do outro. Não gerar Word enquanto a suíte roda.

*G. Do professor*

31. **A unidade da CPUE** em `cpue_tubarao`, que falta na ficha do conjunto. Perguntar antes de marcar a V1.
32. **Superfície de resposta em 3D:** espera a revisão e o script do professor. Falta também um conjunto com ótimo a relatar.
33. Os exercícios de revisão das sessões 11 em diante e os roteiros `testes/TESTE_*.md`.

*H. Para a 1.1, a não ser que o professor diga o contrário*

34. Juntar planilhas diferentes num projeto. Hoje é uma planilha, com quantas bases se queira.
35. Na tendência, testar se a resposta acompanha a covariável.

### O que se decidiu no balanço (28/12/2026)

O professor aprovou a lista inteira. Entre parênteses, o número do item.

*Mudaram número ou conclusão:*

| Item | Antes | Depois |
|---|---|---|
| Região do ponto ótimo na superfície (1), com erro muito pequeno | os limites continham o ótimo em 0% a 12% de 200 ensaios | em 95% ou mais; o ponto não muda |
| Limites do η², ω² e R² (2), caso raro: F(5, 12) = 79,42 | limite de cima 0,962, menor que o η² de 0,971 | 0,985; nos outros casos, igual |
| Tendência no tempo (3) | mínimo de dois anos: 14% de falso alarme | mínimo de três anos: 5% a 10%, e o aviso até cinco anos fica |

*ClaRa 0.45.0:* a ANCOVA é `comparar_medias_ajustadas()`, as medidas repetidas são `comparar_medidas_repetidas()`, as
contagens são `modelar_contagem()` e os mapas são `grafico_semelhancas()` (4 a 6). Grupo com hífen entra em todas as análises
(7). O código de `mostrar_codigo = TRUE` roda com qualquer nome de objeto (8). `comparar_variancias()` pede `normalidade`
sempre escrita.

*Trilha 0.3.59:*

- menu com os nomes, as maiúsculas, a ordem e o lugar novos (10 a 13); as telas parecidas ficam (14);
- a planilha corrigida, com as mesmas colunas, pode manter o preparo, as bases, as análises e os textos (15);
- "Conjuntos de exemplo" só abre dados depois de o aluno escolher um (16);
- painel dentro de condição volta a se atualizar, com uma regra só em `layout-sidebar.css` (17);
- o código dos mapas leva as cores, as formas e os tamanhos da tela (18);
- o planejamento não cita mais `rstatix` nem `lme4` (20); vírgula decimal nas tabelas do teste t (21);
- os títulos ao registrar usam os rótulos (22); dez pacotes a menos na instalação (26);
- abas com número sorteado repetido são renumeradas na página, em `abas-sem-repetir.js` (28).

*Ficam como estão:* teste t, blocos, DQL e subamostras em `comparar_medias()`; o McNemar em `comparar_proporcoes()`; as opções
de `grafico_medias()`; os dois mapas guardados (27). O item 30 virou regra da rotina, e o 29 vai na arrumação das pastas.

*Esperam o professor:*

- a unidade da CPUE em `cpue_tubarao` (31): perguntar antes de marcar a V1;
- o script da figura em 3D (32);
- as imagens sem uso em `inst/app/www` (25): 52 arquivos, 29 MB dos 40 MB da pasta. A proposta é levá-las para `docs/`, sem
  apagar nenhuma, e ele diz se alguma fica;
- de que livro é a "sec. 6.5.2.1", citada nas figuras do gradiente e do impacto (19);
- a revisão dos exercícios e dos roteiros de teste (33).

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
  sessão 21 e é do professor, no fim da fila.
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
- 27/12/2026, **sessão 19 feita** (Trilha 0.3.49, ClaRa 0.42.0): superfície de resposta, da tela ao
  Projeto R, com `modelar_superficie()` e a figura nova `grafico_contornos()`. As decisões e a
  conferência estão em `SUPERFICIE_DE_RESPOSTA.md`. Em resumo:
  - só dois preditores numéricos; o ajuste é de -1 a 1, e os coeficientes saem nas duas escalas;
  - os testes têm ordem: a superfície, a curva, a interação e cada preditor inteiro;
  - a falta de ajuste só se testa quando o pesquisador diz que as repetições são unidades separadas;
  - o ponto estacionário só vai ao texto como ótimo se for máximo ou mínimo, cair onde há dados e a sua
    região de confiança também; nos outros casos, o texto diz por que não;
  - a figura fica em branco onde não há dados.
  O professor aprovou um conjunto novo, `artemia_eclosao` (D65): eclosão por luz, temperatura e salinidade,
  de Arun et al. (2017). É também candidato a exemplo do livro: a pergunta é simples, os 18 ensaios cabem
  numa página, e o máximo quase em 24 h mostra o que não se pode afirmar. O caso de um máximo a relatar
  continua só com dados simulados.
- 27/12/2026, **sessão 20 feita** (Trilha 0.3.50, ClaRa 0.43.0): doses por polinômios ortogonais, da tela ao
  Projeto R, com a função nova `modelar_doses()`. As decisões e a conferência estão em
  `POLINOMIOS_ORTOGONAIS.md`. Em resumo:
  - DIC e DBC, com ou sem subamostras; o fatorial com doses foi para a 1.1;
  - o efeito se divide em linear, quadrático e cúbico, com o erro da ANOVA, e a falta de ajuste é testada;
  - o grau vai escrito; o automático da tela segue uma regra que está à vista;
  - a dose de máxima ou de mínima só se relata com evidência da curva e intervalo dentro da faixa testada;
  - a figura é `grafico_dispersao()`; as telas da ANOVA e da polinomial apontam para esta.
  O exemplo da aula 17 é mesmo de medidas repetidas. O professor aprovou um conjunto
  novo, `camarao_saponina` (D66): quatro doses de saponina na dieta, em que o termo linear não é significativo e o
  quadrático é. O do acari, em blocos, ficou fora; o DBC com doses só é testado com dados simulados.
- 28/12/2026, **sessão 21 feita** (Trilha 0.3.51, ClaRa 0.43.0, sem mudança nela): três trabalhos, um commit
  cada. As decisões estão em `PROJETO_VARIAS_ANALISES.md`. Em resumo:
  - o projeto com várias análises sai em ClaRa: um roteiro, com uma seção por análise, e um relatório. É
    montado com as peças de cada análise, e o projeto de uma análise continua igual;
  - a planilha e cada base entram uma vez; os objetos levam o nome da resposta (`resultado_massa`);
  - análise registrada numa versão antiga: a Comunicação diz qual é e pede para executar de novo;
  - saíram os moldes antigos e 56 funções; ficam `trilha_executar()` e as `trilha_*()`, porque projetos já
    exportados as chamam;
  - o `EAPADados` não é mais instalado; os testes usam os conjuntos da ClaRa.
  A suíte achou, no caminho, uma base derivada por sorteio que não se refazia no projeto com várias análises:
  consertado. No Word, as tabelas largas da exploração deixaram de passar da margem.
- 28/12/2026, o professor aprovou a forma do projeto com várias análises e decidiu:
  - ele testa tudo no fim da fila; o roteiro desta sessão está em `testes/TESTE_VARIAS_ANALISES.md`;
  - não há projeto de aluno a preservar: quem precisar refaz. `trilha_executar()` e as `trilha_*()` que só
    servem a projetos antigos podem sair, na sessão 24 (feito);
  - reunir várias bases e várias análises num projeto só é um dos pontos fortes da Trilha, ao lado do
    planejamento e das várias formas de tratar os dados: dizer isso na ajuda e na apresentação (sessão 24).
- 28/12/2026, **sessão 22 feita** (Trilha 0.3.52, ClaRa 0.43.0, sem mudança nela): da planilha suja à base, na
  tela e no Projeto R. As decisões estão em `IMPORTAR_E_PREPARAR.md`; o teste do professor, em
  `testes/TESTE_IMPORTAR_PREPARAR.md`. Em resumo:
  - trocar de conjunto avisa antes, diz o que se perde e deixa cancelar ou ir gerar o Projeto R;
  - a importação reconhece a linha do cabeçalho e os separadores, lê traço e NA como vazio e lista o que conferir,
    dizendo onde resolver: na leitura, no Excel ou na Trilha;
  - dois tratamentos novos: marcar um valor como ausente e trocar hífen por espaço;
  - a tela e o código dão a mesma base em 49 preparos, e a planilha suja vai até o Word com três análises;
  - quando a base compartilhada muda, um aviso diz quais derivadas recalcular e quais análises executar de novo.
  A planilha desarrumada é material de aula, em `ATIVIDADES/material_de_aula/planilha-desarrumada-exercicio/`, na pasta-mãe. Não apagar.
- 28/12/2026, **sessão 23 feita** (Trilha 0.3.53, ClaRa 0.43.0, sem mudança nela): planejamentos e Laboratório,
  conferidos como um aluno. As decisões estão em `PLANEJAR_E_LABORATORIO.md`; o teste do professor, em
  `testes/TESTE_PLANEJAMENTOS_LABORATORIO.md`. Em resumo:
  - os dez delineamentos têm caminho na escolha (faltava o fatorial em blocos), e as análises indicadas têm o nome do menu;
  - a planilha de coleta de cada delineamento volta pela importação sem ponto a corrigir (eram 31);
  - a correção de população pequena saiu de duas proporções e da correlação, onde tirava poder do teste;
  - as contas do Laboratório estavam certas; mudaram textos, eixos e a leitura em janela estreita.
- 28/12/2026, por decisão do professor, os itens "em construção" do Laboratório e os três de Mapear e Analisar **saíram
  do menu até a 1.1** (Trilha 0.3.54). O código ficou guardado, e `test_menu_sem_construcao.R` confere que o menu só
  mostra o que funciona.
- 28/12/2026, **sessão 23A feita** (Trilha 0.3.55, ClaRa 0.43.0, sem mudança nela): planejar um experimento para
  superfície de resposta. Como ficou, em `SUPERFICIE_DE_RESPOSTA.md`; o teste do professor, em
  `testes/TESTE_PLANEJAR_SUPERFICIE.md`. Em resumo:
  - tela nova em Planejando sua Pesquisa, "Fatorial 3 × 3 (Superfície)", com o sorteio do fatorial, três valores por
    fator e níveis numéricos na planilha;
  - a escolha do delineamento ganhou a pergunta "comparar combinações ou procurar a melhor?", só para dois fatores
    sem blocos: são 13 percursos e 11 delineamentos;
  - com resposta simulada, a planilha sorteada devolve o ótimo conhecido e a falta de ajuste é testada;
  - de passagem, em todos os planejamentos: o artigo da resposta sai da primeira palavra ("o ganho de massa"), e a
    tabela da ficha está em português.
- 28/12/2026, **sessão 23B feita** (Trilha 0.3.56, ClaRa 0.43.0, sem mudança nela): o planejamento de Monitoramento
  voltou. Como ficou, em `PLANEJAR_E_LABORATORIO.md`; o teste do professor, em
  `testes/TESTE_PLANEJAR_MONITORAMENTO.md`. Em resumo:
  - a escolha do delineamento separa várias unidades em poucas ocasiões (longitudinal) de um ou poucos pontos em
    muitas ocasiões seguidas (monitoramento): são 14 percursos e 12 delineamentos;
  - a planilha volta pela importação sem ponto a corrigir, nos três tipos, com datas e números com tipo;
  - a tela, o texto e o Word dizem quem é a unidade, e que mais datas não são mais locais;
  - a tela avisa quando o dia da coleta deixa um mês de fora e quando a série tem menos de dois anos;
  - saíram das figuras e dos textos os métodos que a Trilha não tem (STL, GAM, ARIMA, GLS, correlação cruzada).
- **Para o balanço (sessão 25):** na série com covariável, a tela diz que a Trilha não testa se a resposta acompanha a
  covariável. A 23C responde só pela tendência. Ver se a covariável entra depois, na 1.1.
- 28/12/2026, **sessão 23C feita** (Trilha 0.3.57, ClaRa 0.44.0): "Tendência no tempo", da tela ao Projeto R. Como ficou,
  em `TENDENCIA_NO_TEMPO.md`; o teste do professor, em `testes/TESTE_TENDENCIA_NO_TEMPO.md`. Em resumo:
  - função nova, `modelar_tendencia()`: reta no tempo e mês do ano, com autocorrelação entre coletas vizinhas, e a mudança
    por ano com intervalo, na unidade ou em porcentagem;
  - em séries simuladas sem tendência, a regressão comum acusa uma em 20% a 24% das vezes; a função, em 5% a 7% com cinco
    anos ou mais, e em 10% com três anos (a tela avisa);
  - a comparação com a regressão comum fica na tela e no roteiro, nunca no Word;
  - a planilha do Monitoramento, preenchida, chega ao Word sem preparo;
  - a Linear Simples avisa quando o eixo X é o tempo.
- **Exemplo principal aprovado pelo professor** (28/12/2026): `cpue_tubarao`. Falta confirmar a unidade da CPUE na ficha.
- **Para o balanço (sessão 25):** com autocorrelação de 0,5, séries de três anos ainda acusam tendência em 10% das vezes.
  Ver com o professor se o mínimo de dois anos deve subir para três.
- 28/12/2026, **sessão 24 feita** (Trilha 0.3.58, ClaRa 0.44.0, sem mudança nela): o que o aluno lê, do menu ao Projeto R.
  O teste do professor está em `testes/TESTE_LIMPEZA_TEXTOS.md`. Em resumo:
  - o nome antigo saiu do que o aluno vê e do código; `test_nomes_e_menus.R` falha se ele voltar a uma tela, a um molde, a
    uma planilha ou a um Word;
  - a Ajuda e o Sobre foram reescritos (`mod_ajuda.R`), com busca; o teste confere que toda tela citada existe no menu;
  - as três colunas de todas as telas seguem uma regra só, `colunas_analise()`, e se empilham com 900 px ou menos de tela;
  - os rótulos, as abas e o cartão "Relatório e Projeto R" ficaram iguais nas telas; as mensagens de erro dizem onde corrigir;
  - o motor antigo saiu do pacote e só serve aos testes; saiu também o código que nenhuma tela usava;
  - um erro nos mapas derrubava a sessão inteira em quem abria "Onde amostrar" num computador lento: corrigido;
  - `README`, `ARQUITETURA`, a matriz e o índice de `docs/` descrevem a Trilha de hoje; o resto está marcado como histórico.
  O nome CatalyseR fica, de propósito, em: `instalar_catalyser.R` (o endereço antigo leva ao instalador novo), `run.R` (cita
  um arquivo de `APOIO/` que se chama assim), documentos históricos, `docs/identidade_visual/`, as skills
  `refinar-*-catalyser` e os testes que procuram o nome para proibi-lo.
- 28/12/2026, **sessão 25 feita** (Trilha 0.3.59, ClaRa 0.45.0): o balanço geral. O que mudou e o que ficou está em "O que se
  decidiu no balanço"; o teste do professor, em `testes/TESTE_BALANCO.md`.
- 29/12/2026, **sessão 26 feita** (Trilha 0.3.60, ClaRa 0.45.1): instalação limpa, velocidade e testes de navegador. Em resumo:
  - instalação num R 4.6.2 limpo, com a 0.3.59 do GitHub: 108 segundos, 149 pacotes, 380 MB, sem erro. Os dez pacotes que
    saíram na 0.3.59 não fazem falta. O `here`, que os projetos usam, não vinha: agora vem;
  - a 0.3.60 publicada também foi instalada: do zero, em 1 min 44 s, e por cima da 0.3.59;
  - da planilha ao Word nesse R: ANOVA, regressão, qui-quadrado e um projeto com as três;
  - velocidade, medianas de 6 pares, 0.3.58 e 0.3.59: servidor no ar 11,8 e 9,2 s; página pronta 2,0 e 2,0 s; primeiro
    clique 11,4 e 9,1 s;
  - corrigido na ClaRa: `grafico_proporcoes()` falhava com mais de oito categorias na resposta;
  - corrigido na Trilha: as abas das telas montadas ao abrir não eram anunciadas como abas ao leitor de tela; as contagens do
    resumo do planejamento saíam como "54.00"; o quadro "Depois da coleta" tinha letra pequena; em janela estreita, as
    figuras de dois fatores e de sítios ficavam ilegíveis; nos sítios por categoria, os campos passavam da borda do painel;
    e a caixa "níveis quantitativos" do fatorial podia se desmarcar sozinha; botões como "Ver prévia" tinham letra azul em fundo cinza;
    no longitudinal, a mensagem agora diz quantas quantidades faltam informar;
  - os testes de navegador rodam com um comando só, `tools/rodar_testes_navegador.mjs`. A maioria conferia telas de outubro:
    foram acertados, quatro foram reescritos (impacto, monitoramento e dois do transversal), e onze, sobre desenhos que não
    existem mais, estão guardados em `inst/app/tests/navegador_antigos/`.
- **Respostas do professor em 28/12/2026:** a unidade da CPUE dos tubarões ele ainda vai conferir (não supor); o script da
  figura em 3D ele passa quando terminar a busca, e pode render uma sessão a mais; as imagens sem uso de `inst/app/www`
  ficam onde estão e saem aos poucos, em etapas pequenas; do livro da "sec. 6.5.2.1" ele não lembra agora.
- **Decisões de 29/12/2026, antes de marcar a V1:**
  - **um conjunto por vez.** Quem tem um segundo conjunto, pequeno, o põe na mesma aba do Excel, ao lado do primeiro, com uma
    coluna vazia no meio, e cria uma base derivada para cada tabela. Testado com 36 e 14 linhas: saiu um projeto só, com as duas
    análises e o Word. Ler dois arquivos ou duas abas fica para a 1.1;
  - a planilha importada e a base compartilhada continuam no projeto. As bases vão para `saida/tabelas/`, e não para `dados/`;
  - entra a ação "Escolher colunas" nas bases derivadas. O motor já existe (a etapa `organizar`, com `selecionar`), e o projeto já
    a escreve com `select()`: falta a tela;
  - entra a ação de ordenar as categorias. Hoje não há onde escolher: a ordem é a alfabética, ou a numérica. Num fator já
    ordenado, seis figuras da ClaRa e o projeto da ANOVA respeitaram a ordem. Falta a etapa na tela, e conferir as outras análises.
- 29/12/2026, **sessão 26A feita** (Trilha 0.3.61, ClaRa 0.45.1, sem mudança nela): Escolher colunas e Ordenar categorias. O teste do
  professor está em `testes/TESTE_COLUNAS_E_ORDEM.md`. Em resumo:
  - as duas ações são a etapa `organizar` por dentro. Nas derivadas, ficam no grupo "Variáveis e categorias"; na Base
    Compartilhada, "Selecionar variáveis" virou "Escolher colunas", e "Ordenar categorias" é um botão novo;
  - no projeto, a ordem é uma linha, `mutate(x = factor(x, levels = c(...)))`, e o roteiro não repete outra depois;
  - conferido com a ordem invertida em todas as análises com grupos: tabelas, figuras e legendas seguem a ordem;
  - com dois grupos, a diferença é a primeira categoria menos a segunda. A tela e a Ajuda dizem isso;
  - depois da ordem: filtrar e recodificar a mantêm; mudar o tipo ou corrigir o texto a desfaz, e a receita avisa;
  - na exploração, as categorias já ordenadas ficam na ordem escolhida, e não da mais frequente para a menos;
  - a Ajuda explica as duas tabelas na mesma aba, com os três cuidados, e a ordem das categorias;
  - testes novos: `test_escolher_colunas.R`, `test_ordenar_categorias.R`, `test_preparo_colunas_ordem.cjs` (navegador) e o
    projeto `duas_tabelas`, com duas derivadas da mesma planilha, até o Word.
- **Decisão do professor, 29/12/2026:** a V1 se marca sem esperar a unidade da CPUE dos tubarões nem o script da figura em 3D. Ele
  traz as respostas na sessão 27A, depois da 27, e elas entram numa versão seguinte. Até lá, não supor a unidade.
- 29/12/2026, **sessão 27 feita** (Trilha 1.0.0, ClaRa 0.46.0): a V1 está marcada. Em resumo:
  - o professor escolheu a 0.46.0 para a ClaRa. O 1.0.0 dela fica para o envio ao CRAN. As contas são as da 0.45.1;
  - a Trilha ganhou um `NEWS.md`, escrito para o aluno;
  - as duas suítes e os 36 testes de navegador passaram antes de marcar;
  - publicadas no GitHub, com as marcas `v1.0.0` e `v0.46.0`, criadas depois de conferir a instalação;
  - conferido com a versão publicada: R limpo e atualização da 0.3.15 (com a ClaRa 0.16.1). Nos dois, a ANOVA de
    `bagre_racao_isoproteica` foi da planilha ao Word: F(3, 15) = 24,38 na tela e no documento;
  - a medida de velocidade usou a ClaRa 0.46.0 nas duas cópias: ela compara só a Trilha.
- **Esperam o professor, para uma versão seguinte (sessão 27A):**
  - a unidade da CPUE em `cpue_tubarao`. Conferido: nenhuma tela, ficha ou texto afirma uma. O NEWS das duas diz que falta;
  - o script da figura em 3D da superfície de resposta;
  - o livro da "sec. 6.5.2.1", citada nas figuras do gradiente e do impacto.
- 29/12/2026, **sessão 28 feita**: plano do livro aprovado, com 21 capítulos na ordem do leitor (5 novos), e capítulo 1 pronto.
  Nada mudou na Trilha nem na ClaRa. As sessões do livro levam o nome do capítulo. **A próxima é a "Cap. 02: Ambiente computacional";** o prompt está em `eapa/PLANO_LIVRO.md`.

- 29/12/2026, **sessão 27A, as três respostas:**
  - **CPUE dos tubarões: kg/(dia·km).** O professor trouxe a fórmula. Refeita a conta da planilha das viagens, as 424 linhas
    batem. MB, MC e SB são **tipos de barco**, e cada linha é a média das viagens do mês. Ficha, catálogo e exemplo da ClaRa
    corrigidos, sem mudar os números. A escala é por quilômetro, e não por 100 m: o
    registro de 06/01/1996, 100 kg em 11 dias com 900 m, dá 10,1. O manuscrito diz o mesmo. Créditos: CEPNOR/ICMBio e Lutz et al.
    (2023), de que o professor é coautor;
  - **figura em 3D:** o script chegou e roda. Virou `grafico_superficie()` (ClaRa 0.47.0, Trilha 1.1.0), com o `persp()`, na
    tela e no roteiro, com o ângulo digitado. Decisões em `SUPERFICIE_DE_RESPOSTA.md`;
  - **"sec. 6.5.2.1":** Morrison et al. (2008), *Wildlife Study Design*. As figuras completas do impacto já o citam no rodapé.
    Falta citar nas imagens que trazem a seção sem o rodapé, na próxima vez que elas forem mexidas.
- **Prompt que abriu a sessão 27A:**

```text
Sessão 27A: CPUE, figura em 3D e pendências
Antes de tudo, renomeie esta sessão para exatamente "Sessão 27A: CPUE, figura em 3D e pendências".

Leia TRILHA/docs/PLANO_V1.md e siga a rotina de uma sessão. A V1 já está marcada: o que mudar aqui entra numa versão seguinte.
Nada de análise nova.

1. Unidade da CPUE dos tubarões: [escreva aqui]. Complete a ficha do conjunto na ClaRa, os rótulos e os textos.
2. Script da figura em 3D: [cole ou diga onde está]. Leia, rode e me diga onde a figura cabe antes de pôr na Trilha.
3. Livro da "sec. 6.5.2.1": [escreva aqui, ou "não achei"].

O que eu deixar em branco continua pendente: não suponha.

Tudo em português do Brasil, em frases curtas.

Para fechar: as suítes passando, commits e plano atualizado. Pergunte antes de enviar ao GitHub.
```

- Testes: `Rscript inst/app/tests/run_tests.R` agora roda todos os `test_*.R` (125
  arquivos, em filas paralelas, uns 20 minutos; todos passam). No meio da sessão,
  `--so="clara|estados"` roda só os que interessam. Fica de fora o
  `test_relatorio_rds.R`, que pede a pasta de um projeto.
- Navegador: `node tools/rodar_testes_navegador.mjs` roda todos os `.cjs` contra a Trilha aberta por ele, em 3 filas. Não rode
  junto com a suíte: a máquina fica lenta, e o teste falha por tempo. `--so=regex` escolhe quais.
- Velocidade: `node tools/medir_velocidade.mjs <antes> <depois>`, com as duas
  cópias no mesmo disco. Medianas de 6 medidas, antes e depois da sessão 1:
  servidor no ar 14,4 e 14,9 s; página pronta 2,2 e 2,1 s; primeiro clique, até
  o app parar de calcular, 11,8 e 11,2 s. Os números são da pasta de
  desenvolvimento e servem para comparar versões, não como a espera do aluno.
