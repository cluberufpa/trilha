# Teste: escolher colunas e ordenar categorias (Trilha 0.3.61)

Uns 10 minutos. A planilha de ensaio, com dados inventados, está em `inst/app/tests/dados/Duas-tabelas.xlsx`: duas tabelas
na mesma aba, com uma coluna vazia no meio.

## 1. A ordem na Base Compartilhada

1. Importe a planilha. As seis colunas aparecem juntas; a tabela dos tanques termina antes, com linhas vazias.
2. Em **Preparar base compartilhada**, clique em **Ordenar categorias**. Escolha `tamanho` e deixe Pequeno, Médio, Grande.
3. Clique em **Aplicar** e em **Adicionar etapa do preparo**.

## 2. Uma base para cada tabela

1. Em **Preparar bases derivadas**, crie "Tanques". Em **Variáveis e categorias**, **Escolher colunas**, deixe `tanque`, `racao` e
   `ganho_g`. Salve e recalcule.
2. Em **Tratar dados faltantes**, remova as linhas sem `tanque`. Ficam 18 linhas.
3. Em **Ordenar categorias**, ponha `racao` em Controle, Média proteína, Alta proteína. Salve, recalcule e finalize.
4. Crie "Feiras" com `feira`, `tamanho` e `preco_kg`. Finalize.

## 3. As análises e o Word

1. Na **ANOVA de um fator**, compare `ganho_g` por `racao` na base Tanques e adicione ao Projeto R.
2. Faça o mesmo com `preco_kg` por `tamanho` na base Feiras.
3. Baixe o projeto e gere o Word. As tabelas e as figuras têm de estar na ordem que você escolheu.
4. No `analise.R`, cada ordem é uma linha só, com `factor(..., levels = ...)`.

## 4. Quando a ordem se desfaz

Na base Tanques, reabra o preparo e acrescente **Padronizar texto** em `racao`, em minúsculas. Recalcule: a receita avisa que a ordem se
desfez. Remova a etapa.

## 5. A Ajuda

Leia "Importar a planilha" (duas tabelas na mesma aba) e "Preparar os dados" (a ordem das categorias). Está claro para um aluno?
