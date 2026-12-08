# Delineamentos observacionais — plano de evolução, versão 2

**Data:** 15/10/2026, horário de Fortaleza.  
**Estado:** revisão e proposta para decisão do autor; não implementa mudanças na aplicação.  
**Base inspecionada:** checkout local da TRILHA, HEAD `fa86608`, com alterações locais preexistentes.  
> Atualização de 15/10/2026: o [piloto de layout e exemplos editáveis do Transversal](REVISAO_TRANSVERSAL_LAYOUT_EXEMPLOS.md) foi implementado após autorização do autor. As demais propostas deste plano continuam pendentes de implementação.

**Documento de origem:** [plano de 15/10](PLANO_DELINEAMENTOS_OBSERVACIONAIS.md), preservado integralmente.

## 1. Recomendação

A ideia do plano original é boa: ensinar uma linguagem comum de planejamento, aproximar desenho, coleta e metodologia e reaproveitar componentes. A execução proposta, porém, mistura revisão científica, mudança de navegação, novos delineamentos e uma refatoração ampla. Essas quatro frentes precisam de entregas e critérios próprios.

**Recomenda-se consolidar primeiro os conceitos e os contratos que já funcionam, manter as cinco abas atuais na primeira entrega e evoluir um módulo por vez.** A identidade comum deve estar na sequência de perguntas, na hierarquia explícita e na coerência das saídas. As tabelas e figuras podem variar conforme o estudo.

Prioridades:

1. Corrigir afirmações universais sobre independência, replicação e modelos; incorporar as ressalvas já registradas na curadoria.
2. Atualizar o diagnóstico do plano: algumas melhorias já existem e outras têm dependências maiores do que o texto sugere.
3. Consolidar escalas e conceitos de UA, pool, subamostra, origem e revisita.
4. Extrair componentes aos poucos, conservando os contratos e as saídas de cada módulo.
5. Acrescentar variantes somente quando desenho, coleta, ficha e interpretação estiverem definidos juntos.

## 2. O que foi conferido e como ler os estados

A revisão confrontou o plano com arquitetura, código, testes existentes, registros de verificações, capturas e os oito PDFs citados. Os PDFs somam 28 páginas; foram extraídos para consulta e duas páginas foram renderizadas. A inspeção visual focal incluiu impacto, transversal, gradiente e longitudinal, além de uma captura anterior do monitoramento.

**Implementado** significa encontrado no código local. **Evidência anterior** identifica arquivos já presentes, sem representar uma nova execução nesta revisão. **Proposto** é trabalho futuro. **Pendente de validação** não deve ser apresentado como capacidade pronta.

### 2.1 Estado real por módulo

| Módulo | Implementado no checkout | Limite a preservar ou esclarecer |
|---|---|---|
| Transversal | Quatro variantes; UAs e pools por grupo; segundo fator; sítios por categoria; ocasiões próprias; localização opcional; distinção entre UAs novas e repetidas; Excel e Word diretos. | O seletor unificado de composição ainda é proposta. As análises não vêm marcadas automaticamente e `analise_sugerida` fica `NULL`. Não restaurar uma recomendação automática apenas por pertencer ao catálogo. |
| Gradiente | `continuo`, `dois_eixos` e `faixas`; eixo equidistante, geométrico ou livre; tabelas de estações e orientações; distinção textual entre pool e resumo de medidas. | `dois_eixos` gera combinações dos valores dos eixos: o teste atual faz 4 × 3 = 12 estações. Isso difere de cadastrar N estações, cada uma com dois preditores medidos. Campanhas e subamostras ainda não têm a estrutura completa proposta no plano original. |
| Impacto | Cadastro de áreas, sítios e subamostras; calendário por área; quantidades desiguais; migração; IDs estáveis; CI/BA/BACI; Excel e Word diretos. | A função de adicionar área cria **referências**. A interface atual não oferece inclusão de novas áreas impactadas. BACI múltiplo é expansão de contrato e interface, não apenas um preset. `analise_sugerida` fica `NULL`. |
| Longitudinal | Mesmas UAs nas visitas; perdas previstas; relógio comum/individual; ordem com semente; coleta longa; unidades e calendário; desenho próprio; Excel e Word. | Indivíduos identificados dentro da UA acrescentam um nível real de registro. O painel atual não equivale a essa expansão; a sugestão automática continua `NULL`. |
| Monitoramento | Servidor próprio; cinco abas; três desenhos; datas, locais, esforço e índices; fórmulas no Excel; Word próprio. | Frequências atuais: diária, semanal, quinzenal e mensal. Subdiária exige data e hora, fuso e mudança no calendário. Preservar `openxlsx`, fórmulas e as abas `dados`/`metadados`. |

