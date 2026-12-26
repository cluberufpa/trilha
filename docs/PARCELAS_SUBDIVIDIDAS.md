# Parcelas subdivididas

**Situação em 26/12/2026 (Trilha 0.3.40, ClaRa 0.33.0):** da tela ao Projeto R em
ClaRa, com `comparar_fatores(parcela = )`, com ou sem `blocos = `. A tela é
`modules/mod_parcelas.R`, o tipo e o `analise_id` são `parcelas_subdivididas`, e o
molde é `templates/parcelas_clara/`.

## O problema

Um fator foi aplicado à parcela inteira (a temperatura do tanque), e o outro, às partes
dela (a ração de cada gaiola). São dois tamanhos de unidade, e por isso dois erros. O
fator A se testa com o erro entre parcelas; o B e a interação, com o erro entre
subparcelas. O fatorial comum tem um erro só e conta cada subparcela como réplica de A.

## As decisões

1. **A conclusão vem do `aov()` com `Error(parcela)`**, e o modelo misto (`nlme::lme()`,
   parcela aleatória) confere. Com todas as parcelas completas, os dois dão o mesmo F, a
   não ser que o misto estime em zero a variância entre parcelas. Se as conclusões forem
   opostas, relatam-se os dois, sem escolher o de menor p.
2. **A parcela sem alguma subparcela sai inteira** do `aov()`, é contada e nomeada
   (`$incompletas`); o misto a aproveita. Quando saem muitas, há aviso.
3. **Com e sem blocos.** O bloco entra antes dos fatores, fora do erro entre parcelas.
4. **Pós-teste:** Tukey, cada comparação com o seu erro. A pela média: erro entre
   parcelas. B, pela média ou dentro de A: erro entre subparcelas. A dentro de B: os dois
   erros combinados, com os graus de liberdade de Satterthwaite.
5. **O fatorial de erro único** aparece na aba "Qual é o erro?" e no roteiro, marcado
   como erro. Não vai para o Word.
6. **Pressupostos nos dois erros:** Shapiro-Wilk e Levene em cada um, e Mauchly com a
   correção de Greenhouse-Geisser quando há três ou mais subparcelas. Um CV para cada
   erro. Tamanho de efeito: η² parcial, sobre o erro de cada um, e η² generalizado, que
   permite comparar os efeitos entre si.
7. **Tela própria:** o campo da parcela e a aba dos erros não cabiam bem na tela do
   fatorial, que já troca de campos conforme o delineamento.

No erro entre subparcelas, os resíduos da mesma parcela são dependentes. O Levene feito
com eles soltos rejeitava 37% das vezes com duas subparcelas e variâncias iguais, na
simulação, em vez de 5%. A ClaRa usa um valor por parcela (a média dos resíduos sem
sinal), e a taxa cai para 8% a 13%.

## Quando não é parcela subdividida

| Situação | Análise |
|---|---|
| Todas as combinações sorteadas entre as unidades, ou dentro de cada bloco | fatorial, fatorial em blocos |
| Um fator só, com todos os tratamentos em cada bloco | DBC |
| Cada indivíduo passa por todas as condições, sem fator entre indivíduos | medidas repetidas |
| Várias medidas dentro da unidade, sem nada que mude de uma para outra | subamostras |

## Conferência no R comum

| Conjunto | A | B | Interação |
|---|---|---|---|
| `recifes_ostras_heatmap`, verão de 2021 (21 recifes) | F(2, 18) = 45,62; p < 0,001 | F(2, 36) = 21,11; p < 0,001 | F(4, 36) = 4,92; p = 0,003 |
| o mesmo, inverno de 2020, dois sítios (11 recifes) | F(1, 9) = 14,87; p = 0,004 | F(2, 18) = 11,48; p < 0,001 | F(2, 18) = 1,60; p = 0,230 |
| `enobieta_baci`, médias por local e período (8 locais) | F(1, 6) = 3,67; p = 0,104 | F(2, 12) = 0,64; p = 0,543 | F(2, 12) = 2,33; p = 0,140 |

No `enobieta_baci`, o erro único daria F(1, 18) = 6,07 e p = 0,024 para a condição: é o
exemplo da conclusão que muda.

**Nenhum dos três tem subparcelas sorteadas nem blocos.** As zonas são partes do recife,
e os períodos são medidas repetidas no tempo; daí a esfericidade. Não achamos conjunto
aberto de pesca ou aquicultura com parcelas subdivididas em blocos, só de agricultura.
Esse caso está nos testes com dados simulados e, na ClaRa, conferido com o
`nlme::Oats`.

## Fora da V1

Parcelas subsubdivididas, faixas e covariável com parcelas.
