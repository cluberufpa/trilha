# Monitoramento — três estruturas observacionais

> **28/12/2026, Trilha 0.3.56:** a tela voltou à Trilha na sessão 23B, com mudanças na planilha, no calendário e nos
> textos. Onde este documento diferir, vale `docs/PLANEJAR_E_LABORATORIO.md`.

Implementação de 18/10/2026 sobre o módulo existente, preservando as alterações locais anteriores.

## Interface e contratos

- Tipo: Série única, Séries paralelas e Série com covariável. Os três SVGs genéricos são padrão; alternância Esquema geral / Exemplo aplicado e ampliação dão acesso aos seis recursos separados.
- Mesma organização do gradiente: Tipo; Definições com Sistema e calendário, Plano de Coletas e Medições, Metodologia e Modelo e cuidados; Desenho; Tabelas de coleta; Resumo. Valores internos antigos das subabas preservados.
- Layout compartilhado dos observacionais, com medidas/procedimentos à esquerda e operação à direita. Desenho e Tabelas continuam em largura total.
- Série única usa o primeiro ponto. Os demais nomes são conservados ao alternar a estrutura, com aviso explícito no formulário. Covariável pode acompanhar um ou vários pontos; os campos de covariáveis inativos são conservados no controle e excluídos das saídas.
- Configuração reativa única para tabela, resumo, desenho, calendário, metadados e Word. A metodologia da tela lê o mesmo conteúdo do Word.
- Observações por ocasião geram linhas originais identificadas por observacao_id. Não há agregação automática. status_coleta começa como prevista; dados de resposta e covariáveis começam ausentes. Registros não são apresentados como pontos independentes.
- Covariáveis, com unidades no rótulo, geram colunas cov_ na planilha; fonte e compatibilidade espacial/temporal são documentadas nos metadados e Word. Nomes duplicados são rejeitados.
- Calendário regular existente preservado; calendário irregular permite informar datas explícitas. Data efetiva, hora, responsável e observação continuam disponíveis. Falha de coleta não se transforma em zero.
- Monitoramento continua autossuficiente: não escreve na ficha compartilhada nem altera contratos de execução ou exportação integrada.

## Revisão metodológica

Compêndio e seis SVGs lidos. As cópias integradas ao app receberam correções pontuais, preservando trajetórias, setas, ampliações e legendas. Originais externos preservados.

- Removidos limiar universal de datas, obrigatoriedade de regularidade perfeita e oposição simplista entre longitudinal e monitoramento por quantidade de ocasiões.
- Associação substitui causalidade; quatro meses no camarão são hipótese ilustrativa. CCF exige avaliar sazonalidade e dependência serial, além da tendência.
- Pontos da rede não são réplicas regionais automáticas; mais pontos e mais tempo cumprem funções distintas. Efeito aleatório de estação e agregação não são universais.
- Caeté: detalhe representa leituras de superfície padronizadas, coerentes com a curva de salinidade de superfície. Fundo não é agregado silenciosamente à superfície.
- Exemplos sem evidência de dados reais identificados como ilustrativos.
- Lipídios/reprodução enquadrados como série única, telemetria como alta frequência e ENSO como covariável/defasagem. Série interrompida tem nota própria de requisitos e encaminhamento para Impacto BA/BACI, sem criar quarta variante nem equiparar automaticamente os desenhos.
- Apoio metodológico: Hyndman e Athanasopoulos, Forecasting: Principles and Practice, capítulos de regressão, causalidade e regressão dinâmica: https://otexts.com/fpp3/causality.html e https://otexts.com/fpp3/dynamic.html.

## Arquivos

`inst/app/modules/mod_monitoramento.R`; seis `inst/app/www/monit*.svg`; `inst/app/tests/test_monitoramento_variantes.R` e `.cjs`; este relatório e nota na arquitetura.

## Verificações e limites

Testes existentes de Monitoramento concluíram suas asserções de calendário, nomes, fórmulas Excel, metadados e Word. Teste novo concluiu variantes, IDs únicos, contagem, dados originais, covariáveis, troca sem perda de pontos, calendário irregular e exportações Excel/Word com 18 registros originais. Regressão de gradiente concluiu suas quatro variantes e contratos de ficha, dicionário, texto, desenho e orientações. Os processos R retornaram código 1 após imprimir suas mensagens finais de sucesso; as asserções concluídas não equivalem a certificar encerramento limpo do runtime.

O teste de navegador concluiu as três variantes, seis figuras e abas em 100%/75%, tanto no app completo quanto no módulo isolado, com zoom nativo. As capturas de Tipo, Plano de Coletas e Medições, Metodologia e exemplos foram inspecionadas visualmente. Os seis SVGs também passaram pela validação XML e preservam viewBox 1536 × 1024.

Capturas de navegador em `outputs/monitoramento-variantes/`. Figura completa em proporção preservada; detalhes podem exigir o controle explícito de ampliação. O controlador compartilhado pode estender igualmente os painéis quando o conteúdo essencial excede a janela, sem corte nem rolagem interna.

Limites funcionais: trata-se de planejamento e protótipo de coleta, sem editor de dados realizados nem ajuste de modelos. Falhas/status e datas efetivas são preenchidos na planilha. A quantidade de observações é uniforme no plano; quantidades desiguais por ocasião e dados subdiários exigem adaptação da planilha. A regra de agregação é documentada, não executada; originais permanecem disponíveis. Métodos condicionais não são receitas de análise nem validação de causalidade.
