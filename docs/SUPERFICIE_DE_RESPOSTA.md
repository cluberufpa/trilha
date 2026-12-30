# Superfície de resposta

**Situação em 27/12/2026 (Trilha 0.3.49, ClaRa 0.42.0, sessão 19):** da tela ao Projeto R em
ClaRa, com duas funções novas, `modelar_superficie()` e `grafico_contornos()`. A tela é
`modules/mod_superficie.R`, o tipo e o `analise_id` são `superficie`, e o molde é
`templates/superficie_clara/`. É só o modelo. Um desenho simples de experimento
entra na sessão 23A (ver o fim deste documento); os outros ficam para o projeto de quimiometria.

```r
base |>
  modelar_superficie(resposta                = log_cpue_g,
                     preditores              = c(temperatura_fundo_c, salinidade),
                     avaliar_falta_de_ajuste = FALSE)
```

## As decisões

1. **Função própria.** Em `modelar_resposta()`, os argumentos de referência não serviriam aqui, e a
   falta de ajuste não serviria lá. As perguntas também são outras: a resposta faz curva? Há uma
   combinação melhor?
2. **Só dois preditores numéricos,** que cabem numa figura. Um terceiro "parado num valor" esconderia
   a escolha desse valor. A ClaRa recusa, e explica: um ou mais de dois preditores; categorias; menos
   de três valores diferentes num preditor; menos de 9 linhas; combinações que não separam os seis
   termos; ajuste perfeito.
3. **A escala.** O ajuste é feito com cada preditor de -1 (menor valor) a 1 (maior), o que evita
   erro numérico e torna os coeficientes comparáveis. Os coeficientes saem nas duas escalas; o ponto
   e a figura, na unidade do aluno.
4. **Os testes, em ordem:** a superfície inteira; os três termos de segunda ordem juntos (a curva é
   necessária?); a interação; cada preditor com os seus três termos.
5. **A falta de ajuste só com `avaliar_falta_de_ajuste = TRUE`.** Só o pesquisador sabe se as linhas
   repetidas são outros tanques ou quase a mesma medida. Na solha, com arrastos quase iguais, o erro
   das repetições é pequeno demais, e o teste acusaria qualquer modelo. A tela pergunta, a ClaRa diz
   quantas linhas repetem, e avisa quando há muitos valores diferentes (dados de campo) ou menos de 5
   graus de liberdade nas repetições.
6. **O ponto estacionário** é classificado pelos autovalores, e o resultado diz o que fazer com ele, em
   `resultado$conclusao`:

   | Conclusão | Quando | O texto |
   |---|---|---|
   | `sem_curva` | sem evidência da segunda ordem | um plano basta; não há ponto a relatar |
   | `sela` | autovalores de sinais opostos | não é ótimo |
   | `fora_da_regiao` | máximo ou mínimo fora dos pontos medidos | mostra para que lado medir |
   | `impreciso` | dentro, mas a região de confiança sai dos dados | não dá para dizer onde fica |
   | `maximo`, `minimo` | dentro, e a região de confiança também | relata, com intervalo |

   "Dentro" é dentro do contorno dos pontos medidos, e não da faixa de cada preditor. O intervalo vem da
   região de confiança conjunta de Box e Hunter (1954). `resultado$extremos` dá sempre a menor e a
   maior resposta estimadas onde há dados.
7. **A figura são os contornos,** com os pontos medidos por cima e em branco onde não há dado. O
   losango e a região tracejada só aparecem quando o ponto se relata. É função nova porque as que
   existem põem a resposta num eixo; aqui os dois eixos são preditores.
8. **Pressupostos e influência** são os da múltipla (Tukey, Shapiro-Wilk, Breusch-Pagan e, se pedido,
   Durbin-Watson). `resultado$caminhos` refaz os testes com HC3 e o ajuste sem a linha de maior distância
   de Cook; o texto avisa quando a conclusão muda.
9. **A leitura.** Um coeficiente não se lê sozinho; a previsão só vale onde há pontos; dados de campo
   descrevem, não otimizam; num experimento, o ótimo ainda se confirma com um novo ensaio.
10. **O que se reaproveitou:** na ClaRa, os trechos de pressupostos, influência e tabelas da múltipla
    agora servem às duas; na Trilha, `clara_tela.R`, a leitura dos rótulos e as peças comuns do
    exportador. A tela da múltipla e a da polinomial apontam para esta.

## Conferência contra o R comum (`lm()`, `anova()`) e o pacote `rsm`

