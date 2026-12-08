/* Consulta estática: quatro estruturas, sem substituir o plano do aluno. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/transversal-tipo-orientativo');
const url=process.argv[2]||'http://127.0.0.1:4636';fs.mkdirSync(out,{recursive:true});
const somenteCapturas=Boolean(process.env.TIPO_APENAS_CAPTURAS);
async function run(zoom,width) {
 const suffix=`${Math.round(zoom*100)}-${width}`,profile=fs.mkdtempSync(path.join(out,'chrome-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},1000`]});
 const page=browser.pages()[0];page.setDefaultTimeout(45000);
 const errors=[];let before;page.on('pageerror',e=>errors.push(e.message));
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const idle=async()=>{await page.waitForTimeout(350);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab=async name=>{await field('etapas').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const sub=async(name,method=false)=>{await tab(method?'Metodologia':'Definições');await field(method?'metodologia_transversal':'definicoes_transversal').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const fill=async(id,value)=>{await field(id).fill(value);await field(id).press('Tab');await idle();};
 const values=()=>page.locator('.obs-transversal').evaluate(root=>Object.fromEntries([...root.querySelectorAll('input[id],select[id],textarea[id]')].filter(el=>!['button','submit'].includes(el.type)).map(el=>[el.id,['checkbox','radio'].includes(el.type)?el.checked:el.value])));
 try {
  const deadline=Date.now()+90000;
  for(;;) {try{await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua Pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('tipo_transversal').waitFor();await idle();
  // O seletor está no HTML inicial; as explicações chegam depois pelo servidor.
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  await field('diferenca_um_fator_sitios').locator('.obs-tipo-distincao').waitFor({state:'visible'});
  const list=page.locator('.obs-exemplos-orientacao'),expected=await list.innerText();
  assert.equal(await list.locator('li').count(),4);
  assert.equal(await list.locator('input,select,button,a,[tabindex]').count(),0);
  for(const id of ['exemplo_transversal','usar_exemplo_transversal','confirmar_exemplo_transversal','previa_exemplo_transversal','estado_exemplo_transversal'])assert.equal(await field(id).count(),0,id+' removido');
  assert.equal(await page.getByText('Veja os exemplos, identifique a estrutura mais próxima da sua pergunta e faça sua escolha no painel à esquerda.',{exact:true}).count(),1);
  const options=await field('tipo_transversal').locator('option').evaluateAll(items=>items.map(el=>({id:el.value,label:el.textContent})));
  assert.deepEqual(await list.locator('li').evaluateAll(items=>items.map(el=>el.dataset.variante)),options.map(o=>o.id));
  for(const option of options){assert.ok(expected.includes('Estrutura: '+option.label));if(!somenteCapturas){await field('tipo_transversal').selectOption(option.id);await idle();}assert.equal(await list.innerText(),expected);assert.equal(await list.locator('li:visible').count(),4);}
  if(!somenteCapturas) {
  await field('tipo_transversal').selectOption('um_fator');await idle();
  console.log('Lista e quatro variantes conferidas: '+suffix);
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});
  assert.equal(await field('etapas').locator(':scope > li > a.active').getAttribute('data-value'),'Definições');
  assert.equal(await field('pergunta').inputValue(),'','Primeiro acesso sem dados de exemplo');
  await fill('pergunta','A composição difere entre as lagoas observadas?');
  await fill('fator_nome','lagoa');await fill('fator_niveis','Azul, Verde');
  await field('uas_grupo_2').waitFor();await fill('uas_grupo_1','7');await fill('uas_grupo_2','9');
  await field('amostras_compostas').check();await idle();await fill('pool_grupo_1','2');
  await page.getByRole('button',{name:'Descrever a formação do pool',exact:true}).click();
  await fill('protocolo_pool','Misturar massas iguais das porções elegíveis.');await page.keyboard.press('Escape');await idle();
  await sub('Plano de Coletas e Medições');await fill('local_periodo','Lagoas Azul e Verde, outubro de 2026.');
  await fill('var_nome_1','lipidios');await fill('var_unidade_1','mg/g');
  await fill('procedimentos_coleta','Conservar e medir sob o mesmo protocolo.');
  await sub('Modelo e cuidados',true);await fill('analise_planejada_transversal','Comparar lagoas considerando os pressupostos.');
  await page.getByRole('button',{name:'Análises possíveis · orientações condicionais',exact:true}).click();
  await page.locator('dialog[open] input[type=checkbox]').first().check();await page.keyboard.press('Escape');await idle();
  before=await values();await tab('Tipo');await list.locator('li').first().click();
  // Eventos antigos de uma página desatualizada também não carregam dados.
  await page.evaluate(()=>{Shiny.setInputValue('obs_transversal_comparativo-exemplo_transversal','agua');Shiny.setInputValue('obs_transversal_comparativo-usar_exemplo_transversal',1,{priority:'event'});Shiny.setInputValue('obs_transversal_comparativo-confirmar_exemplo_transversal',1,{priority:'event'});});await idle();
  assert.deepEqual(await values(),before,'Consulta e eventos antigos preservam os campos');
  }
  assert.ok(!/ponto de partida|plano editável|exemplo carregado/i.test(await page.locator('.obs-transversal').innerText()));
  const panels=await page.locator('.obs-inicio-grade > .obs-bloco').evaluateAll(items=>items.map(el=>el.getBoundingClientRect().toJSON()));
  assert.equal(panels.length,2);
  if(width===1462){assert.ok(Math.abs(panels[0].top-panels[1].top)<1);assert.ok(Math.abs(panels[0].bottom-panels[1].bottom)<1);}
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'Sem rolagem horizontal');
  assert.ok(Math.abs(await page.evaluate(()=>devicePixelRatio)-zoom)<.01,'Zoom nativo');
  await page.evaluate(()=>scrollTo(0,0));const filename=`tipo-${suffix}.png`;
  if(zoom===1)await page.screenshot({path:path.join(out,filename),fullPage:true});
  else{const cdp=await browser.newCDPSession(page),size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));const shot=await cdp.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});fs.writeFileSync(path.join(out,filename),Buffer.from(shot.data,'base64'));await cdp.detach();}
  if(!somenteCapturas) {
  await tab('Definições');await field('pergunta').waitFor({state:'visible'});await idle();
  assert.deepEqual(await values(),before,'Navegar para Definições preserva todos os valores');
  assert.equal(await field('definicoes_transversal').locator(':scope > li > a.active').getAttribute('data-value'),'grupos_quantidades');
  await sub('Texto metodológico',true);await page.getByRole('button',{name:'Ler metodologia completa',exact:true}).click();
  const text=await page.locator('dialog[open]').innerText();assert.ok(text.includes('lipidios')&&text.includes('Azul')&&text.includes('outubro de 2026'),'Texto acompanha os dados do aluno');await page.keyboard.press('Escape');
  }
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(out,`${somenteCapturas?'captura':'resultado'}-${suffix}.json`),JSON.stringify({zoom,width,panels,status:'verificado',preservacao:!somenteCapturas,lista_estavel:true},null,2));
  console.log('OK: '+(somenteCapturas?'apresentação final e quatro exemplos':'lista informativa, quatro variantes, navegação e dados preservados')+' — '+suffix);
 }catch(e){await page.screenshot({path:path.join(out,'falha-'+suffix+'.png'),fullPage:true});throw e;}
 finally{await browser.close();const resolved=fs.realpathSync(profile);if(path.dirname(resolved)===fs.realpathSync(out))fs.rmSync(resolved,{recursive:true,force:true,maxRetries:3,retryDelay:300});}
}
(async()=>{
 const cases=[[1,1462],[.75,1462],[1,1000]].filter(([zoom])=>!process.argv[3]||String(Math.round(zoom*100))===process.argv[3]);
 assert.ok(cases.length,'Informe zoom 75 ou 100');
 for(const args of cases)await run(...args);
})().catch(e=>{console.error(e);process.exitCode=1;});
