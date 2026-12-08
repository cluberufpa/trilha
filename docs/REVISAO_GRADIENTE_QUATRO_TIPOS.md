# Estudo de gradiente — quatro tipos (17/10/2026)

## Implementação

- `inst/app/modules/registro_variantes.R`: quatro opções, na ordem contínuo, faixas, categoria e dois gradientes; explicação, pergunta e análise orientativa específicas. IDs legados contínuo/faixas/dois_eixos conservados; categoria acrescentado.
- `inst/app/modules/mod_planejamento_observacional.R`: campos condicionais, quantidades por faixa ou grupo, total reativo, pares X1–X2 por UA, ficha, dicionário, metodologia, desenho e resumo. Faixas são organização de coleta: X continua quantitativo e a ficha sugere regressão. Categoria registra grupos, quantidades, amplitudes declaradas e sítios compartilhados, sem atribuir efeito aleatório. Dois eixos não gera produto cartesiano nem exige correlação anterior aos dados.
- Plano de Coletas e Medições: respostas e pool à esquerda; seleção, lacunas e protocolo à direita. Período, covariáveis, referências e pendências continuam acessíveis em **Contexto complementar**. Revisão extensa de cobertura/independência fica em **Revisar cobertura e independência**, junto ao total de UAs.
- Colunas iguais pelo controlador compartilhado; Desenho e Tabelas de coleta permanecem em largura total. Figura ampliada disponível na aba Tipo.

## Imagens

Foram adicionados `inst/app/www/gradiente-{continuo,faixas,categoria,dois}-referencia.png`. São cópias binárias dos quatro PNGs fornecidos em `aulas-bioestat-2026/Compendio_Delinemantos_e_Distancias_sitios-subamostras/Fig_variantes_gradientes/`. SHA-256 conferido contra os originais. O SVG enquadra `0 98 1536 926`: retira somente o título e sua área, mantendo o subtítulo e o restante da composição sem redesenho. Não há imagens faltantes nem imagens longitudinais.

Também foram localizados `Compendio_Delineamentos_Observacionais_Gradiente.pdf`, `Delineamentos_em_Gradiente.pdf` e exemplos aplicados de cada variante. Os exemplos não foram necessários: a aba Tipo usa exclusivamente os quatro esquemas genéricos solicitados.

## Verificação

- `inst/app/tests/test_observacional_gradiente.R`: regressão do fluxo anterior, atualizada para X contínuo nas faixas e pares de dois eixos.
- `inst/app/tests/test_gradiente_quatro_tipos.R`: quatro opções, IDs únicos, totais, ficha, texto, dicionário, desenho, orientações, 2+3+4 UAs por faixa, 4+6 por grupo e oito pares de gradientes.
- `test_observacionais_layout_global.R`: asserções emitidas para os quatro observacionais, definições e monitoramento, com IDs únicos.
- Navegador: aplicação completa, janela 1573 × 825, quatro tipos, Definições e suas subabas, Desenho, Tabelas e Resumo; estado editado preservado. Medidas em `outputs/gradiente-quatro-tipos/medidas.json`: 29 registros sem erros visíveis, rolagem horizontal ou modo de limitação, incluindo 1100 × 825 com sidebar recolhida. Os dois painéis têm a mesma largura, altura e posição superior. Capturas no mesmo diretório.
- A ampliação foi aberta e fechada no navegador, preservando o enquadramento. Captura em `figura-ampliada.png`; `categoria-final.png` registra a interface final.
- Integridade de espaços conferida com `git diff --check`.

As asserções R terminaram e gravaram o marcador `testes-ok.txt`. O executor retornou código 1 no encerramento dos processos que carregam o Shiny, mesmo após todas as mensagens de conclusão, sem erro de asserção nos logs. Portanto, esse encerramento do ambiente não foi classificado como processo de teste com saída zero.

## Limites

Esta ficha representa uma ocasião de coleta; a opção de revisitas mantém o aviso de que registros temporais exigem adaptação. As análises são orientações para o planejamento; esta entrega não implementa novos motores de GAM/NLS/ANCOVA. Valores de eixo previstos podem ser substituídos pelos valores efetivamente medidos; a tabela de estações conserva a previsão. Quantidades declaradas não comprovam independência nem substituem dimensionamento amostral.


## Hierarquias no Desenho (22/10/2026)

