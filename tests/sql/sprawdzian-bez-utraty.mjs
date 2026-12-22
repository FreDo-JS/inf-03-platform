// Migracja 064_sprawdzian_bez_utraty_pracy.sql:
// - błędne PIN-y liczone na urządzenie: jedna osoba nie zablokuje klasy,
// - limit opuszczeń z sesji/testu (0 = bez limitu), „Przywróć pracę” i powrót na innym komputerze,
// - dosłanie końcówki po „Zakończ sesję” (raz, 90 s, przed oceną koleżeńską),
// - zapis testu w trakcie, powrót po odświeżeniu, blokada zamiast zakończenia,
// - panel nauczyciela: nieoddane testy, wpuszczenie z powrotem, ocena zapisanych odpowiedzi,
// - brak dostępu do nowych funkcji i kolumn dla ucznia i konta spoza listy nauczycieli.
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
await db.exec(read("064_sprawdzian_bez_utraty_pracy.sql")); // ponowne wgranie nic nie psuje
await db.exec(`
  insert into auth.users values ('${ADMIN}', 'admin@szkola.pl', now()), ('${ZWYKLY}', 'byly@szkola.pl', now()) on conflict do nothing;
  insert into admins(user_id) values ('${ADMIN}') on conflict do nothing;
`);

let pass = 0, fail = 0;
const ok = (label, cond, detail = "") => {
  if (cond) { pass++; console.log("  ok   ", label); }
  else { fail++; console.log("  FAIL ", label, detail !== "" ? "→ " + (typeof detail === "string" ? detail : JSON.stringify(detail)) : ""); }
};
const q = async (sql, params = []) => (await db.query(sql, params)).rows;
const w = async (sql, params = []) => Object.values((await q(sql, params))[0])[0];
const blad = async (sql, params = []) => {
  try { await q(sql, params); return ""; } catch (e) { return e.message; }
};
const rola = (r, sub) => db.exec(`reset role; select set_config('request.jwt.claim.role','${r}',false);
  select set_config('request.jwt.claim.sub','${sub}',false); set role ${r};`);
const jakoAdmin = () => rola("authenticated", ADMIN);
const jakoZwykly = () => rola("authenticated", ZWYKLY);
const jakoAnon = async (ip = "10.20.30.40") => {
  await rola("anon", "");
  await db.exec(`select set_config('request.headers','{"x-forwarded-for":"${ip}"}',false);`);
};
const jakoWlasciciel = () => db.exec("reset role;");

const PLIKI = (tresc) => JSON.stringify([{ name: "index.html", content: tresc }]);
await jakoWlasciciel();
const zadanie = await w(`insert into practical_tasks (title, content_md, files, is_ready, allow_new_files)
  values ('Próbne', 'x', '${PLIKI("<p>start</p>")}'::jsonb, true, false) returning id`);

/** nowa, uruchomiona sesja; zwraca {id, pin} */
const sesja = async (limit = 2, kolezenska = false) => {
  await jakoAdmin();
  const s = await w(`select practical_create_session($1, '2a', 60)`, [zadanie]);
  await q(`update practical_sessions set leave_limit = $2, peer_review = $3 where id = $1`, [s.id, limit, kolezenska]);
  await q(`select practical_start_session($1)`, [s.id]);
  return s;
};
const dolacz = async (pin, imie, urzadzenie = null) => w(`select practical_join($1, $2, $3)`, [pin, imie, urzadzenie]);
const postarzZapis = async (id) => {
  await jakoWlasciciel();
  await q(`update practical_attempts set last_saved_at = now() - interval '5 seconds' where id = $1`, [id]);
  await jakoAnon();
};

