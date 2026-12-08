# Transversal comparativo — layout e exemplos editáveis

Data: 15/10/2026. Estado: piloto implementado no checkout local da TRILHA. A decisão de começar pelo Transversal foi confirmada pelo autor nesta conversa.

## O percurso

A aba Tipo oferece dois caminhos: montar o próprio estudo ou escolher um exemplo da estrutura selecionada. A lista mostra uma prévia; somente **Usar este exemplo** preenche os campos. Depois do carregamento, pergunta, nomes, respostas, unidades, quantidades e protocolo continuam livres para edição. Uma substituição de plano já preenchido pede confirmação, com opção de manter o plano atual.

A aplicação do exemplo ocorre uma vez e espera os controles dinâmicos responderem. Depois disso, o exemplo deixa de alimentar o formulário. Navegar pelas abas ou selecionar outra prévia não reaplica os valores.

## Layout

- Mantidas as cinco abas e seus valores internos: Tipo, Definições, Desenho, Tabelas de coleta e Resumo.
- Pergunta ocupa o topo; fatores, UA e respostas ficam em três colunas quando há largura útil suficiente. Na largura menor, voltam a duas colunas e depois a uma.
- Protocolo reúne local/seleção, coleta/localização e quantidade/composição em três colunas nas larguras amplas.
- Títulos discretos, espaços regulares, botões sem gradientes, orientações complementares recolhidas e estado editável visível.
- Metodologia em blocos de leitura, mantendo a sequência do texto copiado. Desenho com altura ajustada à quantidade de grupos. Excel e Word preservam os geradores existentes.
- O estilo novo está limitado ao Transversal. Os outros delineamentos conservam seus percursos e componentes.

## Exemplos disponíveis

| Estrutura | Exemplo ilustrativo | Contagem inicial |
|---|---|---|
| Um fator | Biometria entre três espécies de peixes | 15 UAs, duas respostas |
| Um fator | Água entre dois habitats, com pool físico | 10 UAs, três itens por UA, duas respostas |
| Dois fatores | Ostras por banco de origem e classe de tamanho | 20 UAs em quatro combinações |
| Sítios dentro de categorias | Água em manguezal conservado e degradado | 8 sítios/UA, com identificadores editáveis |
| Tempo como fator | Espécies na seca e na chuva, com novos peixes | 16 UAs em quatro combinações |

As quantidades são sugestões de preenchimento do exemplo, sem dimensionamento por poder. Não há respostas simuladas nem seleção automática de análise. Os exemplos não limitam os temas aceitos: foi conferida a adaptação para lagoas e temperatura.

## Conferência

O roteiro `test_transversal_exemplos_layout.cjs` cobre Chrome com zoom nativo de 75% e 100%, além de janela de 1000 px em 75%. Confere os cinco exemplos, prévia sem substituição, edição posterior, cancelamento e confirmação de troca, quatro variantes, tabelas e contagens, ausência de campos fora da largura e downloads. Na janela principal em 75%, também exige que cada cenário capturado caiba na altura disponível.

Os arquivos baixados após adaptar um exemplo foram inspecionados: Excel com sete registros e resposta temperatura vazia; Word com Lagoa Azul, Lagoa Verde, metodologia e desenho. Os registros e capturas ficam em [evidências do piloto](../outputs/transversal-moderno/index.html).

Os testes R existentes `test_transversal_saidas.R`, `test_observacional_longitudinal.R` e `test_observacional_gradiente.R` chegaram às mensagens finais de sucesso. Os processos encerraram com `0xC0000005`, como já observado na revisão documental anterior; não se declara suíte R com encerramento limpo. Logs e códigos estão em `outputs/transversal-moderno/testes-r.json`.

O layout acomoda os cenários usuais conferidos. Planos com muitas categorias, tabelas extensas ou orientações abertas podem exigir rolagem vertical; a página não reduz a fonte para ocultar conteúdo.

## Arquivos

