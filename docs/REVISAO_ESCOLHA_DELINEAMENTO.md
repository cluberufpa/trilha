# Escolha do delineamento

A antiga aba Conceitos Básicos de Planejamento passa a apresentar perguntas sucessivas. O valor interno `conceitos` e as abas Apresentação e Caminho da Pesquisa são preservados.

- `modules/mod_escolha_delineamento.R`: grafo explícito, candidatos derivados do mesmo grafo, resultados e estado por sessão.
- `www/escolha-delineamento.css` e `.js`: cartões, caminho revisável, ajuste de altura e teclado.
- `modules/conceitos_planejamento.R`: nove conceitos originais preservados; acesso em Conceitos de apoio nos módulos observacionais e experimentais.
- `app.R`: callback abre o menu correspondente; não preenche nem substitui a ficha ou os formulários.

São 12 percursos para dez destinos: as quatro famílias observacionais, Monitoramento e cinco experimentais. Impacto e gradiente podem incluir tempo; revisitar um local não determina sozinho o longitudinal. Fatorial em DIC, blocos e parcelas subdivididas têm ressalvas próprias. Os subtipos continuam no módulo de destino.

Revisar uma resposta descarta apenas as decisões posteriores do guia. Alternar as abas preserva o percurso. Os eventos de perguntas antigas são ignorados.

Validação: `inst/app/tests/test_escolha_delineamento.R` percorre o grafo, confere candidatos e exercita revisão, reinício, eventos obsoletos e navegação em testServer. Todas as asserções completaram. Nesta instalação, o R 4.6.1 termina com 3221225477 após carregar shiny, inclusive com apenas `library(shiny)`, sem executar o novo módulo; a saída funcional deve ser distinguida dessa falha de encerramento do ambiente.

A conferência de navegador está em `inst/app/tests/test_escolha_delineamento.cjs`; imagens e medidas em `outputs/escolha-delineamento/`. Em telas estreitas, os painéis se empilham para preservar a leitura; a conferência sem rolagem se destina às janelas de computador.

Conferência visual concluída com código 0: 152 verificações de geometria, 12 percursos em cada configuração, revisão, preservação entre abas, sidebar recolhida, abertura do gradiente e leitura dos conceitos. Janelas Chrome de 1606 × 900, 1366 × 768 e 1280 × 720 em 100%, mais 1366 × 768 em 75%. Todos os controles e textos ficaram visíveis, sem rolagem da página ou dos painéis do guia.

## Árvore visual dos grupos

A lista de caminhos possíveis foi substituída por um mapa com raiz Delineamentos e dois ramos: cinco observacionais em verde-petróleo e cinco experimentais em âmbar. Cada grupo aparece em um balão conectado; o número vem do catálogo canônico de variantes. Transversal: 4; Longitudinal: 3; Gradiente: 4; Impacto: 4; Monitoramento: 3. Nos experimentais, o traço informa ausência de seletor de subdelineamentos, sem contar o próprio grupo como subtipo. Conforme as respostas, o mapa conserva somente os candidatos do grafo.

## Clareza conceitual e acesso pelo mapa — 27/10/2026

A primeira pergunta passa a ser “Quem define as condições comparadas?”. Tratamento é explicado antes das respostas. O exemplo de mesas com ostras de tamanho inicial semelhante em diferentes estuários distingue a instalação das unidades da manipulação das condições comparadas: quando o pesquisador observa condições ambientais preexistentes, sem modificá-las, as ostras funcionam como indicadoras do ambiente. Atribuir rações ou densidades para testar seus efeitos exemplifica o caminho experimental.

As demais perguntas explicam unidade acompanhada, gradiente, trajetória, série temporal, fator, nível, bloco e duas escalas de aplicação em linguagem de planejamento. IDs, grafo de decisão e os 12 percursos são preservados. O cartão do exemplo, os botões e as notas têm hierarquia visual própria; janelas baixas usam espaçamentos menores, preservando o conteúdo.

O mapa usa conexões de 2,5 px e contornos de 2 px nos grupos. Cada grupo é um botão nativo, acessível por teclado, que abre o mesmo destino do resultado orientado. O servidor aceita apenas IDs conhecidos entre os candidatos atuais. Esse acesso não acrescenta respostas ao guia nem preenche o planejamento; voltar à aba conserva o percurso.

O teste R foi ampliado para os dez atalhos, preservação do percurso e rejeição de destinos inválidos ou fora do ramo atual. As asserções foram concluídas; nesta execução o processo R terminou com código 1, sem mensagem adicional após o resultado, mantendo a limitação de encerramento já registrada nesta instalação.

