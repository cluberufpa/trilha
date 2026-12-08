/* Copia somente títulos e parágrafos visíveis, sem marcas ou HTML. */
(()=>{if(window.trilhaMetodoCopiar)return;window.trilhaMetodoCopiar=true;
 document.addEventListener('click',async event=>{
  const botao=event.target.closest('[data-metodo-copiar]');if(!botao)return;
  const alvo=document.getElementById(botao.dataset.metodoCopiar);if(!alvo)return;
  const secoes=[...alvo.querySelectorAll('.met-secao')];
  const limpo=n=>n.getAttribute('data-metodo-texto')??n.textContent.trim();
  const texto=secoes.length?secoes.map(s=>s.querySelector('h6').textContent.trim()+'\n'+limpo(s.querySelector('.met-secao-texto'))).join('\n\n'):limpo(alvo);
  let copiado=false;
  try{await navigator.clipboard.writeText(texto);copiado=true;}catch{
   const campo=document.createElement('textarea');campo.value=texto;campo.style.cssText='position:fixed;opacity:0';document.body.append(campo);campo.select();copiado=document.execCommand('copy');campo.remove();botao.focus({preventScroll:true});
  }
  const original=botao.textContent;botao.textContent=copiado?'Copiado':'Não foi possível copiar';setTimeout(()=>{if(botao.isConnected)botao.textContent=original},1600);
 });
})();
