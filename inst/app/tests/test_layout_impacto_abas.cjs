/* Estudos de impacto: abas, contas da planilha, textos e larguras.
   Chrome com zoom nativo e perfil temporário, com o app local aberto:
   node inst/app/tests/test_layout_impacto_abas.cjs http://127.0.0.1:4632 */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');
const destino = path.resolve(__dirname, '../../../outputs/layout-impacto-areas');
const url = process.argv[2] || 'http://127.0.0.1:4632';
fs.mkdirSync(destino, { recursive: true });

async function conferir(zoom) {
  const marca = Math.round(zoom * 100);
  const perfil = fs.mkdtempSync(path.join(destino, 'chrome-' + marca + '-'));
  fs.mkdirSync(path.join(perfil, 'Default'));
  fs.writeFileSync(path.join(perfil, 'Default', 'Preferences'), JSON.stringify({
    partition: { default_zoom_level: { x: Math.log(zoom) / Math.log(1.2) } } }));
  const navegador = await chromium.launchPersistentContext(perfil, {
    channel: 'chrome', headless: true, viewport: null, args: ['--window-size=1595,898'] });
  const page = navegador.pages()[0];
  page.setDefaultTimeout(60000);
  const erros = [];
  page.on('pageerror', e => erros.push(e.message));
  try {
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await page.locator('#main_navbar.shiny-bound-input').waitFor({ timeout: 90000 });
    await page.locator('#main_navbar > li.dropdown > a').filter({ hasText: 'Planejando sua pesquisa' }).click();
    await page.locator('.trilha-flyout-item').filter({ hasText: 'Estudos de impacto' }).click();
    const id = nome => page.locator('#obs_impacto-' + nome);
    const principais = id('etapas').locator(':scope > li > a');
    await principais.first().waitFor({ state: 'visible' });
    const textos = async l => (await l.allTextContents()).map(s => s.trim());
    const livre = async () => {
      await page.waitForTimeout(300);
      await page.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'));
    };
    const aba = async nome => { await principais.filter({ hasText: nome }).click(); await livre(); };
    const sub = async (lista, nome) => {
      await id(lista).locator(':scope > li > a').filter({ hasText: nome }).click(); await livre(); };
    const preencher = async (campo, valor) => { await id(campo).fill(valor); await id(campo).press('Tab'); await livre(); };
    // Toda aba cabe na largura da janela e não mostra erro do R.
    const inteira = async nome => {
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth + 1), nome + ': rolagem horizontal');
      assert.equal(await page.locator('.shiny-output-error:visible').count(), 0, nome + ': erro na tela');
      await page.screenshot({ path: path.join(destino, nome.replace(/[^a-z]+/gi, '-') + '-' + marca + '.png') });
    };
    const baixar = async (botao, extensao) => {
      const [d] = await Promise.all([page.waitForEvent('download'), id(botao).click()]);
      assert.equal(await d.failure(), null);
      assert.ok(d.suggestedFilename().endsWith('.' + extensao));
      const arquivo = path.join(destino, 'baixado-' + marca + '.' + extensao);
      await d.saveAs(arquivo);
      assert.ok(fs.statSync(arquivo).size > 3000, extensao + ' com conteúdo');
    };

    assert.deepEqual(await textos(principais),
      ['Tipo', 'Definições', 'Desenho', 'Tabelas de coleta', 'Metodologia', 'Resumo', 'Conceitos de apoio']);
    // O que a planilha promete é a conta do plano: sítios × campanhas × subamostras.
    const planilha = async () => {
      await aba('Tabelas de coleta'); await sub('planilhas_impacto', 'Coleta');
      await page.waitForFunction(() => /linhas/.test(document.getElementById('obs_impacto-badge_total_uas')?.innerText));
      const t = await id('badge_total_uas').innerText();
      return ['áreas', 'sítios', 'campanhas', 'linhas'].map(x => Number(new RegExp('(\\d+) ' + x).exec(t)?.[1]));
    };
    // A conta chega ao navegador pouco depois da edição: espera por ela.
    const esperar = async certo => {
      let lido;
      for (let i = 0; i < 40; i++) {
        lido = await planilha();
        if (certo(lido)) return lido;
        await page.waitForTimeout(500);
      }
      assert.fail('a planilha ficou em ' + lido.join(' · '));
    };
    await esperar(x => x.join() === '2,6,8,144');
    await aba('Definições');
    for (const nome of ['Pergunta e locais', 'Sítios e subamostras', 'Campanhas e medições']) {
      await sub('definicoes_impacto', nome); await inteira(nome);
    }
    await preencher('impacto_antes', '2'); await preencher('impacto_depois', '3');
    await preencher('impacto_covariaveis', 'Chuva e salinidade.');
    await sub('definicoes_impacto', 'Pergunta e locais');
    await preencher('pergunta', 'A clorofila mudou após a intervenção?');
    await sub('definicoes_impacto', 'Sítios e subamostras');
    await preencher('impacto_criterios', 'Referências fora da pluma.');
    await esperar(x => x.join() === '2,6,5,90');
    for (const nome of ['Sítio × campanha', 'Cadastro', 'Campanhas', 'Réplicas analíticas', 'Orientações']) {
      await sub('planilhas_impacto', nome); await inteira('Tabelas-' + nome);
    }
    await aba('Metodologia'); await sub('metodologia_impacto', 'Texto metodológico');
    await page.waitForFunction(() => ['1', '2'].map(n => document.getElementById('obs_impacto-texto_metodologia_parte' + n)?.textContent)
      .join(' ').includes('2 campanhas antes e 3 depois'));
    const metodo = await id('texto_metodologia_parte1').innerText() + await id('texto_metodologia_parte2').innerText();
    assert.ok(metodo.includes('Referências fora da pluma.'), 'o critério escrito chega ao texto');
    await sub('metodologia_impacto', 'Modelo e cuidados'); await inteira('Modelo');

    // Trocar o tipo refaz as contas e guarda o que foi escrito.
    for (const [tipo, areas, campanhas, antes] of [['ci', 2, 3, false], ['ba', 1, 5, true], ['baci', 2, 5, true]]) {
      await aba('Tipo'); await id('tipo_impacto').selectOption(tipo); await livre();
      await aba('Definições'); await sub('definicoes_impacto', 'Campanhas e medições');
      assert.equal(await id('impacto_antes').isVisible(), antes, tipo + ': campanhas antes');
      const [, , , linhas] = await esperar(([a, s, c, n]) => a === areas && c === campanhas && n === s * c * 3);
      await aba('Resumo');
      // Contagem é número inteiro: 54, e não 54.00.
      await page.waitForFunction(n => document.querySelector(
        '#obs_impacto-resumo_observacional_tabela tbody tr:last-child td:last-child')?.textContent.trim() === String(n), linhas);
      await inteira('Resumo-' + tipo);
    }
    if (zoom === .75) { await baixar('baixar_planilha', 'xlsx'); await baixar('baixar_relatorio', 'docx'); }
    await aba('Definições'); await sub('definicoes_impacto', 'Pergunta e locais');
    assert.equal(await id('pergunta').inputValue(), 'A clorofila mudou após a intervenção?');
    await sub('definicoes_impacto', 'Campanhas e medições');
    assert.equal(await id('impacto_antes').inputValue(), '2');
    assert.equal(await id('impacto_covariaveis').inputValue(), 'Chuva e salinidade.');

    // Janelas estreitas: nada passa da largura da página.
    const sessao = await navegador.newCDPSession(page);
    const { windowId } = await sessao.send('Browser.getWindowForTarget');
    for (const largura of [1024, 740]) {
      await sessao.send('Browser.setWindowBounds', { windowId, bounds: { width: largura + 22, height: 898 } });
      for (const nome of ['Definições', 'Metodologia', 'Resumo']) { await aba(nome); await inteira(nome + '-largura-' + (largura === 1024 ? 'media' : 'estreita')); }
    }
    assert.deepEqual(erros, []);
    console.log('OK: ' + marca + '%');
  } catch (e) {
    await page.screenshot({ path: path.join(destino, 'falha-' + marca + '.png') }).catch(() => {});
    throw e;
  } finally { await navegador.close(); }
}
(async () => { for (const zoom of [.75, 1]) await conferir(zoom); })()
  .catch(e => { console.error(e); process.exitCode = 1; });
