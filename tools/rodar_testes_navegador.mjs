// Roda os testes de navegador (inst/app/tests/*.cjs), que ficam fora da suíte.
//
//   node tools/rodar_testes_navegador.mjs                     todos
//   node tools/rodar_testes_navegador.mjs --so="dic|impacto"  só os que casam
//   node tools/rodar_testes_navegador.mjs --filas=2           quantos por vez (padrão: 3)
//
// Abre um app para cada fila, na própria máquina, e encerra só o que abriu.
// O que cada teste escreveu fica em tmp/testes-navegador/.
//   RSCRIPT                 o Rscript, se não estiver no PATH
//   TRILHA_NODE_MODULES     a pasta node_modules que tem o playwright
import { spawn, execFileSync } from "node:child_process";
import { mkdirSync, openSync, closeSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const raiz = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const testes = join(raiz, "inst/app/tests");
const saida = join(raiz, "tmp/testes-navegador");
mkdirSync(saida, { recursive: true });
const opcao = (nome) => process.argv.find((a) => a.startsWith(`--${nome}=`))?.split("=").slice(1).join("=");
const filas = Number(opcao("filas") ?? 3);
const so = opcao("so") ? new RegExp(opcao("so")) : null;
const rscript = process.env.RSCRIPT ?? "Rscript";
const modulos = process.env.TRILHA_NODE_MODULES ??
  "C:/Users/evaldoms/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules";
const LIMITE = 20 * 60000;

const comPrevia = "test_disposicao_unidades.cjs";
// Estes conferem, sem o argumento, uma prévia dos módulos; aqui vale o app inteiro.
const comAppInteiro = new Set(["test_dic_conceitos.cjs", "test_dic_planejamento.cjs", "test_experimentais_padrao.cjs"]);
// Nestes, o primeiro argumento é o zoom: o endereço vai em TRILHA_TEST_URL.
const enderecoNoAmbiente = new Set(["test_gradiente_categoria_tipo.cjs", "test_gradiente_dois_tipo.cjs", "test_longitudinal_tres_variantes.cjs"]);

const esperar = (ms) => new Promise((ok) => setTimeout(ok, ms));
const abertos = new Set();
function encerrar(p) {
  abertos.delete(p);
  if (p.exitCode !== null) return;
  try {
    if (process.platform === "win32") execFileSync("taskkill", ["/pid", String(p.pid), "/t", "/f"], { stdio: "ignore" });
    else p.kill("SIGKILL");
  } catch { /* já saiu */ }
}
process.on("exit", () => abertos.forEach(encerrar));
process.on("SIGINT", () => process.exit(130));

async function abrirApp(porta, args = ["-e", `shiny::runApp('inst/app', port = ${porta}, launch.browser = FALSE)`]) {
  const p = spawn(rscript, args, { cwd: raiz, stdio: "ignore" });
  abertos.add(p);
  const inicio = Date.now();
  while (Date.now() - inicio < 120000) {
    try { if ((await fetch(`http://127.0.0.1:${porta}/`)).ok) return p; } catch { /* ainda não */ }
    await esperar(250);
  }
  throw new Error(`O app não abriu na porta ${porta}.`);
}

function rodar(arquivo, url) {
  return new Promise((ok) => {
    const registro = join(saida, arquivo.replace(".cjs", ".log"));
    const fd = openSync(registro, "w");
    const args = [join(testes, arquivo), ...(enderecoNoAmbiente.has(arquivo) ? [] : [url])];
    if (comAppInteiro.has(arquivo)) args.push("--full-app");
    const inicio = Date.now();
    const p = spawn(process.execPath, args, {
      cwd: raiz, stdio: ["ignore", fd, fd],
      env: { ...process.env, NODE_PATH: modulos, TRILHA_PLAYWRIGHT: join(modulos, "playwright"), TRILHA_TEST_URL: url },
    });
    abertos.add(p);
    const relogio = setTimeout(() => encerrar(p), LIMITE);
    p.on("close", (codigo) => {
      clearTimeout(relogio); abertos.delete(p); closeSync(fd);
      const segundos = Math.round((Date.now() - inicio) / 1000);
      const linhas = readFileSync(registro, "utf8").split(/\r?\n/);
      const motivo = codigo === 0 ? "" :
        (linhas.find((l) => /Error|Erro/.test(l)) ?? (codigo === null || segundos * 1000 >= LIMITE ? "passou do tempo" : "ver o registro")).trim().slice(0, 170);
      console.log(`${codigo === 0 ? "ok    " : "FALHOU"} ${arquivo} (${segundos} s) ${motivo}`);
      ok({ arquivo, passou: codigo === 0 });
    });
  });
}

const lista = readdirSync(testes).filter((f) => f.match(/^test_.*\.cjs$/) && (!so || so.test(f)));
const pendentes = [...lista], feitos = [];
const base = 7000 + Math.floor(Math.random() * 400);
await Promise.all(Array.from({ length: Math.min(filas, lista.length) }, async (_, i) => {
  const porta = base + i, app = await abrirApp(porta);
  try {
    while (pendentes.length) {
      const arquivo = pendentes.shift();
      if (arquivo === comPrevia) {
        // A base das disposições espaciais tem uma prévia própria.
        const previa = await abrirApp(porta + 50, ["tools/previa_disposicoes.R", String(porta + 50)]);
        try { feitos.push(await rodar(arquivo, `http://127.0.0.1:${porta + 50}`)); } finally { encerrar(previa); }
      } else feitos.push(await rodar(arquivo, `http://127.0.0.1:${porta}`));
    }
  }
  finally { encerrar(app); }
}));
const falhas = feitos.filter((x) => !x.passou);
console.log(`\n${feitos.length - falhas.length} de ${feitos.length} testes de navegador passaram.`);
if (falhas.length) console.log(`Registros em ${saida}`);
process.exit(falhas.length ? 1 : 0);
