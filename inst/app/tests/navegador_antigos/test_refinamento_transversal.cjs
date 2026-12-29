/* Com o app aberto: node inst/app/tests/test_refinamento_transversal.cjs URL */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');
const destination = path.resolve(__dirname, '../../../outputs/transversal-revisado');
fs.mkdirSync(destination, {recursive:true});
const url = process.argv[2] || 'http://127.0.0.1:4635';

async function check(zoom, width=1462) {
  const suffix = Math.round(zoom*100)+'-'+width;
  const profile = fs.mkdtempSync(path.join(destination,'chrome-'));
  fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'), JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser = await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},1000`]});
  const page = browser.pages()[0];
  page.setDefaultTimeout(120000);
  const errors=[];
  page.on('pageerror', e=>{errors.push(e.message); console.error('Navegador:',e.message);});
  const prefix = '#obs_transversal_comparativo-';
  const field = id=>page.locator(prefix+id);
  const main = field('etapas');
  const defs = field('definicoes_transversal');
  async function tab(name) {await main.locator(':scope > li > a').filter({hasText:name}).click();}
  async function sub(name) {
    const metodo=['Metodologia','Modelo e cuidados'].includes(name);
    await tab(metodo?'Metodologia':'Definições');
    const rotulo=name==='Metodologia'?'Texto metodológico':name==='Pergunta, grupos e respostas'?'Grupos e Quantidades':name;
    await field(metodo?'metodologia_transversal':'definicoes_transversal').locator(':scope > li > a').filter({hasText:rotulo}).click();
  }
  async function fill(id,value) {await field(id).fill(value); await field(id).press('Tab');}
  async function select(id,value) {
    await field(id).evaluate((el,v)=>{if(el.selectize) el.selectize.setValue(v);else {el.value=v;el.dispatchEvent(new Event('change',{bubbles:true}));}},value);
  }
  async function idle() {
    // O input pode estar no atraso de envio antes de a sessão sinalizar busy.
    await page.waitForTimeout(500);
    await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));
    await page.waitForTimeout(150);
    await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));
    await page.waitForFunction(()=>[...document.querySelectorAll('.obs-transversal .recalculating')].every(el=>!el.getClientRects().length));
  }
  async function shot(name,validation=false) {
    await idle();
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),name+': rolagem horizontal da página');
    const bad=await page.locator('.obs-transversal').evaluate(root=>[...root.querySelectorAll('input:not([type=hidden]),select,textarea')].filter(el=>el.getClientRects().length && getComputedStyle(el).visibility!=='hidden').filter(el=>el.getBoundingClientRect().right>innerWidth+1).map(el=>el.id));
    assert.deepEqual(bad,[],name+': campos fora da largura');
    if (!validation) assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0,name+': erro reativo');
    await page.screenshot({path:path.join(destination,`${name}-${suffix}.png`),fullPage:true});
    console.log('OK',suffix,name);
  }
  try {
    const deadline=Date.now()+90000;
    for (;;) { try {await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}
      catch(e) {if(!e.message.includes('ERR_CONNECTION_REFUSED') || Date.now()>deadline)throw e;await page.waitForTimeout(500);} }
    await page.locator('#main_navbar.shiny-bound-input').waitFor();
    await page.evaluate(()=>document.fonts.ready);
    assert.ok(Math.abs(await page.evaluate(()=>devicePixelRatio)-zoom)<.001,'Zoom nativo do navegador');
    await page.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua pesquisa'}).click();
    await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
    await main.locator(':scope > li > a').first().waitFor({timeout:120000});
    assert.deepEqual((await main.locator(':scope > li > a').allTextContents()).map(t=>t.trim()),['Tipo','Definições','Desenho','Tabelas de coleta','Metodologia','Resumo','Conceitos de apoio']);
    if(process.env.CHECK_DRAWINGS_ONLY) {
      await tab('Definições');
      await fill('pergunta','A salinidade difere entre os habitats?');
      await fill('fator_nome','habitat');await fill('fator_niveis','Manguezal, Praia');
      await select('tipo_unidade','naturais');await fill('unidade_item','garrafa de água (1 L)');
      await sub('Plano de Coletas e Medições'); await field('var_nome_2').waitFor();
      await fill('var_nome_1','salinidade');await fill('var_unidade_1','PSU');
      await fill('var_nome_2','temperatura');await fill('var_unidade_2','°C');
      await sub('Grupos e Quantidades');await field('uas_grupo_2').waitFor();
      await fill('local_periodo','Estuário do Caeté, setembro de 2027');
      await fill('criterios_coleta','Selecionar unidades elegíveis em cada habitat.');
      await fill('procedimentos_coleta','Conservar a amostra e medir a salinidade conforme o protocolo.');
      await fill('uas_grupo_1','3');await fill('uas_grupo_2','4');
      await field('amostras_compostas').check();await field('composicao_ua').selectOption('pool');await field('pool_grupo_1').waitFor({state:'visible'});
      await fill('pool_grupo_1','2');await fill('pool_grupo_2','1');
      await field('protocolo_pool').evaluate(e=>{const d=e.closest('details');if(d)d.open=true;});await fill('protocolo_pool','Cada item contribuirá com 50 mL; cada item integrará uma única UA.');
      await field('repeticoes_bancada').check();await field('origem_lotes').check();
      await sub('Modelo e cuidados');
      await fill('analise_planejada_transversal','Comparar a salinidade entre habitats considerando origem e composição das UAs.');
      await tab('Desenho');await field('esquema_transversal').locator('img[src]').waitFor();await shot('07-desenho-pool');
      if(process.env.UPDATE_DRAWING_DOWNLOADS && zoom===1 && width===1462) {
        await tab('Resumo');
        for(const [id,name] of [['baixar_planilha','coleta'],['baixar_relatorio','metodologia']]) {
          const pending=page.waitForEvent('download');await field(id).click();const download=await pending;
          await download.saveAs(path.join(destination,`${name}-${suffix}.${id==='baixar_planilha'?'xlsx':'docx'}`));
        }
      }
      await tab('Tipo');await field('tipo_transversal').selectOption('tempo_fator');
      await tab('Definições');await sub('Grupos e Quantidades');
      await fill('ocasioes_transversal','Seca, Chuva');await select('unidades_tempo','novas');
      await tab('Desenho');await field('esquema_transversal').locator('img[src]').waitFor();await shot('13-tempo-desenho');
      await tab('Tipo');await field('tipo_transversal').selectOption('sitios_categorias');
      await tab('Definições');await sub('Grupos e Quantidades');await select('tipo_unidade','estacao');
      await sub('Plano de Coletas e Medições');await field('sitios_categoria_2').waitFor();
      await fill('sitios_categoria_1','M1, M2, M3');await fill('sitios_categoria_2','P1, P2, P3, P4');
      await tab('Desenho');await field('esquema_transversal').locator('img[src]').waitFor();await shot('17-sitios-desenho');
      return;
    }
    await shot('01-tipo');
    for (const variant of ['dois_fatores','sitios_categorias','tempo_fator']) {
      await field('tipo_transversal').selectOption(variant); await idle(); await shot('tipo-'+variant);
    }
    await field('tipo_transversal').selectOption('um_fator');
    await tab('Definições');
    assert.deepEqual((await defs.locator(':scope > li > a').allTextContents()).map(t=>t.trim()),['Grupos e Quantidades','Plano de Coletas e Medições']);
    assert.deepEqual((await field('metodologia_transversal').locator(':scope > li > a').allTextContents()).map(t=>t.trim()),['Texto metodológico','Modelo e cuidados']);
    await fill('pergunta','A salinidade difere entre os habitats?');
    await fill('fator_nome','habitat'); await fill('fator_niveis','Manguezal, Praia');
    await select('tipo_unidade','naturais');
    await fill('unidade_item','garrafa de água (1 L)');
    await sub('Plano de Coletas e Medições'); await field('var_nome_2').waitFor();
    await fill('var_nome_1','salinidade'); await fill('var_unidade_1','PSU');
    await fill('var_nome_2','temperatura'); await fill('var_unidade_2','°C');
    await field('adicionar_resposta').click(); await field('var_nome_3').waitFor({state:'attached'});
    assert.equal(await field('var_nome_1').inputValue(),'salinidade');
    await field('remover_resposta').click(); await field('var_nome_3').waitFor({state:'detached'});
    assert.equal(await field('var_nome_1').inputValue(),'salinidade');
    await shot('02-pergunta');
    assert.equal(await field('comparacao_ambiental').isVisible(),false);
    await sub('Plano de Coletas e Medições');
    assert.equal(await field('espacamento_minimo_m').isVisible(),false);
    await fill('local_periodo','Estuário do Caeté, setembro de 2027');
    await fill('criterios_coleta','Selecionar unidades elegíveis em cada habitat.');
    await fill('procedimentos_coleta','Conservar a amostra e medir a salinidade conforme o protocolo.');
    await sub('Grupos e Quantidades'); await field('uas_grupo_2').waitFor();
    await fill('uas_grupo_1','3'); await fill('uas_grupo_2','4');
    await shot('03-protocolo-individual');
    await field('amostras_compostas').check();await field('composicao_ua').selectOption('pool');
    await field('pool_grupo_1').waitFor({state:'visible'});
    await fill('pool_grupo_1','2'); await fill('pool_grupo_2','1');
    await field('protocolo_pool').evaluate(e=>{const d=e.closest('details');if(d)d.open=true;});await fill('protocolo_pool','Cada item contribuirá com 50 mL; cada item integrará uma única UA.');
    await sub('Plano de Coletas e Medições'); await field('repeticoes_bancada').check(); await field('origem_lotes').check(); await sub('Grupos e Quantidades');
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-alerta_pool_diagnostico').innerText.includes('10 unidades físicas'));
    await shot('04-protocolo-pool');
    await field('amostras_compostas').uncheck(); await idle();
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-alerta_pool_diagnostico').innerText.includes('7 unidades físicas'));
    await field('amostras_compostas').check();await field('composicao_ua').selectOption('pool'); await idle();
    assert.equal(await field('pool_grupo_1').inputValue(),'2');
    await sub('Metodologia');
    await field('texto_metodologia_artigo').waitFor();
    await idle();
    let method = await field('texto_metodologia_artigo').innerText();
    assert.ok(method.includes('7 unidades amostrais') && method.includes('50 mL') && method.includes('salinidade (PSU)'));
    assert.ok(!method.includes('Análise planejada'));
    assert.equal(await page.locator('.obs-transversal-metodo').evaluate(el=>getComputedStyle(el).columnCount),'auto');
    await page.getByRole('button',{name:'Copiar metodologia',exact:true}).click();
    assert.ok(await page.getByRole('button',{name:'Metodologia copiada',exact:true}).isVisible());
    await shot('05-metodologia');
    await sub('Modelo e cuidados'); await field('card_modelo_estatistico p').first().waitFor();
    await fill('analise_planejada_transversal','Comparar a salinidade entre habitats considerando origem e composição das UAs.');
    await idle();
    const care = await field('cuidados_transversal_ui').innerText();
    for (const word of ['Pools de tamanhos diferentes','bancada','lote']) assert.ok(care.includes(word));
    await shot('06-modelo-cuidados');
    await tab('Desenho'); await field('esquema_transversal').locator('img[src]').waitFor(); await shot('07-desenho-pool');
    await tab('Tabelas de coleta'); await field('tabela_tidy_coleta').locator('table:visible').first().waitFor();
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-badge_total_uas').innerText.includes('7 UAs'));
    await shot('08-coleta');
    await tab('Resumo'); await shot('09-resumo');
    if(width===1462) {
      for(const [id,name] of [['baixar_planilha','coleta'],['baixar_relatorio','metodologia']]) {
        const downloadPromise=page.waitForEvent('download',{timeout:120000}); await field(id).click();
        const download=await downloadPromise; await download.saveAs(path.join(destination,`${name}-${suffix}.${id==='baixar_planilha'?'xlsx':'docx'}`));
      }
    }
    await tab('Definições'); await sub('Grupos e Quantidades');
    assert.equal(await field('pergunta').inputValue(),'A salinidade difere entre os habitats?');
    await select('tipo_unidade','estacao');
    await sub('Plano de Coletas e Medições'); await field('espacamento_minimo_m').waitFor({state:'visible'});
    await fill('espacamento_minimo_m','200');
    await page.locator('.obs-localizacao-transversal summary').click();
    await fill('justificativa_espacamento','Distância definida no piloto de hidrodinâmica.');
    await field('registrar_coordenadas').check(); await shot('10-estacoes');
    await tab('Tipo'); await field('tipo_transversal').selectOption('dois_fatores');
    await tab('Definições'); await sub('Grupos e Quantidades');
    await fill('fator2_nome','sexo'); await fill('fator2_niveis','Fêmea, Macho');
    await sub('Grupos e Quantidades'); await field('uas_combinacao_4').waitFor();
    await shot('11-dois-fatores');
    await tab('Tipo'); await field('tipo_transversal').selectOption('tempo_fator');
    await tab('Definições'); await sub('Grupos e Quantidades');
    assert.equal(await field('fator2_nome').isVisible(),false);
    await fill('ocasioes_transversal','Seca, Chuva'); await select('unidades_tempo','novas');
    await shot('12-tempo-novas');
    await tab('Desenho'); await field('esquema_transversal').locator('img[src]').waitFor(); await shot('13-tempo-desenho');
    await tab('Definições'); await select('unidades_tempo','repetidas');
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-aviso_tempo_transversal').innerText.includes('Longitudinal'));
    await shot('14-tempo-repetidas');
    await tab('Tabelas de coleta'); await idle();
    await page.waitForFunction(()=>document.querySelector('.obs-transversal').innerText.includes('Longitudinal comparativo'));
    assert.equal(await field('tabela_tidy_coleta').locator('table:visible').count(),0);
    await shot('tempo-coleta-reenquadrar',true);
    await tab('Tipo'); await field('tipo_transversal').selectOption('sitios_categorias');
    await tab('Definições'); await sub('Plano de Coletas e Medições');
    await field('sitios_categoria_2').waitFor();
    await fill('sitios_categoria_1','M1, M2, M3'); await fill('sitios_categoria_2','P1, P2, P3, P4');
    await shot('15-sitios');
    await sub('Metodologia'); await idle();
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-texto_metodologia_artigo').innerText.includes('M1, M2, M3'));
    await shot('16-sitios-metodologia');
    await tab('Desenho'); await field('esquema_transversal').locator('img[src]').waitFor(); await shot('17-sitios-desenho');
    await tab('Tabelas de coleta'); await idle();
    await page.waitForFunction(()=>document.querySelector('#obs_transversal_comparativo-tabela_tidy_coleta').innerText.includes('M1'));
    await shot('18-sitios-coleta');
    assert.deepEqual(errors,[]);
  } catch(error) {await page.screenshot({path:path.join(destination,'falha-'+suffix+'.png'),fullPage:true}).catch(()=>{});throw error;}
  finally {await browser.close();if(path.dirname(profile)===destination) fs.rmSync(profile,{recursive:true,force:true});}
}
function gallery() {
  const labels={'01-tipo':'Tipo','02-pergunta':'Pergunta, grupos e respostas','03-protocolo-individual':'Unidades individuais',
    '04-protocolo-pool':'Amostras compostas e pools desiguais','05-metodologia':'Metodologia copiável','06-modelo-cuidados':'Planejamento da análise e cuidados',
    '07-desenho-pool':'Desenho do plano','08-coleta':'Tabela de coleta','09-resumo':'Resumo e pendências','10-estacoes':'Estações e localização',
    '11-dois-fatores':'Dois fatores cruzados','12-tempo-novas':'Tempo: unidades novas','13-tempo-desenho':'Desenho com ocasiões',
    '14-tempo-repetidas':'Tempo: acompanhamento das mesmas unidades','15-sitios':'Sítios vinculados às categorias',
    '16-sitios-metodologia':'Metodologia com sítios identificados','17-sitios-desenho':'Desenho dos sítios','18-sitios-coleta':'Coleta por sítio',
    'tipo-dois_fatores':'Tipo: dois fatores','tipo-sitios_categorias':'Tipo: sítios dentro das categorias','tipo-tempo_fator':'Tipo: tempo',
    'tempo-coleta-reenquadrar':'Reenquadramento antes de gerar a coleta'};
  const cards=Object.entries(labels).map(([key,label])=>`<section id="${key}"><h2>${label}</h2><a class="original" target="_blank"><img loading="lazy" data-key="${key}" alt="${label}"></a></section>`).join('');
  const html=`<!doctype html><html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Transversal comparativo — telas revisadas</title>
  <style>body{margin:0;background:#f3f7f9;color:#0f3b5f;font:16px system-ui,sans-serif}header,main{max-width:1400px;margin:auto;padding:24px}header{background:#fff}h1{font-size:28px;margin:0 0 12px}p{line-height:1.5}nav{display:flex;gap:12px;flex-wrap:wrap;margin:16px 0}a{color:#246c7c}section{background:white;border:1px solid #dbe5e8;border-radius:10px;padding:16px;margin:20px 0}h2{font-size:20px}img{width:100%;height:auto;display:block}select{font:inherit;border:1px solid #2e7d8f;padding:8px;border-radius:6px}label{font-weight:600}small{display:block;color:#596e7b}</style>
  <header><h1>Transversal comparativo</h1><p>Telas revisadas nas quatro variantes, com unidades individuais, pools desiguais, estações e acompanhamento temporal.</p>
  <label for="view">Visualização: </label><select id="view"><option value="100-1462">Zoom 100% · janela ampla</option><option value="75-1462">Zoom 75% · janela ampla</option><option value="100-1000">Zoom 100% · janela reduzida</option></select>
  <nav><a href="#02-pergunta">Definições</a><a href="#05-metodologia">Metodologia</a><a href="#10-estacoes">Estações</a><a href="#12-tempo-novas">Tempo</a><a href="#15-sitios">Sítios</a><a href="coleta-100-1462.xlsx">Exemplo Excel</a><a href="metodologia-100-1462.docx">Exemplo Word</a></nav><small>Clique em uma captura para abrir o arquivo original. Os dados das capturas são exemplos de conferência.</small></header><main>${cards}</main>
  <script>const view=document.getElementById('view');function show(){document.querySelectorAll('img[data-key]').forEach(img=>{img.src=img.dataset.key+'-'+view.value+'.png';img.parentElement.href=img.src})}view.addEventListener('change',show);show();</script></html>`;
  fs.writeFileSync(path.join(destination,'index.html'),html);
  fs.writeFileSync(path.join(destination,'verificacao.json'),JSON.stringify({status:'aprovado',zooms:[75,100],larguras:[1462,1000],variantes:['um_fator','dois_fatores','sitios_categorias','tempo_fator'],capturas:Object.keys(labels).length*3},null,2));
}
(async()=>{await Promise.all([check(.75),check(1)]);await check(1,1000);if(!process.env.CHECK_DRAWINGS_ONLY) gallery();})().catch(e=>{console.error(e);process.exitCode=1;});
