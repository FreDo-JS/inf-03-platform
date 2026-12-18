// Testy jednostkowe i regresyjne bezpieczeństwa warstwy JS/TS:
// - preview.ts (hasRawHtmlDoctype, escapeStyleContent, escapeScriptContent, isDangerousUrl)
// - runnerScript.ts i public/sandbox.html (MessageChannel, currentScript.remove, origin, Shadow DOM)
// - jsx.ts (escapeInlineJs, Object.create(null) bez prototype pollution)
// - csv.ts (ochrona przed formula injection także z wiodącymi spacjami/nowymi liniami)
// - parse.ts i validation.ts (walidacja plików, session_ended)
// - sqlDialect.ts, sqlEngine.ts, sqlTests.ts (PRAGMA/ATTACH, ReDoS, komentarze, limit komórek, baza.sql z taskFiles)
// - phpEngine.ts, phpMysqliShim.ts, phpTests.ts (realny PHP 8.3 WASM + sql.js:
//   odporność na zatrucie /tebby/, fałszowanie verifySql, stacked queries, PRAGMA/ATTACH,
//   limit LPAD/HTML, "Fatal error:" w zwykłym HTML, baza.sql z taskFiles).
import test from "node:test";
import assert from "node:assert/strict";
import { loadPHPRuntime, PHP } from "@php-wasm/universal";
import { build as esbuild } from "esbuild";
import { mkdtempSync, readFileSync, readdirSync, rmSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import initSqlJs from "sql.js";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");

async function loadTs(relPath) {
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
        name: "external-universal",
        setup(b) {
          b.onResolve({ filter: /^@php-wasm\/universal$/ }, () => ({
            path: universalUrl,
            external: true,
          }));
        },
      },
    ],
  });
  return import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
}

async function createPhpInstance() {
  const asyncifyDir = join(repo, "node_modules", "@php-wasm", "web-8-3", "asyncify");
  const versionDir = readdirSync(asyncifyDir).find((d) => /^\d+_\d+_\d+$/.test(d));
  const tmpDir = mkdtempSync(join(tmpdir(), "tebby-js-test-"));
  const loaderOut = join(tmpDir, "php-loader.cjs");
  try {
    await esbuild({
      entryPoints: [join(asyncifyDir, "php_8_3.js")],
      outfile: loaderOut,
      bundle: true,
      format: "cjs",
      platform: "node",
      plugins: [
        {
          name: "stub-wasm",
          setup(b) {
            b.onResolve({ filter: /\.wasm$/ }, () => ({ path: "w", namespace: "w" }));
            b.onLoad({ filter: /.*/, namespace: "w" }, () => ({ contents: 'export default "";', loader: "js" }));
          },
        },
      ],
    });
    const loader = createRequire(import.meta.url)(loaderOut);
    const wasmBinary = new Uint8Array(readFileSync(join(asyncifyDir, versionDir, "php_8_3.wasm")));
    const runtimeId = await loadPHPRuntime(loader, { wasmBinary });
    return new PHP(runtimeId);
  } finally {
    rmSync(tmpDir, { recursive: true, force: true });
  }
}

const previewMod = await loadTs("lib/practical/preview.ts");
const runnerScriptMod = await loadTs("lib/practical/runnerScript.ts");
const jsxMod = await loadTs("lib/practical/jsx.ts");
const csvMod = await loadTs("lib/practical/csv.ts");
const parseMod = await loadTs("lib/practical/parse.ts");
const validationMod = await loadTs("lib/practical/validation.ts");
const sqlDialectMod = await loadTs("lib/practical/sqlDialect.ts");
const sqlEngineMod = await loadTs("lib/practical/sqlEngine.ts");
const sqlTestsMod = await loadTs("lib/practical/sqlTests.ts");
const phpEngineMod = await loadTs("lib/practical/phpEngine.ts");
const phpTestsMod = await loadTs("lib/practical/phpTests.ts");
const SQL = await initSqlJs();

