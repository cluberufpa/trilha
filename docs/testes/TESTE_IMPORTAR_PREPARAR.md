# Teste do professor: importar e preparar

Para o fim da fila de sessões. Leva cerca de 20 minutos. Marque o que passou e escreva embaixo o que estranhou.

## Antes de começar

Instale a Trilha de novo (com o R recém-aberto, sem a Trilha rodando) e abra com `trilha::run_app()`. A planilha é
a `Coleta-suja.xlsx`: baixe-a em **Preparar Dados > Importar Dados**, no link "Excel" abaixo do campo do arquivo.

- [ ] Em **Sobre**, a versão é a 0.3.53 ou mais nova.

## 1. Importar

Em **Preparar Dados > Importar Dados**, envie a planilha.

- [ ] "Linha dos nomes das colunas" já vem com **5**, e a prévia tem **52 linhas** e 11 colunas.
- [ ] O quadro diz o que foi resolvido na leitura e traz os pontos para conferir. Um aluno entenderia o que fazer?

Abra a planilha no Excel, apague a última linha (Total), salve e envie de novo.

- [ ] Agora são **51 linhas**, e o ponto sobre o total sumiu.

## 2. Preparar

Em **Preparar Base Compartilhada**, um passo de cada vez, sempre com **Adicionar etapa do preparo**:

| Passo | Onde | Linhas depois |
|---|---|---|
| Renomear variáveis, com "Sugerir nomes simples" | Variáveis e categorias | 51 |
| Recodificar `data_da_coleta`: 31/02/2026 vira 28/02/2026 | Variáveis e categorias | 51 |
| Definir tipos: `data_da_coleta` é data; `comprimento_total_cm` e `peso_g_7` são números | Variáveis e categorias | 51 |
| Remover duplicatas, pela coluna `n_do_peixe` | Limpeza | 48 |
| Padronizar texto em `especie`: espaços, minúsculas, hífen, iniciais maiúsculas (quatro etapas) | Limpeza | 48 |
| Marcar valor como ausente: 0 em `peso_g_7` | Limpeza | 48 |
| Dados faltantes: remover linhas sem `peso_g_7` | Limpeza | 45 |

- [ ] As linhas conferem, e as espécies são três: 16 Corvina, 15 Pescada Amarela e 14 Pescada Gó.
- [ ] Desative uma etapa do meio e ative de novo: a base muda e volta. Subir e Descer levam a etapa escolhida.

## 3. Uma derivada e uma análise

1. **Preparar Bases Derivadas**: "Só as pescadas", com Filtrar linhas em `especie`, mantendo as duas pescadas. Recalcule e finalize.
2. **ANOVA de um fator** na base compartilhada: `peso_g_7` por `especie`. Execute e adicione ao Projeto R.
3. Volte à Base Compartilhada e desative uma etapa.

- [ ] A derivada tem **29 linhas**.
- [ ] Ao mudar a compartilhada, um aviso diz qual base recalcular e qual análise executar de novo.

Ative a etapa outra vez, recalcule a derivada, execute a análise e atualize o resultado.

## 4. Trocar de conjunto

Em **Importar Dados**, escolha "Conjuntos de exemplo".

- [ ] A tela avisa, lista o que se perde e oferece três saídas.
- [ ] **Cancelar** deixa tudo como estava: arquivo, etapas, base e análise.
- [ ] **Ir gerar o Projeto R** leva à Comunicação, também sem perder nada.

## 5. No RStudio

Baixe o projeto, extraia o zip, abra o `.Rproj` e rode `R/analise.R` inteiro (Ctrl+Alt+R).

- [ ] Roda sem erro, e a base tem as 45 linhas da tela.
- [ ] Os comentários da receita dizem o que cada passo faz.
- [ ] O Render de `relatorios/relatorio.qmd` gera o Word.

## Se sobrar tempo

- [ ] Baixe pelo link "CSV" e envie o `Coleta-suja.csv`: a Trilha acerta sozinha o ponto e vírgula, a vírgula decimal e os acentos.

## Anotações

