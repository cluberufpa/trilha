// Prévia completa: aplicação na porta 4686, iniciada com o código atual.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const out=path.resolve('outputs/disposicoes-integradas');fs.mkdirSync(out,{recursive:true});
const allCases=[['dic','DIC','DIC (Inteiramente Casualizado)',['grade','serpentina','estante','linear','agrupamentos','radial']],['dbc','DBC','DBC (Blocos Casualizados)',['grade','serpentina','estante','linear','agrupamentos','radial']],['dql','DQL','DQL (Quadrado Latino)',['grade','serpentina']],['fatorial','fatorial','Fatorial (em DIC)',['grade','serpentina','estante','linear','agrupamentos','radial']],['fatorial_dbc','fatorial_dbc','Fatorial (em DBC)',['grade','serpentina','estante','linear','agrupamentos','radial']],['split_plot','split_plot','Parcelas Subdivididas (Split-Plot)',['grade','serpentina','estante','linear','agrupamentos']]];
const filtro=process.env.TRILHA_EXPERIMENTAIS?.split(",");const cases=filtro?allCases.filter(c=>filtro.includes(c[0])):allCases;

(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1536,height:864}}),errors=[],reports=[];page.setDefaultTimeout(240000);page.on('pageerror',e=>errors.push(e.message));
 const idle=async root=>{await page.waitForFunction(id=>{const e=document.getElementById(id);return e&&e.querySelector('img')&&!e.classList.contains('recalculating')},await root.locator('[id$="-plot_croqui"]').getAttribute('id'));await page.waitForTimeout(300)};
 const measure=async root=>root.evaluate(e=>{const pane=e.querySelector('.exp-resultados .tab-pane.active'),r=n=>n.getBoundingClientRect().toJSON();const nodes=[pane,...pane.querySelectorAll('*')];return {viewport:[innerWidth,innerHeight],root:r(e),config:r(e.querySelector('.exp-config-compacta')),plot:r(e.querySelector('.exp-dic-croqui')),documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,scrollers:nodes.filter(n=>n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll'].includes(getComputedStyle(n).overflowY)).map(n=>({class:n.className,excess:n.scrollHeight-n.clientHeight})),smallFonts:[...pane.querySelectorAll('label,.btn,.help-block,.disp-explicacao,summary span')].filter(n=>n.getBoundingClientRect().height>0&&parseFloat(getComputedStyle(n).fontSize)<12).map(n=>n.className)};});
 try{
  const deadline=Date.now()+60000;for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4686',{waitUntil:'domcontentloaded'});break}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000)}}await page.locator('#main_navbar.shiny-bound-input').waitFor();
  assert.equal(await page.locator('#main_navbar a[data-value]').filter({hasText:'Fatorial (em DBC)'}).count(),1);
  for(const [key,type,title,types]of cases){
   await page.locator('#main_navbar a[data-value]').filter({hasText:title}).first().evaluate(e=>e.click());
   const root=page.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',sp=ep+'espacial-';await root.waitFor();
   await page.locator('#'+ep+'btn_generate').click();await idle(root);
   for(const [w,h]of [[1536,864],[1920,1080]]){
    await page.setViewportSize({width:w,height:h});await page.waitForTimeout(350);
    for(const disp of types){
     await page.locator('#'+sp+'escolher_'+disp).click();await page.waitForFunction(({id,disp})=>document.getElementById(id).value===disp,{id:sp+'tipo',disp});await idle(root);
     const m=await measure(root);reports.push({key,disp,...m});
     await page.screenshot({path:path.join(out,key+'-'+disp+'-'+w+'.png'),fullPage:true});
     assert.ok(m.horizontal<3,JSON.stringify({key,disp,m}));assert.ok(m.root.bottom<=h+2,JSON.stringify({key,disp,m}));assert.ok(m.documentExcess<=3,JSON.stringify({key,disp,m}));assert.deepEqual(m.scrollers,[]);assert.deepEqual(m.smallFonts,[]);
     const explanation=await page.locator('#'+sp+'explicacao').innerText();assert.doesNotMatch(explanation,/Delineamento\./);
     if(['dic','fatorial'].includes(key)&&['estante','linear','agrupamentos','radial'].includes(disp)) assert.match(explanation,/Alerta\./);
    }
   }
   if(['dql','split_plot'].includes(key)){
    await page.locator('#'+sp+'escolher_radial').click({force:true});await page.waitForFunction(id=>document.getElementById(id).innerText.includes('Motivo.'),sp+'explicacao');
    assert.notEqual(await page.locator('#'+sp+'tipo').inputValue(),'radial');
   }
   const nav=root.locator('.exp-resultados ul.nav').first().locator(':scope>li>a');
   if(key==='dql'){
    await page.locator('#'+ep+'dql_aplicacao input[value=reversivel]').check();await page.locator('#'+ep+'dql_duracao').fill('21 dias');await page.locator('#'+ep+'dql_adaptacao').fill('7 dias');await idle(root);
    assert.equal(await root.locator('.disposicao-unidades').isVisible(),false);await page.screenshot({path:path.join(out,'dql-reversivel-1920.png'),fullPage:true});
    await nav.filter({hasText:'Ficha de campo'}).click();await page.waitForFunction(id=>document.getElementById(id).innerText.includes('Período'),'variables_exp_dql-planilha');
    const ficha=await page.locator('#variables_exp_dql-planilha').innerText();assert.match(ficha,/Animal/);assert.doesNotMatch(ficha,/Posição/);
    await nav.filter({hasText:'Configurações do planejamento e croqui'}).click();
   }
   await nav.filter({hasText:'Ficha de campo'}).click();await page.locator('#variables_exp_'+key+'-planilha table').first().waitFor();
   await page.waitForFunction(id=>document.getElementById(id).innerText.includes('entries'),'variables_exp_'+key+'-planilha');
   assert.match(await page.locator('#'+ep+'cabecalho_ficha_espacial').innerText(),/Semente: 42/);
   const dl=page.waitForEvent('download');await page.locator('#variables_exp_'+key+'-baixar_planilha').click();const download=await dl;await download.saveAs(path.join(out,key+'-download.xlsx'));
   await nav.filter({hasText:'Metodologia'}).click();await page.waitForTimeout(300);assert.equal(await root.locator('.shiny-output-error').count(),0);
   await nav.filter({hasText:'Conceitos de apoio'}).click();await page.waitForTimeout(300);assert.equal(await root.locator('.shiny-output-error').count(),0);
   console.log('OK navegador: '+type);
  }
  // Confere o limite de seis blocos/repetições e seis tratamentos/combinações.
  for(const [key,type,title,types]of cases){
   await page.locator('#main_navbar a[data-value]').filter({hasText:title}).first().evaluate(e=>e.click());
   const root=page.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',sp=ep+'espacial-';
   await root.locator('.exp-resultados ul.nav').first().locator(':scope>li>a').filter({hasText:'Configurações do planejamento e croqui'}).click();
   if(key==='dic'){await page.locator('#'+ep+'dic_levels').fill('A, B, C, D, E, F');await page.locator('#'+ep+'dic_reps').fill('6');}
   if(key==='dbc'){await page.locator('#'+ep+'dbc_levels').fill('A, B, C, D, E, F');await page.locator('#'+ep+'dbc_blocks').fill('6');}
   if(key==='dql'){await page.locator('#'+ep+'dql_aplicacao input[value=espacial]').check();await page.locator('#'+ep+'dql_levels').fill('A, B, C, D, E, F');}
   if(key==='fatorial')await page.locator('#'+ep+'fat_reps').fill('6');
   if(key==='fatorial_dbc')await page.locator('#'+ep+'fat_blocks').fill('6');
   if(key==='split_plot')await page.locator('#'+ep+'sp_blocks').fill('6');
   await page.locator('#'+ep+'btn_generate').click();await idle(root);
   for(const [w,h]of [[1536,864],[1920,1080]]){
    await page.setViewportSize({width:w,height:h});await page.waitForTimeout(250);
    for(const disp of types){
     await page.locator('#'+sp+'escolher_'+disp).click();await page.waitForFunction(({id,disp})=>document.getElementById(id).value===disp,{id:sp+'tipo',disp});await idle(root);
     if(['dic','fatorial'].includes(key)&&['estante','linear','agrupamentos','radial'].includes(disp)){await page.locator('#'+sp+'n_estruturas').fill('6');await page.locator('#'+sp+'n_estruturas').press('Tab');await idle(root);}
     const m=await measure(root);reports.push({key,disp,limite:true,...m});await page.screenshot({path:path.join(out,'limite-'+key+'-'+disp+'-'+w+'.png'),fullPage:true});
     assert.ok(m.root.bottom<=h+2,JSON.stringify({key,disp,limite:true,m}));assert.ok(m.documentExcess<=3,JSON.stringify({key,disp,limite:true,m}));assert.deepEqual(m.scrollers,[]);assert.deepEqual(m.smallFonts,[]);
    }
   }
   console.log('OK limite de seis: '+type);
  }
  assert.deepEqual(errors,[]);const reportPath=path.join(out,'interface-medidas.json');const previous=filtro&&fs.existsSync(reportPath)?JSON.parse(fs.readFileSync(reportPath,'utf8')).filter(r=>!filtro.includes(r.key)):[];fs.writeFileSync(reportPath,JSON.stringify([...previous,...reports],null,2));console.log('OK: '+cases.length+' páginas, disposições compatíveis, duas resoluções, crossover, downloads, metodologia e conceitos.');
 }finally{fs.writeFileSync(path.join(out,'interface-medidas-parciais'+(filtro?'-'+filtro.join('-'):'')+'.json'),JSON.stringify(reports,null,2));await browser.close();}
})().catch(e=>{console.error(e);process.exit(1)});
