/* Comparação da sidebar real em zoom nativo, sem alterar o perfil pessoal. */
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {chromium}=require('playwright');
const palettes={
  "atual": {
    "frequencias": "#d6b177",
    "parametricos": "#d89a88",
    "naoparametricos": "#b7c68a",
    "lineares": "#b5ace0",
    "naolineares": "#cd9fbc",
    "temporais": "#86c0ce",
    "multivariada": "#a7b6d6",
    "mapas": "#a8bfa0"
  },
  "proposta": {
    "frequencias": "#dfb676",
    "parametricos": "#e09c88",
    "naoparametricos": "#bdcf88",
    "lineares": "#b7ade6",
    "naolineares": "#d59ec1",
    "temporais": "#85c7d7",
    "multivariada": "#a7b9dd",
    "mapas": "#a9c89f"
  }
};
const destination=path.resolve(__dirname,'../../../outputs/sidebar-refinamento-final');
fs.mkdirSync(destination,{recursive:true});
const reports=[];
(async()=>{
 for(const zoom of [1,.75]){
  const percent=Math.round(100*zoom);
  const profile=fs.mkdtempSync(path.join(destination,'chrome-'+percent+'-'));
  fs.mkdirSync(path.join(profile,'Default'));
  fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1462,998']});
  try{
   const page=browser.pages()[0];
   await page.goto(process.argv[2]||'http://127.0.0.1:4632',{waitUntil:'domcontentloaded',timeout:120000});
   await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:90000});
   await page.evaluate(()=>document.fonts.ready);
   await page.locator('.trilha-marca-logo image').evaluate(async el=>{const img=new Image();img.src=el.getAttribute('href');await img.decode();});
   await page.locator('.trilha-creditos').evaluate(el=>Promise.all(Array.from(el.querySelectorAll('img')).map(img=>img.decode())));
   const client=await browser.newCDPSession(page);
   const snapshots={};
   for(const [variant,palette] of Object.entries(palettes)){
    const css=Object.entries(palette).map(([key,color])=>'#main_navbar .cor-menu-'+key+' { --trilha-icone-cor: '+color+'; }').join('\n');
    await page.evaluate(css=>{
     let style=document.getElementById('trilha-comparacao-cores');
     if(!style){style=document.createElement('style');style.id='trilha-comparacao-cores';document.head.appendChild(style);}
     style.textContent=css;
    },css);
    await page.mouse.move(800,30);
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
    snapshots[variant]=await page.locator('.trilha-sidebar').evaluate(rail=>{
     const rect=el=>el.getBoundingClientRect().toJSON();
     const footer=rail.querySelector('.trilha-creditos');
     const label=footer.querySelector('.trilha-creditos-titulo');
     const images=Array.from(footer.querySelectorAll('img'));
     const group={left:rect(label).left,right:rect(images.at(-1)).right};
     return {brand:rail.querySelector('.trilha-marca').outerHTML,rail:rect(rail),footer:rect(footer),group,
      zoom:devicePixelRatio,overflow:rail.querySelector('.navbar-collapse').scrollWidth-rail.querySelector('.navbar-collapse').clientWidth,
      text:label.textContent,
      baseline:rect(label).top+rect(label).height/2,
      imageCenters:images.map(el=>rect(el).top+rect(el).height/2),
      links:Array.from(rail.querySelectorAll('#main_navbar > li > a')).map(el=>{
       const s=getComputedStyle(el);return {text:el.textContent,box:rect(el),color:s.color,background:s.backgroundColor,font:s.fontSize};
      }),
      icons:Array.from(rail.querySelectorAll('#main_navbar > li > a > i')).map(el=>{
       const s=getComputedStyle(el);return {class:el.className,color:s.color,box:rect(el),shape:el.outerHTML};
      })
     };
    });
    const data=snapshots[variant];
    assert.ok(Math.abs(data.zoom-zoom)<.01,'Zoom nativo.');
    assert.ok(Math.abs((data.group.left+data.group.right)/2-(data.footer.left+data.footer.right)/2)<.6,'Conjunto de créditos centralizado.');
    assert.equal(data.text,'Desenvolvido com:');
    assert.ok(data.overflow<=1,'Sem rolagem horizontal.');
    assert.ok(data.footer.height<=30,'Créditos compactos.');
    for(const center of data.imageCenters)assert.ok(Math.abs(center-data.baseline)<1,'Alinhamento vertical.');
    const size=await page.evaluate(()=>({width:Math.round(document.querySelector('.trilha-sidebar').getBoundingClientRect().width*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));
    const shot=await client.send('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}});
    fs.writeFileSync(path.join(destination,variant+'-'+percent+'.png'),Buffer.from(shot.data,'base64'));
   }
   const {atual,proposta}=snapshots;
   assert.equal(proposta.brand,atual.brand,'Marca e slogan aprovados intactos.');
   assert.deepEqual(proposta.links,atual.links,'Textos, fundos, dimensões e posições intactos.');
   for(let i=0;i<atual.icons.length;i++){
    const before=atual.icons[i],after=proposta.icons[i];
    assert.deepEqual({...before,color:null},{...after,color:null},'Desenhos e tamanhos preservados.');
    if(Object.keys(palettes.proposta).some(key=>before.class.split(' ').includes('cor-menu-'+key)))assert.notEqual(before.color,after.color);
    else assert.equal(before.color,after.color,'Cores fora de Análises preservadas.');
   }
   const selected=await page.locator('.cor-menu-frequencias').evaluate(el=>{
    const item=el.closest('li');item.classList.add('trilha-active-menu');
    const color=getComputedStyle(el).color;item.classList.remove('trilha-active-menu');return color;
   });
   assert.equal(selected,'rgb(242, 247, 251)','Ícone selecionado permanece claro.');
   reports.push({percent,...snapshots,selected});
   console.log('Comparação na mesma escala e créditos centralizados: '+percent+'%.');
  }finally{await browser.close();}
 }
 fs.writeFileSync(path.join(destination,'comparacao.json'),JSON.stringify(reports,null,2));
 fs.writeFileSync(path.join(destination,'comparacao.html'),'<!doctype html><html lang="pt-BR"><meta charset="utf-8"><title>Comparação dos ícones da sidebar</title><style>body{font:14px system-ui;margin:20px;background:#eef3f7}section{display:flex;gap:20px;margin-bottom:24px;align-items:flex-start}figure{margin:0}figcaption{margin-bottom:8px;font-weight:600}img{display:block}</style><section><figure><figcaption>Atual · 100%</figcaption><img src="atual-100.png"></figure><figure><figcaption>Proposta · 100%</figcaption><img src="proposta-100.png"></figure></section><section><figure><figcaption>Atual · 75%</figcaption><img src="atual-75.png"></figure><figure><figcaption>Proposta · 75%</figcaption><img src="proposta-75.png"></figure></section></html>');
})().catch(error=>{console.error(error);process.exitCode=1;});
