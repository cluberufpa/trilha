# Projeto R com várias análises

Decisões da sessão 21 (27 e 28/12/2026). O projeto com duas ou mais análises sai
escrito em ClaRa, como o de uma, e os moldes antigos saíram da Trilha. O código está em
`inst/app/modules/exportacao_varias.R`.

## 1. A forma

Um roteiro (`R/analise.R`) e um relatório (`relatorios/relatorio.qmd`), como no projeto de
uma análise.

- **No roteiro:** 1, preparar o ambiente; 2, ler a planilha; 3, preparar as bases; depois,
  uma seção por análise, na ordem da tela; por último, registrar o ambiente.
- **Escreve-se uma vez só:** pacotes, importação, receita das bases, versões, a lista de
  instalação e as referências. Um comentário que já apareceu também não se repete.
- **Quatro análises ainda se leem bem:** cerca de 460 linhas, contra 170 a 200 de uma só. O
  começo do arquivo traz a lista das seções, e depois das três primeiras cada análise roda
  sem as outras.
- **O que fica fora do relatório continua no roteiro.** A caixa "Incluir no relatório" decide
  só o Word. As caixas que escolhiam tabela, figura e texto de cada análise saíram da tela:
  o relatório sai completo, e o que não couber se apaga no RStudio.

## 2. As bases

- A planilha entra uma vez. A base compartilhada nasce uma vez, e cada derivada nasce dela,
  num salto, com o nome que o aluno deu.
- Cada base tem o seu carimbo (o número de linhas) e um `stopifnot()`. O carimbo com médias e
  contagens fica na seção de cada análise.
- Quando duas análises precisam do mesmo grupo em ordens ou tipos diferentes, a segunda ganha
  a sua cópia, `base_<análise>`.
- **Duas planilhas:** a Trilha importa uma por vez. Só há uma segunda quando o aluno digita uma
  tabela na tela (qui-quadrado, proporções). Ela vai para `dados/tabela_<análise>.xlsx`.
- Antes de gravar, a Trilha roda a receita e compara cada base com a da tela. Se alguma não
  sair igual, a exportação para e diz qual.

## 3. Os nomes

`resultado`, `textos`, `efeito`, `casas` e os gráficos ganham no fim o nome da resposta:
`resultado_massa`, `textos_massa`. Se a mesma resposta aparece em duas análises, entra a
análise (`resultado_massa_anova`, `resultado_massa_t`); se ainda houver empate, os grupos;
por último, um número. Nenhum desses nomes é usado por dentro da ClaRa.

## 4. O Word

- Um título por análise dentro de Material e métodos, Resultados e Discussão. "Resultados"
  aparece uma vez.
- Tabelas e figuras seguem uma numeração só. Os rótulos de chunk levam o nome da análise. Se
  duas legendas saírem iguais, cada uma ganha o título da sua análise.
- Introdução, Conclusão, Disponibilidade e Referências, uma vez; na Conclusão, cada síntese abre com o
  nome da sua análise.

- Um parágrafo igual ao de outra análise não se repete, nem as frases que citam o R e o ggplot2.

## 5. Sem um segundo jogo de moldes

Cada análise é gerada pela sua rota de sempre, e o montador recorta e junta as seções. Assim,
melhorar uma análise melhora também o projeto com várias. A prova de que nada mudou no
projeto de uma análise: 123 projetos gerados antes e depois são iguais byte a byte, salvo a
correção de "distribuiem" para "distribuem" em dois comentários.

O gráfico de linhas e os retratos da exploração não têm função na ClaRa. Saem em R comum, com
o código à vista, em `exportacao_r_comum.R`.

## 6. Análises registradas numa versão antiga

A Comunicação diz qual é e pede para executá-la de novo; não converte. Converter exigiria
adivinhar escolhas que a tela antiga não fazia, como o teste ou a família, e o aluno
assinaria uma decisão que não tomou. Executar de novo é um clique.

## 7. O que saiu, e quem usava

| Saiu | Quem ainda usava |
|---|---|
| moldes `anova_um_fator/`, `teste_t_uma_amostra/`, `teste_t_pareado/`, `regressao_linear/` | o exportador antigo; `regressao_linear/` emprestava o `apa.csl`, que agora fica em `templates/` |
| `funcoes.R`, `funcoes_anova.R`, `ocean.scss`, `abnt.csl`, `verificar_reprodutibilidade.R` | só esses moldes |
| 56 funções do exportador antigo e de `mod_anova.R` | no aplicativo, ninguém; só testes, que foram ajustados |
| testes `t_degraus_molde`, `anova_codigo_didatico`, `regressao_roteiro`, `caderno_completo_duas_analises`, `relatorio_rds`, e os geradores `gerar_projetos_validacao.R` e `gerar_milho_revisado.R` | testavam só o que saiu |

**Ficam no pacote `trilha_executar()` e as funções `trilha_*()`.** Os projetos exportados antes
chamam essas funções quando o aluno os roda de novo. Os testes continuam a conferi-las.

## 8. O EAPADados

A Trilha usava o pacote só como fonte de dados, e quase só nos testes. Trocas:

| No EAPADados | Agora |
|---|---|
| `isoproteica_bagre` | `bagre_racao_isoproteica` (os mesmos números) |
| `artemia`, 14 linhas | `artemia_racao`, 20 linhas |
| `morfometria_barbo`, `abalone_adultos`, `pinguins` | os de mesmo nome na ClaRa |
| `salvelino`, lido do CSV | `salvelino_formalina_remocao` |
| `walleye_erie` e `chinook_digestao`, na logística | `pinguins`: o sexo dos adélias pela massa |

O instalador não baixa mais o EAPADados. Quem já o tem continua com ele, e o pacote segue no
GitHub, sem mudança.

Projetos exportados há mais tempo ainda chamam `library(EAPADados)`. Num computador novo, eles pedem o
pacote, e o README ou o próprio script traz a linha que o instala do GitHub.

## O que os testes conferem

`tests/casos_varias_analises.R` traz sete projetos, gerados, rodados numa sessão limpa e
renderizados pelo `test_clara_projeto_render.R`: ANOVA e teste t em pinguins; regressão e
correlação em duas bases; descritiva, proporções, doses e PCA; duas ANOVAs com respostas
diferentes; receita com moda e datas, mais uma base resumida; tabela digitada; e gráfico de
linhas com exploração. Os números de cada análise são comparados com os do projeto dela
sozinha. O sorteio com semente numa base derivada é conferido em
`test_descrevendo_exportacao.R`.
