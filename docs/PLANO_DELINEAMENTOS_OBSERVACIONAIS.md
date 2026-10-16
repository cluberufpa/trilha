# Reestruturação dos delineamentos observacionais (15/10/2026)

Estado: **proposta, aguardando aprovação.** Nada foi implementado.

Base: os oito guias da pasta
`aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/`
(compêndios transversal, gradiente, impacto, longitudinal e séries temporais;
guias de distâncias do transversal, do impacto e do gradiente de Félix e
Hackradt). Complementa `PLANO_VARIANTES.md` (registro de variantes, 14/10) e
não o substitui: as variantes continuam sendo o mecanismo; o que muda é **o
que elas significam** e **a casca comum** em que elas moram.

---

## 1. O diagnóstico

### 1.1 Como está hoje

| Menu | Arquivo | Variantes (aba Tipo) | Abas |
|---|---|---|---|
| Transversal comparativo | `mod_planejamento_observacional.R` | um fator, dois fatores, sítios dentro de categorias, tempo como fator | Tipo · Definições (4 subabas) · Desenho · Tabelas de coleta · Resumo |
| Longitudinal comparativo | idem | nenhuma | Tipo · Definições (5) · Desenho · Tabelas (4) · Resumo |
| Estudo de gradiente | idem | contínuo, dois eixos, faixas | Tipo · Definições (4) · Desenho · Tabelas (3) · Resumo |
| Estudos de impacto | idem + `R/escalas_amostrais.R` | CI, BA, BACI | Tipo · Definições (5, com Escalas) · Desenho · Tabelas (4) · Resumo |
| Monitoramento | `mod_monitoramento.R` (separado) | nenhuma | Tipo · Definições (4) · Desenho (3) · Tabelas · Resumo |

O que já funciona e **não pode se perder**: o editor de áreas, sítios e
subamostras do impacto (com migração de fichas antigas); o calendário por
área; a tabela de escalas por grupo de organismo; pools e "itens por UA";
coordenadas opcionais; relógio comum ou individual, semente da ordem de
visita, perdas e medidas por UA do longitudinal; espaçamento geométrico do
gradiente; os mini-esquemas SVG e as análises previstas (caixas) do registro
de variantes; Excel com várias abas (`escrever_excel_transversal`) e Word
(`escrever_word_transversal`); os índices com fórmula do monitoramento; a
ficha (`variante`, `analises_previstas`) que viaja até as análises.

### 1.2 Os problemas

1. **As variantes nasceram antes da teoria.** Elas foram criadas tela a tela,
   sem a hierarquia que os guias agora explicitam: *condição → local (UA) →
   subamostra*, com uma distância própria em cada nível e o tempo cruzando
   tudo. Por isso cada módulo diz a mesma coisa com palavras diferentes
   ("sítio", "estação", "local", "UA", "unidade").
2. **As distâncias só existem no impacto.** O transversal tem a tabela de
   escalas escondida num "Saiba mais"; o gradiente tem texto solto; o
   longitudinal e o monitoramento não têm nada. E há **duas cópias** da
   tabela de escalas (`R/escalas_amostrais.R` e
   `escalas_transversal_organismo` no módulo), que diferem só na última
   coluna (separação do controle × distância da borda).
3. **O mesmo conteúdo muda de lugar entre módulos.** Metodologia e Modelo são
   subabas de Definições em quatro módulos e abas próprias no caminho antigo;
   "Desenho" é uma figura num, três subabas no outro; o Resumo tem botões
   diferentes em cada um.
4. **O código não escala.** Um arquivo de 4.457 linhas com
   `if (tipo_resolvido == ...)` em quase toda função, CSS inline de ~300
   linhas e um ramo antigo (`qmd_lines`, Projeto R, dicionário CSV) que só o
   caminho "outros" ainda usa. Cada melhoria num delineamento arrisca os
   outros três.
5. **Faltam desenhos que os guias tratam como centrais:** ordem de coleta
   alternada entre condições (transversal), tabela de fontes de variação e gl
   (gradiente em faixas), presets clássico/assimétrico/múltiplo (BACI),
   indivíduos dentro de unidades (longitudinal das ostras marcadas),
   intervenção e forçante (monitoramento).

---

## 2. A ideia que organiza tudo

