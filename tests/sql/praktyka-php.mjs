// Migracje 055 i 056 + weryfikacja silnika PHP 8.3 (WASM) z nakładką mysqli.
//
// Sprawdzamy dwie warstwy:
//   1. Baza Supabase (PGlite): rozszerzenia .php, runtime 'php', walidacja
//      testów php_request, bezpieczeństwo practical_task_public, sesja ucznia,
//      tryb ćwiczeniowy, idempotencja i świeżość generowanego pliku 056.
//   2. Realny silnik PHP 8.3 WASM (phpEngine.ts + phpMysqliShim.ts + phpTests.ts):
//      - wzorzec zadania 056 przechodzi wszystkie testy php_request (GET, ?szukaj=, POST + checkSql),
//      - pliki startowe nie zaliczają testów php_request,
//      - działa styl obiektowy new mysqli + prepared statements + funkcje MySQL,
//      - działa przekierowanie Post/Redirect/Get (header Location),
//      - działają sesje ($_SESSION + PHPSESSID) między kolejnymi żądaniami,
//      - działa inspekcja stanu bazy (inspectSchema) oraz obsługa błędów składni PHP.
import { PGlite } from "@electric-sql/pglite";
import { loadPHPRuntime, PHP } from "@php-wasm/universal";
import { build as esbuild } from "esbuild";
import initSqlJs from "sql.js";
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");

async function loadTsModule(relPath) {
  const universalUrl = `file://${join(repo, "node_modules", "@php-wasm", "universal", "index.js")}`;
  const res = await esbuild({
    entryPoints: [join(repo, relPath)],
    bundle: true,
    write: false,
    format: "esm",
    platform: "node",
    alias: { "@": repo },
    plugins: [
      {
        name: "resolve-universal-url",
        setup(b) {
          b.onResolve({ filter: /^@php-wasm\/universal$/ }, () => ({
            path: universalUrl,
            external: true,
          }));
        },
      },
    ],
  });
  const code = res.outputFiles[0].text;
  return import("data:text/javascript;base64," + Buffer.from(code).toString("base64"));
}

async function createNodePhpInstance() {
  const asyncifyDir = join(repo, "node_modules", "@php-wasm", "web-8-3", "asyncify");
  const versionDir = readdirSync(asyncifyDir).find((d) => /^\d+_\d+_\d+$/.test(d));
  const phpJsPath = join(asyncifyDir, "php_8_3.js");
  const wasmPath = join(asyncifyDir, versionDir, "php_8_3.wasm");
  const tmpDir = mkdtempSync(join(tmpdir(), "tebby-php-test-"));
  const loaderOut = join(tmpDir, "php-loader.cjs");

  try {
    await esbuild({
      entryPoints: [phpJsPath],
      outfile: loaderOut,
      bundle: true,
      format: "cjs",
      platform: "node",
      plugins: [
        {
          name: "wasm-url",
          setup(b) {
            b.onResolve({ filter: /\.wasm$/ }, () => ({ path: "wasm-url", namespace: "wasm-url" }));
            b.onLoad({ filter: /.*/, namespace: "wasm-url" }, () => ({
              contents: `export default ${JSON.stringify(wasmPath)};`,
              loader: "js",
            }));
          },
        },
      ],
    });
    const req = createRequire(import.meta.url);
    const loaderModule = req(loaderOut);
    const wasmBinary = readFileSync(wasmPath);
    const runtimeId = await loadPHPRuntime(loaderModule, { wasmBinary });
    return new PHP(runtimeId);
  } finally {
    rmSync(tmpDir, { recursive: true, force: true });
  }
}

const { executePhpRequest } = await loadTsModule("lib/practical/phpEngine.ts");
const { runPhpAutoTest } = await loadTsModule("lib/practical/phpTests.ts");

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

