"use client";

// Adapter uruchamiający SQL w przeglądarce przez dedykowany Web Worker z WASM
// (/vendor/sql-worker.js + /vendor/sql-wasm.wasm).
//
// Dlaczego Web Worker z twardym limitem czasu:
// - zapytanie z pętlą rekurencyjną (WITH RECURSIVE) albo gigantycznym iloczynem
//   kartezjańskim nie zamrozi karty egzaminu — po timeoutMs ubijamy worker
//   przez worker.terminate() i przy kolejnym uruchomieniu wstaje świeży;
// - worker ma własny nagłówek CSP ('wasm-unsafe-eval' w next.config.ts),
//   więc główna aplikacja zachowuje ścisłe CSP z nonce bez wyjątków pod WASM.

import type { SqlExecutor, SqlRunRequest, SqlRunResult } from "@/lib/practical/executor";

const WORKER_URL = "/vendor/sql-worker.js";
const DEFAULT_TIMEOUT_MS = 4000;

type WorkerResponse =
  | { id: number; ok: true; result: SqlRunResult }
  | { id: number; ok: false; error: string };

class BrowserSqlExecutor implements SqlExecutor {
  readonly backend = "browser-wasm" as const;
  private worker: Worker | null = null;
  private nextId = 1;
  private queue: Promise<unknown> = Promise.resolve();

  private ensureWorker(): Worker {
    if (!this.worker) {
      this.worker = new Worker(WORKER_URL);
    }
    return this.worker;
  }

  private resetWorker(): void {
    if (this.worker) {
      this.worker.terminate();
      this.worker = null;
    }
  }

  run(req: SqlRunRequest): Promise<SqlRunResult> {
    // Kolejkujemy wywołania po jednym, żeby timeout jednego zapytania nie zrywał
    // innego i żeby zużycie RAM w przeglądarce było przewidywalne.
    const task = this.queue.then(() => this.runOnce(req));
    this.queue = task.catch(() => undefined);
    return task;
  }

  private runOnce(req: SqlRunRequest): Promise<SqlRunResult> {
    const timeoutMs = req.timeoutMs ?? DEFAULT_TIMEOUT_MS;
    const id = this.nextId++;

    return new Promise<SqlRunResult>((resolve) => {
      let settled = false;
      let worker: Worker;

      try {
        worker = this.ensureWorker();
      } catch (err) {
        resolve({
          ok: false,
          schemaError: `Nie udało się uruchomić silnika SQL w przeglądarce: ${err instanceof Error ? err.message : "nieznany błąd"}`,
          statements: [],
          schema: [],
          backend: this.backend,
          durationMs: 0,
        });
        return;
      }

      const finish = (result: SqlRunResult) => {
        if (settled) return;
        settled = true;
        window.clearTimeout(timer);
        worker.removeEventListener("message", onMessage);
        worker.removeEventListener("error", onError);
        resolve(result);
      };

      const onMessage = (event: MessageEvent<WorkerResponse>) => {
        const data = event.data;
        if (!data || data.id !== id) return;
        if (data.ok) {
          finish(data.result);
        } else {
          finish({
            ok: false,
            schemaError: data.error,
            statements: [],
            schema: [],
            backend: this.backend,
            durationMs: 0,
          });
        }
      };

      const onError = (event: ErrorEvent) => {
        this.resetWorker();
        finish({
          ok: false,
          schemaError: event.message
            ? `Błąd silnika SQL: ${event.message}`
            : "Nie udało się załadować silnika SQL (/vendor/sql-worker.js). Uruchom npm run vendor.",
          statements: [],
          schema: [],
          backend: this.backend,
          durationMs: 0,
        });
      };

      const timer = window.setTimeout(() => {
        this.resetWorker();
        finish({
          ok: false,
          schemaError: `Przekroczono limit czasu wykonania SQL (${Math.round(timeoutMs / 1000)} s). Sprawdź, czy zapytanie nie tworzy pętli lub zbyt dużego złączenia.`,
          statements: [],
          schema: [],
          backend: this.backend,
          durationMs: timeoutMs,
        });
      }, timeoutMs);

      worker.addEventListener("message", onMessage);
      worker.addEventListener("error", onError);
      worker.postMessage({ id, req });
    });
  }
}

let singleton: SqlExecutor | null = null;

/**
 * Zwraca aktywny silnik wykonania SQL.
 *
 * Dziś zawsze używa lokalnego Web Workera z WASM (0 zasobów na VPS).
 * W przyszłości, gdy w deploy/docker-compose.yml pojawi się opcjonalny kontener
 * MariaDB, to jedyne miejsce do podpięcia adaptera `DockerSqlExecutor`.
 */
export function getSqlExecutor(): SqlExecutor {
  if (!singleton) {
    singleton = new BrowserSqlExecutor();
  }
  return singleton;
}
