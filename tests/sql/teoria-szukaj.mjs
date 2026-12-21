// Wyszukiwarka teorii na prawdziwych notatkach: odczyt jako anon i to, czy na górze jest właściwa lekcja.
import { PGlite } from "@electric-sql/pglite";
import { build as esbuild } from "esbuild";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

const res = await esbuild({ entryPoints: [join(repo, "lib/teoria/szukaj.ts")], bundle: true, write: false, format: "esm", platform: "node" });
const S = await import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));

const db = new PGlite();
await db.exec(`
  create role anon nologin; create role authenticated nologin;
  create schema auth; create table auth.users (id uuid primary key, email text, email_confirmed_at timestamptz);
  create function auth.role() returns text language sql stable as $$ select 'anon' $$;
  create function auth.uid() returns uuid language sql stable as $$ select null::uuid $$;
  grant usage on schema auth to anon, authenticated;
  grant usage on schema public to anon, authenticated;
  alter default privileges in schema public grant all on tables to anon, authenticated;
  create publication supabase_realtime;
`);
const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
for (const f of ["schema.sql", numerowane[0], "seed.sql", ...numerowane.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
}
const ile = (await db.query("select count(*)::int n from subtopic_notes")).rows[0].n;

console.log("== ODCZYT BEZ LOGOWANIA ==");
await db.exec("set role anon");
const notatki = (await db.query(`
  select s.id, s.title tytul, c.title dzial, c.qualification kwalifikacja, n.content_md tresc
  from subtopic_notes n join subtopics s on s.id = n.subtopic_id join categories c on c.id = s.category_id
  order by c.position, s.position`)).rows;
ok("anon widzi wszystkie notatki, tytuły i działy", ile > 0 && notatki.length === ile, `${notatki.length} z ${ile}`);
// serwer pobiera je jednym zapytaniem, a Supabase oddaje najwyżej 1000 wierszy
ok("notatek jest mniej niż 1000", ile < 1000, String(ile));

console.log("\n== WŁAŚCIWA LEKCJA NA GÓRZE ==");
const indeks = S.zbudujIndeks(notatki);
/** pierwszy wynik w danej kwalifikacji */
const pierwszy = (q, kw = "inf03") => S.szukaj(indeks, q).trafienia.find((t) => t.kwalifikacja === kw)?.id;
for (const [q, id, kw] of [
  ["JOIN", "sql-join"],
  ["left join", "sql-join"],
  ["pętla", "cpp-petle"],
  ["petle", "cpp-petle"],
  ["for", "cpp-petle"],
  ["flexbox", "css-uklad"],
  ["z-index", "css-uklad"],
  ["$_POST", "php-formularze"],
  ["mysqli_connect", "php-mysqli"],
  ["GROUP BY", "sql-agregacja"],
  ["SQL injection", "sec-sqli"],
  ["WPF", "inf04-desktop-wpf", "inf04"],
  ["useState", "inf04-react-komponenty", "inf04"],
  ["sortowanie bąbelkowe", "inf04-sortowanie", "inf04"],
]) {
  const jest = pierwszy(q, kw);
  ok(`„${q}” → ${id}`, jest === id, String(jest));
}

console.log("\n== KAŻDA NOTATKA DA SIĘ ZNALEŹĆ ==");
{
  const zle = notatki.filter((n) => !S.szukaj(indeks, n.tytul).trafienia.slice(0, 3).some((t) => t.id === n.id)).map((n) => n.id);
  ok("po swoim tytule w pierwszej trójce", zle.length === 0, zle.join(", "));
}
{
  // znaczniki Markdownu i rysunków nie wychodzą do podglądu
  const zle = [];
  const bezKodu = (md) => md.replace(/\r\n/g, "\n").replace(/^```[\s\S]*?^```/gm, "");
  for (const n of notatki) {
    for (const s of S.sekcjeNotatki(bezKodu(n.tresc))) if (/#wizualizacja-|\*\*[^\s*]|^#{1,6} (?!·)|\]\(http/.test(s.tekst)) zle.push(`${n.id}: ${s.naglowek}`);
  }
  ok("treść bez znaczników Markdownu", zle.length === 0, zle.slice(0, 8).join(" | "));
}
{
  // okno teorii przewija do nagłówka o tej nazwie, więc nazwa musi istnieć i być jedna
  const zle = [];
  for (const n of notatki) {
    const h = S.sekcjeNotatki(n.tresc).map((s) => s.naglowek).filter(Boolean);
    if (new Set(h).size !== h.length) zle.push(n.id);
  }
  ok("nagłówki w notatce się nie powtarzają", zle.length === 0, zle.join(", "));
}
{
  const t = performance.now();
  for (let i = 0; i < 20; i++) S.szukaj(indeks, "pętla tablica funkcja for klasa obiekt");
  const ms = (performance.now() - t) / 20;
  ok("zapytanie z 6 słowami poniżej 150 ms", ms < 150, ms.toFixed(1) + " ms");
}

console.log(`\nRazem: ${pass} ok, ${fail} błędów`);
process.exit(fail ? 1 : 0);
