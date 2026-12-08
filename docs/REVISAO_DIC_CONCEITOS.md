# Conceitos de apoio específicos do DIC

Revisão de 30/10/2026, conforme a orientação do autor.

A aba de valor interno `conceitos_apoio` do DIC usa `conceitos_dic_ui()`, em
`inst/app/modules/conceitos_dic.R`. O conteúdo genérico permanece em
`conceitos_planejamento.R` para os outros delineamentos. A navegação mantém
as duas colunas de `navset_pill_list`, com larguras 4/8: tópicos à esquerda
e explicações à direita. Em telas estreitas, elas se empilham.

## Conteúdo

1. O que é o DIC e quando usar.
2. Fator, níveis, tratamentos e referência.
3. Unidade experimental, independência e pseudorrepetição.
4. Repetições e justificativa do tamanho amostral.
5. Casualização, semente e distinção de amostragem.
6. Ambiente, padronização e limites do sorteio livre.
7. Leitura do croqui: posições não são blocos.
8. Respostas, protocolo e planilha de coleta.
9. Subamostras e medições no tempo.
10. Modelo de um fator, ANOVA e pressupostos.
11. Perdas, documentação e coleta responsável.

Cada tópico contém uma chamada, três pontos explicativos, um esquema com
legenda, um exemplo em pesca e aquicultura, um ponto de atenção e uma orientação
ligada às abas do planejamento. Links de aprofundamento aparecem no rodapé.
Ícones da família já usada pela aplicação e SVGs nativos ilustram os conceitos,
sem dependências remotas de imagens. Estilos em `www/conceitos-dic.css`, restritos
à raiz `.dic-apoio`.

O exemplo recorrente de três rações com quatro tanques por ração é didático:
não lê os valores do formulário e não representa o sorteio atual. O material
não possui controles de planejamento, não ajusta modelos e não preenche dados.
As contagens distinguem doze UEs de sessenta peixes subamostrados. Medidas no
tempo não aumentam o número de UEs. O conteúdo não define o DIC como
necessariamente unifatorial: essa é a apresentação da tela atual. A escolha de
ANOVA é condicional à resposta e à estrutura do estudo.

## Fontes consultadas

- [NIST — completely randomized designs](https://www.itl.nist.gov/div898/handbook/pri/section3/pri331.htm).
- [JMP — conceitos de planejamento experimental](https://www.jmp.com/en/statistics-knowledge-portal/design-of-experiments/key-design-of-experiments-concepts).
- [ARRIVE — unidade experimental](https://arriveguidelines.org/arrive-guidelines/study-design/1b/explanation).
- [NC3Rs EDA — grupos e tamanho amostral](https://eda.nc3rs.org.uk/experimental-design-group).
- [Penn State — casualização](https://online.stat.psu.edu/stat502/Lesson07).
- [NC3Rs — elementos de um experimento bem planejado](https://nc3rs.org.uk/3rs-resources/key-elements-well-designed-experiment).
- [ARRIVE — medidas de resultado](https://arriveguidelines.org/arrive-guidelines/outcome-measures/6a/explanation).
- [NIST — modelo de ANOVA](https://www.itl.nist.gov/div898/handbook/ppc/section2/ppc231.htm) e [pressupostos](https://itl.nist.gov/div898/handbook/pri/section2/pri245.htm).
- [NC3Rs EDA — inclusão e exclusão](https://eda.nc3rs.org.uk/experimental-design-inclusion-exclusion) e [3Rs](https://nc3rs.org.uk/who-we-are/3rs).

## Conferência

`inst/app/tests/test_dic_conceitos.cjs` percorreu os onze tópicos na prévia real
e na aplicação completa (`--full-app`), em Chrome. Conferiu títulos, bullets,
figuras, legendas, ausência de controles e erros Shiny/JavaScript, altura
natural e ausência de transbordamento horizontal. Verificou doze tanques com
quatro unidades de cada tratamento na ilustração, os doze espaços no esquema
de croqui e a preservação do nome do fator, semente e imagem do sorteio.

Conferência em 1573 × 950 e redimensionamentos para 1100 × 850 e 700 × 900:
duas colunas no desktop e empilhamento na janela estreita. O DBC conservou os
nove conceitos genéricos. As asserções de geração HTML também concluíram;
o R apresentou saída não zero ao encerrar, sem diagnóstico posterior.
Capturas e medidas em `outputs/dic-conceitos/` e `completa/`.

Uma revisão textual posterior explicitou a normalidade aproximada dos erros,
a variância constante e a leitura dos índices da equação. A sintaxe e a geração
HTML dessa versão foram conferidas. Zoom nativo do navegador não foi testado.
