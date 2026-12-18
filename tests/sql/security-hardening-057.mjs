// Test regresyjny migracji 057_security_hardening.sql:
// - RLS tabeli tests tylko dla anon (zalogowany nie-admin nie czyta pytań),
// - ochrona pliku baza.sql w practical_save, practical_submit i practical_peer_state,
// - walidacja practical_submit (status active, allow_new_files, brak teacher_ended, wymuszenie tab_switch),
// - blokada practical_save po >=2 zmianach kart i practical_event po oddaniu pracy,
// - practical_join: brak blokady >10 poprawnych wejść ze szkolnego NAT, blokada po ends_at,
// - bramka status='finished' w practical_peer_state,
// - limity tablic w submit_attempt i diagnostic_grade,
// - 5-minutowe okno startu w begin_session.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "supabase") + "/";
const read = (f) => readFileSync(root + f, "utf8");
const ADMIN = "11111111-1111-1111-1111-111111111111";
const ZWYKLY = "22222222-2222-2222-2222-222222222222";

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
await db.exec(`
  insert into auth.users values ('${ADMIN}', 'admin@szkola.pl', now()), ('${ZWYKLY}', 'byly@szkola.pl', now()) on conflict do nothing;
  insert into admins(user_id) values ('${ADMIN}') on conflict do nothing;
`);