| Dados | Curva | Ponto |
|---|---|---|
| `artemia_eclosao`, luz e temperatura | F(3, 12) = 26,12; R² 0,779 para 0,971 | máximo em 23,8 h e 26,2 °C, impreciso |
| `solha_baltico_2008_t4`, temperatura e salinidade | F(3, 173) = 22,96; R² 0,426 para 0,590 | sela em 12,95 °C e 10,18 |
| `solha_baltico_2008_t4`, oxigênio e profundidade | F(3, 173) = 5,41; R² 0,602 para 0,637 | máximo fora dos dados, em 10,73 mg/l; sem a linha 158, vira sela |
| `camarao_vannamei_biometria`, comprimento e cefalotórax | F(3, 142) = 21,07; R² 0,934 para 0,954 | sela; falta de ajuste F(121, 21) = 0,84, p 0,729 |
| `truta_riacho_crescimento`, ração e massa inicial | F(3, 63) = 1,30, p 0,281 | não se relata: um plano basta |

O `rsm` serviu só para conferir e não é dependência.

**A linha 65 do camarão** (4 cm) ainda pesa, mas já não muda a conclusão: sem ela, a segunda ordem vai de
F(3, 142) = 21,07 a F(3, 141) = 7,18 (p < 0,001), e o R² parcial, de 0,308 a 0,133. A linha de maior
distância de Cook agora é a 112. Era a curva que faltava ao modelo de retas.

**Na truta,** os peixes vivem em tanques e a temperatura muda com a ração: as linhas não são
independentes. Serve para mostrar a curva desnecessária, e não para concluir sobre a ração.

## O conjunto novo: `artemia_eclosao` (D65)

Aprovado pelo professor em 27/12/2026, para a ClaRa e como candidato a exemplo do livro. Vem da Tabela 3 de Arun
et al. (2017), *Scientific Reports* 7:40394, https://doi.org/10.1038/srep40394, CC BY 4.0. São 18 ensaios, em
formato *tidy* e só com as colunas do estudo: ensaio, luz, temperatura, salinidade e eclosão.

- Luz e temperatura fazem curva: F(3, 12) = 26,12, p < 0,001; R² de 0,779 para 0,971; sem interação (p 0,890).
- O máximo cai em 23,8 h e 26,2 °C, mas a sua região de confiança sai dos dados: `"impreciso"`.
- Cada fotoperíodo teve um só conjunto de aquários: o p da luz é otimista.
- As seis repetições do centro ficaram no mesmo aquário: `avaliar_falta_de_ajuste = FALSE`.

## O que ficou sem exemplo

