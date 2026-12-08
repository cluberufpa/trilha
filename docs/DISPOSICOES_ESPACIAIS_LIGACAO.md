# Disposições ligadas aos delineamentos — Prompt 2

A casualização e a apresentação são camadas separadas. O resultado confirmado
permanece em `df`; `coleta_espacial`, `geometria` e `metadados_coleta` descrevem
sua apresentação e a ordem da coleta. Alterar disposição, estrutura física ou
aplicação do DQL não chama os geradores.

## Regras e novos fluxos

`experimental_compatibilidade()`, em `disposicao_experimental.R`, contém a tabela
única dos estados por delineamento. DIC e fatorial em DIC mostram os quatro
alertas aprovados; DBC e fatorial em DBC permitem as seis disposições; DQL
espacial admite Grade/Serpentina; parcelas subdivididas bloqueiam Radial.

O fatorial em DBC foi registrado logo depois do fatorial em DIC. Cada bloco
recebe todas as combinações uma vez. Os fatores permanecem explícitos, sem
separação de rótulos por hífen: A controla cor e B controla o contorno, com
legendas distintas. A metodologia inclui o bloco e a interação.

O DQL reversível reutiliza a mesma tabela sorteada, sem uma segunda
casualização. O cronograma mostra unidades × períodos e intervalos opcionais
de adaptação. A ficha ordena período e depois unidade; o modelo e o Projeto R
explicam que os registros da mesma unidade não são réplicas independentes.

As parcelas principais atuais estão em blocos. Sua identificação e os dois
níveis de casualização foram preservados. Na estante, um contorno comum reúne
compartimentos da mesma parcela. Nos agrupamentos, cada parcela mantém suas
subparcelas lado a lado em uma fileira. A fila não quebra grupos nem parcelas.

A ficha do módulo de variáveis recebe a ordem física da coleta e mantém os
nomes, tipos, unidades e respostas declarados. Excel e Projeto R incluem a aba
`disposicao`, com delineamento, disposição, aplicação e semente confirmada.
O cabeçalho da tela lê os mesmos metadados. O sorteio original continua separado.

## Tela

As páginas de tipo fixo preservam a proporção 40/60. O seletor usa seis cartões
compactos; ajudas fixas passam aos tooltips. Semente e botão compartilham uma
linha. A explicação não repete o delineamento; sua expansão é natural, sem
rolagem interna. O controlador de desenho calcula a altura pelo espaço livre
na janela, com margem para o cartão e a legenda. Os controles têm fontes de
pelo menos 12 px; os textos das figuras usam pelo menos 3,2 mm (~12 px a 96 dpi).
A faixa do delineamento permanece aberta enquanto o conteúdo cabe.

## Verificação

~~~powershell
C:/R/R-4.6.1/bin/Rscript.exe --vanilla inst/app/tests/test_ligacao_disposicoes.R
node inst/app/tests/test_ligacao_disposicoes.cjs http://127.0.0.1:4686
~~~

O teste de navegador requer a aplicação completa em execução nessa porta.
As evidências ficam em `outputs/disposicoes-integradas/`. Os testes existentes
`test_experimentais_padrao.R` e `test_dic_respostas.R` também foram executados.
Neste R 4.6.1 local, as verificações chegam ao sucesso, mas o processo ainda
apresenta a falha de encerramento 0xC0000005 já reproduzida no Prompt 1.

## Arquivos

- `disposicao_experimental.R`: compatibilidade, adaptadores, fatorial em DBC,
  coleta temporal e cronograma.
- `disposicao_unidades.R`: duas pistas dos fatores, eixos do DQL e parcelas.
- `mod_disposicao_unidades.R`: controles compactos, memória e mensagens.
- `mod_experimental_design.R`: ligação reativa e composição das páginas.
- `mod_planejamento_variaveis.R`: coleta, hierarquia e exportações.
- `planejamento_experimental.R`, `metodologia_dic.R` e
  `conceitos_experimentais.R`: textos e modelos próprios dos novos fluxos.
- `templates/funcoes_experimental_design.R`: relatos dos dois novos modos;
  os cinco geradores existentes permanecem inalterados.
- `ficha_planejamento.R`: nome legível do fatorial em DBC.
- `app.R`: item do menu e ligação de seu servidor e variáveis.
- `www/experimental-disposicao.css`: composição compacta e altura útil.
- `tests/test_ligacao_disposicoes.R` e `.cjs`: verificações e capturas.

## Evidências finais

[Galeria com dois croquis por delineamento e o DQL reversível](../outputs/disposicoes-integradas/index.html).

A conferência reúne 124 medições da aplicação completa, em 1536 × 864 e
1920 × 1080, com zoom de 100% e sidebar aberta: excesso vertical zero,
nenhum painel interno com rolagem e nenhuma fonte de controle abaixo de 12 px.
Foram exercitados seis tratamentos e seis repetições/blocos no DIC/DBC,
DQL 6 × 6, seis combinações (2 × 3) nos fatoriais com seis repetições/blocos
e parcelas 2 × 3 em seis blocos. Há também capturas com os valores iniciais.