- `inst/app/modules/registro_variantes.R`: catálogo dos exemplos ilustrativos.
- `inst/app/modules/mod_planejamento_observacional.R`: percurso, preenchimento único e campos editáveis; IDs e contratos preservados.
- `inst/app/www/planejamento-transversal.css`: apresentação responsiva restrita ao piloto.
- `inst/app/tests/test_transversal_exemplos_layout.cjs`: verificação do comportamento novo e dos cenários de tela.

O plano completo de expansão continua em [Delineamentos observacionais v2](PLANO_DELINEAMENTOS_OBSERVACIONAIS_V2.md). Este piloto não implementa as expansões científicas dos demais módulos.

## Revisão da aba Tipo — 16/10/2026

Revisão restrita à escolha da estrutura, explicação e catálogo de exemplos. A interface de Definições, os cálculos, os geradores de saída e o carregamento editável dos exemplos foram preservados.

As opções passam a se chamar **Um fator · comparação entre grupos** e **Um fator · categorias com sítios identificados**. Ambas têm um fator. A segunda explicita o cadastro de sítios e seu vínculo com categorias; não acrescenta outro fator nem, por si só, outro desenho estatístico. A explicação permanece visível nas duas opções, com exemplos de espécies/peixes e habitats/trechos de canal.

Foram mantidos os cinco exemplos do piloto e acrescentados os seis estudos do compêndio, identificados como E1–E6 e separados dos demais no seletor. A lista é filtrada pela estrutura escolhida; uma ajuda recolhida mostra onde encontrar cada estudo.

| Estrutura | Estudos do compêndio adaptados | UAs iniciais |
|---|---|---|
| Um fator | E1 · Tambaqui de três origens | 75 |
| Um fator | E2 · Caranguejo-uçá em três áreas de manejo | 120 |
| Um fator | E3 · Pescada-amarela nos quatro elos da cadeia fria | 80 |
| Dois fatores | E4 · Ostras: salinidade × origem do banco, 3 × 2 | 120 |
| Um fator com cadastro de sítios | E5 · Trechos de igarapé em quatro habitats | 24 |
| Um fator com cadastro de sítios | E6 · Poças em três zonas de maré | 30 |

Fonte local: `aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamentos_Transversais_Pesca_Aquicultura.pdf`, na pasta-mãe. O PDF tem conteúdo cortado no rodapé das páginas de descrição: o E4 mantém resposta fisiológica e unidade a definir; o E6 informa 30 poças, mas a divisão de dez por zona é uma adaptação explicitamente sinalizada. Não se inventou o trecho ausente do protocolo. As quantidades são pontos de partida editáveis, não cálculos de tamanho amostral.

As ressalvas diferenciam indivíduos, lotes, áreas e sítios. No E2, os caranguejos permitem comparar as três áreas escolhidas; muitos indivíduos de uma área não replicam regimes de manejo. No E5, os trechos são as UAs, e as passagens de pesca são esforço interno. No E6, a demarcação identifica poças naturais, sem atribuição de tratamento.

Validação: `test_transversal_catalogo_pdf.R` encerrou com código zero, conferindo os 11 exemplos, os seis códigos, as estruturas, contagens, respostas e identificadores. Os seis novos exemplos também foram carregados na interface, com confirmação de substituição e conferência dos campos preenchidos; a pergunta do E1 foi editada livremente. Evidências em `outputs/transversal-tipo-revisao/`. A prévia desta revisão usa a porta 4694, preservando a sessão anterior na porta 4693.

## Revisão de Definições — 16/10/2026

A pedido do autor, a primeira subaba foi renomeada para **Grupos e Quantidades**. Ela reúne pergunta, fatores e grupos, unidade amostral, quantidades, composição dos pools e códigos de sítios. **Protocolo e amostragem** reúne local/período, seleção, coleta/medição, localização espacial quando pertinente e variáveis de resposta. Os componentes foram movidos com os mesmos IDs; o carregamento dos exemplos abre `grupos_quantidades`.

A lista opcional de tipos de UA passou a ter 14 opções, incluindo não informado e outro tipo descrito no campo livre: indivíduo, porção de tecido/produto, água, sedimento/solo, lote, lance/operação de pesca, embarcação/unidade produtiva, estação, trecho/transecto, parcela/quadrante e as duas categorias gerais anteriores. O campo descreve a UA; a composição continua na configuração própria de pool. Transecto e parcela habilitam localização e espaçamento, preservando o gerador de coordenadas e a orientação exportada. Os demais delineamentos conservam suas opções anteriores.

