// Migracja 047 — ocena zero-jedynkowa w praktyce: każda pozycja zadania za 1 pkt,
// przeliczenie wcześniej ocenionych prac i blokada innych punktów w bazie.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const MIGRACJA = "047_praktyka_zero_jedynkowo.sql";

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
// wszystkie migracje PRZED 047 — żeby wstawić dane w starym kształcie
const numerowane = readdirSync(root).filter((f) => /^\d{3}_.*\.sql$/.test(f)).sort();
const przed = numerowane.filter((f) => f < MIGRACJA);
const po = numerowane.filter((f) => f > MIGRACJA);
for (const f of ["schema.sql", przed[0], "seed.sql", ...przed.slice(1)]) {
  await db.exec(f === "schema.sql" ? read(f).replace("create extension if not exists pgcrypto;", "") : read(f));
}

let pass = 0, fail = 0;
const ok = (label, warunek, szczegol = "") => {
  if (warunek) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, szczegol ? "→ " + szczegol : ""); }
};
const q = async (sql, params = []) => (await db.query(sql, params)).rows;

// stare dane: wagi punktów i oceny cząstkowe
const [zadanie] = await q(
  `insert into practical_tasks (title, auto_tests, manual_criteria, is_ready) values ('Stare wagi',
     '[{"id":"t1","name":"A","points":3,"type":"selector_count","page":"index.html","selector":"h1","min":1},
       {"id":"t2","name":"B","points":2,"type":"selector_count","page":"index.html","selector":"p","min":1}]',
     '[{"id":"k1","name":"Wygląd","points":4},{"id":"k2","name":"Kod","points":5}]', true) returning id`);
const [sesja] = await q(`insert into practical_sessions (task_id, class_name, pin, minutes, status)
  values ($1, '4e', '111222', 60, 'finished') returning id`, [zadanie.id]);
const [praca] = await q(
  `insert into practical_attempts (session_id, student_name, attempt_token_hash, result_token, status,
     auto_results, overrides, manual_scores, final_percent)
   values ($1, 'Ola', 'h1', 'r1', 'reviewed',
     '[{"id":"t1","passed":true,"points":3,"message":"ok"},{"id":"t2","passed":false,"points":0,"message":"brak"}]',
     '[{"id":"t2","passed":true,"points":1.5,"reason":"akapit jest, tylko w div"}]',
     '[{"id":"k1","points":2,"comment":"Ładnie"},{"id":"k2","points":1}]', 50) returning id`, [sesja.id]);

await db.exec(read(MIGRACJA));
for (const f of po) await db.exec(read(f));

console.log("== ZADANIA ==");
{
  const [t] = await q(`select auto_tests, manual_criteria from practical_tasks where id = $1`, [zadanie.id]);
  ok("testy i kryteria zadania za 1 pkt", [...t.auto_tests, ...t.manual_criteria].every((p) => p.points === 1),
    JSON.stringify([...t.auto_tests, ...t.manual_criteria].map((p) => p.points)));
  ok("reszta pól pozycji bez zmian (kolejność, typ, selektor)",
    t.auto_tests.map((x) => x.id).join() === "t1,t2" && t.auto_tests[0].selector === "h1" && t.manual_criteria[1].name === "Kod");
  const [{ n }] = await q(`select count(*)::int n from practical_tasks t
    where exists (select 1 from jsonb_array_elements(t.auto_tests || t.manual_criteria) x where (x->>'points')::numeric <> 1)`);
  ok("żadne zadanie w bazie (także z migracji 007, 017, 027, 038) nie ma innych punktów", n === 0, String(n));
  const [{ ile }] = await q(`select count(*)::int ile from practical_tasks where jsonb_array_length(auto_tests) > 0`);
  ok("zadania wzorcowe są w bazie (test ma na czym pracować)", ile >= 8, String(ile));
}

console.log("\n== OCENY PRAC ==");
{
  const [a] = await q(`select auto_results, overrides, manual_scores, final_percent from practical_attempts where id = $1`, [praca.id]);
  ok("wynik automatu: zaliczony 1, niezaliczony 0",
    a.auto_results.find((r) => r.id === "t1").points === 1 && a.auto_results.find((r) => r.id === "t2").points === 0);
  ok("korekta nauczyciela: zaliczona = 1 pkt, uzasadnienie zostaje",
    a.overrides[0].points === 1 && a.overrides[0].reason === "akapit jest, tylko w div");
  ok("kryterium z co najmniej połową punktów = spełnia (1), komentarz zostaje",
    a.manual_scores.find((m) => m.id === "k1").points === 1 && a.manual_scores.find((m) => m.id === "k1").comment === "Ładnie");
  ok("kryterium z mniej niż połową punktów = nie spełnia (0)", a.manual_scores.find((m) => m.id === "k2").points === 0);
  ok("procent policzony od nowa: (1 + 1 + 1) / 4 = 75%", Number(a.final_percent) === 75, String(a.final_percent));
}

console.log("\n== BLOKADA W BAZIE ==");
{
  const [za5] = await q(`insert into practical_tasks (title, manual_criteria)
    values ('Za 5', '[{"id":"k1","name":"X","description":"opis","points":5}]') returning manual_criteria`);
  ok("kryterium zapisane z 5 pkt trafia do bazy jako 1 pkt (reszta pól bez zmian)",
    za5.manual_criteria[0].points === 1 && za5.manual_criteria[0].description === "opis", JSON.stringify(za5.manual_criteria));
  const [pol] = await q(`update practical_tasks set auto_tests = jsonb_set(auto_tests, '{0,points}', '0.5') where id = $1
    returning auto_tests`, [zadanie.id]);
  ok("zmiana testu na 0,5 pkt wraca do 1 pkt", pol.auto_tests[0].points === 1, JSON.stringify(pol.auto_tests[0]));
  let blad = "";
  try { await db.exec(read("038_praktyka_react_zadanie.sql")); } catch (e) { blad = e.message; }
  ok("ponowne wgranie starej migracji z wagami (038) nie wywraca się", blad === "", blad);
  const [{ n }] = await q(`select count(*)::int n from practical_tasks t
    where exists (select 1 from jsonb_array_elements(t.auto_tests || t.manual_criteria) x where (x->>'points')::numeric <> 1)`);
  ok("…i po nim nadal żadne zadanie nie ma innych punktów", n === 0, String(n));

  await db.exec(`insert into auth.users values ('11111111-1111-1111-1111-111111111111', 'n@szkola.pl', now()) on conflict do nothing;
    insert into admins(user_id) values ('11111111-1111-1111-1111-111111111111') on conflict do nothing;
    select set_config('request.jwt.claim.role','authenticated',false);
    select set_config('request.jwt.claim.sub','11111111-1111-1111-1111-111111111111',false); set role authenticated;`);
  const zmiana = await q(`update practical_tasks set title = 'Nowy tytuł' where id = $1 returning 1`, [zadanie.id]);
  ok("nauczyciel edytuje zadanie (CHECK działa z jego uprawnieniami)", zmiana.length === 1);
  await db.exec("reset role;");
}

console.log("\n== POWTARZALNOŚĆ ==");
{
  const [przedPonownym] = await q(`select manual_scores, overrides, final_percent from practical_attempts where id = $1`, [praca.id]);
  await db.exec(read(MIGRACJA));
  const [poPonownym] = await q(`select manual_scores, overrides, final_percent from practical_attempts where id = $1`, [praca.id]);
  ok("ponowne uruchomienie nie zmienia ocen", JSON.stringify(przedPonownym) === JSON.stringify(poPonownym),
    JSON.stringify([przedPonownym, poPonownym]));
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
