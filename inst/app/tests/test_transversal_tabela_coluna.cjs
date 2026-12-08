/* Quantidades permanecem na coluna direita; apenas a tabela rola. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-tabela-coluna');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1648,height:1000}});page.setDefaultTimeout(60000);
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(350);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab=async name=>{await field('etapas').locator(':scope >li >a').filter({hasText:name}).click();await idle();};
 const fill=async(id,value)=>{await field(id).fill(value);await field(id).press('Tab');await idle();};
 const nomes=Array.from({length:12},(_,i)=>'Grupo '+String.fromCharCode(65+i)).join(', ');
 const region=page.getByRole('region',{name:'Quantidades por grupo',exact:true});
 const errors=[],results=[];page.on('pageerror',e=>errors.push(e.message));let baseline;
 async function conferir(label,rows){
  await region.locator('tbody tr').first().waitFor();await page.waitForFunction(n=>document.querySelectorAll('.obs-quantidades-tabela tbody tr').length===n,rows);await idle();await page.evaluate(()=>scrollTo(0,0));
  assert.equal(await page.getByText('Entenda a composição',{exact:true}).count(),0);
  assert.equal(await page.getByRole('button',{name:/Editar quantidades dos/}).count(),0);
  assert.equal(await page.locator('dialog[open]').count(),0);
  const data=await region.evaluate(el=>{
   const p=el.closest('.obs-def-painel'),table=el.querySelector('table');
   return{painel:p.getBoundingClientRect().toJSON(),altura:el.clientHeight,total:el.scrollHeight,overflow:getComputedStyle(el).overflowY,noDialogo:!!el.closest('dialog'),noComplemento:!!el.closest('.obs-def-continuacao'),noPainel:!!table.closest('.obs-quantidades-coluna')};
  });
  assert.ok(data.noPainel&&!data.noDialogo&&!data.noComplemento,label+': tabela permanece no painel direito');assert.equal(data.overflow,'auto');
  assert.ok(Math.abs(data.painel.height-574.5)<.2,label+': altura do painel conservada');
  if(baseline&&page.viewportSize().width===1648)for(const key of ['width','height','left','top','bottom'])assert.ok(Math.abs(data.painel[key]-baseline[key])<.2,label+': borda constante '+key);else if(!baseline)baseline=data.painel;
  if(rows>=8)assert.ok(data.total>data.altura+20,label+': rolagem disponível');
  results.push({label,rows,...data});console.log('OK: '+label);
 }
 try{
  const deadline=Date.now()+90000;for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});
  await conferir('Três grupos sem pool',3);await page.screenshot({path:path.join(out,'tres-grupos.png'),fullPage:true});
  await field('amostras_compostas').check();await fill('fator_niveis',nomes);await conferir('Doze grupos com pool',12);
  await fill('uas_grupo_12','17');await fill('pool_grupo_12','3');await conferir('Última linha editada',12);
  await region.evaluate(el=>el.scrollTop=el.scrollHeight);await page.screenshot({path:path.join(out,'doze-grupos-rolagem.png'),fullPage:true});
  for(const variante of ['dois_fatores','sitios_categorias','tempo_fator']){
   await tab('Tipo');await field('tipo_transversal').selectOption(variante);await idle();await tab('Definições');
   await fill('fator_niveis','Grupo A, Grupo B, Grupo C, Grupo D');
   await conferir(variante,variante==='sitios_categorias'?4:8);
  }
  await tab('Tipo');await field('tipo_transversal').selectOption('um_fator');await idle();await tab('Definições');await fill('fator_niveis',nomes);
  await conferir('Valores recuperados ao voltar',12);assert.equal(await field('uas_grupo_12').inputValue(),'17');assert.equal(await field('pool_grupo_12').inputValue(),'3');
  await field('amostras_compostas').uncheck();await idle();await field('amostras_compostas').check();await idle();assert.equal(await field('pool_grupo_12').inputValue(),'3');
  await page.setViewportSize({width:1000,height:1000});await idle();await conferir('Janela menor',12);
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(results,null,2));
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}
 finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
