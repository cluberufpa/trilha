# Planejamentos e Laboratório de Conceitos: revisão da sessão 23

28/12/2026, Trilha 0.3.53. A sessão conferiu as telas como um aluno do primeiro período. Não criou análise nem
delineamento, e os números das análises não mudaram.

## O que estava errado e foi consertado

**Da escolha do delineamento à análise**

- O fatorial em blocos existia no menu, mas nenhuma resposta levava a ele. Agora os dez delineamentos têm caminho, e
  nenhum caminho termina sem saída. A sessão 23A acrescentou o décimo primeiro, o fatorial 3 × 3 para superfície de
  resposta (ver `SUPERFICIE_DE_RESPOSTA.md`); a 23B, o décimo segundo, o Monitoramento.
- As telas citavam análises com nomes que não estão no menu. Um registro só, `modules/planejamento_analises.R`, diz
  que análise cada delineamento indica, e o teste confere cada nome contra o menu. Entraram as novas: doses,
  superfície de resposta, PERMANOVA, regressão múltipla e medidas repetidas.
- Quando a Trilha não faz a análise (grupo × tempo num só modelo, BACI com várias campanhas), a tela diz isso.

**Quanto amostrar e Como amostrar**

- A correção para população pequena saiu de duas proporções e da correlação. O teste não usa essa correção na hora
  de analisar, e o n menor teria menos poder do que o prometido. Ela continua onde vale: estimar média e proporção.
- As demais contas conferem com o R comum e com simulações. A mesma semente dá o mesmo sorteio na tela e no código.

**A planilha de coleta**

- Baixada, preenchida e importada de volta, a planilha de cada delineamento passa sem ponto a corrigir. Antes eram 31.
- Datas e números saem como data e número, e não como texto.
- As combinações de dois fatores se escrevem "A1 × B1". Os níveis ficam como foram digitados, com hífen e tudo
  ("Pescada-amarela"), desde a Trilha 0.3.59 com a ClaRa 0.45.0.
- Na importação, "Média" ao lado de "Alta" e "Baixa" é categoria, e não uma linha de total.
- Campo vazio, uma repetição só ou nível repetido agora dão um aviso claro.

**Laboratório**

- As contas estavam certas. O teste de postos falava em médias: agora fala em ordem.
- No limite central, a terceira barra se chamava "intervalo de confiança", mas ela mostra onde caem 95% das médias, e
  um intervalo de confiança sai de uma amostra só. Agora é "Faixa de 95% das médias".
- Vírgula decimal nos eixos, e escala que não corta a reta nem as barras.

**Aparência**

- No croqui, o número da unidade fica abaixo do símbolo, e não em cima dele.
- Em janela estreita, o croqui não se espreme e os dois painéis dos observacionais se empilham.
- "Quanto amostrar" diz o que fazer antes do primeiro cálculo.

## Monitoramento: o acompanhamento no tempo (sessão 23B, Trilha 0.3.56)

A tela que saiu na 0.3.28 voltou, com série única, séries paralelas e série com covariável.

- **Longitudinal ou monitoramento?** Várias unidades em poucas ocasiões é longitudinal: a pergunta é se elas ou os
  grupos evoluem de forma diferente. Um ou poucos pontos em muitas ocasiões seguidas é monitoramento: a pergunta é
  sobre a série. A escolha do delineamento faz essa pergunta; os outros caminhos não mudaram.
- **Quem é a unidade.** O ponto. Sessenta meses num porto não são 60 locais, e a frase sai no esboço, no texto e no Word.
- **O calendário.** A tela avisa quando o dia da coleta deixa de fora o primeiro ou o último mês, e quando a série tem
  menos de dois anos, porque aí não se separa a tendência da época do ano.
- **A planilha.** Só a aba `dados` se analisa. A covariável medida em cada linha entra nela; a que vale para várias
  linhas, como a chuva do mês em toda a região, fica em aba própria, para um valor só não parecer várias medições.
- **As análises.** A série se vê em "Linhas para eixo ordenado". Se a resposta aumenta ou diminui, responde
  "Tendência no tempo" (sessão 23C, `TENDENCIA_NO_TEMPO.md`): a planilha preenchida entra direto. A regressão linear
  simples não serve no lugar.

## O que fica para a 1.1

- Os visualizadores do Laboratório que ainda não existem: Lei dos Grandes Números, intervalo de confiança,
  distribuições, p-valor, erros e poder, por que olhar os dados, teste de fila, correlação e dispersão; e as abas
  Proporção, Qui-quadrado, Correlação, x contínuo, Fator + covariável e Dois fatores.
- As figuras prontas do gradiente e do impacto citam seções de um livro ("sec. 6.5.2.1") sem dizer qual. É Morrison et al.
  (2008), *Wildlife Study Design*, já citado no rodapé das figuras completas do impacto. Pôr a referência nas que não a têm.
- Um modelo para grupo × tempo e para o BACI com várias campanhas.

## O que repete outra tela

Nenhuma tela que funciona repete outra. Saíram do menu até a 1.1 os itens "em construção" do Laboratório e os três de
Mapear e Analisar (Densidade de ocorrências, Dependência espacial e Ambiente nos pontos): o plano diz que o menu só
mostra o que funciona (decisão do professor, 28/12/2026; Trilha 0.3.54). O código ficou guardado em
`laboratorio_catalogo(todos = TRUE)` e em `mapas_itens_guardados()`, no `app.R`.

## Testes

| Arquivo | O que confere |
|---|---|
| `test_planejamento_analises.R` | todos os caminhos da escolha e o nome de cada análise no menu |
| `test_planilhas_coleta_experimentais.R` e `test_planilhas_coleta_observacionais.R` | a planilha de cada delineamento, preenchida com dados inventados, na conferência da importação |
| `test_monitoramento*.R` | calendário, contagens, textos, planilha e Word do Monitoramento |
| `test_lab_contas.R` | as contas dos simuladores contra o R comum e simulações, também nos extremos dos controles |
