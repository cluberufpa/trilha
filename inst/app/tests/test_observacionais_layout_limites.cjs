/* Casos de limite e restauração; executa a versão atual dos assets em 100%. */
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const {chromium}=require('playwright');
const out=path.resolve(__dirname,'../../../outputs/observacionais-layout-global');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 const page=await browser.newPage({viewport:{width:1648,height:1000}});page.setDefaultTimeout(90000);
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 const idle=async()=>{await page.waitForTimeout(250);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));await page.waitForTimeout(200);};
 const field=id=>page.locator('#obs_transversal_comparativo-'+id);
 const tab=async name=>{await field('etapas').locator(':scope >li >a').filter({hasText:name}).click();await idle();};
 const results=[];
 async function measure(name){
  await idle();await page.evaluate(()=>scrollTo(0,0));
  const data=await page.locator('.obs-layout-grade:visible').evaluate(grid=>{
   const rect=n=>n.getBoundingClientRect().toJSON();
   return{panels:[...grid.children].map(rect),notice:grid.previousElementSibling.textContent,limited:grid.hasAttribute('data-obs-limitado'),removed:[...grid.querySelectorAll('[data-obs-retirado]')].map(n=>n.dataset.obsAuxiliar),fields:[...grid.querySelectorAll('textarea')].filter(n=>n.getClientRects().length).map(n=>({id:n.id,scroll:n.scrollHeight-n.clientHeight}))};
  });
  const[a,b]=data.panels;for(const k of ['width','height','top','bottom'])assert.ok(Math.abs(a[k]-b[k])<1,k);
  assert.ok(data.fields.every(f=>f.scroll<2),'Texto inteiro nos campos');
  for(const label of data.removed)assert.ok(data.notice.includes(label));
  results.push({name,...data});
 }
 try{
  await page.goto(process.argv[2]||'http://127.0.0.1:4636',{waitUntil:'domcontentloaded',timeout:120000});
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  async function open(name){await page.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua Pesquisa'}).click();await page.locator('.trilha-flyout-item').filter({hasText:name}).click();await idle();}
  await open('Transversal comparativo');await tab('Definições');
  await page.locator('.obs-layout-global:visible').getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();
  const question='Comparar a composição dos peixes obtidos em locais registrados, mantendo identificada a origem de cada unidade. '.repeat(6).trim();
  await field('pergunta').fill(question);await field('pergunta').press('Tab');
  await page.locator('.obs-layout-global:visible').getByRole('tab',{name:'Plano de Coletas e Medições',exact:true}).click();await idle();
  for(let i=2;i<10;i++){
   await field('adicionar_resposta').click();
   await page.waitForFunction(expected=>document.getElementById('obs_transversal_comparativo-n_vars_resposta').value===String(expected),i+1);await idle();
  }
  await field('var_nome_10').waitFor({state:'attached'});
  await field('var_nome_10').evaluate(el=>{for(let node=el.parentElement;node;node=node.parentElement)if(node.tagName==='DETAILS')node.open=true;});
  const variable='teor_lipidico_total_da_bexiga_natatoria_por_amostra';
  await field('var_nome_10').fill(variable);await field('var_nome_10').press('Tab');
  await page.setViewportSize({width:1100,height:700});await measure('dez variáveis e campos completos');
  await page.screenshot({path:path.join(out,'limite-campos-100.png'),fullPage:true});
  await tab('Metodologia');
  await page.evaluate(()=>{window.layoutExec=document.execCommand;document.execCommand=()=>{window.layoutCopied=document.activeElement.value;return true;};});
  await page.locator('.obs-layout-global:visible [data-obs-copiar]').click();
  const copied=await page.evaluate(()=>{document.execCommand=window.layoutExec;return window.layoutCopied;});
  assert.ok(copied.includes(variable));
  assert.equal(copied,(await field('texto_metodologia_artigo').locator('p').allTextContents()).map(p=>p.trim()).join('\n\n'));
  await tab('Desenho');await field('esquema_transversal').locator('img').waitFor({state:'visible'});await idle();
  await page.locator('.obs-layout-ampliar:visible').waitFor();
  await tab('Tipo');await field('tipo_transversal').selectOption('tempo_fator');await idle();
  await tab('Desenho');await page.locator('.obs-layout-grade:visible').getByText('Defina se serão coletadas unidades diferentes em cada ocasião.',{exact:true}).first().waitFor();
  assert.equal(await page.locator('.obs-layout-ampliar:visible').count(),0,'Não oferece ampliação sem figura válida');
  await tab('Definições');
  await page.locator('.obs-layout-global:visible').getByRole('tab',{name:'Grupos e Quantidades',exact:true}).click();
  assert.equal(await field('pergunta').inputValue(),question);
  await field('unidades_tempo').evaluate(el=>el.selectize.setValue('novas'));await tab('Desenho');
  await field('esquema_transversal').locator('img').waitFor({state:'visible'});await idle();
  await page.locator('.obs-layout-ampliar:visible').click();
  const dialog=page.locator('.obs-layout-desenho-dialogo[open]');
  assert.equal(await dialog.locator('img').getAttribute('src'),await field('esquema_transversal').locator('img').getAttribute('src'));
  assert.ok(await dialog.evaluate(n=>n.scrollHeight<=n.clientHeight+1));
  await dialog.getByRole('button',{name:'Fechar'}).click();
  await open('Longitudinal Comparativo');
  await page.locator('#obs_longitudinal-etapas >li >a').filter({hasText:'Tipo'}).click();
  await page.setViewportSize({width:1100,height:300});await measure('aviso de retirada identificada');
  assert.ok(results.at(-1).removed.length>0);
  await page.screenshot({path:path.join(out,'aviso-retirada-100.png'),fullPage:true});
  await page.setViewportSize({width:1648,height:1000});await measure('restauração ao ampliar a janela');
  assert.equal(results.at(-1).removed.length,0);
  await page.locator('#obs_longitudinal-etapas >li >a').filter({hasText:'Resumo'}).click();await measure('rodapé essencial dentro dos painéis');
  assert.equal(await page.locator('.obs-layout-global:visible .card-body >p:last-child').count(),0);
  await open('Monitoramento');
  await page.locator('#monitoramento-abas >li >a').filter({hasText:'Definições'}).click();
  await page.locator('#monitoramento-definicoes >li >a').filter({hasText:'Locais, esforço e respostas'}).click();await idle();
  await page.locator('#monitoramento-local_1').fill('Estação de coleta do estuário');await page.locator('#monitoramento-local_1').press('Tab');
  await page.locator('#monitoramento-medida_nome_1').fill('captura');await page.locator('#monitoramento-medida_nome_1').press('Tab');
  await page.locator('#monitoramento-tem_esforco input[value=sim]').check();await idle();
  await page.locator('#monitoramento-add_local').click();await page.locator('#monitoramento-local_3').waitFor({state:'visible'});
  await page.locator('#monitoramento-add_medida').click();await idle();
  await measure('Monitoramento com campos adicionais e listas dinâmicas');
  assert.equal(await page.locator('#monitoramento-local_1').inputValue(),'Estação de coleta do estuário');
  assert.deepEqual(errors,[]);console.log('OK: dez variáveis, texto longo, cópia completa, validação, ampliação atual e avisos restauráveis.');
 }finally{fs.writeFileSync(path.join(out,'limites.json'),JSON.stringify(results,null,2));await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