Nenhum conjunto da ClaRa tem um máximo a relatar com intervalo. Esse caso só é testado com dados
**simulados**, assim declarados nos testes. Um segundo conjunto aberto fica como reserva, fora da ClaRa: o
crescimento da alga *Protoceratium reticulatum* por temperatura e salinidade (Zenodo,
https://zenodo.org/records/22286950, CC BY 4.0). No dia 21 (n 71), F(3, 65) = 6,98, e o máximo também é impreciso.

## O planejamento: um desenho simples (sessão 23A)

Pedido do professor em 28/12/2026: a V1 deve ter um planejamento experimental para superfície de resposta, só um,
e simples. Os candidatos eram estes, com dois fatores numéricos:

| Desenho | Unidades | Níveis por fator | GL do erro entre repetições | Erro padrão médio da previsão |
|---|---|---|---|---|
| Fatorial 3 × 3, 2 repetições | 18 | 3 | 9 | 0,48 σ |
| Fatorial 3 × 3, 3 repetições | 27 | 3 | 18 | 0,39 σ |
| Composto central nas faces, 5 centros | 13 | 3 | 4 | 0,54 σ |

O erro padrão é a média na região medida, com σ igual ao desvio padrão entre unidades. O Box-Behnken pede três
fatores, e a `modelar_superficie()` aceita dois.

**Decidido pelo professor em 28/12/2026: o fatorial 3 × 3 com repetições, sem o composto central.** O aluno já conhece o fatorial; a Trilha
já sorteia um; todas as combinações têm repetições, e a falta de ajuste se testa bem. O composto central gasta
menos unidades, mas quase todo o erro vem do ponto central, com só 4 graus de liberdade.

O que se combinou para a sessão:

1. Um desenho novo no planejamento, sobre o sorteio do fatorial (`gerar_delineamento_fatorial()`): para cada
   fator, o menor e o maior valor; o do meio sai sozinho. Nome, unidade e repetições, 2 ou mais.
2. O croqui, a planilha de campo e a ficha, como nos outros. Na planilha, os níveis são números, e não A1, A2.
3. Os textos: escolher a faixa de modo que o ótimo esperado fique no meio; cada repetição é outra unidade
   (outro tanque), sorteada, e não outra medida do mesmo tanque, como as repetições do centro na artêmia;
   o ótimo se confirma com um novo ensaio.
4. A indicação da análise: "Superfície de Resposta", com a falta de ajuste marcada. A ficha não precisa chegar à
   análise, como nos outros planejamentos.
5. O teste: uma planilha sorteada, com resposta simulada e declarada assim, passa pela `modelar_superficie()`.

**Como ficou (28/12/2026, Trilha 0.3.55):** a tela "Fatorial 3 × 3 (Superfície)", em Planejando sua Pesquisa. O que é
próprio dela está em `modules/planejamento_superficie.R`; o resto é o módulo comum dos experimentos.

- Os valores do croqui e do Word levam vírgula decimal; na planilha, as colunas dos fatores são números.
- No croqui, a cor escurece do menor ao maior valor do primeiro fator, e o contorno mostra o segundo.
- O quadro previsto separa os 9r − 1 graus de liberdade em 5 do modelo, 3 da falta de ajuste e 9(r − 1) do erro entre
  repetições. O texto da metodologia fala em superfície e falta de ajuste, e não em comparação de médias.
- Não há "Avaliações no tempo" na configuração: a análise ajusta uma superfície por vez. Medir vários peixes por tanque
  é possível, e a tela manda tirar a média do tanque antes da análise, porque a `modelar_superficie()` não tem `unidade`.
- `test_planejamento_superficie.R` simula uma resposta com ótimo em 25 °C e 35 % de proteína: a análise devolve um máximo
  nesse lugar, e a falta de ajuste só acusa quando uma combinação é tirada da superfície.

## A superfície em 3D (feita em 29/12/2026: ClaRa 0.47.0, Trilha 1.1.0)

**O que ficou:** `grafico_superficie(giro = , altura = )`, na ClaRa, abaixo dos contornos na tela e no `analise.R`, fora do Word.
O professor aceitava o `plot3D`, se o `persp()` não chegasse lá; chegou, e não entrou pacote novo. A função devolve uma figura
que se desenha ao ser impressa, e `salvar_figuras()` a grava. O ângulo não faz parte da análise: mudá-lo não pede nova execução.
Os pontos ficam sempre à vista, até os de trás da superfície. O que vem abaixo é a proposta que levou a isso.

Adiada em 28/12/2026, por decisão do professor: ela se faz quando ele revisar a superfície de resposta e
trouxer o seu script, que será adaptado a esta proposta. **Pedir o script a ele antes de começar.** Nada disto
está na ClaRa nem na Trilha.

Os contornos continuam a figura principal; a 3D é a segunda. Ela mostra a forma de imediato (o morro, a sela),
mas é ruim para ler valores, e uma parte pode esconder a outra.

1. Função própria na ClaRa, `grafico_superficie()`, com as cores dos contornos e a superfície só onde há dados.
2. O ângulo vai escrito na chamada (o giro e a altura), e o aluno pode testar vários.
3. **Na tela da Trilha, o ângulo se digita, e a figura muda na hora,** sem executar a análise de novo. O ângulo
   escolhido é o que vai escrito no `analise.R`. Ver com o professor o que mais fica melhor na tela.
4. `persp()`, do R básico, sem pacote novo; não aceita ajustes com `+`. Rever, se o script usar outro caminho.
5. Na tela e no `analise.R`, mas fora do Word, que fica com os contornos.

O protótipo está em `docs/prototipos/superficie_3d.R`, com a artêmia, a solha e o camarão. Falta nele: tirar o
serrilhado das bordas, pôr a vírgula decimal nos eixos e mostrar os pontos medidos. No camarão, em que as duas
medidas andam juntas, sobra só uma tira estreita.

**O conjunto que o professor procura,** para mostrar um ótimo que se possa relatar:

- dois fatores numéricos cruzados, com 3 ou mais níveis cada (melhor 4 ou 5);
- o ótimo no meio da faixa, com queda clara dos dois lados;
- repetições em unidades separadas (tanques, frascos), linha a linha, e não só médias;
- licença que permita redistribuir, como CC BY ou CC0.

Do script dele, ver também o que aproveitar na interpretação, e se os dados servem de exemplo.

### O script do professor (recebido em 29/12/2026)

`RSM_df_2_8.R`, com `df.2.8.csv`, na pasta DOE_RSM do professor. Roda no R 4.6.2 e refaz as figuras dele. O ajuste é
o da `modelar_superficie()`: R² = 0,980 e máximo de 82,47 em x1 = 0,56 e x2 = -0,01.

**Aproveitar:** os contornos no chão da caixa, os pontos medidos, a barra de cores, a malha fina e a vista mais lateral.

**Mudar ao adaptar:**

- desenhar só onde há dados. O script preenche os cantos: em (-1,41; -1,41) a superfície cai a 16,4, e a menor medida é 43;
- pôr a seta e o texto do máximo só quando `resultado$conclusao` permitir. Nestes dados a ClaRa diz `"impreciso"`: a região de
  confiança do ponto sai da faixa medida;
- usar o ponto calculado (0,56), e não o maior da grade (0,57);
- pôr textos em português, vírgula decimal e as cores dos contornos.

**Decidido em 29/12/2026:** `persp()`, sem pacote novo, porque a figura ficou equivalente à do `plot3D`.

**Os dados não servem de exemplo principal:** 12 ensaios de um composto central, com fatores codificados e sem contexto de
pesca. Falta saber a fonte e a licença. A procura de um conjunto com ótimo a relatar continua.
