(() => {
  if (window.trilhaEscolhaInstalada) return;
  window.trilhaEscolhaInstalada = true;
  const estadosPergunta1 = new Map();
  function ajustarFigura(estudo) {
    const exemplo = estudo.querySelector('[data-pergunta1-grupo]:not([hidden]) [data-pergunta1-exemplo]:not([hidden])');
    if (!exemplo) return;
    const figura = exemplo.querySelector('.pergunta1-figura');
    const img = figura.querySelector('img');
    img.style.removeProperty('width');
    if (window.innerWidth < 900 || !img.naturalWidth || !img.naturalHeight) return;
    const leitura = estudo.querySelector('.pergunta1-leitura');
    leitura.scrollTop = 0;
    const estilo = getComputedStyle(figura);
    const largura = (figura.clientWidth - parseFloat(estilo.paddingLeft) - parseFloat(estilo.paddingRight)) * .9;
    const moldura = parseFloat(estilo.paddingTop) + parseFloat(estilo.paddingBottom) + parseFloat(estilo.borderTopWidth) + parseFloat(estilo.borderBottomWidth);
    const altura = leitura.getBoundingClientRect().bottom - figura.getBoundingClientRect().top - moldura - parseFloat(getComputedStyle(exemplo).paddingBottom) - 2;
    // Conserva a leitura natural se a própria janela for menor que o texto.
    if (altura < 100) return;
    const proporcao = img.naturalWidth / img.naturalHeight;
    if (largura / proporcao > altura) img.style.width = Math.floor(altura * proporcao) + 'px';
  }
  function guardarPergunta1(estudo) {
    const guia = estudo.closest('.escolha-guia');
    estadosPergunta1.set(guia.dataset.escolhaId, {
      aba:estudo.querySelector('[role="tab"][aria-selected="true"]').dataset.pergunta1Aba,
      exemplos:Object.fromEntries([...estudo.querySelectorAll('[data-pergunta1-grupo]')].map(painel =>
        [painel.dataset.pergunta1Grupo, painel.querySelector('[aria-pressed="true"]').dataset.pergunta1Numero]))
    });
  }
  function ajustar() {
    document.querySelectorAll('.escolha-guia').forEach(guia => {
      if (!guia.getClientRects().length) return;
      const primeira = guia.querySelector('.escolha-pergunta-inicial');
      const topo = guia.getBoundingClientRect().top;
      // A abertura também precisa reservar o preenchimento inferior das abas.
      const altura = window.innerHeight - (primeira ? Math.max(0, topo) : topo) - (primeira ? 30 : 22);
      guia.classList.toggle('escolha-compacta', altura < 800);
      guia.classList.toggle('escolha-baixa', altura < 650);
      guia.style.setProperty('--escolha-altura', Math.max(0, altura - 14) + 'px');
      if (primeira) {
        const topoPrimeira = primeira.getBoundingClientRect().top;
        if (topoPrimeira >= 0 || !primeira.style.getPropertyValue('--pergunta1-altura')) {
          primeira.style.setProperty('--pergunta1-altura', Math.max(0, window.innerHeight - Math.max(0, topoPrimeira) - 32) + 'px');
        }
        ajustarFigura(primeira.querySelector('.pergunta1-estudo'));
      }
    });
  }
  function selecionarExemplo(painel, numero, salvar = true) {
    painel.querySelectorAll('[data-pergunta1-numero]').forEach(botao => {
      botao.setAttribute('aria-pressed', String(botao.dataset.pergunta1Numero === numero));
    });
    painel.querySelectorAll('[data-pergunta1-exemplo]').forEach(exemplo => {
      exemplo.hidden = exemplo.dataset.pergunta1Exemplo !== numero;
    });
    if (salvar) guardarPergunta1(painel.closest('.pergunta1-estudo'));
  }
  function selecionarAba(botao) {
    const estudo = botao.closest('.pergunta1-estudo');
    estudo.querySelectorAll('[role="tab"]').forEach(aba => {
      const ativa = aba === botao;
      aba.setAttribute('aria-selected', String(ativa));
      aba.tabIndex = ativa ? 0 : -1;
    });
    estudo.querySelectorAll('[role="tabpanel"]').forEach(painel => {
      painel.hidden = painel.id !== botao.getAttribute('aria-controls');
      if (!painel.hidden && painel.dataset.pergunta1Grupo) selecionarExemplo(painel, '1', false);
    });
    guardarPergunta1(estudo);
    ajustar();
    estudo.querySelector('.pergunta1-leitura').scrollTop = 0;
  }
  function restaurarPergunta1(guia) {
    const estudo = guia.querySelector('.pergunta1-estudo');
    const estado = estadosPergunta1.get(guia.dataset.escolhaId);
    if (!estudo) { estadosPergunta1.delete(guia.dataset.escolhaId); return; }
    if (!estado) return;
    const ativa = estudo.querySelector(`[data-pergunta1-aba="${estado.aba}"]`);
    estudo.querySelectorAll('[role="tab"]').forEach(aba => {
      aba.setAttribute('aria-selected', String(aba === ativa));
      aba.tabIndex = aba === ativa ? 0 : -1;
    });
    estudo.querySelectorAll('[role="tabpanel"]').forEach(painel => {
      painel.hidden = painel.id !== ativa.getAttribute('aria-controls');
      if (painel.dataset.pergunta1Grupo) selecionarExemplo(painel, estado.exemplos[painel.dataset.pergunta1Grupo], false);
    });
  }
  document.addEventListener('click', event => {
    const botao = event.target.closest('.escolha-guia button');
    if (!botao) return;
    if (botao.dataset.pergunta1Aba) {
      selecionarAba(botao);
      return;
    }
    if (botao.dataset.pergunta1Numero) {
      selecionarExemplo(botao.closest('[data-pergunta1-grupo]'), botao.dataset.pergunta1Numero);
      ajustar();
      return;
    }
    if (!window.Shiny) return;
    const guia = botao.closest('.escolha-guia');
    const id = guia.dataset.escolhaId;
    if (botao.dataset.escolhaAbrirGrupo) {
      Shiny.setInputValue(id + '-abrir_grupo', botao.dataset.escolhaAbrirGrupo, {priority:'event'});
      return;
    } else if (botao.dataset.escolhaOpcao) {
      Shiny.setInputValue(id + '-responder', {no:botao.dataset.escolhaNo, opcao:botao.dataset.escolhaOpcao}, {priority:'event'});
    } else if (botao.dataset.escolhaRevisar) {
      Shiny.setInputValue(id + '-revisar', Number(botao.dataset.escolhaRevisar), {priority:'event'});
    } else if (botao.dataset.escolhaAcao) {
      Shiny.setInputValue(id + '-acao', botao.dataset.escolhaAcao, {priority:'event'});
    }
    guia.dataset.escolhaFocar = 'sim';
  });
  document.addEventListener('keydown', event => {
    const aba = event.target.closest('.pergunta1-abas [role="tab"]');
    if (!aba || !['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return;
    event.preventDefault();
    const abas = [...aba.parentElement.querySelectorAll('[role="tab"]')];
    const atual = abas.indexOf(aba);
    const proxima = event.key === 'Home' ? 0 : event.key === 'End' ? abas.length - 1 :
      (atual + (event.key === 'ArrowRight' ? 1 : -1) + abas.length) % abas.length;
    selecionarAba(abas[proxima]);
    abas[proxima].focus({preventScroll:true});
  });
  window.addEventListener('resize', ajustar);
  document.addEventListener('load', event => {
    if (event.target.matches?.('.pergunta1-figura img')) ajustar();
  }, true);
  if (window.jQuery) {
    jQuery(document).on('shown.bs.tab shiny:connected', ajustar);
    jQuery(document).on('shiny:value', event => {
      if (!event.target.closest?.('.escolha-guia')) return;
      requestAnimationFrame(() => {
        const guia = event.target.closest('.escolha-guia');
        if (guia) restaurarPergunta1(guia);
        if (guia?.dataset.escolhaFocar === 'sim') {
          // A pergunta seguinte recomeça no topo do painel.
          for (let painel = guia.parentElement; painel; painel = painel.parentElement) painel.scrollTop = 0;
          ajustar();
          guia.querySelector('.escolha-foco')?.focus({preventScroll:true});
          delete guia.dataset.escolhaFocar;
        } else ajustar();
      });
    });
  }
  document.addEventListener('DOMContentLoaded', ajustar);
  if (document.fonts) document.fonts.ready.then(ajustar);
  ajustar();
})();
