# Impacto: organização do planejamento — 19/10/2026

A navegação principal permanece Tipo → Definições → Desenho → Tabelas de coleta → Metodologia → Resumo. Definições contém somente Pergunta e locais, Sítios e subamostras e Campanhas e medições. Os valores internos das três abas foram preservados para compatibilidade com atalhos.

## Interface e componentes reaproveitados

O módulo usa obs_planejamento_colunas_ui, o controlador compartilhado de altura e os mesmos controles de cadastro, quantidades, respostas, bancada e exportação. Cada campo tem um único editor. Nomes de locais ficam na primeira subaba; quantidades individuais ficam na segunda. Covariáveis e calendário ficam na terceira, com medições à esquerda e campanhas à direita. Justificativas de escala, consultas de distâncias e fundamentos ficam em Metodologia.

Os cinco PNGs originais foram copiados integralmente da pasta Fig_Variantes_Impacto indicada pelo autor. Tipo permite consultar o panorama ou a figura individual, com ampliação. As fórmulas presentes nas imagens são referências didáticas condicionais; não selecionam nem executam testes. Os exemplos aplicados anteriores continuam acessíveis por link no mesmo painel, sem preencher o formulário. Desenho usa o SVG responsivo do plano canônico, com limites explícitos de representação e quantidades integrais. Desenho e todas as tabelas continuam em largura total.

As respostas começam vazias e conservam nomes e unidades ao mudar sua quantidade. O calendário pode existir sem datas; os campos começam vazios e os registros têm data_prevista vazia. Datas conhecidas são preservadas mesmo quando o outro período ainda não foi datado, e são validadas em relação ao evento. A data do evento integra a ficha e a minuta. CI nunca cria campanhas anteriores. Os calendários mantêm identificadores separados dos locais.

## Tipos e preservação do cadastro

Planos novos começam em BACI simétrico 1 × 1. Cada tipo oferece um botão explícito para aplicar sua configuração inicial: BA com um impacto, CI com um impacto e dois controles, BACI simétrico 1 × 1 e assimétrico 1 × 3. Há atalhos 2 × 2 e 3 × 3. Trocar o tipo conserva as quantidades compatíveis; uma discrepância entre igualdade/desigualdade dos locais oferece a mudança correspondente, sem converter ou apagar dados silenciosamente. Dois controles são permitidos no assimétrico; impactos múltiplos desiguais também.

O cadastro permanente de áreas e sítios, a memória dos locais reduzidos, as quantidades por sítio e o BA alternativo por embarcações foram reaproveitados. Nomes exibidos não redefinem os códigos. As chaves históricas area_id, sitio, campanha e subamostra_id permanecem. A coleta espacial acrescenta local_id, sitio_id, campanha_id, data, status_coleta e motivo_ausencia. local_id corresponde a area_id; sitio_id corresponde ao identificador de sítio escolhido; campanha_id corresponde a campanha. Os identificadores S01… já são únicos no projeto. Para planos novos, as campanhas seguem T01…; o calendário legado A01/D01 continua reconhecido. Um cadastro permanente por período e posição conserva os códigos ao aumentar/reduzir campanhas, trocar para CI e restaurar a ficha; novos códigos não reutilizam os guardados.

Covariáveis são declaradas por nomes separados por vírgula, normalizadas e verificadas contra colisões. Suas colunas, respostas, datas realizadas e motivos permanecem vazios até a coleta. Nenhuma ausência vira zero. A tabela Sítio × campanha é um modelo para resumo posterior: preserva os vínculos e n_sub_previstas, deixando n_sub_utilizadas e resultados vazios. Ela também integra o Excel. A tabela bruta permanece disponível integralmente, com paginação de dez linhas.

A minuta pode ser carregada e editada explicitamente em diálogo. A mesma versão alimenta tela, cópia e Word; um aviso identifica a versão editada e solicita sua revisão após mudanças no plano. Limpar a edição restaura a geração automática. Distâncias e covariáveis opcionais não são pendências obrigatórias.

## Fundamentos conferidos

As orientações distinguem replicação de locais, sítios, subamostras e campanhas, e não apresentam espaçamento ou modelos mistos como solução automática para ausência de replicação. BA descreve mudança temporal; CI não dispõe de linha de base; BACI compara mudanças entre condições. O assimétrico conserva a identidade dos controles.

Referências primárias verificadas:

- Hurlbert (1984), Pseudoreplication and the Design of Ecological Field Experiments. https://doi.org/10.2307/1942661
- Underwood (1994), On Beyond BACI: Sampling Designs that Might Reliably Detect Environmental Disturbances. https://doi.org/10.2307/1942110

## Verificação

- test_impacto_reorganizacao.R: árvore de navegação, unicidade de IDs, quatro tipos, presets, quantidades desiguais, campanhas sem datas, CI sem antes, covariáveis vazias, minuta editável, agregação sem resultados inventados e arquivos Excel/Word reais.
- test_impacto_reorganizacao.cjs: imagens carregadas, três subabas × quatro tipos em 75% e 100%, igualdade de largura e altura das colunas, margem inferior, ausência de erros e transbordamento horizontal, tabelas e desenho, campos inicialmente vazios e persistência de nomes/unidades.
- Regressões existentes: cadastro/migração, quatro variantes, plano editável/BA por embarcações e contrato observacional de impacto.

Logs e capturas ficam em outputs/impacto-reorganizacao e nos arquivos outputs/impacto-*-regressao.log. A conferência visual não constitui validação estatística de um plano individual nem certificação de todas as dimensões possíveis de janela.


## Arquivos desta revisão

