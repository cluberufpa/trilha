# Caminho da Pesquisa — 30/10/2026

A aba passa a abrir com Caminho da Pesquisa em contexto secundário, o título Da pergunta às decisões e uma introdução curta. Cada uma das oito etapas apresenta uma orientação principal em negrito e uma explicação complementar, alinhadas ao cartão correspondente. O ciclo de retorno à pergunta e o fio da ficha e do Projeto R permanecem.

Os textos explicam o que construir em cada etapa: pergunta apoiada na literatura; hipótese quando pertinente; delineamento e unidades antes da coleta; preparo registrado; exploração dos dados; análise coerente com o desenho; comunicação reprodutível; e decisões com atenção aos limites da evidência. A coleta conserva posição própria entre planejamento e preparo, sem numeração, identificada como Fora da Trilha.

A apresentação usa título Outfit, corpo Inter, azul-marinho nos destaques, fundos suaves e contornos discretos. O percurso mantém a progressão de azul-marinho a verde-petróleo, com Decisões em âmbar; as cores das etapas intermediárias foram escurecidas para melhorar a leitura dos rótulos brancos. A altura das linhas acompanha o conteúdo, sem cortes. Em espaços estreitos, os atalhos passam para baixo do texto e cada etapa se empilha com sua explicação, sem rolagem horizontal nem rolagem interna do diagrama.

## Atalhos

| Etapa | Atalho | Destino real |
| --- | --- | --- |
| Planejar | Escolher o delineamento | Subaba `conceitos`, no próprio módulo |
| Preparar | Importar dados | Importar Dados |
| Preparar | Preparar a base | Preparar Base Compartilhada |
| Explorar | Explorar os dados | Explorar Dataset |
| Analisar | Conferir pressupostos | Avaliar Pressupostos |
| Comunicar | Organizar a comunicação | Projeto de Comunicação |

Os cinco destinos externos estão em `destinos_caminho_pesquisa()`. Os links usam entradas namespaced e o callback `on_abrir` já conectado a `bslib::nav_select()` em `app.R`. O atalho de planejamento conserva `abrir_planejamento`. Não há seleção automática de análise, importação, execução, alteração de dados ou preenchimento de planejamento. A escolha do teste continua pertencendo ao pesquisador.

## Verificação

`inst/app/tests/test_caminho_pesquisa.R` confere a abertura dos cinco destinos externos e a ausência de navegação externa ao abrir o guia de planejamento. As asserções foram concluídas; o processo R mantém o código 1 no encerramento já registrado nesta instalação.

`inst/app/tests/test_caminho_pesquisa.cjs` confere oito etapas, coleta externa, seis links, textos sem recorte, alinhamento e preservação de respostas do guia. Os destinos são exercitados em desktop. A moldura da prévia contém os mesmos nomes de destino, sem carregar os motores de análise; o modo móvel verifica o componente sem essa moldura. Capturas e medidas em `outputs/caminho-pesquisa/`, nas configurações 1920 × 1088 a 80%, 1920 × 1080 a 100%, 1366 × 768 a 75% e 390 × 844.

A execução final do teste de navegador terminou com código 0 nas quatro configurações. Na configuração do autor, o percurso inteiro ficou visível na janela; nas telas estreitas, a leitura segue verticalmente sem recortes. Os cinco links externos abriram os destinos esperados nas três configurações de desktop e preservaram a resposta observacional já registrada no guia.

Refino de tamanho, solicitado em seguida: a aba usa escala local de 95%, reduzindo em 5% os textos, cartões e espaçamentos do cabeçalho e do percurso. A redução é restrita a Caminho da Pesquisa, preserva as proporções e não altera o zoom do navegador nem as demais abas. O quadro conserva sua largura responsiva.
