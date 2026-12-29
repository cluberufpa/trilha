// Prévia: Rscript tmp/dic-layout-previa.R. --all verifica os cinco experimentais.
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const all=process.argv.includes('--all'),layoutOnly=process.argv.includes('--layout-only');
const cases=all?[['dic','DIC',15],['dbc','DBC',12],['dql','DQL',9],['fatorial','fatorial',18],['split_plot','split_plot',18]]:[['dbc','DBC',12]];
const out=path.resolve(all?'outputs/experimentais-fichas-compactas':'outputs/dbc-ficha-lateral');fs.mkdirSync(out,{recursive:true});
(async()=>{
 const reports=[];
 for(const zoom of [1,.8]){
  const profile=fs.mkdtempSync(path.join(out,'perfil-'));fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,viewport:null,args:['--no-proxy-server','--window-size=1920,1088']});
  try{
   const p=browser.pages()[0],errors=[];p.on('pageerror',e=>errors.push(e.message));p.setDefaultTimeout(30000);
   await p.goto(process.argv.find(arg=>/^https?:/.test(arg))||'http://127.0.0.1:4672',{waitUntil:'domcontentloaded'});
   await p.locator('#main_navbar.shiny-bound-input').waitFor();
   for(const [key,type,total] of cases){
    await p.locator('#main_navbar a[data-value="'+({dic:'DIC (inteiramente casualizado)',dbc:'DBC (blocos casualizados)',dql:'DQL (quadrado latino)',fatorial:'Fatorial (em DIC)',fatorial_dbc:'Fatorial (em DBC)',split_plot:'Parcelas subdivididas (split-plot)'})[key]+'"]').evaluate(e=>e.click());
    const root=p.locator('[data-experimental-tipo="'+type+'"]'),ep='experimental_'+key+'-',vp='variables_exp_'+key+'-';
    const tabs=root.locator('.exp-resultados ul.nav').first().locator(':scope > li > a'),tab=name=>tabs.filter({hasText:name});
    await p.locator('#'+ep+'btn_generate').click();await root.locator('[id$="-plot_croqui"] img').waitFor();await tab('Ficha de campo').click();
    const table=p.locator('#'+vp+'planilha');
    await p.waitForFunction(({id,total})=>{const e=document.getElementById(id);return e&&new RegExp('de '+total+' linhas').test(e.innerText)}, {id:vp+'planilha',total});
    const measure=()=>p.evaluate(vp=>{
     const widget=document.getElementById(vp+'planilha'),area=widget.closest('.exp-ficha-grade'),head=widget.querySelector('.dataTables_scrollHead'),body=widget.querySelector('.dataTables_scrollBody'),r=e=>e.getBoundingClientRect().toJSON();
     return {viewport:innerWidth,horizontal:document.documentElement.scrollWidth>innerWidth+2,table:r(area.firstElementChild),aside:r(area.lastElementChild),buttons:[...area.querySelectorAll('.shiny-download-link')].map(r),headers:[...head.querySelectorAll('thead th')].map(e=>({text:e.textContent,width:r(e).width,left:r(e).left,align:getComputedStyle(e).textAlign})),cells:[...body.querySelector('tbody tr').children].map(e=>({width:r(e).width,left:r(e).left,align:getComputedStyle(e).textAlign})),bodyWidth:body.clientWidth,scrollWidth:body.scrollWidth,rows:body.querySelectorAll('tbody tr').length};
    },vp);
    const check=data=>{
     assert.equal(data.horizontal,false);assert.equal(data.buttons.length,4);assert.ok(data.aside.left>data.table.right);
     for(let i=1;i<4;i++)assert.ok(data.buttons[i].top>=data.buttons[i-1].bottom+9);
     assert.ok(Math.max(...data.buttons.map(e=>e.height))-Math.min(...data.buttons.map(e=>e.height))<2);
     assert.equal(data.headers[0].text,'UE');assert.ok(Math.abs(data.headers[0].width-56)<1.5,'UE compacta');
     for(const c of data.headers.slice(1))assert.ok(c.width>=114,'Outras colunas com largura mínima compacta e expansão conforme o cabeçalho');
     for(const c of [...data.headers,...data.cells])assert.equal(c.align,'center');
     for(let i=0;i<data.cells.length;i++){assert.ok(Math.abs(data.cells[i].width-data.headers[i].width)<2);assert.ok(Math.abs(data.cells[i].left-data.headers[i].left)<2);}
    };
    let data=await measure();check(data);assert.equal(data.rows,Math.min(10,total));
    if(total>10){await table.locator('.paginate_button.next').click();await p.waitForFunction(({id,total})=>document.querySelector('#'+id+' .dataTables_scrollBody tbody').children.length===total-10,{id:vp+'planilha',total});await table.locator('.paginate_button.previous').click();await p.waitForFunction(id=>document.querySelector('#'+id+' .dataTables_scrollBody tbody').children.length===10,vp+'planilha');}
    await p.screenshot({path:path.join(out,key+'-ficha-'+Math.round(zoom*100)+'.png'),fullPage:true});
    if(zoom===1&&!layoutOnly){
     for(const [id,file] of [['baixar_relatorio','relatorio.docx'],['baixar_planilha','coleta.xlsx'],['baixar_projeto','projeto.zip'],['baixar_dicionario','dicionario.csv']]){
      const event=p.waitForEvent('download');await p.locator('#'+vp+id).click();const d=await event;assert.equal(await d.failure(),null);await d.saveAs(path.join(out,key+'-'+file));assert.ok(fs.statSync(path.join(out,key+'-'+file)).size>100);
     }
     if(key==='dbc'){
      await tab('Configurações do planejamento e croqui').click();await p.locator('#'+ep+'response_var').fill('Produtividade, Sobrevivência, Comprimento corporal muito longo, Peso final, Oxigênio dissolvido, Temperatura, Salinidade, Nitrogênio total, Fósforo total');await p.locator('#'+ep+'seed').focus();
      await tab('Variáveis do experimento').click();await p.locator('#'+vp+'nome_9').waitFor();await tab('Ficha de campo').click();
      await p.waitForFunction(id=>document.querySelectorAll('#'+id+' .dataTables_scrollHead th').length===13&&document.querySelector('#'+id+' .dataTables_scrollBody tbody tr'),vp+'planilha');
      data=await measure();check(data);assert.ok(data.scrollWidth>data.bodyWidth);await p.screenshot({path:path.join(out,'dbc-muitas-colunas.png'),fullPage:true});
     }
     await p.setViewportSize({width:700,height:900});await p.waitForFunction(vp=>{const area=document.getElementById(vp+'planilha').closest('.exp-ficha-grade');return area.lastElementChild.getBoundingClientRect().top>=area.firstElementChild.getBoundingClientRect().bottom},vp);
     assert.equal((await measure()).horizontal,false);await p.screenshot({path:path.join(out,key+'-estreita.png'),fullPage:true});await p.setViewportSize({width:1902,height:984});
    }
    assert.equal(await p.locator('.shiny-output-error:visible').count(),0);reports.push({key,zoom,...data});console.log('OK',type,zoom,'UE:',data.headers[0].width,'demais:',data.headers[1].width,'colunas:',data.headers.length);
   }
   assert.deepEqual(errors,[]);
  }catch(e){await browser.pages()[0].screenshot({path:path.join(out,'falha.png'),fullPage:true});throw e;}finally{await browser.close();}
 }
 fs.writeFileSync(path.join(out,layoutOnly?'acabamento.json':'conferencia.json'),JSON.stringify(reports,null,2));
 console.log('OK: fichas compactas, UE estreita, colunas adaptáveis, botões laterais e paginação.');
})().catch(e=>{console.error(e);process.exitCode=1});

