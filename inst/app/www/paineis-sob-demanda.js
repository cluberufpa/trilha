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

  // Aviso ao servidor de que os campos do painel já estão ligados (e os
  // valores deles já foram enviados): só então começa o servidor de um painel
  // com iniciar_sob_demanda(). O aviso sai 150 ms depois do último campo ligado.
  var avisados = {}, relogios = {};
  function agendarAviso(painel) {
    if (avisados[painel]) return;
    clearTimeout(relogios[painel]);
    relogios[painel] = setTimeout(function () {
      avisados[painel] = true;
      Shiny.setInputValue("sob_demanda_pronto", painel.replace(/^sob_demanda_/, ""), { priority: "event" });
    }, 150);
  }

  // O conteúdo do painel chega como valor da saída sob_demanda_<id>.
  $(document).on("shiny:value", function (e) {
    if (!e.name || e.name.indexOf("sob_demanda_") !== 0) return;
    montando[e.name] = true;
    setTimeout(function () { delete montando[e.name]; }, 10000);
    agendarAviso(e.name);
  });

  // Cada campo do painel, ao ser ligado pelo Shiny, recebe o que ficou guardado.
  $(document).on("shiny:bound", function (e) {
    if (e.bindingType !== "input") return;
    var el = e.target, painel = el.closest(".painel-sob-demanda");
    if (painel && montando[painel.id]) agendarAviso(painel.id);
    var lista = pendentes[el.id];
    if (!lista) return;
    if (!painel || !montando[painel.id]) return;
    delete pendentes[el.id];
    var binding = e.binding;
    setTimeout(function () {
      lista.forEach(function (msg) { binding.receiveMessage(el, msg); });
    }, 0);
  });
})();
