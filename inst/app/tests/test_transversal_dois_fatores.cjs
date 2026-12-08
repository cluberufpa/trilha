/* Referência fatorial: geometria, semântica e alternância na interface real. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-dois-fatores');fs.mkdirSync(out,{recursive:true});
async function run(zoom,width,height){
 const suffix=`${Math.round(zoom*100)}-${width}`,profile=fs.mkdtempSync(path.join(out,'perfil-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},${height}`]});
 const page=browser.pages()[0];page.setDefaultTimeout(90000);const errors=[],results=[];
 page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(300);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));await page.waitForTimeout(200);await page.evaluate(()=>scrollTo(0,0));};
 async function capture(name){
  const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));
  const shot=await cdp.send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});
  fs.writeFileSync(path.join(out,`${name}-${suffix}.png`),Buffer.from(shot.data,'base64'));await cdp.detach();
 }
 try{
  const deadline=Date.now()+90000;
  for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor();
  for(const variante of ['um_fator','dois_fatores','um_fator','dois_fatores']){
   await field('tipo_transversal').selectOption(variante);
   const svg=field('variante_esquema').locator(`figure >svg[data-forma="${variante}"]:visible`);await svg.waitFor();await idle();
   const result=await svg.evaluate(el=>{
    const rect=e=>e.getBoundingClientRect().toJSON(),bounds=rect(el),scale=bounds.width/el.viewBox.baseVal.width;
    const texts=[...el.querySelectorAll('text')].map(e=>({text:e.textContent,...rect(e)}));
    const dots=[...el.querySelectorAll('circle[data-papel]')].map(e=>({papel:e.dataset.papel,...rect(e)}));
    const overlap=(a,b)=>Math.min(a.right,b.right)-Math.max(a.left,b.left)>1&&Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1;
    const conflicts=texts.flatMap((t,i)=>[...texts.slice(i+1).filter(o=>overlap(t,o)).map(o=>[t.text,o.text]),...dots.filter(d=>overlap(t,d)).map(d=>[t.text,d.papel])]);
    const clipped=[...el.querySelectorAll('text,rect,circle,line,path,polygon')].filter(e=>!e.closest('defs')).filter(e=>{const b=rect(e);return b.left<bounds.left-.5||b.top<bounds.top-.5||b.right>bounds.right+.5||b.bottom>bounds.bottom+.5;}).map(e=>e.outerHTML);
    const grid=el.closest('.obs-layout-grade'),panels=[...grid.children].map(rect),panel=el.closest('.obs-layout-painel'),p=rect(panel);
    const scrolls=[...grid.querySelectorAll('*')].filter(n=>n.getClientRects().length&&['auto','scroll'].some(v=>[getComputedStyle(n).overflowY,getComputedStyle(n).overflowX].includes(v))&&(n.scrollHeight>n.clientHeight+2||n.scrollWidth>n.clientWidth+2)).map(n=>n.className);
    return{variant:el.dataset.forma,layout:el.classList.contains('obs-esquema-estreito')?'estreito':'amplo',bounds,conflicts,clipped,panels,scrolls,limited:grid.hasAttribute('data-obs-limitado'),notice:grid.previousElementSibling.textContent,
     inside:bounds.left>=p.left&&bounds.right<=p.right&&bounds.bottom<=p.bottom,
     minFont:Math.min(...[...el.querySelectorAll('text')].map(t=>parseFloat(t.getAttribute('font-size'))*scale)),
     content:el.textContent,
     counts:[...el.querySelectorAll('[data-papel="combinacao"]')].map(n=>n.querySelectorAll('[data-papel="ua"]').length)};
   });
   assert.deepEqual(result.conflicts,[],suffix+' '+variante+': textos e símbolos separados');
   assert.deepEqual(result.clipped,[],suffix+' '+variante+': sem cortes');
   assert.deepEqual(result.scrolls,[],'Sem rolagem interna');assert.ok(result.inside,'Figura inteira dentro da coluna esquerda');
   for(const key of ['width','height','top','bottom'])assert.ok(Math.abs(result.panels[0][key]-result.panels[1][key])<1,'Painéis iguais: '+key);
   if(result.limited)assert.ok(result.notice.includes('Limite desta janela'));
   if(variante==='dois_fatores'){
    assert.deepEqual(result.counts,[5,5,5,5]);
    assert.equal(await svg.locator('[data-papel="subamostra"]').count(),3);
    assert.equal(await svg.locator('[data-papel="ua-ampliada"]').count(),1);
    assert.ok(!result.content.includes('Transversal comparativo: dois fatores cruzados'));
    for(const label of ['Todas as combinações dos dois fatores','Fator 1','Fator 2','Nível A','Nível B','Nível X','Nível Y','A × X','A × Y','B × X','B × Y','Dois fatores de comparação','Uma UA ampliada','Subamostras (opcionais)','sem atribuição de tratamentos.'])assert.ok(result.content.includes(label),label);
    assert.ok(await svg.locator('[data-papel="ampliacao"]').evaluate(n=>{
     const ua=n.querySelector('[data-papel="ua-ampliada"]');return [...n.querySelectorAll('[data-papel="subamostra"]')].every(s=>s.getAttribute('fill')==='none'&&s.hasAttribute('stroke-dasharray')&&Math.hypot(s.getAttribute('cx')-ua.getAttribute('cx'),s.getAttribute('cy')-ua.getAttribute('cy'))+Number(s.getAttribute('r'))<=Number(ua.getAttribute('r')));
    }));
   }
   results.push(result);await capture(variante);
  }
  for(const result of results.slice(1))for(const key of ['width','height','top','left'])assert.ok(Math.abs(result.bounds[key]-results[0].bounds[key])<1,`Área da figura estável: ${key} (${result.bounds[key]} / ${results[0].bounds[key]})`);
  await field('etapas').locator(':scope >li >a').filter({hasText:'Definições'}).click();await idle();
  await field('pergunta').fill('Comparar espécies e sexos observados na mesma coleta.');await field('pergunta').press('Tab');
  await field('etapas').locator(':scope >li >a').filter({hasText:'Tipo'}).click();await idle();
  await field('tipo_transversal').selectOption('um_fator');await idle();await field('tipo_transversal').selectOption('dois_fatores');await idle();
  await field('etapas').locator(':scope >li >a').filter({hasText:'Definições'}).click();await idle();
  assert.equal(await field('pergunta').inputValue(),'Comparar espécies e sexos observados na mesma coleta.');
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  console.log(`OK ${suffix}: duas figuras estáveis, 20 UAs, três subamostras, sem sobreposições ou cortes.`);
 }catch(e){try{await capture('falha');}catch{}throw e;}
 finally{fs.writeFileSync(path.join(out,`medidas-${suffix}.json`),JSON.stringify(results,null,2));await browser.close();if(path.dirname(fs.realpathSync(profile))===fs.realpathSync(out))fs.rmSync(profile,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{for(const args of [[1,1648,1000],[.75,1648,1000],[1,1100,1000]].filter(a=>!process.argv[3]||process.argv[3]===`${Math.round(a[0]*100)}-${a[1]}`))await run(...args);})().catch(e=>{console.error(e);process.exitCode=1;});
