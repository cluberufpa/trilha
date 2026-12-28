# Arquitetura da Trilha — mapa de entrada

**Verificado em:** Trilha 0.3.58, 28/12/2026.

## Como ler este documento

- **O que vale hoje** está nesta primeira parte, em [Onde fica cada responsabilidade](#onde-fica-cada-responsabilidade)
  e em [Três contratos entre telas](#três-contratos-entre-telas).
- **As seções com data no título são diário:** contam como cada tela ficou naquele dia, com o nome que a ferramenta tinha
  (CatalyseR, até 8/10/2026). Quando uma delas contradiz o código, vale o código.
- As decisões de cada análise ficam em `docs/`, um arquivo por análise; a ordem do trabalho, em `docs/PLANO_V1.md`.

### O que toda tela de análise segue (0.3.58)

- **Três colunas, uma regra só.** `colunas_analise()`, em `paineis_sob_demanda.R`: configuração, resultado, como ler. A
  regra de empilhar está em `www/layout-sidebar.css` (`.trilha-colunas`) e olha a largura da tela de análise, e não a da
  janela, porque a barra lateral toma parte dela: com 900 px ou menos, uma coluna embaixo da outra. Tela nova usa a
  função; não escreve larguras próprias.
- **As mesmas palavras.** Resposta, Grupos, Preditor, Primeira medida (antes) e Segunda medida (depois); Base
  Compartilhada e Bases Derivadas; Executar análise; Adicionar ao Projeto R. Nas abas: Resultado, Figura, Diagnósticos, Script.
- **O cartão "Relatório e Projeto R"** é um só, `escolha_card_projeto()`, em `escolhas_distancia.R`.
- **Ajuda e Sobre** ficam em `mod_ajuda.R`, um assunto por entrada. Caminho de menu se escreve `[[Menu > Tela]]`, e
  `test_nomes_e_menus.R` falha se a tela citada não existir. O mesmo teste falha se o nome antigo voltar a uma tela, a um
  molde, a uma planilha ou a um Word.
- **As contas de conferência** dos testes, em R comum, ficam em `tests/apoio_contas_r_comum.R`. São o motor antigo, que
  saiu do pacote na 0.3.58: a Trilha calcula pela ClaRa, e os testes comparam com ele.
- **Módulo iniciado antes dos campos:** `input$x` pode chegar vazio. Dentro de `reactive()` e `observe()`, comece por
  `req(input$x)`: um erro em `observe()` derruba a sessão inteira do aluno.

### Tendência no tempo (0.3.57, 28/12/2026)

`mod_tendencia.R`, em Regressões Lineares e MLG, no contrato das telas que vão para o Projeto R: roda
`clara::modelar_tendencia()` com a chamada de `exportacao_tendencia_clara_chamada()`. O registro
`planejamento_analises.R` leva o Monitoramento a ela. A Linear Simples aponta para lá quando o eixo X é o tempo
(`tendencia_aviso_ui()`). Decisões em `docs/TENDENCIA_NO_TEMPO.md`.

### O planejamento de Monitoramento voltou (0.3.56, 28/12/2026)

`mod_monitoramento.R` está de novo no menu dos observacionais, montado quando aberto. O guia de escolha tem 14
percursos e 12 delineamentos. A análise antiga (`mod_series_temporais.R`) não voltou. A tela usa as funções comuns
da planilha (`ficha_planejamento.R`) e o registro `planejamento_analises.R`. A covariável medida em cada linha fica
na aba `dados`; as outras, nas abas `cov_n`. O que está escrito abaixo sobre a saída vale até a 0.3.55. Decisões em
`docs/PLANEJAR_E_LABORATORIO.md`.

### Monitoramento e séries temporais saíram (0.3.28, 24/12/2026)

O planejamento Monitoramento e o menu Séries Temporais saíram da Trilha por decisão
do autor; vão para um projeto próprio. As seções abaixo que os citam descrevem até a
0.3.27. O guia de escolha tem agora quatro grupos observacionais e cinco experimentais.

### Metodologia experimental — fontes e separação das colunas (01/11/2026)

Por solicitação do autor, as duas subabas da Metodologia usam fontes 20% maiores
nos seis experimentais: texto de 13 para 15,6 px, notas/rótulos/tabelas de 12 para
14,4 px, títulos efetivos de 15,2 para 18,24 px, equações de 15 para 18 px e
subabas de 13,6 para 16,32 px. As duas grades de leitura têm intervalo de 40 px
entre colunas, antes 22 px. As linhas e as cinco seções do texto foram mantidas.
O resumo superior permite quebra dos rótulos para conservar seu conteúdo inteiro.
As regras ficam em `metodologia-experimental.css`; o link do módulo de variáveis
tem versão atualizada. A alteração é de apresentação na tela.

### DQL — conceitos do reversível/crossover (01/11/2026)

O DQL tem dez tópicos de apoio: após a apresentação, entram Reversível (crossover)
e Cuidados no crossover. São estáticos e acessíveis nos dois modos de aplicação,
sem exigir a geração do plano. `conceitos_crossover()` e seu esquema em
`conceitos_experimentais.R` explicam períodos, sequências, condições de uso,
efeito residual, washout, adaptação e dependência entre medidas. O exemplo usa
três tanques e três dietas, distinguindo nove registros de três unidades físicas.
Os tópicos existentes distinguem contagem e modelo espacial da aplicação temporal.
Fontes: Penn State e NIH. Os demais delineamentos conservam seus tópicos.
Conferência: 40 medições na aplicação completa, sem rolagem ou corte, com plano
confirmado preservado. Evidências em `outputs/dql-crossover-conceitos/`.

### Fichas experimentais — cabeçalhos em uma linha (01/11/2026)

Nas seis fichas experimentais, os cabeçalhos permanecem inteiros em uma linha.
DT calcula a largura pelo conteúdo, com mínimo compacto de 7,2 rem e expansão
para nomes longos. Somente a coluna de nome `UE` recebe a classe compacta de
3,5 rem; `Período`, no DQL reversível, conserva a largura das demais colunas.
Há espaço para a ordenação. Tabelas largas usam rolagem horizontal local,
mantendo dez linhas por página e os quatro downloads. A mudança é de apresentação:
os nomes e os dados da coleta/exportação permanecem iguais.



### Revisão do padrão visual dos seis experimentais

As seis páginas compartilham cinco abas, configurações/croqui e variáveis em
40/60, ficha ampla com dez linhas por página e quatro downloads, metodologia
para leitura e conceitos em 3/9. Os tamanhos de fonte computados foram comparados
na interface e são iguais entre os seis tipos. Cada delineamento conserva
seus campos, conteúdo, fatores e nível de casualização.

`disposicao_grade_ampla()` também adapta estantes de DIC, fatoriais e parcelas,
reconstituindo as prateleiras pela altura original sem criar blocos no DIC.
Os compartimentos de subparcelas mantêm a proporção e os contornos. No DQL
espacial, a cópia de apresentação usa o mesmo passo entre centros nos dois eixos,
conservando a matriz e os controles por linha/coluna. A geometria original e a
ficha permanecem intactas. O modo reversível mantém a linha do tempo; seus três
campos específicos alinham pela base para acomodar rótulos de duas linhas.

Conferência: 126 medições das abas/disposições nas duas resoluções, mais duas
checagens do alinhamento do crossover, com saída 0 no navegador. Revisão visual:
`outputs/revisao-formato-experimentais/index.html`.

### Experimentais — títulos compactos e conceitos na janela (31/10/2026)

Por solicitação posterior do autor, os seis experimentais mostram somente o
título acima das abas: DIC, DBC, DQL, fatorial em DIC, fatorial em DBC e parcelas
subdivididas. A definição permanece no primeiro conceito, O que é e quando usar.
Nos outros experimentais, o primeiro tópico usa `experimental_tipo_info()`; no
DIC, conserva a homogeneidade e explicita a função das repetições.
Não foram acrescentados tópicos duplicados. `planejamento_contexto_ui()` aceita
texto ausente sem acrescentar quebra de linha.

O CSS compacto dos conceitos vale para os seis experimentais, com navegação/leitura
3/9: a coluna esquerda ficou 25% menor que a anterior 4/8. As fontes da lista,
textos, títulos, esquemas, legendas e referências aumentaram um ponto tipográfico.
Os esquemas de blocos se distribuem conforme a largura disponível. Todos os
exemplos, pontos de atenção, orientações e fontes permanecem acessíveis.
A alteração abrange os cabeçalhos acima das abas; os observacionais e o
monitoramento apresentam suas explicações dentro das próprias abas de tipo.
Conferência no navegador: 51 conceitos, 204 medições, duas resoluções e sidebar
aberta/recolhida, sem rolagem ou corte. Evidências da revisão de fontes e colunas:
`outputs/fontes-conceitos/`; a revisão anterior de títulos fica em `outputs/titulos-delineamentos/`.

### Metodologia dinâmica (Prompt 4)

`modules/metodologia_experimental.R` concentra o texto do método, as versões
futuro/passado, hipóteses, modelos e GL. `mod_planejamento_variaveis.R` fornece
artigos por resposta e níveis quantitativos por fator, além dos seletores de
variável/fonte. A interface mostra as cinco seções para leitura, sem chave
Projeto/Relatório, cópia ou download separado. O conteúdo integra a seção
Metodologia do Relatório Word na Ficha de campo, com modelo e hipóteses conforme
a resposta. O planejamento usa futuro; a API de frases conserva ambos os tempos.
Os quatro downloads da ficha e os campos da API antiga permanecem disponíveis.

`df` e a coleta continuam associados ao sorteio confirmado. `config_metodo`
representa a configuração corrente para redigir o projeto; `metodo_pendente`
identifica edições que ainda precisam ser confirmadas por Gerar Croqui. Nenhuma
casualização é executada pela metodologia. Os GL são previstos para o plano
balanceado, com SQ/QM/F vazios e verificação da soma das fontes. Regressão tem
linhas de desdobramento não aditivas ao Total. Parcelas mantêm os dois estratos;
com tempo, seu quadro é substituído pela nota de esquema complexo.
Detalhes, arquivos e evidências: `docs/METODOLOGIA_DINAMICA.md`.

### Grade, serpentina e estantes com ocupação ampliada

`disposicao_grade_ampla()` prepara uma cópia visual com a largura e a altura
medidas no navegador. As unidades se espalham na horizontal e os blocos recebem
rótulos laterais em negrito, sem duplicação no eixo. Os círculos mantêm a proporção;
o quadrado latino conserva seu formato e as parcelas conservam seus contornos.
A geometria da coleta, os tratamentos e a ordem da serpentina permanecem intactos.
Nas estantes dos tipos compatíveis, a apresentação amplia as prateleiras, com
blocos à direita quando existem. A primeira prateleira continua configurável
na base ou no topo, e os dois níveis das parcelas permanecem explícitos.
Conferência: `tests/test_croqui_grade_ampla.R` e capturas em `outputs/croqui-amplo/`.
O percurso da serpentina usa traço teal mais espesso e setas entre fileiras.
As transições contornam as pontas para preservar a leitura dos números das UEs;
os nomes dos blocos têm folga lateral. O mesmo renderizador atende aos seis
delineamentos, com o sentido definido pela ordem de coleta e pelo canto inicial.
Evidências: `outputs/serpentina-percurso/`.
As fontes dos croquis espaciais e do DQL reversível recebem um ponto tipográfico
a mais. O incremento é convertido para mm apenas nas camadas de texto; números
mantêm a âncora vertical para permanecer dentro dos contornos. No DQL, o eixo
horizontal usa Col 1, Col 2 etc. para conservar a leitura com a fonte maior.

### Subamostras e avaliações repetidas (31/10/2026, Prompt 3)

`modules/observacoes_experimentais.R` valida as opções, expande registros e monta
as abas por avaliação. Nas seis páginas experimentais, `df` continua sendo o
sorteio confirmado e `coleta_espacial` a coleta de uma linha por UE. O plano
apresentado acrescenta `observacoes` e `coleta_planejada`, ordenada por avaliação,
UE física e observação. Nenhuma dessas opções participa da casualização ou muda
as coordenadas. O DQL reversível ignora k/t porque já usa períodos.

O módulo de variáveis usa a coleta expandida na tela e nas exportações; com t > 1,
o Excel tem apenas as t abas de avaliação e Todas. Os metadados ficam no cabeçalho
de impressão; o Projeto R também conserva a ficha e o dicionário separados.
A hierarquia registra a coluna de subamostra e o eixo temporal, preservando os
dois níveis de casualização de parcelas subdivididas. Metodologia e conceitos
acrescentam conteúdo apenas para as opções ativas. Não há novo motor de análise.
Detalhes e verificações: `docs/SUBAMOSTRAS_TEMPO.md`.

### Disposições ligadas e DQL reversível (31/10/2026, Prompt 2)

As seis páginas experimentais de tipo fixo passam a usar a camada física:
DIC, DBC, DQL, fatorial em DIC, novo fatorial em DBC e parcelas subdivididas.
`modules/disposicao_experimental.R` concentra a compatibilidade, os adaptadores,
o novo sorteio fatorial por bloco e a coleta temporal do DQL. Os cinco sorteios
anteriores permanecem nos seus geradores; o DQL reversível reutiliza exatamente
o quadrado já sorteado. As parcelas atuais estão em blocos e conservam os dois
níveis de casualização.

O resultado confirmado permanece em `df`. A apresentação acrescenta `geometria`,
`coleta_espacial` e `metadados_coleta`, sem refazer a casualização. O módulo de
variáveis usa essa coleta na tela, Excel e Projeto R, com identificação dos
fatores e a aba `disposicao`. No crossover, a ficha ordena período/unidade e
registra a repetição temporal; suas linhas não são novas UEs independentes.

Por solicitação explícita do autor neste prompt, a aba combinada mantém 40/60
e ajusta o croqui à altura livre, sem rolagem em 1536 × 864 e 1920 × 1080.
Essa solicitação substitui, nessa aba, a orientação anterior de deixar figuras
altas continuarem na página. Textos permanecem acessíveis por expansão, sem
rolagem interna, com fontes de pelo menos 12 px. A faixa superior continua
aberta. A rota legada sem tipo fixo conserva sua composição anterior.
Detalhes, limites, capturas e verificações: `docs/DISPOSICOES_ESPACIAIS_LIGACAO.md`.

### Base de disposição espacial (31/10/2026)

O Prompt 1 criou `modules/disposicao_unidades.R` e
`modules/mod_disposicao_unidades.R`: seis geometrias, cartões reativos e
ficha/Excel ordenados pela coleta, recebendo uma tabela já sorteada.
A camada física não altera o sorteio nem o RNG global. A prévia isolada está em
`tools/previa_disposicoes.R`; contrato e verificações em
`docs/DISPOSICOES_ESPACIAIS_BASE.md`. A ligação e as restrições específicas foram concluídas no Prompt 2, descrito
na seção anterior; esta entrada registra a etapa inicial da base.

### Cinco experimentais — fichas compactas e downloads à direita (31/10/2026)

Por decisão posterior do autor, as cinco Fichas de campo combinam a
tabela com uma faixa de 240 px à direita para os quatro downloads existentes:
Word, planilha XLSX, Projeto R e dicionário CSV. A composição usa toda a
largura útil da aba; abaixo de 900 px, os downloads ficam após a tabela.
IDs, handlers e arquivos continuam os mesmos. O padrão iniciado no DBC foi
estendido ao DIC, DQL, fatorial em DIC e parcelas subdivididas.

UE usa 3,5 rem para manter seus códigos compactos; não há corte dos valores
quando tiverem mais dígitos. As demais colunas têm 7,2 rem, uma redução de
20% dos 9 rem anteriores, com cabeçalhos/valores centralizados.
Nomes longos quebram linha; muitas variáveis usam rolagem horizontal local.
DT mantém dez registros por página e todos os registros restantes acessíveis.
O ajuste em `mod_planejamento_variaveis.R` usa o tipo real do planejamento
e apenas altera as opções da apresentação, sem modificar a planilha exportada.
Conferência: `tests/test_dbc_ficha.cjs --all`, com a prévia real dos módulos em
`tmp/dic-layout-previa.R`. Evidências em `outputs/experimentais-fichas-compactas/`.

### Padrão dos cinco delineamentos experimentais (30/10/2026, revisão posterior)

Por decisão do autor, DBC, DQL, fatorial em DIC e parcelas subdivididas seguem
a organização aprovada no DIC, com adaptações ao sorteio e às unidades de cada
caso. A aba combinada **Configurações do planejamento e croqui** usa 40/60;
Variáveis do experimento usa 40/60 e linhas compactas; Ficha de campo ocupa a
largura útil inteira, com dez registros por página e os quatro downloads.
Metodologia conserva as duas sub-abas enxutas e conceitos de apoio têm navegação
4/8, com oito tópicos específicos em cada um dos quatro; o DIC conserva seus onze.
Essa revisão amplia a exceção de croqui combinado aos cinco itens de tipo fixo.
A rota legada sem `tipo_fixo` conserva sua grade anterior.

`planejamento_experimental.R` identifica os tipos e os modelos de referência;
`conceitos_experimentais.R` fornece conteúdo e esquemas próprios de cada caso.
O apresentador de conceitos do DIC recebe um rótulo opcional e uma figura própria;
o conteúdo original do DIC não foi substituído. A classe `exp-padrao` compartilha
os estilos; IDs, namespaces e valores internos `Croqui`/`Descrição` permanecem.
As funções legadas de metodologia em `metodologia_dic.R` são reutilizadas, com
equação, hipóteses, erro e narrativa condicionados ao tipo real do planejamento.
Os mesmos textos alimentam o DOCX, com officer, nos cinco delineamentos.

Cada servidor de variáveis recebe o próprio `respostas_rv`; nomes separados por
vírgula, tipos, unidades e descrições acompanham reordenações sem novo sorteio.
Fatores e controles não são promovidos a respostas. O fatorial conserva `Fator_A`
e `Fator_B`, obtidos das combinações originais, sem separar rótulos por hífen.
Parcelas subdivididas conservam `Bloco`, `Parcela`, `Subparcela`, `Fator_Main` e
`Fator_Sub`, além de UE e coordenadas originais. Cada linha UE desse caso é um
registro de subparcela; não representa uma repetição independente do fator
principal. Esses identificadores chegam à ficha, Excel e Projeto R. A verificação
de grade insuficiente passa a ocorrer também em parcelas subdivididas.
Não há novo motor ou ligação automática a análises: sugestões não validadas
permanecem nulas. Os exemplos de apoio são somente de leitura.
Conferência: `docs/REVISAO_EXPERIMENTAIS_PADRAO.md`.

### DIC — configurações e croqui juntos (30/10/2026)

`mod_experimental_design_ui()`, quando `tipo_fixo = "DIC"`, reúne os próprios
controles e o desenho na aba **Configurações do planejamento e croqui**,
preservando o valor interno `Croqui`. A grade local usa 40% para configuração
e 60% para o croqui, com empilhamento em telas estreitas. Não participa da
grade externa `exp-grade`, que desloca configurações para baixo dos resultados.
Variáveis do experimento permanece separada; Ficha de campo mantém largura
total e paginação de dez linhas. Os outros experimentais, IDs e servidores
mantêm seus fluxos. Essa decisão do autor substitui a regra anterior de
croqui amplo somente na aba combinada do DIC.
O quadro Relatório e Projeto R foi retirado do DIC. Variáveis do experimento
usa 40% à esquerda para unidade, medições e coerência e 60% à direita para
declaração das variáveis. As variáveis são linhas compactas com cabeçalho
único, sem quadros individuais: nome por extenso, nome reduzido, tipo de dado
e unidade. Faixa e descrição,
quando habilitadas, ficam na linha seguinte. O botão Usar esta ficha nas
análises foi retirado do DIC. `em_colunas = TRUE` adapta os campos por
variável sem alterar seus IDs. Os quatro downloads do módulo de variáveis
ficam na Ficha de campo, via `mod_planejamento_variaveis_downloads_ui()`,
com seus handlers e namespaces originais. `mod_planejamento_variaveis_ficha_ui()`
mostra a planilha diretamente na Ficha de campo, sem subabas redundantes.
Na aba Metodologia, `mod_planejamento_variaveis_metodologia_ui()` organiza duas
sub-abas: **Relato do delineamento** e **Modelo de referência**. O relato e a
mensuração aparecem uma só vez; o modelo tem equação, análise e pressupostos
compactos, sem a antiga minuta duplicada ou lista extensa de pendências.
`modules/metodologia_dic.R` lê a especificação canônica e o sorteio; não ajusta
modelos. `metodologia_dic_conteudo()` é a fonte dos parágrafos da tela e do DOCX,
incluindo os nomes editados das respostas. O botão Word do DIC usa
`metodologia_dic_exportar_docx()` com officer, já declarado em DESCRIPTION,
sem depender do Quarto; as outras rotas Word mantêm seu exportador.
Botões: Word azul, planilha e Projeto R verdes. A referência gaussiana aparece para
respostas contínuas com UEs independentes, dois ou mais tratamentos e graus de
liberdade residuais positivos. Tipos de resposta, subunidades e avaliações
repetidas condicionam as orientações. O dicionário técnico permanece nos
downloads; sua tabela paginada foi substituída somente na tela do DIC.
Metodologia conserva o valor interno `Descrição`. A planilha é a mesma dos downloads, inclui
as variáveis declaradas e usa dez linhas por página no DIC. A antiga saída
`table_unidades` permanece nos demais experimentais. O servidor captura o sorteio e a
opção de layout no início de cada chamada, preservando a associação do laço
de módulos com cada delineamento. A faixa superior explica o conceito de DIC.
O invólucro `planejamento-dic-modulo` mantém apenas a margem da faixa superior,
sem somá-la ao gap externo do bslib: intervalo até as abas reduzido de 32 para
16 px, com o fundo visível. Medidas e capturas em `outputs/dic-espaco/`.
Respostas do DIC: `respostas_planejadas_dic` liga o campo separado por vírgulas
ao módulo de variáveis por `respostas_rv`. O cadastro local usa o nome planejado
como chave e preserva tipos, unidades, descrições e nomes reduzidos ao reordenar
ou regenerar o plano; respostas retiradas ficam arquivadas para restauração.
Todas as linhas declaradas nessa lista são respostas, e não fatores adicionais.
Planilha, dicionário, metadados da ficha e downloads usam a mesma especificação.
A edição das respostas atualiza também o relato e as colunas vazias do resultado,
sem modificar a alocação dos tratamentos. Verificações em `test_dic_respostas.R`
e `test_dic_planejamento.cjs`.
Conferência e limites: `docs/REVISAO_DIC_PLANEJAMENTO.md`.

Conceitos de apoio do DIC (30/10/2026): `modules/conceitos_dic.R` apresenta
onze tópicos próprios, com navegação à esquerda e leitura ilustrada à direita
(4/8). O conteúdo genérico continua nos outros experimentais. Os SVGs e
exemplos são didáticos e não leem nem alteram o planejamento ou o sorteio.
Estilos locais em `www/conceitos-dic.css`. Referências, verificações e limites:
`docs/REVISAO_DIC_CONCEITOS.md`.

Atualização de 24/10/2026 — Composição interna da UA: no Transversal,
subamostras medidas separadamente e pool físico são modos distintos,
propagados às quatro variantes, desenhos, coleta, ficha, Excel e Word.
A tabela de medidas individuais preserva os valores sem aumentar o n de UAs.
Gradiente passa a guardar pool = 1 no modo de subamostras e exporta as medidas
individuais; Longitudinal explicita a mesma distinção. Compatibilidade e
verificações: `docs/REVISAO_COMPOSICAO_UA.md`.


Atualização de 18/10/2026 — Longitudinal comparativo: três variantes em
`modules/longitudinal_plano.R` (um fator, sítios identificados, entrada escalonada),
ligadas pelo módulo observacional. Cadastro permanente, quantidades desiguais,
cronogramas por UA e datas realizadas alimentam ficha, desenho, resumo e saídas
Excel/Word. Registros UA × ocasião e subamostras são separados das UAs distintas.
Os genéricos são padrão; exemplos aplicados e ampliação ficam em diálogo, sem
aplicar valores ao formulário. Os seis PNGs originais são preservados, com SVGs
de apresentação que retiram o título e substituem fórmulas não universais por
orientações condicionais. Plano de Coletas e Medições reúne medições à esquerda
e acompanhamento à direita. Desenho e Tabelas mantêm largura total. A ficha
conserva `analise_sugerida = NULL`; não há novo motor de análise. Detalhes,
limites e testes: `docs/REVISAO_LONGITUDINAL_TRES_VARIANTES.md`.

Na aba Tipo, Sítios identificados e Entrada escalonada apresentam as subabas
Esquema genérico e Exemplo aplicado na coluna esquerda; o exemplo de entrada
escalonada usa lotes de peixes. As figuras são referências visuais e não
aplicam valores ao planejamento. As orientações de cada variante ficam na
coluna direita, com títulos discretos e bullets compactos.

O exemplo inicial de Entrada escalonada usa Sistema de cultivo (Viveiro
escavado e Tanque-rede), três lotes por sistema, coortes de janeiro, março e
maio e acompanhamento aos 0, 30, 60 e 90 dias. Os valores reconhecidos dos
exemplos acompanham a variante, preservando os campos personalizados. O
cadastro da entrada escalonada é guardado separadamente das outras variantes;
desenhos, tabelas, metodologia e saídas usam o mesmo plano canônico.

Estado em 24/09/2026. Leia este mapa antes de alterar um fluxo. Confirme os detalhes no código: `inst/app/app.R` monta os menus e liga os módulos; este documento registra os contratos e as costuras conhecidas.

Não salve scripts de uso manual dentro de `R/`: o R os avalia ao instalar e carregar o namespace do pacote.

A instalação local usa `install.packages(caminho, repos = NULL, type = "source")`, com as dependências já instaladas, sem consultar o GitHub. A instalação publicada usa `remotes::install_github(build = FALSE)`, com dependências CRAN em binário no Windows; a Trilha declara `NeedsCompilation: no`.

Em 05/10/2026, a instalação com `pak` no Windows/R 4.6.1 falhou na construção
da CatalyseR 0.1.27 (commit 75aa37a), solicitando ferramentas de compilação.
O download e a instalação binária de terra concluíram antes dessa falha.
O README passa a indicar o instalador oficial ou `remotes` com `build = FALSE`
para os alunos; a sugestão anterior de `pak` não fica certificada para esse cenário.

`run_app()` usa `shiny::runApp()` diretamente e carrega o Shiny quando a aplicação é aberta; não mantém uma importação antecipada no NAMESPACE. A instalação e o carregamento do pacote foram conferidos em uma biblioteca temporária com R 4.6.1 em 03/10/2026.

Publicação completa em 04/10/2026, versão 0.1.20: reunidas as revisões locais dos delineamentos e dos Projetos R. A instalação via `remotes`, com `build = FALSE`, concluiu em biblioteca isolada sem `make` ou `gcc` no PATH e sem Rtools. As saídas Excel, Word e desenhos de transversal, longitudinal, gradiente e impacto passaram pelas verificações. A conferência de renderização dos Projetos R encontrou queda do subprocesso R no Quarto (código -1073741819), após executar os chunks; HTML e Word desses projetos não ficam certificados por esta conferência.

## Onde fica cada responsabilidade

### Barra lateral — grupos e ícones (15/10/2026)

`inst/app/app.R` mantém Pesquisa, Preparação e exploração e Análises, seguidos
de Comunicar (Comunicação de Resultados) e Aprender (Laboratório de Conceitos e
Ajuda). Ajuda e Sobre compartilham a última linha de links, acima dos créditos. Os links e submenus
conservam seus valores e seus servidores.
`www/layout-sidebar.css` aplica cores suaves apenas aos ícones, por classes
`cor-menu-*`, sem depender da posição; os textos continuam claros e uniformes.
A seleção usa ícones claros sobre o mesmo fundo petróleo já existente.

Font Awesome Free continua como família principal: setores, barras comparativas,
ordenação numérica, evolução temporal, relações e mapa. Dois glifos sólidos em
SVG complementam as regressões (reta com pontos e curva sem alças de edição),
com o mesmo espaço de 22 px dos demais ícones. `layout-sidebar.js` mede também
os rótulos de Ajuda/Sobre e distribui somente o espaço vertical disponível.
A lista tem rolagem própria e margem inferior para alcançar o último item em
janelas baixas. Conferência em 75%/100%, incluindo contraste, grupos, alinhamento,
submenus e acesso a Sobre: `inst/app/tests/test_layout_zoom.cjs`.

O cabeçalho usa `www/logo_trilha_sidebar_transparente.png`, com canal alfa real,
copiado sem alterar os pixels de `docs/identidade_visual/Trilha/propostas/logo_trilha_compacto_caminho_transparente.png`.
O SVG enquadra apenas as margens transparentes, sem filtros ou mistura de cores
no CSS. O slogan permanece texto SVG em `textPath`, paralelo ao caminho
pontilhado, com recuo inicial para separar a frase do ponto âmbar e sem
repetição horizontal nem deformação da imagem. A marca
e o slogan são seguidos pela divisória com o mesmo cinza e as mesmas margens
dos grupos. Abaixo da última divisória, o rodapé reúne “Desenvolvido com:” e os
PNGs transparentes de R e Shiny em uma linha compacta, com descrições e dicas
disponíveis por mouse e teclado.
O conjunto dos créditos é centralizado como um bloco. Os oito ícones de
Análises receberam um aumento discreto de saturação e luminosidade dentro das
mesmas famílias, mantendo o ícone selecionado claro. A comparação na mesma
escala em 75%/100% fica em `outputs/sidebar-refinamento-final/comparacao.html`;
`tests/test_layout_cores_sidebar.cjs` confere também que marca, slogan, textos,
fundos, tamanhos e ícones dos outros grupos permanecem iguais.
`layout-sidebar.js` move o próprio link do bslib, sem clonar ou alterar seu alvo;
ele conserva a seleção e o binding Shiny ao lado de Ajuda e recebe o rótulo
“Sobre a Trilha”.
A margem automática mantém
os créditos próximos à base; em janelas menores eles acompanham a rolagem dos
menus. `layout-sidebar.js` desconta essa margem ao medir o espaço livre.
`tests/test_layout_marca.cjs` confere proporções, alinhamento, créditos,
navegação e recolhimento da sidebar em zoom nativo de 75%/100%.

Ícones dos módulos nos menus flutuantes (30/10/2026): o clone visual de cada
ícone recebe uma matiz distinta, com saturação de 38% e luminosidade de 78%,
coordenadas ao fundo azul e às cores suaves da sidebar. A distribuição usa
passos de 137,508 graus entre módulos; cabeçalhos não consomem cores e a busca
apenas filtra as linhas já montadas. Ao reabrir o mesmo menu, as cores se
repetem na mesma sequência. A alteração fica em `layout-sidebar.js` e
`layout-sidebar.css`, apenas nos ícones do flyout. Links originais, rótulos,
fundos, seleção, foco, busca e servidores permanecem no fluxo existente.
Conferência no aplicativo completo, em 100% e 80%: 13 menus e 87 módulos,
cores distintas em cada menu e estáveis após filtrar e reabrir, busca sem
resultados, fechamento por Esc e seleção de Importar Dados preservados.
Capturas e medidas em `outputs/sidebar-modulos-coloridos/`.
O cabeçalho de `app.R` referencia CSS `v=16` e JavaScript `v=12`, atualizados
com essa revisão para invalidar as cópias anteriores do navegador. A captura
`frequencias-proporcoes-100.png` documenta as cinco cores do submenu mostrado
pelo autor. Em uma aba que já estava aberta, recarregar sem cache (Ctrl+F5)
permite obter os arquivos atuais.

Na revisão seguinte, a paleta ficou ligeiramente mais clara e menos saturada
(antes, 44% e 76%). Planejando sua Pesquisa também distingue os delineamentos
pela forma: colunas (transversal), calendário (longitudinal), controles de
intensidade (gradiente), balança (impacto) e linha temporal (monitoramento).
Os experimentais usam dado (DIC), camadas (DBC), grade (DQL), ramificações
(fatorial) e agrupamento de quadros (parcelas subdivididas). São ícones da
mesma Font Awesome Free; os títulos, IDs e destinos permanecem os mesmos.
Conferência no aplicativo completo: 14 símbolos distintos no menu, glifos
carregados, paleta mais suave em planejamento, preparação e frequências,
busca de gradiente, seleção do DIC e fechamento por Esc. Captura e medidas:
`outputs/sidebar-planejamento-icones/`.

### Explorar e Visualizar, guia v2 (05/10/2026)

O motor `R/descrevendo_dados.R` concentra a leitura sugerida de tipos, os retratos,
as ausências e os gráficos. A ficha compartilhada guarda correções por fotografia
exata dos dados da sessão; uma base com valores diferentes não herda as correções.
Ela só muda a leitura e a cópia de apresentação. Os parâmetros das execuções
registram as leituras para o código independente e o replay.

Explorar Dataset abre com retratos, indicadores e alertas, preservando a tabela
em outra aba. A ficha e o mapa de ausentes têm abas próprias. Retratos com mais
de doze variáveis são paginados; o panorama inserido no Projeto R contém a primeira
página. Comparar grupos oferece pontos, média e IC t de 95%, com n válido e grupo
sem registro; a dispersão permite linha por grupo ou geral. A matriz usa GGally,
com até seis variáveis e doze categorias por coluna. Hexágonos são uma opção para
dispersão sem cor por grupo. Os ícones dos menus têm classes de cor independentes
da posição. Os gráficos do ateliê permanecem fora do registro editorial, exceto
Linhas, que conserva a rota existente.

Verificação: `inst/app/tests/test_exploracao_guia_v2.R`, além dos testes existentes
de exploração visual e do motor. As imagens de conferência ficam em
`APOIO/verificacao-exploracao/`. A ficha não infere o delineamento; QQ dos dados por
grupo não substitui diagnóstico de resíduos nem comprova independência.

| Local | Papel |
| --- | --- |
| `R/` | Abertura da IDE (`run_app()`), exploração, planejamento e as poucas funções que as telas chamam. As contas das análises são da ClaRa. |
| `inst/app/app.R` | Ordem das telas e ligações entre seus estados reativos. |
| `inst/app/modules/mod_planejamento_*`, `mod_n_poder.R`, `mod_monitoramento.R`, `mod_sampling.R`, `mod_experimental_design.R`, `ficha_planejamento.R` | Delineamento, tamanho, sorteio e ficha de coleta; `ficha_planejamento.R` define o objeto do contrato 1. |
| `inst/app/modules/mod_preparar_compartilhada.R`, `mod_bases_derivadas.R`, `registro_bases.R` | Base compartilhada, ramos e suas receitas. |
| `inst/app/modules/mod_descrevendo_dados.R` e módulos de análise | Telas que executam e oferecem uma configuração para registro. |
| `inst/app/modules/registro_execucoes.R`, `mod_registrar_execucao.R` | Contrato e armazenamento das execuções; não guardam modelos ou gráficos completos. |
| `inst/app/modules/registro_comunicacao.R`, `mod_comunicacao.R` | Seleção editorial, ordem e textos do relatório. |
| `inst/app/modules/exportacao_comunicacao.R`, `exportacao_varias.R`, `exportacao_r_comum.R`, `inst/app/templates/` | A chamada da ClaRa de cada análise e o Projeto R, com uma ou várias análises. |
| `inst/app/modules/clara_tela.R` | O que as telas usam para rodar a ClaRa e mostrar tabelas, figuras e frases. |
| `inst/app/modules/mod_ajuda.R`, `paineis_sob_demanda.R`, `escolhas_distancia.R` | Ajuda e Sobre; montagem das telas ao abrir e as três colunas; blocos comuns de escolha. |
| `inst/app/tests/` | Verificações dos contratos e dos fluxos já exercitados. |

## Três contratos entre telas

Organização vertical (20/10/2026): a faixa superior que repetia menu e módulo
foi removida; as abas ocupam o espaço liberado. A identificação permanece na
barra lateral. O botão de recolhimento fica sobre a própria barra; quando ela
está recolhida, fica no canto superior esquerdo com espaço para continuar acessível.
Os quatro delineamentos observacionais concentram a apresentação na aba **Tipo**,
usando `obs_apresentacao_ui()`; no impacto, a revisão de 15/10/2026 usa
`obs_impacto_tipo_ui()` com comparação de CI/BA/BACI e um único seletor.
As análises previstas ficam em Modelo e cuidados. Monitoramento também começa por
**Tipo**, preservando seu servidor próprio. Saíram os avisos e títulos repetidos
acima das abas. Nas análises e na exploração, orientações permanecem na aba inicial
ou junto à configuração; os painéis de resultados não repetem o título do módulo.
`mod_analise_registravel_ui()` elimina o preenchimento adicional acima do conteúdo.
São mudanças de apresentação, sem alterar os três contratos abaixo. Conferência
de abas, subabas, variantes e estado em Chrome com zoom nativo de 75% e 100%:
`inst/app/tests/test_layout_planejamento.cjs`.

No impacto, a navegação principal é **Tipo → Definições → Desenho → Tabelas de
coleta → Resumo**. Definições reúne cinco subabas: Pergunta, sítios
e respostas; Escalas de amostragem; Protocolo e calendário; Metodologia; Modelo e cuidados. Todas usam
`obs_planejamento_colunas_ui()` com duas colunas alinhadas pelo topo e altura natural.
Pergunta e sítios compartilham a coluna esquerda; respostas ficam à direita.
Quantidades de sítios são editadas apenas em Escalas de amostragem. O registro
acompanha a minuta copiável na Metodologia, junto à contagem compacta de campos
a completar. A lista de pendências fica somente no Resumo; referências e versão
são opcionais. As datas completas ficam em Protocolo e calendário e nas tabelas.
A comparação dos três tipos usa um
único seletor; análises e modelos ficam em Modelo e cuidados. A tabela completa
de distâncias só aparece em Escalas, recolhida. Os componentes `obs_abas_ui`, `obs_bloco_ui`,
`obs_ajuda_ui` e `obs_sintese_ui` complementam a grade compartilhada. As questões
científicas preservadas estão em `docs/REVISAO_INTERFACE_IMPACTO.md`.
Covariáveis permanecem junto ao protocolo. Os ids dos campos e saídas continuam
únicos; a aba Tabelas de coleta conserva o valor interno `Ficha do delineamento`
para compatibilidade com a navegação já existente. Conferência focal de zoom e
atualizações: `inst/app/tests/test_layout_impacto_abas.cjs`.

Atualização de 15/10/2026 — quantidades do impacto por área: a tabela de Escalas
é a única edição de nomes, sítios e subamostras. `R/impacto_areas.R` mantém o plano
canônico (áreas com condição fixa, cadastro permanente de sítios e vínculos de
campanhas), migra os totais antigos uma só vez e produz coleta e resumos.
O plano novo começa com uma área impactada e duas referências, cada uma com
3 sítios e 3 subamostras (9 sítios/27 registros por campanha). O plano antigo
com 3 referências totais em duas áreas continua 2 + 1; nomes e códigos existentes
são preservados. Uma ficha antiga sem distribuição recebe aviso explícito,
conserva o total conhecido e não ganha áreas/quantidades inferidas silenciosamente.
Remoção e redução de quantidades conservam o cadastro de códigos na ficha,
evitando reutilizá-los em outros locais. BA oculta referências sem apagá-las.

Os desenhos, o texto, a tabela de resumo, o Excel (abas `coleta`, `areas`, `sitios`,
`campanhas`, `orientacoes`) e o Word leem a mesma estrutura. `area_id` liga o nome
editável à condição e aos sítios; `subamostra_id` identifica sítio × campanha ×
subamostra. As campanhas exportadas são vinculadas a cada área; as contagens do
estudo somam os registros de suas campanhas efetivas. O calendário usual continua
compartilhado, com CI apenas depois e BA/BACI antes/depois.
Na ficha, `hierarquia$plano_areas_impacto` preserva o cadastro, acompanhado das
tabelas ativas e de `area_coluna`. Neste módulo, `analise_sugerida` fica `NULL`:
as escolhas de `analises_previstas` são opções para adaptação, sem aplicar um modelo
que ignore as áreas. Isso é uma exceção explícita à regra geral de usar a primeira
análise marcada. Verificação: `test_impacto_areas.R`, `test_observacional_impacto.R`
e os dois testes de navegador citados acima.

Revisão visual do impacto (15/10/2026): `desenhar_areas_impacto_svg()` mostra
áreas como painéis, sítios como parcelas de contorno suave e subamostras
distribuídas dentro delas. Códigos e vínculos são os do cadastro; a compactação
explicita quantos sítios e pontos foram resumidos. A metodologia usa seis tópicos
com rótulos, calendário sucinto e ressalva do delineamento, sem repetir os totais
do estudo. A mesma minuta alimenta Copiar texto e o Word. O Resumo apresenta
pergunta e delineamento, quatro indicadores, tabela por área em largura total,
pendências e uma faixa própria de downloads (Excel verde, Word azul). A tabela
tem rolagem horizontal local em telas estreitas e mostra “—” onde não cabe soma.
As colunas das definições e pendências se adaptam à largura útil do módulo;
os botões se empilham nas menores larguras. Cálculos, campos e exportadores
continuam usando a estrutura canônica descrita acima. Capturas e arquivos de
conferência: `outputs/layout-impacto-areas/`.

O transversal comparativo segue as mesmas cinco abas principais. Definições reúne
Grupos e Quantidades; Protocolo e amostragem; Metodologia; Modelo e cuidados.
Na revisão de 16/10/2026, quantidades, composição e códigos dos sítios ficam junto
da pergunta, dos grupos e da UA. As variáveis de resposta ficam em Protocolo e
amostragem, junto aos procedimentos. A primeira subaba usa o valor estável
`grupos_quantidades`, também utilizado pelo carregamento de exemplos. Os campos
mantêm seus IDs e valores. As 14 opções do tipo de UA incluem a opção não informada
e um tipo livre; as opções anteriores continuam válidas. Transectos e parcelas
habilitam as mesmas configurações espaciais das estações. A lista ampliada e o
realce dos seletores são restritos ao transversal.
A revisão de conteúdo de 15/10/2026 mantém as quatro variantes e a grade de duas
colunas, que se empilha conforme a largura útil do módulo. A sequência é pergunta,
fatores, unidade amostral e respostas; adicionar ou remover respostas conserva as
edições. A composição fica recolhida sem pool, mas seus valores são preservados.
O padrão é um item físico por UA, sem pools deduzidos das espécies do exemplo.
Estações habilitam localização e ajuda espacial; ocultar os campos conserva as
edições e os exclui das saídas enquanto não forem pertinentes.
A metodologia usa uma coluna, tópicos e cópia direta, com o mesmo conteúdo do
Word. Só inclui formação de pool e análise quando declaradas; as pendências
completas ficam no Resumo. Os cuidados são condicionais e as análises possíveis
não vêm marcadas nem preenchem `analise_sugerida` automaticamente.
O desenho identifica os fatores no subtítulo e mantém os cabeçalhos das colunas
curtos; nomes de grupos e legendas têm quebras de linha para a largura menor.
O aviso temporal continua sendo atualizado nas subabas recolhidas, evitando uma
orientação antiga ao voltar do desenho. Campos de resposta apagados permanecem
vazios ao acrescentar ou remover linhas.
Sítios declarados por categoria acompanham coleta, dicionário, desenho e ficha
(`hierarquia$sitios_por_categoria`). Ocasiões têm campo próprio, preservando o
segundo fator. Tempo como fator requer UAs novas: acompanhamento das mesmas UAs
orienta o longitudinal e impede gerar desenho ou coleta independente.
Conferência de zoom 75%/100%, largura reduzida, quatro variantes e preservação:
`inst/app/tests/test_layout_transversal_abas.cjs`, que chama
`test_refinamento_transversal.cjs`; saídas em `test_transversal_saidas.R`.
A tradução da tabela transversal é local e síncrona, evitando a inicialização
pendente do DT ao alterar o conjunto de colunas e reabrir a aba.

O Monitoramento também usa **Tipo → Definições → Desenho → Tabelas de coleta →
Resumo**, com subabas próprias: Tempo e calendário; Locais, esforço e respostas;
Metodologia; Modelo e cuidados. Cada subaba tem duas colunas principais,
alinhadas pelo topo e sem altura mínima nos cartões. Tempo separa planejamento
e registro efetivo; locais, esforço e responsável ficam à esquerda das respostas.
Os campos curtos de medida/unidade ocupam uma linha, e o nome da coluna fica na
linha seguinte. Desenhos e tabela preservam a largura disponível. Os ids e a
configuração reativa permanecem os mesmos; Tabelas de coleta mantém o valor
interno `Ficha do delineamento`. A rota segue autossuficiente, com seus downloads
Excel e Word. Os controles dinâmicos inicializam nas subabas ainda não visitadas,
para que as saídas recebam o plano completo desde o início.
Conferência: `inst/app/tests/test_monitoramento.R` e
`inst/app/tests/test_layout_monitoramento_abas.cjs` (zoom nativo de 75% e 100%,
inclusão/exclusão e atualização das saídas).

1. **Ficha de planejamento.** Formato mínimo proposto: `origem`, `tipo`, `pergunta`, `resposta_coluna`, `eixos` (grupos, gradiente, tempo, impacto), `unidade_coluna` (unidade independente), `hierarquia` (níveis, sítios por nível, subamostras por sítio, colunas de identificação, momentos e repetição temporal), `n_planejado` (valor, unidade, método e premissas), `sorteio` (marco, identificador, método, semente, parâmetros e unidades selecionadas), `analise_sugerida`, `variante` (sub-delineamento escolhido no módulo, ex.: `baci`) e `analises_previstas` (ids das análises que o pesquisador marcou antes da coleta; `analise_sugerida` é a primeira delas). `variante` e `analises_previstas` entraram em 14/10/2026, começando pelo Impacto (registro em `modules/registro_variantes.R`; plano em `docs/PLANO_VARIANTES.md`). Campos desconhecidos ficam `NULL`; não se inventam valores. **Estado (Frente 1c, 23/09/2026):** a ficha é um objeto único, construído em `modules/ficha_planejamento.R` (`ficha_nova()`, `ficha_mesclar()`), e vive em `ficha_delineamento_rv`, no `app.R`. Passagens, na ordem origem → campos → destino → reprodução:
   - *Delineamento observacional* (`mod_planejamento_observacional.R`, botão **Usar esta ficha nas análises**) → `origem`, `tipo`, `pergunta`, `resposta_coluna`, `eixos`, `unidade_coluna`, `hierarquia` (níveis, sítios por nível, subamostras, colunas de identificação, momentos, repetição temporal) e `analise_sugerida`. O **Estudo de gradiente** (24/09/2026) grava também `n_planejado`: `eixos$gradiente` é contínuo (`coluna`, `continua = TRUE`, `unidade`, `valores` das estações; `niveis` = número de estações, só para leitura no cabeçalho), `unidade_coluna = "estacao"`, `hierarquia$pool_por_estacao`, `n_planejado` = número de estações (vale o último, como no Quanto amostrar) e `analise_sugerida = "regressao_linear_simples"`.
   - *Monitoramento (série temporal)* (`mod_monitoramento.R`) → **módulo autossuficiente (24/09/2026): não lê nem grava na ficha** — saíram o cabeçalho "Planejamento atual" e o botão **Usar esta ficha nas análises** (as definições da série moram no Excel que o módulo gera); o rótulo `monitoramento` segue no vocabulário de `ficha_planejamento.R` para fichas já gravadas. *(24/09/2026):* a sub-aba **Definições da série** passou a dispor os cartões em duas colunas (1. Tempo e 2. Onde e com que esforço à esquerda; o resumo da série, sempre visível, e 3. Respostas à direita); a sub-aba **Tabela** mostra a tabela completa paginada pelo DT (client-side, 12/24/48/96 linhas por página, rótulos em português via `idioma_tabela_monitoramento`, no mesmo texto do preparo) em vez das primeiras 10 linhas; a sub-aba **Metodologia** passou a grade de duas colunas (Quando usar + Antes de começar / Durante a coleta + Revisão mensal). *(24/09/2026):* corrigido erro pré-existente de `montar_config` — sem nenhum índice marcado (o estado em que a tela abre), o `data.frame` de índices misturava colunas de tamanho zero com a de tamanho um (`arguments imply differing number of rows`) e o resumo, a tabela e o Excel quebravam; agora a tabela de índices nasce vazia com as quatro colunas quando não há esforço ou nada marcado.
   - *Variáveis de coleta* (`mod_planejamento_variaveis.R`) → completa `resposta_coluna`, `unidade_coluna` e `hierarquia` (colunas, subamostra, efeito aleatório do sorteio aninhado); no ramo experimental declara também `origem`, `tipo` e `eixos$grupos = Tratamento`.
   - *Quanto amostrar* (`mod_n_poder.R`, cinco sub-abas da mesma tela em dois grupos, a cada cálculo) → `n_planejado` (valor, total, unidade, método, premissas). **Para estimar:** uma média (`n = (z * desvio / margem)^2`) e uma proporção (`n = z^2 * p * (1 - p) / E^2`, p = 0,5 sem palpite), que gravam o n total; **Para comparar:** médias (teste t e ANOVA, `stats`), proporções (`pwr::pwr.2p.test`, h de Cohen) e relação entre variáveis (`pwr::pwr.r.test`), que gravam por grupo + total quando há grupos. Todas as abas oferecem a correção opcional de população finita (`n / (1 + (n - 1) / N)`), mostrando o n bruto e o ajustado, e só o valor final vai à ficha (o bruto fica nas premissas). *(24/09/2026):* a sub-aba "n por biomassa" foi removida, com `mod_n_biomassa.R` e `ficha_parte_n_biomassa()`; com ela saíram da `hierarquia` os campos `k_por_nivel` e `sub_pooling`, que nenhum outro módulo lia, e o leitor `ficha_nomes_niveis()`, que só o biomassa usava (os nomes seguem gravados em `eixos$grupos$nomes` para uso futuro). O pacote `pwr` entrou no Imports para as duas abas novas de comparação; a escrita na ficha das abas novas usa `ficha_parte_n_calculo()`, e o cabeçalho lê a unidade do valor ("por grupo" ou "no total"). *(24/09/2026):* as duas abas de estimação ganharam, na coluna da direita, a sub-aba **Visualização gráfica** com a curva da distribuição do estimador e a faixa sombreada do intervalo de confiança (centro ± z·EP, com o fator de correção de população finita quando N > n e a proporção limitada a [0, 1]); a aba Uma média tem o campo **Média esperada da variável**, que só centraliza o desenho e não entra no cálculo do n nem nas premissas gravadas na ficha. *(24/09/2026):* os cartões "Premissas da coleta" das abas Uma média e Uma proporção passaram a usar a mesma grade interna de duas colunas do cartão da Comparação de médias — campos da variável à esquerda; confiança, população finita e o botão Calcular n (largura toda, encostado embaixo) à direita; a nota explicativa fica depois da grade. Só mudou a disposição: campos, cálculos e escrita na ficha seguem os mesmos. *(24/09/2026):* as abas Comparação de proporções e Relação entre variáveis receberam a mesma grade interna de duas colunas no cartão de premissas e a coluna da direita em sub-abas (**Tamanho amostral planejado** e **Visualização gráfica**), como no Comparar médias. Os gráficos novos mostram as distribuições planejadas que o cálculo de poder pesa: as proporções amostrais dos dois grupos com o n por grupo (`dados_curvas_duas_prop`, aproximação Normal) e a correlação amostral sob H0 e sob a correlação esperada com o n planejado (`dados_curvas_correlacao`, transformação z de Fisher com o jacobiano 1/(1 - r²)); o desenho compartilha `grafico_poder_ggplot`, no mesmo estilo das curvas t do Comparar médias. O molde `servidor_n_calculo` ganhou o argumento `grafico_orientacao` (o texto da sub-aba antes do cálculo), e as cinco abas do Quanto amostrar passaram a ter a mesma cara: premissas em grade de duas colunas, saída em duas sub-abas.
   - *Como sortear* (`mod_sampling.R`, a cada sorteio) → `sorteio` (marco, identificador, método, semente, parâmetros usados, unidades selecionadas).
   - *Menu (24/09/2026):* os dois passos vivem sob o cabeçalho único **Montagem da amostra**, com os itens **Quanto amostrar** e **Como amostrar**, nesta ordem (`app.R`, menu Planejando sua pesquisa). Só mudaram cabeçalho e rótulos: os módulos (`quantos_coletar`, `sortear_amostra`) e a escrita na ficha seguem os mesmos.
   - Destinos: aba `ficha_planejamento` da **planilha de coleta**; `dados/ficha_planejamento.rds` + `.csv` no **ZIP de planejamento** e no **Projeto R integrado** (dentro da pasta `dados/` do molde, sem criar pasta nova; a árvore do projeto segue a de `EAPACadernos/linear-morfometria-barbo`) (`exportacao_criar_projeto(ficha_planejamento = )`), com instrução `readRDS()` no README. Na **análise**, ANOVA de um fator e ANOVA com subamostras mostram a sugestão do planejamento e pré-selecionam as colunas previstas.
   - Cada módulo troca só os campos que conhece; os demais permanecem. Testes: `tests/test_ficha_planejamento.R`, `tests/test_monitoramento.R`, `tests/test_observacional_longitudinal.R` e `tests/test_observacional_gradiente.R`.
   - *Fio visível (23/09/2026):* `ficha_cabecalho_ui()` mostra no topo do Quantos coletar, do Como sortear, do Monitoramento e dos delineamentos observacionais o cabeçalho **Planejamento atual** (delineamento, fator, níveis, unidade, n e sorteio já feitos) e, se `analise_sugerida` não for `NULL`, a dica **Análise futura** (`ficha_dica_analise_ui()`). Só leitura; sem delineamento enviado, aparece um aviso para montá-lo antes. O n por poder usa `ficha_niveis()` para preencher o número de grupos, que continua editável.
2. **Execução de análise.** `analise_id` identifica a tela; `tipo` identifica o método, e o exportador escreve a chamada da ClaRa a partir dele. A lista canônica está em `execucoes_tipos_reconstruiveis`, em `registro_execucoes.R`; ao incluir um novo tipo, escrever a rota no exportador e pôr o caso em `test_clara_projeto_render.R` antes de cadastrá-lo. O registro guarda parâmetros, base e saídas disponíveis. A Comunicação só oferece o ZIP se todas as execuções do manifesto tiverem tipo reconstruível e dependências atualizadas. Desmarcar uma execução do relatório não a retira do Projeto R.
3. **Exportação.** A rota canônica para análises registradas é **Adicionar ao Projeto R → Comunicação de Resultados → Projeto R integrado**. O mesmo projeto contém a receita das bases, um roteiro e um relatório Quarto; o Word nasce no Render, no RStudio. Downloads próprios de planejamento, mapas e outros módulos são produtos locais, fora desse contrato editorial. Não os trocar silenciosamente pelo ZIP integrado.

## Costuras isoladas para depois

### Transversal comparativo — duas saídas diretas (02/10/2026)

Metodologia → Texto metodológico do transversal apresenta os tópicos gerados
diretamente em duas colunas, sem o cartão Minuta para revisão, sem botão de
cópia e sem a seção recolhida Ler metodologia completa. Os tópicos continuam
completos, com tipografia e espaçamento compactos; o ajuste das molduras reserva
32 px para o rodapé das abas. A geração da minuta e o texto exportado ao Word
permanecem iguais.


Na aba Desenho, Um fator usa `desenhar_transversal_generico_svg()` para
representar o resumo canônico com os grupos, UAs em bolinhas cheias e detalhe
de uma UA, seguindo a referência genérica de Tipo. Mostra todos os grupos
e até 12 UAs por grupo, com limite explicitado. Itens por UA distinguem subamostras medidas separadamente de mistura física,
conforme o modo selecionado. Os símbolos internos representam as quantidades
planejadas, sem acrescentar medidas fictícias. O SVG ocupa 60% da área ampla, cerca de 20%
mais largo que a figura na meia coluna de Tipo; a descrição vem abaixo e
não há botão de ampliação nessa variante. Os demais desenhos e os geradores
ggplot usados pelo Word permanecem nas rotas existentes. Verificação:
`inst/app/tests/test_transversal_generico_dinamico.R` e conferência reativa
em 75%/100% no módulo isolado.


Na aba Tipo, a opção Um fator apresenta três subabas locais na coluna esquerda:
Esquema genérico, Peixes e pools e Mesas de ostras. O exemplo das ostras usa
quatro mesas por densidade e seis ostras por mesa: 12 UAs e 72 subamostras.
As figuras fornecidas pelo
autor são referências estáticas, sem aplicar valores ao formulário. Os esquemas
são exibidos em SVG com janela sobre o WebP, preservando os arquivos originais
e retirando da apresentação os blocos inferiores de texto. Legendas, contagens
e cuidados acompanham a subaba selecionada na coluna direita. As figuras usam
a largura da coluna, com retirada apenas das margens brancas laterais no
viewBox (largura original / 1,053), para ampliar os esquemas em 35% sobre
os 78% anteriores sem ultrapassar o painel. Não há link de ampliação nem
aviso de limite da janela na aba Tipo de Um fator.
A navegação usa `data-obs-navegacao-local`, conservando as duas colunas externas
e os demais tipos de transversal.

Arrumação visual de 03/10/2026: o desenho apresenta título à esquerda, cabeçalho “Fator de estudo” e colunas separadas “UA” e “Itens (pool)”. No Resumo, Excel e Word ficam empilhados à direita da tabela, com disposição vertical abaixo dela em telas pequenas. Os rótulos de pool e número de variáveis em Definições foram encurtados no transversal.

O cartão central de Definições usa uma tabela editável por categoria, com número de UAs e itens por UA (pool). Substitui o n uniforme da coluna esquerda e o seletor de pool igual/desigual. Coleta, resumo, gráfico e metodologia respeitam números diferentes de UAs entre categorias. Na ficha, `hierarquia$uas_por_grupo` preserva o vetor nomeado; `sitios_por_nivel` só informa um valor quando todas as categorias têm o mesmo n.

Um fator permanece como padrão. A opção “Incluir um segundo fator” cruza os níveis declarados e apresenta duas colunas de categorias, UAs e itens por UA. A coleta registra os fatores em colunas separadas; desenho, metodologia, dicionário e totais seguem as combinações. O aviso informa UAs e indivíduos/itens previstos e orienta a não misturar categorias dentro de um pool. Na ficha, `eixos$segundo_fator` registra o segundo eixo e a sugestão automática de análise fica vazia neste caso. O desenho alinha as categorias à direita, com cabeçalho Fator/Fatores dinâmico e maior abertura das setas.

Atualização de 03/10/2026: a aba **Desenho**, logo após a primeira, desenha o recorte temporal, os grupos, as UAs e os itens por UA a partir do plano atual. A última aba, **Resumo**, reúne o resumo do plano e apenas os dois downloads (Excel e Word), em botões com largura reduzida em 40% nas telas amplas. O Excel tem cabeçalho Ocean, bordas entre as células e linhas alternadas, sem mesclagens. O Word inclui o mesmo gráfico e a prévia das primeiras oito linhas da coleta, com todas as colunas, em duas seções A4 horizontais; o restante permanece em retrato. Para planos com mais de oito UAs por grupo, o desenho mostra até oito e explicita esse limite; a tabela e o Excel preservam os totais completos.

O transversal usa a curadoria `Curadoria_Literatura_R/Planejamento_03_TRANSVERSAL` como referência. Sua tela oferece somente Excel e Word. O Excel tem `coleta` (uma linha por UA, respostas vazias, lote/origem, data e observações) e `orientacoes` (plano local, preenchimento, descrição das colunas e cuidados). O Word é uma minuta de metodologia no tempo futuro, com distribuição de UAs e itens por grupo, campos não informados marcados como a definir e limites do desenho. A exportação Word usa officer/flextable diretamente, sem exigir Quarto. Não toma o n digitado como cálculo amostral nem informa sorteio realizado. Os downloads e contratos dos outros delineamentos permanecem em suas rotas atuais. Verificação: `inst/app/tests/test_transversal_saidas.R`.

### Longitudinal comparativo — curadoria e estrutura do transversal (03/10/2026)

Segue `Curadoria_Literatura_R/Planejamento_05_LONGITUDINAL`: as seis abas mantêm o percurso do transversal, com Definições em três colunas Ocean, desenho das mesmas UAs ligadas no tempo e somente Excel e Word no Resumo. O exemplo inicial é o de mesas de ostras nos três estuários; altura e sobrevivência são respostas sugeridas. Subamostras resumidas pela média usam `n_medidas`, sem pool físico. A meta final por grupo é ampliada por `ceiling(n/(1-perda))`, sem cálculo de poder.

O Excel tem `coleta`, `unidades`, `calendario` e `orientacoes`, com a mesma formatação Ocean do transversal. A coleta preserva cada UA em todos os momentos, respostas vazias, datas, ordem sorteada e campos de perdas. A aba unidades registra origem e características de partida; para inícios individuais, `data_inicio` é preenchida em campo e o calendário fornece dias e deslocamentos relativos. A data prevista comum é indicativa, sujeita à janela, ao acesso e ao protocolo. A semente estabiliza a ordem dos grupos e das UAs entre tela e downloads.

A metodologia descreve um plano futuro, linha de base, sincronia, manutenção dos códigos e possíveis perdas informativas. Modelo misto e interação grupo × tempo permanecem orientações para análise posterior; a passagem automática continua sem validação (`analise_sugerida = NULL`). O Word reutiliza o exportador direto com título, contagens e fontes próprios do longitudinal. Verificação em `APOIO/verificar_longitudinal.R`: exemplos das ostras (15 UAs/60 linhas) e viveiros (16 UAs/96 linhas), inícios individuais, sorteios, colisão de nomes, downloads e regressão das saídas transversais. O teste antigo do longitudinal precisa declarar perdas zero para reproduzir sua contagem anterior; seu cenário transversal antecede a ficha atual com dois fatores.

- **Ficha de planejamento — lacunas conhecidas:** (a) a coluna do eixo é um campo opcional do Plano amostral (`coluna_grupo`), único para grupos, impacto e gradiente; se ficar vazio, `eixos$<eixo>$coluna` é `NULL`, o cabeçalho omite o fator e a análise pré-seleciona só a resposta; a ficha só chega aos outros módulos quando o pesquisador clica em **Usar esta ficha nas análises**; (a2) o **Longitudinal Comparativo** já grava o eixo do tempo (`eixos$tempo` com coluna `momento` e os nomes declarados), `hierarquia$momentos`, `repeticao_temporal = TRUE` e a `unidade_coluna` do identificador repetido (o formulário tem cartão próprio de momentos), e a planilha de coleta sai em formato longo (uma linha por unidade × momento); mesmo assim `analise_sugerida` continua `NULL`, sem dica, até haver passagem validada para o modelo misto de medidas repetidas que a aba Metodologia sugere; a `origem` da ficha dos observacionais agora usa o título do catálogo de cada delineamento (antes saía "Transversal comparativo" para todos); (a2b) o **Estudo de gradiente** (antes "Por gradiente") ganhou painel próprio em três abas (24/09/2026), com o eixo contínuo descrito na passagem do contrato 1, dica de regressão no cabeçalho e aviso não bloqueante abaixo de 5 estações; `ficha_niveis()` devolve `NULL` para eixo contínuo, para o Quanto amostrar não pré-preencher grupos a partir do número de estações, e `ficha_nomes_niveis()` segue `NULL` (eixo contínuo não tem nomes de níveis); (a2c) o **De impacto (CI, BA, BACI)** ganhou formulário próprio (24/09/2026): antes caía no formulário do transversal e herdava os exemplos de bexiga natatória; agora a Coluna 1 pergunta a condição dos sítios (impactado × referência, com exemplos de ambiente — efluente de aquicultura, dragagem, barragem), um seletor **CI / BA / BACI** e, no BA/BACI, os momentos antes/depois com o sítio como unidade repetida; a planilha, o dicionário, o texto de metodologia e o modelo recomendado da aba 4 mudam conforme o tipo (CI = teste t de amostras independentes, BA = teste t pareado, BACI = interação local × tempo, o sinal de interesse); a ficha grava `eixos$impacto` (condição dos sítios) e, no BA/BACI, também `eixos$tempo` (momentos), `hierarquia$momentos`, `repeticao_temporal` e `unidade_coluna` = sítio; `analise_sugerida` segue `NULL` até haver passagem validada para cada tipo; as sugestões de variáveis de resposta do impacto são de qualidade de água (oxigênio dissolvido, turbidez, condutividade, amônia, sólidos suspensos), acompanhando o tipo de plano, e não as de bancada dos comparativos; (a3) o método de n por biomassa (sub-pooling) **saiu do Quanto amostrar em 24/09/2026**: aba, `mod_n_biomassa.R`, `ficha_parte_n_biomassa()` e os campos `k_por_nivel`/`sub_pooling` da `hierarquia` foram removidos juntos, pois nenhum outro módulo os lia; se o sub-pooling voltar ao planejamento, o ponto natural é o painel do delineamento, onde o pool já é declarado; (a4) os delineamentos observacionais já gravam os **nomes** dos níveis em `eixos$grupos$nomes`; o leitor `ficha_nomes_niveis()` saiu com o biomassa (24/09/2026), os nomes ficam gravados para uso futuro e não há campo de digitação de nomes por ora; (a5) **Monitoramento (Séries Temporais)** tem tela própria (`mod_monitoramento.R`), com as cinco abas e quatro subabas de Definições descritas acima: não entra no `catalogo_delineamentos_observacionais` nem usa `planejamento_observacional_painel`, porque seu produto é uma planilha de coleta com calendário (abas `dados` e `metadados`, fórmulas vivas nas colunas de índice), não um croqui de sorteio; a integração com a ficha é leve (só `origem`, `tipo` e `analise_sugerida`) e o Excel baixado é produto local, fora do contrato 3; é o único módulo que usa `openxlsx` (fórmulas e estilos) e `shinyWidgets` (seletor mês/ano), exceções aprovadas pelo autor — todo o resto do app segue com `writexl`; (b) no ramo experimental, só o DIC recebe `analise_sugerida`; DBC, DQL, fatorial e parcelas subdivididas levam bloco, linha, coluna e repetição apenas como `hierarquia$colunas_id`, com sugestão `NULL`, até haver análise validada para cada um; (c) `n_planejado` é um só e cobre os cinco métodos do Quanto amostrar: vale o último cálculo feito, por qualquer deles; nas abas de estimação e na de relação entre variáveis, `valor` guarda o n total; nas comparações de médias e de proporções, `valor` guarda o n por grupo e `total` o total; (d) a ficha é uma só por sessão: planejar dois estudos seguidos mistura partes, e `origem` indica a última fonte; (e) a Comunicação exporta a ficha vigente, sem conferir se ela corresponde à planilha analisada.
- **Delineamentos experimentais → exportação:** Word e ZIP próprios preservam croqui e ficha de campo, mas usam estrutura anterior à rota integrada. Esses downloads (`mod_experimental_design.R`) **não** levam a ficha de planejamento; ela segue pelo ZIP de Variáveis de coleta e pelo Projeto R integrado. Auditar os cinco delineamentos antes de migrar; não reescrever seus geradores nesta passagem.
- **Análises com rotas próprias ou código de estudo ainda não validado:** a lista de tipos reconstruíveis garante o resultado via pacote, não certifica que o código passo a passo do QMD executa para todos os tipos. `exportacao_tipos_com_codigo_vivo` delimita os tipos cujo trecho de estudo roda; os demais ficam para leitura. Visualização, mapas, séries e módulos sem registro editorial permanecem fora da rota integrada até auditoria própria.

Regra de manutenção: ao mudar uma passagem, confira **origem → campos recebidos → destino → reprodução no Projeto R**. Se a passagem ainda não puder ser feita com segurança, mantenha as rotas separadas e registre aqui a fronteira.

## Atualização da exportação integrada — 02/10/2026, versão 0.1.16

> **Histórico.** Desde a 0.3.51 o projeto tem um QMD só, em ClaRa. Vale `docs/PROJETO_VARIAS_ANALISES.md`.

A seleção de várias análises entrega dois documentos: relatorio_completo.qmd para HTML e relatorio_artigo.qmd para Word. O _quarto.yml encaminha os produtos do Render para saida/relatorios. Cada QMD da rota integrada ainda conserva os chunks sincronizados com R/analise.R, com conferência explícita de seu próprio arquivo; a migração dos cálculos para o molde nativo permanece pendente. O motor reconstruível do teste t independente usa o padrão de barras transparentes, pontos, IC bilateral da média por grupo e rótulo média ± DP. O IC inferencial da diferença continua na tabela.

Revisão visual de 07/10/2026 do transversal: a estrutura voltou a ser a do delineamento, com um recorte de coleta que se abre por setas para os grupos e destes para as UAs. Até cinco UAs por grupo são desenhadas; as contagens mantêm os totais e indicam unidades adicionais na ficha. O único elemento emprestado do infográfico anterior é a miniatura de composição à direita: uma bolinha para item único e várias bolinhas para um pool físico, sempre levando a uma UA. Cada grupo conserva seu n e seu pool, sem depender das espécies do exemplo. Uma faixa curta no rodapé informa a regra de uma UA por linha e até três respostas, com indicação das demais na ficha. Tela e Word usam a mesma função; não mudam a coleta nem os cálculos. A altura da tela acompanha o número de grupos. Verificação existente `test_transversal_saidas.R` concluiu, incluindo Excel, Word, UAs desiguais e dois fatores. Prévias adicionais (água, item único, pool grande e dois fatores) em `../APOIO/revisao-planejamento-transversal-alinhado/`, geradas por `../APOIO/verificar_desenho_transversal.R` e conferidas visualmente. A sessão interativa Shiny não foi conferida nesta revisão.

Exercício transversal de faixas ambientais (07/10/2026): a nova aba **Exercício** carrega três faixas de um mesmo sistema estuarino (interno, externo e costa), cinco estações por faixa e uma amostra de água por estação, totalizando 15 UAs sem pool físico. Ela não fixa a distância entre estações: a turma deve completar local e período, quadro e critérios de seleção, hidrodinâmica, estudo-piloto e a justificativa do espaçamento. Ao habilitar localização, a ficha e o Excel recebem `latitude_wgs84`, `longitude_wgs84` e `precisao_gps_m` (5 m no exercício); coordenadas permanecem vazias até o planejamento espacial ou campo. A decisão espacial também segue em `hierarquia$localizacao_planejada` da ficha. A contagem e as coordenadas não certificam independência nem generalização para outros sistemas.

Revisão visual de 04/10/2026 do longitudinal: substituídas as linhas individuais por infográfico em ggplot, construído como o transversal. Cada faixa é um grupo e os símbolos de UA com os mesmos códigos reaparecem nas visitas. A parte inferior explica UA → medidas internas → registro, informa unidades distintas versus linhas e resume perdas e sincronia. Desenho de planejamento, sem respostas ou trajetórias simuladas. Altura inicial da tela reduzida de 720 para 560 px. Prévia: `APOIO/longitudinal_infografico.png`.

Revisão de independência do longitudinal (04/10/2026): símbolos genéricos para todas as UAs; cartões inferiores com mais espaço e até três nomes de resposta, preservando todas as colunas na coleta. Distinção explícita entre unidades de cultivo e replicação ambiental na aba Desenho, nos cuidados, na metodologia e no dicionário. O esquema não tem escala espacial e não comprova independência. Resumo por UA depende da resposta (média de altura/peso, proporção de sobrevivência). Discussão e prompt externo registrados em `APOIO/independencia-longitudinal-tanques-rede.md`.

Organização da Ficha do delineamento longitudinal: quatro sub-abas correspondentes às planilhas do Excel — Coleta, Unidades e características de partida, Calendário previsto e Orientações. As orientações exibidas usam a mesma tabela reativa da exportação; as quatro tabelas aparecem uma única vez, em suas próprias sub-abas.

Aba Modelo e cuidados do longitudinal: modelo ocupa a largura superior, com a função em tamanho legível e dois parágrafos curtos explicando resposta, fator, visitas, interação, intercepto aleatório por UA e tabela de dados. Os nomes seguem os campos do formulário. Cuidados aparecem abaixo em duas colunas, com uma coluna em telas pequenas, evitando o vazio da disposição anterior. O exemplo de lme é explicitamente para resposta contínua e não dispensa avaliação da dependência temporal.


### Piloto transversal — layout e exemplos editáveis (15/10/2026)

O Transversal comparativo mantém as cinco abas e ganha escolha de exemplos por
variante, com prévia, preenchimento explícito e edição livre posterior. O catálogo
`exemplos_transversal()` fica em `registro_variantes.R`; são exemplos ilustrativos,
sem respostas simuladas e sem recomendação automática de análise. O carregamento
aguarda os campos dinâmicos e termina; não vincula as edições futuras ao exemplo.
A troca de plano preenchido oferece confirmação e cancelamento.
`www/planejamento-transversal.css` limita o novo visual ao Transversal, com três
colunas nas larguras amplas e duas/uma conforme o espaço útil. Desenho, tabelas,
metodologia e downloads continuam lendo o plano editado. Os contratos da ficha,
das execuções e da exportação integrada permanecem separados.
Conferência: `test_transversal_exemplos_layout.cjs` em 75%/100% e janela estreita;
registros e ressalva dos processos R em `docs/REVISAO_TRANSVERSAL_LAYOUT_EXEMPLOS.md`.

Comparação ambiental livre (16/10/2026): no transversal, `comparacao_ambiental = outro`
abre `comparacao_ambiental_outro`. O alcance textual usa a descrição apenas enquanto
a escolha está ativa; metodologia/Word e orientações/Excel consomem esse alcance.
A ficha registra o tipo e a descrição ativa em `hierarquia$comparacao_ambiental`.
Ocultar conserva o campo na tela sem incluir a descrição inativa nas saídas.

Ajuste de Grupos e Quantidades (16/10/2026): grade principal em duas colunas,
com pergunta/fatores/UA à esquerda e quantidades/composição/sítios à direita,
alinhadas pelo topo. Fatores e UA ficam lado a lado dentro da coluna esquerda
somente nas larguras amplas; os blocos se empilham na janela menor.

Leitura das etapas (16/10/2026): “Defina o estudo” organiza os cartões 1–3 em
sequência vertical; “Monte a amostra” reúne 4 e, quando houver sítios, 5.
A coluna esquerda não se subdivide em outras colunas de cartões; somente campos
curtos relacionados compartilham uma linha. A numeração é apresentação, sem mudar
IDs ou valores dos campos.

Resumo transversal (16/10/2026): duas colunas com cartões numerados, revisão e
pendências à esquerda, tabela e downloads à direita. O Resumo usa a grade própria
`obs-resumo-transversal-grade`, sem alterar as grades de outros delineamentos.
Os downloads mantêm IDs e handlers; o texto sobre os arquivos fica junto dos botões.

Padrão visual do Plano de Coletas e Medições e Resumo (16/10/2026): `obs-duas-colunas` controla a
grade responsiva e `obs-painel-coluna` controla os painéis, títulos e cartões.
No Plano de Coletas e Medições, respostas e procedimentos ficam à esquerda;
local, período e seleção ficam à direita. A localização espacial fica na ajuda
“Espaçamento e localização”, quando pertinente ao tipo de UA. Os campos mantêm
seus IDs e o tamanho dos painéis continua centralizado na regra compartilhada.
O padrão está restrito ao Transversal e pode ser reutilizado nas próximas revisões.

Painéis externos do Transversal (16/10/2026): Grupos e Quantidades, Plano de Coletas
e Medições, Texto metodológico e Modelo e cuidados usam `obs_transversal_definicoes_ui()`
e `obs_transversal_painel_ui()`. A referência “Defina o estudo” foi medida antes
da mudança: 546 × 574,5 px em janela útil de 1462 × 1080, zoom 100%; a largura
acompanha a janela. `www/planejamento-transversal.css` centraliza altura de
574,5 px, preenchimento de 12 px, intervalo de 14 px e colunas de larguras iguais.
A altura não é calculada pelo conteúdo. Em janela menor os dois painéis se
empilham, conservando as mesmas medidas entre as quatro subabas.
`www/planejamento-transversal.js` mantém os próprios controles e seus bindings:
blocos excedentes ficam visíveis na continuação abaixo da dupla, com um link no
painel; ajudas extensas abrem em diálogos fora do fluxo. Listas com mais de três
grupos têm editor completo em diálogo; para respostas, o editor completo aparece
a partir de três variáveis. A metodologia divide os
mesmos tópicos da exportação entre as duas colunas e mantém leitura e cópia
integrais. Não há corte, rolagem interna dos painéis ou clonagem de inputs.
Conferência: `inst/app/tests/test_transversal_paineis_uniformes.cjs`.

Navegação do Transversal (16/10/2026): Tipo → Definições → Desenho → Tabelas de
coleta → Metodologia → Resumo. Definições conserva apenas Grupos e Quantidades e
Plano de Coletas e Medições. Metodologia contém Texto metodológico e Modelo e cuidados,
sob `metodologia_transversal`; os mesmos componentes foram transferidos uma única
vez, preservando IDs, painéis, geração e cópia do texto. “Montar meu estudo”
abre Definições → Grupos e Quantidades sem atualizar campos.

Tipo transversal (16/10/2026): a estrutura é escolhida somente no painel esquerdo.
À direita, quatro exemplos do catálogo, um por variante, formam uma lista estática
em `obs_transversal_exemplos_ui()`, com estrutura, UA e análises condicionais.
Não há seleção, prévia, carregamento ou mensagens de plano derivado de exemplo.
Os handlers antigos de aplicação foram retirados; nenhum valor já preenchido é
limpo. `exemplos_transversal()` conserva o catálogo de referência para consulta
e testes, sem alimentar inputs. Conferência do fluxo e capturas em 75%, 100% e
janela menor: `inst/app/tests/test_transversal_exemplos_layout.cjs`.

Desenho transversal (16/10/2026): `desenhar_plano_transversal()` reserva áreas
para título/subtítulo, eixo temporal, janela, origem, grupos, UAs, composição,
resumo e legenda. As quebras medem a fonte em dispositivo PDF sem arquivo; os
textos cabem nas áreas, e a altura acompanha as linhas necessárias. A prancheta
de 1200 px guarda medidas em `attr(plot, "transversal_layout")`. A tela rende
em resolução dupla e conserva a proporção com CSS; em janela estreita, a figura
tem largura mínima de 960 px com consulta horizontal por teclado. O Word gera
o mesmo desenho nas dimensões naturais e o insere proporcionalmente na página.
Mostram-se até seis grupos, cinco UAs por grupo e cinco itens por composição;
contagens resumidas indicam o excedente, e os totais incluem todo o plano.
A legenda ocupa a largura inteira. IDs, coleta e relações do delineamento
permanecem os mesmos. Conferências: `test_transversal_desenho.R` mede os textos
renderizados; `test_transversal_desenho_zoom.cjs` verifica a aba em 75% e 100%.

Plano de Coletas e Medições (16/10/2026): medidas e procedimentos ocupam a
coluna esquerda (passos 1–2); local/período e seleção ficam à direita (3–4).
O rótulo da subaba mudou; seu valor interno legado conserva atalhos salvos.
`local_periodo` passa a ser o campo Local e conserva literalmente qualquer
registro anterior; não há interpretação ou separação automática. O novo
`periodo_coleta` começa vazio. `local_periodo_transversal()` os reúne somente
nas saídas (metodologia, orientações e Resumo). A ficha conserva os dois
registros em `hierarquia$plano_coletas_medicoes`, junto dos procedimentos,
critérios e opções de bancada/origem. `origem_lotes_detalhes` só é exibido e
usado nas saídas quando `origem_lotes` está marcado; ocultar mantém o valor
do controle. As variáveis novas começam vazias, e `respostas_memoria` preserva
as já editadas. A tabela completa de três ou mais respostas abre em diálogo,
preservando os controles de adição e remoção no painel. Não há nova edição de
tipo ou quantidade de UAs nesta subaba.
Conferências: `test_transversal_plano_coletas.R` e `test_transversal_plano_coletas_zoom.cjs`.

Esquemas didáticos da aba Tipo (16/10/2026): `esquema_transversal_svg()` no
registro de variantes desenha grupos, cruzamento completo 2 × 2, sítios por
categoria e ocasiões com UAs distintas. Círculos preenchidos são UAs, exceto
na variante espacial: a caixa de cada sítio é a UA. Círculos vazados com
contorno pontilhado indicam somente possíveis subamostras. As quantidades
são ilustrativas e não alimentam o plano nem dimensionam a amostra.
A figura tem composições ampla e estreita, alternadas pela largura de seu
contêiner; legenda e texto de apoio ocupam áreas próprias. O seletor existente
continua sendo a única escolha da estrutura. Teste na interface:
`test_transversal_tipo_esquemas.cjs`.

Revisão da variante Um fator (16/10/2026): `esquema_um_fator_referencia_svg()`
substitui somente sua ilustração por uma composição completa na coluna esquerda:
cabeçalho, grupos azul/verde/laranja, quadro explicativo, ampliação de uma UA do
Grupo C com subamostras internas, legenda e nota de dimensionamento. Cada grupo
mostra seis UAs ilustrativas; a ampliação é a mesma UA e não entra na contagem.
A largura da coluna é ampliada nessa variante. Na composição estreita, o quadro
explicativo precede os grupos, dentro da mesma figura, sem rolagem interna.
A aba Tipo de todas as variantes transversais deixa de exibir a ajuda “Outras
perguntas que cabem aqui”, o botão Montar meu estudo, sua nota e a barra de etapas.
A navegação para os campos continua pela aba Definições. O observador do botão
removido também saiu; dados e contratos do planejamento permanecem os mesmos.

Revisão de Dois fatores (16/10/2026): `esquema_dois_fatores_referencia_svg()`
reproduz a matriz cruzada 2 × 2, com cinco UAs ilustrativas por combinação,
quadro explicativo e ampliação de uma UA de B × Y com três subamostras opcionais.
A faixa temporal azul-clara permanece; a faixa de título não ocupa espaço.
`medidas_esquema_transversal_referencia()` e a classe compartilhada
`obs-tipo-esquema-referencia` definem a mesma prancheta, escala e alinhamento
dos esquemas de Um fator e Dois fatores, nas composições ampla e estreita.
Tudo fica dentro da coluna esquerda, sem alterar campos ou contagens do plano.
Conferência de geometria, símbolos, valores preservados e alternância em 75% e
100%: `test_transversal_dois_fatores.cjs`; capturas em
`outputs/transversal-dois-fatores/`.

Ajuste posterior da figura de Um fator: as duas faixas superiores (título e
subtítulo temporal) foram retiradas a pedido do autor. A prancheta desconta
esse espaço, sem deixar uma lacuna acima dos grupos. Após as reduções
proporcionais solicitadas, o SVG ocupa 57,6% da largura disponível, centralizado.

Na revisão seguinte, a figura de Um fator passa a alinhar à esquerda. O texto
“Ambas comparam um fator…” ocupa o espaço à sua direita, dentro do mesmo painel,
quando a largura útil desse painel é de pelo menos 600 px. A figura conserva
sua largura de 57,6%; abaixo desse limite, o texto volta para baixo dela.

Tipo, composição com dois painéis fixos: a grade passa a usar duas colunas
iguais em todas as variantes. `ajustarTipo()` em `planejamento-transversal.js`
define uma única altura pela janela e pela posição da grade, sem medir conteúdo
para determinar as bordas. A figura fica centralizada na área flexível, com o
texto de distinção abaixo; a proporção do SVG é conservada pelo viewBox. Em
janelas curtas mantém-se o mínimo de 520 px; na disposição responsiva empilhada,
os dois painéis têm o mesmo mínimo de 640 px e a página permite consulta vertical.
As legendas e os textos têm áreas próprias dentro dos painéis. Conferência:
`test_transversal_tipo_paineis.cjs`, incluindo troca das quatro variantes.
A figura usa agora a área restante do painel, centralizada e limitada a 520 px
de largura, como na composição de referência; o viewBox reduz a escala quando
a altura disponível exige. Os wrappers de saída HTML mantêm caixas de layout
explícitas para impedir que `display:contents` e o alinhamento legado zerem a figura.

Definições, quantidades sempre na coluna direita: `ui_amostra_categorias` rende
a tabela diretamente para qualquer número de grupos ou combinações. O cartão
Quantidade e composição tem `data-obs-fixo`, fica no painel Monte a amostra e
não é transferido para complementos. A região Quantidades por grupo tem rolagem
própria, cabeçalho aderente e acesso por teclado, mantendo os inputs originais.
O trecho Entenda a composição foi removido. Os demais auxílios, como descrever
a formação do pool, continuam disponíveis. Verificação:
`test_transversal_tabela_coluna.cjs`.

### Layout compartilhado dos observacionais (16/10/2026)

Exceção por aba, aprovada em 16/10/2026: **Desenho** e **Tabelas de coleta**,
incluindo todas as suas subabas e variantes, usam a largura total do módulo.
`data-planejamento-layout="amplo"` impede que o controlador crie as duas molduras
nessas áreas. O desenho mantém a proporção e a leitura ampliada; as explicações
ficam abaixo. Tabelas mantêm navegação, paginação e contagens. A mesma exceção
vale para Croqui e Ficha de campo dos cinco experimentais: os resultados ficam
acima da configuração e da exportação, cujos controles e estados são mantidos.
A regra fica em `skills/refinar-delineamentos-catalyser/SKILL.md`.

Esta revisão substitui as medidas fixas e as regras de excedentes descritas
acima. As quatro famílias do catálogo e Monitoramento usam a classe `obs-layout-global` e os
mesmos `www/planejamento-observacional.css` e `.js`. Cada folha da navegação
recebe uma dupla de painéis externos com `repeat(2,minmax(0,1fr))`, intervalo,
bordas e preenchimentos comuns. Os próprios nós dos controles são conservados.
Os cartões internos mantêm altura natural e conteúdo alinhado ao topo.

A altura vem da janela visível menos a posição real da dupla e 18 px de margem
inferior. Abas, subabas, orientações, avisos, sidebar e zoom entram nessa medida.
ResizeObserver e os eventos de navegação, edição e expansão recalculam o layout.
O script antigo `planejamento-transversal.js` deixa de ser carregado; as cópias de
metodologia passam ao componente comum. O CSS transversal conserva a identidade
visual, sem a altura antiga de 574,5 px nem a expansão desigual de largura.

A adaptação reduz espaços, preserva as proporções das figuras e limita fontes
de campos a 14 px e textos a 13 px na última etapa de compactação. SVGs não são
reduzidos novamente se isso levar seus rótulos abaixo de 11 px. Somente conteúdo
marcado explicitamente com `data-obs-auxiliar` pode sair da visualização, sempre
identificado no aviso. As tabelas DT mantêm paginação e contagens, ajustando as
linhas por página quando necessário, sem retirar dados nem criar rolagem interna.
Os desenhos têm consulta ampliada, usando a imagem atual do planejamento.

Quando campos ou informações essenciais ainda não cabem, a tela declara a
limitação: ambos os painéis crescem juntos e a página segue verticalmente.
Essa exceção é explícita; não há recorte, ocultação de campos ou rolagem dentro
dos painéis. Nenhum conteúdo essencial é retirado para simular um encaixe.

Correção de Grupos e Quantidades (16/10/2026): essa subaba deixa de usar a
extensão dos painéis e o aviso de limite. A altura considera também os
preenchimentos, bordas e margens dos contêineres externos inferiores. Cartões,
títulos e campos usam espaçamentos compactos; números têm 28 px e as linhas
da tabela ficam próximas de 35 px. `fator2_niveis` conserva ID, rótulo e valor,
e fica ao lado do nome do segundo fator, na coluna esquerda, seguindo a mesma
disposição da primeira linha de fatores e grupos. A orientação da UA passa ao cabeçalho do
cartão; a comparação ambiental e sua descrição compartilham uma linha.
Conferência na janela de 1573 × 825 px, com seis cruzamentos, pool e campos
adicionais: `test_transversal_grupos_compacto.cjs`; capturas em
`outputs/transversal-grupos-compacto/`.
As tabelas de quantidades continuam no painel direito e todos os seus inputs
continuam presentes, inclusive no modo de limitação.

Verificação: `test_observacionais_layout_global.R` e `.cjs`; o teste de navegador
percorre as abas e subabas das onze configurações do catálogo (quatro transversais,
uma longitudinal, três gradientes e três impactos) e das quatro frequências de
Monitoramento, em 75% e 100%, além de expansões, doze grupos, janela menor,
sidebar e ampliação. `test_observacionais_layout_limites.cjs` acrescenta dez
variáveis, texto longo, cópia completa, retirada identificada e restauração.
Capturas e medidas ficam em
`outputs/observacionais-layout-global/`. Os contratos de coleta, ficha e
exportação são conferidos pelos testes existentes dessas famílias.

Monitoramento mantém seu servidor e seus contratos próprios. `mod_monitoramento.R`
carrega os mesmos assets e expõe os dois trechos de metodologia em recipientes
separados, mantendo o gerador anterior disponível. O componente protege molduras
contra atualizações de outputs e traz rodapés posteriores à grade para dentro dos
painéis. O calendário, a tabela, os índices e as exportações permanecem no módulo;
`test_monitoramento.R` confere essas saídas.

Terceira variante do Tipo transversal: “Um fator — categorias com sítios aninhados”
conserva o valor `sitios_categorias` e os contratos do plano. A figura didática
`esquema_sitios_referencia_svg()` mostra dois habitats, seis sítios independentes
e subamostras opcionais contidas neles. A tabela explicativa e os cuidados
metodológicos ficam na coluna direita; as outras variantes mantêm os exemplos.
A compactação da tabela é específica dessa variante, com fontes de 13 px.
Conferência: `inst/app/tests/test_transversal_sitios.cjs`.

Correção da referência visual dos sítios aninhados: a aba Tipo usa agora o PNG
original fornecido pelo autor, `www/transversal-sitios-referencia.png`, sem
redesenho. O SVG enquadra a imagem a partir de y=100, retirando somente a faixa
superior de título. Subtítulo, quadros, ampliação, setas e legendas permanecem.

Quarta variante do Tipo transversal (16/10/2026): Tempo como fator apresenta
transversal repetido, com novas UAs em cada ocasião. O esquema vetorial usa a
prancheta compartilhada de 800 × 472, seis UAs por ocasião (U01–U18), três cores
e ampliação de U18 com subamostras internas. Não há vínculos entre indivíduos.
A coluna direita substitui o catálogo de exemplos por tabela e orientações de
independência, organização dos dados, comparabilidade e limites causais. O
formulário conserva o cruzamento opcional com grupos e os contratos anteriores.
Os números são ilustrativos. Conferência: test_transversal_tempo.cjs.

Referência visual de Tempo como fator: por solicitação posterior do autor, o
esquema vetorial foi substituído pelo PNG original enviado, integral e sem
redesenho (`www/transversal-tempo-referencia.png`, 1272 × 784). O SVG apenas
acomoda a imagem proporcionalmente no mesmo painel; explicações e controles
permanecem. Os códigos U01–U18 deixam de ser sobrepostos à figura original.


### Monitoramento — três variantes (18/10/2026)

`mod_monitoramento.R` conserva servidor autossuficiente e saídas próprias. Tipo
seleciona série única, paralelas ou covariável, com seis SVGs separados e exemplos
acessíveis. Calendário irregular e observações por ocasião complementam o plano.
`tabela_plano_monitoramento()` preserva linhas originais com observacao_id e
status_coleta; `contagem_monitoramento()` distingue pontos, ocasiões, observações
e registros. Não há agregação automática nem equivalência com réplicas.
Metodologia da tela e Word leem `conteudo_metodologia_monitoramento()`.
Detalhes, revisão dos materiais, verificações e limites:
`docs/REVISAO_MONITORAMENTO_TRES_VARIANTES.md`.

### Avaliação de impacto — quatro variantes (18/10/2026)

BACI, BACI assimétrico, BA e CI compartilham o cadastro canônico em R/impacto_areas.R.
Tipo tem oito SVGs separados com esquema/exemplo e ampliação. O cadastro aceita
impactos múltiplos; assimétrico valida um impacto e vários controles. Plano de
Coletas e Medições recebe respostas à esquerda, operação/calendário à direita;
campos adicionais seguem para ficha, metodologia e exportações. Réplicas de
bancada têm tabela separada vinculada à subamostra_id e não multiplicam registros
de campo. Nenhuma análise vem marcada e analise_sugerida permanece NULL.
Distâncias são consulta contextual e não sobrescrevem decisões ao trocar grupo.
Detalhes, testes e limites de certificação visual:
docs/REVISAO_IMPACTO_QUATRO_VARIANTES.md.

Navegação do impacto (18/10/2026): Metodologia passa a ser aba principal, entre
Tabelas de coleta e Resumo, com Texto metodológico e Modelo e cuidados.
Definições conserva Pergunta e unidades, Escalas de amostragem e Plano de Coletas
e Medições. Os componentes foram movidos uma única vez, preservando IDs,
conteúdo, campos, cópia e exportações. Conferida a árvore da interface e a
unicidade dos IDs em outputs/impacto-quatro-variantes/verificar-navegacao.R.

Definições compactas do impacto (18/10/2026): três duplas de painéis, com CSS
restrito em `planejamento-impacto.css`. Pergunta/evento/covariáveis ficam à
esquerda; unidade acompanhada e seleção à direita. Escalas apresenta síntese de
até cinco locais e totais à esquerda, dimensões e justificativa à direita.
Plano de Coletas e Medições reúne respostas/procedimentos/bancada à esquerda,
calendário/padronização/falhas à direita. Rótulos e notas foram resumidos.
Cadastros completos de respostas e locais e consultas extensas abrem em diálogos
nativos, conservando os próprios inputs e IDs, sem clones. A síntese explicita o
acesso ao conteúdo completo; nenhum registro ou campo foi excluído.
Conferência no Chrome, área útil 1299 × 825: as 12 combinações (três subabas ×
quatro variantes) cabem em painéis de largura e altura iguais, sem aviso de limite.
Edição e persistência de variável/unidade e quantidade de sítios verificadas.
Medidas e captura: outputs/impacto-quatro-variantes/definicoes-medidas.json e
plano-coletas-compacto.png.

### Impacto — construção do plano (18/10/2026)

A ordem espacial é locais → sítios → subamostras; campanhas atravessam esses
níveis. Configurações comuns e individuais compartilham o plano canônico.
`impacto_quantidade_locais()` guarda e recupera locais reduzidos, e
`impacto_subamostras_sitio()` registra diferenças por sítio. Resumos somam as
quantidades reais. Assimétrico com múltiplos impactos encaminha para BACI.
Tipo usa visão curta reativa; Desenho traz SVG completo e detalhe selecionável.
Campanhas novas seguem T1…; vínculos legados conservam A01/D01.
BA pode usar embarcações → viagens → peixes, em cadastro e coleta próprios,
sem locais/sítios artificiais. Nenhuma análise ou suficiência é inferida.
Revisão, contratos, verificações e limites:
`docs/REVISAO_IMPACTO_PLANO_EDITAVEL.md`.

### Escalas de amostragem — distribuição visual (18/10/2026)

Na configuração espacial de impacto, a coluna esquerda reúne locais, sítios e
subamostras. A direita reúne aviso de variante, cadastro individual, síntese,
totais e consulta de dimensões/distâncias. Os mesmos controles e identificadores
são conservados; a estrutura BA por embarcações mantém sua composição própria.


### Impacto — três subabas práticas (19/10/2026)

Definições passa a Pergunta e locais, Sítios e subamostras e Campanhas e medições,
conservando seus valores internos. Tipo usa os cinco PNGs originais do autor;
Desenho mantém SVG reativo e largura total. BACI simétrico novo começa 1 × 1;
presets explícitos e oferta de mudança por igualdade/desigualdade preservam
cadastros. Datas podem ficar a definir. Respostas começam vazias e preservam
edições; covariáveis geram colunas vazias. Coleta conserva chaves legadas e
acrescenta aliases local_id/sitio_id/campanha_id, status e motivo de ausência.
A tabela Sítio × campanha é um modelo vazio para resumo posterior, também no
Excel. A minuta editável alimenta tela, cópia e Word. Justificativas e consultas
de escala ficam em Metodologia. Detalhes e verificações:
`docs/REVISAO_IMPACTO_REORGANIZACAO.md`.


### Monitoramento — planejamento revisado (19/10/2026)

Estrutura espacial e covariáveis são decisões independentes. Definições reúne
Sistema e pontos, Calendário de campanhas e Plano de Coletas e Medições;
Metodologia passa a aba principal. Campanhas e códigos estáveis vinculam
registros originais, quantidades desiguais e covariáveis em sua escala.
Excel exporta tabelas vinculadas; minuta editável alimenta tela e Word.
SVG sintético preserva totais sem inventar resultados. Detalhes, testes e
limites de verificação visual: docs/REVISAO_MONITORAMENTO_PLANEJAMENTO.md.

### Dois gradientes — figura dinâmica (22/10/2026)

A hierarquia no espaço usa `gradiente_dois_espaco_svg()`, no módulo observacional:
duas setas de 460 unidades SVG mantêm comprimentos iguais na tela, com escalas
próprias de X1 e X2. Cada UA ocupa o par previsto do cadastro; uma única ligação
amplia uma estação e suas subamostras ou itens de pool. Campos de Definições
atualizam posições, nomes, unidades e quantidades. A coleta, a ficha e a rota
Word existente conservam seus contratos. Verificação em
`inst/app/tests/test_gradiente_dois_desenho.R`: geometria, ligação única,
quantidades desiguais, medida direta, limite gráfico e atualização reativa.
As asserções deste teste e de `test_gradiente_hierarquias.R` concluíram;
o R 4.6.1 encerrou depois com erro nativo 3221225477. Prévia SVG conferida
no Chrome headless em `outputs/gradiente-dois-eixos/`.

### Gradiente — acompanhamento temporal opcional (23/10/2026)

Os quatro tipos compartilham, em Definições → Plano de Coletas e Medições,
uma caixa para acompanhar as mesmas UAs no tempo. Ao marcar, aparecem número
de campanhas, data inicial e intervalo em dias, semanas ou meses. Intervalos
mensais preservam o dia original, limitando-o ao último dia do mês quando necessário.
A coleta tem uma linha por UA × campanha, códigos C1…Cn, data prevista e data real
a preencher. X (e X2) medidos ficam vazios em cada visita; as previsões permanecem
no cadastro espacial. O desenho espacial mantém uma entrada por UA; somente a
hierarquia no tempo se expande. Sem a opção, permanece uma campanha C1.
A ficha grava calendário e eixo temporal, distinguindo n de UAs do número de
registros. Revisitas não encaminham automaticamente para regressão simples.
Verificações: tests/test_gradiente_temporal.R e test_gradiente_hierarquias.R,
em inst/app. As asserções concluíram; R apresentou falha ao encerrar (3221225477).
A conferência visual no navegador ficou pendente por falha da ferramenta.


### Longitudinal — Metodologia como aba principal (23/10/2026)

No Longitudinal comparativo, Definições mantém Grupos e Quantidades, Momentos e
unidade e Plano de Coletas e Medições. A aba principal Metodologia, entre
Tabelas de coleta e Resumo, reúne Texto metodológico e Modelos e cuidados.
Os conteúdos existentes foram movidos sem duplicar controles ou outputs; os
valores internos Metodologia e Modelo e cuidados são preservados nas subabas.
Conferência da árvore de navegação e unicidade dos IDs:
`inst/app/tests/test_longitudinal_navegacao.R`.


### Longitudinal — duas hierarquias dinâmicas (23/10/2026)

Desenho passa a Hierarquia no espaço e Hierarquia no tempo, ambas em largura
total. A matriz SVG compacta de `longitudinal_hierarquia_svg()` usa o cadastro
e o calendário de `long_plano()`: grupos, sítios, UAs identificadas, ocasiões e
subamostras. Espaço mostra a ordem das visitas, sem inferir distâncias físicas;
Tempo respeita as datas previstas, os intervalos e as entradas escalonadas.
Sem datas ou dias informados, conserva somente a ordem das ocasiões. Não há
valores de resposta simulados. Planos extensos têm síntese gráfica identificada
(até 40 UAs e 12 posições), conservando o plano completo nas tabelas. O gráfico
anterior permanece nas exportações. Testes: `test_longitudinal_hierarquias.R`,
`test_longitudinal_hierarquias_reativas.R` e `test_longitudinal_navegacao.R`, em
`inst/app/tests`. Prévia: `outputs/longitudinal-hierarquias/`.


### Longitudinal — tabela temporal e rótulos curtos (23/10/2026)

Hierarquia no tempo passa a tabela DT com todas as variáveis de `long_coleta()`,
10 linhas por página, busca e rolagem horizontal para consultar as colunas.
Grupo apresenta G1, G2…; Unidade amostral apresenta UA1, UA2… em sequência
única no estudo, repetindo o mesmo rótulo nas ocasiões da mesma UA. Nome do
grupo conserva o nome definido pelo pesquisador. A matriz espacial usa os
mesmos rótulos curtos; sítios e nomes dos grupos continuam identificados.
`longitudinal_rotulos_desenho()` e `longitudinal_tabela_tempo()` atuam apenas
na apresentação, preservando códigos permanentes, plano, ficha e exportações.
Verificações: `test_longitudinal_tabela_tempo.R`, hierarquias, navegação e
reatividade. Prévia de tabela em `outputs/longitudinal-hierarquias/`.


### Entrada escalonada — duas escalas coerentes (24/10/2026)

Por solicitação posterior do autor, Tipo conserva os PNGs anteriores nas duas
subabas (longitudinal-escalonada-generico.png e longitudinal-escalonada-peixes.png),
com o tamanho aprovado anteriormente. As duas escalas ficam no desenho dinâmico.
Desenho mantém largura total; na entrada escalonada, Hierarquia no espaço
mostra o calendário e uma segunda matriz relativa. Losangos indicam entradas,
círculos as medições; coorte permanece vinculada à UA. Hierarquia no tempo
conserva a tabela completa existente. Momentos e unidade permite editar entrada
e coorte por UA em tabela, com validação e preservação do cadastro arquivado,
cronogramas próprios e valores ao alternar variantes. As datas derivadas, coleta
e exportações continuam lendo o plano canônico.
Testes: test_longitudinal_entrada_escalas.R, test_longitudinal_entradas_reativas.R,
mais hierarquias e reatividade existentes. Asserções concluídas; R 4.6.1
encerrou com erro nativo 3221225477. Esquemas SVG renderizados no Chrome headless
e conferidos em outputs/longitudinal-escalonada/conferencia.png. A navegação
completa na aplicação em 75%/100% não foi certificada nesta rodada.


### Definições longitudinais — controles compactos (24/10/2026)

Por solicitação do autor, Grupos e Quantidades substitui o botão de cadastro
em janela por seleção de uma UA e uma única linha de campos editáveis, com
Atualizar UA na própria página. Entrada e coorte aparecem apenas na variante
escalonada. Identificadores duplicados são rejeitados; códigos, cronogramas
individuais e linhas arquivadas são preservados. Sítios identificados conserva
a tabela de pré-seleção existente. Momentos e unidade não exibe tabelas DT de
entradas ou datas realizadas; mantém os controles de planejamento e orienta
a consulta do calendário completo em Tabelas de coleta.
Conferência: test_longitudinal_definicoes_organizadas.R e
outputs/longitudinal-escalonada/verificar-identificacao.R concluíram as
asserções; R voltou a encerrar com falha nativa 3221225477.


### Numeração das UAs por grupo (24/10/2026)

Os rótulos longitudinais reiniciam em UA1 a cada grupo: G1-UA1…G1-UAn,
G2-UA1…G2-UAn. Dentro do mesmo grupo, a sequência continua entre sítios.
Desenhos, coleta, unidades, calendário e tabela temporal compartilham o mesmo
mapeamento; códigos permanentes e vínculos entre visitas não são alterados.
Verificação: test_longitudinal_tabela_tempo.R concluiu todas as asserções,
com a falha nativa já observada no encerramento do R (3221225477).


### Entrada escalonada — leitura do desenho (24/10/2026)

O primeiro quadro explicita Calendário de entradas; o segundo usa o título
Tempo decorrido desde a entrada (dias), distinguindo datas e dias relativos.
Cabeçalhos UA e Coorte identificam as linhas. A legenda escalonada reúne
orientações em um bloco Como ler, separado da ampliação de subamostras,
sem alterar plano, contagens, datas ou figuras da aba Tipo. SVGs renderizados
e conferidos em outputs/longitudinal-escalonada/legenda.png. Asserções de
escalas e hierarquias concluídas; persiste falha nativa do R ao encerrar.


### Identificação automática e prévia local (24/10/2026)

Atualizar UA foi substituído por Ver prévia/Ocultar prévia em Grupos e
Quantidades. Os campos aplicam alterações automaticamente pelo evento Shiny
do campo, associado ao código permanente e à variante da linha exibida.
Valores inválidos não substituem o cadastro; eventos de outra variante são
ignorados. A prévia local usa o plano canônico e acompanha as edições enquanto
visível. Mostra até oito UAs e doze visitas por UA, com indicação da síntese;
Desenho e tabelas conservam o plano completo.
Verificação: test_longitudinal_previa.R concluiu as asserções; R apresentou
a falha nativa já observada ao encerrar. Teste no Chrome com Shiny isolado
confirmou edição automática da coorte, atualização da prévia e botão Ocultar
prévia, sem erros de outputs. Materiais em outputs/longitudinal-previa/.


### Transversal de dois fatores — desenho dinâmico (25/10/2026)

`desenhar_plano_transversal()` apresenta Fator 1 e Fator 2 em colunas
separadas: um bloco por nível do primeiro fator se ramifica para os níveis
do segundo, seguidos das UAs e da composição de cada combinação. Os níveis
são recebidos de `combinacoes_transversal()`, preservando nomes personalizados,
quantidades e contratos de coleta e exportação. A aba Tipo não foi alterada.
Verificação: seis configurações de `test_transversal_desenho.R` sem
sobreposição, além de `test_composicao_ua.R` (quatro variantes, Excel e Word).
As asserções concluíram; persiste a falha nativa 3221225477 ao encerrar o R.


### Tipo transversal de dois fatores — referências e leitura (24/10/2026)

A coluna esquerda possui as subabas Esquema genérico e Exemplo aplicado,
com os PNGs integrais do autor em proporção 1:1 (transversal-dois-fatores-
generico.png e transversal-dois-fatores-aplicado.png). A navegação local
não aplica valores ao planejamento. A coluna direita apresenta caracterização,
pergunta, funcionamento, planejamento, exemplo espécie × sexo e cuidados,
como texto nativo sem novos controles. Três alíquotas significam uma
determinação por alíquota, três determinações por peixe e uma média por UA.
Prévia isolada dos componentes reais no Chrome em 100% e 75%: imagens
inteiras, painéis iguais, nenhum corte de texto ou erro visível. Capturas e
medidas em outputs/transversal-dois-fatores-tipo/. A aplicação completa
não concluiu a conferência nesta sessão; desenho, coleta e servidores foram
preservados nesta alteração de apresentação.


### Tipo transversal com sítios aninhados (25/10/2026)

As referências do autor ficam em três subabas locais: Esquema genérico,
Fauna associada a algas e Comunidades do entremarés. Não aplicam exemplos ao
plano. A leitura da direita explica categoria → sítio → UA → subamostra,
replicação espacial, dependência local, esforço e época de coleta. Nos exemplos,
o sítio contém UAs; seu papel não é universalizado. Medidas separadas, pool
físico e componentes da resposta de comunidade são distinguidos. Não há novos
controles nem alterações de desenhos, coleta ou exportação.
Prévia isolada dos componentes reais em 1573 × 825, zoom 75%/100%: painéis
iguais, três figuras integrais, texto de 13 px sem cortes ou aviso de limite;
alternância das variantes conferida. Capturas e medidas em
outputs/transversal-sitios-tipo/1573x825/. IDs únicos e funções fora da
apresentação preservadas. As asserções R concluíram, seguidas da falha nativa
3221225477 no encerramento. O teste test_transversal_definicoes_ui.R falha
na ordem de data-variante também na versão anterior a esta edição.


### Transversal com sítios — Definições e Metodologia (25/10/2026)

A variante sitios_categorias preserva o total de UAs por categoria e permite
distribuí-las entre sítios: S1:3, S2:2 significa cinco UAs em dois sítios.
O mesmo campo legado sitios_categoria_i aceita a lista antiga de um código
por UA; listas repetidas também representam várias UAs no mesmo sítio.
obs_transversal_expandir_sitios() valida inteiros positivos e soma igual ao
total informado. Campos vazios mantêm sítios pendentes, sem inventar locais.
Sítios são identificados pelo par categoria × sítio; códigos locais podem
repetir entre categorias. A coleta mantém uma linha por UA, e a coluna sitio
registra o vínculo, preservado nas subamostras, ficha e Excel. O dicionário
distingue ordem da UA de replicação espacial. Síntese e minuta contam sítios
e UAs separadamente; exemplos e rótulos não sobrescrevem o preenchimento.
Plano de Coletas e Medições orienta seleção em dois níveis, esforço, janela
temporal e respostas de comunidades. obs_transversal_sitios_modelo() alimenta
Modelo e cuidados: categoria fixa, intercepto por categoria:sitio como
possibilidade para respostas contínuas; limites, alternativas e natureza da
resposta são explícitos. A minuta compartilha orientação resumida. Não há
execução automática nem análise principal marcada por padrão nesta variante.
O desenho dinâmico não foi alterado nesta etapa, por solicitação do autor;
sua representação anterior ainda precisa ser adaptada à hierarquia completa.
Validação: test_transversal_sitios_planejamento.R cobre formato legado,
quantidades desiguais, códigos por categoria, coleta, Excel, subamostras, pool,
metodologia e alternância das quatro variantes. Asserções concluídas, com a
falha nativa 3221225477 no encerramento do R já observada no ambiente.
Prévia do módulo com servidor real em 1573 × 825, zoom 75%/100%: quatro
subabas com painéis iguais, sem cortes, erros visíveis ou aviso de limite.
Capturas e medidas: outputs/transversal-sitios-definicoes/.


### Transversal com sítios — duas vistas dinâmicas (25/10/2026)

Desenho, na variante sitios_categorias, reúne Hierarquia das unidades e
Quadro ilustrado, em largura total inclusive nas subabas. As demais variantes
conservam a navegação anterior. O módulo transversal_sitios_desenho.R recebe
a própria tabela_coleta_dados() por transversal_sitios_prancheta(), mantendo
seus códigos de UA e o vínculo categoria × sítio. Ambas as vistas SVG são
atualizadas por nomes, quantidades, distribuição de UAs, subamostras e pool.
A hierarquia dispõe até três sítios lado a lado dentro de cada categoria.
O quadro desenha células e agrupamentos por categoria e sítio; não cria DT,
edição paralela nem resultados fictícios. Até três variáveis de resposta
recebem campos vazios separados; demais colunas continuam na coleta.
Planos extensos mostram até 12 símbolos de UA por sítio, com indicação da
síntese e totais reais. Nenhum sítio é inventado quando a identificação está
pendente. A composição interna é distinguida das UAs e da replicação espacial.
O conteúdo segue pela página com proporções preservadas, sem corte ou rolagem
interna. Exportadores e tabelas de coleta não foram substituídos.
Verificação: test_transversal_sitios_desenho.R, incluindo três categorias,
quantidades desiguais, códigos locais repetidos, reatividade, subamostras,
pool, plano extenso, pendências e unicidade de IDs. Asserções concluídas;
persiste falha nativa 3221225477 do R no encerramento. Prévia do módulo real
com 3 categorias × 3 sítios × 3 UAs em 1573 × 825 e zoom 75%/100%: SVGs
inteiros, largura total, sem sobreposição de textos, cortes ou aviso de limite.
Capturas e medidas: outputs/transversal-sitios-desenho/.


Compactação de Desenho com sítios (25/10/2026): a linha-base do Quadro
ilustrado passa de 66 para 26,4 unidades SVG (redução de 60%). Símbolos,
campos vazios e textos ficam alinhados na mesma linha. Na Hierarquia, a
linha-base dos sítios passa de 198 para 79,2 unidades SVG; cabeçalho do sítio
incorpora a contagem e até seis UAs são alinhadas por fileira. Rótulos extensos
e fileiras adicionais recebem a altura necessária sem recorte. Dados,
contagens e controles não foram alterados. Asserções do teste de desenho
concluíram; a falha nativa do R no encerramento persiste. Conferência em
75%/100% sem sobreposição: outputs/transversal-sitios-desenho-compacto/.


### Transversal com sítios — hierarquia esquemática (26/10/2026)

A vista Hierarquia das unidades de sitios_categorias aproxima-se do esquema
genérico de Tipo: categorias em faixas, até três sítios lado a lado e três UAs
por fileira dentro de cada sítio. Círculos maiores trazem o código da UA;
ramificações ligam cada UA às próprias subamostras pontilhadas ou aos itens
cheios de pool físico. Composições desiguais são lidas por UA. Até cinco
componentes são ilustrados, com total e indicação de síntese; o limite de
12 UAs por sítio e os totais completos são preservados. Medição direta não
ganha subamostras. Quadro ilustrado, coleta e exportadores conservam suas
rotas. O teste test_transversal_sitios_desenho.R concluiu as asserções de
reatividade, pertencimento, contenção dos círculos e modos de composição;
persiste a falha nativa 3221225477 no encerramento do R. Módulo real conferido
no Chrome em 75%/100%, com 3 categorias, 9 sítios, 27 UAs e 54 subamostras:
sem sobreposição de textos, transbordamento horizontal ou erros Shiny nas
duas vistas. Capturas: outputs/transversal-sitios-hierarquia-refinada/.


### Transversal com sítios — campos explícitos (26/10/2026)

Definições → Grupos e Quantidades apresenta número de sítios por categoria e
total calculado de UAs. O seletor de categoria permite editar os códigos dos
sítios e as UAs de cada sítio, sem a notação S1:3 no preenchimento novo.
Novos planos começam com três sítios e três UAs por sítio. Zero sítios indica
identificação pendente. config_sitios_categoria() e sitios_config_transversal()
alimentam uas_por_grupo() e sitios_transversal(); desenho, quadro, coleta,
ficha, metodologia e saídas conservam a mesma cadeia de dados. Quantidades
desiguais são permitidas; códigos repetidos na mesma categoria e contagens
inválidas são rejeitados. Reduzir sítios arquiva as linhas para restauração.
Campos legados sitios_categoria_i continuam aceitos no servidor e são migrados
quando os novos controles são vinculados; totais antigos deixam de comandar o
plano após essa migração.

Na variante com sítios, os próprios controles de composição e protocolos são
posicionados junto da UA, na esquerda; as outras variantes conservam os
locais originais. Não há clones de inputs. A direita reúne sítios, totais e
distribuição. IDs e preenchimentos são preservados ao alternar variantes.
test_transversal_sitios_campos.R cobre campos, totais, quantidades desiguais,
subamostras, migração, restauração, validação e unicidade de IDs. Asserções
concluídas, assim como os testes existentes de planejamento e desenho.
O R mantém a falha nativa já registrada no encerramento.
Conferência no módulo real em 75%/100%: painéis iguais, campos íntegros,
sem transbordamento horizontal ou erros Shiny. Edição de dois sítios com
2 e 4 UAs produziu 6 UAs na categoria, 24 UAs e 8 sítios no estudo; com
subamostras habilitadas, o desenho conservou as 30 medidas internas previstas.
Capturas e medidas: outputs/transversal-sitios-campos/.


### Transversal com sítios — acabamento da hierarquia (26/10/2026)

Nomes e totais dos sítios ficam centralizados. Uma divisória discreta separa
o cabeçalho das UAs; os códigos têm alinhamento central, peso e algarismos
tabulares, com fonte ajustada ao número de dígitos. Fileiras incompletas
ficam centralizadas. Categorias separam o código G do nome, evitando quebras
artificiais de títulos curtos. Ligações são suaves e subamostras conservam
contorno pontilhado. São ajustes do SVG de hierarquia; plano, quantidades,
quadro ilustrado e exportadores conservam seus contratos.
O teste test_transversal_sitios_desenho.R concluiu as asserções. Prévias
normal, desigual e pool foram renderizadas no Chrome e verificadas: títulos
e números centralizados, círculos contidos e nenhum conflito entre textos
nos sítios, inclusive com nomes longos e fileiras parciais. Materiais:
outputs/transversal-sitios-acabamento/.


Quadro ilustrado do transversal com sítios (26/10/2026): o cabeçalho de
colunas aparece apenas uma vez, acima da primeira categoria. A linha-base
passa de 26,4 para 21,12 unidades SVG (redução de 20%); o intervalo entre
categorias passa de 22 para 10. Textos de composição com várias linhas
são centralizados verticalmente e recebem somente a altura necessária.
Conferência vetorial no Chrome em subamostras, medição direta e pool com
descrição longa: um cabeçalho, 27 linhas preservadas, textos contidos.
Captura e medidas: outputs/transversal-sitios-quadro-compacto/.


### Transversal com sítios — UAs numeradas por categoria (26/10/2026)

A numeração ua reinicia em 1 a cada categoria e continua entre seus sítios.
transversal_sitios_numerar() é compartilhada pela coleta e pela prancheta:
três categorias de nove UAs apresentam 1…9 em cada grupo. A coleta começa
por fator de comparação → sitio → ua → replica; replica conserva a ordem
da UA na categoria. O DT mantém a ordem planejada dos grupos, sem ordenação
inicial automática; a paginação permanece em dez linhas.

ua_id fica na última coluna: G1-UA1, G2-UA1… distinguem as UAs de grupos
diferentes. Subamostras geram subamostra_id a partir de ua_id, conservando
os contextos de grupo, sítio e número local. A ficha usa unidade_coluna =
ua_id e explicita o escopo da numeração em hierarquia$identificacao_ua.
Dicionário e orientações acompanham a ordem da coleta e explicam as chaves.
Respostas não podem sobrescrever ua_id. Demais variantes conservam a
numeração e os contratos anteriores.

Hierarquia e Quadro ilustrado mostram a mesma numeração curta, com
data-ua-id para distinguir os símbolos de grupos diferentes. Excel e Word
recebem a própria coleta, sem renumeração paralela. Asserções de
test_transversal_sitios_numeracao.R, test_transversal_sitios_planejamento.R
e test_transversal_sitios_desenho.R concluídas, incluindo exportações,
ficha, medidas individuais, quantidades desiguais e alternância. Persiste
a falha nativa 3221225477 ao encerrar o R. Interface real conferida:
27 UAs, reinício no Grupo B na décima linha, colunas na ordem prevista,
sem erros Shiny ou transbordamento horizontal. Ordem personalizada
Zeta/Alfa/Beta também conservada. Materiais:
outputs/transversal-sitios-numeracao/.

### Escolha do delineamento (27/10/2026)

A aba inicial conserva o valor interno `conceitos`, com o novo rótulo
Escolha do delineamento. `modules/mod_escolha_delineamento.R` apresenta uma
pergunta por vez, calcula os caminhos possíveis pelo mesmo grafo e mantém o
percurso revisável por sessão. O callback de `app.R` abre o módulo indicado,
sem alterar fichas, variantes ou formulários. As quatro famílias observacionais,
Monitoramento e cinco experimentais são acessíveis por 12 percursos.

Os conceitos anteriores foram preservados em `modules/conceitos_planejamento.R`
e estão na aba Conceitos de apoio dos módulos observacionais e experimentais.
O visual e o ajuste de altura ficam em `www/escolha-delineamento.css` e `.js`.
Conferência e limites do ambiente: `docs/REVISAO_ESCOLHA_DELINEAMENTO.md`.

O painel de caminhos possíveis usa uma árvore HTML/CSS: raiz Delineamentos,
dois ramos de cores distintas e cinco grupos por ramo na abertura. As contagens
de subdelineamentos consultam os catálogos variantes_* usados pelos módulos.
O traço nos experimentais indica ausência de subdivisão. A árvore se afunila
com os mesmos candidatos do grafo, sem introduzir navegação ou campos novos.

Refinamento conceitual de 27/10/2026: o guia explica tratamento antes das
respostas e usa mesas de ostras em estuários para distinguir condições
ambientais preexistentes de condições atribuídas pelo pesquisador. Os grupos
do mapa passam a ser botões que abrem seus módulos pelo mesmo callback
`on_abrir`, sem responder ao guia ou preencher o planejamento. O servidor
valida o ID e sua presença entre os candidatos atuais. Linhas e contornos
mais fortes acompanham o refinamento de perguntas e espaçamentos. Validação
e limites: `docs/REVISAO_ESCOLHA_DELINEAMENTO.md`.

Pergunta 1 ilustrada (28/10/2026): pela orientação mais recente do autor,
as três subabas explicativas ficam na coluna esquerda e o mapa na direita,
sem painel abaixo deles no notebook. Os dois conceitos são empilhados e os
próprios botões de escolha ficam junto das explicações correspondentes,
somente na primeira subaba. Os 16 exemplos não repetem esses controles e mostram
texto e itens explicativos antes da figura. Textos e SVGs estão em
`www/escolha-pergunta1/`. A navegação local não responde ao guia nem altera
o planejamento; os dois controles únicos preservam seus destinos. As figuras
se ajustam proporcionalmente à altura restante do exemplo, sem recorte.
Conferência: `docs/REVISAO_PERGUNTA1_EXEMPLOS.md`.

Abertura sem rolagem (29/10/2026): a bifurcação e Fator, nível e tratamento
ficam à esquerda. `pergunta1_unidades_ui()` apresenta as unidades experimental
e amostral no quadro verde-claro com contorno azul da coluna direita, com o título Uma pergunta para
distinguir e a pergunta em negrito como primeiro tópico da lista.
Pela orientação mais recente, esse quadro precede o mapa. A frase genérica
sobre a indicação foi retirada da abertura. O mapa não repete o cabeçalho Seu
caminho nem a faixa de contagem; as etapas seguintes conservam esses elementos.
O ajuste de altura reserva o preenchimento inferior das abas e é repetido
após carregar as fontes. Referência informada pelo autor: 1920 × 1088, zoom
de 80%. Estados, botões, exemplos e destinos continuam os mesmos.

Caminho da Pesquisa (30/10/2026): `etapas_caminho_pesquisa()` mantém oito
etapas, com resumo em negrito e explicação complementar. A coleta continua
separada, fora da aplicação. O fluxo conserva o ciclo de retorno e o fio da
ficha e do Projeto R. Há seis atalhos: escolha do delineamento no próprio
módulo e cinco destinos de `destinos_caminho_pesquisa()`, abertos pelo mesmo
callback `on_abrir` de `app.R`. Os links não executam análises nem alteram
dados ou respostas do guia. Estilos são restritos à raiz do módulo; a tela
estreita empilha cada etapa e sua explicação. Conferência e limites da prévia:
`docs/REVISAO_CAMINHO_PESQUISA.md`.

Apresentação (30/10/2026): `mod_conceitos_coleta_ui()` combina a ilustração
vetorial das oito etapas com três tópicos de boas-vindas. Os acessos
`iniciar_planejamento` e `conhecer_caminho` selecionam, respectivamente,
`conceitos` e `caminho_pesquisa` no navset interno. Os IDs são exclusivos,
sem duplicar o acesso do fluxograma; não reiniciam o guia nem acionam motores.
O layout usa duas colunas iguais no desktop e apresenta a mensagem antes da
figura em telas estreitas. Estilos limitados à raiz do módulo. Conferência:
`docs/REVISAO_PAGINA_INICIAL.md` e `tests/test_inicio_refinado.cjs`.

## Projeto R com várias análises (sessão 21, versão 0.3.51)

A seleção de várias análises entrega um `R/analise.R` e um `relatorio.qmd`, os dois em ClaRa. `exportacao_varias.R` monta os dois arquivos com as peças que a rota de cada análise já escreve; `exportacao_r_comum.R` cuida do gráfico de linhas e dos retratos da exploração. O exportador antigo e os moldes dele saíram. `trilha_executar()` e o motor antigo saíram do pacote na 0.3.58 e só servem aos testes. Decisões em `docs/PROJETO_VARIAS_ANALISES.md`.

## Importação e troca de conjunto (sessão 22, versão 0.3.52)

`importacao_conferencia.R` lê o arquivo (`importacao_ler()`), sugere a linha do cabeçalho e os separadores, lista o que conferir (`importacao_conferir()`) e monta o aviso da troca. Em `app.R`, `fonte_desejada()` junta o que a tela pede e `trocar_conjunto()` é o único lugar que muda o conjunto: planilha, trilha, bases e execuções mudam juntas. A conferência só avisa; não muda valores. Decisões em `docs/IMPORTAR_E_PREPARAR.md`.
