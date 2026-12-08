const {chromium}=require('playwright');
const assert=require('node:assert/strict'),fs=require('node:fs');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1573,height:825}});page.setDefaultTimeout(120000);
 const out='outputs/transversal-sitios';fs.mkdirSync(out,{recursive:true});
 try {
 await page.goto(process.argv[2] || 'http://127.0.0.1:4636');
 await page.locator('#main_navbar.shiny-bound-input').waitFor();
 await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();
 await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 await field('tipo_transversal').selectOption('sitios_categorias');
 await page.locator('.obs-sitios-tabela').waitFor();
 const results=[];
 for(const [width,height] of [[1573,825],[1648,1000],[1100,825]]){
 await page.setViewportSize({width,height});if(width===1100)await page.locator("#trilha-toggle-sidebar").click();await page.waitForTimeout(1200);
 const svg=field('variante_esquema').locator('svg:visible');
 const data=await svg.evaluate(el=>{
 const rect=e=>e.getBoundingClientRect().toJSON(),grid=el.closest('.obs-layout-grade');
 const panels=[...grid.children].map(rect),texts=[...el.querySelectorAll('text')].map(rect);
 return {panels,bounds:rect(el),limited:grid.hasAttribute('data-obs-limitado'),height:innerHeight,
 conflicts:texts.flatMap((a,i)=>texts.slice(i+1).filter(b=>Math.min(a.right,b.right)>Math.max(a.left,b.left)&&Math.min(a.bottom,b.bottom)>Math.max(a.top,b.top))),
 sites:[...el.querySelectorAll('[data-papel="sitio"]')].map(s=>{const r=rect(s.querySelector('rect'));return [...s.querySelectorAll('circle')].every(c=>{const b=rect(c);return b.left>=r.left&&b.right<=r.right&&b.top>=r.top&&b.bottom<=r.bottom;});}),
 overflow:[...grid.querySelectorAll('p,th,td,h5,select,svg:only-child')].filter(n=>n.getClientRects().length).filter(n=>{const b=rect(n),p=rect(n.closest('.obs-layout-painel'));return b.bottom>p.bottom||b.right>p.right;}).map(n=>n.textContent)};
 });
 assert.equal(await svg.locator('image').getAttribute('href'),'transversal-sitios-referencia.webp');
 assert.equal(await svg.getAttribute('viewBox'),'0 100 1536 924');assert.deepEqual(data.conflicts,[]);assert.deepEqual(data.overflow,[]);
 for(const k of ['width','height','top','bottom'])assert.ok(Math.abs(data.panels[0][k]-data.panels[1][k])<1,k);
 await page.screenshot({path:`${out}/${width}.png`});assert.ok(data.panels[0].bottom<=height-16,'cabe na janela');
 assert.equal(await page.locator('.obs-sitios-tabela tbody tr').count(),7);
 results.push({width,...data});
 }
 fs.writeFileSync(`${out}/medidas.json`,JSON.stringify(results,null,2));console.log('OK: seis sítios, subamostras contidas, tabela e painéis iguais em três janelas.');
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});

