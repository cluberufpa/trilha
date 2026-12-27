# PCA: análise de componentes principais

**Situação em 26/12/2026 (Trilha 0.3.43, ClaRa 0.36.0):** da tela ao Projeto R em ClaRa, com
`explorar_semelhancas(metodo = "pca")`. A tela é `modules/mod_pca.R`, o tipo e o `analise_id`
são `pca`, e o molde é `templates/pca_clara/`.

## As decisões

1. **A quinta e última função nova.** Os verbos da ClaRa perguntam por uma resposta: ela difere,
   depende ou varia? A PCA não tem resposta; pergunta que observações se parecem e que variáveis
   as separam. A mesma pergunta serve aos agrupamentos, ao k-means e ao NMDS, que devem entrar
   pelo argumento `metodo = `, e não por outra função.
2. **Três escolhas sempre escritas,** sem padrão: `metodo`, `padronizar` (`TRUE` é a correlação;
   `FALSE`, a covariância) e `componentes`. `resultado$caminhos` faz a PCA das duas formas, para
   mostrar o que a padronização muda.
3. **Quantas componentes.** Na tela, o automático segue a análise paralela (500 repetições,
   percentil 95; no mínimo uma), e o número fica em `componentes_usadas` e vai escrito no
   projeto. A regra do autovalor maior que 1 aparece só para comparar, porque costuma ficar com
   mais. Não há regra de porcentagem acumulada: o corte seria arbitrário. "Eu escolho" existe
   porque a componente pequena pode ser a que interessa, como nos caranguejos.
4. **Uma função por figura, e nenhuma nova.** A principal é o mapa, `grafico_dispersao()`, com as
   observações e as setas das variáveis (`eixos = `, `setas = `). A variação explicada sai de
   `grafico_proporcoes()`. As cargas ficam em tabela, `exibir_resumo()`.
5. **O grupo só dá cor** (`colorir_por = `): não entra na conta, e não há elipse, porcentagem
   explicada pelo grupo nem teste.
6. **Das oito abas ficaram cinco:** Resultado, Mapa, Variação explicada, O que conferir e Script.
   Saíram as variáveis e os indivíduos suplementares, a imputação (missMDA), o círculo de
   correlações, as contribuições em gráfico (estão em `resultado$cargas`) e a descrição das
   dimensões. Com isso, FactoMineR, factoextra, missMDA e ggcorrplot deixaram as dependências.
   Para o Word vão a tabela das cargas, com a variação explicada, e o mapa.
7. **Casos difíceis:**
   - *Faltantes:* só entram as linhas completas; o texto diz quantas saíram e por qual variável.
   - *Mais variáveis que linhas:* a conta roda, e o texto avisa que as cargas podem mudar muito.
   - *Composição* (soma quase fixa): o texto manda ler as cargas como trocas entre partes e cita
     a PCA dos logaritmos centrados (clr), que não está na tela.
   - *Tamanho:* se todas as variáveis crescem com a CP1, o texto a chama de eixo geral e manda
     olhar a forma nas componentes seguintes.
8. **Quando a PCA não é o caso.** A ajuda da tela indica: comparar grupos pede comparação de
   médias ou medianas; prever, regressão; duas variáveis, correlação. Contagens de muitas
   espécies pedem a PCoA ou o NMDS, com a distância de Bray-Curtis (`ESCALONAMENTOS.md`).

## Conferência contra o R comum (`prcomp()`)

| Dados | CP1, CP2 (%) | Paralela | Autovalor > 1 |
|---|---|---|---|
| `crabs_morfometria`, 5 medidas (200) | 95,8 e 3,0 | 1 | 1 |
| `peixes_morfometria_multivariada`, 35 medidas (299) | 58,6 e 37,3 | 2 | 2 |
| `morfometria_barbo`, 10 medidas (100) | 54,3 e 17,0 | 2 | 3 |
| `truta_acidos_graxos`, 27 ácidos graxos (21) | 46,5 e 21,7 | 2 | 5 |
| `lago_vitoria`, 13 variáveis (217), correlação | 27,9 e 17,7 | 4 | 4 |
| `lago_vitoria`, covariância | 51,8 e 18,7 (amônio: 87% da CP1) | – | – |

**Caranguejos:** as duas regras ficam só com a CP1, que é o tamanho. O sexo aparece na CP2 e a
forma, na CP3, com 3,0% e 0,9% da variação. É o exemplo para a aula: escolher 3 componentes e
pôr a CP2 e a CP3 nos eixos.

**O que fica por justificar:** no Lago Vitória, as leituras repetem locais e profundidades. A PCA
descreve, mas os pontos do mapa não são independentes.

## Figuras

Nomes compridos de coluna se amontoam no mapa quando várias setas apontam para o mesmo lado
(no barbo, dez nomes). A caixa "Nomes das variáveis" da tela troca o nome da coluna por um
curto, e o número de setas pode ser reduzido.

## Registros antigos

`trilha_pca()`, do projeto com várias análises, agora usa a ClaRa. Um registro antigo, sem
`componentes_usadas`, segue a análise paralela.
