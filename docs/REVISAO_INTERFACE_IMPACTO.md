# Interface dos estudos de impacto — 15/10/2026

## Atualização: áreas, sítios e subamostras

A revisão posterior substitui os totais globais por uma tabela de áreas com nome,
condição interna fixa, número de sítios e subamostras por sítio/campanha.
Adicionar referência copia inicialmente as quantidades da área impactada; depois
elas são independentes. BA conserva as referências em memória, mas as retira da
edição e das saídas ativas. Renomear uma área mantém seus códigos e vínculos.

O novo exemplo é 3 áreas × 3 sítios × 3 subamostras = 27 registros por campanha,
com 9 sítios distintos. O exemplo anterior com 3 referências totais continua com
2 + 1 nas duas áreas. A migração também conserva metadados de sítios existentes.
Quando a ficha antiga não guarda a distribuição, a interface apresenta essa
lacuna e conserva o total conhecido numa referência provisória, sem multiplicá-lo.

O esquema espacial apresenta uma caixa por área, blocos por sítio e pontos por
subamostra. Limites de representação são declarados: até 6 sítios e 9 pontos
por sítio são desenhados, com todas as quantidades adicionais indicadas.
A matriz geral representa visitas por sítio e área, com até 6 sítios por área e
12 campanhas exibidos; as tabelas e as contagens preservam os totais completos.
Os desenhos não representam posição geográfica ou distância.

Coleta, planilha, Word, metodologia e resumo usam o mesmo cadastro. A coleta tem
`area_id`, nome da área, condição, código do sítio, campanha, período e chave da
subamostra. A planilha inclui uma aba de áreas e o calendário vinculado a cada
área. Os registros do estudo somam as campanhas efetivamente vinculadas.

As questões anteriores sobre um modelo simplificado foram tratadas nesta revisão:
os modelos por sítio não são mais apresentados como automaticamente aplicáveis.
Modelo e cuidados informa a necessidade de representar áreas, sítios aninhados,
subamostras e revisitas; a ficha não envia `analise_sugerida` automática. As opções
do catálogo continuam disponíveis para discussão e adaptação. Permanecem para
revisão editorial os termos controle/referência e, para revisão científica, a
fundamentação das distâncias sugeridas.

Asserções em `test_impacto_areas.R` exercitam valores iguais/desiguais, inclusão,
remoção, renomeação, restauração de metadados, migração e campanhas diferentes por
área. A conferência visual fica em `outputs/layout-impacto-areas/`.

Conferências desta atualização:

- Os dois testes de navegador concluíram em 75% e 100%, incluindo valores
  diferentes, inclusão, remoção, renomeação, navegação e os três tipos de estudo.
- Os seis downloads foram inspecionados: CI com 72 registros, BA com 40 e BACI
  com 120 no cenário editado. As chaves de subamostra são únicas e seus vínculos
  de sítio/área permanecem consistentes; a soma por área coincide com a coleta.
- Foram conferidos visualmente o esquema em ambos os níveis de zoom e a matriz
  por área incluída no Word. Campos vazios e fracionários recebem validação;
  as contagens não continuam exibindo os valores anteriores como válidos.
- As asserções dos dois testes R focais concluíram. Continua a ressalva de
  encerramento do R já descrita abaixo. O teste longitudinal antigo também
  mantém sua expectativa desatualizada de 24 linhas; a mesma falha foi
  reproduzida usando a cópia do módulo anterior a esta atualização. A navegação
  do longitudinal e dos demais planejamentos passou nas verificações visuais.

## Registro da revisão visual anterior

O painel é um guia inicial de planejamento observacional. Campos preenchidos,
contagens e sugestões do catálogo não certificam a adequação científica.

## Organização

- Tipo compara CI, BA e BACI com três esquemas e um único seletor.
- Definições mantém cinco subabas, cada uma com duas colunas. Quantidades de
  sítios só são editadas em Escalas de amostragem; a síntese tem um atalho.
