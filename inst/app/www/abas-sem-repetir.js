// O Shiny sorteia um número de quatro algarismos para cada conjunto de abas
// (tab-1234-1, tab-1234-2). A Trilha tem dezenas deles, e às vezes dois saem com
// o mesmo número: o clique numa aba abriria a aba de outra tela. Aqui, o
// segundo conjunto com um número já usado ganha um número novo.
(function () {
  var proximo = 100000, marcado = false;

  function renumerar(lista, conteudo, novo) {
    var velho = conteudo.getAttribute("data-tabsetid");
    var troca = function (el, atributo) {
      var valor = el.getAttribute(atributo);
      if (valor) el.setAttribute(atributo, valor.replace("tab-" + velho + "-", "tab-" + novo + "-"));
    };
    Array.prototype.forEach.call(conteudo.children, function (painel) { troca(painel, "id"); });
    conteudo.setAttribute("data-tabsetid", novo);
    if (!lista) return;
    lista.querySelectorAll("a[data-bs-toggle], a[data-toggle]").forEach(function (a) {
      ["href", "data-bs-target", "data-target", "aria-controls"].forEach(function (x) { troca(a, x); });
    });
    lista.setAttribute("data-tabsetid", novo);
  }

  // O Bootstrap só declara como abas (role="tab", para o leitor de tela) as que
  // já existem quando a página abre. Aqui, as das telas montadas depois também.
  function declararAbas() {
    if (!window.bootstrap || !window.bootstrap.Tab) return;
    document.querySelectorAll("ul.nav[data-tabsetid]:not([role]):not(#main_navbar)").forEach(function (lista) {
      var aba = lista.querySelector("a.active[data-bs-toggle='tab'], a.active[data-bs-toggle='pill']") ||
        lista.querySelector("a[data-bs-toggle='tab'], a[data-bs-toggle='pill']");
      if (aba) window.bootstrap.Tab.getOrCreateInstance(aba);
    });
  }

  function conferir() {
    marcado = false;
    var usados = {};
    var listas = Array.from(document.querySelectorAll("ul[data-tabsetid]"));
    document.querySelectorAll(".tab-content[data-tabsetid]").forEach(function (conteudo) {
      var numero = conteudo.getAttribute("data-tabsetid");
      // A lista de abas é a primeira ainda sem dono com o mesmo número.
      var i = listas.findIndex(function (l) { return l.getAttribute("data-tabsetid") === numero; });
      var lista = i < 0 ? null : listas.splice(i, 1)[0];
      if (usados[numero]) renumerar(lista, conteudo, String(proximo++));
      else usados[numero] = true;
    });
    declararAbas();
  }
  window.trilhaAbasSemRepetir = conferir;

  function agendar() {
    if (!marcado) { marcado = true; setTimeout(conferir, 0); }
  }
  // Na abertura da página e sempre que o Shiny liga uma tela montada depois.
  document.addEventListener("DOMContentLoaded", conferir);
  $(document).on("shiny:bound", agendar);
})();
