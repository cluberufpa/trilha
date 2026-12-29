/* Uma só regra de medidas, compactação e aviso para os observacionais.
   Nunca clona inputs, nunca reduz quantidades e nunca recorta o excedente. */
(() => {
  if (window.trilhaLayoutObservacional) return;
  window.trilhaLayoutObservacional = true;
  const roots = '.obs-estudio.obs-layout-global';
  const wideAreas = '[data-planejamento-layout="amplo"]';
  const grids = '.obs-def-grade,.obs-planejamento-grade,.obs-inicio-grade,.obs-resumo-transversal-grade,.obs-resumo-grade,.mon-definicoes';
  const states = new WeakMap();
  let scheduled = false;
  const visible = node => !!node.getClientRects().length && getComputedStyle(node).visibility !== 'hidden';
  const observer = new MutationObserver(schedule);
  const resize = new ResizeObserver(schedule);
  function observe() {
    document.querySelectorAll(roots+',.exp-estudio').forEach(root => {
      observer.observe(root, {subtree:true,childList:true,characterData:true,attributes:true,
        attributeFilter:['style','class','open','src']});
      resize.observe(root);
    });
  }
  function schedule() {
    if (scheduled) return;
    scheduled = true;
    requestAnimationFrame(() => {scheduled=false; update();});
  }
  function element(tag, className, text) {
    const node = document.createElement(tag); node.className = className;
    if (text) node.textContent = text;
    return node;
  }
  function setup(pane) {
    if (states.has(pane)) return states.get(pane);
    // Só as folhas da navegação recebem painéis. Abas ancestrais continuam
    // responsáveis pelas abas, subabas e orientações acima da dupla.
    const body = pane.querySelector(':scope > .card-body') || pane;
    let grid = [...body.querySelectorAll(grids)].find(g =>
      g.closest('.tab-pane')===pane && !g.parentElement.closest(grids));
    if (grid && grid.children.length===2) {
      grid.classList.add('obs-layout-grade');
    } else {
      // Telas antigas de uma coluna: mantém os próprios nós, na mesma ordem.
      // O primeiro bloco fica à esquerda; os demais, à direita.
      grid = element('div','obs-layout-grade');
      const left = element('section',''), right = element('section','');
      const nodes = [...body.childNodes].filter(n =>
        (n.nodeType===1 && !n.matches('script,style,link,.obs-layout-aviso')) ||
        (n.nodeType===3 && n.textContent.trim()));
      body.append(grid); grid.append(left,right);
      if (nodes.length===1 && nodes[0].nodeType===1 &&
          nodes[0].matches('.obs-card-interno') && nodes[0].children.length>1) {
        const block=nodes[0], items=[...block.childNodes].filter(n=>n.nodeType===1 || n.textContent.trim());
        items.forEach((n,i)=>(i<Math.ceil(items.length/2)?left:right).append(n)); block.remove();
      } else {
        const primary=nodes.find(n=>n.nodeType===1 && n.matches('.datatables,.shiny-plot-output'));
        if(primary) nodes.forEach(n=>(n===primary?left:right).append(n));
        else nodes.forEach((n,i)=>(i===0?left:right).append(n));
      }
    }
    // Rodapés e avisos que estavam depois da grade passam para dentro dela.
    // Cabeçalhos e orientações anteriores continuam acima dos painéis.
    const trailing=[];
    for(let anchor=grid;anchor && anchor!==body;anchor=anchor.parentElement) {
      for(let node=anchor.nextSibling;node;node=node.nextSibling) {
        if(node.nodeType===1 && !node.matches('script,style,link,.obs-def-complementos')) trailing.push(node);
      }
    }
    // Limita ao painel externo: cartões internos não recebem medidas da janela.
    [...grid.children].forEach(original => {
      let panel=original;
      // O servidor substitui o interior de outputs. A moldura nunca pode ser
      // esse próprio output, ou uma atualização apagaria o componente comum.
      if(original.matches('.shiny-html-output,.html-widget-output,.shiny-plot-output,.shiny-bound-output')) {
        panel=element('section',''); original.before(panel); panel.append(original);
      }
      panel.classList.add('obs-layout-painel');
      const content = element('div','obs-layout-conteudo');
      while(panel.firstChild) content.append(panel.firstChild);
      panel.append(content);
    });
    const last=grid.lastElementChild.querySelector(':scope > .obs-layout-conteudo');
    trailing.forEach(node=>last.append(node));
    const notice = element('p','obs-layout-aviso');
    notice.setAttribute('role','status'); notice.setAttribute('aria-live','polite');
    notice.hidden=true; grid.before(notice);
    const state={grid,notice,panels:[...grid.children]}; states.set(pane,state);
    resize.observe(grid);
    return state;
  }
  function size(state) {
    // Coordenada no documento evita encolher a dupla quando a página é rolada
    // para alcançar campos essenciais de uma janela insuficiente.
    const top=state.grid.getBoundingClientRect().top+window.scrollY;
    const viewport=window.visualViewport?.height || innerHeight;
    let height=Math.max(0,Math.floor(viewport-top-18));
    state.grid.style.setProperty('--obs-layout-altura',height+'px');
    if(state.grid.matches('.obs-grupos-quantidades') && needed(state)<=height) {
      // Mede o acabamento real abaixo da dupla, incluindo margens colapsadas.
      // A correção ocorre na mesma atualização, sem estender a página nem somar
      // margens duas vezes. O conteúdo não define a altura dos painéis.
      const outerExcess=Math.max(0,Math.ceil(document.documentElement.scrollHeight-viewport));
      height=Math.max(0,height-outerExcess);
    }
    state.available=height;
    state.grid.style.setProperty('--obs-layout-altura',height+'px');
  }
  function needed(state) {
    return Math.max(...state.panels.map(panel=>{
      const content=panel.querySelector(':scope > .obs-layout-conteudo');
      const css=getComputedStyle(panel);
      return Math.ceil(content.getBoundingClientRect().height+parseFloat(css.paddingTop)+parseFloat(css.paddingBottom)+2);
    }));
  }
  function fits(state) {return needed(state)<=state.available+1;}
  function fitImages(state) {
    // Só reduz até 15% da largura natural na coluna. Não aumenta imagens nem
    // comprime sua proporção. Figuras centrais não são retiradas automaticamente.
    state.grid.querySelectorAll('figure.obs-tipo-esquema > svg').forEach(svg=>{
      svg.style.removeProperty('max-width');
      if (!visible(svg)) return;
      // Um fator e Dois fatores têm a mesma área reservada. Sua escala acompanha
      // só a largura da coluna; textos de apoio diferentes não encolhem a figura
      // ao alternar a seleção. O aviso de limite continua valendo se necessário.
      if (svg.closest('.obs-tipo-esquema-referencia')) return;
      const view=svg.viewBox.baseVal;
      if(!view.width || !view.height) return;
      const width=svg.getBoundingClientRect().width;
      const fonts=[...svg.querySelectorAll('text')].filter(t=>t.textContent.trim())
        .map(t=>parseFloat(getComputedStyle(t).fontSize)*width/view.width).filter(n=>n>0);
      const smallest=fonts.length?Math.min(...fonts):Infinity;
      const excess=needed(state)-state.available;
      if(excess>0) {
        const height=width*view.height/view.width;
        const target=Math.min(width,Math.max(width*.85,width*(height-excess)/height,
          Number.isFinite(smallest)?width*11/smallest:0));
        svg.style.maxWidth=Math.floor(target)+'px';
      }
    });
  }
  function tables(state) {
    // A paginação já existente conserva todas as linhas e os controles do DT.
    // Ajusta só quantas linhas aparecem por página; não muda os dados.
    if (!window.jQuery?.fn.dataTable) return;
    state.grid.querySelectorAll('table.dataTable').forEach(table=>{
      if (!visible(table) || !window.jQuery.fn.dataTable.isDataTable(table)) return;
      const api=window.jQuery(table).DataTable(), rows=[...table.tBodies[0]?.rows || []];
      if(!rows.length) return;
      const rowHeight=Math.max(...rows.map(row=>row.getBoundingClientRect().height));
      const current=api.page.len();
      const lengthSelect=table.closest('.dataTables_wrapper')?.querySelector('.dataTables_length select');
      const option=value=>{
        if(lengthSelect && ![...lengthSelect.options].some(o=>Number(o.value)===value))
          lengthSelect.add(new Option(String(value),String(value)));
      };
      option(current);
      if(lengthSelect) lengthSelect.value=String(current);
      const excess=needed(state)-state.available;
      if(excess<=1) return;
      const wanted=Math.max(1,Math.min(current,rows.length-Math.ceil(excess/rowHeight)));
      option(wanted);
      if(wanted!==current) api.page.len(wanted).draw(false);
    });
  }
  function imageDetails(root) {
    root.querySelectorAll('.shiny-plot-output').forEach(plot=>{
      if(!plot.querySelector('img') && plot.nextElementSibling?.classList.contains('obs-layout-ampliar'))
        plot.nextElementSibling.remove();
    });
    root.querySelectorAll('.shiny-plot-output > img').forEach(img=>{
      const plot=img.parentElement;
      if(plot.nextElementSibling?.classList.contains('obs-layout-ampliar')) return;
      const button=element('button','btn btn-outline-primary btn-sm obs-layout-ampliar','Ampliar desenho');
      button.type='button'; button.addEventListener('click',()=>{
        const dialog=element('dialog','obs-layout-desenho-dialogo');
        dialog.setAttribute('aria-label','Desenho do planejamento ampliado');
        const top=element('div','obs-layout-desenho-topo');
        const title=element('strong','','Desenho do planejamento');
        const close=element('button','btn btn-outline-secondary btn-sm','Fechar'); close.type='button';
        const current=plot.querySelector('img'); if(!current) return;
        const copy=current.cloneNode(); copy.removeAttribute('style');
        top.append(title,close);dialog.append(top,copy);document.body.append(dialog);
        close.addEventListener('click',()=>dialog.close());
        dialog.addEventListener('close',()=>{dialog.remove();button.focus({preventScroll:true});});
        dialog.showModal();
      });
      plot.after(button);
    });
  }
  function textareas(grid) {
    grid.querySelectorAll('textarea').forEach(field=>{
      if(!visible(field)) return;
      field.style.height='auto';
      field.style.height=(field.scrollHeight+2)+'px';
    });
  }
  function adjust(state) {
    const {grid,notice}=state;
    grid.removeAttribute('data-obs-densidade');
    grid.removeAttribute('data-obs-limitado');
    grid.querySelectorAll('[data-obs-retirado]').forEach(n=>n.removeAttribute('data-obs-retirado'));
    notice.hidden=true; notice.textContent='';
    grid.querySelectorAll('figure.obs-tipo-esquema > svg').forEach(svg=>svg.style.removeProperty('max-width'));
    textareas(grid);
    size(state);
    if(!fits(state)) {grid.dataset.obsDensidade='1';textareas(grid);}
    if(!fits(state)) fitImages(state);
    if(!fits(state)) {grid.dataset.obsDensidade='2';textareas(grid);}
    tables(state);
    if(grid.matches('.obs-grupos-quantidades')) size(state);
    const removed=[];
    if(!fits(state)) {
      // Só elementos explicitamente classificados na origem como auxiliares.
      // Jamais retirar um campo, controle, dado do aluno ou figura principal.
      [...grid.querySelectorAll('[data-obs-auxiliar]')].forEach(n=>{
        if(fits(state) || !visible(n) || n.matches('input,select,textarea,button,a') ||
            n.querySelector('input,select,textarea,button,a')) return;
        removed.push(n.dataset.obsAuxiliar); n.setAttribute('data-obs-retirado','');
      });
    }
    const messages=[];
    if(removed.length) messages.push('Para ajustar à janela, foram retirados desta visualização: '+removed.join('; ')+'.');
    const plots=[...grid.querySelectorAll('.shiny-plot-output')].filter(visible);
    if(plots.some(p=>p.clientWidth<700)) messages.push('O desenho está reduzido nesta coluna. Use “Ampliar desenho” para consultar os rótulos em uma área maior.');
    if(messages.length) {notice.textContent=messages.join(' ');notice.hidden=false;size(state);}
    if(!fits(state) && !grid.matches('.obs-grupos-quantidades')) {
      messages.push('Limite desta janela: o conteúdo essencial não cabe na altura disponível. Os dois painéis continuam com a mesma medida e a página se estende para manter todos os campos e informações acessíveis, sem rolagem interna. Amplie a janela ou reduza o zoom para acomodá-los.');
      const ci = [...grid.querySelectorAll('.obs-ci-apresentacao')].some(visible);
      notice.textContent=ci?'':messages.join(' ');notice.hidden=ci;size(state);
      grid.dataset.obsLimitado='true';
      // Exceção declarada: nunca esconder o essencial para simular que cabe.
      // A dupla cresce junta; não sobrepõe a borda nem recorta o conteúdo.
      grid.style.setProperty('--obs-layout-altura',Math.max(state.available,needed(state))+'px');
    }
    // Grupos e quantidades: a página rola, e a dupla cresce com o conteúdo,
    // para nenhum campo passar da borda do painel.
    if(!fits(state) && grid.matches('.obs-grupos-quantidades'))
      grid.style.setProperty('--obs-layout-altura',needed(state)+'px');
    // Na apresentação CI, o autor dispensou os avisos superiores da janela.
    if (grid.querySelector('select[id$="-tipo_impacto"]')?.value === 'ci') {
      notice.hidden=true; notice.textContent='';
    }
  }
  function update() {
    observer.disconnect();
    const active=document.activeElement;
    try {
      document.querySelectorAll(roots).forEach(root=>{
        if(!visible(root)) return;
        // Subabas dentro de uma coluna mantêm o painel externo como área de layout.
        const localNavigation='[data-obs-navegacao-local]';
        const leaves=[...root.querySelectorAll('.tab-pane.active')].filter(pane=>
          visible(pane) && !pane.closest(localNavigation) &&
          ![...pane.querySelectorAll('.tab-pane.active')].some(child=>
            visible(child) && !child.closest(localNavigation)));
        leaves.forEach(pane=>{
          if(pane.closest(wideAreas) || pane.querySelector(wideAreas)) {
            imageDetails(root);
            return;
          }
          const state=setup(pane);imageDetails(root);adjust(state);
        });
      });
      // Desenho/Croqui e tabelas usam a área inteira, inclusive suas subabas.
      // Os controles experimentais continuam no mesmo DOM, abaixo dos resultados.
      document.querySelectorAll('.exp-grade').forEach(grid=>{
        const result=[...grid.children].find(n=>n.matches('.exp-resultados') || n.querySelector('.exp-resultados'));
        result?.classList.add('exp-resultados-coluna');
        grid.toggleAttribute('data-planejamento-amplo',!!result && [...result.querySelectorAll(wideAreas)].some(visible));
      });
      document.querySelectorAll(wideAreas).forEach(area=>{
        if(!visible(area)) return;
        area.querySelectorAll('.shiny-plot-output').forEach(plot=>{
          if(!visible(plot)) return;
          const top=plot.getBoundingClientRect().top+window.scrollY;
          const img=plot.querySelector('img');
          // Os gráficos observacionais já vêm de pranchetas de alta resolução.
          // Usar sua proporção mantém os rótulos legíveis na largura inteira.
          let height=!plot.closest('.exp-estudio') && img?.naturalWidth>0?
            Math.ceil(plot.clientWidth*img.naturalHeight/img.naturalWidth):
            // Empilhado sob a configuração, o croqui não se espreme: a página rola.
            Math.max(plot.closest('.exp-dic-croqui')?420:160,Math.floor((window.visualViewport?.height || innerHeight)-top-18));
          const viewport=plot.closest('[data-planejamento-escala]');
          if(viewport && img?.naturalWidth>0) {
            // Ampliação sobre o encaixe integral na janela, limitada à largura
            // real. A altura acompanha a figura; não há recorte ou distorção.
            const ratio=img.naturalWidth/img.naturalHeight;
            const available=Math.max(160,(window.visualViewport?.height || innerHeight)-top-18);
            const width=Math.min(viewport.clientWidth,
              Math.min(viewport.clientWidth,available*ratio)*Number(viewport.dataset.planejamentoEscala));
            plot.style.setProperty('--planejamento-largura-desenho',width+'px');
            height=width/ratio;
          }
          plot.style.setProperty('--planejamento-altura-desenho',height+'px');
        });
      });
      if(active?.isConnected && document.activeElement!==active) active.focus({preventScroll:true});
    } finally {observe();}
  }
  window.addEventListener('resize',schedule);
  window.visualViewport?.addEventListener('resize',schedule);
  document.addEventListener('toggle',schedule,true);
  document.addEventListener('input',event=>{if(event.target.closest(roots)) schedule();});
  document.addEventListener('click',event=>{
    const button=event.target.closest(roots+' [data-obs-copiar]'); if(!button) return;
    const ids=[button.dataset.obsCopiar,button.dataset.obsCopiarTambem].filter(Boolean);
    const paragraphs=ids.flatMap(id=>[...document.getElementById(id)?.querySelectorAll('p') || []]);
    const field=document.createElement('textarea');
    field.value=paragraphs.map(p=>p.textContent.trim()).join('\n\n');
    field.style.cssText='position:fixed;opacity:0';document.body.append(field);field.select();
    const ok=document.execCommand('copy');field.remove();button.focus({preventScroll:true});
    button.textContent=ok?'Metodologia copiada':'Selecione o texto para copiar';
  });
  if(window.jQuery) window.jQuery(document).on('shown.bs.tab shiny:connected shiny:value shiny:visualchange',schedule);
  document.fonts.ready.then(schedule);
  if(document.readyState==='loading') document.addEventListener('DOMContentLoaded',()=>{observe();schedule();});
  else {observe();schedule();}
})();