Uma frase, que vai no topo de todos os módulos e no Word:

> **Todo delineamento observacional tem os mesmos três níveis: o que se
> compara (condição, faixa, posição no gradiente, grupo), a unidade amostral
> que replica essa comparação (local, sítio, estação, indivíduo, lote) e as
> subamostras que medem bem cada unidade. O n do teste é o número de
> unidades. O tempo entra por cima: um retrato (transversal), poucas visitas
> às mesmas unidades (longitudinal), antes e depois (impacto) ou uma série
> longa (monitoramento).**

Daí saem três regras que todos os módulos aplicam:

1. **Regra das escalas:** a distância entre unidades é bem maior que a
   distância entre subamostras (uma ordem de grandeza ou mais).
2. **Regra da replicação:** cada condição precisa de ≥ 3 unidades (5 ou mais é
   melhor); no gradiente contínuo, ≥ 6 estações (10 ou mais é melhor). Uma
   condição com uma só unidade é pseudorreplicação simples (Hurlbert, 1984):
   a tela avisa.
3. **Regra da mistura no espaço e no tempo:** unidades de condições diferentes
   intercaladas na paisagem e visitadas numa janela curta, em ordem sorteada
   e alternada. No impacto, ao contrário, a referência fica **fora** do
   alcance, com zona de transição.

Cada delineamento muda **só a régua e o eixo**, não a lógica. É isso que
torna a coisa fácil de compreender e de ensinar.

### 2.1 A tabela única de escalas

Um só `escalas_amostrais` (em `R/escalas_amostrais.R`), com uma coluna por
distância e cada módulo mostrando as colunas que usa:

| Grupo | Subamostra típica | Entre subamostras | Entre unidades | Da borda (transversal) | Até o controle (impacto) |
|---|---|---|---|---|---|
| Água e sedimento | garrafa, draga | 10 a 25 m | 300 m a 1 km | ≥ 50 m | 1 a 2 km |
| Macrobentos | core, draga | 10 a 25 m | 300 a 500 m | ≥ 50 m | 1 a 2 km |
| Caranguejos de manguezal | parcela | 10 a 20 m | 200 a 500 m | ≥ 50 a 100 m | 1 a 2 km |
| Epifauna séssil | quadrado | 2 a 10 m | 100 a 300 m | ≥ 20 m | 0,5 a 1 km |
| Plâncton | arrasto de rede | 100 a 300 m | 1 a 3 km | ≥ 500 m | 5 a 10 km |
| Peixes e camarões | lance ou arrasto | ≥ 200 m, sem sobrepor | 2 a 5 km | ≥ 1 km ou outro estuário | 5 a 10 km ou outro estuário |
| Muito móveis | transecto, ponto | centenas de m | vários km | áreas distintas | áreas distintas |
| Peixes de arrebentação (picaré) | arrasto de 20 a 30 m | 50 a 100 m | 2 a 5 km | — | transição de 1 a 2 km entre faixas |
| Outro | livre | livre | livre | livre | livre |

A última linha nova vem do guia de gradiente (Félix e Hackradt). O
`tipo_unidade` "não é um lugar" (indivíduo, lote, embarcação, caixa) **esconde
as distâncias** e troca a pergunta por "de quantas origens independentes?"
(lances, barcos, dias, fornecedores), com a coluna `origem` na planilha.

---

## 3. A casca comum: seis abas, iguais em todos os módulos

O aluno aprende a casca uma vez e reconhece em todos os delineamentos. A
regra de leitura: **as duas primeiras abas são o que você decide; as quatro
seguintes são o que a Trilha monta a partir disso.**

