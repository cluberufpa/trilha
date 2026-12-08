# DIC — configurações e croqui na mesma aba

Revisão de 30/10/2026, conforme organização solicitada pelo autor.

O DIC abre em **Configurações do planejamento e croqui** (valor interno
`Croqui`). O formulário ocupa 40% da largura útil e o croqui ocupa 60%,
descontado o intervalo entre eles. Nome, níveis, repetições, linhas, colunas,
respostas, semente e Gerar Croqui continuam sendo os mesmos inputs. Linhas
e colunas ficam lado a lado. O cartão usa fluxo de bloco para evitar a soma
das margens dos campos com o espaçamento flex do bslib.

O formulário pertence somente à aba combinada. Variáveis do experimento,
Ficha de campo, Metodologia e Conceitos de apoio permanecem acessíveis. A ficha
conserva largura total e dez linhas por página. Os quatro outros experimentais
continuam com sua grade anterior e seus controles. O quadro Relatório e Projeto R
foi retirado do DIC por solicitação do autor.

A faixa superior apresenta um conceito breve de DIC e indica a adequação a
unidades e condições ambientais relativamente homogêneas. A aba de variáveis
usa 40% à esquerda para unidade amostral, medições e coerência, e 60% à direita
para declarar variáveis. Um único cabeçalho identifica as colunas da tabela
editável. As variáveis são linhas consecutivas, sem quadros nem títulos
individuais. Nome por extenso, nome reduzido, tipo de dado e unidade mantêm
seus IDs; Faixa e descrição opcionais aparecem em uma linha complementar.
O botão Usar esta ficha nas análises foi retirado somente do DIC.

## Respostas herdadas do planejamento

O campo separado por vírgulas é ligado ao servidor de variáveis por
`respostas_rv`, inclusive antes de gerar o croqui. Espaços e entradas vazias
são descartados; nomes repetidos, sem distinguir maiúsculas de minúsculas,
aparecem uma só vez. Peso, Comprimento e Produtividade produzem três linhas
preenchidas e os nomes reduzidos `peso`, `comprimento` e `produtividade`.
O tipo inicial é Quantitativa contínua, ajustável pelo autor; o papel é Resposta
para todas essas linhas. Tratamento continua sendo uma coluna estrutural.

Um cadastro por nome planejado conserva metadados quando a lista muda de ordem,
quando o croqui é gerado novamente e quando uma resposta retirada é recolocada.
As edições dos campos escrevem nesse cadastro sem reconstruir o formulário a
cada tecla. A quantidade acompanha a lista e admite respostas adicionais,
mas não pode omitir as respostas ainda declaradas no planejamento.
Nome reduzido personalizado, unidade, faixa, descrição e tipo são preservados.

Coleta, dicionário, ficha e downloads usam a mesma especificação, sem nomes
genéricos de respostas que já foram declaradas. No DIC, editar o campo de
respostas atualiza a lista do relato e as colunas vazias do resultado, sem novo
sorteio nem alteração de UE, posição, tratamento ou repetição. O relato enumera
as respostas no plural quando houver mais de uma.

Ficha de campo apresenta a planilha diretamente, montada por
`mod_planejamento_variaveis_ficha_ui()`, sem uma navegação secundária.
O conteúdo do dicionário e do guia de análise complementa a aba Metodologia,
abaixo do relato do delineamento, por `mod_planejamento_variaveis_metodologia_ui()`.
O rótulo anterior Descrição passa a Metodologia somente no DIC; seu valor interno
`Descrição` é preservado. A própria saída `planilha` do módulo de variáveis é
reutilizada na ficha, em largura total e com altura natural. O dicionário técnico
permanece nos downloads; sua antiga tabela na metodologia foi substituída pela
apresentação descrita abaixo.
A planilha possui as colunas do sorteio e as variáveis declaradas, como nos
downloads; dez linhas por página mantêm o restante disponível. A saída anterior
`table_unidades` permanece inalterada nos outros experimentais.

Word, Excel, Projeto R e Dicionário CSV passam para Ficha de campo. A função
`mod_planejamento_variaveis_downloads_ui()` reutiliza os namespaces originais,
e `incluir_downloads = FALSE` evita duplicá-los na aba de variáveis. Os handlers
continuam no servidor de variáveis. Os argumentos `delineamento_rv` e
`em_colunas` são capturados no início do servidor para que sua avaliação tardia
não use o último item do laço de criação dos módulos. Essa captura mantém a
prévia e os downloads ligados ao próprio sorteio do DIC.