Os testes R confirmaram os sorteios existentes, o novo fatorial em blocos,
a ordenação temporal, o estado inicial, a rota legada, os fatores
na coleta e os papéis de parcela/subparcela nos metadados. Os Word dos dois
novos fluxos foram relidos e comparados ao conteúdo canônico da tela por
`test_ligacao_metodologia.R`; as regressões anteriores de respostas, Word e
Excel também passaram pelas suas asserções. O código de saída do R continua
com a falha local de encerramento registrada acima. O navegador encerra com
código 0. Os logs e as medidas estão na pasta da galeria.

As legendas dos fatoriais foram conferidas com cores para A e chaves brancas
com os padrões de contorno para B. A ficha de planejamento preserva os eixos
`fator_a`/`fator_b`; no split-plot, registra as colunas de parcela/subparcela,
os fatores principal/subdividido e a parcela como unidade do fator principal.

- `inst/app/tests/test_ligacao_metodologia.R`: conferência dos dois novos Word.

## Grade e serpentina com ocupação ampliada

No refinamento solicitado em 31/10/2026, o croqui usa a largura e a altura reais
do painel para distribuir os centros das unidades na horizontal. Os símbolos
continuam proporcionais, os nomes dos blocos ficam em negrito à direita e a
numeração duplicada do eixo vertical é ocultada. A marca de início da serpentina
fica acima da primeira unidade. Os números de coleta também ficaram maiores.

`disposicao_grade_ampla()` em `modules/disposicao_unidades.R` prepara apenas uma
cópia para apresentação. `mod_experimental_design.R` fornece as dimensões medidas.
A geometria original, o sorteio e a ficha permanecem idênticos; o quadrado latino
conserva suas proporções e as parcelas conservam os dois níveis de contorno.

Conferência: `test_croqui_grade_ampla.R` verificou a preservação de tratamentos,
ordem de coleta, círculos proporcionais, DQL e parcelas nos seis delineamentos.
As asserções emitiram OK; o processo R continuou encerrando com código 1 no ambiente.
`test_croqui_grade_ampla.cjs` terminou com código 0: grade e serpentina do DBC com
quatro tratamentos e quatro blocos, semente 43, em 1536 × 864 e 1920 × 1080,
sem rolagem, erros JavaScript ou erros de saída Shiny. Capturas e medidas estão
em `outputs/croqui-amplo/`.

### Estante do DBC ampliada

A estante do DBC também usa a cópia visual adaptada ao painel: as prateleiras
ocupam mais largura, os aquários ficam 25% maiores nos dois eixos e os blocos
são identificados em negrito à direita. A opção de primeira prateleira na base
ou no topo permanece. As outras estantes mantêm sua apresentação anterior.

O teste R conferiu a preservação da ficha, dos tratamentos, da numeração e da
orientação. O navegador terminou com código 0 para três tratamentos e quatro
blocos, em 1536 × 864 e 1920 × 1080, sem rolagem nem erros. Capturas em
`outputs/croqui-amplo/estante-painel-1536.png` e `estante-painel-1920.png`;
medidas em `interface-medidas-estante.json`.

## Percurso destacado na serpentina

O renderizador compartilhado em `disposicao_unidades.R` usa teal (#2E7D8F)
e espessura 0,9 para ligar as unidades na ordem de coleta. Setas fechadas no
intervalo entre fileiras indicam o sentido e a mudança de bloco. Os retornos
contornam as pontas, deixando os números das UEs livres; os rótulos de bloco
recebem folga lateral. A marca de início fica acima da primeira unidade.

Foram renderizados os seis delineamentos com os dois cantos de início,
verificando o sentido das setas e a preservação da geometria e da ficha.
As 12 asserções emitiram OK; o processo R continuou encerrando com código 1
neste ambiente. O navegador terminou com código 0 para o exemplo DBC com
três tratamentos, quatro blocos, semente 42 e início inferior, nas resoluções
1536 × 864 e 1920 × 1080, sem rolagem nem erros Shiny/JavaScript.
Capturas e detalhes: `outputs/serpentina-percurso/`.

## Fontes dos croquis: incremento de um ponto

Tratamentos, números de UE, blocos, títulos, eixos e legendas receberam um
ponto tipográfico a mais, conservando cores e negrito. O incremento também
alcança o DQL reversível. Nas camadas de texto do ggplot, o ponto é convertido
para mm; no tema, soma-se diretamente um ponto. A âncora dos números compensa
a mudança de tamanho, mantendo-os dentro dos contornos. As colunas do DQL
aparecem como Col 1, Col 2 etc. para evitar sobreposição.

As verificações de croqui amplo e de ligação dos seis delineamentos emitiram
OK, preservando geometria, coleta e exportações. O processo R continua com
a ressalva de código 1 após OK neste ambiente. O navegador terminou com código
0 para grade, serpentina e estante do DBC, em 1536 × 864 e 1920 × 1080:
seis medições sem rolagem ou erros. Capturas: `outputs/fontes-croquis/`.