| Aba | Subabas | O que tem |
|---|---|---|
| **1. Tipo** | (sem subabas) | "Qual é o seu desenho?" (variante) e "Como é a unidade amostral?" (formação da UA); mini-esquema; pergunta-guia; um exemplo de pesca tirado dos compêndios; botão **Carregar este exemplo**; quadro "Não é este?" com a fronteira para os vizinhos (ex.: mesma UA medida de novo → Longitudinal). |
| **2. Definições** | Pergunta e respostas · Estrutura · Escalas e distâncias · Protocolo e calendário | Pergunta, variáveis de resposta; os níveis do desenho com quantidades (a "estrutura" muda por módulo: grupos, faixas/estações, áreas/sítios, momentos, série); grupo de organismo, distâncias editáveis (pré-preenchidas pela tabela única); janela, maré, ordem, campanhas. |
| **3. Desenho** | Desenho fundamental · Distâncias no campo · Calendário e ordem | **Desenho fundamental**: a hierarquia condição → unidade → subamostra, com as quantidades declaradas (o esquema que os compêndios chamam de Figura 1/2). **Distâncias**: o esquema de escalas, sem escala, com as distâncias escritas (o atual SVG do impacto, generalizado: intercalação no transversal, espaçamento crescente no gradiente, zona de transição no impacto). **Calendário**: ordem de coleta sorteada, campanhas, momentos ou série. |
| **4. Planilha** | Coleta · Unidades · Calendário · Dicionário · Orientações | Uma subaba por aba do Excel, na mesma ordem. Coleta completa e paginada (uma linha por subamostra × unidade × tempo); Unidades com condição, coordenadas, valor medido do gradiente, origem, covariáveis de contexto. |
| **5. Análise** | Modelo e n · Cuidados · Pseudorréplicas | Modelo recomendado com a fórmula em R; **"o n do teste é: X unidades"** em destaque; tabela de fontes de variação e gl quando o desenho tiver hierarquia; análises previstas (caixas); onde fazer a análise (menu da Trilha ou "no R, código no Word"); cuidados de coleta e de análise. |
| **6. Exportar** | (sem subabas) | Indicadores (unidades, subamostras, campanhas, linhas); pendências; prévia da metodologia com botão Copiar; **Planilha Excel (.xlsx)** e **Relatório Word (.docx)**. |

Mudanças em relação ao que existe: Metodologia sai de Definições e vira a
prévia em Exportar (é o texto do Word); Modelo e cuidados sai de Definições e
vira a aba Análise; "Tabelas de coleta" vira "Planilha"; "Resumo" vira
"Exportar". Os ids das abas (`value = "Ficha do delineamento"`) continuam para
não quebrar os testes de layout.

### 3.1 O Excel (igual em todos)

| Aba | Conteúdo |
|---|---|
| `coleta` | Estruturais preenchidas (condição, unidade, subamostra, campanha/momento, data prevista, ordem) + respostas vazias + `observacoes`, `motivo_ausencia`. |
| `unidades` | Uma linha por unidade: código permanente, condição/faixa/valor previsto do eixo, área, latitude, longitude, valor medido, origem, covariáveis de contexto. |
| `calendario` | Campanhas ou momentos, datas previstas, janela e ordem sorteada (com a semente). |
| `dicionario` | Coluna, descrição, unidade de medida, tipo, quem preenche. |
| `orientacoes` | Decisões do plano, escalas e cuidados (o que hoje já sai). |

Monitoramento mantém as fórmulas dos índices na `coleta`.

### 3.2 O Word ("com um pouco de metodologia")

Um só gerador (`escrever_word_observacional()`, evolução do
`escrever_word_transversal()`), seções fixas e conteúdo vindo do contrato de
cada módulo:

1. **Pergunta e objetivo.**
2. **Delineamento** — tipo, variante, por que este e não o vizinho.
3. **Unidade amostral e hierarquia** — tabela de níveis: o que é, quantos,
   distância sugerida, fixo ou aleatório.
4. **Desenho** — a figura do desenho fundamental e a das distâncias.
5. **Protocolo de coleta** — janela, maré, ordem, esforço, campanhas.
6. **Material e métodos** — o parágrafo pronto para o artigo (a prévia da aba
   Exportar).
7. **Análise prevista** — modelo, n efetivo, fórmula em R, tabela de gl
   quando houver.
8. **Cuidados e limites** — o que a conclusão pode e não pode dizer
   (associação × causa, CI sem antes, BA sem controle).
9. **Planilha** — dicionário e as primeiras linhas da coleta.
10. **Referências** — Hurlbert (1984), Green (1979), Underwood (1991; 1992;
    1997), Stewart-Oaten et al. (1986), Quinn e Keough (2002), Félix e
    Hackradt (2006), conforme o módulo.

Figuras do Word e da tela usam `ggplot2` (sai em PNG sem dependência nova);
os mini-esquemas da aba Tipo continuam em SVG.