Fontes de implementação: [módulo observacional](../inst/app/modules/mod_planejamento_observacional.R), [variantes](../inst/app/modules/registro_variantes.R), [áreas de impacto](../R/impacto_areas.R), [monitoramento](../inst/app/modules/mod_monitoramento.R) e [ficha](../inst/app/modules/ficha_planejamento.R). A [arquitetura](../ARQUITETURA.md) descreve as passagens entre eles.

### 2.2 Ajustes factuais no plano original

- “Nada foi implementado” vale para a reestruturação proposta, não para os recursos que já existem nos módulos.
- A tabela transversal de escalas é duplicada, mas não difere apenas na última coluna: há diferenças de rótulos e cobertura, incluindo “Outro”. Consolidar exige comparação por campo e preservação dos valores editados.
- O longitudinal já tem tratamento de perdas e o teste atual declara `perda_pct = 0`. O registro anterior de uma expectativa antiga de 24 linhas precisa ser lido como histórico; não basta repeti-lo como falha atual.
- Os desenhos não são todos `ggplot2`: o esquema espacial de áreas de impacto usa SVG. Padronizar a saída visual não exige reescrever esse desenho.
- O monitoramento já entrega Word. Sua migração não deve ser justificada por uma suposta ausência dessa saída.
- A fase 0 original não é neutra: mudar abas, tabelas de saída, armazenamento e quatro módulos ao mesmo tempo altera comportamento observável.

## 3. Correções científicas antes de ampliar a interface

As correções abaixo são recomendações desta revisão. Quando dependem do objetivo concreto do estudo, devem aparecer como perguntas ou limites, não como um selo de adequação científica.

| Afirmação ou proposta original | Redação/decisão recomendada |
|---|---|
| “Todo observacional tem os mesmos três níveis.” | A hierarquia depende da pergunta. Pode haver indivíduo, lote, local, área, sistema e vários níveis internos; subamostragem é opcional. O tempo pode cruzar níveis ou representar novas UAs. |
| “O n do teste é o número de unidades.” | Mostrar quantidades por nível e identificar o nível que replica a comparação. Em modelos hierárquicos ou temporais não anunciar um único “n efetivo” sem método que o sustente. |
| “Distância entre UAs deve ser uma ordem de grandeza maior.” | Tratar como sugestão contextual dos guias. Distância, conectividade, mobilidade, escala da resposta e protocolo precisam de justificativa; metros não certificam independência. |
| “Cada condição precisa de ≥ 3; no gradiente ≥ 6.” | Manter números de exemplos e alertas didáticos como tais. Dimensionamento depende de variabilidade, dependência, precisão/poder, modelo e recursos. Não converter sugestões em critérios universais de aprovação. |
| “Uma condição com um local é pseudorreplicação.” | A falta de replicação limita a inferência pretendida. O erro surge ao tratar medidas dependentes ou níveis internos como réplicas daquela comparação. Um evento específico pode ser estudado com desenho e alcance de conclusão adequados. |
| “Intercalar condições” como regra geral. | Planejar intercalação quando viável e registrar restrições. Condições naturais não são necessariamente alocáveis. Ordem de visita e distribuição espacial resolvem problemas diferentes. |
| Longitudinal = 3–6 tempos; série = T ≥ 48. | Usar esses valores nos exemplos. Distinguir os módulos pela pergunta e pela estrutura da dependência: trajetórias de UAs versus dinâmica de uma série. Não usar um corte numérico como definição. |
| Todas as subamostras são resumidas pela média. | O resumo depende da resposta: média, soma, proporção com denominador, padronização por esforço ou preservação do nível interno. Guardar medidas originais quando o protocolo exigir. |
| “Dois gradientes cruzados” equivale a regressão com dois preditores. | Separar grade planejada de combinações e estações com dois eixos medidos. O primeiro desenho não deve ser gerado por padrão para todo caso de regressão múltipla. |
| “Modelo misto” resolve o desenho. | O modelo pode representar dependências sustentadas pelos dados; não cria replicação ambiental ausente nem remove confundimento por si só. |

