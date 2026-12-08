// Painéis montados sob demanda (modules/paineis_sob_demanda.R).
//
// Ao abrir a sessão, os módulos de um painel ainda não montado já rodam no
// servidor, e alguns mandam valores iniciais aos seus campos (updateTextInput,
// updateNumericInput...). Como os campos ainda não existem na página, o Shiny
// descarta essas mensagens. Aqui elas ficam guardadas e são entregues quando o
// painel é montado, na mesma ordem em que chegaram. Só os campos que chegam
// com o painel recebem as mensagens guardadas; o resto da página não muda.
(function () {
  "use strict";
  var pendentes = {};  // id do campo -> lista de mensagens, na ordem de chegada
  var montando = {};   // id do painel -> true enquanto o conteúdo é ligado

  $(document).on("shiny:message", function (e) {
    var msgs = e.message && e.message.inputMessages;
    if (!msgs) return;
    msgs.forEach(function (m) {
      var el = document.getElementById(m.id);
      if (el && el.classList.contains("shiny-bound-input")) return;  // o Shiny entrega normalmente
      (pendentes[m.id] = pendentes[m.id] || []).push(m.message);
    });
  });

  // O conteúdo do painel chega como valor da saída sob_demanda_<id>.
  $(document).on("shiny:value", function (e) {
    if (!e.name || e.name.indexOf("sob_demanda_") !== 0) return;
    montando[e.name] = true;
    setTimeout(function () { delete montando[e.name]; }, 10000);
  });

  // Cada campo do painel, ao ser ligado pelo Shiny, recebe o que ficou guardado.
  $(document).on("shiny:bound", function (e) {
    if (e.bindingType !== "input") return;
    var el = e.target, lista = pendentes[el.id];
    if (!lista) return;
    var painel = el.closest(".painel-sob-demanda");
    if (!painel || !montando[painel.id]) return;
    delete pendentes[el.id];
    var binding = e.binding;
    setTimeout(function () {
      lista.forEach(function (msg) { binding.receiveMessage(el, msg); });
    }, 0);
  });
})();
