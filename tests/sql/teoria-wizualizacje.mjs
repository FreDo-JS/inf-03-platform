// Migracje 062 i 063 — znaczniki animacji i rysunków dopisywane do notatek, które są już w bazie.
import { PGlite } from "@electric-sql/pglite";
import { build as esbuild } from "esbuild";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");
const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIKI = ["062_wizualizacje_teorii.sql", "063_wizualizacje_teorii_2.sql"];
const ZNACZNIK = /!\[[^\]]+\]\(#wizualizacja-[a-z0-9-]+\)\n\n/g;

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

// notatki .md, w których są znaczniki
const lekcje = new Map();
for (const d of readdirSync(join(repo, "scripts", "teoria"), { withFileTypes: true }).filter((x) => x.isDirectory())) {
  for (const f of readdirSync(join(repo, "scripts", "teoria", d.name)).filter((x) => x.endsWith(".md"))) {
    const md = readFileSync(join(repo, "scripts", "teoria", d.name, f), "utf8").replace(/\r\n/g, "\n").trim();
    if (md.includes("(#wizualizacja-")) lekcje.set(f.replace(/\.md$/, ""), md);
  }
}

console.log("== PLIK SQL JEST ŚWIEŻY ==");
{
  const norm = (s) => s.replace(/\r\n/g, "\n");
  const oryginaly = PLIKI.map(read);
  execFileSync(process.execPath, [join(repo, "scripts", "teoria", "wizualizacje.mjs")], { stdio: "pipe" });
  PLIKI.forEach((plik, i) => {
    const po = read(plik);
    writeFileSync(root + plik, oryginaly[i]);
    ok(`${plik} odpowiada scripts/teoria/wizualizacje.mjs i notatkom .md`, norm(oryginaly[i]) === norm(po));
  });
  ok("są notatki ze znacznikami", lekcje.size > 0, String(lekcje.size));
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
const notatka = async (id) => (await db.query(`select content_md from subtopic_notes where subtopic_id = $1`, [id])).rows[0]?.content_md;
const ustaw = (id, tresc) => db.query(`update subtopic_notes set content_md = $1 where subtopic_id = $2`, [tresc, id]);
/** obie paczki, także w odwrotnej kolejności */
const wgraj = async (pliki = PLIKI) => { for (const f of pliki) await db.exec(read(f)); };
const rozne = async (oczekiwane) => {
  const zle = [];
  for (const [id, md] of lekcje) if ((await notatka(id)) !== oczekiwane(md, id)) zle.push(id);
  return zle.join(", ");
};

console.log("\n== ŚWIEŻA BAZA ==");
{
  const zle = await rozne((md) => md);
  ok("notatki takie jak w plikach .md, każdy znacznik raz", !zle, zle);
}

console.log("\n== BAZA Z NOTATKAMI SPRZED ZMIANY ==");
for (const [nazwa, konce] of [["LF", (s) => s], ["CRLF", (s) => s.replace(/\n/g, "\r\n")]]) {
  for (const [id, md] of lekcje) await ustaw(id, konce(md.replace(ZNACZNIK, "")));
  const inne = (await db.query(`select md5(string_agg(content_md, '|' order by subtopic_id)) h from subtopic_notes where subtopic_id <> all($1)`, [[...lekcje.keys()]])).rows[0].h;
  await wgraj();
  let zle = await rozne((md) => md);
  ok(`${nazwa}: po 062 i 063 notatki są takie jak w .md`, !zle, zle);
  await wgraj([...PLIKI].reverse());
  zle = await rozne((md) => md);
  ok(`${nazwa}: ponowne uruchomienie nic nie dubluje`, !zle, zle);
  const po = (await db.query(`select md5(string_agg(content_md, '|' order by subtopic_id)) h from subtopic_notes where subtopic_id <> all($1)`, [[...lekcje.keys()]])).rows[0].h;
  ok(`${nazwa}: pozostałe notatki nietknięte`, inne === po);
}

console.log("\n== KOLEJNOŚĆ PACZEK DOWOLNA ==");
{
  for (const [id, md] of lekcje) await ustaw(id, md.replace(ZNACZNIK, ""));
  await wgraj([...PLIKI].reverse());
  const zle = await rozne((md) => md);
  ok("063 przed 062 daje to samo", !zle, zle);
}

console.log("\n== POPRAWKI NAUCZYCIELA ZOSTAJĄ ==");
{
  const [id, md] = [...lekcje][0];
  const uwaga = "\n\nMoja uwaga dla klasy 3B.";
  await ustaw(id, md.replace(ZNACZNIK, "") + uwaga);
  await wgraj();
  ok("poprawiona notatka dostaje rysunek i zachowuje tekst nauczyciela", (await notatka(id)) === md + uwaga);
  await ustaw(id, "Napisałem tę lekcję po swojemu.");
  await wgraj();
  ok("notatka bez pasującego nagłówka zostaje bez zmian", (await notatka(id)) === "Napisałem tę lekcję po swojemu.");
  const dluga = md.replace(ZNACZNIK, "") + "\n" + "a".repeat(19990 - md.replace(ZNACZNIK, "").length);
  await ustaw(id, dluga);
  await wgraj();
  ok("notatka przy limicie 20 000 znaków jest pomijana, bez błędu", (await notatka(id)) === dluga);
  await db.query(`delete from subtopic_notes where subtopic_id = $1`, [id]);
  await wgraj();
  ok("usunięta notatka nie wraca", (await notatka(id)) === undefined);
}

console.log("\n== ANIMACJA JOIN = PRAWDZIWY SQL ==");
{
  const res = await esbuild({ entryPoints: [join(repo, "lib", "teoria", "kroki.ts")], bundle: true, write: false, format: "esm", platform: "node" });
  const K = await import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
  await db.exec(`create temp table w_klasy (id int, nazwa text); create temp table w_uczniowie (id int, imie text, klasa_id int);`);
  for (const k of K.KLASY) await db.query(`insert into w_klasy values ($1, $2)`, [k.id, k.nazwa]);
  for (const u of K.UCZNIOWIE) await db.query(`insert into w_uczniowie values ($1, $2, $3)`, [u.id, u.imie, u.klasaId]);
  const klucz = (w) => w.map((x) => `${x.imie}/${x.klasa}`).sort().join(" ");
  for (const rodzaj of ["INNER", "LEFT", "RIGHT"]) {
    const { rows } = await db.query(`select u.imie, k.nazwa as klasa from w_uczniowie u ${rodzaj} join w_klasy k on k.id = u.klasa_id`);
    const anim = K.krokiZlaczenia(rodzaj).at(-1).wynik;
    ok(`${rodzaj} JOIN: ${rows.length} wierszy jak w bazie`, klucz(rows) === klucz(anim), `${klucz(rows)} vs ${klucz(anim)}`);
  }
}

console.log("\n== ANIMACJA SQL INJECTION = PRAWDZIWY SQL ==");
{
  const res = await esbuild({ entryPoints: [join(repo, "lib", "teoria", "kroki2.ts")], bundle: true, write: false, format: "esm", platform: "node" });
  const K = await import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
  await db.exec(`create temp table uzytkownicy (nr serial, login text, haslo text);`);
  for (const u of K.UZYTKOWNICY) await db.query(`insert into uzytkownicy (login, haslo) values ($1, $2)`, [u.login, u.haslo]);
  for (const wpis of Object.keys(K.WPISY)) {
    const { login, haslo } = K.WPISY[wpis];
    const sklejone = K.zapytanieSql("sklejanie", wpis);
    const tekst = sklejone.fragmenty.map((f) => f.t).join("");
    ok(`${wpis}: fragmenty składają się w sklejone zapytanie`, tekst === `SELECT * FROM uzytkownicy WHERE login = '${login}' AND haslo = '${haslo}'`, tekst);
    const a = (await db.query(tekst)).rows.map((r) => r.login);
    ok(`${wpis}: sklejanie zwraca ${a.join(", ")}`, a.join() === sklejone.znalezieni.join(), sklejone.znalezieni.join());
    const przygotowane = K.zapytanieSql("przygotowane", wpis);
    let nr = 0;
    const b = (await db.query(przygotowane.fragmenty[0].t.replace(/\?/g, () => `$${++nr}`), [login, haslo])).rows.map((r) => r.login);
    ok(`${wpis}: zapytanie przygotowane zwraca ${b.join(", ") || "nic"}`, b.join() === przygotowane.znalezieni.join(), przygotowane.znalezieni.join());
  }
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
