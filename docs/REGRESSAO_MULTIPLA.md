# Regressão linear múltipla

**Situação em 27/12/2026 (Trilha 0.3.48, ClaRa 0.41.0, sessão 18):** da tela ao Projeto R em
ClaRa, com a função nova `modelar_resposta()`. A tela é `modules/mod_regressao_multipla.R`, o
tipo e o `analise_id` são `regressao_multipla`, e o molde é `templates/multipla_clara/`.

```r
base |>
  modelar_resposta(resposta   = massa_g,
                   preditores = c(comprimento_nadadeira_mm, especie),
                   referencia = c(especie = "Adelie"))
```

## As decisões

1. **Função própria.** `relacionar_variaveis()` já tinha 15 argumentos (hoje são 10), e as suas perguntas têm um
   preditor. Aqui a pergunta é outra: o que cada preditor acrescenta, com os outros no modelo? A
   superfície de resposta (sessão 19) pode entrar por esta mesma porta.
2. **Preditores numéricos e de categorias,** dois ou mais, e pelo menos um numérico. A categoria
   de referência vai sempre escrita em `referencia`. A ClaRa recusa, e explica: coluna constante;
   coluna que muda numa linha só; coluna que já está inteira nas outras (como uma soma); categoria
   com menos de 3 linhas; mais de 12 categorias; resposta 0/1; só categorias
   (`comparar_fatores()`); menos de 3 graus de liberdade nos resíduos. Com menos de 10 linhas por
   coeficiente, avisa, mas roda.
3. **Nada de escolher variáveis.** O passo a passo (*stepwise*) testa muitos modelos nos mesmos
   dados e deixa o p e o IC otimistas. `resultado$comparacao` mostra o R² ajustado e o AIC sem cada
   preditor, só para ler. Na tela, nenhum preditor vem marcado.
4. **Colinearidade pelo VIF;** nas categorias, o GVIF elevado a 1/GL. Abaixo de 5, não preocupa; de
   5 a 10, é moderada; de 10 em diante, os coeficientes não se leem um a um. O R² e a previsão
   dentro da faixa continuam valendo. A saída é ficar com um dos que medem a mesma coisa, escolhido
   pelo assunto, ou resumi-los.
5. **Testes e efeito.** O F do modelo; o F de cada preditor com os outros no modelo (`drop1()`); o
   R² e o R² ajustado. A importância se compara pelo **R² parcial**, que serve também às categorias.
   O coeficiente padronizado (β) sai só nos numéricos.
6. **A figura é o efeito de cada preditor numérico,** com os outros na média, um painel por
   preditor, em `grafico_dispersao()`. O ponto é a observação sem o efeito dos outros: mostra a
   curva e o ponto isolado que uma figura só de coeficientes esconderia.
7. **Pressupostos:** linha reta (Tukey), normalidade (Shapiro-Wilk), variância (Breusch-Pagan) e,
   se as linhas estão na ordem da coleta, Durbin-Watson. `resultado$caminhos` refaz os coeficientes
   de três modos: o preditor sozinho, com o erro robusto (HC3) e sem a linha de maior distância de
   Cook. O texto só fala deles quando a conclusão muda.
8. **A leitura.** "Com os outros no mesmo valor", associação e não causa, e só na faixa medida. A
   ajuda da tela separa os vizinhos: a ANCOVA compara tratamentos descontando uma covariável; as
   retas por grupo perguntam se a inclinação muda. A múltipla não tem interação.
9. **O que se reaproveitou:** o núcleo das telas (`clara_tela.R`), a leitura dos rótulos e das
   colunas da PCA e as peças comuns do exportador.

## Conferência contra o R comum (`lm()`, `car`, `effectsize`)

| Dados | Resultado |
|---|---|
| `pinguins`, massa_g por três medidas e a espécie | F(5, 336) = 372,37; R² 0,847. A profundidade do bico passa de -191,64 sozinha a 140,33 com os outros |
| `solha_baltico_2008_t4`, log_cpue_g por quatro variáveis do ambiente | F(4, 174) = 68,77; R² 0,613. Contam o oxigênio e a profundidade; Durbin-Watson 1,59 |
| `abalone_adultos`, peso_carne_g por três medidas | F(3, 2637) = 3421,24; R² 0,796; VIF 17,9 e 18,9; a relação é curva |
| `camarao_vannamei_biometria`, peso_g por comprimento e cefalotórax | F(2, 145) = 1025,79; R² 0,934 |
| `morfometria_barbo`, altura_maxima_corpo por quatro medidas | F(4, 95) = 209,57; R² 0,898; só a distância dorsal-pélvica conta |

**A linha 65 do camarão** é um animal pequeno (4 cm), com medidas plausíveis: não é erro de
digitação que se possa apontar. Sem ela, o cefalotórax vai de -5,67 (p < 0,001) a -2,54 (p = 0,051);
com o HC3, p = 0,093. A causa de fundo é a curva entre peso e comprimento, que a reta não acompanha.

## Fica para depois

Interação e termos quadráticos (sessão 19), modelo misto para dados agrupados e autocorrelação
espacial.
