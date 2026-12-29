/* Escolher colunas e Ordenar categorias, no navegador: a planilha com duas tabelas
   na mesma aba, a ordem na Base Compartilhada e uma base derivada só com uma tabela. */
const assert = require('node:assert/strict');
const fs = require('node:fs'), path = require('node:path');
const { chromium } = require('playwright');
const destino = path.resolve(__dirname, '../../../outputs/preparo-colunas-ordem');
fs.mkdirSync(destino, { recursive: true });
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage({ viewport: { width: 1366, height: 900 } });
    const erros = []; page.on('pageerror', e => erros.push(e.message));
    await page.goto(process.argv[2] || process.env.TRILHA_TEST_URL || 'http://127.0.0.1:4632', { waitUntil: 'domcontentloaded', timeout: 120000 });
    await page.locator('#main_navbar.shiny-bound-input').waitFor({ timeout: 90000 });
    const parado = async () => {
      await page.waitForTimeout(400);
      await page.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, { timeout: 60000 });
    };
    const abrir = async titulo => { await page.evaluate(t => {
      const link = [...document.querySelectorAll('#main_navbar a[data-value]')].find(a => a.dataset.value === t);
      bootstrap.Tab.getOrCreateInstance(link).show();
    }, titulo); await parado(); };
    const escolher = async (id, valor) => { await page.evaluate(([i, v]) => {
      const el = document.getElementById(i);
      if (el.selectize) el.selectize.setValue(v); else { el.value = v; el.dispatchEvent(new Event('change', { bubbles: true })); }
    }, [id, valor]); await parado(); };
    // O texto de uma área chega um instante depois do clique.
    const espera = async (seletor, texto) => page.locator(seletor).filter({ hasText: texto }).waitFor({ timeout: 20000 });
    const categorias = seletor => page.locator(seletor + ' .ordem-nome').allInnerTexts();
    const foto = nome => page.screenshot({ path: path.join(destino, nome + '.png'), fullPage: true });

    await abrir('Importar dados');
    await page.setInputFiles('#file_upload', path.join(__dirname, 'dados/Duas-tabelas.xlsx'));
    await page.locator('#data_preview_table table tbody tr').first().waitFor({ timeout: 60000 });
    await parado(); await foto('importar');

    // A Base Compartilhada: o tamanho do peixe, do menor para o maior.
    await abrir('Preparar base compartilhada');
    await page.locator('#organizar_variaveis-abrir_ordenar').click();
    await page.locator('.modal .ordem-categorias').waitFor(); await parado();
    await escolher('organizar_variaveis-ordem_coluna', 'tamanho');
    assert.deepEqual(await categorias('.modal'), ['Grande', 'Médio', 'Pequeno']);
    await page.getByRole('button', { name: 'Descer Grande' }).click();
    await page.getByRole('button', { name: 'Pôr Pequeno no começo' }).click();
    assert.deepEqual(await categorias('.modal'), ['Pequeno', 'Médio', 'Grande']);
    await foto('compartilhada-janela');
    await page.locator('#organizar_variaveis-confirmar_ordenar').click(); await parado();
    await foto('compartilhada-aplicada');
    await page.locator('#organizar_variaveis-usar_base').click(); await parado();
    await foto('compartilhada');
    await espera('#tratar-trilha_display', 'Ordenar tamanho (Pequeno, Médio, Grande)');
    await foto('compartilhada');

    // Uma base derivada só com a tabela dos tanques.
    await abrir('Preparar bases derivadas');
    await page.fill('#bases_derivadas-nome_amigavel', 'Ensaio nos tanques');
    await page.fill('#bases_derivadas-nome_r', 'base_tanques'); await parado();
    await page.locator('#bases_derivadas-criar').click(); await parado();
    await escolher('bases_derivadas-grupo_acoes', 'variaveis');
    await page.locator('#bases_derivadas-ramo_esc_cols').waitFor(); await parado();
    const marcadas = page.locator('#bases_derivadas-ramo_esc_cols input:checked');
    assert.equal(await marcadas.count(), 6);
    await page.locator('#bases_derivadas-ramo_esc_nenhuma').click(); await parado();
    assert.equal(await marcadas.count(), 0);
    for (const c of ['tanque', 'racao', 'ganho_g']) await page.locator(`#bases_derivadas-ramo_esc_cols input[value="${c}"]`).check();
    await parado(); await foto('derivada-colunas');
    await page.locator('#bases_derivadas-adicionar_etapa').click();
    await espera('#bases_derivadas-receita_ramo', 'Escolher colunas: tanque, racao, ganho_g');
    await page.locator('#bases_derivadas-recalcular').click(); await parado();
    await escolher('bases_derivadas-ramo_tipo', 'ordenar_categorias');
    await page.locator('#bases_derivadas-parametros_etapa .ordem-categorias').waitFor(); await parado();
    // As colunas da outra tabela já não aparecem.
    const variaveis = await page.evaluate(() => { const s = document.getElementById('bases_derivadas-ramo_ord_col');
      return s.selectize ? Object.keys(s.selectize.options) : [...s.options].map(o => o.value); });
    assert.deepEqual(variaveis.sort(), ['racao', 'tanque']);
    await escolher('bases_derivadas-ramo_ord_col', 'racao');
    await page.getByRole('button', { name: 'Pôr Média proteína no começo' }).click();
    await page.getByRole('button', { name: 'Pôr Controle no começo' }).click(); await parado();
    assert.deepEqual(await categorias('#bases_derivadas-parametros_etapa'), ['Controle', 'Média proteína', 'Alta proteína']);
    await foto('derivada-ordem');
    await page.locator('#bases_derivadas-adicionar_etapa').click();
    await espera('#bases_derivadas-receita_ramo', 'Ordenar racao (Controle, Média proteína, Alta proteína)');
    await page.locator('#bases_derivadas-recalcular').click(); await parado();
    await foto('derivada-receita');

    // Na janela estreita, nada passa da largura.
    await page.setViewportSize({ width: 800, height: 900 }); await parado();
    const sobra = await page.locator('#bases_derivadas-parametros_etapa').evaluate(e => e.scrollWidth - e.clientWidth);
    assert.ok(sobra <= 1, 'As escolhas cabem na janela estreita');
    await foto('derivada-estreita');
    assert.deepEqual(erros, []);
    console.log('OK: Escolher colunas e Ordenar categorias funcionam no navegador.');
  } finally { await browser.close(); }
})().catch(e => { console.error(e); process.exit(1); });
