// A lista de "Ordenar categorias": os botões movem a linha e mandam à Trilha a
// coluna e a ordem nova. A lista nasce em ordem_categorias_ui().
document.addEventListener('click', function (evento) {
  var botao = evento.target.closest('.ordem-categorias button[data-mover]');
  if (!botao) return;
  var linha = botao.closest('li'), lista = linha.parentNode;
  var mover = botao.dataset.mover;
  if (mover === 'comeco') lista.insertBefore(linha, lista.firstElementChild);
  else if (mover === 'subir' && linha.previousElementSibling) lista.insertBefore(linha, linha.previousElementSibling);
  else if (mover === 'descer' && linha.nextElementSibling) lista.insertBefore(linha.nextElementSibling, linha);
  botao.focus();
  Shiny.setInputValue(lista.dataset.entrada, {
    coluna: lista.dataset.coluna,
    niveis: Array.from(lista.children).map(function (li) { return li.dataset.nivel; })
  }, {priority: 'event'});
});