---

## 4. As variantes, refeitas a partir dos compêndios

Cada linha da coluna "Exemplo" vira o botão **Carregar este exemplo**:
preenche pergunta, grupos, quantidades e respostas com o estudo do compêndio.
Assim os exemplos de pesca saem dos guias, e não mais de "Grupo A, Grupo B".

### 4.1 Transversal comparativo — "as condições diferem num mesmo momento?"

Seletor 1, **estrutura do fator**:

| Variante | Quando | Exemplo (compêndio) | Análise | Hoje |
|---|---|---|---|---|
| Um fator | grupos sem ordem | E1 · tambaqui de várzea, viveiro e tanque-rede (ω3/ω6) | ANOVA de um fator, t, Kruskal-Wallis | `um_fator` |
| Um fator ordenado | níveis com ordem natural | E3 · pescada-amarela nos 4 elos da cadeia fria | ANOVA com contraste de tendência | novo (opção de `um_fator`) |
| Dois fatores cruzados | dois fatores e a interação | E4 · ostra: salinidade × origem do banco (3 × 2) | ANOVA de dois fatores | `dois_fatores` |
| Condições com locais replicados | a condição é um ambiente e a réplica é o local | E5 · ictiofauna em 4 fácies de igarapé, 6 trechos por fácies; guia · macrobentos em manguezal conservado e degradado, 5 locais | ANOVA nas médias por local ou modelo misto (local aleatório) | `sitios_categorias`, renomeada |
| Tempo como fator | UAs novas em cada ocasião | (mantém o atual) | ANOVA de dois fatores | `tempo_fator` |

Seletor 2, **como é a UA** (o "segundo dropdown" que o `PLANO_VARIANTES.md`
deixou pendente):

| Formação | Exemplo | O que muda na tela e na planilha |
|---|---|---|
| Indivíduo ou lote | filé de tambaqui, lote de pescada | some "Distâncias"; aparece "origens independentes" e a coluna `origem` (barco, lance, fornecedor, viveiro) |
| Amostra composta (pool) | tecidos de vários peixes, água de várias garrafas | o que já existe (itens por UA, protocolo do pool) |
| Lugar natural delimitado | trecho de canal de 50 m entre redes de bloqueio; parcela 5 × 5 m | tamanho da UA, distâncias (unidades, subamostras, borda), subamostras na coleta |
| Unidade preparada | poças de maré plaqueadas; lanternas instaladas | o que hoje é `tipo_unidade = "instaladas"`, com padronização |

Novidades de desenho, tiradas do guia de distâncias do transversal:

- **Ordem de coleta alternada** (Figura 3 do guia): o calendário sorteia os
  locais por dia, alternando condições, com semente; vai para a aba
  `calendario` do Excel.
- **Aviso de pseudorreplicação simples:** condição com um só local (o caso do
  E2, caranguejo em uma área por regime de manejo) → aviso forte e sugestão
  de "Condições com locais replicados".
- **Teste de intercalação** no Excel: com as coordenadas preenchidas na aba
  `unidades`, a aba `orientacoes` explica como comparar a distância média
  entre pares da mesma condição e de condições diferentes. (Calcular na
  Trilha a partir de coordenadas importadas fica para depois.)
- **Bloco aleatório opcional** (microbacia no E5): uma coluna `bloco` e o
  termo `(1 | bloco)` na fórmula.
- Tabela de gl: Condição (C − 1), Local(Condição) C(L − 1), Resíduo CL(S − 1).

### 4.2 Gradiente — "como a resposta muda ao longo de X?"

A primeira pergunta é a do guia de Félix e Hackradt: **comparar faixas ou
estimar a curva?**

| Variante | Quando | Exemplo | Análise | Hoje |
|---|---|---|---|---|
| Estações ao longo do gradiente (contínuo) | estimar a forma da relação | Caminho B · derrame de petróleo, 10 estações de 0,5 a 25 km; G1 · tainha ao longo da haloclina, 30 estações | regressão (linear como ponto de partida) | `continuo` |
| Faixas com unidades replicadas | categorias do gradiente, definidas por gestão ou por medida | Caminho A · 3 faixas de energia × 3 praias × 4 estações do ano × 3 arrastos | ANOVA hierárquica ou modelo misto | `faixas` |
| Regressão com réplicas | poucas posições, 2 ou 3 unidades em cada | (guia, seção 4) | regressão com teste de falta de ajuste | novo |
| Dois gradientes cruzados | dois eixos medidos juntos | G6 · gaiolas por profundidade e luz | regressão múltipla | `dois_eixos` |

