// Migracja 051 — zadanie praktyczne „Sklep meblowy (HTML/CSS/JS)”.
//
// Same testy zadania biegną w przeglądarce (wzorzec przechodzi 54/54, pliki
// startowe 1/54 — sprawdzone na silniku runnerScript w Firefoksie). Tu pilnujemy,
// że plik SQL odpowiada źródłu, że zadanie przechodzi walidację bazy, że każdy
// myślnik arkusza to dokładnie 1 pkt i że ponowne wgranie niczego nie dubluje.
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIK = "051_praktyka_sklep_meblowy.sql";
const ZRODLO = join(root, "..", "scripts", "praktyka", "sklep-meblowy.mjs");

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
  ok("generator daje ten sam plik co zatwierdzony (051 odpowiada źródłu)", bezCR(przed) === bezCR(po));
}

const { TASK } = await import(pathToFileURL(ZRODLO).href);

console.log("\n== ARKUSZ: MYŚLNIK = 1 PKT ==");
{
  const myslniki = [...TASK.content_md.matchAll(/^- \*\*([WCJ]\d+)\.\*\*/gm)].map((m) => m[1].toLowerCase()).sort();
  const oceniane = [...TASK.auto_tests, ...TASK.manual_criteria].map((t) => t.id).sort();
  ok("każdy myślnik arkusza ma dokładnie jeden test albo kryterium", myslniki.join() === oceniane.join(),
    `${myslniki.length} myślników, ${oceniane.length} pozycji`);
  ok("nazwa każdej pozycji zaczyna się numerem myślnika",
    [...TASK.auto_tests, ...TASK.manual_criteria].every((t) => t.name.startsWith(t.id.toUpperCase() + ". ")));
  ok("trzy części arkusza: witryna, CSS, skrypt",
    ["W", "C", "J"].every((p) => myslniki.some((m) => m.startsWith(p.toLowerCase()))));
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
    `select auto_tests, manual_criteria, files, reference_files, runtime, is_ready, practice, student_can_run_tests, default_minutes
     from practical_tasks where title = $1`, [TASK.title]);
  ok("zadanie jest w bazie", !!z);
  ok("54 testy automatyczne i 2 kryteria ręczne", z.auto_tests.length === 54 && z.manual_criteria.length === 2,
    `${z.auto_tests.length} + ${z.manual_criteria.length}`);
  ok("każdy test i kryterium za 1 pkt (56 pkt)",
    [...z.auto_tests, ...z.manual_criteria].every((t) => t.points === 1));
  ok("testy przechodzą walidację bazy", (await jeden(`select public.practical_tests_valid($1::jsonb) v`, [JSON.stringify(z.auto_tests)])).v === true);
  ok("zadanie HTML, gotowe, 90 minut", z.runtime === "html" && z.is_ready === true && z.default_minutes === 90);
  ok("nie jest w trybie ćwiczeń (uczeń nie widzi testów)", z.practice === false);
  ok("uczeń nie uruchamia testów sam", z.student_can_run_tests === false);
  const nazwy = (pl) => pl.map((f) => f.name).sort().join();
  ok("pliki startowe i wzorzec mają te same nazwy", nazwy(z.files) === nazwy(z.reference_files), nazwy(z.files));
  const start = Object.fromEntries(z.files.map((f) => [f.name, f.content]));
  ok("plik startowy HTML nie zdradza rozwiązania", !/<(header|main|section|article|blockquote)/i.test(start["pracownicy.html"]));
  ok("materiały z tekstami i obrazami są w plikach startowych", start["tekstyNaStrone.txt"].includes("data:image/svg+xml"));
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
