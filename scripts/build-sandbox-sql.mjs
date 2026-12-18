// Buduje lokalny Web Worker dla modułu Praktyka SQL (sql.js + dialekt MySQL).
//
// Analogicznie do build-sandbox-react.mjs i copy-monaco.mjs:
// - wszystkie pliki lądują w public/vendor/ (bez CDN, zgodne z CSP i Dockerem),
// - public/vendor/ jest w .gitignore i powstaje automatycznie przy predev/prebuild.
import { build } from "esbuild";
import { copyFileSync, mkdirSync, rmSync, statSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const outDir = join(root, "public", "vendor");
const wasmSrc = join(root, "node_modules", "sql.js", "dist", "sql-wasm-browser.wasm");
const wasmDest = join(outDir, "sql-wasm.wasm");
const workerOut = join(outDir, "sql-worker.js");
const entry = join(outDir, "_entry-sql-worker.ts");

mkdirSync(outDir, { recursive: true });
copyFileSync(wasmSrc, wasmDest);

writeFileSync(
  entry,
  `import initSqlJs from "sql.js/dist/sql-wasm-browser.js";
import type { SqlJsStatic } from "sql.js";
import { executeSqlRequest } from "../../lib/practical/sqlEngine";
import type { SqlRunRequest } from "../../lib/practical/executor";

let sqlPromise: Promise<SqlJsStatic> | null = null;

function loadSql(): Promise<SqlJsStatic> {
  if (!sqlPromise) {
    sqlPromise = initSqlJs({
      locateFile: () => "/vendor/sql-wasm.wasm",
    });
  }
  return sqlPromise;
}

self.addEventListener("message", async (event: MessageEvent<{ id: number; req: SqlRunRequest }>) => {
  const { id, req } = event.data ?? {};
  if (typeof id !== "number" || !req) return;
  try {
    const SQL = await loadSql();
    const result = executeSqlRequest(SQL, req);
    self.postMessage({ id, ok: true, result });
  } catch (err) {
    const message = err instanceof Error ? err.message : "Nieznany błąd silnika SQL";
    self.postMessage({ id, ok: false, error: message });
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
    legalComments: "none",
  });
} finally {
  rmSync(entry, { force: true });
}

const workerKb = Math.round(statSync(workerOut).size / 1024);
const wasmKb = Math.round(statSync(wasmDest).size / 1024);
console.log(`[vendor] public/vendor/sql-worker.js — ${workerKb} KB, sql-wasm.wasm — ${wasmKb} KB`);
