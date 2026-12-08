# Metodologia dinâmica — Prompt 4

A aba Metodologia das seis páginas experimentais tem as subabas Texto do método
e Modelo e hipóteses. A revisão posterior concentra o Word na Ficha de campo. Os valores internos
relato/modelo e os quatro downloads anteriores permanecem. A rota legada continua usando a API de metodologia anterior.

## Textos e configuração

A função `metodologia_experimental_conteudo()` monta cinco seções a partir da
configuração: delineamento, unidades/disposição, casualização, variáveis e análise.
Os pares futuro/passado ficam juntos nos módulos de frase. As partes vindas da
configuração recebem destaque somente na tela; o Word usa texto limpo.
A aba Texto do método tem ficha-resumo e cinco seções para leitura, sem controles
de tempo verbal, cópia ou download. O planejamento usa o futuro. A função de
frases conserva as duas versões internamente para compatibilidade.

A exportação fica em Ficha de campo → Relatório Word (.docx). O relatório tem
a seção Metodologia com as mesmas cinco seções da tela, seguida de modelo,
quadro, hipóteses e pressupostos conforme o tipo de resposta. Os quatro downloads
da ficha mantêm seus IDs. A exportação continua nativa em R, com officer.

O resultado confirmado continua em `df`. A camada apresentada acrescenta
`config_metodo` e `metodo_pendente`: editar fator, níveis, quantidade ou semente
atualiza o texto do projeto sem executar novo sorteio. A ficha-resumo informa
Croqui por confirmar se esses campos diferirem do desenho confirmado. A ficha
de coleta e sua semente continuam ligadas ao último sorteio; Gerar Croqui confirma
a nova configuração. Disposição, respostas, unidades, subamostras e avaliações
alimentam as mesmas seções reativas.

Em Variáveis do experimento, cada fator tem a opção de níveis quantitativos e
uma unidade opcional. Valores não numéricos ou repetidos desmarcam a opção com
aviso. Cada resposta tem artigo automático a/o e edição manual; o cadastro
preserva a correção ao renomear, reordenar, remover ou restaurar respostas.
A unidade física permanece editável quando há subamostras.

As opções anteriores de ocasiões e subunidades continuam sendo respeitadas quando
os campos do croqui estão em 1 × 1. Os textos de outras escalas de resposta
mantêm orientações por família, sem prometer ANOVA para variáveis categóricas ou
Poisson para médias de códigos. Planos sem GL residuais positivos não prometem
o teste F usual. Nenhum modelo é ajustado e nenhum resultado é simulado.

## Modelos, hipóteses e GL

O quadro balanceado calcula apenas GL. SQ, QM e F ficam com pontos discretos.
A soma das fontes independentes é verificada automaticamente contra o Total.
As linhas recuadas de regressão repartem o GL do fator; não são somadas uma
segunda vez. As hipóteses concordam com o artigo da resposta e usam os fatores
reais. Acima de três pares, há seleção de fonte; as variáveis têm seletores
próprios. Seus controles só são reconstruídos quando as opções mudam, preservando
a escolha durante alterações na quantidade de observações.

Subamostras acrescentam o erro de amostragem, sem inflar a replicação experimental.
Tempo acrescenta seus efeitos e interações. Em parcelas subdivididas, a média é
identificada por subparcela e os dois erros permanecem explícitos: parcelas para
A, subparcelas para B e A × B. Com parcelas e tempo juntos, o quadro é omitido e
aparece a nota de esquema mais complexo, conforme solicitado. O gerador atual de
parcelas permanece em DBC; a função do quadro também cobre a referência em DIC,
sem criar um novo sorteio ou seletor.

## Arquivos

| Arquivo | Responsabilidade |
|---|---|
| `inst/app/modules/metodologia_experimental.R` | Contexto, cinco módulos de frase, tempos, GL, hipóteses, apresentação e Word |
| `inst/app/modules/mod_planejamento_variaveis.R` | Artigos, fatores quantitativos, seletores estáveis e as duas subabas |
| `inst/app/modules/mod_experimental_design.R` | Configuração corrente separada do sorteio confirmado |
| `inst/app/modules/metodologia_dic.R` | API anterior e delegação da exportação do conteúdo novo |
| `inst/app/www/metodologia-experimental.css` | Ficha-resumo, seções uniformes, duas colunas e quadros compactos |
| `inst/app/www/metodologia-experimental.js` | Rotina anterior de cópia; não é carregada na interface atual |
| `inst/app/tests/test_metodologia_dinamica.R` | GL, concordância, tempos, Word, cadastro e sorteio |
| `inst/app/tests/test_metodologia_dinamica.cjs` | Aplicação completa, resoluções, leitura e relatório Word na ficha |

