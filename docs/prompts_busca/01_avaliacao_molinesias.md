# Busca 01 — avaliação do candidato: molinésias e parasitos (Dryad)

Avalia o candidato trazido pelo professor para substituir `InsectSprays`
(datasets) e `quine` (MASS). Escrito em 11/10/2026. Cole o texto abaixo da
linha numa IA com busca na web e anexe a planilha
`Dryad_molinésias_parasitos_tidy.xlsx`.

---

Preciso de uma **avaliação crítica e independente** de um conjunto de dados
que pretendo usar num pacote R didático de estatística aplicada à pesca e
aquicultura, para estudantes de graduação no Brasil. O pacote tem licença MIT
e vai ao CRAN. Os dados vão ser traduzidos, arrumados e redistribuídos dentro
dele, com crédito à fonte.

## O candidato

- Conjunto: *Data from: Differences in parasite infection status and behavior
  between a clonal fish and her sexually reproducing heterospecifics*
  (Sheehy, Aguiñaga, Janecka, Stephenson e Laskowski), Dryad, 2026.
- DOI do conjunto: https://doi.org/10.5061/dryad.jsxksn0r9
- Artigo: *Ecology and Evolution*, 16(9), e74288,
  https://doi.org/10.1002/ece3.74288
- Arquivo usado: `texas2022_parasite_20260421.csv`, arrumado na planilha
  anexa (aba `dados_tidy`; a aba `documentacao` explica as decisões).

## O que ele precisa substituir

1. **`InsectSprays`** (pacote `datasets`, GPL): contagem de insetos em 72
   parcelas, 6 inseticidas, 12 réplicas cada, delineamento experimental
   balanceado. No pacote ensina contagens com **Poisson**, **binomial
   negativa** e **Kruskal-Wallis** entre grupos.
2. **`quine`** (pacote `MASS`, GPL): dias de falta por aluno, 146 alunos, com
   quatro fatores (etnia, sexo, faixa etária, desempenho). Ensina a
   **binomial negativa com vários preditores**, numa contagem individual
   superdispersa.

## Critérios do substituto

- Dados reais, individuais (uma linha por animal), não médias.
- Uma contagem inteira por animal; um fator de grupo com 3 a 6 níveis e pelo
  menos 8 animais por nível; de preferência mais 2 ou 3 variáveis do animal.
- De 40 a 500 linhas (no máximo 2.000), limpos, com unidades e unidade
  amostral claras, citáveis.
- Licença CC0, CC BY 4.0 ou domínio público, conferida na página do
  repositório.
- Ordem de preferência das áreas: pesca e aquicultura → ciência animal →
  biologia.

## O que eu quero que você faça

1. **Confira a fonte:** abra a página do Dryad e diga qual licença aparece e
   onde. Confira se título, autores, ano e o artigo associado batem com o que
   está acima.
2. **Confira a planilha anexa:** número de linhas e colunas, níveis de cada
   fator e quantos animais há em cada um, NA por coluna, mínimo, máximo,
   proporção de zeros, média e variância da contagem. Diga se os números da
   aba `documentacao` batem com os dados.
3. **Rode as análises** (em R, se puder; senão, descreva o que esperaria):
   Poisson e a razão de dispersão; binomial negativa com `local`, `especie` e
   `comprimento_padrao_cm`; Kruskal-Wallis entre os quatro níveis de
   `grupo_local_especie`.
4. **Julgue a substituição de cada um, separadamente:**
   - substitui o `quine`? O que ganha e o que perde?
   - substitui o `InsectSprays`? O que ganha e o que perde? Considere que o
     original é um experimento balanceado com 6 tratamentos e este é um
     estudo observacional 2 × 2 desbalanceado.
5. **Aponte os riscos didáticos:** valores extremos, grupos pequenos,
   variáveis confundidas (por exemplo, sexo e espécie), ausência de *offset*,
   colunas derivadas que talvez não devessem estar na base, e qualquer outro
   problema que um aluno de graduação encontraria.
6. **Diga o que mais ele cobre**, se cobrir (regressão logística da
   prevalência, qui-quadrado, comparação de duas amostras etc.).
7. **Recomende:** aceitar para os dois, aceitar só para um (e qual), ou
   recusar. Se aceitar só para um, descreva o substituto que ainda falta
   procurar para o outro.

## Regras de honestidade

- Separe o que você **conferiu** (abriu a página, rodou o código, leu o
  arquivo) do que você **supõe**.
- Não invente DOI, link, número de linhas nem nome de coluna. Se não
  conseguiu abrir alguma página, diga isso.
- Seja crítico: quero saber dos defeitos antes de adotar o conjunto.

## O que entregar

Um parecer curto, em português, com as seções: Fonte e licença; Conferência
dos dados; Análises; Substitui o `quine`?; Substitui o `InsectSprays`?;
Riscos didáticos; Recomendação final. No fim, uma tabela com uma linha por
conjunto substituído (`quine`, `InsectSprays`) e as colunas: estrutura
equivalente (sim, em parte, não), o que se ganha, o que se perde e o
veredito.
