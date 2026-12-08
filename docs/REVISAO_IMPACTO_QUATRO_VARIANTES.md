# Avaliação de impacto — quatro variantes (18/10/2026)

## Implementação

BACI, BACI assimétrico, Antes–depois (BA) e Controle–impacto (CI) usam o cadastro canônico de áreas, sítios e vínculos de campanha. Os códigos e os valores anteriores são conservados ao alternar variantes. BA oculta referências; CI exclui campanhas anteriores e durante. O assimétrico exige um impacto e pelo menos dois controles; o editor permanece disponível para corrigir um cadastro incompatível.

A aba Tipo oferece os oito SVGs separados, com esquema geral, exemplo aplicado e ampliação. Foram preservados os originais externos; as cópias do app recebem correções textuais. As quantidades ilustrativas não alimentam os campos. BACI aceita adicionar e remover locais impactados; o último impacto é preservado. Desbalanceamento entre áreas e vínculos distintos de campanhas continuam sendo representados pelo plano canônico.

Plano de Coletas e Medições reúne respostas e procedimentos à esquerda, operação e calendário à direita. Foram acrescentados evento/empreendimento, unidade acompanhada e revisita, agregação, bancada, justificativa espacial, falhas e campanhas durante opcionais. A ficha conserva esses campos; a mesma minuta alimenta a tela e o Word. Excel recebe tabela separada de réplicas analíticas vinculadas por subamostra_id, sem multiplicar registros de campo. Os totais distinguem locais por condição, sítios, campanhas, registros de campo e bancada. Não há motor novo de análise; analise_sugerida continua NULL e as opções começam desmarcadas.

Desenho e Tabelas conservam largura total. Os demais painéis usam o controlador compartilhado; conteúdo essencial extenso continua na página com aviso explícito, sem cortes.

## Revisão dos materiais

Lidos os dois PDFs e os textos dos oito SVGs. Retiradas fórmulas genéricas que ignoravam a estimabilidade e modelos apresentados como implementação automática de Underwood. O contraste BACI vem acompanhado de incerteza, dependência e limites causais. Trechos de uma obra não são automaticamente eventos independentes. BA conserva campanhas e observações, sem impor médias; pareamento e condições do teste t são explícitos. CI distingue peixe observacional de rio como replicação entre condições; ANCOVA é opcional.

Gráficos desenhados são identificados como ilustrações; sair de uma faixa não é teste formal. Distâncias da tabela são consulta contextual, não mínimos ou validações; trocar o grupo não sobrescreve campos. Não se exige proporção de dez vezes. Referências devem estar fora da influência e ser comparáveis; montante não é automaticamente controle de barragem. Para contagens pode caber offset do esforço; CPUE contínua não recebe binomial negativa automaticamente.

Fontes primárias complementares: [Underwood, 1994](https://esajournals.onlinelibrary.wiley.com/doi/10.2307/1942110), [EPA — delineamento de estudos](https://www.epa.gov/sites/production/files/documents/wetlands_4studydesign.pdf).

## Arquivos

- R/impacto_areas.R: cadastro de impactos múltiplos, remoção preservando o último impacto.
- R/escalas_amostrais.R: ressalva contextual de distâncias.
- inst/app/modules/registro_variantes.R: catálogo das quatro variantes.
- inst/app/modules/mod_planejamento_observacional.R: interface, validações, campos, ficha, contagens e exportações.
- inst/app/www/impacto_*.svg: oito cópias revisadas.
- inst/app/tests/test_impacto_quatro_variantes.R: fluxo, estrutura, bancada, campanhas durante e exportações.
- inst/app/tests/test_observacional_impacto.R: expectativas atualizadas de rótulos, análises desmarcadas e tópicos da minuta.

## Verificações e limites

O teste novo verifica as quatro variantes, oito XMLs SVG válidos, ausência de IDs duplicados, totais coerentes com a coleta, códigos permanentes, alternância BA/CI, cadastro de impacto múltiplo, rejeição de assimetria inválida, campanhas durante e réplicas analíticas. Gerou Excel e quatro Word em outputs/impacto-quatro-variantes. As assertivas chegaram à mensagem OK; o processo R desta máquina pode encerrar com código 1 após a mensagem de conclusão, como já observado em outros fluxos do repositório.

Inspeção no Chrome a 100%: Tipo, exemplos de ostras, caixas isotérmicas, mercúrio e dragagem; Definições e Plano de Coletas e Medições; navegação Desenho, Tabelas e Resumo. Confirmados carregamento, troca de figura, contagens separadas e painéis de altura igual. A verificação a 75% permanece pendente: os atalhos da ferramenta não alteraram devicePixelRatio (permaneceu 1). Não certificada uma varredura visual completa de todas as combinações de variantes e subabas. Os Word foram gerados, mas não tiveram paginação inspecionada visualmente.

O calendário mensal regular e os vínculos por área continuam usando o contrato existente; o editor de vínculos irregulares por área não foi ampliado. A quantidade de observações permanece definida por área, podendo diferir entre áreas; não há novo editor de quantidades por sítio/campanha. Bancada usa uma quantidade comum por observação e tabela separada para conservar valores originais. No BA, os códigos existentes de sítios podem representar unidades acompanhadas descritas pelo pesquisador; não há cadastro adicional específico de embarcações.

Atualização posterior: a construção editável, as diferenças por sítio e o BA de
embarcações substituem as limitações anteriores de quantidade uniforme por local.
Consultar `REVISAO_IMPACTO_PLANO_EDITAVEL.md`.
