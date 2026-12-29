const {chromium}=require('playwright');
const fs=require('node:fs'),assert=require('node:assert/strict'),path=require('node:path');
(async()=>{
 const out='outputs/impacto-reorganizacao';fs.mkdirSync(out,{recursive:true});const report=[];
 for(const zoom of [.75,1]) {
  const profile=fs.mkdtempSync(path.resolve(out,'chrome-'));fs.mkdirSync(path.join(profile,'Default'));fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1595,898']});
  const page=browser.pages()[0];page.setDefaultTimeout(30000);const errors=[];page.on('pageerror',e=>errors.push(e.message));
  for(let attempt=0;;attempt++){try{await page.goto(process.env.TRILHA_TEST_URL||'http://127.0.0.1:4660');break;}catch(e){if(attempt>=20)throw e;await page.waitForTimeout(500);}}await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:90000});await page.locator('#main_navbar a[data-value="Estudos de impacto"]').evaluate(e=>e.click());await page.locator('#obs_impacto-tipo_impacto.shiny-bound-input').waitFor({timeout:60000});
  const root=page.locator('.obs-estudio-impacto');const tab=async name=>{await root.locator('a[role=tab]:visible').filter({hasText:new RegExp('^\\s*'+name+'\\s*$')}).first().click();await page.waitForTimeout(600);};
  for(const v of ['ba','ci','baci','baci_assimetrico']) {
   await tab('Tipo');await page.locator('#obs_impacto-tipo_impacto').selectOption(v);await page.waitForTimeout(1200);
   assert.equal(await root.locator('img:visible,svg[role=img]:visible').count(),2,'Hierarquia no espaço e no tempo');
   assert.ok(await root.locator('img:visible').evaluateAll(xs=>xs.every(x=>x.complete&&x.naturalWidth>0)));
   await tab('Definições');
   for(const sub of ['Pergunta e locais','Sítios e subamostras','Campanhas e medições']) {
    await tab(sub);await page.waitForTimeout(500);
    const r=await root.evaluate(root=>{
     const visible=x=>x.getClientRects().length>0;
     const grids=[...root.querySelectorAll('.obs-layout-grade')].filter(visible);
     const panes=[...root.querySelectorAll('.obs-layout-painel')].filter(visible).map(x=>{const b=x.getBoundingClientRect();return {width:b.width,height:b.height,bottom:b.bottom};});
     const error=[...root.querySelectorAll('.shiny-output-error')].filter(visible).map(x=>x.textContent);
     return {grids:grids.length,panes,error,window:innerHeight,overflow:document.documentElement.scrollWidth-innerWidth};
    });report.push({zoom,v,sub,...r});assert.deepEqual(r.error,[]);assert.ok(r.overflow<3);assert.equal(r.grids,1);assert.equal(r.panes.length,2);assert.ok(Math.abs(r.panes[0].width-r.panes[1].width)<1);assert.ok(Math.abs(r.panes[0].height-r.panes[1].height)<1);assert.ok(r.window-r.panes[0].bottom>=16&&r.window-r.panes[0].bottom<25);
    await page.screenshot({path:`${out}/${v}-${sub.split(' ')[0]}-${zoom*100}.png`});
   }
   await tab('Desenho');await root.locator('[id$=impacto_desenho_editavel] svg').waitFor({state:'visible',timeout:90000});assert.equal(await root.locator('#obs_impacto-impacto_desenho_editavel svg').count(),1);
   await tab('Tabelas de coleta');await tab('Sítio × campanha');assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
   await tab('Metodologia');await tab('Modelo e cuidados');assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
   await tab('Resumo');assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
  }
  // Edição real: nomes e unidades sobrevivem à alteração da quantidade de respostas.
  await tab('Definições');await tab('Campanhas e medições');
  await root.locator('button').filter({hasText:'Editar variáveis e unidades'}).click();
  assert.equal(await page.locator('#obs_impacto-var_nome_1').inputValue(),'');
  await page.locator('#obs_impacto-var_nome_1').fill('Captura');await page.locator('#obs_impacto-var_unidade_1').fill('ind.');await page.locator('#obs_impacto-var_unidade_1').press('Tab');
  await page.locator('dialog[open] button').filter({hasText:'Fechar'}).click();
  await page.locator('#obs_impacto-n_vars_resposta').fill('3');await page.locator('#obs_impacto-n_vars_resposta').press('Tab');await page.waitForTimeout(700);
  await root.locator('button').filter({hasText:'Editar variáveis e unidades'}).click();assert.equal(await page.locator('#obs_impacto-var_nome_1').inputValue(),'Captura');
  await page.locator('dialog[open] button').filter({hasText:'Fechar'}).click();
  // Datas vazias, sem completar automaticamente o evento com a data de hoje.
  await page.locator('#obs_impacto-impacto_datas_definidas').check();
  assert.equal(await page.locator('#obs_impacto-impacto_inicio input').inputValue(),'');
  assert.equal(await page.locator('#obs_impacto-impacto_primeira_antes input').inputValue(),'');
  assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
  await page.screenshot({path:`${out}/datas-pendentes-${zoom*100}.png`});
  assert.deepEqual(errors,[]);await browser.close();
 }
 fs.writeFileSync(out+'/medidas.json',JSON.stringify(report,null,2));console.log('INTERFACE_OK');
})().catch(e=>{console.error(e);process.exit(1)});
