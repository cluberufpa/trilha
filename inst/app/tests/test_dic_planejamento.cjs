// Prévia com os módulos e servidores reais: Rscript tmp/dic-layout-previa.R.
const {chromium}=require('playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const full=process.argv.includes('--full-app');
const out=path.resolve('outputs/dic-planejamento',full?'completa':'.');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1573,height:950}}),errors=[],reports=[];
 page.on('pageerror',e=>errors.push(e.message));page.setDefaultTimeout(full?90000:30000);
 const idle=async()=>{await page.waitForTimeout(300);await page.evaluate(()=>new Promise(ok=>{let desde=performance.now();const t=setInterval(()=>{const h=document.documentElement;if(h.classList.contains('shiny-busy')||[...document.querySelectorAll('.recalculating')].some(n=>n.getClientRects().length))desde=performance.now();if(performance.now()-desde>600){clearInterval(t);ok();}},50);}));};
 try {
  const url=process.argv[2]||'http://127.0.0.1:4672',deadline=Date.now()+90000;
  for(;;){try{await page.goto(url,{waitUntil:'domcontentloaded'});break;}catch(e){if(!e.message.includes('ERR_CONNECTION_REFUSED')||Date.now()>deadline)throw e;await page.waitForTimeout(1000);}}
  await page.locator('#main_navbar.shiny-bound-input').waitFor();await idle();
  if(full)await page.locator('#main_navbar a[data-value]').filter({hasText:'DIC (inteiramente casualizado)'}).first().evaluate(n=>n.click());
  const root=page.locator('.exp-dic');
  await root.waitFor();
  const vp=full?'variables_exp_dic-':'variables_experimental_dic-';
  const tab=name=>root.locator('.exp-resultados ul.nav >li >a').filter({hasText:name});
  const combined='Configurações do planejamento e croqui';
  assert.equal(await tab(combined).getAttribute('data-value'),'Croqui');
  for(const [field,value]of Object.entries({dic_factor_name:'Ração',dic_levels:'Inicial, Crescimento, Final',dic_reps:'4',response_var:'Peso, Comprimento, Produtividade',seed:'2027'}))await page.locator('#experimental_dic-'+field).fill(value);
  await page.locator('#experimental_dic-btn_generate').click();await root.locator('#experimental_dic-plot_croqui img').waitFor();await idle();
  const firstImage=await root.locator('#experimental_dic-plot_croqui img').getAttribute('src');
  await page.locator('#experimental_dic-btn_generate').click();await idle();
  assert.equal(await root.locator('#experimental_dic-plot_croqui img').getAttribute('src'),firstImage,'Mesma semente conserva o sorteio');
  for(const [name,width,height]of [['amplo',1573,950],['estreito',1100,850],['movel',700,900]]){
   await page.setViewportSize({width,height});await idle();
   const data=await root.evaluate(e=>{
    const grid=e.querySelector('.exp-dic-planejamento'),rect=n=>n.getBoundingClientRect().toJSON();
    const plot=e.querySelector('.exp-dic-croqui img');
    return {grid:rect(grid),left:rect(grid.firstElementChild),right:rect(grid.lastElementChild),plot:rect(plot),fit:getComputedStyle(plot).objectFit,overflow:document.documentElement.scrollWidth-innerWidth,button:rect(e.querySelector('[id$="-btn_generate"]')),viewport:innerHeight};
   });
   assert.ok(data.overflow<2,'Sem transbordamento horizontal');assert.equal(data.fit,'contain');
   if(width>1100){assert.ok(Math.abs(data.left.width/data.right.width-2/3)<.01);assert.ok(Math.abs(data.left.top-data.right.top)<2);if(!full)assert.ok(data.button.bottom<height,'Gerar croqui acessível na mesma janela');}
   else {assert.ok(data.left.bottom<=data.right.top,'Empilhamento na tela estreita');assert.ok(data.plot.height>=360,'Croqui legível após empilhar');}
   await page.screenshot({path:path.join(out,name+'.png'),fullPage:true});reports.push({name,...data});
  }
  await page.setViewportSize({width:1573,height:950});
  await tab('Variáveis do experimento').click();
  await page.waitForFunction(id=>document.getElementById(id+'nome_3')?.value==='Produtividade',vp);
  assert.equal(await page.locator('#'+vp+'n_variaveis').inputValue(),'3');
  for(const [i,nome]of ['Peso','Comprimento','Produtividade'].entries())assert.equal(await page.locator('#'+vp+'nome_'+(i+1)).inputValue(),nome);
  await page.screenshot({path:path.join(out,'respostas-herdadas.png'),fullPage:true});
  await page.locator('#'+vp+'nome_1').fill('Massa final');await idle();
  for(const name of ['unidade','medidas_repetidas'])assert.equal(await root.locator('.exp-dic-variaveis-contexto #'+vp+name).count(),1);
  assert.equal(await root.locator('#'+vp+'enviar_ficha_analises').count(),0,'Botão retirado do DIC');
  assert.equal(await root.locator('.exp-dic-variaveis-respostas #'+vp+'nome_1').count(),1);
  assert.equal(await root.locator('.exp-dic-variaveis-respostas .exp-dic-variavel').count(),3);
  assert.equal(await root.locator('.exp-dic-variaveis-respostas fieldset').count(),0,'Variáveis sem quadros individuais');
  assert.equal(await root.locator('.exp-dic-variaveis-tabela thead tr').count(),1,'Cabeçalho único');
  assert.equal(await page.locator('#'+vp+'planilha').isVisible(),false,'Planilha fora da aba de variáveis');
  assert.equal(await page.locator('#'+vp+'dicionario').isVisible(),false,'Dicionário fora da aba de variáveis');
  assert.match(await root.locator('#'+vp+'resumo_planejamento').innerText(),/12/);
  await page.screenshot({path:path.join(out,'variaveis.png'),fullPage:true});
  for(const name of ['baixar_relatorio','baixar_planilha','baixar_projeto','baixar_dicionario']){
   const control=page.locator('#'+vp+name);assert.equal(await control.count(),1);assert.equal(await control.isVisible(),false);
  }
  await page.locator('#'+vp+'mostrar_detalhes').check();await page.locator('#'+vp+'faixa_1').fill('0 a 500');await idle();
  assert.equal(await page.locator('#'+vp+'nome_1').inputValue(),'Massa final');
  const layout=await root.locator('.exp-dic-variaveis-grade').evaluate(e=>{
   const rect=n=>n.getBoundingClientRect().toJSON();return {left:rect(e.firstElementChild),right:rect(e.lastElementChild),overflow:document.documentElement.scrollWidth-innerWidth};
  });
  assert.ok(Math.abs(layout.left.width/layout.right.width-2/3)<.01,'Variáveis: esquerda 40%, direita 60%');assert.ok(layout.left.right<layout.right.left);assert.ok(layout.overflow<2);
  for(const variable of await root.locator('.exp-dic-variavel').all()){
   const fields=await variable.evaluate(e=>[...e.querySelectorAll('td')].map(n=>n.getBoundingClientRect().toJSON()));
   assert.ok(fields.every(n=>Math.abs(n.top-fields[0].top)<2),'Quatro campos na mesma linha');
   assert.ok(fields.slice(1).every((n,i)=>n.left>=fields[i].right),'Quatro colunas sem sobreposição');
  }
  await page.screenshot({path:path.join(out,'variaveis-detalhes.png'),fullPage:true});
  assert.equal(await page.locator('#experimental_dic-btn_generate').isVisible(),false,'Configuração pertence apenas à aba combinada');
  await tab('Ficha de campo').click();await root.locator('#'+vp+'planilha table').first().waitFor();await idle();
  await page.waitForFunction(id=>document.querySelectorAll('#'+id+'planilha tbody tr').length===10,vp);
  const table=root.locator('#'+vp+'planilha');
  assert.equal(await table.count(),1,'Uma única planilha na ficha');
  assert.equal(await root.locator('.exp-dic-ficha').evaluate(e=>[...e.querySelectorAll('.card,.card-body')].filter(n=>n.getClientRects().length&&/auto|scroll/.test(getComputedStyle(n).overflowY)&&n.scrollHeight>n.clientHeight+2).length),0,'Ficha sem corte ou rolagem vertical interna');
  for(const name of ['baixar_relatorio','baixar_planilha','baixar_projeto','baixar_dicionario']){
   const control=page.locator('#'+vp+name);assert.equal(await control.isVisible(),true);assert.match(await control.getAttribute('href'),/download/);
  }
  assert.match(await page.locator('#'+vp+'baixar_relatorio').getAttribute('class'),/btn-primary/);
  for(const name of ['baixar_planilha','baixar_projeto'])assert.match(await page.locator('#'+vp+name).getAttribute('class'),/btn-success/);
  for(const [name,file]of [['baixar_relatorio','metodologia.docx'],['baixar_planilha','coleta.xlsx'],['baixar_dicionario','dicionario.csv'],['baixar_projeto','planejamento.zip']]){
   const event=page.waitForEvent('download');await page.locator('#'+vp+name).click();const download=await event;await download.saveAs(path.join(out,file));assert.equal(await download.failure(),null);
  }
  assert.match(fs.readFileSync(path.join(out,'dicionario.csv'),'utf8'),/Massa final/);
  assert.match(fs.readFileSync(path.join(out,'dicionario.csv'),'utf8'),/Comprimento/);
  assert.match(fs.readFileSync(path.join(out,'dicionario.csv'),'utf8'),/Produtividade/);
  assert.ok(!fs.readFileSync(path.join(out,'dicionario.csv'),'utf8').includes('"Fator"'),'As três variáveis são respostas');
  await page.screenshot({path:path.join(out,'ficha-downloads.png'),fullPage:true});
  assert.equal(await table.locator('tbody tr').count(),10);assert.match(await table.innerText(),/12/);
  assert.match(await table.locator('thead').allInnerTexts().then(x=>x.join(' ')),/massa_final/);
  assert.match(await table.locator('thead').allInnerTexts().then(x=>x.join(' ')),/Tratamento/);
  for(const name of ['comprimento','produtividade'])assert.match(await table.locator('thead').allInnerTexts().then(x=>x.join(' ')),new RegExp(name));
  assert.equal(await root.locator('.exp-dic-ficha ul.nav').count(),0,'Ficha sem subabas redundantes');
  assert.equal(await page.locator('#'+vp+'dicionario').isVisible(),false,'Dicionário fora da ficha de campo');
  assert.equal(await tab('Metodologia').getAttribute('data-value'),'Descrição','Valor interno da aba preservado');
  await tab('Metodologia').click();
  const subtab=name=>page.locator('#'+vp+'metodologia_abas a[data-value="'+name+'"]');
  const relato=root.locator('#'+vp+'metodologia_relato');
  const metodologia=root.locator('#'+vp+'metodologia_variaveis');
  await page.waitForFunction(id=>document.getElementById(id+'metodologia_relato')?.innerText.toLowerCase().includes('massa final'),vp);
  assert.equal(await page.locator('#'+vp+'metodologia_abas a').count(),2,'Duas sub-abas metodológicas');
  assert.match(await relato.innerText(),/níveis de ração/);
  assert.equal(await table.isVisible(),false);
  for(const [width,height]of [[1573,950],[1366,768],[1100,850],[700,900]]){
   await page.setViewportSize({width,height});
   for(const section of ['relato','modelo']){
    await subtab(section).click();await idle();
    const content=section==='relato'?relato:metodologia;
    const metrics=await content.evaluate(e=>({bottom:e.getBoundingClientRect().bottom,overflow:document.documentElement.scrollWidth-innerWidth,scroll:scrollY}));
    assert.ok(metrics.overflow<2,'Metodologia sem transbordamento horizontal');
    // Modelo e hipóteses têm a tabela da ANOVA; o texto do método, nenhuma.
    if(section==='relato')assert.equal(await content.locator('table').count(),0,'Sem tabela técnica');
    await page.screenshot({path:path.join(out,'metodologia-'+section+'-'+width+'.png'),fullPage:true});
   }
  }
  assert.match(await metodologia.locator('table').first().innerText(),/\b9\b/,'12 unidades, 3 rações: 9 graus de liberdade no resíduo');
  assert.match(await metodologia.innerText(),/H₀:.*igual em todos os níveis de ração/);
  await page.setViewportSize({width:1573,height:950});
  await tab('Variáveis do experimento').click();
  await page.locator('input[name="'+vp+'medidas_repetidas"][value="sim"]').check();
  await page.locator('#'+vp+'ocasioes').fill('0, 15, 30 dias');
  await tab('Metodologia').click();
  await subtab('relato').click();
  await page.waitForFunction(id=>document.getElementById(id+'metodologia_relato')?.innerText.includes('30 dias'),vp);
  await subtab('modelo').click();await idle();
  // As medidas repetidas em detalhe estão em test_metodologia_dinamica.cjs.
  await page.screenshot({path:path.join(out,'metodologia-repetidas.png'),fullPage:true});
  await tab('Variáveis do experimento').click();
  await page.locator('input[name="'+vp+'medidas_repetidas"][value="nao"]').check();
  await tab('Ficha de campo').click();
  await page.waitForFunction(id=>document.getElementById(id+'planilha')?.innerText.includes('de 12 linhas'),vp);await idle();
  await table.locator('.paginate_button.next').click();await page.waitForFunction(id=>document.querySelectorAll('#'+id+'planilha tbody tr').length===2,vp);
  assert.ok(await table.evaluate(e=>e.clientWidth/e.closest('.exp-estudio').clientWidth)>.5,'Ficha com largura de leitura');
  await tab(combined).click();await idle();assert.equal(await page.locator('#experimental_dic-seed').inputValue(),'2027');
  await tab('Variáveis do experimento').click();assert.equal(await page.locator('#'+vp+'nome_1').inputValue(),'Massa final');
  await page.locator('#'+vp+'unidade_1').fill('g');await page.locator('#'+vp+'reduzido_1').fill('peso_final');await idle();
  await tab(combined).click();
  await page.locator('#experimental_dic-response_var').fill('Produtividade, Peso, Comprimento, Sobrevivência');await page.locator('#experimental_dic-seed').focus();
  await tab('Variáveis do experimento').click();await page.waitForFunction(id=>document.getElementById(id+'nome_4')?.value==='Sobrevivência',vp);
  assert.equal(await page.locator('#'+vp+'nome_2').inputValue(),'Massa final');assert.equal(await page.locator('#'+vp+'unidade_2').inputValue(),'g');assert.equal(await page.locator('#'+vp+'reduzido_2').inputValue(),'peso_final');
  await tab('Metodologia').click();await subtab('relato').click();await page.waitForFunction(id=>document.getElementById(id+'metodologia_relato')?.innerText.toLowerCase().includes('sobrevivência'),vp);
  await page.screenshot({path:path.join(out,'respostas-atualizadas.png'),fullPage:true});
  await tab(combined).click();await page.locator('#experimental_dic-response_var').fill('Comprimento, Produtividade');await page.locator('#experimental_dic-seed').focus();
  await tab('Variáveis do experimento').click();await page.waitForFunction(id=>document.querySelectorAll('#'+id+'form_variaveis .exp-dic-variavel').length===2,vp);
  await tab(combined).click();await page.locator('#experimental_dic-response_var').fill('Peso, Comprimento, Produtividade');await page.locator('#experimental_dic-seed').focus();
  await tab('Variáveis do experimento').click();await page.waitForFunction(id=>document.getElementById(id+'nome_3')?.value==='Produtividade',vp);
  assert.equal(await page.locator('#'+vp+'unidade_1').inputValue(),'g');assert.equal(await page.locator('#'+vp+'reduzido_1').inputValue(),'peso_final');
  await tab(combined).click();
  for(const id of (full?[]:['experimental_dbc','experimental_dql','experimental_fatorial','experimental_split_plot'])){
   await page.locator('#main_navbar .dropdown-toggle').click();await page.locator('#main_navbar a[data-value="'+id+'"]').click();await idle();
   const other=page.locator('.exp-estudio:visible');await page.locator('#'+id+'-btn_generate').click();await other.locator('[id$="-plot_croqui"] img').waitFor();await idle();
   assert.equal(await other.locator('.exp-dic-planejamento').count(),1);assert.equal(await other.locator('.exp-grade').count(),0);
   await other.locator('.exp-resultados ul.nav >li >a').filter({hasText:'Ficha de campo'}).click();await other.locator('table').first().waitFor();
   assert.equal(await other.locator('.exp-dic-ficha').count(),1);
  }
  assert.equal(await page.locator('.shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
  fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(reports,null,2));
  console.log(full?'OK: aplicação completa, DIC 40/60, duas colunas de variáveis, valores preservados, ficha e downloads.':'OK: DIC 40/60, duas colunas de variáveis, geração, semente, campos preservados, downloads, ficha paginada e outros quatro experimentais.');
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
