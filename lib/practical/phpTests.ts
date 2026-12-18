// Ocenianie testów automatycznych PHP (`php_request`).
//
// Wspólny moduł dla przeglądarki (lib/practical/runner.ts) i dla testów
// weryfikacyjnych w Node (tests/sql/praktyka-php.mjs). Działa na dowolnym
// adapterze PhpExecutor (WASM w przeglądarce lub przyszły kontener Docker).

import type { PhpExecutor } from "@/lib/practical/executor";
import { canonicalCell } from "@/lib/practical/sqlDialect";
import type { PhpRequestTest, ProjectFile } from "@/types/practical";

export type PhpTestOutcome = { passed: boolean; message: string };

function matchBody(
  html: string,
  mode: "contains" | "not_contains" | "regex",
  value: string,
  ignoreCase: boolean,
): { ok: boolean; detail: string } {
  if (mode === "regex") {
    let re: RegExp;
    try {
      re = new RegExp(value, ignoreCase ? "i" : "");
    } catch {
      return { ok: false, detail: `Nieprawidłowe wyrażenie regularne w teście: ${value}` };
    }
    const matched = re.test(html);
    return matched
      ? { ok: true, detail: `Odpowiedź pasuje do wzorca „${value}”.` }
      : { ok: false, detail: `Odpowiedź HTML nie pasuje do wzorca „${value}”.` };
  }

  const hay = ignoreCase ? html.toLowerCase() : html;
  const needle = ignoreCase ? value.toLowerCase() : value;
  const found = hay.includes(needle);
  if (mode === "not_contains") {
    return found
      ? { ok: false, detail: `Odpowiedź HTML zawiera „${value}”, a nie powinna.` }
      : { ok: true, detail: `Brak „${value}” w odpowiedzi — zgodnie z wymaganiem.` };
  }
  return found
    ? { ok: true, detail: `Odpowiedź HTML zawiera „${value}”.` }
    : { ok: false, detail: `W odpowiedzi HTML nie znaleziono „${value}”.` };
}

export async function runPhpAutoTest(
  files: readonly ProjectFile[],
  test: PhpRequestTest,
  executor: PhpExecutor,
): Promise<PhpTestOutcome> {
  if (!files.some((f) => f.name === test.page)) {
    return { passed: false, message: `Brak pliku ${test.page} w pracy.` };
  }

  if (test.schemaFile && !files.some((f) => f.name === test.schemaFile)) {
    return { passed: false, message: `Brak pliku bazy startowej ${test.schemaFile} w zadaniu.` };
  }

  const postFields: Array<[string, string]> = test.postData
    ? Object.entries(test.postData).map(([k, v]) => [k, String(v)])
    : [];

  const res = await executor.run({
    files,
    entry: test.page,
    method: test.method ?? "GET",
    query: test.query,
    postFields,
    schemaFile: test.schemaFile,
    resetDb: true,
    resetSession: true,
    followRedirects: test.followRedirects !== false,
    verifySql: test.checkSql?.trim() ? test.checkSql : undefined,
  });

  if (!res.ok) {
    const firstErr = res.errors[0] ?? `Skrypt ${test.page} zakończył się błędem (HTTP ${res.status}).`;
    return { passed: false, message: `Błąd PHP (${test.page}): ${firstErr}` };
  }

  const checks: string[] = [];

  if (test.bodyMode && test.bodyValue) {
    const bodyCheck = matchBody(res.html, test.bodyMode, test.bodyValue, test.ignoreCase === true);
    if (!bodyCheck.ok) {
      return { passed: false, message: bodyCheck.detail };
    }
    checks.push(bodyCheck.detail);
  }

  if (test.checkSql && test.checkSql.trim().length > 0) {
    if (!res.verify) {
      return { passed: false, message: "Zapytanie sprawdzające stan bazy nie wykonało się." };
    }
    if (!res.verify.ok) {
      return {
        passed: false,
        message: `Błąd zapytania sprawdzającego bazę: ${res.verify.error ?? "nieznany błąd"}`,
      };
    }
    const firstRow = res.verify.table?.rows[0];
    if (!firstRow || firstRow.length === 0) {
      return { passed: false, message: "Zapytanie sprawdzające stan bazy nie zwróciło żadnego wiersza." };
    }
    const actualCell = firstRow[0] ?? null;
    const actualLabel = actualCell === null ? "NULL" : String(actualCell);
    const expected = test.expectedSqlValue ?? "";
    if (canonicalCell(actualCell) !== canonicalCell(expected)) {
      return {
        passed: false,
        message: `Stan bazy po żądaniu ${test.method ?? "GET"} ${test.page} niezgodny: oczekiwano „${expected}”, otrzymano „${actualLabel}”.`,
      };
    }
    checks.push(`Stan bazy zgodny (${actualLabel}).`);
  }

  if (checks.length === 0) {
    return {
      passed: true,
      message: `Skrypt ${test.page} wykonał się poprawnie (HTTP ${res.status}).`,
    };
  }
  return { passed: true, message: checks.join(" ") };
}
