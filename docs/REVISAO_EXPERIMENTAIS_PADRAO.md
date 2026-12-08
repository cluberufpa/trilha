# Padrão dos cinco delineamentos experimentais

Revisão de 30/10/2026, a pedido do autor: usar o DIC como referência de
organização para DBC, quadrado latino, fatorial em DIC e parcelas subdivididas.
As diferenças científicas e as restrições de cada sorteio permanecem explícitas.

## Organização

Os cinco itens de tipo fixo apresentam as mesmas cinco abas:

1. **Configurações do planejamento e croqui**: formulário à esquerda (40%) e
   croqui à direita (60%). Campos dos fatores e dimensões são agrupados em linhas
   nos formulários mais extensos. O quadrado latino conserva a dimensão k × k.
2. **Variáveis do experimento**: unidade, medições e coerência à esquerda (40%);
   respostas em linhas compactas à direita (60%). Os nomes separados por vírgula
   vêm preenchidos; unidades, tipos, descrições e nomes reduzidos permanecem
   ligados à resposta ao reordenar a lista. O botão de envio a análises não é
   exibido nesses formulários.
3. **Ficha de campo**: largura útil inteira, dez linhas por página, sem subabas
   redundantes. Word azul; Excel e Projeto R verdes; CSV preservado.
4. **Metodologia**: Relato do delineamento e Modelo de referência, com conteúdo
   condicionado ao delineamento e compartilhado com o DOCX. O autor ainda
   pretende rever esse formato; esta revisão apenas mantém a estrutura enxuta
   e corrige a referência científica de cada caso.
5. **Conceitos de apoio**: navegação 4/12 e leitura 8/12, com oito tópicos em cada
   um dos quatro delineamentos. O DIC conserva os onze conceitos aprovados.
   Esquemas ilustram blocos, quadrado latino, combinações e parcelas, sem
   modificar o plano preenchido. Exemplos de mensuração, subamostragem e perdas
   são compartilhados quando pertinentes.

As colunas se empilham em telas estreitas, preservando o conteúdo sem corte.
O invólucro comum evita somar um segundo intervalo entre conceito e abas.
O quadro externo Relatório e Projeto R foi retirado dos quatro itens, como já
ocorria no DIC. A rota legada do módulo sem `tipo_fixo` conserva sua grade.

## Diferenças preservadas

| Delineamento | Sorteio e identificação | Referência de análise |
| --- | --- | --- |
| DBC | Um exemplar de cada tratamento por bloco; Bloco acompanha a coleta. | Tratamento e bloco no modelo aditivo. |
| DQL | Uma ocorrência por tratamento em cada linha e coluna. | Tratamento, linha e coluna, sem interações na referência aditiva. |
| Fatorial em DIC | Todas as combinações; Fator_A e Fator_B em colunas separadas. | Efeitos dos dois fatores e interação. |
| Parcelas subdivididas | Sorteio de parcelas dentro de blocos e de subparcelas dentro da parcela. | Erro entre parcelas distinto do erro entre subparcelas. |

`planejamento_experimental.R` centraliza nomes, conceitos introdutórios e
referências de modelo. `conceitos_experimentais.R` fornece os oito tópicos e os
esquemas. `metodologia_dic.R` mantém suas funções legadas, agora reutilizadas com
o tipo real do plano. Não há novo motor de análise, teste ajustado, alfa
predefinido ou promessa de preenchimento automático de uma análise não validada.
Respostas não contínuas e dependência adicional continuam condicionando os textos.

O fatorial obtém Fator_A/B das combinações e da ordem sorteada, sem separar
rótulos por hífen. Em parcelas subdivididas, Parcela e Subparcela são IDs
estáveis dentro da geração; UE mantém seu valor anterior e identifica o registro
da subparcela. O relato distingue número de parcelas e de subparcelas. A ficha
não apresenta cada subparcela como uma nova réplica independente do fator
principal, e o README do Projeto R explicita essa distinção. Grade insuficiente
nesse gerador passa a produzir o aviso já usado nos demais.

As colunas estruturais chegam à coleta e aos arquivos Excel/ZIP, além dos
metadados de identificação da ficha. A edição da lista de respostas atualiza as
colunas vazias e o relato, sem mudar tratamento, posição ou identidade das
unidades. Os namespaces e valores internos Croqui/Descrição foram preservados.