// -----------------------------------------------------------------------------
console.log("== 1. BŁĘDNE PIN-Y NIE BLOKUJĄ KLASY (PRAKTYKA) ==");
{
  const s = await sesja();
  const zly = s.pin === "000000" ? "000001" : "000000";
  await jakoAnon();
  let r;
  for (let i = 0; i < 10; i++) r = await dolacz(zly, "Zły Uczeń", "urzadzenie-zle");
  ok("10 pomyłek z jednego urządzenia: jeszcze bad_pin", r.reason === "bad_pin", r);
  r = await dolacz(s.pin, "Zły Uczeń", "urzadzenie-zle");
  ok("to urządzenie jest zablokowane także z dobrym PIN-em", r.reason === "rate_limited", r);
  let weszlo = 0;
  for (let i = 0; i < 30; i++) {
    const imie = "Uczen " + String.fromCharCode(65 + (i % 26)) + (i >= 26 ? "a" : "b");
    if ((await dolacz(s.pin, imie, "komputer-" + i)).ok) weszlo++;
  }
  ok("30 uczniów z tego samego adresu wchodzi", weszlo === 30, String(weszlo));
  r = await dolacz(s.pin, "Stary Klient");
  ok("klient bez p_device też wchodzi (osobny licznik)", r.ok === true, r);

  await jakoAnon("10.99.0.1");
  for (let i = 0; i < 100; i++) r = await dolacz(zly, "Skrypt", "losowe-" + i);
  r = await dolacz(s.pin, "Skrypt", "losowe-nowe");
  ok("limit adresu nadal chroni przed zgadywaniem PIN-u (100/min)", r.reason === "rate_limited", r);
  await jakoAnon("10.99.0.2");
  r = await dolacz(s.pin, "Inny Adres", "x");
  ok("  …a inny adres działa", r.ok === true, r);

  await jakoWlasciciel();
  await q(`update practical_sessions set ends_at = now() - interval '1 second' where id = $1`, [s.id]);
  await jakoAnon("10.99.0.3");
  for (let i = 0; i < 12; i++) r = await dolacz(s.pin, "Spozniony", "spoznialski");
  ok("dobry PIN po czasie daje session_ended i nie liczy się jako pomyłka", r.reason === "session_ended", r);
}

// -----------------------------------------------------------------------------
console.log("\n== 2. BŁĘDNE PIN-Y NIE BLOKUJĄ KLASY (TESTY) ==");
await jakoAdmin();
const test = await w(`select create_test('Próbny test', 600, $1::jsonb, $2::jsonb, '654321', 'inf03')`, [
  JSON.stringify([
    { type: "input", text: "2+2" },
    { type: "closed", text: "Stolica", options: ["Warszawa", "Kraków"] },
    { type: "multi", text: "Parzyste", options: ["2", "3", "4"] },
  ]),
  JSON.stringify([["4"], ["Warszawa"], ["2", "4"]]),
]);
const otworz = (pin = "654321", dev = "dev") => w(`select open_test($1, $2, $3)`, [test.id, pin, dev]);
{
  await jakoAnon("10.1.1.1");
  let r;
  for (let i = 0; i < 20; i++) r = await otworz("000000", "zlosliwy");
  ok("20 pomyłek z jednego urządzenia: bad_pin", r.reason === "bad_pin", r);
  ok("to urządzenie jest zablokowane", (await otworz("654321", "zlosliwy")).reason === "rate_limited");
  let weszlo = 0;
  for (let i = 0; i < 30; i++) if ((await otworz("654321", "k" + i)).ok) weszlo++;
  ok("30 uczniów z tego samego adresu otwiera test", weszlo === 30, String(weszlo));
  ok("wywołanie bez p_device działa (stara wersja aplikacji)", (await w(`select open_test($1, '654321')`, [test.id])).ok === true);
  for (let i = 0; i < 130; i++) r = await otworz("000000", "s" + i);
  ok("limit adresu: 150 pomyłek w 5 minut", (await otworz("654321", "czysty")).reason === "rate_limited");
  await jakoAdmin();
  await w(`select set_test_pin($1, '654321')`, [test.id]);
  await jakoAnon("10.1.1.1");
  r = await otworz("654321", "czysty");
  ok("nowy PIN zdejmuje blokadę", r.ok === true, r);
  ok("open_test zwraca limit opuszczeń", r.leave_limit === 2, r.leave_limit);
}

