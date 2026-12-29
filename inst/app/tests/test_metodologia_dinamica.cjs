const {chromium}=require('C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');const out=path.resolve(process.env.TRILHA_METODO_SAIDA||'outputs/metodologia-dinamica');fs.mkdirSync(out,{recursive:true});
const todos=[
 {key:'dic',type:'DIC',title:'DIC (inteiramente casualizado)'},
 {key:'dbc',type:'DBC',title:'DBC (blocos casualizados)'},
 {key:'dbc_sub',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',k:5},
 {key:'dbc_tempo',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',m:3},
 {key:'dbc_ambos',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',k:5,m:3},
 {key:'dql',type:'DQL',title:'DQL (quadrado latino)',levels:'A, B, C, D'},
 {key:'reversivel',keyPage:'dql',type:'DQL',title:'DQL (quadrado latino)',levels:'A, B, C, D',reversivel:true},
 {key:'fatorial',type:'fatorial',title:'Fatorial (em DIC)'},
 {key:'fatorial_dbc',type:'fatorial_dbc',title:'Fatorial (em DBC)'},
 {key:'fatorial_tempo',keyPage:'fatorial_dbc',type:'fatorial_dbc',title:'Fatorial (em DBC)',k:5,m:3,quant:true},
 {key:'split_plot',type:'split_plot',title:'Parcelas subdivididas (split-plot)'},
 {key:'split_tempo',keyPage:'split_plot',type:'split_plot',title:'Parcelas subdivididas (split-plot)',m:3},
 {key:'quantitativo',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',levels:'10, 20, 30, 40',quant:true},
 {key:'legado_tempo',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',legado:true},
 {key:'contagem',keyPage:'dbc',type:'DBC',title:'DBC (blocos casualizados)',contagem:true},
 {key:'split_sub',keyPage:'split_plot',type:'split_plot',title:'Parcelas subdivididas (split-plot)',k:5}
];const filtro=process.env.TRILHA_METODOS?.split(',');const cases=filtro?todos.filter(c=>filtro.includes(c.key)):todos;
(async()=>{const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});const context=await browser.newContext({viewport:{width:1536,height:864},permissions:['clipboard-read','clipboard-write']});const page=await context.newPage();page.setDefaultTimeout(180000);const errors=[];page.on('pageerror',e=>errors.push(e.message));const reportFile=path.join(out,'interface-medidas.json');const reports=filtro&&fs.existsSync(reportFile)?JSON.parse(fs.readFileSync(reportFile)).filter(x=>!filtro.includes(x.key)):[];
const fill=async(id,v)=>{await page.locator('#'+id).fill(String(v));await page.locator('#'+id).press('Tab');await page.waitForTimeout(200)};
const waitText=async(id,t)=>page.waitForFunction(({id,t})=>document.getElementById(id)?.innerText.includes(t),{id,t});
const measure=async root=>root.evaluate(e=>{const panel=e.querySelector('.met-estudio>.tabbable>.tab-content>.tab-pane.active')||e.querySelector('.met-estudio .tab-pane.active');const b=n=>n.getBoundingClientRect().toJSON();return{viewport:[innerWidth,innerHeight],root:b(e),panel:b(panel),documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,scrollers:[panel,...panel.querySelectorAll('*')].filter(n=>n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll'].includes(getComputedStyle(n).overflowY)).map(n=>({class:n.className,excess:n.scrollHeight-n.clientHeight})),smallFonts:[...panel.querySelectorAll('p,span,label,h6,td,th,.btn,li')].filter(n=>n.getBoundingClientRect().height>0&&parseFloat(getComputedStyle(n).fontSize)<12).map(n=>({class:n.className,size:getComputedStyle(n).fontSize}))}});
try{
 await page.goto(process.argv[2]||'http://127.0.0.1:4688',{waitUntil:'domcontentloaded'});await page.locator('#main_navbar.shiny-bound-input').waitFor();
 let paginaAtual='';
 for(const c of cases){console.log('Verificando',c.key);await page.setViewportSize({width:1536,height:864});if(paginaAtual!==(c.keyPage||c.key)){await page.locator('#main_navbar a[data-value]').filter({hasText:c.title}).first().evaluate(e=>e.click());paginaAtual=c.keyPage||c.key;}await page.keyboard.press('Escape');const key=c.keyPage||c.key,ep='experimental_'+key+'-',vp='variables_exp_'+key+'-',root=page.locator('[data-experimental-tipo="'+c.type+'"]');await root.waitFor();const nav=root.locator('.exp-resultados ul.nav').first().locator(':scope>li>a');await nav.filter({hasText:'Configurações do planejamento e croqui'}).click();
 await fill(ep+'response_var','Produtividade, Peso, Comprimento');
 if(c.type==='DBC'){await fill(ep+'dbc_factor_name',c.quant?'Densidade':'Tratamento');await fill(ep+'dbc_levels',c.levels||'A, B, C');await fill(ep+'dbc_blocks',4)}
 if(c.type==='DQL'){await fill(ep+'dql_levels',c.levels);await page.locator('#'+ep+'dql_aplicacao input[value='+(c.reversivel?'reversivel':'espacial')+']').check();if(c.reversivel){await fill(ep+'dql_unidade','Animal');await fill(ep+'dql_duracao','21 dias');await fill(ep+'dql_adaptacao','7 dias')}}
 if(c.type.startsWith('fatorial')){await fill(ep+'fat_factor_a_name',c.quant?'Densidade':'Ração');await fill(ep+'fat_factor_a_levels',c.quant?'10, 20, 30, 40':'A1, A2');await fill(ep+'fat_factor_b_name',c.quant?'Temperatura':'Densidade');await fill(ep+'fat_factor_b_levels',c.quant?'20, 25, 30, 35':'B1, B2');if(c.type==='fatorial_dbc')await fill(ep+'fat_blocks',4)}
 if(c.type==='split_plot'){await fill(ep+'sp_blocks',4)}
 if(!c.reversivel){await fill(ep+'observacoes_ue',c.k||1);await fill(ep+'avaliacoes_tempo',c.m||1);if(c.m>1)await fill(ep+'rotulos_avaliacoes','Dia 0, Dia 30, Dia 60')}
 await page.locator('#'+ep+'btn_generate').click();await page.waitForFunction(id=>document.getElementById(id)?.querySelector('img'),ep+'plot_croqui');
 await nav.filter({hasText:'Variáveis do experimento'}).click();await page.locator('#'+vp+'nome_3').waitFor();await page.locator('#'+vp+'unidade input[value=tanque]').check();for(const[i,u]of[[1,'g/dia'],[2,'g'],[3,'cm']])await fill(vp+'unidade_'+i,u);
 if(!c.quant){const q=page.locator('#'+vp+'fator_quantitativo_1');if(await q.isChecked())await q.uncheck();}
 if(!c.legado){const med=page.locator('#'+vp+'medidas_repetidas input[value=nao]');if(await med.isVisible())await med.check();}
 if(c.legado){await page.locator('#'+vp+'medidas_repetidas input[value=sim]').check();await fill(vp+'ocasioes','Dia 0, Dia 30, Dia 60')}
 if(c.contagem){await page.locator('#'+vp+'tipo_1').evaluate(e=>e.selectize.setValue('Quantitativa discreta, de contagem'));}
 else{await page.locator('#'+vp+'tipo_1').evaluate(e=>e.selectize.setValue('Quantitativa contínua'));}
 if(c.quant){await page.waitForTimeout(1500);await page.locator('#'+vp+'fator_quantitativo_1').check();await page.waitForTimeout(800);await fill(vp+'fator_unidade_1','peixes/m³');if(c.type.startsWith('fatorial')){await page.locator('#'+vp+'fator_quantitativo_2').check();await fill(vp+'fator_unidade_2','°C')}}
 if(c.key==='dbc'){await page.locator('#'+vp+'fator_quantitativo_1').click();await page.waitForFunction(id=>!document.getElementById(id).checked,vp+'fator_quantitativo_1');assert.match(await page.locator('#'+vp+'aviso_fatores_quantitativos').innerText(),/desmarcada/)}
 await nav.filter({hasText:'Metodologia'}).click();const met=root.locator('.met-estudio');await met.getByRole('tab',{name:'Texto do método',exact:true}).click();await waitText(vp+'metodologia_relato','será conduzido');await waitText(vp+'metodologia_relato','produtividade (g/dia)');await waitText(vp+'metodologia_relato','comprimento (cm)');if(c.k>1)await waitText(vp+'metodologia_relato','cinco peixes');if(c.m>1)await waitText(vp+'metodologia_relato','três avaliações');if(c.quant){await waitText(vp+'metodologia_relato','regressão polinomial');assert.equal(await page.locator('#'+vp+'fator_quantitativo_1').isChecked(),true);}
 for(const[w,h]of[[1536,864],[1920,1080]]){await page.setViewportSize({width:w,height:h});await page.waitForTimeout(500);const m=await measure(root);reports.push({key:c.key,aba:'texto',...m});await page.screenshot({path:path.join(out,c.key+'-texto-'+w+'.png'),fullPage:true})}
 assert.equal(await met.locator('.met-secao').count(),5);assert.ok(await met.locator('mark').count()>0);
 assert.equal(await met.locator('[data-metodo-copiar], [id$="-metodo_tempo"], [id$="-baixar_metodo"]').count(),0);
 if(['dic','dbc','dbc_sub','dql','fatorial','fatorial_dbc','split_plot'].includes(c.key)){
  const textos=await met.locator('.met-secao-texto').evaluateAll(nodes=>nodes.map(n=>n.getAttribute('data-metodo-texto')));
  const titulos=await met.locator('.met-secao h6').allTextContents();
  fs.writeFileSync(path.join(out,c.key+'-relatorio-esperado.json'),JSON.stringify({titulos,textos},null,2));
  await nav.filter({hasText:'Ficha de campo'}).click();
  assert.equal(await root.locator('.exp-ficha-downloads .shiny-download-link').count(),4);
  const dl=page.waitForEvent('download');await page.locator('#'+vp+'baixar_relatorio').click();await(await dl).saveAs(path.join(out,c.key+'-relatorio-ficha.docx'));
  await nav.filter({hasText:'Metodologia'}).click();
 }
 await met.getByRole('tab',{name:'Modelo e hipóteses',exact:true}).click();await waitText(vp+'metodologia_variaveis','Modelo estatístico');
 if(c.key==='split_tempo')await waitText(vp+'metodo_modelo_completo','parcelas sub-subdivididas');
 else if(!c.contagem){const n=c.type==='DIC'?15:c.type==='DBC'?(c.quant?16:12):c.type==='DQL'?16:c.type==='fatorial'?12:c.type==='fatorial_dbc'?(c.quant?64:16):24;const total=n*(c.k||1)*(c.legado?3:(c.m||1))-1;await page.waitForFunction(({id,total})=>document.getElementById(id)?.querySelector('tr[data-fonte="total"] td:nth-child(2)')?.textContent===String(total),{id:vp+'metodo_modelo_completo',total});}
 await page.locator('#'+vp+'metodo_variavel input[value="1"]').check();if(c.contagem){await waitText(vp+'metodo_modelo_completo','Poisson');assert.equal(await met.locator('.met-anova').count(),0);}else{await waitText(vp+'metodo_hipoteses','A produtividade média');await page.locator('#'+vp+'metodo_variavel input[value="2"]').check();await waitText(vp+'metodo_hipoteses','O peso médio');if(c.key!=='split_tempo')await met.locator('.met-anova').waitFor();}
 if(c.legado)assert.deepEqual(await met.locator('.met-anova tbody tr td:nth-child(2)').allTextContents(),['3','2','6','2','4','18','35']);
 if(c.key==='dbc')assert.deepEqual(await met.locator('.met-anova tbody tr td:nth-child(2)').allTextContents(),['3','2','6','11']);
 if(c.key==='split_sub')assert.match(await met.innerText(),/erro entre parcelas/);
 if(c.key==='dbc_sub'){assert.match(await met.innerText(),/Erro de amostragem/);assert.match(await met.innerText(),/pseudorrepetição/)}
 if(c.key==='split_tempo'){assert.equal(await met.locator('.met-anova').count(),0);assert.match(await met.innerText(),/parcelas sub-subdivididas/)}
 if(c.quant){await waitText(vp+'metodo_modelo_completo','Efeito linear');assert.equal(await met.locator('.met-anova-desdobramento').count(),c.type.startsWith('fatorial')?6:3);}
 for(const[w,h]of[[1536,864],[1920,1080]]){await page.setViewportSize({width:w,height:h});await page.waitForTimeout(500);const m=await measure(root);reports.push({key:c.key,aba:'modelo',...m});await page.screenshot({path:path.join(out,c.key+'-modelo-'+w+'.png'),fullPage:true})}
 assert.equal(await root.locator('.shiny-output-error').count(),0);fs.writeFileSync(reportFile,JSON.stringify(reports,null,2));console.log('OK',c.key);
 }
 // O texto mais longo pode rolar um pouco a página; dentro do painel, nada rola.
 assert.deepEqual(errors,[]);const fails=reports.filter(m=>m.documentExcess>120||m.horizontal>0||m.scrollers.length||m.smallFonts.length);assert.deepEqual(fails,[]);console.log('OK: '+reports.length+' medições das duas subabas; metodologia para leitura, Word na ficha, artigos e quantitativos.');
}catch(e){fs.writeFileSync(reportFile,JSON.stringify(reports,null,2));await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
