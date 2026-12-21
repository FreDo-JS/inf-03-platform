"use client";

// Silnik testów automatycznych.
//
// Uruchamiany w przeglądarce NAUCZYCIELA (panel Prace) oraz lokalnie w trybie
// ćwiczeń — nie wykonujemy cudzego kodu na serwerze. Każdy test DOM dostaje
// świeży iframe (sandbox bez allow-same-origin) z prywatnym kanałem MessageChannel
// i limitem czasu.

import { prepareReactProject } from "@/lib/practical/jsx";
import { withTaskAssets } from "@/lib/practical/assets";
import { getPhpExecutor } from "@/lib/practical/phpExecutor";
import { enforceTaskSchemaFiles, runPhpAutoTest } from "@/lib/practical/phpTests";
import { SANDBOX_URL, buildPreviewDocument, hasRawHtmlDoctype, writeToSandbox } from "@/lib/practical/preview";
import { buildRunnerScript } from "@/lib/practical/runnerScript";
import { getSqlExecutor } from "@/lib/practical/sqlExecutor";
import { runSqlAutoTest } from "@/lib/practical/sqlTests";
import { SCRIPT_TEST_TYPES, type AutoResult, type AutoTest, type PracticalRuntime, type ProjectFile } from "@/types/practical";

// Zadania reactowe potrzebują więcej czasu: dochodzi zamontowanie aplikacji.
const TEST_TIMEOUT_MS = 5000;
const TEST_TIMEOUT_REACT_MS = 8000;

type FrameResult = { passed: boolean; message: string };

function newToken(): string {
  const buf = new Uint8Array(16);
  crypto.getRandomValues(buf);
  return Array.from(buf, (b) => b.toString(16).padStart(2, "0")).join("");
}

/**
 * Uruchamia jeden test w izolowanym iframe z prywatnym kanałem MessageChannel.
 * Zawsze rozwiązuje się (błąd = 0 pkt).
 */
async function runInFrame(
  files: readonly ProjectFile[],
  test: AutoTest,
  page: string,
  runtime: PracticalRuntime,
  preludeScript: string,
): Promise<FrameResult> {
  const frameId = `rt-${newToken().slice(0, 12)}`;
  const initToken = newToken();
  const scriptsDisabled = !SCRIPT_TEST_TYPES.includes(test.type) && runtime !== "react";
  const limit = runtime === "react" ? TEST_TIMEOUT_REACT_MS : TEST_TIMEOUT_MS;
  const rawHtml = files.find((f) => f.name === page)?.content ?? "";
  const hasRawDoctype = hasRawHtmlDoctype(rawHtml);

  const built = buildPreviewDocument(files, page, {
    frameId,
    extraScript: buildRunnerScript({ initToken, hasRawDoctype }),
    disableStudentScripts: scriptsDisabled,
    preludeScript,
  });

  const channel = new MessageChannel();
  const frame = document.createElement("iframe");
  frame.setAttribute("title", `Sprawdzanie: ${test.name}`);
  frame.setAttribute("aria-hidden", "true");
  const viewport = "viewport" in test && typeof test.viewport === "number" ? Math.round(test.viewport) : 1024;
  frame.style.cssText = `position:fixed;left:-10000px;top:0;width:${viewport}px;height:768px;border:0;visibility:hidden`;
  frame.src = SANDBOX_URL;

  return new Promise<FrameResult>((resolve) => {
    let done = false;
    let sandboxMounted = false;
    let requested = false;
    let firstResult: FrameResult | null = null;
    let settle: number | undefined;

    const finish = (result: FrameResult) => {
      if (done) return;
      done = true;
      window.clearTimeout(timeout);
      window.clearTimeout(settle);
      window.removeEventListener("message", onWindowMessage);
      channel.port1.onmessage = null;
      try {
        channel.port1.close();
      } catch {
        /* port zamknięty */
      }
      frame.remove();
      resolve(result);
    };

    // Odbiór jednorazowego "sandbox-ready" z /sandbox.html (ten sam origin)
    const onWindowMessage = (event: MessageEvent) => {
      if (event.source !== frame.contentWindow) return;
      if (event.origin !== window.location.origin) return;
      const data: unknown = event.data;
      if (typeof data !== "object" || data === null) return;
      const msg = data as { source?: unknown; type?: unknown };
      if (msg.source !== "inf03-preview" || msg.type !== "sandbox-ready") return;
      if (sandboxMounted) return;
      sandboxMounted = true;
      writeToSandbox(frame, built.html, { initToken, port: channel.port2 });
    };

    // Cała komunikacja testowa odbywa się WYŁĄCZNIE przez prywatny MessageChannel
    channel.port1.onmessage = (event: MessageEvent) => {
      const data: unknown = event.data;
      if (typeof data !== "object" || data === null) return;
      const msg = data as { type?: unknown; payload?: unknown };

      if (msg.type === "runner-ready") {
        if (requested) return;
        requested = true;
        channel.port1.postMessage({ type: "run-test", test, runtime });
      } else if (msg.type === "test-result") {
        if (!requested) {
          finish({ passed: false, message: "Wykryto próbę podszycia się pod wynik testu — test niezaliczony." });
          return;
        }
        const payload = msg.payload as { passed?: unknown; message?: unknown } | null;
        const result: FrameResult = {
          passed: payload?.passed === true,
          message: typeof payload?.message === "string" ? payload.message.slice(0, 500) : "",
        };
        if (firstResult === null) {
          firstResult = result;
          if (scriptsDisabled) {
            finish(result);
          } else {
            settle = window.setTimeout(() => finish(result), 150);
          }
        } else {
          finish({
            passed: false,
            message: "Wykryto dwa różne wyniki tego samego testu (próba manipulacji) — test niezaliczony.",
          });
        }
      }
    };

    const timeout = window.setTimeout(
      () => finish({ passed: false, message: `Test przekroczył limit czasu (${limit / 1000} s).` }),
      limit,
    );

    window.addEventListener("message", onWindowMessage);
    document.body.appendChild(frame);
  });
}