// -----------------------------------------------------------------------------
console.log("\n== 3. LIMIT OPUSZCZEŃ W PRAKTYCE ==");
{
  const s = await sesja(3);
  await jakoAnon();
  const j = await dolacz(s.pin, "Ala Limit", "a");
  ok("stan zawiera limit i wykorzystane opuszczenia", j.state.session.leave_limit === 3 && j.state.leaves_used === 0, j.state.session);
  const t = j.attempt_token;
  const ev = (typ) => w(`select practical_event($1, $2, '{}'::jsonb)`, [t, typ]);
  await ev("tab_hidden");
  let r = await ev("focus_lost");
  ok("limit 3: dwa opuszczenia nie kończą pracy", r.should_end === false && r.leaves_used === 2, r);
  ok("  …i zapis nadal działa", (await w(`select practical_save($1, $2::jsonb)`, [t, PLIKI("a")])).ok === true);
  r = await ev("rejoin");
  ok("powrót po przerwie nie dobija do limitu", r.should_end === false && r.leaves_used === 2, r);
  r = await ev("tab_hidden");
  ok("trzecie opuszczenie kończy", r.should_end === true && r.leaves_used === 3, r);
  ok("zapis odrzucony po limicie", (await blad(`select practical_save($1, $2::jsonb)`, [t, PLIKI("b")])).includes("tab_switch_limit"));

  const s0 = await sesja(0);
  await jakoAnon();
  const bez = await dolacz(s0.pin, "Ola Bezlimitu", "b");
  for (let i = 0; i < 6; i++) r = await w(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [bez.attempt_token]);
  ok("limit 0: opuszczenia tylko zapisywane", r.should_end === false && r.tab_switch_count === 6, r);
  ok("  …zapis działa", (await w(`select practical_save($1, $2::jsonb)`, [bez.attempt_token, PLIKI("c")])).ok === true);
  r = await w(`select practical_submit($1, $2::jsonb, 'completed')`, [bez.attempt_token, PLIKI("c")]);
  ok("  …a oddanie ma powód completed", r.ended_reason === "completed", r);
  await jakoAdmin();
  ok("limit spoza 0–20 odrzucony (sesja)", (await blad(`update practical_sessions set leave_limit = 21 where id = '${s0.id}'`)).includes("leave_limit"));
  ok("limit spoza 0–20 odrzucony (test)", (await blad(`update tests set leave_limit = -1 where id = '${test.id}'`)).includes("leave_limit"));
}

