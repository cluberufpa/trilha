# Subamostras e avaliações no tempo — Prompt 3

Implementação nas seis páginas experimentais de tipo fixo: DIC, DBC, DQL espacial,
fatorial em DIC, fatorial em DBC e parcelas subdivididas.

## Comportamento

- Uma linha acima de Semente/Gerar Croqui contém Observações por UE (1–30) e
  Avaliações no tempo (1–12). Unidade observada e Rótulos aparecem conforme a opção.
  Rótulos vazios usam Avaliação 1…t; quantidade incorreta ou nomes repetidos geram
  aviso e os rótulos automáticos.
- O sorteio confirmado continua em `df`. `coleta_espacial` mantém uma linha por UE;
  `observacoes` descreve as medições e `coleta_planejada` expande somente a coleta.
  As posições e a associação entre UE e tratamento não dependem de k ou t.
- Até oito observações aparecem como pontos; acima disso, três pontos e ×k.
  O tratamento fica acima do centro do símbolo. A legenda identifica o ponto;
  a caixa explicativa informa UEs por tratamento e a quantidade de observações.
  O selo temporal tem reticências e tooltip com todos os rótulos.
- A ficha ordena avaliação, UE na ordem física e observação. Avaliação só aparece
  com t > 1; a coluna da unidade observada, numerada 1…k, só com k > 1.
  Respostas continuam vazias. Um seletor filtra apenas a tabela da tela.
- Com t > 1, o XLSX contém exatamente t + 1 abas: avaliações e Todas. Os nomes
  respeitam as restrições do Excel; os dados preservam os rótulos completos.
  Delineamento, disposição, semente confirmada, k, unidade e avaliações compõem
  o cabeçalho da tela e o cabeçalho de impressão das abas. Este último é limitado
  a 240 caracteres; os rótulos completos continuam na coluna Avaliação.
  A primeira linha de cada tabela permanece sendo seu cabeçalho tidy.
- O Projeto R leva a mesma coleta CSV/XLSX, o dicionário separado e a ficha RDS/CSV
  com subamostra e eixo temporal. Com t = 1, as abas anteriores continuam disponíveis.
  Os controles antigos de expansão deixam de atuar quando as opções do croqui estão
  ativas, evitando multiplicação dupla dos registros.
- Metodologia da tela e do Word compartilham os parágrafos condicionais sobre
  médias por UE/modelo misto e medidas repetidas. Dois verbetes condicionais
  explicam peixes/tanques e biometrias. Parcelas subdivididas preservam as parcelas
  como réplicas do fator principal e os dois níveis de casualização.
- O DQL reversível oculta e ignora estas opções; cada período já representa uma
  avaliação temporal. Com k = t = 1, não há pontos, selo ou parágrafos adicionais.

## Arquivos

| Arquivo | Alteração |
|---|---|
| `inst/app/modules/observacoes_experimentais.R` | Validação, expansão, resumo, abas e cabeçalho XLSX |
| `inst/app/modules/mod_experimental_design.R` | Controles, plano apresentado, avisos, selo, conceitos e cabeçalho |
| `inst/app/modules/disposicao_unidades.R` | Pontos e selo ×k nas UEs; legenda compartilhada |
| `inst/app/modules/mod_planejamento_variaveis.R` | Ficha longa, filtro, hierarquia, exportações e prevenção de expansão dupla |
| `inst/app/modules/metodologia_dic.R` | Mensuração e análise condicionais na tela e no Word |
| `inst/app/www/experimental-disposicao.css` | Linha compacta e apresentação dos novos elementos |
| `inst/app/tests/test_subamostras_tempo.R` | Critérios funcionais e leitura dos arquivos exportados |
| `inst/app/tests/test_subamostras_tempo.cjs` | Aplicação completa, resoluções, disposições, downloads e abas de apoio |

## Conferência

Os testes R cobrem os seis delineamentos, k = t = 1, tempo sem subamostras,
limites, rótulos inválidos, nomes reservados no Excel, preservação de sorteio/RNG/
geometria, hierarquia de parcelas, células de resposta vazias e Word lido novamente.
No DBC com semente 42, A/B/C e quatro blocos: k = 5 produz 60 registros;
k = 5 e t = 3 produzem 180 registros e quatro abas Excel.

Também foram executadas as regressões `test_experimentais_padrao.R`,
`test_dic_respostas.R`, `test_ligacao_disposicoes.R` e
`test_ligacao_metodologia.R`. Todas alcançaram suas mensagens de sucesso.
O ambiente R local ainda encerra com código diferente de zero depois de concluir
as assertivas, comportamento já observado nas etapas anteriores. A avaliação da
interface é registrada separadamente, com código de saída próprio.

As capturas e arquivos de exemplo ficam em `outputs/subamostras-tempo/`.

A aplicação completa foi conferida em 1536 × 864 e 1920 × 1080, zoom 100%:
110 medições nos seis delineamentos, nas disposições compatíveis e com k = 1, 5,
8, 12 e 30. Resultado: nenhuma sobra vertical/horizontal, nenhum painel com
rolagem interna e nenhuma fonte de controle abaixo de 12 px; navegador com saída 0.
Após reduzir os intervalos entre rótulos e campos no fatorial em DBC, seus casos
foram repetidos e as medidas atualizadas no relatório conjunto. O banner superior
permanece aberto. A galeria é `outputs/subamostras-tempo/index.html`; métricas e
saídas estão em `interface-medidas.json` e `verificacao.json`.
