# Pergunta 1 — material ilustrado do autor

Fonte: `PROMPT_agente.md` e `figuras_exemplos_trilha (1).zip`, fornecidos em 28/10/2026.

## Implementado

- Três subabas locais, com definição aberta por padrão.
- Oito exemplos experimentais e oito observacionais, na ordem do JSON.
- Sete selos, incluindo o par de exemplos 8.
- Textos fixos e do JSON preservados; `**negrito**` convertido em tags nativas, com o restante escapado.
- SVGs carregados como imagens externas, com texto alternativo; enquadramento compactado conforme a revisão abaixo.
- Subabas com setas, Home/End e atributos ARIA; seletores numerados com `aria-pressed`.
- As duas escolhas continuam nos destinos `exp_escalas` e `obs_objetivo`.
- A navegação didática não responde ao guia, não altera o mapa nem preenche o planejamento.

## Layout atual — duas colunas

A orientação mais recente do autor mantém as explicações e as três subabas exclusivamente na coluna esquerda, com o mapa e suas ligações exclusivamente na direita. Nenhum painel fica abaixo dos dois no notebook. O fundo e os textos fornecidos são preservados.

Em O que é condição?, os dois conceitos ficam empilhados e ligados a uma bifurcação à esquerda, conforme o esquema do autor. Cada botão de escolha fica junto da explicação correspondente, restrito a essa primeira subaba; os exemplos não repetem os dois controles. Todos os 16 exemplos apresentam título, selo, texto e itens explicativos antes da ilustração. A figura mantém sua proporção e se ajusta ao espaço disponível, sem recorte nem rolagem interna nas configurações desktop verificadas. O quadro de apoio fica acima do mapa, na coluna direita. No celular, os painéis conservam a adaptação de uma coluna.

## Verificação

`test_escolha_pergunta1.cjs` terminou com código 0 em notebook 1366 × 768 com zoom de 100%/75% e no componente móvel de 390 × 844. Verificou os 16 textos e listas do JSON, sete selos, integridade dos 16 SVGs contra o pacote extraído, proporções, teclado, preservação do mapa e ambos os destinos. A moldura de navegação da prévia é retirada somente no teste móvel do componente.

O teste R dos 12 percursos completou as asserções, incluindo a conversão segura de um texto contendo HTML. O processo manteve a limitação de encerramento já registrada nesta instalação (código 1 após a mensagem de sucesso).

A conferência atual passou em notebook a 100%/75% e no componente móvel (código 0). Além dos textos, selos e SVGs, verifica o mapa à direita e alinhado pelo topo, as duas escolhas únicas junto dos conceitos e a ordem texto → figura nos 16 exemplos. As capturas adicionais com sufixo `-figura.png` mostram a ilustração inteira após rolar somente a área de leitura. O avanço entre perguntas reinicia a rolagem dos painéis ancestrais.

A aplicação completa também concluiu os 12 percursos em 1366 × 768 a 100% (código 0), com revisão, preservação entre abas, sidebar recolhida, abertura direta do transversal e leitura do apoio no gradiente. Ao trocar de subaba explicativa, a área de leitura retorna ao início do texto.

Capturas atuais: `outputs/escolha-pergunta1/1366x768-1-condicao.png`, `1366x768-1-experimental-8.png` e `1366x768-1-observacional-8.png`, além das respectivas vistas `-figura.png`. As capturas são da prévia do módulo real; os motores de análise não fazem parte dessa moldura. Os arquivos `alternativa-ampla-*` são referências históricas substituídas pela orientação atual.

## Arquivos

Alterados:

- `ARQUITETURA.md`
- `inst/app/modules/mod_escolha_delineamento.R`
- `inst/app/www/escolha-delineamento.css`
- `inst/app/www/escolha-delineamento.js`
- `inst/app/tests/test_escolha_delineamento.R`
- `inst/app/tests/test_escolha_delineamento.cjs`

Criados:

- `inst/app/tests/test_escolha_pergunta1.cjs`
- `inst/app/www/escolha-pergunta1/exemplos.json`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_01_redes-sobre-arvores-no-campo.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_02_racoes-em-tanques-de-cultivo.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_03_densidade-de-estocagem-em-gaiolas.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_04_remocao-de-algas-no-costao-rochoso.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_05_concentracao-de-sal-na-salga.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_06_armadilhas-com-e-sem-isca.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_07_transplante-de-ostras-entre-estuarios.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/exp_08_quatro-especies-de-ostras-em-blocos.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_01_mesas-de-ostras-em-estuarios-diferentes.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_02_armadilhas-luminosas-para-camaroes.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_03_peixes-no-desembarque.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_04_rochedos-expostos-e-abrigados.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_05_pescado-em-feiras-de-municipios.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_06_caranguejos-numa-area-de-manguezal.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_07_mercurio-em-peixes-e-garimpo.svg`
- `inst/app/www/escolha-pergunta1/exemplos_svg/obs_08_quatro-especies-de-ostras-onde-ja-vivem.svg`
- Este relatório.

Auxiliares de conferência: `tmp/escolha-conceitual-previa.R` foi ajustado para servir os recursos e permitir porta configurável; `tmp/pergunta1-ampla-previa.cjs` gera a alternativa sem modificar o app. A referência fornecida foi extraída em `tmp/pergunta1-referencia/`.

## Figuras mais próximas do texto — 28/10/2026

Por solicitação do autor, os cinco dados decorativos foram retirados dos exemplos experimentais. Nos 16 SVGs, o enquadramento superior passa a acompanhar o início real da cena, com margem de aproximadamente quatro unidades vetoriais. A largura continua 376 unidades; a altura acompanha o novo enquadramento, sem deformar os desenhos. Na figura das árvores, saem 65 das 212 unidades de altura (cerca de 31%); na figura das armadilhas, saem 74. Os demais elementos, textos, cores e posições relativas da cena foram preservados. A distância entre a descrição e a moldura da figura passou de 12 para 8 px.

O teste visual existente agora confere a proporção de cada enquadramento, a margem superior e a ausência de dados. Quando a referência original está disponível, compara a cena vetorial completa após retirar somente esses cinco símbolos. A igualdade binária com os SVGs originais, registrada nas verificações históricas acima, foi substituída por essa comparação.

Conferência concluída com código 0 em 1366 × 768 a 100%/75% e em 390 × 844: 16 figuras, textos e cenas preservados, margens compactas, sete selos, teclado, mapa e dois destinos. Pranchas de comparação: `outputs/escolha-pergunta1/figuras-antes.png` e `figuras-depois.png`; medidas em `compactacao.json`.

Na sequência, por solicitação do autor, as 16 imagens passaram a ocupar 90% da largura interna da moldura, centralizadas e com altura proporcional: redução de 10% em cada dimensão, preservando a compactação superior.

## Bifurcação e vocabulário — 29/10/2026

A subaba inicial segue o esquema desenhado pelo autor: um ponto se bifurca para os cartões experimental e observacional, com os próprios botões dentro deles. As ligações são vetoriais e decorativas; a ordem de leitura continua condição → experimento → observacional → conceitos. As duas colunas compartilham as mesmas cores: experimental em verde-petróleo (`#2e7d8f`) e observacional em âmbar (`#956321`). A navegação e os identificadores dos controles continuam iguais.

O texto define fator como característica comparada e níveis como suas opções. Três rações correspondem a três tratamentos quando são os níveis do único fator experimental; no cruzamento de três rações e duas densidades, cada combinação forma um dos seis tratamentos. A condição de controle também é um tratamento. Os grupos observacionais podem ser níveis de um fator sem terem recebido tratamentos atribuídos pelo pesquisador.

Outro cartão distingue a unidade experimental, que recebe o tratamento independentemente, da unidade amostral, selecionada pelo plano de amostragem. Uma unidade pode exercer os dois papéis. O exemplo do tanque explicita que medir dez peixes nele produz subamostras, sem criar dez repetições do tratamento. A pergunta seguinte usa **escalas de aplicação** para evitar confusão com os níveis de um fator.

