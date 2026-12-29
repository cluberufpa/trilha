// Aba Tipo do Transversal comparativo: os quatro tipos, as suas figuras e as explicações.
const assert=require('node:assert/strict'),{abrir}=require('./apoio_transversal.cjs');
const tipos={
 um_fator:['Esquema genérico','Peixes e pools','Mesas de ostras'],
 dois_fatores:['Esquema genérico','Exemplo aplicado','Sedimentos em estuários'],
 sitios_categorias:['Esquema genérico','Fauna associada a algas','Comunidades do entremarés'],
 tempo_fator:[]
};
async function run(zoom,width){
 const t=await abrir('transversal-esquemas',{zoom,width}),{page,root,campo}=t,nome=Math.round(zoom*100)+'-'+width;
 try{
  await t.aba('Definições');await t.escrever('pergunta','Comparar medidas entre grupos observados.');await t.aba('Tipo');
  const grade=root.locator('.obs-inicio-grade');
  // Uma figura à vista, carregada, com descrição e inteira dentro da sua coluna.
  const figura=async rotulo=>{
   const f=grade.locator('img:visible,svg[role=img]:visible');await f.first().waitFor();
   assert.equal(await f.count(),1,rotulo+': uma figura por vez');
   await f.evaluate(async e=>{const i=e.tagName==='IMG'?e:Object.assign(new Image(),{src:e.querySelector('image').getAttribute('href')});await i.decode();});
   const d=await f.evaluate(e=>{const r=e.getBoundingClientRect(),c=e.closest('.obs-inicio-grade > *').getBoundingClientRect();
    return {alt:e.getAttribute('alt')||e.getAttribute('aria-label')||'',largura:r.width,dentro:r.left>=c.left-1&&r.right<=c.right+1&&r.bottom<=c.bottom+1};});
   assert.ok(d.alt.length>40,rotulo+': figura descrita');assert.ok(d.largura>200,rotulo+': figura legível');assert.ok(d.dentro,rotulo+': figura inteira na coluna');
  };
  const opcoes=await campo('tipo_transversal').locator('option').evaluateAll(xs=>xs.map(x=>x.value));
  assert.deepEqual(opcoes,Object.keys(tipos));
  const textos=new Set();
  for(const [tipo,figuras] of Object.entries(tipos)){
   await campo('tipo_transversal').selectOption(tipo);await t.livre();
   const abas=grade.locator('ul.nav >li >a:visible');
   assert.deepEqual((await abas.allTextContents()).map(x=>x.trim()),figuras,tipo+': exemplos');
   for(let i=0;i<Math.max(1,figuras.length);i++){if(figuras.length){await abas.nth(i).click();await t.livre();}await figura(tipo+' '+(figuras[i]||''));}
   const leitura=await grade.locator(':scope > *').nth(1).innerText();
   assert.ok(leitura.length>200&&/UA|unidade/i.test(leitura),tipo+': explicação ao lado');textos.add(leitura);
   await t.inteira(tipo+'-'+nome);
  }
  assert.equal(textos.size,4,'Cada tipo com a sua explicação');
  await campo('tipo_transversal').selectOption('um_fator');await t.livre();await t.aba('Definições');
  assert.equal(await campo('pergunta').inputValue(),'Comparar medidas entre grupos observados.','Trocar o tipo guarda a pergunta');
  assert.deepEqual(t.erros,[]);console.log('OK: quatro tipos e as suas figuras, '+nome);
 }catch(e){await page.screenshot({path:t.out+'/falha-'+nome+'.png',fullPage:true});throw e;}finally{await t.browser.close();}
}
(async()=>{for(const c of [[1,1606],[.75,1462],[1,1000],[1,740]])await run(...c);})().catch(e=>{console.error(e);process.exitCode=1;});
