// Aplicação completa: aumento efetivo de 20%, colunas mais afastadas e leitura inteira.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const fs=require('node:fs'),assert=require('node:assert/strict');
const out='outputs/metodologia-fontes-20';fs.mkdirSync(out,{recursive:true});
const cases=[['dic','DIC','DIC (Inteiramente Casualizado)'],['dbc','DBC','DBC (Blocos Casualizados)'],['dql','DQL','DQL (Quadrado Latino)'],['fatorial','fatorial','Fatorial (em DIC)'],['fatorial_dbc','fatorial_dbc','Fatorial (em DBC)'],['split_plot','split_plot','Parcelas Subdivididas (Split-Plot)'],['dql','DQL','DQL (Quadrado Latino)','reversivel'],['dbc','DBC','DBC (Blocos Casualizados)','subamostras_tempo'],['fatorial_dbc','fatorial_dbc','Fatorial (em DBC)','quantitativo'],['split_plot','split_plot','Parcelas Subdivididas (Split-Plot)','tempo']];
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const filter=process.env.TRILHA_METODO_FONTES_CASOS?.split(','),reportFile=out+'/interface-medidas.json';
 const page=await browser.newPage({viewport:{width:1536,height:864}}),reports=filter&&fs.existsSync(reportFile)?JSON.parse(fs.readFileSync(reportFile)).filter(x=>!filter.includes(x.key)):[],errors=[];page.setDefaultTimeout(60000);page.on('pageerror',e=>errors.push(e.message));
 const fill=async(id,v)=>{await page.locator('#'+id).fill(String(v));await page.locator('#'+id).press('Tab');};
 try{
  await page.goto(process.argv[2]||'http://127.0.0.1:4692',{waitUntil:'domcontentloaded'});await page.waitForFunction(()=>window.Shiny?.shinyapp?.$socket?.readyState===1);await page.waitForTimeout(1500);
  // A mesma folha carregada na aplicação é reaplicada por último para a prévia já aberta.
  // A especificidade é a mesma da folha de produção; não há estilos extras do teste.
  await page.addStyleTag({content:fs.readFileSync('inst/app/www/metodologia-experimental.css','utf8')});
  for(const[key,type,title,variant]of cases){
   if(filter&&!filter.includes(key+(variant?'-'+variant:'')))continue;
   await page.setViewportSize({width:1536,height:864});await page.locator('#main_navbar a[data-value]').filter({hasText:title}).first().evaluate(e=>e.click());await page.keyboard.press('Escape');
   const root=page.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',vp='variables_exp_'+key+'-',label=key+(variant?'-'+variant:'');
   const tabs=root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a'),tab=name=>tabs.filter({hasText:name});
   await tab('Configurações do planejamento e croqui').click();
   if(variant==='reversivel')await page.locator('input[name="'+ep+'dql_aplicacao"][value="reversivel"]').check();
   await fill(ep+'response_var','Produtividade, Peso, Comprimento');
   if(variant==='subamostras_tempo'){await fill(ep+'observacoes_ue',5);await fill(ep+'avaliacoes_tempo',3);}
   if(variant==='tempo')await fill(ep+'avaliacoes_tempo',3);
   if(variant==='quantitativo'){await fill(ep+'fat_factor_a_levels','10, 20, 30, 40');await fill(ep+'fat_factor_b_levels','1, 2, 3, 4');}
   await page.locator('#'+ep+'btn_generate').click();await tab('Metodologia').click();
   const met=root.locator('.met-estudio');await met.getByRole('tab',{name:'Texto do método',exact:true}).click();await met.locator('.met-secao').first().waitFor();
   if(variant==='quantitativo'){
    await tab('Variáveis do experimento').click();
    for(const n of [1,2]){const c=page.locator('#'+vp+'fator_quantitativo_'+n);await c.waitFor();await c.check();}
    await tab('Metodologia').click();
   }
   for(const[w,h]of[[1536,864],[1920,1080]]){
    await page.setViewportSize({width:w,height:h});
    for(const sidebar of ['aberta','recolhida']){
     if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();
     for(const[aba,name]of[['texto','Texto do método'],['modelo','Modelo e hipóteses']]){
      await met.getByRole('tab',{name,exact:true}).click();
      if(aba==='modelo'){await met.locator('.met-equacao').waitFor();if(variant==='quantitativo')await page.waitForFunction(id=>document.getElementById(id)?.innerText.includes('Efeito linear'),vp+'metodo_modelo_completo');}
      await page.waitForTimeout(250);
      const m=await met.evaluate(e=>{
       const visible=n=>n.getBoundingClientRect().height>0&&n.getClientRects().length;
       const panel=e.querySelector(':scope>.tabbable>.tab-content>.tab-pane.active'),grid=panel.querySelector('.met-secoes,.met-modelo-grade');
       const fonts=[...e.querySelectorAll('*')].filter(n=>visible(n)&&[...n.childNodes].some(c=>c.nodeType===3&&c.textContent.trim())).map(n=>({tag:n.tagName,classe:typeof n.className==='string'?n.className:'',size:parseFloat(getComputedStyle(n).fontSize),text:n.textContent.slice(0,70)}));
       return {viewport:[innerWidth,innerHeight],bottom:panel.getBoundingClientRect().bottom,documentExcess:document.documentElement.scrollHeight-innerHeight,horizontal:document.documentElement.scrollWidth-innerWidth,gap:parseFloat(getComputedStyle(grid).columnGap),sections:panel.querySelectorAll('.met-secao').length,fonts,scrollers:[panel,...panel.querySelectorAll('*')].filter(n=>visible(n)&&n.clientHeight>0&&n.scrollHeight>n.clientHeight+3&&['auto','scroll','hidden','clip'].includes(getComputedStyle(n).overflowY)&&!n.matches('.shiny-input-radiogroup,.visually-hidden')).map(n=>({class:n.className,excess:n.scrollHeight-n.clientHeight})),truncated:[...panel.querySelectorAll('.met-resumo-rotulo,.met-resumo-item strong')].filter(n=>visible(n)&&n.scrollWidth>n.clientWidth+2).map(n=>n.textContent)};
      });
      reports.push({key:label,aba,sidebar,...m});
      for(const f of m.fonts){assert.ok(f.size>=14.39,'Fonte sem aumento: '+JSON.stringify(f));if(f.tag==='H6')assert.ok(Math.abs(f.size-18.24)<.03);if(f.classe.includes('met-secao-texto'))assert.ok(Math.abs(f.size-15.6)<.03);if(f.classe.includes('nav-link'))assert.ok(Math.abs(f.size-16.32)<.03);if(f.classe.includes('met-equacao'))assert.ok(Math.abs(f.size-18)<.03);}
      assert.equal(m.gap,40);if(aba==='texto')assert.equal(m.sections,5);
      await page.screenshot({path:out+'/'+label+'-'+aba+'-'+w+'-'+sidebar+'.png'});
      assert.equal(m.documentExcess,0,JSON.stringify(m));assert.equal(m.horizontal,0,JSON.stringify(m));assert.ok(m.bottom<h,JSON.stringify(m));assert.deepEqual(m.scrollers,[]);assert.deepEqual(m.truncated,[]);
     }
     if(sidebar==='recolhida')await page.locator('#trilha-toggle-sidebar').click();
    }
   }
   assert.equal(await met.locator('.shiny-output-error:not(.shiny-output-error-validation):visible').count(),0);console.log('OK',label);
  }
  assert.deepEqual(errors,[]);console.log('OK: '+reports.length+' medições, fontes 20% maiores, colunas com 40 px de separação e cinco seções preservadas.');
 }catch(e){await page.screenshot({path:out+'/falha.png'});throw e;}finally{fs.writeFileSync(out+'/interface-medidas.json',JSON.stringify(reports,null,2));await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