// -----------------------------------------------------------------------------
console.log("\n== 4. PRZYWRÓĆ PRACĘ ==");
{
  const s = await sesja(2);
  await jakoAnon();
  const j = await dolacz(s.pin, "Jan Wraca", "k1");
  const id = j.state.attempt_id, t = j.attempt_token;
  await w(`select practical_save($1, $2::jsonb)`, [t, PLIKI("moja praca")]);
  await w(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [t]);
  await w(`select practical_event($1, 'tab_hidden', '{}'::jsonb)`, [t]);
  await w(`select practical_submit($1, $2::jsonb, 'tab_switch')`, [t, PLIKI("moja praca")]);
  ok("praca oddana przez limit", (await w(`select practical_time($1)`, [t])).attempt_status === "submitted");
  ok("bez zgody nauczyciela imię jest zajęte", (await dolacz(s.pin, "Jan Wraca", "k2")).reason === "name_taken");

  ok("uczeń nie przywróci sobie pracy", (await blad(`select practical_reopen_attempt($1)`, [id])).includes("permission denied"));
  await jakoZwykly();
  ok("konto spoza nauczycieli też nie", (await blad(`select practical_reopen_attempt($1)`, [id])).includes("not_authorized"));
  await jakoAdmin();
  const r = await w(`select practical_reopen_attempt($1)`, [id]);
  ok("nauczyciel przywraca pracę", r.ok === true, r);

  await jakoAnon();
  let c = await w(`select practical_time($1)`, [t]);
  ok("stary token widzi pracę w toku, a licznik limitu startuje od zera",
    c.attempt_status === "in_progress" && c.leaves_used === 0 && c.tab_switch_count === 2, c);
  await postarzZapis(id);
  ok("zapis znów działa", (await w(`select practical_save($1, $2::jsonb)`, [t, PLIKI("dalej")])).ok === true);

  const nowy = await dolacz(s.pin, "jan wraca", "k2");
  ok("powrót na innym komputerze tym samym imieniem", nowy.ok === true && nowy.state.files[0].content === "dalej", nowy);
  ok("  …stary komputer traci dostęp", (await blad(`select practical_state($1)`, [t])).includes("attempt_invalid"));
  ok("  …a drugi raz już się nie da", (await dolacz(s.pin, "Jan Wraca", "k3")).reason === "name_taken");
  await jakoAdmin();
  const typy = (await q(`select type from practical_events where attempt_id = $1`, [id])).map((x) => x.type);
  ok("w dzienniku jest wpis o przywróceniu", typy.includes("restored"), typy.join());

  // wygasły czas na powrót
  await w(`select practical_reopen_attempt($1)`, [id]);
  await jakoWlasciciel();
  await q(`update practical_attempts set rejoin_until = now() - interval '1 second' where id = $1`, [id]);
  await jakoAnon();
  ok("po 15 minutach powrót wygasa", (await dolacz(s.pin, "Jan Wraca", "k4")).reason === "name_taken");

  await jakoAdmin();
  await q(`update practical_attempts set status = 'reviewed' where id = $1`, [id]);
  ok("ocenionej pracy nie da się przywrócić", (await blad(`select practical_reopen_attempt($1)`, [id])).includes("attempt_reviewed"));
  await q(`update practical_attempts set status = 'submitted' where id = $1`, [id]);
  await q(`select practical_finish_session($1)`, [s.id]);
  ok("po zakończeniu sesji też nie", (await blad(`select practical_reopen_attempt($1)`, [id])).includes("session_not_active"));
}

// -----------------------------------------------------------------------------
console.log("\n== 5. ZAKOŃCZ SESJĘ I DOSŁANIE KOŃCÓWKI ==");
{
  const s = await sesja(2, true);
  await jakoAnon();
  const a = await dolacz(s.pin, "Ala Pisze", "a");
  const b = await dolacz(s.pin, "Bartek Oddal", "b");
  const c = await dolacz(s.pin, "Celina Pozna", "c");
  await w(`select practical_save($1, $2::jsonb)`, [a.attempt_token, PLIKI("stare")]);
  await w(`select practical_submit($1, $2::jsonb, 'completed')`, [b.attempt_token, PLIKI("bartek")]);
  const late = (t, tresc) => w(`select practical_late_files($1, $2::jsonb)`, [t, PLIKI(tresc)]);
  ok("w trakcie sesji dosłanie odrzucone", (await late(a.attempt_token, "x")).ok === false);
  await jakoAdmin();
  await q(`select practical_finish_session($1)`, [s.id]);
  await jakoAnon();
  const czas = await w(`select practical_time($1)`, [a.attempt_token]);
  ok("practical_time mówi, że nauczyciel zakończył", czas.session_status === "finished" && czas.ended_reason === "teacher_ended", czas);
  const po = await w(`select practical_submit($1, $2::jsonb, 'completed')`, [a.attempt_token, PLIKI("za pozno")]);
  ok("zwykłe oddanie po zakończeniu: already + powód", po.already === true && po.ended_reason === "teacher_ended", po);
  ok("dosłanie końcówki przyjęte", (await late(a.attempt_token, "nowe")).ok === true);
  ok("  …tylko raz", (await late(a.attempt_token, "jeszcze")).ok === false);
  ok("kto oddał sam, nie dosyła", (await late(b.attempt_token, "x")).ok === false);
  ok("złe pliki odrzucone", (await blad(`select practical_late_files($1, '[{"name":"../x","content":"a"}]'::jsonb)`, [c.attempt_token])).includes("invalid_files"));
  ok("obcy plik odrzucony", (await blad(`select practical_late_files($1, '[{"name":"nowy.html","content":"a"}]'::jsonb)`, [c.attempt_token])).includes("unexpected_file"));
  const p = await w(`select practical_peer_state($1)`, [c.attempt_token]);
  ok("ocena koleżeńska otwiera się", p.status === "assigned", p);
  ok("po obejrzeniu cudzej pracy nie można już dosłać swojej", (await late(c.attempt_token, "sciagniete")).ok === false);
  await jakoWlasciciel();
  const zap = await q(`select student_name, files->0->>'content' as t from practical_attempts where session_id = $1 order by 1`, [s.id]);
  ok("zapisane jest to, co było w edytorze", zap[0].t === "nowe" && zap[1].t === "bartek", zap);

  const s2 = await sesja(2);
  await jakoAnon();
  const d = await dolacz(s2.pin, "Dawid Dlugo", "d");
  await jakoAdmin();
  await q(`select practical_finish_session($1)`, [s2.id]);
  await jakoWlasciciel();
  await q(`update practical_attempts set submitted_at = now() - interval '91 seconds' where id = $1`, [d.state.attempt_id]);
  await jakoAnon();
  ok("po 90 s dosłanie odrzucone", (await late(d.attempt_token, "x")).ok === false);
}

