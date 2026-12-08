// Aplicação completa: conferir todos os conceitos do DBC sem rolagem.
const {chromium}=require('C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const fs=require('node:fs'),assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1536,height:864}});page.setDefaultTimeout(150000);
 const out='outputs/dbc-conceitos-janela',reports=[],errors=[];fs.mkdirSync(out,{recursive:true});page.on('pageerror',e=>errors.push(e.message));
 try {
  const deadline=Date.now()+60000;for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4689',{waitUntil:'domcontentloaded'});break}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000)}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();await page.locator('#main_navbar a[data-value]').filter({hasText:'DBC (Blocos Casualizados)'}).first().evaluate(e=>e.click());await page.keyboard.press('Escape');
  const root=page.locator('[data-experimental-tipo="DBC"]');await root.waitFor();const intro=root.locator('..').locator(':scope > .alert');
  assert.equal((await intro.innerText()).trim(),'Delineamento em blocos casualizados (DBC)');assert.equal(await intro.locator('br').count(),0);
  await page.locator('#experimental_dbc-dbc_factor_name').fill('Ração de teste');await page.locator('#experimental_dbc-seed').fill('43');
  await root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a').filter({hasText:'Conceitos de apoio'}).click();
  const help=root.locator('[data-apoio-experimental="DBC"]'),links=help.locator('.nav-pills > li > a');assert.equal(await links.count(),8);
  assert.equal(await help.locator('input,button,select,textarea').count(),0);
  for(const[w,h]of[[1536,864],[1920,1080]]){
   await page.setViewportSize({width:w,height:h});
   for(const sidebar of ['aberta','recolhida']){
    if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();
    for(let i=0;i<8;i++){
     await links.nth(i).click();await page.waitForTimeout(250);
     const article=help.locator('article:visible');assert.equal(await article.count(),1);assert.equal(await article.locator('.dic-conceito-pontos > li').count(),3);
     for(const selector of ['figure','figcaption','.dic-conceito-aplicacao','.dic-conceito-cuidado','.dic-conceito-trilha','.dic-conceito-fontes'])assert.equal(await article.locator(selector).count(),1);
     if(i===0)assert.match(await article.locator('.dic-conceito-resumo').innerText(),/É indicado quando uma fonte conhecida de variação/);
     const m=await article.evaluate(e=>({id:e.dataset.dicConceito,viewport:[innerWidth,innerHeight],bottom:e.getBoundingClientRect().bottom,documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,scrollers:[e,...e.querySelectorAll('*')].filter(n=>n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll','hidden','clip'].includes(getComputedStyle(n).overflowY)).map(n=>n.className),smallFonts:[...e.querySelectorAll('p,span,a,strong,li,figcaption,h3,h4,small')].filter(n=>n.getBoundingClientRect().height>0&&parseFloat(getComputedStyle(n).fontSize)<12).map(n=>({class:n.className,size:getComputedStyle(n).fontSize}))}));
     reports.push({sidebar,...m});await page.screenshot({path:out+'/'+m.id+'-'+w+'-'+sidebar+'.png'});
     assert.equal(m.documentExcess,0,JSON.stringify(m));assert.equal(m.horizontal,0,JSON.stringify(m));assert.ok(m.bottom<h,JSON.stringify(m));assert.deepEqual(m.scrollers,[]);assert.deepEqual(m.smallFonts,[]);
    }
    if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();console.log('OK oito conceitos',w,h,sidebar);
   }
  }
  assert.equal(await page.locator('#experimental_dbc-dbc_factor_name').inputValue(),'Ração de teste');assert.equal(await page.locator('#experimental_dbc-seed').inputValue(),'43');assert.deepEqual(errors,[]);assert.equal(await root.locator('.shiny-output-error').count(),0);console.log('OK: 32 medições, título compacto, explicação no conceito 01 e formulário preservado.');
 }catch(e){await page.screenshot({path:out+'/falha.png'});throw e}finally{fs.writeFileSync(out+'/interface-medidas.json',JSON.stringify(reports,null,2));await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