As duas subabas usam três colunas na largura útil ampla, duas na intermediária e uma na estreita. Os textos aproveitam a linha disponível, sem impor largura mínima nem impedir a quebra necessária. Seletores receberam contorno mais forte; caixas de marcação têm 18 px, foco visível e realce do estado marcado. Seus contêineres ocupam a largura disponível para evitar a quebra causada pelo limite padrão de 300 px.

`test_transversal_definicoes_ui.R` confirmou a posição dos blocos, a ausência de IDs duplicados, a navegação e as opções. O processo emitiu a mensagem de sucesso e terminou com o mesmo erro de encerramento do R no Windows (`0xC0000005`) já registrado no piloto; não se declara encerramento limpo. O roteiro existente de navegador foi atualizado para a nova localização dos campos. As evidências desta revisão ficam em `outputs/transversal-definicoes-revisao/`, com prévia na porta 4695.

Conferência na interface da revisão: exemplo de água com pool carregado diretamente em Grupos e Quantidades; tipo alterado para transecto, ativando os campos espaciais. Editadas as UAs para 3 + 5, mantendo 3 itens por UA; ocultar/reabrir pool preservou os valores. A resposta foi editada para temperatura (°C), preservada ao adicionar/remover outra variável e ao alternar subabas. A coleta apresentou 8 linhas, e o resumo, 8 UAs/24 itens físicos. Nas larguras de 1920 e 1000 px, as grades ficaram com três e uma colunas, sem campos fora da largura. Não se repetiu nesta rodada a aferição de zoom nativo do piloto. Capturas e `verificacao-interface.json` registram a conferência, com zero erros reativos visíveis.

### Comparação ambiental personalizada — 16/10/2026

O seletor de comparação ambiental do transversal inclui **Outro**, que abre o campo “Descreva a comparação ambiental”. O campo conserva seu conteúdo ao ocultar/reabrir a opção. A descrição ativa acompanha o alcance na metodologia e nas orientações, e é registrada em `hierarquia$comparacao_ambiental` na ficha. Trocar de opção, desmarcar o contexto ambiental ou passar à variante de sítios impede que a descrição inativa apareça nas saídas. Carregar outro exemplo limpa a descrição anterior junto dos demais campos substituídos.

`test_transversal_ambiente_outro.R` confirmou a propagação, a exclusão do texto inativo e o preenchimento vazio como “A definir”. Emitiu sucesso e repetiu a falha de encerramento do R no Windows (`0xC0000005`); log em `outputs/transversal-ambiente-outro/teste-r.log`. A interface foi conferida na prévia da porta 4696.

Limpeza da aba Tipo (16/10/2026): removidos, a pedido do autor, os dois blocos recolhíveis “Onde estão os seis exemplos do compêndio?” e “Unidade amostral, pool e medidas internas”, incluindo seus textos e a tabela de correspondência. O catálogo e o seletor dos 11 exemplos permanecem disponíveis. Validação de sintaxe R e conferência do diff, sem novo teste funcional por se tratar somente da remoção de conteúdo estático.

### Grupos e Quantidades em duas colunas — 16/10/2026

Conforme as marcações do autor, a pergunta fica no topo da coluna esquerda, com fatores/grupos e UA abaixo. Quantidade/composição e códigos dos sítios ficam na coluna direita, alinhados ao topo da pergunta. As duas colunas têm larguras próximas; fatores e UA dividem a coluna esquerda quando há largura suficiente. Na janela estreita, os blocos se empilham. Corrigidas as orientações antigas que ainda mandavam editar quantidades e sítios em Protocolo e amostragem. IDs, campos e cálculos preservados. Prévia na porta 4697; capturas em `outputs/transversal-duas-colunas/`.

### Etapas explícitas nas duas colunas — 16/10/2026

