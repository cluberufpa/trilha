/* Monitoramento: abas, tabela, textos, contas e larguras.
   Chrome com zoom nativo e perfil temporário, com o app local aberto:
   node inst/app/tests/test_layout_monitoramento_abas.cjs http://127.0.0.1:4632 */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');
const destino = path.resolve(__dirname, '../../../outputs/layout-monitoramento');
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
    await page.locator('.trilha-flyout-item').filter({ hasText: 'Monitoramento' }).click();
    const id = nome => page.locator('#monitoramento-' + nome);
    const principais = id('abas').locator(':scope > li > a');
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
      ['Tipos', 'Definições', 'Esboço do desenho', 'Tabelas de coleta', 'Metodologia', 'Resumo']);
    await id('resumo').waitFor({ state: 'attached' });
    await aba('Definições');
    for (const nome of ['Sistema e pontos', 'Calendário de campanhas', 'Plano de Coletas e Medições']) {
      await sub('definicoes', nome); await inteira(nome);
    }
    // Alguns campos ficam recolhidos; abrir antes de preencher.
    const abrir = () => page.locator('#monitoramento-definicoes ~ .tab-content details:not([open]) > summary:visible')
      .evaluateAll(l => l.forEach(s => s.click()));
    await abrir(); await livre();
    await id('responsavel').check();
    await preencher('medida_nome_1', 'captura'); await preencher('medida_coluna_1', 'captura_total');
    await id('add_medida').click(); await id('medida_nome_2').waitFor({ state: 'visible' });
    await preencher('medida_nome_2', 'temperatura'); await preencher('medida_unidade_2', '°C'); await preencher('medida_coluna_2', 'temp_c');
    await sub('definicoes', 'Sistema e pontos'); await preencher('local_1', 'Porto');
    await sub('definicoes', 'Calendário de campanhas'); await preencher('horario', '06h, na preamar');

    // O que se escreveu chega à tabela, ao texto e ao resumo.
    await aba('Tabelas de coleta');
    await page.waitForFunction(() => document.getElementById('monitoramento-tabela')?.innerText.includes('temp_c'));
    const tabela = await id('tabela').innerText();
    for (const x of ['captura_total', 'temp_c', 'responsavel', 'Porto']) assert.ok(tabela.includes(x), 'tabela: ' + x);
    await inteira('Tabelas');
    await aba('Metodologia'); await sub('metodologia_abas', 'Metodologia');
    await page.waitForFunction(() => document.getElementById('monitoramento-metodologia_esquerda')?.innerText.includes('Porto'));
    await sub('metodologia_abas', 'Modelos e cuidados'); await inteira('Modelos');
    await aba('Esboço do desenho');
    for (const nome of ['Protocolo e medidas', 'Estrutura da série']) { await sub('vistas_desenho', nome); await inteira(nome); }

    // Linhas = pontos × campanhas, nos três tipos.
    for (const tipo of ['paralelas', 'covariavel', 'unica']) {
      await aba('Tipos'); await id('tipo_monitoramento').selectOption(tipo); await livre();
      await aba('Resumo');
      await page.waitForFunction(varios => {
        const t = document.getElementById('monitoramento-resumo')?.innerText ?? '';
        const [, p, c, l] = /(\d+) pontos? · (\d+) campanhas · (\d+) linhas/.exec(t) ?? [];
        return p && (varios ? p > 1 : p == 1) && p * c == l;
      }, tipo !== 'unica');
      await inteira('Resumo-' + tipo);
    }
    if (zoom === .75) { await baixar('baixar_excel', 'xlsx'); await baixar('baixar_word', 'docx'); }
    await aba('Definições'); await sub('definicoes', 'Plano de Coletas e Medições');
    assert.equal(await id('medida_coluna_2').inputValue(), 'temp_c');
    assert.ok(await id('responsavel').isChecked());
    await sub('definicoes', 'Calendário de campanhas');
    assert.equal(await id('horario').inputValue(), '06h, na preamar');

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
