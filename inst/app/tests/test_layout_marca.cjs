/* Cabeçalho real da aplicação em zoom nativo do Chrome, sem perfil pessoal. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {chromium} = require('playwright');
const destination = path.resolve(__dirname, '../../../outputs/sidebar-marca');
fs.mkdirSync(destination, {recursive:true});
const reports = [];
(async () => {
  for (const zoom of [1,.75]) {
    const percent = Math.round(100*zoom);
    const profile = fs.mkdtempSync(path.join(destination,'chrome-'+percent+'-'));
    fs.mkdirSync(path.join(profile,'Default'));
    fs.writeFileSync(path.join(profile,'Default','Preferences'),JSON.stringify({
      partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}
    }));
    const browser = await chromium.launchPersistentContext(profile,{
      channel:'chrome',headless:true,viewport:null,args:['--window-size=1462,998']
    });
    try {
      const page = browser.pages()[0];
      await page.goto(process.argv[2] || 'http://127.0.0.1:4632',{
        waitUntil:'domcontentloaded',timeout:120000
      });
      await page.locator('#main_navbar.shiny-bound-input').waitFor({timeout:90000});
      await page.evaluate(() => document.fonts.ready);
      await page.locator('.trilha-marca-logo image').evaluate(async element => {
        const image = new Image(); image.src = element.getAttribute('href'); await image.decode();
      });
      await page.locator('.trilha-creditos').evaluate(element=>Promise.all(
        Array.from(element.querySelectorAll('img')).map(image=>image.decode())
      ));
      const data = await page.evaluate(() => {
        const rail = document.querySelector('.trilha-sidebar');
        const logo = rail.querySelector('.trilha-marca-logo');
        const slogan = rail.querySelector('.trilha-marca-slogan');
        const divider = rail.querySelector('.trilha-marca-divisor');
        const section = rail.querySelectorAll('.trilha-menu-section')[1];
        const rect = element => element.getBoundingClientRect().toJSON();
        const scroll = rail.querySelector('.navbar-collapse');
        return {zoom:devicePixelRatio,rail:rect(rail),railBorderRight:parseFloat(getComputedStyle(rail).borderRightWidth),logo:rect(logo),slogan:rect(slogan),
          divider:rect(divider),section:rect(section),
          sloganText:slogan.textContent.replace(/\s+/g,' ').trim(),
          sloganLength:slogan.querySelector('textPath').getComputedTextLength(),
          pathLength:rail.querySelector('#trilha-slogan-caminho').getTotalLength(),
          startOffset:parseFloat(slogan.querySelector('textPath').getAttribute('startOffset')),
          firstLetterX:slogan.getStartPositionOfChar(0).x,
          renderedFont:parseFloat(getComputedStyle(slogan).fontSize)*rect(logo).width/1726,
          dividerColor:getComputedStyle(divider).borderTopColor,
          sectionColor:getComputedStyle(section).borderTopColor,
          logoBackground:getComputedStyle(logo).backgroundColor,
          overflow:scroll.scrollWidth-scroll.clientWidth,
          source:logo.querySelector('image').getAttribute('href'),aspect:1726/670,
          filter:getComputedStyle(logo).filter,blend:getComputedStyle(logo).mixBlendMode,
          footer:rect(rail.querySelector('.trilha-creditos')),
          creditText:rail.querySelector('.trilha-creditos-titulo').textContent,
          creditLabel:rect(rail.querySelector('.trilha-creditos-titulo')),
          support:Array.from(rail.querySelectorAll('.trilha-apoio > a')).map(rect),
          credits:Array.from(rail.querySelectorAll('.trilha-credito img')).map(image=>({
            height:rect(image).height,filter:getComputedStyle(image).filter,
            width:rect(image).width,aspect:image.naturalWidth/image.naturalHeight
          }))};
      });
      assert.ok(Math.abs(data.zoom-zoom)<.01,'Zoom nativo solicitado.');
      assert.ok(Math.abs(data.rail.width-300)<1,'Largura da sidebar preservada.');
      assert.equal(data.source,'logo_trilha_sidebar_transparente.webp');
      assert.ok(Math.abs(data.logo.width/data.logo.height-data.aspect)<.01,'Proporções preservadas.');
      assert.ok(Math.abs(data.logo.width/((data.rail.width-16)-8)-.819)<.005,'Composição anterior reduzida em mais 10%.');
      assert.ok(Math.abs((data.logo.left-data.rail.left)-(data.rail.right-data.logo.right-data.railBorderRight))<.1,'Margens laterais equilibradas, considerando a borda da sidebar.');
      assert.ok(data.logo.top-data.rail.top>=25 && data.logo.top-data.rail.top<=27,'Respiro superior de 26 px.');
      assert.ok(data.divider.bottom-data.rail.top<=125,'Cabeçalho compacto, sem empurrar os menus.');
      assert.equal(data.filter,'none'); assert.equal(data.blend,'normal','Transparência sem mistura de cores.');
      assert.equal(data.logoBackground,'rgba(0, 0, 0, 0)','Sem cartão claro.');
      assert.equal(data.sloganText,'Da pesquisa ao relatório, uma só trilha em R.');
      assert.ok(data.sloganLength+data.startOffset<data.pathLength-4,'Frase completa após o novo recuo.');
      assert.ok(data.firstLetterX>=275,'Início afastado do ponto âmbar.');
      assert.ok(data.renderedFont>=10,'Texto curvo conserva tamanho legível após a redução proporcional.');
      assert.ok(data.slogan.left>=0 && data.slogan.right<data.rail.right,'Slogan sem cortes.');
      assert.ok(data.slogan.bottom<=data.logo.bottom,'Texto curvo sem corte inferior.');
      assert.equal(await page.locator('.trilha-marca-slogan').count(),1,'Sem repetição horizontal.');
      assert.equal(await page.getByRole('tab',{name:'Sobre a Trilha',exact:true}).count(),1,'Um único acesso a Sobre.');
      assert.equal(data.support.length,2,'Ajuda e Sobre juntos.');
      assert.ok(Math.abs(data.support[0].top-data.support[1].top)<1,'Ajuda e Sobre na mesma linha.');
      assert.ok(data.support[1].left>=data.support[0].right,'Links de apoio sem sobreposição.');
      assert.equal(await page.locator('#main_navbar > li > a .fa-circle-question').count(),1,'Ajuda com círculo de interrogação.');
      assert.equal(data.dividerColor,data.sectionColor,'Mesmo cinza das divisórias.');
      assert.ok(Math.abs(data.divider.left-data.section.left)<1,'Mesma margem esquerda.');
      assert.ok(Math.abs(data.divider.right-data.section.right)<1,'Mesma margem direita.');
      assert.ok(data.overflow<=1,'Sem rolagem horizontal.');
      assert.equal(data.credits.length,2);
      for (const credit of data.credits) {
        assert.ok(credit.height>=20 && credit.height<=22,'Altura compacta dos créditos.');
        assert.ok(Math.abs(credit.width/credit.height-credit.aspect)<.01,'Proporções dos créditos.');
        assert.equal(credit.filter,'none','Cores originais dos créditos.');
      }
      assert.equal(data.creditText,'Desenvolvido com:');
      assert.ok(data.footer.height<=30,'Rodapé compacto em uma linha.');
      const aligned = await page.locator('.trilha-creditos-tecnologias').evaluate(element=>{
        const items=[element.querySelector('.trilha-creditos-titulo'),...element.querySelectorAll('img')];
        return items.map(item=>{const b=item.getBoundingClientRect();return {left:b.left,right:b.right,center:b.top+b.height/2};});
      });
      for(let i=1;i<aligned.length;i++) {
        assert.ok(Math.abs(aligned[i].center-aligned[0].center)<1,'Texto e logos alinhados.');
        assert.ok(aligned[i].left-aligned[i-1].right<=7,'Espaços pequenos e uniformes.');
      }
      assert.ok(aligned.at(-1).right<data.footer.right,'Créditos sem cortes.');
      assert.ok(Math.abs((aligned[0].left+aligned.at(-1).right)/2-(data.footer.left+data.footer.right)/2)<1,'Conjunto completo centralizado.');
      assert.ok(data.rail.bottom-data.footer.bottom<=30,'Rodapé próximo à base: '+(data.rail.bottom-data.footer.bottom));
      for (const name of ['R','Shiny']) {
        const credit = page.getByRole('img',{name,exact:true});
        await credit.hover(); await credit.getByRole('tooltip').waitFor({state:'visible'});
        await credit.focus();
        assert.equal(await credit.evaluate(element=>document.activeElement===element),true,'Crédito acessível pelo teclado.');
        await page.keyboard.press('Tab');
      }
      const client = await browser.newCDPSession(page);
      async function capture(name) {
        await page.mouse.move(800,30);
        const size = await page.evaluate(()=>({width:Math.round(innerWidth*devicePixelRatio),height:Math.round(innerHeight*devicePixelRatio)}));
        const capture = await client.send('Page.captureScreenshot',{
          format:'png',fromSurface:true,captureBeyondViewport:false,clip:{x:0,y:0,...size,scale:1}
        });
        fs.writeFileSync(path.join(destination,name+'-'+percent+'.png'),Buffer.from(capture.data,'base64'));
      }
      await capture('cabecalho');
      await page.locator('#main_navbar > li > a').filter({hasText:'Planejando sua pesquisa'}).click();
      await page.locator('.trilha-flyout').waitFor({state:'visible'});
      await page.keyboard.press('Escape');
      await page.locator('.trilha-flyout').waitFor({state:'hidden'});
      // Janela baixa: o cabeçalho não impede alcançar o último menu.
      const {windowId} = await client.send('Browser.getWindowForTarget');
      await client.send('Browser.setWindowBounds',{windowId,bounds:{width:1046,height:578}});
      const about = page.locator('.trilha-apoio .trilha-sobre-link');
      await about.scrollIntoViewIfNeeded();
      await about.click();
      await page.locator('.trilha-apoio .trilha-sobre-link.active').waitFor();
      await page.getByText('O que é a Trilha',{exact:false}).first().waitFor({state:'visible'});
      await page.waitForFunction(()=>{
        const link=document.querySelector('.trilha-sobre-link');
        return Shiny.shinyapp.$inputValues.main_navbar===link.getAttribute('data-value');
      });
      const bottom = await about.evaluate(element=>({row:element.getBoundingClientRect().toJSON(),height:innerHeight}));
      assert.ok(bottom.row.bottom<=bottom.height && bottom.row.top>=0,'Sobre acessível em janela baixa.');
      const footer = page.locator('.trilha-creditos');
      await footer.scrollIntoViewIfNeeded();
      const foot = await footer.evaluate(element=>({rect:element.getBoundingClientRect().toJSON(),height:innerHeight}));
      assert.ok(foot.rect.bottom<=foot.height && foot.rect.top>=0,'Créditos alcançáveis pela rolagem.');
      await capture('creditos-janela-baixa');
      await page.locator('#trilha-toggle-sidebar').click();
      await page.locator('.trilha-sidebar').waitFor({state:'hidden'});
      assert.equal(await footer.isVisible(),false,'Créditos recolhem junto à sidebar.');
      assert.equal(await page.locator('body').evaluate(element=>getComputedStyle(element).paddingLeft),'0px');
      await capture('sidebar-recolhida');
      await page.locator('#trilha-toggle-sidebar').click();
      await page.locator('.trilha-sidebar').waitFor({state:'visible'});
      reports.push({...data,percent,about:bottom});
      console.log('Cabeçalho e navegação conferidos: '+percent+'%.');
    } finally { await browser.close(); }
  }
  fs.writeFileSync(path.join(destination,'medidas.json'),JSON.stringify(reports,null,2));
})().catch(error=>{console.error(error);process.exitCode=1;});
