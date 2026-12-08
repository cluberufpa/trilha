// Aplicação completa: conteúdo do crossover, encaixe dos dez tópicos e plano preservado.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const fs=require('node:fs'),assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1536,height:864}});page.setDefaultTimeout(60000);
 const out='outputs/dql-crossover-conceitos',reports=[],errors=[];fs.mkdirSync(out,{recursive:true});page.on('pageerror',e=>errors.push(e.message));
 try{
  await page.goto(process.argv[2]||'http://127.0.0.1:4692',{waitUntil:'domcontentloaded'});
  await page.waitForFunction(()=>window.Shiny?.shinyapp?.$socket?.readyState===1);await page.waitForTimeout(1500);
  await page.locator('#main_navbar a[data-value]').filter({hasText:'DQL (Quadrado Latino)'}).first().evaluate(e=>e.click());await page.keyboard.press('Escape');
  const root=page.locator('[data-experimental-tipo="DQL"]'),tabs=root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a'),tab=name=>tabs.filter({hasText:name});
  await page.locator('input[name="experimental_dql-dql_aplicacao"][value="reversivel"]').check();
  await page.locator('#experimental_dql-dql_unidade').fill('Tanque');await page.locator('#experimental_dql-seed').fill('43');await page.locator('#experimental_dql-btn_generate').click();
  await tab('Ficha de campo').click();
  const id='variables_exp_dql-planilha';
  await page.waitForFunction(id=>document.querySelector('#'+id+' .dataTables_scrollHead th:first-child')?.textContent==='Período',id);
  const rows=()=>page.locator('#'+id+' .dataTables_scrollBody table').evaluate(t=>window.jQuery(t).DataTable().rows().data().toArray());
  await page.waitForFunction(id=>{const t=document.querySelector('#'+id+' .dataTables_scrollBody table');return t&&window.jQuery(t).DataTable().rows().data().length===9},id);
  const before=await rows();assert.equal(before.length,9);
  await tab('Conceitos de apoio').click();
  const help=root.locator('[data-apoio-experimental="DQL"]'),links=help.locator('.nav-pills > li > a');assert.equal(await links.count(),10);
  assert.equal(await help.locator('input,button,select,textarea').count(),0);
  assert.match(await links.nth(1).innerText(),/Reversível \(crossover\)/);assert.match(await links.nth(2).innerText(),/Cuidados no crossover/);
  for(const[w,h]of[[1536,864],[1920,1080]]){
   await page.setViewportSize({width:w,height:h});
   for(const sidebar of ['aberta','recolhida']){
    if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();
    for(let i=0;i<10;i++){
     await links.nth(i).click();await page.waitForTimeout(180);
     const article=help.locator('article:visible');assert.equal(await article.count(),1);
     assert.equal(await article.locator('.dic-conceito-pontos > li').count(),3);
     if(i===1){
      const text=await article.innerText();assert.match(text,/cada unidade experimental recebe todos os tratamentos/);assert.match(text,/condições são relativamente estáveis/);assert.match(text,/digestibilidade \(quanto do alimento é aproveitado\)/);
      const cells=await article.locator('tbody tr').evaluateAll(rows=>rows.map(r=>[...r.querySelectorAll('td')].map(c=>c.textContent)));
      assert.deepEqual(cells.map(r=>[...r].sort().join('')),['ABC','ABC','ABC']);
      assert.deepEqual([0,1,2].map(j=>cells.map(r=>r[j]).sort().join('')),['ABC','ABC','ABC']);
     }
     if(i===2){const text=await article.innerText();for(const pattern of [/Efeito residual \(carryover\)/,/washout/,/não equilibra automaticamente/,/não nove unidades independentes/,/dependência entre medidas/])assert.match(text,pattern);}
     const m=await article.evaluate(e=>({id:e.dataset.dicConceito,viewport:[innerWidth,innerHeight],bottom:e.getBoundingClientRect().bottom,navBottom:e.closest('.dic-apoio').querySelector('.nav-pills').getBoundingClientRect().bottom,documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,scrollers:[e,...e.querySelectorAll('*')].filter(n=>n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll','hidden','clip'].includes(getComputedStyle(n).overflowY)).map(n=>n.className),smallFonts:[...e.querySelectorAll('p,span,a,strong,li,figcaption,h3,h4,small,th,td')].filter(n=>n.getBoundingClientRect().height>0&&parseFloat(getComputedStyle(n).fontSize)<12).map(n=>({class:n.className,size:getComputedStyle(n).fontSize}))}));
     reports.push({sidebar,...m});await page.screenshot({path:out+'/'+m.id+'-'+w+'-'+sidebar+'.png'});
     assert.equal(m.documentExcess,0,JSON.stringify(m));assert.equal(m.horizontal,0,JSON.stringify(m));assert.ok(m.bottom<h,JSON.stringify(m));assert.ok(m.navBottom<h,JSON.stringify(m));assert.deepEqual(m.scrollers,[]);assert.deepEqual(m.smallFonts,[]);
    }
    if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();console.log('OK dez conceitos',w,sidebar);
   }
  }
  await tab('Ficha de campo').click();assert.deepEqual(await rows(),before,'Apoio não altera o plano confirmado');
  await tab('Configurações do planejamento e croqui').click();assert.equal(await page.locator('#experimental_dql-dql_unidade').inputValue(),'Tanque');assert.equal(await page.locator('#experimental_dql-seed').inputValue(),'43');
  await page.locator('input[name="experimental_dql-dql_aplicacao"][value="espacial"]').check();await tab('Conceitos de apoio').click();assert.equal(await links.count(),10);await links.nth(1).click();assert.equal(await help.locator('article[data-dic-conceito="crossover"]:visible').count(),1);
  assert.deepEqual(errors,[]);assert.equal(await root.locator('.shiny-output-error').count(),0);
  console.log('OK: 40 medições; crossover acessível nos dois modos, conteúdo, matriz e plano preservados.');
 }catch(e){await page.screenshot({path:out+'/falha.png'});throw e;}finally{fs.writeFileSync(out+'/interface-medidas.json',JSON.stringify(reports,null,2));await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
