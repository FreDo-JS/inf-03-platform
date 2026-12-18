// Ocenianie testów automatycznych SQL (`sql_query_result` i `sql_db_state`).
//
// Wspólny moduł dla przeglądarki (lib/practical/runner.ts) i dla testów
// weryfikacyjnych w Node (tests/sql/praktyka-sql.mjs). Działa na dowolnym
// adapterze SqlExecutor (WASM w przeglądarce lub przyszły kontener Docker).

import type { SqlExecutor } from "@/lib/practical/executor";
import { canonicalCell, compareSqlTables } from "@/lib/practical/sqlDialect";
import type { AutoTest, ProjectFile } from "@/types/practical";

export type SqlAutoTest = Extract<AutoTest, { type: "sql_query_result" | "sql_db_state" }>;

export type SqlTestOutcome = { passed: boolean; message: string };

export async function runSqlAutoTest(
  files: readonly ProjectFile[],
  test: SqlAutoTest,
  executor: SqlExecutor,
  taskFiles?: readonly ProjectFile[],
): Promise<SqlTestOutcome> {
  const studentFile = files.find((f) => f.name === test.file);
  if (!studentFile) return { passed: false, message: `Brak pliku ${test.file} w pracy.` };

  // Zawsze bierzemy plik bazy startowej (np. baza.sql) z definicji zadania,
  // jeśli została przekazana — uniemożliwia to uczniowi podmianę danych pod test.
  const schemaSource = taskFiles && taskFiles.length > 0 ? taskFiles : files;
  const schemaFile = schemaSource.find((f) => f.name === test.schemaFile);
  if (!schemaFile) return { passed: false, message: `Brak pliku bazy startowej ${test.schemaFile} w zadaniu.` };

  if (test.type === "sql_query_result") {
    const expectedRun = await executor.run({
      schemaSql: schemaFile.content,
      querySql: test.expectedSql,
    });
    if (expectedRun.schemaError) {
      return { passed: false, message: expectedRun.schemaError };
    }
    const expectedStmt = [...expectedRun.statements].reverse().find((s) => s.ok && s.table);
    if (!expectedStmt?.table) {
      const err = expectedRun.statements.find((s) => !s.ok)?.error;
      return {
        passed: false,
        message: err
          ? `Błąd w zapytaniu wzorcowym testu: ${err}`
          : "Zapytanie wzorcowe testu nie zwróciło żadnej tabeli wyników.",
      };
    }

    const actualRun = await executor.run({
      schemaSql: schemaFile.content,
      querySql: studentFile.content,
    });
    if (actualRun.schemaError) {
      return { passed: false, message: actualRun.schemaError };
    }

    const picked =
      test.statementIndex !== undefined
        ? actualRun.statements.find((s) => s.index === test.statementIndex)
        : [...actualRun.statements].reverse().find((s) => s.table !== undefined || !s.ok);

    if (!picked) {
      return {
        passed: false,
        message:
          test.statementIndex !== undefined
            ? `W pliku ${test.file} brakuje zapytania #${test.statementIndex} (znaleziono ${actualRun.statements.length}).`
            : `Plik ${test.file} nie zawiera żadnego zapytania zwracającego wynik.`,
      };
    }
    if (!picked.ok) {
      return {
        passed: false,
        message: `Zapytanie #${picked.index} zakończyło się błędem: ${picked.error ?? "błąd wykonania"}`,
      };
    }
    if (!picked.table) {
      return {
        passed: false,
        message: `Zapytanie #${picked.index} nie zwróciło tabeli wyników (np. brak SELECT).`,
      };
    }

    return compareSqlTables(picked.table, expectedStmt.table, {
      ordered: test.ordered === true,
      checkColumns: test.checkColumns === true,
    });
  }

  // sql_db_state
  const stateRun = await executor.run({
    schemaSql: schemaFile.content,
    querySql: studentFile.content,
    verifySql: test.checkSql,
  });
  if (stateRun.schemaError) {
    return { passed: false, message: stateRun.schemaError };
  }
  const failedStudent = stateRun.statements.find((s) => !s.ok);
  if (failedStudent) {
    return {
      passed: false,
      message: `Zapytanie #${failedStudent.index} zakończyło się błędem: ${failedStudent.error ?? "błąd wykonania"}`,
    };
  }
  if (!stateRun.verify) {
    return { passed: false, message: "Zapytanie weryfikujące stan bazy nie wykonało się." };
  }
  if (!stateRun.verify.ok) {
    return {
      passed: false,
      message: `Błąd zapytania weryfikującego stan bazy: ${stateRun.verify.error ?? "błąd"}`,
    };
  }
  const firstRow = stateRun.verify.table?.rows[0];
  if (!firstRow || firstRow.length === 0) {
    return { passed: false, message: "Zapytanie weryfikujące stan bazy nie zwróciło żadnego wiersza." };
  }
  const actualCell = firstRow[0] ?? null;
  const actualLabel = actualCell === null ? "NULL" : String(actualCell);
  const ok = canonicalCell(actualCell) === canonicalCell(test.expected);
  return ok
    ? { passed: true, message: `Stan bazy zgodny z oczekiwanym (${actualLabel}).` }
    : { passed: false, message: `Stan bazy niezgodny: oczekiwano „${test.expected}”, otrzymano „${actualLabel}”.` };
}