Prévia do módulo real com o mesmo tema e servidor: quatro configurações Chrome (1606 × 900, 1366 × 768 e 1280 × 720 em 100%; 1366 × 768 em 75%), 12 percursos e dez atalhos em cada uma, revisão e preservação entre abas. Concluiu com código 0, sem erros JavaScript/Shiny, cortes ou rolagem da página. Capturas e medidas em `outputs/escolha-delineamento-conceitual/`. A moldura da prévia contém destinos de navegação sem os motores de análise; a abertura do transversal por teclado e o retorno ao guia também foram verificados na aplicação completa.

Na aplicação completa, a configuração de 1280 × 720 em 100% também completou os 12 percursos, revisão, estado entre abas, sidebar recolhida, abertura direta do transversal por teclado e abertura do gradiente com leitura dos conceitos de apoio, sem cortes, rolagem dos painéis ou erros visíveis. O espaçamento de janelas baixas foi ajustado após essa conferência detectar pequenos excessos de altura. As fontes e os textos essenciais foram preservados. Capturas em `outputs/escolha-delineamento/`.

A mesma conferência completa também passou em 1366 × 768 com zoom de 75%. A execução final das duas configurações terminou com código 0; medidas em `outputs/escolha-delineamento/medidas.json`.

### Acabamento da leitura

O exemplo das ostras usa dois parágrafos e destaques pontuais para tamanho inicial, condições ambientais preexistentes e classificação observacional. As definições e os nomes das duas formas de investigar recebem negrito discreto; notas e cartões de resultado distinguem título e explicação. A marcação preserva o texto e a pontuação, sem inserir HTML nas perguntas. Em janelas baixas, os parágrafos do exemplo mantêm leitura contínua e os títulos das notas permanecem na mesma linha para conservar o encaixe.

Conferência da prévia real concluída com código 0 nas quatro configurações de janela e zoom, incluindo os 12 percursos, dez atalhos, revisão e preservação do caminho. Não foram observados cortes ou rolagem da página. Os testes R também completaram as asserções, com a mesma limitação de encerramento registrada acima.

O acabamento se estende aos dez resultados: motivos, exemplos e cuidados destacam os trechos que caracterizam cada delineamento, com a mesma hierarquia de leitura das perguntas. Notas posteriores realçam identidade da unidade, objetivo da pesquisa, atribuição dos tratamentos e sorteio interno. O texto, o grafo e os destinos são preservados; a marcação usa controle de espaços para manter a pontuação junto das palavras.

## Mapa com leitura ampliada — 29/10/2026

Os nomes dos grupos, números, raiz e categorias aumentam 20%: de 12 para 14,4 px no modo normal e de 11 para 13,2 px nos elementos antes compactados. Os cartões usuais passam de 39 para 46,8 px de altura; no modo baixo, de 35 para pelo menos 42 px, conservando a altura necessária a títulos com duas linhas. A raiz fica 30 px acima dos ramos, ou 24 px no modo baixo, com ligações contínuas. Os textos de introdução, legenda e orientação também ficam maiores e mais contrastados. Os fundos usam degradês discretos, conservando a distinção das duas famílias.

Pela orientação posterior do autor, as cores do mapa foram invertidas para coincidir com a bifurcação da coluna esquerda: observacionais em âmbar e experimentais em verde-petróleo. Os tokens compartilhados garantem a mesma cor nos cartões, botões e categorias. A revisão dos conceitos está em `REVISAO_PERGUNTA1_EXEMPLOS.md`.

Em 30/10/2026, o quadro de apoio da abertura recebeu fundo branco, contorno
azul intenso (`#164f76`) de 1,5 px e sombra discreta. A divisória interna
acompanha a família azul. O ajuste se limita ao quadro inicial; textos,
destaque das repetições, tamanhos e mapa são preservados. Conferência visual
em 1920 × 1088 com zoom nativo de 80%: sem transbordamento horizontal nem
rolagem interna do quadro. Captura em `outputs/escolha-quadro-azul/`.

Na revisão seguinte do autor, o fundo passou ao mesmo verde-claro dos
experimentais (`--escolha-exp-fundo`, `#e8f3f5`) e o contorno azul foi
engrossado de 1,5 para 2,5 px, mantendo a diferença perceptível também em
zoom de 80%. O aviso de repetições conserva o fundo branco.

Foram conferidos os 12 percursos e dez atalhos em janelas de 1606 × 900 e 1366 × 768 a 100%, e em 1366 × 768 a 75%. O teste da Pergunta 1 e a conferência adicional das cores passaram em notebook e celular. Na janela Chrome externa de 1280 × 720 (altura útil de 624 px), o mapa ampliado continua verticalmente e não conserva a antiga condição de ausência de rolagem; na área útil de 1280 × 720, os controles e a orientação final foram acessíveis na conferência. Capturas em `outputs/escolha-mapa-refinado/` e `outputs/escolha-decisao-conceitos/`.
