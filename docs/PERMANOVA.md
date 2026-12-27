# PERMANOVA: os grupos diferem no conjunto das variáveis?

**Situação em 27/12/2026 (Trilha 0.3.47, ClaRa 0.40.0, sessão 17):** da tela ao Projeto R em ClaRa,
com `comparar_perfis(variaveis = , grupos = )`. A tela é `modules/mod_permanova.R`, o
tipo e o `analise_id` são `permanova`, e o molde é `templates/permanova_clara/`. As distâncias são as
de `ESCALONAMENTOS.md`.

## As decisões

1. **Onde entra.** É a ANOVA de um fator com muitas respostas. Nasceu dentro de
   `comparar_medias()`, que chegou a 31 argumentos; por decisão do professor, ganhou função
   própria, `comparar_perfis()`, na ClaRa 0.40.0. `distancia`, `permutacoes` e `semente`
   vão sempre escritos.
2. **O que se pode permutar.** Só o que é independente. A tela pergunta "Quem é independente (a
   réplica)?":
   - com uma coluna escolhida, cada unidade entra com a **média** das suas subamostras, tirada antes da
     raiz, e o sorteio é das unidades;
   - se a escolha ficou em "cada linha" e uma coluna se repete sempre dentro do mesmo grupo, a tela
     avisa que ela parece ser a réplica;
   - a unidade que aparece em mais de um grupo é recusada: são medidas repetidas ou blocos, que pedem
     outro sorteio.

   A conta errada, com cada linha como réplica, aparece na tela e no roteiro, e nunca no Word.
3. **Junto da dispersão.** A PERMANOVA também reage a grupos que se espalham de modo diferente. O
   `betadisper()` sai sempre ao lado, e `resultado$conclusao` junta os dois:

   | PERMANOVA | Dispersão | O que se conclui |
   |---|---|---|
   | p < 0,05 | não | diferença de posição: a composição média muda |
   | p < 0,05 | p < 0,05 | posição, espalhamento ou os dois: olhar o mapa |
   | não | p < 0,05 | só o espalhamento difere |
   | não | não | sem evidência de diferença |

   Quando os dois dão significativo, o texto ajuda com duas contas: se os grupos têm tamanhos
   parecidos (a PERMANOVA aguenta bem espalhamentos diferentes) e que parte das observações está mais
   perto do centro do seu grupo que do de outro.
4. **Os pares** são uma PERMANOVA para cada um, com o p corrigido por Holm, Bonferroni ou
   Benjamini-Hochberg e letras. A aba traz também o **menor p possível**: com 3 contra 3 há 10 divisões,
   e o p não desce de 0,1. Nesses casos, o texto diz que vale o teste geral.
5. **Um fator só na V1.** Para dois, junta-se a combinação numa coluna. A interação, os blocos e as
   medidas repetidas mudam o que se sorteia e ficam para a 1.1.
6. **O que ela não diz:** qual variável muda. O texto lista as três que mais acompanham os grupos, com
   a parte da variação entre eles, e avisa que isso não é um teste.
7. **As figuras.** O mapa (PCoA), com o nome no centro de cada grupo, vai ao Word. O espalhamento, por
   `grafico_boxplot()`, fica na tela e no roteiro. O tamanho do efeito é o R² e o ω².

## Conferência contra o R comum (`adonis2()` e `betadisper()`, 999 permutações, `set.seed(1)`)

| Dados | F | R² | p | p da dispersão | Conclusão |
|---|---|---|---|---|---|
| `enobieta_baci`, 11 locais, por condição | 3,52 | 0,468 | 0,002 | 0,981 | posição |
| as 135 linhas como réplicas (errado) | 7,55 | 0,103 | 0,001 | 0,001 | – |
| `truta_acidos_graxos`, 7 dietas | 17,45 | 0,882 | 0,001 | 0,371 | posição; os pares não têm como dar significativo |
| `pinguins`, 3 espécies | 412,71 | 0,709 | 0,001 | 0,929 | posição |
| `morfometria_barbo`, 5 populações | 14,81 | 0,384 | 0,001 | 0,044 | posição, espalhamento ou os dois |
| `qfasa_presas`, 11 espécies | 224,33 | 0,885 | 0,001 | 0,001 | posição, espalhamento ou os dois |

**Para a aula:** os rios. Com cada amostra como réplica, até a dispersão dá significativa; com os 11
locais, sobra a diferença de posição, e os pares não têm réplicas para decidir.
