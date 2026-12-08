/* Limites dos painéis de Definições. Campos excedentes ficam visíveis abaixo,
   conservando os próprios nós e os bindings Shiny; nenhuma cópia de input. */
(() => {
  if (window.trilhaDefinicoesUniformes) return;
  window.trilhaDefinicoesUniformes = true;
  const estados = new WeakMap();
  let proximoId = 0, agendado = false;
  const observer = new MutationObserver(agendar);
  const resize = new ResizeObserver(agendar);
  const raiz = () => document.querySelector('.obs-transversal');
  function observar() {
    const root = raiz();
    if (root) observer.observe(root, {subtree:true,childList:true,characterData:true,attributes:true,attributeFilter:['style']});
  }
  function agendar() {
    if (agendado) return;
    agendado = true;
    requestAnimationFrame(() => { agendado = false; ajustar(); });
  }
  function ajudas(root) {
    root.querySelectorAll('.obs-def-zona details.obs-ajuda').forEach(details => {
      const summary = details.querySelector(':scope > summary');
      const content = details.querySelector(':scope > .obs-ajuda-conteudo');
      if (!summary || !content) return;
      const wrapper = document.createElement('div'); wrapper.className = 'obs-def-ajuda';
      const button = document.createElement('button'); button.type = 'button';
      button.className = 'obs-def-ajuda-abrir'; button.textContent = summary.textContent;
      button.setAttribute('aria-label',summary.textContent);
      const dialog = document.createElement('dialog'); dialog.className = 'obs-def-dialogo';
      dialog.id = 'obs-def-dialogo-' + (++proximoId);
      button.setAttribute('aria-haspopup','dialog'); button.setAttribute('aria-controls',dialog.id);
      const header = document.createElement('div'); header.className = 'obs-def-dialogo-topo';
      const title = document.createElement('h4'); title.id = dialog.id + '-titulo'; title.textContent = summary.textContent;
      dialog.setAttribute('aria-labelledby',title.id);
      const close = document.createElement('button'); close.type = 'button'; close.className = 'btn btn-outline-secondary btn-sm'; close.textContent = 'Fechar';
      close.addEventListener('click',()=>dialog.close());
      header.append(title,close); content.classList.add('obs-def-dialogo-corpo'); dialog.append(header,content);
      wrapper.append(button,dialog); details.replaceWith(wrapper);
      button.addEventListener('click',()=>{dialog.showModal();window.dispatchEvent(new Event('resize'));});
      dialog.addEventListener('close',()=>{button.focus({preventScroll:true});agendar();});
    });
  }
  function estado(panel) {
    if (estados.has(panel)) return estados.get(panel);
    const body = panel.querySelector(':scope > .obs-def-corpo');
    const blocks = Array.from(body.children).map(node=>{
      const slot = document.createComment('posição do conteúdo'); body.insertBefore(slot,node); return {node,slot};
    });
    const continuation = document.createElement('section');
    continuation.className = 'obs-def-continuacao'; continuation.id = 'obs-def-continuacao-' + (++proximoId); continuation.tabIndex = -1; continuation.hidden = true;
    const heading = document.createElement('h4');
    heading.textContent = panel.querySelector(':scope > h4').textContent + ' · campos complementares'; continuation.append(heading);
    panel.closest('.obs-def-zona').querySelector('.obs-def-complementos').append(continuation);
    const link = panel.querySelector(':scope > .obs-def-continuar'); link.href = '#' + continuation.id;
    link.addEventListener('click',event=>{event.preventDefault();continuation.scrollIntoView({block:'start'});continuation.focus({preventScroll:true});});
    const value = {body,blocks,continuation,link}; estados.set(panel,value); resize.observe(panel); return value;
  }
  function ajustarTipo(root) {
    const grade = root.querySelector('.obs-inicio-grade');
    if (!grade || !grade.getClientRects().length) return;
    resize.observe(grade);
    // A altura vem da janela, nunca do exemplo ou da variante selecionada.
    const topo = Math.max(0, grade.getBoundingClientRect().top + window.scrollY);
    const minimo = root.clientWidth <= 850 ? 640 : 520;
    const altura = Math.max(minimo, Math.floor(window.innerHeight - topo - 24));
    const valor = altura + 'px';
    if (grade.style.getPropertyValue('--obs-tipo-altura') !== valor) grade.style.setProperty('--obs-tipo-altura',valor);
  }
  function ajustar() {
    const root = raiz(); if (!root) return;
    observer.disconnect();
    // O componente global assume medidas e excedentes em todos os observacionais.
    // Os comandos de copiar abaixo continuam disponíveis.
    if (root.classList.contains('obs-layout-global')) return;
    const active = document.activeElement;
    const selection = active && typeof active.selectionStart === 'number' ? [active.selectionStart,active.selectionEnd] : null;
    try {
      ajustarTipo(root);
      ajudas(root);
      // Não reposiciona ancestrais de um diálogo aberto durante a edição.
      if (root.querySelector('.obs-def-dialogo[open], .selectize-input.dropdown-active')) return;
      root.querySelectorAll('.obs-def-painel').forEach(panel=>{
        const state = estado(panel);
        if (!panel.getClientRects().length) return;
        const {body,blocks,continuation,link} = state;
        blocks.forEach(({node,slot})=>{if(node.parentElement!==body) body.insertBefore(node,slot.nextSibling);});
        continuation.hidden = true; link.hidden = true;
        const excede = () => blocks.some(({node})=>node.getClientRects().length && node.getBoundingClientRect().bottom>body.getBoundingClientRect().bottom+1);
        if (excede()) {
          link.hidden = false;
          blocks.forEach(({node})=>{
            if (!node.hasAttribute('data-obs-fixo') && node.getClientRects().length && node.getBoundingClientRect().bottom>body.getBoundingClientRect().bottom+1) continuation.append(node);
          });
          continuation.hidden = continuation.children.length===1;
          link.hidden = continuation.hidden;
        }
      });
      if (active && active.isConnected && document.activeElement!==active) {
        active.focus({preventScroll:true});
        if (selection) active.setSelectionRange(...selection);
      }
    } finally {observar();}
  }
  document.addEventListener('click',event=>{
    const button = event.target.closest('[data-obs-copiar]'); if(!button) return;
    if(button.closest('.obs-layout-global')) return;
    const source = document.getElementById(button.dataset.obsCopiar); if(!source) return;
    const text = Array.from(source.querySelectorAll('p')).map(p=>p.textContent.trim()).join('\n\n');
    const field = document.createElement('textarea'); field.value = text; field.style.cssText='position:fixed;opacity:0'; document.body.append(field); field.select();
    const ok = document.execCommand('copy'); field.remove(); button.focus({preventScroll:true}); button.textContent = ok ? 'Metodologia copiada' : 'Abra o texto completo para copiar';
  });
  window.addEventListener('resize',agendar);
  if (window.jQuery) window.jQuery(document).on('shown.bs.tab shiny:connected shiny:value',agendar);
  document.fonts.ready.then(agendar);
  if (document.readyState==='loading') document.addEventListener('DOMContentLoaded',()=>{observar();agendar();});
  else {observar();agendar();}
})();

/* Na variante com sítios, a composição cabe junto da definição da UA.
   Movem-se os próprios controles, conservando os bindings e o preenchimento. */
(() => {
  if (window.trilhaComposicaoSitios) return;
  window.trilhaComposicaoSitios = true;
  let pending = false;
  function schedule() {
    if (pending) return;
    pending = true;
    requestAnimationFrame(() => { pending = false; place(); });
  }
  function place() {
    const root = document.querySelector('.obs-transversal');
    if (!root) return;
    const site = root.querySelector('select[id$="-tipo_transversal"]')?.value === 'sitios_categorias';
    const destination = root.querySelector('.obs-composicao-sitios-destino');
    if (!destination) return;
    for (const kind of ['ua', 'sub', 'pool']) {
      const editor = root.querySelector('.obs-composicao-' + kind + '-editor');
      const target = site ? destination : root.querySelector('.obs-composicao-' + kind + '-origem');
      if (editor && target && editor.parentElement !== target) target.append(editor);
    }
  }
  new MutationObserver(schedule).observe(document.documentElement, {childList:true,subtree:true});
  if (window.jQuery) window.jQuery(document).on('shiny:connected shiny:inputchanged shiny:value', schedule);
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', schedule);
  else schedule();
})();
