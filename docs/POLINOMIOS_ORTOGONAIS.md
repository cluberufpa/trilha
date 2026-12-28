# Doses: polinômios ortogonais

**Situação em 27/12/2026 (Trilha 0.3.50, ClaRa 0.43.0, sessão 20):** da tela ao Projeto R em ClaRa, com
uma função nova, `modelar_doses()`. A tela é `modules/mod_doses.R` ("Testes Paramétricos > Doses
(polinômios ortogonais)"), o tipo e o `analise_id` são `doses`, e o molde é `templates/doses_clara/`.

```r
base |>
  modelar_doses(resposta = sod_u_ml,
                doses    = saponina_g_kg,
                unidade  = tanque,
                grau     = 2)
```

## As decisões

1. **Função própria.** `comparar_medias()` já tem 23 argumentos e responde "quais médias diferem?". Aqui
   a pergunta é a forma da resposta: sobe, desce, vira? As letras do Tukey não entram.
2. **DIC e DBC** (`blocos = `), com ou sem subamostras (`unidade = `, que usa a média de cada tanque).
   O fatorial com doses e o F do desdobramento não couberam sem complicar a chamada: ficam para a 1.1.
3. **Os testes.** O F das doses é dividido em linear, quadrático e cúbico, todos com o erro da ANOVA. A
   falta de ajuste é o que sobra das médias depois do grau usado.
4. **O grau vai escrito:** 0 (média geral), 1 (reta), 2 (parábola) ou 3 (cúbica). `resultado$sugestao` diz
   o que os testes indicam, e a tela pode seguir essa sugestão ("Automático, pelos testes"). A regra:
   - há efeito quando o F das doses **ou** o termo linear dá p < 0,05;
   - então, o grau é o do maior termo significativo, até o cúbico.

   Em 3.000 sorteios simulados, essa regra viu efeito onde não havia em 7 a 8% das vezes. Olhar só o
   maior termo significativo daria uns 13%. Ela acerta a reta em 85% e a parábola em 73 a 83%. O grau previsto
   no planejamento vale mais do que a regra. Com 3 doses, a parábola passa pelas três médias, e o texto diz
   que o R² de 1 não é mérito dela.
5. **Espaços e repetições desiguais** servem: os coeficientes são calculados para as doses do
   experimento, e não tirados de tabela. Com espaços iguais, são os das tabelas (-3, -1, 1, 3).
6. **A dose de máxima ou de mínima** só vai ao texto quando há evidência da curva e a dose, com o seu
   intervalo (Fieller, 1954), cai na faixa testada. `resultado$conclusao` diz o caso: `"maximo"`, `"minimo"`,
   `"sem_curva"`, `"fora_da_faixa"`, `"impreciso"` ou `"cubica"`.
7. **A figura é `grafico_dispersao()`,** que já existia: repetições, médias, curva com a faixa e, só
   quando a dose se relata, o losango.
8. **Pressupostos e efeito** são os da ANOVA: Shapiro-Wilk nos resíduos, Levene, CV, η² e ω² parciais, e o η²
   parcial de cada termo. A ClaRa recusa, e explica: menos de 3 ou mais de 12 doses; doses que são texto;
   dose sem repetição; menos de 2 graus de liberdade no erro; resposta sem variação; grau alto demais.
9. **As vizinhas.** A polinomial de "Regressão Não Linear" ajusta a curva a pontos soltos e não separa o
   erro das repetições; o Tukey ignora a ordem e o espaço das doses. As telas da ANOVA de um fator e do DBC
   avisam quando o fator tem de 3 a 12 números, e a ajuda da polinomial aponta para Doses.

**Não é o caso** quando o "nível" é o tempo e os animais são os mesmos: são medidas repetidas. É o que
acontece no exemplo da aula 17 (conversão alimentar em 98 dias): os mesmos suínos, pesados a cada 14 dias. A aula
ensina a conta, mas o exemplo do livro precisa ser outro.

## Conferência contra o R comum (`aov()`, `poly()`, `contr.poly()`, `emmeans`)

| Dados | F das doses | O que se conclui |
|---|---|---|
| `camarao_saponina`, SOD por tanque | F(3, 8) = 10,49 | parábola; máximo em 6,35 g/kg, dentro da faixa |
| `tilapia_microalgas`, Nannochloropsis, sobrevivência | F(2, 6) = 36,60 | parábola; máximo em 35,8%, dentro da faixa |
| idem, peso final | F(2, 6) = 60.418,98 | parábola; mínimo fora da faixa: não se relata |
| idem, Tetraselmis, triglicerídeos | F(2, 6) = 284,51 | a reta basta (quadrático, p 0,089) |
| `whitefish_salinidade`, lactato por tanque | F(2, 16) = 0,15 | sem efeito, com repetições desiguais e subamostras |
| blocos **simulados** | F = 48,72 | só para testar o DBC |

No whitefish, o tanque 17 aparece nos dois ensaios: a unidade é o tanque junto com o grupo de temperatura.
Na tilápia, a variação entre tanques é muito pequena, e os F enormes não servem de exemplo principal.

## O conjunto principal: `camarao_saponina` (D66)

Aprovado pelo professor em 27/12/2026. Saponina de soja na dieta do camarão *Penaeus vannamei* (DIC): Kim, Lee
e Han (2026), Zenodo, https://doi.org/10.5281/zenodo.21988608, CC BY 4.0. Doses de 0, 4, 8 e 12 g/kg, 3 tanques por
dose, 20 camarões por tanque, 63 dias; na hemolinfa, 3 camarões por tanque (36 linhas).

- Enzima SOD, pela média do tanque: 2,01; 3,97; 3,84; 2,53 U/mL. F(3, 8) = 10,49, p 0,004.
- Linear p 0,316; quadrático F(1, 8) = 29,88, p < 0,001; cúbico p 0,516.
- Máximo em 6,35 g/kg (IC 95%: 5,57 a 7,28), dentro da faixa.
- **A lição:** o termo linear não é significativo, e mesmo assim há um efeito forte. A resposta sobe e desce.
- Crescimento, conversão e sobrevivência não respondem às doses. A SOD foi a única de nove medidas com efeito:
  a ajuda do conjunto diz isso, e o livro também deve dizer.

## O que ficou sem exemplo

Nenhum conjunto da ClaRa tem doses em blocos: o DBC só é testado com dados **simulados**, assim declarados nos
testes. Dois conjuntos abertos (CC BY 4.0) ficam como reserva, fora da ClaRa:

- óleo essencial de alfavaca-cravo no acari *Hypostomus johnii* (DBC): Lopes et al. (2026), Zenodo,
  https://doi.org/10.5281/zenodo.23958601. Doses de 0; 0,5; 1,0 e 1,5 mL/kg, 3 blocos por classe de peso. Peso aos 60
  dias: doses F(3, 6) = 1,10, p 0,419; blocos F(2, 6) = 117,98. Oferecido ao professor, que preferiu deixá-lo fora.
  A altura da prega intestinal vem sem o tanque de cada peixe: seria pseudorreplicação, e não se usa;
- densidade de tilápia (100 a 400 peixes/m³), Mendeley 9j96yfj5wy, só com download manual.
