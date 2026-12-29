// Percurso, atalhos e estado do guia na aba Caminho da Pesquisa.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {chromium}=require(process.env.TRILHA_PLAYWRIGHT||process.argv[3]||'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const out=path.resolve('outputs/caminho-pesquisa');fs.mkdirSync(out,{recursive:true});
const casos=process.argv[4]?JSON.parse(process.argv[4]):[[1920,1088,.8],[1920,1080,1],[1366,768,.75],[390,844,1]];
const destinos={importar:'Importar dados',preparar:'Preparar base compartilhada',explorar:'Explorar os dados',pressupostos:'Avaliar pressupostos',comunicacao:'Montar o Projeto R'};
(async()=>{
 const report=[];
 for(const [width,height,zoom]of casos){
  const label=`${width}x${height}-${zoom}`;console.log('Conferindo caminho',label);
  const profile=fs.mkdtempSync(path.join(out,'perfil-'));fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,viewport:width<900?{width,height}:null,args:['--no-proxy-server',`--window-size=${width},${height}`]});
  try{
   const p=browser.pages()[0];p.setDefaultTimeout(20000);const errors=[];p.on('pageerror',e=>errors.push(e.message));
   await p.goto(process.argv[2]||'http://127.0.0.1:4666',{waitUntil:'domcontentloaded'});
   await p.locator('#conceitos_coleta-abas_inicio.shiny-bound-input').waitFor();
   await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));
   if(width<900)await p.addStyleTag({content:'body.bslib-page-navbar{padding-left:0!important}.navbar:has(#main_navbar){display:none!important}'});
   const tab=p.getByRole('tab',{name:'Caminho da Pesquisa',exact:true});await tab.click();
   const caminho=p.locator('.coleta-caminho-aba');await caminho.waitFor({state:'visible'});await p.evaluate(()=>document.fonts.ready);
   assert.equal(await caminho.locator('.cp-caixa').count(),8);
   assert.deepEqual(await caminho.locator('.cp-num').allTextContents(),['1','2','3','4','5','6','7','8']);
   assert.equal(await caminho.locator('.cp-campo').innerText(),'Coleta de dados');
   assert.equal(await caminho.locator('.cp-menu-externo').innerText(),'Fora da Trilha');
   assert.equal(await caminho.locator('.cp-resumo strong').count(),9);
   assert.equal(await caminho.locator('.cp-detalhe').count(),9);
   assert.equal(await caminho.locator('.cp-menu-link').count(),6);
   const geometria=await caminho.evaluate(e=>({w:innerWidth,h:innerHeight,bottom:e.getBoundingClientRect().bottom,
    horizontal:document.documentElement.scrollWidth>innerWidth+2,
    paineis:[...e.querySelectorAll('.cp-mapa,.cp-texto')].filter(n=>n.scrollHeight>n.clientHeight+2||n.scrollWidth>n.clientWidth+2).map(n=>n.className),
    etapas:[...e.querySelectorAll('.cp-caixa')].map((n,i)=>({caixa:n.getBoundingClientRect().toJSON(),texto:e.querySelector(`[data-cp-etapa="${i+1}"]`).getBoundingClientRect().toJSON()}))}));
   assert.equal(geometria.horizontal,false,'Sem transbordamento horizontal');assert.deepEqual(geometria.paineis,[],'Textos e diagrama sem recorte ou rolagem interna');
   if(width>=900)for(const e of geometria.etapas){assert.ok(Math.abs(e.caixa.top-e.texto.top)<2);assert.ok(Math.abs(e.caixa.height-e.texto.height)<2);}
   if(width===1920&&zoom===.8)assert.ok(geometria.bottom<=geometria.h,'Percurso inteiro na configuração do autor');
   await p.screenshot({path:path.join(out,label+'.png'),fullPage:width<900});
   // O planejamento abre o guia; os demais atalhos não apagam suas respostas.
   await p.locator('#conceitos_coleta-abrir_planejamento').click();
   await p.locator('.pergunta1-estudo').waitFor({state:'visible'});
   await p.locator('[data-escolha-opcao=observacional]').click();
   await p.locator('[data-escolha-no=obs_objetivo]').first().waitFor();await tab.click();
   // No teste móvel do componente, a moldura externa da prévia está oculta.
   if(width>=900)for(const [acao,alvo]of Object.entries(destinos)){
     await p.locator(`#conceitos_coleta-abrir_${acao}`).click();
     await p.waitForFunction(alvo=>document.querySelector('#main_navbar .dropdown-menu a.active')?.dataset.value===alvo,alvo);
     await p.locator('#main_navbar a[data-value="Conceitos antes da coleta"]').evaluate(e=>e.click());await caminho.waitFor({state:'visible'});
    }
   await p.getByRole('tab',{name:'Escolha do delineamento',exact:true}).click();
   assert.equal(await p.locator('[data-escolha-no=obs_objetivo]').first().isVisible(),true);
   assert.equal(await p.locator('.escolha-passos button').count(),1);
   assert.equal(await p.locator('.shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
   report.push({label,...geometria});console.log('OK caminho',label);
  }finally{await browser.close();}
 }
 fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(report,null,2));
 console.log('OK: oito etapas, coleta externa, seis atalhos, estado preservado e composição responsiva.');
})().catch(e=>{console.error(e);process.exitCode=1;});
