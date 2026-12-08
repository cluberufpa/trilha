/* Quatro esquemas na interface real: semântica, legibilidade e navegação. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const sharp=require('sharp');
const out=path.resolve(__dirname,'../../../outputs/transversal-um-fator');
fs.mkdirSync(out,{recursive:true});
const url=process.argv[2]||'http://127.0.0.1:4636';
const variantes=['um_fator','dois_fatores','sitios_categorias','tempo_fator'];
async function run(zoom,width){
 const suffix=`${Math.round(zoom*100)}-${width}`,profile=fs.mkdtempSync(path.join(out,'chrome-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},1080`]});
 const page=browser.pages()[0];page.setDefaultTimeout(60000);
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(300);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab=async name=>{await field('etapas').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const errors=[],results=[];page.on('pageerror',e=>errors.push(e.message));
 try{
  const deadline=Date.now()+90000;
  for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  console.log('Página aberta: '+suffix);
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  console.log('Esquema inicial pronto: '+suffix);
  const examples=await page.locator('.obs-exemplos-orientacao').innerText();
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});
  await field('pergunta').fill('Comparar medidas entre grupos observados.');await field('pergunta').press('Tab');await idle();
  console.log('Pergunta preenchida: '+suffix);
  await tab('Tipo');
  for(const variante of variantes){
   await field('tipo_transversal').selectOption(variante);await idle();
   const forma=({sitios_categorias:'sitios',tempo_fator:'tempo'})[variante]||variante;
   await field('variante_esquema').locator(`figure >svg[data-forma="${forma}"]:visible`).waitFor();
   const svg=field('variante_esquema').locator('figure >svg:visible');await svg.waitFor();
   assert.equal(await svg.count(),1);
   assert.equal(await field('montar_estudo').count(),0,'Botão removido de todas as variantes');
   assert.equal(await page.locator('.obs-transversal .obs-percurso').count(),0,'Barra de etapas removida');
   const tipoText=await page.locator('.obs-inicio-grade').innerText();
   assert.ok(!tipoText.includes('Outras perguntas que cabem aqui'));
   assert.ok(!tipoText.includes('Use seus próprios grupos, unidades e variáveis. A navegação preserva suas edições.'));
   assert.equal(await page.locator('.obs-exemplos-orientacao').innerText(),examples,'Exemplos sempre visíveis e estáveis');
   assert.equal(await page.locator('.obs-exemplos-orientacao input,.obs-exemplos-orientacao button,.obs-exemplos-orientacao select').count(),0);
   const data=await svg.evaluate(el=>{
    const rect=e=>e.getBoundingClientRect().toJSON(),box=el.viewBox.baseVal;
    const escala=Math.min(rect(el).width/box.width,rect(el).height/box.height);
    const texts=[...el.querySelectorAll('text')].map(e=>({text:e.textContent,...rect(e),font:parseFloat(e.getAttribute('font-size'))*escala}));
    const dots=[...el.querySelectorAll('circle[data-papel]')].filter(e=>e.dataset.papel!=='destaque').map(e=>({papel:e.dataset.papel,...rect(e)}));
    const overlap=(a,b)=>Math.min(a.right,b.right)-Math.max(a.left,b.left)>1&&Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1;
    return {layout:el.classList.contains('obs-esquema-estreito')?'estreito':'amplo',bounds:rect(el),texts,
     conflitos:texts.flatMap((t,i)=>[...texts.slice(i+1).filter(o=>overlap(t,o)).map(o=>[t.text,o.text]),...dots.filter(d=>overlap(t,d)).map(d=>[t.text,d.papel])]),
     cortes:[...el.querySelectorAll('text,rect,circle,line,polygon,path')].filter(e=>{const b=rect(e),lim=rect(el);return b.left<lim.left-.1||b.top<lim.top-.1||b.right>lim.right+.1||b.bottom>lim.bottom+.1;}).map(e=>e.outerHTML),
     uas:[...el.querySelectorAll('[data-papel="ua"]')].map(e=>({tag:e.tagName,fill:e.getAttribute('fill')})),
     subs:[...el.querySelectorAll('[data-papel="subamostra"]')].map(e=>({fill:e.getAttribute('fill'),dash:e.getAttribute('stroke-dasharray')})),
     caixas:[...el.querySelectorAll('rect')].map(e=>({papel:e.dataset.papel,dash:e.getAttribute('stroke-dasharray')}))};
   });
   assert.deepEqual(data.conflitos,[],variante+': textos separados de textos e símbolos');
   assert.deepEqual(data.cortes,[],variante+': figura sem cortes');
   // A ilustração de Um fator se ajusta à área restante do painel fixo.
   const fonteMinima=['um_fator','dois_fatores'].includes(variante)?8:13;
   assert.ok(Math.min(...data.texts.map(t=>t.font))+.1>=fonteMinima,variante+': fontes acompanham a escala solicitada');
   assert.ok(data.subs.length>0&&data.subs.every(s=>s.fill==='none'&&s.dash),'Subamostras vazadas pontilhadas');
   assert.ok(data.caixas.every(c=>!c.dash),'Contornos sólidos');
   if(variante==='sitios_categorias'){
    assert.equal(data.uas.length,6);assert.ok(data.uas.every(u=>u.tag==='rect'));assert.equal(data.subs.length,18);
    for(let n=1;n<=6;n++)assert.ok(data.texts.some(t=>t.text==='Sítio '+n));
   }else{
    assert.ok(data.uas.every(u=>u.tag==='circle'));assert.equal(data.subs.length,3);
    if(variante==='dois_fatores'){
     assert.equal(data.uas.length,20,'Cinco UAs por combinação');
     for(const label of ['A × X','A × Y','B × X','B × Y'])assert.ok(data.texts.some(t=>t.text===label));
    }
    if(variante==='tempo_fator'){
     assert.equal(data.uas.length,9);assert.equal(new Set(data.uas.map(u=>u.fill)).size,1);
     for(let n=1;n<=9;n++)assert.ok(data.texts.some(t=>t.text==='U'+n));
     assert.ok((await field('transversal_compara').innerText()).includes('longitudinal'));
    }
   }
   if(variante==='um_fator'){
    assert.equal(data.uas.length,18,'Seis UAs ilustrativas em cada grupo');
    assert.equal(await svg.locator('[data-papel="grupo"]').count(),3);
    assert.equal(await svg.locator('[data-papel="grupo"] [data-papel="ua"]').count(),18);
    assert.equal(await svg.locator('[data-papel="ua-ampliada"]').count(),1);
    const zoom=await svg.locator('[data-papel="ampliacao"]').evaluate(el=>{
     const ua=el.querySelector('[data-papel="ua-ampliada"]'),x=+ua.getAttribute('cx'),y=+ua.getAttribute('cy'),r=+ua.getAttribute('r');
     return [...el.querySelectorAll('[data-papel="subamostra"]')].every(s=>Math.hypot(+s.getAttribute('cx')-x,+s.getAttribute('cy')-y)+Number(s.getAttribute('r'))<=r);
    });assert.ok(zoom,'Subamostras dentro da mesma UA ampliada');
    assert.ok(!data.texts.some(t=>t.text==='Transversal comparativo: um fator'));
    assert.ok(!data.texts.some(t=>t.text.includes('Grupos preexistentes observados')));
    assert.ok(data.texts.some(t=>t.text==='Um fator de comparação'));
    assert.ok(data.texts.some(t=>t.text.includes('Planeje o número')));
    const column=await svg.evaluate(el=>{const a=el.getBoundingClientRect(),b=el.closest('.obs-inicio-grade >.obs-bloco').getBoundingClientRect();return a.left>=b.left&&a.right<=b.right;});assert.ok(column,'Esquema completo na coluna esquerda');
    await page.evaluate(()=>scrollTo(0,0));
    if(zoom===1)await field('variante_esquema').locator('figure').screenshot({path:path.join(out,`esquema-${suffix}.png`)});
   }else if(variante==='dois_fatores')assert.ok(data.texts.some(t=>t.text.includes('Esquema ilustrativo. Grupos preexistentes,')));
   else assert.ok((await field('variante_esquema').innerText()).includes('Quantidades ilustrativas; não indicam o tamanho da amostra.'));
   assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
   await page.evaluate(()=>scrollTo(0,0));
   const filename=`${variante}-${suffix}.png`;
   if(zoom===1)await page.screenshot({path:path.join(out,filename),fullPage:true});
   else{
    const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.ceil(Math.max(innerHeight,document.documentElement.scrollHeight)*devicePixelRatio)}));
    const shot=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:true,clip:{x:0,y:0,...size,scale:1}});
    fs.writeFileSync(path.join(out,filename),Buffer.from(shot.data,'base64'));await cdp.detach();
    if(variante==='um_fator'){
     // Recorta a captura nativa; o recorte por elemento do Chrome desloca a área em 75%.
     const crop=await svg.evaluate(el=>{const b=el.getBoundingClientRect(),k=devicePixelRatio;return{left:Math.floor(b.left*k),top:Math.floor(b.top*k),width:Math.ceil(b.width*k),height:Math.ceil(b.height*k)};});
     await sharp(Buffer.from(shot.data,'base64')).extract(crop).toFile(path.join(out,`esquema-${suffix}.png`));
    }
   }
   results.push({variante,...data});console.log('OK: '+variante+' '+suffix+' ('+data.layout+')');
  }
  await field('tipo_transversal').selectOption('um_fator');await idle();await tab('Definições');await field('pergunta').waitFor({state:'visible'});
  assert.equal(await field('pergunta').inputValue(),'Comparar medidas entre grupos observados.','Navegar e trocar a ilustração conserva a pergunta');
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(out,'resultado-'+suffix+'.json'),JSON.stringify(results,null,2));
 }catch(e){await page.screenshot({path:path.join(out,'falha-'+suffix+'.png'),fullPage:true});throw e;}
 finally{await browser.close();if(path.dirname(fs.realpathSync(profile))===fs.realpathSync(out))fs.rmSync(profile,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{
 const cases=[[1,1462],[.75,1462],[1,850]].filter(([zoom,width])=>!process.argv[3]||process.argv[3]===`${Math.round(zoom*100)}-${width}`);
 assert.ok(cases.length,'Perfil de janela e zoom válido');
 for(const [zoom,width] of cases)await run(zoom,width);
})().catch(e=>{console.error(e);process.exitCode=1;});
