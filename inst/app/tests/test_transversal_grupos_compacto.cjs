// Definições do Transversal comparativo: grupos, quantidades, respostas, contas e valores guardados.
const assert=require('node:assert/strict'),{abrir}=require('./apoio_transversal.cjs');
async function run(zoom,width){
 const t=await abrir('transversal-grupos',{zoom,width}),{page,root,campo}=t,nome=Math.round(zoom*100)+'-'+width;
 const G='Grupos e Quantidades',P='Plano de Coletas e Medições';
 const figura=()=>root.locator('.tab-pane.active :is(.shiny-html-output svg[role=img],.shiny-html-output img,.shiny-plot-output img):visible').first().waitFor();
 const linhas=async()=>root.locator('.obs-amostra-tabela tbody tr:visible').count();
 try{
  await t.aba('Definições');await t.sub(G);
  // Um fator: doze grupos, com a última linha editável.
  const nomes=Array.from({length:12},(_,i)=>'Local de coleta '+(i+1)).join(', ');
  await t.escrever('fator_niveis',nomes);await campo('uas_grupo_12').waitFor();assert.equal(await linhas(),12);
  await t.escrever('uas_grupo_12',17);await t.inteira('doze-grupos-'+nome);
  await t.escrever('fator_nome','habitat');await t.escrever('fator_niveis','Lagoa Azul, Lagoa Verde');
  await page.waitForFunction(()=>[...document.querySelectorAll('.obs-transversal .obs-amostra-tabela tbody tr')].filter(e=>e.getClientRects().length).length===2);
  await t.escrever('uas_grupo_1',3);await t.escrever('uas_grupo_2',7);
  // Amostra composta: o número de itens por UA só aparece no pool e fica guardado.
  await campo('amostras_compostas').check();await campo('composicao_ua').selectOption('pool');await t.livre();
  await campo('pool_grupo_2').waitFor();await t.escrever('pool_grupo_2',4);
  await campo('amostras_compostas').uncheck();await t.livre();assert.equal(await campo('pool_grupo_2').isVisible(),false);
  await campo('amostras_compostas').check();await t.livre();assert.equal(await campo('pool_grupo_2').inputValue(),'4');
  await campo('protocolo_pool').evaluate(e=>{e.closest('details').open=true;});
  await t.escrever('protocolo_pool','Cada item contribuirá com 50 mL.');
  assert.ok((await campo('alerta_pool_diagnostico').innerText()).includes('10 UAs'),'O pool não aumenta o número de UAs');
  await t.inteira('pool-'+nome);
  // Respostas: nomes e unidades chegam à ficha.
  await t.sub(P);await t.escrever('var_nome_1','temperatura');await t.escrever('var_unidade_1','°C');await t.inteira('plano-'+nome);
  await campo('repeticoes_bancada').check();await t.livre();
  await t.aba('Desenho');await figura();
  assert.ok((await campo('esquema_transversal_ui').innerText()+await campo('esquema_transversal_ui').locator('svg').first().textContent()).includes('Lagoa Verde'),'O desenho acompanha os grupos');
  await t.inteira('desenho-'+nome);
  await t.aba('Tabelas de coleta');
  const tabela=root.locator('table:visible').first();await tabela.waitFor();
  assert.ok((await root.innerText()).includes('temperatura'),'A resposta chega à ficha');await t.inteira('tabela-'+nome);
  await t.aba('Metodologia');const metodo=await root.innerText();
  for(const trecho of ['50 mL','temperatura','Lagoa Azul'])assert.ok(metodo.includes(trecho),'Metodologia: '+trecho);
  await t.inteira('metodologia-'+nome);
  await t.aba('Resumo');const resumo=await root.innerText();
  assert.ok(/\b10\b/.test(resumo),'3 + 7 = 10 UAs');await t.inteira('resumo-'+nome);
  if(zoom===1&&width>1500)for(const [id,ext] of [['baixar_planilha','xlsx'],['baixar_relatorio','docx']]){
   const espera=page.waitForEvent('download');await campo(id).click();const d=await espera;
   assert.equal(await d.failure(),null);await d.saveAs(t.out+'/'+id+'.'+ext);
  }
  // Os outros tipos: quatro combinações; duas categorias e os três sítios da primeira.
  for(const [tipo,n] of [['dois_fatores',4],['sitios_categorias',5],['tempo_fator',null]]){
   await t.aba('Tipo');await campo('tipo_transversal').selectOption(tipo);await t.livre();await t.aba('Definições');await t.sub(G);
   if(tipo==='dois_fatores')await t.escrever('fator2_niveis','Fêmea, Macho');
   if(n)await page.waitForFunction(n=>[...document.querySelectorAll('.obs-transversal .obs-amostra-tabela tbody tr')].filter(e=>e.getClientRects().length).length===n,n);
   await t.inteira(tipo+'-definicoes-'+nome);await t.sub(P);await t.inteira(tipo+'-plano-'+nome);
   if(tipo==='tempo_fator'){await t.sub(G);await campo('unidades_tempo').evaluate(e=>e.selectize.setValue('novas'));await t.livre();}
   await t.aba('Desenho');await figura();await t.inteira(tipo+'-desenho-'+nome);
  }
  await t.aba('Tipo');await campo('tipo_transversal').selectOption('um_fator');await t.livre();await t.aba('Definições');await t.sub(G);
  for(const [id,v] of [['fator_nome','habitat'],['uas_grupo_1','3'],['uas_grupo_2','7'],['pool_grupo_2','4']])assert.equal(await campo(id).inputValue(),v,id+' guardado');
  await t.sub(P);assert.equal(await campo('var_nome_1').inputValue(),'temperatura');
  assert.deepEqual(t.erros,[]);console.log('OK: grupos, quantidades, respostas e valores guardados, '+nome);
 }catch(e){await page.screenshot({path:t.out+'/falha-'+nome+'.png',fullPage:true});throw e;}finally{await t.browser.close();}
}
(async()=>{for(const c of [[1,1606],[.75,1462],[1,1000]])await run(...c);})().catch(e=>{console.error(e);process.exitCode=1;});
