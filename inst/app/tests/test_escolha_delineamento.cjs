// Conferência funcional e de altura em Chrome, com zoom nativo de 75%/100%.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {chromium} = require(process.env.TRILHA_PLAYWRIGHT || process.argv[3] || 'playwright');
const out = path.resolve('outputs/escolha-delineamento');
fs.mkdirSync(out, {recursive:true});
const paths = [
 ['observacional','impacto'], ['observacional','gradiente'],
 ['observacional','grupos','mesmas'], ['observacional','grupos','novas'],
 ['observacional','tempo','trajetorias'], ['observacional','tempo','serie'], ['observacional','tempo','novas'],
 ['experimental','duas'], ['experimental','uma','um','um'], ['experimental','uma','um','dois'], ['experimental','uma','dois'],
 ['experimental','uma','nenhum','um'], ['experimental','uma','nenhum','dois','comparar'], ['experimental','uma','nenhum','dois','melhor']
];
const expected = ['Estudos de impacto','Estudo de gradiente','Longitudinal comparativo','Transversal comparativo','Longitudinal comparativo','Monitoramento · séries temporais','Transversal comparativo','Parcelas subdivididas','DBC · blocos casualizados','Fatorial em DBC','DQL · quadrado latino','DIC · inteiramente casualizado','Fatorial em DIC','Superfície de resposta · fatorial 3 × 3'];
const report=[];
const cases=process.argv[4] ? JSON.parse(process.argv[4]) : [[1606,900,1],[1366,768,1],[1280,720,1],[1366,768,.75]];
(async()=>{
 for(const [width,height,zoom] of cases) {
  const label=width+'x'+height+'-'+zoom; console.log('Conferindo',label);
  const profile=fs.mkdtempSync(path.join(out,'perfil-'));
  fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,viewport:null,args:['--no-proxy-server','--window-size='+width+','+height]});
  const p=browser.pages()[0]; p.setDefaultTimeout(20000); const errors=[]; p.on('pageerror',e=>errors.push(e.message));
  try {
   await p.goto(process.argv[2]||'http://127.0.0.1:4649',{waitUntil:'domcontentloaded',timeout:90000});
   await p.locator('#conceitos_coleta-abas_inicio.shiny-bound-input').waitFor({timeout:90000});
   await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:90000});
   await p.getByRole('tab',{name:'Escolha do delineamento',exact:true}).click();
   const guide=p.locator('.escolha-guia');
   async function settle(){ await p.waitForFunction(()=>!document.querySelector('.escolha-painel.recalculating'),null,{timeout:90000}); }
   async function geometry(name){
    await settle();
    const data=await guide.evaluate(e=>{
     const primeira=e.querySelector('.escolha-pergunta-inicial');
     const nodes=[...e.querySelectorAll('button,p,h2,h3,h4,.escolha-mapa-no,.escolha-mapa-categoria,.escolha-mapa-raiz,.escolha-mapa-numero')].filter(n=>n.getClientRects().length&&!n.closest('.pergunta1-leitura'));
     let ancestor=e; const scroll=[]; while(ancestor){if(ancestor.scrollHeight>ancestor.clientHeight+2)scroll.push({cls:ancestor.className,overflow:ancestor.scrollHeight-ancestor.clientHeight});ancestor=ancestor.parentElement;}
     return {w:innerWidth,h:innerHeight,zoom:devicePixelRatio,bottom:e.getBoundingClientRect().bottom,
      outside:nodes.filter(n=>n.getBoundingClientRect().right>innerWidth+1).map(n=>n.textContent),scroll,primeira:!!primeira};
    });
    assert.deepEqual(data.outside,[],name+': nada passa da largura da janela');
    // Com 12 grupos, o mapa pode passar da altura: a tela rola, mas numa barra só.
    assert.ok(data.scroll.length<=1,name+': mais de uma barra de rolagem '+JSON.stringify(data.scroll));
    report.push({label,name,...data});
   }
   await geometry('inicio');
   assert.equal(await guide.locator('.pergunta1-abas [role=tab]').count(),3);
   assert.ok((await guide.locator('.pergunta1-abertura').innerText()).includes('Explore as abas antes de escolher.'));
   assert.equal(await guide.locator('.escolha-mapa-no').count(),12);
   assert.equal(await guide.locator('[data-mapa-ramo=observacional] .escolha-mapa-no').count(),5);
   assert.equal(await guide.locator('[data-mapa-ramo=experimental] .escolha-mapa-no').count(),7);
   assert.deepEqual(await guide.locator('[data-mapa-ramo=observacional] .escolha-mapa-numero').allTextContents(),['4','3','4','4','3']);
   assert.deepEqual(await guide.locator('[data-mapa-ramo=experimental] .escolha-mapa-numero').allTextContents(),['—','—','—','—','—','—','—']);
   await p.screenshot({path:path.join(out,label+'-mapa-inicial.png')});
   // Abertura direta também funciona com teclado e conserva o percurso.
   const direct=guide.getByRole('button',{name:'Abrir Transversal comparativo',exact:true});
   await direct.focus(); await p.keyboard.press('Enter');
   await p.waitForFunction(()=>document.querySelector('#main_navbar a.active[data-value="Transversal comparativo"]'),null,{timeout:90000});
   await p.locator('#main_navbar > li.dropdown > a').filter({hasText:'Planejando sua pesquisa'}).click();
   await p.locator('.trilha-flyout-item').filter({hasText:'Conceitos antes da coleta'}).click();
   await guide.locator('[data-escolha-no=inicio]').first().waitFor();
   assert.equal(await guide.locator('.escolha-passos button').count(),0);
   for(let i=0;i<paths.length;i++){
    await guide.locator('[data-escolha-acao=reiniciar]').click();
    await p.waitForFunction(()=>document.querySelector('[data-escolha-no=inicio]'));
    for(const option of paths[i]){
     const button=guide.locator('[data-escolha-opcao="'+option+'"]');
     const old=await button.getAttribute('data-escolha-no');
     await button.click();
     await p.waitForFunction(no=>!document.querySelector('[data-escolha-no="'+no+'"]'),old);
     await geometry('caminho-'+i+'-'+option);
    }
    assert.equal(await guide.locator('.escolha-foco').innerText(),expected[i]);
    if([0,2,5,12].includes(i)) await p.screenshot({path:path.join(out,label+'-resultado-'+i+'.png')});
   }
   // Revisar o primeiro ramo descarta todas as decisões posteriores.
   await guide.locator('[data-escolha-revisar="1"]').first().click();
   await p.waitForFunction(()=>document.querySelector('[data-escolha-no=inicio]'));
   assert.equal(await guide.locator('.escolha-passos button').count(),0);
   await guide.locator('[data-escolha-opcao=observacional]').click();
   await p.waitForFunction(()=>document.querySelector('[data-escolha-no=obs_objetivo]'));
   await p.getByRole('tab',{name:'Apresentação',exact:true}).click();
   await p.getByRole('tab',{name:'Escolha do delineamento',exact:true}).click();
   assert.equal(await guide.locator('.escolha-passos button').count(),1);
   await geometry('estado-preservado');
   assert.equal(await guide.locator('[data-mapa-ramo=experimental]').count(),0);
   assert.equal(await guide.locator('.escolha-mapa-no').count(),5);
   await p.screenshot({path:path.join(out,label+'-observacional.png')});
   await p.locator('#trilha-toggle-sidebar').click();
   await geometry('sidebar-recolhida');
   await guide.locator('[data-escolha-opcao=gradiente]').click();
   await guide.locator('[data-escolha-acao=abrir]').waitFor();
   await guide.locator('[data-escolha-acao=abrir]').click();
   await p.locator('.obs-estudio:visible').getByRole('tab',{name:/Tipo$/}).waitFor({timeout:60000});
   assert.equal(await p.locator('#main_navbar a.active[data-value="Estudo de gradiente"]').count(),1);
   await p.locator('.obs-estudio:visible').getByRole('tab',{name:/Conceitos de apoio$/}).click();
   await p.getByRole('tab',{name:'Identifique a unidade experimental ou amostral',exact:true}).click();
   assert.ok((await p.locator('.planejamento-apoio:visible').innerText()).includes('pseudorrepetição'));
   assert.equal(await p.locator('.shiny-output-error:visible').count(),0);
   assert.deepEqual(errors,[]); console.log('OK',label);
  }catch(e){await p.screenshot({path:path.join(out,label+'-falha.png')});throw e;}
  finally {await browser.close();}
 }
 fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(report,null,2));
 console.log('OK: 12 percursos, revisão, navegação, apoio, estado, sidebar, 3 resoluções e zoom 75%/100%.');
})().catch(e=>{console.error(e);process.exitCode=1;});
