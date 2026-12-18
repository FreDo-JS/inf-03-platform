// Migracje 053 i 054 + weryfikacja silnika SQL (dialekt MySQL/MariaDB → SQLite WASM).
//
// Sprawdzamy dwie warstwy:
//   1. Baza Supabase (PGlite): rozszerzenia .sql, runtime 'sql', walidacja
//      typów testów sql_query_result / sql_db_state, idempotencja, RLS,
//      tryb ćwiczeniowy i świeżość generowanego pliku 054.
//   2. Realny silnik sql.js + translator dialektu MySQL: wszystkie testy
//      zadania 054 przechodzą na rozwiązaniu wzorcowym i nie przechodzą na
//      plikach startowych; działają funkcje MySQL (CONCAT, YEAR, IF, SHOW TABLES,
//      DESCRIBE, CREATE USER / GRANT).
import { PGlite } from "@electric-sql/pglite";
import { build as esbuild } from "esbuild";
import initSqlJs from "sql.js";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");

async function loadTsModule(relPath) {
  const res = await esbuild({
    entryPoints: [join(repo, relPath)],
    bundle: true,
    write: false,
    format: "esm",
    platform: "node",
    external: ["sql.js"],
    alias: { "@": repo },
  });
  const code = res.outputFiles[0].text;
  return import("data:text/javascript;base64," + Buffer.from(code).toString("base64"));
}

const { executeSqlRequest } = await loadTsModule("lib/practical/sqlEngine.ts");
const { runSqlAutoTest } = await loadTsModule("lib/practical/sqlTests.ts");

const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");

const db = new PGlite();
await db.exec(`
  create role anon nologin; create role authenticated nologin;
  create schema auth; create table auth.users (id uuid primary key, email text, email_confirmed_at timestamptz);
  create function auth.role() returns text language sql stable as $$
    select coalesce(nullif(current_setting('request.jwt.claim.role', true), ''), 'anon') $$;
  create function auth.uid() returns uuid language sql stable as $$
    select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  grant usage on schema auth to anon, authenticated;
  grant execute on all functions in schema auth to anon, authenticated;
  grant usage on schema public to anon, authenticated;
  alter default privileges in schema public grant all on tables to anon, authenticated;
  alter default privileges in schema public grant all on functions to anon, authenticated;
  alter default privileges in schema public grant all on sequences to anon, authenticated;
  create publication supabase_realtime;
  insert into auth.users values ('11111111-1111-1111-1111-111111111111', 'szef@szkola.pl', now());
`);

const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
for (const f of ["schema.sql", numerowane[0], "seed.sql", ...numerowane.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
  // Sprawdzenie idempotencji 053 w chwili jej wejścia (przed 055, która rozszerza runtime o 'php')
  if (f === "053_praktyka_sql.sql") await db.exec(read(f));
}

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};
const err = async (label, fn, match) => {
  try { await fn(); fail++; console.log("  FAIL ", label, "→ brak błędu"); }
  catch (e) {
    if (match && !e.message.includes(match)) { fail++; console.log("  FAIL ", label, "→", e.message); }
    else { pass++; console.log("  ok   ", label, "(" + e.message.slice(0, 45) + ")"); }
  }
};
const jeden = async (sql, params = []) => (await db.query(sql, params)).rows[0];

const TYTUL = "Kwerendy SQL: Sklep komputerowy (INF.03)";

console.log("== PLIK 054 JEST ŚWIEŻY ==");
{
  const bezCR = (t) => t.replace(/\r\n/g, "\n");
  const przed = read("054_praktyka_sql_zadanie.sql");
  execFileSync(process.execPath, [join(root, "..", "scripts", "praktyka", "sql-sklep.mjs")], { stdio: "pipe" });
  const po = read("054_praktyka_sql_zadanie.sql");
  writeFileSync(root + "054_praktyka_sql_zadanie.sql", przed);
  ok("generator 054 daje ten sam plik co zatwierdzony", bezCR(przed) === bezCR(po));
}

