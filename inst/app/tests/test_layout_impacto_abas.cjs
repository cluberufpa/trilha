/* Chrome com zoom nativo e perfil temporário. Rodar com o app local aberto:
   node inst/app/tests/test_layout_impacto_abas.cjs http://127.0.0.1:4632 */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');
const destination = path.resolve(__dirname, '../../../outputs/layout-impacto-areas');
const url = process.argv[2] || 'http://127.0.0.1:4632';
fs.mkdirSync(destination, { recursive: true });

async function checkZoom(zoom) {
  const percent = Math.round(zoom * 100);
  const profile = fs.mkdtempSync(path.join(destination, 'chrome-' + percent + '-'));
  fs.mkdirSync(path.join(profile, 'Default'));
  fs.writeFileSync(path.join(profile, 'Default', 'Preferences'), JSON.stringify({
    partition: { default_zoom_level: { x: Math.log(zoom) / Math.log(1.2) } }
  }));
  const browser = await chromium.launchPersistentContext(profile, {
    channel: 'chrome', headless: true, viewport: null, args: ['--window-size=1462,1198']
  });
  const page = browser.pages()[0];
  page.setDefaultTimeout(60000);
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  const report = { zoom: percent, screens: [] };
  try {
    // O carregamento inicial dos pacotes do R pode levar alguns segundos.
    const deadline = Date.now() + 60000;
    for (;;) {
      try {
        await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 120000 });
        break;
      } catch (error) {
        if (!error.message.includes('ERR_CONNECTION_REFUSED') || Date.now() >= deadline) throw error;
        await page.waitForTimeout(500);
      }
    }
    await page.locator('#main_navbar.shiny-bound-input').waitFor();
    await page.evaluate(() => document.fonts.ready);
    assert.ok(Math.abs(await page.evaluate(() => devicePixelRatio) - zoom) < .001);
    const session = await browser.newCDPSession(page);
    async function open(menu, module) {
      console.log(percent + '% · abrir ' + module);
      await page.locator('#main_navbar > li.dropdown > a').filter({ hasText: menu }).click();
      await page.locator('.trilha-flyout-item').filter({ hasText: module }).click();
    }
    async function capture(name) {
      await page.waitForFunction(()=>!Array.from(document.querySelectorAll(
        '.obs-estudio-impacto .recalculating, .obs-estudio-impacto .recalculating *'
      )).some(el=>el.getClientRects().length));
      const size = await page.evaluate(() => ({
        width: Math.round(innerWidth * devicePixelRatio), height: Math.round(innerHeight * devicePixelRatio)
      }));
      const shot = await session.send('Page.captureScreenshot', {
        format: 'png', fromSurface: true, captureBeyondViewport: false,
        clip: { x: 0, y: 0, ...size, scale: 1 }
      });
      fs.writeFileSync(path.join(destination, name + '-' + percent + '.png'), Buffer.from(shot.data, 'base64'));
      if(['escalas','metodologia','resumo'].includes(name)) {
        const clip=await studio.evaluate(el=>{
          const b=el.getBoundingClientRect(),scale=devicePixelRatio;
          return {x:Math.round(b.left*scale),y:Math.round(Math.max(0,b.top)*scale),
            width:Math.round(b.width*scale),height:Math.round(Math.min(b.height,innerHeight-Math.max(0,b.top))*scale),scale:1};
        });
        const focused=await session.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:false,clip});
        fs.writeFileSync(path.join(destination,name+'-painel-'+percent+'.png'),Buffer.from(focused.data,'base64'));
      }
    }
    await open('Planejando sua Pesquisa', 'Estudos de impacto');
    const studio = page.locator('.obs-estudio:visible');
    const ids = await studio.locator('input[id], select[id], textarea[id]').evaluateAll(els => els.map(el=>el.id));
    assert.equal(new Set(ids).size,ids.length,'cada controle deve ter um único local de edição');
    await capture('tipo');
    const main = page.locator('#obs_impacto-etapas');
    const defs = page.locator('#obs_impacto-definicoes_impacto');
    assert.deepEqual((await main.locator(':scope > li > a').allTextContents()).map(s=>s.trim()),
      ['Tipo', 'Definições', 'Desenho', 'Tabelas de coleta', 'Resumo']);
    await studio.getByRole('tab', {name:'Definições'}).click();
    assert.deepEqual((await defs.locator(':scope > li > a').allTextContents()).map(s=>s.trim()),
      ['Pergunta, sítios e respostas','Escalas de amostragem','Protocolo e calendário','Metodologia','Modelo e cuidados']);
    for (const [name, ready, shot] of [
      ['Pergunta, sítios e respostas','#obs_impacto-var_nome_2','pergunta'],
      ['Escalas de amostragem','#obs_impacto-escala_esquema svg','escalas'],
      ['Protocolo e calendário','#obs_impacto-impacto_antes','protocolo'],
      ['Metodologia','#obs_impacto-texto_metodologia_artigo p','metodologia'],
      ['Modelo e cuidados','#obs_impacto-card_modelo_estatistico h6','modelo']
    ]) {
      console.log(percent + '% · ' + name);
      await defs.getByRole('tab', {name}).click();
      await page.locator(ready).first().waitFor({state:'visible'});
      await page.evaluate(() => document.fonts.ready);
      const measure = await studio.locator('.obs-planejamento-grade:visible').evaluate(grid => {
        const columns = Array.from(grid.children).map(el => el.getBoundingClientRect().toJSON());
        const controls = Array.from(grid.querySelectorAll('input:not([type="hidden"]), textarea, select'))
          .filter(el=>el.getClientRects().length).map(el=>el.getBoundingClientRect().toJSON());
        const internalScroll = Array.from(grid.querySelectorAll('.obs-card-interno, .obs-impacto-coluna'))
          .filter(el=>['scroll','auto'].includes(getComputedStyle(el).overflowY) && el.scrollHeight > el.clientHeight+2).length;
        return {columns, controls, internalScroll, viewport:{width:innerWidth,height:innerHeight},
          pageOverflow:document.documentElement.scrollWidth-innerWidth};
      });
      assert.equal(measure.columns.length,2);
      assert.ok(Math.abs(measure.columns[0].top-measure.columns[1].top)<1);
      assert.ok(measure.columns[0].right < measure.columns[1].left);
      assert.equal(measure.internalScroll,0);
      assert.ok(measure.pageOverflow<=1);
      assert.ok(measure.controls.every(r=>r.right <= measure.viewport.width+1));
      if(zoom===.75 && name!=='Escalas de amostragem') assert.ok(Math.max(...measure.columns.map(r=>r.bottom)) <= measure.viewport.height+80,
        name+': conteúdo usual próximo à área visível');
      report.screens.push({screen:name,...measure});
      await capture(shot);
    }
    await main.getByRole('tab',{name:'Resumo'}).click();
    const summary=page.locator('#obs_impacto-resumo_observacional_tabela');
    await summary.locator('table').waitFor({state:'visible'});
    await page.locator('#obs_impacto-pendencias_impacto_resumo strong').first().waitFor({state:'visible'});
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
    assert.deepEqual((await summary.locator('th').allTextContents()).map(s=>s.trim()),
      ['Área','Condição','Sítios','Subamostras por sítio','Campanhas','Registros por campanha','Registros no estudo']);
    assert.ok(!(await summary.innerText()).includes('NA'));
    const summaryGeometry=await studio.evaluate(el=>{
      const box=s=>el.querySelector(s).getBoundingClientRect().toJSON();
      return {indicators:box('.obs-impacto-indicadores'),table:box('.obs-impacto-tabela-scroll'),
        pending:el.querySelector('#obs_impacto-pendencias_impacto_resumo').closest('.obs-card-interno').getBoundingClientRect().toJSON(),
        buttons:box('.obs-impacto-exportacoes')};
    });
    assert.ok(summaryGeometry.indicators.bottom<=summaryGeometry.table.top);
    assert.ok(summaryGeometry.table.bottom<summaryGeometry.pending.top,JSON.stringify(summaryGeometry));
    assert.ok(summaryGeometry.pending.bottom<summaryGeometry.buttons.top,JSON.stringify(summaryGeometry));
    await capture('resumo');
    await main.getByRole('tab',{name:'Definições'}).click();
    console.log(percent + '% · preencher campos e conferir atualizações');
    const values = {
      pergunta:'A clorofila mudou após a intervenção?',
      coluna_unidade:'ponto', var_nome_1:'clorofila', var_unidade_1:'mg/m3'
    };
    await defs.getByRole('tab',{name:'Pergunta, sítios e respostas'}).click();
    // Os nomes das colunas ficam recolhidos; abrir antes de preencher.
    await page.locator('#obs_impacto-coluna_unidade').locator('xpath=ancestor::details').locator('summary').click();
    for(const [id,value] of Object.entries(values)) await page.locator('#obs_impacto-'+id).fill(value);
    await defs.getByRole('tab',{name:'Escalas de amostragem'}).click();
    const row = id=>page.locator('.obs-areas-tabela tr[data-area-id="'+id+'"]');
    await page.waitForFunction(()=>document.querySelectorAll('.obs-areas-tabela tbody tr').length===3);
    assert.equal(await page.locator('#obs_impacto-escala_esquema .impacto-area').count(),3);
    assert.equal(await page.locator('#obs_impacto-escala_esquema .impacto-sitio').count(),9);
    assert.equal(await page.locator('#obs_impacto-escala_esquema .impacto-subamostra').count(),27);
    assert.ok((await page.locator('#obs_impacto-totais_areas_impacto').innerText()).includes('27 subamostras por campanha'));
    assert.equal(await page.locator('#obs_impacto-n_uas, #obs_impacto-n_referencia, #obs_impacto-escala_n_controles, #obs_impacto-impacto_subamostras').count(),0);
    for(const [id,n,sub] of [['A001','4','2'],['A002','2','4'],['A003','4','2']]) {
      await page.locator('#obs_impacto-area_'+id+'_sitios').fill(n);
      await page.locator('#obs_impacto-area_'+id+'_subamostras').fill(sub);
    }
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-totais_areas_impacto').textContent.includes('24 subamostras por campanha'));
    const keys=await page.locator('#obs_impacto-escala_esquema .impacto-sitio').evaluateAll(es=>es.map(e=>e.dataset.sitioId));
    await page.locator('#obs_impacto-area_A002_nome').fill('Referência norte');
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-escala_esquema').textContent.includes('Referência norte'));
    assert.deepEqual(await page.locator('#obs_impacto-escala_esquema .impacto-sitio').evaluateAll(es=>es.map(e=>e.dataset.sitioId)),keys);
    await page.locator('#obs_impacto-adicionar_area_referencia').click();
    await row('A004').waitFor();
    assert.equal(await page.locator('#obs_impacto-area_A004_sitios').inputValue(),'4');
    assert.equal(await page.locator('#obs_impacto-area_A004_subamostras').inputValue(),'2');
    await studio.getByRole('button',{name:'Remover área A003'}).click();
    await row('A003').waitFor({state:'detached'});
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-totais_areas_impacto').textContent.includes('24 subamostras por campanha'));
    await capture('escalas-editadas');
    await defs.getByRole('tab',{name:'Protocolo e calendário'}).click();
    const protocol = {impacto_antes:'2',impacto_depois:'3',
      impacto_criterios:'Referências fora da pluma.',impacto_protocolo:'Duas amostras de água por visita.',
      impacto_covariaveis:'Chuva e salinidade.'};
    for(const [id,value] of Object.entries(protocol)) await page.locator('#obs_impacto-'+id).fill(value);
    await defs.getByRole('tab',{name:'Metodologia'}).click();
    await page.locator('#obs_impacto-impacto_registro').fill('Plano revisado antes da coleta.');
    const method = page.locator('#obs_impacto-texto_metodologia_artigo');
    await page.waitForFunction(()=>{
      const text=document.querySelector('#obs_impacto-texto_metodologia_artigo').textContent;
      return text.includes('2 campanhas antes e 3 depois') && text.includes('2 subamostras') && text.includes('Plano revisado antes da coleta.');
    });
    for(const text of ['Delineamento:','Áreas e amostragem:','Seleção e coleta:','Calendário:','Padronização:','Escalas espaciais:',
      'Referência norte','Referências fora da pluma.','Chuva e salinidade.']) assert.ok((await method.innerText()).includes(text));
    assert.ok(!(await method.innerText()).includes('120 registros'));
    await studio.getByRole('button',{name:'Copiar texto'}).click();
    await studio.getByRole('button',{name:'Texto copiado'}).waitFor();
    await defs.getByRole('tab',{name:'Protocolo e calendário'}).click();
    await studio.getByText('Ver todas as datas previstas',{exact:true}).click();
    await page.locator('#obs_impacto-calendario_metodologia_impacto tbody tr').first().waitFor();
    await page.waitForFunction(()=>document.querySelectorAll('#obs_impacto-calendario_metodologia_impacto tbody tr').length===5);
    await defs.getByRole('tab',{name:'Modelo e cuidados'}).click();
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-card_modelo_estatistico').textContent.includes('dados$ponto'));
    await main.locator('a').filter({hasText:'Desenho'}).click();
    await page.locator('#obs_impacto-desenho_observacional img[src]').waitFor({state:'visible'});
    console.log(percent + '% · desenho e tabelas');
    await studio.getByRole('tab',{name:'Tabelas de coleta'}).click();
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-badge_total_uas').textContent.includes('120 linhas'));
    await page.locator('#obs_impacto-tabela_tidy_coleta table:visible').first().waitFor({state:'visible'});
    const headers=await page.locator('#obs_impacto-tabela_tidy_coleta').innerText();
    assert.ok(headers.includes('ponto') && headers.includes('clorofila'));
    await capture('tabelas');
    await main.locator('a').filter({hasText:'Resumo'}).click();
    await page.locator('#obs_impacto-resumo_observacional_tabela table').waitFor({state:'visible'});
    await page.waitForFunction(()=>document.querySelector('#obs_impacto-resumo_observacional_tabela tbody tr:last-child td:last-child')?.textContent.trim()==='120');
    await studio.getByRole('tab',{name:'Definições'}).click();
    await defs.getByRole('tab',{name:'Pergunta, sítios e respostas'}).click();
    for(const [id,value] of Object.entries(values)) assert.equal(await page.locator('#obs_impacto-'+id).inputValue(),value);
    await defs.getByRole('tab',{name:'Protocolo e calendário'}).click();
    for(const [id,value] of Object.entries(protocol)) assert.equal(await page.locator('#obs_impacto-'+id).inputValue(),value);
    await defs.getByRole('tab',{name:'Metodologia'}).click();
    assert.equal(await page.locator('#obs_impacto-impacto_registro').inputValue(),'Plano revisado antes da coleta.');

    // Uma só seleção, campos pertinentes e preservação ao alternar variantes.
    for (const [variant, lines] of [['ci',72], ['ba',40], ['baci',120]]) {
      await studio.getByRole('tab',{name:'Tipo'}).click();
      assert.equal(await studio.locator('select[id$="-tipo_impacto"]').count(),1);
      assert.equal(await studio.locator('#obs_impacto-analises_previstas:visible').count(),0);
      await page.locator('#obs_impacto-tipo_impacto').selectOption(variant);
      await studio.getByRole('tab',{name:'Definições'}).click();
      await defs.getByRole('tab',{name:'Escalas de amostragem'}).click();
      await page.waitForFunction(n=>document.querySelectorAll('.obs-areas-tabela tbody tr').length===n,variant==='ba'?1:3);
      assert.equal(await page.locator('.obs-areas-tabela tbody tr').count(),variant==='ba'?1:3);
      assert.equal(await page.locator('#obs_impacto-escala_tabela').isVisible(),false);
      await defs.getByRole('tab',{name:'Protocolo e calendário'}).click();
      assert.equal(await page.locator('#obs_impacto-impacto_antes').isVisible(),variant!=='ci');
      await defs.getByRole('tab',{name:'Modelo e cuidados'}).click();
      await page.waitForFunction(v=>document.querySelector('#obs_impacto-card_modelo_estatistico h6').textContent.startsWith(v.toUpperCase()+' —'),variant);
      assert.equal(await page.locator('#obs_impacto-card_modelo_estatistico pre:visible').count(),0);
      await studio.getByRole('tab',{name:'Tabelas de coleta'}).click();
      await page.waitForFunction(n=>document.querySelector('#obs_impacto-badge_total_uas').textContent.includes(n+' linhas'),lines);
      await studio.getByRole('tab',{name:'Resumo'}).click();
      await page.locator('#obs_impacto-resumo_observacional_tabela table').waitFor();
      await page.waitForFunction(n=>Number(document.querySelector('#obs_impacto-resumo_observacional_tabela tbody tr:last-child td:last-child')?.textContent.trim())===n,lines);
      if(zoom===.75) {
        for(const [id,ext] of [['baixar_planilha','xlsx'],['baixar_relatorio','docx']]) {
          const [download]=await Promise.all([page.waitForEvent('download'), page.locator('#obs_impacto-'+id).click()]);
          assert.equal(await download.failure(),null);
          await download.saveAs(path.join(destination,variant+'.'+ext));
        }
      }
      await studio.getByRole('tab',{name:'Definições'}).click();
    }
    await defs.getByRole('tab',{name:'Pergunta, sítios e respostas'}).click();
    await page.locator('#obs_impacto-ir_escalas').click();
    await page.locator('#obs_impacto-area_A001_sitios').waitFor({state:'visible'});
    assert.equal(await page.locator('#obs_impacto-area_A001_sitios').inputValue(),'4');
    assert.equal(await page.locator('#obs_impacto-area_A002_nome').inputValue(),'Referência norte');
    const {windowId}=await session.send('Browser.getWindowForTarget');
    for(const width of [1024,740]) {
      await session.send('Browser.setWindowBounds',{windowId,bounds:{width:width+22,height:898}});
      for(const [name,shot] of [['Escalas de amostragem','escalas'],['Metodologia','metodologia']]) {
        await defs.getByRole('tab',{name}).click();
        if(name==='Metodologia') await page.waitForFunction(()=>document.querySelector('#obs_impacto-texto_metodologia_artigo').textContent.includes('Delineamento: BACI'));
        const layout=await studio.locator('.obs-planejamento-grade:visible').evaluate(el=>{
          const boxes=Array.from(el.children).map(child=>child.getBoundingClientRect());
          return {separate:boxes[0].right<=boxes[1].left || boxes[0].bottom<=boxes[1].top,
            overflow:document.documentElement.scrollWidth-innerWidth};
        });
        assert.ok(layout.separate,'Colunas sem sobreposição na largura '+width);
        assert.ok(layout.overflow<=1,'Sem rolagem horizontal na página.');
        await capture(shot+'-estreita-'+width);
      }
      await main.getByRole('tab',{name:'Resumo'}).click();
      const responsive=await studio.evaluate(el=>{
        const wrap=el.querySelector('.obs-impacto-tabela-scroll'), buttons=el.querySelector('.obs-impacto-exportacoes');
        const links=Array.from(buttons.querySelectorAll('a')).map(link=>link.getBoundingClientRect().toJSON());
        return {width:el.getBoundingClientRect().width,overflow:document.documentElement.scrollWidth-innerWidth,
          wrap:wrap.getBoundingClientRect().toJSON(),table:wrap.querySelector('table').getBoundingClientRect().toJSON(),
          buttons:buttons.getBoundingClientRect().toJSON(),links,
          colors:Array.from(buttons.querySelectorAll('a')).map(link=>({background:getComputedStyle(link).backgroundColor,color:getComputedStyle(link).color}))};
      });
      assert.ok(responsive.overflow<=1,'Tabela rola só dentro de seu contêiner.');
      assert.ok(responsive.wrap.bottom<responsive.buttons.top,'Botões abaixo da tabela.');
      assert.ok(Math.abs(responsive.links[0].height-responsive.links[1].height)<1,'Botões com alturas iguais.');
      assert.deepEqual(responsive.colors,[{background:'rgb(35, 119, 68)',color:'rgb(255, 255, 255)'},{background:'rgb(21, 93, 154)',color:'rgb(255, 255, 255)'}]);
      if(responsive.width<=540) assert.ok(responsive.links[0].bottom<responsive.links[1].top,'Botões empilhados.');
      report.screens.push({screen:'Resumo',physicalWidth:width,...responsive});
      await capture('resumo-estreita-'+width);
      await main.getByRole('tab',{name:'Definições'}).click();
    }
    assert.deepEqual(errors, []);
    console.log('OK: cinco subabas e três variantes, duas colunas, atualizacoes e valores preservados em ' + percent + '%');
    return report;
  } catch (error) {
    await page.screenshot({ path: path.join(destination, 'falha-' + percent + '.png') }).catch(() => {});
    throw error;
  } finally { await browser.close(); }
}

(async () => {
  const reports = [];
  for (const zoom of (process.argv.includes('--100') ? [1] : [.75, 1])) {
    const report=await checkZoom(zoom);
    reports.push(report);
    fs.writeFileSync(path.join(destination,'medidas-'+report.zoom+'.json'),JSON.stringify(report,null,2));
  }
  fs.writeFileSync(path.join(destination, 'medidas.json'), JSON.stringify(reports, null, 2));
})().catch(error => { console.error(error); process.exitCode = 1; });