// -----------------------------------------------------------------------------
console.log("\n== 6. ODDANIE PO CZASIE ==");
{
  const s = await sesja();
  await jakoAnon();
  const a = await dolacz(s.pin, "Ala Czas", "a"), b = await dolacz(s.pin, "Bolek Czas", "b");
  const cofnij = async (sek) => {
    await jakoWlasciciel();
    await q(`update practical_sessions set ends_at = now() - make_interval(secs => $2) where id = $1`, [s.id, sek]);
    await jakoAnon();
  };
  await cofnij(80);
  ok("zapis w trakcie po czasie odrzucony", (await blad(`select practical_save($1, $2::jsonb)`, [a.attempt_token, PLIKI("x")])).includes("time_up"));
  await w(`select practical_submit($1, $2::jsonb, 'time_up')`, [a.attempt_token, PLIKI("zdazone")]);
  await cofnij(100);
  await w(`select practical_submit($1, $2::jsonb, 'time_up')`, [b.attempt_token, PLIKI("spoznione")]);
  await jakoWlasciciel();
  const z = await q(`select files->0->>'content' as t, ended_reason r from practical_attempts where session_id = $1 order by student_name`, [s.id]);
  ok("oddanie 80 s po czasie zapisuje pliki", z[0].t === "zdazone" && z[0].r === "time_up", z);
  ok("oddanie 100 s po czasie zostawia ostatni zapis", z[1].t === "<p>start</p>" && z[1].r === "time_up", z);
}

