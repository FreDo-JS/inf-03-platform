"use client";

// Adapter uruchamiający PHP w przeglądarce przez dedykowany Web Worker z WASM
// (/vendor/php-worker.js + /vendor/php-8.3.wasm).
//
// Dlaczego osobny Web Worker:
// - nieskończona pętla w kodzie ucznia (`while (true) {}`) nie zawiesi karty
//   przeglądarki — po timeoutMs ubijamy worker przez worker.terminate() i przy
//   kolejnym żądaniu wstaje czysty;
// - worker ma własny nagłówek CSP ('wasm-unsafe-eval' w next.config.ts),
//   więc główna aplikacja zachowuje ścisłe CSP z nonce bez wyjątków pod WASM;
// - po pierwszym załadowaniu binarnego .wasm (~6,9 MB po gzipie, zcache'owane
//   lokalnie z /vendor/) każde kolejne uruchomienie trwa kilkadziesiąt ms.

import type { PhpExecutor, PhpRunRequest, PhpRunResult } from "@/lib/practical/executor";

const WORKER_URL = "/vendor/php-worker.js";
const DEFAULT_RUN_TIMEOUT_MS = 6000;
/** Pierwsze pobranie i kompilacja PHP-WASM w pracowni szkolnej może chwilę potrwać. */
const BOOT_TIMEOUT_MS = 45000;

type WorkerResponse =
  | { type: "ready" }
  | { type: "result"; id: number; ok: true; result: PhpRunResult }
  | { type: "result"; id: number; ok: false; error: string };

class BrowserPhpExecutor implements PhpExecutor {
  readonly backend = "browser-wasm" as const;
  private worker: Worker | null = null;
  private bootPromise: Promise<void> | null = null;
  private nextId = 1;
  private queue: Promise<unknown> = Promise.resolve();

  reset(): void {
    if (this.worker) {
      this.worker.terminate();
      this.worker = null;
    }
    this.bootPromise = null;
  }

  private ensureReady(): Promise<Worker> {
    if (this.worker && this.bootPromise) {
      return this.bootPromise.then(() => {
        if (!this.worker) throw new Error("Silnik PHP został zrestartowany.");
        return this.worker;
      });
    }

    const worker = new Worker(WORKER_URL);
    this.worker = worker;

    this.bootPromise = new Promise<void>((resolve, reject) => {
      let settled = false;
      const done = (err?: Error) => {
        if (settled) return;
        settled = true;
        window.clearTimeout(timer);
        worker.removeEventListener("message", onMsg);
        worker.removeEventListener("error", onErr);
        if (err) {
          this.reset();
          reject(err);
        } else {
          resolve();
        }
      };

      const onMsg = (event: MessageEvent<WorkerResponse>) => {
        if (event.data?.type === "ready") {
          done();
        }
      };

      const onErr = (event: ErrorEvent) => {
        done(
          new Error(
            event.message
              ? `Błąd ładowania silnika PHP: ${event.message}`
              : "Nie udało się załadować silnika PHP (/vendor/php-worker.js). Uruchom npm run vendor.",
          ),
        );
      };

      const timer = window.setTimeout(() => {
        done(new Error("Przekroczono czas uruchamiania silnika PHP-WASM (45 s). Odśwież stronę i spróbuj ponownie."));
      }, BOOT_TIMEOUT_MS);

      worker.addEventListener("message", onMsg);
      worker.addEventListener("error", onErr);
      worker.postMessage({ type: "init" });
    });

    return this.bootPromise.then(() => {
      if (!this.worker) throw new Error("Silnik PHP nie jest gotowy.");
      return this.worker;
    });
  }

  run(req: PhpRunRequest): Promise<PhpRunResult> {
    const task = this.queue.then(() => this.runOnce(req));
    this.queue = task.catch(() => undefined);
    return task;
  }

  private async runOnce(req: PhpRunRequest): Promise<PhpRunResult> {
    const started = Date.now();
    const timeoutMs = req.timeoutMs ?? DEFAULT_RUN_TIMEOUT_MS;
    const baseCookies = { ...(req.cookies ?? {}) };

    let worker: Worker;
    try {
      worker = await this.ensureReady();
    } catch (err) {
      return {
        ok: false,
        status: 500,
        html: "",
        errors: [err instanceof Error ? err.message : "Nie udało się uruchomić silnika PHP."],
        headers: {},
        cookies: baseCookies,
        finalEntry: req.entry,
        finalQuery: req.query ?? "",
        redirected: false,
        backend: this.backend,
        durationMs: Date.now() - started,
      };
    }

    const id = this.nextId++;

    return new Promise<PhpRunResult>((resolve) => {
      let settled = false;

      const finish = (result: PhpRunResult) => {
        if (settled) return;
        settled = true;
        window.clearTimeout(timer);
        worker.removeEventListener("message", onMessage);
        worker.removeEventListener("error", onError);
        resolve(result);
      };

      const onMessage = (event: MessageEvent<WorkerResponse>) => {
        const data = event.data;
        if (!data || data.type !== "result" || data.id !== id) return;
        if (data.ok) {
          finish(data.result);
        } else {
          finish({
            ok: false,
            status: 500,
            html: "",
            errors: [data.error],
            headers: {},
            cookies: baseCookies,
            finalEntry: req.entry,
            finalQuery: req.query ?? "",
            redirected: false,
            backend: this.backend,
            durationMs: Date.now() - started,
          });
        }
      };

      const onError = (event: ErrorEvent) => {
        this.reset();
        finish({
          ok: false,
          status: 500,
          html: "",
          errors: [event.message || "Nieoczekiwany błąd silnika PHP-WASM."],
          headers: {},
          cookies: baseCookies,
          finalEntry: req.entry,
          finalQuery: req.query ?? "",
          redirected: false,
          backend: this.backend,
          durationMs: Date.now() - started,
        });
      };

      const timer = window.setTimeout(() => {
        this.reset();
        finish({
          ok: false,
          status: 504,
          html: "",
          errors: [
            `Przekroczono limit czasu wykonania skryptu PHP (${Math.round(timeoutMs / 1000)} s). Sprawdź, czy kod nie ma nieskończonej pętli.`,
          ],
          headers: {},
          cookies: baseCookies,
          finalEntry: req.entry,
          finalQuery: req.query ?? "",
          redirected: false,
          backend: this.backend,
          durationMs: timeoutMs,
        });
      }, timeoutMs);

      worker.addEventListener("message", onMessage);
      worker.addEventListener("error", onError);
      worker.postMessage({ type: "run", id, req });
    });
  }
}

let singleton: PhpExecutor | null = null;

/**
 * Zwraca aktywny silnik wykonania PHP.
 *
 * Dziś działa lokalnie w Web Workerze (PHP 8.3 WASM + SQLite3 + nakładka mysqli),
 * więc nie obciąża VPS ani nie wykonuje kodu ucznia na serwerze. W przyszłości,
 * gdyby w deploy/docker-compose.yml doszedł opcjonalny kontener PHP/MariaDB,
 * wystarczy podmienić tutaj implementację na adapter `DockerPhpExecutor`.
 */
export function getPhpExecutor(): PhpExecutor {
  if (!singleton) {
    singleton = new BrowserPhpExecutor();
  }
  return singleton;
}
