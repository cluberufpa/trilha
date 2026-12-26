# ANOVA com subamostras

**Situação em 26/12/2026 (Trilha 0.3.39, ClaRa 0.32.0):** da tela ao Projeto R em
ClaRa, com `comparar_medias(unidade = )`. A tela é `modules/mod_anova_mista.R`, e o
molde, `templates/subamostras_clara/`. O tipo `anova_mista_subamostras` e o
`analise_id` `anova_mista` guardam o nome antigo, para os registros já feitos.

## O problema

Uma linha é um peixe, um arrasto ou outra medida feita dentro de um tanque, de uma
praia ou de um rio. Medir mais peixes no mesmo tanque melhora a média daquele tanque,
mas não cria outro tanque. A réplica é a unidade que recebeu o tratamento. Contar cada
peixe como réplica é a pseudorreplicação (Hurlbert, 1984).

Cada unidade está num grupo só. No DBC, o bloco recebe todos os tratamentos; nas
medidas repetidas, o indivíduo passa por todas as condições.

## As decisões

1. **A conclusão vem da ANOVA das médias por unidade**, e o modelo misto
   (`nlme::lme()`, REML, unidade como efeito aleatório) confere. As médias são fáceis de
   explicar e não dependem de estimar a variância entre as unidades. Numa simulação com
   4, 4 e 3 unidades (1200 repetições por caso), o erro tipo I das médias ficou entre 3%
   e 6%, com um caso de 8%, quando os grupos tinham subamostras muito desiguais; o do
   misto foi de 1% a 10%; o de cada subamostra como réplica, de 11% a 81% com
   correlação intraclasse de 0,2 a 0,6.
2. **Quando os dois não coincidem**, a frase diz por quê: subamostras desiguais ou
   variância entre unidades estimada em zero. Se as conclusões forem opostas, sai um
   aviso: o resultado está no limite, e se relatam os dois, sem escolher o de menor p.
3. **Pós-teste:** Tukey sobre as médias por unidade, com letras.
4. **A ANOVA que conta cada subamostra como réplica** aparece na aba "Quem é a
   réplica?" e no roteiro, marcada como erro. Não vai para o Word.
5. **Variância entre unidades zero:** a correlação intraclasse sai 0, com o intervalo, e
   a frase lembra que a réplica continua a ser a unidade.
6. **Números diferentes de subamostras:** cada unidade vale um voto. Com números muito
   desiguais, as médias perdem poder (0,45 contra 0,62 do misto, na simulação), e a
   ClaRa avisa.
7. **Tamanho de efeito:** η² e ω² das médias por unidade. A correlação intraclasse, com
   intervalo pelo F, ajuda a decidir entre mais unidades e mais subamostras.
8. Não há Welch com `unidade`.

## Conferência no R comum

| Conjunto | Médias por unidade | Modelo misto | Cada subamostra (errado) |
|---|---|---|---|
| `enobieta_baci` 2017-11, riqueza_taxons | F(1, 6) = 4,39; p = 0,081 | F(1, 6) = 4,39; p = 0,081 | F(1, 38) = 16,87; p < 0,001 |
| `enobieta_baci` 2020-11, shannon | F(2, 8) = 8,20; p = 0,012 | F(2, 8) = 7,24; p = 0,016 | F(2, 52) = 7,24; p = 0,002 |
| `whitefish_salinidade` dia 252, osmolaridade | F(2, 8) = 1,77; p = 0,232 | F(2, 8) = 2,08; p = 0,187 | F(2, 24) = 2,96 |

No `enobieta_baci`, a unidade é o **local** (`local_id`), e não o rio: há dois locais no
mesmo rio, e os três do reservatório são do mesmo reservatório. A independência entre
eles é discutível, e a análise serve de exemplo do método.

## Fora da V1

Segundo nível de aninhamento (praia e dia), inclinações aleatórias e mais de um fator
com subamostras.
