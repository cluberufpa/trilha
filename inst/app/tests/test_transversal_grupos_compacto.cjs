/* Janela da captura: seis cruzamentos, formulário completo e linhas compactas. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-grupos-compacto');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1573,height:825}});page.setDefaultTimeout(90000);
 const errors=[],results=[];page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(250);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));await page.waitForTimeout(150);await page.evaluate(()=>scrollTo(0,0));};
 const tab=async name=>{await field('etapas').locator(':scope >li >a').filter({hasText:name}).click();await idle();};
 async function measure(name){
  await idle();const data=await page.locator('.obs-grupos-quantidades:visible').evaluate(grid=>{
   const r=n=>n.getBoundingClientRect().toJSON(),visible=n=>n.getClientRects().length&&getComputedStyle(n).display!=='none'&&!n.closest('details:not([open])');
   return{name:'',window:{width:innerWidth,height:innerHeight},panels:[...grid.children].map(p=>({rect:r(p),content:r(p.querySelector('.obs-layout-conteudo'))})),
    rows:[...grid.querySelectorAll('.obs-amostra-tabela tbody tr')].map(r),
    controls:[...grid.querySelectorAll('input,select,textarea')].filter(visible).map(n=>({id:n.id,value:n.value,rect:r(n),label:n.closest('.shiny-input-container')?.querySelector('label')?.textContent})),
    overflows:[...grid.querySelectorAll('*')].filter(n=>visible(n)&&n.clientWidth>0&&['auto','scroll'].some(v=>[getComputedStyle(n).overflowY,getComputedStyle(n).overflowX].includes(v))&&(n.scrollHeight>n.clientHeight+2||n.scrollWidth>n.clientWidth+2)).map(n=>n.id||n.className),
    pageScroll:document.documentElement.scrollHeight-innerHeight,pageOverflow:document.documentElement.scrollWidth-innerWidth,notice:grid.previousElementSibling.hidden?'':grid.previousElementSibling.textContent,
    total:grid.querySelector('[id$="alerta_pool_diagnostico"]')?.textContent};
  });data.name=name;results.push(data);
  if(process.argv.includes('--inspect')){console.log(JSON.stringify(data,null,2));return;}
  const[a,b]=data.panels.map(p=>p.rect);
  for(const k of ['width','height','top','bottom'])assert.ok(Math.abs(a[k]-b[k])<1,'Painéis iguais: '+k);
  assert.ok(a.bottom<=data.window.height-8&&data.window.height-a.bottom<=55,'Bases no limite inferior da janela');
  for(const p of data.panels)assert.ok(p.content.bottom<=p.rect.bottom-5,name+': conteúdo inteiro dentro da moldura');
  assert.ok(data.pageScroll<=2,name+': sem rolagem da página ('+data.pageScroll+')');assert.ok(data.pageOverflow<=1);
  assert.deepEqual(data.overflows,[],name+': sem rolagens internas');assert.equal(data.notice,'','Sem aviso de limite');
  for(const c of data.controls)assert.ok(c.rect.bottom<=a.bottom-4&&c.rect.top>=a.top,name+': campo inteiro '+c.id);
  for(const row of data.rows)assert.ok(row.height>=33&&row.height<=37,name+': linha compacta '+row.height);
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);
  console.log('OK: '+name+' — '+data.rows.length+' linhas, painéis completos e sem rolagem.');
 }
 try{
  const deadline=Date.now()+90000;for(;;){try{await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor();
  await field('tipo_transversal').selectOption('dois_fatores');await idle();
  await page.locator('#trilha-toggle-sidebar').click();await idle();
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});
  await page.waitForFunction(()=>document.querySelectorAll('.obs-grupos-quantidades .obs-amostra-tabela tbody tr').length===6);
  assert.ok(await field('fator2_niveis').evaluate(n=>{
   const a=n.getBoundingClientRect(),b=document.getElementById('obs_transversal_comparativo-fator2_nome').getBoundingClientRect();
   return !!n.closest('.obs-grupos-identificacao')&&Math.abs(a.top-b.top)<1&&a.left>b.right;
  }),'Categorias ao lado do nome do segundo fator');
  assert.equal(await page.locator('.obs-quantidades-coluna [id$="-fator2_niveis"]').count(),0);
  await measure('Dois fatores, seis combinações');
  await page.screenshot({path:path.join(out,process.argv.includes('--inspect')?'inspecao.png':'seis-combinacoes.png'),fullPage:true});
  if(process.argv.includes('--inspect'))return;
  assert.equal(results[0].rows.length,6);assert.ok(results[0].total.includes('30 UAs'));
  await field('fator2_niveis').fill('Fêmea, Macho');await field('fator2_niveis').press('Tab');await idle();
  await page.waitForFunction(()=>document.querySelector('.obs-amostra-tabela tbody').textContent.includes('Macho'));
  await field('pergunta').fill('Como a composição lipídica varia entre espécies e sexos de peixes?');await field('pergunta').press('Tab');
  await field('uas_combinacao_6').fill('7');await field('uas_combinacao_6').press('Tab');await idle();
  await field('amostras_compostas').check();await field('pool_combinacao_6').waitFor({state:'visible'});await field('pool_combinacao_6').fill('3');await field('pool_combinacao_6').press('Tab');await measure('Com pool e quantidades editadas');
  await page.screenshot({path:path.join(out,'seis-combinacoes-pool.png'),fullPage:true});
  await page.locator('.obs-layout-global:visible').getByRole('tab',{name:'Plano de Coletas e Medições',exact:true}).click();await idle();
  await page.locator('.obs-layout-global:visible').getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();await measure('Valores preservados ao voltar');
  assert.equal(await field('uas_combinacao_6').inputValue(),'7');assert.equal(await field('pool_combinacao_6').inputValue(),'3');
  assert.equal(await field('fator2_niveis').inputValue(),'Fêmea, Macho');
  await field('amostras_compostas').uncheck();await idle();
  await field('contexto_ambiental').check();await idle();await field('comparacao_ambiental').evaluate(n=>n.selectize.setValue('outro'));await idle();
  await field('comparacao_ambiental_outro').fill('Locais de desembarque no mesmo período.');await field('comparacao_ambiental_outro').press('Tab');await measure('Comparação ambiental com campo adicional');
  await page.screenshot({path:path.join(out,'campos-adicionais.png'),fullPage:true});
  await field('contexto_ambiental').uncheck();await idle();await page.locator('#trilha-toggle-sidebar').click();await measure('Sidebar aberta');
  assert.deepEqual(errors,[]);
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}
 finally{fs.writeFileSync(path.join(out,process.argv.includes('--inspect')?'inspecao.json':'medidas.json'),JSON.stringify(results,null,2));await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
