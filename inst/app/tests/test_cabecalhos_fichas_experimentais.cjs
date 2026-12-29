// Prévia dos seis módulos reais; aceita URL como argumento.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const out=path.resolve('outputs/experimentais-cabecalhos');fs.mkdirSync(out,{recursive:true});
const cases=[['dic','DIC',15],['dbc','DBC',12],['dql','DQL',9],['fatorial','fatorial',18],['fatorial_dbc','fatorial_dbc',18],['split_plot','split_plot',18],['dql','DQL',9,true]];
(async()=>{
 const browser=await chromium.launch({executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--no-proxy-server']});
 const page=await browser.newPage({viewport:{width:1536,height:864}}),reports=[],errors=[];
 page.on('pageerror',e=>errors.push(e.message));page.setDefaultTimeout(30000);
 try{
  await page.goto(process.argv.find(x=>/^https?:/.test(x))||'http://127.0.0.1:4691',{waitUntil:'domcontentloaded'});
  await page.waitForFunction(()=>window.Shiny?.shinyapp?.$socket?.readyState===1);
  await page.waitForTimeout(1200);
  for(const [key,type,total,reversivel] of cases){
   await page.setViewportSize({width:1536,height:864});
   await page.locator('#main_navbar a[data-value="'+({dic:'DIC (inteiramente casualizado)',dbc:'DBC (blocos casualizados)',dql:'DQL (quadrado latino)',fatorial:'Fatorial (em DIC)',fatorial_dbc:'Fatorial (em DBC)',split_plot:'Parcelas subdivididas (split-plot)'})[key]+'"]').evaluate(e=>e.click());
   const root=page.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',vp='variables_exp_'+key+'-';
   const tabs=root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a'),tab=name=>tabs.filter({hasText:name});
   await tab('Configurações do planejamento e croqui').click();
   if(reversivel)await page.locator('input[name="'+ep+'dql_aplicacao"][value=reversivel]').check();
   // Nomes com espaços e com token longo também precisam permanecer inteiros.
   await page.locator('#'+ep+'response_var').fill('Produtividade, Comprimento corporal muito longo, VariavelComNomeExtensoSemEspacos');
   await page.locator('#'+ep+'seed').focus();await page.locator('#'+ep+'btn_generate').click();
   await root.locator('[id$="-plot_croqui"] img').waitFor();await tab('Ficha de campo').click();
   await page.waitForFunction(({id,first})=>document.querySelector('#'+id+' .dataTables_scrollHead th:last-child')?.textContent==='variavelcomnomeextensosemespacos'&&document.querySelector('#'+id+' .dataTables_scrollHead th:first-child')?.textContent===first,{id:vp+'planilha',first:reversivel?'Período':'UE'});
   const measure=()=>page.evaluate(vp=>{
    const widget=document.getElementById(vp+'planilha'),head=widget.querySelector('.dataTables_scrollHead'),body=widget.querySelector('.dataTables_scrollBody');
    const headers=[...head.querySelectorAll('thead th')].map(e=>{const range=document.createRange();range.selectNodeContents(e);const rects=[...range.getClientRects()].filter(r=>r.width>0&&r.height>0);const style=getComputedStyle(e),r=e.getBoundingClientRect();return {text:e.textContent,width:r.width,left:r.left,lines:new Set(rects.map(r=>Math.round(r.top))).size,textWidth:Math.max(0,...rects.map(r=>r.width)),available:r.width-parseFloat(style.paddingLeft)-parseFloat(style.paddingRight),whiteSpace:style.whiteSpace};});
    return {viewport:innerWidth,headers,cells:[...body.querySelector('tbody tr').children].map(e=>({left:e.getBoundingClientRect().left,width:e.getBoundingClientRect().width})),rows:body.querySelectorAll('tbody tr').length,horizontal:document.documentElement.scrollWidth-innerWidth,bodyWidth:body.clientWidth,scrollWidth:body.scrollWidth,info:widget.querySelector('.dataTables_info').textContent,downloads:widget.closest('.exp-ficha-grade').querySelectorAll('.shiny-download-link').length,shinyErrors:document.querySelectorAll('.shiny-output-error').length};
   },vp);
   for(const width of [1536,1920,700]){
    await page.setViewportSize({width,height:width===700?900:width===1536?864:1080});await page.waitForTimeout(350);
    const data=await measure();
    assert.ok(data.horizontal<=2,'Rolagem somente na tabela');assert.equal(data.rows,Math.min(10,total));assert.equal(data.downloads,4);assert.equal(data.shinyErrors,0);
    for(let i=0;i<data.headers.length;i++){
     const h=data.headers[i],c=data.cells[i];assert.equal(h.lines,1,h.text+' em uma linha');assert.equal(h.whiteSpace,'nowrap');assert.ok(h.textWidth<=h.available+2,h.text+' sem corte');
     assert.ok(Math.abs(h.width-c.width)<2,h.text+' alinhado ao corpo');assert.ok(Math.abs(h.left-c.left)<2,h.text+' alinhado à coluna');
    }
    assert.equal(data.headers[0].text,reversivel?'Período':'UE');
    if(reversivel)assert.ok(data.headers[0].width>=114,'Período recebe largura própria');
    if(width===700)assert.ok(data.scrollWidth>data.bodyWidth,'Tabela extensa conserva rolagem local');
    const label=key+(reversivel?'-reversivel':'');reports.push({key:label,...data});
    await page.screenshot({path:path.join(out,label+'-'+width+'.png'),fullPage:true});
   }
   if(total>10){const table=page.locator('#'+vp+'planilha');await table.locator('.paginate_button.next').click();await page.waitForFunction(({id,total})=>document.querySelector('#'+id+' .dataTables_scrollBody tbody').children.length===total-10,{id:vp+'planilha',total});}
   console.log('OK',key,reversivel?'reversível':'espacial');
  }
  assert.deepEqual(errors,[]);fs.writeFileSync(path.join(out,'conferencia.json'),JSON.stringify(reports,null,2));
  console.log('OK: cabeçalhos em uma linha nos seis experimentais e DQL reversível, em três larguras.');
 }catch(e){await page.screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1});