O princípio de não inflar a replicação com observações dependentes tem apoio em [Hurlbert (1984)](https://doi.org/10.2307/1942661). A aplicação aos exemplos e à interface nesta tabela é uma interpretação de planejamento, não um dimensionamento validado.

O estudo de um impacto específico com uma área afetada e várias referências é discutido por [Underwood (1994)](https://doi.org/10.2307/1942110). A interpretação continua condicionada às escalas espaciais e temporais do desenho. Essas ressalvas já constam da [revisão local de impacto](../../Curadoria_Literatura_R/Planejamento_01_IMPACTO/Revisao_2026-10-04.md) e da [discussão do longitudinal](../../APOIO/independencia-longitudinal-tanques-rede.md).

### 3.1 Fórmulas dos compêndios: revisar antes de oferecer código

Os compêndios são fontes didáticas para curadoria. Ter uma fórmula impressa não significa que ela esteja pronta para rodar com a planilha produzida pelo painel.

- **BACI clássico:** `y ~ local * periodo + (1 | campanha)` não é uma receita universal para áreas, sítios, visitas e subamostras. Definir identificadores, unidade de resposta, contraste de interesse e dependência antes de exportar uma fórmula executável.
- **BACI múltiplo e CPUE:** o exemplo I3 usa binomial negativa diretamente sobre CPUE. Essa família modela contagens; uma razão ou captura em massa por esforço pode exigir outra formulação. Para contagens, avaliar captura e esforço separadamente, inclusive a pertinência de um offset. Para massa, escolher a distribuição adequada. Esta é uma crítica ao uso automático da fórmula, sustentada pela [documentação de famílias do glmmTMB](https://glmmtmb.github.io/glmmTMB/reference/nbinom2.html), não a seleção de um modelo final.
- **Longitudinal:** um intercepto aleatório por indivíduo não define sozinho a correlação entre visitas. Tempo categórico/contínuo, inclinações, aninhamento e correlação residual devem ser considerados conforme a pergunta e os dados.
- **Abate, manejo e instalação de unidades:** perguntar quem definiu a exposição. Se o pesquisador atribuiu tratamentos, o exemplo pode pertencer ao ramo experimental; o rótulo do compêndio não decide isso.
- **BA pareado:** o pareamento deve ser feito pelo identificador permanente, com tratamento explícito de ausências; a posição da linha não pode decidir o par.
- **Sobrevivência:** registrar numerador e denominador quando disponíveis. Percentual isolado perde informação sobre quantos indivíduos foram acompanhados.

Na primeira entrega, modelos avançados podem aparecer como **orientação a adaptar**, com pressupostos e limite de disponibilidade. Código executável exige cenário de dados, nomes de colunas, pacotes e teste correspondente. “Código no Word” é um produto com manutenção própria.

### 3.2 Fontes de variação e graus de liberdade

A tabela 3 faixas × 3 praias × 4 ocasiões × 3 arrastos tem 108 registros e a decomposição de gl 2 + 6 + 3 + 6 + 18 + 72 = 107. A aritmética pode ser conferida sem validar automaticamente os testes F.

Proposta: oferecer essa tabela primeiro como **exemplo balanceado**, com níveis fixos/aleatórios, revisitas e hipóteses de dependência explícitos. Não estender denominadores de testes F a planos desbalanceados ou incompletos por mera substituição das contagens. O guia distingue ocasiões de praias; “Estação” deve virar “ocasião sazonal” na explicação para não se confundir com estação amostral.

A comparação “180 arrastos versus 108” ilustra a distribuição do esforço no caso do guia. Não constitui demonstração de poder equivalente, economia universal ou validade de qualquer desenho com esses totais.

## 4. Experiência do usuário

### 4.1 Navegação recomendada para a primeira entrega

Manter **Tipo → Definições → Desenho → Tabelas de coleta → Resumo**. Já há revisões recentes e evidências nesses percursos. Usar componentes compartilhados, títulos e ordem de assuntos coerentes, sem exigir o mesmo número de subabas em todos os estudos.

| Etapa | Papel | Melhoria proposta |
|---|---|---|
| Tipo | Escolher desenho e reconhecer sua pergunta. | Fronteiras curtas; exemplo contextualizado; análises possíveis sem seleção automática indevida. |
| Definições | Declarar o plano. | Sequência pergunta → fatores/eixos → hierarquia → respostas → protocolo/calendário. Metodologia e Modelo/cuidados permanecem reconhecíveis nas subabas atuais. |
| Desenho | Conferir a estrutura. | Hierarquia, espaço e tempo quando pertinentes; contagens completas e limites do que foi desenhado. |
| Tabelas de coleta | Conferir o produto de campo. | Subabas acompanham as tabelas efetivamente exportadas. Identificadores e descrições iguais aos do Excel. |
| Resumo | Revisar e exportar. | Pendências, decisões, contagens por nível, minuta copiável e downloads. A minuta vem do mesmo objeto usado pelo Word. |

As seis abas do plano original continuam como **alternativa para um piloto**, não como condição da refatoração. Se adotadas, testar o percurso completo e o espaço disponível. Renomear um rótulo não obriga a mudar seu `value`; mudar a hierarquia de navegação exige conferir também seletores e destinos dos testes.

### 4.2 Composição da UA: três decisões distintas

O segundo seletor original mistura natureza da unidade, composição física e tratamento das medidas. Recomenda-se separar:

1. **O que é a UA?** Indivíduo, lote, embarcação, parcela, lanterna, sítio etc.; com origem e nível ambiental quando pertinentes.
2. **Como a resposta é obtida?** Medida única, mistura física de itens, ou várias medidas separadas dentro da UA.
3. **A mesma unidade/indivíduo será observado de novo?** Sem revisita, revisita da UA com novos indivíduos ou repetição dos mesmos indivíduos marcados.

A interface só abre as perguntas necessárias. Uma lanterna pode conter indivíduos marcados e também estar em um local preparado; essas características não são opções excludentes do mesmo dropdown. Ausência de distância entre indivíduos não significa ausência de dependência por origem.

### 4.3 Exemplos e estados de edição

- **Carregar exemplo** é uma ação explícita. Mostrar o que será substituído se houver edição e aplicar o exemplo inteiro de forma consistente.
- Exemplos devem declarar se são ilustrativos ou adaptações de estudo publicado. “E1”, “I3” e “LC2” são códigos do material didático; não bastam como referência científica.
- Guardar valores ocultos durante a navegação, mas excluí-los das saídas enquanto não forem pertinentes. O impacto já faz isso com referências no BA.
- Quantidade inválida não pode manter desenho ou contagem anterior com aparência de válida.
- Distinguir **pendência de preenchimento**, **limite científico** e **funcionalidade indisponível**. Um arquivo pode ser exportado como minuta com pendências; isso não significa estudo validado.
- Campos “previsto” e “real” precisam de nomes próprios. Uma sugestão de data ou distância não deve aparecer na metodologia como decisão tomada pelo pesquisador.

## 5. Figuras: reaproveitar e tornar verificáveis

A revisão visual encontrou bons pontos de partida. O impacto mostra áreas → sítios → subamostras com IDs; o gradiente distingue posição prevista e medida; o longitudinal reapresenta os mesmos códigos entre visitas; o monitoramento separa série, calendário e visitas por local.

| Figura | Requisito de melhoria | Critério de aceitação |
|---|---|---|
| Desenho fundamental | Gerar a partir da mesma estrutura das tabelas, com o nível da pergunta destacado. | Símbolos são rastreáveis aos IDs da planilha; quantidades omitidas do desenho são informadas. |
| Espaço e distâncias | Distinguir esquema sem escala, eixo quantitativo e mapa com coordenadas. Mostrar somente as dimensões aplicáveis. | Não desenhar separações proporcionais fictícias nem converter um eixo ambiental em mapa. |
| Calendário | Separar ordem de visita, data prevista, data real e revisita. | A semente estabiliza o sorteio; mudar de aba ou baixar arquivos não sorteia novamente. |
| Word e tela | Reutilizar dados, legendas e, quando viável, o mesmo gerador. | Nenhuma figura de planejamento contém respostas ou trajetórias inventadas. |
| Leitura e acesso | Rótulos curtos, contraste, códigos e legenda além da cor; resumo textual equivalente. | Conferência em 75% e 100%, janela estreita, nomes longos e quantidades grandes. |

O SVG espacial do impacto pode continuar SVG, com conversão para o formato que o Word consome quando necessária. O critério é consistência e legibilidade, não a adoção obrigatória de `ggplot2` para toda figura.

Capturas úteis para comparar, sem tratá-las como retrato ao vivo:

- [Impacto: escalas e estrutura por área](../outputs/layout-impacto-areas/escalas-painel-100.png).
- [Transversal: pergunta, fatores, UA e respostas](../outputs/transversal-revisado/02-pergunta-100-1462.png).
- [Gradiente: espaçamento geométrico](../../APOIO/gradiente_infografico_geometrico.png).
- [Longitudinal: unidades que retornam nas visitas](../../APOIO/longitudinal_infografico_revisado.png).
- [Monitoramento: estrutura da série, captura anterior](../outputs/layout-monitoramento-abas/desenho-100.png).

## 6. Arquitetura e contratos

### 6.1 Extração gradual

Preservar as entradas `planejamento_observacional_painel(tipo)`, servidores e namespaces atuais. Extrair primeiro CSS e auxiliares de apresentação já compartilhados. Em seguida, separar geradores puros de tabelas, desenhos e textos e migrar um módulo piloto. Evitar a mudança simultânea dos quatro módulos na fundação.

A casca comum só organiza etapas. Cada módulo descreve quais tabelas e figuras oferece. Um contrato interno pequeno pode conter `validar`, `estrutura`, `tabelas`, `figuras`, `metodologia`, `orientacoes`, `ficha` e `exportacoes`; esses nomes são **proposta**, não funções já existentes. Capacidades opcionais evitam métodos vazios e abas sem conteúdo.

Uma estrutura reativa coerente deve alimentar contagens, tabelas e metodologia. Extrair funções não deve criar outra fonte de verdade em paralelo ao cadastro de impacto. Alterações invalidam as saídas dependentes; geração de tela e download não pode alterar o estado do plano.

### 6.2 Preservação dos três contratos existentes

1. **Planejamento:** conservar os 12 campos superiores da ficha. Novos detalhes de hierarquia podem ser discutidos dentro de `hierarquia`, com leitura compatível de fichas antigas. As escolhas previstas não equivalem a uma passagem automática validada.
2. **Execução de análise:** um catálogo de modelos possíveis não registra uma execução. Não inventar `analise_id` ou `tipo` reconstruível para modelos novos.
3. **Exportação integrada:** Excel e Word locais de planejamento permanecem produtos locais. Não migrá-los silenciosamente para o Projeto R da Comunicação de Resultados.

O campo `n_planejado` merece auditoria: o gradiente já o preenche com quantidades do desenho em certos percursos; isso não deve ser apresentado como cálculo de poder. A separação futura entre contagens declaradas e dimensionamento calculado precisa respeitar os consumidores existentes.

Há uma ficha compartilhada por sessão e mesclagem de partes. Incluir na revisão a mudança de estudo/tipo: n, sorteio e hierarquias anteriores não podem parecer associados ao novo estudo sem correspondência. Uma futura identificação de estudo ou regra de reinício deve ser acordada como mudança do contrato, sem apagar silenciosamente informações do usuário.

### 6.3 Planilhas: sem impor cinco abas fixas

| Família | Estrutura atual a preservar na primeira migração |
|---|---|
| Transversal | `coleta`, `orientacoes`. |
| Gradiente | `coleta`, `estacoes`, `orientacoes`. |
| Longitudinal | `coleta`, `unidades`, `calendario`, `orientacoes`. |
| Impacto | `coleta`, `areas`, `sitios`, `campanhas`, `orientacoes`. |
| Monitoramento | `dados`, `metadados`, incluindo fórmulas de índices. |

Uma camada comum pode receber uma lista nomeada de tabelas e preservar estilos. O monitoramento mantém seu escritor específico enquanto houver fórmulas. `areas` e `sitios` não devem ser comprimidos numa única aba de `unidades` sem decisão de migração.

Dicionário separado é uma melhoria possível; não renomear abas existentes como parte de uma simples extração de código. Definir chaves por estrutura: UA; UA × visita; ou área/sítio × campanha × subamostra. Diferenciar ausente, não aplicável e zero observado.

### 6.4 Word

Reaproveitar um esqueleto editorial, com seções opcionais, e não um gerador que supõe todas as hierarquias. Produto: **minuta de planejamento no futuro**, com pergunta, decisões, estrutura, protocolo, figuras, metodologia, análise a adaptar, limitações, prévia da coleta e fontes efetivamente usadas.

A prévia é limitada; o Excel mantém as linhas completas. Código avançado só entra como executável depois de validado. Dependências e conversão de figuras precisam ser conferidas antes de mover exportadores para `R/`, pois essa pasta participa do carregamento do pacote.

## 7. Evolução por módulo

| Módulo | Próxima entrega recomendada | Expansão posterior |
|---|---|---|
| Transversal, piloto | Consolidar composição e origem; manter as quatro variantes; esclarecer contraste ordenado como opção; revisar linguagem de distância; testar preservação de edições. | Ordem de coleta alternada com restrições declaradas; blocos e contrastes com contrato e exemplos próprios. |
| Gradiente | Separar contínuo/faixas e grade cruzada/duas variáveis medidas; explicitar previsto/medido; consolidar orientações de subamostra e pool. | Regressão com réplicas independentes e falta de ajuste; campanhas e medidas internas; tabela de gl apenas no cenário validado. |
| Impacto | Preservar cadastro e migrações; uniformizar “referência (controle)”; revisar orientações antigas e pressupostos dos presets. | Várias áreas impactadas, BA com UA não espacial, CI com covariável. BACI com gradiente permanece fora desta entrega. |
| Monitoramento | Compartilhar apresentação sem trocar o servidor, as tabelas ou as fórmulas; esclarecer finalidade da série. | Intervenção, forçante e frequência subdiária. Data/hora prevista e real, fuso, volume de registros e falhas precisam de solução conjunta. |
| Longitudinal, último na expansão | Manter UAs repetidas, perdas, sincronia e análises sem sugestão automática; distinguir UA revisitada e indivíduo marcado. | Nível indivíduo dentro da UA, resposta por indivíduo/visita, denominadores de sobrevivência e validação do modelo. |

Sazonalidade, intervenção, alta frequência e forçante podem coexistir. No monitoramento, definir se serão objetivos selecionáveis ou variantes exclusivas antes de criar quatro caminhos separados.

## 8. Organização de planos, fontes, imagens e estados

Não é necessário mover os materiais existentes para produzir clareza. Recomenda-se um índice por assunto, com links e função explícita de cada arquivo.

| Material | Onde está | Papel e melhoria |
|---|---|---|
| Plano original | [versão de origem](PLANO_DELINEAMENTOS_OBSERVACIONAIS.md) | Histórico da proposta; não sobrescrever. |
| Plano de variantes | [decisões de 14/10](PLANO_VARIANTES.md) | Aprovação anterior. Mudanças de ordem, navegação e recomendações nesta v2 continuam propostas. |
| Arquitetura | [mapa vigente](../ARQUITETURA.md) | Contratos e estado factual; atualizar apenas quando houver implementação conferida. |
| Revisão de impacto | [registro de interface](REVISAO_INTERFACE_IMPACTO.md) | Evidências e ressalvas. Revisões mais recentes prevalecem sobre contagens e falhas históricas do próprio texto. |
| Curadoria por módulo | `../../Curadoria_Literatura_R/Planejamento_01_IMPACTO` até `Planejamento_05_LONGITUDINAL` | Guias, roteiros, bibliografias e revisões; vincular cada decisão à fonte pertinente. |
| Compêndios novos | Pasta de aulas, inventariada abaixo | Material didático para revisão; códigos de estudos não são provas de publicação. |
| Capturas e resultados | `../outputs/` e `../../APOIO/` | Evidências de cenários e versões; não são definições normativas da interface. |
| Autoria/licença do software | [LICENSE](../LICENSE), [LICENSE.md](../LICENSE.md) | Registram Evaldo Martins da Silva e licença MIT do projeto. Registrar separadamente a procedência dos PDFs e das imagens externas. |

Na busca focal nas pastas de planejamento e compêndios, não foi identificado arquivo dedicado de copyright/licença desses oito PDFs. Isso registra uma lacuna de metadados; não permite concluir sobre sua autoria ou autorização de redistribuição. Para cada recurso a incorporar, anotar autor, origem, versão, referência e informação disponível de uso. Não copiar todos os PDFs para `APOIO/` só para fazê-los aparecer no índice.

**Estado sugerido para futuras entregas:** proposta → implementado → verificado por testes → conferido visualmente → revisto pelo autor. Cada registro deve informar data, checkout, cenário, arquivo de evidência e limitações. “Aprovado” em um JSON anterior não significa aprovação científica de todas as variantes.

Perfis temporários de navegador e caches encontrados em `outputs/` não precisam entrar no conjunto de evidências. Sua eventual limpeza é tarefa separada; nada foi apagado nesta revisão.

### 8.1 Inventário dos oito guias

Pasta-base: `../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/`.

| Arquivo | Páginas | Uso nesta v2 |
|---|---:|---|
| [Compendio_Delineamentos_Transversais_Pesca_Aquicultura.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamentos_Transversais_Pesca_Aquicultura.pdf) | 3 | Exemplos E1–E6; fatores, UA e alcance de inferência. |
| [Compendio_Delineamentos_Observacionais_Gradiente.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamentos_Observacionais_Gradiente.pdf) | 3 | Exemplos G1–G6; natureza do eixo e famílias de resposta. |
| [Compendio_Delineamentos_Observacionais_Impacto.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamentos_Observacionais_Impacto.pdf) | 2 | Exemplos I1–I6; revisar fórmulas e expansão para BACI múltiplo. |
| [Compendio_Delineamento_Longitudinal_Comparativo.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamento_Longitudinal_Comparativo.pdf) | 2 | LC1–LC4; repetição e identificação dentro da UA. |
| [Compendio_Delineamento_Monitoramento_Series_Temporais.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Compendio_Delineamento_Monitoramento_Series_Temporais.pdf) | 2 | ST1–ST4; objetivos que podem coexistir e calendários. |
| [Distancias_Transversal_Comparativo.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Distancias_Transversal_Comparativo.pdf) | 5 | Níveis espaciais, restrições e ordem de coleta. |
| [Distancias_Amostrais_Estudos_de_Impacto.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Distancias_Amostrais_Estudos_de_Impacto.pdf) | 5 | Distâncias contextuais e níveis de amostragem. |
| [Delineamentos_em_Gradiente.pdf](../../aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Delineamentos_em_Gradiente.pdf) | 6 | Faixas versus contínuo; exemplo de gl e comparação de esforço. |

A referência de Félix e Hackradt (2006) deve ser completada e o artigo primário conferido antes de atribuir a ele todos os detalhes do redesenho didático. Nesta revisão, a tabela de 108 registros foi conferida no guia local, sem homologação independente de todos os seus testes F.

## 9. Sequência de execução e critérios de conclusão

A autorização desta tarefa cobre a revisão e a versão 2 do documento. A implementação futura deve partir de uma decisão concreta sobre o lote escolhido; esta proposta não registra aprovação das novas funcionalidades.

| Lote | Entrega | Concluído quando |
|---|---|---|
| 0 — referência | Inventário, discrepâncias, limites científicos e cenários de regressão. | Autor consegue distinguir recursos prontos, propostos e pendentes; contagens reproduzidas; falhas do ambiente identificadas. |
| 1 — apresentação compartilhada | CSS e componentes comuns, mantendo cinco abas, inputs, IDs e saídas. | Um piloto preserva comportamento, navegação, edições e downloads; nenhum outro módulo muda por consequência. |
| 2 — transversal | Composição, origem e consistência entre desenho, coleta e metodologia. | Casos individual, pool desigual, dois fatores, sítios e UAs novas/repetidas conferidos. |
| 3 — gradiente | Contínuo/faixas e definição dos dois eixos; previsto/medido. | Casos geométrico, livre, faixas e grade mantidos; novo cadastro de dois preditores tem teste próprio se aprovado. |
| 4 — impacto | Ajustes conceituais e presets que cabem no contrato existente. | Migrações, IDs, BA/CI/BACI e campanhas por área preservados. Múltiplos impactos só com expansão expressa. |
| 5 — monitoramento | Reuso visual, seguido das expansões escolhidas. | Fórmulas e índices preservados; datas/horas e volumes validados antes de habilitar subdiária. |
| 6 — longitudinal | Composição e, se aprovado, indivíduos dentro da UA. | Perdas, relógios, códigos permanentes e contagens por nível reproduzidos. |
| 7 — livro | Quadro e texto derivados das decisões implementadas. | Livro descreve o que a Trilha entrega e identifica extensões feitas no R. |

O longitudinal permanece por último entre as expansões, conforme a decisão anterior. Experimentais ficam fora desta v2. A refatoração de um módulo pode ocorrer sem habilitar sua expansão científica.

### 9.1 Verificação exigida por lote de implementação

- Testes do módulo e das passagens de ficha afetadas; preservar os cenários antigos em vez de alterar expectativas para acomodar regressões.
- Contagens calculadas por soma das estruturas reais, inclusive planos desiguais e calendários por área. No impacto, não substituir essa soma por um produto global balanceado.
- Mudança de tipo/variante, navegação, adicionar/remover e ocultar/reexibir conservam os IDs e valores devidos.
- Excel e Word abrem, preservam tabelas, chaves e respostas vazias; metodologia copiada corresponde à do Word.
- Zoom 75%/100%, largura reduzida, nomes longos e desenho truncado com aviso; rolagem local só onde a tabela requer.
- Aprovação didática do autor: distingue unidade, origem, medida interna e revisita; identifica o nível da pergunta e reconhece o que ainda precisa decidir.

Não basta uma mensagem “OK” se o processo termina com erro. Registrar separadamente asserções, código de saída, inspeção de arquivos e conferência visual.

## 10. Validação desta revisão documental

Foram lidos os testes existentes dos cinco módulos e executados os cinco testes focais indicados abaixo. O ambiente R herdava `C.UTF-8`, configuração inválida neste Windows. A execução com `Portuguese_Brazil.utf8` permitiu ler os arquivos do projeto sem alterá-los. Resultados e limitações estão em [evidências desta revisão](../outputs/revisao-plano-observacionais-v2/LEIA-ME.md).

| Teste focal | Resultado desta revisão |
|---|---|
| `test_impacto_areas.R` | Mensagens de sucesso das asserções de hierarquia, migração, IDs e minuta; processo termina com exceção do Windows. |
| `test_observacional_gradiente.R` | Mensagem de sucesso; processo termina com exceção do Windows. |
| `test_observacional_longitudinal.R` | Mensagem de sucesso, incluindo o cenário de 24 linhas com perdas zero; processo termina com exceção do Windows. |
| `test_monitoramento.R` | Mensagem de sucesso de calendário, fórmulas/Excel, ficha e Word; processo termina com exceção do Windows. |
| `test_transversal_saidas.R` | Mensagem de verificação da planilha e do Word; processo termina com exceção do Windows. |

Não se declara suíte verde: os processos apresentam `0xC0000005` (violação de acesso), mesmo nos testes com mensagens de sucesso. A causa dessa exceção não foi diagnosticada nesta revisão. Nenhum teste de navegador foi reexecutado; foram inspecionadas capturas e registros anteriores. Nenhuma tela, cálculo, registro ou exportador foi alterado.

## 11. Decisões para a próxima implementação

| Decisão | Recomendação desta revisão |
|---|---|
| Cinco ou seis abas? | Manter cinco no primeiro lote; avaliar seis em um piloto separado. |
| Como integrar monitoramento? | Compartilhar apresentação e conceitos; conservar servidor e escritor de planilha enquanto forem necessários. |
| Modelos fora da Trilha? | Orientação com limites; código executável só depois de validado com planilha correspondente. |
| Exemplos dos compêndios? | Sim, após curadoria, com procedência e substituição explícita dos campos editados. |
| Distâncias e mínimos de replicação? | Sugestões justificáveis e exemplos, sem garantias automáticas. |
| BACI múltiplo/gradiente? | Múltiplo exige expansão própria; BACI com gradiente permanece adiado. |
| Ordem dos módulos? | Transversal → gradiente → impacto → monitoramento → longitudinal; livro acompanha o que estiver implementado. |
| Primeiro lote de código? | Componentes comuns e piloto transversal, preservando o percurso e as saídas existentes. |
