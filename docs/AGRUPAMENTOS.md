# Agrupamentos: hierárquico e k-means

## Hierárquico (sessão 15)

**Situação em 26/12/2026 (Trilha 0.3.44, ClaRa 0.37.0):** da tela ao Projeto R em ClaRa, com
`formar_grupos(metodo = "hierarquico")` (até a ClaRa 0.39.0, `explorar_semelhancas()`). A tela é `modules/mod_agrupamentos.R`
(até a 0.3.44, `mod_hca.R`), o tipo e o
`analise_id` são `hca`, e o molde é `templates/agrupamentos_clara/`.

### As decisões

1. **Quatro escolhas sempre escritas,** sem padrão: `padronizar`, `distancia`, `ligacao` e
   `numero_grupos`. O argumento é `numero_grupos`, e não `grupos`, porque `grupos` é o nome de uma
   coluna nos outros verbos. Com 1, a árvore fica sem corte.
2. **Duas distâncias e três ligações.** Euclidiana e Manhattan; Ward, média e completa. As outras
   ficaram de fora por motivo próprio:
   - a *ligação simples* encadeia as observações: isola uma ou duas e junta o resto;
   - a *Ward* mede variância, e só vale com a euclidiana. Com a de Manhattan, ela sai da lista;
   - a *Jaccard* e a *Bray-Curtis*, de presença e abundância de espécies, entraram na sessão 17, sem
     a Ward. As regras estão em `ESCALONAMENTOS.md`.
3. **Quantos grupos.** O método sempre forma grupos, mesmo quando não há nenhum. O automático
   calcula a silhueta média de 2 a 8 grupos e compara a maior com a de 100 nuvens sorteadas, com
   as mesmas correlações e sem grupo. Só corta se ela passar do percentil 95 das nuvens **e** de
   0,25; senão, deixa a árvore sem corte e diz por quê. O número vai escrito no projeto
   (`numero_grupos_usado`). Sortear cada coluna por si não serviria: desfaria as correlações, e
   medidas do corpo, que crescem juntas, pareceriam sempre ter grupos.
   *Limite conhecido:* dados muito assimétricos, sem grupos, ainda podem passar da nuvem.
4. **As figuras.** O dendrograma é a principal e pediu uma função nova, `grafico_dendrograma()`, a
   sexta, aprovada pelo professor em 26/12/2026: nenhum gráfico da ClaRa desenhava uma árvore. O
   mapa da PCA com as cores dos grupos sai de `grafico_semelhancas()`, na tela e no roteiro. Para o
   Word vão o dendrograma e a tabela do perfil dos grupos.
5. **O grupo conhecido** (espécie, população) entra em `grupo_conhecido = `, fora da conta: uma
   faixa sob a árvore, a tabela cruzada e o índice de Rand ajustado, sem valor de p.
6. **Sem ANOVA nas variáveis que formaram os grupos.** Os grupos foram feitos para diferir nelas,
   e o p sairia baixo mesmo numa nuvem sem grupos. A tabela traz a separação (a parte da variação
   que está entre os grupos), dita como descrição. Um teste pede uma variável de fora da conta.
7. **Casos difíceis:**
   - *Faltantes:* só entram as linhas completas; o texto diz quantas saíram.
   - *Muitas linhas:* os nomes vão até 80 pontas; acima disso, vale o desenho dos ramos. O caminho
     para um dendrograma com nomes é resumir antes, uma linha por espécie. O limite é de 3.000
     linhas, que levam uns 10 s; no automático, a conta só se repete quando não há grupos.
   - *Observação isolada:* o grupo de uma só é apontado pela linha da base.
   - *Tamanho:* se todas as medidas crescem juntas, o texto avisa que os grupos tendem a ser
     pequenos e grandes, e ensina a tirar o tamanho (logaritmo menos a média da linha).
8. **Pronto para o k-means.** Na receita da ClaRa, só o trecho da árvore é próprio do hierárquico;
   silhueta, nuvens, perfil, grupo conhecido e mapa partem dos grupos formados.

### Conferência contra o R comum (`dist()`, `hclust()`, `cluster::silhouette()`)

Ward, distância euclidiana, variáveis padronizadas. "Nuvem" é o limite do percentil 95.

| Dados | Maior silhueta (grupos) | Nuvem | O automático | Contra o grupo conhecido (Rand) |
|---|---|---|---|---|
| `qfasa_presas`, 67 ácidos graxos (302) | 0,35 (8) | 0,11 | corta em 8 | 0,89 com 11 grupos |
| `peixes_morfometria_multivariada`, 35 medidas (299) | 0,61 (3) | 0,33 | corta em 3 | 0,62 |
| `truta_acidos_graxos`, 27 ácidos (21) | 0,43 (2) | 0,35 | corta em 2 | 0,75 com 7 grupos |
| `crabs_morfometria`, 5 medidas (200) | 0,52 (2) | 0,54 | não corta | 0,01 com o sexo |
| os mesmos, sem o tamanho | 0,43 (4) | 0,29 | corta em 4 | 0,75 com sexo e forma |
| `morfometria_barbo`, 10 medidas (100) | 0,27 (2) | 0,32 | não corta | 0,20 |
| `lago_vitoria`, 13 variáveis (217) | 0,26 (3) | 0,16 | corta em 3 | 0,00 com a estação |

