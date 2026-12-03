// Migracja 045 — temat 6 działu inf04-web: Node.js + Express zamiast ASP.NET Core.
import { PGlite } from "@electric-sql/pglite";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, "..", "..");
const root = join(repo, "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const PLIK = "045_backend_node_express.sql";
const ID = "inf04-backend-aspnet";
const md = readFileSync(join(repo, "scripts", "teoria", "inf04-web", `${ID}.md`), "utf8").replace(/\r\n/g, "\n").trim();

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};

console.log("== PLIK SQL JEST ŚWIEŻY ==");
{
  const norm = (s) => s.replace(/\r\n/g, "\n");
  const oryginal = read(PLIK);
  execFileSync(process.execPath, [join(repo, "scripts", "teoria", "backend-node.mjs")], { stdio: "pipe" });
  const po = read(PLIK);
  writeFileSync(root + PLIK, oryginal);
  ok(`${PLIK} odpowiada scripts/teoria/backend-node.mjs i notatce .md`, norm(oryginal) === norm(po));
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
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
// Na Windowsie git oddaje plik SQL z CRLF, więc notatka w bazie testowej ma \r\n —
// porównujemy treść, nie końce linii (tak samo jak md wyżej).
const notatka = async () =>
  (await q(`select content_md from subtopic_notes where subtopic_id = $1`, [ID]))[0]?.content_md?.replace(/\r\n/g, "\n");
const linki = async () => (await q(`select url from subtopic_links where subtopic_id = $1 order by sort_order, url`, [ID])).map((r) => r.url);

console.log("\n== ŚWIEŻA BAZA ==");
{
  const [s] = await q(`select title, category_id, position from subtopics where id = $1`, [ID]);
  ok("podtemat jest dalej szóstym tematem działu inf04-web", s?.category_id === "inf04-web" && s?.position === 6, JSON.stringify(s));
  ok("tytuł mówi o Node.js i Express", /Node\.js/.test(s?.title ?? "") && /Express/.test(s?.title ?? "") && !/ASP/.test(s?.title ?? ""), s?.title);
  const [c] = await q(`select description from categories where id = 'inf04-web'`);
  ok("opis działu bez ASP.NET, z Node.js i Express", !/ASP\.NET/.test(c.description) && /Node\.js i Express/.test(c.description), c.description);
  const l = await linki();
  ok("link do ASP.NET zastąpiony dokumentacją Expressa i Node.js",
    !l.some((u) => u.includes("aspnet")) && l.some((u) => u.includes("expressjs.com")) && l.some((u) => u.includes("nodejs.org")), JSON.stringify(l));
  ok("notatka to treść z pliku .md (Node.js + Express)", (await notatka()) === md);
  ok("notatka ma szkielet serwera: express(), app.get, app.listen, express.json, cors",
    ["express()", "app.get(", "app.listen(", "express.json()", "cors("].every((t) => md.includes(t)));
}

console.log("\n== AKTUALIZACJA STAREJ BAZY ==");
{
  await db.exec(`
    update subtopics set title = 'Backend w ASP.NET Core Web API i komunikacja z frontendem' where id = '${ID}';
    update categories set description = 'Komponenty, stan, zdarzenia, routing, asynchroniczność i JSON, backend ASP.NET Core. (INF.04.7)' where id = 'inf04-web';
    delete from subtopic_links where subtopic_id = '${ID}';
    insert into subtopic_links (subtopic_id, label, url, sort_order)
      values ('${ID}', 'ASP.NET Core — Web API', 'https://learn.microsoft.com/en-us/aspnet/core/web-api/', 0);
    update subtopic_notes set content_md = '**W skrócie:** **ASP.NET Core Web API** to framework .NET…' where subtopic_id = '${ID}';
  `);
  await db.exec(read(PLIK));
  ok("stary tytuł podmieniony", /Express/.test((await q(`select title from subtopics where id = $1`, [ID]))[0].title));
  ok("stara notatka o ASP.NET podmieniona na Node.js + Express", (await notatka()) === md);
  const l = await linki();
  ok("linki: 3, bez ASP.NET", l.length === 3 && !l.some((u) => u.includes("aspnet")), JSON.stringify(l));
  await db.exec(read(PLIK));
  ok("ponowne uruchomienie nie dubluje linków", (await linki()).length === 3);
}

console.log("\n== POPRAWKI NAUCZYCIELA ZOSTAJĄ ==");
{
  await db.exec(`update subtopic_notes set content_md = 'Poprawione przez nauczyciela' where subtopic_id = '${ID}';
                 update subtopics set title = 'Mój własny tytuł' where id = '${ID}';`);
  await db.exec(read(PLIK));
  ok("notatka poprawiona w panelu nie jest nadpisywana", (await notatka()) === "Poprawione przez nauczyciela");
  ok("tytuł zmieniony w panelu nie jest nadpisywany", (await q(`select title from subtopics where id = $1`, [ID]))[0].title === "Mój własny tytuł");
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
