// Execute com a prévia em tools/previa_disposicoes.R na porta 4683.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const out=path.resolve('outputs/disposicoes-base');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 try {
  const page=await browser.newPage({viewport:{width:1600,height:1100}}),errors=[];
  page.on('pageerror',e=>errors.push(e.message));page.setDefaultTimeout(30000);
  await page.goto(process.argv[2]||'http://127.0.0.1:4683',{waitUntil:'domcontentloaded'});
  await page.locator('#espacial-cartoes .disp-cartao').first().waitFor();
  assert.equal(await page.locator('#espacial-cartoes .disp-cartao').first().evaluate(e=>getComputedStyle(e).backgroundImage),'none');
  const choose=async type=>{await page.locator('#espacial-escolher_'+type).click();await page.waitForFunction(type=>document.getElementById('espacial-tipo').value===type,type);await page.waitForTimeout(500);};
  const visible=async id=>page.locator('.shiny-input-container').filter({has:page.locator('#espacial-'+id)}).isVisible();
  for(const type of ['grade','serpentina','estante','linear','agrupamentos','radial']){
   await choose(type);await page.locator('#espacial-croqui img').waitFor();
   assert.equal(await visible('canto'),type==='serpentina');assert.equal(await visible('prateleira_1'),type==='estante');assert.equal(await visible('gradiente'),type==='linear');assert.equal(await visible('fonte'),type==='radial');
   assert.equal(await visible('n_estruturas'),false);
   await page.screenshot({path:path.join(out,'interface-'+type+'.png'),fullPage:true});
  }
  await page.locator('#demonstrar_estados').check();await page.waitForFunction(()=>document.querySelector('#espacial-escolher_radial').getAttribute('aria-disabled')==='true');
  await page.waitForFunction(()=>document.getElementById('espacial-tipo').value==='grade');
  await page.locator('#espacial-escolher_radial').click({force:true});await page.waitForFunction(()=>document.getElementById('espacial-explicacao').textContent.includes('bloqueada'));
  assert.equal(await page.locator('#espacial-tipo').inputValue(),'grade');assert.match(await page.locator('#espacial-explicacao').innerText(),/bloqueada/);
  await choose('linear');await page.waitForFunction(()=>document.getElementById('espacial-explicacao').textContent.includes('Alerta de demonstração'));assert.match(await page.locator('#espacial-explicacao').innerText(),/Alerta de demonstração/);
  await page.locator('#demonstrar_estados').uncheck();
  await page.locator('.shiny-input-container').filter({has:page.locator('#cenario')}).locator('.selectize-input').click();await page.locator('.selectize-dropdown .option[data-value=sem]').click();await choose('estante');
  await page.locator('#espacial-n_estruturas').waitFor({state:'visible'});await page.locator('#espacial-n_estruturas').fill('4');await page.locator('#espacial-n_estruturas').press('Tab');await page.waitForTimeout(500);
  await choose('radial');await page.locator('#espacial-n_estruturas').fill('2');await page.locator('#espacial-n_estruturas').press('Tab');await page.waitForTimeout(300);
  await choose('estante');assert.equal(await page.locator('#espacial-n_estruturas').inputValue(),'4');
  await page.locator('a[data-bs-toggle="tab"]').filter({hasText:'Ficha de campo'}).click();await page.locator('#espacial-ficha table').first().waitFor();
  await page.waitForFunction(()=>document.getElementById('espacial-ficha').innerText.includes('11 entries'));
  const text=await page.locator('#espacial-ficha').innerText();assert.match(text,/11 entries/);assert.doesNotMatch(text,/Bloco/);
  const downloadPromise=page.waitForEvent('download');await page.locator('#espacial-baixar_ficha').click();const download=await downloadPromise;await download.saveAs(path.join(out,'download-interface.xlsx'));
  await page.locator('a[data-bs-toggle="tab"]').filter({hasText:'Configurações e croqui'}).click();
  await page.setViewportSize({width:780,height:1000});await page.waitForTimeout(400);
  assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth+2),false);
  await page.screenshot({path:path.join(out,'interface-estreita.png'),fullPage:true});
  assert.deepEqual(errors,[]);console.log('OK: seis cartões, parâmetros condicionais, alertas, bloqueio, retorno à Grade, quantidades preservadas, paginação, download e largura estreita.');
 }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exit(1)});
