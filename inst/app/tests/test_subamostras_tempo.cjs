const {chromium}=require('C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const out=path.resolve('outputs/subamostras-tempo');fs.mkdirSync(out,{recursive:true});
const allCases=[['dic','DIC','DIC (Inteiramente Casualizado)'],['dbc','DBC','DBC (Blocos Casualizados)'],['dql','DQL','DQL (Quadrado Latino)'],['fatorial','fatorial','Fatorial (em DIC)'],['fatorial_dbc','fatorial_dbc','Fatorial (em DBC)'],['split_plot','split_plot','Parcelas Subdivididas (Split-Plot)']];
const filtro=process.env.TRILHA_CASOS?.split(','); const cases=filtro?allCases.filter(c=>filtro.includes(c[0])):allCases;
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1536,height:864}});page.setDefaultTimeout(180000);const reports=filtro&&fs.existsSync(path.join(out,'interface-medidas.json'))?JSON.parse(fs.readFileSync(path.join(out,'interface-medidas.json'))).filter(m=>!filtro.includes(m.key)):[],errors=[];page.on('pageerror',e=>errors.push(e.message));
 const fill=async(id,value)=>{await page.locator('#'+id).fill(String(value));await page.locator('#'+id).press('Tab');await page.waitForTimeout(250)};
 const idle=async ep=>{await page.waitForFunction(id=>{const e=document.getElementById(id);return e&&e.querySelector('img')&&!e.classList.contains('recalculating')&&Math.abs(e.querySelector('img').naturalWidth-e.clientWidth*window.devicePixelRatio)<4},ep+'plot_croqui');await page.waitForTimeout(400)};
 const measure=async root=>root.evaluate(e=>{const pane=e.querySelector('.exp-resultados .tab-pane.active'),r=n=>n.getBoundingClientRect().toJSON();return{viewport:[innerWidth,innerHeight],root:r(e),config:r(e.querySelector('.exp-config-compacta')),bodyPadding:getComputedStyle(e.querySelector('.exp-config-compacta .card-body')).padding,plot:r(e.querySelector('.exp-dic-croqui')),documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,scrollers:[pane,...pane.querySelectorAll('*')].filter(n=>n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll'].includes(getComputedStyle(n).overflowY)).map(n=>({class:n.className,excess:n.scrollHeight-n.clientHeight})),smallFonts:[...pane.querySelectorAll('label,.btn,.help-block,.disp-explicacao')].filter(n=>n.getBoundingClientRect().height>0&&parseFloat(getComputedStyle(n).fontSize)<12).map(n=>n.className)}});
 try{
  await page.goto(process.argv[2]||'http://127.0.0.1:4687',{waitUntil:'domcontentloaded'});await page.locator('#main_navbar.shiny-bound-input').waitFor();
  for(const[key,type,title]of cases){console.log('Verificando',key);
   await page.locator('#main_navbar a[data-value]').filter({hasText:title}).first().evaluate(e=>e.click());
   const root=page.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',vp='variables_exp_'+key+'-';await root.waitFor();await page.locator('#'+ep+'btn_generate').click();await idle(ep);
   const nav=root.locator('.exp-resultados ul.nav').first().locator(':scope>li>a');
   assert.equal(await page.locator('#'+ep+'unidade_observada').isVisible(),false);assert.equal(await page.locator('#'+ep+'rotulos_avaliacoes').isVisible(),false);
   for(const k of [1,5,8,12,30]){
    await fill(ep+'observacoes_ue',k);await fill(ep+'avaliacoes_tempo',k===1?1:3);if(k!==1)await fill(ep+'rotulos_avaliacoes','Dia 0, Dia 30, Dia 60');await idle(ep);
    for(const[w,h]of[[1536,864],[1920,1080]]){
     await page.setViewportSize({width:w,height:h});await page.waitForTimeout(400);await idle(ep);const m=await measure(root);reports.push({key,k,...m});
     await page.screenshot({path:path.join(out,key+'-k'+k+'-'+w+'.png'),fullPage:true});
    }
   }
   await fill(ep+'observacoes_ue',5);await fill(ep+'avaliacoes_tempo',3);await idle(ep);
   const disposicoes=key==='dql'?['serpentina']:['serpentina','estante','linear','agrupamentos',...(key==='split_plot'?[]:['radial'])];
   for(const disp of disposicoes){
    await page.locator('#'+ep+'espacial-escolher_'+disp).click();await page.waitForFunction(({id,disp})=>document.getElementById(id).value===disp,{id:ep+'espacial-tipo',disp});
    for(const[w,h]of[[1536,864],[1920,1080]]){await page.setViewportSize({width:w,height:h});await idle(ep);const m=await measure(root);reports.push({key,k:5,disp,...m});if(w===1536)await page.screenshot({path:path.join(out,key+'-'+disp+'-1536.png'),fullPage:true});}
   }
   assert.match(await page.locator('#'+ep+'resumo_observacoes').innerText(),/3 avaliações/);
   if(key==='dbc')assert.match(await page.locator('#'+ep+'resumo_observacoes').innerText(),/Repetições = 4, não 20/);
   await nav.filter({hasText:'Ficha de campo'}).click();await page.locator('#'+vp+'planilha table').first().waitFor();
   await page.locator('#'+vp+'avaliacao_ficha').waitFor({state:'attached'});await page.waitForFunction(id=>document.getElementById(id).innerText.includes('entries'),vp+'planilha');
   if(key==='dbc'){assert.match(await page.locator('#'+vp+'planilha').innerText(),/180 entries/);}
   await page.locator('#'+vp+'avaliacao_ficha').evaluate(e=>{e.selectize.setValue('2')});await page.waitForTimeout(500);
   if(key==='dbc'){await page.waitForFunction(id=>document.getElementById(id)?.innerText.includes('60 entries'),vp+'planilha');assert.match(await page.locator('#'+vp+'planilha').innerText(),/60 entries/);}
   const dl=page.waitForEvent('download');await page.locator('#'+vp+'baixar_planilha').click();await(await dl).saveAs(path.join(out,key+'-download.xlsx'));
   await nav.filter({hasText:'Metodologia'}).click();await page.waitForFunction(id=>document.getElementById(id)?.innerText.includes('cinco peixes'),vp+'metodologia_relato');assert.match(await root.innerText(),/cinco peixes/);assert.match(await root.innerText(),/três avaliações/);
   await nav.filter({hasText:'Conceitos de apoio'}).click();await root.locator('.exp-conceito-observacoes').first().waitFor();assert.equal(await root.locator('.exp-conceito-observacoes').count(),2);
   await nav.filter({hasText:'Configurações do planejamento e croqui'}).click();await fill(ep+'rotulos_avaliacoes','Dia 0, Dia 30');await idle(ep);await page.waitForFunction(id=>document.getElementById(id)?.innerText.includes('Informe 3 rótulos'),ep+'resumo_observacoes');assert.match(await page.locator('#'+ep+'resumo_observacoes').innerText(),/Informe 3 rótulos/);
   if(key==='dql'){
    await page.locator('#'+ep+'dql_aplicacao input[value=reversivel]').check();await idle(ep);assert.equal(await page.locator('#'+ep+'observacoes_ue').isVisible(),false);assert.equal(await page.locator('#'+ep+'avaliacoes_tempo').isVisible(),false);assert.match(await root.innerText(),/No reversível, cada período já é uma avaliação no tempo/);await page.screenshot({path:path.join(out,'dql-reversivel.png'),fullPage:true});
   }else{await fill(ep+'observacoes_ue',1);await fill(ep+'avaliacoes_tempo',1);await nav.filter({hasText:'Conceitos de apoio'}).click();await page.waitForFunction(id=>document.getElementById(id)?.querySelectorAll('.exp-conceito-observacoes').length===0,ep+'conceitos_observacoes');assert.equal(await root.locator('.exp-conceito-observacoes').count(),0);}
   assert.equal(await root.locator('.shiny-output-error').count(),0);fs.writeFileSync(path.join(out,'interface-medidas.json'),JSON.stringify(reports,null,2));console.log('OK',key);
  }
  fs.writeFileSync(path.join(out,'interface-medidas.json'),JSON.stringify(reports,null,2));assert.deepEqual(errors,[]);const fails=reports.filter(m=>m.documentExcess>0||m.horizontal>3||m.root.bottom>m.viewport[1]+2||m.scrollers.length||m.smallFonts.length);assert.deepEqual(fails,[]);console.log('OK: '+reports.length+' medições de tela, controles, ficha, downloads, conceitos, metodologia e crossover.');
 }catch(e){fs.writeFileSync(path.join(out,'interface-medidas.json'),JSON.stringify(reports,null,2));await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