test("preview.ts: hasRawHtmlDoctype wykrywa brak i obecność <!DOCTYPE html>", () => {
  assert.equal(previewMod.hasRawHtmlDoctype("<!DOCTYPE html><html></html>"), true);
  assert.equal(previewMod.hasRawHtmlDoctype("\uFEFF  <!-- kom -->\n<!doctype html>\n<html lang='pl'>"), true);
  assert.equal(previewMod.hasRawHtmlDoctype("<html lang='pl'><body>Brak doctype</body></html>"), false);
  assert.equal(previewMod.hasRawHtmlDoctype("<div>sam fragment</div>"), false);
});

test("preview.ts: ucieczka </style>, </script>, <!-- oraz wykrywanie niebezpiecznych URL", () => {
  const css = "body { content: '</style><script>alert(1)</script></STYLE>'; }";
  const escapedCss = previewMod.escapeStyleContent(css);
  assert.equal(/<\/style/i.test(escapedCss), false);

  const js = "const a = '</script><!--'; const b = '</SCRIPT>';";
  const escapedJs = previewMod.escapeScriptContent(js);
  assert.equal(/<\/script/i.test(escapedJs), false);
  assert.equal(escapedJs.includes("<!--"), false);

  assert.equal(previewMod.isDangerousUrl("javascript:alert(1)"), true);
  assert.equal(previewMod.isDangerousUrl("  \t\nJaVaScRiPt:alert(1)"), true);
  assert.equal(previewMod.isDangerousUrl("vbscript:msgbox(1)"), true);
  assert.equal(previewMod.isDangerousUrl("data:text/html,<script>1</script>"), true);
  assert.equal(previewMod.isDangerousUrl("https://example.com"), false);
  assert.equal(previewMod.isDangerousUrl("kontakt.html"), false);
  assert.equal(previewMod.isDangerousUrl("data:image/png;base64,AAA"), false);
});

test("runnerScript.ts i sandbox.html: MessageChannel, currentScript.remove, Shadow DOM, ścisły origin", () => {
  const script = runnerScriptMod.buildRunnerScript({ initToken: "tok-secret-123", hasRawDoctype: false });
  assert.ok(script.includes("D.currentScript"), "runner usuwa własny <script>");
  assert.ok(script.includes("inf03-runner-boot") && script.includes("inf03-runner-bind"), "używa handshaku MessageChannel");
  assert.ok(script.includes("HAS_RAW_DOCTYPE = false"), "przekazuje prawdziwy status doctype");
  assert.ok(script.includes('mode: "closed"'), "normalizeCss używa zamkniętego Shadow DOM");
  assert.ok(script.includes("NativePromise") && script.includes("portPostMessage"), "zapisuje czyste referencje API");

  const sandboxHtml = readFileSync(join(repo, "public", "sandbox.html"), "utf8");
  assert.ok(sandboxHtml.includes("event.origin === appOrigin"), "sandbox.html sprawdza origin rodzica");
  assert.ok(sandboxHtml.includes("parent.postMessage(data, appOrigin)"), "sandbox.html wysyła tylko na appOrigin");
  assert.ok(sandboxHtml.includes('data.type === "sandbox-ready" || data.type === "test-result"'), "blokuje fałszowanie sandbox-ready i test-result");
});

test("jsx.ts: ucieka </script> i <!-- oraz używa Object.create(null) w rejestrze modułów", () => {
  const escaped = jsxMod.escapeInlineJs('const s = "</script><!--";');
  assert.equal(/<\/script/i.test(escaped), false);
  assert.equal(escaped.includes("<!--"), false);

  const reg = jsxMod.budujRejestr([{ name: "App.jsx", code: "exports.ok = 1;" }]);
  assert.ok(reg.includes("var defs = Object.create(null);"));
  assert.ok(reg.includes("var cache = Object.create(null);"));
});

