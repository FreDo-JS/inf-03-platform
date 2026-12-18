// Wspólny kontrakt wykonania kodu praktycznego (SQL, a w Etapie 2 także PHP).
//
// Dlaczego osobny interfejs:
// dziś kod ucznia wykonujemy w 100% w przeglądarce (Web Worker + WebAssembly),
// dzięki czemu wdrożenie na VPS z Dockerem nie dokłada obciążenia RAM/CPU ani
// ryzyka wykonania cudzego kodu na serwerze. Jeśli w przyszłości do
// deploy/docker-compose.yml dojdzie opcjonalny, odizolowany kontener
// MariaDB/PHP, wystarczy dopiąć drugi adapter spełniający ten sam interfejs —
// bez zmian w formacie zadań, testach automatycznych ani komponentach IDE.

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
