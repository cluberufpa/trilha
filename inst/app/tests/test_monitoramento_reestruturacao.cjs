// Com o app aberto: TRILHA_TEST_URL e TRILHA_TEST_ISOLADO opcionais.
const {chromium}=require('playwright');
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),assert=require('node:assert/strict');
(async()=>{
 const destino=path.resolve(__dirname,'../../../outputs/monitoramento-reestruturacao');fs.mkdirSync(destino,{recursive:true});
 for(const zoom of [1,.75]){
  const profile=fs.mkdtempSync(path.join(os.tmpdir(),'mon-plano-'));fs.mkdirSync(profile+'/Default');
  fs.writeFileSync(profile+'/Default/Preferences',JSON.stringify({partition:{default_zoom_level:{x:Math.log(zoom)/Math.log(1.2)}}}));
  const browser=await chromium.launchPersistentContext(profile,{channel:'chrome',headless:true,viewport:null,args:['--window-size=1595,898']});
  try{
   const p=browser.pages()[0];p.setDefaultTimeout(90000);
   await p.goto(process.env.TRILHA_TEST_URL||'http://127.0.0.1:4639');
   if(!process.env.TRILHA_TEST_ISOLADO){await p.locator('#main_navbar.shiny-bound-input').waitFor();await p.locator('#main_navbar >li.dropdown >a').filter({hasText:'Planejando sua pesquisa'}).click();await p.locator('.trilha-flyout-item').filter({hasText:'Monitoramento'}).click();}
   const root=p.locator('[data-obs-delineamento="monitoramento"]');await root.waitFor();
   const tab=async(name)=>{await root.locator('a[role=tab]:visible').filter({hasText:new RegExp('^\\s*'+name+'\\s*$')}).last().click();await p.waitForTimeout(400);};
   await tab('Definições');await tab('Sistema e pontos');
   const ns=(suffix)=>root.locator('[id$="-'+suffix+'"]');
   for(const estrutura of ['unica','paralelas'])for(const cov of [false,true]){
    await tab('Sistema e pontos');await root.locator('[id$=estrutura_espacial] input[value='+estrutura+']').check();
    await ns('local_1').fill('Ponto A');if(estrutura==='paralelas')await ns('local_2').fill('Ponto B');
    await tab('Plano de Coletas e Medições');await ns('tem_covariaveis').setChecked(cov);
    if(cov)await ns('covariaveis').fill('chuva | mm | estação | campanha | mensal regional | sem defasagem');
    for(const tipo of ['campo','tecnica']){await ns('tipo_observacao').evaluate((e,v)=>e.selectize.setValue(v),tipo);await p.waitForTimeout(250);assert.equal(await root.locator('.shiny-output-error:visible').count(),0);}
    await tab('Calendário de campanhas');await ns('janela_dias').fill('3');
    await p.screenshot({path:path.join(destino,'calendario-'+estrutura+'-'+cov+'-'+zoom+'.png'),fullPage:true});
    await tab('Esboço do desenho');await root.locator('[id$=ui_desenho] svg').waitFor();
    await tab('Tabelas de coleta');await root.locator('[id$=tabela] table').first().waitFor();
    assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
    await tab('Metodologia');await tab('Modelos e cuidados');await tab('Metodologia');
    await tab('Resumo');assert.equal(await root.locator('.shiny-output-error:visible').count(),0);
    await p.screenshot({path:path.join(destino,'resumo-'+estrutura+'-'+cov+'-'+zoom+'.png'),fullPage:true});
    await tab('Definições');
   }
   await tab('Tipos');
   for(const tipo of ['unica','paralelas','covariavel']){await ns('tipo_monitoramento').selectOption(tipo);for(const figura of ['geral','exemplo']){await root.locator('[id$=figura_monitoramento] input[value='+figura+']').check();await p.waitForFunction(()=>{const i=document.querySelector('[id$=monitoramento_figura] img');return i?.complete&&i.naturalWidth>0;});}}
  }finally{await browser.close();}
 }
 console.log('OK: quatro combinações, navegação, figuras e 75%/100%');
})().catch(e=>{console.error(e);process.exitCode=1;});