Referências conceituais: [glossário de delineamentos do NIST](https://www.itl.nist.gov/div898/handbook/pri/section7/pri7.htm), [unidades experimentais e amostrais na Penn State](https://online.stat.psu.edu/stat502/Lesson07) e [unidades e plano amostral na FAO](https://www.fao.org/4/t0011e/T0011E12.HTM).

Verificação: o teste existente da Pergunta 1 concluiu com código 0 em notebook a 100%/75% e no componente móvel, incluindo os 16 exemplos, teclado e destinos. A conferência adicional verificou a bifurcação, presença dos cinco termos, igualdade exata das cores nas duas colunas e acesso aos controles e orientações em áreas úteis de 1366 × 768, 1280 × 720 e 390 × 844. Capturas e medidas: `outputs/escolha-decisao-conceitos/`. As asserções R dos 12 percursos e dez destinos completaram; persiste o código 1 no encerramento desta instalação.

Orientação posterior do autor, em 29/10/2026: Para distinguir saiu da coluna esquerda. Na abertura do guia, a coluna direita reúne essa explicação e a frase A indicação organiza a escolha inicial em uma lista de dois tópicos, logo abaixo do esquema. O bloco conserva o fundo creme (`#fdf4e6`), contorno âmbar e cantos arredondados da referência. A explicação permanece exclusiva da primeira pergunta; a orientação final continua nas demais etapas. A leitura esquerda ganha o espaço antes ocupado pelo aviso fixo.

## Abertura inteira na janela — 29/10/2026

A orientação mais recente move **Unidade experimental e unidade amostral** para o mesmo bloco creme da coluna direita, abaixo dos dois tópicos. O texto é preservado em `pergunta1_unidades_ui()`, incluindo o exemplo do tanque, a possibilidade dos dois papéis na mesma unidade e a distinção entre subamostras e repetições. A coluna esquerda conserva a bifurcação e o cartão Fator, nível e tratamento.

O mapa sobe ao topo da coluna direita. Somente na abertura deixam de aparecer Seu caminho, Passo a passo, a introdução e a faixa de contagem de caminhos; as categorias, números de subdelineamentos, legenda e dez atalhos permanecem. As perguntas seguintes mantêm sua apresentação anterior. O fundo creme passa a envolver a lista de lembretes e o bloco das unidades.

O controlador reserva 32 px abaixo da primeira coluna para incluir o preenchimento das abas e recalcula o encaixe após o carregamento das fontes. Espaçamentos de cartões, legendas e parágrafos foram ajustados; o conteúdo não é recortado para esconder excesso. Os exemplos continuam com suas proporções e navegação local.

Referência confirmada pelo autor: **1920 × 1088, zoom de 80%**. A medição dessa configuração encontrou zero excesso de altura no texto da esquerda, nenhum ancestral com rolagem e nenhum controle ou texto fora da janela. A abertura também foi medida sem rolagem em 1920 × 1080 a 100% e em 1366 × 768 a 75%. O teste `test_escolha_pergunta1.cjs` verifica agora a localização única das unidades à direita, a ausência do cabeçalho acima do mapa e o encaixe integral da abertura nessas três configurações, além do fluxo móvel. Capturas em `outputs/escolha-sem-rolagem/` e `outputs/escolha-pergunta1/`.

Acabamento posterior do bloco creme: os lembretes, definições e aviso passam a usar o mesmo corpo de 13 px, entrelinha 1,45 e cor `#4a5d6c`; os destaques usam azul-marinho e o título mantém 15 px. As unidades experimental e amostral são dois itens de lista, com a mesma indentação, marcadores verde-petróleo e intervalo dos tópicos superiores. Uma divisória discreta separa as definições dos lembretes. Atenção às repetições conserva o fundo branco e a barra lateral, com contorno suave e espaçamento próprio. A redação é preservada.

Nova ordem aprovada pelo autor em 29/10/2026: o quadro creme passa para o topo da coluna direita e o mapa vem depois dele, com intervalo de 14 px. A ordem foi alterada no HTML, acompanhando também a leitura por teclado e tecnologias assistivas. Na abertura, saiu o tópico A indicação organiza a escolha inicial, por repetir uma orientação genérica; Para distinguir passa a ser o primeiro e único lembrete antes das definições. As etapas seguintes conservam sua orientação e apresentação. Tipografia, cores, tópicos das unidades e destaque das repetições permanecem harmonizados.

Contornos e setas da bifurcação, conforme nova marcação do autor: os dois cartões têm moldura completa de 2 px, com topo de 3 px e a cor da respectiva família em todos os lados. Cada ligação recebe uma ponta de seta vetorial da mesma cor, orientada para o cartão; os identificadores dos marcadores usam o namespace da pergunta. Texto, fundos e controles permanecem iguais. Conferência visual e medidas sem rolagem em 1920 × 1088 a 80%, 1920 × 1080 a 100% e 1366 × 768 a 75%.

Exemplos sem escolhas repetidas: por nova orientação do autor, Eu aplico as condições e Eu observo condições já existentes aparecem somente em O que é condição?. Os dois botões são renderizados nos próprios cartões; o JavaScript não os desloca para as subabas de exemplos e o antigo rodapé foi removido. IDs, destinos e navegação pelos exemplos são preservados.

Nos exemplos, o controlador mantém a largura de 90% quando a figura cabe. Se necessário, reduz apenas sua largura proporcionalmente à altura restante depois do texto e dos itens explicativos, contabilizando moldura e espaçamentos. O ajuste acompanha a troca de exemplo, de subaba, o carregamento da imagem e o redimensionamento. A imagem não é recortada ou deformada; janelas menores que o próprio texto conservam a leitura natural. O teste verifica em cada um dos 16 exemplos a ausência das escolhas repetidas, a figura completa dentro do painel e a ausência de rolagem interna nas configurações desktop.

Fator, nível e tratamento em tópicos (30/10/2026): os três parágrafos passam a ser três itens de lista, mantendo a redação e os destaques. A lista usa corpo de 13 px, entrelinha 1,45, marcadores verde-petróleo e recuo de 20 px, um pouco à direita do título, com 5 px entre itens.

Destaque das três subabas (30/10/2026): cada uma recebe contorno completo, fundo suave, texto de 13 px em negrito e separação de 8 px. A seleção usa fundo sólido e texto branco; as abas inativas continuam claramente visíveis. Condição usa azul-marinho, experimentais verde-petróleo e observacionais âmbar, conservando a correspondência com os cartões e o mapa. Os estados de hover e foco por teclado permanecem distintos, sem mudar nomes, IDs ou navegação.

Pergunta-chave no topo do quadro (30/10/2026): a pergunta antes embutida em Para distinguir foi promovida a título de duas linhas: Você aplica as condições e sorteia quem as recebe, ou apenas observa condições que já existiam? Usa Outfit de 17 px em negrito, azul-marinho e barra lateral verde-petróleo. O tópico seguinte conserva o exemplo de mesas e armadilhas, sem repetir a pergunta. As definições e o aviso de repetições permanecem abaixo. Em janelas desktop de menor altura, o preenchimento da coluna e do mapa é mais compacto para compensar o destaque. Conferência visual e medição sem rolagem da página em 1920 × 1088 a 80%, 1920 × 1080 a 100% e 1366 × 768 a 75%; na configuração do autor, também não há excesso de altura no texto esquerdo nem elementos fora da janela.

Orientação posterior: o título passa a ser **Uma pergunta para distinguir:**, com o mesmo estilo de Unidade experimental e unidade amostral — Outfit de 15 px, peso 700 e azul-marinho. A pergunta fica no primeiro tópico, em negrito, com o corpo de 13 px e a entrelinha dos demais itens. O exemplo de mesas e armadilhas ocupa o segundo tópico. Foram retirados a barra lateral do título e a quebra de linha forçada da pergunta.
