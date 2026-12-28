# Teste do professor: tendência no tempo

Para o fim da fila de sessões. Leva cerca de 10 minutos. Marque o que passou e escreva embaixo o que estranhou.

Instale a Trilha de novo, com o R recém-aberto, e abra com `trilha::run_app()`.

- [ ] Em **Sobre**, a versão é a 0.3.57 ou mais nova.

## 1. A CPUE dos tubarões

Carregue **cpue_tubarao** e abra **Regressões Lineares e MLG > Tendência no tempo**.

- [ ] A tela já abre com `cpue`, `data` e `embarcacao`. Escolha **Em porcentagem** e execute.
- [ ] A CPUE diminuiu 11,6% por ano (IC 95%: -13,9% a -9,2%). A frase está como você diria a um aluno?
- [ ] A **Figura** se entende sem ajuda?
- [ ] Confirme a unidade da CPUE, que falta na ficha do conjunto.

## 2. Quando a autocorrelação muda a conclusão

Carregue **captura_pescada_amarela**, com `peso_balanca`, `mes_ano`, `embarcacao` e a mudança na unidade da resposta.

- [ ] Não há evidência de tendência (p = 0,211).
- [ ] Em **Com e sem autocorrelação**, a regressão comum daria p = 0,002. A explicação convence?

## 3. Do Monitoramento ao Word

- [ ] Baixe uma planilha de **Monitoramento** com dois pontos e pelo menos dois anos, preencha a captura com números quaisquer
      e importe. A tela abre pronta, com `data_prevista` e `local`.
- [ ] Execute, adicione ao Projeto R, exporte e clique em **Render** no RStudio. O Word abre, e não fala da regressão comum.

## Para decidir

O exemplo principal: proponho `cpue_tubarao`. As razões estão em `docs/TENDENCIA_NO_TEMPO.md`.

## O que estranhei