- Escalas mostra o grupo selecionado; a tabela completa e as orientações
  complementares ficam recolhidas. A tabela não é repetida na Metodologia.
- Protocolo distingue sítios, campanhas, subamostras e registros previstos.
- Metodologia reúne registro, pendências, minuta copiável e calendário expansível.
- Modelo e cuidados apresenta primeiro o modelo selecionado; código R, outros
  modelos e escolha das análises ficam em detalhes expansíveis.
- Resumo reapresenta pendências sem criar campos de edição adicionais.

Os componentes `obs_abas_ui`, `obs_planejamento_colunas_ui`, `obs_bloco_ui`, `obs_ajuda_ui` e
`obs_sintese_ui` permitem reaproveitar a estrutura com os conceitos de cada módulo.
Os controles, valores numéricos iniciais, fórmulas, ficha e rotas de exportação
foram preservados. A pergunta inicial passou a ser exemplo no placeholder; o
estudante precisa formular sua pergunta. O calendário da minuta é resumido,
mantendo as datas completas nas tabelas e na planilha exportada.

## Termos para revisão editorial

- **Controle / referência:** o painel usa os dois termos. Considerar “área de
  referência (controle)” na primeira ocorrência e “referência” nas seguintes.
- **Sítio / ambiente / região:** convém validar uma definição curta para cada
  nível; vários sítios de um ambiente não replicam ambientes.
- **Réplicas de água:** considerar “subamostras de água” para não confundir
  coleta em campo com repetição analítica de bancada.
- **Principal:** a etiqueta das análises é herdada do catálogo; pode sugerir uma
  recomendação validada. Considerar “opção inicial do catálogo”.

## Questões científicas preservadas para revisão do autor

1. O catálogo marca testes t/ANOVA como principais, enquanto os exemplos de
   modelo usam `nlme::lme` para campanhas repetidas. Confirmar em quais condições
   cada opção deve ser sugerida e o que deve seguir para `analise_sugerida`.
2. As distâncias por grupo e a regra de uma ordem de grandeza foram mantidas.
   Precisam de fundamentação contextual; distância não garante independência.
3. As orientações existentes usam afirmações fortes sobre uma referência única
   e Beyond BACI. Revisar o alcance dessas afirmações e o nível de replicação.
4. A orientação complementar herdada identifica o efeito como interação
   Área × Período sem distinguir CI e BA. Rever essa frase por tipo; os modelos
   selecionados já distinguem as três perguntas.
5. A média das repetições analíticas e o resumo das subamostras precisam ser
   avaliados para cada resposta; a interface preserva a orientação existente.

Não foram alteradas essas decisões científicas nesta revisão visual.

## Verificação

- Chrome, zoom nativo de 75% e 100%: cinco subabas em duas colunas, sem
  transbordamento horizontal ou rolagem interna nos blocos. Percursos CI, BA e
  BACI com campos pertinentes, atualização de textos, desenho, tabelas e resumo.
- Quantidades, respostas, nomes de colunas e protocolo preservados após navegar
  e alternar os tipos. A navegação geral também exercita transversal,
  longitudinal, gradiente e monitoramento nos dois níveis de zoom.
- Downloads locais: Excel e Word para os três tipos. Cenários CI com 36,
  BA com 40 e BACI com 60 registros; planilhas e documentos com estrutura íntegra.
- Botão de copiar, calendário expansível e unicidade dos identificadores
  conferidos em uma sessão real do navegador.
- As asserções de `test_observacional_impacto.R` e `test_ficha_planejamento.R`
  concluíram com as mensagens de sucesso. O processo R deste ambiente, porém,
  encerra com código 1, sem diagnóstico adicional, inclusive numa execução
  isolada que apenas carrega `shiny` e solicita saída com status 0. Por isso a
  execução R não é registrada como um processo com saída limpa.

Referências de verificação: `inst/app/tests/test_layout_impacto_abas.cjs`,
`inst/app/tests/test_layout_planejamento.cjs` e capturas em
`outputs/layout-impacto-abas/`.