## Conferência

- `test_experimentais_padrao.R`: restrições de bloco/linha/coluna, combinações,
  IDs de parcelas, dimensões insuficientes, respostas herdadas, tipos, metadados
  após reordenação, texto e equação no DOCX, colunas e linhas no Excel, medições
  repetidas, atualização sem novo sorteio e rota legada sem tipo fixo.
- `test_experimentais_padrao.cjs`: Chrome, prévia e aplicação completa. Cinco abas,
  proporção 40/60, larguras 1573/1366/700, variáveis, ficha paginada, quatro
  downloads por delineamento e navegação pelos 32 conceitos. O teste compara a
  alocação pelos dados da ficha, porque a imagem do croqui pode ser renderizada
  novamente em outra dimensão depois de redimensionar a janela.
- Na aplicação completa, confere a sidebar aberta/recolhida e os cabeçalhos
  estruturais da coleta. Capturas e arquivos em
  `outputs/experimentais-padrao/completa/`; a prévia fica na pasta superior.
- Regressão: `test_dic_respostas.R`, `test_dic_planejamento.cjs` e
  `test_dic_conceitos.cjs` concluíram as asserções, preservando o DIC. Os processos
  de testes R voltaram a encerrar com código 1 após as mensagens OK, sem
  diagnóstico adicional; os testes Chrome concluíram com código zero.
- A execução integrada final concluiu novamente após os ajustes de alinhamento,
  relato de parcelas e README. A inspeção do ZIP confirmou os cinco campos de
  hierarquia e o aviso de que uma linha é uma subparcela. O DOCX final apresenta
  seis parcelas e 18 subparcelas no cenário de teste. Fatorial e parcelas
  subdivididas foram renderizados no Microsoft Word: ambos têm uma página,
  com fórmulas legíveis. Prévia visual em `fatorial-word.png` e
  `split_plot-word.png`, na pasta das capturas integradas.

Limites: não há garantia de que formulários extensos caibam verticalmente em
toda resolução; eles continuam na página, sem corte, especialmente em telas
estreitas. Zoom nativo do navegador não foi certificado nesta revisão. A forma
editorial da metodologia permanece aberta à revisão posterior do autor.

## Ficha de campo do DBC — revisão de 31/10/2026

No DBC, os quatro controles de download foram movidos para uma coluna de
240 px à direita da tabela, dentro da própria aba. São os mesmos IDs e
handlers de `mod_planejamento_variaveis_downloads_ui()`. Em telas de até
900 px, essa faixa fica abaixo da tabela.

As colunas da tabela do DBC têm 9 rem de largura, incluindo o espaço de
preenchimento e ordenação: uma referência próxima a 15 caracteres. Cabeçalhos
e células são centralizados; nomes longos quebram linha, sem apagar conteúdo.
A tabela conserva dez registros por página e rolagem horizontal local quando
há muitas variáveis. A largura dos outros delineamentos não foi alterada.

Conferência com o módulo real: sete colunas de 144 px em zoom de 100%, e
aproximadamente 144 px CSS em zoom nativo de 80%; cabeçalho e corpo alinhados,
12 registros acessíveis em duas páginas. Word, XLSX, ZIP e CSV foram baixados.
Com nove respostas, as 15 colunas continuam uniformes, a rolagem fica na tabela
e os downloads permanecem à direita. A versão de 700 px empilha os downloads,
sem transbordamento da página. Teste: `inst/app/tests/test_dbc_ficha.cjs`;
capturas e arquivos em `outputs/dbc-ficha-lateral/`.

## Ampliação das fichas compactas aos cinco experimentais — 31/10/2026

Na orientação seguinte, UE passou a ter 3,5 rem, mantendo os códigos inteiros
visíveis. As demais colunas passaram de 9 para 7,2 rem (20% menores).
O mesmo padrão da ficha DBC, incluindo os quatro downloads à direita,
foi estendido ao DIC, DQL, fatorial em DIC e parcelas subdivididas.
As classes de apresentação agora são compartilhadas (`exp-ficha-*`).
Os dez registros por página, todos os dados e os handlers continuam iguais.
O teste `inst/app/tests/test_dbc_ficha.cjs --all` verifica os cinco tipos;
o nome anterior do arquivo foi mantido como ponto de entrada compatível.
Evidências em `outputs/experimentais-fichas-compactas/`.

