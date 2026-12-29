const fs=require('node:fs'),cp=require('node:child_process'),path=require('node:path');
const assert=require('node:assert/strict');
const out=path.resolve(__dirname,'../../../outputs/gradiente-categoria-tipo');
const zoom=Number(process.argv[2]||100)/100, port=9399;
const profile=path.join(out,'chrome-'+Math.round(zoom*100));
fs.mkdirSync(path.join(profile,'Default'),{recursive:true});
fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
const chrome=cp.spawn('C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless=new','--disable-gpu','--no-first-run','--no-default-browser-check','--remote-debugging-port='+port,'--user-data-dir='+profile,'--window-size=1595,924','about:blank'],{windowsHide:true,stdio:'ignore'});
const wait=ms=>new Promise(r=>setTimeout(r,ms));
async function until(fn,timeout=60000){const t=Date.now();for(;;){try{const r=await fn();if(r)return r}catch{}if(Date.now()-t>timeout)throw Error('Timeout');await wait(250)}}
(async()=>{let ws;try{
const tabs=await until(async()=>{const a=await(await fetch('http://127.0.0.1:'+port+'/json/list')).json();return a.find(t=>t.type==='page')});
ws=new WebSocket(tabs.webSocketDebuggerUrl);await new Promise(r=>ws.addEventListener('open',r,{once:true}));let id=0;const pending=new Map();
ws.addEventListener('message',e=>{const m=JSON.parse(e.data);if(m.id){const p=pending.get(m.id);pending.delete(m.id);m.error?p.reject(m.error):p.resolve(m.result)}});
const call=(method,params={})=>new Promise((resolve,reject)=>{const key=++id;pending.set(key,{resolve,reject});ws.send(JSON.stringify({id:key,method,params}))});
const evaluate=async(expression)=>{const r=await call('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value};
await call('Page.enable');await call('Runtime.enable');await call('Page.navigate',{url:process.env.TRILHA_TEST_URL||'http://127.0.0.1:4863'});
await until(()=>evaluate('!!document.querySelector("#main_navbar.shiny-bound-input")'));
await evaluate("document.querySelector('a[data-value=\"Estudo de gradiente\"]').click()");
await until(()=>evaluate('!!document.querySelector("#obs_gradiente-tipo_gradiente")'));
await evaluate('document.querySelector("#obs_gradiente-tipo_gradiente").value="categoria";document.querySelector("#obs_gradiente-tipo_gradiente").dispatchEvent(new Event("change",{bubbles:true}))');
await wait(1800);
await evaluate('document.querySelector("#trilha-toggle-sidebar").click()');
await wait(900);
console.log(await evaluate("JSON.stringify({viewport:[innerWidth,innerHeight,devicePixelRatio],blocks:[...document.querySelectorAll(\".obs-categoria-bloco\")].map(e=>({rect:e.getBoundingClientRect().toJSON(),font:getComputedStyle(e).fontSize})),image:document.querySelector(\".obs-categoria-imagem img\").getBoundingClientRect().toJSON(),errors:[...document.querySelectorAll(\".shiny-output-error\")].filter(e=>e.getClientRects().length).map(e=>e.textContent)})"));
const metrics=await evaluate("(()=>{const q=s=>document.querySelector(s),r=e=>e.getBoundingClientRect().toJSON();const grid=q('.obs-gradiente-tipo').closest('.obs-layout-grade');return {panels:[...grid.children].map(r),image:{...r(q('.obs-categoria-imagem img')),naturalWidth:q('.obs-categoria-imagem img').naturalWidth,naturalHeight:q('.obs-categoria-imagem img').naturalHeight,fit:getComputedStyle(q('.obs-categoria-imagem img')).objectFit},blocks:[...document.querySelectorAll('.obs-categoria-bloco')].map(r),viewport:innerHeight,overflow:document.documentElement.scrollWidth-innerWidth,errors:[...document.querySelectorAll('.shiny-output-error')].filter(e=>e.getClientRects().length).map(e=>e.textContent)}})()");
assert.ok(Math.abs(metrics.panels[0].width-metrics.panels[1].width)<2);
assert.ok(Math.abs(metrics.panels[0].height-metrics.panels[1].height)<2);
assert.equal(metrics.image.naturalWidth,1448);assert.equal(metrics.image.naturalHeight,1086);assert.equal(metrics.image.fit,"contain");assert.ok(metrics.blocks[2].bottom<=metrics.viewport);assert.ok(metrics.overflow<2);assert.deepEqual(metrics.errors,[]);
fs.writeFileSync(path.join(out,"medidas-"+Math.round(zoom*100)+".json"),JSON.stringify(metrics,null,2));
const shot=await call('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});fs.writeFileSync(path.join(out,'interface-'+Math.round(zoom*100)+'.png'),Buffer.from(shot.data,'base64'));
const examples=await evaluate("(()=>{const e=document.querySelector('.obs-categoria-exemplos');return {bottom:e.getBoundingClientRect().bottom,top:e.getBoundingClientRect().top,items:e.querySelectorAll('li').length,viewport:innerHeight,imageBottom:document.querySelector('.obs-categoria-imagem img').getBoundingClientRect().bottom}})()");
assert.equal(examples.items,2);assert.ok(examples.top>=examples.imageBottom);assert.ok(examples.bottom<=examples.viewport,'exemplos abaixo da imagem cabem na janela');
const configBefore=await evaluate('JSON.stringify(["gradiente_nome","gradiente_unidade","n_estacoes"].map(id=>document.getElementById("obs_gradiente-"+id)?.value))');
for(const variant of ['continuo','faixas','categoria','dois_eixos']) {
 await evaluate('document.querySelector("#obs_gradiente-tipo_gradiente").value='+JSON.stringify(variant)+';document.querySelector("#obs_gradiente-tipo_gradiente").dispatchEvent(new Event("change",{bubbles:true}))');
 await wait(500);
 const visible=await evaluate('!!document.querySelector(".obs-categoria-direita").getClientRects().length');
 assert.equal(visible,variant==='categoria');
}
assert.equal(await evaluate('JSON.stringify(["gradiente_nome","gradiente_unidade","n_estacoes"].map(id=>document.getElementById("obs_gradiente-"+id)?.value))'),configBefore);
await evaluate('document.querySelector("#obs_gradiente-tipo_gradiente").value="categoria";document.querySelector("#obs_gradiente-tipo_gradiente").dispatchEvent(new Event("change",{bubbles:true}))');
await wait(500);
await evaluate('document.querySelector("#trilha-toggle-sidebar").click()');await wait(500);
assert.deepEqual(await evaluate('[...document.querySelectorAll(".shiny-output-error")].filter(e=>e.getClientRects().length).map(e=>e.textContent)'),[]);
const openMetrics=await evaluate("(()=>{const e=document.querySelector('.obs-categoria-direita');return {bottom:e.getBoundingClientRect().bottom,height:innerHeight,blocks:[...e.children].map(b=>({h:b.clientHeight,scroll:b.scrollHeight})),image:document.querySelector('.obs-categoria-imagem img').getBoundingClientRect().toJSON()}})()");
assert.ok(openMetrics.bottom<=openMetrics.height,'conteúdo integral com sidebar aberta');
assert.ok(openMetrics.blocks.every(b=>b.scroll<=b.h+2));
const shotOpen=await call('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
fs.writeFileSync(path.join(out,'interface-sidebar-'+Math.round(zoom*100)+'.png'),Buffer.from(shotOpen.data,'base64'));
// Janela menor: preservar conteúdo integral com adaptação e rolagem da página.
await call('Emulation.setDeviceMetricsOverride',{width:850,height:700,deviceScaleFactor:1,mobile:false});await wait(700);
assert.equal(await evaluate('getComputedStyle(document.querySelector(".obs-categoria-imagem img")).objectFit'),'contain');
assert.ok(await evaluate('document.querySelector(".obs-categoria-bloco:last-child").scrollHeight<=document.querySelector(".obs-categoria-bloco:last-child").clientHeight+2'));
console.log('TIPO_GRADIENTE_CATEGORIA_LAYOUT_OK '+Math.round(zoom*100)+'%');

}finally{if(ws)ws.close();chrome.kill()}})().catch(e=>{console.error(e);process.exitCode=1});
