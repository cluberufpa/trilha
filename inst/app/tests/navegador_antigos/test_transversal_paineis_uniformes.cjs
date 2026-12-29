/* Medidas de borda, campos dinâmicos e diálogos na aplicação real. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {chromium} = require('playwright');
const out = process.env.TRANSVERSAL_PAINEIS_DESTINO ? path.resolve(process.env.TRANSVERSAL_PAINEIS_DESTINO) : path.resolve(__dirname,'../../../outputs/transversal-paineis-uniformes');
const url = process.argv[2] || 'http://127.0.0.1:4636';
fs.mkdirSync(out,{recursive:true});
const abas = ['Grupos e Quantidades','Plano de Coletas e Medições','Texto metodológico','Modelo e cuidados'];
const relatorios = [];
async function verificar(zoom,width,stress) {
 const suffix = `${Math.round(zoom*100)}-${width}`;
 const profile = fs.mkdtempSync(path.join(out,'chrome-'));
 fs.mkdirSync(path.join(profile,'Default'));
 fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
 const browser = await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:[`--window-size=${width},1000`]});
 const page = browser.pages()[0];page.setDefaultTimeout(45000);
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 const field = id => page.locator('#obs_transversal_comparativo-'+id);
 const idle = async()=>{await page.waitForTimeout(250);await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));};
 const tab = async name=>{await field('etapas').locator(':scope > li > a').filter({hasText:name}).click();await idle();};
 const sub = async name=>{
  const metodo=['Texto metodológico','Modelo e cuidados'].includes(name);
  await tab(metodo?'Metodologia':'Definições');
  await field(metodo?'metodologia_transversal':'definicoes_transversal').locator(':scope > li > a').filter({hasText:name}).click();await idle();
  if(name==='Texto metodológico') await field('metodologia_transversal_coleta').locator('section').first().waitFor({state:'visible'});
  if(name==='Modelo e cuidados') await field('cuidados_transversal_ui').locator('li').first().waitFor({state:'visible'});
 };
 const fill = async(id,value)=>{await field(id).fill(value);await field(id).press('Tab');await idle();};
 const select = async(id,value)=>{
  if(await field(id).isVisible()) await field(id).selectOption(value);
  else {
   const label=await field(id).evaluate((element,value)=>element.selectize.options[value][element.selectize.settings.labelField],value);
   const control=field(id).locator('..').locator('.selectize-input');await control.click();
   await control.locator('input').fill(label);await control.locator('input').press('Enter');
  }
  await idle();
 };
 async function captura(arquivo) {
  if(zoom===1) return page.screenshot({path:path.join(out,arquivo),fullPage:true});
  // No zoom nativo, a captura padrão pode acrescentar tela vazia à direita.
  const client=await browser.newCDPSession(page);
  const size=await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));
  const shot=await client.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});
  fs.writeFileSync(path.join(out,arquivo),Buffer.from(shot.data,'base64'));await client.detach();
 }
 async function medidas() {
  return page.locator('.obs-def-grade:visible').evaluate(grid=>({
   grid:grid.getBoundingClientRect().toJSON(),window:[innerWidth,innerHeight,devicePixelRatio],
   panels:[...grid.children].map(panel=>{
    const body=panel.querySelector('.obs-def-corpo'),rect=panel.getBoundingClientRect(),area=body.getBoundingClientRect();
    return {...rect.toJSON(),title:panel.querySelector('h4').textContent,overflow:getComputedStyle(panel).overflowY,
     bodyOverflow:getComputedStyle(body).overflowY,
     fora:[...body.children].filter(el=>el.getClientRects().length && el.getBoundingClientRect().bottom>area.bottom+1).map(el=>el.textContent.slice(0,70))};
   })}));
 }
 let base;
 async function uniforme(label) {
  await page.evaluate(()=>scrollTo(0,0));
  const m=await medidas();assert.equal(m.panels.length,2,label+': dois painéis externos');
  for(const p of m.panels) {
   assert.ok(Math.abs(p.height-574.5)<.15,label+': altura da referência');
   assert.deepEqual(p.fora,[],label+': nenhum bloco cortado');
   assert.ok(!['auto','scroll','hidden','clip'].includes(p.overflow),label+': sem corte ou rolagem interna');
   assert.ok(!['auto','scroll','hidden','clip'].includes(p.bodyOverflow),label+': corpo sem corte ou rolagem');
  }
  assert.ok(Math.abs(m.panels[0].width-m.panels[1].width)<.1,label+': larguras iguais');
  if(m.grid.width>=1080) assert.ok(Math.abs(m.panels[0].bottom-m.panels[1].bottom)<.1,label+': bordas inferiores alinhadas');
  if(base) for(let i=0;i<2;i++) for(const key of ['x','y','width','height','bottom'])
   assert.ok(Math.abs(m.panels[i][key]-base.panels[i][key])<.2,label+': '+key+' constante');
  else base=m;
  assert.equal(await page.locator('.obs-transversal .shiny-output-error:visible').count(),0,label+': saídas sem erro');
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),label+': sem rolagem horizontal da página');
  return m;
 }
 try {
  const deadline=Date.now()+90000;
  for(;;) {
   try {await page.goto(url,{waitUntil:'domcontentloaded',timeout:120000});break;}
   catch(e) {if(!e.message.includes('ERR_CONNECTION_REFUSED') || Date.now()>deadline) throw e;await page.waitForTimeout(1000);}
  }
  await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:120000});
  await page.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua pesquisa'}).click();
  await page.locator('.trilha-flyout-item').filter({hasText:'Transversal comparativo'}).click();
  await field('variante_esquema').locator('figure >svg:visible').waitFor({timeout:120000});
  await tab('Definições');await idle();
  await field('pergunta').waitFor({state:'visible'});
  const labels=async id=>(await field(id).locator(':scope > li > a').allTextContents()).map(t=>t.trim());
  assert.deepEqual(await labels('etapas'),['Tipo','Definições','Desenho','Tabelas de coleta','Metodologia','Resumo','Conceitos de apoio']);
  assert.deepEqual(await labels('definicoes_transversal'),abas.slice(0,2));
  assert.deepEqual(await labels('metodologia_transversal'),abas.slice(2));
  assert.equal(await field('etapas').locator(':scope > li > a.active').getAttribute('data-value'),'Definições','A aba abre Definições');
  assert.equal(await field('definicoes_transversal').locator(':scope > li > a.active').getAttribute('data-value'),'grupos_quantidades');
  const duplicated=await page.locator('.obs-transversal').evaluate(root=>{const ids=[...root.querySelectorAll('[id]')].map(el=>el.id);return ids.filter((id,i)=>ids.indexOf(id)!==i);});
  assert.deepEqual(duplicated,[],'Transferência sem IDs ou conteúdos duplicados');
  // Navegar conserva as edições, mesmo após visitar Metodologia.
  await fill('fator_nome','especie');
  await fill('fator_niveis','Tambaqui, Gurijuba, Pescada-amarela');
  await sub('Texto metodológico');await tab('Tipo');
  assert.equal(await page.locator('.obs-exemplos-orientacao > li').count(),4);
  assert.equal(await field('exemplo_transversal').count(),0);
  await tab('Definições');await idle();
  await field('pergunta').waitFor({state:'visible'});
  assert.equal(await field('etapas').locator(':scope > li > a.active').getAttribute('data-value'),'Definições','Navegação conserva a rota para Definições');
  assert.equal(await field('definicoes_transversal').locator(':scope > li > a.active').getAttribute('data-value'),'grupos_quantidades');
  assert.equal(await field('fator_nome').inputValue(),'especie');
  await page.evaluate(()=>document.fonts.ready);
  assert.ok(Math.abs(await page.evaluate(()=>devicePixelRatio)-zoom)<.01,'Zoom nativo');
  await fill('pergunta','A composição das amostras difere entre os grupos estudados?');
  const captures=[];
  for(let i=0;i<abas.length;i++) {
   await sub(abas[i]);await page.evaluate(()=>scrollTo(0,0));
   const m=await uniforme(abas[i]);
   const name=`${i+1}-${['grupos','protocolo','metodologia','modelo'][i]}-${suffix}.png`;
   await captura(name);captures.push({aba:abas[i],arquivo:name,...m});
  }
  if(width===1462 && zoom===1) assert.ok(Math.abs(base.panels[0].width-(base.window[0]-396)*21/41)<1,'Largura original conservada para a largura útil da janela');
  console.log('Bordas e conteúdo das quatro subabas conferidos: '+suffix);
  if(stress) {
   await sub(abas[0]);await field('amostras_compostas').check();await idle();await uniforme('Pool habilitado');
   await fill('fator_niveis','A, B, C, D, E, F, G, H');
   await fill('uas_grupo_8','7');await fill('pool_grupo_8','2');
   await idle();await uniforme('Oito grupos e pool');
   console.log('Oito grupos e composição editados sem alterar os painéis.');
   await sub(abas[1]);
   for(let i=2;i<10;i++) {
    await field('adicionar_resposta').click();
    await page.waitForFunction(n=>document.getElementById('obs_transversal_comparativo-n_vars_resposta').value===String(n),i+1);
    await idle();
   }
   await page.getByRole('button',{name:'Editar as 10 variáveis de resposta',exact:true}).click();
   await fill('var_nome_10','indice_especial');await fill('var_unidade_10','mg/L');
   await fill('var_nome_2','');await page.keyboard.press('Escape');await idle();await uniforme('Dez respostas');
   console.log('Dez respostas editadas, incluindo campo vazio preservado.');
   await sub(abas[0]);await select('tipo_unidade','estacao');await field('contexto_ambiental').check();await idle();
   await select('comparacao_ambiental','outro');await fill('comparacao_ambiental_outro','Lagoas conectadas por um canal sazonal.');await uniforme('Comparação ambiental expandida');
   await sub(abas[1]);await page.getByRole('button',{name:'Espaçamento e localização',exact:true}).click();
   await field('registrar_coordenadas').check();await idle();await uniforme('Localização expandida');
   await page.getByRole('button',{name:'Hidrodinâmica e justificativa do espaçamento',exact:true}).click();
   await fill('justificativa_espacamento','Espaçamento a revisar com o piloto e a circulação local.');
   await page.keyboard.press('Escape');await page.keyboard.press('Escape');await idle();await uniforme('Ajuda fechada sem alterar medidas');
   await sub(abas[3]);await fill('analise_planejada_transversal','Comparar os grupos considerando a origem das UAs.');
   await page.getByRole('button',{name:'Análises possíveis · orientações condicionais',exact:true}).click();
   const options=page.locator('dialog[open] input[type=checkbox]');if(await options.count()) await options.first().check();
   await page.keyboard.press('Escape');await idle();await uniforme('Modelo e cuidados expandidos');
   await sub(abas[2]);await uniforme('Metodologia longa');
   await page.getByRole('button',{name:'Ler metodologia completa',exact:true}).click();
   assert.ok((await page.locator('dialog[open]').innerText()).includes('indice_especial'),'Metodologia completa inclui a décima resposta');
   await page.keyboard.press('Escape');await browser.grantPermissions(['clipboard-read','clipboard-write']);
   await page.getByRole('button',{name:'Copiar metodologia completa',exact:true}).click();
   const copied=await page.evaluate(()=>navigator.clipboard.readText());
   assert.ok(copied.includes('indice_especial') && copied.includes('canal sazonal'),'Cópia contém o plano completo');
   console.log('Campos expandidos, ajudas e cópia integral conferidos.');
   await sub(abas[0]);assert.equal(await field('comparacao_ambiental_outro').inputValue(),'Lagoas conectadas por um canal sazonal.');
   assert.equal(await field('uas_grupo_8').inputValue(),'7');assert.equal(await field('pool_grupo_8').inputValue(),'2');
   await sub(abas[1]);await page.getByRole('button',{name:'Editar as 10 variáveis de resposta',exact:true}).click();
   assert.equal(await field('var_nome_10').inputValue(),'indice_especial');assert.equal(await field('var_nome_2').inputValue(),'');await page.keyboard.press('Escape');
   assert.equal(await field('justificativa_espacamento').inputValue(),'Espaçamento a revisar com o piloto e a circulação local.');
   await page.screenshot({path:path.join(out,'campos-complementares-'+suffix+'.png'),fullPage:true});
   for(const variant of ['dois_fatores','sitios_categorias','tempo_fator']) {
    await tab('Tipo');await field('tipo_transversal').selectOption(variant);await tab('Definições');
    for(const name of abas) {await sub(name);await uniforme(variant+' · '+name);}
   }
  }
  assert.deepEqual(errors,[],'Sem erros JavaScript');
  relatorios.push({zoom,width,status:'verificado',stress,captures});
  fs.writeFileSync(path.join(out,'verificacao.json'),JSON.stringify(relatorios,null,2));
  console.log('OK: quatro subabas uniformes, zoom '+suffix+(stress?', campos e quatro variantes preservados.':'.'));
 } catch(e) {await page.screenshot({path:path.join(out,'falha-'+suffix+'.png'),fullPage:true});throw e;}
 finally {
  await browser.close();
  if(path.dirname(fs.realpathSync(profile))===fs.realpathSync(out)) fs.rmSync(profile,{recursive:true,force:true,maxRetries:3,retryDelay:300});
 }
}
(async()=>{
 const cases=process.env.PAINEIS_APENAS_100 ? [[1,1462,true]] : [[1,1462,true],[.75,1462,false],[1,1000,false],[1,1920,false]];
 for(const c of cases) await verificar(...c);
})().catch(e=>{console.error(e);process.exitCode=1;});