// -----------------------------------------------------------------------------
console.log("\n== 7. TEST: ZAPIS W TRAKCIE I POWRÓT ==");
const rozpocznij = async (imie, ip = "10.7.0.1") => {
  await jakoAnon(ip);
  const o = await otworz("654321", imie);
  await w(`select begin_session($1, $2)`, [o.session_id, imie]);
  return o.session_id;
};
const zapisz = (id, odp, n = 0) => w(`select test_draft($1, $2::jsonb, $3)`, [id, odp === null ? null : JSON.stringify(odp), n]);
{
  await jakoAnon("10.7.0.1");
  const o = await otworz("654321", "nz");
  ok("przed startem zapis odrzucony", (await blad(`select test_draft($1, '[]'::jsonb, 0)`, [o.session_id])).includes("session_invalid"));
  ok("przed startem nie ma do czego wracać", (await w(`select test_resume($1)`, [o.session_id])).reason === "not_found");

  const id = await rozpocznij("Ewa Wraca");
  let r = await zapisz(id, ["4", "Warszawa", null], 1);
  ok("zapis zwraca czas i licznik", r.leaves_used === 1 && r.locked === false && r.submitted === false && r.ends_at !== null, r);
  r = await zapisz(id, null, 0);
  ok("mniejsza liczba opuszczeń nie cofa licznika", r.tab_switches === 1, r);
  r = await w(`select test_resume($1)`, [id]);
  ok("powrót: pytania, imię, odpowiedzi", r.ok && r.student_name === "Ewa Wraca" && r.questions.length === 3 && r.answers[0] === "4", r);
  ok("powrót nie zdradza klucza ani PIN-u", !JSON.stringify(r).includes("654321") && r.keys === undefined && r.pin === undefined);
  ok("za dużo odpowiedzi odrzucone", (await blad(`select test_draft($1, '["a","b","c","d"]'::jsonb, 0)`, [id])).includes("invalid_answers"));
  ok("odpowiedzi nie tablicą odrzucone", (await blad(`select test_draft($1, '{"a":1}'::jsonb, 0)`, [id])).includes("invalid_answers"));
  ok("za długie odpowiedzi odrzucone", (await blad(`select test_draft($1, $2::jsonb, 0)`, [id, JSON.stringify(["x".repeat(61000)])])).includes("invalid_answers"));
  const w2 = await w(`select submit_attempt($1, '["4","Warszawa",["4","2"]]'::jsonb, 'completed', 1)`, [id]);
  ok("test po powrocie oddaje się normalnie", w2.score === 3, w2);
  ok("po oddaniu nie ma powrotu", (await w(`select test_resume($1)`, [id])).reason === "submitted");
  r = await zapisz(id, ["zmiana"], 0);
  ok("po oddaniu zapis nic nie zmienia", r.submitted === true);
  ok("obcy identyfikator: not_found", (await w(`select test_resume(gen_random_uuid())`)).reason === "not_found");
}

// -----------------------------------------------------------------------------
console.log("\n== 8. TEST: BLOKADA ZAMIAST ZAKOŃCZENIA ==");
{
  const id = await rozpocznij("Filip Blokada");
  await zapisz(id, ["4"], 1);
  let r = await zapisz(id, ["4", "Warszawa"], 2);
  ok("drugie opuszczenie wstrzymuje test", r.locked === true && r.submitted === false, r);
  await zapisz(id, ["4", "Kraków"], 2);
  r = await w(`select test_resume($1)`, [id]);
  ok("w czasie blokady odpowiedzi są zamrożone", r.locked === true && r.answers[1] === "Warszawa", r.answers);

  ok("uczeń sam się nie odblokuje", (await blad(`select test_session_allow($1)`, [id])).includes("permission denied"));
  await jakoZwykly();
  for (const f of ["test_session_allow($1)", "test_session_grade($1)"])
    ok(`konto spoza nauczycieli: ${f.split("(")[0]} odrzucone`, (await blad(`select ${f}`, [id])).includes("not_authorized"));
  ok("konto spoza nauczycieli: test_sessions_open odrzucone", (await blad(`select test_sessions_open()`)).includes("not_authorized"));

  await jakoAdmin();
  const lista = await w(`select test_sessions_open()`);
  const wpis = lista.find((x) => x.id === id);
  ok("nauczyciel widzi wstrzymany test", wpis?.locked === true && wpis.answered === 2 && wpis.total === 3 && wpis.resumes === 1, wpis);
  ok("oddanych na liście nie ma", !lista.some((x) => x.student_name === "Ewa Wraca"));
  await w(`select test_session_allow($1)`, [id]);
  await jakoAnon();
  r = await zapisz(id, ["4", "Warszawa", ["2"]], 2);
  ok("po zgodzie test wraca, licznik limitu od zera", r.locked === false && r.leaves_used === 0 && r.tab_switches === 2, r);
  r = await zapisz(id, null, 3);
  ok("jedno kolejne opuszczenie to ostrzeżenie", r.locked === false && r.leaves_used === 1, r);
  r = await zapisz(id, null, 4);
  ok("następne znów wstrzymuje", r.locked === true, r);
  const o = await w(`select submit_attempt($1, '["4","Warszawa",["2","4"]]'::jsonb, 'tab_switch', 4)`, [id]);
  ok("z blokady można oddać", o.score === 3 && o.ended_reason === "tab_switch", o);

  await jakoAdmin();
  await q(`update tests set leave_limit = 0 where id = $1`, [test.id]);
  const bez = await rozpocznij("Gosia Bezlimitu");
  r = await zapisz(bez, ["4"], 9);
  ok("limit 0: test nigdy się nie wstrzymuje", r.locked === false && r.tab_switches === 9, r);
  await jakoAdmin();
  await q(`update tests set leave_limit = 2 where id = $1`, [test.id]);
}

