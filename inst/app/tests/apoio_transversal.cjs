// Abre "Transversal comparativo" e devolve as ações usadas nos dois testes da tela.
const {chromium}=require('playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
exports.abrir=async function(pasta,{zoom=1,width=1606,height=1000}={}){
 const out=path.resolve('outputs',pasta);fs.mkdirSync(out,{recursive:true});
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const contexto=await browser.newContext({viewport:{width:Math.round(width/zoom),height:Math.round(height/zoom)},deviceScaleFactor:zoom});
 const page=await contexto.newPage(),erros=[];page.setDefaultTimeout(60000);page.on('pageerror',e=>erros.push(e.message));
 const root=page.locator('.obs-transversal'),campo=id=>page.locator('#obs_transversal_comparativo-'+id);
 // Parado: o servidor livre e nada sendo recalculado por 500 ms seguidos.
 const livre=async()=>{await page.waitForTimeout(200);await page.evaluate(()=>new Promise(ok=>{let desde=performance.now();const t=setInterval(()=>{
  const h=document.documentElement;if(h.classList.contains('shiny-busy')||[...document.querySelectorAll('.recalculating')].some(n=>n.getClientRects().length))desde=performance.now();
  if(performance.now()-desde>500){clearInterval(t);ok();}},50);}));};
 const aba=async nome=>{await campo('etapas').locator(':scope >li >a').filter({hasText:nome}).click();await livre();};
 const sub=async nome=>{await root.getByRole('tab',{name:nome,exact:true}).click();await livre();};
 const escrever=async(id,v)=>{await campo(id).fill(String(v));await campo(id).press('Tab');await livre();};
 // Nada passa da largura da página, e nenhuma saída mostra erro.
 const inteira=async nome=>{
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)<2,nome+': nada além da largura');
  assert.deepEqual(await root.locator('.shiny-output-error:visible').allInnerTexts(),[],nome+': sem erro na tela');
  await page.screenshot({path:path.join(out,nome.replace(/[^\p{L}\p{N}-]+/gu,'_')+'.png'),fullPage:true});
 };
 await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded'});
 await page.locator('#main_navbar.shiny-bound-input').waitFor();
 await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'}).click();
 await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
 await campo('tipo_um_fator_figura').waitFor();await livre();
 return {browser,page,root,campo,livre,aba,sub,escrever,inteira,erros,out};
};
