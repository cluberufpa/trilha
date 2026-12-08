// Executar na raiz, com tmp/caminho-pesquisa-previa.R em execução.
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path');
const destination=path.resolve('outputs/inicio-boas-vindas');fs.mkdirSync(destination,{recursive:true});
(async()=>{
 const reports=[];
 for(const [name,width,height,zoom] of [['80',1920,1088,.8],['100',1920,1080,1],['75',1366,768,.75],['movel',390,844,1]]){
  const profile=fs.mkdtempSync(path.join(destination,'perfil-'));fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,viewport:name==='movel'?{width,height}:null,args:['--no-proxy-server','--window-size='+width+','+height]});
  try{
   const page=browser.pages()[0],errors=[];page.on('pageerror',e=>errors.push(e.message));
   await page.goto(process.argv[2]||'http://127.0.0.1:4666',{waitUntil:'domcontentloaded',timeout:120000});
   await page.locator('#conceitos_coleta-abas_inicio.shiny-bound-input').waitFor({timeout:90000});
   await page.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));
   // No celular, a prévia isola o módulo da navegação lateral.
   if(name==='movel')await page.addStyleTag({content:'body.bslib-page-navbar{padding-left:0!important}.navbar:has(#main_navbar){display:none!important}'});
   await page.locator('.inicio-percurso img').evaluate(i=>i.decode());
   await page.evaluate(()=>document.fonts.ready);
   assert.equal(await page.locator('#conceitos_coleta-abas_inicio a.active').innerText(),'Apresentação');
   assert.equal(await page.locator('.inicio-pilares > li').count(),3);
   const data=await page.locator('.coleta-apresentacao').evaluate(e=>{
    const rect=s=>e.querySelector(s).getBoundingClientRect().toJSON();
    return {width:innerWidth,height:innerHeight,zoom:devicePixelRatio,horizontalOverflow:document.documentElement.scrollWidth>innerWidth,panel:e.getBoundingClientRect().toJSON(),figure:rect('.coleta-apresentacao-imagem'),image:rect('img'),text:rect('.coleta-boas-vindas'),internalScroll:[e,...e.querySelectorAll('*')].some(x=>/auto|scroll/.test(getComputedStyle(x).overflowY)&&x.scrollHeight>x.clientHeight+2)};
   });
   assert.equal(data.horizontalOverflow,false,'Sem transbordamento horizontal');
   assert.equal(data.internalScroll,false,'Sem rolagem interna');
   assert.ok(data.image.left>=data.figure.left && data.image.right<=data.figure.right+1,'Figura dentro do painel');
   assert.ok(data.image.top>=data.figure.top && data.image.bottom<=data.figure.bottom,'Figura sem corte vertical');
   if(name==='movel'){
    assert.ok(data.text.bottom<data.figure.top,'Texto antes da figura no celular');
    assert.ok(data.panel.width>300,'Módulo ocupa a largura disponível no celular');
   }
   else{
    assert.ok(data.figure.right<data.text.left,'Duas colunas no desktop');
    assert.ok(Math.abs(data.figure.width-data.text.width)<2,'Painéis com larguras iguais');
   }
   if(name==='80')assert.ok(data.panel.bottom<=data.height,'Apresentação inteira na configuração informada');
   await page.screenshot({path:path.join(destination,'apresentacao-'+name+'.png'),fullPage:true});
   await page.locator('#conceitos_coleta-conhecer_caminho').click();
   await page.waitForFunction(()=>document.querySelector('#conceitos_coleta-abas_inicio a.active')?.dataset.value==='caminho_pesquisa');
   assert.equal(await page.locator('.coleta-caminho-aba .cp-caixa').count(),8);
   await page.getByRole('tab',{name:'Apresentação',exact:true}).click();
   await page.locator('#conceitos_coleta-iniciar_planejamento').click();
   await page.waitForFunction(()=>document.querySelector('#conceitos_coleta-abas_inicio a.active')?.dataset.value==='conceitos');
   await page.locator('[data-escolha-opcao=observacional]').click();
   await page.locator('[data-escolha-no=obs_objetivo]').first().waitFor();
   await page.getByRole('tab',{name:'Apresentação',exact:true}).click();
   await page.locator('#conceitos_coleta-iniciar_planejamento').click();
   await page.locator('[data-escolha-no=obs_objetivo]').first().waitFor();
   assert.equal(await page.locator('.shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
   reports.push({name,...data});console.log('Conferida',name,JSON.stringify(data));
  }finally{await browser.close();}
 }
 const svg=fs.readFileSync('inst/app/www/percurso-pesquisa-sem-marca.svg','utf8');
 assert.ok(!/<image\b/.test(svg),'Ilustração vetorial');
 for(let i=1;i<=8;i++)assert.ok(svg.includes('id="etapa-'+String(i).padStart(2,'0')+'"'));
 fs.writeFileSync(path.join(destination,'conferencia.json'),JSON.stringify(reports,null,2));
 console.log('OK: apresentação responsiva, figura completa, oito etapas, dois acessos e escolhas preservadas.');
})().catch(e=>{console.error(e);process.exit(1)});


