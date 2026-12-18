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
const MAX_STATEMENTS = 60;
const SAMPLE_ROWS_LIMIT = 5;

function toCell(v: SqlValue): SqlCell {
  if (v === null || v === undefined) return null;
  if (typeof v === "number" || typeof v === "string") return v;
  if (v instanceof Uint8Array) return `[BLOB ${v.byteLength} B]`;
  return String(v);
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
): SqlStatementOutcome | null {
  const translated = translateMysqlStatement(rawSql);
  if (translated.kind === "skip") return null;
  if (translated.kind === "simulated") {
    return { index, sql: rawSql, ok: true, note: translated.note };
  }

  try {
    const stmt = db.prepare(translated.sql);
    try {
      const columns = stmt.getColumnNames();
      if (columns.length > 0) {
        const rows: SqlCell[][] = [];
        let truncated = false;
        while (stmt.step()) {
          if (rows.length >= MAX_ROWS_PER_RESULT) {
            truncated = true;
            break;
          }
          rows.push(stmt.get().map(toCell));
        }
        const table: SqlQueryTable = { columns, rows };
        return {
          index,
          sql: rawSql,
          ok: true,
          table,
          ...(truncated ? { note: `Wynik ograniczono do ${MAX_ROWS_PER_RESULT} wierszy.` } : {}),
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