const ileZadan = async () => (await db.query(`select count(*)::int n from practical_tasks`)).rows[0].n;
const powtorka = { przed: null, po: null };
const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
for (const f of ["schema.sql", numerowane[0], "seed.sql", ...numerowane.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
  // Idempotencję 055 + 056 sprawdzamy od razu po nich: późniejsza 058 podnosi limit
  // testów w zadaniu, więc na pełnej bazie 055 ma się zatrzymać (patrz koniec pliku).
  if (f.startsWith("056_")) {
    powtorka.przed = await ileZadan();
    await db.exec(read("055_praktyka_php.sql"));
    await db.exec(read(f));
    powtorka.po = await ileZadan();
  }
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

const TYTUL = "Katalog książek z formularzem (PHP + MySQL, INF.03)";

console.log("== PLIK 056 JEST ŚWIEŻY ==");
{
  const bezCR = (t) => t.replace(/\r\n/g, "\n");
  const przed = read("056_praktyka_php_zadanie.sql");
  execFileSync(process.execPath, [join(root, "..", "scripts", "praktyka", "php-biblioteka.mjs")], { stdio: "pipe" });
  const po = read("056_praktyka_php_zadanie.sql");
  writeFileSync(root + "056_praktyka_php_zadanie.sql", przed);
  ok("generator 056 daje ten sam plik co zatwierdzony", bezCR(przed) === bezCR(po));
}

console.log("\n== PLIKI .PHP I RUNTIME 'php' ==");
{
  const w = await jeden(`select
    practical_filename_valid('index.php') a,
    practical_filename_valid('dodaj_wpis.php') b,
    practical_filename_valid('baza.sql') c,
    practical_filename_valid('../index.php') d,
    practical_filename_valid('shell.php.txt.sh') e`);
  ok("index.php i dodaj_wpis.php są dozwolone", w.a === true && w.b === true);
  ok("baza.sql nadal działa", w.c === true);
  ok("ścieżka i niedozwolone rozszerzenie odrzucone", w.d === false && w.e === false);

  await err("nieznany runtime odrzucony przez CHECK", () => db.query(
    `insert into practical_tasks (title, runtime) values ('x-php-bad', 'python')`), "check constraint");
}

console.log("\n== WALIDACJA TESTÓW php_request ==");
{
  const zly = (t) => jeden(`select practical_tests_valid($1::jsonb) v`, [JSON.stringify([t])]);
  ok("poprawny php_request (GET + body) przechodzi",
    (await zly({
      id: "p1", name: "get", type: "php_request", page: "index.php", method: "GET",
      query: "szukaj=Lalka", bodyMode: "contains", bodyValue: "Lalka", points: 1,
    })).v === true);
  ok("poprawny php_request (POST + checkSql) przechodzi",
    (await zly({
      id: "p2", name: "post", type: "php_request", page: "index.php", method: "POST",
      postData: { tytul: "Solaris" }, schemaFile: "baza.sql",
      checkSql: "SELECT COUNT(*) FROM ksiazki", expectedSqlValue: "6", points: 1,
    })).v === true);
  ok("php_request dla pliku .html odrzucony",
    (await zly({ id: "p3", name: "bad", type: "php_request", page: "index.html", points: 1 })).v === false);
  ok("php_request z nieznaną metodą DELETE odrzucony",
    (await zly({ id: "p4", name: "bad", type: "php_request", page: "index.php", method: "DELETE", points: 1 })).v === false);
  ok("php_request z checkSql bez expectedSqlValue odrzucony",
    (await zly({ id: "p5", name: "bad", type: "php_request", page: "index.php", checkSql: "SELECT 1", points: 1 })).v === false);
  ok("php_request z bodyMode bez bodyValue odrzucony",
    (await zly({ id: "p6", name: "bad", type: "php_request", page: "index.php", bodyMode: "contains", points: 1 })).v === false);
}

console.log("\n== ZADANIE 056 W BAZIE I SESJA UCZNIA ==");
const zadanie = await jeden(
  `select id, runtime, default_minutes, is_ready, practice, files, reference_files, auto_tests, manual_criteria
   from practical_tasks where title = $1`,
  [TYTUL],
);
{
  ok("zadanie PHP istnieje i ma runtime = php", zadanie !== undefined && zadanie.runtime === "php");
  ok("oznaczone jako gotowe (ćwiczenia domyślnie wyłączone)", zadanie.is_ready === true && zadanie.practice === false);
  ok("wszystkie pozycje po 1 pkt (zero-jedynkowo)",
    [...zadanie.auto_tests, ...zadanie.manual_criteria].every((p) => p.points === 1));

  await db.exec(`insert into admins(user_id) values ('11111111-1111-1111-1111-111111111111') on conflict do nothing;`);
  await db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
    select set_config('request.jwt.claim.sub','11111111-1111-1111-1111-111111111111',false); set role authenticated;`);
  const sesja = (await db.query(`select practical_create_session($1::uuid, '3a', 60) as s`, [zadanie.id])).rows[0].s;
  await db.query(`select practical_start_session($1::uuid)`, [sesja.id]);

  await db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
    select set_config('request.jwt.claim.sub','',false); set role anon;
    select set_config('request.headers','{"x-forwarded-for":"9.9.9.9"}',false);`);
  const dol = (await db.query(`select practical_join($1, $2) as r`, [sesja.pin, "Zosia"])).rows[0].r;
  ok("uczeń dołącza do sesji PHP i dostaje runtime = php", dol.ok === true && dol.state.task.runtime === "php");
  ok("uczeń nie dostaje parametrów testów ani reference_files w trybie egzaminu",
    dol.state.task.auto_tests === undefined && dol.state.task.reference_files === undefined);

  const zapis = (await db.query(`select practical_save($1, $2::jsonb) as r`, [
    dol.attempt_token,
    JSON.stringify(zadanie.reference_files),
  ])).rows[0].r;
  ok("uczeń może zapisać pliki .php i .sql", zapis.ok === true);

  await db.exec("reset role;");
  await db.exec(`update practical_tasks set practice = true where id = '${zadanie.id}'`);
  const cw = (await jeden(`select public.practical_practice_task($1::uuid) t`, [zadanie.id])).t;
  ok("tryb ćwiczeniowy udostępnia zadanie PHP z runtime = php", cw.runtime === "php" && cw.auto_tests.length >= 6);
  await db.exec(`update practical_tasks set practice = false where id = '${zadanie.id}'`);
}

console.log("\n== SILNIK PHP 8.3 WASM + NAKŁADKA MYSQLI ==");
{
  const php = await createNodePhpInstance();
  const sqlJs = await initSqlJs();
  const executor = {
    backend: "browser-wasm",
    async run(req) {
      return executePhpRequest(php, req, sqlJs);
    },
    reset() {},
  };

  // 1. Wzorzec zadania 056 zalicza wszystkie testy php_request
  const phpTests = zadanie.auto_tests.filter((t) => t.type === "php_request");
  ok("zadanie 056 ma co najmniej 4 testy php_request", phpTests.length >= 4, String(phpTests.length));

  for (const t of phpTests) {
    const res = await runPhpAutoTest(zadanie.reference_files, t, executor);
    ok(`wzorzec zalicza: ${t.id}`, res.passed === true, res.message);
  }

  // 2. Pliki startowe nie zaliczają testu POST ani GET z danymi z bazy
  const startGet = await runPhpAutoTest(zadanie.files, phpTests[0], executor);
  ok("plik startowy nie zalicza php-get-lista", startGet.passed === false, startGet.message);
  const startPost = await runPhpAutoTest(zadanie.files, phpTests[phpTests.length - 1], executor);
  ok("plik startowy nie zalicza php-post-dodaj", startPost.passed === false, startPost.message);

  // 3. Inspekcja schematu bazy po POST (liczba wierszy ksiazki rośnie z 5 do 6)
  const postRun = await executor.run({
    files: zadanie.reference_files,
    entry: "index.php",
    method: "POST",
    postFields: [["tytul", "Niezwyciężony"], ["autor_id", "3"], ["rok", "1964"]],
    resetDb: true,
    resetSession: true,
    inspectSchema: true,
  });
  const tblKsiazki = postRun.schema?.find((t) => t.name === "ksiazki");
  ok("inspectSchema po POST pokazuje 6 książek w bazie",
    postRun.ok === true && tblKsiazki?.rowCount === 6,
    `rowCount=${tblKsiazki?.rowCount}`);

  // 4. Styl obiektowy new mysqli, przekierowanie Post/Redirect/Get oraz sesje ($_SESSION)
  const customFiles = [
    zadanie.files.find((f) => f.name === "baza.sql"),
    {
      name: "akcja.php",
      content: `<?php
session_start();
$db = new mysqli("localhost", "root", "", "biblioteka");
$surowy = $_POST["tytul"] ?? "";
$tytul = $db->real_escape_string($surowy);
$db->query("INSERT INTO ksiazki (autor_id, tytul, rok) VALUES (1, '{$tytul}', 1880)");
$_SESSION["ostatni"] = $surowy;
$db->close();
header("Location: wynik.php?ok=1");
`,
    },
    {
      name: "wynik.php",
      content: `<?php
session_start();
$db = new mysqli("localhost", "root", "", "biblioteka");
$res = $db->query("SELECT CONCAT(tytul, ' (', rok, ')') AS opis FROM ksiazki ORDER BY id DESC LIMIT 0, 1");
$row = $res->fetch_assoc();
echo "OSTATNI=" . ($_SESSION["ostatni"] ?? "") . "|DB=" . ($row["opis"] ?? "") . "|OK=" . ($_GET["ok"] ?? "");
$db->close();
`,
    },
  ];
  const prg = await executor.run({
    files: customFiles,
    entry: "akcja.php",
    method: "POST",
    postFields: [["tytul", "O'Hara"]],
    resetDb: true,
    resetSession: true,
    followRedirects: true,
  });
  ok("PRG (Location) + new mysqli + real_escape_string (O'Hara) + SESSION + LIMIT 0, 1 działają razem",
    prg.ok === true && prg.redirected === true && prg.finalEntry === "wynik.php" &&
    prg.html.includes("OSTATNI=O'Hara|DB=O'Hara (1880)|OK=1"),
    `${prg.finalEntry} :: ${prg.html} :: ${prg.errors.join("; ")}`);

  // 5. Kolejne żądanie GET bez resetDb/resetSession zachowuje ciasteczko PHPSESSID i bazę
  const nextGet = await executor.run({
    files: customFiles,
    entry: "wynik.php",
    method: "GET",
    query: "ok=2",
    cookies: prg.cookies,
    resetDb: false,
    resetSession: false,
  });
  ok("kolejne żądanie zachowuje sesję (PHPSESSID) i zapisany stan bazy",
    nextGet.ok === true && nextGet.html.includes("OSTATNI=O'Hara|DB=O'Hara (1880)|OK=2"),
    nextGet.html);

  // 6. Błąd składni PHP daje ok=false i czytelny komunikat bez /workspace/
  const badSyntax = await executor.run({
    files: [{ name: "zepsuty.php", content: "<?php echo 'brak srednika' $x = 1;" }],
    entry: "zepsuty.php",
    resetDb: true,
  });
  ok("błąd składni PHP zwraca ok=false i czytelny opis",
    badSyntax.ok === false && badSyntax.errors.length > 0 && !badSyntax.errors[0].includes("/workspace/"),
    JSON.stringify(badSyntax.errors));
}

console.log("\n== IDEMPOTENCJA ==");
{
  ok("ponowne uruchomienie 055 + 056 nie dubluje zadania",
    powtorka.przed !== null && powtorka.przed === powtorka.po, `${powtorka.przed} → ${powtorka.po}`);

  // Na pełnej bazie stara 055 cofnęłaby limit testów z 058 — ma odmówić i niczego nie zmienić.
  await err("stara 055 na nowszej bazie zatrzymuje się", () => db.exec(read("055_praktyka_php.sql")), "Migracja 055");
  const wazne = await jeden(`select bool_and(public.practical_tests_valid(auto_tests)) v from practical_tasks`);
  ok("po odmowie wszystkie zadania nadal przechodzą walidację", wazne.v === true);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