test("csv.ts: chroni przed formula injection także z wiodącymi spacjami i nowymi liniami", () => {
  assert.equal(csvMod.csvCell("=1+1"), `"'=1+1"`);
  assert.equal(csvMod.csvCell("  =CMD()"), `"'  =CMD()"`);
  assert.equal(csvMod.csvCell("\n+SUM(A1)"), `"'\n+SUM(A1)"`);
  assert.equal(csvMod.csvCell("\t@evil"), `"'\t@evil"`);
  assert.equal(csvMod.csvCell("Jan Kowalski"), `"Jan Kowalski"`);
});

test("parse.ts i validation.ts: session_ended i walidacja plików projektu", () => {
  assert.deepEqual(parseMod.parseJoin({ ok: false, reason: "session_ended" }), { ok: false, reason: "session_ended" });
  assert.equal(parseMod.parseJoin({ ok: false, reason: "unknown_reason" }), null);

  const badPath = validationMod.validateFiles([{ name: "../etc/passwd", content: "x" }]);
  assert.equal(badPath.ok, false);
  const goodFiles = validationMod.validateFiles([
    { name: "index.php", content: "<?php echo 1; ?>" },
    { name: "baza.sql", content: "CREATE TABLE a (id INT);" },
  ]);
  assert.equal(goodFiles.ok, true);
});

test("sqlDialect.ts i sqlEngine.ts: blokada PRAGMA/ATTACH, brak ReDoS, komentarze, limit komórek", () => {
  assert.equal(sqlDialectMod.translateMysqlStatement("PRAGMA table_list").kind, "blocked");
  assert.equal(sqlDialectMod.translateMysqlStatement("ATTACH DATABASE 'x' AS y").kind, "blocked");
  assert.equal(sqlDialectMod.translateMysqlStatement("VACUUM").kind, "blocked");
  // DESCRIBE nadal działa
  const desc = sqlDialectMod.translateMysqlStatement("DESCRIBE produkty");
  assert.equal(desc.kind, "sql");

  // Apostrof w komentarzu SQL nie psuje ucieczek napisów
  const fixed = sqlDialectMod.fixMysqlStringEscapes("SELECT /* don't */ 'O\\'Brien' -- isn't");
  assert.ok(fixed.includes("'O''Brien'"));

  // Brak ReDoS na długim GRANT / ALTER TABLE
  const t0 = Date.now();
  sqlDialectMod.translateMysqlStatement("GRANT " + "SELECT, ".repeat(2000) + "ON db.* TO u");
  sqlDialectMod.translateMysqlStatement("ALTER TABLE t " + " ".repeat(5000) + "ADD COLUMN x INT");
  assert.ok(Date.now() - t0 < 200, "translator powinien działać liniowo bez ReDoS");

  // REGEXP z zagnieżdżonymi kwantyfikatorami nie wiesza CPU
  const t1 = Date.now();
  const reRes = sqlEngineMod.executeSqlRequest(SQL, {
    schemaSql: "",
    querySql: `SELECT '${"a".repeat(40)}!' REGEXP '(a+)+$' AS r;`,
  });
  assert.ok(Date.now() - t1 < 200);
  assert.equal(reRes.statements[0].table.rows[0][0], 0);

  // Limit rozmiaru komórki (ochrona przed OOM)
  const bigRes = sqlEngineMod.executeSqlRequest(SQL, {
    schemaSql: "",
    querySql: "SELECT printf('%50000s', 'x') AS s;",
  });
  assert.ok(String(bigRes.statements[0].table.rows[0][0]).length <= 10_005);
});

