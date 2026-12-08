const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-plano-coletas');
const url=process.argv[2]||'http://127.0.0.1:4636';fs.mkdirSync(out,{recursive:true});
const plano='Plano de Coletas e Medições';
async function run(zoom,width,stress) {
 const suffix=`${Math.round(zoom*100)}-${width}`,profile=fs.mkdtempSync(path.join(out,'chrome-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},1080`]});
 const page=browser.pages()[0];page.setDefaultTimeout(60000);
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(300);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab=async name=>{await field('etapas').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const sub=async name=>{const method=['Texto metodológico','Modelo e cuidados'].includes(name);await tab(method?'Metodologia':'Definições');await field(method?'metodologia_transversal':'definicoes_transversal').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const fill=async(id,value)=>{await field(id).fill(value);await field(id).press('Tab');await idle();};
 const values=()=>page.locator('.obs-transversal').evaluate(root=>Object.fromEntries([...root.querySelectorAll('input[id],select[id],textarea[id]')].filter(el=>!['button','submit'].includes(el.type)).map(el=>[el.id,['checkbox','radio'].includes(el.type)?el.checked:el.value])));
 const select=async(id,value)=>{const control=field(id);if(await control.isVisible())await control.selectOption(value);else{const label=await control.evaluate((el,v)=>el.selectize.options[v][el.selectize.settings.labelField],value);const ui=control.locator('..').locator('.selectize-input');await ui.click();await ui.locator('input').fill(label);await ui.locator('input').press('Enter');}await idle();};
 let reference;
 async function panels(label) {
  await page.evaluate(()=>scrollTo(0,0));
  const data=await page.locator('.obs-def-grade:visible').evaluate(grid=>[...grid.children].map(panel=>{const body=panel.querySelector('.obs-def-corpo');return {...panel.getBoundingClientRect().toJSON(),overflow:getComputedStyle(panel).overflowY,bodyOverflow:getComputedStyle(body).overflowY,fora:[...body.children].filter(el=>el.getClientRects().length&&el.getBoundingClientRect().bottom>body.getBoundingClientRect().bottom+1).length};}));
  assert.equal(data.length,2);for(const p of data){assert.ok(Math.abs(p.height-574.5)<.2,label+': altura padrão');assert.equal(p.fora,0,label+': sem corte');assert.ok(!['auto','scroll','hidden','clip'].includes(p.overflow));assert.ok(!['auto','scroll','hidden','clip'].includes(p.bodyOverflow));}
  if(reference)for(let i=0;i<2;i++)for(const key of ['x','y','width','height','bottom'])assert.ok(Math.abs(data[i][key]-reference[i][key])<.2,label+': '+key+' constante');else reference=data;
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));return data;
 }
 try {
  const deadline=Date.now()+90000;for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua Pesquisa'}).click();await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});await idle();
  await panels('Grupos e Quantidades');await fill('fator_nome','habitat');await fill('fator_niveis','Lagoa Azul, Lagoa Verde');await fill('uas_grupo_1','3');await fill('uas_grupo_2','7');
  await sub(plano);await field('var_nome_1').waitFor({state:'visible'});await panels(plano);
  assert.equal(await field('var_nome_1').inputValue(),'');assert.equal(await field('var_unidade_1').inputValue(),'');assert.equal(await field('origem_lotes_detalhes').isVisible(),false);
  const zone=page.locator('.obs-protocolo-transversal');
  assert.deepEqual(await zone.locator('.obs-def-painel > h4').allTextContents(),['Defina as medidas','Planeje a coleta']);
  assert.ok((await field('procedimentos_coleta').evaluate(el=>el.closest('.obs-def-painel').querySelector('h4').textContent))==='Defina as medidas','Medições dentro do painel esquerdo');
  assert.ok((await field('local_periodo').evaluate(el=>el.closest('.obs-def-painel').querySelector('h4').textContent))==='Planeje a coleta','Coleta dentro do painel direito');
  await fill('var_nome_1','temperatura');await fill('var_unidade_1','°C');await fill('var_nome_2','salinidade');await fill('var_unidade_2','PSU');
  await fill('procedimentos_coleta','Conservar as amostras e padronizar o preparo e a medição.');await field('repeticoes_bancada').check();
  await fill('local_periodo','Lagoas Azul e Verde');await fill('periodo_coleta','Outubro de 2026');await fill('criterios_coleta','Selecionar estações elegíveis em cada habitat na mesma janela de coleta.');
  await field('origem_lotes').check();await field('origem_lotes_detalhes').waitFor({state:'visible'});await fill('origem_lotes_detalhes','Registrar o lote de origem e considerar sua dependência na seleção.');
  await panels('Campos preenchidos');
  console.log('Campos e duas colunas conferidos: '+suffix);
  if(stress) {
   await field('adicionar_resposta').click();await page.getByRole('button',{name:'Editar as 3 variáveis de resposta',exact:true}).click();await field('var_nome_3').waitFor({state:'visible'});assert.equal(await field('var_nome_3').inputValue(),'');
   await fill('var_nome_3','oxigenio');await fill('var_unidade_3','mg/L');await page.keyboard.press('Escape');await idle();await panels('Três variáveis em editor completo');
   assert.ok(await field('var_nome_3').evaluate(el=>Boolean(el.closest('dialog'))),'A lista completa permanece acessível em diálogo');
   await field('remover_resposta').click();await field('var_nome_3').waitFor({state:'detached'});
   await field('adicionar_resposta').click();await page.getByRole('button',{name:'Editar as 3 variáveis de resposta',exact:true}).click();await field('var_nome_3').waitFor();assert.equal(await field('var_nome_3').inputValue(),'oxigenio');await page.keyboard.press('Escape');await idle();
   await field('remover_resposta').click();await field('var_nome_3').waitFor({state:'detached'});
   await field('origem_lotes').uncheck();assert.equal(await field('origem_lotes_detalhes').isVisible(),false);await field('origem_lotes').check();await idle();assert.ok((await field('origem_lotes_detalhes').inputValue()).includes('dependência'));
   await sub('Grupos e Quantidades');await select('tipo_unidade','estacao');await sub(plano);
   await page.getByRole('button',{name:'Espaçamento e localização',exact:true}).click();await fill('espacamento_minimo_m','300');
   await page.getByRole('button',{name:'Hidrodinâmica e justificativa do espaçamento',exact:true}).click();await fill('justificativa_espacamento','Conferir a circulação e revisar o espaçamento após o piloto.');await page.keyboard.press('Escape');
   await field('registrar_coordenadas').check();await idle();await fill('precisao_gps_m','7');await page.keyboard.press('Escape');await idle();await panels('Detalhes espaciais preservados');
   await sub('Grupos e Quantidades');await select('tipo_unidade','naturais');await sub(plano);
  }
  const before=await values();
  await tab('Tabelas de coleta');await field('tabela_tidy_coleta').locator('table').first().waitFor();assert.ok((await field('tabela_tidy_coleta').innerText()).includes('temperatura'));
  await tab('Resumo');await idle();assert.ok((await field('resumo_transversal_intro').innerText()).includes('10 UAs'));assert.ok((await field('resumo_transversal_intro').innerText()).includes('Outubro de 2026'));
  await sub('Texto metodológico');await panels('Texto metodológico');await page.getByRole('button',{name:'Ler metodologia completa',exact:true}).click();
  const texto=await page.locator('dialog[open]').innerText();assert.ok(texto.includes('Outubro de 2026')&&texto.includes('lote de origem')&&texto.includes('padronizar'));await page.keyboard.press('Escape');
  await sub('Modelo e cuidados');await panels('Modelo e cuidados');await sub(plano);await idle();assert.deepEqual(await values(),before,'Valores preservados entre abas');
  assert.equal(await zone.locator('.obs-def-continuacao:not([hidden])').count(),0,'Dois painéis contêm os campos usuais');
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  assert.ok(Math.abs(await page.evaluate(()=>devicePixelRatio)-zoom)<.01);await page.evaluate(()=>scrollTo(0,0));
  const filename=`plano-${suffix}.png`;
  if(zoom===1)await page.screenshot({path:path.join(out,filename),fullPage:true});else{const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.ceil(Math.max(innerHeight,document.documentElement.scrollHeight)*devicePixelRatio)}));const shot=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:true,clip:{x:0,y:0,...size,scale:1}});fs.writeFileSync(path.join(out,filename),Buffer.from(shot.data,'base64'));await cdp.detach();}
  fs.writeFileSync(path.join(out,`zoom-${suffix}.json`),JSON.stringify({zoom,width,stress,panels:reference,status:'verificado'},null,2));console.log('OK: plano, painéis, campos e vínculos preservados — '+suffix);
 }catch(e){await page.screenshot({path:path.join(out,`falha-${suffix}.png`),fullPage:true});throw e;}
 finally{await browser.close();const resolved=fs.realpathSync(profile);if(path.dirname(resolved)===fs.realpathSync(out))fs.rmSync(resolved,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{
 const cases=[[1,1462,true],[.75,1462,false],[1,1000,false]].filter(([,width])=>!process.argv[3]||String(width)===process.argv[3]);
 assert.ok(cases.length,'Informe a largura 1462 ou 1000');
 for(const args of cases)await run(...args);
})().catch(e=>{console.error(e);process.exitCode=1;});
