# Planejamento editável de impacto — 18/10/2026

## Fluxo

Locais de controle/impacto → sítios dentro do local → subamostras por sítio e campanha → campanhas antes/depois. O termo local abrange área, zona, rio ou braço estuarino; `area_id` e as chaves anteriores permanecem internos ao contrato, sem criar um nível adicional.

Escalas de amostragem separa Controle em verde e Impacto em vermelho. O plano novo começa com dois controles, um impacto, três sítios por local e três subamostras por visita. São valores editáveis, não um cálculo de suficiência. Nomes iniciais Controle 1… e Impacto 1… podem ser editados sem alterar os identificadores.

BACI admite números diferentes de locais nas duas condições. Selecionar vários impactos no assimétrico encaminha para BACI e preserva os dados. Reduzir e ampliar novamente a quantidade de locais recupera nomes, quantidades e identificadores guardados. Uma configuração com apenas um controle também passa a BACI.

As opções de quantidade comum simplificam a tela. Ao desativá-las, o cadastro permite valores por local e o editor detalhado permite subamostras específicas por sítio. As contagens e as saídas somam a distribuição efetiva. S1 identifica o primeiro sítio de seu próprio local; o código permanente global também é conservado na coleta.

## Figuras e tempo

Tipo oferece uma visão curta, reativa e legível do plano. Desenho usa a largura total e mostra os mesmos locais antes/depois, sítios dentro dos contornos e um detalhe do local selecionado. O detalhe representa sítio × campanha, com círculos tracejados para subamostras. Verde/vermelho identificam condições; azul/laranja, períodos. Muitos elementos são resumidos com contagens explícitas; as tabelas mantêm todos os registros.

Campanhas novas seguem T1, T2… em sequência entre as fases. Planos anteriores e vínculos salvos mantêm seus códigos A01/D01, evitando invalidar os calendários existentes. CI conserva somente campanhas posteriores. Confirmações de revisita e janela temporal seguem para a ficha e a minuta. O calendário mensal existente e as datas opcionais durante foram preservados.

As quatro novas imagens anexadas são conservadas em `www/*-referencia.png`. Os exemplos de dragagem e efluente são acessíveis separadamente e não preenchem o plano. Os gráficos e fórmulas dessas fontes são identificados como referências ilustrativas; sair de uma faixa não é teste formal e a tela não ajusta esses modelos. Os SVGs anteriores continuam disponíveis.

## BA de embarcações

Em BA, a opção Embarcações → viagens → peixes mantém cadastro próprio, separado do plano espacial. Cada campanha corresponde a uma viagem por embarcação; os peixes pertencem à viagem. Quantidade comum ou específica por embarcação, nomes e identificadores são preservados ao alternar as variantes. Não são criados locais ou sítios artificiais na coleta, na ficha, nos resumos ou nas saídas desta opção.

Excel contém coleta, embarcações, viagens, bancada e orientações. Word usa a mesma minuta e o cadastro das embarcações. Réplicas analíticas opcionais continuam separadas dos registros de campo. A ficha conserva `n_planejado = NULL` e `analise_sugerida = NULL`; o plano não calcula suficiência nem recomenda automaticamente um modelo.

## Totais e interpretação

No caso uniforme, a interface mostra a multiplicação. Exemplo conferido: 3 locais × 3 sítios × 3 subamostras × 8 campanhas = 216 coletas. O aviso declara que essas coletas não são 216 réplicas independentes do impacto. No desbalanceamento, a soma usa cada sítio e suas campanhas efetivas.

Orientações distinguem variação dentro do sítio, dentro do local e no tempo. Generalização depende de seleção, representatividade, independência e população-alvo. Vários trechos de uma mesma perturbação não são automaticamente eventos independentes.

## Arquivos e conferências

- `R/impacto_areas.R`: quantidades, recuperação de locais, subamostras por sítio, resumos, SVGs do plano e BA de embarcações.
- `inst/app/modules/mod_planejamento_observacional.R`: controles, transição de variante, figuras, tabelas, ficha e downloads. O exportador Excel aceita tabelas vazias de bancada.
- `inst/app/www/planejamento-impacto.css`: controles de condição e compactação específica.
- `inst/app/tests/test_impacto_plano_editavel.R`: 216 coletas, transição automática, 256/296 no desbalanceamento, preservação de IDs, CI posterior, BA com 5 embarcações/40 viagens/120 peixes, XML dos SVGs e Excel/Word do BA.
- Expectativas de metodologia e transição atualizadas nos testes anteriores de impacto.

Concluídas as assertivas dos testes de impacto, cadastro de locais, quatro variantes/exportações e gradiente. Como observado anteriormente nesta máquina, alguns processos R retornam código 1 após imprimir a conclusão; isso não foi tratado como saída de processo limpa.

No Chrome, conferidos os controles comuns e individuais, renomeação de local, 216 → 240 → 256 coletas, mudança automática de variante, desenho atualizado e BA sem níveis espaciais. Conferida a área útil de 1100 × 720 px para os dois painéis de Escalas. Os arquivos de conferência ficam em `outputs/impacto-quatro-variantes/`. A inspeção visual se refere à instância isolada do módulo; não certifica todos os tamanhos possíveis da janela nem toda a paginação dos Word.

Conferência de fechamento: downloads reais do navegador também foram abertos e
validados por suas estruturas internas: Excel com 144 registros de peixes, abas
embarcacoes/viagens/bancada e Word com identificadores de embarcação/viagem.
O retorno BA de embarcações → BACI foi conferido novamente: recupera dois
controles, um impacto e 216 coletas. Campos ocultos não emitem zero para apagar
controles; a remontagem dos inputs conserva o último cadastro válido.
Captura final: outputs/impacto-quatro-variantes/desenho-editavel-baci.png.
