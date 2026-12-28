---
name: refinar-delineamentos-catalyser
description: Refinar telas, navegação e apresentação dos delineamentos da Trilha/CatalyseR, incluindo observacionais, monitoramento e experimentais, preservando os controles e contratos do planejamento. Usar ao ajustar layouts, desenhos ou tabelas de coleta desses módulos.
---

# Refinar delineamentos da Trilha

Leia `AGENTS.md`, as instruções da pasta-mãe e `ARQUITETURA.md` antes de alterar
as telas. Confirme o fluxo no código atual; decisões posteriores do autor podem
substituir descrições históricas da arquitetura.

## Regra de layout por aba

Decisão posterior do autor em 30/10/2026: estenda o padrão do DIC aos outros
quatro experimentais (DBC, DQL, fatorial em DIC e parcelas subdivididas).
Nos cinco itens de tipo fixo, configuração/croqui e variáveis usam 40/60;
Ficha de campo mantém largura total e os downloads. Preserve dimensões fixas
do quadrado latino, blocos, fatores e os dois níveis de casualização das parcelas.
Os conceitos são próprios de cada delineamento, com navegação/leitura 4/8.
Não transforme subparcelas em réplicas independentes do fator principal.
Metodologia permanece enxuta e compartilha seus textos com o Word; o formato
não foi considerado definitivo pelo autor. A rota legada sem tipo fixo continua
com sua grade anterior. Esta decisão amplia a exceção de croqui combinado abaixo.

Decisão específica do autor em 30/10/2026: no **DIC**, a aba de valor interno
`Croqui` reúne **Configurações do planejamento e croqui**, com os controles
à esquerda (40%) e o croqui à direita (60%). Em telas estreitas, empilhe os
dois. Essa decisão substitui a regra ampla abaixo somente nessa aba do DIC;
Variáveis do experimento continua separada e Ficha de campo usa largura total.
No DIC, Variáveis do experimento usa 40% à esquerda para unidade, medições
e coerência e 60% à direita para declaração das variáveis. Use linhas compactas
com um único cabeçalho e sem molduras individuais: nome por extenso, nome
reduzido, tipo de dado e unidade. Faixa e descrição opcionais ficam na linha
seguinte. Ficha de campo mostra somente a planilha e os downloads, sem subabas,
em largura total, com altura natural e dez linhas por página. O dicionário e
guia de análise alimentam a apresentação metodológica (valor interno `Descrição`),
dividida em **Relato do delineamento** e **Modelo de referência**. Use textos
compactos, sem repetir a minuta ou listar pendências extensas, para que as duas
sub-abas caibam nas janelas usuais de computador sem ocultar conteúdo. Os mesmos
parágrafos alimentam o DOCX do DIC. Word usa botão azul; planilha e Projeto R,
verde. Preserve a distinção entre planejamento e resultados;
o modelo de referência deve acompanhar o tipo da resposta e a dependência entre
registros. O dicionário continua disponível nos arquivos exportados.
O botão Usar esta ficha nas análises foi retirado dessa aba do DIC. Seus
quatro downloads ficam na Ficha de campo, com os mesmos IDs e handlers.
Conceitos de apoio do DIC usa o material próprio de `modules/conceitos_dic.R`,
com onze tópicos e navegação/leitura em duas colunas 4/8. Preserve o caráter
didático e somente de leitura dos esquemas; não aplique exemplos ao formulário.

- **Desenho** usa uma área única com a largura disponível do módulo. Isso vale
  também para **Croqui** nos experimentais e para todas as suas variantes e
  subabas, incluindo calendários e visitas por local. Explicações e legendas
  podem ficar acima ou abaixo do desenho, sem uma coluna lateral obrigatória.
- **Tabelas de coleta** também usa uma área única em largura total, incluindo
  suas subabas. Os nomes internos legados **Ficha do delineamento** e
  **Ficha de campo** seguem a mesma regra. Preserve paginação, busca, contadores
  e controles já existentes. O padrão é **10 linhas por página**, em todas as
  variantes, incluindo **Transversal comparativo → Dois fatores — fatorial
  cruzado**. Preserve todas as linhas restantes pela paginação; não limite os
  dados da coleta a dez registros.
- Essas abas são **exceções explícitas à regra de duas colunas iguais**. Não
  acrescente uma coluna vazia, uma moldura dupla ou o aviso de limite dos dois
  painéis. Não comprima desenhos ou tabelas para acomodar explicações ao lado.
- Nas demais abas, preserve a composição aprovada de cada módulo. A exceção de
  Desenho e Tabelas não autoriza reorganizar Definições ou apagar configurações.

Use a marca compartilhada `data-planejamento-layout="amplo"` para que o
controlador de layout reconheça essas áreas e suas subabas. Evite regras
dependentes do texto visível ou de IDs gerados. Nos experimentais, mantenha
configuração e exportação acessíveis abaixo dos resultados amplos, conservando
os próprios controles e seus valores.

Desenhos devem preservar proporções e mostrar o conteúdo inteiro; não use
recorte ou distorção para caber. Use a largura disponível com altura proporcional;
não reduza a figura inteira a uma miniatura para caber na altura. Composições
extensas podem seguir na página, sem rolagem interna do desenho nem o aviso
de limite dos dois painéis. Mantenha a consulta ampliada quando existente.
No Desenho do transversal, use **1,62 vez o encaixe integral na janela**
(`data-planejamento-escala="1.62"`): corresponde à redução de 10% do tamanho
anterior de 1,8 vez, aprovada pelo autor. Limite à largura disponível e preserve
a altura proporcional e a continuidade na página. A regra inclui a variante
de dois fatores; não altere os esquemas da aba Tipo ao ajustar esse desenho.
Não retire explicações essenciais nem
altere contagens para resolver um problema de apresentação.

## Fontes e conferência

Os módulos principais ficam em `inst/app/modules/mod_planejamento_observacional.R`,
`mod_monitoramento.R` e `mod_experimental_design.R`. As regras compartilhadas
estão em `inst/app/www/planejamento-observacional.css` e `.js`.

Preserve IDs, nomes internos das abas, vínculos reativos e contratos de ficha,
desenhos, planilhas e exportações. Confira na interface as variantes e subabas
afetadas, alternando entre elas e mantendo dados preenchidos. Verifique largura
total, proporção das imagens, paginação, redimensionamento e sidebar aberta ou
recolhida. Use capturas na mesma escala para comparar o acabamento.