// -----------------------------------------------------------------------------
console.log("\n== 9. TEST: OCENA ZAPISANYCH ODPOWIEDZI ==");
{
  const id = await rozpocznij("Hania Awaria");
  await zapisz(id, ["4", "Warszawa"], 0);
  await jakoAdmin();
  ok("piszącego ucznia nie da się ocenić w trakcie", (await blad(`select test_session_grade($1)`, [id])).includes("session_in_progress"));
  await jakoWlasciciel();
  await q(`update test_sessions set started_at = now() - interval '3 hours', draft_at = now() - interval '3 hours' + interval '200 seconds' where id = $1`, [id]);
  await jakoAnon();
  ok("po czasie powrót wygasa", (await w(`select test_resume($1)`, [id])).reason === "expired");
  await zapisz(id, ["zle"], 0);
  await jakoAdmin();
  const r = await w(`select test_session_grade($1)`, [id]);
  ok("nauczyciel ocenia zapisane odpowiedzi", r.score === 2 && r.total === 3 && r.ended_reason === "time_up", r);
  ok("czas to tyle, ile uczeń pisał", Math.abs(r.duration_sec - 200) <= 1, r.duration_sec);
  const [a] = await q(`select student_name, score, answers from attempts where student_name = 'Hania Awaria'`);
  ok("wynik trafia do zwykłej listy", a?.score === 2 && a.answers[0] === "4", a);
  ok("drugi raz się nie da", (await blad(`select test_session_grade($1)`, [id])).includes("duplicate_attempt"));

  const pusty = await rozpocznij("Iga Pusta");
  await jakoWlasciciel();
  await q(`update test_sessions set started_at = now() - interval '1 hour' where id = $1`, [pusty]);
  await jakoAdmin();
  const p = await w(`select test_session_grade($1)`, [pusty]);
  ok("sesja bez zapisanych odpowiedzi daje 0 pkt, nie błąd", p.score === 0 && p.duration_sec === 0, p);
}

// -----------------------------------------------------------------------------
console.log("\n== 10. UPRAWNIENIA ==");
{
  await jakoAnon();
  ok("uczeń nie czyta tests.leave_limit", (await blad(`select leave_limit from tests`)).includes("permission denied"));
  ok("uczeń nie czyta test_sessions", (await blad(`select 1 from test_sessions`)).includes("permission denied"));
  ok("uczeń nie wywoła listy nieoddanych testów", (await blad(`select test_sessions_open()`)).includes("permission denied"));
  ok("uczeń nie zapisze zdarzenia restored", (await blad(`select practical_event('x', 'restored', '{}'::jsonb)`)).includes("invalid_event"));
  await jakoAdmin();
  ok("nauczyciel też nie czyta test_sessions wprost", (await blad(`select 1 from test_sessions`)).includes("permission denied"));
}

console.log(`\nwynik: ${pass} ok, ${fail} nieudanych`);
if (fail > 0) process.exit(1);
