# Página inicial — 17/10/2026

Apresentação abre por padrão, com ilustração vetorial à esquerda (55%) e boas-vindas à direita (45%). Em janelas menores, a composição se empilha e admite consulta vertical.

`inst/app/www/trilha-boas-vindas.svg` contém as sete etapas em sentido horário, ícones vetoriais, curva tracejada e setas. A marca central reutiliza os caminhos, o hexágono e o percurso do arquivo oficial `docs/identidade_visual/Trilha/trilha_hex_claro.svg`, conservando suas proporções e retirando somente o slogan para evitar repetição. Não há imagem raster embutida.

O bloco “O caminho da pesquisa” foi transferido integralmente para Conceitos, acima do conteúdo didático anterior. As funções `etapas_caminho_pesquisa()` e `fluxograma_caminho_pesquisa()`, incluindo cores, setas, textos e estilos, permanecem intactas. IDs, seletor de temas e servidor também são preservados.

O texto de origem se apoia no README e nas orientações do ecossistema EAPA da pasta-mãe: ensino de estatística aplicada à pesca e à aquicultura e integração de ferramentas, dados e prática de pesquisa. Não foram acrescentadas datas de criação, autoria ou vínculos institucionais.

Conferência: `inst/app/tests/test_inicio_refinado.cjs`, no aplicativo completo, com zoom nativo do Chrome de 75% e 100% e janela de 740 px. Verifica abertura, SVG sem raster, sete etapas, cores do fluxograma, seleção preservada e ausência de rolagem horizontal. Capturas e medidas em `outputs/inicio-boas-vindas/`.

Execução local neste Windows: usar `Sys.setlocale("LC_ALL", "Portuguese_Brazil.utf8")` antes de `shiny::runApp()`; a configuração herdada C.UTF-8 falha neste ambiente.

## Refinamento vetorial da ilustração

A marca central passa a ser T + símbolo com R branco + ilha: os contornos oficiais foram separados, retirando o r comum e inserindo o símbolo entre T e i. O viewBox 760 × 670 e a integração responsiva permanecem iguais. Os sete ícones receberam preenchimentos suaves e detalhes próprios: CSV/XLSX sobrepostos, filtro, dispersão na lupa, boxplots com medianas e bigodes, regressão com pontos, relatório e pasta com arquivo .R. As setas são marcadores nos extremos dos trechos, e o caminho conserva distância das legendas. Prévia no tamanho de 649 × 572 px em `outputs/inicio-svg-refinado/tamanho-aplicativo.png`.

## Organização das abas iniciais

A navegação passa a ser Apresentação → Caminho da Pesquisa → Conceitos Básicos de Planejamento. O fluxograma tem aba própria, sem alteração de sua representação. Os temas mantêm os IDs e o valor interno `conceitos`; Apresentação continua selecionada por padrão.


## Percurso aberto — 19/10/2026

A apresentação usa duas colunas iguais, alinhadas pelo topo. O SVG preserva a
marca oficial com R branco e os sete ícones, agora em três faixas: 01–03 da
esquerda para a direita, 04–06 no retorno e 07 como chegada destacada. Não há
ligação de volta ao planejamento. A frase abaixo explica o percurso opcional.
A coluna direita recebe os textos fornecidos pelo autor, três blocos curtos e
origem em área secundária. Em janela estreita, as colunas se empilham.

Validação: sintaxe R conferida. Captura da aplicação completa em 100% conferiu
colunas iguais, percurso e abas abaixo do cabeçalho. O teste
`inst/app/tests/test_inicio_refinado.cjs` passou no módulo Shiny isolado com
zoom nativo 100% e 75% e janela de 740 px: SVG vetorial, sete números,
colunas iguais, empilhamento, ausência de transbordamento horizontal,
fluxograma original e persistência da seleção de conceitos. Capturas e medidas
em `outputs/inicio-boas-vindas/`. A página auxiliar está em
`outputs/validar-apresentacao.R`; ela usa o módulo real e seus bindings.


