// Rdzeń wykonania skryptów SQL na silniku sql.js (SQLite w WebAssembly).
//
// Wspólny dla Web Workera w przeglądarce (public/vendor/sql-worker.js) i dla
// testów jednostkowych w Node — zero zależności od przeglądarki ani od Next.js.

import type { Database, SqlJsStatic, SqlValue } from "sql.js";
import type {
  SqlCell,
  SqlQueryTable,
  SqlRunRequest,
  SqlRunResult,
  SqlSchemaColumn,
  SqlSchemaTable,
  SqlStatementOutcome,
} from "@/lib/practical/executor";
import {
  registerMysqlFunctions,
  splitSqlStatements,
  translateMysqlStatement,
} from "@/lib/practical/sqlDialect";

const MAX_ROWS_PER_RESULT = 2000;
const MAX_CELL_CHARS = 10_000;
const MAX_CELLS_PER_RESULT = 40_000;
const MAX_STATEMENTS = 60;
const SAMPLE_ROWS_LIMIT = 5;

function toCell(v: SqlValue): SqlCell {
  if (v === null || v === undefined) return null;
  if (typeof v === "number") return v;
  if (typeof v === "string") {
    return v.length > MAX_CELL_CHARS ? `${v.slice(0, MAX_CELL_CHARS)}…` : v;
  }
  if (v instanceof Uint8Array) return `[BLOB ${v.byteLength} B]`;
  const s = String(v);
  return s.length > MAX_CELL_CHARS ? `${s.slice(0, MAX_CELL_CHARS)}…` : s;
}

function formatSqlError(err: unknown): string {
  const raw = err instanceof Error ? err.message : String(err);
  // Krótkie, przyjazne podpowiedzi dla najczęstszych błędów SQLite
  if (/no such table:\s*(.+)/i.test(raw)) {
    const m = raw.match(/no such table:\s*(.+)/i);
    return `Nie istnieje tabela: ${m?.[1] ?? raw}`;
  }
  if (/no such column:\s*(.+)/i.test(raw)) {
    const m = raw.match(/no such column:\s*(.+)/i);
    return `Nie istnieje kolumna: ${m?.[1] ?? raw}`;
  }
  if (/syntax error/i.test(raw)) {
    return `Błąd składni SQL: ${raw}`;
  }
  return raw;
}

function runSingleStatement(
  db: Database,
  rawSql: string,
  index: number,
  allowPrivileged = false,
): SqlStatementOutcome | null {
  const translated = translateMysqlStatement(rawSql);
  if (translated.kind === "skip") return null;
  if (translated.kind === "blocked") {
    if (!allowPrivileged) {
      return { index, sql: rawSql, ok: false, error: translated.error };
    }
    return { index, sql: rawSql, ok: false, error: translated.error };
  }
  if (translated.kind === "simulated") {
    return { index, sql: rawSql, ok: true, note: translated.note };
  }

  try {
    const stmt = db.prepare(translated.sql);
    try {
      const columns = stmt.getColumnNames();
      if (columns.length > 0) {
        const rows: SqlCell[][] = [];
        let totalCells = 0;
        let truncated = false;
        while (stmt.step()) {
          if (rows.length >= MAX_ROWS_PER_RESULT || totalCells >= MAX_CELLS_PER_RESULT) {
            truncated = true;
            break;
          }
          const row = stmt.get().map(toCell);
          totalCells += row.length;
          rows.push(row);
        }
        const table: SqlQueryTable = { columns, rows };
        return {
          index,
          sql: rawSql,
          ok: true,
          table,
          ...(truncated ? { note: `Wynik ograniczono do ${rows.length} wierszy.` } : {}),
        };
      }
      // Instrukcja bez kolumn wynikowych (INSERT / UPDATE / DELETE / DDL)
      stmt.step();
      return {
        index,
        sql: rawSql,
        ok: true,
        rowsAffected: db.getRowsModified(),
      };
    } finally {
      stmt.free();
    }
  } catch (err) {
    return {
      index,
      sql: rawSql,
      ok: false,
      error: formatSqlError(err),
    };
  }
}