console.log("\n== PLIKI .SQL I RUNTIME 'sql' ==");
{
  const w = await jeden(`select
    practical_filename_valid('baza.sql') a,
    practical_filename_valid('kwerendy.sql') b,
    practical_filename_valid('app.jsx') c,
    practical_filename_valid('../baza.sql') d,
    practical_filename_valid('baza.sql.sh') e`);
  ok("baza.sql i kwerendy.sql są dozwolone", w.a === true && w.b === true);
  ok("dotychczasowe .jsx nadal działają", w.c === true);
  ok("ścieżka i podwójne rozszerzenie odrzucone", w.d === false && w.e === false);

  await err("nieznany runtime odrzucony przez CHECK", () => db.query(
    `insert into practical_tasks (title, runtime) values ('x-sql-bad', 'ruby')`), "check constraint");
}

console.log("\n== WALIDACJA TESTÓW sql_query_result i sql_db_state ==");
{
  const zly = (t) => jeden(`select practical_tests_valid($1::jsonb) v`, [JSON.stringify([t])]);
  ok("poprawny sql_query_result przechodzi",
    (await zly({
      id: "s1", name: "q1", type: "sql_query_result", file: "kwerendy.sql", schemaFile: "baza.sql",
      statementIndex: 1, expectedSql: "SELECT 1", ordered: true, points: 1,
    })).v === true);
  ok("poprawny sql_db_state przechodzi",
    (await zly({
      id: "s2", name: "q2", type: "sql_db_state", file: "kwerendy.sql", schemaFile: "baza.sql",
      checkSql: "SELECT COUNT(*) FROM produkty", expected: "9", points: 1,
    })).v === true);
  ok("sql_query_result bez expectedSql odrzucony",
    (await zly({
      id: "s1", name: "q1", type: "sql_query_result", file: "kwerendy.sql", schemaFile: "baza.sql",
      expectedSql: "   ", points: 1,
    })).v === false);
  ok("sql_query_result z niepoprawnym statementIndex (0) odrzucony",
    (await zly({
      id: "s1", name: "q1", type: "sql_query_result", file: "kwerendy.sql", schemaFile: "baza.sql",
      statementIndex: 0, expectedSql: "SELECT 1", points: 1,
    })).v === false);
  ok("sql_db_state bez expected odrzucony",
    (await zly({
      id: "s2", name: "q2", type: "sql_db_state", file: "kwerendy.sql", schemaFile: "baza.sql",
      checkSql: "SELECT 1", expected: "", points: 1,
    })).v === false);
  ok("stare typy (source_matches, interaction) dalej przechodzą",
    (await zly({
      id: "old", name: "old", type: "source_matches", file: "app.jsx", mode: "contains", value: "x", points: 1,
    })).v === true);
}

console.log("\n== ZADANIE 054 W BAZIE I SESJA UCZNIA ==");
const zadanie = await jeden(
  `select id, runtime, default_minutes, is_ready, practice, files, reference_files, auto_tests, manual_criteria
   from practical_tasks where title = $1`,
  [TYTUL],
);
{
  ok("zadanie SQL istnieje i ma runtime = sql", zadanie !== undefined && zadanie.runtime === "sql");
  ok("oznaczone jako gotowe (ćwiczenia domyślnie wyłączone)", zadanie.is_ready === true && zadanie.practice === false);
  ok("wszystkie pozycje po 1 pkt (zero-jedynkowo)",
    [...zadanie.auto_tests, ...zadanie.manual_criteria].every((p) => p.points === 1));

  await db.exec(`insert into admins(user_id) values ('11111111-1111-1111-1111-111111111111') on conflict do nothing;`);
  await db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
    select set_config('request.jwt.claim.sub','11111111-1111-1111-1111-111111111111',false); set role authenticated;`);
  const sesja = (await db.query(`select practical_create_session($1::uuid, '2a', 45) as s`, [zadanie.id])).rows[0].s;
  await db.query(`select practical_start_session($1::uuid)`, [sesja.id]);

  await db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
    select set_config('request.jwt.claim.sub','',false); set role anon;
    select set_config('request.headers','{"x-forwarded-for":"8.8.8.8"}',false);`);
  const dol = (await db.query(`select practical_join($1, $2) as r`, [sesja.pin, "Kuba"])).rows[0].r;
  ok("uczeń dołącza do sesji SQL i dostaje runtime = sql", dol.ok === true && dol.state.task.runtime === "sql");
  ok("uczeń nie dostaje expectedSql ani reference_files w trybie egzaminu",
    dol.state.task.auto_tests === undefined && dol.state.task.reference_files === undefined);

  const zapis = (await db.query(`select practical_save($1, $2::jsonb) as r`, [
    dol.attempt_token,
    JSON.stringify(zadanie.reference_files),
  ])).rows[0].r;
  ok("uczeń może zapisać pliki .sql", zapis.ok === true);

  await db.exec("reset role;");
  await db.exec(`update practical_tasks set practice = true where id = '${zadanie.id}'`);
  const cw = (await jeden(`select public.practical_practice_task($1::uuid) t`, [zadanie.id])).t;
  ok("tryb ćwiczeniowy udostępnia zadanie SQL z runtime = sql", cw.runtime === "sql" && cw.auto_tests.length >= 6);
  await db.exec(`update practical_tasks set practice = false where id = '${zadanie.id}'`);
}

