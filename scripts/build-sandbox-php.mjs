// Buduje lokalny Web Worker dla modułu Praktyka PHP (PHP 8.3 WASM + mysqli shim).
//
// Analogicznie do build-sandbox-sql.mjs:
// - kopiuje WYŁĄCZNIE pojedynczy plik php_8_3.wasm (wariant asyncify, bez jspi i bez intl.so)
//   do public/vendor/php-8.3.wasm,
// - bundluje Web Worker do public/vendor/php-worker.js,
// - zero zewnętrznych CDN, w pełni zgodne z CSP i obrazem Docker standalone.

import { build } from "esbuild";
import { copyFileSync, mkdirSync, readdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const outDir = join(root, "public", "vendor");
const asyncifyDir = join(root, "node_modules", "@php-wasm", "web-8-3", "asyncify");

// Wersja katalogu (np. 8_3_33 lub 8_3_37) zależy od aktualizacji @php-wasm/web-8-3 —
// wykrywamy ją automatycznie zamiast wpisywać na sztywno.
const versionDir = readdirSync(asyncifyDir).find((d) => /^\d+_\d+_\d+$/.test(d));
if (!versionDir) {
  throw new Error(`Nie znaleziono katalogu wersji PHP WASM w ${asyncifyDir}`);
}
const wasmSrc = join(asyncifyDir, versionDir, "php_8_3.wasm");
const wasmDest = join(outDir, "php-8.3.wasm");
const workerOut = join(outDir, "php-worker.js");
const entry = join(outDir, "_entry-php-worker.ts");

mkdirSync(outDir, { recursive: true });
copyFileSync(wasmSrc, wasmDest);

writeFileSync(
  entry,
  `import { loadPHPRuntime, PHP } from "@php-wasm/universal";
import initSqlJs, { type SqlJsStatic } from "sql.js";
import * as phpLoader from "../../node_modules/@php-wasm/web-8-3/asyncify/php_8_3.js";
import { executePhpRequest, preparePhpRuntime } from "../../lib/practical/phpEngine";
import type { PhpRunRequest } from "../../lib/practical/executor";

let phpPromise: Promise<PHP> | null = null;
let sqlPromise: Promise<SqlJsStatic> | null = null;

function loadSql(): Promise<SqlJsStatic> {
  if (!sqlPromise) {
    sqlPromise = initSqlJs({
      locateFile: () => "/vendor/sql-wasm.wasm",
    }).catch((err) => {
      sqlPromise = null;
      throw err;
    });
  }
  return sqlPromise;
}

function loadPhp(): Promise<PHP> {
  if (!phpPromise) {
    phpPromise = (async () => {
      const resp = await fetch("/vendor/php-8.3.wasm");
      if (!resp.ok) {
        throw new Error(\`Nie udało się pobrać /vendor/php-8.3.wasm (HTTP \${resp.status})\`);
      }
      const wasmBinary = new Uint8Array(await resp.arrayBuffer());
      const runtimeId = await loadPHPRuntime(phpLoader, { wasmBinary });
      const php = new PHP(runtimeId);
      await preparePhpRuntime(php);
      return php;
    })().catch((err) => {
      phpPromise = null;
      throw err;
    });
  }
  return phpPromise;
}

type WorkerInbound =
  | { type: "init" }
  | { type: "run"; id: number; req: PhpRunRequest };

self.addEventListener("message", async (event: MessageEvent<WorkerInbound>) => {
  const msg = event.data;
  if (!msg || typeof msg !== "object") return;

  if (msg.type === "init") {
    try {
      await Promise.all([loadPhp(), loadSql()]);
      self.postMessage({ type: "ready" });
    } catch (err) {
      const message = err instanceof Error ? err.message : "Nieznany błąd inicjalizacji PHP-WASM";
      throw new Error(message);
    }
    return;
  }

  if (msg.type === "run" && typeof msg.id === "number" && msg.req) {
    try {
      const [php, sqlJs] = await Promise.all([loadPhp(), loadSql()]);
      const result = await executePhpRequest(php, msg.req, sqlJs);
      self.postMessage({ type: "result", id: msg.id, ok: true, result });
    } catch (err) {
      const message = err instanceof Error ? err.message : "Nieznany błąd silnika PHP";
      self.postMessage({ type: "result", id: msg.id, ok: false, error: message });
    }
  }
});
`,
);

try {
  await build({
    entryPoints: [entry],
    outfile: workerOut,
    bundle: true,
    minify: true,
    format: "iife",
    platform: "browser",
    target: ["es2020"],
    alias: {
      "@": root,
    },
    define: {
      "process.env.NODE_ENV": '"production"',
    },
    plugins: [
      {
        name: "php-wasm-browser-shims",
        setup(b) {
          // Zastępujemy import `./8_3_xx/php_8_3.wasm` statyczną ścieżką /vendor/php-8.3.wasm
          b.onResolve({ filter: /\.wasm$/ }, () => ({ path: "php-wasm-url", namespace: "php-wasm-url" }));
          b.onLoad({ filter: /.*/, namespace: "php-wasm-url" }, () => ({
            contents: 'export default "/vendor/php-8.3.wasm";',
            loader: "js",
          }));

          // Martwe gałęzie Node w Emscripten/PHP-WASM (nigdy nie są wołane w Workerze przeglądarki)
          b.onResolve({ filter: /^(?:node:)?(?:events|fs|path|crypto|url|stream|module|util|http|https|net|tls|zlib|os|child_process|worker_threads)$/ }, (args) => ({
            path: args.path,
            namespace: "node-stub",
          }));
          b.onLoad({ filter: /.*/, namespace: "node-stub" }, () => ({
            contents: "export class EventEmitter {}; export default {};",
            loader: "js",
          }));
        },
      },
    ],
    legalComments: "none",
  });
} finally {
  rmSync(entry, { force: true });
}

const workerKb = Math.round(statSync(workerOut).size / 1024);
const wasmMb = (statSync(wasmDest).size / (1024 * 1024)).toFixed(1);
console.log(`[vendor] public/vendor/php-worker.js — ${workerKb} KB, php-8.3.wasm — ${wasmMb} MB`);