Refinamento solicitado pelo autor: colunas com títulos “Defina o estudo” e “Monte a amostra”, numeração em destaque e cartões alinhados. À esquerda, a sequência vertical é 1 Pergunta, 2 Fatores e grupos e 3 Unidade amostral. À direita, 4 Quantidade e composição e, somente quando pertinente, 5 Identificação dos sítios. Eliminada a divisão dos cartões da coluna esquerda em duas colunas menores. Campos curtos relacionados dividem a linha quando houver espaço, e a pergunta conserva um rótulo acessível sem repetição visual. Não se limita a altura nem se oculta o conteúdo de planos extensos para forçar uma captura. Os controles e cálculos permanecem os mesmos. Prévia na porta 4698, com evidências em `outputs/transversal-passos-claros/`.

Conferência visual: E5 preenchido, com quatro habitats, 24 UAs e seus códigos. Em 1920 × 1080 px, as duas colunas começaram na mesma altura e terminaram antes do limite inferior da janela (etapas 1–3: y=765; etapas 4–5: y=1049). Numeração 1–5 visível, sem campos fora da largura. Em 1000 px, a grade se empilhou sem ultrapassar a largura. Captura final: `outputs/transversal-passos-claros/etapas-duas-colunas.png`; medidas em `verificacao.json`. Conferência de sintaxe R e diff, sem nova suíte funcional para esta alteração de apresentação. Esta rodada não aferiu zoom nativo.

### Resumo em duas colunas — 16/10/2026

Conforme a marcação do autor, o Resumo passa a ter duas colunas alinhadas pelo topo. “Revise o planejamento” reúne os cartões 1 Resumo do planejamento e 2 Pendências para revisão. “Confira e salve” reúne 3 Distribuição da amostra e 4 Baixar arquivos. A tabela ocupa a largura da coluna; os downloads ficam lado a lado nas larguras maiores, com uma explicação curta junto deles. O rodapé distante e o limite antigo de 410 px dos downloads deixam de afetar este Resumo. Em janelas estreitas, os blocos e depois os botões se empilham. Campos, cálculos, lista de pendências, tabela, IDs e exportadores permanecem os mesmos. Prévia na porta 4699; capturas em `outputs/transversal-resumo-duas-colunas/`.

A tabela de `renderTable()` recebe `width:auto` no próprio elemento. O estilo restrito a este Resumo substitui essa largura por 100%, para aproveitar a coluna sem alterar a tabela dos demais módulos. A revisão muda somente a montagem da interface e seu CSS; os servidores de contagem, pendências e downloads não foram alterados.

Conferência do Resumo: cenário com 3 grupos, 15 UAs e 11 pendências. Em 1920 × 1080 px, os dois painéis começaram na mesma altura (y=153), a tabela ocupou os 701 px disponíveis, e os links dos dois downloads estavam ativos. Em 1000 px, a grade se empilhou sem tabela ou botões fora da largura. Captura `resumo-organizado.png` e medidas em `verificacao.json`. Sintaxe R e diff conferidos; nenhuma alteração nos geradores dos arquivos ou nova suíte funcional nesta revisão de apresentação.

### Protocolo no mesmo padrão do Resumo — 16/10/2026

“Protocolo e amostragem” usa duas colunas, no padrão visual aprovado para o Resumo. À esquerda, “Planeje a coleta” reúne Onde e quando, Seleção das unidades e o cartão espacial, quando pertinente. À direita, “Defina as medições” reúne nomes/unidades das respostas, adição/remoção, procedimentos e repetições de bancada no mesmo cartão. O cartão isolado “Coleta e medição” e a terceira coluna foram retirados; seus campos foram integrados às respostas, para continuarem editáveis e alimentando a metodologia. As classes `obs-duas-colunas` e `obs-painel-coluna` são compartilhadas com o Resumo e oferecem um padrão para novas revisões, sem migrar outros delineamentos nesta rodada. Conferência automática do diff: servidor idêntico ao estado anterior e mesmo inventário de IDs no Protocolo. Sintaxe R válida. Prévia na porta 4700; evidências em `outputs/transversal-protocolo-duas-colunas/`.

