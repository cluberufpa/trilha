// Prévia real: Rscript tmp/dic-layout-previa.R; integração: URL + --full-app.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const full=process.argv.includes('--full-app');
const out=path.resolve('outputs/experimentais-padrao',full?'completa':'.');fs.mkdirSync(out,{recursive:true});
const cases=[['dbc','DBC','DBC (blocos casualizados)',12,['Bloco']],['dql','DQL','DQL (quadrado latino)',16,['Linha','Coluna']],['fatorial','fatorial','Fatorial (em DIC)',18,['Ração','Temperatura']],['split_plot','split_plot','Parcelas subdivididas (split-plot)',18,['Parcela','Subparcela','Salinidade','Ração']]];
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1573,height:950}}),errors=[],reports=[];page.setDefaultTimeout(full?90000:30000);page.on('pageerror',e=>errors.push(e.message));
 const idle=async()=>{await page.waitForTimeout(300);await page.evaluate(()=>new Promise(ok=>{let desde=performance.now();const t=setInterval(()=>{const h=document.documentElement;if(h.classList.contains('shiny-busy')||[...document.querySelectorAll('.recalculating')].some(n=>n.getClientRects().length))desde=performance.now();if(performance.now()-desde>600){clearInterval(t);ok();}},50);}));};
 try{
  const deadline=Date.now()+90000,url=process.argv[2]||'http://127.0.0.1:4672';
  for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded'});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();
  for(const [key,type,title,total,structural]of cases){
   await page.setViewportSize({width:1573,height:950});
   if(full)await page.locator('#main_navbar a[data-value]').filter({hasText:title}).first().evaluate(e=>e.click());
   else {await page.locator('#main_navbar .dropdown-toggle').click();await page.locator('#main_navbar a[data-value="experimental_'+key+'"]').click();}
   const root=page.locator('[data-experimental-tipo="'+type+'"]');await root.waitFor();
   await root.evaluate(e=>{for(let n=e;n;n=n.parentElement)n.scrollTop=0;window.scrollTo(0,0);});
   const ep='experimental_'+key+'-',vp=(full?'variables_exp_':'variables_experimental_')+key+'-';
   const nav=root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a'),tab=text=>nav.filter({hasText:text});
   assert.equal(await nav.count(),5);assert.equal(await tab('Configurações do planejamento e croqui').getAttribute('data-value'),'Croqui');
   await page.locator('#'+ep+'response_var').fill('Peso, Comprimento, Sobrevivência');await page.locator('#'+ep+'seed').fill('2027');
   if(type==='DQL')await page.locator('#'+ep+'dql_levels').fill('A, B, C, D');
   await page.locator('#'+ep+'btn_generate').click();await root.locator('[id$="-plot_croqui"] img').waitFor();await idle();
   const image=await root.locator('[id$="-plot_croqui"] img').getAttribute('src');
   await page.locator('#'+ep+'btn_generate').click();await idle();assert.equal(await root.locator('[id$="-plot_croqui"] img').getAttribute('src'),image);
   assert.equal(await root.locator('.exp-grade').count(),0,'Sem painéis externos');
   for(const [width,height]of [[1573,950],[1366,768],[700,900]]){
    await page.setViewportSize({width,height});await idle();
    const m=await root.locator('.exp-dic-planejamento').evaluate(e=>{const r=n=>n.getBoundingClientRect().toJSON();return {left:r(e.firstElementChild),right:r(e.lastElementChild),overflow:document.documentElement.scrollWidth-innerWidth};});
    assert.ok(m.overflow<2);if(width>767)assert.ok(Math.abs(m.left.width/m.right.width-2/3)<.01);else assert.ok(m.left.bottom<=m.right.top);
    reports.push({key,width,...m});await page.screenshot({path:path.join(out,key+'-croqui-'+width+'.png'),fullPage:true});
   }
   await page.setViewportSize({width:1573,height:950});
   await tab('Variáveis do experimento').click();await page.waitForFunction(id=>document.getElementById(id+'nome_3')?.value==='Sobrevivência',vp);
   assert.equal(await root.locator('.exp-dic-variavel').count(),3);assert.equal(await root.locator('[id$="-enviar_ficha_analises"]').count(),0);
   await page.locator('#'+vp+'unidade_1').fill('g');await page.locator('#'+vp+'nome_1').fill('Massa final');await idle();
   const ratio=await root.locator('.exp-dic-variaveis-grade').evaluate(e=>e.firstElementChild.getBoundingClientRect().width/e.lastElementChild.getBoundingClientRect().width);assert.ok(Math.abs(ratio-2/3)<.01);
   await page.screenshot({path:path.join(out,key+'-variaveis.png'),fullPage:true});
   await tab('Ficha de campo').click();const table=root.locator('#'+vp+'planilha');await table.locator('tbody tr').first().waitFor();await idle();
   assert.equal(await table.locator('tbody tr').count(),10);assert.match(await table.innerText(),new RegExp('de '+total+' linhas'));
   const head=(await table.locator('thead').allInnerTexts()).join(' ');for(const name of [...structural,'massa_final','comprimento','sobrevivencia'])assert.ok(head.includes(name),key+': '+name);
   const allocation=await table.locator('table').first().evaluate(t=>window.jQuery(t).DataTable().rows().data().toArray());
   assert.equal(await root.locator('.exp-dic-ficha ul.nav').count(),0);
   for(const [control,file]of [['baixar_relatorio','metodologia.docx'],['baixar_planilha','coleta.xlsx'],['baixar_dicionario','dicionario.csv'],['baixar_projeto','projeto.zip']]){
    const download=page.waitForEvent('download');await page.locator('#'+vp+control).click();const d=await download;await d.saveAs(path.join(out,key+'-'+file));assert.equal(await d.failure(),null);
   }
   assert.match(fs.readFileSync(path.join(out,key+'-dicionario.csv'),'utf8'),/Massa final/);
   assert.equal(fs.readFileSync(path.join(out,key+'-metodologia.docx')).subarray(0,2).toString(),'PK');
   await page.screenshot({path:path.join(out,key+'-ficha.png'),fullPage:true});
   await tab('Metodologia').click();const sub=value=>page.locator('#'+vp+'metodologia_abas a[data-value="'+value+'"]');
   await sub('relato').click();await page.waitForFunction(id=>document.getElementById(id+'metodologia_relato')?.innerText.includes('massa final'),vp);
   await page.screenshot({path:path.join(out,key+'-relato.png'),fullPage:true});
   await sub('modelo').click();await root.locator('.met-equacao').waitFor();await idle();
   if(type==='split_plot')assert.match(await root.locator('#'+vp+'metodologia_variaveis').innerText(),/erro entre parcelas/);
   if(type==='DQL')assert.match(await root.locator('#'+vp+'metodologia_variaveis').innerText(),/linha.*coluna/s);
   await page.screenshot({path:path.join(out,key+'-modelo.png'),fullPage:true});
   await tab('Conceitos de apoio').click();const help=root.locator('[data-apoio-experimental]'),links=help.locator('.nav-pills > li > a'),nConceitos=type==='DQL'?10:8;assert.equal(await links.count(),nConceitos);
   for(let i=0;i<nConceitos;i++){
    await links.nth(i).click();await idle();const article=help.locator('article:visible');assert.equal(await article.count(),1);assert.equal(await article.locator('.dic-conceito-pontos > li').count(),3);
    assert.ok(!(await article.locator('.dic-conceito-sobretitulo').innerText()).startsWith('DIC'));
    assert.equal(await article.locator('figure').count(),1);assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)<2,key+' conceito '+i);
    if(i===0||i===6)await page.screenshot({path:path.join(out,key+'-conceito-'+i+'.png'),fullPage:true});
   }
   if(full){await page.locator('#trilha-toggle-sidebar').click();await idle();await page.screenshot({path:path.join(out,key+'-sidebar-recolhida.png'),fullPage:true});assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)<2);await page.locator('#trilha-toggle-sidebar').click();}
   await tab('Ficha de campo').click();await idle();
   assert.deepEqual(await table.locator('table').first().evaluate(t=>window.jQuery(t).DataTable().rows().data().toArray()),allocation,'Apoio não altera a alocação');
   await tab('Configurações do planejamento e croqui').click();
   await page.locator('#'+ep+'response_var').fill('Sobrevivência, Peso, Comprimento');await page.locator('#'+ep+'seed').focus();
   await tab('Variáveis do experimento').click();await page.waitForFunction(id=>document.getElementById(id+'nome_2')?.value==='Massa final',vp);assert.equal(await page.locator('#'+vp+'unidade_2').inputValue(),'g');
   assert.equal(await page.locator('.shiny-output-error:visible').count(),0);console.log('OK:',key,'— estrutura, respostas, coleta, quatro downloads e conceitos.');
  }
  assert.deepEqual(errors,[]);fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(reports,null,2));
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
