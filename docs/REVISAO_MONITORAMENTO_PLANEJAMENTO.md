# Monitoramento — planejamento revisado (19/10/2026)

> **28/12/2026, Trilha 0.3.56:** a tela voltou à Trilha na sessão 23B, com mudanças na planilha, no calendário e nos
> textos. Onde este documento diferir, vale `docs/PLANEJAR_E_LABORATORIO.md`.

Implementado sobre o estado local existente, sem restaurar arquivos de outras revisões.

## Navegação e preenchimento

Tipos → Definições → Esboço do desenho → Tabelas de coleta → Metodologia → Resumo.
Definições tem Sistema e pontos, Calendário de campanhas e Plano de Coletas e Medições.
Metodologia é principal e reúne Metodologia e Modelos e cuidados.
Desenho e Tabelas conservam largura total; demais telas usam o controlador compartilhado.

A referência didática não altera o plano. Estrutura espacial (única/paralelas) e covariáveis
são decisões separadas. Os seis SVGs anteriores e exemplos específicos permanecem.
Os três PNGs enviados são referências originais, acessíveis com ampliação; não são
receitas de análise. A interface explicita as ressalvas metodológicas desses materiais.

## Contratos

- Sistema → pontos com códigos estáveis → campanhas C001… → observações.
- Remover um ponto não renumera os códigos sobreviventes. Série única conserva os outros cadastros.
- Mensal aceita dia 1–31, com ajuste para o último dia em meses curtos; dois dias por mês
  (1 e 16) difere de intervalo constante de 15 dias. Há calendário personalizado.
- Janela em dias e exceções por ponto/campanha preservam datas próprias e quantidades
  desiguais. Códigos inexistentes, duplicações e datas fora da janela são rejeitados.
- Registros brutos são contados pela soma das quantidades. Combinações ponto–campanha
  e possível resumo para análise são apresentados separadamente, sem n independente.
- Tabela campanhas conserva combinações com quantidade zero. Respostas e datas efetivas
  começam vazias; ausência, não realização e zero são distintos.
- Covariáveis têm tabelas vinculadas conforme escala (observação, ponto–campanha,
  campanha, outra). Uma covariável comum não é duplicada nas linhas das respostas.
- Excel conserva índices e fórmulas anteriores e acrescenta campanhas e cov_1…;
  metadados explicam chaves, escalas, códigos e campos legados data/local.
- Todas as tabelas da tela têm seleção e paginação de 10 linhas; exportação integral.
- Minuta editável alimenta tela e Word. Após mudar o plano, o autor deve revisá-la ou
  limpar a edição para voltar à geração automática. Não há sobrescrita silenciosa.
- SVG sintético mostra até seis pontos e cinco campanhas, identifica totais e não
  inventa trajetórias ou resultados. Calendário e tabelas preservam todas as campanhas.

## Verificação

Executar a partir de inst/app:

- Rscript tests/test_monitoramento_reestruturacao.R
- Rscript tests/test_monitoramento_variantes.R
- Rscript tests/test_monitoramento.R

Os três testes concluíram suas asserções e imprimiram OK: quatro combinações,
calendário bissexto, dias mensais/15 dias, calendário irregular, observações técnicas
ou de campo, quantidades desiguais e zero, chaves, preservação de pontos, minuta e
exportações Excel/Word, além dos contratos anteriores de índices e calendário.
O processo R encerra com código Windows 3221225477 após OK, sem stderr: o mesmo
comportamento ocorre nos testes anteriores. Não é certificação de término limpo.

Teste de navegador preparado: inst/app/tests/test_monitoramento_reestruturacao.cjs.
Não executado nesta sessão: ferramenta de navegador falhou ao inicializar (erro de
ambiente de segurança 0x80070020), e Playwright não estava disponível ao executor local.
Não foi certificada a geometria visual em 75%/100% nem a interação com sidebar.
A árvore UI foi renderizada e verificada quanto a IDs únicos. git diff --check passou.

## Limites explícitos

Planejamento e exportação; não ajusta modelos nem registra resultados na tela.
Agregação e defasagens são documentadas, não calculadas. O cadastro avançado de
covariáveis e exceções usa linhas com campos separados por |, com instrução na tela.
Na escala outra, o pesquisador completa a chave externa na planilha. Datas próprias
compartilham uma janela comum por campanha; hierarquias com regiões adicionais não
são criadas implicitamente. As conclusões regionais dependem da seleção dos pontos.
