// Migracja 059 — zadanie praktyczne „Karta produktu: telefon (HTML/CSS/JS)”.
//
// Same testy zadania biegną w przeglądarce (wzorzec przechodzi 73/73, pliki
// startowe 1/73 — sprawdzone na silniku runnerScript). Tu pilnujemy, że plik SQL
// odpowiada źródłu, że zadanie przechodzi walidację bazy, że każdy myślnik
// arkusza to dokładnie jeden test za 1 pkt, że arkusz jest planszą ze zrzutami
// strony i że ponowne wgranie niczego nie dubluje.
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { isDeepStrictEqual } from "node:util";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseSheetBoard } from "../../lib/practical/sheet.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIK = "059_praktyka_karta_produktu.sql";
const ZRODLO = join(root, "..", "scripts", "praktyka", "karta-produktu.mjs");

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

console.log("== PLIK SQL JEST ŚWIEŻY ==");
{
  const bezCR = (t) => t.replace(/\r\n/g, "\n");
  const przed = read(PLIK);
  execFileSync(process.execPath, [ZRODLO], { stdio: "pipe" });
  const po = read(PLIK);
  writeFileSync(root + PLIK, przed);
  ok("generator daje ten sam plik co zatwierdzony (059 odpowiada źródłu)", bezCR(przed) === bezCR(po));
}

const { TASK } = await import(pathToFileURL(ZRODLO).href);

console.log("\n== ARKUSZ: MYŚLNIK = 1 PKT ==");
{
  const plansza = parseSheetBoard(TASK.content_md);
  ok("arkusz jest planszą", plansza !== null);
  const wymagania = plansza.sections.flatMap((s) => s.blocks).filter((b) => b.kind === "item" && b.id).map((b) => b.id.toLowerCase());
  const testy = TASK.auto_tests.map((t) => t.id);
  ok("każdy myślnik arkusza ma dokładnie jeden test, w tej samej kolejności", wymagania.join() === testy.join(),
    `${wymagania.length} myślników, ${testy.length} testów`);
  ok("suma punktów na planszy równa się sumie testów", plansza.points === testy.length);
  ok("nazwa każdego testu zaczyna się numerem myślnika", TASK.auto_tests.every((t) => t.name.startsWith(t.id.toUpperCase() + ". ")));
  ok("trzy części arkusza: witryna 29, CSS 35, skrypt 9",
    ["w", "c", "j"].map((p) => testy.filter((id) => id.startsWith(p)).length).join() === "29,35,9");
  ok("arkusz nie zawiera bazy danych ani grafiki", !/\bSQL\b|baza danych|GIMP/i.test(TASK.content_md));
  // Wzorzec nie może wyciec przez treść arkusza.
  const wzor = Object.fromEntries(TASK.reference_files.map((f) => [f.name, f.content]));
  ok("arkusz nie zdradza kodu wzorca", !TASK.content_md.includes("onclick") && !/rgba\(|z-index|podmienObraz/.test(TASK.content_md)
    && /podmienObraz/.test(wzor["skrypt.js"]));
}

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
`);
const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
for (const f of ["schema.sql", numerowane[0], "seed.sql", ...numerowane.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
}
const jeden = async (sql, params = []) => (await db.query(sql, params)).rows[0];

console.log("\n== ZADANIE W BAZIE ==");
{
  const z = await jeden(
    `select auto_tests, manual_criteria, files, reference_files, runtime, is_ready, practice, student_can_run_tests, default_minutes, allow_new_files,
            public.practical_files_valid(files) pliki_ok, public.practical_files_valid(reference_files) wzorzec_ok, public.practical_tests_valid(auto_tests) testy_ok
     from practical_tasks where title = $1`, [TASK.title]);
  ok("zadanie jest w bazie", !!z);
  ok("73 testy automatyczne, bez kryteriów ręcznych", z.auto_tests.length === 73 && z.manual_criteria.length === 0,
    `${z.auto_tests.length} + ${z.manual_criteria.length}`);
  ok("każdy test za 1 pkt", z.auto_tests.every((t) => t.points === 1));
  ok("pliki, wzorzec i testy przechodzą walidację bazy", z.pliki_ok && z.wzorzec_ok && z.testy_ok);
  ok("zadanie HTML, gotowe, 90 minut, bez dokładania plików",
    z.runtime === "html" && z.is_ready === true && z.default_minutes === 90 && z.allow_new_files === false);
  ok("nie jest w trybie ćwiczeń (uczeń nie widzi testów)", z.practice === false);
  ok("uczeń nie uruchamia testów sam", z.student_can_run_tests === false);

  const start = Object.fromEntries(z.files.map((f) => [f.name, f.content]));
  ok("trzy zdjęcia produktu i trzy zrzuty strony są w plikach",
    ["telefon1", "telefon2", "telefon3", "widok-strony", "widok-okna", "widok-innego-wariantu"]
      .every((n) => start[n + ".webp"]?.startsWith("data:image/webp;base64,")));
  ok("pliki startowe nie zdradzają rozwiązania",
    !/<(header|main|section|article|img)/i.test(start["kartaProduktu.html"]) && !start["styl.css"].includes("{") && !start["skrypt.js"].includes("function "));
  ok("tekst do skopiowania jest identyczny z tekstem we wzorcu",
    start["opisTelefon.txt"].trim().split(/\n+/).every((akapit) =>
      z.reference_files.find((f) => f.name === "kartaProduktu.html").content.includes(`<p>${akapit}</p>`)));
}

console.log("\n== WKLEJANIE DO SQL EDITORA ==");
{
  const sql = read(PLIK);
  const najdluzsza = Math.max(...sql.split("\n").map((l) => l.length));
  ok("żadna linia nie jest na tyle długa, żeby edytor ją złamał", najdluzsza <= 300, `${najdluzsza} znaków`);
  const pliki = async () => (await jeden(`select files, reference_files, auto_tests, content_md, summary from practical_tasks where title = '${TASK.title}'`));
  const z = await pliki();
  ok("podział na kawałki nie zmienia treści",
    ["files", "reference_files", "auto_tests"].every((k) => isDeepStrictEqual(z[k], JSON.parse(JSON.stringify(TASK[k]))))
      && z.content_md === TASK.content_md && z.summary === TASK.summary);
  // jeden zgubiony znak w środku zdjęcia: skrypt ma odmówić i niczego nie zmienić
  const i = sql.indexOf("data:image/webp") + 60;
  let blad = "";
  await db.exec("begin;" + sql.slice(0, i) + sql.slice(i + 1) + "commit;").catch(async (e) => { blad = e.message; await db.exec("rollback"); });
  ok("uszkodzone zdjęcie jest wykrywane po polsku", blad.includes("uszkodzony przy kopiowaniu (telefon1.webp)"), blad);
  ok("po odmowie zadanie zostaje bez zmian", isDeepStrictEqual(z, await pliki()));
}

console.log("\n== IDEMPOTENCJA ==");
{
  const przed = (await jeden(`select count(*)::int n from practical_tasks`)).n;
  await db.exec(read(PLIK));
  const po = (await jeden(`select count(*)::int n from practical_tasks`)).n;
  ok("ponowne uruchomienie nie dubluje zadania", przed === po, `${przed} → ${po}`);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