Conferidos os cinco tipos em zoom nativo de 100% e 80%: UE com 56 px CSS,
demais colunas com aproximadamente 115,2 px CSS, alinhamento entre cabeçalho
e corpo, valores centralizados e paginação preservada. Os quatro arquivos
de cada tipo foram baixados (20 downloads), e as cinco fichas se adaptaram
à janela de 700 px. O DBC também foi conferido com nove respostas e 15 colunas.
Os cabeçalhos usam fonte de 13 px para conservar a leitura nas colunas menores.

## Referências conferidas

A referência aditiva de blocos segue o [NIST: randomized block designs](https://www.itl.nist.gov/div898/handbook/pri/section3/pri332.htm).
A organização e as restrições do quadrado latino seguem o
[NIST: Latin square and related designs](https://www.itl.nist.gov/div898/handbook/pri/section3/pri3321.htm).
Interação no fatorial é tratada em [Penn State: introduction to factorial designs](https://online.stat.psu.edu/stat503/Lesson05).
Os dois estratos de erro das parcelas subdivididas são discutidos em
[Penn State: randomization design, part II](https://online.stat.psu.edu/stat502/Lesson08).
As páginas Penn State foram conferidas nos resultados primários de busca;
a abertura direta retornou erro 502 nesta sessão. Os conceitos compartilhados
conservam as referências ARRIVE já presentes no material do DIC.

## DBC: cabeçalho compacto e conceitos na janela

Em 31/10/2026, a explicação do cabeçalho foi concentrada no conceito 01,
O que é e quando usar. O cabeçalho do DBC em `app.R` conserva somente o título.
O helper de `mod_n_poder.R` aceita texto ausente sem criar uma linha vazia.

Os estilos específicos em `conceitos-dic.css` compactam espaços e apresentam
os três blocos do exemplo lado a lado. Os oito tópicos mantêm todo o conteúdo,
a navegação 4/8, os exemplos, os cuidados, a orientação e as referências.
`conceitos_experimentais.R` atualiza a versão do CSS para carregar o ajuste.

`test_dbc_conceitos_janela.cjs` terminou com código 0: 32 medições dos oito
tópicos em 1536 × 864 e 1920 × 1080, com sidebar aberta/recolhida. Sem rolagem
da página, excesso horizontal, recortes internos, fontes textuais abaixo de
12 px ou erros JavaScript/Shiny. O formulário permaneceu preenchido.
Capturas e medidas: `outputs/dbc-conceitos-janela/`.

## Padrão estendido aos seis experimentais

O autor estendeu a decisão do DBC: DIC, DBC, DQL, fatorial em DIC, fatorial em
DBC e parcelas subdivididas mostram somente o título acima das abas. As cinco
explicações dos experimentais compartilhados já estavam no primeiro conceito.
O DIC conserva o tópico inicial e acrescenta a função das repetições ao resumo,
mantendo a homogeneidade no primeiro ponto. Não foram criados tópicos duplicados.

O CSS compacto foi estendido aos seis módulos. Os blocos didáticos se distribuem
lado a lado conforme a largura disponível. Os demais conteúdos, os 11 tópicos
do DIC e os oito de cada outro experimental permanecem completos.

Conferência no navegador com código 0: 51 conceitos × duas resoluções
(1536 × 864 e 1920 × 1080) × sidebar aberta/recolhida = 204 medições.
Sem rolagem da página, excesso horizontal, corte ou rolagem interna, erros
JavaScript/Shiny ou fontes textuais de interface abaixo de 12 px. Os seis
cabeçalhos e as seis definições iniciais também foram conferidos.
Capturas e medidas: `outputs/titulos-delineamentos/`.

## Conceitos: fontes maiores e coluna esquerda reduzida

A revisão aplica um ponto tipográfico a mais às fontes da lista de conceitos,
aos títulos, textos, tabelas, esquemas, legendas e referências, conservando as
cores. A navegação/leitura passa de 4/8 para 3/9 nos seis experimentais: redução
de 25% da coluna esquerda, atendendo ao pedido de pelo menos 20%, com mais espaço
para o conteúdo à direita. Os 51 tópicos e seus textos permanecem completos.

As alterações ficam em `conceitos-dic.css`, `conceitos_dic.R` e
`conceitos_experimentais.R`, com versão atualizada do CSS. O navegador terminou
com código 0 nas 204 medições dos 51 conceitos, em 1536 × 864 e 1920 × 1080,
com sidebar aberta e recolhida. Foram conferidos o incremento efetivo das fontes,
a proporção 3/9, a presença dos conteúdos e o encaixe da navegação e da leitura.
Não houve rolagem da página, excesso horizontal, recortes internos ou erros.
Evidências: `outputs/fontes-conceitos/`.

## Consolidação do padrão visual dos seis experimentais

A revisão comparou DIC, DBC, DQL, fatorial em DIC, fatorial em DBC e parcelas
subdivididas. As cinco abas, os nomes internos, as duas subabas da metodologia,
as fontes, a proporção 40/60 das configurações/variáveis, a ficha com dez linhas
por página e quatro downloads e a navegação 3/9 dos conceitos seguem o mesmo
padrão. O conteúdo próprio e as restrições de cada delineamento foram mantidos.

Foram ajustadas três diferenças: as estantes ampliadas agora atendem aos demais
tipos compatíveis; o DQL espacial ocupa melhor o painel com passo igual entre
centros nos dois eixos; os campos do DQL reversível alinham pela base. Os ajustes
dos croquis ocorrem somente na cópia visual. Prateleiras, grupos, matriz latina,
parcelas, subparcelas e sua coleta permanecem vinculados ao sorteio original.

Arquivos: `disposicao_unidades.R`, `mod_experimental_design.R`,
`experimental-disposicao.css` e as verificações de croqui/experimentais padronizados.
Os testes R de croqui amplo e de ligação dos seis delineamentos emitiram OK,
com a ressalva já conhecida do ambiente: encerramento com código 1 após OK.

O navegador terminou com código 0: 126 medições de todas as abas e das 31
combinações compatíveis de disposição, em 1536 × 864 e 1920 × 1080, incluindo
o DQL reversível. Duas checagens adicionais confirmaram o alinhamento dos
campos do crossover. Sem rolagem da página, excesso horizontal, rolagem interna
inesperada, fontes de interface abaixo de 12 px ou erros Shiny/JavaScript.
Os resumos recolhidos de ajuda continuam acessíveis por ver mais; os rótulos
de acessibilidade são preservados. O DQL 6 × 6 também foi renderizado no tamanho
do painel menor e inspecionado. A revisão HTML e seus arquivos foram conferidos.

Evidências e comparação visual: `outputs/revisao-formato-experimentais/index.html`.

## Cabeçalhos da ficha em uma linha — 01/11/2026

O limite fixo de largura foi substituído por largura calculada pelo conteúdo,
com cabeçalhos sem quebra e espaço reservado às setas de ordenação. As colunas
mantêm mínimo de 7,2 rem; somente a coluna identificada por nome `UE` usa mínimo
de 3,5 rem. Isso corrige `Período` no DQL reversível, que antes recebia o estilo
da primeira coluna, independentemente de seu nome. Nomes longos ampliam a coluna;
o excedente usa a rolagem horizontal da tabela. Dados, nomes reduzidos, paginação
e os quatro downloads não foram alterados.

Conferência: `inst/app/tests/test_cabecalhos_fichas_experimentais.cjs`, com os
seis módulos reais e o DQL reversível, nomes longos e janelas de 1536, 1920 e
700 px. Verifica uma linha de texto sem corte, alinhamento entre cabeçalho e corpo,
paginação, quatro downloads e ausência de excesso horizontal na página.
Capturas e medições: `outputs/experimentais-cabecalhos/`.

Resultado: navegador com saída 0; 21 medições aprovadas (sete casos × três
larguras), incluindo Período sem quebra e nomes reduzidos extensos.

## DQL reversível: explicação para o início da graduação — 01/11/2026

Os conceitos anteriores apresentavam o quadrado latino espacial, sem uma
explicação suficiente da aplicação reversível. Foram acrescentados dois tópicos,
logo após a apresentação: Reversível (crossover) e Cuidados no crossover.
O DQL passa de oito para dez tópicos, preservando o padrão visual e a fonte.

O primeiro explica a comparação da mesma unidade sob tratamentos diferentes,
as condições de uso e os limites para respostas irreversíveis. O esquema mostra
três tanques e três dietas ao longo de três períodos; digestibilidade é explicada
em linguagem corrente. O segundo apresenta efeito residual (carryover), intervalo
para dissipação do efeito (washout), adaptação, sorteio das sequências e dependência
entre registros. Distingue três tanques de nove registros e esclarece que um
quadrado latino não equilibra automaticamente as transições entre tratamentos.

Os tópicos existentes de estrutura, unidade, sorteio, repetições e modelo foram
ajustados para distinguir os usos espacial e temporal. Nenhum cálculo, sorteio
ou exportador foi alterado. O conteúdo não depende do modo selecionado e não
aplica o exemplo ao formulário.

Referências primárias: [Penn State STAT 502, crossover](https://online.stat.psu.edu/stat502/Lesson12),
[Penn State STAT 509, sequências e efeito residual](https://online.stat.psu.edu/stat509/lesson/15/15.3)
e [NIH, Cross-over Designs](https://researchmethodsresources.nih.gov/methods/additional).
As páginas Penn State foram conferidas pelo conteúdo indexado; a abertura direta
retornou 502/timeout. A página NIH abriu diretamente. A restrição a efeitos
persistentes também foi conferida no [NCBI Assay Guidance Manual](https://www.ncbi.nlm.nih.gov/books/NBK92013/)
pelo conteúdo indexado (a abertura direta pediu verificação de navegador).

`test_dql_crossover_conceitos.cjs` terminou com saída 0: dez tópicos, duas
resoluções (1536 × 864 e 1920 × 1080), menu lateral aberto/recolhido, total de
40 medições. Sem excesso vertical/horizontal da página, recortes, rolagens
internas ou fontes abaixo de 12 px. Foram conferidos o conteúdo, a matriz com
uma ocorrência de cada tratamento por tanque/período e a ficha antes/depois
da navegação. O plano confirmado e os campos preenchidos foram preservados.
O smoke test R emitiu OK para os dez tópicos DQL e a manutenção dos oito tópicos
dos demais tipos; o processo terminou com código 1 após OK, como nas verificações
anteriores do ambiente. Evidências: `outputs/dql-crossover-conceitos/`.

## Metodologia: fontes 20% maiores e colunas mais separadas — 01/11/2026

A revisão aplica o aumento às duas subabas da metodologia dos seis experimentais,
incluindo o DQL reversível. Os tamanhos efetivos foram medidos antes da alteração:
13 px no corpo, 12 px nos rótulos/notas/tabelas, 15,2 px nos títulos, 15 px nas
equações e 13,6 px nas subabas. Passam, respectivamente, a 15,6; 14,4; 18,24;
18 e 16,32 px. A regra das subabas é específica da Metodologia e precisa de
`!important` porque a aplicação define a fonte das abas globalmente com essa
prioridade. Os controles de fatores da aba de variáveis conservam seu estilo.

O intervalo entre colunas passa de 22 para 40 px, tanto no Texto do método
como em Modelo e hipóteses. As linhas divisórias, a ordem e as cinco seções
do método permanecem. Os rótulos do resumo superior podem ocupar mais de uma
linha para apresentar o nome completo com a fonte maior. A apresentação estreita
continua empilhando as colunas. O conteúdo e o Word não foram modificados.

Arquivos: `metodologia-experimental.css` e a versão do link em
`mod_planejamento_variaveis.R`. Conferência visual e medidas em
`outputs/metodologia-fontes-20/`; teste em `test_metodologia_fontes.cjs`.

Nos modelos com subamostras e avaliações no tempo, os intervalos verticais dos
blocos de hipóteses e pressupostos foram compactados levemente para conservar
o encaixe na janela com as fontes maiores. As divisórias continuam visíveis;
nenhum trecho é ocultado e não há redução de fonte nos cenários mais extensos.

Resultado: 80 medições consolidadas aprovadas na aplicação completa, cobrindo
dez cenários, duas subabas, duas resoluções e sidebar aberta/recolhida. Fontes
efetivas e separação de 40 px conferidas; sem excesso da página, recortes ou
rolagem interna. O navegador encerrou com saída 0 na conclusão dos cenários.