- `inst/app/modules/mod_planejamento_observacional.R`: distribuição dos campos, figuras, presets, calendário permanente, covariáveis, tabela por sítio/campanha, minuta e saídas.
- `R/impacto_areas.R`: restauração dos códigos de campanhas e cores do desenho configurável.
- `inst/app/modules/registro_variantes.R`: nomes e descrição dos BACI simétrico e assimétrico.
- `inst/app/www/planejamento-impacto.css`: acabamento do formulário e dos diálogos.
- `inst/app/www/impacto-{quatro,ba,ci,baci,assimetrico}-referencia.png`: cinco originais, copiados sem edição.
- `inst/app/tests/test_impacto_reorganizacao.R` e `.cjs`: novas verificações focais.
- `inst/app/tests/test_impacto_areas.R`, `test_observacional_impacto.R`, `test_impacto_plano_editavel.R`, `test_impacto_quatro_variantes.R`: expectativas atualizadas para as novas regras, preservando os cenários anteriores.
- `ARQUITETURA.md` e este documento: registro da organização atual.

## Resultados finais

As 24 combinações isoladas (três subabas × quatro tipos × 75%/100%) passaram, com duas colunas iguais, margem inferior e sem transbordamento horizontal. As 12 combinações em 75% passaram também dentro da aplicação completa, com sidebar aberta, desenho visível, tabelas, metodologia e Resumo sem erros. Foram verificadas respostas inicialmente vazias, preservação de nomes/unidades ao mudar a quantidade e datas inicialmente vazias.

Registros finais:

- `outputs/impacto-reorganizacao-final.log`: REORGANIZACAO_IMPACTO_OK, incluindo Excel e Word reais, datas parciais e estabilidade dos códigos.
- `outputs/impacto-contrato-final.log`: contrato observacional de impacto aprovado.
- `outputs/impacto-contrato-regressao.log`: cadastro, migração e minuta aprovados.
- `outputs/impacto-quatro-regressao.log`: quatro variantes aprovadas.
- `outputs/impacto-plano-regressao.log`: plano editável e BA de embarcações aprovados.
- `outputs/impacto-interface-test.log`: INTERFACE_OK, 75%/100% isolados.
- `outputs/impacto-completo-concluido.log`: INTERFACE_OK, aplicação completa em 75%.
- `outputs/impacto-reorganizacao/medidas.json` e `outputs/impacto-reorganizacao-completo/medidas.json`: geometria e capturas.

O teste integrado desativou somente a compilação JIT no processo de verificação, para evitar o custo inicial de compilar os módulos de análise; a configuração da aplicação não foi alterada.


### Refinamento do desenho espacial (19/10/2026)

A aba Desenho passa a representar uma árvore como a referência do autor:
local impactado à esquerda, controles a seguir, conexões curvas até os sítios
arredondados e subamostras preenchidas na base. Códigos reais e quantidades
vêm do plano; a síntese declara quantas unidades foram representadas.
A legenda distingue local, sítio, subamostra e campanha. A estrutura temporal
permanece abaixo, com os mesmos identificadores de sítio e o evento entre períodos.
O desenho continua responsivo, em largura total, sem mudar dados ou exportações.
Conferência: SVGs válidos nos quatro tipos e renderização da composição 1 × 3.


### Datas das campanhas na Tidy (19/10/2026)

A data do evento delimita os períodos; ela não determina, isoladamente, as datas
de coleta. Quando as primeiras campanhas não foram datadas, a tela explica a
pendência e a coluna Data prev. mostra A definir, preservando o dado canônico vazio.
O botão Gerar datas pelo evento preenche explicitamente as primeiras campanhas:
a última anterior fica um intervalo antes do evento e a primeira posterior, um
intervalo após. O pesquisador pode editar ambas. As campanhas são geradas em meses
de calendário, respeitando o último dia do mês de destino. Datas parciais continuam
permitidas; data e Data real permanecem vazias até a coleta efetiva.

Verificação: test_impacto_datas_tidy.R reproduz o evento em 2027-01-15 com quatro
campanhas por período e intervalo de dois meses, confere as oito datas na Tidy,
a atualização parcial, CI sem antes, fevereiro normal/bissexto e o Excel.
Resultado: outputs/impacto-datas-tidy.log — DATAS_TIDY_E_EXCEL_OK.


### Fichas de coleta enxutas (19/10/2026)

A tabela prática passa a Condição, Local (I1/C1…), Site, Campanha, Período,
Data prev., Data coleta, Subamostra, respostas/covariáveis e Observações no final.
Os aliases de área/local/site/campanha e a data realizada duplicada saem da ficha.
Status e Motivo são consolidados em Observações, preservando registros existentes.
Esforço só aparece quando Registrar esforço por coleta estiver marcado ou houver
valores já registrados. Sub. ID aparece na coleta apenas quando houver bancada,
para manter o vínculo com suas repetições. BA omite a condição constante e CI,
o período constante. Nenhuma resposta ou linha é descartada; o estado canônico
continua preservando as chaves legadas.

O Cadastro contém um registro por site, o código Local e seu nome completo,
sem aliases ou quantidades técnicas repetidas. O calendário compartilhado tem
uma linha por campanha; calendários com vínculos diferentes mantêm Local.
O resumo por site/campanha conserva as quantidades previstas e utilizadas,
com nomes explícitos. O dicionário e as orientações descrevem os campos efetivos.
As mesmas fichas práticas alimentam Excel e a tabela do Word; a ficha canônica
continua disponível internamente para os contratos existentes.

Verificação: test_impacto_tabelas_enxutas.R cobre os quatro tipos, cadastro,
calendário comum e desigual, agregação, bancada, observações de falhas,
dicionário, Excel e BA por embarcações. Resultado:
outputs/impacto-tabelas-enxutas.log — TABELAS_ENXUTAS_OK.
