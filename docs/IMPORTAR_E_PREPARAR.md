# Importar e preparar: da planilha desarrumada à base (sessão 22)

A sessão conferiu o caminho da planilha até a base, na tela e no Projeto R, com uma planilha desarrumada como as de campo.
Os números das análises não mudaram. A planilha é material de aula e está em
`ATIVIDADES/material_de_aula/planilha-desarrumada-exercicio/`, na pasta-mãe (`Coleta-desarrumada.xlsx` e `.csv`), gerada por `tools/gerar_planilha_desarrumada.R`: 48 peixes, 3 linhas repetidas, uma linha de total e onze
colunas, com título, linhas vazias, aba de anotações, nomes repetidos, vírgula decimal, traço, zero que é ausência,
duas formas de data, uma data impossível, grafias misturadas, hífen e três leituras de idade em formato largo.

## Quem faz o quê

A regra: a Trilha faz o frequente, e o Excel faz o resto.

| A Trilha resolve ao ler, e diz que fez | O aluno resolve na Trilha, com um passo | O aluno resolve no Excel |
|---|---|---|
| Linha dos nomes das colunas (abaixo do título) | Nomes repetidos ou difíceis: Renomear variáveis, com "Sugerir nomes simples" | Linha de total ou de média no meio dos dados |
| Separador e decimal do CSV, e os acentos | Número lido como texto: Definir tipos (aceita vírgula) | Valor com unidade na célula ("12 cm") |
| Traço, NA e n/d viram célula vazia | Espaços, maiúsculas e hífen: Padronizar texto | Data que não existe (ou Recodificar, se for uma só) |
| Linhas e colunas vazias ficam de fora | Zero que é ausência: Marcar valor como ausente | Datas do Excel misturadas com texto |
| Nome repetido ganha a posição ("Peso (g)...7") | Linhas repetidas, ausentes, formato largo | Cabeçalho em duas linhas, células mescladas |

O que a Trilha escolhe na leitura aparece à esquerda, já preenchido, e pode ser mudado. O que ela só percebe aparece
em "pontos para conferir", separado por lugar: à esquerda, no Excel, na Trilha. Cada ponto diz o que fazer.
**Nenhum valor muda sem o aluno pedir.**

## Decisões

1. **Troca de conjunto.** Com trabalho feito, a tela avisa antes, lista o que se perde (etapas, bases, análises,
   textos) e oferece cancelar, ir gerar o Projeto R ou trocar. Cancelar não muda nada. Sem trabalho feito, a
   troca é direta. Arquivo que não abre não apaga o trabalho. Mudar a leitura do mesmo arquivo também é troca.
2. **Um só lugar muda o conjunto** (`trocar_conjunto()`, em `app.R`). Era a causa do alerta de coluna ausente: a
   planilha nova aparecia por um instante com as colunas da antiga.
3. **O código que a tela roda é o que o projeto escreve,** também no preparo. Padronizar texto, agrupar e sumarizar,
   contingência e marcar ausente rodam o próprio código da receita.
4. **O projeto leva a tabela já lida,** sem o título e sem as linhas vazias. O roteiro diz o que ficou de fora, e o
   arquivo original fica com o aluno. A receita começa em Renomear.
5. **Hífen no nome do grupo:** a ClaRa aceita desde a 0.45.0 ("Pescada-amarela"). Só recusa o traço entre espaços
   ("A - 1"), que separa os dois grupos de uma comparação. A tela avisa na importação e na análise.
6. **A base compartilhada mudou:** aparece um aviso com as bases derivadas a recalcular e as análises a executar de
   novo. O Projeto R não sai com resultado antigo.
7. **Dois tratamentos novos,** porque a planilha pedia: "Marcar valor como ausente" e "Trocar hífen por espaço".
8. **A planilha desarrumada é material de aula** (professor, 28/12/2026): não entra na ClaRa nem ganha botão na tela Importar.
   O professor a entrega, e o aluno a importa como importaria a dele. Os testes usam uma cópia, em
   `inst/app/tests/dados/`.

## Erros que a planilha mostrou, já corrigidos

- Um segundo arquivo, enviado depois de passar por outra tela, não mostrava as suas opções e não era lido.
- A vírgula decimal, ao empilhar ou definir tipos, podia virar vazio sem aviso.
- A dicotomização dava 0 a quem não tinha o dado; agora fica vazio.
- Em Subir e Descer, a etapa escolhida podia trocar; e Remover sem etapa escolhida não dizia nada.
- No roteiro com várias análises, uma biblioteca do preparo podia aparecer duas vezes.
- Os comentários da receita diziam "Calcula ou transforma" para quase tudo; agora dizem o que o passo faz.

## Testes

- `test_importacao_mensagens.R`: a leitura, cada mensagem e a troca de conjunto (cancelar, projeto, trocar).
- `test_preparo_planilha_suja.R`: tela e código dão a mesma base em 49 preparos: a trilha inteira, sem cada etapa,
  com as vizinhas trocadas, e os outros tratamentos.
- `test_clara_projeto_render.R`, caso `suja`: três análises, a base compartilhada e duas derivadas (filtrar com
  sortear; agrupar e sumarizar). O roteiro roda em sessão limpa, com os números da tela, e gera o Word.
  Para rodar só ele: `CLARA_ROTAS=varias_clara CLARA_CASO=suja`.
