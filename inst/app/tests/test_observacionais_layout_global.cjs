/* Interface nativa: cinco famílias, onze configurações do catálogo e quatro frequências,
   zoom 75%/100%, sidebar aberta/recolhida e estados expansíveis. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/observacionais-layout-global');fs.mkdirSync(out,{recursive:true});
const url=process.argv[2]||'http://127.0.0.1:4636';
const audit=process.argv.includes('--audit');
function validRecord(r){
 if(r?.wide)return r.grids===0&&r.area.width>0&&r.errors.length===0&&r.pageOverflow<2;
 if(!r||r.grids!==1||r.panels.length!==2||r.errors.length||r.scrolls.length||r.pageOverflow>=2)return false;
 const [a,b]=r.panels.map(p=>p.rect);
 return ['width','height','top','bottom'].every(k=>Math.abs(a[k]-b[k])<1)&&r.panels.every(p=>p.content.bottom<=p.rect.bottom-5)&&
  (r.limited?r.notice.includes('Limite desta janela'):r.quantities?
    r.window.height-a.bottom<=60:r.window.height-a.bottom>=16&&r.window.height-a.bottom<=60);
}
const designs=[
 {menu:'Transversal comparativo',id:'obs_transversal_comparativo',input:'tipo_transversal',variants:['um_fator','dois_fatores','sitios_categorias','tempo_fator']},
 {menu:'Longitudinal comparativo',id:'obs_longitudinal',variants:['longitudinal']},
 {menu:'Estudo de gradiente',id:'obs_gradiente',input:'tipo_gradiente',variants:['continuo','dois_eixos','faixas']},
 {menu:'Estudos de impacto',id:'obs_impacto',input:'tipo_impacto',variants:['ci','ba','baci']},
 {menu:'Monitoramento',id:'monitoramento',nav:'abas',variants:['mensal','diaria','semanal','quinzenal']}
].filter(d=>!process.argv.includes('--only-monitoramento')||d.id==='monitoramento');
async function run(zoom){
 const profile=fs.mkdtempSync(path.join(out,'perfil-'+Math.round(zoom*100)+'-'));fs.mkdirSync(path.join(profile,'Default'),{recursive:true});
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1648,1000']});
 const page=browser.pages()[0];page.setDefaultTimeout(90000);const errors=[];
 const reportPath=path.join(out,'medidas-'+Math.round(zoom*100)+(audit?'-audit':'')+'.json');
 const results=process.argv.includes('--resume')&&fs.existsSync(reportPath)?JSON.parse(fs.readFileSync(reportPath,'utf8')):[];
 page.on('pageerror',e=>errors.push(e.message));
 const idle=async()=>{await page.waitForTimeout(250);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));await page.waitForTimeout(150);await page.evaluate(()=>scrollTo(0,0));};
 const session=await browser.newCDPSession(page);
 async function shot(name){const size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));const s=await session.send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});fs.writeFileSync(path.join(out,name+'-'+Math.round(zoom*100)+'.png'),Buffer.from(s.data,'base64'));}
 async function check(name){
  await idle();
  const data=await page.locator('.obs-layout-global:visible').evaluate(root=>{
   const visible=e=>!!e.getClientRects().length,rect=e=>e.getBoundingClientRect().toJSON();
   const grids=[...root.querySelectorAll('.obs-layout-grade')].filter(visible);
   const wide=[...root.querySelectorAll('[data-planejamento-layout="amplo"]')].find(visible);
   if(wide)return{wide:true,area:rect(wide),grids:grids.length,errors:[...root.querySelectorAll('.shiny-output-error')].filter(visible).map(e=>e.textContent).filter(m=>!m.startsWith('Informe datas válidas')),pageOverflow:document.documentElement.scrollWidth-innerWidth};
   const grid=grids[0],panels=grid?[...grid.children].map(p=>({rect:rect(p),content:rect(p.querySelector('.obs-layout-conteudo'))})):[];
   const scrolls=[...root.querySelectorAll('*')].filter(e=>visible(e)&&e.clientWidth>0&&!e.matches('textarea,.selectize-dropdown-content,[style*="overflow-x:auto"],[style*="overflow-x: auto"]')&&['auto','scroll'].some(v=>[getComputedStyle(e).overflowX,getComputedStyle(e).overflowY].includes(v))&&(e.scrollHeight>e.clientHeight+2||e.scrollWidth>e.clientWidth+2)).map(e=>({id:e.id,classes:e.className}));
   const notice=grid?.previousElementSibling;
   const ids=[...root.querySelectorAll('input[id],select[id],textarea[id]')].map(e=>e.id);
   return{grids:grids.length,panels,quantities:grid?.matches('.obs-grupos-quantidades'),limited:grid?.hasAttribute('data-obs-limitado'),notice:notice&&!notice.hidden?notice.textContent:'',removed:[...grid.querySelectorAll('[data-obs-retirado]')].map(n=>n.dataset.obsAuxiliar),duplicateIds:ids.filter((id,i)=>ids.indexOf(id)!==i),window:{width:innerWidth,height:innerHeight,dpr:devicePixelRatio},scrolls,pageOverflow:document.documentElement.scrollWidth-innerWidth,errors:[...root.querySelectorAll('.shiny-output-error')].filter(visible).map(e=>e.textContent).filter(m=>!m.startsWith('Informe datas válidas'))};
  });
  const previous=results.findIndex(r=>r.name===name);
  if(previous<0)results.push({name,...data});else results[previous]={name,...data};
  if(!audit){
   if(data.wide){assert.equal(data.grids,0,name+': área ampla sem dupla de painéis');assert.deepEqual(data.errors,[]);assert.ok(data.pageOverflow<2);return;}
   assert.equal(data.grids,1,name+': uma dupla externa');assert.equal(data.panels.length,2);
   const [a,b]=data.panels.map(p=>p.rect);
   for(const key of ['width','height','top','bottom'])assert.ok(Math.abs(a[key]-b[key])<1,name+': mesma medida '+key);
   assert.ok(data.panels.every(p=>p.content.bottom<=p.rect.bottom-5),name+': conteúdo dentro das bordas');
   if(!data.limited)assert.ok(data.quantities?data.window.height-a.bottom<=60:data.window.height-a.bottom>=16&&data.window.height-a.bottom<=60,name+': base acompanha janela');
   else assert.match(data.notice,/Limite desta janela/);
   assert.deepEqual(data.scrolls,[],name+': sem rolagens internas');assert.ok(data.pageOverflow<2,name+': sem rolagem horizontal');assert.deepEqual(data.errors,[]);
   assert.deepEqual(data.duplicateIds,[],name+': campos únicos');
   for(const removed of data.removed)assert.ok(data.notice.includes(removed),name+': retirada identificada');
  }
 }
 try{
  const deadline=Date.now()+90000;for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  console.log('Página carregada');await page.locator('#main_navbar.shiny-bound-input').waitFor();console.log('Shiny conectado');
  const initialSize=await page.evaluate(()=>({width:innerWidth,height:innerHeight}));
  assert.ok(Math.abs(await page.evaluate(()=>devicePixelRatio)-zoom)<.001);
  for(const design of designs){
   const mainLinks=()=>page.locator('#'+design.id+'-'+(design.nav||'etapas')+' >li >a');
   if(process.argv.includes('--resume')&&design.variants.every(v=>results.some(r=>r.name===design.id+' / '+v+' / Resumo'&&validRecord(r)))&&results.some(r=>r.name===design.id+' / sidebar alternada'&&validRecord(r))){
    console.log(Math.round(zoom*100)+'% '+design.id+' completo já verificado');continue;
   }
   await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'}).click();await page.locator('.trilha-flyout-item').filter({hasText:design.menu}).click();await idle();
   const root=page.locator('.obs-layout-global:visible');
   for(const variant of (audit?design.variants.slice(0,1):design.variants)){
    if(process.argv.includes('--resume')&&results.some(r=>r.name===design.id+' / '+variant+' / Resumo'&&validRecord(r))){
     console.log(Math.round(zoom*100)+'% '+design.id+' '+variant+' já verificado');continue;
    }
    await mainLinks().filter({hasText:'Tipo'}).click();
    if(design.input)await page.locator('#'+design.id+'-'+design.input).selectOption(variant);
    if(design.id==='monitoramento'){
     await mainLinks().filter({hasText:'Definições'}).click();
     await root.getByRole('tab',{name:'Calendário de campanhas',exact:true}).click();
     await page.locator('#monitoramento-frequencia input[value='+variant+']').check();await idle();
     await mainLinks().filter({hasText:'Tipo'}).click();
    }
    await idle();
    if(variant==='tempo_fator'){
     await root.getByRole('tab',{name:'Definições'}).click();
     await root.getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();
     await page.locator('#'+design.id+'-unidades_tempo').evaluate(el=>el.selectize.setValue('novas'));await idle();
     await mainLinks().filter({hasText:'Tipo'}).click();
    }
    const tabs=await mainLinks().allTextContents();
    for(const label of tabs){
     const main=label.trim();console.log(design.id+' '+variant+' '+main);await mainLinks().filter({hasText:main}).click();await idle();
     const subtabs=await root.evaluate(r=>[...r.querySelectorAll('ul.nav')].filter(n=>n.getClientRects().length&&!n.id.endsWith('-etapas')&&!n.id.endsWith('-abas')).flatMap(n=>[...n.querySelectorAll(':scope >li >a')].map(a=>a.textContent.trim())));
     for(const sub of subtabs.length?subtabs:['']){
      if(sub)await root.locator('ul.nav:not([id$="-etapas"]):not([id$="-abas"]):visible >li >a').filter({hasText:sub}).click();
      await idle();
      if(main==='Desenho'){
       // A figura é uma imagem do R ou um SVG, conforme o delineamento.
       await root.locator('.tab-pane.active :is(.shiny-plot-output img,.shiny-html-output img,.shiny-html-output svg,table):visible').first().waitFor();
      }
      if(main==='Tabelas de coleta'){
       // Uma subaba sem linhas a mostrar traz uma frase no lugar da tabela.
       const temTabela=await root.locator('[data-planejamento-layout="amplo"] table:visible').first().waitFor({timeout:15000}).then(()=>true,()=>false);
       if(!temTabela)assert.ok((await root.locator('.tab-pane.active:visible').last().innerText()).trim().length>20,sub+': nem tabela nem explicação');
      }
      if(sub==='Metodologia'&&design.id!=='obs_transversal_comparativo')await page.locator('#'+design.id+'-'+(design.id==='monitoramento'?'metodologia_esquerda':'texto_metodologia_parte1')+' p').first().waitFor({state:'visible'});
      const name=[design.id,variant,main,sub].filter(Boolean).join(' / ');await check(name);
      if(variant===design.variants[0])await shot([design.id,main,sub].filter(Boolean).join('-').replace(/[^\p{L}\p{N}-]/gu,'_'));
     }
    }
    console.log(Math.round(zoom*100)+'% '+design.id+' '+variant+' OK');
   }
   if(!audit){
    // Campos adicionais e auxílios abertos em todas as subabas de Definições.
    await root.getByRole('tab',{name:'Definições'}).click();await idle();
    const defs=await root.evaluate(r=>[...r.querySelectorAll('ul.nav')].filter(n=>n.getClientRects().length&&!n.id.endsWith('-etapas')&&!n.id.endsWith('-abas')).flatMap(n=>[...n.querySelectorAll(':scope >li >a')].map(a=>a.textContent.trim())));
    for(const sub of defs){
     await root.locator('ul.nav:not([id$="-etapas"]):not([id$="-abas"]):visible >li >a').filter({hasText:sub}).click();await idle();
     const boxes=root.locator('.obs-layout-grade input[type=checkbox]:visible');
     for(const box of await boxes.all())await box.check();
     await idle();await root.locator('.obs-layout-grade details:visible').evaluateAll(nodes=>nodes.forEach(n=>n.open=true));
     await check(design.id+' / adicionais abertos / '+sub);
    }
    // Tabela de quantidades extensa continua inteira e mantém os valores.
    if(design.id==='obs_transversal_comparativo'){
     await mainLinks().filter({hasText:'Tipo'}).click();
     await page.locator('#'+design.id+'-tipo_transversal').selectOption('um_fator');
     await root.getByRole('tab',{name:'Definições'}).click();await root.getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();
     const names=page.locator('#'+design.id+'-fator_niveis'),original=await names.inputValue();
     await names.fill(Array.from({length:12},(_,i)=>'Grupo de nome extenso da região de coleta '+(i+1)).join(', '));await names.press('Tab');
     const last=page.locator('#'+design.id+'-uas_grupo_12');await last.waitFor({state:'visible'});await last.fill('17');await last.press('Tab');
     await idle();await check('Transversal / 12 grupos com nomes extensos');
     await mainLinks().filter({hasText:'Tipo'}).click();await root.getByRole('tab',{name:'Definições'}).click();
     await idle();assert.equal(await last.inputValue(),'17');
     await names.fill(original);await names.press('Tab');await idle();
    }
    await mainLinks().filter({hasText:'Tipo'}).click();await idle();
    for(const size of [{width:1100,height:740},{width:1100,height:470}]){
     await page.setViewportSize(size);await check(design.id+' / janela '+size.width+'x'+size.height);
    }
    await page.locator('#trilha-toggle-sidebar').click();await check(design.id+' / sidebar alternada');
    await page.locator('#trilha-toggle-sidebar').click();await page.setViewportSize(initialSize);await idle();
    await root.getByRole('tab',{name:'Desenho'}).click();await idle();
    // Só o desenho em imagem tem o botão de ampliar; o SVG já ocupa a largura.
    const ampliar=root.locator('.obs-layout-ampliar:visible').first();
    if(await ampliar.count()){
     await ampliar.click();
     const enlarged=page.locator('.obs-layout-desenho-dialogo[open] img');await enlarged.waitFor();
     assert.ok(await enlarged.evaluate(img=>img.naturalWidth>0));
     await page.locator('.obs-layout-desenho-dialogo[open] button').click();
    }
    console.log(Math.round(zoom*100)+'% '+design.id+' adicionais, janela, sidebar e ampliação OK');
   }
  }
  if(process.argv.includes('--only-monitoramento')){
   for(const [menu,id] of [['Transversal comparativo','obs_transversal_comparativo'],['Longitudinal comparativo','obs_longitudinal'],['Estudo de gradiente','obs_gradiente'],['Estudos de impacto','obs_impacto']]){
    await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'}).click();
    await page.locator('.trilha-flyout-item').filter({hasText:menu}).click();
    await page.locator('#'+id+'-etapas >li >a').filter({hasText:'Tipo'}).click();await idle();
    if(id==='obs_transversal_comparativo')await page.locator('#'+id+'-tipo_um_fator_figura').waitFor();
    await check(id+' / revisão final / Tipo');await shot(id+'-Tipo');
   }
  }
  assert.deepEqual(errors,[]);
 }catch(e){console.error(e);await shot('falha').catch(()=>{});throw e;}
 finally{fs.writeFileSync(reportPath,JSON.stringify(results,null,2));await browser.close();}
}
(async()=>{for(const zoom of (audit?[1]:[1,.75]))await run(zoom);})().catch(e=>{console.error(e);process.exitCode=1;});
