// Migracja 052 — rysunki schematów blokowych w notatce „alg-schematy”.
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");
const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIK = "052_schematy_blokowe_przyklady.sql";
const ID = "alg-schematy";
const md = readFileSync(join(repo, "scripts", "teoria", "algorytmy", `${ID}.md`), "utf8").replace(/\r\n/g, "\n").trim();
// stara notatka odtworzona z historii: źródło 035 sprzed zmiany = obecne bez dwóch rysunków i bez znacznika z 063
const STARA = md
  .replace(/!\[[^\]]+\]\(#wizualizacja-[a-z0-9-]+\)\n\n/g, "")
  .replace(/\*\*Schemat blokowy\*\* \(przykład 1[\s\S]*?strzałka przypisania `←`\./,
    "**Schemat:** owal START → równoległobok „wczytaj a, b” → romb „a > b?” → (TAK) prostokąt „wynik ← a” / (NIE) prostokąt „wynik ← b” → równoległobok „wypisz wynik” → owal STOP.")
  .replace(/\n\*\*Schemat blokowy\*\* \(przykład 2[\s\S]*?wypisuje sumę\.\n/, "");

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

console.log("== PLIK SQL JEST ŚWIEŻY ==");
{
  const norm = (s) => s.replace(/\r\n/g, "\n");
  const oryginal = read(PLIK);
  execFileSync(process.execPath, [join(repo, "scripts", "teoria", "schematy-przyklady.mjs")], { stdio: "pipe" });
  const po = read(PLIK);
  writeFileSync(root + PLIK, oryginal);
  ok(`${PLIK} odpowiada scripts/teoria/schematy-przyklady.mjs i notatce .md`, norm(oryginal) === norm(po));
}

console.log("\n== RYSUNKI ==");
{
  const bloki = [...md.matchAll(/```text\n([\s\S]*?)\n```/g)].map((m) => m[1]);
  ok("dwa schematy w blokach ```text", bloki.length === 2, String(bloki.length));
  ok("rysunki tylko ze znaków ASCII (równa szerokość w każdej czcionce)", bloki.every((b) => /^[\x20-\x7e\n]*$/.test(b)));
  ok("każdy schemat ma START, STOP, romb z TAK/NIE i wejście/wyjście",
    bloki.every((b) => b.includes("( START )") && b.includes("( STOP )") && b.includes("TAK") && b.includes("NIE") && /\/\s+(wczytaj|wypisz)/.test(b)));
  ok("drugi schemat ma pętlę (strzałka powrotu)", bloki[1]?.includes("+<---"));
  ok("rysunek mieści się w 64 znakach szerokości", bloki.every((b) => b.split("\n").every((l) => l.length <= 64)));
  ok("skrót starej notatki w generatorze zgadza się z jej odtworzeniem",
    readFileSync(join(repo, "scripts", "teoria", "schematy-przyklady.mjs"), "utf8")
      .includes((await import("node:crypto")).createHash("md5").update(STARA, "utf8").digest("hex")));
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
const notatka = async () =>
  (await db.query(`select content_md from subtopic_notes where subtopic_id = $1`, [ID])).rows[0]?.content_md?.replace(/\r\n/g, "\n");

console.log("\n== ŚWIEŻA BAZA ==");
ok("notatka ze schematami (z 035)", (await notatka()) === md);

console.log("\n== AKTUALIZACJA STAREJ BAZY ==");
{
  await db.query(`update subtopic_notes set content_md = $1 where subtopic_id = $2`, [STARA, ID]);
  await db.exec(read(PLIK));
  ok("stara notatka z 035 podmieniona na wersję ze schematami", (await notatka()) === md);
  await db.query(`update subtopic_notes set content_md = $1 where subtopic_id = $2`, [STARA.replace(/\n/g, "\r\n"), ID]);
  await db.exec(read(PLIK));
  ok("podmiana działa też przy końcach linii CRLF", (await notatka()) === md);
  await db.exec(read(PLIK));
  ok("ponowne uruchomienie niczego nie psuje", (await notatka()) === md);
}

console.log("\n== POPRAWKI NAUCZYCIELA ZOSTAJĄ ==");
{
  await db.query(`update subtopic_notes set content_md = $1 where subtopic_id = $2`, [STARA + "\n\nMoja uwaga.", ID]);
  await db.exec(read(PLIK));
  ok("notatka poprawiona w panelu nie jest nadpisywana", (await notatka()) === STARA + "\n\nMoja uwaga.");
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