Conferência na interface: Protocolo com dois painéis e cinco variáveis, sem o cartão central isolado. O Resumo conservou dois painéis após adotar as classes compartilhadas. A captura `protocolo-organizado.png` foi salva durante a atualização da tela após troca de variante (com a camada de carregamento visível). A checagem adicional de localização e janela menor foi interrompida: a ferramenta de navegador encerrou seu processo e não reiniciou em três tentativas. Não se declara essa checagem concluída. A prévia do Shiny continua disponível na porta 4700, sem erro de aplicação no log. O servidor e o inventário de IDs do Protocolo foram comparados com a cópia anterior e permaneceram idênticos; a sintaxe R e o diff foram conferidos.

### Tipo: exemplos somente orientativos — 16/10/2026

A escolha da estrutura permanece exclusivamente no painel esquerdo. O painel direito passou a apresentar quatro exemplos existentes (peixes, ostras, sítios e ocasiões), um por variante, com comparação, rótulo exato da estrutura, UA e análises condicionais. A lista é estática e sempre completa. Foram retirados seletor, prévia, botão de aplicação, confirmação, estados de exemplo e todos os handlers que substituíam campos. “Montar meu estudo” somente abre Definições → Grupos e Quantidades.

O teste `inst/app/tests/test_transversal_exemplos_layout.cjs` passou no navegador em 100%, 75% e janela de 1000 px. Conferiu lista invariável nas quatro variantes, ausência de controles antigos, primeiro acesso sem exemplo, preservação de todos os inputs (incluindo quantidades, pool, respostas, protocolo e análise), eventos legados inertes e metodologia atualizada pelos dados do aluno. Sem erro de JavaScript, saída reativa ou rolagem horizontal. As duas colunas têm bordas alinhadas nas larguras amplas e se empilham na janela menor. A apresentação final e as capturas estão em `outputs/transversal-tipo-orientativo/index.html`.

A checagem estrutural R confirmou IDs únicos, quatro variantes na lista, ausência de controles de exemplo, navegação e campos preservados. Imprimiu todas as confirmações, mas o processo terminou com código 1 no encerramento, conforme o problema do R no Windows já registrado; não se declara execução R com saída limpa. Os testes no navegador terminaram com código 0.

### Desenho: áreas reservadas e proporção — 16/10/2026

O gerador passou a separar título/subtítulo, linha do tempo, janela de coleta, origem das setas, grupos, UAs, composição, resumo e legenda. “Recorte da coleta” fica em área à esquerda do ponto de origem. O fundo da janela usa a largura medida da frase, em uma linha e abaixo do eixo. Em cada composição, descrição, pontos, seta, símbolo e rótulo da UA ocupam posições distintas. O resumo dimensiona sua altura por duas áreas de texto, com preenchimento e intervalo. A legenda ocupa a largura toda.

As quebras usam a medida da fonte em um dispositivo PDF sem arquivo e sem janela, restaurando o dispositivo anterior ao retornar. A figura mantém a proporção da prancheta; a imagem da tela é gerada com resolução dupla para preservar nitidez em 75% e 100%. Nomes maiores aumentam somente as áreas necessárias. Até seis grupos, cinco UAs por grupo e cinco itens por composição são ilustrados; as contagens informam os excedentes e sempre incluem o plano inteiro. O Word usa o mesmo gráfico, rasterizado nas dimensões naturais e inserido proporcionalmente na página. Não houve alteração dos dados ou das relações do planejamento.

`test_transversal_desenho.R` conferiu seis configurações: individual, nomes longos com pools e quantidades diferentes, sítios com códigos longos, 18 grupos, dois fatores e tempo como fator. Mediu os textos renderizados e verificou áreas, limites, ausência de colisões entre textos e com símbolos, totais e representação resumida. `test_transversal_saidas.R` confirmou coleta, contagens, quatro variantes e exportações reais de Excel e Word. Ambos imprimiram todas as confirmações, mas terminaram com código 1 no encerramento, conforme o problema do R no Windows já registrado; não se declara saída limpa do processo R.