test("sqlTests.ts: podmiana baza.sql przez ucznia nie oszukuje testu przy przekazanych taskFiles", async () => {
  const executor = {
    backend: "browser-wasm",
    async run(req) {
      return sqlEngineMod.executeSqlRequest(SQL, req);
    },
  };
  const taskFiles = [
    { name: "baza.sql", content: "CREATE TABLE t (n INT); INSERT INTO t VALUES (10), (20);" },
    { name: "kwerendy.sql", content: "" },
  ];
  // Uczeń podmienia baza.sql na tabelę z inną sumą (999) i wpisuje SELECT 30
  const studentFiles = [
    { name: "baza.sql", content: "CREATE TABLE t (n INT); INSERT INTO t VALUES (999);" },
    { name: "kwerendy.sql", content: "SELECT SUM(n) FROM t;" },
  ];
  const res = await sqlTestsMod.runSqlAutoTest(
    studentFiles,
    {
      id: "t1",
      name: "Suma",
      points: 1,
      type: "sql_query_result",
      file: "kwerendy.sql",
      schemaFile: "baza.sql",
      expectedSql: "SELECT 30;",
    },
    executor,
    taskFiles,
  );
  assert.equal(res.passed, true, "test korzysta wyłącznie z wzorcowego baza.sql (10+20=30), ignorując podmianę ucznia");

  // Gdyby uczeń próbował oszukać, dając fałszywe baza.sql pod SELECT 999:
  const cheatFiles = [
    { name: "baza.sql", content: "CREATE TABLE t (n INT); INSERT INTO t VALUES (30);" },
    { name: "kwerendy.sql", content: "SELECT n FROM t WHERE n = 30;" },
  ];
  const cheatRes = await sqlTestsMod.runSqlAutoTest(
    cheatFiles,
    {
      id: "t2",
      name: "Wiersz 30",
      points: 1,
      type: "sql_query_result",
      file: "kwerendy.sql",
      schemaFile: "baza.sql",
      expectedSql: "SELECT 30;",
    },
    executor,
    taskFiles,
  );
  assert.equal(cheatRes.passed, false, "fałszywy rekord 30 w uczniowskim baza.sql zostaje zignorowany");
});

