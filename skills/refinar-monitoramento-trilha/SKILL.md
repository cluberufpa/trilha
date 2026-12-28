---
name: refinar-monitoramento-trilha
description: Preservar e aplicar a organização aprovada do delineamento de Monitoramento (séries temporais) da Trilha/CatalyseR. Use ao ajustar Tipos, Esquema geral, Exemplo aplicado, hierarquia espacial, campanhas, subamostras, cores, legendas, erros comuns ou esboço dinâmico das variantes Série única, Séries paralelas e Série com covariável no aplicativo. Não usar para análise genérica de séries temporais fora da Trilha.
---

# Monitoramento da Trilha — padrão aprovado em 20/10/2026

> **28/12/2026, Trilha 0.3.56:** a tela voltou à Trilha na sessão 23B, com mudanças na planilha, no calendário e nos
> textos. Onde este documento diferir, vale `docs/PLANEJAR_E_LABORATORIO.md`.

## Objetivo

Faça ajustes pontuais sem desfazer a composição aprovada pelo autor. O módulo foi
considerado concluído; preserve as decisões abaixo até haver nova solicitação.
Leia o código atual antes de editar. As instruções anteriores de AGENTS.md foram
revogadas pelo autor; não as reinstale por meio desta skill.

## Mapa do código

- Interface, servidor, catálogo e apresentações: inst/app/modules/mod_monitoramento.R.
- Figuras: inst/app/www/monit_serie_unica*, monit_series_paralelas* e monit_covariavel*.
- Layout compartilhado: inst/app/www/planejamento-observacional.css e .js.
- Arquitetura e contratos: ARQUITETURA.md; confirme decisões no código atual.
- Consulte skills/refinar-delineamentos-catalyser/SKILL.md para regras de layout
  compatíveis com esta aprovação. Pedidos novos do usuário têm precedência.

Funções de apresentação existentes: monitoramento_hierarquia_espacial_ui(),
monitoramento_painel_espacial_ui(), monitoramento_erros_comuns_ui().
A saída monitoramento_hierarquia_espacial escolhe o painel pela variante.

## Tipos: duas apresentações, três variantes

Mantenha Série única, Séries paralelas e Série com covariável. Ofereça somente
Esquema geral e Exemplo aplicado, iniciando em Esquema geral. Não recrie a opção
Referência original. Preserve os PNGs originais: os painéis espaciais dependem
desses arquivos, mesmo sem uma opção de navegação com esse nome.
Exemplos são ilustrativos e não preenchem o plano automaticamente.

Use duas colunas iguais. A esquerda contém seletor e figura da apresentação.
A direita contém, nesta ordem:

1. A hierarquia no espaço própria da variante, com Local, pontos e subamostras;
   campanhas e covariáveis aparecem conforme a composição pertinente.
2. Legenda em tópicos, ocupando toda a largura da coluna.
3. Quadro de erros comuns específico da variante, quando previsto na saída.

As figuras direitas de Esquema geral e Exemplo aplicado usam o mesmo tamanho,
proporções, blocos e fontes. A redução temporária de 20% foi substituída pela
igualdade de tamanho. Não a reintroduza. Preserve a proporção das figuras.
Na Série única, o quadro de erros está atualmente no Esquema geral; nas outras
duas variantes, está nas duas apresentações. Não acrescente elementos por conta
própria apenas para uniformizar essa diferença.

## Cores e acabamento

| Elemento | Cor |
| --- | --- |
| Local | #123F60 |
| Sítio/ponto fixo | #7652A3 |
| Fundo do ponto | #EFE7F7 |
| Subamostra | #60B6B9 |
| Campanha | #EC9C35 |
| Covariável X | #5B8FB9 |
| Fundo de erros comuns | #FFF2E9 |
| Borda de erros comuns | #FF714D |
| Título de erros comuns | #F16D48 |

O roxo do ponto deve aparecer na figura e na legenda das três variantes.
Mantenha as subamostras em verde-água. Os marcadores da legenda são pequenos
quadrados de 11 × 11 px, com cantos de 3 px; são indicadores, sem ação de botão.

Use fundo branco no painel direito, sem o antigo quadro cinza sob a figura.
Os tópicos ficam fora da imagem para aproveitar a largura da coluna e reduzir
quebras de linha. Preserve o quadro laranja de erros comuns no final.
Textos auxiliares antigos sobre análises, comparações e intervenção pertencem
à Metodologia → Modelos e cuidados; não os recoloque abaixo da hierarquia.

A composição aprovada usa 12 px e entrelinha 1,3 nos tópicos e nos erros; título
dos erros com 14 px; espaços curtos entre itens. Confira se regras compartilhadas
de compactação sobrescrevem essas medidas. O aviso de limite foi dispensado
pelo autor nessa apresentação, com regra restrita ao painel que contém
mon-erros-comuns. Não estenda essa dispensa a outras telas. Preserve acesso a
todo o conteúdo em janelas menores; não recorte textos ou campos para simular encaixe.

## Esboço dinâmico e limites científicos

Mantenha o esboço ligado ao plano real: quantidade de pontos, campanhas e
subamostras. Série com covariável aceita um ou vários pontos; a covariável não
determina a quantidade de pontos. Preserve a escala de medição de cada X.
Os pontos ficam separados visualmente. O ponto mais próximo das campanhas se
liga à Campanha 1 com linha pontilhada e seta. Não repita o texto retirado abaixo
das campanhas. Confirme o comportamento no gerador atual antes de alterar.

Não confunda registros ponto × campanha com pontos independentes. Subamostras
não aumentam a replicação espacial; campanhas podem ter autocorrelação. Pontos
próximos podem ser dependentes. Associação e defasagem não provam causalidade.
Não agregue automaticamente as observações nem invente resultados ou exemplos.

## Fluxo de manutenção e conferência

1. Identifique variante, apresentação e coluna afetadas; preserve as demais.
2. Reutilize as funções de apresentação existentes. Não recrie cadastros ou motores.
3. Preserve IDs, códigos, valores editados, navegação, contagens, tabelas e exports.
4. Se usar uma sobreposição vetorial sobre PNG, confirme as dimensões nativas e
   confira posição, rótulo e contorno de cada ponto. Não cubra setas ou subamostras.
5. Confira as seis combinações de variante/apresentação, a 75% e 100% de zoom,
   incluindo sidebar aberta/recolhida, proporções, cores, tópicos e quadro laranja.
6. Faça validação de sintaxe R e verificações pertinentes ao fluxo alterado.
   Diferencie validação estrutural de conferência visual. Nesta sessão, processos
   R imprimiram sucesso e depois encerraram com código 3221225477; relate esse
   resultado como validações executadas com encerramento anormal, sem chamar a
   execução completa de aprovada.
7. Informe a alteração e qualquer conferência pendente com clareza. Não declare
   inspeção visual quando ela não tiver sido feita.

Casos de revisão: trocar entre as três variantes mantém todos os painéis;
P1–P4 e P1 usam o roxo da legenda; Esquema geral e Exemplo aplicado preservam a
mesma escala; as opções de Tipos continuam sendo apenas duas; alterar quantidades
no planejamento continua atualizando o esboço e as tabelas.