function textMatches(actual: string, mode: "equals" | "contains" | "regex", expected: string, ignoreCase: boolean): boolean {
  if (mode === "regex") {
    try {
      return new RegExp(expected, ignoreCase ? "i" : "").test(actual);
    } catch {
      return false;
    }
  }
  const a = ignoreCase ? actual.toLowerCase() : actual;
  const b = ignoreCase ? expected.toLowerCase() : expected;
  return mode === "contains" ? a.includes(b) : a === b;
}

/** Testy na samym źródle pliku — bez ładowania strony, więc bez żadnego kodu ucznia. */
function runFileTest(
  files: readonly ProjectFile[],
  test: Extract<AutoTest, { type: "file_not_empty" | "file_content" }>,
): FrameResult {
  const file = files.find((f) => f.name === test.file);
  if (!file) return { passed: false, message: `Brak pliku ${test.file} w pracy.` };
  if (test.type === "file_content") {
    const found = textMatches(file.content, test.mode, test.value, test.ignoreCase === true);
    const passed = test.negate === true ? !found : found;
    const wanted = test.negate === true ? "nie powinien zawierać" : "powinien zawierać";
    return {
      passed,
      message: `Plik ${test.file} ${wanted} „${test.value}”: ${found ? "znaleziono" : "nie znaleziono"}.`,
    };
  }
  const length = file.content.trim().length;
  return length > 0
    ? { passed: true, message: `Plik ${test.file} ma treść (${length} znaków).` }
    : { passed: false, message: `Plik ${test.file} jest pusty.` };
}

/**
 * Sprawdzenie kodu źródłowego. Działa na oryginalnej treści pliku — nie na
 * wersji przepisanej dla piaskownicy — bo pytamy o to, co uczeń napisał.
 */
function runSourceTest(
  files: readonly ProjectFile[],
  test: Extract<AutoTest, { type: "source_matches" }>,
): FrameResult {
  const file = files.find((f) => f.name === test.file);
  if (!file) return { passed: false, message: `Brak pliku ${test.file} w pracy.` };

  const kod = test.ignoreCase === true ? file.content.toLowerCase() : file.content;
  const szukane = test.ignoreCase === true ? test.value.toLowerCase() : test.value;

  if (test.mode === "regex") {
    let re: RegExp;
    try {
      re = new RegExp(test.value, test.ignoreCase === true ? "i" : "");
    } catch {
      return { passed: false, message: `Nieprawidłowe wyrażenie regularne w definicji testu: ${test.value}` };
    }
    return re.test(file.content)
      ? { passed: true, message: `${test.file}: wzorzec „${test.value}” znaleziony.` }
      : { passed: false, message: `${test.file}: nie znaleziono wzorca „${test.value}”.` };
  }

  const jest = kod.includes(szukane);
  if (test.mode === "not_contains") {
    return jest
      ? { passed: false, message: `${test.file}: kod zawiera „${test.value}”, a nie powinien.` }
      : { passed: true, message: `${test.file}: brak „${test.value}” — zgodnie z wymaganiem.` };
  }
  return jest
    ? { passed: true, message: `${test.file}: znaleziono „${test.value}”.` }
    : { passed: false, message: `${test.file}: nie znaleziono „${test.value}”.` };
}

