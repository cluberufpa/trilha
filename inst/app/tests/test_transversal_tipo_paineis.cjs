/* Tipo: painéis iguais e fixos pela janela, com conteúdo inteiro dentro deles. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-tipo-paineis');fs.mkdirSync(out,{recursive:true});
const url=process.argv[2]||'http://127.0.0.1:4636';
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1648,height:840}});page.setDefaultTimeout(60000);
 const errors=[],results=[];page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(350);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 try{
  const deadline=Date.now()+90000;for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  console.log('Aba Tipo pronta');
  for(const config of [{width:1648,collapse:true},{width:1462,collapse:false},{width:1000,collapse:false}]){
   await page.setViewportSize({width:config.width,height:840});
   if(await page.locator('.trilha-sidebar').isVisible()===config.collapse)await page.locator('#trilha-toggle-sidebar').click();
   await idle();let baseline;
   for(const variante of ['um_fator','dois_fatores','sitios_categorias','tempo_fator']){
    await field('tipo_transversal').selectOption(variante);
    const forma=({sitios_categorias:'sitios',tempo_fator:'tempo'})[variante]||variante;
    await field('variante_esquema').locator(`figure >svg[data-forma="${forma}"]:visible`).waitFor();await idle();await page.evaluate(()=>scrollTo(0,0));
    const data=await page.locator('.obs-inicio-grade').evaluate(grid=>{
     const rect=e=>e.getBoundingClientRect().toJSON();
     const panels=[...grid.children].map(p=>{const r=rect(p),it=[...p.querySelectorAll('h5,p,li,select,figcaption,.obs-tipo-distincao,figure >svg')].filter(e=>e.getClientRects().length);return{...r,excedentes:it.filter(e=>{const b=rect(e);return b.bottom>r.bottom-6||b.left<r.left||b.right>r.right;}).map(e=>e.textContent.slice(0,100)),scroll:p.scrollWidth>p.clientWidth+1};});
     const svg=[...grid.querySelectorAll('figure >svg')].find(e=>e.getClientRects().length),nota=grid.querySelector('.obs-tipo-distincao');
     return{panels,svg:rect(svg),nota:nota&&nota.getClientRects().length?rect(nota):null,janela:innerHeight,cols:getComputedStyle(grid).gridTemplateColumns.split(' ').length};
    });
    const [a,b]=data.panels;
    assert.ok(Math.abs(a.width-b.width)<.2,'Mesma largura');assert.ok(Math.abs(a.height-b.height)<.2,'Mesma altura');
    for(const p of data.panels){assert.deepEqual(p.excedentes,[],variante+': conteúdo inteiro no painel');assert.equal(p.scroll,false);}
    if(data.cols===2){assert.ok(Math.abs(a.top-b.top)<.2);assert.ok(a.bottom<=data.janela-16,'Painéis cabem na altura da janela');}
    if(baseline)for(let i=0;i<2;i++)for(const key of ['width','height','top','bottom'])assert.ok(Math.abs(data.panels[i][key]-baseline[i][key])<.2,variante+': dimensão fixa '+key);else baseline=data.panels;
    if(variante==='um_fator'){
     assert.ok(Math.abs((data.svg.left+data.svg.right)/2-(a.left+a.right)/2)<1,'Figura centralizada');
     assert.ok(data.nota&&data.nota.top>=data.svg.bottom-1,'Texto abaixo da figura');
     await page.screenshot({path:path.join(out,`tipo-${config.width}.png`),fullPage:true});
    }
    assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);
    results.push({width:config.width,variante,...data});console.log('OK: '+config.width+' '+variante);
   }
  }
  assert.deepEqual(errors,[]);fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(results,null,2));
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}
 finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