Desenho passa a duas subabas em largura total: Hierarquia no espaço e Hierarquia no tempo. No contínuo, o SVG reativo mostra todas as estações em ordem de X, distribuídas em linhas de até oito, com quantidades internas exatas. Até vinte bolinhas por estação são desenhadas; acima disso, o rótulo explicita o total e a síntese gráfica. As posições são proporcionais aos valores de X em escala linear. As outras variantes preservam seus desenhos anteriores na subaba espacial.

Plano de Coletas e Medições permite informar subamostras resumidas por estação, iguais ou desiguais. Pool continua lendo o cadastro de itens, sem confundir mistura física com resumo. Medida direta não recebe subamostras fictícias. As quantidades ficam também na hierarquia da ficha, sem multiplicar as linhas de coleta.

A subaba temporal apresenta uma figura SVG reativa centralizada, com estação, X previsto, campanha C1, quantidade interna e colunas vazias das variáveis de resposta. A largura natural cresce conforme as colunas; acima de doze estações mostra as primeiras dez e as últimas duas, identificando o resumo e remetendo a consulta completa a Tabelas de coleta. Cabeçalhos e valores são centralizados. O plano atual contém uma campanha; revisitas ficam explicitamente a definir. Não há resultados ou campanhas adicionais simulados.

Verificação: test_gradiente_hierarquias.R cobre SVG, dez estações, quantidades diferentes, resumo acima de vinte bolinhas, mudanças de quantidade de estações, pool, medida direta, persistência na ficha e rejeição de listas incompletas. As asserções terminaram com HIERARQUIAS_GRADIENTE_OK e os quatro tipos passaram pelo teste existente. O subprocesso R apresentou falha nativa no encerramento (3221225477), depois dos marcadores de conclusão. A conferência visual no navegador permanece pendente nesta sessão.


Ajuste espacial de 22/10: rótulos das subamostras acompanham a última linha de bolinhas, com menor distância inferior; a altura do SVG varia com a quantidade de linhas internas. A síntese abaixo do desenho informa quantidades iguais ou desiguais, total de itens, registros por campanha, faixa de X, posições distintas e intervalos entre posições. As contagens são planejadas e não representam resultados nem garantem independência.


Posições reais em X (22/10): o eixo espacial usa x = 85 + 950 × (X − mínimo)/(máximo − mínimo), inclusive na progressão geométrica e nos valores livres. A mesma escala global vale para todas as linhas de estações. Pontos próximos recebem marcadores menores; apenas rótulos e grupos de subamostras são escalonados verticalmente para manter a leitura. Não há deslocamento horizontal para simular espaçamento. Para X constante, as estações permanecem na mesma posição central. As verificações incluem oito estações, mudança reativa entre sequências, alteração dos extremos, valores fora de ordem e contagem das subamostras.


## Amplitudes próprias por categoria — 22/10/2026

Em Definições → Eixos e unidades amostrais, cada nome de grupo recebe início e fim próprios. Os IDs dependem do nome e as edições permanecem ao reordenar ou recolocar categorias. Equidistância e progressão geométrica são calculadas por grupo; valores livres são informados e validados por grupo, com a quantidade de UAs declarada. Os campos comuns anteriores continuam disponíveis para as outras variantes.

Desenho espacial usa uma escala global de X, sem deslocar as estações artificialmente. Hierarquia temporal, coleta, cadastro de estações, metodologia e ficha usam as mesmas posições. O cadastro exportado identifica o grupo. A ficha conserva os limites efetivos, modo e notas de amplitude.

O resumo informa a interseção das amplitudes, sem presumir que ela tenha amostragem suficiente. Intervalos separados e contato em um único valor recebem orientação, sem bloquear o cadastro. Para três ou mais categorias sem interseção global, comparações entre pares podem ter trechos comuns próprios. Referência: Keller e Marchev, seção 4.3, https://www.columbia.edu/~bsk2131/Keller_Marchev_ANCOVA_R1.pdf.

Verificações: test_gradiente_categoria_limites.R (limites distintos, grupos desiguais, terceiro grupo, reorganização, troca de variante, modos, valores inválidos, desenho em escala comum, tabelas, metodologia, ficha e Excel); test_gradiente_categoria_espaco.R; test_gradiente_quatro_tipos.R. Todas as asserções chegaram aos marcadores finais. O processo Rscript nesta máquina terminou com 0xC0000005 após os marcadores, inclusive com --vanilla; encerramento limpo não confirmado. A conferência visual no navegador não foi realizada nesta revisão.