export type RunProgress = { done: number; total: number; current: string };

/** Uruchamia komplet testów po kolei i zwraca wyniki z punktacją. */
export async function runAutoTests(
  studentFiles: readonly ProjectFile[],
  tests: readonly AutoTest[],
  onProgress?: (p: RunProgress) => void,
  runtime: PracticalRuntime = "html",
  taskFiles?: readonly ProjectFile[],
): Promise<AutoResult[]> {
  const results: AutoResult[] = [];
  // Obrazy zawsze z zadania — podmieniony obraz w zapisanej pracy nie wpłynie na wynik.
  const files = withTaskAssets(studentFiles, taskFiles);

  // Izolacja między kolejnymi pracami w sprawdzaniu zbiorczym:
  // dla zadań PHP zawsze startujemy na świeżym Web Workerze PHP-WASM.
  const usesPhp = runtime === "php" || tests.some((t) => t.type === "php_request");
  if (usesPhp) {
    getPhpExecutor().reset();
  }

  let runFiles: readonly ProjectFile[] = files;
  let prelude = "";
  let prepareError: string | null = null;
  if (runtime === "react") {
    const prepared = await prepareReactProject(files);
    prepareError = prepared.error;
    if (prepared.error === null) {
      runFiles = prepared.files;
      prelude = prepared.prelude;
    }
  }

  // Kesz wyrenderowanych stron .php dla domyślnego GET (zawsze z wzorcowym baza.sql z taskFiles)
  const phpEffectiveFiles = enforceTaskSchemaFiles(files, taskFiles);
  const phpRenderCache = new Map<string, { ok: boolean; html: string; error?: string }>();
  const renderPhpPage = async (page: string): Promise<{ ok: boolean; html: string; error?: string }> => {
    const cached = phpRenderCache.get(page);
    if (cached) return cached;
    const res = await getPhpExecutor().run({
      files: phpEffectiveFiles,
      entry: page,
      method: "GET",
      resetDb: true,
      resetSession: true,
    });
    const entry = res.ok
      ? { ok: true, html: res.html }
      : { ok: false, html: "", error: res.errors[0] ?? `Błąd wykonania ${page} (HTTP ${res.status}).` };
    phpRenderCache.set(page, entry);
    return entry;
  };

  for (const [index, test] of tests.entries()) {
    onProgress?.({ done: index, total: tests.length, current: test.name });

    let outcome: FrameResult;
    try {
      if (test.type === "file_not_empty" || test.type === "file_content") {
        outcome = runFileTest(files, test);
      } else if (test.type === "source_matches") {
        outcome = runSourceTest(files, test);
      } else if (test.type === "sql_query_result" || test.type === "sql_db_state") {
        outcome = await runSqlAutoTest(files, test, getSqlExecutor(), taskFiles);
      } else if (test.type === "php_request") {
        outcome = await runPhpAutoTest(files, test, getPhpExecutor(), taskFiles);
      } else if (prepareError !== null) {
        outcome = { passed: false, message: prepareError };
      } else {
        const page = "page" in test ? test.page : "";
        if (!files.some((f) => f.name === page)) {
          outcome = { passed: false, message: `Brak pliku ${page} w pracy.` };
        } else if (runtime === "php" && page.endsWith(".php")) {
          const rendered = await renderPhpPage(page);
          if (!rendered.ok) {
            outcome = { passed: false, message: `Błąd PHP (${page}): ${rendered.error ?? "błąd wykonania"}` };
          } else {
            const renderedFiles = files.map((f) => (f.name === page ? { ...f, content: rendered.html } : f));
            outcome = await runInFrame(renderedFiles, test, page, runtime, prelude);
          }
        } else {
          outcome = await runInFrame(runFiles, test, page, runtime, prelude);
        }
      }
    } catch (e) {
      outcome = { passed: false, message: `Błąd sprawdzania: ${e instanceof Error ? e.message : "nieznany"}` };
    }

    results.push({
      id: test.id,
      passed: outcome.passed,
      points: outcome.passed ? test.points : 0,
      message: outcome.message,
    });
  }

  onProgress?.({ done: tests.length, total: tests.length, current: "" });
  return results;
}
