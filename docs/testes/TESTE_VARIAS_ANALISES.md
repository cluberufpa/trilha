# Teste do professor: um projeto com várias análises

Para o fim da fila de sessões. Leva cerca de 20 minutos: três análises, duas bases, um projeto. Marque o que
passou e escreva embaixo o que estranhou; a sessão 22 começa por aqui.

## Antes de começar

Instale a Trilha de novo (com o R recém-aberto, sem a Trilha rodando) e abra com `trilha::run_app()`.

- [ ] Em **Sobre**, a versão é a 0.3.51 ou mais nova. O instalador não fala mais em EAPADados.

## 1. As duas bases

1. **Preparar Dados > Importar Dados**: "Conjuntos de exemplo", ClaRa, `pinguins`. São 344 linhas.
2. **Preparar Dados > Preparar Bases Derivadas**: nome "Só os Adélia", **Criar e preparar**.
3. Grupo de ações "Recortes e resumos", ação "Filtrar linhas", coluna `especie`, manter `Adelie`.
   **1. Salvar etapa na receita**, **2. Recalcular dados** e, na aba 3, **Finalizar Preparo**.

- [ ] A derivada tem **152 linhas**.

## 2. As três análises

Em cada uma: **Executar análise**, depois a aba **2. Adicionar ao Projeto R** e **Adicionar Novo Resultado**.

| Análise | Base | Escolhas | O que deve aparecer |
|---|---|---|---|
| ANOVA de um fator | compartilhada | resposta `comprimento_nadadeira_mm`, fator `especie`, método automático | F(2, 339) = 594,80; médias 190,0, 195,8 e 217,2 |
| Teste t de Student | **Só os Adélia** | duas amostras, `massa_g` por `sexo`, variâncias iguais | t(144) = -13,13; diferença de -674,66 g |
| Regressão linear simples | compartilhada | `massa_g` em função de `comprimento_nadadeira_mm` | inclinação de 49,69; R² = 0,759 |

- [ ] Os três resultados conferem.

## 3. A Comunicação de Resultados

- [ ] O esboço lista as três análises, cada uma com a sua base.
- [ ] Em **2. Execuções registradas**, Subir e Descer mudam a ordem no esboço.
- [ ] Em **4. Saída planejada**, o botão baixa o projeto.

## 4. No RStudio

Extraia o zip, abra o `.Rproj` e depois `R/analise.R`.

- [ ] As seções são: 1 a 3 (ambiente, planilha, bases), 4 a 6 (uma por análise) e 7 (registro).
- [ ] O roteiro roda inteiro (Ctrl+Alt+R), sem erro.
- [ ] Reinicie o R, rode as seções 1 a 3 e pule direto para a 6: a regressão roda sem as outras.
- [ ] Os nomes se entendem: `resultado_comprimento_nadadeira`, `resultado_massa_t`, `resultado_massa_reta`.
- [ ] Os números são os da tabela acima.

Abra `relatorios/relatorio.qmd` e clique em **Render**.

- [ ] O Word tem um só "Resultados", com três subtítulos, e uma só lista de referências.
- [ ] Tabelas de 1 a 6 e figuras de 1 a 3, numeradas em sequência e citadas certo no texto.

## 5. Se sobrar tempo

- [ ] Desmarque uma análise em "Incluir esta execução no relatório" e baixe de novo: ela sai do Word e fica
  no roteiro.
- [ ] Abra e rode um projeto com várias análises que você exportou numa versão antiga. Ele deve rodar como antes.

## O que eu decidiria com você

- Os subtítulos no Word são os nomes que você deu ao registrar. O nome sugerido usa o nome da coluna
  (`massa_g por sexo`). Serve, ou deveria usar os rótulos?
- O relatório sai completo, e o aluno apaga o que não couber. Faz falta escolher na tela?

## Anotações

