// Quanto tempo a Trilha leva para abrir e para mostrar uma tela no primeiro
// clique, num Edge ou Chrome sem janela.
//
//   node tools/medir_velocidade.mjs                    a pasta atual
//   node tools/medir_velocidade.mjs <antes> <depois>   compara duas cópias
//
// Cada argumento é a raiz de uma cópia do repositório (para o "antes":
// git worktree add ../trilha-antes HEAD~1). As medidas vão em pares
// alternados, e o que se compara é a mediana: o computador oscila mais que a
// maioria das mudanças.
//   VOLTAS=5        quantas medidas de cada cópia (padrão: 3)
//   TELA="Texto"    o item de menu do primeiro clique
//   RSCRIPT, NAVEGADOR   os programas, se não forem achados sozinhos
import { spawn, execFileSync } from "node:child_process";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";

const copias = process.argv.length > 2 ? process.argv.slice(2) : ["."];
const voltas = Number(process.env.VOLTAS ?? 3);
const tela = process.env.TELA ?? "Qui-quadrado de independência";
const rscript = process.env.RSCRIPT ?? "Rscript";
const navegador = process.env.NAVEGADOR ?? [
  "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  "C:/Program Files/Google/Chrome/Application/chrome.exe",
  "/usr/bin/google-chrome", "/usr/bin/chromium",
].find(existsSync);
if (!navegador) throw new Error("Defina NAVEGADOR com o caminho do Edge ou do Chrome.");

const esperar = (ms) => new Promise((ok) => setTimeout(ok, ms));
async function ate(teste, limite, oque) {
  const inicio = performance.now();
  while (performance.now() - inicio < limite) {
    try { const x = await teste(); if (x) return x; } catch { /* ainda não */ }
    await esperar(25);
  }
  throw new Error(`Passou do tempo: ${oque}`);
}
// Encerra só o processo aberto aqui, com os filhos dele.
function encerrar(processo) {
  if (processo.exitCode !== null) return;
  try {
    if (process.platform === "win32")
      execFileSync("taskkill", ["/pid", String(processo.pid), "/t", "/f"], { stdio: "ignore" });
    else processo.kill("SIGKILL");
  } catch { /* já saiu */ }
}

async function medir(copia, porta) {
  const perfil = mkdtempSync(join(tmpdir(), "trilha-medir-"));
  let r, nav, ws;
  try {
    const t0 = performance.now();
    r = spawn(rscript, ["-e",
      `shiny::runApp('inst/app', port = ${porta}, launch.browser = FALSE)`],
      { cwd: resolve(copia), stdio: "ignore" });
    const url = `http://127.0.0.1:${porta}/`;
    await ate(async () => (await fetch(url)).ok, 90000, "o servidor não respondeu");
    const servidor = performance.now() - t0;

    nav = spawn(navegador, ["--headless=new", `--remote-debugging-port=${porta + 1}`,
      `--user-data-dir=${perfil}`, "--no-first-run", "--window-size=1366,768", "about:blank"],
      { stdio: "ignore" });
    const paginas = await ate(async () => {
      const lista = await (await fetch(`http://127.0.0.1:${porta + 1}/json`)).json();
      return lista.find((x) => x.type === "page");
    }, 20000, "o navegador não abriu");
    ws = new WebSocket(paginas.webSocketDebuggerUrl);
    await new Promise((ok, erro) => { ws.onopen = ok; ws.onerror = erro; });
    let id = 0; const respostas = new Map();
    ws.onmessage = (m) => {
      const x = JSON.parse(m.data);
      if (respostas.has(x.id)) { respostas.get(x.id)(x.result); respostas.delete(x.id); }
    };
    const pedir = (method, params = {}) => new Promise((ok) => {
      respostas.set(++id, ok); ws.send(JSON.stringify({ id, method, params }));
    });
    const js = async (expression) =>
      (await pedir("Runtime.evaluate", { expression, returnByValue: true })).result?.value;

    // Aberta: conectada ao Shiny, sem cálculo pendente por 300 ms seguidos.
    const parada = async (oque) => {
      let desde = null;
      await ate(async () => {
        const livre = await js(`!!(window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected() &&
          !document.documentElement.classList.contains('shiny-busy'))`);
        if (!livre) { desde = null; return false; }
        desde ??= performance.now();
        return performance.now() - desde >= 300;
      }, 60000, oque);
      return desde;
    };
    const t1 = performance.now();
    await pedir("Page.navigate", { url });
    const pagina = (await parada("a página não ficou pronta")) - t1;

    await esperar(500);
    const t2 = performance.now();
    const achou = await js(`(() => {
      const a = [...document.querySelectorAll('a[data-value]')]
        .find((x) => x.dataset.value === ${JSON.stringify(tela)});
      if (!a) return false; a.click(); return true; })()`);
    if (!achou) throw new Error(`Item de menu não encontrado: ${tela}`);
    await esperar(60);
    const clique = (await parada("a tela não ficou pronta")) - t2;
    return { servidor, pagina, clique };
  } finally {
    ws?.close();
    if (nav) encerrar(nav);
    if (r) encerrar(r);
    await esperar(300);
    try { rmSync(perfil, { recursive: true, force: true, maxRetries: 5 }); } catch { /* o sistema limpa */ }
  }
}

const mediana = (v) => { const o = [...v].sort((a, b) => a - b), m = o.length >> 1;
  return o.length % 2 ? o[m] : (o[m - 1] + o[m]) / 2; };
const medidas = copias.map(() => []);
let porta = 7600 + Math.floor(Math.random() * 300) * 2;
for (let v = 0; v < voltas; v++) {
  const ordem = copias.map((_, i) => i);
  if (v % 2) ordem.reverse();
  for (const i of ordem) { medidas[i].push(await medir(copias[i], porta)); porta += 2; }
}
const s = (x) => `${(x / 1000).toFixed(2).replace(".", ",")} s`;
console.log(`Medianas de ${voltas} medidas (primeiro clique: ${tela})`);
copias.forEach((c, i) => {
  const m = (campo) => {
    const v = medidas[i].map((x) => x[campo]);
    return `${s(mediana(v))} (${s(Math.min(...v))} a ${s(Math.max(...v))})`;
  };
  console.log(`${c}\n  servidor no ar: ${m("servidor")}\n  página pronta:  ${m("pagina")}\n  primeiro clique: ${m("clique")}`);
});