`test_transversal_desenho_zoom.cjs` passou com código 0 em 100% e 75%, nos casos individual, nomes longos com e sem pool e oito grupos. Conferiu proporção da imagem, ausência de corte horizontal, saídas sem erro e preservação dos pools ao ocultar/reabrir. A revisão visual das figuras e da aba confirmou rótulos, fundos, símbolos, resumo e legenda separados. Evidências em `outputs/transversal-desenho-revisao/index.html`.

### Plano de Coletas e Medições — 16/10/2026

A subaba foi renomeada, conservando o valor interno legado para atalhos. A coluna esquerda “Defina as medidas” reúne 1 Variáveis de resposta e 2 Como as medidas serão obtidas; a direita “Planeje a coleta” reúne 3 Onde e quando coletar e 4 Como escolher as unidades. Permanecem a altura compartilhada de 574,5 px, as larguras iguais e os alinhamentos das quatro áreas de Definições/Metodologia. A orientação superior foi atualizada. Unidade de medida é distinguida da UA; a opção de bancada mantém sua explicação próxima. Tipo e quantidades de UAs continuam somente em Grupos e Quantidades.

O campo `local_periodo` mantém integralmente o texto anterior no controle Local previsto. O novo período é um campo livre, inicialmente vazio; não há interpretação ou divisão automática de registros ambíguos. As saídas reúnem os dois textos. Os detalhes de origem/lote só aparecem e alimentam as saídas quando a opção está marcada; ocultar/reabrir conserva a edição. Localização e espaçamento permanecem acessíveis em janela de detalhes para unidades espaciais, com os mesmos IDs e funções. Campos novos de resposta começam vazios; nomes/unidades já editados continuam preservados. A partir de três variáveis, o editor completo fica em diálogo, sem duplicar controles ou ampliar o painel.

`test_transversal_definicoes_ui.R` confirmou IDs únicos, conteúdos nas colunas corretas, ausência de edição duplicada da UA e o novo rótulo. `test_transversal_plano_coletas.R` confirmou texto legado intacto, período, critérios, procedimentos, origem/lotes e bancada ligados à ficha, metodologia e orientações; contagens e desenho preservados; variáveis novas vazias. O processo R imprimiu todas as confirmações e encerrou com código 1, conforme o problema de encerramento já registrado no Windows; não se declara saída limpa do R.

`test_transversal_plano_coletas_zoom.cjs` passou em 100%, 75% e janela de 1000 px. Conferiu dimensões e posições dos oito painéis ao trocar entre as quatro subabas, campos condicionais, editor de três variáveis, remoção/reinclusão com valores preservados, detalhes espaciais, tabelas, metodologia, Resumo e preservação de todos os inputs entre abas. Sem erros de JavaScript ou saídas reativas, cortes, rolagem interna dos painéis ou rolagem horizontal da página. A checagem da janela menor compara os painéis na mesma posição de rolagem. Evidências em `outputs/transversal-plano-coletas/index.html`.
### Esquemas didáticos na aba Tipo — 16/10/2026

As quatro variantes usam SVGs com áreas separadas para ilustração, legenda e apoio. Grupos e fatorial mostram UAs preenchidas; sítios são caixas de UA com possíveis subamostras pontilhadas; ocasiões mantêm o símbolo e a cor com identificadores U1–U9 distintos. O detalhe de subamostras não usa seta de sequência. A única seta temporal fica acima das ocasiões. As contagens são explicitamente ilustrativas e não alteram os campos do plano.

O teste `test_transversal_tipo_esquemas.cjs` passou para as quatro variantes em zoom nativo de 100% e 75% (janela de 1462 px) e em 100% na janela de 850 px. Foram conferidos textos sem sobreposição entre si ou com símbolos, elementos dentro do SVG, tamanho legível das fontes, semântica de UAs/subamostras, exemplos informativos estáveis e preservação da pergunta ao navegar. As quatro figuras medem 510,97 × 246,36 px CSS no perfil 100% e 680 × 327,85 px no perfil 75%; a composição estreita usa a mesma dimensão entre variantes. O rótulo vertical do fatorial ganhou margem própria na composição estreita, e o detalhe temporal contorna os identificadores sem atravessar outra ocasião.

Capturas e resultados: `outputs/transversal-tipo-esquemas/index.html` e `resultado-*.json`.