Seletor 2, **natureza do eixo**: espacial (distância, cota, profundidade),
ambiental medido (salinidade, concentração) ou acumulado não espacial
(integral tempo-temperatura, G4 · caixas com datalogger). No não espacial a
subaba de distâncias some.

Seletor dentro de Análise, **forma esperada da resposta** (G1–G6): reta,
decaimento até uma assíntota (G2, `nls(SSasymp)`), ótimo ou curva unimodal
(G3, G6, polinomial quadrática), limiar (G5, regressão segmentada), suave
(G1, GAM). A forma sugere o **espaçamento** (decaimento → geométrico perto da
fonte, o que já existe) e o modelo; reta, exponencial e polinomial já têm tela
na Trilha, as demais saem como código R no Word.

Novidades de desenho:

- **Tabela de fontes de variação e gl calculada ao vivo** nas faixas (a tabela
  do guia): Faixa F − 1; Praia(Faixa) F(P − 1); Estação do ano E − 1; F × E;
  Praia(Faixa) × E F(P − 1)(E − 1); Resíduo FPE(A − 1). Com 3 × 3 × 4 × 3: 2,
  6, 3, 6, 18, 72 e total 107, como no guia. E a frase: "a faixa é testada
  contra as praias (gl 6), não contra os 108 arrastos".