**Para a aula:** os caranguejos. A silhueta de 0,52 parece boa, mas uma nuvem só chegaria a 0,54:
os dois grupos são o tamanho. Tirado o tamanho, aparecem quatro, que são sexo e forma.

**O que fica por justificar:** no Lago Vitória, as leituras repetem locais e profundidades, e a
silhueta passa por pouco dos 0,25.

## K-means (sessão 16)

**Situação em 27/12/2026 (Trilha 0.3.45, ClaRa 0.38.0):** da tela ao Projeto R em ClaRa, com
`formar_grupos(metodo = "kmeans")`. O tipo e o `analise_id` são `kmeans`, e
o molde é `templates/kmeans_clara/`.

1. **Duas escolhas sempre escritas:** `padronizar` e `numero_grupos`. O centro de um grupo é uma
   média, e a média só combina com a distância euclidiana: `distancia` e `ligacao` são recusadas,
   com essa explicação. Com `numero_grupos = 1`, ninguém é dividido.
2. **Os centros sorteados.** São 50 começos (`nstart = 50`), com semente fixa. Nos sete conjuntos
   conferidos, a solução ficou no máximo 0,26% acima da melhor de 1.000 começos.
   `resultado$comecos` refaz 50 rodadas de um começo só: nos três peixes, 28 param numa solução
   pior, com até 2,5 vezes a variação dentro dos grupos. O texto e "O que conferir" trazem a conta.
3. **Quantos grupos.** A regra do hierárquico, com as nuvens também agrupadas pelo k-means. O
   cotovelo entra só como leitura, em duas colunas de "Quantos grupos" (a variação entre os grupos e
   o ganho): ele não decide, porque também aparece numa nuvem sem grupos. **Sem grupos claros**, a
   resposta é 1: o mapa sai sem cores, o texto diz por quê, e isso também vai para o projeto.
4. **A figura principal** é o mapa da PCA, por `grafico_semelhancas()`. Os centros cabem: são o número
   do grupo, no lugar do centro. A legenda diz quantas observações cada um tem.
5. **K-means ou hierárquico?** O k-means serve a muitas observações e a grupos sem hierarquia; o
   hierárquico, a poucas, ou para ver grupos dentro de grupos. `resultado$caminhos` compara a divisão
   com a do Ward e com a outra escala, pelo índice de Rand ajustado.
6. **O que ele supõe:** grupos arredondados, de tamanho e espalhamento parecidos. "O que conferir"
   mede as três coisas, e a tela avisa quando os grupos são compridos (3 vezes a largura ou mais).
7. **Duas entradas no menu, um módulo só.** `modules/mod_agrupamentos.R` serve às duas telas pelo
   argumento `metodo`, e o exportador também é um só (`exportacao_hca_clara_*`, que lê o tipo).
8. **Casos difíceis:** só entram linhas completas; a observação a 5 ou mais vezes a distância
   mediana do centro é apontada pela linha da base; o aviso do tamanho é o do hierárquico. Os
   grupos são numerados pela posição na primeira componente, e o número não muda entre rodadas.

**Tempo do automático:** a tela parte do número de maior silhueta e só repete a conta se a ClaRa
discordar dele, o que acontece quando não há grupos. Os três peixes levam uns 8 s, e as presas, 12 s.
O hierárquico ganhou o mesmo atalho.

### Conferência contra o R comum (`kmeans()` com `nstart = 50` e `set.seed(1)`)

Variáveis padronizadas. "Nuvem" é o percentil 95 de 100 nuvens. "Piores" são as rodadas de um começo
só que param numa solução pior.

| Dados | Maior silhueta (grupos) | Nuvem | O automático | Piores | Contra o grupo conhecido (Rand) | Contra o Ward |
|---|---|---|---|---|---|---|
| `qfasa_presas` | 0,35 (8) | 0,13 | divide em 8 | 94% | 0,84 com 11 grupos | 0,89 |
| `peixes_morfometria_multivariada` | 0,62 (3) | 0,35 | divide em 3 | 56% | 0,60 | 0,83 |
| `truta_acidos_graxos` | 0,43 (2) | 0,34 | divide em 2 | 40% | 0,75 com 7 grupos | 1,00 |
| `crabs_morfometria` | 0,52 (2) | 0,54 | não divide | 40% | 0,00 com o sexo | 0,94 |
| os mesmos, sem o tamanho | 0,44 (4) | 0,31 | divide em 4 | 10% | 0,73 com sexo e forma | 0,84 |
| `morfometria_barbo` | 0,31 (2) | 0,33 | não divide | 0% | 0,14 | 0,57 |
| `lago_vitoria` | 0,27 (3) | 0,18 | divide em 3 | 34% | -0,01 com a estação | 0,87 |

**Para a aula:** os três peixes. Duas espécies formam uma faixa comprida no mapa, e o k-means a corta
ao meio, no tamanho, em vez de separar as espécies: o Rand fica em 0,60, com silhueta boa (0,62).

## Registros antigos

`trilha_hca()`, do projeto com várias análises, agora usa a ClaRa. Um registro antigo, com os nomes
do R (`euclidean`, `ward.D2`), ainda roda. Se usava a ligação simples ou a Jaccard, a mensagem pede
para refazer a análise na tela.