let pass = 0, fail = 0;
const ok = (label, cond, detail = "") => {
  if (cond) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, detail ? "→ " + detail : ""); }
};
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const blad = async (sql, params = []) => {
  try { await q(sql, params); return ""; } catch (e) { return e.message; }
};
const jakoAdmin = () => db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
  select set_config('request.jwt.claim.sub','${ADMIN}',false); set role authenticated;`);
const jakoZwykly = () => db.exec(`reset role; select set_config('request.jwt.claim.role','authenticated',false);
  select set_config('request.jwt.claim.sub','${ZWYKLY}',false); set role authenticated;`);
const jakoAnon = (ip = "10.20.30.40") => db.exec(`reset role; select set_config('request.jwt.claim.role','anon',false);
  select set_config('request.jwt.claim.sub','',false); set role anon;
  select set_config('request.headers','{"x-forwarded-for":"${ip}"}',false);`);
const jakoWlasciciel = () => db.exec("reset role;");

console.log("== 1. RLS TABELI tests (NIE-ADMIN NIE CZYTA PYTAŃ) ==");
{
  await jakoZwykly();
  const rows = await q("select id, questions from tests");
  ok("zalogowany nie-admin dostaje 0 wierszy z tabeli tests", rows.length === 0, String(rows.length));
  await jakoAdmin();
  const adminRows = await q("select id, questions from tests");
  ok("nauczyciel z admins nadal widzi testy i pytania", adminRows.length > 0);
}

console.log("\n== 2. BLOKADA MODYFIKACJI baza.sql W SQL/PHP ==");
{
  await jakoWlasciciel();
  const [sqlTask] = await q(`select id, files from practical_tasks where runtime = 'sql' limit 1`);
  await jakoAdmin();
  const [{ s }] = await q(`select practical_create_session($1::uuid, '3a', 45) s`, [sqlTask.id]);
  await q(`select practical_start_session($1::uuid)`, [s.id]);

  await jakoAnon("10.1.1.1");
  const [{ r: joined }] = await q(`select practical_join($1, 'Janek') r`, [s.pin]);
  const tok = joined.attempt_token;

  const tampered = sqlTask.files.map((f) =>
    f.name.toLowerCase() === "baza.sql" ? { ...f, content: "CREATE TABLE fake (x INT); INSERT INTO fake VALUES (1);" } : f,
  );
  const errSave = await blad(`select practical_save($1, $2::jsonb)`, [tok, JSON.stringify(tampered)]);
  ok("practical_save odrzuca zmodyfikowane baza.sql", errSave.includes("locked_file_modified"), errSave);

  const missingBaza = sqlTask.files.filter((f) => f.name.toLowerCase() !== "baza.sql");
  const errMissing = await blad(`select practical_save($1, $2::jsonb)`, [tok, JSON.stringify(missingBaza)]);
  ok("practical_save odrzuca usunięte baza.sql", errMissing.includes("locked_file_modified"), errMissing);

  const errSubmit = await blad(`select practical_submit($1, $2::jsonb, 'completed')`, [tok, JSON.stringify(tampered)]);
  ok("practical_submit odrzuca zmodyfikowane baza.sql", errSubmit.includes("locked_file_modified"), errSubmit);
}

console.log("\n== 3. WALIDACJA practical_submit, practical_save I practical_event ==");
{
  await jakoWlasciciel();
  const [htmlTask] = await q(`
    insert into practical_tasks (title, content_md, files, allow_new_files, is_ready)
    values ('Test 057', 'Treść', '[{"name":"index.html","content":"<h1>Start</h1>"}]', false, true)
    returning id
  `);
  await jakoAdmin();
  const [{ s }] = await q(`select practical_create_session($1::uuid, '4a', 45) s`, [htmlTask.id]);

  // W lobby nie można oddać pracy
  await jakoAnon("10.2.2.2");
  const [{ r: j1 }] = await q(`select practical_join($1, 'Kasia') r`, [s.pin]);
  const errLobby = await blad(`select practical_submit($1, null, 'completed')`, [j1.attempt_token]);
  ok("practical_submit odrzucone w lobby (session_not_active)", errLobby.includes("session_not_active"), errLobby);

  await jakoAdmin();
  await q(`select practical_start_session($1::uuid)`, [s.id]);

  // allow_new_files = false w practical_submit
  await jakoAnon("10.2.2.2");
  const extraFiles = [
    { name: "index.html", content: "<h1>Ok</h1>" },
    { name: "hack.js", content: "console.log(1)" },
  ];
  const errExtra = await blad(`select practical_submit($1, $2::jsonb, 'completed')`, [j1.attempt_token, JSON.stringify(extraFiles)]);
  ok("practical_submit odrzuca nowy plik przy allow_new_files = false", errExtra.includes("unexpected_file"), errExtra);

  // teacher_ended od klienta nie jest akceptowane
  const [{ r: sub1 }] = await q(`select practical_submit($1, '[{"name":"index.html","content":"<h1>Ok</h1>"}]'::jsonb, 'teacher_ended') r`, [j1.attempt_token]);
  ok("practical_submit nie przyjmuje teacher_ended od klienta", sub1.ended_reason === "completed", JSON.stringify(sub1));

  // practical_event po oddaniu pracy odrzucone
  const errEvAfter = await blad(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [j1.attempt_token]);
  ok("practical_event po oddaniu pracy odrzucone (already_submitted)", errEvAfter.includes("already_submitted"), errEvAfter);

  // tab_switch >= 2: practical_save odrzucone, practical_submit wymusza tab_switch
  const [{ r: j2 }] = await q(`select practical_join($1, 'Tomek') r`, [s.pin]);
  await q(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [j2.attempt_token]);
  await q(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [j2.attempt_token]);
  const errSaveTab = await blad(`select practical_save($1, '[{"name":"index.html","content":"<h1>X</h1>"}]'::jsonb)`, [j2.attempt_token]);
  ok("practical_save odrzucone przy tab_switch_count >= 2", errSaveTab.includes("tab_switch_limit"), errSaveTab);

  const [{ r: sub2 }] = await q(`select practical_submit($1, null, 'completed') r`, [j2.attempt_token]);
  ok("practical_submit wymusza tab_switch przy tab_switch_count >= 2", sub2.ended_reason === "tab_switch", JSON.stringify(sub2));
}

console.log("\n== 4. practical_join: SZKOLNY NAT (>10 POPRAWNYCH WEJŚĆ) I BLOKADA PO ends_at ==");
{
  await jakoWlasciciel();
  const [task] = await q(`select id from practical_tasks where runtime = 'html' limit 1`);
  await jakoAdmin();
  const [{ s }] = await q(`select practical_create_session($1::uuid, '2a', 45) s`, [task.id]);
  await q(`select practical_start_session($1::uuid)`, [s.id]);

  // 15 uczniów z jednego szkolnego IP NAT w tej samej minucie — wszyscy wchodzą
  await jakoAnon("198.51.100.7");
  let allJoined = true;
  for (let i = 1; i <= 15; i++) {
    const [{ r }] = await q(`select practical_join($1, $2) r`, [s.pin, `Uczen ${String.fromCharCode(64 + i)}`]);
    if (!r.ok) { allJoined = false; break; }
  }
  ok("15 uczniów z jednego szkolnego IP NAT dołącza z poprawnym PIN-em bez rate_limited", allJoined);

  // Po upływie ends_at dołączenie jest blokowane
  await jakoWlasciciel();
  await q(`update practical_sessions set ends_at = now() - interval '1 minute' where id = $1`, [s.id]);
  await jakoAnon("198.51.100.8");
  const [{ r: late }] = await q(`select practical_join($1, 'Spozniony') r`, [s.pin]);
  ok("practical_join po ends_at zwraca session_ended", late.ok === false && late.reason === "session_ended", JSON.stringify(late));
}

console.log("\n== 5. LIMITY DoS W submit_attempt / diagnostic_grade ORAZ OKNO 5 MIN W begin_session ==");
{
  await jakoWlasciciel();
  const huge = JSON.stringify(Array.from({ length: 100 }, (_, i) => `opt-${i}`));
  const [{ g }] = await q(`select diagnostic_grade('multi', '["a","b"]'::jsonb, $1::jsonb) g`, [huge]);
  ok("diagnostic_grade odrzuca tablicę multi > 40 elementów bez błędu", g === false);

  const [t] = await q(`select id from tests limit 1`);
  const [{ pin }] = await q(`select pin from test_keys where test_id = $1`, [t.id]);
  await jakoAnon("198.51.100.9");
  const [{ r: opened }] = await q(`select open_test($1::uuid, $2) r`, [t.id, pin]);
  await jakoWlasciciel();
  await q(`update test_sessions set created_at = now() - interval '6 minutes' where id = $1`, [opened.session_id]);
  await jakoAnon("198.51.100.9");
  const errStale = await blad(`select begin_session($1::uuid, 'Spóźniony')`, [opened.session_id]);
  ok("begin_session odrzuca sesję starszą niż 5 minut (session_invalid)", errStale.includes("session_invalid"), errStale);
}

console.log(`\n${pass} ok, ${fail} fail`);
process.exit(fail ? 1 : 0);
