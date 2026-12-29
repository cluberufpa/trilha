// Material do autor, subabas locais, 16 exemplos e acessibilidade da Pergunta 1.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {chromium} = require(process.env.TRILHA_PLAYWRIGHT || process.argv[3] || 'playwright');
const assets = path.resolve('inst/app/www/escolha-pergunta1');
const dados = JSON.parse(fs.readFileSync(path.join(assets,'exemplos.json'),'utf8'));
const out = path.resolve('outputs/escolha-pergunta1');
fs.mkdirSync(out,{recursive:true});
const limpo = texto => texto.replaceAll('**','').replace(/\s+/g,' ').trim();
const casos = [[1920,1088,.8],[1920,1080,1],[1366,768,.75],[390,844,1]];
const relatorio = [];
(async()=>{
 for(const [width,height,zoom] of casos){
  const label=`${width}x${height}-${zoom}`;
  const profile=fs.mkdtempSync(path.join(out,'perfil-'));fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{executablePath:'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,
    viewport:width<900?{width,height}:null,args:['--no-proxy-server',`--window-size=${width},${height}`]});
  const p=browser.pages()[0];p.setDefaultTimeout(20000);
  const errors=[];p.on('pageerror',e=>errors.push(e.message));
  try{
   console.log('Conferindo Pergunta 1',label);
   const referencia=path.resolve('tmp/pergunta1-referencia/previa_pergunta1.html');
   if(label==='1366x768-1'&&fs.existsSync(referencia)){
    await p.goto('file:///'+referencia.replaceAll('\\','/'),{waitUntil:'load'});
    await p.screenshot({path:path.join(out,'referencia.png'),fullPage:true});
   }
   await p.goto(process.argv[2]||'http://127.0.0.1:4663',{waitUntil:'domcontentloaded',timeout:90000});
   await p.locator('#conceitos_coleta-abas_inicio.shiny-bound-input').waitFor();
   await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'));
   // No teste de componente móvel, a moldura da prévia não ocupa a tela.
   if(width<900) await p.addStyleTag({content:'body.bslib-page-navbar{padding-left:0!important}.navbar:has(#main_navbar){display:none!important}'});
   await p.getByRole('tab',{name:'Escolha do delineamento',exact:true}).click();
   const guide=p.locator('.escolha-guia');const card=guide.locator('.escolha-pergunta-inicial');
   const estudo=card.locator('.pergunta1-estudo');const tabs=estudo.getByRole('tab');
   await tabs.first().waitFor();
   assert.equal(await card.locator('.pergunta1-unidades').count(),0,'Unidades fora da coluna esquerda');
   assert.equal(await guide.locator('.escolha-caminho .escolha-apoio .pergunta1-unidades').count(),1,'Unidades junto do lembrete acima do mapa');
   assert.equal(await guide.locator('.escolha-caminho-topo, .escolha-caminho-intro').count(),0,'Mapa no topo da abertura');
   const mapa=limpo(await guide.locator('.escolha-caminho').innerHTML());
   assert.equal(await tabs.count(),3);
   assert.equal(await estudo.locator('[role=tabpanel]:visible').count(),1);
   assert.equal(await estudo.locator('[role=tab][aria-selected=true]').innerText(),'O que é condição?');
   assert.equal(await card.locator('.escolha-foco').innerText(),'Quem define as condições que você vai comparar?');
   assert.equal(limpo(await estudo.locator('.pergunta1-abertura').innerText()),limpo('Se você **cria** as condições e **sorteia** quem recebe cada uma, sua pesquisa é um **experimento**. Se as condições **já existiam** e você apenas as registra, é **observacional**. Explore as abas antes de escolher.'));
   let selos=0;
   for(const grupo of ['experimental','observacional']){
    await estudo.locator(`[data-pergunta1-aba=${grupo}]`).click();
    await p.waitForFunction(grupo=>{
     const painel=document.querySelector(`[data-pergunta1-grupo="${grupo}"]`);
     return painel&&!painel.hidden&&!document.documentElement.classList.contains('shiny-busy')&&
      [...document.querySelectorAll('.pergunta1-estudo [data-escolha-opcao]')].every(e=>!e.getClientRects().length);
    },grupo);
    assert.equal(await estudo.locator('.pergunta1-leitura').evaluate(e=>e.scrollTop),0,'Nova subaba começa pelo texto inicial');
    const painel=estudo.locator(`[data-pergunta1-grupo=${grupo}]`);
    assert.equal(await painel.locator('[data-pergunta1-numero]').count(),8);
    assert.equal(await estudo.locator('[data-escolha-opcao]:visible').count(),0,'Escolhas aparecem somente na primeira subaba');
    assert.equal(await painel.locator('[aria-pressed=true]').getAttribute('data-pergunta1-numero'),'1');
    for(const ex of dados[grupo]){
     const botao=painel.getByRole('button',{name:`Exemplo ${ex.numero}: ${ex.titulo}`,exact:true});
     await botao.click();assert.equal(await botao.getAttribute('aria-pressed'),'true');
     assert.equal(await painel.locator('[data-pergunta1-exemplo]:visible').count(),1);
     const exemplo=painel.locator(`[data-pergunta1-exemplo="${ex.numero}"]`);
     assert.equal(await exemplo.locator('h4').innerText(),`${ex.numero}. ${ex.titulo}`);
     assert.equal(limpo(await exemplo.locator('.pergunta1-descricao > p').innerText()),limpo(ex.texto));
     assert.deepEqual((await exemplo.locator('.pergunta1-chave li').allTextContents()).map(limpo),ex.chave.map(c=>limpo(`${c.rotulo}: ${c.texto}`)));
     const ordem=await exemplo.evaluate(e=>({texto:e.querySelector('.pergunta1-descricao').getBoundingClientRect().bottom,figura:e.querySelector('.pergunta1-figura').getBoundingClientRect().top}));
     assert.ok(ordem.texto<=ordem.figura,'Texto e itens explicativos antes da figura');
     assert.equal(await exemplo.locator('.pergunta1-selo').count(),ex.selo?1:0);
     if(ex.selo){assert.equal(await exemplo.locator('.pergunta1-selo').innerText(),ex.selo);selos++;}
     const img=exemplo.getByRole('img',{name:ex.titulo,exact:true});
     await img.evaluate(e=>e.decode());
     assert.equal(await img.getAttribute('src'),`escolha-pergunta1/${ex.svg}`);
     const geometria=await img.evaluate(e=>({natural:e.naturalWidth,ratio:e.clientWidth/e.clientHeight}));
     if(width>=900){
      const encaixe=await exemplo.evaluate(e=>{
       const leitura=e.closest('.pergunta1-leitura');
       return {excesso:leitura.scrollHeight-leitura.clientHeight,figura:e.querySelector('.pergunta1-figura').getBoundingClientRect().bottom,limite:leitura.getBoundingClientRect().bottom};
      });
      assert.ok(encaixe.excesso<=2&&encaixe.figura<=encaixe.limite+1,`${label} ${grupo} ${ex.numero}: figura inteira sem rolagem ${JSON.stringify(encaixe)}`);
     }
     const svgAtual=fs.readFileSync(path.join(assets,ex.svg),'utf8');
     const viewBox=svgAtual.match(/viewBox="([^"]+)"/)[1].split(/\s+/).map(Number);
     assert.ok(geometria.natural>0);assert.ok(Math.abs(geometria.ratio-viewBox[2]/viewBox[3])<.05,'Proporção do enquadramento compacto preservada');
     const origem=path.resolve('tmp/pergunta1-referencia',ex.svg);
     const vetorial=await p.evaluate(({atual,original})=>{
      const parse=texto=>new DOMParser().parseFromString(texto,'image/svg+xml');
      const svg=parse(atual).documentElement;
      const dados=raiz=>[...raiz.querySelectorAll('g')].filter(g=>g.querySelector(':scope > rect[width="26"][height="26"][rx="6"]')&&g.querySelectorAll(':scope > circle').length===5);
      let preservado=true;
      if(original){
       const referencia=parse(original).documentElement;
       dados(referencia).forEach(g=>g.remove());
       preservado=referencia.querySelector(':scope > g').isEqualNode(svg.querySelector(':scope > g'));
      }
      const host=document.createElement('div');host.style.cssText='position:fixed;left:-10000px;top:0';
      const copia=document.importNode(svg,true);host.append(copia);document.body.append(host);
      const b=copia.querySelector(':scope > g').getBBox(),v=copia.viewBox.baseVal;
      const margem=b.y+6-v.y;host.remove();
      return {dados:dados(svg).length,preservado,margem};
     },{atual:svgAtual,original:fs.existsSync(origem)?fs.readFileSync(origem,'utf8'):null});
     assert.equal(vetorial.dados,0,'Sem dados decorativos');
     assert.equal(vetorial.preservado,true,'Cena original preservada, exceto pelos dados removidos');
     assert.ok(vetorial.margem>=3&&vetorial.margem<5.1,'Margem superior compacta sem cortar o desenho');
    }
    await estudo.locator('.pergunta1-leitura').evaluate(e=>{e.scrollTop=0;});
    await p.screenshot({path:path.join(out,`${label}-${grupo}-8.png`),fullPage:width<900});
    await painel.locator('[data-pergunta1-exemplo="8"] .pergunta1-figura').scrollIntoViewIfNeeded();
    await p.screenshot({path:path.join(out,`${label}-${grupo}-8-figura.png`),fullPage:width<900});
   }
   assert.equal(selos,7);
   assert.equal(await guide.locator('.escolha-passos button').count(),0);
   assert.equal(limpo(await guide.locator('.escolha-caminho').innerHTML()),mapa);
   await tabs.first().focus();await p.keyboard.press('ArrowRight');
   assert.equal(await estudo.locator('[role=tab][aria-selected=true]').getAttribute('data-pergunta1-aba'),'experimental');
   assert.equal(await estudo.locator('[data-pergunta1-grupo=experimental] [aria-pressed=true]').getAttribute('data-pergunta1-numero'),'1');
   await p.keyboard.press('End');assert.equal(await tabs.last().getAttribute('aria-selected'),'true');
   await p.keyboard.press('Home');assert.equal(await tabs.first().getAttribute('aria-selected'),'true');
   await estudo.locator('.pergunta1-leitura').evaluate(e=>{e.scrollTop=0;});
   assert.equal(await estudo.locator('[data-escolha-opcao]').count(),2,'Dois controles únicos, sem cópias');
   for(const tipo of ['experimental','observacional']){
    assert.equal(await estudo.locator(`[data-pergunta1-slot=${tipo}] > [data-escolha-opcao=${tipo}]`).count(),1,'Escolha junto da explicação correspondente');
   }
   await p.screenshot({path:path.join(out,`${label}-condicao.png`),fullPage:width<900});
   const geometria=await card.evaluate(e=>({top:e.getBoundingClientRect().top,bottom:e.getBoundingClientRect().bottom,right:e.getBoundingClientRect().right,h:innerHeight,w:innerWidth,
     largura:e.getBoundingClientRect().width, grade:e.parentElement.getBoundingClientRect().width,
     mapa:e.parentElement.querySelector('.escolha-caminho').getBoundingClientRect().toJSON(),
     horizontal:document.documentElement.scrollWidth>innerWidth+2,
     paineis:[...e.querySelectorAll('[role=tabpanel]')].map(n=>({scroll:n.scrollHeight-n.clientHeight}))}));
   assert.equal(geometria.horizontal,false);
   if(width>=900){
    assert.ok(geometria.largura<geometria.grade*.55,'Explicações só na coluna esquerda');
    assert.ok(geometria.mapa.left>=geometria.right,'Mapa só na coluna direita');
    assert.ok(Math.abs(geometria.mapa.top-geometria.top)<2,'Duas colunas alinhadas');
    // Com 12 grupos, o mapa só cabe inteiro na configuração do autor; nas outras, a tela rola numa barra só.
    if(width===1920&&zoom===.8)assert.ok(geometria.bottom<=geometria.h&&geometria.mapa.bottom<=geometria.h,JSON.stringify(geometria));
    const rolagem=await card.evaluate(e=>{
     const leitura=e.querySelector('.pergunta1-leitura');
     const ancestrais=[];for(let p=e.parentElement;p;p=p.parentElement)if(p.scrollHeight>p.clientHeight+2)ancestrais.push(p.className);
     return {leitura:leitura.scrollHeight-leitura.clientHeight,ancestrais};
    });
    assert.ok(rolagem.leitura<=2,'Condição inteira na coluna esquerda, sem rolagem');
    assert.ok(rolagem.ancestrais.length<=1,'No máximo uma barra de rolagem');
   }
   relatorio.push({label,...geometria});
   // Os dois botões mantêm os destinos originais; voltar restaura a pergunta inicial.
   for(const [opcao,destino] of [['experimental','exp_escalas'],['observacional','obs_objetivo']]){
    await guide.locator(`[data-escolha-opcao=${opcao}]`).click();
    await guide.locator(`[data-escolha-no=${destino}]`).first().waitFor();
    if(width>=900){
     const colunas=await guide.locator('.escolha-grade').evaluate(e=>getComputedStyle(e).gridTemplateColumns.split(' ').length);
     assert.equal(colunas,2,'Perguntas seguintes conservam duas colunas');
    }
    await guide.locator('[data-escolha-revisar="1"]').first().click();
    await guide.locator('.pergunta1-estudo').waitFor();
   }
   assert.equal(await p.locator('.shiny-output-error:visible').count(),0);assert.deepEqual(errors,[]);
   console.log('OK Pergunta 1',label);
  }catch(e){await p.screenshot({path:path.join(out,`${label}-falha.png`),fullPage:true});throw e;}finally{await browser.close();}
 }
 fs.writeFileSync(path.join(out,'medidas.json'),JSON.stringify(relatorio,null,2));
 console.log('OK: textos, 16 SVGs compactos sem dados, cenas preservadas, 7 selos, subabas, teclado, mapa e dois destinos.');
})().catch(e=>{console.error(e);process.exitCode=1;});