Em largura de até 767,98 px, formulário e croqui se empilham. O desenho tem
altura mínima de 360 px e continua na página, para evitar a compressão pelo
controlador que calcula o espaço restante da janela.

## Conferência

- `Rscript tmp/dic-layout-previa.R`: prévia isolada com os módulos e servidores
  reais, incluindo o planejamento de variáveis e os cinco sorteios experimentais.
- `node inst/app/tests/test_dic_planejamento.cjs`: Chrome, 1573 × 950,
  1100 × 850 e 700 × 900. Confere proporção 40/60, alinhamento, ausência de
  transbordamento, botão visível nas duas janelas amplas e empilhamento.
- Cenário: Ração com três níveis, quatro repetições, grade 4 × 3, respostas
  Peso e Comprimento, semente 2027. Repetir a semente preserva a imagem;
  ficha apresenta dez e depois duas linhas. Nome de variável e semente
  permanecem ao alternar abas; descrição mantém o fator informado.
- DBC, DQL, fatorial e parcelas subdivididas continuam gerando croquis e
  exibindo suas fichas pela grade ampla anterior.
- A aba de variáveis foi conferida em duas colunas, com rótulos completos e
  retenção do nome ao habilitar Faixa e descrição. Os quatro downloads aparecem
  apenas em Ficha de campo, com um ID por botão. Excel, CSV e ZIP foram baixados
  no Chrome; a planilha contém as 12 unidades do sorteio e `massa_final`, o CSV
  contém Massa final e o ZIP inclui a planilha. A geração Word não foi executada;
  seu botão conserva o handler de download. A leitura R do Excel e do ZIP
  concluiu as asserções e apresentou saída não zero ao encerrar, sem diagnóstico.
- A conferência do refinamento verifica a proporção 40/60 e os quatro campos
  alinhados em cada variável, sem sobreposição, além da ausência do botão
  retirado e da retenção dos valores após habilitar os campos opcionais.
- A tabela editável tem um único cabeçalho e nenhuma moldura por variável.
  Planilha e dicionário não aparecem na aba de variáveis. A ficha não possui
  subabas; a metodologia apresenta as mesmas variáveis sem tabela técnica. A troca entre
  Ficha de campo e Metodologia conserva os dados e o relato; a planilha mantém
  dez mais duas linhas no cenário de teste e o cabeçalho inclui `massa_final`.
- `test_dic_respostas.R` cobre três nomes herdados, ausência de colunas genéricas,
  todas as linhas com papel Resposta, metadados após reordenação e restauração,
  respostas adicionais e atualização do resultado sem mudar a alocação.
- O teste de navegador parte de Peso, Comprimento e Produtividade e confere a
  quantidade automática. Adiciona Sobrevivência sem gerar outro croqui, reordena
  os nomes e retira/recoloca Peso, preservando unidade e nome reduzido próprios.
  Confere os nomes nos cabeçalhos da coleta, no CSV e no relato metodológico.
- Sintaxe R e JavaScript conferidas. Capturas e medidas:
  `outputs/dic-planejamento/`.

A conferência integrada posterior concluiu na aplicação completa com
`node inst/app/tests/test_dic_planejamento.cjs http://127.0.0.1:4673 --full-app`.
Faixa conceitual, croqui, duas colunas de variáveis, ficha e downloads foram
verificados com a sidebar real, nas três larguras registradas. Capturas em
`outputs/dic-planejamento/completa/`. Os motores precisaram de mais tempo na
primeira sessão. Zooms nativos e a geração do Word não foram certificados.

## Metodologia em duas sub-abas e integração Word (revisão final)

Por solicitação posterior do autor, a apresentação longa foi substituída por
**Relato do delineamento** e **Modelo de referência**. A primeira reúne o relato
e a mensuração, com nomes, unidades, protocolos e faixas efetivamente declarados.
A segunda reúne a equação aplicável, análise prevista, hipótese, pressupostos e
uma frase sobre decisões analíticas ainda abertas. Não há mais lista extensa de
pendências nem repetição em uma seção Texto-base para Material e métodos.
O modelo usa duas colunas em telas amplas; em telas pequenas, o conteúdo segue
em fluxo natural, sem recorte ou barras internas para disfarçar o excedente.

`metodologia_dic_conteudo()` fornece os mesmos parágrafos para os dois outputs
e para `metodologia_dic_exportar_docx()`. O relato considera os nomes editados
das variáveis, inclusive antes de visitar as sub-abas. O handler Word do DIC
exporta as duas seções com `officer`, dependência já existente, sem chamar Quarto.
As demais rotas Word não foram alteradas. O dicionário continua disponível no
Excel/CSV/ZIP. Word usa `btn-primary`; planilha e Projeto R usam `btn-success`.