- **Comparação de esforço** quando o aluno muda as quantidades ("o desenho
  original fez 180 arrastos e não testava; este faz 108 e testa").
- **Distâncias por trecho** no contínuo: perto da fonte, intermediárias e
  distantes, com os valores do guia como sugestão; estações de referência
  além do fim do gradiente; alternância de lados da fonte.
- **Subamostras na coleta** (arrastos por estação), resumidas pela média na
  análise; hoje só existe pool.
- Aviso de **gradientes correlacionados** (diluição × salinidade) com campo de
  covariáveis que vira coluna na aba `unidades`.

### 4.3 Impacto — "a mudança no impacto é diferente da mudança na referência?"

As variantes CI, BA e BACI ficam. O editor de áreas, que já aceita várias
áreas impactadas e várias referências, ganha **presets** que reproduzem os
desenhos do compêndio sem novas variantes:

| Preset | Áreas | Exemplo | Modelo (código no Word) |
|---|---|---|---|
| BACI clássico | 1 impacto, 1 controle | I1 · derrame portuário e pescada-amarela | `lmer(y ~ local * periodo + (1 | campanha))`, com o aviso Beyond BACI |
| BACI assimétrico (Underwood) | 1 impacto, 4 controles | I2 · efluente de carcinicultura e ostra | ANOVA assimétrica |
| BACI múltiplo | 3 impactos, 3 controles | I3 · dragagem e CPUE de bagres | `glmmTMB(cpue ~ ic * ad + (1 | area) + (1 | trimestre), nbinom2)` |
| BA com painel | os mesmos itens antes e depois | I5 · 30 embarcações antes e depois das caixas com gelo | t pareado |
| CI com covariável | impactados × prístinos, uma campanha | I6 · mercúrio em piranhas de 2 rios garimpados e 2 prístinos | ANCOVA com comprimento |

Novidades:

- BA e CI aceitam UA que **não é lugar** (embarcação, peixe), pelo mesmo
  seletor de formação da UA do transversal.
- CI ganha **covariável medida** (comprimento), que vira coluna e entra na
  fórmula.
- Coluna `posicao_subamostra` vazia na coleta, com a orientação "sorteie de
  novo a posição das subamostras a cada campanha"; os sítios ficam fixos e
  revisitados.
- Esquema de distâncias com as duas réguas do guia: bentos/sedimento (sítio
  de 100 m, subamostras a 25 m, sítios a 300–500 m, transição de 1–2 km) e
  organismos móveis (sítio de ~1 km, lances a 200 m, sítios a 2–5 km,
  transição de 5–10 km ou outro estuário). Já existe parcialmente; passa a
  seguir o grupo escolhido.
- **BACI com gradiente** (I4, barramento, estações acima e abaixo): fica
  registrado como próxima variante, **fora desta etapa** (precisa de GAMM e
  junta dois módulos).

### 4.4 Longitudinal comparativo — "as trajetórias divergem entre os grupos?"

Critério do compêndio, escrito na aba Tipo: **poucos tempos (3 a 6), muitas
unidades; o teste é a interação Grupo × Tempo.** Muitos tempos numa estação
fixa → Monitoramento.

| Variante | Exemplo | Hierarquia | Modelo |
|---|---|---|---|
| Indivíduos marcados | LC1 · tambaqui biopsiado nos dias 0, 3, 7, 11 e 15 por método de abate; LC4 · robalo em 0, 2 e 6 h por arte de captura | grupo → indivíduo → momento | `lmer(y ~ grupo * tempo + (1 | individuo))` |
| Unidades com indivíduos marcados dentro | LC2 · lanternas com 25 ostras etiquetadas em 3 setores × 4 estações | grupo → lanterna → ostra → momento | `lme(y ~ setor * estacao, random = ~ 1 | lanterna / ostra)` |
| Parcelas ou locais fixos | LC3 · 27 parcelas em bosque degradado, restaurado e de referência, T0 a T3 | grupo → parcela → momento | GEE ou GLMM de Poisson para contagens |

Opções comuns: **linha de base** (T0 antes da exposição, que o LC3 trata como
um BACI em parcelas); relógio comum ou individual, perda prevista e medidas
por visita (tudo isso já existe e fica). A variante do meio é a única que
acrescenta um nível (`individuo` dentro de `ua`) na planilha.

### 4.5 Monitoramento (séries temporais) — "o que a série faz ao longo do tempo?"

Critério: **muitos tempos equiespaçados (T ≥ 48) em poucas estações fixas; o
tempo é um processo autocorrelacionado, não um fator.**

| Variante | Exemplo | Exige no desenho | Análise |
|---|---|---|---|
| Ciclo sazonal | ST1 · lipídios e IGS da tainha, mensal por 4 anos | ≥ 2 ciclos completos (4 é melhor); aviso abaixo disso | regressão harmônica ou GAM cíclico com AR(1) |
| Série interrompida (intervenção) | ST2 · CPUE semanal da pescada, 5 anos, com defeso no meio | data da intervenção; pontos suficientes antes e depois; coluna `fase` | ITS / SARIMAX (nível e inclinação) |
| Alta frequência (sensor) | ST3 · OD a cada 30 min por 30 dias no viveiro | frequência sub-diária (30 min, 1 h); cobrir sizígias e quadraturas | periodograma, wavelets |
| Resposta a forçante | ST4 · manguezal e recrutamento × índice Niño, 72 meses | segunda série (forçante) no mesmo calendário | STL, correlação cruzada, GLS |

Esforço (CPUE), locais, horários, índices com fórmula e calendário ficam como
estão. As frequências ganham "a cada 30 min" e "horária".

---

## 5. Como se encaixa no código

### 5.1 Arquivos

```
inst/app/modules/
  obs_casca.R               # as seis abas, CSS e componentes comuns (obs_bloco_ui...)
  obs_contrato.R            # o contrato de um delineamento (abaixo) e o servidor comum
  obs_transversal.R         # definições, coleta, desenho, texto e modelo do transversal
  obs_gradiente.R
  obs_impacto.R             # inclui o editor de áreas que já existe
  obs_longitudinal.R
  obs_monitoramento.R       # mod_monitoramento.R migra para cá (fase 5)
  registro_variantes.R      # continua; ganha formacao_ua e exemplos
R/
  escalas_amostrais.R       # a tabela única de escalas
  obs_saidas.R              # escrever_excel_observacional(), escrever_word_observacional()
  obs_desenhos.R            # desenho fundamental, distâncias e calendário (ggplot)
inst/app/www/obs.css        # o CSS que hoje está inline no módulo
```

`planejamento_observacional_painel(tipo)` e os ids `obs_<tipo>` continuam, para
o `app.R` não mudar.

### 5.2 O contrato de um delineamento

No molde de `registro_tratamentos.R`: cada `obs_<tipo>.R` devolve uma lista, e
a casca não conhece nenhum delineamento por nome.

| Campo | Para quê |
|---|---|
| `titulo`, `pergunta_guia`, `fronteiras` | textos da aba Tipo |
| `variantes` | do registro de variantes |
| `definicoes_ui(ns)` | as quatro subabas de Definições |
| `estrutura(input)` | reativo com a hierarquia: níveis, quantidades, fixo/aleatório |
| `coleta()`, `unidades()`, `calendario()`, `dicionario()`, `orientacoes()` | as cinco abas do Excel |
| `desenho_fundamental()`, `desenho_distancias()`, `desenho_calendario()` | as três figuras |
| `metodologia()` | o parágrafo de Material e métodos |
| `modelo()` | fórmula, n efetivo, tabela de gl, análises da Trilha × do R |
| `cuidados`, `pendencias()`, `referencias` | Análise, Exportar e Word |
| `ficha()` | o que viaja para as análises (contrato atual de `ficha_planejamento.R`) |

Crescer (por exemplo, BACI com gradiente) = um arquivo novo que cumpre o
contrato.

### 5.3 Compatibilidade

- Testes que amarram ids (`test_observacional_*.R`, `test_transversal_saidas.R`,
  `test_impacto_areas.R`, `test_monitoramento.R`, os `test_layout_*.cjs`):
  manter os nomes de inputs; quando um mudar, o teste muda na mesma etapa.
- `plano_impacto_inicial` e a migração de fichas antigas do impacto seguem
  funcionando.
- O ramo antigo (Projeto R e dicionário CSV do caminho "outros") sai só depois
  de confirmar que nenhum menu o usa.

---

## 6. Ordem de trabalho

Cada fase termina com a suíte de testes verde e uma conferência visual no
navegador. Antes de cada fase, um resumo do que vai ser feito, e só depois da
aprovação a implementação (regra do `PLANO_VARIANTES.md`).

| Fase | O que entra | Por que nesta ordem |
|---|---|---|
| 0. Fundação | casca de seis abas, contrato, CSS em arquivo, tabela única de escalas, `escrever_excel/word_observacional`; os quatro módulos migrados **sem mudar o que fazem** | separa o risco: primeiro mover, depois melhorar |
| 1. Transversal | seletor de formação da UA, "um fator ordenado", ordem alternada, aviso de condição com um local, exemplos E1–E6 e do guia, gl | é o mais simples e serve de piloto da casca nova |
| 2. Gradiente | regressão com réplicas, natureza do eixo, forma da resposta, gl ao vivo nas faixas, distâncias por trecho, subamostras | reaproveita a hierarquia do transversal |
| 3. Impacto | presets, UA não lugar no BA, covariável no CI, posição das subamostras, réguas do guia | o mais rico; muda pouco, mas na casca nova |
| 4. Longitudinal | três variantes, nível individuo dentro de UA, linha de base revista | estava marcado para o fim no plano de 14/10 |
| 5. Monitoramento | migra para a casca, quatro variantes, frequência sub-diária, intervenção e forçante | o módulo hoje é independente e funciona; mexer por último |
| 6. Livro | quadro "desenho → unidade → distância → análise" na Unidade II, derivado do mesmo registro | o livro espelha a Trilha |

---

## 7. Decisões que dependem do professor

1. **Seis abas** (Tipo · Definições · Desenho · Planilha · Análise · Exportar),
   com Metodologia e Modelo saindo de Definições? Ou manter as cinco atuais e
   só padronizar as subabas?
2. **Monitoramento entra na casca comum** (fase 5) ou continua um módulo à
   parte, só com as variantes novas?
3. **Modelos que a Trilha não roda** (GAM, segmentada, quantílica, GEE,
   SARIMAX, wavelets): aparecer como código R no Word e na aba Análise, com a
   indicação "fora da Trilha"? Ou deixar só os que têm tela?
4. **Botão "Carregar este exemplo"** com os estudos dos compêndios no lugar
   dos valores-padrão genéricos?
5. **BACI com gradiente** (I4) fica para depois, como proposto?
6. Os compêndios em PDF devem ir para `APOIO/` como curadoria (fonte citada no
   Word, como hoje se cita "Curadoria EAPA: Planejamento_03_TRANSVERSAL")?
