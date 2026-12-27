# Agrupamento hierárquico

**Situação em 26/12/2026 (Trilha 0.3.44, ClaRa 0.37.0):** da tela ao Projeto R em ClaRa, com
`explorar_semelhancas(metodo = "hierarquico")`. A tela é `modules/mod_hca.R`, o tipo e o
`analise_id` são `hca`, e o molde é `templates/agrupamentos_clara/`.

## As decisões

1. **Quatro escolhas sempre escritas,** sem padrão: `padronizar`, `distancia`, `ligacao` e
   `numero_grupos`. O argumento é `numero_grupos`, e não `grupos`, porque `grupos` é o nome de uma
   coluna nos outros verbos. Com 1, a árvore fica sem corte.
2. **Duas distâncias e três ligações.** Euclidiana e Manhattan; Ward, média e completa. As outras
   ficaram de fora por motivo próprio:
   - a *ligação simples* encadeia as observações: isola uma ou duas e junta o resto;
   - a *Ward* mede variância, e só vale com a euclidiana. Com a de Manhattan, ela sai da lista;
   - a *Jaccard*, que a tela antiga oferecia, e a *Bray-Curtis* são de presença e abundância de
     espécies. Vão para a sessão 17, junto do NMDS.
3. **Quantos grupos.** O método sempre forma grupos, mesmo quando não há nenhum. O automático
   calcula a silhueta média de 2 a 8 grupos e compara a maior com a de 100 nuvens sorteadas, com
   as mesmas correlações e sem grupo. Só corta se ela passar do percentil 95 das nuvens **e** de
   0,25; senão, deixa a árvore sem corte e diz por quê. O número vai escrito no projeto
   (`numero_grupos_usado`). Sortear cada coluna por si não serviria: desfaria as correlações, e
   medidas do corpo, que crescem juntas, pareceriam sempre ter grupos.
   *Limite conhecido:* dados muito assimétricos, sem grupos, ainda podem passar da nuvem.
4. **As figuras.** O dendrograma é a principal e pediu uma função nova, `grafico_dendrograma()`, a
   sexta, aprovada pelo professor em 26/12/2026: nenhum gráfico da ClaRa desenhava uma árvore. O
   mapa da PCA com as cores dos grupos sai de `grafico_dispersao()`, na tela e no roteiro. Para o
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
     linhas, que levam uns 10 s; no automático, a conta roda duas vezes.
   - *Observação isolada:* o grupo de uma só é apontado pela linha da base.
   - *Tamanho:* se todas as medidas crescem juntas, o texto avisa que os grupos tendem a ser
     pequenos e grandes, e ensina a tirar o tamanho (logaritmo menos a média da linha).
8. **Pronto para o k-means.** Na receita da ClaRa, só o trecho da árvore é próprio do hierárquico;
   silhueta, nuvens, perfil, grupo conhecido e mapa partem dos grupos formados.

## Conferência contra o R comum (`dist()`, `hclust()`, `cluster::silhouette()`)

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

## Registros antigos

`trilha_hca()`, do projeto com várias análises, agora usa a ClaRa. Um registro antigo, com os nomes
do R (`euclidean`, `ward.D2`), ainda roda. Se usava a ligação simples ou a Jaccard, a mensagem pede
para refazer a análise na tela.
