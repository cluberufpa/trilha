# Trilha 1.1.0

- **Superfície de resposta em 3D.** Na tela, abaixo dos contornos. Você digita o ângulo, e a figura muda na hora. Ela vai para
  o roteiro do Projeto R; no Word, ficam os contornos.
- O conjunto `cpue_tubarao` ganhou a unidade da CPUE, kg/(dia·km), e os créditos.
- Ela usa a ClaRa 0.47.0.

# Trilha 1.0.0

Esta é a primeira versão completa da Trilha, a V1. Ela acompanha a pesquisa inteira: planejar, importar, preparar,
explorar, analisar e escrever.

## O que você pode fazer

- **Planejar antes de coletar.** A Trilha ajuda a escolher o delineamento, faz o sorteio e calcula quantas amostras
  coletar. Ela também entrega a planilha de coleta, que volta pronta para a análise.
- **Preparar os dados sem mexer na planilha.** Cada etapa fica anotada. Você pode desligar uma etapa ou mudar a ordem.
- **Analisar por cliques.** O menu vai do teste t à PERMANOVA. A tela mostra a tabela, a figura, os pressupostos e o texto.
- **Ver o código de cada análise.** Ele usa a ClaRa, com funções em português. O R comum também aparece.
- **Levar tudo para o RStudio.** Uma ou várias análises saem num só Projeto R. Clique em Render e o Word fica pronto.
- **Experimentar no Laboratório de conceitos.** Os simuladores mostram por que os testes funcionam.

## O que mudou nas últimas versões

- Você escolhe as colunas de uma base derivada e a ordem das categorias. Tabelas, figuras e textos seguem essa ordem.
- Corrigiu uma célula no Excel? Importe de novo: se as colunas são as mesmas, o preparo pode ficar.
- O menu tem nomes mais simples, e a Ajuda tem busca.

## O que ela promete

- Os nomes das telas e das funções não mudam durante a V1. Os projetos que você exportar continuam valendo.
- Ela usa a ClaRa 0.46.0, que o instalador já traz.

## O que ainda não faz

- Os mapas têm um projeto próprio e não entram no projeto com as outras análises.
- É um conjunto de dados por vez. Se você tem duas tabelas, ponha as duas na mesma aba, com uma coluna vazia no meio, e
  crie uma base derivada para cada uma.
- O conjunto `cpue_tubarao` ainda não traz a unidade da CPUE. Escreva só "CPUE", sem supor a unidade.

## Como atualizar

Feche a Trilha e reinicie o R (Ctrl+Shift+F10 no RStudio). Depois, rode:

```r
source("https://raw.githubusercontent.com/cluberufpa/trilha/main/instalar_trilha.R")
```
