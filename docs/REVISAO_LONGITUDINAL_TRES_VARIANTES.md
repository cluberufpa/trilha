# Longitudinal comparativo — três variantes (18/10/2026)

## Organização e contratos

O módulo mantém Tipo, Definições, Desenho, Tabelas de coleta e Resumo. As subabas
de Definições são Grupos e Quantidades, Momentos e unidade, Plano de Coletas e
Medições, Metodologia e Modelo e cuidados. O controlador compartilhado conserva
duas colunas iguais; Desenho e todas as tabelas permanecem em largura total.

`modules/longitudinal_plano.R` concentra as três variantes (Um fator, Sítios
identificados, Entrada escalonada), cadastro, validação, calendário e desenho.
`mod_planejamento_observacional.R` conecta esses objetos aos campos, ficha,
resumo, orientações, Excel e Word. O estilo novo é restrito ao longitudinal em
`www/planejamento-longitudinal.css`. Não há novo motor de análise estatística.

A ficha mantém tipo `longitudinal`, eixos de grupos e tempo, unidade e repetição
temporal; acrescenta variante, cadastro, sítios, cronogramas, protocolo e totais.
`analise_sugerida` permanece NULL. As quatro planilhas do Excel continuam sendo
coleta, unidades, calendario e orientacoes. Códigos agora são textos únicos em
todo o estudo, substituindo a identificação numérica local antiga.

## Cadastro e calendário

UAs podem ter quantidades diferentes por grupo. Para sítios, cada linha informa
número da categoria, nome do sítio e sua quantidade de UAs. O campo vazio tem
dois sítios ilustrativos por categoria, com aviso explícito para edição.

O diálogo Cadastro permite identificador próprio, entrada, coorte, tempos e
datas previstos por UA. Campos vazios herdam os padrões. Códigos inativos por
troca de variante ficam guardados e não entram no plano ativo. Os nomes próprios
precisam ser únicos no estudo. Alterar a identidade física de uma UA exige novo
código; não se deve reutilizar um código antigo para outro organismo ou lote.

O calendário soma as ocasiões de cada UA, sem presumir produto equilibrado.
Datas previstas substituem intervalos nominais no cálculo dos dias previstos.
O diálogo Datas realizadas calcula data realizada menos entrada da própria UA,
preservando a previsão. Assim, duas medições no mesmo mês podem ter tempos
decorridos distintos. Nomes de ocasiões sem datas não recebem dias inventados.

Subamostras têm contagem e protocolo (novas, persistentes ou analíticas), sem
aumentar o número de UAs. A planilha principal representa respostas por UA e
ocasião; não é uma base individual de subamostras. Se forem analisadas
individualmente, será preciso organizar seus identificadores e níveis observados
na base de análise. Destruir a própria UA bloqueia a geração da coleta e orienta
a revisão da UA ou o transversal repetido.

## Revisão metodológica e imagens

O PDF fornecido tem quatro estudos ilustrativos, não quatro variantes. Seu
intervalo de três a seis tempos não foi incorporado como regra universal.
Grupo × Tempo indica evolução temporal diferente; não significa necessariamente
comparação de inclinações. A adequação à resposta, dependência temporal,
desbalanceamento, perdas informativas e confusão grupo/sítio/coorte são explícitos.

Os seis PNGs foram copiados sem alteração para `www/longitudinal_*-original.png`.
Os seis SVGs de apresentação incorporam esses mesmos bytes, enquadram a partir
de y=104 para retirar apenas o título superior e mantêm a proporção. Não houve
edição ou sobrescrita dos PNGs. A correção metodológica é uma camada vetorial:
substitui a caixa da fórmula e, nos genéricos, a nota de fórmula do rodapé por
orientações condicionais. O restante dos esquemas, subtítulos e legendas permanece.

Não foram validadas como fórmulas universais `(1 | UA/Tempo)` nem
`(1 | Sitio/UA/Sub)`: o primeiro termo cria níveis UA × Tempo que dependem de
observações internas, e o último exige que a identidade da subamostra corresponda
ao protocolo. O exemplo de intercepto por UA em Modelo e cuidados é apresentado
como ponto de partida condicional, acompanhado da possibilidade de inclinações
aleatórias, correlação residual e estruturas de sítio.

A revisão usou a documentação primária de
[lmer](https://lme4.github.io/lme4/reference/lmer.html),
[glmer](https://lme4.github.io/lme4/reference/glmer.html) e
[modelos mistos](https://lme4.github.io/lme4/articles/lmer.html).

Os genéricos são padrão. Os exemplos específicos abrem por **Ver exemplo aplicado**,
sem escrever em inputs. No exemplo dos peixes, práticas de abate devem ser
preexistentes para a leitura observacional; atribuição pelo pesquisador requer
delineamento experimental. Biópsias exigem avaliar a continuidade da UA e o efeito
da amostragem. A associação ilustrativa dos estuários às categorias não representa
classificação geográfica validada. Entrada de lotes não significa escalonamento
de tratamentos. As referências aparecem em diálogo; o preenchimento é preservado.

## Verificação

`test_longitudinal_tres_variantes.R` cobre totais desiguais, sítios, IDs únicos,
cronogramas individuais, datas reais com diferentes tempos no mesmo dia, troca de
variante, bloqueio destrutivo, dicionário, ficha, desenho, Excel e Word.
`test_observacional_longitudinal.R` atualiza a expectativa dos códigos permanentes.
O teste compartilhado de layout confere IDs únicos nas quatro famílias e no
Monitoramento. O teste do gradiente é executado como regressão do módulo compartilhado.

`test_longitudinal_tres_variantes.cjs` percorre as três variantes, exemplos, abas e
subabas em Chrome, com zoom nativo 100% e 75%, verifica erros visíveis, largura,
altura e alinhamento dos painéis, carregamento das imagens e transbordamento.
Capturas e medições ficam em `outputs/longitudinal-tres-variantes/`.

A rodada final concluiu com saída zero no navegador: 54 registros, sem erros
visíveis, transbordamentos horizontais ou modo de limitação. A janela útil em
100% é 1573 × 825. O Plano usa pares de campos curtos para caber nessa altura.
Foram editadas quantidades (2, 3 e 4 UAs) e o cadastro de uma UA, preservados na
alternância de variantes. As tabelas são verificadas com Coleta explicitamente
ativa, respeitando a subaba que o aplicativo conserva entre visitas.
`test_longitudinal_navegacao.R` confere rótulos novos e valores internos legados
das subabas, além de IDs únicos.

As asserções R concluíram e gravaram `testes-ok.txt` e `regressoes-ok.txt`.
Como nas verificações anteriores deste ambiente, o executor devolveu código 1
ao encerrar, mesmo depois dos marcadores e sem erro de asserção nos logs.
Isso não é registrado como teste com saída zero. A regressão de layout emitiu
as confirmações das quatro famílias, definições e Monitoramento.

O detalhe tipográfico dos PNGs densos requer **Ampliar esquema genérico** na coluna
de apresentação. A figura integral permanece proporcional; não se oculta conteúdo
para simular legibilidade. Cadastros e datas realizadas são editores em diálogo,
com sintaxe explicitada no próprio formulário; não desaparecem ao trocar abas.
