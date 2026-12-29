# Tendência no tempo

**Situação em 28/12/2026 (Trilha 0.3.57, ClaRa 0.44.0, sessão 23C):** da tela ao Projeto R em ClaRa, com uma função nova,
`modelar_tendencia()`. A tela é `modules/mod_tendencia.R`, em Regressões Lineares e MLG; o tipo e o `analise_id` são
`tendencia`, e o molde é `templates/tendencia_clara/`. É para um ou poucos pontos medidos em muitas ocasiões seguidas, o
desenho do Monitoramento.

```r
base |>
  modelar_tendencia(resposta = cpue, data = data, pontos = embarcacao, mudanca = "porcentagem")
```

A pergunta é uma só: descontada a época do ano, a resposta aumenta ou diminui ao longo do tempo, e quanto por ano?

## As decisões

1. **Função própria.** `relacionar_variaveis()` não sabe de meses nem de autocorrelação, e trataria cada data como uma
   informação nova.
2. **O modelo** é uma reta no tempo, em anos, mais o mês do ano, com autocorrelação de primeira ordem entre coletas
   vizinhas: `nlme::gls(y ~ anos + mes, correlation = corAR1())`, por REML.
3. **Os graus de liberdade são corrigidos pela autocorrelação** (tamanho efetivo da amostra, Bayley e Hammersley, 1946). O
   `gls()` sozinho acusa tendência demais em séries curtas.
4. **`mudanca` é sempre escrita.** `"unidade"` dá a mudança por ano na unidade da resposta; `"porcentagem"` faz a conta no
   logaritmo e serve a capturas, CPUE e abundâncias. Com zeros, a porcentagem é recusada, com a explicação.
5. **A conta é por mês.** Várias medidas do mesmo mês viram uma média. Se interessa o total do mês, soma-se antes.
6. **Mês faltando** fica sem dado; nada é preenchido. O modelo sabe quantos meses há entre uma coleta e a seguinte. A tela
   diz quantos faltam, e avisa acima de 20%.
7. **Série curta.** Com menos de três anos (eram dois até 28/12/2026), ou menos de 8 graus de liberdade, a análise não roda e diz por quê. Com menos
   de cinco anos, roda e avisa que a conclusão é provisória.
8. **Mais de um ponto.** A pergunta é sobre a média deles, descontado o nível de cada um, para um ponto que faltou não
   parecer queda. A mudança de cada ponto aparece ao lado, sem teste. Os pontos não contam como repetições: passam juntos
   pelos mesmos anos.
9. **O que daria ignorar a autocorrelação** está em `resultado$caminhos`, na aba "Com e sem autocorrelação" e no roteiro,
   e nunca no Word.
10. **A mudança foi a mesma no período todo?** É o primeiro pressuposto. Um degrau num ano só também aparece como
    tendência, e a análise manda olhar a figura e descrever por partes.
11. **Sem previsão, sem ARIMA, sem menu próprio.** A resposta uma vez por ano fica de fora, porque não há mês a descontar.

## O que as simulações mostraram

250 séries por caso, com a própria função, autocorrelação de 0,5 e nível de 5%. A regressão comum é a que ignora a
autocorrelação.

| Série | Tendência de verdade | `modelar_tendencia()` acusa | Regressão comum acusa |
|---|---|---|---|
| 3 anos | nenhuma | 9,6% | 22% |
| 5 anos | nenhuma | 4,8% | 24% |
| 10 anos | nenhuma | 6,4% | 24% |
| 10 anos, 15% dos meses faltando | nenhuma | 6,8% | 20% |

- O certo seria 5%. A série de 3 anos ainda erra, e é por isso que há o aviso.
- Com uma tendência de 0,3 por ano, a média das estimativas foi 0,31, e o intervalo de 95% a continha em 93% a 94% das vezes.
- Com autocorrelação mais forte (0,85, vinte anos), a regressão comum acusa 56%; o modelo, 6%.

Os números das telas batem com o `gls()` rodado por fora (`tests/apoio_tendencia.R`).

## O conjunto de exemplo (aprovado pelo professor em 28/12/2026)

| Conjunto | O que deu | Para que serve |
|---|---|---|
| **`cpue_tubarao`** (o principal) | -11,6% por ano (IC 95%: -13,9% a -9,2%) | Três embarcações, 13 anos, 3 meses faltando, queda constante e pressupostos sem problema |
| `captura_pescada_amarela` | +441 por ano, p = 0,211 | Ignorar a autocorrelação mudaria a conclusão: p = 0,002. Só três anos |
| `anchova_norte_california` | -19,4% por ano | Cautela: a queda veio em degraus, e o número por ano esconde isso |

A anchova, da tela antiga, não serve de primeiro exemplo: a reta não descreve bem a série. Na ficha de `cpue_tubarao`, a
unidade da CPUE ainda está por confirmar com o professor.

## Da planilha do Monitoramento ao Word

A planilha preenchida entra direto. A tela abre com `data_prevista` na data, `local` nos pontos e a primeira medida na
resposta. O teste preenche uma planilha de dois portos, com meses sem coleta, importa e gera o Word. Usa-se
`data_prevista`, e não `data_real`, porque a coleta atrasada pode cair no mês seguinte.

## O que fica para a 1.1

- Testar se uma covariável, como a chuva, explica a série.
- Comparar a tendência entre grupos de pontos, ou antes e depois de um impacto.
- Séries com uma medida por ano.