### Coleta e direção do percurso — 19/10/2026

Incluída a etapa 02, Coleta de dados, com Observação/Experimento e identificação
Fora da Trilha. A sequência agora tem oito etapas em três faixas (3 + 3 + 2),
terminando no relatório. Ícone vetorial de ficha e frasco mantém a linguagem dos
demais. As pontas das sete setas passaram de 14 para 23 unidades, com respiro
antes dos ícones. Teste do módulo passou em 100%, 75% e janela estreita;
captura de 100% inspecionada visualmente, sem sobreposições.

## Caminho da Pesquisa — 30/10/2026

A aba recebeu textos em duas partes, destaques em negrito, novo cabeçalho e seis atalhos para ferramentas existentes. As oito etapas, a coleta externa e as ligações do ciclo foram preservadas. Detalhes e validação em [REVISAO_CAMINHO_PESQUISA.md](REVISAO_CAMINHO_PESQUISA.md). A Apresentação e a Escolha do delineamento conservam seus conteúdos e estados.

## Cartão de visita da Trilha — 30/10/2026

A Apresentação mantém as duas colunas iguais no desktop, dentro de um quadro
branco com bordas suaves. A ilustração vetorial de oito etapas
(`percurso-pesquisa-sem-marca.svg`) fica centralizada em um painel claro, com
marca, identificação das etapas e legenda. A imagem é proporcional e aparece
inteira, sem ultrapassar sua coluna.

As boas-vindas recebem título em duas linhas, introdução curta e três tópicos
com ícones, títulos e destaques em negrito. Os textos explicam planejamento,
trabalho com dados e comunicação; a conclusão do relatório no RStudio fica
explícita. A origem no ecossistema EAPA permanece como informação secundária.

Dois acessos internos usam IDs próprios: `iniciar_planejamento` seleciona
`conceitos`; `conhecer_caminho` seleciona `caminho_pesquisa`. Ambos usam
`bslib::nav_select()` no módulo e preservam as respostas já dadas. Nenhuma
análise, exportação ou alteração de dados ocorre ao clicar. No celular, a
mensagem e os acessos precedem a figura, com leitura vertical natural.

Validação em prévia Shiny do módulo real, com seus bindings: Chrome em
1920 × 1088 a 80%, 1920 × 1080 a 100%, 1366 × 768 a 75% e 390 × 844.
`inst/app/tests/test_inicio_refinado.cjs` passou nos quatro cenários: sem
transbordamento horizontal ou rolagem interna, figura inteira, duas colunas
iguais no desktop, empilhamento móvel, oito etapas vetoriais, acessos internos
funcionais e escolha observacional preservada após retornar pela Apresentação.
Na configuração informada pelo autor, o quadro inteiro cabe na área visível.
Capturas de desktop e celular inspecionadas; evidências e medidas em
`outputs/inicio-boas-vindas/`. A prévia usa destinos externos simplificados e
não executa os motores de análise.

### Logo pequena no painel do percurso

A palavra estilizada foi substituída pela mesma logo oficial da barra lateral,
com o slogan acompanhando o caminho. A marca reaproveita o PNG transparente,
sem alterar seus pixels, e o mesmo enquadramento SVG. No canto superior esquerdo,
ocupa 140 × aproximadamente 63 px, incluindo o fundo azul e o preenchimento.
O caminho do slogan tem ID próprio do módulo. A apresentação segue cabendo na
configuração de 1920 × 1088 a 80%; captura de detalhe em
`outputs/inicio-boas-vindas/logo-pequena.png`.

### Fundo da coluna de boas-vindas — 31/10/2026

A coluna direita da Apresentação usa o mesmo verde-claro do quadro 08,
Relatório, na ilustração (`#edf7f3`), com contorno discreto `#b8d9ce`, cantos
de 14 px e preenchimento de 22 px. O fundo cobre todo o painel de boas-vindas,
incluindo os acessos e a nota de origem. Textos, cartões e destinos permanecem
os mesmos.