### Um fator conforme a referência visual — 16/10/2026

O esquema de Um fator passou a reunir cabeçalho petróleo, faixa azul-clara, três grupos com seis UAs ilustrativas cada, quadro explicativo e faixa creme de ampliação. Os grupos usam azul, verde e laranja. Uma curva laranja liga uma UA do Grupo C à sua ampliação, com três subamostras pontilhadas internas. A legenda e a nota de dimensionamento fazem parte do próprio SVG. Todo o esquema fica na coluna esquerda; na janela estreita, o quadro explicativo precede os grupos para preservar a leitura. Essa nova composição tem dimensões próprias, substituindo a uniformidade das figuras da revisão anterior apenas na variante Um fator.

Foram retirados da aba Tipo de todas as variantes transversais a ajuda Outras perguntas que cabem aqui, o botão Montar meu estudo, sua nota de navegação e a barra de etapas. O preenchimento continua acessível pela aba Definições. As outras três ilustrações e os campos do planejamento foram preservados.

Conferência concluída: prévia vetorial nas larguras de 800 e 520 px, seguida do teste na aplicação `test_transversal_tipo_esquemas.cjs`, com as quatro variantes em 100%/75% na janela de 1462 px e em 100% na janela de 850 px. Sem cortes, sobreposição de textos/símbolos, rolagem horizontal da página ou erros Shiny/JavaScript. Verificadas dezoito UAs nos grupos, três subamostras dentro da UA ampliada e preservação da pergunta preenchida ao navegar. Os testes anteriores usam agora a navegação pela aba Definições, sem referência ao botão removido.

Galeria atual: `outputs/transversal-um-fator/index.html`, com a figura e a captura completa de cada escala. Relatórios em `resultado-*.json` no mesmo diretório.

### Tipo: dois painéis fixos e iguais — 16/10/2026

A composição passa a usar duas colunas iguais. A altura compartilhada depende da janela e da posição da grade, com mínimo de acessibilidade, e permanece constante ao alternar variantes. A figura fica centralizada na área acima do quadro “Ambas comparam um fator…”. A área flexível conserva a proporção do SVG, reserva a legenda e mantém o quadro abaixo. O esquema de Um fator tem limite de 520 px de largura. Os textos de orientação usam espaçamentos compactos, sem remover os quatro exemplos ou suas informações. Os bindings HTML têm caixas explícitas, evitando largura nula por `display:contents` combinado ao alinhamento legado.

O teste `test_transversal_tipo_paineis.cjs` passou nas doze combinações de quatro variantes e três janelas (1648 × 840 com sidebar recolhida, 1462 × 840 com sidebar aberta e 1000 × 840 na adaptação responsiva). Verificados largura/altura iguais, bordas constantes por janela, conteúdo inteiro nos painéis e texto abaixo da figura centralizada. Na disposição lado a lado, as bordas inferiores cabem na altura da janela; na janela menor, os painéis empilhados conservam a mesma altura. Sem erros JavaScript ou de saída Shiny.

Evidências atuais: `outputs/transversal-tipo-paineis/tipo-1648.png`, `tipo-1462.png`, `tipo-1000.png` e `medidas.json`.

### Quantidades sempre no painel direito — 16/10/2026

A tabela de Grupos e Quantidades permanece na coluna Monte a amostra para qualquer número de grupos ou combinações. O cartão é mantido no painel pelo atributo `data-obs-fixo`; somente a região da tabela tem rolagem, com cabeçalho aderente e foco por teclado. Saíram a abertura do editor de quantidades para mais de três grupos e o auxílio Entenda a composição. Os campos, a formação do pool e o resumo de quantidades foram mantidos.

O teste `test_transversal_tabela_coluna.cjs` passou com três e doze grupos, pool habilitado/desabilitado, edição da última linha, troca pelas quatro variantes, recuperação dos valores editados e janela menor. Os painéis conservaram a altura de 574,5 px, e a tabela permaneceu fora de diálogos e de campos complementares. Evidências em `outputs/transversal-tabela-coluna/`, incluindo `doze-grupos-rolagem.png` e `medidas.json`.

