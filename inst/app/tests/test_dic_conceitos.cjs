// Prévia: Rscript tmp/dic-layout-previa.R. Integração: URL da aplicação + --full-app.
const {chromium}=require('playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const full=process.argv.includes('--full-app'),out=path.resolve('outputs/dic-conceitos',full?'completa':'.');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1573,height:950}}),errors=[],reports=[];page.setDefaultTimeout(full?90000:30000);
 page.on('pageerror',e=>errors.push(e.message));
 const idle=async()=>{await page.waitForTimeout(500);};
 try {
  const url=process.argv[2]||'http://127.0.0.1:4672',deadline=Date.now()+90000;
  for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded'});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  if(full)await page.locator('#main_navbar a[data-value]').filter({hasText:'DIC (Inteiramente Casualizado)'}).first().evaluate(n=>n.click());
  const root=page.locator('.exp-dic');await root.waitFor();
  // A navegação real do bslib pode colocar o ul diretamente no cartão.
  const support=root.locator('.exp-resultados ul.nav >li>a').filter({hasText:'Conceitos de apoio'});
  await page.locator('#experimental_dic-dic_factor_name').fill('Ração de teste');await page.locator('#experimental_dic-seed').fill('2027');
  await page.locator('#experimental_dic-btn_generate').click();await root.locator('#experimental_dic-plot_croqui img').waitFor();
  const image=await root.locator('#experimental_dic-plot_croqui img').getAttribute('src');
  await support.click();const help=root.locator('.dic-apoio');await help.waitFor();
  const links=help.locator('.nav-pills >li >a');assert.equal(await links.count(),11);
  assert.equal(await help.locator('input,button,select,textarea').count(),0,'Apoio somente de leitura');
  const names=await links.allTextContents();
  for(let i=0;i<names.length;i++){
   await links.nth(i).click();await idle();
   const article=help.locator('[data-dic-conceito]:visible');assert.equal(await article.count(),1);
   assert.equal(await article.locator('.dic-conceito-pontos >li').count(),3);
   assert.equal(await article.locator('figure').count(),1);assert.equal(await article.locator('figcaption').count(),1);
   for(const selector of ['.dic-conceito-aplicacao','.dic-conceito-cuidado','.dic-conceito-trilha'])assert.ok((await article.locator(selector).innerText()).trim().length>25);
   const data=await article.evaluate(e=>({id:e.dataset.dicConceito,title:e.querySelector('h3').textContent,overflow:document.documentElement.scrollWidth-innerWidth,rect:e.getBoundingClientRect().toJSON(),internalScroll:[e,...e.querySelectorAll('*')].some(n=>/auto|scroll/.test(getComputedStyle(n).overflowY)&&n.scrollHeight>n.clientHeight+2)}));
   assert.ok(data.overflow<2,data.id+': sem excedente horizontal');assert.equal(data.internalScroll,false,data.id+': altura natural');
   if(data.id==='dic'){
    const labels=await article.locator('svg[aria-label]').evaluateAll(nodes=>nodes.map(n=>n.getAttribute('aria-label').trim()));assert.equal(labels.length,12);
    for(const treatment of ['A','B','C'])assert.equal(labels.filter(x=>x.endsWith('tratamento '+treatment)).length,4);
   }
   if(data.id==='croqui')assert.equal(await article.locator('.dic-conceito-grade >div').count(),12);
   if(data.id==='modelo')assert.match(await article.innerText(),/resíduos/);
   await page.screenshot({path:path.join(out,data.id+'.png'),fullPage:true});reports.push(data);
  }
  for(const [width,height]of [[1100,850],[700,900]]){
   await page.setViewportSize({width,height});await links.first().click();await idle();
   const data=await help.evaluate(e=>{
    const nav=e.querySelector('.nav-pills').getBoundingClientRect().toJSON(),content=e.querySelector('[data-dic-conceito]').getBoundingClientRect().toJSON();
    return {width:innerWidth,nav,content,overflow:document.documentElement.scrollWidth-innerWidth};
   });
   assert.ok(data.overflow<2);
   if(width>767)assert.ok(data.nav.right<data.content.left+2,'Duas colunas preservadas');else assert.ok(data.nav.bottom<=data.content.top,'Navegação empilhada na tela estreita');
   await page.screenshot({path:path.join(out,'abertura-'+width+'.png'),fullPage:true});reports.push(data);
  }
  await page.setViewportSize({width:1573,height:950});
  await root.locator('.exp-resultados ul.nav >li>a').filter({hasText:'Configurações do planejamento e croqui'}).click();await idle();
  assert.equal(await page.locator('#experimental_dic-dic_factor_name').inputValue(),'Ração de teste');assert.equal(await page.locator('#experimental_dic-seed').inputValue(),'2027');
  assert.equal(await root.locator('#experimental_dic-plot_croqui img').getAttribute('src'),image,'Conceitos não alteram o sorteio');
  if(!full){
   await page.locator('#main_navbar .dropdown-toggle').click();await page.locator('#main_navbar a[data-value="experimental_dbc"]').click();
   const other=page.locator('.exp-estudio:visible');await other.locator('.exp-resultados ul.nav >li>a').filter({hasText:'Conceitos de apoio'}).click();
   assert.equal(await other.locator('[data-apoio-experimental="DBC"]').count(),1);assert.equal(await other.locator('.planejamento-apoio .nav-pills >li>a').count(),8,'Apoio específico do DBC');
  }
  assert.equal(await page.locator('.shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(out,'conferencia.json'),JSON.stringify(reports,null,2));
  console.log('OK: 11 conceitos específicos, esquemas, conteúdo acessível, navegação, responsividade e sorteio preservado'+(full?' na aplicação completa.':'; apoio próprio do DBC disponível.'));
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
