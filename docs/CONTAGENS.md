# Contagens: Poisson e binomial negativa

**Situação em 26/12/2026 (Trilha 0.3.42, ClaRa 0.35.0):** da tela ao Projeto R em ClaRa,
com `relacionar_variaveis(familia = )`. A tela é `modules/mod_regressao_contagem.R`, os
tipos são `regressao_poisson` e `regressao_binomial_negativa`, e o molde é
`templates/contagem_clara/`.

## As decisões

1. **Sem função nova.** A pergunta é a de `relacionar_variaveis()`: a resposta muda com o
   preditor? O que muda é a resposta, que é uma contagem. O argumento `familia = "poisson"`
   ou `"binomial_negativa"` vai sempre escrito.
2. **Poisson ou binomial negativa.** O teste da razão de verossimilhança entre as duas mede a
   variação além do Poisson. Na tela, o automático escolhe a binomial negativa se p < α e o
   Poisson no resto; a escolha fica em `familia_usada` e vai escrita no projeto.
   `resultado$caminhos` mostra sempre o mesmo teste nas duas. Escolhe-se pela dispersão e
   pelos resíduos, e não pelo menor p.
3. **Esforço, área ou volume** entram em `esforco = `, com o valor medido: a ClaRa calcula o
   logaritmo (o *offset*). A contagem fica inteira, e o texto fala em taxas por unidade
   (`rotulo_esforco = "hora"`: larvas por hora). O modelo supõe que o dobro do esforço dá, em
   média, o dobro da contagem, e o texto diz isso.
4. **Um preditor,** de categorias ou numérico, e no máximo uma variável para descontar
   (`ajustar_por = `), sem interação. Mais que isso é a sessão 18. Trocar os papéis das duas
   variáveis responde à outra pergunta.
5. **Razão de taxas (RT) com IC de Wald;** o teste é a razão de verossimilhança, e os pares,
   com três ou mais categorias, são de Tukey. O efeito é a RT e o D² (desvio explicado).
   A figura é `grafico_medias()`, com categorias, ou `grafico_dispersao()`, com preditor
   numérico; quando poucas contagens são enormes, o eixo vai em escala logarítmica.
   A dispersão e os zeros são comparados com 1000 simulações do próprio modelo, e os resíduos
   são os quantílicos. Não há modelo inflado de zeros: nos cinco conjuntos, a binomial
   negativa já explica os zeros.
6. **Quando não é contagem.** A CPUE e outros números com decimais, a presença ou ausência
   (0/1) e as medidas em cm ou g têm mensagens próprias, que dizem o que usar. Se toda
   contagem cabe num esforço inteiro, o texto avisa que a pergunta pode ser sobre uma
   proporção.

## Por que o Poisson não basta

Numa simulação sem efeito nenhum, o Poisson com superdispersão achou diferença em 56% das
vezes com θ = 0,5, em 30% com θ = 2 e em 11% com θ = 10, em vez de 5%. Mais dados não
resolvem. A binomial negativa ficou em 8% a 9% com 10 observações por grupo, 6% a 7% com 15 e
5% a 6% com 30 ou mais: com poucas observações, o p sai um pouco menor do que deveria, e o
texto avisa.

## Conferência contra o R comum (`glm()` e `MASS::glm.nb()`)

| Dados | Resultado |
|---|---|
| `recifes_ostras_heatmap`, riqueza_especies_zona por estacao | Poisson, dispersão 1,08; RT 0,717 (0,659 a 0,781) |
| `salvelino_formalina_remocao`, ovos_eclodidos por remocao_semanal, descontada a formalina, por ovo incubado | dispersão 7,75; θ = 0,69; RT 8,88 (3,23 a 24,41); formalina p = 0,216 |
| `molinesias_parasitos`, parasitos_total_n por especie, descontado o local | dispersão 85,3; θ = 0,38; p < 0,001 no Poisson e 0,232 na binomial negativa |
| `larvas_peixes_captura`, numero_larvas por estacao, descontado o local, por hora | dispersão 985; θ = 0,32; p < 0,001 no Poisson e 0,627 na binomial negativa |
| `lebistes_parasitos`, contagem_parasitos por sexo | dispersão 30,4; θ = 0,18; RT dos machos 0,613 (0,518 a 0,725); 2251 zeros, 2278 esperados |

**Salvelino é contagem ou proporção?** Proporção: o total de ovos é conhecido. As duas
leituras concordam. No modelo quase-binomial, a remoção tem razão de chances 8,88 (p < 0,001),
e a formalina, p = 0,845. A ANOVA da porcentagem de eclosão, em `comparar_fatores()`, dá
F(1, 26) = 10,44 e p = 0,003 para a remoção. Com poucos ovos eclodidos entre muitos, as duas
quase coincidem; com proporções altas, não. No livro, o conjunto cabe no capítulo de proporções.

**O que fica por justificar:** os levantamentos repetem os mesmos recifes, e os peixes do mesmo
rio não são independentes. Nenhuma das famílias corrige isso. Nas molinésias, a binomial
negativa ainda deixa variação de fora (dispersão 2,13; p = 0,015).

## Registros antigos

`trilha_regressao_contagem()`, do projeto com várias análises, agora usa a ClaRa. Registros com
até dois preditores e `offset` continuam valendo (o último é o preditor, e o primeiro, o
ajuste). Com mais de dois, a mensagem pede para refazer a análise.