function quoteIdent(name: string): string {
  return `"${name.replace(/"/g, '""')}"`;
}

function inspectSchema(db: Database): SqlSchemaTable[] {
  const tables: SqlSchemaTable[] = [];
  const res = db.exec(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
  );
  const tableNames = (res[0]?.values ?? [])
    .map((row) => (typeof row[0] === "string" ? row[0] : null))
    .filter((n): n is string => n !== null);

  for (const name of tableNames) {
    const q = quoteIdent(name);
    const infoRes = db.exec(`PRAGMA table_info(${q})`);
    const columns: SqlSchemaColumn[] = (infoRes[0]?.values ?? []).map((row) => ({
      name: String(row[1] ?? ""),
      type: String(row[2] ?? ""),
      notNull: Number(row[3] ?? 0) === 1,
      pk: Number(row[5] ?? 0) > 0,
    }));

    const countRes = db.exec(`SELECT COUNT(*) FROM ${q}`);
    const rowCount = Number(countRes[0]?.values[0]?.[0] ?? 0);

    const sampleRes = db.exec(`SELECT * FROM ${q} LIMIT ${SAMPLE_ROWS_LIMIT}`);
    const sampleRows: SqlCell[][] = (sampleRes[0]?.values ?? []).map((r) => r.map(toCell));

    tables.push({ name, columns, rowCount, sampleRows });
  }
  return tables;
}

/**
 * Wykonuje bazę startową + zapytania ucznia + opcjonalne zapytanie weryfikujące
 * na świeżej, izolowanej bazie SQLite w pamięci RAM.
 */
export function executeSqlRequest(SQL: SqlJsStatic, req: SqlRunRequest): SqlRunResult {
  const started = Date.now();
  const db = new SQL.Database();

  try {
    registerMysqlFunctions(db);

    // 1. Baza startowa zadania (z wyłączonymi FK na czas importu, jak w zrzutach phpMyAdmin)
    if (req.schemaSql.trim().length > 0) {
      const schemaStmts = splitSqlStatements(req.schemaSql);
      for (const raw of schemaStmts) {
        const translated = translateMysqlStatement(raw);
        if (translated.kind !== "sql") continue;
        try {
          db.run(translated.sql);
        } catch (err) {
          return {
            ok: false,
            schemaError: `Błąd w bazie startowej: ${formatSqlError(err)}`,
            statements: [],
            schema: [],
            backend: "browser-wasm",
            durationMs: Date.now() - started,
          };
        }
      }
    }

    // Włączamy pilnowanie kluczy obcych dla zapytań ucznia
    try {
      db.run("PRAGMA foreign_keys = ON;");
    } catch {
      /* starsza wersja SQLite lub brak wsparcia */
    }

    // 2. Zapytania ucznia
    const rawStatements = splitSqlStatements(req.querySql);
    const statements: SqlStatementOutcome[] = [];
    let visibleIdx = 0;

    for (const raw of rawStatements) {
      if (visibleIdx >= MAX_STATEMENTS) {
        statements.push({
          index: visibleIdx + 1,
          sql: raw,
          ok: false,
          error: `Przekroczono limit ${MAX_STATEMENTS} zapytań w jednym pliku.`,
        });
        break;
      }
      const outcome = runSingleStatement(db, raw, visibleIdx + 1);
      if (outcome !== null) {
        visibleIdx += 1;
        statements.push(outcome);
      }
    }

    // 3. Opcjonalne zapytanie weryfikujące (dla testu sql_db_state)
    let verify: SqlStatementOutcome | undefined;
    if (req.verifySql && req.verifySql.trim().length > 0) {
      const verifyStmts = splitSqlStatements(req.verifySql);
      let vIdx = 0;
      for (const raw of verifyStmts) {
        const out = runSingleStatement(db, raw, vIdx + 1);
        if (out !== null) {
          vIdx += 1;
          verify = out;
        }
      }
    }

    const schema = inspectSchema(db);
    const allOk = statements.every((s) => s.ok) && (verify ? verify.ok : true);

    return {
      ok: allOk,
      statements,
      schema,
      ...(verify ? { verify } : {}),
      backend: "browser-wasm",
      durationMs: Date.now() - started,
    };
  } finally {
    db.close();
  }
}

