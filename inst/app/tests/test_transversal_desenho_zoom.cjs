/* O gráfico conserva sua proporção na tela e as contagens vêm do formulário. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-desenho-revisao');
const url=process.argv[2]||'http://127.0.0.1:4636';fs.mkdirSync(out,{recursive:true});
async function run(zoom) {
 const suffix=String(Math.round(zoom*100)),profile=fs.mkdtempSync(path.join(out,'chrome-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1600,1100']});
 const page=browser.pages()[0];page.setDefaultTimeout(60000);
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(350);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab=async name=>{await field('etapas').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const sub=async name=>{await tab('Definições');await field('definicoes_transversal').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const fill=async(id,value)=>{await field(id).fill(value);await field(id).press('Tab');await idle();};
 const reports=[];let lastSrc;
 async function capture(name) {
  await tab('Desenho');const image=field('esquema_transversal').locator('img');
  await image.waitFor({state:'visible'});
  if(lastSrc)await page.waitForFunction(old=>document.querySelector('#obs_transversal_comparativo-esquema_transversal img')?.getAttribute('src')!==old,lastSrc);
  await image.evaluate(el=>el.complete&&el.naturalWidth>0?null:new Promise(resolve=>el.addEventListener('load',resolve,{once:true})));
  await idle();await page.evaluate(()=>document.fonts.ready);
  const bounds=await image.evaluate(el=>({rect:el.getBoundingClientRect().toJSON(),natural:[el.naturalWidth,el.naturalHeight],container:el.parentElement.getBoundingClientRect().toJSON(),viewport:[innerWidth,innerHeight,devicePixelRatio]}));
  assert.ok(Math.abs(bounds.rect.width/bounds.rect.height-bounds.natural[0]/bounds.natural[1])<.01,'Proporção preservada');
  assert.ok(bounds.rect.height>0&&bounds.rect.width>0,'Imagem visível por inteiro');
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Sem corte horizontal da página');
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);
  assert.ok(Math.abs(bounds.viewport[2]-zoom)<.01,'Zoom nativo');
  lastSrc=await image.getAttribute('src');await page.evaluate(()=>scrollTo(0,0));
  const filename=`${name}-${suffix}.png`;
  if(zoom===1)await page.screenshot({path:path.join(out,filename),fullPage:true});
  else {
   const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.ceil(Math.max(innerHeight,document.documentElement.scrollHeight)*devicePixelRatio)}));
   const shot=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:true,clip:{x:0,y:0,...size,scale:1}});
   fs.writeFileSync(path.join(out,filename),Buffer.from(shot.data,'base64'));await cdp.detach();
  }
  reports.push({name,filename,...bounds});console.log('OK: '+name+' em '+suffix+'%');
 }
 try {
  const deadline=Date.now()+90000;
  for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua Pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  if(!process.env.DESENHO_CAPTURA_FINAL)await capture('individual');
  await sub('Grupos e Quantidades');await fill('fator_nome','espécie e origem do desembarque');
  await fill('fator_niveis','Pescada-amarela da costa oriental, Pescada-corvina da costa ocidental, Tambaqui de várzea conservada');
  await fill('unidade_item','porção de tecido da bexiga natatória de um peixe');
  await fill('uas_grupo_1','1');await fill('uas_grupo_2','25');await fill('uas_grupo_3','60');
  await field('amostras_compostas').check();await idle();await fill('pool_grupo_2','3');await fill('pool_grupo_3','12');
  await sub('Plano de Coletas e Medições');await fill('var_nome_1','concentracao_de_acidos_graxos_poli_insaturados');await fill('var_nome_2','colesterol_total_na_bexiga_natatoria');
  await capture('nomes-longos-pool');
  if(!process.env.DESENHO_CAPTURA_FINAL) {
  await sub('Grupos e Quantidades');await field('amostras_compostas').uncheck();await idle();
  await capture('nomes-longos-individual');
  await sub('Grupos e Quantidades');await field('amostras_compostas').check();await idle();
  assert.equal(await field('pool_grupo_3').inputValue(),'12','Pool preservado ao ocultar');
  await fill('fator_niveis','Habitat A, Habitat B, Habitat C, Habitat D, Habitat E, Habitat F, Habitat G, Habitat H');
  await capture('muitos-grupos');
  }
  assert.deepEqual(errors,[]);fs.writeFileSync(path.join(out,`zoom-${suffix}.json`),JSON.stringify(reports,null,2));
 }catch(e){await page.screenshot({path:path.join(out,`falha-${suffix}.png`),fullPage:true});throw e;}
 finally{await browser.close();const resolved=fs.realpathSync(profile);if(path.dirname(resolved)===fs.realpathSync(out))fs.rmSync(resolved,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{for(const zoom of [1,.75])await run(zoom);})().catch(e=>{console.error(e);process.exitCode=1;});