`test_dic_respostas.R` confere a correspondência dos parágrafos, dos nomes, das
unidades, do protocolo e da equação no DOCX real, além das condições estatísticas
anteriores. O teste de navegador baixa também o Word e mede o limite inferior
de cada sub-aba em 1573 × 950, 1366 × 768 e 1100 × 850; em 700 × 900 verifica a
ausência de transbordamento horizontal. As capturas se chamam
`metodologia-relato-*.png` e `metodologia-modelo-*.png`.

Conferência final: prévia e aplicação completa concluíram o teste Chrome com
código zero. Nas três janelas de computador, o limite inferior do conteúdo
integral de cada sub-aba ficou dentro da janela, incluindo a sidebar real.
As cores dos botões foram conferidas também por captura. Os quatro downloads
foram concluídos; `metodologia.docx`, baixado na aplicação completa antes de
abrir a Metodologia, foi renderizado no Microsoft Word em uma instância oculta.
O documento possui uma página, com equação legível e as duas seções, e a imagem
da prévia Word foi inspecionada. Os testes R concluíram as asserções de igualdade
dos textos exportados e de condicionamento estatístico; o ambiente voltou a
encerrar o R com código 1 depois das mensagens OK, sem novo diagnóstico.
Arquivos: `outputs/dic-planejamento/completa/metodologia.docx` e `.pdf`;
prévia visual do documento em `outputs/dic-planejamento/metodologia-word.png`.

## Histórico: apresentação inicial para leitura e redação científica

O relato original do delineamento foi mantido. Abaixo dele, a tela apresenta
duas colunas: **Respostas e mensuração**, com nomes, tipos, unidades, descrições
e faixas declaradas; e **Plano de análise estatística**, com modelo e orientação
condicionais. As colunas se empilham em largura inferior a 992 px, sem recorte
nem rolagem interna. A seção **Texto-base para Material e métodos** combina as
declarações em prosa selecionável, para adaptação ao artigo. A lista de detalhes
pendentes considera as informações ausentes e mantém explícitas decisões ainda
não oferecidas pelo formulário, como contrastes e nível de significância.

`modules/metodologia_dic.R` usa somente a especificação e o plano recebidos.
Para respostas contínuas, sem dependência declarada, apresenta o modelo de
efeitos fixos de um fator, seus termos, pressupostos, hipótese global e os graus
de liberdade residuais N − t derivados das UEs do sorteio. Não há teste ajustado
nem valores-p. Sem replicação ou com menos de dois tratamentos, a comparação
usual por ANOVA não é prometida. Com subunidades mantidas individualmente ou
medições repetidas, a equação de erros independentes é suprimida e a orientação
preserva o agrupamento ou a dependência temporal. Médias por UE preservam a UE
como réplica. Contagens, respostas binárias, categorias, datas e identificadores
recebem orientações próprias; não entram automaticamente na referência gaussiana.

Não há novo motor de análise, escolha automática de teste final ou alfa predefinido.
O texto permanece no tempo do planejamento. A apresentação e a exportação Word
desta versão inicial foram substituídas pela revisão em duas sub-abas acima.

Referências conferidas em 30/10/2026: [modelo e pressupostos do NIST/SEMATECH](https://www.itl.nist.gov/div898/handbook/ppc/section2/ppc231.htm),
[DIC no NIST](https://www.itl.nist.gov/div898/handbook/pri/section3/pri331.htm),
[famílias binomial e Poisson no R](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/family.html)
e [binomial negativa no MASS](https://stat.ethz.ch/R-manual/R-devel/library/MASS/html/glm.nb.html).

Verificação desta revisão: `test_dic_respostas.R` concluiu as asserções para
metodologia reativa, unidade/protocolo, contagens, medidas repetidas, subunidades,
ausência de replicação, demais tipos e escape de texto informado pelo usuário.
O processo voltou a encerrar com código 1 depois das mensagens OK, sem diagnóstico
adicional. O teste de navegador cobre ausência da tabela técnica, três respostas,
9 graus de liberdade residuais para 12 UEs/3 tratamentos, texto-base, pendências,
empilhamento, exportações e alteração para medições repetidas. Capturas em
`outputs/dic-planejamento/` e `outputs/dic-planejamento/completa/`.
A execução integrada desta revisão concluiu na aplicação completa, incluindo
o cenário de avaliações repetidas, as larguras 1573/1100/700 px, a preservação
de metadados e os downloads Excel/CSV/ZIP. A captura final foi inspecionada
com a sidebar real e mantém o intervalo superior já aprovado pelo autor.