/**
 * Tworzy świeżą bazę SQLite w buforze binarnym na podstawie zrzutu MySQL/MariaDB (baza.sql).
 * Używane przez silnik PHP, aby inicjalizacja bazy odbywała się w pełni poza kodem PHP ucznia.
 */
export function createSqliteBufferFromSchema(
  SQL: SqlJsStatic,
  schemaSql: string,
): { ok: true; bytes: Uint8Array } | { ok: false; error: string } {
  const db = new SQL.Database();
  try {
    registerMysqlFunctions(db);
    if (schemaSql.trim().length > 0) {
      const stmts = splitSqlStatements(schemaSql);
      for (const [idx, raw] of stmts.entries()) {
        const translated = translateMysqlStatement(raw);
        if (translated.kind === "blocked") {
          return { ok: false, error: `Błąd w bazie startowej (zapytanie #${idx + 1}): ${translated.error}` };
        }
        if (translated.kind !== "sql") continue;
        try {
          db.run(translated.sql);
        } catch (err) {
          return {
            ok: false,
            error: `Błąd w pliku bazy (zapytanie #${idx + 1}): ${formatSqlError(err)}`,
          };
        }
      }
    }
    return { ok: true, bytes: db.export() };
  } finally {
    db.close();
  }
}

/**
 * Odczytuje schemat oraz wykonuje zapytanie weryfikujące `verifySql` bezpośrednio
 * na surowym pliku SQLite z poziomu JS (sql.js) — poza środowiskiem PHP,
 * dzięki czemu kod PHP ucznia nie może sfałszować wyniku weryfikacji bazy.
 */
export function inspectSqliteBuffer(
  SQL: SqlJsStatic,
  dbBytes: Uint8Array | null,
  options: { inspectSchema?: boolean; verifySql?: string },
): { schema?: SqlSchemaTable[]; verify?: SqlStatementOutcome } {
  const wantSchema = options.inspectSchema === true;
  const verifyOriginal = options.verifySql?.trim() ?? "";

  if (!dbBytes || dbBytes.byteLength === 0) {
    return {
      ...(wantSchema ? { schema: [] } : {}),
      ...(verifyOriginal.length > 0
        ? {
            verify: {
              index: 1,
              sql: verifyOriginal,
              ok: false,
              error: "Baza danych nie została utworzona.",
            },
          }
        : {}),
    };
  }

  let db: Database;
  try {
    db = new SQL.Database(dbBytes);
  } catch (err) {
    return {
      ...(wantSchema ? { schema: [] } : {}),
      ...(verifyOriginal.length > 0
        ? {
            verify: {
              index: 1,
              sql: verifyOriginal,
              ok: false,
              error: `Uszkodzony plik bazy SQLite: ${formatSqlError(err)}`,
            },
          }
        : {}),
    };
  }

  try {
    registerMysqlFunctions(db);
    let schema: SqlSchemaTable[] | undefined;
    let verify: SqlStatementOutcome | undefined;

    if (wantSchema) {
      schema = inspectSchema(db);
    }
    if (verifyOriginal.length > 0) {
      const stmts = splitSqlStatements(verifyOriginal);
      const lastRaw = stmts[stmts.length - 1] ?? verifyOriginal;
      const out = runSingleStatement(db, lastRaw, 1);
      verify =
        out ?? {
          index: 1,
          sql: verifyOriginal,
          ok: false,
          error: "Zapytanie weryfikujące nie zwróciło wyniku.",
        };
    }

    return {
      ...(schema !== undefined ? { schema } : {}),
      ...(verify !== undefined ? { verify } : {}),
    };
  } finally {
    db.close();
  }
}
