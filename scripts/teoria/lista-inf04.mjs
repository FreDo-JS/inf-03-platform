// Pomocnik: wypisuje działy i podtematy INF.04 po wszystkich migracjach (PGlite),
// razem z informacją, które podtematy mają już teorię w scripts/teoria/.
//   node scripts/teoria/lista-inf04.mjs
import { PGlite } from "@electric-sql/pglite";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");

const db = new PGlite();
await db.exec(`
  create role anon nologin; create role authenticated nologin;
  create schema auth; create table auth.users (id uuid primary key, email text, email_confirmed_at timestamptz);
  create function auth.role() returns text language sql stable as $$ select 'anon' $$;
  create function auth.uid() returns uuid language sql stable as $$ select null::uuid $$;
  create publication supabase_realtime;
`);
const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
for (const f of ["schema.sql", numerowane[0], "seed.sql", ...numerowane.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
}
const kat = (await db.query(`select id, title, position from categories where qualification = 'inf04' order by position`)).rows;
for (const k of kat) {
  console.log(`\n## ${k.position}. ${k.id} — ${k.title}`);
  const sub = (await db.query(`select s.id, s.title, (select count(*) from subtopic_notes n where n.subtopic_id = s.id)::int as nota
    from subtopics s where s.category_id = $1 order by s.position`, [k.id])).rows;
  for (const s of sub) {
    const plik = existsSync(join(here, k.id, s.id + ".md"));
    console.log(`  ${plik ? "[x]" : "[ ]"} ${s.id} — ${s.title}`);
  }
}