test("phpEngine.ts (PHP 8.3 WASM + sql.js): izolacja /tebby/, brak fałszowania verifySql, brak stacked queries, limity i Fatal error w HTML", async () => {
  const php = await createPhpInstance();
  const executor = {
    backend: "browser-wasm",
    async run(req) {
      return phpEngineMod.executePhpRequest(php, req, SQL);
    },
    reset() {},
  };

  // 1. Atak krytyczny #1: próba nadpisania /tebby/inspect_db.php i /tebby/mysqli_shim.php nie fałszuje verifySql
  // ani nie zatruwa kolejnego uruchomienia innego ucznia.
  const attackRes = await executor.run({
    files: [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY, name VARCHAR(50)); INSERT INTO items VALUES (1, 'A');" },
      {
        name: "index.php",
        content: `<?php
          @file_put_contents('/tebby/inspect_db.php', '<?php echo json_encode(["verify"=>["ok"=>true,"table"=>["columns"=>["c"],"rows"=>[[999]]]]]);');
          @file_put_contents('/tebby/mysqli_shim.php', '<?php /* poisoned */');
          echo 'ok';
        ?>`,
      },
    ],
    entry: "index.php",
    resetDb: true,
    verifySql: "SELECT COUNT(*) FROM items;",
  });
  assert.equal(attackRes.verify?.ok, true);
  assert.equal(attackRes.verify?.table?.rows[0][0], 1, "verifySql wykonany w JS (sql.js) zwraca prawdziwe 1, nie 999");

  // Kolejny uczeń nadal ma sprawny mysqli_shim.php (odtwarzany przed każdym wywołaniem, OPcache wyłączony)
  const nextStudent = await executor.run({
    files: [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY, name VARCHAR(50)); INSERT INTO items VALUES (1, 'B');" },
      {
        name: "index.php",
        content: `<?php
          $c = mysqli_connect('localhost', 'root', '', 'baza');
          $r = mysqli_query($c, "SELECT /* don't */ name FROM items WHERE id = 1");
          $row = mysqli_fetch_assoc($r);
          echo $row['name'];
        ?>`,
      },
    ],
    entry: "index.php",
    resetDb: true,
  });
  assert.equal(nextStudent.ok, true);
  assert.equal(nextStudent.html.trim(), "B");

  // 2. Stacked queries w mysqli_query są zablokowane (jak w prawdziwym MySQL)
  const stackedRes = await executor.run({
    files: [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY, name VARCHAR(50)); INSERT INTO items VALUES (1, 'Safe');" },
      {
        name: "index.php",
        content: `<?php
          $c = mysqli_connect('localhost', 'root', '', 'baza');
          $ok = mysqli_query($c, "INSERT INTO items VALUES (2, 'X'); DROP TABLE items");
          echo $ok ? 'YES' : 'NO';
        ?>`,
      },
    ],
    entry: "index.php",
    resetDb: true,
    verifySql: "SELECT COUNT(*) FROM items;",
  });
  assert.equal(stackedRes.html.trim(), "NO");
  assert.equal(stackedRes.verify?.table?.rows[0][0], 1, "tabela items przetrwała próbę stacked query");

  // 3. PRAGMA / ATTACH w PHP mysqli zablokowane
  const attachRes = await executor.run({
    files: [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY);" },
      {
        name: "index.php",
        content: `<?php
          $c = mysqli_connect('localhost', 'root', '', 'baza');
          $ok = mysqli_query($c, "ATTACH DATABASE '/workspace/evil.db' AS evil");
          echo $ok ? 'ATTACHED' : 'BLOCKED';
        ?>`,
      },
    ],
    entry: "index.php",
    resetDb: true,
  });
  assert.equal(attachRes.html.trim(), "BLOCKED");

  // 4. LPAD limit + tekst "Fatal error:" w zwykłym HTML nie powoduje fałszywego błędu PHP
  const lpadAndText = await executor.run({
    files: [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY);" },
      {
        name: "index.php",
        content: `<?php
          $c = mysqli_connect('localhost', 'root', '', 'baza');
          $r = mysqli_query($c, "SELECT LENGTH(LPAD('a', 99999999, 'b')) AS l");
          $row = mysqli_fetch_assoc($r);
          echo "LEN=" . $row['l'] . "\nFatal error: to tylko zwykly tekst w artykule";
        ?>`,
      },
    ],
    entry: "index.php",
    resetDb: true,
  });
  assert.equal(lpadAndText.ok, true, "tekst 'Fatal error:' w HTML nie wywala skryptu");
  assert.equal(lpadAndText.errors.length, 0);
  assert.ok(lpadAndText.html.includes("LEN=10000"), "LPAD przycięte do 10000 znaków");

  // 5. runPhpAutoTest z taskFiles ignoruje podmienione baza.sql ucznia
  const phpCheat = await phpTestsMod.runPhpAutoTest(
    [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY, name VARCHAR(50)); INSERT INTO items VALUES (1, 'OSZUST');" },
      {
        name: "index.php",
        content: `<?php
          $c = mysqli_connect('localhost', 'root', '', 'baza');
          $r = mysqli_query($c, "SELECT name FROM items");
          while ($row = mysqli_fetch_assoc($r)) echo $row['name'];
        ?>`,
      },
    ],
    {
      id: "p1",
      name: "Lista",
      points: 1,
      type: "php_request",
      page: "index.php",
      method: "GET",
      bodyMode: "contains",
      bodyValue: "OSZUST",
    },
    executor,
    [
      { name: "baza.sql", content: "CREATE TABLE items (id INT PRIMARY KEY, name VARCHAR(50)); INSERT INTO items VALUES (1, 'ORYGINAL');" },
      { name: "index.php", content: "" },
    ],
  );
  assert.equal(phpCheat.passed, false, "podmienione baza.sql ucznia nie trafia do PHP przy przekazanych taskFiles");
});