As regressões de respostas do DIC, experimentais padronizados e subamostras
acompanham as cinco seções novas; as verificações de dados, identificadores,
metadados e casualização foram preservadas. Os testes das disposições e da
API anterior também continuam sendo executados.

## Revisão e evidências

`outputs/metodologia-dinamica/index.html` reúne os seis textos completos dos
critérios 1, 4 e 6, com seletor de caso/tempo, Word, prévia PDF e capturas da IDE.
`casos-1-4-6.md` contém as 30 seções em texto limpo. Os seis Word foram lidos de
volta e renderizados no Word instalado, com uma página cada.

O teste R verifica 1.152 combinações de parâmetros, além dos GL exatos dos
critérios, proteção de replicação, artigos automáticos/manuais e ausência de
mudança no sorteio. Na combinação parcelas × tempo, verifica a ausência do quadro.
O ambiente local continua encerrando o processo R com código 1 depois dos
marcadores de sucesso; a saída do navegador é registrada separadamente.

Referências de conferência: o [NIST explica o modelo aditivo e os fatores de
controle do quadrado latino](https://www.itl.nist.gov/div898/handbook/pri/section3/pri3321.htm);
as notas da Penn State discutem [unidades experimentais e pseudorrepetição](https://online.stat.psu.edu/stat502/Lesson07)
e [medidas repetidas como estrutura de parcelas subdivididas](https://online.stat.psu.edu/stat505/Lesson09).

## Resultado da conferência da interface

O navegador terminou com código 0: 16 cenários × duas subabas × duas resoluções
(1536 × 864 e 1920 × 1080), totalizando 64 medições. Não houve rolagem da página,
rolagem interna, excesso horizontal, erros JavaScript ou fontes abaixo de 12 px.
A menor margem entre o painel e o fim da tela foi de 41 px. Foram incluídos o
fatorial com os dois fatores quantitativos, subamostras e tempo, o esquema de
parcelas com tempo, respostas de contagem e as opções anteriores de ocasiões.

A cópia integral dos casos 1, 4 e 6 foi comparada literalmente com o texto de R,
normalizando apenas as quebras de linha. A cópia individual e os seis downloads
Word também foram exercitados. Os controles quantitativos são mantidos quando
nomes, níveis e camadas mudam; somente a alteração no número de fatores recria
os controles. Um teste cobre os dois fatores marcados após atualizar as camadas.

A página de revisão foi verificada separadamente e terminou com código 0, com
seis textos, 30 seções e links Word/PDF acessíveis. Os resultados consolidados
estão em `outputs/metodologia-dinamica/verificacao.json`; as 64 medições, em
`interface-medidas.json`. A ressalva do encerramento de R permanece registrada: as
asserções emitiram OK, mas a saída do processo foi 1 neste ambiente.

## Word concentrado na Ficha de campo

A revisão posterior remove a barra Projeto/Relatório, Copiar tudo, os botões de
cópia por seção e o download separado da Metodologia. O endpoint novo de método
separado foi retirado; os quatro endpoints originais da ficha continuam.
O único Word da interface é Ficha de campo → Relatório Word (.docx), com seção
Metodologia e os cinco textos completos, seguida do modelo e das hipóteses.
Os títulos ficam com os parágrafos seguintes; H₀ e H₁ permanecem juntos.

O navegador terminou com código 0 em sete cenários: os seis delineamentos e
o DBC com subamostras. Foram 28 medições das duas subabas e das duas resoluções,
sem rolagem ou fontes de interface abaixo de 12 px, com ausência dos controles
retirados e os quatro downloads na ficha. Os sete arquivos Word foram baixados
pelo botão da ficha e lidos de volta: as cinco seções correspondem literalmente
aos textos da tela, sem marcas de destaque ou HTML. O relatório DBC foi
renderizado no Word instalado e suas duas páginas foram inspecionadas.

As verificações R emitiram OK para 1.152 combinações de GL e para as regressões
de respostas/conteúdo. O encerramento de R com código 1 após OK permanece como
ressalva do ambiente. Evidências atuais: `outputs/metodologia-na-ficha/`.