console.log("\n== SILNIK SQL (SQL.JS + DIALEKT MYSQL) ==");
{
  const SQL = await initSqlJs();
  const executor = {
    backend: "browser-wasm",
    async run(req) {
      return executeSqlRequest(SQL, req);
    },
  };

  // 1. Rozwiązanie wzorcowe przechodzi WSZYSTKIE testy sql_*
  const sqlTests = zadanie.auto_tests.filter((t) => t.type === "sql_query_result" || t.type === "sql_db_state");
  ok("zadanie ma co najmniej 5 testów sql_*", sqlTests.length >= 5, String(sqlTests.length));

  for (const t of sqlTests) {
    const res = await runSqlAutoTest(zadanie.reference_files, t, executor);
    ok(`wzorzec zalicza: ${t.id}`, res.passed === true, res.message);
  }

  // 2. Pliki startowe (puste kwerendy) nie zaliczają testów zapytań
  const startQ1 = await runSqlAutoTest(zadanie.files, sqlTests[0], executor);
  ok("plik startowy nie zalicza sql-q1", startQ1.passed === false, startQ1.message);

  // 3. Funkcje MySQL, SHOW TABLES, DESCRIBE, CREATE USER / GRANT
  const baza = zadanie.files.find((f) => f.name === "baza.sql").content;
  const dialektRun = await executor.run({
    schemaSql: baza,
    querySql: `
      SHOW TABLES;
      DESCRIBE produkty;
      SELECT CONCAT(producent, ' ', nazwa) AS pelna, YEAR(data_zamowienia) AS rok, MONTH(data_zamowienia) AS mies, IF(ilosc > 1, 'wiele', 'jeden') AS tryb
      FROM zamowienia JOIN produkty ON produkty.id = zamowienia.produkt_id
      WHERE zamowienia.id = 2;
      CREATE USER 'sprzedawca'@'localhost' IDENTIFIED BY 'tajne123';
      GRANT SELECT ON sklep.* TO 'sprzedawca'@'localhost';
    `,
  });
  ok("wszystkie 5 poleceń dialektu MySQL kończy się sukcesem",
    dialektRun.ok === true && dialektRun.statements.length === 5,
    JSON.stringify(dialektRun.statements.map((s) => s.error ?? s.note ?? "ok")));
  ok("SHOW TABLES zwraca 3 tabele", dialektRun.statements[0]?.table?.rows.length === 3);
  ok("DESCRIBE produkty zwraca 6 kolumn", dialektRun.statements[1]?.table?.rows.length === 6);
  ok("CONCAT + YEAR + MONTH + IF dają poprawne wartości",
    dialektRun.statements[2]?.table?.rows[0]?.join("|") === "Kingston SSD NVMe 1TB|2026|3|wiele",
    String(dialektRun.statements[2]?.table?.rows[0]));
  ok("CREATE USER i GRANT są oznaczone notatką o symulacji",
    Boolean(dialektRun.statements[3]?.note) && Boolean(dialektRun.statements[4]?.note));
}

console.log("\n== IDEMPOTENCJA ==");
{
  const przed = (await jeden(`select count(*)::int n from practical_tasks`)).n;
  await db.exec(read("054_praktyka_sql_zadanie.sql"));
  const po = (await jeden(`select count(*)::int n from practical_tasks`)).n;
  ok("ponowne uruchomienie 054 nie dubluje zadania", przed === po, `${przed} → ${po}`);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
