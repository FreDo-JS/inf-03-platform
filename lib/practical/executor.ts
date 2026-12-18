// Wspólny kontrakt wykonania kodu praktycznego (SQL, a w Etapie 2 także PHP).
//
// Dlaczego osobny interfejs:
// dziś kod ucznia wykonujemy w 100% w przeglądarce (Web Worker + WebAssembly),
// dzięki czemu wdrożenie na VPS z Dockerem nie dokłada obciążenia RAM/CPU ani
// ryzyka wykonania cudzego kodu na serwerze. Jeśli w przyszłości do
// deploy/docker-compose.yml dojdzie opcjonalny, odizolowany kontener
// MariaDB/PHP, wystarczy dopiąć drugi adapter spełniający ten sam interfejs —
// bez zmian w formacie zadań, testach automatycznych ani komponentach IDE.

import type { ProjectFile } from "@/types/practical";

export type ExecutionBackend = "browser-wasm" | "docker-remote";

export type SqlCell = string | number | null;

export type SqlQueryTable = {
  columns: string[];
  rows: SqlCell[][];
};

export type SqlStatementOutcome = {
  /** Numer zapytania w skrypcie ucznia (od 1). */
  index: number;
  /** Oryginalna treść zapytania (bez końcowego średnika). */
  sql: string;
  ok: boolean;
  error?: string;
  /** Wynik tabelaryczny dla SELECT / SHOW / DESCRIBE / PRAGMA. */
  table?: SqlQueryTable;
  /** Liczba zmienionych wierszy dla INSERT / UPDATE / DELETE. */
  rowsAffected?: number;
  /** Informacja dodatkowa (np. dla symulowanych poleceń GRANT / CREATE USER). */
  note?: string;
};

export type SqlSchemaColumn = {
  name: string;
  type: string;
  pk: boolean;
  notNull: boolean;
};

export type SqlSchemaTable = {
  name: string;
  columns: SqlSchemaColumn[];
  rowCount: number;
  sampleRows: SqlCell[][];
};

export type SqlRunRequest = {
  /** Zrzut bazy startowej zadania (np. baza.sql). */
  schemaSql: string;
  /** Skrypt SQL napisany przez ucznia (np. kwerendy.sql). */
  querySql: string;
  /** Opcjonalne zapytanie sprawdzające stan bazy PO wykonaniu skryptu ucznia. */
  verifySql?: string;
  /** Limit czasu wykonania w ms (domyślnie 3000 ms). */
  timeoutMs?: number;
};

export type SqlRunResult = {
  ok: boolean;
  schemaError?: string;
  statements: SqlStatementOutcome[];
  schema: SqlSchemaTable[];
  verify?: SqlStatementOutcome;
  backend: ExecutionBackend;
  durationMs: number;
};

export interface SqlExecutor {
  readonly backend: ExecutionBackend;
  run(req: SqlRunRequest): Promise<SqlRunResult>;
}

export type PhpHttpMethod = "GET" | "POST";

export type PhpRunRequest = {
  /** Wszystkie pliki projektu ucznia (.php, .html, .css, .js, .sql, .txt). */
  files: readonly ProjectFile[];
  /** Uruchamiany plik PHP (np. "index.php"). */
  entry: string;
  /** Metoda żądania HTTP (domyślnie GET). */
  method?: PhpHttpMethod;
  /** Parametry adresu URL dla $_GET (np. "kat=1&sort=cena", bez wiodącego "?"). */
  query?: string;
  /** Pola formularza dla $_POST jako lista par (obsługuje także tablice np. opcje[]). */
  postFields?: ReadonlyArray<readonly [string, string]>;
  /** Ciasteczka przekazywane do PHP (np. PHPSESSID, własne setcookie). */
  cookies?: Record<string, string>;
  /** Plik bazy startowej (.sql). Brak = automatyczne wykrycie pliku baza.sql. */
  schemaFile?: string;
  /**
   * true (domyślnie) = świeża kopia bazy z schemaFile przed żądaniem;
   * false = zachowuje zmiany z poprzednich żądań (interaktywna praca z formularzami).
   */
  resetDb?: boolean;
  /** true = czyści pliki sesji PHP ($_SESSION) przed żądaniem. */
  resetSession?: boolean;
  /** true (domyślnie) = podąża za nagłówkiem Location (Post/Redirect/Get, maks. 5 skoków). */
  followRedirects?: boolean;
  /** Opcjonalne zapytanie SQL sprawdzające stan bazy PO wykonaniu żądania PHP. */
  verifySql?: string;
  /** true = dołącza aktualny stan tabel bazy (do zakładki „Stan bazy” w podglądzie). */
  inspectSchema?: boolean;
  /** Limit czasu wykonania skryptu w ms (domyślnie 5000 ms). */
  timeoutMs?: number;
};

export type PhpRunResult = {
  ok: boolean;
  status: number;
  html: string;
  errors: string[];
  headers: Record<string, string[]>;
  cookies: Record<string, string>;
  finalEntry: string;
  finalQuery: string;
  redirected: boolean;
  schema?: SqlSchemaTable[];
  verify?: SqlStatementOutcome;
  backend: ExecutionBackend;
  durationMs: number;
};

export interface PhpExecutor {
  readonly backend: ExecutionBackend;
  run(req: PhpRunRequest): Promise<PhpRunResult>;
  reset(): void;
}
