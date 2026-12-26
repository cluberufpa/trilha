# Variâncias: uma e duas

**Situação em 26/12/2026 (Trilha 0.3.41, ClaRa 0.34.0):** da tela ao Projeto R em ClaRa,
com `comparar_variancias()`. As duas telas são `modules/mod_variancias.R`, os tipos são
`qui_quadrado_variancia` e `teste_f_variancias`, e o molde é `templates/variancias_clara/`.

## As decisões

1. **Função nova, a quarta das cinco.** Nenhum verbo da ClaRa pergunta pela variação. Em
   `comparar_medias()`, a variância é um pressuposto: um argumento ali misturaria a
   pergunta com a conferência. As duas análises dividem a mesma função: `grupos = ` compara
   duas variâncias, e `dp_referencia = `, uma com um valor.
2. **A referência é um desvio padrão,** na unidade da medida (300 g, e não 90.000 g²). Quem
   tem uma variância escreve `sqrt()`. O texto pede a origem do valor: norma, literatura ou
   meta do processo.
3. **`normalidade = TRUE` ou `FALSE`, escrito na chamada.** Com `TRUE`, concluem o F e o
   qui-quadrado. Com `FALSE`, o Levene centrado na mediana, com o intervalo de Bonett, ou o
   método de Bonett, numa variância só. `resultado$caminhos` mostra sempre os dois. Na tela, o
   automático segue o Shapiro-Wilk, e a escolha fica em `normalidade_usada`.
4. **Médias diferentes:** o CV sai sempre no resumo, quando não há valores negativos. Com uma
   média 1,25 vez a outra ou mais, um texto compara a razão dos DP com a dos CV. O teste
   continua na unidade da medida; para testar a variação relativa, comparam-se as variâncias
   do logaritmo, numa base derivada.
5. **Intervalo, efeito e figura:** IC do DP de cada grupo e da razão dos DP e das variâncias.
   O efeito é a razão dos DP, lida em porcentagem, sem faixas de pequeno ou grande. A figura
   é `grafico_boxplot()`: caixa, observações e a barra da média ± DP, com a referência
   tracejada quando existe.
6. **Pergunta ou pressuposto?** Quem quer comparar médias não começa aqui: o teste t e a ANOVA
   já conferem as variâncias com o Levene. O aviso está na ajuda da função, na tela, no
   roteiro e no README do projeto.

## Por que o F não basta

O F e o qui-quadrado dependem muito da distribuição normal, e mais dados não resolvem. Numa
simulação com variâncias iguais e caudas pesadas (t com 5 graus de liberdade), o F errou 12% a
19% das vezes, em vez de 5%, e não melhorou com n maior. O Levene e o Bonett ficaram perto de
5%. O teste de Bonett é aproximado: com distribuições muito assimétricas, ainda rejeita demais.

## Conferência contra o R comum

| Dados | Resultado |
|---|---|
| `captura_pescada_amarela`, peso_balanca por periodo_sazonal | F(125, 125) = 1,46, p = 0,035; Levene p = 0,010 |
| `camarao_vannamei_biometria`, peso_g por origem | Levene F(1, 168) = 14,63, p < 0,001; F = 15,64; CV 18,9% e 16,3% |
| `artemia_racao`, taxa_crescimento_mg_dia por racao | F(9, 9) = 0,97, p = 0,964; IC da razão dos DP de 0,49 a 1,98 |
| `pinguins`, fêmeas de Adelie, referência 300 g | χ²(72) = 58,05, p = 0,234; IC do DP de 231,7 a 321,9 g |
| `pinguins`, machos de Adelie, referência 300 g | χ²(72) = 96,22, p = 0,060; Bonett p = 0,027 |

Os machos mostram os dois caminhos em desacordo: o resultado está no limite, e o texto manda
relatar os dois. **O 300 é só ilustração:** nenhum conjunto traz um DP de referência. Na
pescada, as viagens são das mesmas 7 embarcações, e a independência fica por justificar.
