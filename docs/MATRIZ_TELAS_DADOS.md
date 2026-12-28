# Matriz: telas da Trilha × conjuntos da ClaRa

Gerada em 12/10/2026 a partir do campo `analises`, `analise_principal` e `palavras_chave` do catálogo (texto livre). Revista em 28/12/2026, com os nomes do menu da Trilha 0.3.58. O que diz "testado" foi conferido na tela ou no Word; o resto é **candidato por rótulo, não testado**.

| Tela / análise | n | Conjuntos candidatos |
|---|---:|---|
| Uma proporção e Duas proporções | 4 | lebistes_parasitos e lagostas_kelp_sexo (testados na tela e no Word, sessões 2 e 3), cowichan_amostragem, pollock_alasca |
| Qui-quadrado de aderência | 2 | lagostas_kelp_sexo (testado), lebistes_parasitos |
| Qui-quadrado de independência | 2 | lebistes_parasitos, lagostas_kelp_sexo |
| McNemar | 1 | garoupa_pcr_histologia (testado; analisar cada réplica à parte) |
| Teste t | 3 | pinguins, artemia_fitoesterois, caranguejos_biometria |
| ANOVA de um fator | 4 | bagre_racao_isoproteica, pinguins, artemia_fitoesterois, tilapia_microalgas |
| ANOVA com subamostras | 2 | enobieta_baci (uma campanha por vez; o local é a unidade), whitefish_salinidade (dia 252; tanque é a unidade): conferidos no R comum e no Word, sessão 10 |
| ANOVA de medidas repetidas | 3 | percas_hipoxia, esgana_gata_ruido (testados na tela e no Word, sessão 9), molinesias_crescimento (crescimento é curva: não usar de cara) |
| Parcelas subdivididas | 2 | recifes_ostras_heatmap (uma estação por vez; recife é a parcela, zona é a subparcela), enobieta_baci (condição × período; local é a parcela): conferidos no R comum, na tela e no Word, sessão 11. Nenhum tem subparcelas sorteadas nem blocos |
| ANOVA fatorial | 4 | salvelino_formalina_remocao, caranguejos_biometria, gammarus_dieta_temperatura_resumo, mesocosmos_secagem |
| ANCOVA | 4 | pinguins, peixes_neotropicais_biometria, crabs_morfometria, truta_riacho_crescimento |
| Variâncias: uma (qui-quadrado) e duas (F) | 4 | camarao_vannamei_biometria, captura_pescada_amarela, artemia_racao (F para duas), pinguins (uma): testados, da tela ao Word |
| Mann-Whitney | 1 | darter_ontario |
| Wilcoxon pareado | 2 | tilapia_sensorial, idades_savel_repetibilidade |
| Kruskal-Wallis | 4 | bagre_racao_isoproteica, cpue_tubarao, lebistes_parasitos, molinesias_parasitos |
| Friedman | 1 | tilapia_sensorial (testado: aroma com diferença, sabor sem; empilhar antes) |
| Correlação | 2 | solha_baltico_2008_t4 (testado: profundidade × temperatura no Pearson, oxigênio × CPUE no Spearman), recifes_ostras_heatmap (testado no Spearman, uma linha por recife). anchova_norte_california fica fora: os meses não são independentes |
| Descritiva e frequências | 3 | pinguins (testado: médias por espécie e sexo, com faltantes), lebistes_parasitos (testado: mediana da contagem por trecho; frequências de sexo e trecho), lagostas_kelp_sexo (testado: médias por sítio e sexo, meses e classes de 5 mm) |
| Linear Simples | 3 | morfometria_barbo, abalone_adultos, camarao_vannamei_biometria |
| Linear Simples, com uma reta por grupo | 3 | crabs_morfometria, pinguins, abalone_adultos (testados na tela e no Word, sessão 8) |
| Linear Múltipla | 5 | solha_baltico_2008_t4, pinguins, abalone_adultos, camarao_vannamei_biometria, morfometria_barbo (testados na tela e no Word, sessão 18) |
| Superfície de resposta | 4 | artemia_eclosao (o principal: luz e temperatura, máximo impreciso), solha_baltico_2008_t4 (sela e ótimo fora dos dados), camarao_vannamei_biometria, truta_riacho_crescimento (sem curva); testados na tela e no Word, sessão 19. O máximo com intervalo só é testado com dados simulados |
| Doses (polinômios ortogonais) | 3 | camarao_saponina (o principal: 4 doses, 3 tanques por dose, máximo dentro da faixa), tilapia_microalgas (máximo dentro da faixa, mínimo fora dela, reta), whitefish_salinidade (sem efeito, com subamostras); testados na tela e no Word, sessão 20. O DBC só é testado com dados simulados |
| Tendência no tempo | 3 | cpue_tubarao (o principal: três embarcações, 13 anos, queda constante em porcentagem), captura_pescada_amarela (ignorar a autocorrelação mudaria a conclusão), anchova_norte_california (queda em degraus); testados na tela e no Word, sessão 23C |
| Logística Binária | 2 | molinesias_parasitos, cabezon_maturidade |
| Poisson / binomial negativa | 5 | recifes_ostras_heatmap (Poisson), salvelino_formalina_remocao, molinesias_parasitos, larvas_peixes_captura, lebistes_parasitos: testados na tela e no Word, sessão 13 (o de lebistes, só na tela) |
| Potência (peso e comprimento) | 4 | peixes_neotropicais_biometria, cangulo_crescimento, ruffe_biometria (os três testados na sessão 6), bighill_peixes |
| Logística, exponencial, logarítmica, polinomial e Descobrindo o Modelo | 4 | molinesias_crescimento, secagem_bagre, platycephalus_crescimento, cangulo_crescimento (testados na tela e no Word, sessão 7) |
| Von Bertalanffy (crescimento) | 8 | cangulo_crescimento, snapper_hg, truta_riacho_crescimento, mesocosmos_secagem, molinesias_crescimento, haemulon_crescimento (testados na sessão 6: haemulon e snapper) |
| PCA | 11 | crabs_morfometria, morfometria_barbo, lago_vitoria, truta_acidos_graxos (testados no Word, sessão 14; caranguejos e pinguins, também na tela), peixes_morfometria_multivariada (só os números) |
| Agrupamentos (hierárquico e k-means) | 8 | qfasa_presas, crabs_morfometria, morfometria_barbo (testados no Word, sessão 15), peixes_morfometria_multivariada, truta_acidos_graxos (no Word, sessão 16), lago_vitoria (só os números), peixes_nutricao_portugal, qfasa_predadores |
| PERMANOVA, PCoA e NMDS | 6 | enobieta_baci (abundância de 78 táxons), truta_acidos_graxos, pinguins, crabs_morfometria, qfasa_presas, morfometria_barbo (testados no Word, sessão 17: enobieta, pinguins, barbo e truta; caranguejos, na PERMANOVA; qfasa_presas, só os números) |
| Coroplético (Brasil por Estado) | 1 | aquicultura_br |
| Bolhas proporcionais e Onde amostrar | 1 | pollock_alasca |
| ANOVA fatorial, DBC e DQL; parcelas (por delineamento) | 7 | enobieta_baci, gammarus_dieta_temperatura_resumo, qfasa_predadores, qfasa_presas, whitefish_salinidade, mesocosmos_secagem, esgana_gata_ruido |
| DQL (quadrado latino) | 1 | esgana_gata_ruido |
