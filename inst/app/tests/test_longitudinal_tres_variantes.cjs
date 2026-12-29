const {chromium}=require('playwright');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const out=path.resolve('outputs/longitudinal-tres-variantes');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const measurements=[];
 for(const zoom of (process.argv[2]==='100'?[1]:[1,.75])){
  const profile=fs.mkdtempSync(path.join(out,'chrome-'));
  fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const context=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1595,898']});
  const page=context.pages()[0];page.setDefaultTimeout(90000);
  const jsErrors=[];page.on('pageerror',e=>jsErrors.push(e.message));
  await page.goto(process.env.TRILHA_TEST_URL||'http://127.0.0.1:4639',{waitUntil:'domcontentloaded'});
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Longitudinal'}).click();
  const field=id=>page.locator('#obs_longitudinal-'+id);
  const root=page.locator('[data-obs-delineamento="longitudinal"]');
  await field('tipo_longitudinal').waitFor();
  for(const v of ['um_fator','sitios_identificados','entrada_escalonada']){
   await root.locator('a[role="tab"]').filter({hasText:'Tipo'}).first().click();
   await field('tipo_longitudinal').selectOption(v);await page.waitForTimeout(1100);
   // A figura é uma imagem ou um SVG, conforme o tipo.
   const figura=async()=>{const f=field('longitudinal_figura').locator(':is(img,svg):visible').first();await f.waitFor();await page.waitForFunction(e=>e.tagName!=='IMG'||(e.complete&&e.naturalWidth>0),await f.elementHandle());};
   await figura();
   await page.screenshot({path:`${out}/${v}-${zoom*100}.png`,fullPage:true});
   // O exemplo aplicado agora fica nas abas da própria figura.
   for(const aba of await field('longitudinal_figura').locator('ul.nav a').all()){await aba.click();await page.waitForTimeout(400);await figura();}
   assert.equal(await field('tipo_longitudinal').inputValue(),v);
   for(const tab of ['Definições','Grupos e Quantidades','Momentos e unidade','Plano de Coletas e Medições','Metodologia','Texto metodológico','Modelos e cuidados','Desenho','Tabelas de coleta','Resumo']){
    const t=root.locator('a[role="tab"]:visible').filter({hasText:tab}).first();
    await t.click();await page.waitForTimeout(650);
    if(tab==='Plano de Coletas e Medições') await field('var_nome_1').waitFor({state:'visible'});
    if(tab==='Grupos e Quantidades') {
     if(v==='entrada_escalonada'){
      // O exemplo de cultivo tem dois grupos; as três quantidades do aluno ficam, e a tela pede o acerto.
      await field('long_totais').getByText('São 2 grupos').waitFor();
      assert.equal(await field('long_quantidades').inputValue(),'2, 3, 4');
      await field('long_quantidades').fill('3, 4');await field('long_quantidades').press('Tab');
     }
     await page.waitForFunction(()=>document.querySelector('#obs_longitudinal-long_totais')?.textContent.includes('UAs distintas'));
     if(v==='um_fator') {
      await field('long_quantidades').fill('2, 3, 4');await field('long_quantidades').press('Tab');
      await page.waitForFunction(()=>document.querySelector('#obs_longitudinal-long_totais')?.textContent.includes('9 UAs distintas'));
     }
    }
    if(tab==='Resumo') await root.locator('#obs_longitudinal-resumo_observacional_tabela table').waitFor();
    if(tab==='Tabelas de coleta') {
     await root.locator('a[role="tab"]:visible').filter({hasText:/^Coleta$/}).click();
     await field('tabela_tidy_coleta').locator('table').first().waitFor();
    }
    await page.waitForFunction(()=>![...document.querySelectorAll('[data-obs-delineamento="longitudinal"] .recalculating')].some(e=>e.getClientRects().length));
    const data=await root.evaluate(el=>{
     const vis=e=>!!e.getClientRects().length,rect=e=>e.getBoundingClientRect().toJSON();
     const grid=[...el.querySelectorAll('.obs-layout-grade')].find(vis);
     return {errors:[...el.querySelectorAll('.shiny-output-error')].filter(vis).map(e=>e.textContent),
      panels:grid?[...grid.children].map(rect):[],limited:!!grid?.hasAttribute('data-obs-limitado'),
      overflow:document.documentElement.scrollWidth>innerWidth+1,window:[innerWidth,innerHeight],
      inputs:[...el.querySelectorAll('input,textarea,select')].filter(vis).map(e=>({id:e.id,...rect(e)}))};
    });
    measurements.push({zoom,v,tab,...data});
    assert.deepEqual(data.errors,[],`${v}/${tab}`);assert.equal(data.overflow,false,`${v}/${tab} overflow`);
    if(data.panels.length===2)for(const k of ['width','height','top','bottom'])assert.ok(Math.abs(data.panels[0][k]-data.panels[1][k])<2,`${tab} ${k}`);
    await page.screenshot({path:`${out}/${v}-${tab.replaceAll(' ','_')}-${zoom*100}.png`,fullPage:true});
    // Subtabs of the full-width collection area.
    if(tab==='Tabelas de coleta')for(const name of ['Unidades e características de partida','Calendário previsto','Orientações']){
      const sub=root.locator('a[role="tab"]:visible').filter({hasText:name}).first();
      if(await sub.count()){await sub.click();await page.waitForTimeout(400);}
    }
   }
  }
  assert.deepEqual(jsErrors,[]);await context.close();
 }
 const previous=process.argv[2]==='100'&&fs.existsSync(`${out}/medidas.json`)?JSON.parse(fs.readFileSync(`${out}/medidas.json`)).filter(x=>x.zoom!==1):[];
 fs.writeFileSync(`${out}/medidas.json`,JSON.stringify([...previous,...measurements],null,2));
 console.log('OK: variantes, exemplos, abas e subabas, painéis e zoom nativo 100%/75%.');
})().catch(e=>{console.error(e);process.exit(1)});

