/* Regra por aba em todas as famílias e variantes, incluindo Croqui/Ficha. */
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/delineamentos-largura-total');fs.mkdirSync(out,{recursive:true});
const designs=[
 ['Transversal comparativo','obs_transversal_comparativo','tipo_transversal',['um_fator','dois_fatores','sitios_categorias','tempo_fator']],
 ['Longitudinal comparativo','obs_longitudinal',null,['longitudinal']],
 ['Estudo de gradiente','obs_gradiente','tipo_gradiente',['continuo','dois_eixos','faixas']],
 ['Estudos de impacto','obs_impacto','tipo_impacto',['ci','ba','baci']],
 ['Monitoramento','monitoramento',null,['mensal','diaria','semanal','quinzenal']]
];
async function run(zoom){
 const percent=Math.round(zoom*100),profile=fs.mkdtempSync(path.join(out,'perfil-'));
 fs.mkdirSync(path.join(profile,'Default'));fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1595,924']});
 const page=browser.pages()[0];page.setDefaultTimeout(90000);const results=[],errors=[];page.on('pageerror',e=>errors.push(e.message));
 const idle=async()=>{await page.waitForTimeout(550);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy')&&![...document.querySelectorAll('.recalculating')].some(n=>n.getClientRects().length));await page.waitForTimeout(300);await page.evaluate(()=>scrollTo(0,0));};
 async function open(menu){
  const link=page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'});
  if(!await link.isVisible())await page.locator('#trilha-toggle-sidebar').click();
  await link.click();await page.locator('.trilha-flyout-item').filter({hasText:menu}).first().click();await idle();
  await page.locator('#trilha-toggle-sidebar').click();await idle();
 }
 async function capture(name){const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));const shot=await cdp.send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});fs.writeFileSync(path.join(out,name+'-'+percent+'.png'),Buffer.from(shot.data,'base64'));await cdp.detach();}
 async function check(root,name,kind){
  await idle();
  const data=await root.evaluate(root=>{
   const visible=n=>!!n.getClientRects().length&&!n.closest('details:not([open])'),rect=n=>n.getBoundingClientRect().toJSON();
   const area=[...root.querySelectorAll('[data-planejamento-layout="amplo"]')].find(visible);
   const plots=[...area.querySelectorAll('.shiny-plot-output')].filter(visible).map(n=>({rect:rect(n),image:n.querySelector('img')?rect(n.querySelector('img')):null,fit:n.querySelector('img')?getComputedStyle(n.querySelector('img')).objectFit:null,scale:Number(n.closest('[data-planejamento-escala]')?.dataset.planejamentoEscala||1)}));
   const exp=root.querySelector('.exp-grade'),result=exp?.querySelector('.exp-resultados-coluna');
   const dic=root.querySelector('.exp-dic-planejamento');
   const dicLayout=dic&&visible(dic)?{grid:rect(dic),settings:rect(dic.firstElementChild),drawing:rect(dic.lastElementChild)}:null;
   return{viewport:innerHeight,area:rect(area),container:rect(root),dic:dicLayout,grids:[...root.querySelectorAll('.obs-layout-grade')].filter(visible).length,notices:[...root.querySelectorAll('.obs-layout-aviso')].filter(visible).map(n=>n.textContent),plots,tables:[...area.querySelectorAll('table')].filter(visible).map(rect),nTabelas:[...root.querySelectorAll('table')].filter(visible).length,figures:[...root.querySelectorAll('.tab-pane.active .shiny-html-output :is(img,svg)')].filter(visible).length,exp:exp?{grid:rect(exp),result:rect(result),wide:exp.hasAttribute('data-planejamento-amplo')}:null,overflow:document.documentElement.scrollWidth-innerWidth,errors:[...root.querySelectorAll('.shiny-output-error')].filter(visible).map(n=>n.textContent)};
  });
  assert.equal(data.grids,0,name+': sem dupla de painéis');assert.deepEqual(data.notices,[],name+': sem aviso de duas colunas');assert.deepEqual(data.errors,[]);assert.ok(data.overflow<2,name+': sem excedente horizontal');
  if(data.dic){assert.ok(Math.abs(data.dic.settings.width/data.dic.drawing.width-2/3)<.01,name+': configuração 40%, croqui 60%');assert.ok(Math.abs(data.dic.settings.top-data.dic.drawing.top)<2,name+': painéis alinhados');}
  else if(data.exp){assert.ok(data.exp.wide);assert.ok(data.exp.result.width>=data.exp.grid.width-2,name+': resultados experimentais em largura total');}
  else assert.ok(data.area.width>=data.container.width*.93,name+': área em largura total');
  if(kind==='draw'){assert.ok(data.plots.length||data.figures||data.nTabelas,name+': sem figura');for(const p of data.plots){assert.ok(p.scale>1||p.rect.width>=data.area.width*.9,name+': prancheta larga ou ampliação proporcional explícita');assert.equal(p.fit,'contain');assert.ok(p.image.bottom<=p.rect.bottom+1&&p.image.right<=p.rect.right+1,name+': imagem inteira dentro da prancheta');}}
  else {assert.ok(data.tables.length);assert.ok(name.startsWith('experimental')||data.tables[0].width>=data.area.width*.9,name+': tabela larga');}
  results.push({name,...data});
 }
 try{
  const deadline=Date.now()+90000;for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();await page.locator('#trilha-toggle-sidebar').click();await idle();
  const focus=process.argv.includes('--transversal')||process.argv.includes('--acabamento');
  for(const[menu,id,input,allVariants]of designs.filter(d=>!process.argv.includes('--experimental')&&(!focus||d[1]==='obs_transversal_comparativo'))){
   const variants=focus?['dois_fatores']:allVariants;
   await open(menu);const root=page.locator('.obs-layout-global:visible'),main=()=>page.locator('#'+id+'-'+(id==='monitoramento'?'abas':'etapas')+' >li >a');
   for(const variant of variants){
    if(input){await main().filter({hasText:'Tipo'}).click();await page.locator('#'+id+'-'+input).selectOption(variant);await idle();
    }
    if(id==='monitoramento'){await main().filter({hasText:'Definições'}).click();await root.getByRole('tab',{name:'Calendário de campanhas',exact:true}).click();await page.locator('#monitoramento-frequencia input[value='+variant+']').check();await idle();}
    if(variant==='tempo_fator'){await main().filter({hasText:'Definições'}).click();await root.getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();await page.locator('#'+id+'-unidades_tempo').evaluate(n=>n.selectize.setValue('novas'));await idle();}
    for(const label of ['Desenho','Tabelas de coleta']){
     await main().filter({hasText:label}).click();await idle();
     const subtabs=await root.locator('[data-planejamento-layout="amplo"] ul.nav:visible >li >a').allTextContents();
     for(const sub of subtabs.length?subtabs:['']){
      if(sub)await root.locator('[data-planejamento-layout="amplo"] ul.nav:visible >li >a').filter({hasText:sub.trim()}).click();
      if(label==='Desenho')await root.locator('.tab-pane.active :is(.shiny-plot-output img,.shiny-html-output img,.shiny-html-output svg,table):visible').first().waitFor();
      else {
       // Uma subaba sem linhas a mostrar traz uma frase no lugar da tabela.
       const temTabela=await root.locator('[data-planejamento-layout="amplo"] table:visible').first().waitFor({timeout:15000}).then(()=>true,()=>false);
       if(!temTabela){assert.ok((await root.locator('.tab-pane.active:visible').last().innerText()).trim().length>20,label+' '+sub+': nem tabela nem explicação');continue;}
      }
      const name=[id,variant,label,sub.trim()].filter(Boolean).join('-');await check(root,name,label==='Desenho'?'draw':'table');
      if(variant===variants[0]||id==='obs_transversal_comparativo'&&variant==='dois_fatores')await capture(name.replace(/[^\p{L}\p{N}-]/gu,'_'));
     }
    }
    console.log(percent+'% '+id+' '+variant+' OK');
   }
  }
  for(const[menu,id]of (process.argv.includes('--transversal')?[]:[['DIC (inteiramente casualizado)','experimental_dic'],['DBC (blocos casualizados)','experimental_dbc'],['DQL (quadrado latino)','experimental_dql'],['Fatorial (em DIC)','experimental_fatorial'],['Parcelas subdivididas (split-plot)','experimental_split_plot']])){
   await open(menu);const root=page.locator('.exp-estudio:visible');
   const seed=page.locator('#'+id+'-seed');await seed.fill('2027');await page.locator('#'+id+'-btn_generate').click();
   await root.locator('[data-planejamento-layout="amplo"] .shiny-plot-output:visible >img').waitFor();await check(root,id+'-Croqui','draw');await capture(id+'-Croqui');
   await root.locator('.exp-resultados ul.nav >li >a').filter({hasText:'Ficha de campo'}).click();await root.locator('[data-planejamento-layout="amplo"] table:visible').first().waitFor();await check(root,id+'-Ficha','table');await capture(id+'-Ficha');
   assert.equal(await seed.inputValue(),'2027');await root.locator('.exp-resultados ul.nav >li >a').filter({hasText:'Metodologia'}).click();await idle();assert.equal(await root.locator('.exp-grade[data-planejamento-amplo]').count(),0);assert.equal(await seed.inputValue(),'2027');
   console.log(percent+'% '+id+' OK');
  }
  assert.deepEqual(errors,[]);
 }catch(e){await capture('falha');throw e;}
 finally{fs.writeFileSync(path.join(out,'medidas-'+percent+(process.argv.includes('--transversal')?'-transversal':process.argv.includes('--acabamento')?'-acabamento':'')+'.json'),JSON.stringify(results,null,2));await browser.close();if(path.dirname(fs.realpathSync(profile))===fs.realpathSync(out))fs.rmSync(profile,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{for(const zoom of [1,.75].filter(z=>!process.argv[3]||process.argv[3].startsWith('--')||Number(process.argv[3])===Math.round(z*100)))await run(zoom);})().catch(e=>{console.error(e);process.exitCode=1;});
