// Migracje 060 i 061 — zadania z arkuszy INF.03 z czerwca 2026:
// „Atlas drzew” (INF.03-11-26.06-SG) i „Salon rowerowy” (INF.03-12-26.06-SG).
//
// Same testy zadań biegną w przeglądarce (wzorzec i inne poprawne rozwiązanie
// przechodzą 69/69 i 80/80, pliki startowe 1 pkt, a dla każdego wymagania celowy
// błąd odbiera punkt — sprawdzone na silniku runnerScript). Tu pilnujemy pliku SQL,
// walidacji bazy, zasady „myślnik = test = 1 pkt” i ponownego wgrania.
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { isDeepStrictEqual } from "node:util";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseSheetBoard } from "../../lib/practical/sheet.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const ZADANIA = [
  {
    plik: "060_praktyka_atlas_drzew.sql", zrodlo: "atlas-drzew.mjs", strona: "lisciaste.html", podzial: "21,36,12",
    obrazy: ["buk.jpg", "lipa.jpg", "wierzba.jpg", "brzoza.jpg", "dab.jpg", "kasztanowiec.jpg", "jarzebina.jpg", "klon.jpg", "magnolia.jpg",
      "naglowek.png", "widok-strony.webp", "widok-po-kliknieciu-obrazu.webp"],
    sekret: /pokazDrzewo|szukajDrzewa|indexOf|<aside|url\(/,
  },
  {
    plik: "061_praktyka_salon_rowerowy.sql", zrodlo: "salon-rowerowy.mjs", strona: "index.html", podzial: "32,38,10",
    obrazy: ["1.jpg", "2.jpg", "3.jpg", "4.jpg", "5.jpg", "widok-strony.webp", "widok-wyniku.webp"],
    sekret: /obliczRozmiar|przepiszWzrost|Math\.round|padStart|type="radio"/,
  },
];

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

for (const z of ZADANIA) {
  const zrodlo = join(root, "..", "scripts", "praktyka", z.zrodlo);
  z.TASK = (await import(pathToFileURL(zrodlo).href)).TASK;
  const { TASK } = z;
  console.log(`\n== ${TASK.title}: PLIK I ARKUSZ ==`);
  const bezCR = (t) => t.replace(/\r\n/g, "\n");
  const przed = read(z.plik);
  execFileSync(process.execPath, [zrodlo], { stdio: "pipe" });
  const po = read(z.plik);
  writeFileSync(root + z.plik, przed);
  ok("generator daje ten sam plik co zatwierdzony", bezCR(przed) === bezCR(po));
  const najdluzsza = Math.max(...przed.split("\n").map((l) => l.length));
  ok("żadna linia nie jest na tyle długa, żeby SQL Editor ją złamał", najdluzsza <= 300, `${najdluzsza} znaków`);

  const plansza = parseSheetBoard(TASK.content_md);
  const testy = TASK.auto_tests.map((t) => t.id);
  const wymagania = (plansza?.sections ?? []).flatMap((s) => s.blocks).filter((b) => b.kind === "item" && b.id).map((b) => b.id.toLowerCase());
  ok("arkusz jest planszą ze szkicem układu", !!plansza && plansza.sections.some((s) => s.blocks.some((b) => b.kind === "layout")));
  ok("każdy myślnik arkusza ma dokładnie jeden test, w tej samej kolejności", wymagania.join() === testy.join(),
    `${wymagania.length} myślników, ${testy.length} testów`);
  ok("suma punktów na planszy równa się sumie testów", plansza?.points === testy.length);
  ok("nazwa każdego testu zaczyna się numerem myślnika", TASK.auto_tests.every((t) => t.name.startsWith(t.id.toUpperCase() + ". ")));
  ok(`trzy części arkusza: witryna, CSS, skrypty (${z.podzial})`,
    ["w", "c", "j"].map((p) => testy.filter((id) => id.startsWith(p)).length).join() === z.podzial);
  ok("arkusz nie zawiera bazy danych ani grafiki", !/\bSQL\b|baz[aęy] danych|GIMP|przeskalow/i.test(TASK.content_md));
  const wzorzec = TASK.reference_files.find((f) => f.name === z.strona).content;
  ok("arkusz nie zdradza kodu wzorca", !z.sekret.test(TASK.content_md) && z.sekret.test(wzorzec));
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
const ile = async () => (await jeden(`select count(*)::int n from practical_tasks`)).n;

for (const { plik, strona, obrazy, TASK } of ZADANIA) {
  console.log(`\n== ${TASK.title}: ZADANIE W BAZIE ==`);
  const pobierz = () => jeden(
    `select auto_tests, manual_criteria, files, reference_files, content_md, summary, runtime, is_ready, practice, student_can_run_tests, default_minutes, allow_new_files,
            public.practical_files_valid(files) pliki_ok, public.practical_files_valid(reference_files) wzorzec_ok, public.practical_tests_valid(auto_tests) testy_ok
     from practical_tasks where title = $1`, [TASK.title]);
  const z = await pobierz();
  ok("zadanie jest w bazie", !!z);
  ok("treść, pliki, wzorzec i testy są takie same jak w źródle",
    ["files", "reference_files", "auto_tests"].every((k) => isDeepStrictEqual(z[k], JSON.parse(JSON.stringify(TASK[k]))))
      && z.content_md === TASK.content_md && z.summary === TASK.summary);
  ok("same testy automatyczne, każdy za 1 pkt", z.manual_criteria.length === 0 && z.auto_tests.every((t) => t.points === 1));
  ok("pliki, wzorzec i testy przechodzą walidację bazy", z.pliki_ok && z.wzorzec_ok && z.testy_ok);
  ok("zadanie HTML, gotowe, 90 minut, bez dokładania plików",
    z.runtime === "html" && z.is_ready === true && z.default_minutes === 90 && z.allow_new_files === false);
  ok("uczeń nie widzi testów i nie uruchamia ich sam", z.practice === false && z.student_can_run_tests === false);
  const start = Object.fromEntries(z.files.map((f) => [f.name, f.content]));
  ok("zdjęcia i zrzuty strony są w plikach", obrazy.every((n) => /^data:image\/(jpeg|png|webp);base64,/.test(start[n] ?? "")));
  ok("pliki startowe nie zdradzają rozwiązania", !/<(header|main|aside|nav|footer|img|script)\b/i.test(start[strona]) && !start["styl.css"].includes("{"));

  // jeden zgubiony znak w środku zdjęcia: skrypt ma odmówić i niczego nie zmienić
  const sql = read(plik);
  const i = sql.indexOf("data:image/") + 60;
  let blad = "";
  await db.exec("begin;" + sql.slice(0, i) + sql.slice(i + 1) + "commit;").catch(async (e) => { blad = e.message; await db.exec("rollback"); });
  ok("uszkodzone zdjęcie jest wykrywane po polsku", blad.includes(`uszkodzony przy kopiowaniu (${obrazy[0]})`), blad);
  ok("po odmowie zadanie zostaje bez zmian", isDeepStrictEqual(z, await pobierz()));

  const przed = await ile();
  await db.exec(sql);
  const po = await ile();
  ok("ponowne uruchomienie nie dubluje zadania", przed === po, `${przed} → ${po}`);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
