# PCoA e NMDS: o mapa das distâncias

**Situação em 27/12/2026 (Trilha 0.3.46, ClaRa 0.39.0, sessão 17):** da tela ao Projeto R em ClaRa,
com `explorar_semelhancas(metodo = "pcoa")` e `metodo = "nmds"`, sem função nova. A tela é
`modules/mod_escalonamentos.R`, o tipo e o `analise_id` são `escalonamento`, e o molde é
`templates/escalonamentos_clara/`. O teste dos grupos com as mesmas distâncias está em
`PERMANOVA.md`.

## As decisões

1. **Onde entram.** A pergunta é a da PCA e dos agrupamentos (que observações se parecem?). Por isso
   são dois valores de `metodo`. `distancia`, `dimensoes` e `padronizar` ou `transformar` vão sempre
   escritos.
2. **Quatro distâncias,** e cada uma pede uma escolha só:
   - *euclidiana* e *Manhattan*, para medidas: `padronizar = TRUE` ou `FALSE`;
   - *Bray-Curtis*, para abundâncias: `transformar = "raiz"` ou `"nenhuma"`. A raiz faz a espécie
     muito abundante pesar menos. Padronizar é recusado, porque criaria valores negativos;
   - *Jaccard*, só pela presença: nada a escolher.

   São recusados, com o que fazer: valores negativos na Bray-Curtis e na Jaccard, linhas só com zeros
   (a distância entre duas não existe) e, na Jaccard, variáveis presentes em todas as linhas.
3. **PCoA ou NMDS.** Na dúvida, a PCoA: procura manter as próprias distâncias, dá sempre a mesma
   resposta, e cada eixo diz quanto mostra. O NMDS mantém só a ordem; ajuda quando os primeiros
   eixos da PCoA mostram pouco. `resultado$caminhos` traz os dois, com a concordância entre os mapas
   (Procrustes).
   - *PCoA:* com a euclidiana, é a PCA, e o texto diz isso. As porcentagens são sobre os autovalores
     positivos, e os negativos são relatados, com aviso quando são altos.
   - *NMDS:* de 20 a 50 tentativas, com semente fixa. Stress até 0,05, muito bom; até 0,1, bom; até
     0,2, visão geral; acima, o mapa engana. A tela avisa quando a melhor solução não se repete e
     quando o stress sai perto de zero: aí o mapa pode ser degenerado, e a PCoA é mais segura.
4. **A figura** é `grafico_semelhancas()`, na mesma escala nos dois eixos. O grupo só dá cor, e
   `contorno = TRUE` cerca os seus pontos: é a volta deles (envoltória), e não uma elipse de confiança.
   As espécies entram como setas, as mais bem representadas primeiro. O diagrama de Shepard sai de
   `grafico_residuos()` e fica na tela e no roteiro.
5. **Uma tela para os dois,** porque comparar os mapas faz parte da resposta. A lista das variáveis e
   a distância estão em `modules/escolhas_distancia.R`, comum a esta tela, à da PERMANOVA e aos
   agrupamentos. Com 78 colunas de espécies, "Marcar só as que começam com" marca todas de uma vez, e
   a chamada sai `variaveis = starts_with("n_")`.
6. **A primeira sugestão da tela:** oito ou mais colunas de mesmo começo, sem negativos e com mais de
   20% de zeros, parecem abundâncias, e a tela abre com a Bray-Curtis. O resto abre com a euclidiana.
7. **No agrupamento hierárquico** entram as mesmas distâncias, sem a ligação de Ward, e o mapa dele
   passa a ser o da PCoA. O k-means continua só com a euclidiana.

## Conferência contra o R comum (`cmdscale()`, `metaMDS()` com `set.seed(1)`)

| Dados | Distância | PCoA 1 e 2 (%) | Stress (2 dimensões) |
|---|---|---|---|
| `enobieta_baci`, 135 amostras, 78 táxons | Bray-Curtis, raiz | 16,6 e 10,2 | 0,194 |
| a média por local e campanha (27) | Bray-Curtis, raiz | 28,8 e 15,8 | 0,104 |
| a mesma média | Jaccard | 23,3 e 18,0 | 0,000 (degenerado) |
| a média por local (11) | Bray-Curtis, raiz | 43,1 e 18,6 | 0,046 |
| `truta_acidos_graxos`, 27 ácidos (21) | Bray-Curtis | 67,5 e 13,4 | 0,044 |
| `pinguins`, 4 medidas (342) | euclidiana, padronizada | 68,8 e 19,3 | 0,085 |
| `morfometria_barbo`, 10 medidas (100) | euclidiana, padronizada | 54,3 e 17,0 | 0,133 |

**Para a aula:** os rios com a Jaccard. O stress é zero, e o mapa não presta: uma amostra quase vazia
(a linha 13) junta todas as outras.

**Limites:** várias linhas do mesmo local viram pontos separados, e o texto lembra que não são
independentes. Para um ponto por amostra, resuma antes, numa base derivada.
